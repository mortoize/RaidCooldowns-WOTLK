local M=MortoizesRaidCooldowns
-- Isolated engine: production handlers, synthetic inputs, no live state or transport.
function M:StopEncounterTest(reason)
    local s=self.encounterTest;if not s then return end
    s.engine:StopNativeTimer();s.running=false;s.reason=reason or "STOPPED";self:Dirty()
end
function M:StartEncounterTest()
    if self.active or self.observedEncounter or InCombatLockdown() then return false end
    if not self.raidSetup and not self:LoadRaidSetup(self:DefaultSampleSize()) then return false end
    local sample=self.raidSetup;local first=self:ViewedRaid().bosses[1]
    local boss=sample.personalBoss or first and first.id;sample.personalBoss=boss
    if not self.catalogBosses[boss] or #self.catalogBosses[boss].rules==0 then self:Print(self:Text("No encounter templates for this boss.","Ehhez a bosshoz nincs encounter-sablon."));return false end
    self:StopEncounterTest();self:StopPresentation()
    if not self:EnsureNativeDBM() then return false end
    local engine=setmetatable({}, {__index=function(t,k)
        local v=M[k];if type(v)=="function" then return v end
        -- Never inherit the live runtime. Only static definitions are shared.
        if k=="schema" then return v end
        if k=="abilityLabels" or k=="abilities" or k=="castFamilies" or k=="auraFamilies" or k=="lockoutSpells" or k=="warningNames" or k=="catalogBosses" or k=="catalogRaids" or k=="supportBoss" or k=="personalDefenses" then return v end
    end})
    engine.db=self:Copy(self.db);engine.db.history={};engine.history=engine.db.history
    engine.rosterKind=sample.size==5 and "party" or "raid"
    engine.SetupMode=function() return sample.mode end
    for _,field in ipairs({"raidTargets","raidTransferTargets","raidTricksTargets","raidPullTargets","raidBurst","raidBurstDelay","raidDisabled","raidOrders","raidThresholds"}) do
        engine.db[field]=self:Copy(sample[field] or {})
    end
    for field,saved in pairs({bindings="raidBindings",exclusions="raidExclusions"}) do
        local rows={}
        for key,value in pairs(sample[field] or {}) do
            local bossID,rule=key:match("^(.+):(%d+)$")
            if bossID then
                local scope=self:RuleStorageKey(bossID,sample.mode)
                rows[scope]=rows[scope] or {};rows[scope][rule]=self:Copy(value)
            end
        end
        engine.db[saved]=rows
    end
    engine.db.enabled=true;engine.db.callView=self.encounterTestOwn and "self" or "all"
    engine.roster=self:Copy(sample.roster);engine.caps=self:Copy(sample.caps);engine.tasks={};engine.revision=0;engine.outbox={};engine.lockouts={};engine.tankDefenses={}
    engine.selfGUID=sample.viewGUID or "SAMPLE1";engine.leaderGUID=engine.selfGUID;engine.epoch=time();engine.simulation=true
    engine.nativeDBM=self.nativeDBM
    engine.IsCoordinator=function() return true end
    engine.Queue=function() end;engine.PlanChanged=function() end;engine.PublishResult=function() end;engine.ObserveOpportunity=function() end
    engine.SendAutoCall=function() return false end;engine.LiveCooldownContext=function() return true end
    engine.EncounterUnitScan=function(e) local own=e.roster[e.selfGUID];if own and own.role=="TANK" then return own.name end;for _,r in pairs(e.roster) do if r.mainTank then return r.name end end end
    engine.PaladinAMAllowed=function(_,r,rule) return M:PaladinAMAllowed(r,rule) end
    local s={sample=sample,engine=engine,started=GetTime(),events={},index=1,log={},running=true,boss=boss,casts={}}
    engine.StartNativeTimer=function(e,due,label,now) return M.StartNativeTimer(e,due,"TEST: "..label,now) end
    engine.StartCallTimer=function(e,index,t,label,now,cfg) return M.StartCallTimer(e,index,t,"TEST: "..label,now,cfg) end
    engine.ShowAlert=function(e,text,urgent,context)
        if not text then return false,"no_text" end
        s.log[#s.log+1]=string.format("%.1fs %s",GetTime()-s.started,text)
        if #s.log>40 then table.remove(s.log,1) end
        context=context or {settings=e:NotificationSettings({notificationKey="default"})};context.immediate=true
        M:Dirty();return M:ShowAlert("TEST: "..text,urgent,context)
    end
    -- Known synthetic reports stay fresh; cooldown changes are still real engine observations.
    for _,caps in pairs(engine.caps) do for _,c in pairs(caps) do c.source="estimated" end end
    for g,r in pairs(engine.roster) do if r.role=="TANK" then engine.tankDefenses[g]={};for _,d in ipairs(engine.personalDefenses[r.class] or {}) do local c=engine.caps[g][d.family];engine.tankDefenses[g][d.id]={known=c and c.known or false,ready=0,active=0,stamp=GetTime()} end end end
    local definition=self.catalogBosses[boss];local zone=self.catalogRaids[definition.raid]
    if zone and zone.kind=="party" then
        if sample.size~=5 or sample.mode~=2 then return false end
        local rows={}
        for _,entry in ipairs(self:BuildRaidAssignments(zone.id)) do if entry.boss.id==boss then
            for _,row in ipairs(entry.rows) do rows[row.rule.id]=self:Copy(row.candidates) end
        end end
        engine.configOwner=engine.selfGUID;engine.dungeonZone=zone.id
        engine.publishedDungeonPlan={raid=zone.id,mode=2,overview={[boss]=rows}}
        engine.observedEncounter={boss=boss,mode=2}
        engine:PrepareDungeonCalls(engine.observedEncounter)
        s.dungeonSource=string.format("0xF130%06X000001",definition.npcs[1])
    else
        local ok=engine:BeginAutomatic(boss,sample.mode,GetTime(),time());if not ok then return false end
    end
    local n=0
    for cycle=1,2 do for _,rule in ipairs(self.catalogBosses[boss].rules) do if engine:RuleEnabled(rule,sample.mode) then
        n=n+1;s.events[#s.events+1]={at=2+(n-1)*12,rule=rule,cycle=cycle}
    end end end
    s.duration=2+n*12+12;self.encounterTest=s;self:Dirty();return true
end
function M:InjectEncounterTestEvent()
    local s=self.encounterTest;if not s or not s.running then return false end
    local item=s.events[s.index];if not item then return false end
    s.index=s.index+1;local e=s.engine;local r=item.rule;local now=GetTime()
    local target
    for g,p in pairs(e.roster) do if (r.onlyTank and p.role=="TANK") or (not r.onlyTank and p.role=="DPS") then target=g;break end end
    if s.dungeonSource then e:ObserveDungeonMechanic(r.event,s.dungeonSource,target,r.spells[1],now)
    elseif r.transfer then e:UpdateTransfers(now)
    elseif r.timer then e:AutoTimer("TEST"..s.index,r.timer,6,now,s.boss,item.cycle,"test",(r.kind or "cd"):match("[^,]+"))
    elseif r.event and r.spells and r.spells[1] then e:AutoCombat(r.event,target,target,r.spells[1],r.stacks or 1,now)
    else e:NewAutoTask(r,now+6,r.target,now) end
    s.log[#s.log+1]=string.format("%.1fs EVENT %s",now-s.started,r.id)
    if #s.log>40 then table.remove(s.log,1) end
    self:Dirty();return true
end
function M:UpdateEncounterTest(now)
    local s=self.encounterTest;if not s or not s.running then return end
    if InCombatLockdown() or self.active or self.observedEncounter then self:StopEncounterTest("LIVE_COMBAT");return end
    if self.raidSetup~=s.sample or self.raidSetup.personalBoss~=s.boss then self:StopEncounterTest("SAMPLE_CHANGED");return end
    if s.events[s.index] and now-s.started>=s.events[s.index].at then self:InjectEncounterTestEvent() end
    local e=s.engine
    if s.dungeonSource then
        if now-s.started>=s.duration then self:StopEncounterTest("COMPLETE") end
        return
    end
    for g,defs in pairs(e.tankDefenses) do for id,d in pairs(defs) do local c=e.caps[g]["SELF_"..id];d.stamp=now;if c then d.ready=c.ready;c.stamp=now end end end
    e:UpdateTransfers(now);e:UpdateAutoTasks(now);e:Tick(now);e:RefreshCountdown(now)
    if self.encounterTestCast~=false then for _,t in ipairs(e.tasks) do if t.called and not s.casts[t.id] and now>=(t.callAt or now)+1 then
        s.casts[t.id]=true;local a=e.abilities[t.family]
        e:Observe({time=now,event="SPELL_CAST_SUCCESS",source=t.primary,target=e:Resolve(t.target),spell=a.cast})
    end end end
    if now-s.started>=s.duration then self:StopEncounterTest("COMPLETE") end
end
function M:EncounterTestText()
    local s=self.encounterTest;if not s then return self:Text("No encounter test.","Nem futott encounter-teszt.") end
    local lines={s.boss.." / "..(s.running and "RUNNING" or s.reason).." / "..(s.index-1).."/"..#s.events}
    for _,t in ipairs(s.engine.tasks) do if not t.waitingTemplate then lines[#lines+1]=t.family.." -> "..s.engine:DisplayName(t.primary).." / "..t.target.." / "..(t.alertNow and t.alertNow.result or t.problem or t.state) end end
    lines[#lines+1]=table.concat(s.log,"\n");return table.concat(lines,"\n")
end
function M:EncounterTestOptions()
    return {type="group",inline=true,order=7,name=self:Text("Encounter event test","Encounter-eseményteszt"),args={
        note={type="description",order=0,name=self:Text("Synthetic two-cycle template test, NOT actual boss timing/replay. Uses the selected boss template and 5/10/25 sample roster. Production assignment, event, timer, cooldown and DBM handlers; no raid messages, live history or RaidFails exports. Tank gates still apply; unknown tank defenses may block externals.","Szintetikus, kétkörös sablonteszt, NEM valódi boss-időzítés/replay. A kiválasztott bosssablont és 5/10/25 fős névsort használja. Valódi kiosztás-, esemény-, időzítő-, CD- és DBM-kód; nincs raidüzenet, éles pullnapló vagy RaidFails-export. A tankvédelmi kapuk megmaradnak, ismeretlen saját CD blokkolhat externalt.")},
        start={type="execute",dialogControl=self:NotificationTestControl(),order=1,name=self:Text("Start encounter test","Encounter-teszt indítása"),func=function() self:StartEncounterTest() end,disabled=InCombatLockdown},
        next={type="execute",dialogControl=self:NotificationTestControl(),order=2,name=self:Text("Next event now","Következő esemény most"),func=function() self:InjectEncounterTestEvent() end},
        stop={type="execute",dialogControl=self:NotificationTestControl(),order=3,name=self:Text("Stop encounter test","Encounter-teszt leállítása"),func=function() self:StopEncounterTest() end},
        cast={type="toggle",order=4,name=self:Text("Simulate assigned casts","Kiosztott castok szimulálása"),get=function() return self.encounterTestCast~=false end,set=function(_,v) self.encounterTestCast=v end},
        own={type="toggle",order=5,name=self:Text("Only selected test player's calls (next run)","Csak a kiválasztott tesztjátékos calljai (következő futás)"),get=function() return self.encounterTestOwn end,set=function(_,v) self.encounterTestOwn=v end},
        status={type="input",multiline=12,width="full",order=6,name=self:Text("Event / assignment log","Esemény- / kiosztásnapló"),get=function() return self:EncounterTestText() end,set=function() end}}}
end
