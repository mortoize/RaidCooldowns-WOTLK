local M=MortoizesRaidCooldowns
local rosterEvents={"RAID_ROSTER_UPDATE","PARTY_MEMBERS_CHANGED","PARTY_LEADER_CHANGED","PLAYER_ENTERING_WORLD"}
local clockDefaults={enabled=false,scale=1,fontSize=28,decimals=true,onlyCombat=false,keepLast=true}
local clockBounds={scale={.5,2},fontSize={12,48}}
local manaDefaults={enabled=true,scale=1,width=150,rowHeight=14,fontSize=12,columns=1,growth="down",columnGap=12,rowGap=1,showTitle=false,
    low=65,critical=30,warnings=true,onlyCombat=true,lowWarning=true,criticalWarning=true,lowSound=0,criticalSound=1}
local manaBounds={scale={.5,2},width={120,400},rowHeight={14,40},fontSize={9,24},columns={1,8},columnGap={0,40},rowGap={0,12},
    low={2,100},critical={1,99},lowSound={0,3},criticalSound={0,3}}
local manaGrowth={up=true,down=true,left=true,right=true}
local manaIntegers={"columns","low","critical","lowSound","criticalSound"}
local manaBooleans={"warnings","onlyCombat","lowWarning","criticalWarning"}
function M:CombatClockSettings()
    local d=self.db.combatClock;if type(d)~="table"then d={};self.db.combatClock=d end
    for k,v in pairs(clockDefaults)do if d[k]==nil then d[k]=v end end
    for k,b in pairs(clockBounds)do if not self:Finite(d[k])then d[k]=b[1]end;d[k]=math.max(b[1],math.min(b[2],d[k]))end
    return d
end
function M:HealerManaSettings()
    local d=self.db.healerMana;if type(d)~="table"then d={};self.db.healerMana=d end
    if not d.listLayoutVersion then
        -- Old panel dimensions described bars/support text, not this compact list.
        d.width=manaDefaults.width;d.rowHeight=manaDefaults.rowHeight;d.listLayoutVersion=1
    end
    for k,v in pairs(manaDefaults)do if d[k]==nil then d[k]=v end end
    for k,b in pairs(manaBounds)do if not self:Finite(d[k])then d[k]=manaDefaults[k]or b[1]end;d[k]=math.max(b[1],math.min(b[2],d[k]))end
    for _,k in ipairs(manaIntegers)do d[k]=math.floor(d[k])end
    d.critical=math.min(d.critical,d.low-1)
    for _,k in ipairs(manaBooleans)do if type(d[k])~="boolean"then d[k]=manaDefaults[k]end end
    if not manaGrowth[d.growth]then d.growth="down"end
    return d
end
function M:SetHealerManaThreshold(key,value)
    if (key~="low"and key~="critical")or not self:Finite(value)then return false end
    local d=self:HealerManaSettings();local bounds=manaBounds[key];value=math.floor(math.max(bounds[1],math.min(bounds[2],value)))
    d[key]=value
    if key=="low"then d.critical=math.min(d.critical,value-1)else d.low=math.max(d.low,value+1)end
    self.healerManaWarnings=nil;self.nextHealerRender=0;return true
end
function M:InitRaidServices()
    self.autoInviteEnabled=false;self.premadeSession=nil;self.raidOperation=nil;self.inviteQueue={};self.invitePending={};self.inviteMembers=nil;self.inviteRaidSources=nil;self.inviteNeedRaid=nil;self.inviteConverting=nil
    self:CombatClockSettings();self:HealerManaSettings();self.healerManaWarnings=nil;self.healerManaWarningAt=nil
    if not self.raidServiceFrame then
        local f=CreateFrame("Frame");self.raidServiceFrame=f
        f:SetScript("OnEvent",function(_,event,...)M:RaidServiceEvent(event,...)end)
    end
    self:AttachServiceDBM();self:UpdateRaidServiceEvents()
end
function M:UpdateRaidServiceEvents()
    local f=self.raidServiceFrame;if not f or not self.db then return end;f:UnregisterAllEvents();if not self.db.enabled then return end
    local clock=self:CombatClockSettings().enabled;local mana=self:HealerManaSettings().enabled
    local inv=self.autoInviteEnabled or self.premadeSession or self.raidOperation or #(self.inviteQueue or {})>0 or next(self.invitePending or {})
    if clock or mana or inv then for _,e in ipairs(rosterEvents)do f:RegisterEvent(e)end end
    if clock then for _,e in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED"})do f:RegisterEvent(e)end end
    if clock or mana then f:RegisterEvent("ZONE_CHANGED_NEW_AREA")end
    if mana then for _,e in ipairs({"UNIT_MANA","UNIT_MAXMANA","UNIT_CONNECTION","UNIT_HEALTH","PLAYER_ROLES_ASSIGNED"})do f:RegisterEvent(e)end end
    self.registeredServiceInvites=inv and true or false
    if inv then f:RegisterEvent("CHAT_MSG_SYSTEM");f:RegisterEvent("GUILD_ROSTER_UPDATE");f:RegisterEvent("FRIENDLIST_UPDATE");f:RegisterEvent("PLAYER_LOGOUT")end
    if self.autoInviteEnabled then f:RegisterEvent("CHAT_MSG_GUILD");if not self.whisperProvider then f:RegisterEvent("CHAT_MSG_WHISPER")end end
end
function M:RaidServiceEvent(event,...)
    if not self.db then return end
    if event=="CHAT_MSG_GUILD"or event=="CHAT_MSG_WHISPER"then local msg,name=...;if event~="CHAT_MSG_WHISPER"or not self.whisperProvider then self:HandleInviteChat(event=="CHAT_MSG_GUILD"and "GUILD"or "WHISPER",msg,name)end
    elseif event=="GUILD_ROSTER_UPDATE"then
        self:RefreshInviteGuild(true);self:InvalidatePremadeCandidates();self:UpdatePremadeInvitations()
    elseif event=="CHAT_MSG_SYSTEM"then self:InviteSystemMessage(...)
    elseif event=="FRIENDLIST_UPDATE"then self.inviteFriends=nil
    elseif event=="PLAYER_LOGOUT"then self:SetAutoInvite(false);self:StopPremade();self:StopRaidOperation()
    elseif event=="PLAYER_ENTERING_WORLD"then
        self:EndCombatClock(GetTime(),true);self.combatClockState=nil;self:SetAutoInvite(false);self:StopPremade();self:StopRaidOperation();self.healerRosterSignature=nil;self.healerManaWarnings=nil
    elseif event=="ZONE_CHANGED_NEW_AREA"then self:EndCombatClock(GetTime(),true);self.combatClockState=nil;self.healerManaWarnings=nil
    elseif event=="PLAYER_REGEN_DISABLED"then self:ObserveCombatClock(GetTime(),true)
    elseif event=="PLAYER_REGEN_ENABLED"then self.nextClockObserve=0
    elseif event:match("^UNIT_")then
        local unit=...;self.healerDirty=self.healerDirty or {};self.healerDirty[unit]=true
    else
        self.inviteMembers=nil;self.healerRosterSignature=nil;self.nextClockObserve=0
        if self.premadeSession then self.premadeSession.groupRosterDirty=true;self:UpdatePremadeInvitations()end
    end
end
function M:AttachServiceDBM()
    if self.serviceDBM or not DBM or not DBM.RegisterCallback then return end;self.serviceDBM=true
    DBM:RegisterCallback("DBM_Pull",function(_,mod,delay)
        if M.db and M:CombatClockSettings().enabled and not M.raidSetup then M:BeginCombatClock(GetTime()-math.max(0,tonumber(delay)or 0),tostring(mod.id))end
    end)
    local function finish(_,mod)
        local s=M.combatClockState;if s and s.boss==tostring(mod.id)then M:EndCombatClock(GetTime(),true)end
    end
    DBM:RegisterCallback("DBM_Kill",finish);DBM:RegisterCallback("DBM_Wipe",finish)
end
function M:BeginCombatClock(now,boss)
    if not self.db.enabled or not self:CombatClockSettings().enabled then return end
    local s=self.combatClockState or {elapsed=0};self.combatClockState=s
    if s.running then
        if boss and not s.boss then s.boss=boss;s.start=math.min(s.start,now)end
        return
    end
    if boss or s.forceNew or not s.ended or now-s.ended>3 then s.elapsed=0 end
    s.running=true;s.start=now;s.boss=boss;s.forceNew=nil;s.quietUntil=nil
end
function M:EndCombatClock(now,final)
    local s=self.combatClockState;if not s then return end
    if s.running then s.elapsed=(s.elapsed or 0)+math.max(0,now-s.start);s.running=false;s.ended=now end
    if final then s.boss=nil;s.forceNew=true;s.quietUntil=now+1 end
end
function M:NearbyCombat()
    if UnitAffectingCombat and UnitAffectingCombat("player")then return true end
    if not UnitAffectingCombat then return false end
    for _,r in pairs(self.roster)do if r.unit and r.online and UnitAffectingCombat(r.unit)then
        local near,checked;if UnitInRange then near,checked=UnitInRange(r.unit)end
        if not checked or near then return true end
    end end
    return false
end
function M:ObserveCombatClock(now,active)
    local d=self:CombatClockSettings();if not d.enabled or self.raidSetup then return end
    local s=self.combatClockState
    if s and s.quietUntil and now<s.quietUntil then return end
    if active==nil then active=self:NearbyCombat()end
    if s and s.boss then
        if active then s.noCombatAt=nil else s.noCombatAt=s.noCombatAt or now end
        if not s.noCombatAt or now-s.noCombatAt<5 then active=true else s.boss=nil end
    end
    if active then self:BeginCombatClock(now)else self:EndCombatClock(now)end
end
function M:ResetCombatClock()
    if InCombatLockdown()or self.combatClockState and self.combatClockState.running then return false end
    self.combatClockState=nil;self:UpdateCombatClock(GetTime());return true
end
function M:RaidServicesTick(now)
    if not self.db then return end
    self:WorkspaceTick()
    if self.servicesEnabled~=self.db.enabled then self.servicesEnabled=self.db.enabled;self:UpdateRaidServiceEvents()end
    if not self.db.enabled then
        if self.healerManaFrame then self.healerManaFrame:Hide()end;if self.combatTimeFrame then self.combatTimeFrame:Hide()end
        self.healerManaWarnings=nil
        if self.autoInviteEnabled then self:SetAutoInvite(false)end;if self.premadeSession then self:StopPremade()end
        if self.raidOperation then self:StopRaidOperation()end
        return
    end
    local E=ElvUI and ElvUI[1];local ready=not E or not E.CreateMover or E.initialized
    if ready and self.db.combatClock and self.db.combatClock.enabled then
        if now>=(self.nextClockObserve or 0)then self.nextClockObserve=now+1;self:ObserveCombatClock(now)end
        self:UpdateCombatClock(now)
    elseif self.combatTimeFrame then self.combatTimeFrame:Hide()end
    if ready and self.db.healerMana and self.db.healerMana.enabled then self:UpdateHealerMana(now)else self.healerManaWarnings=nil;if self.healerManaFrame then self.healerManaFrame:Hide()end end
    self:InvitationTick(now);self:RaidOperationTick(now)
    local inv=self.autoInviteEnabled or self.premadeSession or self.raidOperation or #(self.inviteQueue or {})>0 or next(self.invitePending or {})
    if (inv and true or false)~=self.registeredServiceInvites then self:UpdateRaidServiceEvents()end
    if self.UpdateManagementStatus then self:UpdateManagementStatus(now)end
end
