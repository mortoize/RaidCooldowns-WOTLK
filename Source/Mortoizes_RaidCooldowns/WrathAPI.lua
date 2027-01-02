local M=MortoizesRaidCooldowns
-- Optional Lua Lab v1. Only constant keys and aggregate counts cross this boundary.
function M.LabMeter()
    local m=rawget(_G,"MortoizeLabMeter")
    if type(m)=="table" and rawget(m,"version")==1 and type(rawget(m,"Count"))=="function" then return m end
end
function M.LabCount(m,key,n)
    pcall(rawget(m,"Count"),m,"MRC",key,n or 1)
end
function M.LabStart(m,key)
    local start=rawget(m,"Start")
    if type(start)=="function" and type(rawget(m,"Finish"))=="function" then
        local ok,t=pcall(start,m,"MRC",key)
        if ok then return t end
    end
end
function M.LabFinish(m,key,t)
    if t~=nil then pcall(rawget(m,"Finish"),m,"MRC",key,t) end
end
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
    local m=M.LabMeter()
    local t
    if m then t=M.LabStart(m,"cleu");M.LabCount(m,"cleu") end
    local count=select("#",...)
    if count<8 then if m then M.LabCount(m,"cleuShort");M.LabFinish(m,"cleu",t) end;return end
    if not nativeGetterPresent()then
        self:HandleCombat(...)
        if m then M.LabCount(m,"cleuLegacy");M.LabFinish(m,"cleu",t) end
        return
    end
    local lib,getter=sharedHelper()
    if lib then
        if m then M.LabCount(m,"cleuGetter") end
        local result=pack(pcall(getter,lib,...));local equal=result[1]and result.n==count+1
        if equal then for i=1,count do if not rawequal(result[i+1],(select(i,...)))then equal=false;break end end end
        if equal then
            self:HandleCombat(unpack(result,2,result.n))
            if m then M.LabCount(m,"cleuMatch");M.LabFinish(m,"cleu",t) end
            return
        end
        if m and not result[1] then M.LabCount(m,"cleuError") end
    end
    self:HandleCombat(...)
    if m then M.LabCount(m,"cleuFallback");M.LabFinish(m,"cleu",t) end
end
