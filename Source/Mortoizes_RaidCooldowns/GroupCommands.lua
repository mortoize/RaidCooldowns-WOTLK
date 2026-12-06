local M=MortoizesRaidCooldowns
local targeted={REBIRTH=true,SOULSTONE=true,HYST=true,MD=true,TOT=true,PS=true,HOSAC=true,GS=true,HOP=true,HOF=true,INN=true,LOH=true,ES=true}
function M:SmallGroupCommands()
    if not self.db or not self.db.enabled or self.raidSetup or GetNumRaidMembers()>0 then return false end
    local d=self.db.commandPanel;if not d then return false end
    if GetNumPartyMembers and GetNumPartyMembers()>0 then return d.party end
    return d.solo
end
function M:RefreshGroupCapabilities(forAssignments)
    -- The panel and the heroic party planner share the same bounded query.
    if not (forAssignments or self:SmallGroupCommands()) or not GetNumPartyMembers or GetNumPartyMembers()==0 then return end
    local now=GetTime();if now<(self.nextGroupQuery or 0) then return end
    if forAssignments then self:OwnCapabilities(now,"cached") end
    self.nextGroupQuery=now+8;self.groupCounter=(self.groupCounter or 0)+1
    self.groupQuery=tostring(self.epoch)..":"..self.groupCounter;self.groupQueryAt=now
    SendAddonMessage("MRCParty","Q|"..self.groupQuery,"PARTY")
end
function M:ReceiveGroupCommand(msg,sender)
    if not self.db or not self.db.enabled or self.raidSetup or GetNumRaidMembers()>0 or not GetNumPartyMembers or GetNumPartyMembers()==0 or type(msg)~="string" or #msg>255 then return false end
    local guid;for g,r in pairs(self.roster) do if r.name==sender then guid=g end end
    if not guid or guid==self.selfGUID then return false end
    local a={};for part in (msg.."|"):gmatch("(.-)|") do a[#a+1]=part end
    local now=GetTime();self.groupPeers=self.groupPeers or {}
    if a[1]=="Q" and #a==2 and a[2]:match("^%d+:%d+$") then
        local prev=self.groupPeers[guid];if prev and now-prev.at<4 then return false end
        self.groupPeers[guid]={nonce=a[2],at=now,seq=0}
        self:OwnCapabilities(now,"cached")
        self:SendPanelCapabilities("MRCParty","C|"..a[2].."|","PARTY",now)
        return true
    elseif a[1]=="C" and #a==3 and a[2]==self.groupQuery and now-(self.groupQueryAt or 0)<=25 then
        return self:ReadPanelCapabilities(guid,a[3],now,"party")
    elseif a[1]=="M" and #a==6 then
        local peer=self.groupPeers[guid];local seq=tonumber(a[3])
        if not peer or peer.nonce~=a[2] or now-peer.at>25 or not seq or seq%1~=0 or seq<=peer.seq or seq>1e9 then return false end
        if guid~=self.leaderGUID then return false end
        peer.seq=seq
        return self:ShowGroupCommand(a[4],a[6],a[5])
    end
    return false
end
function M:ShowGroupCommand(family,target,caster)
    local now=GetTime()
    if not self.db or not self.db.enabled or self.raidSetup or GetNumRaidMembers()>0 then return false end
    if (not GetNumPartyMembers or GetNumPartyMembers()==0) and not self:SmallGroupCommands() then return false end
    local ability=self.abilities[family];if not ability then return false end
    caster=caster or self.selfGUID
    local member=self.roster[caster]
    if not self:WatchRaidCall(caster) or not member or not member.online or not self:AbilityClassAllowed(ability,member.class) then return false end
    if caster==self.selfGUID then
        self:OwnCapabilities(now,true)
        if not self:CommandReady(caster,family) then return false end
    end
    self:ReadLockouts(now)
    if targeted[family] then
        local r=self.roster[target]
        if not r or not r.unit or not UnitIsConnected(r.unit) then return false end
        if family=="HYST" and not self:IsHysteriaTarget(r,true) then return false end
        if ability.resurrect and not UnitIsDeadOrGhost(r.unit) or not ability.resurrect and UnitIsDeadOrGhost(r.unit) then return false end
        if (family=="HOSAC" or ability.transfer and not ability.allowSelf) and target==caster then return false end
    elseif ability.enemyTarget then if not self:CommandEnemyTarget(target) then return false end
    elseif ability.mana and ability.selfOnly then if target~=caster then return false end
    elseif target~="raid" then return false end
    if self:TargetLocked({family=family,target=target},now) then return false end
    local label=self.warningNames[family] or self:FamilyName(family)
    if ability.enemyTarget then local _,name=self:CommandEnemyTarget(target);label=label.." on "..name end
    if targeted[family] then label=label.." on "..self.roster[target].name end
    return self:ShowAlert(self:RaidCallLabel(caster,label).." - use now!",true,{settings=self:NotificationSettings({family=family,primary=caster,predictive=false})})
end
function M:SendGroupCommand(family,caster)
    local now=GetTime();if not self:SmallGroupCommands() then return false end
    if not self:CanRequestPanelAbility() then return false end
    self:OwnCapabilities(now,true);self:ReadLockouts(now)
    if not self:CommandReady(caster,family) then return false end
    local target=self.abilities[family].mana and self.abilities[family].selfOnly and caster or "raid"
    if self.abilities[family].enemyTarget then target=self:CommandEnemyTarget();if not target then return false end end
    if targeted[family] then
        target=UnitGUID("target")
        if family=="INN" then local assigned=self:InnervateTargetSetting(caster,self.roster,1);if assigned and assigned~="" then target=self:Resolve(assigned) end end
        if not target and (not GetNumPartyMembers or GetNumPartyMembers()==0) then target=self.selfGUID end
        if family=="HYST" and target and self.roster[target] and not self:IsHysteriaTarget(self.roster[target],true) then return false end
        if not target or not self.roster[target] or (self.abilities[family].resurrect and not self.roster[target].dead or not self.abilities[family].resurrect and self.roster[target].dead) or not self.roster[target].online or (family=="HOSAC" or self.abilities[family].transfer and not self.abilities[family].allowSelf) and target==caster then return false end
    end
    if self:TargetLocked({family=family,target=target},now) then return false end
    if caster~=self.selfGUID and (not self.groupQuery or now-(self.groupQueryAt or 0)>25) then return false end
    if not self:ManualRequestGate(family,caster,target,now) then return false end
    if caster==self.selfGUID then
        if not self:ShowGroupCommand(family,target,caster) then return false end
        if not self.groupQuery or now-(self.groupQueryAt or 0)>25 then return true end
    end
    if not self.groupQuery or now-(self.groupQueryAt or 0)>25 then return false end
    self.groupSequence=(self.groupSequence or 0)+1;self.nextManualSend=now+0.8
    if caster~=self.selfGUID then self:ShowGroupCommand(family,target,caster) end
    SendAddonMessage("MRCParty",table.concat({"M",self.groupQuery,self.groupSequence,family,caster,target},"|"),"PARTY")
    return true
end
