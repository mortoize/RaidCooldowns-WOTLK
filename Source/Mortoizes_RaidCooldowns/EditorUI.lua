local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local gold={215/255,181/255,109/255}
-- Owned native controls only: no global AceGUI or skin hooks.
function M:Visible(frame,value)if value then frame:Show()else frame:Hide()end end
function M:ClearPanelBackdrop(frame)
    if frame.SetTemplate then frame:SetTemplate("NoBackdrop",nil,true)end
    local E=ElvUI and ElvUI[1];if E then if E.frames then E.frames[frame]=nil end;if E.unitFrameElements then E.unitFrameElements[frame]=nil end end
    if frame.SetBackdropColor then frame:SetBackdropColor(0,0,0,0)end
    for _,key in ipairs({"iborder","oborder"})do if frame[key]then frame[key]:Hide()end end
end
function M:EditorLabel(parent,text,x,y,width,size)
    local t=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);t:SetWidth(width);t:SetJustifyH("LEFT");self:StyleFont(t,size);t:SetText(text);return t
end
function M:EditorButton(parent,text,x,y,width,fn,height)
    local b=CreateFrame("Button",nil,parent);b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);b:SetSize(width,height or 24);self:StyleButton(b);self:StyleFont(b.GetFontString and b:GetFontString(),nil,{.88,.9,.92});b:SetText(text);b:SetScript("OnClick",fn);return b
end
function M:EditorLine(parent,x,y,width)
    local t=parent:CreateTexture(nil,"BORDER");t:SetTexture("Interface\\Buttons\\WHITE8X8");if t.SetVertexColor then t:SetVertexColor(.3,.33,.38,.65)end;t:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);t:SetSize(width,1);return t
end
function M:EditorWindowStyle(f,title)
    self:ClearPanelBackdrop(f.header);f.header:SetText(__m("|cff76b8e7Mortoize's|r |cffd7b56dRaid Cooldowns|r  |cff76b8e7")..title..__m("|r"))
    local label=f.header:GetFontString();if label then label:ClearAllPoints();label:SetPoint("LEFT",f.header,"LEFT",8,0);label:SetPoint("RIGHT",f.header,"RIGHT",-8,0);label:SetJustifyH("LEFT")end
    if not f.editorHeaderLine then f.editorHeaderLine=self:EditorLine(f,10,35,f:GetWidth()-20)end
    f.editorHeaderLine:SetWidth(f:GetWidth()-20)
end
function M:EditorListRow(parent,x,y,width,height)
    local b=CreateFrame("Button",nil,parent);b:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);b:SetSize(width,height);b:SetNormalFontObject("GameFontNormal");self:StyleFont(b.GetFontString and b:GetFontString(),nil,{.88,.9,.92})
    b.selection=b:CreateTexture(nil,"BACKGROUND");b.selection:SetAllPoints();b.selection:SetTexture("Interface\\Buttons\\WHITE8X8");b.selection:SetVertexColor(118/255,184/255,231/255,.17);b.selection:Hide()
    b.rule=self:EditorLine(b,0,height-1,width);return b
end
function M:EditorSelectedRow(b,selected)
    self:Visible(b.selection,selected)
    if b.GetFontString then self:StyleFont(b:GetFontString(),nil,selected and {118/255,184/255,231/255}or {.88,.9,.92})end
end
function M:EditorSection(parent,title,x,y,width,height)
    local f=CreateFrame("Frame",nil,parent);f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);f:SetSize(width,height);self:ClearPanelBackdrop(f);f:EnableMouse(false)
    if f.SetBackdrop and f.SetBackdropBorderColor then f:SetBackdrop({edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1});f:SetBackdropBorderColor(unpack(gold))end
    f.title=self:EditorLabel(f,title,10,-6,width-20);self:StyleFont(f.title,nil,gold)
    local E=ElvUI and ElvUI[1];local c=E and E.media and E.media.backdropcolor or {.06,.07,.08};f.titleMask=f:CreateTexture(nil,"ARTWORK");f.titleMask:SetTexture("Interface\\Buttons\\WHITE8X8");if f.titleMask.SetVertexColor then f.titleMask:SetVertexColor(c[1],c[2],c[3],1)end;f.titleMask:SetPoint("TOPLEFT",f,"TOPLEFT",7,7);f.titleMask:SetSize(math.min(width-14,(f.title.GetStringWidth and f.title:GetStringWidth()or #title*7)+8),16);return f
end
function M:EditorTip(button,text)
    button:SetScript("OnEnter",function()GameTooltip:SetOwner(button,"ANCHOR_RIGHT");GameTooltip:SetText(type(text)=="function"and text()or text,1,1,1,true);GameTooltip:Show()end)
    button:SetScript("OnLeave",function()GameTooltip:Hide()end)
end
function M:EditorRange(parent,x,y,width,minimum,maximum,step,changed)
    local s=CreateFrame("Slider",nil,parent);s:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);s:SetSize(width-60,18);s:SetOrientation("HORIZONTAL");s:SetMinMaxValues(minimum,maximum);s:SetValueStep(step);s:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
    local e=self:RuntimeInput(parent,54,24);e:SetPoint("LEFT",s,"RIGHT",6,0)
    local E=ElvUI and ElvUI[1];local S=E and E.GetModule and E:GetModule("Skins",true);if S and S.HandleSliderFrame then S:HandleSliderFrame(s)end
    s:SetScript("OnValueChanged",function(_,n)if s.updating then return end;local value=math.floor((n-minimum)/step+.5)*step+minimum;value=math.max(minimum,math.min(maximum,value));e:SetText(string.format(step<1 and __m("%.2f")or __m("%d"),value)) end)
    s:SetScript("OnMouseDown",function()s.dragging=true;s.original=s:GetValue()end)
    s:SetScript("OnMouseUp",function()if s.dragging then s.dragging=nil;changed(s:GetValue(),true,s.original)end end)
    e:SetScript("OnEnterPressed",function()local n=tonumber(e:GetText());if n and n>=minimum and n<=maximum then changed(n,true,s:GetValue());s.updating=true;s:SetValue(n);s.updating=nil end;e:ClearFocus()end)
    s:SetScript("OnHide",function()s.dragging=nil end)
    return s,e
end
function M:EditorScroll(parent,x,y,width,height,rowHeight)
    local s=CreateFrame("ScrollFrame",nil,parent);s:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);s:SetSize(width,height)
    local child=CreateFrame("Frame",nil,s);child:SetSize(width-18,height);s:SetScrollChild(child);child:SetPoint("TOPLEFT",s,"TOPLEFT",0,0);s.content=child;s.rows={};s.rowHeight=rowHeight or 28
    local slider=CreateFrame("Slider",nil,parent);slider:SetPoint("TOPRIGHT",s,"TOPRIGHT",0,0);slider:SetSize(14,height);slider:SetOrientation("VERTICAL");slider:SetMinMaxValues(0,0);slider:SetValueStep(1);slider:SetValue(0)
    slider:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob");slider:SetScript("OnValueChanged",function(_,v)s:SetVerticalScroll(v)end)
    local E=ElvUI and ElvUI[1];local S=E and E.GetModule and E:GetModule("Skins",true);if S and S.HandleSliderFrame then S:HandleSliderFrame(slider)end
    s:EnableMouseWheel(true);s:SetScript("OnMouseWheel",function(_,delta)slider:SetValue(math.max(0,math.min(s.maximum or 0,slider:GetValue()-delta*s.rowHeight*3)))end);s.slider=slider
    return s
end
function M:EditorRows(scroll,items,render)
    local rh=scroll.rowHeight
    for i,item in ipairs(items)do
        local b=scroll.rows[i];if not b then b=scroll.plain and self:EditorListRow(scroll.content,0,(i-1)*rh,scroll:GetWidth()-18,rh-2)or self:EditorButton(scroll.content,"",0,(i-1)*rh,scroll:GetWidth()-18,nil,rh-2);scroll.rows[i]=b end
        b:ClearAllPoints();b:SetPoint("TOPLEFT",scroll.content,"TOPLEFT",0,-(i-1)*rh);b:SetSize(scroll:GetWidth()-18,rh-2)
        if scroll.plain then local text=b:GetFontString();if text then text:ClearAllPoints();text:SetPoint("LEFT",b,"LEFT",4,0);text:SetPoint("RIGHT",b,"RIGHT",-4,0);text:SetJustifyH("LEFT")end end
        if b.rule then b.rule:SetWidth(b:GetWidth())end
        b.item=item;render(b,item,i);b:Show()
    end
    for i=#items+1,#scroll.rows do scroll.rows[i]:Hide()end
    local height=math.max(scroll:GetHeight(),#items*rh);scroll.content:SetHeight(height);scroll.maximum=math.max(0,height-scroll:GetHeight());scroll.slider:SetMinMaxValues(0,scroll.maximum);scroll.slider:SetValue(math.min(scroll.slider:GetValue(),scroll.maximum))
    self:Visible(scroll.slider,scroll.maximum>0)
end
function M:EditorChoice(anchor,title,items,choose)
    local f=self.editorChoice
    if not f then f=self:CreateReadOnlyWindow("MRC_EditorChoice","",280,100);self.editorChoice=f;f:SetFrameStrata("FULLSCREEN_DIALOG");f.list=self:EditorScroll(f,10,38,260,200,28)end
    -- Explicit selection dialog, never a cursor/right-click context menu.
    f.header:SetText(title);f:ClearAllPoints();f:SetPoint("CENTER",UIParent,"CENTER",0,0);f:SetHeight(48+math.min(280,math.max(28,#items*28)));f.list:SetHeight(f:GetHeight()-48);f.list.slider:SetHeight(f.list:GetHeight())
    self:OpaqueToolWindow(f);f.owner=self.activeToolFrame
    self:EditorRows(f.list,items,function(b,item)b:SetText(item.text);if item.disabled then b:Disable()else b:Enable()end;M:EditorTip(b,item.tip or item.text);b:SetScript("OnClick",function()f:Hide();choose(item.value,item)end)end);f:Show();return f
end
function M:OpaqueToolWindow(f)
    if f.SetTemplate and not f.mrcOpaque then f:SetTemplate("Default",nil,true);f.mrcOpaque=true end
    local E=ElvUI and ElvUI[1];local c=E and E.media and E.media.backdropcolor or {.06,.07,.08}
    if E and E.frames then E.frames[f]=nil end
    if f.SetBackdropColor then f:SetBackdropColor(c[1],c[2],c[3],1)end
    if not f.mrcWindowBackground then f.mrcWindowBackground=f:CreateTexture(nil,"BACKGROUND",nil,-8);f.mrcWindowBackground:SetAllPoints(f);f.mrcWindowBackground:SetTexture("Interface\\Buttons\\WHITE8X8")end
    f.mrcWindowBackground:SetVertexColor(c[1],c[2],c[3],1);f:EnableMouse(true)
end
function M:HideToolWindows(except)
    for _,f in pairs({self.premadeFrame,self.premadeGroupsFrame,self.inviteFrame,self.paladinFrame,self.compositionFrame,self.bossSummaryFrame,self.visualPlan and self.visualPlan.frame,self.workspaces and self.workspaces.management and self.workspaces.management.frame,self.launcherMenu})do if f and f~=except then f:Hide()end end
    if self.editorChoice and self.editorChoice~=except then self.editorChoice:Hide()end
end
function M:ShowToolWindow(f,secondary)
    if not secondary then self:HideToolWindows(f)end;self:OpaqueToolWindow(f);if not secondary then self.activeToolFrame=f end
    f:SetFrameStrata("DIALOG");f:SetFrameLevel(secondary and 60 or 20)
    if not f.mrcToolHook then f.mrcToolHook=true;f:HookScript("OnHide",function()
        if M.editorChoice and M.editorChoice.owner==f then M.editorChoice:Hide()end
        if M.activeToolFrame==f then M.activeToolFrame=nil end
    end)end
    f:Show()
end
-- Explicit draft decision. Closing/cancelling preserves the original draft.
function M:EditorGuard(anchor,dirty,save,proceed)
    if not dirty then proceed();return end
    self:EditorChoice(anchor,self:Text("Unsaved draft","Mentetlen vázlat"),{{text=self:Text("Save and continue","Mentés és folytatás"),value="save"},{text=self:Text("Discard changes","Módosítások eldobása"),value="discard"},{text=self:Text("Cancel","Mégse"),value="cancel"}},function(v)if v=="discard"or v=="save"and save()then proceed()end end)
end
local leases=setmetatable({},{__mode="k"})
local function releaseSection(widget)
    local surface=widget.mrcSectionSurface;if not surface then return end;widget.mrcSectionSurface=nil
    local lease=leases[surface];if lease then lease.count=lease.count-1;if lease.count==0 then surface:SetBackdropBorderColor(unpack(lease.color));leases[surface]=nil end end
end
function M:PrepareEditorSections(root)
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui or not gui.RegisterWidgetType then return end
    local kind="MRCEditorSection"
    if not gui:GetWidgetVersion(kind)then gui:RegisterWidgetType(kind,function()
        local w=gui:Create("Label");w.type=kind;local release=w.OnRelease;w.frame:EnableMouse(false)
        w.frame:HookScript("OnShow",function()
            local parent=w.parent;local surface=parent and parent.content and parent.content:GetParent()
            if not surface or not surface.GetBackdropBorderColor then return end
            if w.mrcSectionSurface~=surface then releaseSection(w);local l=leases[surface];if not l then l={count=0,color={surface:GetBackdropBorderColor()}};leases[surface]=l end;l.count=l.count+1;w.mrcSectionSurface=surface end
            surface:SetBackdropBorderColor(gold[1],gold[2],gold[3],1)
        end)
        w.frame:HookScript("OnHide",function()releaseSection(w)end);w.OnRelease=function(widget)releaseSection(widget);if release then release(widget)end end;return w
    end,1)end
    local function decorate(page)
        for _,g in pairs(page.args or {})do if g.type=="group"then
            if g.inline and type(g.name)=="string"and g.name~=""then if g.name:sub(1,10)~="|cffd7b56d"then g.name="|cffd7b56d"..g.name.."|r"end;g.args.sectionBorder={type="description",name=" ",order=-100,width="full",dialogControl=kind}end
            decorate(g)
        end end
    end
    decorate(root)
end

function M:EditorDropdown(parent,x,y,width,changed)
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui then return end
    local w=gui:Create("Dropdown");w:SetLabel("");w:SetWidth(width);w.frame:SetParent(parent);w.frame:ClearAllPoints();w.frame:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
    w:SetCallback("OnValueChanged",function(_,_,value)changed(value)end);w.frame:Show()
    parent:HookScript("OnHide",function()if w.pullout then w.pullout:Close()end end)
    return w
end
