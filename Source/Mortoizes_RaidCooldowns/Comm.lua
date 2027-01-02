local M=MortoizesRaidCooldowns
M.prefix="MRC1"
local function split(s) local t={} for v in (s.."|"):gmatch("(.-)|") do t[#t+1]=v end return t end
local function num(s,lo,hi) local n=tonumber(s);if M:Finite(n) and n>=lo and n<=hi then return n end end
local function policyMessage(message)return type(message)=="string" and message:match("^[PJK]|") end
function M:Queue(message)
    self.outbox=self.outbox or {};if #self.outbox>=150 then return false end
    -- Keep live messages in their original order, ahead of background policy.
    if not policyMessage(message) and policyMessage(self.outbox[#self.outbox]) then
        local i=#self.outbox
        while i>1 and policyMessage(self.outbox[i-1]) do i=i-1 end
        table.insert(self.outbox,i,message);return true
    end
    self.outbox[#self.outbox+1]=message;return true
end
function M:Flush(now)
    self:CheckPolicyTransfer()
    local party=GetNumRaidMembers()==0
    if party and (self.rosterKind~="party" or not self:LiveCooldownContext()) then self.outbox={};self.queuedCapabilities=nil;self.queuedDefenses=nil;return end
    if now<(self.nextSend or 0) then return end;self.nextSend=now+0.12
    local msg=self.outbox and self.outbox[1]
    if policyMessage(msg) and self:FlushPolicyAux(now) then return end
    local queuedString=type(msg)=="string"
    if not queuedString and self.outbox then table.remove(self.outbox,1) end
    if type(msg)=="function" then if self.autoCallPackets then self.autoCallPackets[msg]=nil end;msg=msg(now) end
    if type(msg)=="string" and #msg<=240 and (not party or msg:match("^[CD]|")) then
        if self.WrathSendAddonMessage then self:WrathSendAddonMessage(self.prefix,msg,party and "PARTY"or "RAID")else SendAddonMessage(self.prefix,msg,party and "PARTY"or "RAID")end
        if queuedString then table.remove(self.outbox,1) end
        self:PolicyPacketSent(msg,now)
    elseif queuedString then table.remove(self.outbox,1) end
end
function M:QueueCapability(family)
    self.queuedCapabilities=self.queuedCapabilities or {}
    local pending=self.queuedCapabilities
    if pending[family] then return end
    pending[family]=true
    local guid=UnitGUID("player")
    local ok=self:Queue(function(at)
        pending[family]=nil
        if self.LiveCooldownContext and not self:LiveCooldownContext() then return end
        local cap=self.caps[guid] and self.caps[guid][family]
        if cap then
            return table.concat({"C",family,cap.known and 1 or 0,math.floor(math.max(0,cap.ready-at)*10)/10,cap.cd},"|")
        end
    end)
    if not ok then pending[family]=nil end
end
function M:SendCapabilities(now)
    if self.simulation or not self.db.enabled or self.LiveCooldownContext and not self:LiveCooldownContext() then return end
    local guid=UnitGUID("player");local defenses=self.tankDefenses and self.tankDefenses[guid]
    for family in pairs(self.caps[guid] or {}) do
        -- Personal defenses already include readiness in the more detailed D record.
        if not self.abilities[family].personal or not (defenses and defenses[family:sub(6)]) then self:QueueCapability(family) end
    end
end
function M:PlanChanged() self.planDirty=true;self:Dirty() end
function M:SharePlan(now)
    if not self:IsCoordinator() or not self.armed or not self.profile or self.simulation then return false end
    -- Backpressure must not copy combat history or advance an unsent revision.
    if #(self.outbox or {})>40 then return false end
    self.revision=self.revision+1
    if self.active then self.active.revision=self.revision end
    local version=self.revision;local epoch=self.epoch;local serial=self.db.serial
    local boss,mode,count,started=self.profile.boss,self.profile.mode,#self.tasks,self.active and self.active.started
    self:Queue(function(at) return table.concat({"B",epoch,serial,version,boss,mode,count,started and 1 or 0,started and math.max(0,at-started) or 0},"|") end)
    for i,t in ipairs(self.tasks) do
        -- Freeze just the wire fields. Evidence/coverage remain on the original task.
        local task={"R",epoch,serial,version,i,t.id,t.family,t.trigger,t.key,t.occurrence,t.offset,t.window,t.target,t.pin,t.lead,t.primary or "",t.backup or "","?",t.called and 1 or 0,t.backupUsed and 1 or 0,t.state=="FINAL" and t.result or "OPEN"}
        local due=t.due
        self:Queue(function(at)
            task[18]=due and string.format("%.2f",due-at) or "?"
            return table.concat(task,"|")
        end)
    end
    self:Queue(table.concat({"E",epoch,serial,version},"|"));self.planDirty=false;return true
end
function M:Receive(msg,sender,now)
    if self.simulation or not self.db.enabled or type(msg)~="string" or #msg>240 then return false end
    local guid=self:Resolve(sender);if not guid or guid==self.selfGUID then return false end
    self.inRate=self.inRate or {};local rate=self.inRate[guid]
    if not rate or now-rate.at>=1 then rate={at=now,n=0};self.inRate[guid]=rate end
    rate.n=rate.n+1;if rate.n>25 then return false end
    local a=split(msg)
    if a[1]=="ZN" and self.TranqDecline then return self:TranqDecline(a,guid,now) end
    if self.ReceiveMagic and (a[1]=="ZB" or a[1]=="ZC" or a[1]=="ZT") then return self:ReceiveMagic(a,guid,now) end
    if a[1]=="CQ" or a[1]=="CS" then return self:ReceiveRaidPanelState(a,guid,now) end
    if self.ReceiveNavigation and (a[1]=="NH" or a[1]=="NV" or a[1]=="NK" or a[1]=="NQ") then return self:ReceiveNavigation(a,guid,now) end
    if a[1]=="M" and self.ReceiveManualRequest then return self:ReceiveManualRequest(a,guid,now) end
    if (a[1]=="C" or a[1]=="D") and self.LiveCooldownContext and not self:LiveCooldownContext() then return false end
    if a[1]=="D" and self.ReceiveTankDefense then return self:ReceiveTankDefense(a,guid,now) end
    if self.ReceivePolicy and ({P=true,J=true,K=true,Q=true,Y=true})[a[1]] then
        if self.raidSetup then return false end
        if guid==self.leaderGUID and a[1]=="P" and #a==7 and self.catalogRaids[a[6]] then
            self.legacyLeaderUntil=now+90;self:SelectConfigOwner(now)
        end
        if self:PolicyOwner()~=self.leaderGUID then return false end
        return self:ReceivePolicy(a,guid,now)
    end
    if a[1]=="C" and #a==5 then
        local remaining=num(a[4],0,1800);local cd=num(a[5],1,1800);local ab=self.abilities[a[2]]
        if not ab or not self.roster[guid] or not self:AbilityClassAllowed(ab,self.roster[guid].class) or not remaining or not cd or (a[3]~="0" and a[3]~="1") then return false end
        return self:SetCapability(guid,a[2],a[3]=="1",now+remaining,cd,now,"reported")
    end
    if guid~=self.leaderGUID then return false end
    if a[1]=="U" and self.ReceiveAutoCall then return self:ReceiveAutoCall(a,guid,now) end
    local epoch=num(a[2],1,1e12);local serial=num(a[3],1,1e9);local revision=num(a[4],1,1e9)
    if not epoch or not serial or not revision or epoch%1~=0 or serial%1~=0 or revision%1~=0 then return false end
    local previous=self.receivedVersion
    if previous and previous.guid==guid then
        if epoch<previous.epoch or (epoch==previous.epoch and serial<previous.serial) or (epoch==previous.epoch and serial==previous.serial and revision<=previous.revision) then return false end
    end
    if a[1]=="X" and #a==4 then
        if self.active then self:EndPull("COORDINATOR_STOP",now) end
        self.armed=false;self.incoming=nil;self.receivedVersion={guid=guid,epoch=epoch,serial=serial,revision=revision};self:Dirty();return true
    end
    if a[1]=="B" and #a==9 then
        local staged=self.incoming
        if staged and staged.guid==guid and (epoch<staged.epoch or (epoch==staged.epoch and serial<staged.serial) or (epoch==staged.epoch and serial==staged.serial and revision<staged.revision)) then return false end
        local count=num(a[7],1,32);local mode=num(a[6],1,4);local elapsed=num(a[9],0,36000)
        if not count or count%1~=0 or not mode or mode%1~=0 or not elapsed or not a[5]:match("^[%w_%-']+$") or #a[5]>60 or (a[8]~="0" and a[8]~="1") then return false end
        if self.active and (a[8]~="1" or self.active.boss~=a[5] or self.active.mode~=mode or math.abs(self.active.started-(now-elapsed))>10) then return false end
        -- An active remote plan never creates an encounter without a matching local DBM pull.
        local observed=self.active or self.observedEncounter
        if a[8]=="1" and (not observed or observed.boss~=a[5] or observed.mode~=mode or math.abs(observed.started-(now-elapsed))>10) then return false end
        self.incoming={guid=guid,epoch=epoch,serial=serial,revision=revision,boss=a[5],mode=mode,count=count,active=a[8]=="1",started=observed and observed.started,rows={},tasks={},at=now}
        return true
    end
    local p=self.incoming
    if not p or now-p.at>15 or p.guid~=guid or p.epoch~=epoch or p.serial~=serial or p.revision~=revision then return false end
    if a[1]=="R" and #a==21 then
        local index=num(a[5],1,p.count);if not index or index%1~=0 then return false end
        local r={id=a[6],family=a[7],trigger=a[8],key=tonumber(a[9]),occurrence=tonumber(a[10]),offset=tonumber(a[11]),window=tonumber(a[12]),target=a[13],pin=a[14],lead=tonumber(a[15])}
        local ok=self:ValidateProfile({boss=p.boss,mode=p.mode,rows={r}});if not ok then return false end
        if (a[16]~="" and not self.roster[a[16]]) or (a[17]~="" and not self.roster[a[17]]) or (a[19]~="0" and a[19]~="1") or (a[20]~="0" and a[20]~="1") then return false end
        local due=a[18]~="?" and num(a[18],-36000,1800) or nil;if a[18]~="?" and not due then return false end
        local t=self:Copy(r);t.primary=a[16]~="" and a[16] or nil;t.backup=a[17]~="" and a[17] or nil
        t.due=due and now+due or nil;t.called=a[19]=="1";t.backupUsed=a[20]=="1";t.evidence={};t.coverage={};t.result="UNKNOWN";t.resultRevision=1;t.state="PLANNED"
        if not ({OPEN=true,SUCCESS=true,DEVIATION=true,UNKNOWN=true,CANCELLED=true})[a[21]] then return false end
        -- Only an explicit cancellation overrides local observation. Remote success is not evidence.
        if a[21]=="CANCELLED" then t.state="FINAL";t.result="CANCELLED";t.reason="COORDINATOR_CANCEL" end
        p.rows[index]=r;p.tasks[index]=t;return true
    elseif a[1]=="E" and #a==4 then
        -- Recheck at commit: a wipe/world change may occur during paced transfer.
        local observed=self.active or self.observedEncounter
        if p.active and (not observed or observed.boss~=p.boss or observed.mode~=p.mode or observed.started~=p.started) then self.incoming=nil;return false end
        for i=1,p.count do if not p.rows[i] then return false end end
        local profile={boss=p.boss,mode=p.mode,rows=p.rows};if not self:ValidateProfile(profile) then return false end
        local old={};if self.active then for _,t in ipairs(self.tasks) do old[t.id]=t end end
        for _,t in ipairs(p.tasks) do
            local o=old[t.id]
            if o then
                if o.family~=t.family or o.target~=t.target then return false end
                if o.state=="FINAL" then for k,v in pairs(o) do t[k]=v end
                elseif t.state~="FINAL" then
                    t.evidence=o.evidence;t.coverage=o.coverage;t.cast=o.cast;t.castTarget=o.castTarget;t.resultRevision=o.resultRevision;t.prewarn=o.prewarn;t.expected=o.expected
                    t.called=o.called or t.called;t.callAt=o.callAt;t.gap=o.gap
                    t.timer=o.timer;t.timerOccurrence=o.timerOccurrence
                    t.countdownDue=o.countdownDue;t.countdownNumber=o.countdownNumber
                    if o.called then t.due=o.due end
                    if o.primary~=t.primary then
                        t.original=o.primary;t.evidence=self:Copy(o.evidence);t.coverage={};t.cast=nil;t.castTarget=nil;t.prewarn=nil
                        if t.due and now>t.due then t.gap="ASSIGNEE_CHANGED" end
                    end
                end
            end
        end
        if p.active and not self.active then
            if self.groupCombat then self:StopGroupCombat(true) end
            self:StopPresentation()
            self.active={boss=p.boss,mode=p.mode,started=p.started,id=tostring(epoch),revision=revision,coordinatorEpoch=epoch}
            self.timers={};self.timerCounts={};self.db.interrupted={boss=p.boss}
        end
        self.profile=profile;self.tasks=p.tasks;self.armed=true;self.revision=revision
        if p.active and self.BindObservedTimers then self:BindObservedTimers() end
        if self.active then self.active.revision=revision;self.active.coordinatorEpoch=epoch end
        if self.active then for _,t in ipairs(self.tasks) do
            local o=old[t.id]
            if t.state~="FINAL" and t.called and t.due and now<=t.due+t.window and not (o and o.called and o.primary==t.primary) then
                t.prewarn=true;t.callAt=now;self:CaptureTargets(t);self:Alert(t,true)
            end
        end end
        self.receivedVersion={guid=guid,epoch=epoch,serial=serial,revision=revision};self.incoming=nil;self:Dirty();return true
    end
    return false
end
