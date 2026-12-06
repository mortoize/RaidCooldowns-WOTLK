local M=MortoizesRaidCooldowns
local might={0,12,25};local wisdom={0,10,20};local spring={0,7,12,20}
local function rank(v,max) return math.max(0,math.min(max,math.floor(tonumber(v) or 0))) end
function M:PaladinEffectValue(b,c)
    if not c then return 0 end
    if c.value then return c.value end
    local data=self.ppEffectData.greater[b];local r=rank(c.rank,#data)
    if r<1 then return 0 end
    local bonus=b==1 and wisdom[rank(c.talent,2)+1] or b==2 and might[rank(c.talent,2)+1] or 0
    return data[r].value*(1+bonus/100)
end
function M:PaladinAuraValue(a,c)
    if not c then return 0 end
    local data=self.ppEffectData.auras[a];local r=rank(c.rank,#data)
    if r<1 then return 0 end
    local v=data[r].value
    if a==1 then v=v*(1+({0,17,34,50})[rank(c.talent,3)+1]/100)
    elseif a==2 and rank(c.talent,1)>0 then v=v*1.5
    elseif a==3 then v=v+rank(c.talent,3)*5 end
    return v
end
function M:LearnedPaladinSpells()
    local learned={};local i=1
    while GetSpellName do
        local name,r=GetSpellName(i,BOOKTYPE_SPELL or "spell");if not name then break end
        learned[name]=math.max(learned[name] or 0,tonumber((r or ""):match("%d+")) or 1);i=i+1
    end
    return learned
end
function M:LocalPaladinBlessing(b,learned)
    local normal=learned[GetSpellInfo(self.ppNormalSpells[b])]
    local greater=learned[GetSpellInfo(self.ppGreaterSpells[b])]
    if not normal and not greater then return nil,false,false end
    local talent=b==1 and (self:TalentRank(20244) or 0) or b==2 and (self:TalentRank(20042) or 0) or 0
    local ng=self.ppEffectData.normal[b];local gg=self.ppEffectData.greater[b]
    local nv=normal and ng[rank(normal,#ng)].value or 0
    local gv=greater and gg[rank(greater,#gg)].value or 0
    local base=math.max(nv,gv);local canonical=greater
    if not canonical then for i,c in ipairs(gg) do if c.value<=base then canonical=i end end end
    local c={rank=canonical or 1,talent=talent,normalRank=normal,greaterRank=greater,
        value=base*(1+(b==1 and wisdom[rank(talent,2)+1] or b==2 and might[rank(talent,2)+1] or 0)/100)}
    return c,normal~=nil,greater~=nil
end
function M:LocalPaladinAura(a,learned)
    local ids={465,7294,19746,19876,19888,19891,32223}
    local r=learned[GetSpellInfo(ids[a])];if not r then return end
    local talent=a==1 and (self:TalentRank(20138) or 0) or a==2 and (self:TalentRank(31869) or 0) or a==3 and (self:TalentRank(20254) or 0) or 0
    return {rank=r,talent=talent}
end
-- Shared InspectData contains the actual active build, including cached guild
-- observations. For planning, spells available at that level are assumed trained.
-- No native PP capability table or shared snapshot is changed by this projection.
function M:PaladinInspectTalents(r)
    local c=r.inspect
    if r.class~="PALADIN" or not c or (c.state~="U" and c.state~="C") or c.talentsComplete==false or
        (c.activeGroup~=1 and c.activeGroup~=2) or type(c.ranks)~="string" or c.ranks:sub(1,1)~=";" then return end
    return c
end
function M:InferredPaladinAuras(r)
    if r.class~="PALADIN" then return end
    local c=self:PaladinInspectTalents(r)
    local level=tonumber(r.level)
    if not level or level<1 then level=c and tonumber(c.level) end
    if not level or level<1 then level=80 end
    local talents={{2,4,3,3},{3,5,3,1},{1,4,1,3}};local out={}
    for a,series in ipairs(self.ppEffectData.auras) do
        local best;for i,spell in ipairs(series) do if (spell.level or 0)<=level then best=i end end
        if best then
            local t=talents[a];local bonus=c and t and rank(c.ranks:match(";"..t[1]..":"..t[2]..":"..t[3]..":(%d+);"),t[4]) or 0
            out[a]={rank=best,talent=bonus}
        end
    end
    return out,c~=nil
end
function M:InspectedPaladinBlessings(r)
    local c=self:PaladinInspectTalents(r);if not c then return end
    local function talent(tab,tier,column,max)
        return rank(tonumber(c.ranks:match(";"..tab..":"..tier..":"..column..":(%d+);")),max)
    end
    -- Original PALADIN talent positions, also retained in GearLens TalentData.
    local sanctuary=talent(2,5,2,1)>0
    local level=tonumber(r.level)
    if not level or level<1 then level=tonumber(c.level) end
    if not level or level<1 then level=80 end
    local function learned(series)
        local best
        for i,spell in ipairs(series) do if (spell.level or 0)<=level then best=i end end
        return best
    end
    local data={AuraInfo=self:InferredPaladinAuras(r)};local normal,greater={},{}
    for b=1,4 do
        normal[b]=false;greater[b]=false
        if b~=4 or sanctuary then
            local ns,gs=self.ppEffectData.normal[b],self.ppEffectData.greater[b]
            local n,g=learned(ns),learned(gs)
            if n or g then
                local bonus=b==1 and talent(1,4,3,2) or b==2 and talent(3,2,3,2) or 0
                local value=math.max(n and ns[n].value or 0,g and gs[g].value or 0)
                local canonical=g
                if not canonical then for i,spell in ipairs(gs) do if spell.value<=value then canonical=i end end end
                data[b]={rank=canonical or 1,talent=bonus,normalRank=n,greaterRank=g,
                    value=value*(1+(b==1 and wisdom[bonus+1] or b==2 and might[bonus+1] or 0)/100)}
                normal[b]=n~=nil;greater[b]=g~=nil
            end
        end
    end
    return data,normal,greater
end
function M:PaladinWanted(r,role)
    local wanted=self:Copy(self.ppPriorities[role])
    local feral=r.spec=="FERAL"
    if not feral and r.class=="DRUID" and r.inspect and r.inspect.stamp and math.abs(time()-r.inspect.stamp)<=300 then
        local a,b,c=tostring(r.inspect.points):match("^(%d+)[/ %-](%d+)[/ %-](%d+)$");a,b,c=tonumber(a),tonumber(b),tonumber(c)
        feral=b and b>=31 and b>a and b>c
    end
    -- Feral and DK roles can remain uncertain without losing their proven AP use.
    if role=="UNKNOWN" and (r.class=="DEATHKNIGHT" or r.class=="WARRIOR" or r.class=="ROGUE" or r.class=="HUNTER" or r.class=="DRUID" and feral) then
        wanted={3,2,4}
    end
    for _,b in ipairs({3,2,1,4}) do local found=false;for _,v in ipairs(wanted) do if v==b then found=true;break end end;if not found then wanted[#wanted+1]=b end end
    return wanted
end
function M:PaladinClassWanted(class,players,d)
    local custom=d.classPriorities and d.classPriorities[class];local wanted={};local seen={};local role,first,protect
    for _,r in ipairs(players) do if r.class==class then
        if not first then first=r;role=r.role elseif role~=r.role then role=false end
        if r.role=="PROT" then protect=true end
    end end
    local source=custom or (role and role~="UNKNOWN" and first and self:PaladinWanted(first,role)) or self.ppClassPriorities[class] or {3,2,1,4}
    if protect then wanted[1]=4;seen[4]=true end
    for _,list in ipairs({source,self.ppClassPriorities[class] or {3,2,1,4}}) do for _,b in ipairs(list) do if b>=1 and b<=4 and not seen[b] then wanted[#wanted+1]=b;seen[b]=true end end end
    return wanted
end
function M:PaladinEquivalentValue(b,level)
    if not level or level<=0 then return nil end
    if b==2 then return 548*(level==2 and 1.25 or 1) end
    if b==1 then return 91*(level==2 and 1.2 or 1) end
end
function M:AssignPaladinAuras(plan,order,used,override)
    -- A six-bit matching preserves scarce auras instead of consuming their only
    -- provider greedily. Fixed tank/manual/AM assignments have already been made.
    local weights={};for i,a in ipairs(order) do if not weights[a] then weights[a]=10^(7-i) end end
    local function better(a,b)
        if not b or a.score~=b.score then return not b or a.score>b.score end
        for _,aura in ipairs(order) do local av,bv=a.quality[aura] or 0,b.quality[aura] or 0;if av~=bv then return av>bv end end
        return a.amPriority>b.amPriority
    end
    local states={[0]={score=0,quality={},amPriority=0,assign={}}}
    for _,p in ipairs(plan.providers) do if p.enabled and (p.reported or p.inferred) and p.role~="PROT" and p.role~="HEAL" and not override[p.name] and not plan.auras[p.name] then
        local nextStates={}
        for mask,st in pairs(states) do
            local function keep(m,s,a)
                local assign=self:Copy(st.assign);local q=self:Copy(st.quality);local am=st.amPriority
                if a then assign[p.name]=a;q[a]=self:PaladinAuraValue(a,p.auras[a]);if a==order[1] and p.am then am=am+1 end end
                local candidate={score=s,quality=q,amPriority=am,assign=assign}
                if better(candidate,nextStates[m]) then nextStates[m]=candidate end
            end
            keep(mask,st.score)
            for a=1,6 do local bit=2^(a-1)
                if not used[a] and p.auras[a] and math.floor(mask/bit)%2==0 then
                    keep(mask+bit,st.score+(weights[a] or 1),a)
                end
            end
        end
        states=nextStates
    end end
    local best
    for _,st in pairs(states) do if better(st,best) then best=st end end
    for name,a in pairs(best and best.assign or {}) do plan.auras[name]=a;used[a]=true end
end
