local M=MortoizesRaidCooldowns
local classes={DEATHKNIGHT="Death Knight",DRUID="Druid",HUNTER="Hunter",MAGE="Mage",PALADIN="Paladin",PRIEST="Priest",ROGUE="Rogue",SHAMAN="Shaman",WARLOCK="Warlock",WARRIOR="Warrior"}
local trees={DEATHKNIGHT={"Blood","Frost","Unholy"},DRUID={"Balance","Feral Combat","Restoration"},HUNTER={"Beast Mastery","Marksmanship","Survival"},MAGE={"Arcane","Fire","Frost"},PALADIN={"Holy","Protection","Retribution"},PRIEST={"Discipline","Holy","Shadow"},ROGUE={"Assassination","Combat","Subtlety"},SHAMAN={"Elemental","Enhancement","Restoration"},WARLOCK={"Affliction","Demonology","Destruction"},WARRIOR={"Arms","Fury","Protection"}}
local aliases={DEATHKNIGHT={BDK="BLOOD",FDK="FROST",UDK="UNHOLY",UH="UNHOLY",BLOODDK="BLOOD",BLOODDEATHKNIGHT="BLOOD"},DRUID={BOOMY="BALANCE",BOOMKIN="BALANCE",MOONKIN="BALANCE",FERAL="FERALCOMBAT",KITTY="CAT",FERALCAT="CAT",FERALBEAR="BEAR",FERALTANK="BEAR",RESTO="RESTORATION"},HUNTER={BM="BEASTMASTERY",MM="MARKSMANSHIP",SV="SURVIVAL",SURV="SURVIVAL"},MAGE={ARC="ARCANE"},PALADIN={PROT="PROTECTION",RET="RETRIBUTION",RETRI="RETRIBUTION"},PRIEST={DISC="DISCIPLINE",SH="SHADOW",SP="SHADOW",SPRIEST="SHADOW"},ROGUE={ASSA="ASSASSINATION",SUB="SUBTLETY"},SHAMAN={ELE="ELEMENTAL",ENH="ENHANCEMENT",ENHA="ENHANCEMENT",RESTO="RESTORATION"},WARLOCK={AFFLI="AFFLICTION",AFF="AFFLICTION",DEMO="DEMONOLOGY",DESTRO="DESTRUCTION"},WARRIOR={PROT="PROTECTION"}}
local function compact(v)return tostring(v or ""):upper():gsub("[^A-Z0-9]","")end
function M:PremadeSpecKey(class,spec)
    local G=_G.GRM335;local model=G and G.SpecModel
    if model and model.Normalize then spec=model.Normalize(class,spec)end
    local key=compact(spec);return aliases[class]and aliases[class][key]or key
end
function M:PremadeClassName(class)return classes[class]or class or "?"end
function M:PremadeDisplaySpec(class,spec)
    local key=self:PremadeSpecKey(class,spec)
    for _,name in ipairs(trees[class]or {})do if compact(name)==key then return name end end
    if key=="CAT"then return "Feral Cat"elseif key=="BEAR"then return "Feral Bear"end
    return spec and spec~=""and spec or "?"
end
function M:PremadeColoredName(name,class)
    local colors=CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS;local c=colors and colors[class]
    if not c then return name or "?"end
    return string.format("|cff%02x%02x%02x",math.floor(c.r*255+.5),math.floor(c.g*255+.5),math.floor(c.b*255+.5))..(name or "?").."|r"
end
local metricFields={"value","version","profile","stamp","snapshot","signature","partial","reported","staleModel","compatibility","state"}
local function metricCopy(m)local out={};for _,k in ipairs(metricFields)do out[k]=m[k]end;return out end
function M:PremadeMetric(m,state)
    if type(m)~="table"then return end
    local out=metricCopy(m);if state then out.state=state end
    local E=ElvUI and ElvUI[1];local A=E and E.GearLens
    if A and A.CharacterMetricCompatibility then
        local compatible,reason=A:CharacterMetricCompatibility(out)
        out.staleModel=not compatible;out.compatibility=reason
    elseif A and A.characterFormulaVersion and out.version then
        out.staleModel=out.version~=A.characterFormulaVersion
        out.compatibility=out.staleModel and "oldModel"or "current"
    end
    return out
end
function M:PremadeMetricDisplay(m)
    local metric=self:PremadeMetric(m);if not metric then return "?"end
    return(metric.state=="C"and "~"or "")..tostring(metric.value or "?")..(metric.partial and " ?"or "")..(metric.staleModel and(" [v"..tostring(metric.version or "?").."]")or "")
end
local function replaceMetric(old,new)
    if not old then return true end
    local before,after=tonumber(old.stamp)or 0,tonumber(new.stamp)or 0
    if after~=before then return after>before end
    -- A provider can complete partial data or upgrade its model without a new
    -- equipment observation. Equal timestamps are not equal computations.
    if old.compatibility=="current"and new.staleModel then return false end
    for _,field in ipairs(metricFields)do if old[field]~=new[field]then return true end end
    return false
end
local function newest(raw,build,field,manual)
    local prefix=build==2 and "off"or "";local a=prefix==""and field or prefix..field:sub(1,1):upper()..field:sub(2)
    local b=build==2 and "manualOff"..manual or "manual"..manual
    return math.max(tonumber(raw[a])or 0,tonumber(raw[b])or 0)
end
-- The shared service owns snapshots and score producers. This consumer never requests inspection.
function M:EnrichPremadeCharacter(c,record,presentation)
    c.roleEvidence={};self.premadeInspectNames=self.premadeInspectNames or {};self.premadeInspectNames[self:InviteNameKey(c.name)or c.name]=true
    self.premadeInspectKeys=self.premadeInspectKeys or {};if record.guid then self.premadeInspectKeys[record.guid]=true end
    local E=ElvUI and ElvUI[1];local I=E and E.InspectData;local G=_G.GRM335
    if not I or not I.GetCharacter or I.apiVersion and not I.initialized or G and G.Store and G.Store.IsLiveGuild and not G.Store.IsLiveGuild()then return end
    local r,state=I:GetCharacter(record.guid or c.name)
    if not r or r.class~=c.class or record.guid and record.guid~=r.guid or self:InviteNameKey(r.name)~=self:InviteNameKey(c.name)then return end
    local build=r.activeGroup;local stamp=tonumber(r.stamp)
    if(build~=1 and build~=2)or not stamp or stamp<=0 or r.talentsComplete==false then return end
    self.premadeInspectKeys=self.premadeInspectKeys or {};self.premadeInspectKeys[r.guid]=true
    local raw=presentation and presentation.raw or {};local specAt=newest(raw,build,"specDetectedAt","SpecSetAt")
    local report=presentation and presentation.report and presentation.report.data
    if report and report.s and report.s[build]==c.specs[build]then specAt=math.max(specAt,tonumber(report.o and report.o[build])or 0)end
    local index=r.specIndex;local points=r.points or {};local highest=-1;local best,tie
    for tab=1,3 do local value=tonumber(points[tab]);if value then if value>highest then highest=value;best=tab;tie=false elseif value==highest then tie=true end end end
    if best and(highest<=0 or tie or index~=best)then return end
    if not index or not trees[c.class]or not trees[c.class][index]then return end
    local observed=trees[c.class][index];local old=c.specs[build]or "";local same=old==""or self:PremadeSpecKey(c.class,old)==self:PremadeSpecKey(c.class,observed)
    -- Explicit Cat/Bear remains the finer GRM observation of the same Feral tree.
    if c.class=="DRUID"and index==2 and(self:PremadeSpecKey(c.class,old)=="CAT"or self:PremadeSpecKey(c.class,old)=="BEAR")then same=true;observed=old end
    local captured=tonumber(raw[build==2 and "offCapturedAt"or "capturedAt"])or 0
    if stamp<math.max(specAt,captured)then return end
    if old==""or not same then
        if not same and stamp<=specAt then return end
        c.specs[build]=observed;c.sources[build].spec="InspectData "..tostring(state or "C")
        if not same then c.scores[build]=nil;c.metrics[build]=nil;c.sources[build].gs=nil;c.sources[build].gls=nil end
    end
    local pair=I.GetScores and I:GetScores(r.guid)
    if pair and pair.activeGroup==build and pair.stamp==stamp then
        local scoreAt=newest(raw,build,"gearScoreDetectedAt","GearScoreSetAt")
        if report then scoreAt=math.max(scoreAt,tonumber(report.o and report.o[build+2])or 0)end
        if pair.gearScore and pair.gearScore.value and(stamp>scoreAt or not c.scores[build])then c.scores[build]=pair.gearScore.value;c.sources[build].gs="InspectData "..tostring(state or "C")end
        local m=self:PremadeMetric(pair.gearLensScore,state)
        local old=self:PremadeMetric(c.metrics[build]);c.metrics[build]=old
        if m and replaceMetric(old,m)then c.metrics[build]=m;c.sources[build].gls="GearLens / InspectData "..tostring(state or "C")end
    end
    local A=E and E.GearLens;local role,profile
    if A and I.TalentRank and A.talentLocations and type(r.ranks)=="string"then
        local t={};for field,loc in pairs(A.talentLocations[c.class]or {})do t[field]=I:TalentRank(r,loc[1],loc[2],loc[3])end
        if c.class=="DEATHKNIGHT"and A.DeathKnightProfile then
            local decisive=index==1 and((t.vampiricBlood or 0)>0 or(t.willOfTheNecropolis or 0)>0 or(t.dancingRuneWeapon or 0)>0)or index==2 and(t.frigidDreadplate or 0)>0
            if decisive then profile=A:DeathKnightProfile(index,{class=c.class,talents=t});local def=A.byID and A.byID[profile];role=def and def.class==c.class and def.role end
        elseif c.class=="DRUID"and index==2 and(t.naturalReaction or 0)>0 then role="TANK";profile="BEAR"end
    end
    if role and self:PremadeRoleAllowed(c.class,role)then c.roleEvidence[build]={role=role,profile=profile,source="GearLens / InspectData talents",stamp=stamp,build=build}end
end
function M:AttachPremadeDataService()
    local E=ElvUI and ElvUI[1];local I=E and E.InspectData
    if not I or not I.RegisterCallback or I==self.premadeDataService then return end
    self.premadeDataOwner=self.premadeDataOwner or {};local owner=self.premadeDataOwner
    if self.premadeDataService and self.premadeDataService.UnregisterCallback then self.premadeDataService:UnregisterCallback(owner)end
    self.premadeDataService=I
    I:RegisterCallback(owner,function(_,event,guid)
        if event=="UPDATE"or event=="PROFESSIONS"or event=="METRIC"or event=="PURGED"or event=="GUILD_ROSTER"then
            local relevant=M.premadeInspectKeys and M.premadeInspectKeys[guid]
            if not relevant and guid and I.GetCharacter and M.premadeInspectNames then local r=I:GetCharacter(guid);relevant=r and M.premadeInspectNames[M:InviteNameKey(r.name)or r.name]end
            if event=="PURGED"or event=="GUILD_ROSTER"or relevant then M.premadeCandidates=nil;M.premadeCharacters=nil;M.premadeDataDirty=true end
        end
    end)
end
function M:PremadeBuildRole(c,build)
    local e=c and c.roleEvidence and c.roleEvidence[build]
    if e then return e.role,e.source end
    return c and self:PremadeSpecRole(c.class,c.specs[build])or nil,c and c.sources and c.sources[build]and c.sources[build].spec or "GRM"
end
-- All terms must match the same owned character/build; MAIN name is also searchable.
function M:PremadeSearchTerms(query)
    local out={};local at=1;query=tostring(query or ""):lower()
    while at<=#query do
        local _,last=query:find("^%s+",at);if last then at=last+1 end;if at>#query then break end
        local field,tail=query:match("^(%a+):()",at);if field and(field=="class"or field=="spec"or field=="name")then at=tail else field=nil end
        local value
        if query:sub(at,at)=='"'then local stop=query:find('"',at+1,true)or #query+1;value=query:sub(at+1,stop-1);at=stop+1
        else local stop=query:find("%s",at)or #query+1;value=query:sub(at,stop-1);at=stop end
        if value and value~=""then out[#out+1]={field=field,value=value}end
    end
    return out
end
function M:PremadeMatches(g,c,build,terms)
    local classText=(self:PremadeClassName(c.class).." "..tostring(c.class).." "..(c.class=="DEATHKNIGHT"and "DK"or "")):lower()
    local spec=c.specs[build]or "";local specText=(spec.." "..self:PremadeDisplaySpec(c.class,spec)):lower()
    local nameText=(g.mainName.." "..c.name):lower()
    for _,term in ipairs(terms)do local value=term.value;local yes
        if term.field=="class"then yes=classText:find(value,1,true)or compact(value)~=""and compact(classText):find(compact(value),1,true)
        elseif term.field=="spec"then yes=specText:find(value,1,true)or spec~=""and compact(value)~=""and self:PremadeSpecKey(c.class,spec):find(self:PremadeSpecKey(c.class,value),1,true)
        elseif term.field=="name"then yes=nameText:find(value,1,true)
        else yes=nameText:find(value,1,true)or classText:find(value,1,true)or specText:find(value,1,true)or c.class=="DEATHKNIGHT"and(value=="bdk"and self:PremadeSpecKey(c.class,spec)=="BLOOD"or value=="fdk"and self:PremadeSpecKey(c.class,spec)=="FROST"or value=="udk"and self:PremadeSpecKey(c.class,spec)=="UNHOLY")end
        if not yes then return false end
    end
    return true
end

-- Raid intent is stored locally, separately from the observed talent build and its scores.
local choices={}
for class,list in pairs(trees)do choices[class]={};for _,spec in ipairs(list)do
    if class~="DEATHKNIGHT"and not(class=="DRUID"and spec=="Feral Combat")then choices[class][#choices[class]+1]={id=compact(spec),text=spec,spec=spec}end
end end
choices.DEATHKNIGHT={}
for _,spec in ipairs(trees.DEATHKNIGHT)do for _,role in ipairs({"TANK","DPS"})do choices.DEATHKNIGHT[#choices.DEATHKNIGHT+1]={id=compact(spec).."_"..role,text=spec..(role=="TANK"and " Tank"or " DPS"),spec=spec,role=role}end end
choices.DRUID={{id="BALANCE",text="Balance",spec="Balance"},{id="CAT",text="Feral Cat",spec="Cat",role="DPS"},{id="BEAR",text="Feral Bear",spec="Bear",role="TANK"},{id="RESTORATION",text="Restoration",spec="Restoration"}}
function M:PremadeSpecChoices(class)return choices[class]or {}end
function M:PremadeSpecChoice(class,id)
    for _,v in ipairs(self:PremadeSpecChoices(class))do if v.id==id then return v,v.role or self:PremadeSpecRole(class,v.spec)end end
end
function M:PremadeDefaultSpec(c,build,role)
    if not c then return end
    local key=self:PremadeSpecKey(c.class,c.specs[build]);role=role or self:PremadeBuildRole(c,build)
    if c.class=="DEATHKNIGHT"then if role then local id=key.."_"..role;if self:PremadeSpecChoice(c.class,id)then return id end end
    elseif c.class=="DRUID"and key=="FERALCOMBAT"then if role=="TANK"then return "BEAR"end
    else for _,v in ipairs(self:PremadeSpecChoices(c.class))do if self:PremadeSpecKey(c.class,v.spec)==key then return v.id end end end
end
function M:PremadePlannedSpec(slot)
    local v=self:PremadeSpecChoice(slot.class,slot.plannedSpec);local c=self:PremadeCharacter(slot)
    return v and v.spec or c and c.specs[slot.build]
end
local shortSpecs={
    PRIEST={DISCIPLINE="Disc",HOLY="Holy",SHADOW="SH"},PALADIN={HOLY="Holy",PROTECTION="Prot",RETRIBUTION="Ret"},
    SHAMAN={ELEMENTAL="Elem",ENHANCEMENT="Enh",RESTORATION="Resto"},DRUID={BALANCE="Boom",CAT="Cat",BEAR="Bear",RESTORATION="Resto"},
    DEATHKNIGHT={BLOOD="BDK",FROST="FDK",UNHOLY="UDK"},WARRIOR={ARMS="Arms",FURY="Fury",PROTECTION="Prot"},
    MAGE={ARCANE="Arc",FIRE="Fire",FROST="Frost"},HUNTER={BEASTMASTERY="BM",MARKSMANSHIP="MM",SURVIVAL="SV"},
    ROGUE={ASSASSINATION="Assa",COMBAT="Combat",SUBTLETY="Sub"},WARLOCK={AFFLICTION="Affli",DEMONOLOGY="Demo",DESTRUCTION="Destro"}}
function M:PremadeShortSpec(slot)
    local spec=self:PremadePlannedSpec(slot);local key=self:PremadeSpecKey(slot.class,spec)
    return shortSpecs[slot.class]and shortSpecs[slot.class][key]or spec and spec~=""and spec or "?"
end
function M:SetPremadeSpec(id,spec)
    local s=self:PremadeSlot(id);local v,role
    if not s then return false end
    v,role=self:PremadeSpecChoice(s.class,spec);if not v or not role then return false end
    s.plannedSpec=spec;s.specManual=true;s.role=role;s.roleManual=true;s.roleUncertain=nil
    if role~="TANK"then s.mainTank=false end
    self:PremadeEdited();return true
end
