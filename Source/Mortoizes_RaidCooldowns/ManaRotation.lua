local M=MortoizesRaidCooldowns
-- Original 3.3.5a spell identities. Cast, recipient and observed mana gain are distinct.
M.manaEnergize={[29166]="INN",[39610]="MT",[34650]="SF",[54428]="PLEA",[28730]="TORRENT",[64904]="HOH",[48788]="LOH",[54986]="LOH"}
M.warningNames.HOH="Hymn of Hope (raid mana)"
M.warningNames.SF="Shadowfiend (attack an enemy)"
M.warningNames.PLEA="Divine Plea (-50% healing)"
M.warningNames.TORRENT="Arcane Torrent"
for _,f in ipairs({"HOH","SF","PLEA","TORRENT"})do M.abilityLabels[f]=M.warningNames[f] end

function M:InitManaRules()
    local rules=self.supportBoss.rules
    local entries={
        {"SF","Shadowfiend - own mana","Saját Priest mana; támadható ellenfél szükséges. Alap CD 5 perc, Veiled Shadows csökkentheti."},
        {"PLEA","Divine Plea - own mana","Saját healer Paladin mana. 25% / 15s; -50% healing. A kérés ajánlás: a healer dönti el, hogy fedezett-e a healing."},
        {"TORRENT","Arcane Torrent - own mana","Saját healer mana; kizárólag igazoltan ismert Blood Elf mana-variáns."},
        {"HOH","Hymn of Hope - raid mana","Priestenkénti sorrend; 8s channel (glyph: 10s), tickenként legfeljebb 3 smart célpont. Kifutás után, álló helyzetben; nincs garantált healer-címzett."},
        {"LOH","Lay on Hands - mana reserve (manual)","Kézi healer mana-tartalék; Glyph of Divinity számít. A tankmentéssel közös CD és foglalás; nem része a kötelező első körnek."},
    }
    for _,e in ipairs(entries)do local a=self.abilities[e[1]]
        rules[#rules+1]={id=tostring(#rules+1),label=e[2],families={e[1]},spells={a.cast},support="mana",manaExtra=true,
            manaSelf=e[1]~="HOH" and e[1]~="LOH",manaSmart=e[1]=="HOH",manaReserve=e[1]=="LOH",
            target=e[1]=="LOH" and "healer" or "self",threshold=30,window=4,manual=e[1]=="LOH",note=e[3]}
    end
end

function M:ManaPhase()
    if not self.active or not self.autoState or self.active.boss~="LichKing"then return "normal" end
    local state=self.autoState.manaRound
    if not state or state.started~=self.active.started then
        state={started=self.active.started,requested={},used={}};self.autoState.manaRound=state
    end
    local stage=self.active.stage
    local seen=self.observedEncounter
    if seen and seen.boss==self.active.boss and seen.stage then stage=seen.stage end
    if not stage and DBM and DBM.GetStage then stage=DBM:GetStage("LichKing") end
    stage=tonumber(stage)
    if state.closed or stage and stage>=2 then state.closed=true;return "normal",state end
    if stage==1.5 then state.opened=true;return "opening",state end
    return "wait",state
end

function M:IsManaTask(t)
    return t and (t.manaRequest or type(t.id)=="string" and t.id:match("^m%d+$") and
        (self.abilities[t.family].mana or t.family=="LOH")) or false
end

function M:ManaPercent(guid)
    local r=self.roster[guid]
    if not r or not r.online or r.dead or not r.unit or UnitIsVisible and not UnitIsVisible(r.unit) or
        not self:IsSupportHealer(r) or not UnitPowerType or UnitPowerType(r.unit)~=0 or not UnitPower or not UnitPowerMax then return end
    local value,maximum=UnitPower(r.unit,0),UnitPowerMax(r.unit,0)
    if not self:Finite(value) or not self:Finite(maximum) or maximum<=0 then return end
    return value/maximum*100
end

function M:ManaEnemyUnit(caster)
    local r=self.roster[caster];local units={r and r.unit and r.unit.."target" or "target","target","focus","boss1"}
    for _,unit in ipairs(units)do
        if UnitGUID(unit) and UnitCanAttack and UnitCanAttack("player",unit) and not UnitIsDeadOrGhost(unit) and
            (not UnitIsVisible or UnitIsVisible(unit))then return unit end
    end
end

function M:ManaCasterReady(c,family,now)
    local r=self.roster[c];local a=self.abilities[family]
    if not r or not self:AbilityClassAllowed(a,r.class) or not self:Available(c,family,now,now) then return false end
    local cap=self.caps[c] and self.caps[c][family]
    -- Racial learning is never inferred from class, spec or race alone.
    if a.confirmedOnly and (not cap or cap.source=="estimated" or cap.source=="catalog")then return false end
    if a.manaEnemy and not self:ManaEnemyUnit(c)then return false end
    if a.manaChannel then
        if not r.unit or not GetUnitSpeed or GetUnitSpeed(r.unit)~=0 then return false end
        if now<(self.autoState.manaChannelUntil or 0)then return false end
    end
    if r.unit and UnitChannelInfo and UnitChannelInfo(r.unit)then return false end
    for _,t in ipairs(self.tasks)do if t.state~="FINAL" and self:IsManaTask(t)then
        if t.primary==c and not t.cast then return false end
        if family=="HOH" and t.family=="HOH" and not t.cast then return false end
    end end
    return true
end

function M:CreateManaRequest(rule,c,target,now,opening)
    if #self.tasks>=32 then for i,t in ipairs(self.tasks)do if t.state=="FINAL"then table.remove(self.tasks,i);break end end end
    if #self.tasks>=32 then return end
    local family=c.family;local a=self.abilities[family];local r=self.roster[c.guid]
    self.autoState.serial=self.autoState.serial+1
    local t={id="m"..self.autoState.serial,ruleId=rule.id,supportRuleId=rule.id,manaRequest=true,manaOpening=opening or nil,
        family=family,primary=c.guid,pin=r.name,target=self.roster[target].name,autoEligible={[c.guid]=family},autoRank={[c.guid]=1},
        trigger="timer",key=a.cast,occurrence=1,offset=0,window=4,lead=0,due=now,state="PLANNED",result="UNKNOWN",resultRevision=1,evidence={},coverage={}}
    self.tasks[#self.tasks+1]=t;self:Allocate(self.tasks,now)
    if not t.primary then table.remove(self.tasks,#self.tasks);return end
    self.autoState.manaRequests=self.autoState.manaRequests or {}
    self.autoState.manaRequests[c.guid..":"..family]=now
    if opening then self.autoState.manaRound.requested[c.guid..":"..family]=t.id end
    self:PlanChanged();self:SendAutoCall(t,now)
    return t
end

function M:RequestManaReserve(caster,target,now)
    if not self.active or not self.autoState or not self:IsCoordinator() or self.raidSetup or
        not self:AbilityClassAllowed(self.abilities.LOH,self.roster[caster] and self.roster[caster].class) or not self:Available(caster,"LOH",now,now) or not self:ManaPercent(target) then return false end
    for _,t in ipairs(self.tasks)do if t.state~="FINAL" and t.primary==caster and
        (t.family=="LOH" or t.family=="SELF_SELFLOH")then return false end end
    for _,rule in ipairs(self.supportBoss.rules)do if rule.manaReserve and self:RuleEnabled(rule,self.active.mode)then
        return self:CreateManaRequest(rule,{guid=caster,family="LOH"},target,now,false)~=nil
    end end
    return false
end

function M:UpdateManaRotation(now)
    local phase,round=self:ManaPhase()
    for _,t in ipairs(self.tasks)do if self:IsManaTask(t) and t.state~="FINAL" and not t.cast and t.manaOpening and phase~="opening"then
        self:FinishTask(t,"CANCELLED","MANA_TRANSITION_ENDED",now);self:PlanChanged()
    end end
    if phase=="wait"then return end
    local threshold=self:EncounterManaThreshold(self.active.boss,self.active.mode)
    local healers={}
    for guid in pairs(self.roster)do local p=self:ManaPercent(guid)
        if p and (phase=="opening" or p<=threshold)then healers[#healers+1]={guid=guid,value=p} end
    end
    table.sort(healers,function(a,b)if a.value~=b.value then return a.value<b.value end;return a.guid<b.guid end)
    if #healers==0 then return end
    local healerNeed={};for _,h in ipairs(healers)do healerNeed[h.guid]=true end
    for _,rule in ipairs(self.supportBoss.rules)do
        if rule.support=="mana" and not rule.manaReserve and (rule.manaExtra or phase=="opening") and self:RuleEnabled(rule,self.active.mode)then
            -- Do not sort the full provider list every second when nobody can act.
            local ready=false
            for guid,r in pairs(self.roster)do if not rule.manaSelf or healerNeed[guid]then
                for _,family in ipairs(rule.families)do
                    local key=guid..":"..family;local previous=self.autoState.manaRequests and self.autoState.manaRequests[key]
                    if self:AbilityClassAllowed(self.abilities[family],r.class) and
                        (phase~="opening" or not round.used[key] and not round.requested[key]) and
                        (not previous or now-previous>=20) and self:ManaCasterReady(guid,family,now)then ready=true;break end
                end
            end;if ready then break end end
            if ready then
            for _,c in ipairs(self:AssignmentCandidates("RaidSupport",rule,self.roster,self.caps,self.active.mode,{}))do
                local key=c.guid..":"..c.family;local previous=self.autoState.manaRequests and self.autoState.manaRequests[key]
                local opening=phase=="opening" and not round.used[key] and not round.requested[key]
                if (phase~="opening" or opening) and (not previous or now-previous>=20) and self:ManaCasterReady(c.guid,c.family,now)then
                    for _,h in ipairs(healers)do
                        local allowed=rule.manaSmart or rule.manaSelf and c.guid==h.guid or
                            not rule.manaExtra and self:SupportCasterAllowed(c,h.guid,nil,rule)
                        if allowed and c.family=="INN"then
                            local active=self:SupportBuff(self.roster[h.guid],"INN");if active~=nil then allowed=false end
                            for _,t in ipairs(self.tasks)do if t.state~="FINAL" and t.family=="INN" and t.target==self.roster[h.guid].name then allowed=false end end
                        end
                        if allowed then
                            local target=rule.manaExtra and c.guid or h.guid
                            if (not self.localGroupRules or self:GroupProvidersReady(rule,target,now)) and self:CreateManaRequest(rule,c,target,now,opening)then return true end
                        end
                    end
                end
            end
            end
        end
    end
end

function M:ObserveMana(e)
    if not self.active then return end
    if e.event=="SPELL_SUMMON" and e.spell==16190 and e.target then
        self.active.manaTotems=self.active.manaTotems or {};self.active.manaTotems[e.target]=e.source
    end
    if e.event=="SPELL_CAST_SUCCESS"then
        local _,round=self:ManaPhase()
        for _,family in ipairs(self.castFamilies[e.spell] or {})do if self.abilities[family].mana then
            if round and e.source then round.used[e.source..":"..family]=true end
            if family=="HOH" and self.autoState then self.autoState.manaChannelUntil=e.time+10 end
        end end
    end
    if e.event~="SPELL_ENERGIZE" and e.event~="SPELL_PERIODIC_ENERGIZE" or not e.amount or e.amount<=0 or e.power~=0 then return end
    local family=self.manaEnergize[e.spell];if not family then return end
    for _,t in ipairs(self.tasks)do if self:IsManaTask(t) and t.family==family and t.state~="FINAL" and t.cast and
        e.time>=t.cast and e.time<=t.cast+math.max(self.abilities[family].duration,15)+2 then
        local recipient=self:Resolve(t.target)
        -- Shadowfiend gain can originate from the pet. Owner destination is authoritative.
        local matching=family=="SF" and e.target==t.primary or family=="HOH" and e.source==t.primary or
            family~="SF" and family~="HOH" and e.target==recipient and (e.source==t.primary or
                family=="MT" and self.active.manaTotems and self.active.manaTotems[e.source]==t.primary)
        if matching then t.manaGain=(t.manaGain or 0)+e.amount;self:Evidence(t,e);self:FinishTask(t,"SUCCESS","OBSERVED_MANA_GAIN",e.time) end
    end end
end
