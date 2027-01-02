local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local f=CreateFrame("Frame");M.frame=f
function M:Print(s) DEFAULT_CHAT_FRAME:AddMessage(self.title..": "..tostring(s)) end
function M:LiveCooldownContext()
    local _,kind=GetInstanceInfo()
    return self.db and self.db.enabled and not self.raidSetup and (self.groupCombat~=nil or
        GetNumRaidMembers()>0 and kind=="raid" and (self.active~=nil or self.observedEncounter~=nil))
end
function M:IsCoordinator() return self.selfGUID and self.selfGUID==self.leaderGUID end
function M:RaidGroupLimit()
    local _,kind,mode=GetInstanceInfo()
    if kind~="raid" and GetRaidDifficulty then mode=GetRaidDifficulty() end
    return (mode==2 or mode==4) and 5 or 2
end
local function assignedRole(unit, fallback)
    if not UnitGroupRolesAssigned then return fallback end
    local tank, healer, damage = UnitGroupRolesAssigned(unit)
    -- Original 3.3.5 returns three flags. Some client forks return one role name.
    if tank == "TANK" or tank == true or tank == 1 then return "TANK" end
    if tank == "HEALER" or healer == true or healer == 1 then return "HEAL" end
    if tank == "DAMAGER" or damage == true or damage == 1 then return "DPS" end
    return fallback
end
local rosterFields={"name","class","unit","level","rank","role","subgroup","mainTank","online","dead","nativeRole","roleSource"}
local function sameRoster(a,b,checked,oldChecked)
    for guid,r in pairs(a) do
        local previous=b[guid];if not previous then return false end
        -- Active and authority rosters normally refer to the same rows.
        -- Reuse the comparison only for identical references on both sides.
        if not (checked and oldChecked and rawequal(r,checked[guid]) and rawequal(previous,oldChecked[guid])) then
            for _,field in ipairs(rosterFields) do if r[field]~=previous[field] then return false end end
        end
    end
    for guid in pairs(b) do if not a[guid] then return false end end
    return true
end
function M:UpdateRoster(onlyChanged)
    local previousKind=self.rosterKind
    if self.AttachRoleService then self:AttachRoleService() end
    local roster={};local all={};local limit=self:RaidGroupLimit();local leader;local raid=GetNumRaidMembers();local old=self.leaderGUID
    local function add(unit,rank,role,subgroup,mainTank)
        local guid=UnitGUID(unit);if not guid then return end
        local name=UnitName(unit);local _,class=UnitClass(unit)
        local native=mainTank and "TANK" or assignedRole(unit,role)
        local previous=self.roster[guid]
        roster[guid]={name=name,class=class,unit=unit,level=UnitLevel and UnitLevel(unit),rank=rank,nativeRole=native,nativeMainTank=mainTank,role=native,subgroup=subgroup,mainTank=mainTank,inspect=previous and previous.class==class and previous.inspect,online=UnitIsConnected(unit) and true or false,dead=UnitIsDeadOrGhost(unit) and true or false}
        if self.ResolveGroupRole then roster[guid].role,roster[guid].roleSource=self:ResolveGroupRole(guid,roster[guid],native) end
        if self.groupMainTank then roster[guid].mainTank=guid==self.groupMainTank end
        all[guid]=roster[guid]
        if raid>0 and (subgroup or 1)>limit then roster[guid]=nil end
        if rank==2 then leader=guid end
    end
    if raid>0 then
        for i=1,raid do
            local _,rank,group,_,_,_,_,_,_,role=GetRaidRosterInfo(i)
            local mainTank=role=="MAINTANK"
            add("raid"..i,rank,mainTank and "TANK" or role,group,mainTank)
        end
    else
        local count=GetNumPartyMembers and GetNumPartyMembers() or 0
        local leaderIndex=count>0 and GetPartyLeaderIndex and GetPartyLeaderIndex()
        for i=0,count do
            local unit=i==0 and "player" or "party"..i
            local isLeader=count==0 or i==leaderIndex or UnitIsPartyLeader and UnitIsPartyLeader(unit)
            local mainTank=count>0 and GetPartyAssignment and GetPartyAssignment("MAINTANK",unit)
            add(unit,isLeader and 2 or 0,mainTank and "TANK" or nil,1,mainTank)
        end
    end
    local kind=raid>0 and "raid" or GetNumPartyMembers and GetNumPartyMembers()>0 and "party" or "solo"
    local rosterChanged=not (self.rosterKind==kind and self.leaderGUID==leader and self.selfGUID==UnitGUID("player") and sameRoster(roster,self.roster or {}) and sameRoster(all,self.authorityRoster or {},roster,self.roster))
    if onlyChanged and not rosterChanged then return false end
    self.planViewDirty=true
    local changedKind=self.rosterKind and self.rosterKind~=kind
    local previous=self.roster or {}
    local promotion=not changedKind and kind=="raid" and old and old~=leader and leader==UnitGUID("player") and self.remotePolicy and self.remotePolicy.guid==old and self.remotePolicy
    local changedParty=old~=leader or changedKind
    if kind=="party" and not changedParty then
        for guid in pairs(previous) do if not roster[guid] then changedParty=true;break end end
        for guid in pairs(roster) do if not previous[guid] then changedParty=true;break end end
    end
    self.rosterKind=kind
    self.selfGUID=UnitGUID("player");self.roster=roster;self.authorityRoster=all;self.leaderGUID=leader
    if self.RefreshPaladinAddonRoster then self:RefreshPaladinAddonRoster() end
    if changedKind or not self.configToken or kind=="raid" and old~=leader then self:ResetConfigSession() end
    if promotion then self.promotedAssignments=promotion end
    self:ConfigRosterUpdated()
    if changedParty then self.configHelloAt=0;self.configSweepAt=0 end
    if self.ppExternalHold and (changedKind or not self:PaladinEditor(self:Resolve(self.ppExternalHold.sender))) then
        self.ppExternalHold=nil
    end
    if rosterChanged then self:MarkPolicyDirty() else self.policyDirty=true end;self.inlineCache=nil
    if changedParty then self.groupPeers=nil;self.groupQuery=nil;self.nextGroupQuery=0 end
    for guid in pairs(self.tankDefenses or {}) do if not roster[guid] then self.tankDefenses[guid]=nil end end
    for guid in pairs(self.caps) do if not roster[guid] then self.caps[guid]=nil end end
    self.inRate=self.inRate or {};for guid in pairs(self.inRate) do if not roster[guid] then self.inRate[guid]=nil end end
    for guid in pairs(self.manualSeen or {}) do if not roster[guid] then self.manualSeen[guid]=nil end end
    if changedKind or kind~="party" and old~=leader then
        self.remotePolicy=nil;self.policyIncoming=nil;self:CancelPolicyTransfer();self.policyAcks=nil;self.policyDirty=true;self.nextPolicyRequest=0
    end
    if changedKind then
        self.nextRaidPanelQuery=nil;self.nextRaidPanelReport=nil
        self:StopGroupCombat()
        self.ppPartyReportAt=nil
        self.observedEncounter=nil;self.observedTimers=nil;self.observedCounts=nil;self.sharedBossPlans=nil;self.ppScope=nil
        for guid in pairs(self.caps) do
            if guid~=self.selfGUID then self.caps[guid]=nil end
        end
        self.tankDefenses={};self.nextSoulstone=nil
    end
    if changedKind or old and old~=leader then
        local reason=changedKind and "GROUP_CHANGED" or "COORDINATOR_CHANGED"
        if self.active then for _,t in ipairs(self.tasks) do t.gap=reason end;self:EndPull(reason,GetTime()) end
        self.armed=false;self.incoming=nil;self.outbox={};self.queuedCapabilities=nil;self.queuedDefenses=nil;self.receivedVersion=nil;self.planDirty=false
        if old~=leader then self:Print(self:Text("Coordinator changed: waiting for the new coordinator.","Koordinátorváltás: várakozás az új koordinátorra.")) end
    end
    if self.active and self:IsCoordinator() then
        for _,t in ipairs(self.tasks) do
            if t.state~="FINAL" and not t.cast and t.primary and not roster[t.primary] then
                if self.abilities[t.family].resurrect or self.abilities[t.family].transfer then self:FinishTask(t,"CANCELLED","ROSTER_CHANGED",GetTime())
                elseif t.autoRule then t.primary=nil;t.backup=nil;t.prewarn=nil;t.called=nil;t.promoted=nil;self:AssignAutoTask(t,GetTime()) end
            end
        end
        self:Allocate(self.tasks,GetTime());self:PlanChanged()
        if self.autoState then self.autoState.nextTransfer=0 end
    end
    self:ReadInspectContext()
    if self.RoleRosterChanged then self:RoleRosterChanged(previousKind,old);if self.VisualRosterChanged then self:VisualRosterChanged() end end
    if self.RefreshRemoteEstimates then self:RefreshRemoteEstimates(GetTime()) end
    if self.QueuePaladinRefresh then self:QueuePaladinRefresh(true) end
    self:Dirty()
    return true
end
function M:ReadLockouts(now)
    self.lockouts={}
    for guid,r in pairs(self.roster) do
        for i=1,40 do
            local name,_,_,_,_,_,expires,_,_,_,id=UnitDebuff(r.unit,i)
            if not name then break end
            if self.lockoutSpells[id] then self.lockouts[guid]=self.lockouts[guid] or {};self.lockouts[guid][id]=(expires and expires>0) and expires or now+self.lockoutSpells[id] end
        end
    end
end
function M:ReadInspectContext(onlyGUID)
    local I=ElvUI and ElvUI[1] and ElvUI[1].InspectData
    if not I or type(I.GetCharacter)~="function" or I.apiVersion and not I.initialized then return end
    if self.inspectService~=I and type(I.RegisterCallback)=="function" then
        if self.inspectService and self.inspectService.UnregisterCallback then self.inspectService:UnregisterCallback(self) end
        self.inspectService=I
        I:RegisterCallback(self,function(owner,event,guid)
            -- InspectData also announces strangers and unchanged snapshots. Neither
            -- may rebuild the raid editor (especially a fictional sample roster).
            if owner.raidSetup then return end
            local changed=false
            if event=="PURGED" then
                for _,r in pairs(owner.roster) do if r.inspect then r.inspect=nil;changed=true end end
            elseif event=="UPDATE" then
                if not guid or not owner.roster[guid] then return end
                changed=owner:ReadInspectContext(guid)
            elseif event=="ROSTER" then changed=owner:ReadInspectContext()
            else return end
            if changed then owner.planViewDirty=true;owner:QueuePaladinRefresh();owner:Dirty() end
        end)
    end
    local changed=false
    for guid,r in pairs(self.roster) do if not onlyGUID or onlyGUID==guid then
        local record,state=I:GetCharacter(guid)
        local old=r.inspect
        if record and record.guid==guid and (not record.class or record.class==r.class) then
            if not old or old.state~=state or old.points~=record.pointsText or old.ranks~=record.ranks or old.activeGroup~=record.activeGroup or old.level~=record.level or old.talentsComplete~=record.talentsComplete then changed=true end
            r.inspect={state=state,stamp=record.stamp,points=record.pointsText,ranks=record.ranks,activeGroup=record.activeGroup,level=record.level,talentsComplete=record.talentsComplete}
        elseif old then r.inspect=nil;changed=true end
    end end
    if changed and self.RefreshGroupRoles then self:RefreshGroupRoles() end
    return changed
end

function M:CanObservePull(started)
    local ghost=UnitIsGhost and UnitIsGhost("player")
    if ghost==true or ghost==1 then return false end
    if self:GroupAllDead() then return false end
    if self.releasedEncounterAt then
        local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
        if not started or started<=self.releasedEncounterAt or dead==true or dead==1 then return false end
        self.releasedEncounterAt=nil
    end
    return true
end
function M:ReconcileLocalWipe(now)
    if self.raidSetup or self.simulation then return false end
    local ghost=UnitIsGhost and UnitIsGhost("player")
    if ghost==true or ghost==1 then
        if self.releasedEncounterAt then return false end
        self.releasedEncounterAt=now
        return self:FinishObservedEncounter("WIPE")
    end
    if (self.active or self.observedEncounter or self.navigationObserved or self.groupCombat) and self:GroupAllDead() then
        return self:FinishObservedEncounter("WIPE")
    end
    return false
end
function M:FinishObservedEncounter(result,boss)
    local matched=not boss or self.active and self.active.boss==boss or self.observedEncounter and self.observedEncounter.boss==boss or self.navigationObserved and self.navigationObserved.boss==boss
    if not matched then return false end
    if result=="KILL" and boss and self.RecordNavigationKill then self:RecordNavigationKill(boss) end
    if self.active then self:EndPull(result,GetTime()) end
    self.observedEncounter=nil;self.navigationObserved=nil;self.observedTimers={};self.observedCounts={}
    self:StopGroupCombat();self:StopEncounterCountdowns();self:StopBuffCountdowns()
    self.pendingToolPull=nil;self:NativeLocalToolStop("pull");self.notificationQueue={}
    self.encounterTimersEnded=true;self.encounterQuietAt=nil;self.manualStopped=nil
    self.assignmentCombatQuiet=not self:GroupStillFighting() and true or nil
    self.bossPanelSignature=nil;self:QueuePaladinRefresh();self:Dirty();return true
end
function M:ReconcileEncounterEnd(now,immediate)
    if self:ReconcileLocalWipe(now) then return true end
    local ctx=self.observedEncounter or self.navigationObserved or immediate and self.active
    if not ctx or self.raidSetup then return false end
    if not UnitAffectingCombat or not DBM or not DBM.IsEncounterInProgress then return false end
    local fighting=DBM:IsEncounterInProgress()
    if self:GroupStillFighting() or fighting==true or fighting==1 then self.encounterQuietAt=nil;return false end
    if now-(ctx.started or now)<3 then return false end
    self.encounterQuietAt=self.encounterQuietAt or now
    if immediate or now-self.encounterQuietAt>=2 then return self:FinishObservedEncounter("COMBAT_END") end
    return false
end
function M:AttachFails()
    if self.RegisterFailsSource then self:RegisterFailsSource() end
    local F=MortoizesRaidFails
    if self.failsAttached or not F or not F.db or type(F.Subscribe)~="function" then return end
    self.failsAttached=F:Subscribe("Mortoizes_RaidCooldowns",function(event,snapshot)
        if not M.active or not snapshot or snapshot.boss~=M.active.boss or tonumber(snapshot.mode)~=M.active.mode or math.abs(snapshot.started-M.active.started)>10 then return end
        if event=="PULL_ENDING" then
            for _,t in ipairs(M.tasks) do
                if t.state~="FINAL" then
                    if t.due and GetTime()>=t.due+t.window then M:Evaluate(t,GetTime()) else M:FinishTask(t,"CANCELLED","ENCOUNTER_END",GetTime()) end
                end
                if not t.exported then M:PublishResult(t) end
            end
        end
    end)
end
function M:BeginDBM(mod,delay)
    if not self.db.enabled then return end
    local _,kind,mode=GetInstanceInfo();if kind~="raid" or GetNumRaidMembers()==0 then return end
    mode=self:InstanceMode()
    local zone=self:DetectedRaid()
    local raid=zone and self.catalogRaids[zone]
    if raid and mod.addon and mod.addon.modId and mod.addon.modId~=(raid.pack or zone) then return end
    if raid and raid.bossIDs and not self:LoadRaidModule(zone) then return end
    local now=GetTime();delay=tonumber(delay) or 0
    if not self:CanObservePull(now-math.max(0,delay)) then return end
    self.assignmentTimersPaused=nil;self.encounterTimersEnded=nil
    self:StopEncounterTest("LIVE_ENCOUNTER");self.raidSetup=nil;self.commandPreview=nil;self:Dirty()
    if self.catalogBosses[tostring(mod.id)] and not (raid and raid.navigationOnly) then self:StopGroupCombat(true) end
    self.tankDefenses={};self.transferCasts={};self.transferDamage={};self.transferTest=nil;self.nextTransferRead=0
    -- Keep observed cooldowns across pulls; fresh peer reports will supersede estimates.
    self.observedEncounter={boss=tostring(mod.id),mode=mode,started=now-math.max(0,delay)}
    self.observedTimers={};self.observedCounts={}
    self:OwnCapabilities(now);self:OwnTankDefenses(now);self:RefreshRemoteEstimates(now);self:SendCapabilities(now);self:SendTankDefenses(now)
    local started
    if self.db.automatic and not self.manualStopped and self:IsCoordinator() then
        if not raid or not raid.navigationOnly then started=self:BeginAutomatic(tostring(mod.id),mode,now-math.max(0,delay),time()) end
    else started=self:StartPull(tostring(mod.id),mode,now-math.max(0,delay),time()) end
    if started then
        self:ReadLockouts(now)
        if self:IsCoordinator() then self:Allocate(self.tasks,now);self:PlanChanged() end
    end
end
function M:AttachDBM()
    if self.dbmAttached or not DBM or not DBM.RegisterCallback then return end;self.dbmAttached=true
    DBM:RegisterCallback("DBM_Pull",function(_,mod,delay)
        if not M.db or not M.db.enabled then return end
        if not M:CanObservePull(GetTime()-math.max(0,tonumber(delay) or 0)) then return end
        local boss=M:NavigationDBMBoss(mod)
        local zone,mode=M:DetectedNavigationRaid()
        if zone and mod.addon and mod.addon.modId and mod.addon.modId~=(M.navigationRaids[zone].pack or zone) then return end
        if zone and M.navigationRaids[zone].kind=="party" then
            if not boss then return end
            M.assignmentTimersPaused=nil;M.encounterTimersEnded=nil
            if M.panelTest or M.raidSetup then M:StopPanelTest() end
            M.navigationObserved={boss=boss,mode=mode,started=GetTime()-math.max(0,tonumber(delay) or 0),navigationOnly=true}
            M.observedEncounter=M.navigationObserved
            M:StartGroupCombat(GetTime())
            M:PrepareDungeonCalls(M.navigationObserved)
            M.bossPanelSignature=nil;if M.bossFrame then M:UpdateBossPanel() end
            return
        end
        M.navigationObserved=boss and {boss=boss,mode=mode}
        M:BeginDBM(mod,delay)
        M:StartGroupCombat(GetTime())
        M.bossPanelSignature=nil;if M.bossFrame then M:UpdateBossPanel() end
    end)
    DBM:RegisterCallback("DBM_SetStage",function(_,mod,id,stage)
        if M.observedEncounter and M.observedEncounter.boss==tostring(id) then M.observedEncounter.stage=stage end
        if M.active and M.active.boss==tostring(id) then M.active.stage=stage;M.nextSupport=0;M:StartBurstTasks(GetTime(),stage);M:StartMovementTasks(GetTime(),stage) end
    end)
    -- The local fallback reads observedEncounter.stage through the shared mana gate.
    local function finish(result,mod)
        -- A dead observer can still watch living members fight.
        local dead=UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
        if result=="WIPE" and (dead==true or dead==1) and M:GroupStillFighting() and not M:GroupAllDead() then
            M:ReconcileLocalWipe(GetTime());return
        end
        local zone=M:DetectedNavigationRaid()
        if zone and mod.addon and mod.addon.modId and mod.addon.modId~=(M.navigationRaids[zone].pack or zone) then return end
        local boss=M:NavigationDBMBoss(mod)
        if M.observedEncounter and M.observedEncounter.navigationOnly and M.observedEncounter.boss~=boss then return end
        local matched=M.active and M.active.boss==tostring(mod.id) or M.observedEncounter and M.observedEncounter.boss==tostring(mod.id) or M.navigationObserved and M.navigationObserved.boss==boss
        if matched then M:FinishObservedEncounter(result,boss or tostring(mod.id)) end
        M:CheckGroupCombat(GetTime())
        M:QueuePaladinRefresh()
        M.bossPanelSignature=nil;if M.bossFrame then M:UpdateBossPanel() end
    end
    DBM:RegisterCallback("DBM_Kill",function(_,mod) finish("KILL",mod) end)
    DBM:RegisterCallback("DBM_Wipe",function(_,mod) finish("WIPE",mod) end)
    local function timerStart(event,id,text,duration,icon,kind,spell,color,boss,keep,fade,name,guid,count)
        if M.ObserveToolTimer then M:ObserveToolTimer(id,duration,boss) end
        if M.RememberPrepot then M:RememberPrepot(id,tonumber(duration),boss,GetTime()) end
        if M.db and M.db.enabled then M:RememberEncounterTimer(id,tonumber(spell),tonumber(duration),GetTime(),tostring(boss),tonumber(count),kind) end
        if M.db and M.db.enabled and M.active then
            local source=event=="DBM_TimerBegin" and "begin" or "start"
            if not M:AutoTimer(id,tonumber(spell),tonumber(duration),GetTime(),tostring(boss),tonumber(count),source,kind) then M:TimerStart(id,tonumber(spell),tonumber(duration),GetTime(),tostring(boss),tonumber(count),source,kind) end
        end
    end
    DBM:RegisterCallback("DBM_TimerBegin",timerStart)
    DBM:RegisterCallback("DBM_TimerStart",timerStart)
    DBM:RegisterCallback("DBM_TimerUpdate",function(_,id,elapsed,total) M:RememberTimerChange("update",id,GetTime(),tonumber(elapsed),tonumber(total));if M.active then M:TimerUpdate(id,tonumber(elapsed),tonumber(total),GetTime()) end end)
    DBM:RegisterCallback("DBM_TimerStop",function(_,id) if M.ObserveToolTimer then M:ObserveToolTimer(id,nil,nil,true) end;if M.StopPrepot then M:StopPrepot(id) end;M:RememberTimerChange("stop",id,GetTime());if M.active then M:TimerStop(id,GetTime()) end end)
    DBM:RegisterCallback("DBM_TimerPause",function(_,id) M:RememberTimerChange("pause",id,GetTime());if M.active then M:TimerPause(id,GetTime()) end end)
    DBM:RegisterCallback("DBM_TimerResume",function(_,id) M:RememberTimerChange("resume",id,GetTime());if M.active then M:TimerResume(id,GetTime()) end end)
end
function M:Alert(t,nowCall)
    local key=nowCall and "alertNow" or "alertPre"
    local function record(reason) t[key]={at=GetTime(),result=reason} end
    if self.abilities[t.family] and self.abilities[t.family].selfOnly and self:Resolve(t.target)~=t.primary then record("wrong_self_target");return end
    if not self.db.enabled then record("disabled");return end
    if not self:WatchRaidCall(t.primary) then record("view_filter");return true,"view_filter" end
    if self.TaskTankGate and not self:TaskTankGate(t,GetTime()) then record("tank_gate");return end
    if self.abilities[t.family].transfer and t.primary==self.selfGUID then
        local recipient=self.roster[self:Resolve(t.target)];local caster=self.roster[self.selfGUID]
        if not recipient or recipient.dead or not recipient.online or not caster or caster.dead or not caster.online then record("recipient_unavailable");return end
        local start,duration,enabled=GetSpellCooldown(GetSpellInfo(self.abilities[t.family].cast))
        if enabled==0 or start and duration and duration>1.6 and start+duration>math.max(GetTime(),t.due or 0)+0.2 then record("spell_unavailable");return end
    end
    if self.active and self.groupHandoff and t.primary then
        local key=t.family.."|"..t.primary.."|"..t.target
        local previous=self.groupHandoff[key]
        if previous and GetTime()-previous<5 then record("already_shown");return true,"already_shown" end
    end
    if nowCall then self:StopTaskTimer(t) end
    local text=self:WarningText(t,nowCall,GetTime())
    local submitted,reason=self:ShowAlert(text,nowCall,{task=t,settings=self:NotificationSettings(t)})
    record(submitted and (reason or "dbm_submitted") or reason or "no_text")
    return submitted,reason
end
function M:HandleCombat(timestamp,event,source,sname,sflags,target,tname,tflags,spell,spellName,school,auraType,amount)
    if self.observedEncounter and self.observedEncounter.dungeonCalls then self:ObserveDungeonMechanic(event,source,target,spell,GetTime()) end
    if event=="UNIT_DIED" and self.db.enabled and self.ObserveDungeonDeath then self:ObserveDungeonDeath(target) end
    if event=="SPELL_CAST_SUCCESS" and self.ObserveConsumable then self:ObserveConsumable(event,source,spell,GetTime()) end
    if not self:LiveCooldownContext() then return end
    local engine=self.active and self or self.groupCombat or self
    if self.TranqEvent and self.active and (event=="UNIT_DIED" or event=="UNIT_DESTROYED" or
        event=="SPELL_AURA_APPLIED" or event=="SPELL_AURA_REFRESH" or event=="SPELL_AURA_REMOVED" or
        event=="SPELL_CAST_START" or event=="SPELL_CAST_SUCCESS" or event=="SPELL_MISSED" or
        event=="SPELL_DISPEL" or event=="SPELL_DISPEL_FAILED" or event=="SPELL_SUMMON") then
        self:TranqEvent(event,source,target,spell,auraType,GetTime())
    end
    engine:RecordTransferDamage(event,source,spell,school,auraType)
    -- SWING suffix starts with damage amount, not spellID. Keep DPS evidence,
    -- but never interpret a coincidentally matching damage number as a spell.
    if event=="SWING_DAMAGE" or event=="SWING_MISSED" then return end
    if self.db.enabled then self:AutoCombat(event,source,target,spell,amount,GetTime()) end
    -- Original 3.3.5a prefix: timestamp/event + source and destination GUID/name/flags.
    if not self.db.enabled or (not self.castFamilies[spell] and not self.auraFamilies[spell] and not self.lockoutSpells[spell] and not self.manaEnergize[spell]) then return end
    if source=="0x0000000000000000" then source=nil end
    engine:Observe({time=GetTime(),event=event,source=source,target=target,spell=spell,amount=(event=="SPELL_ENERGIZE" or event=="SPELL_PERIODIC_ENERGIZE") and auraType or nil,power=amount})
end
function M:StopPlan(reason)
    self:CancelPolicyTransfer()
    local coordinator=self:IsCoordinator();self.manualStopped=true;self:StopGroupCombat()
    if self.active then self:EndPull(reason,GetTime()) end
    self.armed=false;self.preview=nil;self.planDirty=false;self.outbox={};self.queuedCapabilities=nil;self.queuedDefenses=nil
    if coordinator then self.revision=self.revision+1;self:Queue(table.concat({"X",self.epoch,self.db.serial,self.revision},"|")) end
    self:Dirty()
end
function M:ArmSelected()
    self.db.automatic=true;self.manualStopped=nil;self:Print(self:Text("Automatic assignment enabled; encounter detection uses DBM.","Automatikus kiosztás bekapcsolva; az encountert a DBM ismeri fel."))
end
for _,event in ipairs({"ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA","UPDATE_INSTANCE_INFO","PLAYER_ROLES_ASSIGNED","LFG_ROLE_UPDATE","UNIT_FLAGS","UNIT_CONNECTION","READY_CHECK","READY_CHECK_CONFIRM","READY_CHECK_FINISHED","UNIT_AURA","ADDON_LOADED","PLAYER_ENTERING_WORLD","RAID_ROSTER_UPDATE","PARTY_MEMBERS_CHANGED","PLAYER_TALENT_UPDATE","SPELLS_CHANGED","ACTIVE_TALENT_GROUP_CHANGED","GLYPH_ADDED","GLYPH_REMOVED","GLYPH_UPDATED","COMBAT_LOG_EVENT_UNFILTERED","CHAT_MSG_ADDON","PLAYER_LOGOUT","PLAYER_TARGET_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST"}) do f:RegisterEvent(event) end
local modernRoster={GROUP_ROSTER_UPDATE=true,GROUP_JOINED=true,GROUP_FORMED=true,GROUP_LEFT=true}
for event in pairs(modernRoster)do pcall(f.RegisterEvent,f,event)end
f:SetScript("OnEvent",function(_,event,...)
    if modernRoster[event]then event="RAID_ROSTER_UPDATE"end
    if event=="ADDON_LOADED" then
        local addon=...
        if addon=="Mortoizes_RaidCooldowns" then
            MortoizesRaidCooldownsDB=MortoizesRaidCooldownsDB or {}
            local ok,why=M:Init(MortoizesRaidCooldownsDB);if not ok then M:Print(why);return end
            M.epoch=time();M.buffPlanDirty=true;M:UpdateRoster();M:OwnCapabilities(GetTime());M:OwnTankDefenses(GetTime());M:AttachDBM();M:AttachFails();M:AttachPaladinBridge()
            if M.UpdateDungeonZone then M:UpdateDungeonZone() end
            if M.SelectFirstInstanceBoss then M:SelectFirstInstanceBoss() end
            M:InstallOptions();if M.UpdateRaidToolsUI then M:UpdateRaidToolsUI() end
        elseif addon=="PallyPower" and M.db then M:AttachPaladinBridge();M:QueuePaladinRefresh(true)
        elseif addon=="DBM-Core" and M.db then M:AttachDBM();if M.AttachServiceDBM then M:AttachServiceDBM()end
        elseif addon=="Mortoizes_RaidFails" and M.db then M:AttachFails()
        elseif (addon=="ElvUI" or addon=="ElvUI_Options") and M.db then M:InstallOptions() end
        if M.db and addon=="ElvUI_GRM"and M.AttachPremadeGRM then M:AttachPremadeGRM()end
        if M.db and M.RefreshPremadeLoot then M:RefreshPremadeLoot(M.premadeSession)end
        if M.db and M.AttachRoleService and M:AttachRoleService() then M:RefreshGroupRoles() end
    elseif M.db then
        local rosterEvent=event=="RAID_ROSTER_UPDATE" or event=="PARTY_MEMBERS_CHANGED"
        -- A duplicate roster notification must not rebuild the ready-check table.
        -- Real roster changes are forwarded after UpdateRoster confirms them below.
        if M.ReadyBuffEvent and not rosterEvent then M:ReadyBuffEvent(event,...) end
        if event=="ZONE_CHANGED" or event=="ZONE_CHANGED_INDOORS" then M.locationPreview=nil;M:UpdatePersonalActions()
        elseif event=="UNIT_AURA" then M:PaladinBuffChanged(...)
        elseif event=="PLAYER_ROLES_ASSIGNED" or event=="LFG_ROLE_UPDATE" then M:UpdateRoster(true)
        elseif event=="PLAYER_TARGET_CHANGED" then
            if M:FollowTargetBoss() then M:UpdateBossPanel();M:UpdatePersonalActions();M:UpdateBuffWatch() else M:PaladinTarget() end
        elseif event=="PLAYER_REGEN_DISABLED" then
            if M.PanelPositionCombat then M:PanelPositionCombat() end
            if not M:CanObservePull() then M:ReconcileLocalWipe(GetTime());return end
            M.assignmentTimersPaused=nil;M.assignmentCombatQuiet=nil;M.encounterTimersEnded=nil
            M.groupPlayerInCombat=true;M:StartGroupCombat(GetTime())
        elseif event=="PLAYER_REGEN_ENABLED" then
            if M.PreparePremadeMT then M:PreparePremadeMT()end
            if M.pendingPaladinWindow then M.pendingPaladinWindow=nil;M:OpenPaladinWindow()end
        if M.pendingManagementPage then local page=M.pendingManagementPage;M.pendingManagementPage=nil;M:OpenManagement(page)end
            M.groupPlayerInCombat=nil
            M:ReconcileLocalWipe(GetTime())
            local ongoing=M.observedEncounter or M.navigationObserved or M.active or M:GroupStillFighting()
            if not ongoing then M:StopEncounterCountdowns() end
            if M.pendingOptionsPage then local page=M.pendingOptionsPage;M.pendingOptionsPage=nil;M:OpenOptions(page) end
            M:CheckGroupCombat(GetTime())
            M.potionUsedInCombat=nil;M.potionCombatWarned=nil; M:QueuePaladinRefresh();M:UpdatePersonalActions();M.buffPlanDirty=true;if M.UpdateBuffWatch then M:UpdateBuffWatch() end
        elseif event=="PLAYER_DEAD" or event=="PLAYER_ALIVE" or event=="PLAYER_UNGHOST" or event=="UNIT_FLAGS" then
            M:ReconcileLocalWipe(GetTime());M:CheckGroupCombat(GetTime())
        elseif event=="COMBAT_LOG_EVENT_UNFILTERED" then M:HandleCombatLogEvent(...)
        elseif event=="CHAT_MSG_ADDON" then
            local prefix,msg,channel,sender=...
            if prefix==M.configPrefix then M:ReceiveConfigMessage(msg,sender,channel,GetTime())
            elseif prefix=="PLPWR" and not M.ppHooked and (channel=="RAID" or channel=="PARTY" or channel=="BATTLEGROUND") then M:ReceivePaladinWire(prefix,msg,sender)
            elseif prefix=="MRCTest" and channel=="PARTY" then M:ReceivePanelTest(msg,sender)
            elseif prefix==M.prefix and channel=="PARTY" and M.rosterKind=="party" and type(msg)=="string" and msg:match("^[CD]|") then M:Receive(msg,sender,GetTime())
            elseif prefix==M.prefix and channel=="RAID" and M.rosterKind=="raid" then M:Receive(msg,sender,GetTime())
            elseif prefix=="MRCtools" then M:ReceiveToolEvent(msg,sender,channel)
            elseif prefix=="DBMv4-PT" then M:ObservePullReceipt(msg,sender,channel)
            elseif prefix=="MRCvis1" then M:ReceiveVisualPacket(msg,sender,channel)
            elseif prefix=="MRCroles" then M:ReceiveGroupRoles(msg,sender,channel)
            elseif prefix=="MRCParty" and channel=="PARTY" then M:ReceiveGroupCommand(msg,sender) end
        elseif event=="RAID_ROSTER_UPDATE" or event=="PARTY_MEMBERS_CHANGED" or event=="PLAYER_ENTERING_WORLD" or event=="ZONE_CHANGED_NEW_AREA" or event=="UPDATE_INSTANCE_INFO" then
            M:ReconcileLocalWipe(GetTime())
            local rosterEvent=event=="RAID_ROSTER_UPDATE" or event=="PARTY_MEMBERS_CHANGED"
            if rosterEvent and not M:UpdateRoster(true) then return end
            if rosterEvent and M.ReadyBuffEvent then M:ReadyBuffEvent(event,...) end
            M.locationPreview=nil
            if event=="ZONE_CHANGED_NEW_AREA" or event=="PLAYER_ENTERING_WORLD" then
                M:StopGroupCombat()
                M:StopEncounterCountdowns()
                M.groupPlayerInCombat=UnitAffectingCombat and UnitAffectingCombat("player")
                if M.groupPlayerInCombat then M.assignmentTimersPaused=nil end
            end
            if event=="PLAYER_ENTERING_WORLD" or event=="ZONE_CHANGED_NEW_AREA" then M:UpdateDungeonZone()
            elseif event=="UPDATE_INSTANCE_INFO" then M:UpdateDungeonZone(true) end
            if event=="PLAYER_ENTERING_WORLD" then M.observedEncounter=nil;M.ppScope=nil end
            if event=="PLAYER_ENTERING_WORLD" and M.active then for _,t in ipairs(M.tasks) do t.gap="WORLD_CHANGE" end;M:EndPull("WORLD_CHANGE",GetTime()) end
            if event=="PLAYER_ENTERING_WORLD" or event=="ZONE_CHANGED_NEW_AREA" then local detected=M:DetectedRaid();if detected then M.viewRaid=detected;M.raidSetup=nil;M.commandPreview=nil end end
            M.buffPlanDirty=true;if not rosterEvent then M:UpdateRoster() end;if M.NavigationRosterChanged then M:NavigationRosterChanged() end;M:OwnCapabilities(GetTime(),rosterEvent and "cached" or nil);M:OwnTankDefenses(GetTime());if M:LiveCooldownContext() then M:ReadLockouts(GetTime()) end
            if M.SelectFirstInstanceBoss then M:SelectFirstInstanceBoss() end
            M:UpdateBossPanel()
            if M.groupPlayerInCombat then M:StartGroupCombat(GetTime()) end
            if event=="PLAYER_ENTERING_WORLD" then M:PaladinTarget();if M:FollowTargetBoss() then M:UpdateBossPanel();M:UpdatePersonalActions() end end
        elseif event=="SPELLS_CHANGED" or event=="PLAYER_TALENT_UPDATE" or event=="ACTIVE_TALENT_GROUP_CHANGED" or event=="GLYPH_ADDED" or event=="GLYPH_REMOVED" or event=="GLYPH_UPDATED" then M.buffPlanDirty=true; M:OwnCapabilities(GetTime());M:OwnTankDefenses(GetTime());M:QueuePaladinRefresh(true)
        end
    end
end)
local panelPhases={"boss","soulstone","command","personal","buff","composition","summary"}
function M:UpdateBackgroundPanels(now)
    local phase=self.backgroundPanelPhase
    if not phase then
        if now<(self.nextCommandUpdate or 0) then return end
        self.nextCommandUpdate=now+1;phase=1
    end
    local started=self.performance and debugprofilestop and debugprofilestop()
    if phase==1 then
        if not self.raidSetup then local zone=self:UpdateDungeonZone(true);if zone then self.viewRaid=zone end;if self.SelectFirstInstanceBoss then self:SelectFirstInstanceBoss() end end
        self:UpdateBossPanel()
    elseif phase==2 then self:UpdateSoulstone(now)
    elseif phase==3 then self:UpdateCommandPanel()
    elseif phase==4 then self:UpdatePersonalActions()
    elseif phase==5 then self:UpdateBuffWatch()
    elseif phase==6 then self:UpdateCompositionPanel();self:StyleActivePanels()
    elseif phase==7 then self:UpdateBossSummary(now) end
    if started then self:RecordPerformance("panel:"..panelPhases[phase],debugprofilestop()-started) end
    self.backgroundPanelPhase=phase<#panelPhases and phase+1 or nil
end
local tick=0;local cap=0;local refresh=0;local health=0;local defense=0
f:SetScript("OnUpdate",function(_,dt)
    if not M.db then return end
    if M.outbox and #M.outbox>0 then M:Flush(GetTime()) end
    tick=tick+dt
    if tick<0.1 then return end
    dt=tick
    local now=GetTime()
    if M.MagicTick then M:MagicTick(now) end
    if M.RaidServicesTick then M:RaidServicesTick(now)end
    if M.pendingRaidToolsUI and ElvUI and ElvUI[1] and ElvUI[1].initialized then M:UpdateRaidToolsUI() end
    if M.GroupRoleTick then M:GroupRoleTick(now);M:FlushAux(now) end
    if M.RaidToolTick then M:RaidToolTick(now);M:ReadyBuffTick(now);M:PanelPositionTick();M:VisualJoinTick(now);if M.visualPlan then M.visualPlan:Tick(now) end end
    if M.ppPartyReportAt and now>=M.ppPartyReportAt then
        M.ppPartyReportAt=nil
        if M.rosterKind=="party" and not M.raidSetup then M:SendStandalonePaladinSelf() end
    end
    M:UpdateEncounterTest(now)
    M:UpdateTransferTest(now)
    if M.UpdatePotionPrompts and now>=(M.nextPotionCheck or 0) then M.nextPotionCheck=now+0.2;M:UpdatePotionPrompts(now) end
    if M.groupCombat and (M.active or M.raidSetup or not M.db.enabled or not M.db.automatic) then M:StopGroupCombat(M.active~=nil) end
    if M:LiveCooldownContext() then (M.groupCombat or M):RefreshOwnTransfers(now) end
    if M.dungeonZone and M.dungeonDifficulty==2 and M.rosterKind=="party" and M.db.enabled and not M.raidSetup and not M.observedEncounter and M:IsPolicyOwner() then M:RefreshGroupCapabilities(true) end
    if M.ppViewAt and now>=M.ppViewAt then M.ppViewAt=nil;if not M.raidSetup then M.ppViewDirty=true;M:Dirty() end end
    if M.PaladinAddonTick then M:PaladinAddonTick(now) end
    if M.ppPending or M.ppQueue or M.ppRequest and now>=(M.ppNextRequest or 0) then M:UpdatePaladins(now) end
    if M.ppSanctuaryAt and now>=M.ppSanctuaryAt and not M.ppQueue and not M.ppPending then
        M.ppSanctuaryAt=nil;M:RestoreTankSanctuary()
    end
    cap=cap+dt;refresh=refresh+dt;health=health+dt;defense=defense+dt
    if defense>=3 then defense=0;if M:LiveCooldownContext() then M:OwnTankDefenses(now);M:SendTankDefenses(now) end end
    if health>=1 then
        health=0;M:ReconcileEncounterEnd(now);M:CheckGroupCombat(now);if M:LiveCooldownContext() then for _,r in pairs(M.roster) do r.dead=UnitIsDeadOrGhost(r.unit) and true or false;r.online=UnitIsConnected(r.unit) and true or false end end
    end
    if cap>=8 then
        cap=0;M:RefreshRemoteEstimates(now);if M:LiveCooldownContext() then M:OwnCapabilities(now,"cached");M:SendCapabilities(now) end;if not M.inspectService then M:ReadInspectContext() end
        if M.active and M:IsCoordinator() then
            local before={};for i,t in ipairs(M.tasks) do before[i]=(t.primary or "")..":"..(t.backup or "") end
            M:Allocate(M.tasks,now)
            for i,t in ipairs(M.tasks) do if before[i]~=(t.primary or "")..":"..(t.backup or "") then M:PlanChanged();break end end
        end
    end
    if tick>=0.1 then
        tick=0
        M:FlushNotifications(now)
        M:UpdateAllSpokenCountdowns(now)
        M:UpdateNotificationPreview(now)
        if DBT and tonumber(DBT.numBars) and DBT.numBars>=12 then M:StopBuffCountdowns(nil,true) end
        if M.presentation then M:UpdatePresentation(now) end
        if not M.raidSetup and M.rosterKind~="solo" then M:UpdateConfigPresence(now);M:UpdatePolicySync(now) end
        if M.active then
            if M.db.enabled then M:UpdateAutoTasks(now);if M.UpdateCombatRes then M:UpdateCombatRes(now) end;M:UpdateSupport(now);M:UpdateTransfers(now);M:Tick(now) end
            M:RefreshCountdown(now)
        elseif M.groupCombat then M:UpdateGroupCombat(now) end
    end
    if refresh>=0.5 then
        refresh=0
        if M.planDirty then M:SharePlan(now) end
        if M.active or M.dirty then M:RefreshUI();M.dirty=false end
    end
    M:UpdateBackgroundPanels(now)
end)
function M:RecordPerformance(kind,elapsed)
    local p=self.performance;if not p or elapsed<0 then return end
    local row=p.rows[kind];if not row then row={count=0,total=0,max=0,slow=0};p.rows[kind]=row end
    row.count=row.count+1;row.total=row.total+elapsed;row.max=math.max(row.max,elapsed);if elapsed>=5 then row.slow=row.slow+1 end
end
function M:PerformanceCommand()
    local p=self.performance
    if not p then
        if not debugprofilestop then self:Print(__m("MRC perf: debugprofilestop unavailable."));return false end
        self.performance={started=GetTime(),rows={},queueHigh=#(self.outbox or {}),maxFrameGap=0,longFrames=0}
        self:Print(self:Text("MRC measurement started. Use /mrc perf again after 30-60 seconds to stop and report.","MRC mérés elindult. 30-60 mp után ismét /mrc perf: leállítás és eredmény."));return true
    end
    self.performance=nil;self.lastPerformance=p;p.elapsed=GetTime()-p.started
    self:Print(string.format(__m("MRC perf: %.1fs; local inclusive Lua time (ms)."),p.elapsed))
    for _,kind in ipairs({"frame","COMBAT_LOG_EVENT_UNFILTERED","CHAT_MSG_ADDON"}) do local row=p.rows[kind];if row then self:Print(string.format(__m("%s: n=%d total=%.1f max=%.2f >=5ms=%d"),kind,row.count,row.total,row.max,row.slow)) end end
    self:Print(string.format(__m("Frame gap (all addons/render): max=%.1fms >=100ms=%d; MRC queue peak=%d"),p.maxFrameGap,p.longFrames,p.queueHigh))
    local rows={};for kind,row in pairs(p.rows) do if kind:sub(1,6)=="panel:" then rows[#rows+1]={kind=kind,row=row} end end
    table.sort(rows,function(a,b) return a.row.total>b.row.total end)
    for i=1,math.min(4,#rows) do local r=rows[i];self:Print(string.format(__m("%s: n=%d total=%.1f max=%.2f"),r.kind,r.row.count,r.row.total,r.row.max)) end
    return true
end
-- Disabled by default; no profiler clock, logging or saved data until requested.
for _,script in ipairs({"OnUpdate","OnEvent"}) do
    local original=f:GetScript(script);local update=script=="OnUpdate"
    f:SetScript(script,function(frame,event,...)
        if not M.performance then return original(frame,event,...) end
        if update then
            local p=M.performance;local gap=event*1000
            p.maxFrameGap=math.max(p.maxFrameGap,gap);if gap>=100 then p.longFrames=p.longFrames+1 end
            p.queueHigh=math.max(p.queueHigh,#(M.outbox or {}))
        end
        local started=debugprofilestop();original(frame,event,...)
        M:RecordPerformance(update and "frame" or event,debugprofilestop()-started)
        if M.performance then M.performance.queueHigh=math.max(M.performance.queueHigh,#(M.outbox or {})) end
    end)
end
SLASH_MORTOIZESRAIDCOOLDOWNS1="/mrc"
SLASH_MORTOIZESRAIDCOOLDOWNS2="/raidcooldowns"
SlashCmdList.MORTOIZESRAIDCOOLDOWNS=function(msg)
    if not M.db then return end
    if msg=="hero" then
        if not M:StartBurstTasks(GetTime(),nil,true) then M:Print(M:Text("No new burst call: requires the coordinator, an active encounter and an unused enabled Heroism task.","Nincs új burst-hívás: vezető, aktív encounter és még nem előhívott, aktív Heroism-feladat szükséges.")) end
    elseif msg=="arm" then M:ArmSelected()
    elseif msg=="share" then M:SharePlan(GetTime())
    elseif msg=="test" then M:StartPresentation("demo")
    elseif msg=="move" then M:StartPresentation("move")
    elseif msg=="done" then M:StopPresentation()
    elseif msg=="pallypower"or msg=="pp"then M:OpenPaladinWindow()
    elseif msg=="menu"then M:ToggleLauncherMenu()
    elseif msg=="autoinvite"then M:OpenManagement("invites")
    elseif msg=="planner"then M:OpenManagement("premade")
    elseif msg=="comp" then M:ToggleComposition()
    elseif msg=="visual" then M:OpenVisualEditor()
    elseif msg=="premade"or msg=="invites"or msg=="operations"or msg=="panels"then M:OpenManagement(msg)
    elseif msg=="perf" then M:PerformanceCommand()
    elseif msg=="wrath aura"then M:SetWrathAuraPilot(true);M:Print(M:Text("Native aura session pilot enabled; current-workload acceptance is still required.","Natív aura próbamód bekapcsolva erre a sessionre; a teljes terhelés elfogadása még szükséges."))
    elseif msg=="wrath legacy"then M:SetWrathAuraPilot(false);M.wrathSolidColorPilot=nil;M.wrathChatPilot=nil;M:Print(M:Text("Legacy reads and transport restored.","Legacy olvasás és üzenetküldés visszaállítva."))
    elseif msg=="wrath color"then M.wrathSolidColorPilot=true;M:Print(M:Text("Native solid-color session pilot enabled.","Natív tömörszín-próbamód bekapcsolva erre a sessionre."))
    elseif msg=="wrath chat"then M.wrathChatPilot=true;M:Print(M:Text("Native addon-message session pilot enabled for the existing queue.","Natív addonüzenet-próbamód bekapcsolva a meglévő sorhoz erre a sessionre."))
    elseif msg=="sim" then M:OpenOptions("plan")
    elseif msg=="stop" then if M:IsCoordinator() then M:StopPlan("MANUAL") end
    elseif msg=="raid" then M.preview=nil;M:ShowUI(2)
    elseif msg=="hud raid" or msg=="hud mine" then M:OpenOptions("assignments")
    else M:OpenOptions(msg=="help" and "help" or "plan") end
end
