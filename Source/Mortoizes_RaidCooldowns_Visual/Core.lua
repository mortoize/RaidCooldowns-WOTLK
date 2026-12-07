local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local addon,V=...
local M=MortoizesRaidCooldowns
M.visualPlan=V;V.addon=addon;V.maps={};V.version=1
function V:Copy(v,seen)
    if type(v)~="table" then return v end;seen=seen or {};if seen[v]then return seen[v]end
    local t={};seen[v]=t;for k,x in pairs(v)do t[self:Copy(k,seen)]=self:Copy(x,seen)end;return t
end
function V:Init()
    if self.db then return end
    MortoizesRaidCooldownsVisualDB=type(MortoizesRaidCooldownsVisualDB)=="table" and MortoizesRaidCooldownsVisualDB or {}
    local d=MortoizesRaidCooldownsVisualDB;self.db=d;d.version=1;d.library=type(d.library)=="table" and d.library or {};d.imports=type(d.imports)=="table" and d.imports or {};d.serial=tonumber(d.serial) or 0
    self:ImportLegacy();self:BuildBossIndex()
end
function V:CanEdit() return not InCombatLockdown() end
function V:CanPublish() return M.db.enabled and not M.raidSetup and not InCombatLockdown() and M:GroupController() and M:GroupChannel()~=nil end
function V:NewPlan()
    self:Init();if not self:CanEdit()then return false end
    self.db.serial=self.db.serial+1;self.draft={schema=1,uid=tostring(M.selfGUID)..":"..time()..":"..self.db.serial,name="Visual Plan",background=self:SuggestedMap() or 100,width=788,height=535,objects={}}
    self.selection=nil;self.showShared=false;return self.draft
end
function V:SaveDraft()
    if not self.draft or not self:CanEdit()then return false end
    local ok,why=self:ValidatePlan(self.draft);if not ok then self.status=why;return false end
    self.db.library[self.draft.uid]=self:Copy(self.draft);self.db.selected=self.draft.uid;self.status=M:Text("Saved privately","Saját könyvtárba mentve");return true
end
function V:SelectedPlan()
    if self.showShared and self.shared then return self.shared.plan end
    if not self.draft then local p=self.db.library[self.db.selected or ""];if p then self.draft=self:Copy(p) else self:NewPlan()end end
    return self.draft
end
function V:BuildBossIndex()
    self.bossMaps={};for id,ch in pairs(self.chambers)do for boss,b in pairs(M.navigationBosses or {})do
        local raid=M.navigationRaids[b.raid];if b.name==ch.boss and raid and raid.name==ch.instance then local old=self.bossMaps[boss];if not old or ch.camera=="overhead" and self.chambers[old].camera~="overhead" or ch.camera==self.chambers[old].camera and id<old then self.bossMaps[boss]=id end end
    end end
end
function V:SuggestedMap()
    local boss=M:NavigationSelectedBoss();if not boss then return end
    local known=self.bossMaps[boss];if known~=nil then return known or nil end
    -- Dungeon navigation arrives on demand, often after this module's Init.
    local b=M.navigationBosses[boss];local raid=b and M.navigationRaids[b.raid]
    if not b or not raid then return end
    local best
    for id,ch in pairs(self.chambers)do if ch.boss==b.name and ch.instance==raid.name then
        if not best or ch.camera=="overhead"and self.chambers[best].camera~="overhead"or ch.camera==self.chambers[best].camera and id<best then best=id end
    end end
    self.bossMaps[boss]=best or false;return best
end
function V:ShowViewer(preview)
    self:Init();if not self.frame then self:CreateViewer()end
    local w=M.workspaces and M.workspaces.visual;if w then w.container.frame:Hide()end
    if self.nativeEditor then self.nativeEditor:Hide()end
    self.editorMode=false;self.frame:SetSize(650,465);self.frame.canvas:Show()
    if self.frame.search then self.frame.search:Hide();self.frame.current:Hide();self.frame.compact:Hide()end
    if not preview and self.shared then self.showShared=true end
    local p=self:SelectedPlan();self:Render(self.frame.canvas,p,false);self.frame.header:SetText(__m("Visual Plan - ")..(p and p.name or ""));M:ShowToolWindow(self.frame);M:RegisterPanelPosition(self.frame,"visual")
end
function V:CreateViewer()
    local f=M:CreateReadOnlyWindow("MRC_VisualPlan","Visual Plan",650,465);self.frame=f;f:SetPoint("CENTER",UIParent,"CENTER",0,0)
    f.canvas=CreateFrame("Frame",nil,f);f.canvas:SetPoint("TOPLEFT",f,"TOPLEFT",8,-34);f.canvas:SetSize(634,423)
end
