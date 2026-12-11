local M=MortoizesRaidCooldowns

-- Saved plans and old protocol revisions identify bosses by these stable IDs.
-- An entry can be recognized before its encounter addon is loaded.
function M:InitRaidModules()
    self.catalogRaids,self.catalogBosses={},{}
    self.catalogRaids.General={id="General",name=self:Text("General assignments","Általános kiosztások"),bosses={}}
    self.navigationRaids,self.navigationBosses={},{}
    self.raidModules=self.raidModules or {}
    self.raidModuleErrors={}
    local function indexZone(raid,navigationOnly)
        self.catalogRaids[raid.id],self.navigationRaids[raid.id]=raid,raid
        raid.navigationOnly=navigationOnly
        local function loadBoss(boss,field)
            self:LoadRaidModule(raid.id)
            local value=rawget(boss,field)
            if value~=nil then return value end
            if field=="rules" or field=="npcs" then return {} end
            if field=="name" then return boss.id end
        end
        local loaded=self.raidModules[raid.id]
        if loaded then self:InstallModuleProfile(raid) end
        for i,id in ipairs(raid.bossIDs) do
            local boss=loaded and loaded[i] or setmetatable({id=id,raid=raid.id,support=false,navigationOnly=navigationOnly},{__index=loadBoss})
            self.catalogBosses[id],self.navigationBosses[id]=boss,boss
        end
        setmetatable(raid,{__index=function(zone,field)
            if field=="bosses" then
                self:LoadRaidModule(zone.id)
                return rawget(zone,"bosses") or {}
            end
        end})
    end
    for _,raid in ipairs(self.raidCatalog) do indexZone(raid,false) end
    for _,raid in ipairs(self.extraNavigationRaids) do indexZone(raid,true) end
    for id,zone in pairs(self.loadedDungeonZones or {}) do
        self.catalogRaids[id],self.navigationRaids[id]=zone,zone
        for _,boss in ipairs(zone.bosses) do self.catalogBosses[boss.id],self.navigationBosses[boss.id]=boss,boss end
    end
end

function M:InstallModuleProfile(raid)
    local initial=rawget(raid,"initialProfile")
    if not initial or self.db.defaultsInstalled then return end
    if not next(self.db.profiles) then
        self.db.profiles[initial.name]=self:Copy(initial.plan)
        self.db.selected=initial.name
    end
    self.db.defaultsInstalled=true
end

function M:RegisterRaidModule(id,definitions,settings)
    local raid=self.catalogRaids and self.catalogRaids[id]
    if not raid or not raid.bossIDs or self.raidModules[id] or type(definitions)~="table" or #definitions~=#raid.bossIDs then return false end
    for i,definition in ipairs(definitions) do
        if type(definition)~="table" or definition.id~=raid.bossIDs[i] or type(definition.name)~="string" then return false end
        if definition.rules and type(definition.rules)~="table" then return false end
        for j,rule in ipairs(definition.rules or {}) do
            if type(rule)~="table" or rule.id~=tostring(j) or type(rule.families)~="table" or not rule.families[1] then return false end
        end
    end
    local bosses={}
    for i,definition in ipairs(definitions) do
        local boss=self.catalogBosses[definition.id]
        setmetatable(boss,nil)
        for field,value in pairs(definition) do boss[field]=value end
        boss.rules=boss.rules or {}
        for _,rule in ipairs(boss.rules) do rule.boss=boss.id end
        if not raid.navigationOnly then self:AddBossTransfers(boss) end
        bosses[i]=boss
    end
    self.raidModules[id],raid.bosses=bosses,bosses
    if settings then raid.location,raid.initialProfile=settings.location,settings.initialProfile end
    self:InstallModuleProfile(raid)
    self.raidModuleErrors[id]=nil
    self.planViewDirty,self.bossPanelSignature=true,nil
    self:InvalidatePolicyInput()
    return true
end

function M:LoadRaidModule(id,retry)
    local raid=self.catalogRaids and self.catalogRaids[id]
    if not raid or not raid.bossIDs then return false end
    if self.raidModules[id] then return true end
    if self.raidModuleErrors[id] and not retry then return false end
    self.raidModuleErrors[id]="loading"
    local ok,reason
    if LoadAddOn then ok,reason=LoadAddOn(raid.addon) end
    if ok and self.raidModules[id] then return true end
    self.raidModuleErrors[id]=reason or "missing encounter data"
    self:Print(raid.name.." ("..raid.addon.."): "..tostring(self.raidModuleErrors[id]))
    return false
end
