local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local function toolIcon(key)return "Interface\\AddOns\\Mortoizes_RaidCooldowns\\Media\\Tools\\"..key..".tga"end
function M:ToggleRaidToolsPanel(key)
    local map={paladins=self.paladinFrame,premade=self.premadeFrame,invites=self.inviteFrame}
    local f=map[key];if f and f:IsShown()then f:Hide();if key=="paladins"then self.pendingPaladinWindow=nil elseif self.pendingManagementPage==key then self.pendingManagementPage=nil end;return true end
    if key=="paladins"then if self.pendingPaladinWindow then self.pendingPaladinWindow=nil;return true end;return self:OpenPaladinWindow()end
    if self.pendingManagementPage==key then self.pendingManagementPage=nil;return true end
    return self:OpenManagement(key)
end
function M:ToggleRaidToolsOptions()
    if self.pendingOptionsPage=="tools"then self.pendingOptionsPage=nil;return true end
    local E=ElvUI and ElvUI[1];local dialog=E and E.Libs and E.Libs.AceConfigDialog
    if dialog and dialog.GetStatusTable and dialog.OpenFrames and dialog.OpenFrames.ElvUI then
        local root=dialog:GetStatusTable("ElvUI");local page=dialog:GetStatusTable("ElvUI",{"mortoizesRaidCooldowns"});local selected=root.groups and root.groups.selected
        if selected and selected:find("mortoizesRaidCooldowns",1,true)and page.groups and page.groups.selected=="tools"then dialog:Close("ElvUI");return true end
    end
    return self:OpenOptions("tools")
end
function M:ToolButton(parent,x,width,label,icon,tip,click)
    local b=CreateFrame("Button",nil,parent);b:SetPoint("LEFT",parent,"LEFT",x,0);b:SetSize(width,24);self:StyleButton(b);self:ClearPanelBackdrop(b);b:RegisterForClicks("LeftButtonUp","RightButtonUp","MiddleButtonUp")
    if icon then b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("CENTER");b.icon:SetSize(20,20);b.icon:SetTexture(icon) else b:SetText(label) end
    b:SetScript("OnClick",function(_,mouse)click(mouse)end)
    b:SetScript("OnEnter",function()GameTooltip:SetOwner(b,"ANCHOR_BOTTOM");GameTooltip:SetText(type(tip)=="function" and tip() or tip);GameTooltip:Show()end);b:SetScript("OnLeave",function()GameTooltip:Hide()end)
    return b
end
function M:UpdateRaidToolsUI()
    local E=ElvUI and ElvUI[1]
    -- The fork loads its frame API, skins and profile movers at PLAYER_LOGIN.
    if E and E.CreateMover and not E.initialized then self.pendingRaidToolsUI=true;return end
    self.pendingRaidToolsUI=nil
    local d=self:RaidToolsSettings();local f=self.raidToolsFrame
    if not f and self.db.enabled and d.enabled then
        f=CreateFrame("Frame","MRC_RaidTools",UIParent);self.raidToolsFrame=f;self.toolsFrame=f;f:SetSize(838,30);f:SetPoint(d.point or "TOP",UIParent,d.relativePoint or "TOP",d.x or 0,d.y or -6);self:ClearPanelBackdrop(f);f.background=f:CreateTexture(nil,"BACKGROUND");f.background:SetAllPoints();f.background:SetTexture("Interface\\Buttons\\WHITE8X8");f:SetFrameStrata("DIALOG");f:SetMovable(true);f:SetClampedToScreen(true)
        f.groups={};for i,width in ipairs({240,264,208})do local g=CreateFrame("Frame",nil,f);g:SetSize(width,24);f.groups[i]=g end -- Borderless compact toolbar; no hidden caption masks.
        local marks,timers,windows=f.groups[1],f.groups[2],f.groups[3];f.windowButtons={}
        for i=1,8 do local index=i;self:ToolButton(marks,3+(i-1)*25,24,nil,"Interface\\TargetingFrame\\UI-RaidTargetingIcon_"..i,"Raid target "..i,function()if M:CanUseRaidMarks() and UnitGUID("target") then SetRaidTarget("target",index)end end)end
        self:ToolButton(marks,204,36,nil,toolIcon("clear"),self:Text("Clear all raid marks","Összes raidjelölés törlése"),function()
            if not M:CanUseRaidMarks() then return end
            for i=1,8 do SetRaidTarget("player",i) end;SetRaidTarget("player",0)
        end)
        self:ToolButton(timers,0,40,nil,toolIcon("ready"),"Ready check",function()if M:CanUseRaidTools() then DoReadyCheck() end end)
        self:ToolButton(timers,42,36,nil,toolIcon("pull"),function()local s=M:RaidToolsSettings();return "Pull\nLeft: "..s.pullLeft.."s\nRight: "..s.pullRight.."s\nMiddle: "..s.pullMiddle.."s\n0 = Pull now"end,function(mouse)local key=({LeftButton="pullLeft",RightButton="pullRight",MiddleButton="pullMiddle"})[mouse];if key then M:StartToolPull(M:RaidToolsSettings()[key]) end end)
        self:ToolButton(timers,80,22,nil,toolIcon("stopPull"),self:Text("Stop Pull","Pull leállítása"),function()M:StopToolTimer("pull")end)
        self:ToolButton(timers,150,44,nil,toolIcon("break"),function()return M:Text("Break","Szünet")..": "..M:RaidToolsSettings().breakMinutes.." min"end,function()M:StartToolBreak(M:RaidToolsSettings().breakMinutes)end)
        self:ToolButton(timers,196,22,nil,toolIcon("stopBreak"),self:Text("Stop break","Szünet leállítása"),function()M:StopToolTimer("break")end)
        f.windowButtons.buffs=self:ToolButton(windows,0,24,nil,toolIcon("buffs"),"Buff Watch",function()M:ToggleReadyBuffs()end)
        f.windowButtons.composition=self:ToolButton(windows,26,24,nil,toolIcon("composition"),"Raid Composition",function()M:ToggleComposition()end)
        f.windowButtons.visual=self:ToolButton(windows,52,24,nil,toolIcon("visual"),"Visual Plan",function()M:ToggleVisualPlan()end)
        f.windowButtons.paladins=self:ToolButton(windows,78,24,nil,toolIcon("paladins"),"PallyPower",function()M:ToggleRaidToolsPanel("paladins")end)
        f.premadeButton=self:ToolButton(windows,104,24,nil,toolIcon("premade"),"Premade / Raid planner (GRM)",function()M:ToggleRaidToolsPanel("premade")end)
        f.inviteButton=self:ToolButton(windows,130,24,nil,toolIcon("invites"),"AutoInvite",function()M:ToggleRaidToolsPanel("invites")end)
        f.windowButtons.options=self:ToolButton(windows,156,24,nil,toolIcon("settings"),self:Text("Settings","Beállítások"),function()M:ToggleRaidToolsOptions()end)
        f.header=self:ToolButton(windows,182,24,nil,toolIcon("mover"),self:Text("Click: settings; drag / right: ElvUI mover","Kattintás: beállítások; húzás / jobb: ElvUI mozgató"),function(mouse)if mouse=="RightButton"then M:MovePanel("tools")else M:ToggleRaidToolsOptions()end end);f.header:RegisterForDrag("LeftButton")
        f.clocks={};for i,x in ipairs({104,220}) do local t=timers:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");t:SetPoint("LEFT",timers,"LEFT",x,0);t:SetWidth(44);self:StyleFont(t,11,{.88,.9,.92});f.clocks[i]=t end
        self:RegisterPanelPosition(f,"tools");self:CreateReadyBuffFrame()
    end
    if not f then return end
    local c=E and E.media and E.media.backdropcolor or {.06,.07,.08};f.background:SetTexture(c[1],c[2],c[3],.94)
    self:LayoutRaidTools(f,d.rows);f:SetScale(d.scale);self:SyncPanelMoverSize(f);if self.db.enabled and d.enabled then f:Show() else f:Hide() end
    if self.readyBuffFrame then self.readyBuffFrame:ClearAllPoints();self.readyBuffFrame:SetPoint("TOP",f,"BOTTOM",0,-d.gap);self.readyBuffFrame:SetScale(d.scale);self:UpdateReadyBuffVisibility() end
end
function M:UpdateToolClocks(now)
    for i,kind in ipairs({"pull","break"}) do local t=self.toolTimers and self.toolTimers[kind];local n=t and math.max(0,math.ceil(t.due-now));local text=n and string.format("%02d:%02d",math.floor(n/60),n%60) or "--:--";local label=self.raidToolsFrame.clocks[i];if label.mrcText~=text then label.mrcText=text;label:SetText(text)end end
end
function M:RaidToolsOptions()
    local args={}
    local function toggle(key,order,en,hu)args[key]={type="toggle",name=self:Text(en,hu),order=order,get=function()return M:RaidToolsSettings()[key]end,set=function(_,v)M:RaidToolsSettings()[key]=v;M:UpdateRaidToolsUI()end}end
    local function range(key,order,name,min,max,step)args[key]={type="range",name=name,order=order,min=min,max=max,step=step,bigStep=step,get=function()return M:RaidToolsSettings()[key]end,set=function(_,v)M:RaidToolsSettings()[key]=v;M:UpdateRaidToolsUI()end}end
    toggle("enabled",1,"Show raid tools","Eszközsor megjelenítése");range("scale",2,self:Text("Scale","Méretarány"),.5,1.5,.05)
    range("rows",2.5,self:Text("Toolbar rows","Eszközsor sorainak száma"),1,3,1)
    args.move={type="execute",name=self:Text("ElvUI mover","ElvUI mozgató"),order=3,func=function()M:MovePanel("tools")end};args.center={type="execute",name=self:Text("Center horizontally","Vízszintesen középre"),order=4,func=function()M:CenterPanel("tools")end}
    args.pull={type="header",name=function() return __m("Pull") end,order=5}
    range("pullLeft",6,self:Text("Left: seconds","Bal: másodperc"),0,120,1);range("pullRight",7,self:Text("Right: seconds","Jobb: másodperc"),0,120,1);range("pullMiddle",8,self:Text("Middle: seconds","Középső: másodperc"),0,120,1)
    args.note={type="description",order=9,name=self:Text("0 = Pull now, 1-2 = short pull for addon users. 3-120 uses native DBM. Stop is a separate button. Native DBM rights and restrictions apply.","0 = Pull now, 1-2 = rövid pull az addon használóinak. 3-120 natív DBM. Külön Stop gomb. A natív DBM jogosultságai és korlátai érvényesek.")}
    range("breakMinutes",10,self:Text("Break: minutes","Szünet: perc"),1,60,1);range("countdown",11,self:Text("Short pull countdown","Rövid pull visszaszámlálás"),0,5,1);range("finalSound",12,self:Text("Short pull final sound (0: silent)","Rövid pull végső hang (0: néma)"),0,3,1)
    toggle("chat",13,"Short pull / Pull now chat","Rövid pull / Pull now chat")
    local sections={layout={type="group",inline=true,name=self:Text("Layout","Elrendezés"),order=1,args={}},pull={type="group",inline=true,name=function() return __m("Pull") end,order=2,args={}},pause={type="group",inline=true,name=self:Text("Break","Szünet"),order=3,args={}}}
    for _,key in ipairs({"enabled","scale","rows","move","center"})do sections.layout.args[key]=args[key]end
    for _,key in ipairs({"pullLeft","pullRight","pullMiddle","countdown","finalSound","chat","note"})do sections.pull.args[key]=args[key]end
    sections.pause.args.breakMinutes=args.breakMinutes
    return {type="group",name=function() return __m("Raid Tools") end,order=3.05,args=sections}
end

function M:LayoutRaidTools(f,rows)
    rows=math.max(1,math.min(3,math.floor(tonumber(rows)or 2)))
    local width=rows==1 and 730 or rows==2 and 516 or 270
    if f.mrcRows==rows and f:GetWidth()==width and f:GetHeight()==rows*28+2 then return end;f.mrcRows=rows
    f:SetSize(width,rows*28+2)
    local positions=rows==1 and{{3,-3},{249,-3},{519,-3}}or rows==2 and{{3,-3},{249,-3},{(width-208)/2,-31}}or{{(width-240)/2,-3},{(width-264)/2,-31},{(width-208)/2,-59}}
    for i,g in ipairs(f.groups)do g:ClearAllPoints();g:SetPoint("TOPLEFT",f,"TOPLEFT",positions[i][1],positions[i][2])end
end


function M:BuffWatchOptions()
    local function changed()if M.readyBuffFrame then M:LayoutReadyBuffs();M:UpdateReadyBuffVisibility()end;M:UpdateRaidToolsUI()end
    local args={}
    for i,key in ipairs({"autoReady","closeCombat"})do local k=key;args[k]={type="toggle",name=key=="autoReady"and M:Text("Open on Ready Check","Megnyitás Ready Checkkor")or M:Text("Close automatic panel in combat","Automatikus panel zárása harckezdetkor"),disabled=key=="autoReady",order=i,get=function()return M:RaidToolsSettings()[k]end,set=function(_,v)M:RaidToolsSettings()[k]=v;changed()end}end
    args.watchColumns={type="select",name=M:Text("Tables","Táblák"),order=3,values={[1]="1",[2]="2"},get=function()return M:RaidToolsSettings().watchColumns or 1 end,set=function(_,v)M:RaidToolsSettings().watchColumns=v;changed()end}
    args.gap={type="range",name=M:Text("Gap below toolbar","Térköz az eszközsor alatt"),min=0,max=20,step=1,order=4,get=function()return M:RaidToolsSettings().gap end,set=function(_,v)M:RaidToolsSettings().gap=v;changed()end}
    args.note={type="description",order=5,name=M:Text("Ready Check and manual button only; Pull never opens this panel. Shares the Raid Tools mover.","Ready Checkre vagy kézzel nyílik; Pullra soha. A Raid Tools mozgatóját követi.")}
    return {type="group",name=function() return __m("Buff Watch") end,order=3.06,args={watch={type="group",inline=true,name=function() return __m("Buff Watch") end,order=1,args=args}}}
end
