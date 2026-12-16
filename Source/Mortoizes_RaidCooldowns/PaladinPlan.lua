local M=MortoizesRaidCooldowns
local nativeCopy=M.Copy
M.ppClasses={WARRIOR=1,ROGUE=2,PRIEST=3,DRUID=4,PALADIN=5,HUNTER=6,MAGE=7,WARLOCK=8,SHAMAN=9,DEATHKNIGHT=10}
M.ppBlessings={[0]="—",[1]="Wisdom",[2]="Might",[3]="Kings",[4]="Sanctuary"}
M.ppNormalSpells={19742,19740,20217,20911}
M.ppGreaterSpells={25894,25782,25898,25899}
M.ppAuras={[0]="—",[1]="Devotion Aura",[2]="Retribution Aura",[3]="Concentration Aura",[4]="Shadow Resistance Aura",[5]="Frost Resistance Aura",[6]="Fire Resistance Aura",[7]="Crusader Aura"}
-- Policy defaults, not gear-specific simulations of optimal throughput.
M.ppPriorities={PROT={4,3,2,1},TANK={3,4,2},HEAL={3,1,4},CASTER={3,1,4},MELEE={2,3,4},HYBRID={2,3,1,4},UNKNOWN={3,4}}
M.ppClassPriorities={WARRIOR={2,3,4,1},ROGUE={2,3,4,1},DEATHKNIGHT={2,3,4,1},HUNTER={2,3,1,4},PRIEST={3,1,4,2},MAGE={3,1,4,2},WARLOCK={3,1,4,2},DRUID={3,1,2,4},SHAMAN={3,1,2,4},PALADIN={3,1,2,4}}

function M:InitPaladins()
    self.db.paladins=self.db.paladins or {enabled=true,automatic=true,roles={},excluded={},auras={},priority={},coverage={}}
    local d=self.db.paladins
    for _,k in ipairs({"roles","excluded","auras","priority","coverage","preferred","classPriorities"}) do d[k]=d[k] or {} end
end
function M:PaladinSettings()
    if self.raidSetup then
        self.raidSetup.paladins=self.raidSetup.paladins or self:Copy(self.db.paladins)
        return self.raidSetup.paladins
    end
    return self.db.paladins
end
function M:PaladinScope()
    return self.raidSetup and (self.raidSetup.ppScope or "general") or self.ppScope or "general"
end
function M:PaladinAMAllowed(r,rule)
    local d=self:PaladinSettings()
    if self:PaladinRole(r,d)=="PROT" then return false end
    if self:PaladinRole(r,d)=="HEAL" and rule.instruction then
        for a=2,6 do if rule.instruction:find(self.ppAuras[a],1,true) then return false end end
    end
    local fixed=d.enabled and d.auras[rule.boss] and d.auras[rule.boss][r.name]
    if fixed and rule.instruction then
        for a=4,6 do if rule.instruction:find(self.ppAuras[a],1,true) and fixed~=a then return false end end
    end
    if not self.raidSetup and rule.instruction then
        local _,_,_,_,providers=self:PaladinContext();local data=providers[r.name]
        for a=4,6 do if rule.instruction:find(self.ppAuras[a],1,true) then
            if r.name==UnitName("player") then return self:LocalPaladinAura(a,self:LearnedPaladinSpells())~=nil end
            if data and data.AuraInfo then local c=data.AuraInfo[a];return c and (tonumber(c.rank) or 0)>0 or false end
        end end
    end
    return true
end
function M:PaladinRole(r,d)
    -- Explicit observed tank role always protects the tank's fixed requirements.
    if r.role=="TANK" or r.role=="MAINTANK" then return r.class=="PALADIN" and "PROT" or "TANK" end
    if not self.raidSetup and r.class=="PALADIN" and r.name==UnitName("player") and GetTalentTabInfo then
        local _,_,points=GetTalentTabInfo(2);if points and points>=31 then return "PROT" end
    end
    local override=d.roles[r.name]
    if override=="TANK" and r.class=="PALADIN" then return "PROT" end
    if override then return override end
    if r.role=="HEAL" or r.role=="HEALER" then return "HEAL" end
    local tab
    if not self.raidSetup and r.name==UnitName("player") and GetTalentTabInfo then
        local best=30
        for i=1,3 do local _,_,points=GetTalentTabInfo(i);if points and points>best then best=points;tab=i end end
    end
    if not tab and r.inspect and (self:PaladinInspectTalents(r) or r.inspect.stamp and math.abs(time()-r.inspect.stamp)<=300) then
        local a,b,c=tostring(r.inspect.points):match("^(%d+)[/ %-](%d+)[/ %-](%d+)$")
        a,b,c=tonumber(a),tonumber(b),tonumber(c)
        if a and math.max(a,b,c)>=31 then
            if a>b and a>c then tab=1 elseif b>a and b>c then tab=2 elseif c>a and c>b then tab=3 end
        end
    end
    local spec=r.spec
    if r.class=="PALADIN" then
        if tab==2 or spec=="PROT" then return "PROT" end
        if tab==1 or spec=="HOLY" then return "HEAL" end
        if tab==3 or spec=="RET" or r.role=="DPS" or r.role=="DAMAGER" then return "HYBRID" end
    elseif r.class=="DRUID" then
        if tab==3 or spec=="RESTO" then return "HEAL" end
        if tab==2 or spec=="FERAL" then return (r.role=="DPS" or r.role=="DAMAGER") and "MELEE" or "UNKNOWN" end
        if tab==1 or spec=="BALANCE" then return "CASTER" end
    elseif r.class=="SHAMAN" then
        if tab==3 or spec=="RESTO" then return "HEAL" end
        if tab==2 or spec=="ENH" then return "HYBRID" end
        if tab==1 or spec=="ELEMENTAL" then return "CASTER" end
    elseif r.class=="PRIEST" then return (tab==1 or tab==2 or spec=="DISC" or spec=="HOLY") and "HEAL" or "CASTER"
    elseif r.class=="MAGE" or r.class=="WARLOCK" then return "CASTER"
    elseif r.class=="HUNTER" then return "HYBRID"
    elseif r.class=="ROGUE" then return "MELEE"
    elseif r.class=="WARRIOR" then
        if tab==3 or spec=="PROT" then return "TANK" end
        return (tab==1 or tab==2 or r.role=="DPS" or r.role=="DAMAGER") and "MELEE" or "UNKNOWN"
    elseif r.class=="DEATHKNIGHT" then return (r.role=="DPS" or r.role=="DAMAGER") and "MELEE" or "UNKNOWN" end
    return "UNKNOWN"
end
local function known(c) return type(c)=="table" and tonumber(c.rank) and tonumber(c.rank)>0 end
function M:ObservedBlessingCoverage(unit)
    local out={}
    if self.raidSetup or not unit or not UnitBuff or UnitIsVisible and not UnitIsVisible(unit) then return out end
    for i=1,40 do
        local name,_,_,_,_,_,expires,caster,_,_,id=UnitBuff(unit,i);if not name then break end
        local b=id==58777 and 1 or id==47436 and 2
        if b and (not expires or expires==0 or expires>GetTime()+5) then
            local strength=1
            if caster and UnitGUID(caster)==UnitGUID("player") then
                local rank=self:TalentRank(b==1 and 16187 or 12318) or 0
                if rank>=(b==1 and 3 or 5) then strength=2 end
            end
            out[b]=strength
        end
    end
    return out
end
function M:PaladinBuffChanged(unit)
    if self.raidSetup or not self.db.paladins.enabled or InCombatLockdown() or self.active or self.observedEncounter then return end
    local found=false;for _,r in pairs(self.roster) do if r.unit==unit then found=true;break end end;if not found then return end
    local c=self:ObservedBlessingCoverage(unit);local signature=(c[1] or 0)..":"..(c[2] or 0)
    self.ppBuffSignatures=self.ppBuffSignatures or {}
    if self.ppBuffSignatures[unit]~=signature then self.ppBuffSignatures[unit]=signature;self:QueuePaladinRefresh() end
end
function M:PaladinProviders(roster,d,caps)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local out={}
    for guid,r in pairs(roster) do if r.class=="PALADIN" and r.online and type(r.name)=="string" then
        local role=self:PaladinRole(r,d)
        local data=AllPallys and AllPallys[r.name]
        local greater,normal={},{}
        -- Local spellbook is authoritative even before PallyPower's first SELF.
        if not self.raidSetup and guid==UnitGUID("player") then
            data=self:Copy(data or {AuraInfo={}})
            local spells=self.ppNormalSpells;local learned=self:LearnedPaladinSpells()
            data.AuraInfo=data.AuraInfo or {}
            for index,id in ipairs({465,7294,19746,19876,19888,19891}) do
                data.AuraInfo[index]=self:LocalPaladinAura(index,learned)
            end
            for b,id in ipairs(spells) do local name=GetSpellInfo(id)
                data[b],normal[b],greater[b]=self:LocalPaladinBlessing(b,learned)
            end
        end
        if self.raidSetup then
            data={AuraInfo={}}
            for i=1,4 do if i~=4 or role=="PROT" then data[i]={rank=#self.ppEffectData.greater[i],talent=(i==1 and role=="HEAL" or i==2 and role=="HYBRID") and 2 or 0} end end
            for i in pairs(data) do if type(i)=="number" then greater[i]=true end end
            for i=1,6 do data.AuraInfo[i]={rank=#self.ppEffectData.auras[i],talent=0} end
        end
        local reported=data~=nil;local inferred,inspected=false,false
        if not data then
            local derived,n,g=self:InspectedPaladinBlessings(r)
            if derived then data,normal,greater=derived,n,g;inferred,inspected=true,true end
        end
        if not data and self.rosterKind=="party" then
            -- A task plan must also include party paladins without either addon.
            -- These are unconfirmed baseline assignments, never spell reports.
            -- Do not infer talents, improved strength or Sanctuary.
            data={};inferred=true
            for b=1,3 do data[b]={rank=1,talent=0,value=0};greater[b]=true;normal[b]=true end
        end
        if not data then data={AuraInfo=self:InferredPaladinAuras(r)};inferred=true end
        local auraInferred,auraInspected=false,false
        if data and not data.AuraInfo then
            -- SELF may arrive before ASELF. Only fill an absent aura report;
            -- an explicit empty/partial ASELF and the local spellbook win.
            local a,c=self:InferredPaladinAuras(r)
            if a then data=self:Copy(data);data.AuraInfo=a;auraInferred=true;auraInspected=c end
        end
        local p={name=r.name,guid=guid,role=role,bless={},greater=greater,normal=normal,auras={},enabled=not d.excluded[r.name],reported=reported,inferred=inferred,inspected=inspected,
            auraInferred=auraInferred,auraInspected=auraInspected,
            am=caps[guid] and caps[guid].AM and caps[guid].AM.known==true}
        p.addonState=self:PaladinAddonState(guid,reported);p.addonPriority=(p.addonState=="present" or p.addonState=="sample") and 1 or 0
        for i=1,4 do if known(data and data[i]) then p.bless[i]=data[i] end end
        for i=1,6 do if known(data and data.AuraInfo and data.AuraInfo[i]) then p.auras[i]=data.AuraInfo[i] end end
        out[#out+1]=p
    end end
    table.sort(out,function(a,b) return a.name<b.name end);return out
end
-- Only 16 blessing coverage masks. Each provider contributes at most one blessing
-- per recipient. Matching beats greedy assignment when Sanctuary is scarce.
function M:MatchBlessings(providers,wanted,tankPaladin,preferred)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local weights={};for i,b in ipairs(wanted) do weights[b]=10^(6-i) end
    local function better(a,b)
        if not b or a.score~=b.score then return not b or a.score>b.score end
        for _,blessing in ipairs(wanted) do
            local av,bv=a.addons[blessing] or 0,b.addons[blessing] or 0
            if av~=bv then return av>bv end
        end
        for _,blessing in ipairs(wanted) do
            local av,bv=a.quality[blessing] or 0,b.quality[blessing] or 0
            if av~=bv then return av>bv end
        end
        return a.stable>b.stable
    end
    local states={[0]={score=0,addons={},quality={},stable=0,assign={}}}
    for _,p in ipairs(providers) do
        local nextStates={}
        local ownSanctuary=p.name==tankPaladin and p.enabled and p.bless[4] and weights[4]
        for mask=0,15 do local state=states[mask];if state then
            local function keep(m,score,b)
                -- A zero-blessing candidate does not change comparison fields.
                -- Avoid three discarded copies only with the original pure copier
                -- and ordinary inputs; extension hooks keep the original sequence.
                if b==0 and self.Copy==nativeCopy and getmetatable(p)==nil
                    and getmetatable(wanted)==nil and type(p.name)=="string"
                    and not better(state,nextStates[m])then return end
                local a=self:Copy(state.assign);a[p.name]=b~=0 and b or nil
                local q=self:Copy(state.quality);local addons=self:Copy(state.addons);local stable=state.stable
                if b~=0 then addons[b]=p.addonPriority==nil and 1 or p.addonPriority;q[b]=self:PaladinEffectValue(b,p.bless[b]);stable=stable+(preferred and preferred[p.name]==b and 2 or 0)+(p.greater and p.greater[b] and 1 or 0) end
                local candidate={score=score,assign=a,addons=addons,quality=q,stable=stable}
                if better(candidate,nextStates[m]) then nextStates[m]=candidate end
            end
            if not ownSanctuary and not p.classBase then keep(mask,state.score,0) end
            if p.enabled then for b=1,4 do local c=p.bless[b]
                local bit=2^(b-1)
                if c and weights[b] and (not ownSanctuary or b==4) and math.floor(mask/bit)%2==0 then
                    -- Preserve coverage and forced tank requirements first, then
                    -- prefer addon users for earlier priorities, strength and stability.
                    keep(mask+bit,state.score+weights[b],b)
                end
            end end
        end end
        states=nextStates
    end
    local best;for mask=0,15 do local st=states[mask];if st and better(st,best) then best=st end end
    return best and best.assign or {}
end
function M:BuildPaladinPlan(scope)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local roster,caps=self:SetupData();local d=self:PaladinSettings()
    scope=scope or self:PaladinScope()
    local plan={scope=scope,providers=self:PaladinProviders(roster,d,caps),players={},greater={},normal={},auras={},missing={}}
    for guid,r in pairs(roster) do if r.online and self.ppClasses[r.class] and type(r.name)=="string" then
        local role=self:PaladinRole(r,d);local wanted=self:PaladinWanted(r,role)
        local preferred=d.preferred and d.preferred[r.name]
        if preferred and role~="PROT" then for i,b in ipairs(wanted) do if b==preferred then table.remove(wanted,i);table.insert(wanted,1,b);break end end end
        local coverage=d.coverage[scope] or d.coverage.general or {};local alternatives={}
        -- A short observed aura is not a promise of maintained encounter coverage.
        local observed={}
        -- Only an explicit maintained, equal-or-stronger equivalent can remove a
        -- blessing. Class presence alone never proves that a shout/totem is up.
        for i=#wanted,1,-1 do
            local b=wanted[i];local level=coverage[b];if not level or level==0 then level=observed[b] end
            if (b==1 or b==2) and level and level>0 then
                local best=0;for _,p in ipairs(plan.providers) do if p.enabled and p.bless[b] then best=math.max(best,self:PaladinEffectValue(b,p.bless[b])) end end
                local equivalent=self:PaladinEquivalentValue(b,level)
                if equivalent then alternatives[b]={value=equivalent,blessingValue=best,replaces=best>0 and equivalent>=best};if alternatives[b].replaces then table.remove(wanted,i) end end
            end
        end
        plan.players[#plan.players+1]={guid=guid,name=r.name,class=r.class,spec=r.spec,inspect=r.inspect,role=role,alternatives=alternatives,observedTank=r.role=="TANK" or r.role=="MAINTANK",wanted=wanted}
    end end
    table.sort(plan.players,function(a,b) if a.class~=b.class then return a.class<b.class end return a.name<b.name end)
    plan.classPriorities={};plan.classAnchors={}
    for class in pairs(self.ppClasses) do
        local wanted=self:PaladinClassWanted(class,plan.players,d);local tank
        for _,r in ipairs(plan.players) do if r.class==class and r.role=="PROT" and (not tank or r.name<tank) then tank=r.name end end
        -- Explicit maintained alternatives remain deliberate opt-ins.
        for i=#wanted,1,-1 do local b=wanted[i];local any,all=false,true
            for _,r in ipairs(plan.players) do if r.class==class then any=true;if not (r.alternatives[b] and r.alternatives[b].replaces) then all=false end end end
            if any and all then table.remove(wanted,i) end
        end
        local shared=self:MatchBlessings(plan.providers,wanted,tank)
        plan.classPriorities[class]=wanted;plan.classAnchors[class]=shared
        for _,r in ipairs(plan.players) do if r.class==class then
            r.wanted=self:Copy(wanted);r.assigned=self:Copy(shared)
            local preferred=d.preferred[r.name]
            if preferred and r.role~="PROT" then
                for i,b in ipairs(r.wanted) do if b==preferred then table.remove(r.wanted,i);table.insert(r.wanted,1,b);break end end
                local restricted={}
                for _,p in ipairs(plan.providers) do local copy=self:Copy(p)
                    for b in pairs(copy.bless) do if p.normal[b]==false and shared[p.name]~=b then copy.bless[b]=nil end end
                    if shared[p.name] and p.normal[shared[p.name]]==false then copy.classBase=shared[p.name] end
                    restricted[#restricted+1]=copy
                end
                r.assigned=self:MatchBlessings(restricted,r.wanted,nil,shared)
            end
            -- Multiple Protection paladins retain their own Sanctuary through
            -- real normal exceptions when those capabilities permit a swap.
            if r.role=="PROT" and r.name~=tank and r.assigned[r.name]~=4 then
                local own,other;for _,p in ipairs(plan.providers) do if p.name==r.name then own=p end;if r.assigned[p.name]==4 then other=p end end
                local old=r.assigned[r.name]
                if own and own.enabled and own.bless[4] and own.normal[4]~=false and other and old and other.normal[old]~=false then r.assigned[r.name]=4;r.assigned[other.name]=old end
            end
            local have={};for _,b in pairs(r.assigned) do have[b]=true end
            r.missing={};for _,b in ipairs(r.wanted) do if not have[b] then r.missing[#r.missing+1]=self.ppBlessings[b] end end
        end end
    end
    for _,p in ipairs(plan.providers) do if p.enabled and (p.reported or p.inferred) then
        plan.greater[p.name]={};plan.normal[p.name]={}
        for class,cid in pairs(self.ppClasses) do
            local counts,hasZero={},false
            for _,r in ipairs(plan.players) do if r.class==class then local b=r.assigned[p.name] or 0;counts[b]=(counts[b] or 0)+1;if b==0 then hasZero=true end end end
            local base,n=0,0
            -- Normal assignment 0 means inherit Greater in PallyPower, NOT opt out.
            if not hasZero then for b=1,4 do if p.greater[b]~=false and (counts[b] or 0)>n then base,n=b,counts[b] end end end
            local fixed=plan.classAnchors[class] and plan.classAnchors[class][p.name]
            if fixed and p.normal[fixed]==false and (counts[fixed] or 0)>0 then base=fixed end
            if class=="PALADIN" and p.role=="PROT" and p.bless[4] and p.greater[4]~=false and not hasZero and (p.normal[4]~=false or (counts[4] or 0)>0) then base=4 end
            plan.greater[p.name][cid]=base;plan.normal[p.name][cid]={}
            for _,r in ipairs(plan.players) do if r.class==class then
                local b=r.assigned[p.name] or 0
                if b~=base and b>0 then plan.normal[p.name][cid][r.name]=b end
            end end
        end
    end end
    local used={};local override=d.auras[scope] or {};local priority=d.priority[scope] or (self.catalogBosses[scope] and self.catalogBosses[scope].preferredAura) or 3
    for _,p in ipairs(plan.providers) do if p.enabled and (p.reported or p.inferred) then
        local fixed=(p.role=="PROT" or p.role=="HEAL") and 1 or override[p.name]
        if fixed and p.auras[fixed] then plan.auras[p.name]=fixed;used[fixed]=true
        elseif fixed then plan.missing[#plan.missing+1]=p.name..": "..self.ppAuras[fixed] end
    end end
    -- Every AM participant in a resistance rotation needs their OWN matching aura.
    local boss=self.catalogBosses[scope];local required
    for _,rule in ipairs(boss and boss.rules or {}) do
        if rule.families[1]=="AM" and self:RuleEnabled(rule,self:SetupMode()) then
            for a=4,6 do if rule.instruction and rule.instruction:find(self.ppAuras[a],1,true) then required=a end end
        end
    end
    if required then for _,p in ipairs(plan.providers) do
        if p.enabled and (p.reported or p.inferred) and p.am and p.role~="PROT" and p.role~="HEAL" and not override[p.name] and p.auras[required] then
            plan.auras[p.name]=required;used[required]=true
        end
    end end
    local order={priority,1,3,2,4,5,6}
    self:AssignPaladinAuras(plan,order,used,override)
    if not used[priority] then plan.missing[#plan.missing+1]=self.ppAuras[priority] end
    for _,p in ipairs(plan.providers) do if p.enabled and (p.reported or p.inferred) and not plan.auras[p.name] then
        -- Extra paladins may duplicate a useful aura; never force Crusader in combat.
        if p.role~="PROT" and p.role~="HEAL" and not override[p.name] then for _,a in ipairs(order) do if p.auras[a] then plan.auras[p.name]=a;break end end end
    end end
    return plan
end
