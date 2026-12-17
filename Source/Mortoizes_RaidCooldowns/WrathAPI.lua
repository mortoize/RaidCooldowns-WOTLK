local M=MortoizesRaidCooldowns
local function sharedHelper()
    local stub=LibStub
    local lookup=type(stub)=="table" and rawget(stub,"GetLibrary")
    if type(lookup)~="function" then return end
    local ok,lib=pcall(lookup,stub,"LibMortoizeWrathAPI-1.0",true)
    if ok and type(lib)=="table" and rawget(lib,"API_VERSION")==1 then
        local getter=rawget(lib,"GetCombatLogEventInfo")
        if type(getter)=="function" then return lib,getter end
    end
end
local function dispatch(self,count,ok,...)
    if ok and select("#",...)==count then self:HandleCombat(...);return true end
    return false
end
-- The shared helper compares the native packet to this actual callback. It
-- does not synthesize native-only events or move any MRC context/family gate.
function M:HandleCombatLogEvent(...)
    local count=select("#",...)
    if count<8 then return end
    local lib,getter=sharedHelper()
    if lib and dispatch(self,count,pcall(getter,lib,...)) then return end
    self:HandleCombat(...)
end
