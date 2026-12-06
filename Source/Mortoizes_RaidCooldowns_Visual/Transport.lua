local _,V=...
local M=MortoizesRaidCooldowns
local prefix="MRCvis1"
local function split(s)local a={};for v in (s.."|"):gmatch("(.-)|")do a[#a+1]=v end;return a end
local function integer(n,min,max)n=tonumber(n);if n and n==n and n%1==0 and n>=min and n<=max then return n end end
local function session(token)local e,s=token:match("^(%d+):(%d+)$");return tonumber(e),tonumber(s)end
function V:OwnerSession()return tostring(M.epoch)..":"..tostring(M.db.serial)end
function V:SyncGroup()
    if self.transportLeader and (self.transportLeader~=M.leaderGUID or self.transportKind~=M.rosterKind)then self.incoming=nil;self.outgoing=nil;self.shared=nil;self.receipts=nil;self.requests=nil;self.showShared=false;self.sentSnapshots=nil end
    self.transportLeader=M.leaderGUID;self.transportKind=M.rosterKind
end
function V:BeginSend(plan,mode,target,revision,ownerSession)
    self:SyncGroup()
    local ok,why=self:ValidatePlan(plan);if not ok then self.status=why;return false end
    local data,error=self:Encode(plan);if not data then self.status=error;return false end
    local ch=target and "WHISPER"or M:GroupChannel();if not ch then return false end
    self.wireSerial=(self.wireSerial or 0)+1;local token=tostring(M.epoch)..":"..M.db.serial..":"..self.wireSerial
    local stream={data=data,hash=self:Hash(data),token=token,mode=mode,revision=revision,session=ownerSession,target=target,channel=ch,index=0,parts=math.ceil(#data/160),leader=M.leaderGUID,kind=M.rosterKind,at=GetTime()}
    -- One active stream; replacement is explicit. No thousands of queued messages.
    self.outgoing=stream;self.sentSnapshots=self.sentSnapshots or {};self.sentSnapshots[token]={revision=revision,hash=stream.hash,at=GetTime()};self.status=M:Text("Sharing started; awaiting receipts","Megosztás elindítva; visszaigazolásra vár")
    return true,stream
end
function V:Publish()
    if not self:CanPublish()then return false end
    self:SyncGroup()
    local plan=self:Copy(self:SelectedPlan())
    if M.selfGUID~=M.leaderGUID then
        local r=M.roster[M.leaderGUID];if not r then return false end
        return self:BeginSend(plan,"P",r.name,self.shared and self.shared.revision or 0,self.shared and self.shared.session or "0:0")
    end
    self.ownerRevision=(self.ownerRevision or 0)+1;local ok,stream=self:BeginSend(plan,"S",nil,self.ownerRevision,self:OwnerSession())
    if not ok then self.ownerRevision=self.ownerRevision-1;return false end
    self.shared={plan=plan,revision=self.ownerRevision,session=stream.session,hash=stream.hash,leader=M.leaderGUID};self.receipts={};return true
end
function V:Request()
    if not M:GroupChannel()or M.selfGUID==M.leaderGUID or GetTime()<(self.requestAt or 0)then return false end
    local r=M.roster[M.leaderGUID];if not r then return false end
    self.requestAt=GetTime()+10;return M:QueueAux(prefix,"Q","WHISPER",r.name,true)
end
function V:SendReceipt(sender,revision,hash,token)
    return M:QueueAux(prefix,table.concat({"A",token,revision,hash},"|"),"WHISPER",sender,true)
end
function V:Receive(msg,sender,channel)
    self:Init();self:SyncGroup();local guid=M:GroupMember(sender)
    if not guid or guid==M.selfGUID or not M.db.enabled or M.raidSetup or #msg>240 or channel~=M:GroupChannel()and channel~="WHISPER"then return false end
    if msg=="Q"then
        if M.selfGUID~=M.leaderGUID or not self.shared then return false end
        self.queries=self.queries or {};if GetTime()<(self.queries[guid]or 0)then return false end;self.queries[guid]=GetTime()+10
        -- Requests received during a broadcast wait for it to complete.
        self.requests=self.requests or {};self.requests[guid]=sender;return true
    end
    if msg:sub(1,2)=="A|"then local a=split(msg);if #a~=4 or M.selfGUID~=M.leaderGUID or not self.shared then return false end
        local sent=self.sentSnapshots and self.sentSnapshots[a[2]];if not sent or tonumber(a[3])~=sent.revision or a[4]~=sent.hash or tonumber(a[3])~=self.shared.revision or a[4]~=self.shared.hash then return false end
        self.receipts=self.receipts or {};self.receipts[guid]=GetTime();return true
    end
    if not M:GroupController(guid)then return false end
    self.incoming=self.incoming or {}
    if msg:sub(1,2)=="B|"then
        local a=split(msg);if #a~=9 then return false end
        local mode,token,rev,parts,len,hash,owner=a[2],a[3],integer(a[4],0,1e9),integer(a[5],1,640),integer(a[6],1,98304),a[7],a[8]
        if a[9]~="1"or not token:match("^%d+:%d+:%d+$")or #token>60 or not rev or not parts or not len or parts~=math.ceil(len/160)or not hash:match("^%x%x%x%x%x%x%x%x$")or not session(owner)then return false end
        if mode=="S"then
            if guid~=M.leaderGUID or rev<1 then return false end
            local old=self.shared;if old and old.leader==guid then
                local e,s=session(owner);local oe,os=session(old.session)
                if e<oe or e==oe and s<os or e==oe and s==os and rev<old.revision then return false end
                if owner==old.session and rev==old.revision then if hash==old.hash then self:SendReceipt(sender,rev,hash,token)end;return false end
            end
        elseif mode=="P"then
            if M.selfGUID~=M.leaderGUID or channel~="WHISPER"or InCombatLockdown()then return false end
            if self.shared and (rev~=self.shared.revision or owner~=self.shared.session)or not self.shared and rev~=0 then self.status="Visual Plan: revision conflict";return false end
        else return false end
        local count=0;for _ in pairs(self.incoming)do count=count+1 end;if count>=4 and not self.incoming[guid]then return false end
        self.incoming[guid]={mode=mode,token=token,revision=rev,parts=parts,length=len,hash=hash,session=owner,chunks={},count=0,bytes=0,at=GetTime(),leader=M.leaderGUID,sender=sender};return true
    end
    local p=self.incoming[guid];if not p or p.leader~=M.leaderGUID or GetTime()-p.at>180 then self.incoming[guid]=nil;return false end
    if msg:sub(1,2)=="C|"then local token,index,chunk=msg:match("^C|([^|]+)|(%d+)|(.*)$");index=integer(index,1,p.parts)
        if token~=p.token or not index or #chunk>160 or index<p.parts and #chunk~=160 then return false end
        if p.chunks[index]then if p.chunks[index]~=chunk then self.incoming[guid]=nil end;return false end
        p.chunks[index]=chunk;p.count=p.count+1;p.bytes=p.bytes+#chunk;if p.bytes>p.length then self.incoming[guid]=nil;return false end;return true
    elseif msg=="E|"..p.token then
        self.incoming[guid]=nil;if p.count~=p.parts or p.bytes~=p.length then return false end
        local data=table.concat(p.chunks);if self:Hash(data)~=p.hash then return false end
        local plan=self:Decode(data);if not plan or not self:ValidatePlan(plan)then return false end
        if p.mode=="P"then
            if InCombatLockdown()or M.selfGUID~=M.leaderGUID or self.shared and (p.revision~=self.shared.revision or p.session~=self.shared.session)then self.status="Visual Plan: revision conflict";return false end
            self.ownerRevision=(self.ownerRevision or 0)+1;local ok,s=self:BeginSend(plan,"S",nil,self.ownerRevision,self:OwnerSession());if not ok then return false end
            self.shared={plan=plan,revision=self.ownerRevision,session=s.session,hash=s.hash,leader=M.leaderGUID};self.receipts={}
        else
            self.shared={plan=plan,revision=p.revision,session=p.session,hash=p.hash,leader=guid};self:SendReceipt(sender,p.revision,p.hash,p.token);self.status=M:Text("Group plan received","Csoportterv megérkezett")
        end
        if self.frame and self.frame:IsShown()then if not self.editorMode then self.showShared=true end;self:RefreshEditor();if M.RefreshWorkspace then M:RefreshWorkspace("visual")end end;return true
    end
    return false
end
function V:Tick(now)
    self:SyncGroup()
    for token,s in pairs(self.sentSnapshots or {})do if now-s.at>240 then self.sentSnapshots[token]=nil end end
    for g,p in pairs(self.incoming or {})do if now-p.at>180 or not M.roster[g]then self.incoming[g]=nil end end
    if not M.db.enabled or M.raidSetup then self.outgoing=nil;return end
    local p=self.outgoing
    if p then
        if p.leader~=M.leaderGUID or p.kind~=M.rosterKind or not M:GroupController()or now-p.at>240 then self.outgoing=nil;return end
        if M.outbox and #M.outbox>0 or M.auxQueue and #M.auxQueue>0 or M.auxLow and #M.auxLow>0 then return end
        local msg
        if p.index==0 then msg=table.concat({"B",p.mode,p.token,p.revision,p.parts,#p.data,p.hash,p.session,1},"|")
        elseif p.index<=p.parts then msg="C|"..p.token.."|"..p.index.."|"..p.data:sub((p.index-1)*160+1,p.index*160)
        else msg="E|"..p.token end
        if M:QueueAux(prefix,msg,p.channel,p.target,true)then p.index=p.index+1;if p.index>p.parts+1 then self.outgoing=nil;if p.mode=="S"then self.lastPublished=p end end end
    elseif self.requests and self.shared and M.selfGUID==M.leaderGUID then
        local guid,name=next(self.requests);if guid then self.requests[guid]=nil;if M.roster[guid]then self:BeginSend(self.shared.plan,"S",name,self.shared.revision,self.shared.session)end end
    end
end
function V:DeliveryStatus()
    local n=0;for guid in pairs(self.receipts or {})do if M.roster[guid]then n=n+1 end end
    local p=self.outgoing;return (p and string.format("%d / %d ",math.min(p.index,p.parts),p.parts)or "")..M:Text("Confirmed recipients: ","Igazolt fogadók: ")..n
end
