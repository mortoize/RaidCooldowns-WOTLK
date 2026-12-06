local M=MortoizesRaidCooldowns
-- Ready/active/unknown personal defenses never mean "exhausted".
M.personalDefenses={
 WARRIOR={{id="SW",spell=871,cd=300,duration=12},{id="LS",spell=12975,aura=12976,cd=180,duration=20},{id="SB",spell=2565,school="physical",blockable=true,cd=60,duration=10},{id="ER",spell=55694,heal=true,cd=180,duration=10}},
 PALADIN={{id="DP",spell=498,cd=180,duration=12,lockout=25771},{id="SELFLOH",spell=48788,heal=true,instant=true,cd=1200,duration=0,lockout=25771}},
 DRUID={{id="BARK",spell=22812,cd=60,duration=12},{id="SI",spell=61336,cd=180,duration=20},{id="FR",spell=22842,heal=true,cd=180,duration=10}},
 DEATHKNIGHT={{id="IBF",spell=48792,cd=120,duration=12},{id="AMS",spell=48707,school="magic",cd=45,duration=5},{id="VB",spell=55233,cd=60,duration=10},{id="BS",spell=49222,cd=60,duration=300},{id="UA",spell=51271,school="physical",cd=60,duration=20},{id="RT",spell=48982,heal=true,instant=true,cd=60,duration=0},{id="PACT",spell=48743,pet=true,heal=true,instant=true,cd=120,duration=0}},
}
-- Personal calls use the existing plan, sync, DBM and evidence paths.
for class,list in pairs(M.personalDefenses) do for _,d in ipairs(list) do
    d.family="SELF_"..d.id
    local casts=d.id=="SELFLOH" and {633,2800,10310,27154,48788} or {d.spell}
    local a={class=class,cast=d.spell,casts=casts,auras=d.instant and {} or {d.aura or d.spell},cd=d.cd,duration=d.duration,responseWindow=d.instant and 5 or nil,healOnly=d.instant,personal=true,lockout=d.lockout}
    M.abilities[d.family]=a
    for _,id in ipairs(a.casts) do M.castFamilies[id]=M.castFamilies[id] or {};table.insert(M.castFamilies[id],d.family) end
    for _,id in ipairs(a.auras) do M.auraFamilies[id]=M.auraFamilies[id] or {};table.insert(M.auraFamilies[id],d.family) end
end end
local function applicable(d,school,healing,blockable)
    return (not d.heal or healing) and (not d.school or d.school==school) and (not d.blockable or blockable)
end
function M:PersonalDefenseState(guid,at,now,school,healing,blockable)
    local r=guid and self.roster[guid];local list=r and self.personalDefenses[r.class]
    if not list then return nil,"TANK_CD_UNKNOWN" end
    local caps=self.tankDefenses and self.tankDefenses[guid];local unknown,learned,choice=false,false,nil
    for _,d in ipairs(list) do if applicable(d,school,healing,blockable) then
        local c=caps and caps[d.id]
        if not c or now-c.stamp>10 or c.uncertain then unknown=true
        else
            if c.active>now then return nil,"TANK_CD_ACTIVE" end
            if c.known then
                learned=true
                if c.ready<=at and not c.unusable and not choice then choice=d end
                if c.ready<=at and c.unusable then unknown=true end
            end
        end
    end end
    if choice then return choice,"TANK_CD_READY" end
    if unknown or not learned then return nil,"TANK_CD_UNKNOWN" end
    return nil,"TANK_CD_EXHAUSTED"
end
function M:StoreTankDefense(guid,d,c)
    if not guid then return false end
    self.tankDefenses=self.tankDefenses or {};self.tankDefenses[guid]=self.tankDefenses[guid] or {}
    self.tankDefenses[guid][d.id]=c
    local learned=c.learned
    if learned==nil then learned=c.known end
    local old=self.caps[guid] and self.caps[guid][d.family]
    if c.uncertain and old then learned=old.known end
    if self:SetCapability(guid,d.family,learned,c.ready,d.cd,c.stamp,"personal-report") then
        self.caps[guid][d.family].unusable=not c.known or c.uncertain or c.unusable or false
    end
end
function M:OwnTankDefenses(now)
    if self.LiveCooldownContext and not self:LiveCooldownContext() then return false end
    local _,class=UnitClass("player");local guid=UnitGUID("player")
    -- ADDON_LOADED may precede player identity on the original client.
    if not guid or not class then return false end
    self.tankDefenses=self.tankDefenses or {};self.tankDefenses[guid]=self.tankDefenses[guid] or {}
    local known=self.ownDefinitionClass==class and self.ownKnownSpells
    if not known then
        known={};local i=1
        while true do local name=GetSpellName(i,BOOKTYPE_SPELL or "spell");if not name then break end;known[name]=true;i=i+1 end
    end
    local activeAuras={}
    if UnitBuff then for j=1,40 do
        local buff,_,_,_,_,_,expires,_,_,_,spell=UnitBuff("player",j);if not buff then break end
        if spell then activeAuras[spell]=expires and expires>now and expires or now+30 end
    end end
    for _,d in ipairs(self.personalDefenses[class] or {}) do
        local name=GetSpellInfo(d.spell);local has=name and known[name] or false;local learned=has
        local start,duration,enabled=0,0,1;local active=activeAuras[d.aura or d.spell] or 0
        if has then start,duration,enabled=GetSpellCooldown(name) end
        -- Unusable pet-dependent heal is not a ready personal button.
        if d.pet and (not UnitExists or not UnitExists("pet") or UnitIsDeadOrGhost("pet")) then has=false end
        self:StoreTankDefense(guid,d,{learned=learned,known=has and true or false,unusable=has and IsUsableSpell and not IsUsableSpell(name) or false,ready=now+((start and duration and duration>1.6) and math.max(0,start+duration-now) or 0),active=active,stamp=now,uncertain=enabled==0})
    end
end
function M:SendTankDefenses(now)
    if self.LiveCooldownContext and not self:LiveCooldownContext() then return end
    local guid=self.selfGUID;if not guid then return end
    self.outbox=self.outbox or {}
    if not self.queuedDefenses or self.queuedDefenses.queue~=self.outbox then self.queuedDefenses={queue=self.outbox} end
    local pending=self.queuedDefenses
    pending[guid]=pending[guid] or {};pending=pending[guid]
    for id in pairs(self.tankDefenses and self.tankDefenses[guid] or {}) do local key=id
        if not pending[key] then
            pending[key]=true
            local ok=self:Queue(function(at)
                pending[key]=nil
                local c=self.tankDefenses and self.tankDefenses[guid] and self.tankDefenses[guid][key]
                if not c or at-c.stamp>10 or self.LiveCooldownContext and not self:LiveCooldownContext() then return end
                return table.concat({"D",key,(c.uncertain or c.unusable or c.learned and not c.known) and "?" or c.known and "1" or "0",math.max(0,c.ready-at),math.max(0,c.active-at)},"|")
            end)
            if not ok then pending[key]=nil end
        end
    end
end
function M:ReceiveTankDefense(a,guid,now)
    if #a~=5 then return false end
    local r=self.roster[guid];if not r then return false end;local valid
    for _,d in ipairs(self.personalDefenses[r.class] or {}) do if d.id==a[2] then valid=d end end
    local ready,active=tonumber(a[4]),tonumber(a[5])
    if not valid or not self:Finite(ready) or ready<0 or ready>7200 or not self:Finite(active) or active<0 or active>600 or not ({["1"]=true,["0"]=true,["?"]=true})[a[3]] then return false end
    self.tankDefenses=self.tankDefenses or {};self.tankDefenses[guid]=self.tankDefenses[guid] or {}
    self:StoreTankDefense(guid,valid,{known=a[3]=="1",uncertain=a[3]=="?",ready=now+ready,active=now+active,stamp=now})
    self:Dirty();return true
end
function M:TankExternalAllowed(guid,at,now,school,healing,blockable)
    local _,reason=self:PersonalDefenseState(guid,at,now,school,healing,blockable)
    return reason=="TANK_CD_EXHAUSTED",reason
end
function M:TankGateText(reason)
    local labels={TANK_CD_READY="Saját CD elérhető",TANK_CD_ACTIVE="Saját CD aktív",TANK_CD_UNKNOWN="Saját CD: nincs friss / használható adat",TANK_CD_EXHAUSTED="Saját CD-k elfogytak"}
    return labels[reason] or reason
end
local tankExternalFamilies={PS=true,GS=true,HOSAC=true,HOP=true,ES=true,LOH=true}
function M:TaskTankGate(t,now)
    local ability=self.abilities[t.family]
    if not (ability and ability.personal) and (t.target=="raid" or not tankExternalFamilies[t.family]) then return true end
    local guid=self:Resolve(t.target);local r=guid and self.roster[guid]
    local rule=t.autoRule
    if not rule and self.active then
        local boss=self.catalogBosses[self.active.boss]
        for _,q in ipairs(boss and boss.rules or {}) do
            if q.tankBurst and (q.timer==t.key) then rule=q;break end
            if q.tankBurst then for _,spell in ipairs(q.spells or {}) do if spell==t.key then rule=q;break end end end
        end
    end
    if self.abilities[t.family] and self.abilities[t.family].personal then
        if t.primary and t.primary~=guid then return false,"TANK_CD_UNKNOWN" end
        if t.cast then return true end
        local caps=self.tankDefenses and self.tankDefenses[guid]
        local c=caps and caps[t.family:sub(6)]
        return c and now-c.stamp<=10 and c.known and not c.uncertain and not c.unusable and c.ready<=math.max(now,t.due or now) and c.active<=now or false,"TANK_CD_UNKNOWN"
    end
    local tank=t.tankExternal or rule and rule.tankBurst or r and r.role=="TANK"
    if not tank or t.target=="raid" or not tankExternalFamilies[t.family] then return true end
    return self:TankExternalAllowed(guid,math.max(now,t.due or now),now,rule and rule.damageSchool,t.tankHealing or t.family=="LOH",rule and rule.blockable)
end
