local M=MortoizesRaidCooldowns
-- Followers see DBM's opening timers before the paced first plan arrives.
-- Keep their local timing evidence so pause/stop/update still apply to that plan.
function M:RememberEncounterTimer(id,key,duration,now,boss,count,kind)
    local observed=self.observedEncounter
    if self:IsCoordinator() or not observed or observed.boss~=boss or not self:Finite(key) or not self:Finite(duration) or duration<0 or duration>1800 or not self:AcceptEncounterTimer(boss,key,kind) then return end
    local relevant=false;local b=self.catalogBosses[boss]
    for _,rule in ipairs(b and b.rules or {}) do if rule.timer==key then relevant=true;break end end
    if not relevant then return end
    self.observedTimers=self.observedTimers or {};self.observedCounts=self.observedCounts or {}
    if not self.observedTimers[id] then
        local count,oldest,stamp=0,nil,math.huge
        for k,v in pairs(self.observedTimers) do count=count+1;if v.at<stamp then oldest=k;stamp=v.at end end
        if count>=64 then self.observedTimers[oldest]=nil end
    end
    local old=self.observedTimers[id]
    if old and old.at==now and old.duration==duration then return end
    local n=count or old and old.ends>now and old.count or (self.observedCounts[key] or 0)+1
    self.observedCounts[key]=n
    self.observedTimers[id]={key=key,count=n,ends=now+duration,at=now,duration=duration}
end
function M:RememberTimerChange(event,id,now,elapsed,total)
    local t=self.observedTimers and self.observedTimers[id];if not t then return end
    if event=="stop" then t.stopped=true
    elseif event=="pause" and not t.paused then t.remaining=math.max(0,t.ends-now);t.paused=true
    elseif event=="resume" and t.paused then t.ends=now+t.remaining;t.paused=nil
    elseif event=="update" and self:Finite(elapsed) and self:Finite(total) and elapsed>=0 and total>=elapsed then t.ends=now+total-elapsed;if t.paused then t.remaining=total-elapsed end end
end
function M:BindObservedTimers()
    for _,t in ipairs(self.tasks) do if t.trigger=="timer" and not t.called and t.state~="FINAL" then
        for id,timer in pairs(self.observedTimers or {}) do
            if timer.key==t.key and timer.count==t.occurrence then
                t.timer=id;t.timerOccurrence=timer.count;self.timers[id]=self:Copy(timer)
                if timer.paused or timer.stopped then t.due=nil elseif t.due then t.due=timer.ends+t.offset end
                break
            end
        end
    end end
end
