local M=MortoizesRaidCooldowns
local fontSignatures={}
local function fontSignature(font,size,style)
    local kind=type(size)
    if kind~="string"and(kind~="number"or size~=size)then return tostring(font)..":"..size..":"..style end
    local cache=fontSignatures
    if not cache.valid or cache.font~=font or cache.style~=style then
        local fk,sk=type(font),type(style)
        if fk~="nil"and fk~="string"and fk~="number"and fk~="boolean"or sk~="string"and sk~="number"or font~=font or style~=style then return tostring(font)..":"..size..":"..style end
        cache={valid=true,font=font,style=style,sizes={},count=0};fontSignatures=cache
    end
    local signature=cache.sizes[size];if signature then return signature end
    signature=tostring(font)..":"..size..":"..style
    -- One current scalar profile, at most sixteen size strings. No widget,
    -- profile table or unsupported tostring owner is captured by this memo.
    if cache.count<16 then cache.sizes[size]=signature;cache.count=cache.count+1 end
    return signature
end
function M:UpdateCooldownSweep(frame,start,duration,enabled)
    if not CooldownFrame_SetTimer then return end
    if frame.mrcSweepStart==start and frame.mrcSweepDuration==duration and frame.mrcSweepEnabled==enabled then return end
    CooldownFrame_SetTimer(frame,start,duration,enabled)
    frame.mrcSweepStart=start;frame.mrcSweepDuration=duration;frame.mrcSweepEnabled=enabled
end
function M:StyleFrame(frame)
    if frame and not frame.mrcStyled and frame.SetTemplate then frame:SetTemplate("Default");frame.mrcStyled=true end
end
function M:StyleFont(text,size,color)
    if not text or type(text)~="table" and type(text)~="userdata" then return end
    self.styledTexts=self.styledTexts or setmetatable({},{__mode="k"});local registered=self.styledTexts[text];if not registered then self.styledTexts[text]={size=size}elseif registered.size~=size then registered.size=size end
    local E=ElvUI and ElvUI[1];local general=E and E.db and E.db.general or {};local media=E and E.media or {}
    local font=media.normFont or STANDARD_TEXT_FONT;local style=general.fontStyle or "OUTLINE";size=size or general.fontSize or 12
    local signature=fontSignature(font,size,style)
    if text.mrcFont~=signature then
        if text.FontTemplate and E and E.db and E.db.general then text:FontTemplate(font,size,style) elseif font and text.SetFont then text:SetFont(font,size,style) end
        text.mrcFont=signature
    end
    if color then self.styledTexts[text].color=color else color=self.styledTexts[text].color end
    if color and text.SetTextColor then text:SetTextColor(color[1],color[2],color[3]) end
end
function M:StyleButton(button)
    if not button then return end
    if not button.mrcFontObject and button.SetNormalFontObject then button:SetNormalFontObject("GameFontHighlight");button.mrcFontObject=true end
    local E=ElvUI and ElvUI[1];local S=E and E.GetModule and E:GetModule("Skins",true)
    if not button.mrcStyled then
        if S and S.HandleButton and button.HookScript then S:HandleButton(button);button.mrcStyled=true
        elseif button.SetTemplate then button:SetTemplate("Default");button.mrcStyled=true end
    end
    if button.GetFontString then self:StyleFont(button:GetFontString(),nil,{.88,.9,.92});local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];if L and not button.mortoizeFittedLabel then L:FitButton(button)end end
end
function M:StyleActivePanels()
    if InCombatLockdown() then return end
    if GetTime()<(self.nextStyleUpdate or 0) then return end;self.nextStyleUpdate=GetTime()+1
    local engine=ElvUI and ElvUI[1];local general=engine and engine.db and engine.db.general or {};local media=engine and engine.media or {}
    local profile=tostring(media.normFont)..":"..tostring(general.fontSize)..":"..tostring(general.fontStyle)
    if self.editorFontProfile~=profile then self.editorFontProfile=profile;for text,entry in pairs(self.styledTexts or {})do self:StyleFont(text,entry.size)end end
    for _,f in pairs({self.commandFrame,self.personalFrame,self.buffFrame,self.bossFrame,self.compositionFrame,self.bossSummaryFrame}) do if f then
        self:StyleButton(f.handle);self:StyleFont(f.empty);self:StyleFont(f.title,f==self.bossFrame and self:BossPanelSettings().fontSize or nil)
        self:StyleButton(f.header);self:StyleButton(f.close);self:StyleButton(f.more);if f==self.bossFrame then self:StyleButton(f.summary) end
        self:StyleFont(f.compStats)
        self:StyleFont(f.detail);self:StyleFont(f.context,11);self:StyleFont(f.footer,11)
        for _,text in pairs(f.headings or {}) do self:StyleFont(text) end
        for _,b in pairs(f.buttons or {}) do
            if b.RegisterForClicks then self:StyleButton(b) end
            local size=f==self.bossFrame and self:BossPanelSettings().fontSize or nil
            self:StyleFont(b.label,size);self:StyleFont(b.status,size and math.max(9,size-1));self:StyleFont(b.time);self:StyleButton(b.plan)
        end
        for _,row in pairs(f.rows or {}) do
            self:StyleButton(row.icon)
            self:StyleButton(row.targetButton)
            for _,text in pairs(row.text or {}) do self:StyleFont(text) end
            for _,b in pairs(row.players or {}) do self:StyleButton(b);self:StyleFont(b.label);self:StyleFont(b.name);self:StyleFont(b.status) end
        end
    end end
end
function M:CreateReadOnlyWindow(name,title,width,height)
    local f=CreateFrame("Frame",name,UIParent);f:SetSize(width,height);f:SetClampedToScreen(true);f:SetFrameStrata("DIALOG");f:SetMovable(true);self:StyleFrame(f)
    f.header=CreateFrame("Button",nil,f);f.header:SetPoint("TOPLEFT",f,"TOPLEFT",4,-4);f.header:SetPoint("TOPRIGHT",f,"TOPRIGHT",-34,-4);f.header:SetHeight(24);f.header:RegisterForDrag("LeftButton");self:StyleButton(f.header);f.header:SetText(title)
    f.header:SetScript("OnDragStart",function() f:StartMoving() end);f.header:SetScript("OnDragStop",function() f:StopMovingOrSizing() end)
    f.close=CreateFrame("Button",nil,f);f.close:SetPoint("TOPRIGHT",f,"TOPRIGHT",-4,-4);f.close:SetSize(26,24);self:StyleButton(f.close);f.close:SetText("X");f.close:SetScript("OnClick",function() f:Hide() end)
    if name and UISpecialFrames then UISpecialFrames[#UISpecialFrames+1]=name end
    return f
end
