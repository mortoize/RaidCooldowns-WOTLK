-- Narrow MRC-owned data adapters. No shared decisions, timers, storage or wire.
local M=MortoizesRaidCooldowns
local type,rawget,pcall=type,rawget,pcall
local function finite(n)return type(n)=="number"and n==n and n>-math.huge and n<math.huge end
local function method(space,name)
    local ns=rawget(_G,space);return type(ns)=="table"and type(rawget(ns,name))=="function"and rawget(ns,name)or nil
end
local function name(n)return type(n)=="string"and n~=""end
local function icon(n)return type(n)=="string"or finite(n)and n>=0 end
function M:WrathSpellName(id)
    local get=method("C_Spell","GetSpellName")
    if get then local ok,n=pcall(get,id);if ok and name(n)then return n end end
    get=method("C_Spell","GetSpellInfo")
    if get then local ok,row=pcall(get,id);if ok and type(row)=="table"and name(rawget(row,"name"))then return rawget(row,"name")end end
    return GetSpellInfo and (GetSpellInfo(id))or nil
end
function M:WrathSpellNameIcon(id)
    local get=method("C_Spell","GetSpellInfo")
    if get then local ok,row=pcall(get,id);if ok and type(row)=="table"then
        local n,i=rawget(row,"name"),rawget(row,"iconID")or rawget(row,"icon")
        if name(n)and icon(i)then return n,i end
    end end
    if GetSpellInfo then local n,_,i=GetSpellInfo(id);return n,i end
end
function M:WrathItemName(id)
    local get=method("C_Item","GetItemInfo")
    if get then local ok,n=pcall(get,id);if ok and(n==nil or name(n))then return n end end
    return GetItemInfo and(GetItemInfo(id))or nil
end
function M:WrathContainerSlots(bag)
    local get=method("C_Container","GetContainerNumSlots")
    if get then local ok,n=pcall(get,bag);if ok and finite(n)and n>=0 and n%1==0 then return n end end
    return GetContainerNumSlots and GetContainerNumSlots(bag)or 0
end
function M:WrathContainerLink(bag,slot)
    local get=method("C_Container","GetContainerItemLink")
    if get then local ok,n=pcall(get,bag,slot);if ok and(n==nil or name(n))then return n end end
    return GetContainerItemLink and GetContainerItemLink(bag,slot)or nil
end
function M:WrathFriendInfo(character)
    local get=method("C_FriendList","GetFriendInfo")
    if get then
        local ok,row=pcall(get,character)
        if ok and row==nil then return nil end
        if ok and type(row)=="table"then
            local n,level=rawget(row,"name"),rawget(row,"level")
            if name(n)and n:lower()==character:lower()and finite(level)and level>=0 then return {level=level}end
        end
    end
    local found
    if GetNumFriends and GetFriendInfo then
        for i=1,GetNumFriends()do local n,level=GetFriendInfo(i);if n and n:lower()==character:lower()then found={level=tonumber(level)}end end
    end
    return found
end
function M:WrathIsIgnored(character)
    local get=method("C_FriendList","IsIgnored")
    if get then local ok,value=pcall(get,character);if ok and type(value)=="boolean"then return value end end
    return IsIgnored and IsIgnored(character)or false
end
-- The current port's wire/return contract still needs native qualification.
-- Explicit session opt-in sends only the already-authorized existing queue.
-- A selected sender is never retried through another backend in the same call.
function M:WrathSendAddonMessage(prefix,text,channel,target)
    local get=self.wrathChatPilot and method("C_ChatInfo","SendAddonMessage")
    if get then return get(prefix,text,channel,target)end
    return SendAddonMessage(prefix,text,channel,target)
end
-- Cast/event reads may not use a presentation TTL or another panel's cache.
-- The native aura pilot is session-only until full-workload qualification.
function M:SetWrathAuraPilot(enabled)self.wrathAuraPilot=enabled==true end
function M:WrathAuraSnapshot(unit,filter,limit)
    if not self.wrathAuraPilot then return end
    local stub=rawget(_G,"LibStub");local lookup=type(stub)=="table"and rawget(stub,"GetLibrary")
    if type(lookup)~="function"then return end
    local ok,lib=pcall(lookup,stub,"LibMortoizeWrathAPI-1.0",true)
    if not ok or type(lib)~="table"or rawget(lib,"API_VERSION")~=1 then return end
    local capture=rawget(lib,"CaptureUnitAuras");if type(capture)~="function"then return end
    local before=UnitGUID and UnitGUID(unit)
    local status,snapshot;ok,status,snapshot=pcall(capture,lib,unit,filter,limit)
    if not before or not UnitGUID or UnitGUID(unit)~=before then return nil,"unit-changed"end
    if not ok or status~="ok"or type(snapshot)~="table"or getmetatable(snapshot)~=nil then return end
    if snapshot.guid~=before
      or snapshot.filter~=filter or snapshot.limit~=limit or type(snapshot.records)~="table"
      or not finite(snapshot.count)or snapshot.count<0 or snapshot.count>limit or snapshot.count%1~=0 then return end
    if getmetatable(snapshot.records)~=nil or #snapshot.records~=snapshot.count then return end
    for i=1,snapshot.count do
        local row=rawget(snapshot.records,i)
        if type(row)~="table"or getmetatable(row)~=nil or not name(rawget(row,"name"))or not finite(rawget(row,"duration"))
          or not finite(rawget(row,"expirationTime"))or not finite(rawget(row,"spellId"))then return end
    end
    return snapshot
end
function M:WrathSolidColor(texture,color)
    local r,g,b,a=color[1],color[2],color[3],color[4]or 1
    local function byteExact(n)return finite(n)and n>=0 and n<=1 and n*255==math.floor(n*255)end
    local native=self.wrathSolidColorPilot or byteExact(r)and byteExact(g)and byteExact(b)and byteExact(a)
    if native and type(texture.SetColorTexture)=="function"then
        local ok=pcall(texture.SetColorTexture,texture,r,g,b,a)
        if ok then return true end
    end
    texture:SetTexture("Interface\\Buttons\\WHITE8X8");texture:SetVertexColor(unpack(color));return false
end
