local M=MortoizesRaidCooldowns
-- Aspects are exclusive. Only Wild is a combat raid buff; damage aspects are
-- personal defaults to resume after Viper, never a fictional subgroup rotation.
local hunterAspects={
    dragonhawk={{61846,74},{61847,80}},
    hawk={{13165,10},{14318,18},{14319,28},{14320,38},{14321,48},{14322,58},{25296,60},{27044,68}},
    wild={{20043,46},{20190,56},{27045,68},{49071,76}},
    monkey={{13163,4}},
}
function M:HunterAspectSettings()
    local d=self:BuffSettings();d.hunterAspects=d.hunterAspects or {}
    if self.raidSetup then
        self.raidSetup.hunterAspects=self.raidSetup.hunterAspects or self:Copy(d.hunterAspects)
        return self.raidSetup.hunterAspects
    end
    return d.hunterAspects
end
function M:HunterManaSettings()
    local d=self:BuffSettings();d.hunterMana=d.hunterMana or {}
    local settings=d.hunterMana
    if self.raidSetup then
        self.raidSetup.hunterMana=self.raidSetup.hunterMana or self:Copy(settings)
        settings=self.raidSetup.hunterMana
    end
    local enter,leave=tonumber(settings.enter),tonumber(settings.leave)
    enter=self:Finite(enter) and math.floor(math.max(5,math.min(80,enter))) or 30
    leave=self:Finite(leave) and math.floor(math.max(20,math.min(100,leave))) or 90
    settings.enter=enter;settings.leave=math.max(enter+5,leave)
    return settings
end
function M:HunterAspectCoverage(entry,cache)
    local unknown={unknown=true,total=1,left=math.huge}
    if not UnitBuff or UnitIsVisible and not UnitIsVisible("player") or not UnitPower or not UnitPowerMax then return unknown end
    local mana,max=UnitPower("player",0),UnitPowerMax("player",0)
    if not self:Finite(mana) or not self:Finite(max) or max<=0 then return unknown end
    local buffs=cache.player
    if not buffs then
        buffs={};cache.player=buffs
        for i=1,40 do local n,_,_,_,_,duration,expires=UnitBuff("player",i);if not n then break end;buffs[n]={duration=duration or 0,expires=expires or 0} end
    end
    local function present(id)
        local b=buffs[GetSpellInfo(id)]
        return b and (b.expires==0 or b.expires>GetTime()) or false
    end
    local d=self:HunterManaSettings();local percent=100*mana/max
    -- Actual Viper holds the recovery phase between the two thresholds.
    -- A hunter who leaves it manually is not forced back above the low threshold.
    local viper=present(34074)
    local wantViper=percent<=d.enter or viper and percent<d.leave
    local recommended=entry.viper==true and wantViper or not entry.viper and not wantViper
    if not recommended then return {missing=0,total=1,left=math.huge,inactive=true} end
    local has=present(entry.spell)
    return {missing=has and 0 or 1,total=1,left=has and math.huge or 0}
end
function M:HunterAspectSpell(r,kind,learned)
    local series=hunterAspects[kind];local best,index
    local level=tonumber(r.level);if not level or level<1 then level=80 end
    for i,spell in ipairs(series) do
        if learned then
            local n=learned[GetSpellInfo(spell[1])]
            if n and (type(n)~="number" or n>=i) then best,index=spell[1],i end
        elseif level>=spell[2] then best,index=spell[1],i end
    end
    return best,index
end
function M:BuildHunterAspectPlan(scope,roster)
    roster=roster or self:SetupData();scope=scope or self:PersonalEncounter() or "general"
    local settings=self:HunterAspectSettings();local d=settings[scope] or settings.general or {}
    local out={providers={},assigned={},nature=d.nature==true,scope=scope}
    local learned=not self.raidSetup and self:LearnedPaladinSpells()
    for guid,r in pairs(roster) do if r.class=="HUNTER" and r.online then
        local known=not self.raidSetup and guid==self.selfGUID and learned or nil
        local damage=self:HunterAspectSpell(r,"dragonhawk",known) or self:HunterAspectSpell(r,"hawk",known) or self:HunterAspectSpell(r,"monkey",known)
        local wild,rank=self:HunterAspectSpell(r,"wild",known)
        local p={guid=guid,name=r.name,damage=damage,wild=wild,rank=rank or 0,dead=r.dead}
        out.providers[#out.providers+1]=p;out.assigned[guid]=damage
    end end
    -- Strongest resistance first; ties are stable across clients/roster order.
    table.sort(out.providers,function(a,b) if a.rank~=b.rank then return a.rank>b.rank end;return a.name<b.name end)
    if out.nature and d.provider~="@totem" then
        local chosen
        for _,p in ipairs(out.providers) do if p.wild and not p.dead then
            if not chosen then chosen=p end
            if p.name==d.provider then chosen=p;break end
        end end
        if chosen then out.assigned[chosen.guid]=chosen.wild;out.wild=chosen.name else out.missing=true end
    end
    return out
end
function M:HunterAspectOptions(args)
    local function scope() return self.hunterAspectScope or "general" end
    local function settings()
        local all=self:HunterAspectSettings();return all[scope()] or all.general or {}
    end
    local function change(k,v)
        if InCombatLockdown() then return end
        local all=self:HunterAspectSettings();all[scope()]=all[scope()] or self:Copy(all.general or {})
        all[scope()][k]=v;self.buffPlanDirty=true;self:UpdateBuffWatch()
    end
    local function manaChange(k,v)
        if InCombatLockdown() then return end
        local d=self:HunterManaSettings();d[k]=v;self:HunterManaSettings()
        self.buffPlanDirty=true;self:UpdateBuffWatch()
    end
    args.hunterAspects={type="group",inline=true,order=99,name=self:Text("Hunter aspects","Hunter Aspectek"),args={
        scope={type="select",order=1,name=self:Text("Encounter","Encounter"),values=function()
            local v={general=self:Text("General","Általános")};for _,b in ipairs(self:ViewedRaid().bosses) do v[b.id]=b.name end;return v
        end,get=scope,set=function(_,v) self.hunterAspectScope=v end},
        nature={type="toggle",order=2,name=self:Text("Nature resistance required","Nature resistance szükséges"),get=function() return settings().nature==true end,set=function(_,v) change("nature",v) end},
        provider={type="select",order=3,name=self:Text("Wild provider","Wild kiosztása"),values=function()
            local v={[""]=self:Text("Automatic: strongest rank, then name","Automatikus: legerősebb rang, majd név"),["@totem"]=self:Text("Covered by Nature Resistance Totem","Nature Resistance Totem biztosítja")}
            for _,p in ipairs(self:BuildHunterAspectPlan(scope()).providers) do if p.wild then v[p.name]=p.name end end;return v
        end,get=function() return settings().provider or "" end,set=function(_,v) change("provider",v) end},
        assignments={type="description",order=4,name=function()
            local plan=self:BuildHunterAspectPlan(scope());local lines={}
            for _,p in ipairs(plan.providers) do local id=plan.assigned[p.guid];lines[#lines+1]=p.name..": "..(id and GetSpellInfo(id) or "?") end
            if plan.missing then lines[#lines+1]=self:Text("No available Wild provider","Nincs elérhető Wild kiosztás") end
            return table.concat(lines,"\n")
        end},
        mana={type="group",inline=true,order=5,name=self:Text("Viper mana recovery","Viper manatöltés"),args={
            enter={type="range",order=1,min=5,max=80,step=5,name=self:Text("Request Viper at mana (%)","Viper kérése ennél a manánál (%)"),get=function() return self:HunterManaSettings().enter end,set=function(_,v) manaChange("enter",v) end},
            leave={type="range",order=2,min=20,max=100,step=5,name=self:Text("Resume assigned aspect at mana (%)","Kiosztott Aspect kérése ennél a manánál (%)"),get=function() return self:HunterManaSettings().leave end,set=function(_,v) manaChange("leave",v) end},
            note={type="description",order=0,name=self:Text("Default: request Viper at 30%, resume the assigned aspect at 90%. Two fixed cast buttons remain usable in combat; only their recommendation changes. Click a button or use your action bar. Viper recovery temporarily interrupts Wild coverage. Thresholds apply to your hunter, across encounters; sample edits are temporary.","Alap: 30%-nál Viper, 90%-nál a kiosztott Aspect. Két rögzített castgomb harcban is használható; csak az ajánlás változik. Kattints a gombra vagy használd az action bart. A Viper ideiglenesen megszakítja a Wild lefedését. A küszöbök saját hunteredre, minden encounterben érvényesek; a mintamód változásai ideiglenesek.")},
        }},
        note={type="description",order=0,name=self:Text("Local plan for every hunter, including players without MRC. Default: Dragonhawk, then Hawk. Enable Nature resistance per encounter to assign one Wild; it does not stack with Nature Resistance Totem. Other hunters keep their damage aspect. Tell addonless hunters the plan manually. Viper temporarily restores mana at the configured thresholds. Sample edits are temporary.","Helyi terv minden hunternek, MRC nélkül is. Alap: Dragonhawk, majd Hawk. Bossonként bekapcsolható Nature resistance: egy hunter kap Wildot; nem adódik össze a Nature Resistance Totemmel. A többiek megtartják a támadó Aspectet. Az addon nélküli hunternek kézzel mondd el a tervet. A Viper a beállított küszöböknél ideiglenes manatöltést kér. A mintamód változásai ideiglenesek.")},
    }}
end
function M:UtilitySpec(r)
    if not r then return end
    if r.spec then return r.spec end
    local tabs={PRIEST={"DISC","HOLY","SHADOW"},MAGE={"ARCANE","FIRE","FROST"},WARLOCK={"AFFLICTION","DEMO","DESTRO"},DRUID={"BALANCE","FERAL","RESTO"},WARRIOR={"ARMS","FURY","PROT"},HUNTER={"BM","MM","SURVIVAL"},ROGUE={"ASSASSINATION","COMBAT","SUBTLETY"},DEATHKNIGHT={"BLOOD","FROST","UNHOLY"},PALADIN={"HOLY","PROT","RET"},SHAMAN={"ELEMENTAL","ENH","RESTO"}}
    local tab
    if r.name==UnitName("player") and GetTalentTabInfo then
        local best=30;for i=1,3 do local _,_,n=GetTalentTabInfo(i);if n and n>best then best=n;tab=i end end
    elseif r.inspect and r.inspect.stamp and math.abs(time()-r.inspect.stamp)<=300 then
        local a,b,c=tostring(r.inspect.points):match("^(%d+)[/ %-](%d+)[/ %-](%d+)$")
        local best=30;for i,n in ipairs({tonumber(a) or 0,tonumber(b) or 0,tonumber(c) or 0}) do if n>best then best=n;tab=i end end
    end
    return tab and tabs[r.class] and tabs[r.class][tab]
end
function M:IsTransferDPS(r)
    if not r or self:IsAssignmentTank(r) or r.role=="HEAL" or r.role=="HEALER" then return false end
    local spec=self:UtilitySpec(r)
    -- A known healing/tank build is never made DPS by a stale role flag.
    if (r.class=="PALADIN" and (spec=="HOLY" or spec=="PROT")) or r.class=="PRIEST" and (spec=="DISC" or spec=="HOLY") or (r.class=="SHAMAN" or r.class=="DRUID") and spec=="RESTO" or r.class=="WARRIOR" and spec=="PROT" then return false end
    if ({ROGUE=true,HUNTER=true,MAGE=true,WARLOCK=true})[r.class] then return true end
    if r.class=="DEATHKNIGHT" or r.class=="DRUID" and spec=="FERAL" then return r.role=="DPS" or r.role=="DAMAGER" end
    return r.class=="PALADIN" and spec=="RET" or r.class=="PRIEST" and spec=="SHADOW" or r.class=="DRUID" and spec=="BALANCE" or r.class=="SHAMAN" and (spec=="ELEMENTAL" or spec=="ENH") or r.class=="WARRIOR" and (spec=="ARMS" or spec=="FURY") or false
end
function M:HysteriaRank(r)
    if not self:IsTransferDPS(r) then return end
    local spec=self:UtilitySpec(r)
    if r.class=="DRUID" and spec=="FERAL" and (r.role=="DPS" or r.role=="DAMAGER") then return 100 end
    -- Explicit raid policy tiers. Damage only breaks ties within a tier.
    if r.class=="HUNTER" and spec=="MM" or r.class=="ROGUE" and spec=="COMBAT" then return 80 end
    if r.class=="WARRIOR" and spec=="FURY" then return 70 end
    if r.class=="WARRIOR" and spec=="ARMS" then return 50 end
    if (r.role=="DPS" or r.role=="DAMAGER") and r.class=="DEATHKNIGHT" and spec=="BLOOD" then return 60 end
    if r.class=="ROGUE" and spec=="ASSASSINATION" or r.class=="PALADIN" and spec=="RET" or r.class=="SHAMAN" and spec=="ENH" then return 40 end
    if (r.role=="DPS" or r.role=="DAMAGER") and r.class=="DEATHKNIGHT" and (spec=="FROST" or spec=="UNHOLY") then return 40 end
    if r.class=="HUNTER" or r.class=="ROGUE" then return 40 end
end
function M:IsHysteriaTarget(r,manual)
    if self:HysteriaRank(r) then return true end
    -- Original raid rosters often have no DPS flag. A known Feral build can
    -- be chosen explicitly without guessing cat versus bear for Auto.
    return manual and r and r.class=="DRUID" and self:UtilitySpec(r)=="FERAL" and
        not self:IsAssignmentTank(r) and r.role~="HEAL" and r.role~="HEALER" or false
end
function M:CommandEnemyTarget(wanted)
    for _,unit in ipairs({"target","focus","boss1","boss2","boss3","boss4"}) do
        local guid=UnitGUID(unit)
        if guid and (not wanted or wanted==guid) and UnitCanAttack and UnitCanAttack("player",unit) and not UnitIsDeadOrGhost(unit) then
            local name=UnitName(unit);if name then return guid,name,unit end
        end
    end
end
function M:EnemyRequestAllowed(guid)
    local _,_,unit=self:CommandEnemyTarget(guid);if not unit then return false end
    if self:SmallGroupCommands() then return true end
    local victim=UnitGUID(unit.."target");local r=victim and self.roster[victim]
    if not r or not r.online or r.dead then return false end
    if r.role=="TANK" or r.role=="MAINTANK" then return self:TankExternalAllowed(victim,GetTime(),GetTime(),nil,true,false) end
    return true
end
function M:SampleEnemyName()
    local raid=self:ViewedRaid();return raid and raid.bosses[1] and raid.bosses[1].name or "Enemy"
end
function M:ShoutMightCovered(roster)
    if self.raidSetup or not UnitBuff then return false end
    local found=false
    for _,r in pairs(roster) do if r.online and not r.dead and r.role~="HEAL" and r.role~="HEALER" and ({WARRIOR=true,ROGUE=true,HUNTER=true,DEATHKNIGHT=true,PALADIN=true,DRUID=true,SHAMAN=true})[r.class] then
        if not r.unit then return false end
        local has=false
        for i=1,40 do local name,_,_,_,_,_,expires,_,_,_,id=UnitBuff(r.unit,i);if not name then break end
            if (id==48932 or id==48934) and (not expires or expires==0 or expires>GetTime()+5) then has=true;break end
        end
        if not has then return false end;found=true
    end end
    return found
end
function M:CommandShoutCandidates(family)
    local id=family=="BATTLESHOUT" and "4" or "5";local other=id=="4" and "5" or "4"
    local rule=self.supportBoss.rules[tonumber(id)];local mode=self:SetupMode()
    if not self:RuleEnabled(rule,mode) then return {},rule end
    local roster,caps=self:SetupData();local excluded=self:RuleExclusions("RaidSupport",id,mode);local out={}
    for guid,r in pairs(roster) do local c=caps[guid] and caps[guid][family]
        if r.class=="WARRIOR" and c and c.known and not excluded[r.name] then out[#out+1]={guid=guid,name=r.name,family=family,confirmed=c.source~="estimated"} end
    end
    table.sort(out,function(a,b) return a.name<b.name end)
    local preferred=self:RuleSetting("raidTargets","RaidSupport",id,mode)
    local assignedOther=self:RuleSetting("raidTargets","RaidSupport",other,mode)
    if not preferred and assignedOther then for _,p in ipairs(out) do if p.name~=assignedOther then preferred=p.name;break end end end
    if not preferred then local p=out[family=="COMMANDSHOUT" and #out>1 and 2 or 1];preferred=p and p.name end
    for n,p in ipairs(out) do if p.name==preferred then table.remove(out,n);table.insert(out,1,p);break end end
    return out,rule
end
function M:ShoutAssignments()
    local roster,caps=self:SetupData();local warriors={};local assigned={};local used={}
    local rules={BATTLESHOUT="4",COMMANDSHOUT="5"};local mode=self:SetupMode()
    for guid,r in pairs(roster) do if r.class=="WARRIOR" and r.online and not r.dead then
        warriors[#warriors+1]={guid=guid,name=r.name,fury=self:UtilitySpec(r)=="FURY"}
    end end
    table.sort(warriors,function(a,b) if a.fury~=b.fury then return a.fury end;return a.name<b.name end)
    local function eligible(p,family)
        local c=caps[p.guid] and caps[p.guid][family]
        return c and c.known and not self:RuleSetting("raidDisabled","RaidSupport",rules[family],mode) and not self:RuleExclusions("RaidSupport",rules[family],mode)[p.name]
    end
    -- Explicit primary overrides are shared through the existing atomic policy targets.
    for _,family in ipairs({"BATTLESHOUT","COMMANDSHOUT"}) do
        local pin=self:RuleSetting("raidTargets","RaidSupport",rules[family],mode)
        for _,p in ipairs(warriors) do if p.name==pin and eligible(p,family) and not used[p.guid] then assigned[p.guid]=family;used[p.guid]=true end end
    end
    local order={"BATTLESHOUT","COMMANDSHOUT"}
    if #warriors==1 and self:ShoutMightCovered(roster) then order={"COMMANDSHOUT","BATTLESHOUT"} end
    for _,family in ipairs(order) do
        local filled=false;for _,v in pairs(assigned) do if v==family then filled=true end end
        if not filled then for _,p in ipairs(warriors) do if not used[p.guid] and eligible(p,family) then assigned[p.guid]=family;used[p.guid]=true;break end end end
    end
    -- Extra warriors are backups, never simultaneously assigned both exclusive shouts.
    for i,p in ipairs(warriors) do if not used[p.guid] then
        local first=i%2==1 and "BATTLESHOUT" or "COMMANDSHOUT"
        local second=first=="BATTLESHOUT" and "COMMANDSHOUT" or "BATTLESHOUT"
        if eligible(p,first) then assigned[p.guid]=first elseif eligible(p,second) then assigned[p.guid]=second end
    end end
    return assigned,warriors
end
function M:ShoutCandidates(family)
    local assigned,warriors=self:ShoutAssignments();local out={}
    for i,p in ipairs(warriors) do if assigned[p.guid]==family then out[#out+1]={guid=p.guid,name=p.name,family=family,confirmed=true,priority=i} end end
    local id=family=="BATTLESHOUT" and "4" or "5"
    local pin=self:RuleSetting("raidTargets","RaidSupport",id,self:SetupMode())
    table.sort(out,function(a,b) if (a.name==pin)~=(b.name==pin) then return a.name==pin end;return a.priority<b.priority end)
    return out,self.supportBoss.rules[tonumber(id)]
end
function M:UtilityTaskOptions(boss,rule,order)
    local family=rule.families[1]
    local args={
        active={type="toggle",name=self:Text("Assignment active","Aktív kiosztás"),order=1,disabled=function() return not self:CanEditAssignments() end,get=function() return self:RuleEnabled(rule,self:SetupMode()) end,set=function(_,v) self:SetRaidActive(boss.id,rule.id,v) end},
        roster={type="description",order=3,name=function()
            local out={};for _,p in ipairs(self:CommandCandidates(family)) do out[#out+1]=p.name end
            return self:Text("Assigned: ","Kiosztva: ")..(#out>0 and table.concat(out,", ") or "—")
        end},
        test={type="execute",order=4,name=self:Text("Test request","Kérés teszt"),disabled=function() return self.active or InCombatLockdown() end,func=function() self:TestManualRequest(family) end},
    }
    if rule.shout then
        args.caster={type="select",order=2,name=self:Text("Primary warrior","Elsődleges warrior"),disabled=function() return not self:CanEditAssignments() end,
            values=function() local v={[""]=self:Text("Automatic","Automatikus")};for _,r in pairs(self:SetupData()) do if r.class=="WARRIOR" then v[r.name]=r.name end end;return v end,
            get=function() return self:RuleSetting("raidTargets",boss.id,rule.id,self:SetupMode()) or "" end,
            set=function(_,v)
                local valid=v=="";for _,r in pairs(self:SetupData()) do if r.class=="WARRIOR" and r.name==v then valid=true end end;if not valid then return end
                self:SetRuleSetting("raidTargets",boss.id,rule.id,v~="" and v or nil)
            end}
        args.note={type="description",order=5,name=self:Text("Each warrior maintains one shout. With two warriors, Battle and Commanding have separate owners. One warrior uses Commanding when max-rank Might is observed on all relevant recipients; otherwise Battle. Buff Watch monitors the assigned shout continuously: missing coverage or expiry requests a refresh. A timed bar starts silently; configured countdown/final alerts occur near or at expiry. Manual RL requests are optional. PallyPower only replaces Might after adequate Battle Shout is actually observed.","Egy warrior egy shoutot tart fenn. Két warriornál külön gazdája van a Battle és Commanding Shoutnak. Egy warrior Commandinget kap, ha minden érintetten megfigyelhető a maxrank Might; egyébként Battle-t. A Bufffigyelő folyamatosan figyeli a kiosztott shoutot: hiánynál vagy lejáratkor frissítést kér. Az időzítőcsík némán indul; a beállított countdown/jelzés a lejárat előtt vagy a lejáratkor érkezik. A kézi RL-kérés kiegészítő lehetőség. A PallyPower csak ténylegesen megfigyelt, megfelelő Battle Shout mellett váltja ki a Mightot.")}
    else
        args.note={type="description",order=5,name=self:Text("Mark of Blood goes on the selected enemy, not the tank. The DK must know the talent. Manual leader request; for a tank victim, verified exhausted personal defenses are required. This is reactive healing, not guaranteed damage reduction.","A Mark of Blood a kiválasztott ellenségre kerül, nem a tankra. A DK-nak ismernie kell a talentet. Kézi vezetői kérés; tank áldozatnál igazoltan elfogyott saját védelmek szükségesek. Reaktív gyógyítás, nem garantált sebzéscsökkentés.")}
    end
    return {type="group",inline=true,name=rule.label,order=order,args=args}
end
