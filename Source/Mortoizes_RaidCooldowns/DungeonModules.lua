local M = MortoizesRaidCooldowns

function M:RegisterDungeonModule(id, bosses)
    local meta = self.dungeonModules[id]
    if not meta or type(bosses) ~= "table" or #bosses == 0 then return false end
    if self.catalogRaids[id] then return false end
    local index = {}
    for _, boss in ipairs(bosses) do
        local key = boss.key or boss.dbmID
        if not key or not boss.name then return false end
        boss.id = id .. ":" .. key
        if index[boss.id] or self.catalogBosses[boss.id] then return false end
        boss.rules=boss.rules or {}
        for i,rule in ipairs(boss.rules) do
            if rule.id~=tostring(i) or type(rule.spells)~="table" or not rule.spells[1] or type(rule.families)~="table" or not rule.families[1] then return false end
            rule.boss=boss.id
        end
        boss.raid,boss.navigationOnly=id,#boss.rules==0
        index[boss.id] = boss
    end
    local zone = {id=id, name=meta.name, instance=meta.instance, kind="party", pack="DBM-Party-WotLK", bosses=bosses}
    self.loadedDungeonZones=self.loadedDungeonZones or {};self.loadedDungeonZones[id]=zone
    self.catalogRaids[id], self.navigationRaids[id] = zone, zone
    for key, boss in pairs(index) do
        self.catalogBosses[key], self.navigationBosses[key] = boss, boss
    end
    if self.dungeonModuleErrors then self.dungeonModuleErrors[id]=nil end
    self.planViewDirty, self.bossPanelSignature = true, nil
    self:InvalidatePolicyInput()
    return true
end

function M:LoadDungeonModule(id,retry)
    local meta = self.dungeonModules[id]
    if not meta then return false end
    if self.catalogRaids[id] then return true end
    if not LoadAddOn then return false end
    self.dungeonModuleErrors=self.dungeonModuleErrors or {}
    if self.dungeonModuleErrors[id] and not retry then return false end
    local ok, why = LoadAddOn(meta.addon)
    if ok and self.catalogRaids[id] then return true end
    self.dungeonModuleErrors[id]=why or "missing encounter data"
    self:Print(meta.name .. " (" .. meta.addon .. "): " .. tostring(self.dungeonModuleErrors[id]))
    return false
end

local function zoneNameMatches(candidate, name, realName)
    return candidate~=nil and (candidate==name or candidate==realName)
end

function M:CurrentDungeonID(name,kind,instance,realName)
    if not kind then
        local zone,instanceKind,_,_,_,_,_,map=GetInstanceInfo()
        name,kind,instance=zone,instanceKind,map
        realName=GetRealZoneText and GetRealZoneText()
    end
    if kind ~= "party" then return end
    for id, meta in pairs(self.dungeonModules) do
        if meta.instance == instance or zoneNameMatches(meta.name,name,realName) then return id end
        for _, alias in ipairs(meta.aliases) do
            if zoneNameMatches(alias,name,realName) then return id end
        end
    end
end

function M:UpdateDungeonZone(onlyChanged)
    local name,kind,mode,_,_,_,_,instance=GetInstanceInfo()
    local realName=GetRealZoneText and GetRealZoneText()
    if onlyChanged and self.zoneChecked and name==self.zoneName and kind==self.zoneKind and
        mode==self.zoneMode and instance==self.zoneInstance and realName==self.zoneRealName then return end
    self.zoneChecked=true
    self.zoneName,self.zoneKind,self.zoneMode,self.zoneInstance,self.zoneRealName=name,kind,mode,instance,realName
    local id = self:CurrentDungeonID(name,kind,instance,realName)
    if self.dungeonZone ~= id or self.dungeonDifficulty ~= mode then
        self.publishedDungeonPlan=nil
        if self.dungeonZone then
            if self.viewRaid == self.dungeonZone then self.viewRaid = nil end
            if self.observedEncounter and self.observedEncounter.navigationOnly then self.observedEncounter = nil end
            self.navigationObserved, self.navigation, self.ppScope = nil, nil, nil
            if self.navSessionKills then self.navSessionKills[self.dungeonZone] = nil end
            self.navProgressCache, self.bossPanelSignature = nil, nil
        end
        self.dungeonZone, self.dungeonDifficulty = id, mode
    end
    if id then self:LoadDungeonModule(id,true) end
    local zone=self:DetectedRaid()
    local currentRaid=not id and zone or nil
    if self.worldRaid and self.worldRaid~=currentRaid then
        if self.viewRaid==self.worldRaid then self.viewRaid=nil end
        if self.navigation and self.navigation.raid==self.worldRaid then self.navigation=nil end
        self.navigationObserved,self.observedEncounter,self.ppScope=nil,nil,nil
        self.navProgressCache,self.bossPanelSignature=nil,nil
        if self.active then
            for _,task in ipairs(self.tasks) do task.gap="WORLD_CHANGE" end
            self:EndPull("WORLD_CHANGE",GetTime())
        end
    end
    self.worldRaid=currentRaid
    if currentRaid then self:LoadRaidModule(currentRaid,true) end
    return id or currentRaid
end

function M:NavigationBossList(raid)
    local zone = self.navigationRaids[raid]
    if zone.kind ~= "party" or self.raidSetup or self:SetupMode() == 2 then return zone.bosses end
    local normal = {}
    for _, boss in ipairs(zone.bosses) do
        if not boss.heroicOnly then normal[#normal+1] = boss end
    end
    return normal
end

-- Some optional bosses have no DBM module. A local creature death can still
-- mark the boss panel inside the correct instance and difficulty.
function M:ObserveDungeonDeath(guid)
    if self.raidSetup or not self.dungeonZone or self.rosterKind~="party" or type(guid)~="string" then return end
    local zone=self.catalogRaids[self.dungeonZone]
    if not zone then return end
    local hex=guid:match("^0[xX][fF]130(%x%x%x%x%x%x)%x%x%x%x%x%x$")
    local npc=hex and tonumber(hex,16)
    if not npc then return end
    local mode=self.dungeonDifficulty
    for _,boss in ipairs(zone.bosses) do
        if not boss.dbmID and (not boss.heroicOnly or mode==2) then
            for _,id in ipairs(boss.npcs) do
                if npc==id then
                    self:NavigationProgress(zone.id)[boss.id]=mode
                    self.bossPanelSignature=nil
                    return
                end
            end
        end
    end
end
