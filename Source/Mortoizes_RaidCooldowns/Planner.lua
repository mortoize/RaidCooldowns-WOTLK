local M=MortoizesRaidCooldowns
local function resource(f) return (f=="DG" or f=="DSAC") and "SAC" or (f=="LOH" or f=="SELF_SELFLOH") and "LOH" or f end
local function committed(t) return t.called or t.promoted or (t.prewarn and t.primary) end
function M:TargetLocked(task,at)
    local a=self.abilities[task.family];if not a.lockout then return false end
    if task.family=="HERO" and task.target=="raid" then
        for guid,r in pairs(self.roster) do
            local locks=self.lockouts and self.lockouts[guid] or {}
            if r.online and not r.dead and ((locks[57723] or 0)>at or (locks[57724] or 0)>at) then return true end
        end
    end
    local target=self:Resolve(task.target)
    if not target then return false end
    local locks=self.lockouts and self.lockouts[target] or {}
    return (locks[a.lockout] or 0)>at or (task.family=="HERO" and (locks[57724] or 0)>at)
end
function M:BuildPlan(profile,now)
    local ok,why=self:ValidateProfile(profile);if not ok then return nil,why end
    local tasks=self:Copy(profile.rows)
    for _,t in ipairs(tasks) do t.state="PLANNED";t.result="UNKNOWN";t.resultRevision=1;t.evidence={};t.coverage={};t.due=t.trigger=="pull" and now+t.offset or nil end
    return self:Allocate(tasks,now)
end
function M:Allocate(tasks,now)
    local reservations={};local ordered={}
    for _,t in ipairs(tasks) do ordered[#ordered+1]=t end
    -- Fixed/manual and already announced commitments reserve capacity before flexible rows.
    table.sort(ordered,function(a,b)
        local ap=(committed(a) or a.pin~="") and 0 or 1;local bp=(committed(b) or b.pin~="") and 0 or 1
        if ap~=bp then return ap<bp end
        if (a.due or math.huge)~=(b.due or math.huge) then return (a.due or math.huge)<(b.due or math.huge) end
        return a.id<b.id
    end)
    local function fits(t,guid)
        if not t.due then return false end
        if (self.abilities[t.family].personal or self.abilities[t.family].selfOnly) and guid~=self:Resolve(t.target) then return false end
        if self.TaskTankGate then local ok,why=self:TaskTankGate(t,now);if not ok then t.tankGate=why;return false end;t.tankGate=nil end
        if self.abilities[t.family].transfer and not self.abilities[t.family].allowSelf and guid==self:Resolve(t.target) then return false end
        if t.autoEligible and t.autoEligible[guid]~=t.family then return false end
        if t.target~="raid" then
            local target=self:Resolve(t.target);local r=target and (self.EncounterEntity and self:EncounterEntity(target) or self.roster[target])
            if not r or not r.online or (self.abilities[t.family].resurrect and not r.dead) or (not self.abilities[t.family].resurrect and r.dead) then return false end
        end
        local ok,c=self:Available(guid,t.family,t.due,now);if not ok then return false end
        if self:TargetLocked(t,t.due) then return false end
        for _,v in ipairs(reservations) do
            local same=v.guid==guid and resource(v.family)==resource(t.family)
            local sharedTarget=t.target==v.target and t.target~="raid" and t.family=="HOP" and v.family=="HOP"
            local raidOverlap=t.family==v.family and self.abilities[t.family].raid
            local overlaps=t.due<v.at+v.window and v.at<t.due+t.window
            local hands={HOP=true,HOSAC=true,HOF=true}
            if same and ((t.due>=v.at and t.due<v.at+v.cd) or (v.at>=t.due and v.at<t.due+c.cd)) then return false end
            if sharedTarget and math.abs(v.at-t.due)<120 then return false end
            if raidOverlap and overlaps then return false end
            if t.target==v.target and t.family=="HERO" and v.family=="HERO" and math.abs(t.due-v.at)<600 then return false end
            if v.guid==guid and t.target==v.target and hands[t.family] and hands[v.family] and overlaps then return false end
        end
        return true,c
    end
    for _,t in ipairs(ordered) do
        if t.state~="FINAL" then
            t.problem=nil
            if not committed(t) then
                t.primary=nil;t.backup=nil
                if t.due then
                    local choices={}
                    for guid in pairs(self.roster) do
                        if (t.pin=="" or self:Resolve(t.pin)==guid) and fits(t,guid) then choices[#choices+1]=guid end
                    end
                    table.sort(choices,function(a,b)
                        local ca=self.caps[a][t.family];local cb=self.caps[b][t.family]
                        if ca.cd~=cb.cd then return ca.cd<cb.cd end
                        return a<b
                    end)
                    t.primary=choices[1];t.backup=choices[2]
                    if not t.primary then t.problem="NO_COVERAGE" end
                else t.problem="WAIT_TIMER" end
            end
            if t.primary and t.due then
                local c=self.caps[t.primary] and self.caps[t.primary][t.family]
                reservations[#reservations+1]={guid=t.primary,family=t.family,target=t.target,at=t.due,cd=c and c.cd or self.abilities[t.family].cd,window=t.window}
            end
        end
    end
    -- Backups must also be free relative to the complete primary plan. They are conditional,
    -- not simultaneous guaranteed capacity; activating one forces an explicit future replan.
    for _,t in ipairs(tasks) do
        if not committed(t) and t.primary and t.due then
            t.backup=nil
            local candidates={}
            for guid in pairs(self.roster) do if guid~=t.primary then
                local own
                for i,v in ipairs(reservations) do if v.guid==t.primary and v.at==t.due and v.family==t.family then own=table.remove(reservations,i);break end end
                if fits(t,guid) then candidates[#candidates+1]=guid end
                if own then reservations[#reservations+1]=own end
            end end
            table.sort(candidates,function(a,b)
                local ar,br=t.autoRank and t.autoRank[a] or 999,t.autoRank and t.autoRank[b] or 999
                if ar~=br then return ar<br end;return a<b
            end);t.backup=candidates[1]
        end
    end
    return tasks
end
function M:Arm(profile,now)
    if self.active then return nil,"active_pull" end
    local tasks,why=self:BuildPlan(profile,now);if not tasks then return nil,why end
    self.profile=self:Copy(profile);self.tasks=tasks;self.revision=self.revision+1;self.armed=true;self.preview=nil;self:Dirty();return true
end
function M:StartPull(boss,mode,now,epoch)
    if not self.simulation and self.CanObservePull and not self:CanObservePull(now) then return false end
    if self.active or not self.armed or not self.profile or self.profile.boss~=boss or self.profile.mode~=mode then return false end
    self.assignmentTimersPaused=nil;self.encounterTimersEnded=nil
    if self.StopPresentation then self:StopPresentation() end
    local tasks=self:Copy(self.tasks)
    for _,t in ipairs(tasks) do t.called=nil;t.cast=nil;t.evidence={};t.coverage={};t.state="PLANNED";t.result="UNKNOWN";t.resultRevision=1;t.due=t.trigger=="pull" and now+t.offset or nil end
    self.tasks=tasks;self.timers={};self.timerCounts={};self.lockouts=self.lockouts or {}
    self.active={boss=boss,mode=mode,started=now,id=tostring(epoch),revision=self.revision}
    self.db.interrupted={boss=boss};self:Dirty();return true
end
function M:TimerPlanChanged(now)
    if self:IsCoordinator() then self:Allocate(self.tasks,now);self:PlanChanged() end;self:Dirty()
    if self.RefreshCountdown then self:RefreshCountdown(now) end
end
function M:TimerApply(id,timer)
    for _,t in ipairs(self.tasks) do
        if t.timer==id and t.timerOccurrence==timer.count and not t.called and t.state~="FINAL" then
            t.due=not (timer.paused or timer.stopped) and timer.ends+t.offset or nil
        end
    end
end
function M:TimerStart(id,key,duration,now,boss,explicitCount,source,kind)
    if not self.active or boss~=self.active.boss or not self:Finite(key) or not self:Finite(duration) or duration<0 or duration>1800 then return end
    if kind and self.AcceptEncounterTimer and not self:AcceptEncounterTimer(boss,key,kind) then return end
    local relevant=false;for _,t in ipairs(self.tasks) do if t.trigger=="timer" and t.key==key then relevant=true end end;if not relevant then return end
    local old=self.timers[id]
    -- The local DBM emits Begin then Start synchronously for a visible bar.
    if source=="start" and old and old.beginAt==now and old.beginDuration==duration and old.key==key and not old.stopped then return end
    local count
    if self:Finite(explicitCount) and explicitCount>=1 and explicitCount%1==0 then count=explicitCount
    elseif old and old.key==key and (old.paused or old.ends>now) then count=old.count
    else count=(self.timerCounts[key] or 0)+1 end
    if old and old.stopped and old.count~=count then
        for _,t in ipairs(self.tasks) do if t.timer==id and t.timerOccurrence==old.count and not t.called and t.state~="FINAL" then self:FinishTask(t,"CANCELLED","TIMER_STOP",now) end end
    end
    self.timerCounts[key]=math.max(self.timerCounts[key] or 0,count)
    local timer={key=key,count=count,ends=now+duration}
    if source=="begin" then timer.beginAt=now;timer.beginDuration=duration end
    self.timers[id]=timer
    for _,t in ipairs(self.tasks) do if t.trigger=="timer" and t.key==key and t.occurrence==count and t.state~="FINAL" and not t.called then
        t.timer=id;t.timerOccurrence=count
    end end
    self:TimerApply(id,timer);self:TimerPlanChanged(now)
end
function M:TimerUpdate(id,elapsed,total,now)
    local timer=self.timers and self.timers[id];if not timer or not self:Finite(elapsed) or not self:Finite(total) or elapsed<0 or total<elapsed then return end
    if timer.stopped then return end
    timer.ends=now+total-elapsed
    if timer.paused then timer.remaining=total-elapsed end
    self:TimerApply(id,timer);self:TimerPlanChanged(now)
end
function M:TimerStop(id,now)
    local timer=self.timers and self.timers[id];if not timer then return end
    -- DBM replaces a bar with a synchronous Stop/Begin/Start sequence. Defer
    -- final cancellation to our next tick; suppress the old deadline immediately.
    timer.stopped=true;self:TimerApply(id,timer);self:Dirty()
    if self.RefreshCountdown then self:RefreshCountdown(now) end
end
function M:FlushTimerStops(now)
    local changed=false
    for id,timer in pairs(self.timers or {}) do if timer.stopped then
        for _,t in ipairs(self.tasks) do if t.timer==id and t.timerOccurrence==timer.count and not t.called and t.state~="FINAL" then self:FinishTask(t,"CANCELLED","TIMER_STOP",now) end end
        self.timers[id]=nil;changed=true
    end end
    if changed then self:TimerPlanChanged(now) end
end
function M:TimerPause(id,now)
    local timer=self.timers and self.timers[id];if not timer or timer.paused or timer.stopped then return end
    timer.remaining=math.max(0,timer.ends-now);timer.paused=true
    self:TimerApply(id,timer);self:TimerPlanChanged(now)
end
function M:TimerResume(id,now)
    local timer=self.timers and self.timers[id];if not timer or not timer.paused or timer.stopped then return end
    timer.ends=now+timer.remaining;timer.paused=nil;timer.remaining=nil
    self:TimerApply(id,timer);self:TimerPlanChanged(now)
end
