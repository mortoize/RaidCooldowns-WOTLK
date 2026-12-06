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
function M:FlushAux(now)
    if not self.db.enabled or self.raidSetup then self.auxQueue=nil;self.auxLow=nil;return end
    if now<(self.auxSendAt or 0) or self.outbox and #self.outbox>0 or self.policySending then return end
    local queue=self.auxQueue and #self.auxQueue>0 and self.auxQueue or self.auxLow
    if not queue or #queue==0 then return end
    local p=table.remove(queue,1)
    if p.leader~=self.leaderGUID or p.kind~=self.rosterKind then return end
    if p[3]=="WHISPER" and not self:GroupMember(p[4]) then return end
    self.auxSendAt=now+.15;SendAddonMessage(p[1],p[2],p[3],p[4])
end
