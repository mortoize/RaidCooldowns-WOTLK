local M=MortoizesRaidCooldowns
-- Character-local choices for the player's own assignments. These never enter
-- the shared policy/proposal transport and cannot modify another provider.
function M:PersonalPlanValue(field,boss,rule,caster,mode)
    if self.raidSetup or caster~=self.selfGUID then return end
    local targets=self.db.personalPlanTargets
    local key=targets and targets[self:RuleStorageKey(boss,mode)]
    local values=key and key[rule]
    return values and values[field]
end
function M:CanEditPersonalPlan(boss,ruleID,caster)
    if self.raidSetup or not self.db.enabled or self.active or self.groupCombat or InCombatLockdown() or caster~=self.selfGUID then return false end
    local b=self.catalogBosses[boss];local rule=b and b.rules[tonumber(ruleID)]
    if not rule or not self:PlannableTarget(rule) then return false end
    for _,p in ipairs(self:AssignmentCandidates(boss,rule,self.roster,self.caps,self:SetupMode(boss),{})) do if p.guid==caster then return true end end
    return false
end
-- One target policy for the summary, editor validation and live task path.
function M:PlannableTarget(rule)
    if rule.transfer then return rule.families[1]=="HYST" or rule.families[1]=="TOT" or rule.families[1]=="MD" end
    return rule.prepareRes or not rule.combatRes and (rule.target=="tank" or rule.target=="healer")
end
function M:PlanTargetCandidates(rule,caster,roster,field)
    local pull=field=="raidPullTargets"
    if rule.transfer and not pull then return self:TransferCandidates(rule.families[1],caster,roster,true) end
    local out={}
    for guid,r in pairs(roster) do if r.online and not r.dead and ((pull or rule.target=="tank") and self:IsAssignmentTank(r) or not pull and rule.target=="healer" and self:IsSupportHealer(r)) then
        local eligible=not caster or caster~=guid or not pull and rule.families[1]~="LOH"
        if rule.support=="mana" and caster and rule.families[1]=="MT" then local p=roster[caster];eligible=p and p.subgroup and p.subgroup==r.subgroup end
        if eligible then out[#out+1]={guid=guid,name=r.name,mainTank=r.mainTank,spec=self:UtilitySpec(r),class=r.class} end
    end end
    table.sort(out,function(a,b)
        if not pull and rule.target=="healer"then local x,y=self:HealerPriority(roster[a.guid]),self:HealerPriority(roster[b.guid]);if x~=y then return x<y end end
        if (a.mainTank and 1 or 0)~=(b.mainTank and 1 or 0) then return a.mainTank end;return a.name<b.name
    end)
    return out
end
function M:PlanTargetLabel(r)
    local spec=self:UtilitySpec(r)
    return r.name.." - "..r.class..(spec and " / "..spec or " / ?")
end
function M:PlanTargetControls(boss,rule,caster,roster,mode)
    if not self:PlannableTarget(rule) then return {} end
    if rule.manaExtra and not rule.manaReserve then return {} end
    if rule.support=="mana" and not rule.manaExtra then
        if not roster[caster] or roster[caster].class~="DRUID" then return {} end
        local c={field="raidManaTargets",label="Innervate",selected=self:InnervateTargetSetting(caster,roster,mode) or "",choices={{value="",label=self:Text("Unassigned (manual only)","Nincs kiosztva (csak kézi)")}},reason=self:Text("This druid supports the assigned healer at the mana threshold, across all bosses. No automatic recipient guessing.","Ez a Druid a kijelölt healert támogatja a mana-küszöbnél, minden bosson. Nincs automatikus célponttalálgatás.")}
        for _,p in ipairs(self:PlanTargetCandidates(rule,caster,roster,c.field)) do c.choices[#c.choices+1]={value=p.name,label=self:PlanTargetLabel(roster[p.guid])} end
        local found=false;for _,choice in ipairs(c.choices) do if choice.value==c.selected then found=true end end;c.invalid=not found
        if (self:PersonalPlanValue(c.field,boss,rule.id,caster,mode)~=nil or not self:CanEditBossPlan()) and self:CanEditPersonalPlan(boss,rule.id,caster) then c.choices[#c.choices+1]={value="@raid",label=self:Text("Follow shared raid plan","Közös raid plan követése")} end
        return {c}
    end
    local family=rule.transfer and rule.families[1]
    local fields=family=="TOT" and {"raidPullTargets","raidTricksTargets"} or family=="MD" and {"raidPullTargets"} or {"raidTargets"}
    local out={}
    for _,field in ipairs(fields) do
        local chosen
        if field=="raidPullTargets" then chosen=self:PullTargetSetting(rule,caster,roster,mode)
        elseif field=="raidTricksTargets" then chosen=self:TricksTargetSetting(rule,caster,roster,mode)
        else chosen=self:RuleSetting(field,boss,rule.id,mode) end
        local personal=self:PersonalPlanValue(field,boss,rule.id,caster,mode);if personal~=nil then chosen=personal end
        local control={field=field,label=field=="raidTransferTargets" and self:Text("After pull / repeat","Pull után / ismétlés") or self:Text("Recipient","Címzett"),selected=chosen or "",choices={}}
        if field=="raidTricksTargets" then control.label="In Combat" end
        if field=="raidPullTargets" then
            control.label="Pull"
            local target=self:TransferMainTank(roster,caster);control.guess=target and roster[target].name
            control.reason=self:Text("This caster's Pull tank throughout this raid, shared by normal/heroic of the same size. The next edit replaces it on every boss. Auto uses main tank; MD keeps this tank. Tricks In Combat is separate.","E kiosztó Pull tankja a raid minden bossán, azonos méretű N/HC között is. A következő módosítás minden bosson lecseréli. Auto a main tank; MD ezen a tankon marad. Tricks In Combat külön állítható.")
            control.choices[1]={value="",label=self:Text("Auto: main tank","Auto: main tank")..(control.guess and " - "..control.guess or " [?]")}
            for _,p in ipairs(self:PlanTargetCandidates(rule,caster,roster,field)) do control.choices[#control.choices+1]={value=p.name,label=self:PlanTargetLabel(roster[p.guid])} end
        elseif rule.prepareRes then
            control.selected=chosen or "@healer";control.choices={{value="@healer",label=self:Text("Automatic: healer","Automatikus: healer")},{value="@tank",label=self:Text("Automatic: tank","Automatikus: tank")}}
            local target=caster and self:SoulstoneAssignment(caster,self.raidSetup~=nil)
            control.guess=target and roster[target] and roster[target].name
            control.reason=self:Text("Automatic, distinct Soulstone recipients; role applies to every warlock.","Automatikus, külön Soulstone-címzettek; a szerepválasztás minden warlockra érvényes.")
        else
            local candidates=self:PlanTargetCandidates(rule,caster,roster,field)
            local best=candidates[1]
            if family=="HYST" then
                best=nil;for _,p in ipairs(candidates) do if p.rank>0 then best=p;break end end
            end
            control.guess=best and best.name
            local measured=rule.transfer and rule.families[1]=="TOT" and best and best.damage>0 and not self.raidSetup
            control.estimated=not measured
            control.reason=measured and self:Text("Highest eligible recent damage in the observed window. Re-evaluated before use.","A megfigyelt időablak legnagyobb alkalmas sebzője. Használat előtt újraértékeljük.") or self:Text("Class/spec/role recommendation; no proven future target or DPS ranking. Live conditions still apply.","Class/spec/szerep alapján ajánlott; a későbbi célpont vagy DPS-sorrend nem bizonyított. Az éles feltételek továbbra is érvényesek.")
            control.reason=control.reason.." "..(rule.families[1]=="TOT" and self:Text("This rogue's choice is carried across all bosses in this raid (same-size normal/heroic) until edited again; Pull is separate.","E Rogue választása a raid összes bossán megmarad (azonos méretű N/HC), amíg újra módosítod; a Pull külön állítható.") or family=="HYST" and self:Text("One recipient for every Hysteria cast. Physical damage only; no healing or spell-damage bonus.","Minden Hysteria ugyanarra a kijelölt címzettre megy. Csak fizikai sebzés; nincs healing- vagy spell damage-bónusz.") or self:Text("Manual choice is shared by this task's providers.","A kézi választás e feladat kiosztóira közösen érvényes."))
            local auto=rule.transfer and rule.families[1]=="TOT" and self:Text("Auto: highest eligible DPS","Auto: legnagyobb alkalmas DPS") or self:Text("Automatic","Automatikus")
            control.choices[1]={value="",label=auto..(best and " - "..best.name or "")}
            for _,p in ipairs(candidates) do
                local manual=family=="HYST" and not self:HysteriaRank(roster[p.guid])
                control.choices[#control.choices+1]={value=p.name,label=self:PlanTargetLabel(roster[p.guid])..(manual and self:Text(" (manual: Feral role unconfirmed)"," (kézi: Feral szerep nem igazolt)") or best and best.guid==p.guid and self:Text(" (recommended)"," (ajánlott)") or "")}
            end
        end
        local found=false;for _,choice in ipairs(control.choices) do if choice.value==control.selected then found=true end end
        control.invalid=not found and control.selected~=""
        if (personal~=nil or not self:CanEditBossPlan()) and self:CanEditPersonalPlan(boss,rule.id,caster) then
            control.choices[#control.choices+1]={value="@raid",label=self:Text("Follow shared raid plan","Közös raid plan követése")}
            control.reason=control.reason.." "..self:Text("Your own local preference; other providers and the shared plan are unchanged. Follow shared raid plan removes it.","Saját helyi beállítás; a közös tervet és a többi kiosztót nem módosítja. A Közös raid plan követése törli a saját felülírást.")
        end
        out[#out+1]=control
    end
    return out
end
function M:PlanTargetOption(boss,rule)
    return {type="select",name=self:Text("Recipient","Címzett"),order=1.1,disabled=function() return not self:CanEditAssignments() end,
        values=function() local controls=self:PlanTargetControls(boss,rule,nil,self:SetupData(),self:SetupMode(boss));local v={}
            for _,choice in ipairs(controls[1] and controls[1].choices or {}) do v[choice.value]=choice.label end;return v end,
        get=function() return self:RuleSetting("raidTargets",boss,rule.id,self:SetupMode(boss)) or "" end,
        set=function(_,v) self:SetPlanTarget(boss,rule.id,nil,"raidTargets",v,self:SetupMode(boss)) end}
end
function M:SetPlanTarget(boss,ruleID,caster,field,value,mode)
    if not self:CanEditAssignments() or self:SetupMode(boss)~=mode then return false end
    local b=self.catalogBosses[boss];local rule=b and b.rules[tonumber(ruleID)]
    if not rule then return false end
    local roster=self:SetupData();local valid=false
    for _,control in ipairs(self:PlanTargetControls(boss,rule,caster,roster,mode)) do if control.field==field then
        for _,choice in ipairs(control.choices) do if choice.value==value then valid=true end end
    end end
    if not valid then return false end
    local ok
    if field=="raidManaTargets" then ok=self:SetInnervateTarget(boss,ruleID,caster,value)
    elseif field=="raidTricksTargets" then ok=self:SetTricksTarget(boss,ruleID,caster,value)
    elseif field=="raidPullTargets" then ok=self:SetPullTarget(boss,ruleID,caster,value)
    else ok=self:SetRuleSetting(field,boss,ruleID,value~="" and value or nil) end
    if ok~=false then self.nextSoulstone=nil;self.buffPlanDirty=true;self:RefreshUI(true) end
    return ok~=false
end
function M:CanEditBossPlan(boss,rule,caster)
    return self:CanEditAssignments() and (self.raidSetup~=nil or self.rosterKind=="solo" or self:CommandOfficer(self.selfGUID)) or self:CanEditPersonalPlan(boss,rule,caster)
end
function M:SetBossPlanTarget(boss,ruleID,caster,field,value,mode)
    if self:CanEditBossPlan() and self:PersonalPlanValue(field,boss,ruleID,caster,mode)==nil then return self:SetPlanTarget(boss,ruleID,caster,field,value,mode) end
    if not self:CanEditPersonalPlan(boss,ruleID,caster) or self:SetupMode(boss)~=mode then return false end
    local rule=self.catalogBosses[boss].rules[tonumber(ruleID)];local valid=false
    for _,c in ipairs(self:PlanTargetControls(boss,rule,caster,self.roster,mode)) do if c.field==field then
        for _,choice in ipairs(c.choices) do if choice.value==value then valid=true end end
    end end
    if not valid then return false end
    self.db.personalPlanTargets=self.db.personalPlanTargets or {};local store=self.db.personalPlanTargets
    local destinations=(field=="raidPullTargets" or field=="raidTricksTargets") and self:TransferSettingDestinations(boss,rule,mode) or {{boss=boss,rule=ruleID,mode=mode}}
    for _,dest in ipairs(destinations) do local key=self:RuleStorageKey(dest.boss,dest.mode)
        store[key]=store[key] or {};store[key][dest.rule]=store[key][dest.rule] or {};store[key][dest.rule][field]=value~="@raid" and value or nil
    end
    self.nextSoulstone=nil;self.buffPlanDirty=true;self:Dirty();self:RefreshUI(true);return true
end
