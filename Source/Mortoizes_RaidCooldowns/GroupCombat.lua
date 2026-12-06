local M = MortoizesRaidCooldowns

-- Group combat supplies the general rules when no raid encounter plan owns them.
-- Participants share cooldown/defense observations and evaluate their own warnings.
function M:GroupCombatEligible()
    local ghost=UnitIsGhost and UnitIsGhost("player")
    if self.releasedEncounterAt or ghost==true or ghost==1 then return false end
    if not self.db.enabled or not self.db.automatic or self.raidSetup or self.manualStopped or self.active or self.assignmentTimersPaused then return false end
    local _, kind = GetInstanceInfo()
    if kind == "party" then return self.rosterKind == "party" end
    if kind ~= "raid" or self.rosterKind ~= "raid" then return false end
    local observed = self.observedEncounter
    local boss = observed and self.catalogBosses[observed.boss]
    if not boss or boss.navigationOnly or self.raidModuleErrors[boss.raid] then return true end
    -- Give the raid leader time to publish the encounter plan. A group with
    -- no MRC leader can still run the shared rules locally.
    local pending=self.incoming and self.incoming.at and GetTime()-self.incoming.at<15
    return not self:IsCoordinator() and not pending and GetTime()-observed.started >= 6
end

-- Read current native units, never cached death flags or a partial roster.
function M:GroupAllDead()
    if not UnitGUID or not UnitIsConnected or not UnitIsDeadOrGhost then return false end
    local raid=GetNumRaidMembers();local count=raid>0 and raid or GetNumPartyMembers()
    local prefix=raid>0 and "raid" or "party";local found=false
    for i=0,count do
        local unit=i==0 and "player" or prefix..i
        if not UnitGUID(unit) then return false end
        local online=UnitIsConnected(unit)
        if online==true or online==1 then
            local dead=UnitIsDeadOrGhost(unit)
            if dead~=true and dead~=1 then return false end
            found=true
        end
    end
    return found
end

function M:GroupStillFighting()
    local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
    if dead~=true and dead~=1 and (self.groupPlayerInCombat==true or self.groupPlayerInCombat==1) then return true end
    if UnitAffectingCombat then
        for _,r in pairs(self.roster) do
            local online=r.unit and UnitIsConnected and UnitIsConnected(r.unit)
            if r.unit and (online==true or online==1 or not UnitIsConnected and r.online) then
                local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost(r.unit)
                local fighting=UnitAffectingCombat(r.unit)
                if dead~=true and dead~=1 and (fighting==true or fighting==1) then return true end
            end
        end
    end
    return false
end

local function hasReport(engine, guid, family, now)
    local cap = engine.caps[guid] and engine.caps[guid][family]
    return cap and cap.source~="catalog" and cap.source~="estimated" and
        cap.stamp>=engine.active.started-1 and now-cap.stamp<=25
end

local function groupAvailable(engine, guid, family, at, now)
    if guid~=engine.selfGUID and engine.configPeers[guid] and not hasReport(engine,guid,family,now) then
        return false,"unknown"
    end
    return M.Available(engine,guid,family,at,now)
end

local function localPlanner() return true end
local function noPacket() return false end
local function dirty() M:Dirty() end
local function nativeDBM() return M:EnsureNativeDBM() end
local function reportCapability(_, family) M:QueueCapability(family) end

function M:StartGroupCombat(now)
    if not self:GroupCombatEligible() then return end
    local seen = self.observedEncounter
    local boss = seen and self.catalogBosses[seen.boss]
    local rules = self:TransferRuleScope(boss and not self.raidModuleErrors[boss.raid] and boss)
    if self.groupCombat then
        self.groupCombat.active.boss = boss and boss.id or self.supportBoss.id
        self.groupCombat.autoState.boss = rules
        return
    end
    local engine = setmetatable({
        active = {boss=boss and boss.id or self.supportBoss.id, mode=self:SetupMode(), started=now},
        autoState = {boss=rules, serial=0},
        tasks = {}, timers = {}, transferDamage = {}, transferCasts = {},
        nextSupport = now + 0.5, nextCombatRes = now + 0.5, nextTransferRead = 0,
        localGroupRules = true, IsCoordinator = localPlanner, SendAutoCall = noPacket, PublishResult = noPacket,
        Available = groupAvailable, PlanChanged = dirty, Dirty = dirty, EnsureNativeDBM = nativeDBM,
        QueueCapability = reportCapability,
    }, {__index=self})
    self.groupHandoff = nil
    self.groupCombat = engine
    self:ReadLockouts(now)
    self:OwnCapabilities(now, "cached")
    self:OwnTankDefenses(now)
    self:RefreshRemoteEstimates(now)
    for _,family in ipairs({"MD","TOT","HYST","LOH","INN","MT","REBIRTH"}) do
        if self.caps[self.selfGUID] and self.caps[self.selfGUID][family] then self:QueueCapability(family) end
    end
    self:SendTankDefenses(now)
    self:SendCapabilities(now)
    self:Dirty()
end

function M:StopGroupCombat(handoff)
    if not self.groupCombat then return end
    if handoff then
        local recent={}
        for _,t in ipairs(self.groupCombat.tasks) do
            if t.alertNow and t.alertNow.result=="dbm_submitted" and GetTime()-t.alertNow.at<5 then
                recent[t.family.."|"..t.primary.."|"..t.target]=t.alertNow.at
            end
        end
        self.groupHandoff=recent
    else
        self.groupHandoff=nil
    end
    self.groupCombat = nil
    if handoff then self:StopNativeTimer() else self:StopEncounterCountdowns() end
    self:Dirty()
end

function M:CheckGroupCombat(now)
    if self.rosterKind=="solo" or self.raidSetup then self:StopGroupCombat();return end
    local fighting=self:GroupStillFighting()
    if self.releasedEncounterAt then
        local dbm=DBM and DBM.IsEncounterInProgress and DBM:IsEncounterInProgress()
        local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
        if fighting or dbm~=false and dbm~=0 or not UnitIsDeadOrGhost or dead==true or dead==1 then self:StopGroupCombat();return end
        self.releasedEncounterAt=nil
    end
    if not fighting and not self.observedEncounter then self.assignmentCombatQuiet=true end
    -- An observer may join a later trash pull through the tank's combat flag.
    -- Never resume the ended pull merely because other members still fight.
    if self.assignmentTimersPaused and self.assignmentCombatQuiet and fighting then self.assignmentTimersPaused=nil;self.assignmentCombatQuiet=nil;self.encounterTimersEnded=nil end
    if self:GroupCombatEligible() and (self.observedEncounter or fighting) then
        self:StartGroupCombat(now)
    else
        self:StopGroupCombat()
    end
end

function M:UpdateGroupCombat(now)
    local engine = self.groupCombat
    if now - engine.active.started < 0.5 then return end
    engine:UpdateCombatRes(now)
    engine:UpdateSupport(now)
    engine:UpdateTransfers(now)
    engine:Tick(now)
    engine:RefreshCountdown(now)
end

-- A client may learn its own cooldown before another party member's report arrives.
-- Wait for competing MRC providers before choosing a single support caster.
function M:GroupProvidersReady(rule, target, now)
    local elapsed = now-self.active.started
    if elapsed < 1 then return false end
    if elapsed >= 3 then return true end
    for guid,r in pairs(self.roster) do
        if guid ~= self.selfGUID and self.configPeers[guid] and r.online and not r.dead then
            for _,family in ipairs(rule.families) do
                if self:AbilityClassAllowed(self.abilities[family],r.class) and (family ~= "LOH" or guid ~= target) then
                    if not hasReport(self,guid,family,now) then return false end
                end
            end
        end
    end
    return true
end

function M:LiveAssignmentTasks()
    local dungeon = self.observedEncounter and self.observedEncounter.dungeonCalls
    local general = self.groupCombat and self.groupCombat.tasks or self.tasks
    if not dungeon then return general end
    if not self.active and not self.groupCombat or not general or #general == 0 then return dungeon.tasks end
    local rows = {}
    for _,task in ipairs(general) do rows[#rows+1]=task end
    for _,task in ipairs(dungeon.tasks) do rows[#rows+1]=task end
    return rows
end
