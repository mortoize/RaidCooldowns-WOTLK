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
local function pack(...)return {n=select("#",...),...}end
local function nativeGetterPresent()
    if type(rawget(_G,"CombatLogGetCurrentEventInfo"))=="function"then return true end
    local ns=rawget(_G,"C_CombatLog");return type(ns)=="table"and type(rawget(ns,"GetCurrentEventInfo"))=="function"
end
-- The shared helper compares the native packet to this actual callback. It
-- does not synthesize native-only events or move any MRC context/family gate.
function M:HandleCombatLogEvent(...)
    local count=select("#",...)
    if count<8 then return end
    if not nativeGetterPresent()then self:HandleCombat(...);return end
    local lib,getter=sharedHelper()
    if lib then
        local result=pack(pcall(getter,lib,...));local equal=result[1]and result.n==count+1
        if equal then for i=1,count do if not rawequal(result[i+1],(select(i,...)))then equal=false;break end end end
        if equal then self:HandleCombat(unpack(result,2,result.n));return end
    end
    self:HandleCombat(...)
end
