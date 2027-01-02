local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
-- Buff coverage is local UNIT_AURA data. No inspect or addon-channel polling.
local food={57325,57327,57329,57332,57334,57356,57358,57360,57365,57367,57371,57399,59230}
local flasks={53755,53758,53760,54212,67016,67017,67018,17627}
local battleElixirs={33721,53746,28497,53748,60346,60344,60341,60345,60340,53749}
local guardianElixirs={60343,53751,53764,60347,53763,53747}
local catalog={
 {key="horn",class="DEATHKNIGHT",name="Horn of Winter",spells={57623,57330},auras={57623,57330,58646},group=true},
 {key="fort",class="PRIEST",name="Fortitude",spells={48162,48161},auras={48162,48161,72590},group=true},
 {key="spirit",class="PRIEST",name="Divine Spirit",spells={48074,48073},auras={48074,48073},group=true},
 {key="shadow",class="PRIEST",name="Shadow Protection",spells={48170,48169},auras={48170,48169},group=true},
 {key="inner",class="PRIEST",name="Inner Fire",spells={48168},auras={48168}},
 {key="int",class="MAGE",name="Intellect",spells={61316,43002,42995},auras={61316,43002,42995,57567},group=true},
 {key="magearmor",class="MAGE",name="Mage armor",spells={43046,43024,43008,168},auras={43046,43024,43008,168}},
 {key="mark",class="DRUID",name="Mark of the Wild",spells={48470,48469},auras={48470,48469,72588},group=true},
 {key="thorns",class="DRUID",name="Thorns",spells={53307},auras={53307},optional=true},
 {key="aspect",class="HUNTER",name="Aspect",spells={61847,27044,13165,13163},auras={61847,27044,34074,13165,13159,13161,5118,13163}},
 {key="trueshot",class="HUNTER",name="Trueshot Aura",spells={19506},auras={19506,53138,30809},group=true},
 {key="warlockarmor",class="WARLOCK",name="Warlock armor",spells={47893,47889,687},auras={47893,47889,687}},
 {key="shield",class="SHAMAN",name="Shaman shield",spells={57960,49281},auras={57960,49281}},
 {key="strength",class="SHAMAN",name="Strength of Earth Totem",spells={58643},auras={58646,57623,57330},group=true,optional=true},
 {key="manaspring",class="SHAMAN",name="Mana Spring Totem",spells={58774},auras={58777,48936,48938},group=true,optional=true},
 {key="windfury",class="SHAMAN",name="Windfury Totem",spells={8512},auras={8515,55610},group=true,optional=true},
 {key="wrathair",class="SHAMAN",name="Wrath of Air Totem",spells={3738},auras={2895},group=true,optional=true},
 {key="battle",class="WARRIOR",name="Battle Shout",spells={47436},auras={47436,48932,48934},group=true,family="BATTLESHOUT"},
 {key="command",class="WARRIOR",name="Commanding Shout",spells={47440},auras={47440},group=true,family="COMMANDSHOUT"},
}
function M:BuffSettings()
    self.db.buffWatch=self.db.buffWatch or {}
    local d=self.db.buffWatch
    for k,v in pairs({enabled=true,alerts=true,scope="always",showSolo=true,showParty=true,showRaid=true,locked=true,size=32,gap=4,columns=6,scale=1,x=0,y=-240,lead=60,repeatSeconds=60,foodItem=-1,flaskItem=-1,poisonItem=0,potionItem=-1,prepotItem=-1,battleItem=-1,guardianItem=-1,elixirMode="flask",consumablePartyAlerts=false,combatPotion=true,prepotLead=2,potionMana=70}) do if d[k]==nil then d[k]=v end end
    -- Preserve a previously chosen common poison; the old zero placeholder now
    -- receives useful per-hand defaults. Explicit new zero remains reminder-only.
    if d.poisonMainItem==nil then d.poisonMainItem=d.poisonItem>0 and d.poisonItem or -1 end
    if d.poisonOffItem==nil then d.poisonOffItem=d.poisonItem>0 and d.poisonItem or -1 end
    d.hidden=d.hidden or {};d.seals=d.seals or {};return d
end
function M:BuffScope()
    local d=self:BuffSettings();if not self.db.enabled or not d.enabled and not (self.panelTest and self.raidSetup) then return false end
    if self.raidSetup or not d.locked then return true end
    if GetNumRaidMembers()>0 then return d.showRaid end
    if GetNumPartyMembers and GetNumPartyMembers()>0 then return d.showParty end
    return d.showSolo
end
function M:ConsumableAlertsAllowed()
    if self.raidSetup then return true end -- explicit isolated DBM test
    if GetNumRaidMembers()>0 then return true end
    return GetNumPartyMembers and GetNumPartyMembers()>0 and self:BuffSettings().consumablePartyAlerts or false
end
function M:BuffEntryAlertsAllowed(entry)
    return not entry.magicGUID and (not entry.consumable or self:ConsumableAlertsAllowed())
end
function M:BuffCanRefresh(entry)
    if self.raidSetup then return true end
    if entry.spell then
        local spell,_,_,_,_,power=GetSpellInfo(entry.spell)
        if not spell then return false,"Spell unavailable" end
        if IsUsableSpell then
            local usable,noPower=IsUsableSpell(spell)
            if not usable then
                if noPower then
                    if type(power)~="number" then power=UnitPowerType and UnitPowerType("player") end
                    local en=({[0]="Not enough mana",[1]="Not enough rage",[2]="Not enough focus",[3]="Not enough energy",[5]="Not enough runes",[6]="Not enough runic power"})[power]
                    local hu=({[0]="Nincs elég mana",[1]="Nincs elég rage",[2]="Nincs elég focus",[3]="Nincs elég energy",[5]="Nincs elég rúna",[6]="Nincs elég runic power"})[power]
                    return false,self:Text(en or "Not enough resources",hu or "Nincs elég erőforrás")
                end
                return false,self:Text("Spell not usable now","A spell most nem használható")
            end
        end
        if GetSpellCooldown then
            local start,duration,enabled=GetSpellCooldown(spell)
            if enabled==0 or start and duration and duration>1.6 and start+duration>GetTime() then return false,self:Text("Spell on cooldown","A spell CD-n van") end
        end
    end
    return true
end
function M:BuffLearned()
    local out={};local i=1
    while GetSpellName do local n=GetSpellName(i,BOOKTYPE_SPELL or "spell");if not n then break end;out[n]=true;i=i+1 end
    return out
end
function M:RecommendedSeal(me,known,sample)
    local boss=self:PersonalEncounter();local d=self:BuffSettings();local choice=d.seals[boss or "general"] or d.seals.general or "auto"
    local role=self:PaladinRole(me,self:PaladinSettings());local want
    if choice~="auto" then want=tonumber(choice)
    elseif role=="HEAL" then
        local light,wisdom=false,false
        if not sample and GetGlyphSocketInfo then for i=1,6 do local enabled,_,spell=GetGlyphSocketInfo(i);if enabled then light=light or spell==54943;wisdom=wisdom or spell==54940 end end end
        want=light and not wisdom and 20165 or 20166
    else
        local context=self.active or self.observedEncounter
        local phase=context and context.boss==boss and context.stage or 1
        local entry=self.catalogBosses[boss]
        local strategy=entry and entry.cleaveSeal
        local cleave=strategy==true or strategy==phase
        want=cleave and 20375 or 31801
    end
    local function learned(id) return sample or known[GetSpellInfo(id)] end
    if want==31801 and not learned(31801) and learned(53736) then want=53736 end
    if learned(want) then return want end
    for _,id in ipairs({31801,53736,20154,20166,20165}) do if learned(id) then return id end end
end
function M:BuffSealEntry(me,id)
    return {key="seal",name=({[31801]="Seal of Vengeance",[53736]="Seal of Corruption",[20375]="Seal of Command",[20154]="Seal of Righteousness",[20166]="Seal of Wisdom",[20165]="Seal of Light"})[id],spell=id,unit="player",targets={me},auras={id},seal=true,actor=me,sort=1}
end
function M:BuffPaladinEntries(entries,roster,guid,known,sample)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local me=roster[guid];if not me or me.class~="PALADIN" then return end
    local id=self:RecommendedSeal(me,known,sample)
    if id then entries[#entries+1]=self:BuffSealEntry(me,id) end
    if self:PaladinRole(me,self:PaladinSettings())=="PROT" and (sample or known[GetSpellInfo(25780)]) then
        entries[#entries+1]={key="pp:rf",name="Righteous Fury",spell=25780,unit="player",targets={me},auras={25780},sort=2}
    end
    if not self:PaladinSettings().enabled then return end
    -- Blessings/auras share the PallyPower editor's scope. Personal encounter
    -- selection may still choose a Seal, but must not replace this matrix.
    local scope=self:PaladinScope()
    local plan=self:BuildPaladinPlan(scope);local name=me.name
    local greater,normal,auras=plan.greater,plan.normal,plan.auras
    -- The displayed/manual matrix is the casting plan; recommendations are fallback.
    if sample then
        local matrix=self:PaladinMatrixData(plan);greater=matrix.greater;normal=matrix.normal;auras=matrix.auras
    elseif PallyPower_Assignments then
        greater=PallyPower_Assignments;normal=PallyPower_NormalAssignments or {};auras=PallyPower_AuraAssignments or {}
    end
    -- Group slots may be reassigned during combat while secure buttons are frozen.
    local function castUnit(member) return member.name==name and "player" or member.name end
    local function add(blessing,target,members,isGreater,key)
        local base=isGreater and self.ppGreaterSpells[blessing] or self.ppNormalSpells[blessing]
        if not base then return end
        local spell=GetSpellInfo(base);if not sample and not known[spell] then
            if isGreater then for _,r in ipairs(members) do add(blessing,castUnit(r),{r},false,key..":"..r.name) end end
            return
        end
        entries[#entries+1]={key=key,name=(isGreater and "Greater " or "")..self.ppBlessings[blessing],spell=base,unit=target,targets=members,auras={self.ppNormalSpells[blessing],self.ppGreaterSpells[blessing]},paladin=true,class=members[1] and members[1].class,greater=isGreater,sort=isGreater and 10 or 11}
    end
    for class,cid in pairs(self.ppClasses) do
        local members={};for _,r in pairs(roster) do if r.class==class and r.online then members[#members+1]=r end end
        table.sort(members,function(a,b) return a.name<b.name end)
        local b=greater[name] and greater[name][cid] or 0
        if b>0 and #members>0 then
            local expected={};for _,r in ipairs(members) do local ex=normal[name] and normal[name][cid] and normal[name][cid][r.name];if not ex or ex==0 or ex==b then expected[#expected+1]=r end end
            if #expected>0 then
                local target=expected[1]
                for _,r in ipairs(expected) do
                    if not r.dead and (target.dead or r.name==name) then target=r end
                end
                add(b,castUnit(target),expected,true,"pp:"..cid)
            end
        end
        for _,r in ipairs(members) do local n=normal[name] and normal[name][cid] and normal[name][cid][r.name]
            if n and n>0 and n~=b then add(n,castUnit(r),{r},false,"pp:"..cid..":"..r.name) end
        end
    end
    local aura=auras[name];local id=({465,7294,19746,19876,19888,19891,32223})[aura or 0]
    if id and (sample or known[GetSpellInfo(id)]) then entries[#entries+1]={key="pp:aura",name=self.ppAuras[aura],spell=id,unit="player",targets={me},auras={id},paladin=true,aura=true,sort=3} end
end
function M:BuffDefaultEnabled(spec,me)
    if spec.key=="windfury" then return self:UtilitySpec(me)=="ENH" end
    if spec.key=="wrathair" then return self:UtilitySpec(me)~="ENH" end
    if spec.key=="strength" or spec.key=="manaspring" then return true end
    return not spec.optional
end
-- Loading a raid roster is not consent to impersonate its first (paladin) tank.
-- Explicit test-player selection can preview any class; otherwise match the player.
function M:BuffActorGUID()
    local sample=self.raidSetup
    if not sample then return self.selfGUID end
    if not sample.roster then return nil end
    if sample.viewGUID and sample.roster[sample.viewGUID] then return sample.viewGUID end
    local _,class=UnitClass("player")
    local own=self.roster and self.roster[self.selfGUID]
    local best,bestScore
    for guid,r in pairs(sample.roster) do if r.class==class then
        local score=(own and r.role==own.role and 100 or 0)+(own and r.spec==own.spec and 200 or 0)
        if not best or score>bestScore or score==bestScore and guid<best then best,bestScore=guid,score end
    end end
    return best
end
function M:BuildBuffEntries()
    local d=self:BuffSettings();local roster=self:SetupData();local sample=self.raidSetup
    local guid=self:BuffActorGUID();local me=roster[guid]
    if not me then return {} end
    local known=self:BuffLearned();local entries={}
    for _,spec in ipairs(catalog) do if spec.class==me.class and (d.hidden[spec.key]==false or d.hidden[spec.key]==nil and self:BuffDefaultEnabled(spec,me)) then
        local id;for _,spell in ipairs(spec.spells) do if sample or known[GetSpellInfo(spell)] then id=spell;break end end
        if spec.key=="aspect" then id=self:BuildHunterAspectPlan(nil,roster).assigned[guid] end
        if spec.family then local assigned=self:ShoutAssignments();if assigned[guid]~=spec.family then id=nil end end
        if id then
            local targets={me}
            if spec.group then targets={};for _,r in pairs(roster) do if r.online and not r.dead then targets[#targets+1]=r end end end
            local single=({[48161]=true,[48073]=true,[48169]=true,[42995]=true,[48469]=true})[id]
            if spec.group and single then
                for _,r in ipairs(targets) do entries[#entries+1]={key=spec.key..":"..r.name,name=spec.name,spell=id,unit=r.name,targets={r},auras=spec.auras} end
            else
                local aspect=spec.key=="aspect";local canViper=aspect and (sample or known[GetSpellInfo(34074)])
                entries[#entries+1]={key=spec.key,name=aspect and GetSpellInfo(id) or spec.name,spell=id,unit="player",targets=targets,auras=aspect and {id} or spec.auras,group=spec.group,aspect=aspect,canViper=canViper}
                if canViper then
                    entries[#entries+1]={key="aspect:viper",name=GetSpellInfo(34074),spell=34074,unit="player",targets={me},auras={34074},aspect=true,canViper=true,viper=true}
                end
            end
        end
    end end
    self:BuffPaladinEntries(entries,roster,guid,known,sample)
    if me.class=="WARLOCK" and self.BuffSoulstoneEntry then self:BuffSoulstoneEntry(entries,roster,guid,sample) end
    self:BuffConsumableEntries(entries,me,food,flasks,battleElixirs,guardianElixirs)
    if me.class=="ROGUE" and not d.hidden.poison then
        for slot=16,17 do
            local id=self:ConsumableItem(slot==16 and "poisonMainItem" or "poisonOffItem",me)
            local definition=id and self.consumableItems[id]
            entries[#entries+1]={key="poison"..slot,name=(slot==16 and "Main hand: " or "Off hand: ")..(id and self:ConsumableName(id) or "poison"),item=id,iconSpell=definition and definition.spell,slot=slot,weapon=true,unit="player",targets={me}}
        end
    end
    if not self.raidSetup and self.db.enabled and me.class=="MAGE" then
        for _,job in ipairs(self.magicJobs or {}) do entries[#entries+1]=job end
    end
    for _,entry in ipairs(entries) do entry.ownerGUID=guid end
    table.sort(entries,function(a,b) if (a.sort or 20)~=(b.sort or 20) then return (a.sort or 20)<(b.sort or 20) end;return a.key<b.key end);return entries
end
-- The panel owns this scratch table for one synchronous update. No misses
-- or unit state persist, and direct coverage callers retain their own scope.
local function watchName(self,names,id)
    local n=names[id]
    if not n then
        if self.WrathSpellName then n=self:WrathSpellName(id) else n=GetSpellInfo(id) end
        if n and n~="" then names[id]=n end
    end
    return n
end
-- Private panel caches contain only expiry values. External callers and
-- HunterAspectCoverage may supply the original record tables instead.
local function watchLeft(buff)
    local expiry=type(buff)=="number" and buff or buff.expires
    return expiry==0 and math.huge or math.max(0,expiry-GetTime())
end
local function elixirLeft(self,names,auras,ids)
    local remaining
    for _,id in ipairs(ids) do
        local buff=auras[watchName(self,names,id)]
        if buff then remaining=math.max(remaining or 0,watchLeft(buff)) end
    end
    return remaining
end
function M:BuffCoverage(entry,cache,names)
    if entry.magicGUID then
        if InCombatLockdown() then return {inactive=true,total=1,missing=0,left=math.huge} end
        local state,aura=self:MagicStatus(entry.magicGUID,self.roster[entry.magicGUID],entry.magicKind,GetTime(),nil,nil,names)
        return {total=1,missing=state=="present" and 0 or 1,unknown=state=="unknown",left=aura and aura.expires and aura.expires-GetTime() or math.huge}
    end
    if entry.potion then return self:PotionCoverage(entry,cache) end
    if self.raidSetup then
        if self.buffExpiryTest and self.buffExpiryTest.key==entry.key then
            local left=math.max(0,self.buffExpiryTest.due-GetTime())
            return {missing=left>0 and 0 or 1,total=#entry.targets,left=left,preview=true}
        end
        return {missing=1,total=#entry.targets,left=0,preview=true}
    end
    if entry.weapon then
        if not GetWeaponEnchantInfo then return {unknown=true,total=1} end
        local mh,mt,_,oh,ot=GetWeaponEnchantInfo();local has=entry.slot==16 and mh or entry.slot==17 and oh
        local left=(entry.slot==16 and mt or ot) or 0;return {missing=has and 0 or 1,total=1,left=left/1000}
    end
    if entry.aspect and entry.canViper then return self:HunterAspectCoverage(entry,cache) end
    local result={missing=0,total=0,left=math.huge};local accepted={}
    names=names or {}
    for _,id in ipairs(entry.auras or {}) do
        local n=watchName(self,names,id)
        if n then accepted[n]=true end
    end
    if entry.aspect and UnitPower and UnitPowerMax then
        local max=UnitPowerMax("player",0) or 0
        if max>0 and (UnitPower("player",0) or 0)<max*.9 then local n=GetSpellInfo(34074);if n then accepted[n]=true end end
    end
    local playerName=names.player
    local meter=self.LabMeter and self.LabMeter()
    for _,r in ipairs(entry.targets) do if r.online and not r.dead then
        result.total=result.total+1
        if not playerName then playerName=UnitName("player");names.player=playerName end
        local unit=r.name==playerName and "player" or r.unit
        if not unit or not UnitBuff or UnitIsVisible and not UnitIsVisible(unit) then result.unknown=true
        else
            local a=cache[unit]
            if meter then
                self.LabCount(meter,"watchRequest")
                self.LabCount(meter,a and "watchHit" or "watchScan")
            end
            local invalid=false
            if not a then
                local scan
                if meter and rawget(meter,"watchPhases")==true then scan=self.LabStart(meter,"watch_scan") end
                a={};local snapshot,why;if self.WrathAuraSnapshot then snapshot,why=self:WrathAuraSnapshot(unit,"HELPFUL",40)end
                if why=="unit-changed"then result.unknown=true;invalid=true
                elseif snapshot then
                    if meter then self.LabCount(meter,"watchNative");self.LabCount(meter,"watchRows",#snapshot.records) end
                    for _,row in ipairs(snapshot.records) do
                        a[row.name]=cache.expiryOnly and (row.expirationTime or 0) or {duration=row.duration or 0,expires=row.expirationTime or 0}
                    end
                    cache[unit]=a
                else
                    local rows=0
                    for i=1,40 do
                        local n,_,_,_,_,duration,expires=UnitBuff(unit,i)
                        if not n then break end
                        a[n]=cache.expiryOnly and (expires or 0) or {duration=duration or 0,expires=expires or 0}
                        if meter then rows=i end
                    end
                    if meter then self.LabCount(meter,"watchRows",rows) end
                    cache[unit]=a
                end
                if scan~=nil then self.LabFinish(meter,"watch_scan",scan) end
            end
            if not invalid then
            local best
            for n in pairs(accepted) do local buff=a[n];if buff then local left=watchLeft(buff);if not best or left>best then best=left end end end
            if entry.key=="flask" and not best then
                local battle=elixirLeft(self,names,a,entry.battleAuras or battleElixirs)
                local guardian=elixirLeft(self,names,a,entry.guardianAuras or guardianElixirs)
                if battle and guardian then best=math.min(battle,guardian) end
            end
            if best then result.left=math.min(result.left,best) else result.missing=result.missing+1;result.left=0 end
            end
        end
    end end
    return result
end
function M:StopBuffDrag()
    local frame=self.buffFrame
    if not frame or not self.buffDragging or InCombatLockdown() then return end
    frame:StopMovingOrSizing();self.buffDragging=nil
    local p,_,rp,x,y=frame:GetPoint();local d=self:BuffSettings()
    if p then d.point=p;d.relativePoint=rp;d.x=x;d.y=y end
    frame.position=nil
end
-- Compare against the actual FontString, including after reuse or skin changes.
-- Do not retain frame state or suppress any timer, alert or secure operation.
local function watchLabel(region,text)
    if type(region.GetText)=="function" and region:GetText()==text then return end
    region:SetText(text)
end
-- IsShown reports local visibility even while the parent panel is hidden.
-- Read it live so reused regions and external changes cannot leave stale counts.
local function watchCountVisible(region,show)
    if type(region.IsShown)=="function" and (not not region:IsShown())==show then return end
    if show then region:Show() else region:Hide() end
end
function M:UpdateBuffWatch()
    if not self.db then return end
    local d=self:BuffSettings();local combat=InCombatLockdown();local frame=self.buffFrame
    if self.buffExpiryTest then
        if not self.raidSetup or GetTime()>self.buffExpiryTest.due+5 then self.buffExpiryTest=nil
        elseif GetTime()>=self.buffExpiryTest.due and not self.buffExpiryTest.warned then
            self.buffExpiryTest.warned=true;self:ShowAlert("TEST: "..self.buffExpiryTest.name.." - refresh buff!",true,{settings=self:NotificationSettings({notificationKey="buff:"..self.buffExpiryTest.key,predictive=true})})
        end
    end
    if frame and not combat and RegisterStateDriver then
        local visibility=((d.enabled or self.panelTest and self.raidSetup) and self.db.enabled) and ((not d.locked or self.raidSetup) and "show" or "[group:raid] "..(d.showRaid and "show" or "hide").."; [group:party] "..(d.showParty and "show" or "hide").."; "..(d.showSolo and "show" or "hide")) or "hide"
        if frame.visibility~=visibility then RegisterStateDriver(frame,"visibility",visibility);frame.visibility=visibility end
    end
    if self.buffDragging and not combat and (d.locked or not self:BuffScope()) then self:StopBuffDrag() end
    if not self:BuffScope() then if self.StopBuffCountdowns then self:StopBuffCountdowns() end;if frame and not combat then frame:Hide() end;return end
    if not frame then
        if combat then return end
        frame=CreateFrame("Frame","MRC_BuffPanel",UIParent);self.buffFrame=frame;frame.buttons={};frame:SetMovable(true);frame:SetClampedToScreen(true)
        frame.handle=CreateFrame("Button",nil,frame);frame.handle:SetNormalFontObject("GameFontNormalSmall");frame.handle:SetText(__m("Buffs - drag"));frame.handle:SetHeight(20);frame.handle:RegisterForDrag("LeftButton")
        frame.handle:SetScript("OnDragStart",function() if not InCombatLockdown() and not M:BuffSettings().locked then frame:StartMoving();M.buffDragging=true end end)
        frame.handle:SetScript("OnDragStop",function() M:StopBuffDrag() end)
    end
    if self.buffDragging then return end
    local layout=false
    if not combat then
        -- Rebuild only after plan/roster/settings changes, never from UNIT_AURA.
        local key=tostring(self.raidSetup)..":"..tostring((self:BuffActorGUID()))..":"..tostring(self:PersonalEncounter() or "")
        local roster=self:SetupData();local me=roster[self:BuffActorGUID()]
        key=key..":"..tostring(me and me.class)
        if me and me.class=="PALADIN" then key=key..":"..tostring((self:RecommendedSeal(me,self.buffKnown or self:BuffLearned(),self.raidSetup)))..":"..self:PaladinRole(me,self:PaladinSettings()) end
        if self.buffPlanDirty or not self.buffEntries or key~=self.buffPlanKey then self.buffEntries=self:BuildBuffEntries();self.buffKnown=self:BuffLearned();self.buffPlanDirty=nil;self.buffPlanKey=key;layout=true end
        local signature=table.concat({d.size,d.gap,d.columns,tostring(d.locked)},":")
        if frame.layout~=signature then layout=true;frame.layout=signature end
        local position=table.concat({d.point or "TOPLEFT",d.relativePoint or "CENTER",d.x,d.y,d.scale},":")
        if frame.position~=position then frame:SetScale(d.scale);frame:ClearAllPoints();frame:SetPoint(d.point or "TOPLEFT",UIParent,d.relativePoint or "CENTER",d.x,d.y);frame.position=position end
        frame:SetSize(math.max(1,math.min(d.columns,#self.buffEntries))*(d.size+d.gap),math.max(1,math.ceil(#self.buffEntries/d.columns))*(d.size+d.gap)+(d.locked and 0 or 20))
        frame.handle:ClearAllPoints();frame.handle:SetPoint("TOPLEFT",frame,"TOPLEFT",0,0);frame.handle:SetPoint("TOPRIGHT",frame,"TOPRIGHT",0,0)
        if d.locked then frame.handle:Hide() else frame.handle:Show() end
    end
    local meter=self.LabMeter and self.LabMeter();local started
    local detailed=meter and rawget(meter,"watchPhases")==true
    if meter then started=self.LabStart(meter,"watch");self.LabCount(meter,"watchPanel") end
    local countdownKeep={};local cache,names={expiryOnly=true},{};local now=GetTime();local known=self.buffKnown or {};local warned=false;self.buffWarnings=self.buffWarnings or {}
    for i,entry in ipairs(self.buffEntries or {}) do
        local b=frame.buttons[i]
        if not b and not combat then
            b=CreateFrame("Button",nil,frame,"SecureActionButtonTemplate");frame.buttons[i]=b;b:RegisterForClicks("AnyUp")
            b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetAllPoints();b.time=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");b.time:SetPoint("BOTTOM",b,"BOTTOM",0,0)
            b.count=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");b.count:SetPoint("TOPRIGHT",b,"TOPRIGHT",-1,-1);self:StyleFont(b.count)
            b.classIcon=b:CreateTexture(nil,"OVERLAY");b.classIcon:SetSize(14,14);b.classIcon:SetPoint("TOPLEFT",b,"TOPLEFT",0,0)
            -- These regions belong to the panel, not the secure button: combat Seal
            -- recommendations can change without changing a protected cast action.
            b.sealIcon=frame:CreateTexture(nil,"ARTWORK");b.sealIcon:SetAlpha(0)
            b.sealText=frame:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");b.sealText:SetAlpha(0)
            b.cooldown=CreateFrame("Cooldown",nil,b,"CooldownFrameTemplate");b.cooldown:SetAllPoints(b)
            b:SetScript("OnEnter",function(button) local e=button.entry;GameTooltip:SetOwner(button,"ANCHOR_RIGHT");GameTooltip:SetText(e.name);if e.class then GameTooltip:AddLine((M.DocumentationLocale and M.DocumentationLocale:ClassName(e.class)or LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[e.class]or e.class)..(e.greater and __m(" - class blessing") or __m(" - player exception")),1,.82,0);for _,r in ipairs(e.targets) do GameTooltip:AddLine(r.name,1,1,1) end end;if e.item then GameTooltip:AddLine(M:ConsumableName(e.item),1,1,1) end;GameTooltip:AddLine((e.preview and __m("TEST - no cast") or __m("Click: "))..(e.unit or __m("player")),1,1,1);if e.slot then GameTooltip:AddLine(__m("Weapon enchant: ")..e.slot,1,1,1) end;GameTooltip:AddLine(button.stateText or "",1,1,1);if e.consumable and not e.item then GameTooltip:AddLine(__m("Choose a bag item in EC > Buff watch"),1,.8,0) end;if InCombatLockdown() then GameTooltip:AddLine(__m("Prepared spell/target is fixed until combat ends"),1,.8,0) end;GameTooltip:Show() end)
            b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        end
        if b then
            if not combat then b.sealIcon:SetAlpha(0);b.sealText:SetAlpha(0) end
            if not combat and layout then
                entry.preview=self.raidSetup~=nil;b.entry=entry;b:ClearAllPoints();b:SetPoint("TOPLEFT",frame,"TOPLEFT",((i-1)%d.columns)*(d.size+d.gap),-(math.floor((i-1)/d.columns)*(d.size+d.gap)+(d.locked and 0 or 20)));b:SetSize(d.size,d.size)
                if b.sealDriver and UnregisterStateDriver then UnregisterStateDriver(b,"visibility");b.sealDriver=nil end
                if (entry.seal or entry.magicGUID) and RegisterStateDriver then RegisterStateDriver(b,"visibility","[combat] hide; show");b.sealDriver=true end
                b.sealIcon:ClearAllPoints();b.sealIcon:SetAllPoints(b);b.sealIcon:SetAlpha(0)
                b.sealText:ClearAllPoints();b.sealText:SetPoint("BOTTOM",b,"BOTTOM",0,0);b.sealText:SetAlpha(0)
                local coords=entry.class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[entry.class]
                b.classIcon:SetTexture(coords and "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes" or nil)
                if coords then b.classIcon:SetTexCoord(unpack(coords)) end
                b:SetAttribute("type",nil);b:SetAttribute("spell",nil);b:SetAttribute("item",nil);b:SetAttribute("macrotext",nil);b:SetAttribute("unit",entry.unit)
                if not entry.preview then
                    if entry.preparation then
                        b:SetAttribute("type","macro")
                        b:SetAttribute("macrotext","/stopmacro [combat]\n"..(entry.spell and "/cast "..GetSpellInfo(entry.spell) or "/use [target="..entry.unit.."] item:"..entry.item))
                    elseif entry.spell then b:SetAttribute("type","spell");b:SetAttribute("spell",GetSpellInfo(entry.spell))
                    elseif entry.item and entry.slot then b:SetAttribute("type","macro");b:SetAttribute("macrotext","/use item:"..entry.item.."\n/use "..entry.slot)
                    elseif entry.item then b:SetAttribute("type","item");b:SetAttribute("item","item:"..entry.item) end
                end
                local icon=entry.spell and select(3,GetSpellInfo(entry.spell)) or entry.item and GetItemIcon and GetItemIcon(entry.item) or entry.iconSpell and select(3,GetSpellInfo(entry.iconSpell))
                b.icon:SetTexture(icon or (entry.weapon and "Interface\\Icons\\Ability_Poisons" or "Interface\\Icons\\INV_Misc_QuestionMark"));b.loadedIcon=icon;b:Show()
            end
            if not b.loadedIcon and entry.item and GetItemIcon then local icon=GetItemIcon(entry.item);if icon then b.icon:SetTexture(icon);b.loadedIcon=icon end end
            local seal
            if combat and entry.seal then
                seal=self:RecommendedSeal(entry.actor,known,self.raidSetup)
                if seal then entry=self:BuffSealEntry(entry.actor,seal) end
            end
            b.displayEntry=entry
            local phase
            if detailed then phase=self.LabStart(meter,"watch_coverage") end
            local status=self:BuffCoverage(entry,cache,names)
            if detailed then
                self.LabFinish(meter,"watch_coverage",phase)
                phase=self.LabStart(meter,"watch_decide")
            end
            local owner=entry.ownerGUID or self:BuffActorGUID()
            if not self.raidSetup and not status.preview then
                local previous=self.buffWarnings[entry.key]
                local changed=previous and (type(previous)~="table" or previous.owner~=owner or previous.spell~=entry.spell or previous.item~=entry.item or previous.unit~=entry.unit or previous.slot~=entry.slot)
                local restored=not status.unknown and (status.total or 0)>0 and status.missing==0 and status.left and status.left>0
                -- One alert per continuously missing/expired buff. Unknown data,
                -- no power, hidden panels and widget reuse do not restore a buff.
                if changed or restored then self.buffWarnings[entry.key]=nil end
            end
            b.status=status
            local need=status.missing and status.missing>0 or status.left and status.left<=d.lead
            -- The lead window starts the visual bar; it is not a use-now call.
            -- Countdown may speak near expiry, final warning/audio only when missing.
            local dueNow=(status.missing or 0)>0 or status.left and status.left<=0
            if entry.potion then need=self:PotionWanted(entry,status,now) end
            if not combat and entry.seal and not status.inactive then seal=self:RecommendedSeal(entry.actor,known,self.raidSetup) end
            local recommended=not status.inactive and (not entry.seal or seal==entry.spell)
            if entry.preparation then recommended=not combat and not self.active and not self.observedEncounter and (self.raidSetup or self.soulstonePreparation) and true or false end
            local awaitingFeast=entry.key=="food" and entry.item==43015 and (status.missing or 0)>0 and self.feastPlaced and now-self.feastPlaced<60
            if entry.key=="food" and (status.missing or 0)==0 then self.feastPlaced=nil end
            local usable,unusableReason=self:BuffCanRefresh(entry)
            if not recommended or not usable then need=false end
            b.recommended=recommended;b.needsRefresh=need
            if self.RefreshBuffCountdown then self:RefreshBuffCountdown(entry,status,recommended,now,countdownKeep,d,usable) end
            if detailed then
                self.LabFinish(meter,"watch_decide",phase)
                phase=self.LabStart(meter,"watch_draw")
            end
            b.icon:SetDesaturated(not need);b.icon:SetAlpha(need and 1 or .5)
            b.stateText=not recommended and "Alternative - not currently recommended" or status.unknown and "Coverage partly unknown" or (status.missing or 0).." / "..status.total.." missing"
            if not usable then b.stateText=unusableReason end
            if awaitingFeast then b.stateText="Fish Feast placed - eat to gain Well Fed" end
            local label
            -- Missing coverage counts players, never bag items. Keep inventory
            -- separate from the buff duration and do not fabricate sample stock.
            local itemCount=entry.consumable and not entry.potion and entry.item and not self.raidSetup
            if itemCount then
                local count=GetItemCount and GetItemCount(entry.item,false)
                watchLabel(b.count,count and tostring(count) or "?");watchCountVisible(b.count,true)
                if not status.unknown and (status.missing or 0)>0 then label="!" end
            else watchLabel(b.count,"");watchCountVisible(b.count,false) end
            if entry.potion then
                b.stateText=status.unknown and "Potion availability unknown" or status.effectLeft and status.effectLeft>0 and "Potion buff active" or status.combatLocked and "Potion already used in combat" or status.count==0 and "No potion in bags" or status.cdLeft and status.cdLeft>0 and "Potion cooldown" or "Potion ready"
                local left=status.effectLeft and status.effectLeft>0 and status.effectLeft or status.cdLeft or 0
                label=left>0 and math.ceil(left)..__m("s") or tostring(status.count or 0)
            end
            if not label then label=status.unknown and "?" or status.missing and status.missing>0 and tostring(status.missing) or status.left==math.huge and "" or (status.left or 0)<60 and tostring(math.ceil(status.left or 0)).."s" or string.format(__m("%dm"),math.ceil((status.left or 0)/60)) end
            watchLabel(b.time,label)
            if CooldownFrame_SetTimer then
                local left=status.left
                if entry.potion and (not status.effectLeft or status.effectLeft==0) then left=status.cdLeft or 0 end
                if left and left~=math.huge and left>0 then
                    local expiry=now+left
                    if not b.buffExpiry or math.abs(b.buffExpiry-expiry)>1 then b.buffExpiry=expiry;b.buffStart=now;b.buffDuration=left end
                    if entry.potion and (not status.effectLeft or status.effectLeft==0) and (status.cdDuration or 0)>0 then self:UpdateCooldownSweep(b.cooldown,status.cdStart,status.cdDuration,1) else self:UpdateCooldownSweep(b.cooldown,b.buffStart,b.buffDuration,1) end
                else b.buffExpiry=nil;self:UpdateCooldownSweep(b.cooldown,0,0,0) end
            end
            if combat and entry.seal and b.sealDriver then
                b.sealIcon:SetTexture(select(3,GetSpellInfo(entry.spell)));b.sealIcon:SetDesaturated(not need);b.sealIcon:SetAlpha(need and 1 or .5)
                b.sealText:SetText(need and "!" or "");b.sealText:SetAlpha(1)
            end
            if detailed then self.LabFinish(meter,"watch_draw",phase) end
            if d.alerts and need and dueNow and not entry.preparation and not entry.potion and not self.raidSetup and not warned and not self.buffWarnings[entry.key] and now>=(self.nextBuffWarning or 0) and self:BuffEntryAlertsAllowed(entry) and not UnitIsDeadOrGhost("player") then
                local clock=self.reminderCountdowns and self.reminderCountdowns[entry.key]
                if clock and clock.due>now then clock.due=now end -- Removed early: the real deadline is now.
                self.buffWarnings[entry.key]={owner=owner,spell=entry.spell,item=entry.item,unit=entry.unit,slot=entry.slot}
                self.nextBuffWarning=now+5;warned=true
                local message=awaitingFeast and "Eat from Fish Feast - gain Well Fed!" or entry.aspect and (entry.name..(entry.viper and " - restore mana!" or " - resume assigned aspect!")) or entry.name.." - refresh buff!"
                self:ShowAlert(message,true,{task=clock,settings=self:NotificationSettings({notificationKey="buff:"..entry.key,predictive=true})})
            end
        end
    end
    if self.StopBuffCountdowns then self:StopBuffCountdowns(countdownKeep) end
    if not combat then for i=#(self.buffEntries or {})+1,#frame.buttons do local b=frame.buttons[i];if b.sealDriver and UnregisterStateDriver then UnregisterStateDriver(b,"visibility");b.sealDriver=nil end;b.sealIcon:SetAlpha(0);b.sealText:SetAlpha(0);b:Hide() end;frame:Show() end
    if meter then self.LabFinish(meter,"watch",started) end
end
function M:BuffOptions()
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local d=self:BuffSettings();local args={}
    local function change(k,v) if InCombatLockdown() then return end;d[k]=v;self.buffPlanDirty=true;self:UpdateBuffWatch() end
    for i,k in ipairs({"enabled","alerts","locked"}) do local key=k;args[key]={type="toggle",name=self:Text(({enabled="Show buff panel",alerts="DBM reminders",locked="Lock position"})[key],({enabled="Buffpanel megjelenítése",alerts="DBM emlékeztetők",locked="Pozíció rögzítése"})[key]),order=i,get=function() return d[key] end,set=function(_,v) change(key,v) end} end
    for i,key in ipairs({"showSolo","showParty","showRaid"}) do local k=key;args[k]={type="toggle",order=3+i/10,name=self:Text(({showSolo="Show solo",showParty="Show in party",showRaid="Show in raid"})[k],({showSolo="Solo megjelenés",showParty="Party megjelenés",showRaid="Raid megjelenés"})[k]),get=function() return d[k] end,set=function(_,v) change(k,v) end} end
    for i,spec in ipairs({{"size",20,64,1},{"gap",0,30,1},{"columns",1,16,1},{"scale",.5,2,.05},{"lead",5,300,5},{"repeatSeconds",15,180,5}}) do local k=spec[1];args[k]={type="range",order=5+i,name=self:Text(({size="Icon size",gap="Spacing",columns="Columns",scale="Scale",lead="Refresh window before expiry (s)",repeatSeconds="Soulstone preparation reminder interval (s)"})[k],({size="Ikonméret",gap="Térköz",columns="Oszlopok",scale="Méretarány",lead="Frissítési ablak lejárat előtt (mp)",repeatSeconds="Soulstone-előkészítés ismétlése (mp)"})[k]),min=spec[2],max=spec[3],step=spec[4],get=function() return d[k] end,set=function(_,v) change(k,v) end} end
    args.repeatSeconds.hidden=function() local roster=self:SetupData();local me=roster[self:BuffActorGUID()];return not me or me.class~="WARLOCK" end
    args.repeatSeconds.desc=self:Text("Only pre-pull Soulstone preparation repeats. An expired or missing buff alerts once until observed restored.","Csak a pull előtti Soulstone-előkészítés ismétlődik. Lejárt vagy hiányzó buff egyszer jelez, amíg megfigyelten vissza nem kerül.")
    args.consumablePartyAlerts={type="toggle",order=4,name=self:Text("Consumable reminders in party","Fogyóeszköz-emlékeztetők partyban"),desc=self:Text("Solo: silent. Party: optional. Raid: normal reminders. Icons remain visible.","Solo: nincs jelzés. Party: választható. Raid: szokásos jelzések. Az ikonok megmaradnak."),get=function() return d.consumablePartyAlerts end,set=function(_,v) change("consumablePartyAlerts",v) end}
    self:ConsumableOptions(args)
    self:HunterAspectOptions(args)
    args.entries={type="group",inline=true,order=20,name=self:Text("Buff choices","Figyelt buffok"),args={}}
    for _,spec in ipairs(catalog) do local k=spec.key;local optional=spec.optional;args.entries.args[k]={type="toggle",name=spec.name,hidden=function() local roster=self:SetupData();local guid=self:BuffActorGUID();return not roster[guid] or roster[guid].class~=spec.class end,get=function() local roster=self:SetupData();local guid=self:BuffActorGUID();return d.hidden[k]==false or d.hidden[k]==nil and self:BuffDefaultEnabled(spec,roster[guid] or {}) end,set=function(_,v) if InCombatLockdown() then return end;d.hidden[k]=not v;self.buffPlanDirty=true;self:UpdateBuffWatch() end} end
    for _,entry in ipairs({{"food","Well Fed"},{"flask","Flask / elixirs"},{"poison","Weapon poisons"},{"potion","Potions"}}) do local key,label=entry[1],entry[2];args.entries.args[key]={type="toggle",name=label,get=function() return not d.hidden[key] end,set=function(_,v) if not InCombatLockdown() then d.hidden[key]=not v;self.buffPlanDirty=true;self:UpdateBuffWatch() end end} end
    local function currentClass()
        local roster=self:SetupData();local r=roster[self:BuffActorGUID()]
        return r and r.class
    end
    args.entries.args.poison.hidden=function() return currentClass()~="ROGUE" end
    if self.SoulstoneTargetOption then args.soulstone=self:SoulstoneTargetOption();args.soulstone.order=18.5 end
    args.sealEncounter={type="select",order=18,name=self:Text("Seal strategy encounter","Seal-stratégia encounter"),values=function() local v={general=self:Text("General","Általános")};for _,b in ipairs(self:ViewedRaid().bosses) do v[b.id]=b.name end;return v end,get=function() return self.buffSealScope or "general" end,set=function(_,v) self.buffSealScope=v end}
    args.sealChoice={type="select",order=19,name=self:Text("Seal strategy","Seal-stratégia"),values={["auto"]=self:Text("Automatic: role / boss / phase","Automatikus: szerep / boss / fázis"),["31801"]="Vengeance / Corruption",["20375"]="Command",["20154"]="Righteousness",["20166"]="Wisdom",["20165"]="Light"},get=function() return d.seals[self.buffSealScope or "general"] or "auto" end,set=function(_,v) d.seals[self.buffSealScope or "general"]=v;self.buffPlanDirty=true;self:UpdateBuffWatch() end}
    args.sealEncounter.hidden=function() return currentClass()~="PALADIN" end
    args.sealChoice.hidden=args.sealEncounter.hidden
    args.test={type="execute",dialogControl=self:NotificationTestControl(),order=21,name=self:Text("Test current sample / DBM","Aktuális minta / DBM teszt"),func=function() if not self.raidSetup then self:LoadRaidSetup(self:DefaultSampleSize()) end;self.buffPlanDirty=true;self:UpdateBuffWatch();local chosen
        for _,entry in ipairs(self.buffEntries or {}) do if not entry.seal and not entry.travel and not entry.preparation and not entry.potion then chosen=entry;break end end
        if chosen then self.buffExpiryTest={key=chosen.key,name=chosen.name,due=GetTime()+8};self:UpdateBuffWatch() end end}
    local personal=self:PersonalOptions().args
    args.player=personal.player
    args.player.get=function() return self:BuffActorGUID() end
    local selectPlayer=args.player.set
    args.player.set=function(...) selectPlayer(...);self.buffPlanDirty=true;self:UpdateBuffWatch() end
    args.stopTest=personal.stopTest
    local stopTest=args.stopTest.func
    args.stopTest.func=function(...) stopTest(...);self.buffPlanDirty=true;self:UpdateBuffWatch() end
    args.reset={type="execute",order=22,name=self:Text("Reset position","Pozíció visszaállítása"),func=function() d.point=nil;d.relativePoint=nil;d.x=0;change("y",-240) end}
    args.note={type="description",order=0,name=self:Text("Only buffs you provide are tracked, including assigned recipients. A raid sample defaults to your own class; another class is shown only after explicit test-player selection. Local buff coverage and DBM reminders. Paladin buttons follow your blessing/aura plan, including player exceptions; compatible PallyPower updates remain supported. One role/encounter Seal, assigned aura and tank-only Righteous Fury; class badges identify Greater Blessings. During combat the Seal slot is a read-only recommendation: use your action bar. Click other buttons to cast. Spells, targets and layout are prepared out of combat and fixed during combat. Sample buttons never cast. Choose consumables from your bags; items are never bought automatically.","Csak az általad kiosztandó buffokat figyeli, a rád osztott címzetteken is. A raidminta alapból saját classodat mutatja; más class csak a tesztjátékos kézi kiválasztásával látszik. Helyi bufffigyelés és DBM jelzés. Paladinnál a blessing/aura terv és játékoskivételek adják a gombokat; PallyPower-frissítések továbbra is támogatottak. Egy szerep/encounter Seal, kiosztott aura és csak tanknak Righteous Fury; a Greater Blessingek classjelölést kapnak. Harcban a Seal csak ajánlás: az action barról használd. A többi gomb kattintásra castol. Spell, cél és elrendezés harcon kívül készül, harcban rögzített. Mintában nincs cast. Fogyóeszköz a táskából választható; nincs automatikus vásárlás.")}
    self:PanelOptionSection(args,"visibilityHeader",10,"Visibility","Megjelenés",{"enabled","showSolo","showParty","showRaid"})
    self:PanelOptionSection(args,"layoutHeader",30,"Position and size","Pozíció és méret",{"locked","reset","size","gap","columns","scale"})
    self:PanelOptionSection(args,"reminderHeader",50,"Reminders","Emlékeztetők",{"alerts","lead","repeatSeconds","consumablePartyAlerts","combatPotion","prepotLead","potionMana"})
    self:PanelOptionSection(args,"consumableHeader",70,"Consumables","Fogyóeszközök",{"consumableRole","consumableRoleInfo","foodItem","elixirMode","flaskItem","battleItem","guardianItem","prepotItem","potionItem","poisonMainItem","poisonOffItem","consumableReset"})
    self:PanelOptionSection(args,"previewHeader",110,"Preview","Előnézet",{"test","player","stopTest"})
    args.sealEncounter.order=96;args.sealChoice.order=97
    if args.soulstone then args.soulstone.order=98 end
    args.entries.order=100
    return {type="group",name=self:Text("Buff watch / cast panel","Bufffigyelő / buffpanel"),order=4.5,disabled=InCombatLockdown,args=args}
end
