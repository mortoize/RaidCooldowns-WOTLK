-- Select only at the native constructor boundary; base retains its semantic kind.
local function MortoizeNativeWidget(gui,kind)
 if gui and gui.GetWidgetVersion and gui:GetWidgetVersion(kind..'-ElvUI')then return kind..'-ElvUI'end
 return kind
end
local M=MortoizesRaidCooldowns
local blue={118/255,184/255,231/255,1}
local controls={input="MRCInputEditBox",multiline="MRCInputMultiLine",range="MRCInputSlider"}
local function visible(edit)return not edit.IsVisible or edit:IsVisible()end
local function owns(record)return record and record.owner and record.owner()end
local function borderFor(record)
    local frame=record.border and record.border() or record.edit.backdrop or record.edit
    return frame and frame.GetBackdropBorderColor and frame.SetBackdropBorderColor and frame or nil
end
local function setColor(record,frame,color)
    record.writing=true;frame:SetBackdropBorderColor(unpack(color));record.writing=nil
end
function M:RestoreInputBorder(record)
    local active=record.active;record.active=nil
    if active then setColor(record,active.frame,active.color)end
end
function M:UpdateInputFocus(edit,forceOff)
    local r=edit.mrcInputFocus;if not r then return end
    local focus=not forceOff and owns(r) and visible(edit) and edit.HasFocus and edit:HasFocus()
    if focus then self.activeInput=edit elseif self.activeInput==edit then self.activeInput=nil end
    local border=focus and borderFor(r)
    if r.active and (not focus or r.active.frame~=border)then self:RestoreInputBorder(r)end
    if not focus or not border then return end
    if not r.active then
        local red,green,b,a=border:GetBackdropBorderColor();if red==nil then return end
        r.active={frame=border,color={red,green,b,a or 1}}
    end
    if not r.borderHooks then r.borderHooks=setmetatable({},{__mode="k"})end
    if hooksecurefunc and not r.borderHooks[border]then
        r.borderHooks[border]=true
        hooksecurefunc(border,"SetBackdropBorderColor",function(frame,red,green,b,a)
            local active=r.active
            if r.writing or not active or active.frame~=frame then return end
            -- Native slider hover and profile restyling must not erase focus.
            if red~=blue[1] or green~=blue[2] or b~=blue[3] or (a or 1)~=1 then active.color={red,green,b,a or 1}end
            M:UpdateInputFocus(edit)
        end)
    end
    setColor(r,border,blue)
end
function M:BindInputFocus(edit,owner,border)
    if not edit or not edit.HookScript then return end
    local r=edit.mrcInputFocus
    if not r then
        r={edit=edit};edit.mrcInputFocus=r
        edit:HookScript("OnEditFocusGained",function()M:UpdateInputFocus(edit)end)
        edit:HookScript("OnEditFocusLost",function()M:UpdateInputFocus(edit,true)end)
        edit:HookScript("OnHide",function()M:UpdateInputFocus(edit,true)end)
        edit:HookScript("OnShow",function()M:UpdateInputFocus(edit)end)
        edit:HookScript("OnEnter",function()M:UpdateInputFocus(edit)end)
        edit:HookScript("OnLeave",function()M:UpdateInputFocus(edit)end)
    end
    if r.owner~=owner then self:RestoreInputBorder(r)end
    r.owner=owner;r.border=border
    if edit.SetBlinkSpeed then
        if not r.blinkOwned then r.blinkOwned=true;r.previousBlink=edit.GetBlinkSpeed and edit:GetBlinkSpeed()end
        edit:SetBlinkSpeed(.5)
    end
    self:UpdateInputFocus(edit)
end
function M:ReleaseInputFocus(edit,clear)
    local r=edit and edit.mrcInputFocus;if not r then return end
    r.owner=nil;self:RestoreInputBorder(r)
    if clear and edit.ClearFocus then edit:ClearFocus()end
    if r.blinkOwned and r.previousBlink and edit.SetBlinkSpeed then edit:SetBlinkSpeed(r.previousBlink)end
    r.blinkOwned=nil;r.previousBlink=nil
end
function M:InputWidgetControl(which)
    local gui=LibStub and LibStub("AceGUI-3.0",true)
    if not gui or not gui.RegisterWidgetType or not gui.Create then return end
    local kind=controls[which];if not kind then return end
    if not gui:GetWidgetVersion(kind)then
        local base=which=="range" and "Slider" or which=="multiline" and "MultiLineEditBox" or "EditBox"
        gui:RegisterWidgetType(kind,function()
            -- Use a separate pool; keep the complete native widget and callbacks.
            local w=gui:Create(MortoizeNativeWidget(gui,base));w.type=kind;w.mrcInputBase=base
            local edit=w.editbox or w.editBox
            local acquire,release,disable=w.OnAcquire,w.OnRelease,w.SetDisabled
            local owner=function()return w.mrcInputLease and not w.mrcInputDisabled end
            local border=function()return w.scrollBG and (w.scrollBG.backdrop or w.scrollBG) or edit.backdrop or edit end
            w.OnAcquire=function(self)
                self.mrcInputDisabled=false
                if acquire then acquire(self)end
                self.mrcInputLease=true
                local b=border()
                if b.GetBackdrop and not b:GetBackdrop() and b.SetTemplate then b:SetTemplate("Default")end
                M:BindInputFocus(edit,owner,border)
            end
            w.OnRelease=function(self)
                self.mrcInputLease=false;M:ReleaseInputFocus(edit,true)
                if release then release(self)end
            end
            if disable then w.SetDisabled=function(self,disabled,...)
                self.mrcInputDisabled=disabled and true or false
                disable(self,disabled,...);M:UpdateInputFocus(edit,disabled)
            end end
            return w
        end,1)
    end
    return kind
end
function M:PrepareInputOptions(root)
    local seen={};local kinds={}
    local function walk(node)
        if type(node)~="table" or seen[node]then return end;seen[node]=true
        local which=node.type=="input" and (node.multiline and "multiline" or "input") or node.type=="range" and "range"
        if which and not node.dialogControl and not node.control then
            if kinds[which]==nil then kinds[which]=M:InputWidgetControl(which) or false end
            if kinds[which]then node.dialogControl=kinds[which]end
        end
        for _,child in pairs(node.args or {})do walk(child)end
    end
    walk(root)
end
function M:OwnNudgeInput()
    local window=_G.ElvUIMoverNudgeWindow;local child=window and window.child
    if child then for _,frame in pairs(self.panelPositions or {})do if frame.mover==child then return true end end end
    return false
end
function M:RefreshMoverInputFocus()
    local window=_G.ElvUIMoverNudgeWindow;if not window then return end
    local own=self:OwnNudgeInput()
    for _,edit in pairs({window.xOffset,window.yOffset})do
        if own then
            self.nudgeInputOwner=self.nudgeInputOwner or function()return M:OwnNudgeInput()end
            self:BindInputFocus(edit,self.nudgeInputOwner)
        elseif edit.mrcInputFocus and edit.mrcInputFocus.owner==self.nudgeInputOwner then self:ReleaseInputFocus(edit)end
    end
end
function M:InitMoverInputFocus()
    local E=ElvUI and ElvUI[1]
    if self.moverInputHooks or not E or not hooksecurefunc or not E.AssignFrameToNudge or not E.CreateMoverPopup then return end
    self.moverInputHooks=true
    hooksecurefunc(E,"AssignFrameToNudge",function()M:RefreshMoverInputFocus()end)
    hooksecurefunc(E,"CreateMoverPopup",function()M:RefreshMoverInputFocus()end)
end
