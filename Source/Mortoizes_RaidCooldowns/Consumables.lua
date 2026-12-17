local function __m(value)local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
-- Original 3.3.5 item/spell identities: Development/CONSUMABLE_REFERENCE.json.
M.consumableItems={
 [13511]={name="Flask of Distilled Wisdom",spell=17627},
 [40076]={name="Guru's Elixir",spell=53749},
 [40097]={name="Elixir of Protection",spell=53763},
 [43231]={name="Instant Poison IX",spell=57968},
 [43233]={name="Deadly Poison IX",spell=57973},
 [33447]={name="Runic Healing Potion",spell=43185},
 [33448]={name="Runic Mana Potion",spell=43186},
 [34767]={name="Firecracker Salmon",spell=57341},
 [39666]={name="Elixir of Mighty Agility",spell=28497},
 [40070]={name="Spellpower Elixir",spell=33721},
 [40073]={name="Elixir of Mighty Strength",spell=53748},
 [40078]={name="Elixir of Mighty Fortitude",spell=53751},
 [40093]={name="Indestructible Potion",spell=53762},
 [40211]={name="Potion of Speed",spell=53908},
 [40212]={name="Potion of Wild Magic",spell=53909},
 [42999]={name="Blackened Dragonfin",spell=57366},
 [43000]={name="Dragonfin Filet",spell=57370},
 [43015]={name="Fish Feast",spell=57426},
 [44332]={name="Elixir of Mighty Thoughts",spell=60347},
 [46376]={name="Flask of the Frost Wyrm",spell=53755},
 [46377]={name="Flask of Endless Rage",spell=53760},
 [46378]={name="Flask of Pure Mojo",spell=54212},
 [46379]={name="Flask of Stoneblood",spell=53758},
}
function M:ConsumableDefaults(me)
    me=me or {};local spec=self:UtilitySpec(me)
    spec=({PROTECTION="PROT",RESTORATION="RESTO",ENHANCEMENT="ENH",DISCIPLINE="DISC",RETRIBUTION="RET"})[spec] or spec
    local role=me.role;local override=self.db and self:BuffSettings().consumableRole
    if not self.raidSetup and override and override~="auto" then role=override end
    local tank=role=="TANK" or role=="MAINTANK" or (not override or override=="auto") and (me.mainTank or spec=="PROT" or me.class=="DEATHKNIGHT" and spec=="BLOOD" and (not role or role=="NONE"))
    local heal=not tank and (role=="HEAL" or role=="HEALER" or (not role or role=="NONE") and (self:IsSupportHealer(me) or spec=="RESTO" or (me.class=="PALADIN" or me.class=="PRIEST") and (spec=="HOLY" or spec=="DISC")))
    local holy=heal and me.class=="PALADIN"
    local agility=me.class=="ROGUE" or me.class=="HUNTER" or me.class=="DRUID" and spec=="FERAL" or me.class=="SHAMAN" and spec=="ENH"
    local strength=me.class=="WARRIOR" or me.class=="DEATHKNIGHT" or me.class=="PALADIN" and not heal
    return {role=tank and "TANK" or heal and "HEAL" or "DPS",spec=spec,
        poisonMainItem=43231,poisonOffItem=43233,foodItem=(tank or agility) and 42999 or strength and 43000 or 34767,
        flaskItem=tank and 46379 or holy and 13511 or (agility or strength) and 46377 or 46376,
        battleItem=tank and (me.class=="DRUID" and 40076 or 39666) or agility and 39666 or strength and 40073 or 40070,
        guardianItem=tank and 40097 or (agility or strength) and 40078 or 44332,
        prepotItem=tank and 40093 or me.class=="PRIEST" and spec=="SHADOW" and 40212 or 40211,
        potionItem=tank and 40093 or heal and 33448 or 40211}

end
function M:LevelingConsumableDefault(key)
    local value=self:BuffSettings()[key]
    local level=not self.raidSetup and UnitLevel and UnitLevel("player")
    return level and level>0 and level<80 and (value==nil or value==-1)
end
function M:ConsumableItem(key,me)
    if self:LevelingConsumableDefault(key) then return nil end
    local value=self:BuffSettings()[key]
    if value==nil or value==-1 then return self:ConsumableDefaults(me)[key] end
    return value>0 and value or nil
end
function M:ConsumableName(id)
    return id and ((self.WrathItemName and self:WrathItemName(id)or not self.WrathItemName and GetItemInfo and GetItemInfo(id)) or self.consumableItems[id] and self.consumableItems[id].name or ("Item "..id)) or self:Text("Reminder only","Csak emlékeztető")
end
function M:BuffConsumableEntries(entries,me,food,flasks,battle,guardian)
    local d=self:BuffSettings()
    local function add(key,setting,label,auras)
        if self:LevelingConsumableDefault(setting) then return end
        local item=self:ConsumableItem(setting,me);local info=item and self.consumableItems[item]
        local entry={key=key,name=label,item=item,unit="player",targets={me},auras=key~="food" and info and {info.spell} or auras,consumable=true}
        if key=="flask" then
            local battleItem=self:ConsumableItem("battleItem",me);local guardianItem=self:ConsumableItem("guardianItem",me)
            entry.battleAuras=self.consumableItems[battleItem] and {self.consumableItems[battleItem].spell} or {}
            entry.guardianAuras=self.consumableItems[guardianItem] and {self.consumableItems[guardianItem].spell} or {}
        end
        entries[#entries+1]=entry
    end
    if not d.hidden.food then add("food","foodItem",__m("Well Fed"),food) end
    if not d.hidden.flask then
        if d.elixirMode=="pair" then
            local function accepted(ids) local a={};for _,id in ipairs(ids) do a[#a+1]=id end;for _,id in ipairs(flasks) do a[#a+1]=id end;return a end
            add("battle","battleItem",__m("Battle elixir"),accepted(battle));add("guardian","guardianItem",__m("Guardian elixir"),accepted(guardian))
        else add("flask","flaskItem",__m("Flask / elixirs"),flasks) end
    end
    if not d.hidden.potion then
        local combat,prepot=self:ConsumableItem("potionItem",me),self:ConsumableItem("prepotItem",me)
        local function potion(key,id,phase)
            if not id then return end
            local info=self.consumableItems[id];local spell=info and info.spell
            if not spell and GetItemSpell then local _,sid=GetItemSpell(id);spell=sid end
            entries[#entries+1]={key=key,name=info and info.name or "Potion",item=id,unit="player",targets={me},auras=spell and {spell} or {},potion=true,potionPhase=phase,consumable=true}
        end
        potion("potion",combat,combat==prepot and "both" or "combat")
        if prepot~=combat then potion("prepot",prepot,"prepot") end
    end
end
function M:PotionCoverage(entry,cache)
    local copy={key=entry.key,targets=entry.targets,auras=entry.auras}
    local status=self:BuffCoverage(copy,cache);local now=GetTime()
    if self.raidSetup then status.missing=0;status.left=math.huge;status.ready=true;status.count=1;status.preview=true;return status end
    status.effectLeft=(status.missing or 0)==0 and status.left or 0
    local count=GetItemCount and GetItemCount(entry.item);status.count=count or 0
    local start,duration,enabled
    if GetItemCooldown then start,duration,enabled=GetItemCooldown(entry.item) end
    if start==nil or duration==nil or enabled==nil or count==nil then status.unknown=true end
    status.cdStart=start or 0;status.cdDuration=duration or 0
    status.cdLeft=math.max(0,(start or 0)+(duration or 0)-now,(self.potionCooldownUntil or 0)-now)
    status.combatLocked=self.potionUsedInCombat or enabled==0
    local usable=not IsUsableItem or IsUsableItem(entry.item)
    status.ready=not status.unknown and count and count>0 and not status.combatLocked and status.cdLeft==0 and usable and status.effectLeft==0 and not UnitIsDeadOrGhost("player") or false
    return status
end
function M:ObserveConsumable(event,source,spell,now)
    if event~="SPELL_CAST_SUCCESS" or source~=UnitGUID("player") then return end
    if spell==57426 then self.feastPlaced=now;return end
    local potion=({[43185]=true,[43186]=true,[53762]=true,[53908]=true,[53909]=true})[spell]
    if not potion then for _,entry in ipairs(self.buffEntries or {}) do if entry.potion then for _,id in ipairs(entry.auras) do if spell==id then potion=true end end end end end
    if not potion then return end
    self.potionCooldownUntil=now+60
    if InCombatLockdown() or UnitAffectingCombat and UnitAffectingCombat("player") then self.potionUsedInCombat=true
    else self.prepotUsedAt=now end
end
function M:RememberPrepot(id,duration,boss,now)
    if boss~="PullTimerCountdownDummy" or not self.db or not self.db.enabled or not self:Finite(duration) or duration<=0 or duration>120 then return end
    if self.prepotPull and self.prepotPull.id==id and math.abs(self.prepotPull.ends-now-duration)<0.1 then return end
    self:StopPrepot();self:StopBuffCountdowns();self.prepotPull={id=id,started=now,ends=now+duration}
end
function M:StopPrepot(id)
    if id and (not self.prepotPull or self.prepotPull.id~=id) then return end
    if self.prepotTimer and self.prepotTimerDue then self.prepotTimer:Stop() end
    self.prepotTimerDue=nil;self.prepotPull=nil
end
function M:PotionWanted(entry,status,now)
    if self.raidSetup then return true end
    if not status.ready then return false end
    local d=self:BuffSettings();local pull=self.prepotPull
    if not InCombatLockdown() and not self.active and not self.observedEncounter then
        return entry.potionPhase~="combat" and pull and now>=pull.ends-d.prepotLead and now<pull.ends and (not self.prepotUsedAt or self.prepotUsedAt<pull.started) or false
    end
    if entry.potionPhase=="prepot" then return false end
    if entry.item==33448 then
        local maximum=UnitPowerMax and UnitPowerMax("player",0)
        return maximum and maximum>0 and UnitPower("player",0)/maximum*100<=d.potionMana or false
    end
    return true
end
function M:UpdatePotionPrompts(now)
    if not self.db then return end
    local d=self:BuffSettings();local pull=self.prepotPull
    local prepotCfg=self:NotificationSettings({notificationKey="utility:prepot",predictive=true})
    if not self:ConsumableAlertsAllowed() or not d.enabled or not self.db.enabled or d.hidden.potion or self.raidSetup or not self:BuffScope() then self:StopPrepot();return end
    if pull and (now>=pull.ends or InCombatLockdown() or self.active or self.observedEncounter) then self:StopPrepot();pull=nil end
    if not d.alerts then
        if self.prepotTimer and self.prepotTimerDue then self.prepotTimer:Stop();self.prepotTimerDue=nil end
        return
    end
    if not pull and (self.potionUsedInCombat or not self.active and not self.observedEncounter and not InCombatLockdown()) then return end
    local cache={}
    for _,entry in ipairs(self.buffEntries or {}) do if entry.potion then
        local status=self:PotionCoverage(entry,cache)
        if pull and entry.potionPhase~="combat" then
            local due=pull.ends-d.prepotLead
            if prepotCfg.bar and status.ready and due>now and due-now<=10 and self:EnsureNativeDBM() and self.prepotTimerDue~=due and self:NativeBarAllowed("prepot") then
                if not self.prepotTimer then self.prepotTimer=self.nativeDBM.mod:NewTimer(5,"Pre-pot: %s",GetItemIcon and GetItemIcon(entry.item),true,"MRCPrepot",3,nil,false,1,3) end
                self.prepotTimer:Stop();self.nativeDBM.mod.Options[self.prepotTimer.option.."CVoice"]=0
                local result,why=self.prepotTimer:Start(due-now,entry.name)
                if result then self.prepotTimerDue=due else self:NotificationLog("utility:prepot",why or "dbm_timer_filtered") end
            elseif not status.ready and self.prepotTimerDue then self.prepotTimer:Stop();self.prepotTimerDue=nil end
            if self:PotionWanted(entry,status,now) and not pull.warned then pull.warned=self:ShowAlert(entry.name.." - pre-pot now!",true,{settings=prepotCfg}) end
        elseif d.combatPotion and self:PotionWanted(entry,status,now) and not self.potionCombatWarned then
            self.potionCombatWarned=self:ShowAlert(entry.name.." - use potion!",true,{settings=self:NotificationSettings({notificationKey="utility:potion",predictive=false})})
        end
    end end
end
function M:ConsumableOptions(args)
    local d=self:BuffSettings()
    local function actor() local roster=self:SetupData();return roster[self:BuffActorGUID()] or {} end
    local function set(k,v) if InCombatLockdown() then return end;d[k]=v;self.buffPlanDirty=true;self:UpdateBuffWatch() end
    local choices={foodItem={42999,43000,34767,43015},flaskItem={46376,46377,46378,46379,13511},battleItem={39666,40073,40070,40076},guardianItem={40078,44332,40097},potionItem={33448,33447,40093,40211,40212},prepotItem={40093,40211,40212},poisonMainItem={43231,43233},poisonOffItem={43231,43233}}
    local en={foodItem="Food button",flaskItem="Flask",battleItem="Battle elixir",guardianItem="Guardian elixir",potionItem="Combat potion",prepotItem="Pre-pot",poisonMainItem="Main-hand poison",poisonOffItem="Off-hand poison"}
    local hu={foodItem="Food gomb",flaskItem="Flask",battleItem="Battle elixír",guardianItem="Guardian elixír",potionItem="Harci potion",prepotItem="Prepot",poisonMainItem="Mainhand méreg",poisonOffItem="Offhand méreg"}
    for i,k in ipairs({"foodItem","flaskItem","battleItem","guardianItem","prepotItem","potionItem","poisonMainItem","poisonOffItem"}) do local key=k
        args[key]={type="select",order=15+i/10,name=self:Text(en[key],hu[key]),
            hidden=function() return (key=="poisonMainItem" or key=="poisonOffItem") and actor().class~="ROGUE" or (key=="battleItem" or key=="guardianItem") and d.elixirMode~="pair" or key=="flaskItem" and d.elixirMode=="pair" end,
            values=function()
                local out={[0]=self:Text("Reminder only / off","Csak emlékeztető / ki")}
                out[-1]=self:Text("Level 80 raid default: ","80-as raid alap: ")..self:ConsumableName(self:ConsumableDefaults(actor())[key])
                for _,id in ipairs(choices[key]) do out[id]=self:ConsumableName(id) end
                if GetContainerNumSlots and GetContainerItemLink then for bag=0,4 do for slot=1,(self.WrathContainerSlots and self:WrathContainerSlots(bag)or GetContainerNumSlots(bag))do local link;if self.WrathContainerLink then link=self:WrathContainerLink(bag,slot)else link=GetContainerItemLink(bag,slot)end;local id=link and tonumber(link:match("item:(%d+)"));if id then out[id]=self:ConsumableName(id) end end end end
                if d[key] and d[key]>0 then out[d[key]]=self:ConsumableName(d[key]) end
                return out
            end,get=function() return d[key] end,set=function(_,v) if type(v)=="number" and v>=-1 and v%1==0 then set(key,v) end end}
    end
    args.consumableRole={type="select",order=14.2,name=self:Text("Consumable role","Fogyóeszköz-szerep"),values={auto=self:Text("Automatic (role / spec)","Automatikus (szerep / spec)"),TANK="Tank",HEAL="Healer",DPS="DPS"},disabled=function() return self.raidSetup~=nil or InCombatLockdown() end,get=function() return d.consumableRole or "auto" end,set=function(_,v) if v=="auto" or v=="TANK" or v=="HEAL" or v=="DPS" then set("consumableRole",v) end end}
    args.consumableRoleInfo={type="description",order=14.3,name=function() local c=self:ConsumableDefaults(actor());return self:Text("Detected: ","Felismert: ")..c.role.." / "..(c.spec or "?").." — "..self:ConsumableName(c.flaskItem).."; "..self:ConsumableName(c.potionItem) end}
    args.elixirMode={type="select",order=14.5,name=self:Text("Flask or elixirs","Flask vagy elixírek"),values={flask="Flask",pair=self:Text("Battle + guardian elixir","Battle + guardian elixír")},get=function() return d.elixirMode end,set=function(_,v) if v=="flask" or v=="pair" then set("elixirMode",v) end end}
    args.combatPotion={type="toggle",order=16.1,name=self:Text("Combat potion reminder","Harci potion emlékeztető"),get=function() return d.combatPotion end,set=function(_,v) set("combatPotion",v) end}
    args.prepotLead={type="range",order=16.2,name=self:Text("Pre-pot seconds before DBM pull","Prepot DBM pull előtt (mp)"),min=1,max=5,step=1,get=function() return d.prepotLead end,set=function(_,v) set("prepotLead",v) end}
    args.potionMana={type="range",order=16.3,name=self:Text("Mana potion below (%)","Mana potion ez alatt (%)"),min=10,max=90,step=5,get=function() return d.potionMana end,set=function(_,v) set("potionMana",v) end}
    args.consumableReset={type="execute",order=16.4,name=self:Text("Role-based consumable defaults","Szerep szerinti fogyóeszköz-alapok"),func=function() if InCombatLockdown() then return end;for _,k in ipairs({"foodItem","flaskItem","battleItem","guardianItem","prepotItem","potionItem","poisonMainItem","poisonOffItem"}) do d[k]=-1 end;set("elixirMode","flask") end}
end
