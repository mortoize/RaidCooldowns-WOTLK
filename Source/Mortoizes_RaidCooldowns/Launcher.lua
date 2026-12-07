local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local defaults={LeftButton="composition",RightButton="options",MiddleButton="buffs",ShiftLeftButton="visual",ShiftRightButton="command",CtrlLeftButton="personal",CtrlRightButton="movers",AltLeftButton="options",ShiftMiddleButton="paladins",CtrlMiddleButton="invites",AltRightButton="premade",AltMiddleButton="options"}
local keys={"LeftButton","RightButton","MiddleButton","ShiftLeftButton","ShiftRightButton","CtrlLeftButton","CtrlRightButton","AltLeftButton","ShiftMiddleButton","CtrlMiddleButton","AltRightButton","AltMiddleButton"}
function M:LauncherActions()
    return {paladins="PallyPower",composition="Raid Composition",tools=self:Text("Show / hide Raid tools","Raid tools megjelenítése / elrejtése"),buffs="Buff Watch",visual="Visual Plan",command="Raid / CD",personal=self:Text("Personal tasks","Saját feladatok"),movers=self:Text("ElvUI movers","ElvUI mozgatók"),options=self:Text("Settings","Beállítások"),premade="Premade / Raid planner",invites="AutoInvite",operations=self:Text("Raid operations","Raidműveletek"),mana="Healer Mana",clock="Combat Time"}
end
function M:LauncherBindingLabel(key)
    local prefix=key:find("Shift",1,true)and "Shift + "or key:find("Ctrl",1,true)and "Ctrl + "or key:find("Alt",1,true)and "Alt + "or ""
    local mouse=key:find("LeftButton",1,true)and self:Text("Left button","Bal gomb")or key:find("RightButton",1,true)and self:Text("Right button","Jobb gomb")or self:Text("Middle button","Középső gomb")
    return prefix..mouse
end
function M:LauncherBindings()
    local d=self:CompositionSettings();if type(d.bindings)~="table" then d.bindings={} end
    if not d.launcherBindingsVersion then
        local old={LeftButton="composition",RightButton="tools",MiddleButton="buffs",ShiftLeftButton="visual",ShiftRightButton="command",CtrlLeftButton="personal",CtrlRightButton="movers",AltLeftButton="options"}
        local untouched=true;for k,v in pairs(old)do if d.bindings[k]and d.bindings[k]~=v then untouched=false end end
        if untouched and d.bindings.RightButton=="tools"then d.bindings.RightButton="options"end
    end
    if (tonumber(d.launcherBindingsVersion)or 0)<2 then
        for k,v in pairs(d.bindings)do if v=="menu"then d.bindings[k]="options"end end
        d.launcherBindingsVersion=2
    end
    local labels=self:LauncherActions();for k,v in pairs(defaults)do if not labels[d.bindings[k]]then d.bindings[k]=v end end;return d.bindings
end
function M:CompositionLauncherTooltip(t)
    t:SetText(__m("|cff76b8e7Mortoize's|r |cffd7b56dRaid Cooldowns|r v")..self.version,215/255,181/255,109/255)
    local labels=self:LauncherActions();local bindings=self:LauncherBindings()
    for _,key in ipairs(keys)do t:AddLine(self:LauncherBindingLabel(key).." · "..labels[bindings[key]],.85,.85,.85)end
    if self.compositionMinimap and self.compositionMinimap:GetParent()==Minimap then t:AddLine(self:Text("Drag to move the icon","Húzás: ikon mozgatása"),118/255,184/255,231/255)end
end
function M:ClickCompositionLauncher(button,mouse)
    if button.dragging or GetTime()<(button.suppressClickUntil or 0)then return end
    local shift=IsShiftKeyDown and IsShiftKeyDown();local ctrl=IsControlKeyDown and IsControlKeyDown();local alt=IsAltKeyDown and IsAltKeyDown()
    if(shift and 1 or 0)+(ctrl and 1 or 0)+(alt and 1 or 0)>1 then return end
    local modifier=shift and "Shift"or ctrl and "Ctrl"or alt and "Alt"or ""
    return self:RunLauncherAction(self:LauncherBindings()[modifier..tostring(mouse)],button)
end
function M:RunLauncherAction(action,anchor)
    if action=="menu"then action="options"end -- Saved legacy binding / slash compatibility.
    if not self:LauncherActions()[action]then return false end
    if action=="composition"then self:ToggleComposition()
    elseif action=="tools"then local d=self:RaidToolsSettings();d.enabled=not d.enabled;self:UpdateRaidToolsUI()
    elseif action=="buffs"then self:ToggleReadyBuffs()
    elseif action=="visual"then return self:ToggleVisualPlan()
    elseif action=="paladins"then return self:OpenPaladinWindow()
    elseif action=="movers"then return self:MoveAllPanels()
    elseif action=="command"then self.db.commandPanel.enabled=not self.db.commandPanel.enabled;self:UpdateCommandPanel()
    elseif action=="personal"then local d=self:PersonalSettings();d.enabled=not d.enabled;self:UpdatePersonalActions()
    elseif action=="premade"or action=="invites"or action=="operations"then return self:OpenManagement(action)
    elseif action=="mana"or action=="clock"then local d=action=="mana"and self:HealerManaSettings()or self:CombatClockSettings();d.enabled=not d.enabled;if action=="clock"and not d.enabled then self:EndCombatClock(GetTime(),true)end;self:UpdateRaidServiceEvents()
    else return self:OpenOptions("launcher")end
    return true
end
function M:StyleCompositionLauncher(b)
    -- The addon owns the whole 32px image, as GuildDKP and GearLens do.
    -- Keep the existing broker/button/dock identity; only the borrowed Blizzard art is hidden.
    b:SetSize(32,32)
    if b.GetRegions then for _,region in ipairs({b:GetRegions()})do
        local texture=region.GetTexture and region:GetTexture()
        if texture=="Interface\\Minimap\\MiniMap-TrackingBorder"or texture=="Interface\\Minimap\\UI-Minimap-Background"then region:Hide()end
    end end
    b.icon:ClearAllPoints();b.icon:SetAllPoints(b);b.icon:SetSize(32,32);b.icon:SetTexCoord(0,1,0,1)
    b:SetHighlightTexture("Interface\\AddOns\\Mortoizes_RaidCooldowns\\Media\\RaidTools.tga","ADD")
    local highlight=b.GetHighlightTexture and b:GetHighlightTexture();if highlight then highlight:SetAlpha(.2)end
    b:SetScript("OnMouseDown",function(button)if button.icon.SetVertexColor then button.icon:SetVertexColor(.75,.75,.75)end end)
    b:SetScript("OnMouseUp",function(button)if button.icon.SetVertexColor then button.icon:SetVertexColor(1,1,1)end end)
    b.mrcOwnLauncher=true
end
function M:ToggleLauncherMenu()
    return self:OpenOptions("tools")
end
function M:LauncherOptions(order)
    local args={};for i,key in ipairs(keys)do local k=key;args[k]={type="select",name=self:LauncherBindingLabel(k),order=i,values=function()return M:LauncherActions()end,get=function()return M:LauncherBindings()[k]end,set=function(_,v)if M:LauncherActions()[v]then M:LauncherBindings()[k]=v end end}end
    args.minimap={type="toggle",name=self:Text("Minimap icon","Minimap gomb"),order=0,get=function()return M:CompositionSettings().minimapIcon end,set=function(_,v)M:CompositionSettings().minimapIcon=v;M:UpdateCompositionMinimap()end}
    args.resetMinimap={type="execute",name=self:Text("Reset minimap icon","Minimap gomb visszaállítása"),order=13,func=function()M:CompositionSettings().minimapAngle=195;M:PlaceCompositionMinimap()end}
    args.resetBindings={type="execute",name=self:Text("Restore recommended mouse bindings","Ajánlott egérkötések visszaállítása"),order=14,confirm=true,func=function()local d=M:CompositionSettings();d.bindings=M:Copy(defaults);d.launcherBindingsVersion=2;M:Dirty()end}
    return {type="group",name=function() return __m("Minimap") end,order=order,args=args}
end
