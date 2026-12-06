local M=MortoizesRaidCooldowns
-- Editing authority is distinct from the raid's automatic coordinator.
function M:PaladinEditor(guid)
    if not guid then return false end
    if GetNumRaidMembers()>0 then return self:CommandOfficer(guid) end
    return self.roster[guid]~=nil
end
function M:CanControlPaladin(name)
    if not self:PaladinEditor(self.selfGUID) then return false end
    local guid=self:Resolve(name);local r=guid and self.roster[guid]
    if not r or r.class~="PALADIN" then return false end
    if GetNumRaidMembers()==0 then return true end
    local p=self:PaladinContext();return p and p:CanControl(name)
end
-- Presence belongs to the current group GUID, separately from talent/spell data.
function M:RefreshPaladinAddonRoster()
    self.ppAddonPresence=self.ppAddonPresence or {}
    local roster=self.authorityRoster or self.roster;local now=GetTime();local nextAt
    for guid in pairs(self.ppAddonPresence) do if not roster[guid] or roster[guid].class~="PALADIN" then self.ppAddonPresence[guid]=nil end end
    for guid,r in pairs(roster) do if r.class=="PALADIN" then
        local p=self.ppAddonPresence[guid]
        if not p then p={readyAt=math.max(now,self.ppNextRequest or 0)+5};self.ppAddonPresence[guid]=p end
        if not p.detected and guid~=self.selfGUID and p.readyAt>now then nextAt=math.min(nextAt or p.readyAt,p.readyAt) end
    end end
    self.ppAddonCheckAt=nextAt
end
function M:PaladinAddonState(guid,reported)
    if self.raidSetup then return "sample" end
    local p=self.ppAddonPresence and self.ppAddonPresence[guid]
    if guid==self.selfGUID or reported and PallyPower or p and p.detected or self.configPeers and self.configPeers[guid] then return "present" end
    if not p or GetTime()<p.readyAt then return "unknown" end
    return "missing"
end
function M:MarkPaladinAddon(guid)
    local r=guid and (self.roster[guid] or self.authorityRoster and self.authorityRoster[guid])
    if not r or r.class~="PALADIN" then return false end
    self.ppAddonPresence=self.ppAddonPresence or {}
    local p=self.ppAddonPresence[guid] or {readyAt=GetTime()+5};self.ppAddonPresence[guid]=p
    if p.detected then return false end
    p.detected=true
    self:QueuePaladinRefresh(false,true);self.ppViewDirty=true;self:Dirty();return true
end
function M:ObservePaladinAddonReport(guid,msg)
    local digits,assign=msg:match("^SELF ([0-9n]+)@([0-4n]+)$")
    if digits and (#digits==8 or #digits==12) and (#assign==10 or #assign==11) then return self:MarkPaladinAddon(guid) end
    digits=msg:match("^ASELF ([0-9a-fn]+)@[0-7n]$")
    if digits and #digits==14 then return self:MarkPaladinAddon(guid) end
    return false
end
function M:PaladinAddonTick(now)
    if self.raidSetup or not self.ppAddonCheckAt or now<self.ppAddonCheckAt then return end
    self:RefreshPaladinAddonRoster()
    self.ppViewDirty=true;self:Dirty()
end
function M:SendPaladinMessage(msg)
    if self.raidSetup then return end
    local channel=GetNumRaidMembers()>0 and "RAID" or GetNumPartyMembers and GetNumPartyMembers()>0 and "PARTY"
    if channel then
        local p=self:PaladinContext();p:SendMessage(msg)
    end
end
-- Private PLPWR adapter. Never creates/replaces the native PallyPower global.
function M:PaladinContext()
    if PallyPower then return PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys end
    if not self.ppStandalone then
        local p={commPrefix="PLPWR",ClassID={},Spells={},Auras={},opt={freeassign=false}}
        for c,id in pairs(self.ppClasses) do p.ClassID[id]=c end
        for i,id in ipairs(self.ppNormalSpells) do p.Spells[i]=GetSpellInfo(id) end
        for i,id in ipairs({465,7294,19746,19876,19888,19891,32223}) do p.Auras[i]=GetSpellInfo(id) end
        function p:CanControl() return M:PaladinEditor(M.selfGUID) end
        function p:CheckRaidLeader(name) return M:PaladinEditor(M:Resolve(name)) end
        function p:SendMessage(msg)
            local channel=GetNumRaidMembers()>0 and "RAID" or GetNumPartyMembers and GetNumPartyMembers()>0 and "PARTY"
            if not M.raidSetup and channel then SendAddonMessage("PLPWR",msg,channel) end
        end
        self.ppStandalone={api=p,greater={},normal={},auras={},providers={}}
    end
    local d=self.ppStandalone;return d.api,d.greater,d.normal,d.auras,d.providers
end
function M:ReceivePaladinWire(prefix,msg,sender)
    if prefix~="PLPWR" or self.raidSetup or type(msg)~="string" or #msg>240 then return false end
    -- Native PP validates raid traffic itself. In party MRC also accepts edits
    -- from ordinary members, including when native PP is installed locally.
    if PallyPower and (GetNumRaidMembers()>0 or msg=="REQ" or msg:match("^SELF ") or msg:match("^ASELF ")) then self:PaladinReceive(prefix,msg,sender);return end
    local guid=self:Resolve(sender);local member=guid and (self.roster[guid] or self.authorityRoster and self.authorityRoster[guid])
    if not member or sender==UnitName("player") then return false end
    local p,g,n,a,providers=self:PaladinContext()
    self.ppWireRate=self.ppWireRate or {};local rate=self.ppWireRate[guid];local now=GetTime()
    if not rate or now-rate.at>=1 then rate={at=now,n=0};self.ppWireRate[guid]=rate end
    rate.n=rate.n+1;if rate.n>30 then return false end
    if msg=="REQ" then
        if now>=(self.ppSelfAt or 0) then
            self.ppSelfAt=now+15
            if GetNumRaidMembers()>0 then self:SendStandalonePaladinSelf()
            else self.ppPartyReportAt=self.ppPartyReportAt or now+0.25 end
        end
        return true
    end
    local digits,assign=msg:match("^SELF ([0-9n]+)@([0-4n]+)$")
    if digits then
        if member.class~="PALADIN" or (#digits~=8 and #digits~=12) or #assign>11 or #assign<10 then return false end
        local data={};for i=1,4 do local rank=tonumber(digits:sub(i*2-1,i*2-1));if rank then data[i]={rank=rank,talent=tonumber(digits:sub(i*2,i*2)) or 0} end end
        data.AuraInfo=providers[sender] and providers[sender].AuraInfo
        providers[sender]=data;g[sender]={};n[sender]={}
        for i=1,10 do g[sender][i]=tonumber(assign:sub(i,i)) or 0 end
        self:MarkPaladinAddon(guid)
        self:QueuePaladinRefresh(false,true);self.ppViewDirty=true;self:Dirty();return true
    end
    digits,assign=msg:match("^ASELF ([0-9a-fn]+)@([0-7n])$")
    if digits then
        if member.class~="PALADIN" or #digits~=14 then return false end
        providers[sender]=providers[sender] or {};local data={}
        for i=1,7 do local rank=tonumber(digits:sub(i*2-1,i*2-1),16);if rank then data[i]={rank=rank,talent=tonumber(digits:sub(i*2,i*2),16) or 0} end end
        providers[sender].AuraInfo=data;a[sender]=tonumber(assign) or 0;self:MarkPaladinAddon(guid);self:QueuePaladinRefresh(false,true);return true
    end
    if not self:PaladinAcceptedEdit(msg,sender) then return false end
    local own=UnitName("player")
    local ownNormal=false
    local who,cls,value=msg:match("^ASSIGN (%S+) (%d+) (%d+)$")
    if who then cls=tonumber(cls);g[who]=g[who] or {};g[who][cls]=tonumber(value)
    elseif msg:sub(1,8)=="NASSIGN " then
        for piece in (msg:sub(9).."@"):gmatch("(.-)@") do
            local target
            who,cls,target,value=piece:match("^(%S+) (%d+) (%S+) (%d+)$")
            cls=tonumber(cls);value=tonumber(value)
            n[who]=n[who] or {};n[who][cls]=n[who][cls] or {}
            n[who][cls][target]=value~=0 and value or nil
            if who==own then ownNormal=true end
        end
    elseif msg:sub(1,8)=="MASSIGN " then who,value=msg:match("^MASSIGN (%S+) (%d+)$");g[who]=g[who] or {};for i=1,10 do g[who][i]=tonumber(value) end
    elseif msg:sub(1,8)=="AASSIGN " then who,value=msg:match("^AASSIGN (%S+) (%d+)$");a[who]=tonumber(value)
    elseif msg=="CLEAR" then for k in pairs(g) do g[k]={} end;for k in pairs(n) do n[k]={} end;for k in pairs(a) do a[k]=0 end
    else return false end
    -- A concurrent REQ can already have put an older SELF report in flight.
    -- Publish the provider's final state after the incoming party edits settle.
    if (who==own or ownNormal or msg=="CLEAR") and not PallyPower and GetNumRaidMembers()==0 and select(2,UnitClass("player"))=="PALADIN" then
        self.ppPartyReportAt=self.ppPartyReportAt or now+0.25
    end
    self:PaladinReceive(prefix,msg,sender);self.buffPlanDirty=true;self.ppViewDirty=true;self:Dirty();return true
end
function M:SendStandalonePaladinSelf()
    if PallyPower or self.raidSetup or select(2,UnitClass("player"))~="PALADIN" then return end
    local p,g,n,a,providers=self:PaladinContext();local name=UnitName("player");local learned=self:LearnedPaladinSpells()
    local numbers={};local data={}
    for i=1,6 do local c=i<=4 and self:LocalPaladinBlessing(i,learned)
        if c then data[i]=c;numbers[i]=math.min(9,c.rank)..math.min(9,c.talent) else numbers[i]="nn" end
    end
    g[name]=g[name] or {};n[name]=n[name] or {};local assign={};for c=1,10 do assign[c]=g[name][c] or 0 end
    p:SendMessage("SELF "..table.concat(numbers).."@"..table.concat(assign))
    data.AuraInfo={};numbers={}
    for i in ipairs(p.Auras) do local c=self:LocalPaladinAura(i,learned);if c then data.AuraInfo[i]=c;numbers[i]=string.format("%x%x",math.min(15,c.rank),math.min(15,c.talent)) else numbers[i]="nn" end end
    providers[name]=data;p:SendMessage("ASELF "..table.concat(numbers).."@"..(a[name] or 0))
    -- The native SELF receiver clears the sender's per-player exceptions.
    -- In a party, replay the current recipients as native NASSIGN records.
    if GetNumRaidMembers()==0 and GetNumPartyMembers and GetNumPartyMembers()>0 then
        for _,member in pairs(self.roster) do
            local cid=self.ppClasses[member.class]
            local row=n[name][cid]
            local value=row and row[member.name]
            if value and value>0 then
                p:SendMessage(table.concat({"NASSIGN",name,cid,member.name,value}," "))
            end
        end
    end
end
