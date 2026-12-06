local M=MortoizesRaidCooldowns
-- Custom containers use the fork's actual AceConfig renderer, outside /ec.
function M:WorkspaceLibraries()
    local E=ElvUI and ElvUI[1]
    if E and not E.initialized and E.CreateMover then return end
    local fields={["AceGUI-3.0"]="AceGUI",["AceConfigRegistry-3.0"]="AceConfigRegistry",["AceConfigDialog-3.0"]="AceConfigDialog"}
    local function lib(n)return E and E.Libs and E.Libs[fields[n]]or LibStub and(LibStub(n.."-ElvUI",true)or LibStub(n,true))end
    local gui,registry,dialog=lib("AceGUI-3.0"),lib("AceConfigRegistry-3.0"),lib("AceConfigDialog-3.0")
    if not gui or not registry or not dialog then
        if LoadAddOn and not InCombatLockdown() then LoadAddOn("ElvUI_OptionsUI") end
        gui,registry,dialog=lib("AceGUI-3.0"),lib("AceConfigRegistry-3.0"),lib("AceConfigDialog-3.0")
    end
    return gui,registry,dialog
end
function M:RefreshWorkspace(key)
    local w=self.workspaces and self.workspaces[key]
    if not w or not w.frame:IsShown() then return end
    self.workspaceRefresh=self.workspaceRefresh or {};self.workspaceRefresh[key]=true
end
function M:RenderWorkspace(key)
    local w=self.workspaces and self.workspaces[key];if not w or not w.frame:IsShown() then return end
    local _,_,dialog=self:WorkspaceLibraries();if not dialog then return end
    dialog:Open(w.app,w.container)
end
function M:SelectWorkspaceGroup(key,...)
    local w=self.workspaces and self.workspaces[key];if not w then return end
    local _,_,dialog=self:WorkspaceLibraries();if not dialog then return end
    dialog:SelectGroup(w.app,...);self:RenderWorkspace(key)
end
function M:OpenWorkspace(key,title,builder,width,height,mover,existingFrame)
    local gui,registry,dialog=self:WorkspaceLibraries()
    if not gui or not registry or not dialog then self:Print(self:Text("ElvUI options are not ready.","Az ElvUI vezérlői még nem állnak készen."));return false end
    self.workspaces=self.workspaces or {};local w=self.workspaces[key]
    if not w then
        local f=existingFrame or self:CreateReadOnlyWindow("MRC_Workspace_"..key,title,width or 940,height or 620)
        f:SetPoint("CENTER",UIParent,"CENTER",0,0)
        local c=gui:Create("SimpleGroup");c:SetLayout("Fill");c.frame:SetParent(f)
        c.frame:ClearAllPoints();c.frame:SetPoint("TOPLEFT",f,"TOPLEFT",10,-34);c.frame:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-10,10)
        w={frame=f,container=c,app="MRCWorkspace_"..key};self.workspaces[key]=w
        registry:RegisterOptionsTable(w.app,function()
            local options=w.builder();self:LocalizeOptions(options);self:PrepareInputOptions(options);return options
        end)
        f:HookScript("OnHide",function()c:ReleaseChildren();if key=="management" then M.managementStatusDirty=nil end end)
        f:HookScript("OnSizeChanged",function()if c.DoLayout then c:DoLayout()end end)
    end
    w.builder=builder;w.frame:SetSize(width or 940,height or 620);w.container.frame:Show();self:ShowToolWindow(w.frame)
    if mover then self:RegisterPanelPosition(w.frame,mover) end
    local sw=UIParent.GetWidth and UIParent:GetWidth() or 1920
    local sh=UIParent.GetHeight and UIParent:GetHeight() or 1080
    w.frame:SetScale(math.min(1,math.max(.5,(sw-24)/(width or 940)),math.max(.5,(sh-32)/(height or 620))))
    self:RenderWorkspace(key);return w.frame
end
function M:WorkspaceTick()
    local pending=self.workspaceRefresh;if not pending then return end;self.workspaceRefresh=nil
    for key in pairs(pending)do
        local w=self.workspaces and self.workspaces[key];local e=self.activeInput;local focused=false
        if e and e.HasFocus and e:HasFocus()then for i=1,20 do if not e then break end;if w and e==w.container.frame then focused=true;break end;e=e.GetParent and e:GetParent()end end
        if focused then self.workspaceRefresh=self.workspaceRefresh or {};self.workspaceRefresh[key]=true else self:RenderWorkspace(key)end
    end
end
function M:RuntimeInput(parent,width,height)
    local e=CreateFrame("EditBox",nil,parent);e:SetSize(width,height or 22);e:SetAutoFocus(false)
    local E=ElvUI and ElvUI[1];local S=E and E.GetModule and E:GetModule("Skins",true)
    if S and S.HandleEditBox then S:HandleEditBox(e)else self:StyleFrame(e)end
    if e.SetFontObject then e:SetFontObject("GameFontHighlightSmall")end;self:StyleFont(e)
    self:BindInputFocus(e,function()return true end,function()return e.backdrop or e end)
    e:SetScript("OnEscapePressed",function(b)b:ClearFocus()end);e:SetScript("OnEnterPressed",function(b)b:ClearFocus()end)
    return e
end
