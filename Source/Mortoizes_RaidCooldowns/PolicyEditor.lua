local M = MortoizesRaidCooldowns
M.configPrefix = "MRCcfg1"

local fields = {"raidBindings","raidExclusions","raidOrders","raidDisabled","raidTargets",
    "raidTransferTargets","raidTricksTargets","raidPullTargets","raidManaTargets","raidThresholds","raidBurst","raidBurstDelay"}
local codes = {raidDisabled="D",raidTargets="V",raidTransferTargets="W",raidThresholds="H",
    raidBurst="Z",raidBurstDelay="N"}
M.policyFieldCodes = codes

local function channel(m)
    return m.rosterKind=="party" and "PARTY" or m.rosterKind=="raid" and "RAID" or nil
end

function M:PolicyOwner()
    if self.rosterKind=="party" then return self.configOwner end
    return self.configOwner or self.leaderGUID
end

function M:IsPolicyOwner()
    return self.selfGUID~=nil and self.selfGUID==self:PolicyOwner()
end

function M:PolicyStore()
    if self:IsPolicyOwner() then return self.sessionAssignments or self.db end
    local p=self.remotePolicy
    return p and p.guid==self:PolicyOwner() and p or self.db
end

local function sessionCopy(m, source)
    local copy={}
    for _,field in ipairs(fields) do copy[field]=m:Copy(source[field] or {}) end
    return copy
end

function M:WritePolicyCell(field, key, rule, value, changedMember)
    local function write(store)
        store[field]=store[field] or {}
        store[field][key]=store[field][key] or {}
        if changedMember then
            local members=store[field][key][rule] or {}
            members[changedMember]=value[changedMember]
            store[field][key][rule]=members
        else
            store[field][key][rule]=self:Copy(value)
        end
    end
    if self.raidSetup then write(self.raidSetup);return end
    if not self.receivingEdit then write(self.db) end
    if self.sessionAssignments then write(self.sessionAssignments) end
    self.policyFloor=(self.policyRevision or 0)+1
    self:MarkPolicyDirty()
end

function M:ConfigEditor(guid)
    local r=guid and (self.roster[guid] or self.authorityRoster and self.authorityRoster[guid])
    if not r or not r.online then return false end
    if self.rosterKind=="raid" then return self:CommandOfficer(guid) end
    return self.rosterKind=="party" or guid==self.selfGUID
end

local function dirty(m)
    m.planViewDirty=true;m.inlineCache=nil;m.nextSoulstone=nil;m.buffPlanDirty=true;m:Dirty()
end

local function endRequest(m, status)
    m.configPending=nil;m.configEditStatus=status;dirty(m)
end

function M:ResetConfigSession()
    self:CancelPolicyTransfer()
    self.configGeneration=(self.configGeneration or 0)+1
    self.configJoined=time()
    self.configToken=self.selfGUID and table.concat({self.epoch,self.db.serial,self.configGeneration,self.selfGUID},":")
    self.configPeers={};self.configOwner=nil;self.configOwnerToken=nil
    self.legacyLeaderUntil=nil;self.configRates={}
    self.configHelloAt=0;self.configElectionAt=GetTime()+1
    self.configPending=nil;self.configEditStatus=nil
    self.publishedDungeonPlan=nil
    self.sessionAssignments=nil;self.policyFloor=(self.policyRevision or 0)+1
    self:InvalidatePolicyInput()
end

function M:ConfigRosterUpdated()
    local name,kind,mode=GetInstanceInfo()
    local ids={}
    for guid,r in pairs(self.authorityRoster) do
        ids[#ids+1]=table.concat({guid,r.rank or 0,r.subgroup or 0,r.online and 1 or 0},":")
    end
    table.sort(ids)
    local key=table.concat({name or "",kind or "",mode or 0,self.leaderGUID or "",table.concat(ids,",")},"|")
    if key==self.configRosterKey then return end
    self.configRosterKey=key;self.configHelloAt=0;self.configSweepAt=0
    self.policyIncoming=nil;self:CancelPolicyTransfer();self.nextPolicyRequest=0
    self.policyFloor=(self.policyRevision or 0)+1;self:MarkPolicyDirty()
    for i=#(self.outbox or {}),1,-1 do
        local msg=self.outbox[i]
        if type(msg)=="string" and (msg=="Q" or msg:match("^[PJKY]|")) then table.remove(self.outbox,i) end
    end
end

local function advertised(m,guid)
    if guid and guid==m.selfGUID then return m.configToken end
    local peer=guid and m.configPeers and m.configPeers[guid]
    return peer and peer.token
end

function M:SelectConfigOwner(now)
    local owner=self.leaderGUID
    if self.rosterKind=="party" or self.rosterKind=="raid" and not advertised(self,owner) and now>=(self.configElectionAt or 0)+5 and now>(self.legacyLeaderUntil or 0) then
        if now<(self.configElectionAt or 0) then return end
        -- Oldest group session first; the party leader wins equal join times.
        owner=self:ConfigEditor(self.selfGUID) and self.selfGUID or nil
        local oldest=owner and self.configJoined or math.huge
        for guid,peer in pairs(self.configPeers) do
            if self:ConfigEditor(guid) and (peer.joined<oldest or peer.joined==oldest and
                    (guid==self.leaderGUID or owner~=self.leaderGUID and guid<owner)) then
                owner,oldest=guid,peer.joined
            end
        end
    end
    local token=advertised(self,owner)
    if self.configOwner==owner and self.configOwnerToken==token then return end
    local previous=self.remotePolicy
    local handover=owner==self.selfGUID and previous and previous.guid==self.configOwner
    self.publishedDungeonPlan=nil
    self.configOwner=owner;self.configOwnerToken=token
    if self.GroupRoleOwnerChanged then self:GroupRoleOwnerChanged() end
    if self.rosterKind=="party" and not (self.ppQueue and self.ppQueueManual) then self:QueuePaladinRefresh() end
    if self.rosterKind=="party" or self.remotePolicy and self.remotePolicy.guid~=owner then self.remotePolicy=nil end
    self.sessionAssignments=handover and sessionCopy(self,previous) or owner==self.selfGUID and self.promotedAssignments and sessionCopy(self,self.promotedAssignments) or nil
    self.promotedAssignments=nil
    self.policyIncoming=nil;self:CancelPolicyTransfer();self:MarkPolicyDirty();self.policyAcks=nil
    self.policyFloor=(self.policyRevision or 0)+1
    self.nextPolicyRequest=0;self.policyRequestAt=0
    endRequest(self,nil)
end

function M:UpdateConfigPresence(now)
    local ch=channel(self)
    if not ch or not self.configToken or self.raidSetup or not self.db.enabled then return end
    if now>=(self.configHelloAt or 0) then
        self.configHelloAt=now+12
        SendAddonMessage(self.configPrefix,table.concat({"H",self.configToken,self.configJoined},"|"),ch)
    end
    if now>=(self.configSweepAt or 0) then
        self.configSweepAt=now+1
        for guid,p in pairs(self.configPeers) do
            local r=(self.authorityRoster or self.roster)[guid]
            if not r or not r.online or now-p.at>40 then self.configPeers[guid]=nil end
        end
        self:SelectConfigOwner(now)
    end
    local q=self.configPending
    if q and now>=q.expires then
        self.nextPolicyRequest=0;endRequest(self,"timeout")
    elseif q and not q.committed and now>=q.retry and q.tries<3 then
        q.retry=now+4;q.tries=q.tries+1
        SendAddonMessage(self.configPrefix,q.message,ch)
    end
end

function M:QueuePolicy(message)
    local ch=channel(self);if not ch then return false end
    if self.rosterKind~="party" and self:PolicyOwner()==self.leaderGUID then return self:Queue(message) end
    if not self.configOwnerToken or self.raidSetup or not self.db.enabled then return false end
    local packet="S|"..self.configOwnerToken.."|"..message
    if #packet>254 then return false end
    local sending=self.policySending
    if sending and message==sending.messages[sending.index] and self:FlushPolicyAux(GetTime()) then return false end
    SendAddonMessage(self.configPrefix,packet,ch)
    self:PolicyPacketSent(message,GetTime())
    return true
end

local function ownerReady(m)
    local p=m.remotePolicy
    return m.configOwnerToken and p and p.guid==m:PolicyOwner() and p.editorToken==m.configOwnerToken
end

function M:MayWriteAssignments()
    if self.active or self.groupCombat or InCombatLockdown() then return false end
    if self.raidSetup then return true end
    if not self.db.enabled or self.observedEncounter and self.observedEncounter.navigationOnly or not self:ConfigEditor(self.selfGUID) then return false end
    return self:IsPolicyOwner() or not self.configPending and ownerReady(self)
end

-- A proposal describes one UI action. Orders are rebuilt by the authority,
-- so a 40-player list never needs to fit in one addon message.
function M:ProposePolicyEdit(op,boss,rule,value,extra)
    if self.raidSetup or self:IsPolicyOwner() then return nil end
    if not self:MayWriteAssignments() then return false end
    local p=self.remotePolicy
    self.configSequence=(self.configSequence or 0)+1
    local seq=self.configSequence
    local message=table.concat({"E",self.configOwnerToken,self.configToken,seq,p.epoch,p.serial,p.revision,
        self:SetupMode(boss),op,boss,rule,value or "",extra or ""},"|")
    if #message>240 then return false end
    self.configPending={seq=seq,expires=GetTime()+180,retry=GetTime()+4,tries=1,message=message}
    self.configEditStatus="pending";self:Dirty()
    SendAddonMessage(self.configPrefix,message,channel(self))
    return true
end

function M:ConfigSnapshotApplied(p)
    p.editorToken=self.configOwnerToken
    p.raidBindings=p.bindings;p.raidExclusions=p.exclusions
    local q=self.configPending
    if q and q.committed and p.revision>=q.committed then endRequest(self,"applied") end
    dirty(self)
end

local function number(s,lo,hi)
    if not s or not s:match("^%d+$") then return nil end
    local n=tonumber(s)
    if n and n>=lo and n<=hi then return n end
end

local function apply(m,op,boss,id,v,extra)
    local zone=boss:match("^(Dungeon_%w+):")
    if zone and m.dungeonModules[zone] then
        if m.policyEditMode>2 then return false end
        if not m.catalogRaids[zone] and not m:LoadDungeonModule(zone) then return false end
    end
    local b=m.catalogBosses[boss]
    local rule=b and b.rules[tonumber(id) or 0]
    if not b or not (rule and rule.id==id or id=="mana" and op=="H" and not b.support and #b.rules>0) then return false end
    if op=="B" then return extra=="" and m:SetRaidBinding(boss,id,v)
    elseif op=="X" then return (extra=="0" or extra=="1") and m:SetRaidExcluded(boss,id,v,extra=="1")
    elseif op=="R" then return v=="" and extra=="" and m:ResetRaidOrder(boss,id)
    elseif op=="O" then
        local swap,inactive=extra:match("^([^,]+),([01])$")
        return swap and m:SetRaidOrderSlot(boss,id,1,v,inactive=="1",swap)
    end
    if op=="L" then return m:SetTricksTarget(boss,id,m:Resolve(extra),v) end
    if op=="I" then return m:SetPullTarget(boss,id,m:Resolve(extra),v) end
    if op=="G" then return m:SetInnervateTarget(boss,id,m:Resolve(extra),v) end
    if extra~="" then return false end
    if op=="D" and (v=="" or v=="1") then return m:SetRaidActive(boss,id,v=="") end
    if op=="H" or op=="N" then
        local delay=op=="N"
        if delay and not rule.burst or not delay and id~="mana" and not rule.threshold then return false end
        local n=number(v,5,delay and 300 or 80)
        if v~="" and (not n or n%5~=0) then return false end
        return m:SetRuleSetting(delay and "raidBurstDelay" or "raidThresholds",boss,id,n)
    end
    if op=="Z" and rule.burst and (v=="" or v=="default" or v=="manual" or v=="pull") then
        return m:SetRuleSetting("raidBurst",boss,id,v~="" and v or nil)
    end
    if op=="V" or op=="W" then
        if op=="W" and not rule.transfer or not (rule.transfer or b.support or rule.target=="tank") then return false end
        if rule.prepareRes then
            if v~="" and v~="@tank" and v~="@healer" then return false end
        elseif v~="" then
            local r=m.roster[m:Resolve(v)]
            if not r or r.name~=v or not b.support and not rule.transfer and rule.target=="tank" and not m:IsAssignmentTank(r) or rule.shout and r.class~="WARRIOR" or rule.families[1]=="HYST" and not m:IsHysteriaTarget(r,true) then return false end
        end
        return m:SetRuleSetting(op=="W" and "raidTransferTargets" or "raidTargets",boss,id,v~="" and v or nil)
    end
    return false
end

function M:ReceiveConfigMessage(message,sender,ch,now)
    if ch~=channel(self) or not self.configToken or not self.db.enabled or self.raidSetup or type(message)~="string" or #message>254 then return false end
    local guid=self:Resolve(sender)
    local r=guid and (self.authorityRoster or self.roster)[guid]
    if not r or not r.online or guid==self.selfGUID then return false end
    self.configRates=self.configRates or {}
    local rate=self.configRates[guid]
    if not rate or now-rate.at>=1 then rate={at=now,n=0};self.configRates[guid]=rate end
    rate.n=rate.n+1;if rate.n>25 then return false end
    local a={};for part in (message.."|"):gmatch("(.-)|") do a[#a+1]=part end
    local peer=self.configPeers[guid]
    if a[1]=="H" and #a==3 then
        local joined=number(a[3],1,1e12)
        if not joined or #a[2]>60 or a[2]:match("^%d+:%d+:%d+:([%w_-]+)$")~=guid then return false end
        if peer and peer.token==a[2] then
            peer.at=now;if self.PaladinPeerKnown then self:PaladinPeerKnown(guid) end;return true
        end
        if peer then
            local function parts(token)
                local epoch,serial,generation=token:match("^(%d+):(%d+):(%d+):")
                return tonumber(epoch),tonumber(serial),tonumber(generation)
            end
            local e,s,g=parts(a[2]);local oe,os,og=parts(peer.token)
            if e<oe or e==oe and (s<os or s==os and g<=og) then return false end
        end
        self.configPeers[guid]={token=a[2],joined=joined,at=now}
        if self.PaladinPeerKnown then self:PaladinPeerKnown(guid) end
        self.configHelloAt=0;self:SelectConfigOwner(now)
        if self:IsPolicyOwner() then self:MarkPolicyDirty() end
        return true
    end
    if not peer or now-peer.at>40 or a[2]~=self.configOwnerToken then return false end
    if a[1]=="S" and (ch=="PARTY" or self:PolicyOwner()~=self.leaderGUID) then
        if not ({P=true,J=true,K=true,Y=true,Q=true})[a[3]] then return false end
        table.remove(a,1);table.remove(a,1)
        return self:ReceivePolicy(a,guid,now)
    end
    if a[1]=="F" and #a==7 and guid==self:PolicyOwner() and a[3]==self.selfGUID and a[4]==self.configToken then
        local q=self.configPending
        if not q or tonumber(a[5])~=q.seq then return false end
        if a[6]=="ok" then
            q.committed=number(a[7],1,1e9)
            if not q.committed then return false end
            if self.remotePolicy and self.remotePolicy.revision>=q.committed then endRequest(self,"applied") end
        else
            self.nextPolicyRequest=0;endRequest(self,a[6]=="stale" and "conflict" or "rejected")
        end
        return true
    end
    if a[1]~="E" or #a~=13 or not self:IsPolicyOwner() or a[3]~=peer.token then return false end
    local seq=number(a[4],1,1e9)
    if not seq or seq<(peer.lastEdit or 0) or now<(peer.editAt or 0) then return false end
    if seq==peer.lastEdit then
        if peer.lastReply then SendAddonMessage(self.configPrefix,peer.lastReply,ch) end
        peer.editAt=now+0.5;return false
    end
    peer.lastEdit=seq;peer.editAt=now+0.25
    local result="rejected"
    local rev=number(a[7],1,1e9)
    if self:MayWriteAssignments() and self:ConfigEditor(guid) then
        if tonumber(a[5])~=self.epoch or tonumber(a[6])~=self.db.serial or not rev or rev<(self.policyFloor or 0) or rev>(self.policyRevision or 0) then
            result="stale";self.policyDirty=true
        elseif number(a[8],1,4) then
            local oldStore,oldFloor,oldDirty=self.sessionAssignments,self.policyFloor,self.policyDirty
            self.sessionAssignments=sessionCopy(self,oldStore or self.db)
            self.policyEditMode=tonumber(a[8])
            self.receivingEdit=true
            local ok=apply(self,a[9],a[10],a[11],a[12],a[13])
            self.receivingEdit=nil;self.policyEditMode=nil
            if ok and self:BuildPolicySnapshot() then result="ok";dirty(self)
            else self.sessionAssignments,self.policyFloor,self.policyDirty=oldStore,oldFloor,oldDirty end
        end
    end
    peer.lastReply=table.concat({"F",a[2],guid,a[3],seq,result,self.policyFloor or 0},"|")
    SendAddonMessage(self.configPrefix,peer.lastReply,ch)
    return result=="ok"
end
