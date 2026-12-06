local M=MortoizesRaidCooldowns
local function elv() return ElvUI and ElvUI[1] end
local names={operations="MRC_RaidOperationsMover",paladins="MRC_PaladinMover",tools="MRC_RaidToolsMover",composition="MRC_CompositionMover",visual="MRC_VisualPlanMover",mana="MRC_HealerManaMover",clock="MRC_CombatTimeMover",management="MRC_ManagementMover"}
local labels={operations="Raid operations",paladins="PallyPower",tools="Raid tools + Buff Watch",composition="Raid Composition",visual="Visual Plan",mana="Healer Mana",clock="Combat Time",management="Raid management"}
function M:SyncPanelMoverSize(frame)
    if not frame or not frame.mover then return end
    if InCombatLockdown() then self.pendingPanelSize=self.pendingPanelSize or {};self.pendingPanelSize[frame]=true;return end
    local scale=frame.GetEffectiveScale and frame.mover.GetEffectiveScale and frame:GetEffectiveScale()/frame.mover:GetEffectiveScale() or 1
    local width,height=frame:GetWidth()*scale,frame:GetHeight()*scale
    if frame.mrcMoverWidth~=width or frame.mrcMoverHeight~=height then frame.mrcMoverWidth=width;frame.mrcMoverHeight=height;frame.mover:SetSize(width,height)end
end
function M:PanelMoverLayer(frame)
    local mover=frame and frame.mover;if not mover then return end
    if mover:IsShown() then
        if not frame.mrcPreviousLayer then frame.mrcPreviousLayer=frame.GetFrameStrata and frame:GetFrameStrata() or "DIALOG" end
        mover:SetFrameStrata("FULLSCREEN");frame:SetFrameStrata("MEDIUM")
    elseif frame.mrcPreviousLayer then
        frame:SetFrameStrata(frame.mrcPreviousLayer);frame.mrcPreviousLayer=nil;mover:SetFrameStrata("DIALOG")
    end
end
function M:RegisterPanelPosition(frame,key)
    local E=elv();if not frame or not E or not E.CreateMover or not names[key] then return false end
    if frame.mrcPositionRegistered then return true end
    if self.InitMoverInputFocus then self:InitMoverInputFocus() end
    if InCombatLockdown() then self.pendingPanelPositions=self.pendingPanelPositions or {};self.pendingPanelPositions[key]=frame;return false end
    if E.ConfigModeLayouts and E.ConfigModeLocalizedStrings then
        for _,category in ipairs({"MRC","MRC_"..key:upper()}) do
            local found=false;for _,v in ipairs(E.ConfigModeLayouts) do if v==category then found=true end end
            if not found then E.ConfigModeLayouts[#E.ConfigModeLayouts+1]=category end
            E.ConfigModeLocalizedStrings[category]=category=="MRC" and "Raid Cooldowns" or labels[key]
        end
    end
    E:CreateMover(frame,names[key],"MRC - "..labels[key],true,nil,nil,"ALL,GENERAL,MRC,MRC_"..key:upper(),nil,"mortoizesRaidCooldowns,tools")
    if not frame.mover then return false end
    frame.mrcPositionRegistered=true;frame.mrcPositionKey=key
    frame:HookScript("OnSizeChanged",function()M:SyncPanelMoverSize(frame)end);self:SyncPanelMoverSize(frame)
    self.panelPositions=self.panelPositions or {};self.panelPositions[key]=frame
    frame.mover:HookScript("OnShow",function() M:PanelMoverLayer(frame);if key=="tools" then M.toolsMovePreview=true;M:UpdateReadyBuffVisibility() end end)
    frame.mover:HookScript("OnHide",function()
        M:PanelMoverLayer(frame)
        if key=="tools" then M.toolsMovePreview=nil;M:UpdateReadyBuffVisibility() end
        local p=M.panelMovePreview and M.panelMovePreview[key]
        if p then
            M.panelMovePreview[key]=nil
            if p.restore then p.restore() end
            if not p.shown then frame:Hide() end
        end
    end)
    if frame.header and frame.header.RegisterForDrag then
        frame.header:SetScript("OnDragStart",function() M:BeginPanelDrag(frame) end)
        frame.header:SetScript("OnDragStop",function() M:EndPanelDrag(frame) end)
    end
    frame:HookScript("OnHide",function()M:EndPanelDrag(frame)end)
    return true
end
function M:BeginPanelDrag(frame)
    if InCombatLockdown() or not frame or not frame.mover then return false end
    local E=elv()
    if not frame.mover:IsShown()then
        -- A normal window header drags the visible window, not its hidden
        -- ElvUI overlay. Native mover handlers also activate the global grid.
        frame.mrcWindowDragAnchor=frame:GetPoint();frame:StartMoving();frame.mrcDragging="window";return true
    end
    if not _G.ElvUIMoverNudgeWindow and E.CreateMoverPopup then E:CreateMoverPopup() end
    if not _G.ElvUIMoverNudgeWindow then return false end
    if E.AssignFrameToNudge then E.AssignFrameToNudge(frame.mover) end
    local start=frame.mover:GetScript("OnDragStart");if not start then return false end
    start(frame.mover);frame.mrcDragging=true;return true
end
function M:EndPanelDrag(frame)
    if not frame or not frame.mrcDragging then return end
    if InCombatLockdown() then self.pendingPanelStop=frame;return end
    if frame.mrcDragging=="window"then
        frame:StopMovingOrSizing();local E=elv();local mover=frame.mover;local root=E and E.UIParent or UIParent
        if mover and E and E.CalculateMoverPoints and frame:GetCenter()then
            local ratio=frame.GetEffectiveScale and root.GetEffectiveScale and frame:GetEffectiveScale()/root:GetEffectiveScale()or 1
            local rect={positionOverride=mover.positionOverride}
            for _,method in ipairs({"GetLeft","GetRight","GetTop","GetBottom","GetCenter"})do local name=method;rect[name]=function()local x,y=frame[name](frame);return x and x*ratio,y and y*ratio end end
            local x,y,point=E:CalculateMoverPoints(rect);mover:ClearAllPoints()
            if mover.Point then mover:Point(point,root,point,x,y)else mover:SetPoint(point,root,point,x,y)end
            if E.SaveMoverPosition then E:SaveMoverPosition(names[frame.mrcPositionKey])end
        end
        frame:ClearAllPoints();local point=frame.mrcWindowDragAnchor or "CENTER";frame:SetPoint(point,mover,point,0,0);frame.mrcWindowDragAnchor=nil
    else
        local stop=frame.mover and frame.mover:GetScript("OnDragStop");if stop then stop(frame.mover) end
    end
    frame.mrcDragging=nil;self.pendingPanelStop=nil
end
function M:MovePanel(key,prepareOnly)
    if InCombatLockdown() then return false end
    local frame=self.panelPositions and self.panelPositions[key];local wasShown=frame and frame:IsShown()
    local restore
    if key=="tools" then
        local d=self:RaidToolsSettings();local old=d.enabled;wasShown=self.raidToolsFrame and self.raidToolsFrame:IsShown();d.enabled=true;self:UpdateRaidToolsUI()
        frame=self.raidToolsFrame;restore=function()d.enabled=old;M:UpdateRaidToolsUI()end
    elseif key=="composition" then
        local d=self:CompositionSettings();local old=d.enabled;wasShown=self.compositionFrame and self.compositionFrame:IsShown();d.enabled=true;self:UpdateCompositionPanel(true)
        frame=self.compositionFrame;restore=function()d.enabled=old end
    elseif key=="visual" then
        if not self:LoadVisualPlan() then return false end
        frame=self.visualPlan.frame;wasShown=frame and frame:IsShown();if not wasShown then self.visualPlan:ShowViewer(true)end
    elseif key=="mana"or key=="clock"then
        local d=key=="mana"and self:HealerManaSettings()or self:CombatClockSettings();local old=d.enabled;d.enabled=true
        if key=="mana"then self.nextHealerRender=0;self:UpdateHealerMana(GetTime());frame=self.healerManaFrame else self:UpdateCombatClock(GetTime(),true);frame=self.combatTimeFrame end
        restore=function()d.enabled=old;M:UpdateRaidServiceEvents()end
    elseif key=="paladins"then
        if not frame then self:OpenPaladinWindow();frame=self.paladinFrame end
    elseif key=="management"then
        if not frame then self:OpenPremadeEditor();frame=self.premadeFrame end
    end
    if not frame or not self:RegisterPanelPosition(frame,key) then return false end
    self.panelMovePreview=self.panelMovePreview or {};self.panelMovePreview[key]={shown=wasShown and true or false,restore=restore}
    local E=elv();if not prepareOnly and E.ToggleMoveMode then E:ToggleMoveMode("MRC_"..key:upper()) end
    return true
end
function M:MoveAllPanels()
    if InCombatLockdown() then return false end
    self:MovePanel("tools",true);self:MovePanel("composition",true);self:MovePanel("visual",true)
    if self.paladinFrame and self.paladinFrame:IsShown()then self:MovePanel("paladins",true)end
    if self.premadeFrame and self.premadeFrame:IsShown()then self:MovePanel("management",true)end
    if self:HealerManaSettings().enabled then self:MovePanel("mana",true)end
    if self:CombatClockSettings().enabled then self:MovePanel("clock",true)end
    local E=elv();if E and E.ToggleMoveMode then E:ToggleMoveMode("MRC") end;return true
end
function M:CenterPanel(key)
    if InCombatLockdown() then return false end
    local frame=self.panelPositions and self.panelPositions[key]
    if not frame and key=="tools" then self:UpdateRaidToolsUI();frame=self.raidToolsFrame end
    if not frame then return false end
    self:RegisterPanelPosition(frame,key)
    local target=frame.mover or frame;local y=-18
    if target.GetTop and UIParent.GetHeight then
        local top=target:GetTop();local scale=target.GetEffectiveScale and target:GetEffectiveScale()/(UIParent:GetEffectiveScale() or 1) or 1
        if top then y=top*scale-UIParent:GetHeight() end
    else local _,_,_,_,offset=target:GetPoint();if type(offset)=="number" then y=offset end end
    target:ClearAllPoints();target:SetPoint("TOP",UIParent,"TOP",0,y)
    local E=elv();if frame.mover and E.SaveMoverPosition then E:SaveMoverPosition(names[key])
    elseif key=="tools" then local d=self:RaidToolsSettings();d.point="TOP";d.relativePoint="TOP";d.x=0;d.y=y end
    return true
end
function M:PanelPositionTick()
    if not self.pendingPanelStop and not self.pendingPanelPositions and not self.pendingPanelSize then return end
    if InCombatLockdown() then return end
    if self.pendingPanelStop then self:EndPanelDrag(self.pendingPanelStop) end
    local pending=self.pendingPanelPositions;self.pendingPanelPositions=nil
    if pending then for key,frame in pairs(pending) do self:RegisterPanelPosition(frame,key) end end
    local sizes=self.pendingPanelSize;self.pendingPanelSize=nil;if sizes then for frame in pairs(sizes)do self:SyncPanelMoverSize(frame)end end
end
function M:PanelPositionCombat()
    for _,frame in pairs(self.panelPositions or {})do if frame.mrcDragging then self:EndPanelDrag(frame)end end
end
