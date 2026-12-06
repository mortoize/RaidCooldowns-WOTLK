local M=MortoizesRaidCooldowns
-- Preview only: never create a pull, timers, requests or cooldown traffic.
function M:LocationEncounter(raid)
    local _,kind=GetInstanceInfo()
    if kind~="raid" or self.raidSetup then return end
    local catalog=self.catalogRaids[raid]
    if not catalog then return end
    local bosses=catalog.bosses
    if #bosses==1 and not catalog.navigationOnly then return bosses[1].id end
    local location=catalog.location
    if not location then return end
    local room=GetSubZoneText and GetSubZoneText() or ""
    if location.rooms[room] then return location.rooms[room] end
    -- A browsed map/floor is not evidence of the player's location.
    -- Never move an open world map or reuse its cached floor.
    if WorldMapFrame and WorldMapFrame:IsShown() then return end
    if not SetMapToCurrentZone or not GetMapInfo or not GetCurrentMapDungeonLevel then return end
    local now=GetTime();local cache=self.locationPreview
    if cache and cache.raid==raid and cache.room==room and now<cache.untilTime then return cache.boss end
    SetMapToCurrentZone()
    local boss=GetMapInfo()==location.map and location.floors[GetCurrentMapDungeonLevel()] or nil
    self.locationPreview={raid=raid,room=room,untilTime=now+2,boss=boss}
    return boss
end
