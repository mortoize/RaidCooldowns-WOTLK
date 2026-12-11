local M=MortoizesRaidCooldowns
function M:Evidence(t,e)
    if #t.evidence<96 then t.evidence[#t.evidence+1]={time=e.time,event=e.event,spell=e.spell,source=e.source,target=e.target}
    else t.dropped=(t.dropped or 0)+1 end
end
function M:PublishResult(t)
    if self.simulation or self.raidSetup or not self.active then return end
    local F=MortoizesRaidFails
    if not F or type(F.GetEncounterSnapshot)~="function" then return end
    local snapshot=F:GetEncounterSnapshot()
    if not snapshot or tostring(snapshot.boss)~=self.active.boss or tonumber(snapshot.mode)~=self.active.mode then return end
    if not self:Finite(snapshot.started) or math.abs(snapshot.started-self.active.started)>10 then return end
    if self.PublishFailsV2 and self:PublishFailsV2(t,snapshot) then return end
    if type(F.PublishAssignmentResult)~="function" then return end
    local ok,accepted,why=pcall(F.PublishAssignmentResult,F,{schemaVersion=1,pullId=snapshot.pullId,
        assignmentId="MRC:"..t.id,planRevision=self.active.revision,resultRevision=t.resultRevision,
        coordinatorEpoch=self.active.coordinatorEpoch or self.epoch or 0,result=t.result,
        casterGUID=t.primary,targetGUID=self:Resolve(t.target),spellFamily=t.family,producerVersion=self.version,reason=t.reason})
    t.exported=ok and accepted==true;t.exportError=not ok and "api_error" or why
end
function M:FinishTask(t,result,reason,now)
    if t.state=="FINAL" then return end
    t.state="FINAL";t.result=result;t.reason=reason;t.finished=now;t.resultRevision=(t.resultRevision or 0)+1
    self:PublishResult(t);self:Dirty()
end
function M:Observe(e)
    if self.ObserveMana then self:ObserveMana(e) end
    local castFamilies=self.castFamilies[e.spell];local auraFamilies=self.auraFamilies[e.spell]
    local lock=self.lockoutSpells[e.spell]
    if not castFamilies and not auraFamilies and not lock then return end
    if lock and e.target and (e.event=="SPELL_AURA_APPLIED" or e.event=="SPELL_AURA_REFRESH") then
        self.lockouts=self.lockouts or {};self.lockouts[e.target]=self.lockouts[e.target] or {};self.lockouts[e.target][e.spell]=e.time+lock
    end
    if castFamilies and (e.event=="SPELL_CAST_SUCCESS" or e.event=="SPELL_RESURRECT") and self.roster[e.source] then
        for _,family in ipairs(castFamilies) do
            local old=self.caps[e.source] and self.caps[e.source][family];local a=self.abilities[family]
            -- DSac alone does not prove 2/2 DG. An unknown DG rank stays unknown.
            local known=family~="DG" or (old and old.known and old.source~="estimated" and old.source~="catalog") or false
            local cd=old and old.cd or a.cd
            self:SetCapability(e.source,family,known,e.time+cd,cd,e.time,"observed")
        end
    end
    if self.ObserveTransfer then self:ObserveTransfer(e) end
    if not self.active then return end
    for _,t in ipairs(self.tasks) do
        if t.due and t.state~="FINAL" and e.time>=t.due-t.lead-2 and e.time<=t.due+t.window+2 then
            local a=self.abilities[t.family];local isCast,isAura=false,false
            if castFamilies then for _,f in ipairs(castFamilies) do if f==t.family then isCast=true end end end
            if auraFamilies then for _,f in ipairs(auraFamilies) do if f==t.family then isAura=true end end end
            if isCast and a.resurrect and e.event=="SPELL_RESURRECT" and e.source==t.primary and e.target==self:Resolve(t.target) then
                t.cast=t.cast or e.time;t.castTarget=e.target;self:Evidence(t,e);self:FinishTask(t,"SUCCESS","OBSERVED_RESURRECTION_OFFER",e.time)
            end
            if isCast and a.healOnly and not self:IsManaTask(t) and e.event=="SPELL_HEAL" and e.source==t.primary and e.target==self:Resolve(t.target) then
                self:Evidence(t,e);self:FinishTask(t,"SUCCESS","OBSERVED_HEAL",e.time)
            end
            if isAura and a.applyOnly and (e.event=="SPELL_AURA_APPLIED" or e.event=="SPELL_AURA_REFRESH") and e.source==t.primary and e.target==self:Resolve(t.target) then
                self:Evidence(t,e);self:FinishTask(t,"SUCCESS","OBSERVED_APPLICATION",e.time)
            end
            if isCast and e.source==t.primary and e.event=="SPELL_CAST_SUCCESS" then
                if not t.cast then t.cast=e.time;t.castTarget=e.target end
                self:Evidence(t,e)
                if a.transfer and e.target==self:Resolve(t.target) then self:FinishTask(t,"SUCCESS","OBSERVED_TRANSFER_CAST",e.time) end
            end
            if isAura and t.primary and e.target and (e.source==t.primary or (e.event=="SPELL_AURA_REMOVED" and t.coverage[e.target])) then
                local intervals=t.coverage[e.target]
                if e.event=="SPELL_AURA_APPLIED" or e.event=="SPELL_AURA_REFRESH" then
                    if not intervals then
                        local count=0;for _ in pairs(t.coverage) do count=count+1 end
                        if count<80 then intervals={};t.coverage[e.target]=intervals else t.gap="COVERAGE_CAPACITY";intervals={} end
                    end
                    local last=intervals[#intervals]
                    if not last or last.stop then if #intervals<8 then intervals[#intervals+1]={start=e.time,source=e.source} end end
                elseif e.event=="SPELL_AURA_REMOVED" and intervals then
                    local last=intervals[#intervals];if last and not last.stop and (not e.source or e.source==last.source) then last.stop=e.time end
                end
                self:Evidence(t,e)
            end
        end
    end
end
function M:CaptureTargets(t)
    t.expected={}
    if t.target=="raid" then
        for guid,r in pairs(self.roster) do if r.online and not r.dead then t.expected[#t.expected+1]=guid end end
    else local guid=self:Resolve(t.target);if guid then t.expected[1]=guid end end
end
function M:Evaluate(t,now,ending)
    if self.IsManaTask and self:IsManaTask(t) then
        if t.cast and not ending and now<t.cast+math.max(self.abilities[t.family].duration,15)+2 then return end
        self:FinishTask(t,"UNKNOWN",t.cast and "MANA_GAIN_NOT_OBSERVED" or "MANA_CAST_NOT_OBSERVED",now);return
    end
    if not t.expected then self:CaptureTargets(t) end
    local covered,observed=0,0
    for _,guid in ipairs(t.expected) do
        local intervals=t.coverage[guid]
        if intervals and #intervals>0 then observed=observed+1 end
        local cursor=t.due
        for _,v in ipairs(intervals or {}) do
            -- Only measured continuity; the ability's nominal duration never fills a missing aura.
            if v.start<=cursor+0.15 and (v.stop or now)>=cursor then cursor=math.max(cursor,v.stop or now) end
        end
        if cursor>=t.due+t.window then covered=covered+1 end
    end
    t.covered=covered;t.expectedCount=#t.expected;t.observed=observed
    if #t.expected>0 and covered==#t.expected and not t.gap then self:FinishTask(t,"SUCCESS","OBSERVED_WINDOW",now)
    elseif t.gap then self:FinishTask(t,"UNKNOWN",t.gap,now)
    elseif t.cast and t.target~="raid" and t.castTarget and self:Resolve(t.target) and t.castTarget~=self:Resolve(t.target) and t.family~="DSAC" then
        self:FinishTask(t,"DEVIATION","OTHER_TARGET",now)
    elseif t.cast and observed>0 and observed==#t.expected then self:FinishTask(t,"DEVIATION","PARTIAL_WINDOW",now)
    elseif not t.cast and t.called and t.opportunityKnown and not t.opportunityLost then self:FinishTask(t,"DEVIATION","MISSED_KNOWN_OPPORTUNITY",now)
    else self:FinishTask(t,"UNKNOWN",t.cast and "CAST_WITHOUT_FULL_COVERAGE" or "NOT_OBSERVED",now) end
end
function M:ActivateBackup(t,now,manual)
    if not self:IsCoordinator() or not t.backup or t.backupUsed or t.cast or not t.due or now>t.due+t.window or t.state=="FINAL" then return false end
    if self.TaskTankGate and not self:TaskTankGate(t,now) then return false end
    local ok=self:Available(t.backup,t.family,now,now);if not ok then return false end
    t.original=t.primary;t.primary=t.backup;t.backup=nil;t.backupUsed=true;t.reason=manual and "MANUAL_BACKUP" or "PRIMARY_UNAVAILABLE"
    self:Evidence(t,{time=now,event=t.reason,source=t.primary})
    -- Reserve the promoted assignee without bringing the cast window forward.
    t.called=now>=t.due;t.promoted=true;t.prewarn=true
    self:Allocate(self.tasks,now);self:PlanChanged();local submitted=self:Alert(t,now>=t.due)
    if not submitted then t.called=false;t.prewarn=false;t.alertAttempts=0;t.alertRetryAt=now+0.5 end
    self:Dirty();return true
end
function M:Tick(now)
    if not self.active then return end
    self:FlushTimerStops(now)
    for _,t in ipairs(self.tasks) do
        if t.state~="FINAL" and t.due then
            if t.expected then for _,guid in ipairs(t.expected) do
                local target=self.EncounterEntity and self:EncounterEntity(guid) or self.roster[guid]
                if not target or not target.online or target.dead and not self.abilities[t.family].resurrect then t.gap=t.gap or "TARGET_UNAVAILABLE" end
            end end
            if self.abilities[t.family].resurrect then
                local target=self.roster[self:Resolve(t.target)]
                if target and not target.dead then self:FinishTask(t,"CANCELLED","TARGET_ALREADY_ALIVE",now) end
            end
            local allowed,why=t.state~="FINAL",nil
            if allowed and self.TaskTankGate then allowed,why=self:TaskTankGate(t,now) end
            t.tankGate=not allowed and why or nil
            if allowed and t.primary and now<=t.due+t.window and now>=t.due-t.lead and not t.prewarn and now>=(t.prewarnRetryAt or 0) then
                self:CaptureTargets(t)
                t.prewarn=now>=t.due or self:Alert(t,false)==true
                if not t.prewarn then t.prewarnRetryAt=now+0.5 end
            end
            if allowed and t.primary and now<=t.due+t.window and now>=t.due and not t.called and now>=(t.alertRetryAt or 0) and (t.alertAttempts or 0)<3 then
                t.alertAttempts=(t.alertAttempts or 0)+1
                if now>t.due+1 then t.gap="LATE_ADDON_CALL" end
                if self:Alert(t,true) then t.called=true;t.state="CALLED";t.callAt=now;t.notificationFailure=nil
                else t.alertRetryAt=now+0.5;t.notificationFailure=true;if t.alertAttempts>=3 then t.gap="CALL_DELIVERY_FAILED" end end
            end
            if self.ObserveOpportunity then self:ObserveOpportunity(t,now) end
            local r=t.primary and self.roster[t.primary]
            if allowed and self:IsCoordinator() and now>=t.due-t.lead and now<=t.due+t.window and (not r or r.dead or not r.online) then self:ActivateBackup(t,now,false) end
            if now>=t.due+t.window+0.5 then self:Evaluate(t,now) end
        end
    end
end
function M:EndPull(result,now)
    if not self.active then return end
    if self.StopEncounterCountdowns then self:StopEncounterCountdowns() end
    if self.ReleaseParallelMarks then self:ReleaseParallelMarks()end
    for _,t in ipairs(self.tasks) do
        if t.state~="FINAL" then
            if t.due and now>=t.due+t.window then self:Evaluate(t,now,true)
            else self:FinishTask(t,"CANCELLED","ENCOUNTER_END",now) end
        end
        if not t.exported then self:PublishResult(t) end
    end
    if not self.simulation then
        table.insert(self.history,1,{boss=self.active.boss,mode=self.active.mode,result=result,epoch=self.epoch,tasks=self:Copy(self.tasks),revision=self.active.revision})
        while #self.history>20 do table.remove(self.history) end
    end
    for i=#(self.outbox or {}),1,-1 do if self.autoCallPackets and self.autoCallPackets[self.outbox[i]] then table.remove(self.outbox,i) end end
    self.autoCallPackets=nil
    self.active=nil;self.autoState=nil;self.encounterUnits=nil;self.armed=false;self.planDirty=false;self.db.interrupted=nil;self:Dirty()
end
