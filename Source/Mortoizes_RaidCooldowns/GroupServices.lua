local M=MortoizesRaidCooldowns
-- Small auxiliary traffic never occupies the urgent cooldown/call queue.
function M:GroupChannel()
    if GetNumRaidMembers()>0 then return "RAID" end
    if GetNumPartyMembers and GetNumPartyMembers()>0 then return "PARTY" end
end
function M:GroupMember(sender)
    for guid,r in pairs(self.authorityRoster or self.roster or {}) do
        if (sender==guid or sender==r.name) and (not r.unit or UnitGUID(r.unit)==guid) then return guid,r end
    end
end
function M:GroupController(guid)
    guid=guid or self.selfGUID
    if self.raidSetup then return true end
    local r=(self.authorityRoster or self.roster or {})[guid]
    if not r then return false end
    return guid==self.leaderGUID or self.rosterKind=="raid" and (r.rank or 0)>=1 or self.rosterKind=="solo" and guid==self.selfGUID
end
function M:QueueAux(prefix,message,channel,target,low)
    if not self.db or not self.db.enabled or self.raidSetup or type(message)~="string" or #message>240 or #prefix>16 then return false end
    channel=channel or self:GroupChannel();if not channel then return false end
    local key=low and "auxLow" or "auxQueue";self[key]=self[key] or {}
    if #self[key]>=128 then return false end
    self[key][#self[key]+1]={prefix,message,channel,target,leader=self.leaderGUID,kind=self.rosterKind}
    return true
end
-- Substitute auxiliary work for existing policy slots; never add a parallel pump.
-- 53 credits cover a maximal42-packet role snapshot plus up to11 low packets.
function M:FlushPolicyAux(now)
    local s=self:CheckPolicyTransfer()
    if not s or not s.prefix or (s.auxCredit or 0)<=0 or self.active or self.groupCombat then return false end
    for _,message in ipairs(self.outbox or {}) do
        if type(message)~="string" or not message:match("^[PJK]|") then return false end
    end
    local head=self.auxQueue and self.auxQueue[1]
    if head and head[1]=="MRCroles" then
        local n=head[2]:match("^B|[^|]+|%d+|(%d+)|")
        n=tonumber(n)
        -- Wait before B; once begun, its whole normal FIFO snapshot fits20s.
        -- Low traffic must not consume the credits needed to start that snapshot.
        if n and n<=40 and s.auxCredit<n+2+math.ceil((n+2)/4) then return false end
    end
    if self:FlushAux(now,true) then s.auxCredit=s.auxCredit-1;return true end
    return false
end
function M:FlushAux(now,policySlot)
    if not self.db.enabled or self.raidSetup then self.auxQueue=nil;self.auxLow=nil;return false end
    if now<(self.auxSendAt or 0) then return false end
    if not policySlot and (self.outbox and #self.outbox>0 or self.policySending) then return false end
    local normal=self.auxQueue and #self.auxQueue>0 and self.auxQueue
    local low=self.auxLow and #self.auxLow>0 and self.auxLow
    local queue=normal and (not low or (self.auxNormalBurst or 0)<4) and normal or low
    if not queue then return false end
    local p=queue[1]
    if p.leader~=self.leaderGUID or p.kind~=self.rosterKind or p[3]=="WHISPER" and not self:GroupMember(p[4]) then
        table.remove(queue,1);return false
    end
    self.auxSendAt=now+.15
    SendAddonMessage(p[1],p[2],p[3],p[4])
    table.remove(queue,1)
    self.auxNormalBurst=queue==normal and math.min(4,(self.auxNormalBurst or 0)+1) or 0
    return true
end
