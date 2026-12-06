local M=MortoizesRaidCooldowns
function M:RegisterFailsSource()
    local F=MortoizesRaidFails
    if not F or not F.GetCapabilities or not F.RegisterIncidentSource or not F.PublishExternalIncident then return end
    local ok,c=pcall(F.GetCapabilities,F);if not ok or not c or c.externalIncidents~=2 then return end
    if self.failsSource==F then return F end
    local success,accepted=pcall(F.RegisterIncidentSource,F,"MRC",{version=self.version,displayName="Raid Cooldowns",rules={assignment={name="Cooldown assignment",severity="MEDIUM",description="Observed assignment outcome; review opportunity and evidence before attributing responsibility."}}})
    if success and accepted then self.failsSource=F;return F end
end
function M:PublishFailsV2(t,snapshot)
    local F=self:RegisterFailsSource();if not F then return false end
    local result=t.result
    if result=="DEVIATION" then result=t.reason=="MISSED_KNOWN_OPPORTUNITY" and "MISSED" or t.reason=="OTHER_TARGET" and "WRONG_TARGET" or "DEVIATION" end
    local evidence={}
    for _,e in ipairs(t.evidence or {}) do if #evidence<24 and e.time>=snapshot.started then evidence[#evidence+1]={time=e.time,event=e.event,spellId=e.spell,sourceGUID=e.source,destGUID=e.target} end end
    local target=self:Resolve(t.target);if not self.roster[target or ""] then target=nil end
    local caster=t.primary and self.roster[t.primary] and t.primary or nil
    local spell=self.warningNames[t.family] or self:FamilyName(t.family) or t.family
    local instruction=self:TaskInstruction(t)
    local targetText=t.target=="raid" and "Raid" or target and self.roster[target].name or tostring(t.target or "Unspecified target")
    local explanations={NOT_OBSERVED="Cast/application was not observed; usable opportunity was not established.",CAST_WITHOUT_FULL_COVERAGE="A cast was observed, but complete effect coverage was not established.",MISSED_KNOWN_OPPORTUNITY="The call was delivered and usable opportunity was observed, but no assigned cast was observed.",OTHER_TARGET="The assigned spell was cast on another target.",PARTIAL_WINDOW="The observed effect covered only part of the assigned window.",CALL_DELIVERY_FAILED="The addon could not deliver the assignment call.",LATE_ADDON_CALL="The addon delivered the assignment call late.",TARGET_UNAVAILABLE="The assigned target became unavailable.",ENCOUNTER_END="Encounter ended before this assignment was due."}
    local reason=(not caster and "No eligible caster was assigned. " or "")..(explanations[t.reason] or tostring(t.reason or "Observation incomplete"))
    reason=spell.." - "..targetText..": "..reason
    local ok,accepted,why=pcall(F.PublishExternalIncident,F,{apiVersion=2,sourceId="MRC",sourceVersion=self.version,pullId=snapshot.pullId,ruleId="assignment",
        eventId="MRC:"..t.id,revision=t.resultRevision,occurredAt=t.finished or GetTime(),result=result,involvedGUIDs=caster and {caster} or {},reason=reason,
        assignment={assignmentId=t.id,planRevision=self.active.revision,coordinatorEpoch=self.active.coordinatorEpoch or self.epoch or 0,
            spellFamily=t.family,spellName=spell,assignmentName=t.autoRule and t.autoRule.label or instruction or spell,instruction=instruction,targetText=targetText,
            expectedCasterGUID=caster,expectedTargetGUID=target,windowStart=t.due,windowEnd=t.due and t.due+t.window,
            observedCastAt=t.cast,opportunity=t.opportunityKnown and "known" or "unknown"},evidence=evidence})
    t.exported=ok and accepted==true;t.exportError=not ok and "api_error" or why
    return true
end
function M:ObserveOpportunity(t,now)
    if not GetSpellCooldown or not GetSpellInfo then return end
    if t.primary~=self.selfGUID or t.cast or not t.called or not t.due or now>t.due+t.window then return end
    local a=self.abilities[t.family];local usable=IsUsableSpell and IsUsableSpell(GetSpellInfo(a.cast))
    local start,duration,enabled=GetSpellCooldown(a.cast)
    local good=HasFullControl and HasFullControl() and usable and not UnitIsDeadOrGhost("player") and UnitIsConnected("player") and enabled~=0 and (not duration or duration<=1.6 or start+duration<=now)
    local target=self:Resolve(t.target);local r=target and self.roster[target]
    if t.target~="raid" and target~=self.selfGUID then good=good and r and r.unit and IsSpellInRange and IsSpellInRange(GetSpellInfo(a.cast),r.unit)==1 end
    if t.tankGate or t.gap or not good or t.opportunityLast and now-t.opportunityLast>0.5 then t.opportunityLost=true end
    t.opportunityFirst=t.opportunityFirst or now;t.opportunityLast=now
    t.opportunityKnown=not t.opportunityLost and now-t.opportunityFirst>=math.max(0.5,t.window-0.5) or false
end
