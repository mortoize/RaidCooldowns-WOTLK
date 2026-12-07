local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local colors={available="|cff86ce9b",partial="|cffd7b56d",missing="|cffe19292",unknown="|cff76b8e7"}
local kinds={"Combat Res","Buff","Debuff","Utility","Crowd Control","Cooldowns & abilities"}
local signs={available="+",partial="~",missing="-",unknown="?"}
local borders={available={0.25,0.72,0.4},partial={0.84,0.71,0.43},missing={1,0.2,0.2},unknown={0.46,0.72,0.91}}
function M:StyleCompositionStatus(frame,state,icon)
    if not frame then return end
    if state then frame.mrcCompStatus=state end;state=frame.mrcCompStatus
    local color=borders[state];if not color then return end
    local E=ElvUI and ElvUI[1];local base=E and E.media and E.media.backdropcolor or {0.06,0.06,0.06}
    if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(color[1],color[2],color[3],1) end
    if frame.SetBackdropColor then
        if state=="missing" then frame:SetBackdropColor(math.max(0.13,(base[1] or 0.06)),(base[2] or 0.06)*0.35,(base[3] or 0.06)*0.35,1)
        else frame:SetBackdropColor(base[1] or 0.06,base[2] or 0.06,base[3] or 0.06,1) end
    end
    if icon and icon.SetDesaturated then icon:SetDesaturated(state=="missing") end
    if icon and icon.SetAlpha then icon:SetAlpha(state=="missing" and 0.55 or state=="unknown" and 0.75 or 1) end
end
local function fontSize() local E=ElvUI and ElvUI[1];return E and E.db and E.db.general and E.db.general.fontSize or 12 end
function M:CompositionIcon(row)
    local family=tostring(row.id):match("^ability:(.+)$")
    local id=family and self.abilities[family].cast or row.sources[1] and row.sources[1].id
    return id and select(3,GetSpellInfo(id)) or "Interface\\Icons\\INV_Misc_QuestionMark"
end
function M:CompositionCardText(row)
    local name=row.name=="Physical Damage Reduction proc" and "Physical DR proc" or row.name:gsub("^CC %- ","")
    if self.compSelected==row.id then name="|cffd7b56d"..name.."|r" end
    return colors[row.status]..signs[row.status].." "..(row.status~="missing" and "|r" or "")..name.."|r "..colors[row.status].."["..(row.status=="unknown" and "?" or #row.providers).."]|r"
end
function M:CompositionCounts(model)
    local counts={available=0,partial=0,missing=0,unknown=0}
    for _,row in ipairs(model.effects) do counts[row.status]=counts[row.status]+1 end
    return counts
end
function M:CompositionRows(model)
    local out={};local query=(self.compQuery or ""):lower()
    for _,list in ipairs({model.effects,model.cooldowns}) do
        for _,row in ipairs(list) do
            if (row.kind~="Cooldowns & abilities" or self:CompositionSettings().showCooldowns) and (query=="" or (row.name.." "..self:CompositionDetail(row)):lower():find(query,1,true)) then out[#out+1]=row end
        end
    end
    return out
end
function M:CompositionCardControl()
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui then return nil end
    local kind="MRCCompositionCard"
    if (gui:GetWidgetVersion(kind) or 0)<3 then gui:RegisterWidgetType(kind,function()
        local w=gui:Create("InteractiveLabel");w.type=kind
        local function layout(self)
            if self.mrcLayout then return end;self.mrcLayout=true
            M:StyleFrame(self.frame);M:StyleFont(self.label)
            local height=math.max(24,fontSize()+8)
            self.image:ClearAllPoints();self.image:SetPoint("LEFT",self.frame,"LEFT",4,0)
            self.label:ClearAllPoints();self.label:SetPoint("TOPLEFT",self.frame,"TOPLEFT",26,-3)
            self.label:SetPoint("BOTTOMRIGHT",self.frame,"BOTTOMRIGHT",-4,3);self.label:SetJustifyH("LEFT");self.label:SetJustifyV("MIDDLE");if self.label.SetWordWrap then self.label:SetWordWrap(false) end
            self.frame:SetHeight(height);self.frame.height=height;self.mrcLayout=nil
        end
        for _,method in ipairs({"SetText","SetImage","SetImageSize"}) do local original=w[method];w[method]=function(self,...) original(self,...);layout(self) end end
        w.SetLabel=function(self,text) self:SetText(text)
            for state,prefix in pairs(colors) do if type(text)=="string" and text:sub(1,#prefix)==prefix then M:StyleCompositionStatus(self.frame,state,self.image);break end end
        end
        w.OnWidthSet=layout
        w.frame:HookScript("OnEnter",function() M:StyleCompositionStatus(w.frame,nil,w.image) end)
        w.frame:HookScript("OnLeave",function() M:StyleCompositionStatus(w.frame,nil,w.image) end)
        local acquire=w.OnAcquire;w.OnAcquire=function(self) acquire(self);self.label.mrcFont=nil;layout(self) end
        return w
    end,3) end
    return kind
end
function M:RefreshCompositionOptions()
    local E=ElvUI and ElvUI[1];local root=E and E.Options and E.Options.args.mortoizesRaidCooldowns
    if root then root.args.composition=self:CompositionOptions();self:LocalizeOptions(root.args.composition) end
    self:UpdateCompositionPanel(true);self:RefreshUI(true)
end
function M:CompositionOptions()
    return {type="group",name=function() return __m("Raid Composition") end,order=3.04,args={
        open={type="execute",name=self:Text("Open separate window","Külön ablak megnyitása"),order=1,func=function()M.compositionContext=nil;M:CompositionSettings().enabled=true;M:UpdateCompositionPanel(true)end},
        scale={type="range",name=self:Text("Scale","Méretarány"),min=.5,max=1.5,step=.05,order=2,get=function()return M:CompositionSettings().scale end,set=function(_,v)M:CompositionSettings().scale=v;M:UpdateCompositionPanel(true)end},
        move={type="execute",name=self:Text("ElvUI mover","ElvUI mozgató"),order=3,func=function()M:MovePanel("composition")end},
        info={type="description",name=self:Text("Composition is shown in its own window. Minimap bindings are in Raid tools.","A Composition saját ablakban jelenik meg. A minimap kötések a Raid tools oldalon vannak."),order=4}}}
end
function M:CreateCompositionTile(parent)
    local b=CreateFrame("Button",nil,parent);self:StyleButton(b)
    b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("LEFT",b,"LEFT",3,0);b.icon:SetSize(18,18);b.icon:SetTexCoord(0.08,0.92,0.08,0.92)
    b.label=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");b.label:SetPoint("TOPLEFT",b,"TOPLEFT",25,-3);b.label:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-3,3);b.label:SetJustifyH("LEFT");b.label:SetJustifyV("MIDDLE");if b.label.SetWordWrap then b.label:SetWordWrap(false) end;self:StyleFont(b.label)
    b:SetScript("OnClick",function(button) M.compSelected=M.compSelected~=button.row.id and button.row.id or nil;M:UpdateCompositionPanel(true) end)
    b:SetScript("OnEnter",function(button) if GameTooltip then GameTooltip:SetOwner(button,"ANCHOR_RIGHT");GameTooltip:SetText(button.row.name);GameTooltip:AddLine(M:CompositionDetail(button.row),1,1,1,true);GameTooltip:Show() end end)
    b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    b:HookScript("OnEnter",function() M:StyleCompositionStatus(b,nil,b.icon) end)
    b:HookScript("OnLeave",function() M:StyleCompositionStatus(b,nil,b.icon) end)
    return b
end
function M:UpdateCompositionPanel(force)
    self:UpdateCompositionMinimap()
    local d=self:CompositionSettings();local f=self.compositionFrame
    if not d.enabled or not self.db.enabled then if f then f:Hide() end;return end
    if self.compDragging then return end
    if not force and GetTime()<(self.compNextRefresh or 0) then return end;self.compNextRefresh=GetTime()+2
    if not f then
        f=self:CreateReadOnlyWindow("MRC_Composition","MRC - Raid composition",720,520);self.compositionFrame=f;f.buttons={};f.headings={}
        f.close:SetScript("OnClick",function() M:CompositionSettings().enabled=false;f:Hide() end)
        f.compStats=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.compStats:SetPoint("TOPLEFT",f,"TOPLEFT",12,-36);f.compStats:SetWidth(690);f.compStats:SetJustifyH("LEFT");self:StyleFont(f.compStats)
        f.detail=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.detail:SetPoint("TOPLEFT",f,"TOPLEFT",12,-58);f.detail:SetWidth(690);f.detail:SetHeight(36);f.detail:SetJustifyH("LEFT");f.detail:SetJustifyV("TOP");self:StyleFont(f.detail)
        f.search=M:RuntimeInput(f,360,22);f.search:SetPoint("TOPLEFT",f,"TOPLEFT",12,-58);f.search:SetText(M.compQuery or "")
        f.search:SetScript("OnTextChanged",function(box,user)if user then M.compQuery=box:GetText();M:UpdateCompositionPanel(true)end end)
        f.live=CreateFrame("Button",nil,f);f.live:SetSize(140,22);f.live:SetPoint("TOPRIGHT",f,"TOPRIGHT",-14,-58);M:StyleButton(f.live);f.live:SetText(M:Text("Live composition","Élő Composition"));f.live:SetScript("OnClick",function()M.compositionContext=nil;M:UpdateCompositionPanel(true)end)
        f.detail:ClearAllPoints();f.detail:SetPoint("TOPLEFT",f,"TOPLEFT",12,-86)
        f.scroll=CreateFrame("ScrollFrame","MRC_CompositionScroll",f,"UIPanelScrollFrameTemplate");f.scroll:SetPoint("TOPLEFT",f,"TOPLEFT",10,-158);f.scroll:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-30,64)
        f.canvas=CreateFrame("Frame",nil,f.scroll);f.canvas:SetWidth(680);f.canvas:SetHeight(1);f.scroll:SetScrollChild(f.canvas)
        local E=ElvUI and ElvUI[1];local S=E and E.GetModule and E:GetModule("Skins",true);local bar=f.scroll.ScrollBar or _G.MRC_CompositionScrollScrollBar
        if S and S.HandleScrollBar and bar then S:HandleScrollBar(bar) end
        f.footer=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.footer:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",12,5);f.footer:SetWidth(690);f.footer:SetJustifyH("LEFT");self:StyleFont(f.footer,11)
        f.more=CreateFrame("Button",nil,f);f.more:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",10,24);f.more:SetSize(700,20);self:StyleButton(f.more)
        f.more:SetScript("OnClick",function() d.showCooldowns=not d.showCooldowns;M:UpdateCompositionPanel(true) end)
        f.header:SetScript("OnDragStart",function() M.compDragging=true;f:StartMoving() end)
        f.header:SetScript("OnDragStop",function() f:StopMovingOrSizing();M.compDragging=nil;local p,_,rp,x,y=f:GetPoint();d.point=p;d.relativePoint=rp;d.x=x;d.y=y end)
        f:SetScript("OnHide",function() f:StopMovingOrSizing();M.compDragging=nil;if M.db.enabled then d.enabled=false end end)
    end
    local screenWidth=UIParent.GetWidth and UIParent:GetWidth() or 1920;if screenWidth<1 then screenWidth=1920 end
    local scale=math.min(d.scale,(screenWidth-20)/720);f:SetScale(scale)
    if not f.mover then f:ClearAllPoints();f:SetPoint(d.point or "CENTER",UIParent,d.relativePoint or "CENTER",d.x,d.y);if self.RegisterPanelPosition then self:RegisterPanelPosition(f,"composition") end end
    if self.SyncPanelMoverSize then self:SyncPanelMoverSize(f) end
    local model=self:BuildComposition(self.compositionContext);local rows=self:CompositionRows(model);local counts=self:CompositionCounts(model);local labels={}
    for _,state in ipairs({"available","partial","missing","unknown"}) do labels[#labels+1]=colors[state]..self:CompositionStateLabel(state)..": "..counts[state].."|r" end
    f.compStats:SetText(table.concat(labels,"   |   "));f.header:SetText(self.title..__m(" - Raid Composition")..(model.planned and " [PREMADE: "..(model.label or "").."]" or model.sample and " [TEST]" or ""))
    local selected;for _,row in ipairs(rows) do if row.id==self.compSelected then selected=row end end;
    if selected then f.detail:Show() else f.detail:Hide() end
    f.detail:SetText(selected and __m("|cffd7b56d")..selected.name..__m("|r\n")..self:CompositionDetail(selected,2) or self:Text("No matching effects.","Nincs megfelelő hatás."))
    local detailHeight=selected and math.min(96,math.max(fontSize()*2,f.detail:GetStringHeight())) or 0;f.detail:SetHeight(math.max(1,detailHeight))
    local top=selected and 92+detailHeight or 88
    f.scroll:ClearAllPoints();f.scroll:SetPoint("TOPLEFT",f,"TOPLEFT",10,-top);f.scroll:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-28,48)
    local columns=fontSize()>15 and 3 or 5;local cell=680/columns;local height=math.max(24,fontSize()+8);local y,index,heading=0,0,0
    for _,kind in ipairs(kinds) do local group={};for _,row in ipairs(rows) do if row.kind==kind then group[#group+1]=row end end
        if #group>0 then
            heading=heading+1;local label=f.headings[heading]
            if not label then label=f.canvas:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");f.headings[heading]=label;self:StyleFont(label) end
            label:ClearAllPoints();label:SetPoint("TOPLEFT",f.canvas,"TOPLEFT",0,-y);label:SetText(__m("|cffd7b56d")..kind.." ("..#group..__m(")|r"));label:Show();y=y+18
            for i,row in ipairs(group) do index=index+1;local b=f.buttons[index]
                if not b then b=self:CreateCompositionTile(f.canvas);f.buttons[index]=b end
                b.row=row;b:ClearAllPoints();b:SetPoint("TOPLEFT",f.canvas,"TOPLEFT",((i-1)%columns)*cell,-y-math.floor((i-1)/columns)*(height+2));b:SetSize(cell-4,height)
                b.icon:SetTexture(self:CompositionIcon(row));b.label:SetText(self:CompositionCardText(row));self:StyleCompositionStatus(b,row.status,b.icon);b:Show()
            end
            y=y+math.ceil(#group/columns)*(height+2)+4
        end
    end
    for i=index+1,#f.buttons do f.buttons[i]:Hide() end;for i=heading+1,#f.headings do f.headings[i]:Hide() end
    local extra=0;for _,row in ipairs(model.cooldowns) do if row.kind=="Cooldowns & abilities" then extra=extra+1 end end
    f.canvas:SetHeight(math.max(1,y));f.more:SetText((d.showCooldowns and "- " or "+ ")..__m("Cooldowns & abilities (")..extra..")")
    f.footer:SetText((model.planned and self:Text("PREMADE: offline members included; cooldowns unconfirmed. ","PREMADE: offline tagokkal; CD nem igazolt. ") or "")..self:Text("Green: available | Red [0]: missing | Gold: weaker | Blue [?]: unknown | Composition capability.","Zöld: megvan | Piros [0]: hiányzik | Arany: gyengébb | Kék [?]: ismeretlen | Compképesség."))
    local screenHeight=UIParent.GetHeight and UIParent:GetHeight() or 1080;if screenHeight<1 then screenHeight=1080 end
    f:SetHeight(math.min(math.max(240,y+top+52),math.min(620,screenHeight/scale-60)));self:ShowToolWindow(f,self.compositionContext and self.compositionContext.premade and self.premadeFrame and self.premadeFrame:IsShown())
end
