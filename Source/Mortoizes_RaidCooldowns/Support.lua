local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
-- State-based support is shared across encounters, not a fabricated boss timer.
function M:InitSupport()
    self.db.raidThresholds=self.db.raidThresholds or {};self.db.raidTargets=self.db.raidTargets or {}
    self.supportBoss={id="RaidSupport",name="Állapotfüggő raid-támogatás",raid="SUPPORT",support=true,rules={
        {id="1",label="Earth Shield (korábbi fenntartás megszüntetve)",retired=true,families={"ES"},target="tank",support="shield",spells={49284},window=4,note="Hiányzó vagy legfeljebb 1 töltetű Earth Shield. Más shaman pajzsát nem cseréli le."},
        {id="2",label="Mana a kevés manájú healernek",families={"INN","MT"},target="healer",support="mana",spells={29166,16190},window=4,threshold=30,note="Innervate vagy Mana Tide; utóbbi csak a shaman saját raid-alcsoportjában. Megfigyelt mana és healer szerep szükséges."},
        {id="3",label="Lay on Hands az alacsony életű tankra",families={"LOH"},target="tank",support="health",spells={48788},window=5,threshold=25,note="Megfigyelt alacsony HP-ra sürgős külső gyógyítás, nem előre garantált tank-CD. Saját magára nem osztja."},
        {id="4",label="Battle Shout",families={"BATTLESHOUT"},target="raid",spells={47436},window=4,manual=true,shout=true},
        {id="5",label="Commanding Shout",families={"COMMANDSHOUT"},target="raid",spells={47440},window=4,manual=true,shout=true},
        {id="6",label="Mark of Blood",families={"MOB"},target="enemy",spells={49005},window=4,manual=true},
    }}
    -- Shared reserve assignments: available on every boss, never fabricated timers.
    for i,entry in ipairs({
        {"Pain Suppression",{"PS"},"tank",33206},
        {"Guardian Spirit",{"GS"},"tank",47788},
        {"Hand of Sacrifice",{"HOSAC"},"tank",6940},
        {"Hand of Protection",{"HOP"},"event",10278},
        {"Divine Sacrifice / Divine Guardian",{"DG","DSAC"},"raid",64205},
        {"Aura Mastery",{"AM"},"self",31821},
        {"Earth Shield",{"ES"},"tank",49284},
    }) do self.supportBoss.rules[#self.supportBoss.rules+1]={id=tostring(6+i),label=entry[1],families=entry[2],target=entry[3],spells={entry[4]},window=4,manual=true,generalDefense=true} end
    self.supportBoss.rules[#self.supportBoss.rules+1]={id="14",label="Rebirth - tank / healer priority",families={"REBIRTH"},target="fallen",spells={48477},window=8,manual=true,combatRes=true}
    self.supportBoss.rules[#self.supportBoss.rules+1]={id="15",label="Soulstone - before pull",families={"SOULSTONE"},target="healer",spells={47883},window=8,manual=true,prepareRes=true}
    self:AddBossTransfers(self.supportBoss)
    self.supportBoss.rules[#self.supportBoss.rules+1]={id=tostring(#self.supportBoss.rules+1),label="Holy Wrath",families={"HW"},target="raid",spells={48817},window=3,manual=true,note="Manual order and command-panel requests only; no automatic encounter trigger."}
    self:InitManaRules()
    for _,q in ipairs(self.supportBoss.rules) do q.boss="RaidSupport" end
    self.catalogBosses.RaidSupport=self.supportBoss
end
function M:SupportThreshold(rule)
    if rule.support=="mana" and self.active and self.EncounterManaThreshold then return self:EncounterManaThreshold(self.active.boss,self.active.mode) end
    return self:RuleSetting("raidThresholds","RaidSupport",rule.id,self.active and self.active.mode or self:SetupMode()) or rule.threshold
end
function M:InnervateTargetSetting(caster,roster,mode)
    local own=self:PersonalPlanValue("raidManaTargets","RaidSupport","2",caster,mode);if own~=nil then return own end
    local players=self:RuleSetting("raidManaTargets","RaidSupport","2",mode)
    local name=roster[caster] and roster[caster].name
    if name and players and players[name]~=nil then return players[name] end
    -- An existing explicit shared recipient remains an explicit assignment.
    local legacy=self:PersonalPlanValue("raidTargets","RaidSupport","2",caster,mode)
    return legacy~=nil and legacy or self:RuleSetting("raidTargets","RaidSupport","2",mode)
end
function M:SetInnervateTarget(boss,ruleID,caster,value)
    if boss~="RaidSupport" or ruleID~="2" or not self:CanEditAssignments() or type(value)~="string" then return false end
    local roster=self:SetupData();local r=roster[caster]
    if not r or r.class~="DRUID" then return false end
    local valid=value==""
    for _,target in pairs(roster) do if target.name==value and self:IsSupportHealer(target) then valid=true end end
    if not valid then return false end
    local queued=self:ProposePolicyEdit("G",boss,ruleID,value,r.name);if queued~=nil then return queued end
    self:WritePolicyCell("raidManaTargets",self:RuleStorageKey(boss,self:SetupMode(boss)),ruleID,{[r.name]=value},r.name)
    self:Dirty();return true
end
function M:ManaTideRecipients(caster,roster)
    roster=roster or self:SetupData();local shaman=roster[caster];local out={}
    if not shaman or not shaman.subgroup then return out end
    for guid,r in pairs(roster) do if r.subgroup==shaman.subgroup then out[#out+1]={guid=guid,name=r.name,healer=self:IsSupportHealer(r),online=r.online,dead=r.dead} end end
    table.sort(out,function(a,b) if a.healer~=b.healer then return a.healer end;return a.name<b.name end)
    return out
end
function M:ManaTideRecipientLabel(caster,roster)
    roster=roster or self:SetupData();local shaman=roster[caster];local names={}
    for _,r in ipairs(self:ManaTideRecipients(caster,roster)) do names[#names+1]=r.name..(r.healer and " (healer)" or "") end
    return self:Text("Group ","Group ")..tostring(shaman and shaman.subgroup or "?")..": "..table.concat(names,", ")
end
function M:SupportTaskOptions(boss,rule,args)
    if rule.prepareRes and self.SoulstoneTargetOption then args.target=self:SoulstoneTargetOption();return end
    if not boss.support or rule.combatRes or rule.transfer then return end
    args.target={type="select",name=function() return __m("Címzett") end,order=1.1,disabled=function() return not self:CanEditAssignments() end,
        values=function() local v={[""]="Automatikus (tank / healer)"};local roster=self:SetupData();for _,r in pairs(roster) do v[r.name]=r.name end;return v end,
        get=function() return self:RuleSetting("raidTargets",boss.id,rule.id,self:SetupMode()) or "" end,
        set=function(_,v) local valid=v=="";local roster=self:SetupData();for _,r in pairs(roster) do if r.name==v then valid=true end end;if valid then self:SetRuleSetting("raidTargets",boss.id,rule.id,v~="" and v or nil) end end}
    if rule.support=="mana" and not rule.manaExtra then
        args.target=nil
        for guid,r in pairs(self:SetupData()) do if r.class=="DRUID" then local caster=guid
            args["innervate_"..guid]={type="select",name=r.name.." - Innervate",order=1.1,width=1.5,
                disabled=function() return not self:CanEditBossPlan(boss.id,rule.id,caster) end,
                values=function() local v={};for _,c in ipairs(self:PlanTargetControls(boss.id,rule,caster,self:SetupData(),self:SetupMode(boss.id))[1].choices) do v[c.value]=c.label end;return v end,
                get=function() return self:InnervateTargetSetting(caster,self:SetupData(),self:SetupMode(boss.id)) or "" end,
                set=function(_,v) self:SetBossPlanTarget(boss.id,rule.id,caster,"raidManaTargets",v,self:SetupMode(boss.id)) end}
        end end
        args.manaNote={type="description",order=1.15,name=self:Text("Innervate uses each druid's assigned healer when mana is low; unassigned druids are manual only. Mana Tide recipients follow the shaman's subgroup, within totem range; there is no separate healer assignment.","Innervate: Druidonként kijelölt healer, alacsony manánál; kiosztás nélkül csak kézi hívás. Mana Tide: a Shaman subgroupja, totemhatótávon belül; nincs külön healer-kiosztás.")}
    end
    if rule.manaExtra and not rule.manaReserve then args.target=nil end
    if rule.threshold and not rule.manaExtra then
        args.threshold={type="range",name=rule.support=="mana" and "Mana küszöb (%)" or "Élet küszöb (%)",min=5,max=80,step=5,order=1.2,
            disabled=function() return not self:CanEditAssignments() end,
            get=function() return self:SupportThreshold(rule) end,
            set=function(_,v) if type(v)=="number" and v>=5 and v<=80 and v%5==0 then self:SetRuleSetting("raidThresholds",boss.id,rule.id,v) end end}
    end
end
function M:SupportBuff(r,family)
    if not UnitBuff or not r.unit then return nil,nil,false end
    for i=1,40 do
        local name,_,_,charges,_,_,_,caster,_,_,id=UnitBuff(r.unit,i)
        if not name then break end
        for _,spell in ipairs(self.abilities[family].auras) do if id==spell then return charges or 0,caster and UnitGUID(caster),true end end
    end
    return nil,nil,true
end
function M:IsAssignmentTank(r)
    if r.mainTank or r.role=="TANK" or r.role=="MAINTANK" then return true end
    if r.role and r.role~="NONE" and r.role~="" then return false end
    return (r.class=="WARRIOR" or r.class=="PALADIN") and self:UtilitySpec(r)=="PROT"
end
function M:IsSupportHealer(r)
    if r.role=="HEAL" or r.role=="HEALER" then return true end
    if r.role and r.role~="NONE" and r.role~="" then return false end
    local spec=self:UtilitySpec(r)
    return r.class=="PALADIN" and spec=="HOLY" or r.class=="PRIEST" and (spec=="DISC" or spec=="HOLY") or (r.class=="SHAMAN" or r.class=="DRUID") and spec=="RESTO" or false
end
function M:SupportCondition(rule,guid,r,tank,caster)
    -- Only these rules have state-based maintenance. Rebirth and manual
    -- defensive requests have no health threshold.
    if rule.support~="mana" and rule.support~="health" and rule.support~="shield" then return false end
    if not r.online or r.dead or not r.unit or UnitIsVisible and not UnitIsVisible(r.unit) then return false end
    if rule.support=="mana" and self:ManaPhase()~="normal" then return false end
    local chosen=rule.support~="mana" and self:RuleSetting("raidTargets","RaidSupport",rule.id,self.active.mode)
    local own=rule.support~="mana" and self:PersonalPlanValue("raidTargets","RaidSupport",rule.id,caster or self.selfGUID,self.active.mode) or nil
    if own~=nil and (caster or own==r.name or own=="") then chosen=own~="" and own or nil end
    if chosen then if r.name~=chosen then return false end
    elseif rule.support=="mana" then if not self:IsSupportHealer(r) then return false end
    elseif not self:IsAssignmentTank(r) and r.name~=tank then return false end
    if rule.support=="shield" then
        local charges,owner,observed=self:SupportBuff(r,"ES")
        if charges~=nil and not owner then return false end
        return observed and (charges==nil or charges<=1),owner,charges~=nil and charges>=2
    end
    local value,maximum
    if rule.support=="mana" then
        if not UnitPower or not UnitPowerMax or not UnitPowerType or UnitPowerType(r.unit)~=0 then return false end
        value,maximum=UnitPower(r.unit,0),UnitPowerMax(r.unit,0)
        local inn=self:SupportBuff(r,"INN");if inn~=nil then return false,nil,true end
    else
        if not UnitHealth or not UnitHealthMax then return false end
        value,maximum=UnitHealth(r.unit),UnitHealthMax(r.unit)
    end
    if not self:Finite(value) or not self:Finite(maximum) or maximum<=0 or value<0 or value==0 and rule.support=="health" then return false end
    local percent=value/maximum*100;local threshold=self:SupportThreshold(rule)
    if not self:Finite(percent) or not self:Finite(threshold) or threshold<0 or threshold>100 then return false end
    return percent<=threshold,nil,percent>=math.min(95,threshold+10),percent
end
function M:SupportCasterAllowed(c,target,owner,rule)
    local r=self.roster[c.guid];local t=self.roster[target]
    if rule and rule.support=="mana" then
        if not self:IsSupportHealer(t) then return false end
        if c.family=="INN" then
            local chosen=self:InnervateTargetSetting(c.guid,self.roster,self.active.mode)
            if not chosen or chosen=="" or chosen~=t.name then return false end
        end
    elseif rule then
        local chosen=self:PersonalPlanValue("raidTargets",rule.boss,rule.id,c.guid,self.active.mode)
        if chosen==nil then chosen=self:RuleSetting("raidTargets",rule.boss,rule.id,self.active.mode) end
        if chosen and chosen~="" and t.name~=chosen then return false end
    end
    if c.family=="LOH" and c.guid==target then return false end
    if c.family=="MT" and (not r.subgroup or not t.subgroup or r.subgroup~=t.subgroup) then return false end
    if c.family=="ES" then
        if owner and owner~=c.guid then return false end
        for guid,other in pairs(self.roster) do if guid~=target then
            local charges,caster=self:SupportBuff(other,"ES")
            if charges~=nil and caster==c.guid then return false end
        end end
    end
    return true
end
function M:CreateSupportTask(rule,target,owner,now)
    if rule.retired then return end
    local personal
    if rule.support=="health" then
        local reason;personal,reason=self:PersonalDefenseState(target,now,now,nil,true)
        if not personal and reason~="TANK_CD_EXHAUSTED" then return end
    end
    if not personal and self.localGroupRules and not self:GroupProvidersReady(rule,target,now) then return end
    self.autoState.supportRequests=self.autoState.supportRequests or {}
    local requests=self.autoState.supportRequests
    local candidates=self:AssignmentCandidates("RaidSupport",rule,self.roster,self.caps,self.active.mode,{})
    if personal then candidates={{guid=target,name=self.roster[target].name,family=personal.family}} end
    local eligible,rank={},{};local first
    for i,c in ipairs(candidates) do if self:SupportCasterAllowed(c,target,owner,rule) then
        eligible[c.guid]=c.family;rank[c.guid]=i
        if not first and now-(requests[c.guid..":"..c.family] or -1000)>=(c.family=="ES" and 5 or 20) and self:Available(c.guid,c.family,now,now) then
            local busy=false;for _,t in ipairs(self.tasks) do if t.state~="FINAL" and t.primary==c.guid and t.family==c.family then busy=true end end
            if not busy then first=c end
        end
    end end
    if not first then return end
    for i=#self.tasks,1,-1 do if self.tasks[i].supportPlaceholder==rule.id then table.remove(self.tasks,i) end end
    if #self.tasks>=32 then for i,t in ipairs(self.tasks) do if t.state=="FINAL" then table.remove(self.tasks,i);break end end end
    if #self.tasks>=32 then return end
    self.autoState.serial=self.autoState.serial+1
    local t={id="s"..self.autoState.serial,ruleId=rule.id,supportRuleId=rule.id,family=first.family,primary=first.guid,pin=first.name,
        tankExternal=rule.support=="health",tankHealing=rule.support=="health",autoEligible=eligible,autoRank=rank,target=self.roster[target].name,trigger="timer",key=self.abilities[first.family].cast,
        occurrence=1,offset=0,window=math.min(rule.window,self.abilities[first.family].responseWindow or self.abilities[first.family].duration),lead=0,due=now,state="PLANNED",result="UNKNOWN",resultRevision=1,evidence={},coverage={}}
    self.tasks[#self.tasks+1]=t;self:Allocate(self.tasks,now)
    if not t.primary then table.remove(self.tasks,#self.tasks);return end
    requests[t.primary..":"..t.family]=now
    self:PlanChanged();self:SendAutoCall(t,now);return t
end
function M:SupportTaskRecovered(rule,guid,r,tank,caster)
    if rule.combatRes then
        -- A living target no longer needs an uncast Rebirth. This is a
        -- cancellation, never evidence that our assigned druid cast it.
        -- Revalidate the live unit: an old roster token must not cancel a
        -- request for another character or an unobservable target.
        return r.online and not r.dead and r.unit and UnitGUID and UnitGUID(r.unit)==guid
            and UnitIsDeadOrGhost and not UnitIsDeadOrGhost(r.unit)
            and (not UnitIsVisible or UnitIsVisible(r.unit)) or false
    end
    local _,_,recovered=self:SupportCondition(rule,guid,r,tank,caster)
    return recovered or false
end
function M:UpdateSupport(now)
    if not self.active or not self.autoState or not self:IsCoordinator() or self.raidSetup or now<(self.nextSupport or 0) then return end
    self.nextSupport=now+1;self.autoState.support=self.autoState.support or {}
    local state=self.autoState.support;local tank=self:EncounterUnitScan({})
    for _,t in ipairs(self.tasks) do if t.supportRuleId and not self:IsManaTask(t) and t.state~="FINAL" and not t.cast then
        local target=self:Resolve(t.target);local r=target and self.roster[target]
        local rule=self.supportBoss.rules[tonumber(t.supportRuleId)]
        if r and rule then
            local recovered=self:SupportTaskRecovered(rule,target,r,tank,t.primary)
            if recovered then self:FinishTask(t,"CANCELLED","SUPPORT_CONDITION_RECOVERED",now);self:PlanChanged() end
        end
    end end
    for _,index in ipairs({3,2}) do local rule=self.supportBoss.rules[index]
        if self:RuleEnabled(rule,self.active.mode) then
            local targets={}
            for guid,r in pairs(self.roster) do
                local need,owner,recovered,value=self:SupportCondition(rule,guid,r,tank)
                local key=rule.id..":"..guid
                if recovered then state[key]=nil end
                local nextDefense=false
                if need and rule.support=="health" and type(state[key])=="string" then
                    local personal,reason=self:PersonalDefenseState(guid,now,now,nil,true)
                    nextDefense=reason=="TANK_CD_EXHAUSTED" or personal and personal.family~=state[key]
                end
                if need and (not state[key] or nextDefense or rule.support=="mana" and type(state[key])=="number" and now>=state[key]) then targets[#targets+1]={guid=guid,owner=owner,value=value or 0} end
            end
            table.sort(targets,function(a,b) if a.value~=b.value then return a.value<b.value end;return a.guid<b.guid end)
            for _,target in ipairs(targets) do
                local t=self:CreateSupportTask(rule,target.guid,target.owner,now)
                if t then state[rule.id..":"..target.guid]=rule.support=="mana" and now+(self.abilities[t.family].cd or 180) or self.abilities[t.family].personal and t.family or true;return end
            end
        end
    end
    self:UpdateManaRotation(now)
end
