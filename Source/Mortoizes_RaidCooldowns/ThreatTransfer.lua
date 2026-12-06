local M=MortoizesRaidCooldowns
local families={"MD","TOT","HYST"}
-- Fixed-size encounter-only counters; no combat log history or UI refresh per hit.
function M:RecordTransferDamage(event,source,spell,school,amount)
    if not self.autoState or not self:IsCoordinator() or not self.roster[source] then return end
    if event=="SWING_DAMAGE" then amount=spell;school=1
    elseif event~="SPELL_DAMAGE" and event~="SPELL_PERIODIC_DAMAGE" and event~="RANGE_DAMAGE" then return end
    if not self:Finite(amount) or amount<=0 then return end
    local bucket=math.floor(GetTime()/5)
    self.transferDamage=self.transferDamage or {};local d=self.transferDamage[source] or {};self.transferDamage[source]=d
    local slot=bucket%6+1;local b=d[slot]
    if not b or b.at~=bucket then b={at=bucket,total=0,physical=0};d[slot]=b end
    b.total=b.total+amount
    if school==1 then b.physical=b.physical+amount end
end
function M:TransferRecipientAllowed(family,caster,guid,r,manual)
    if not r or not r.online or r.dead or guid==caster and family~="HYST" then return false end
    if family=="HYST" then
        if not self:IsHysteriaTarget(r,manual) then return false end
        if r.unit and UnitBuff then for i=1,40 do
            local name,_,_,_,_,_,_,_,_,_,id=UnitBuff(r.unit,i);if not name then break end
            if id==49016 or id==12292 then return false end
        end end
    else
        if not self:IsTransferDPS(r) then return false end
        if r.unit and UnitDetailedThreatSituation then
            local tanking,_,percent=UnitDetailedThreatSituation(r.unit,"boss1")
            if tanking or percent and percent>=80 then return false end
        end
    end
    return true
end
function M:TransferCandidates(family,caster,roster,manual)
    local physical=family=="HYST"
    local candidates={}
    for guid,r in pairs(roster) do
        if self:TransferRecipientAllowed(family,caster,guid,r,manual) then
            local damage=0
            if not self.raidSetup then for _,b in pairs(self.transferDamage and self.transferDamage[guid] or {}) do
                local age=math.floor(GetTime()/5)-b.at
                if age>=0 and age<6 then damage=damage+(physical and b.physical or b.total) end
            end end
            local rank=physical and (self:HysteriaRank(r) or 0) or 0
            candidates[#candidates+1]={guid=guid,name=r.name,damage=damage,rank=rank}
        end
    end
    table.sort(candidates,function(a,b)
        if a.rank~=b.rank then return a.rank>b.rank end
        if a.damage~=b.damage then return a.damage>b.damage end
        return a.name<b.name
    end)
    return candidates
end
function M:TransferDPS(family,caster,roster)
    local candidates=self:TransferCandidates(family,caster,roster)
    return candidates[1] and candidates[1].guid
end
function M:TransferRuleScope(boss)
    if boss and not boss.support and not boss.navigationOnly then
        for _,rule in ipairs(boss.rules or {}) do if rule.transfer then return boss end end
    end
    return self.supportBoss
end
function M:CommandTransferTarget(family,caster,boss)
    local b=self:TransferRuleScope(self.catalogBosses[boss or ""])
    for _,rule in ipairs(b.rules) do if rule.transfer and rule.families[1]==family then
        local casts=self.groupCombat and self.groupCombat.transferCasts or self.transferCasts
        local repeated=casts and casts[caster..family]
        return self:TransferTarget(rule,caster,repeated,self.roster,self:SetupMode())
    end end
end
function M:TransferPlayerLabel(rule,caster)
    local roster=self:SetupData()
    local first=self:TransferTarget(rule,caster,false,roster,self:SetupMode())
    if rule.families[1]=="HYST" then return " > "..(first and roster[first].name or "?") end
    local nextTarget=self:TransferTarget(rule,caster,true,roster,self:SetupMode())
    return " > "..(first and roster[first].name or "?").." / "..(nextTarget and roster[nextTarget].name or "?")
end
function M:InitTransfers()
    self.db.raidTransferTargets=self.db.raidTransferTargets or {}
    self.db.raidTricksTargets=self.db.raidTricksTargets or {}
    self.db.raidPullTargets=self.db.raidPullTargets or {}
end
function M:PullTargetSetting(rule,caster,roster,mode)
    local own=self:PersonalPlanValue("raidPullTargets",rule.boss,rule.id,caster,mode);if own~=nil then return own end
    local perPlayer=self:RuleSetting("raidPullTargets",rule.boss,rule.id,mode)
    local name=caster and roster[caster] and roster[caster].name
    return name and perPlayer and perPlayer[name]
end
function M:TransferPullTarget(rule,caster,roster,mode)
    local chosen=self:PullTargetSetting(rule,caster,roster,mode)
    if chosen and chosen~="" then
        for guid,r in pairs(roster) do if r.name==chosen and guid~=caster and r.online and not r.dead and self:IsAssignmentTank(r) then return guid end end
        return -- An explicit unavailable tank must not silently become another tank.
    end
    return self:TransferMainTank(roster,caster)
end
function M:TricksTargetSetting(rule,caster,roster,mode)
    local own=self:PersonalPlanValue("raidTricksTargets",rule.boss,rule.id,caster,mode);if own~=nil then return own end
    local perPlayer=self:RuleSetting("raidTricksTargets",rule.boss,rule.id,mode)
    local name=caster and roster[caster] and roster[caster].name
    if name and perPlayer and perPlayer[name]~=nil then return perPlayer[name] end
    return self:RuleSetting("raidTransferTargets",rule.boss,rule.id,mode)
end
function M:SetTricksTarget(boss,ruleID,caster,value)
    return self:SetCasterTransferTarget("raidTricksTargets",boss,ruleID,caster,value)
end
function M:SetPullTarget(boss,ruleID,caster,value)
    return self:SetCasterTransferTarget("raidPullTargets",boss,ruleID,caster,value)
end
-- MD/Tricks are standing assignments. An edit replaces this caster's choice
-- throughout the raid, including N/HC of the same raid size. Keep the existing
-- per-boss cells so snapshot/proposal validation retains its original contract.
function M:TransferSettingDestinations(boss,rule,mode)
    local b=self.catalogBosses[boss];local out,seen={},{}
    local raid=b and not b.support and self.catalogRaids[b.raid] or self:ViewedRaid()
    local party=raid and raid.kind=="party" or self.raidSetup and self.raidSetup.size==5 or not self.raidSetup and self.rosterKind=="party"
    local modes=party and {mode} or (mode==1 or mode==3) and {1,3} or {2,4}
    local function add(scope,r)
        for _,m in ipairs(modes) do local key=self:RuleStorageKey(scope.id,m)..":"..r.id
            if not seen[key] then seen[key]=true;out[#out+1]={boss=scope.id,rule=r.id,mode=m} end
        end
    end
    if not b or not rule.transfer or rule.families[1]~="MD" and rule.families[1]~="TOT" then return {{boss=boss,rule=rule.id,mode=mode}} end
    add(b,rule)
    for _,entry in ipairs(raid and raid.bosses or {}) do local scope=self.catalogBosses[entry.id]
        for _,r in ipairs(scope and scope.rules or {}) do if r.transfer and r.families[1]==rule.families[1] then add(scope,r) end end
    end
    return out
end
function M:SetCasterTransferTarget(field,boss,ruleID,caster,value)
    if not self:CanEditAssignments() or type(value)~="string" then return false end
    local b=self.catalogBosses[boss];local rule=b and b.rules[tonumber(ruleID)]
    local roster=self:SetupData();local r=caster and roster[caster]
    local pull=field=="raidPullTargets"
    if field~="raidTricksTargets" and not pull then return false end
    if not rule or not rule.transfer or not (rule.families[1]=="TOT" or pull and rule.families[1]=="MD") or not r or r.class~=self.abilities[rule.families[1]].class or not r.online or r.dead then return false end
    local valid=value==""
    for _,p in ipairs(self:PlanTargetCandidates(rule,caster,roster,field)) do if p.name==value then valid=true end end
    if not valid then return false end
    local queued=self:ProposePolicyEdit(pull and "I" or "L",boss,ruleID,value,r.name)
    if queued~=nil then return queued end
    for _,dest in ipairs(self:TransferSettingDestinations(boss,rule,self:SetupMode(boss))) do
        self:WritePolicyCell(field,self:RuleStorageKey(dest.boss,dest.mode),dest.rule,{[r.name]=value},r.name)
    end
    self:Dirty();return true
end
function M:AddBossTransfers(boss)
    local found=false;for _,rule in ipairs(boss.rules) do if rule.transfer then found=true end end
    if not found then for _,family in ipairs(families) do
        local id=tostring(#boss.rules+1)
        boss.rules[#boss.rules+1]={id=id,boss=boss.id,label=self.abilityLabels[family],families={family},target="transfer",spells={self.abilities[family].cast},window=4,transfer=true}
    end end
end
function M:TransferTaskOptions(boss,rule,args)
    if not rule.transfer then return end
    local family=rule.families[1];local fixedOpening=family=="MD" or family=="TOT"
    for i,field in ipairs({"raidTargets"}) do
      if not fixedOpening then
        local key=field
        args["transferTarget"..i]={type="select",order=2+i,width=1.5,
            name=self:Text("Recipient (every cast)","Címzett (minden használat)"),
            disabled=function() return not self:CanEditAssignments() end,
            values=function()
                local dps=rule.families[1]=="HYST" or rule.families[1]=="TOT" and key=="raidTransferTargets"
                local v={[""]=dps and self:Text("Automatic: DPS","Automatikus: DPS") or self:Text("Automatic: current tank","Automatikus: aktuális tank")}
                for _,r in pairs(self:SetupData()) do if rule.families[1]~="HYST" or self:IsHysteriaTarget(r,true) then v[r.name]=r.name end end
                return v
            end,
            get=function() return self:RuleSetting(key,boss.id,rule.id,self:SetupMode()) or "" end,
            set=function(_,v)
                local valid=v=="";for _,r in pairs(self:SetupData()) do if r.name==v and (rule.families[1]~="HYST" or self:IsHysteriaTarget(r,true)) then valid=true end end
                if valid then self:SetRuleSetting(key,boss.id,rule.id,v~="" and v or nil) end
            end}
      end
    end
    if fixedOpening then
        for guid,r in pairs(self:SetupData()) do if r.class==self.abilities[family].class and r.online and not r.dead then local caster=guid
            for index,field in ipairs(family=="TOT" and {"raidPullTargets","raidTricksTargets"} or {"raidPullTargets"}) do local slot,key=index,field
                args[(slot==1 and "pull_" or "tricks_")..guid]={type="select",name=r.name..(slot==1 and " - Pull" or " - In Combat"),order=3+slot/10,width=1.5,
                    disabled=function() return not self:CanEditAssignments() end,
                    values=function() local v={};for _,c in ipairs(self:PlanTargetControls(boss.id,rule,caster,self:SetupData(),self:SetupMode(boss.id))[slot].choices) do v[c.value]=c.label end;return v end,
                    get=function() local controls=self:PlanTargetControls(boss.id,rule,caster,self:SetupData(),self:SetupMode(boss.id));return controls[slot].selected end,
                    set=function(_,v) self:SetPlanTarget(boss.id,rule.id,caster,key,v,self:SetupMode(boss.id)) end}
            end
        end end
    end
    if fixedOpening then args.transferOpening={type="description",order=3,name=self:Text("Choose a Pull tank per caster; Auto uses the assigned main tank. MD stays on its selected tank. Each rogue's In Combat target is separate. Changes carry across this raid until edited again.","Válassz Pull tankot kiosztónként; Auto a kijelölt main tank. MD a választott tankon marad. Rogue-onként külön In Combat célpont. A választás a raid minden bossára érvényes az újabb módosításig.")} end
    args.transferNote={type="description",order=5,name=self:Text(
        "MD keeps its Pull tank. Tricks has a separate In Combat DPS target. Hysteria uses one selected physical-DPS recipient on every cast; no Pull/In Combat split. Healers are excluded; caster DPS can receive Tricks.",
        "MD a Pull tankján marad. Tricks külön In Combat DPS-célpontot kap. Hysteria minden használatkor az egyetlen kijelölt fizikai DPS-re megy; nincs Pull/In Combat bontás. Healer kizárva; caster DPS kaphat Tricks-et.")}
    args.transferTest={type="execute",dialogControl=self:NotificationTestControl(),order=6,name=self:Text("Test countdown + request","Visszaszámlálás + kérés teszt"),
        disabled=function() return self.active or InCombatLockdown() end,
        func=function() self:TestTransfer(rule,boss.id) end}
end
function M:TransferMainTank(roster,caster)
    local marked={};for guid,r in pairs(roster) do if r.mainTank then marked[#marked+1]=guid end end
    if #marked>0 then
        if #marked~=1 then return end
        local guid=marked[1];local r=roster[guid]
        return guid~=caster and r.online and not r.dead and guid or nil
    end
    local tanks={};for guid,r in pairs(roster) do if self:IsAssignmentTank(r) then tanks[#tanks+1]=guid end end
    if #tanks==1 then local guid=tanks[1];local r=roster[guid];return guid~=caster and r.online and not r.dead and guid or nil end
end
function M:TransferTarget(rule,caster,repeated,roster,mode)
    roster=roster or self.roster
    local family=rule.families[1]
    if family=="MD" or family=="TOT" and not repeated then return self:TransferPullTarget(rule,caster,roster,mode) end
    local field=family=="HYST" and "raidTargets" or repeated and "raidTransferTargets" or "raidTargets"
    local name=self:PersonalPlanValue(field,rule.boss,rule.id,caster,mode)
    if name==nil then name=self:RuleSetting(field,rule.boss,rule.id,mode) end
    if family=="TOT" and repeated then name=self:TricksTargetSetting(rule,caster,roster,mode) end
    local function valid(guid,r) return (guid~=caster or rule.families[1]=="HYST") and r and r.online and not r.dead and (rule.families[1]~="HYST" or self:IsHysteriaTarget(r,true)) end
    if name and name~="" then
        for guid,r in pairs(roster) do if r.name==name and valid(guid,r) then
            if family=="TOT" or family=="HYST" then return self:TransferRecipientAllowed(family,caster,guid,r,true) and guid or nil end
            return guid
        end end
        return -- Explicit missing/dead target must never silently switch to another DPS.
    end
    if rule.families[1]=="HYST" or rule.families[1]=="TOT" and repeated then
        if family=="HYST" and self.autoState and roster==self.roster then
            local state=self.autoState;state.hysteriaTargets=state.hysteriaTargets or {};local key=rule.boss..":"..rule.id..":"..caster
            local target=state.hysteriaTargets[key]
            if not target then target=self:TransferDPS(family,caster,roster);state.hysteriaTargets[key]=target end
            if target and self:TransferRecipientAllowed(family,caster,target,roster[target]) then return target end
            return -- Once assigned for this encounter, Auto never switches recipients.
        end
        local dps=self:TransferDPS(rule.families[1],caster,roster)
        if dps then return dps end
        return -- Repeated Tricks requires eligible DPS; never silently switch back to a tank.
    end
    return self:TransferMainTank(roster,caster)
end
function M:ObserveTransfer(e)
    if e.event~="SPELL_CAST_SUCCESS" or not self.roster[e.source] then return end
    for _,family in ipairs(self.castFamilies[e.spell] or {}) do if self.abilities[family].transfer and (e.source~=e.target or family=="HYST") then
        self.transferCasts=self.transferCasts or {};self.transferCasts[e.source..family]=e.time
    end end
end
function M:RefreshOwnTransfers(now)
    if now<(self.nextTransferRead or 0) then return end
    self.nextTransferRead=now+1
    local own=self.caps[self.selfGUID];if not own then return end
    local changed=false
    for _,family in ipairs(families) do
        local c=own[family]
        if c and c.known then
            local start,duration,enabled=GetSpellCooldown(GetSpellInfo(self.abilities[family].cast))
            if start and duration then
                -- enabled=0 means the preparation buff has not started its cooldown yet.
                local ready=enabled==0 and now+c.cd or duration>1.6 and start+duration or now
                if math.abs(math.max(now,c.ready)-ready)>0.25 or now-c.stamp>7 then
                    self:SetCapability(self.selfGUID,family,true,ready,c.cd,now,"self");self:QueueCapability(family);changed=true
                    for _,t in ipairs(self.tasks) do if t.primary==self.selfGUID and t.family==family and t.state~="FINAL" and not t.called and t.due and ready>t.due+0.25 then t.due=ready;t.prewarn=nil end end
                end
                if start>0 and duration>1.6 then
                    self.transferCasts=self.transferCasts or {}
                    self.transferCasts[self.selfGUID..family]=math.max(self.transferCasts[self.selfGUID..family] or 0,start)
                end
            end
        end
    end

end
function M:UpdateTransfers(now)
    local s=self.autoState
    if not s or not self.active or not self:IsCoordinator() or not self:LiveCooldownContext() or now<(s.nextTransfer or 0) then return end
    s.nextTransfer=now+0.5;s.transfers=s.transfers or {}
    -- Older urgent assignments must reach peers before a newer global revision.
    for _,packet in ipairs(self.outbox or {}) do if self.autoCallPackets and self.autoCallPackets[packet] then return end end
    local changed=false;local announced=0
    for token,state in pairs(s.transfers) do
        local t=state.task;local r=t and self.roster[self:Resolve(t.pin)]
        if t and (not r or not r.online or r.dead) then
            if t.state~="FINAL" then self:FinishTask(t,"CANCELLED","ROSTER_CHANGED",now) end
            s.transfers[token]=nil;changed=true
        end
    end
    for _,rule in ipairs(s.boss.rules) do if rule.transfer and self:RuleEnabled(rule,self.active.mode) and (not self.localGroupRules or self:GroupProvidersReady(rule,nil,now)) then
        local family=rule.families[1]
        for i=#self.tasks,1,-1 do local t=self.tasks[i];if t.waitingTemplate and t.ruleId==rule.id then table.remove(self.tasks,i);changed=true end end
        for _,p in ipairs(self:AssignmentCandidates(s.boss.id,rule,self.roster,self.caps,self.active.mode,{})) do
            local c=self.caps[p.guid] and self.caps[p.guid][family]
            local token=p.guid..family;local state=s.transfers[token] or {};s.transfers[token]=state
            local cast=self.transferCasts and self.transferCasts[token]
            if c and state.ready and state.ready<=now and c.ready>now+2 then cast=math.max(cast or 0,c.ready-c.cd);self.transferCasts=self.transferCasts or {};self.transferCasts[token]=cast end
            if c then state.ready=c.ready end
            local target=self:TransferTarget(rule,p.guid,cast and cast>=self.active.started,self.roster,self.active.mode)
            local due=c and math.max(now,c.ready)
            if c and target and self:Available(p.guid,family,due,now) then
                local t=state.task
                if not t or cast and cast>(state.cast or 0) then
                    if t and t.state~="FINAL" then self:FinishTask(t,"CANCELLED","TRANSFER_REPLANNED",now) end
                    for i=#self.tasks,1,-1 do if #self.tasks>=32 and self.tasks[i].state=="FINAL" then table.remove(self.tasks,i) end end
                    if #self.tasks<32 and announced<8 then
                        local spacing
                        if family=="HYST" then
                            for _,other in ipairs(self.tasks) do
                                if other.family==family and other.primary~=p.guid and self:Resolve(other.target)==target and other.due and other.state~="FINAL" and math.abs(other.due-due)<30 then due=other.due+30;spacing=due end
                            end
                        end
                        s.serial=s.serial+1
                        t={id="x"..s.serial,transferSpacingUntil=spacing,autoRule=rule,ruleId=rule.id,family=family,trigger="pull",key=self.abilities[family].cast,occurrence=1,offset=0,window=4,lead=5,
                            target=self.roster[target].name,pin=p.name,primary=p.guid,due=due,state="PLANNED",result="UNKNOWN",resultRevision=1,evidence={},coverage={}}
                        self.tasks[#self.tasks+1]=t;state.task=t;state.cast=cast;changed=true
                        if due-now<=30 and self:SendAutoCall(t,now) then
                            local packet=table.remove(self.outbox,1)
                            self.autoCallPackets[packet]=nil
                            if type(packet)=="function" then SendAddonMessage(self.prefix,packet(now),"RAID");announced=announced+1 end
                        end
                    end
                elseif not t.called and t.state~="FINAL" then
                    -- Follow genuine cooldown corrections; never move a ready deadline forward every tick.
                    local corrected=math.max(now,c.ready,t.transferSpacingUntil or 0)
                    if math.abs(corrected-t.due)>0.25 then t.due=corrected;t.prewarn=nil;changed=true end
                    local oldTarget=self.roster[self:Resolve(t.target)]
                    local fixedMainTank=family=="MD" or family=="TOT" and not (cast and cast>=self.active.started)
                    if fixedMainTank or not oldTarget or oldTarget.dead or not oldTarget.online or not t.transferTargetLocked and now>=t.due-5 then
                        if t.target~=self.roster[target].name then t.target=self.roster[target].name;t.prewarn=nil;changed=true end
                        t.transferTargetLocked=true
                    end
                end
            elseif state.task and state.task.state~="FINAL" then
                self:FinishTask(state.task,"CANCELLED","TRANSFER_TARGET_OR_DATA_UNAVAILABLE",now);state.task=nil;changed=true
            end
        end
    end end
    if changed then self:Allocate(self.tasks,now);self:PlanChanged() end
end
function M:TestTransfer(rule,boss)
    if self.active or self.groupCombat or self.prepotPull or InCombatLockdown() then return false end
    local roster=self:SetupData();local players=self:CommandCandidates(rule.families[1],boss)
    local caster=players[1] and players[1].guid
    local target=caster and self:TransferTarget(rule,caster,false,roster,self:SetupMode())
    if not target then self:Print(self:Text("Choose an opening target for this test.","Válassz nyitó célpontot ehhez a teszthez."));return false end
    self:StopNativeTimer()
    local t={id="transfer_preview",family=rule.families[1],primary=self.selfGUID,predictive=true,due=GetTime()+5,label="TEST: "..self.warningNames[rule.families[1]].." on "..roster[target].name}
    t.settings=self:NotificationSettings(t);self.transferTest=t
    if t.settings.bar then self:StartCallTimer(1,t,t.label,GetTime(),t.settings) end;return true
end
function M:UpdateTransferTest(now)
    local t=self.transferTest;if not t then return end
    if self.active or not self.db.enabled then self.transferTest=nil;self:StopNativeTimer();return end
    self:UpdateSpokenCountdown({t},now)
    if now>=t.due then self.transferTest=nil;self:StopNativeTimer();self:ShowAlert(t.label.." - use now!",true,{task=t,settings=t.settings}) end
end
