local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:VisualRosterChanged()
    local token=tostring(self.rosterKind)..":"..tostring(self.leaderGUID)..":"..tostring(self.selfGUID)
    if token~=self.visualGroupToken then self.visualGroupToken=token;self.visualRequestAt=self:GroupChannel() and self.leaderGUID~=self.selfGUID and GetTime()+2 or nil;if self.visualPlan and self.visualPlan.SyncGroup then self.visualPlan:SyncGroup() end end
end
function M:VisualJoinTick(now)
    if self.visualRequestAt and now>=self.visualRequestAt and not self.raidSetup then
        self.visualRequestAt=nil;local r=self.roster[self.leaderGUID]
        if self.db.enabled and r then self:QueueAux("MRCvis1","Q","WHISPER",r.name,true) end
    end
end
function M:LoadVisualPlan()
    if self.visualPlan then return true end
    local ok,reason=LoadAddOn("Mortoizes_RaidCooldowns_Visual")
    if not ok or not self.visualPlan then self:Print(__m("Visual Plan: ")..tostring(reason or "module unavailable"));return false end
    self.visualPlan:Init();return true
end
function M:ToggleVisualPlan()
    if not self:LoadVisualPlan()then return false end
    local v=self.visualPlan
    if v.frame and v.frame:IsShown()then v.frame:Hide()else self:OpenVisualEditor()end
end
function M:OpenVisualEditor()
    if not self:LoadVisualPlan()then return false end
    if InCombatLockdown()then return self.visualPlan:ShowViewer()end
    return self.visualPlan:ShowEditor()
end
function M:VisualOptions()
    return {type="group",name=function() return __m("Visual Plan") end,order=3.06,args={
        open={type="execute",name=self:Text("Open separate Visual Plan window","Külön Visual Plan ablak megnyitása"),func=function()M:OpenVisualEditor()end},
        info={type="description",name=self:Text("Private drafts, room browser and group sharing are in the separate window.","A saját vázlatok, a teremböngésző és a csoportos megosztás a külön ablakban található.")}}}
end
function M:ReceiveVisualPacket(msg,sender,channel)
    if not self.db.enabled or self.raidSetup or type(msg)~="string" or #msg>240 then return end
    local guid=self:GroupMember(sender);if not guid or guid==self.selfGUID then return end
    if channel~=self:GroupChannel() and channel~="WHISPER" then return end
    if msg=="Q" and not self.visualPlan then return end
    -- No untrusted packet may load the optional renderer/assets.
    if not self.visualPlan and not self:GroupController(guid) then return end
    if self:LoadVisualPlan() then return self.visualPlan:Receive(msg,sender,channel) end
end
