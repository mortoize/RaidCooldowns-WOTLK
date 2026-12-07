local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local _,V=...
local M=MortoizesRaidCooldowns
V.iconNames={[1]="Star",[2]="Circle",[3]="Diamond",[4]="Triangle",[5]="Moon",[6]="Square",[7]="Cross",[8]="Skull",[13]="Warrior",[14]="Paladin",[15]="Hunter",[16]="Rogue",[17]="Priest",[18]="Death Knight",[19]="Shaman",[20]="Mage",[21]="Warlock",[23]="Druid",[25]="Tank",[26]="Ranged DPS",[27]="Melee DPS",[28]="Healer",[29]="Boss"}
function V:CanvasControl()
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui then return end
    local kind="MRCVisualCanvas"
    if not gui:GetWidgetVersion(kind)then gui:RegisterWidgetType(kind,function()
        local f=CreateFrame("Frame",nil,UIParent);local w={type=kind,frame=f};f.obj=w
        local c=CreateFrame("Frame",nil,f);c:SetSize(788,535);V:BindEditor(c)
        local palette=CreateFrame("Frame",nil,f);palette:SetPoint("TOPLEFT",f,"TOPLEFT",0,0);palette:SetSize(788,28);local n=0
        for _,group in ipairs(V.iconGroups)do for _,id in ipairs(group)do local icon=id;local tex=V.iconTextures[icon];if tex then
            local b=CreateFrame("Button",nil,palette);b:SetSize(24,24);b:SetPoint("TOPLEFT",palette,"TOPLEFT",n*27,0);n=n+1;M:StyleButton(b)
            local t=b:CreateTexture(nil,"ARTWORK");t:SetAllPoints();if type(tex)=="table"then t:SetTexture(tex[1]);t:SetTexCoord(tex[2],tex[3],tex[4],tex[5])else t:SetTexture(tex)end
            b:SetScript("OnClick",function()if V:CanEdit()and not V.showShared then V.icon=icon;V.tool="icon";V:RefreshEditor() end end)
            b:SetScript("OnEnter",function()GameTooltip:SetOwner(b,"ANCHOR_TOP");GameTooltip:SetText(V.iconNames[icon]or tostring(icon));GameTooltip:Show()end);b:SetScript("OnLeave",function()GameTooltip:Hide()end)
        end end end
        local function layout()local scale=math.min(1,math.max(.15,f:GetWidth()/788));c:ClearAllPoints();c:SetPoint("TOPLEFT",f,"TOPLEFT",0,-30*scale);c:SetScale(scale);palette:SetScale(scale);w:SetHeight(565*scale+4);V:Render(c,V:SelectedPlan(),true)end
        w.OnAcquire=function()c:Show();V.editorCanvas=c;w:SetWidth(788);layout()end
        w.OnRelease=function()if V.editorCanvas==c then V.editorCanvas=nil end;c:Hide()end
        w.SetText=layout;w.OnWidthSet=layout
        w.SetFontObject=function()end;w.SetColor=function()end;w.SetImage=function()end;w.SetImageSize=function()end
        return gui:RegisterAsWidget(w)
    end,1)end;return kind
end
function V:Options()
    self:Init();local args={};local function refresh()V:RefreshEditor();if M.workspaces and M.workspaces.visual then M:RefreshWorkspace("visual")else M:InstallOptions()end end
    local function exec(key,order,name,fn,disable)args[key]={type="execute",order=order,name=name,func=function()fn();refresh()end,disabled=disable or function()return not V:CanEdit()end}end
    local editable=function()return not V:CanEdit()or V.showShared end
    args.status={type="description",order=0,name=function()local suggestion=V:SuggestedMap();return (V.status or "").."\n"..M:Text("Private drafts are separate from the shared group plan. Room coordinates are illustrative.","A privát vázlat és a megosztott csoportterv külön állapot. A teremkoordináták szemléltetőek.")..(suggestion and "\n"..M:Text("Suggested room: ","Javasolt terem: ")..V.maps[suggestion][1]or "")end}
    args.library={type="select",name=M:Text("Private library","Saját könyvtár"),order=1,values=function()local t={};for uid,p in pairs(V.db.library)do t[uid]=p.name end;return t end,get=function()return V.db.selected end,set=function(_,uid)V.db.selected=uid;V.draft=V:Copy(V.db.library[uid]);V.selection=nil;V.showShared=false;refresh()end,disabled=function()return not V:CanEdit()end}
    exec("new",2,M:Text("New plan","Új terv"),function()V:NewPlan()end)
    exec("save",3,M:Text("Save privately","Mentés sajátként"),function()V:SaveDraft()end,editable)
    exec("copyPlan",4,M:Text("Copy plan","Terv másolása"),function()local p=V:Copy(V:SelectedPlan());local new=V:NewPlan();p.uid=new.uid;p.name=p.name.." copy";V.draft=p end)
    exec("deletePlan",5,M:Text("Delete saved plan","Mentett terv törlése"),function()local p=V:SelectedPlan();V.db.library[p.uid]=nil;V.db.selected=nil;V:NewPlan()end,editable)
    args.shared={type="toggle",name=M:Text("Show shared plan (read only)","Megosztott terv megjelenítése (csak olvasható)"),order=6,disabled=function()return not V.shared end,get=function()return V.showShared end,set=function(_,v)V.showShared=v;V.selection=nil;refresh()end}
    exec("import",7,M:Text("Import existing plans","Korábbi tervek importálása"),function()V:ImportLegacy();V.status=tostring(V.imported)..M:Text(" plans imported"," terv importálva")end)
    args.name={type="input",name=M:Text("Plan name","Terv neve"),order=8,get=function()local p=V:SelectedPlan();return p and p.name or ""end,set=function(_,v)if #v<=160 then V:SelectedPlan().name=v;refresh()end end,disabled=editable}
    args.maps={type="group",inline=true,name=M:Text("Room","Terem"),order=9,args={}}
    for i,group in ipairs(V.catalogGroups)do local g=group;args.maps.args["g"..i]={type="select",name=g[1],order=i,values=function()local t={};for j=2,#g do local id=g[j];if V.maps[id]then t[id]=V.maps[id][1]end end;return t end,get=function()local id=V:SelectedPlan().background;for j=2,#g do if g[j]==id then return id end end end,set=function(_,id)V:SelectedPlan().background=id;refresh()end,disabled=editable}end
    exec("suggestion",10,M:Text("Use suggested room","Javasolt terem használata"),function()local id=V:SuggestedMap();if id then V:SelectedPlan().background=id end end,function()return editable()or not V:SuggestedMap()end)
    args.tool={type="select",order=11,name=M:Text("Tool","Eszköz"),values={select="Select / move",icon="Icon",text="Text",line="Line",arrow="Arrow",circle="Circle",disc="Disc",rect="Rectangle",path="Freehand",image="Image"},get=function()return V.tool or "select"end,set=function(_,v)V.tool=v end,disabled=editable}
    args.icon={type="select",order=12,name=function() return __m("Icon") end,values=V.iconNames,get=function()return V.icon or 25 end,set=function(_,v)V.icon=v;local o=V:SelectedObject();if o and o.kind=="icon"then o.icon=v;refresh()end end,disabled=editable}
    args.text={type="input",order=13,name=function() return __m("Text") end,get=function()local o=V:SelectedObject();return o and o.text or V.text or "Text"end,set=function(_,v)if #v<=1024 then V.text=v;local o=V:SelectedObject();if o then o.text=v end;refresh()end end,disabled=editable}
    args.image={type="input",order=14,name=function() return __m("Image (Interface path)") end,get=function()return V.imagePath or ""end,set=function(_,v)if v:match("^Interface[\\/]")and #v<=512 then V.imagePath=v;local o=V:SelectedObject();if o and o.kind=="image"then o.path=v end;refresh()end end,disabled=editable}
    args.size={type="range",order=15,name=M:Text("Size","Méret"),min=1,max=160,step=1,get=function()local o=V:SelectedObject();return o and o.size or V.brushSize or 28 end,set=function(_,v)V.brushSize=v;local o=V:SelectedObject();if o then o.size=v end;refresh()end,disabled=editable}
    local colorNames={};for i,c in ipairs(V.colors)do colorNames[i]=string.format("|cff%02x%02x%02x",c[1]*255,c[2]*255,c[3]*255)..i.."|r"end
    args.color={type="select",order=16,name=M:Text("Color","Szín"),values=colorNames,get=function()local o=V:SelectedObject();return o and o.color or V.color or 11 end,set=function(_,v)V.color=v;local o=V:SelectedObject();if o then o.color=v end;refresh()end,disabled=editable}
    args.object={type="select",name=M:Text("Selected object","Kijelölt objektum"),order=16.5,values=function()local t={};for i,o in ipairs(V:SelectedPlan().objects)do t[i]=i..". "..o.kind..(o.text and " "..o.text or "")end;return t end,get=function()return V.selection end,set=function(_,i)V.selection=i;refresh()end,disabled=editable}
    args.radius={type="range",name=M:Text("Circle diameter","Kör átmérője"),order=16.6,min=4,max=600,step=1,hidden=function()local o=V:SelectedObject();return not o or o.kind~="circle"and o.kind~="disc"end,get=function()local o=V:SelectedObject();return o and o.radius or 80 end,set=function(_,v)local o=V:SelectedObject();if o then o.radius=v;refresh()end end,disabled=editable}
    args.alpha={type="range",name=M:Text("Opacity","Átlátszatlanság"),order=16.7,min=0,max=1,step=.05,hidden=function()local o=V:SelectedObject();return not o or o.kind~="image"and o.kind~="disc"end,get=function()local o=V:SelectedObject();return o and o.alpha or 1 end,set=function(_,v)local o=V:SelectedObject();if o then o.alpha=v;refresh()end end,disabled=editable}
    exec("copyObject",17,M:Text("Copy selected","Kijelölt másolása"),function()local o=V:SelectedObject();local p=V:SelectedPlan();if o and #p.objects<256 then o=V:Copy(o);o.x=o.x+12;o.y=o.y+12;if o.x2 then o.x2=o.x2+12 end;if o.y2 then o.y2=o.y2+12 end;for _,pt in ipairs(o.points or {})do pt[1]=pt[1]+12;pt[2]=pt[2]+12 end;p.objects[#p.objects+1]=o;V.selection=#p.objects end end,editable)
    exec("removeObject",18,M:Text("Remove selected","Kijelölt törlése"),function()if V.selection then table.remove(V:SelectedPlan().objects,V.selection);V.selection=nil end end,editable)
    args.canvas={type="description",name=" ",order=19,width="full",dialogControl=self:CanvasControl()}
    exec("viewer",20,M:Text("Open raid view","Raidnézet megnyitása"),function()V:ShowViewer()end,function()return false end)
    exec("publish",21,M:Text("Publish to group","Megosztás a csoporttal"),function()V:Publish()end,function()return not V:CanPublish()end)
    exec("request",22,M:Text("Request group plan","Csoportterv lekérése"),function()V:Request()end,function()return not M:GroupChannel()end)
    exec("mover",23,M:Text("ElvUI mover","ElvUI mozgató"),function()M:MovePanel("visual")end)
    exec("center",24,M:Text("Center horizontally","Vízszintesen középre"),function()V:ShowViewer();M:CenterPanel("visual")end)
    args.delivery={type="description",order=25,name=function()return V:DeliveryStatus()end}
    return {type="group",name=function() return __m("Visual Plan") end,order=3.06,args=args}
end
function V:SelectedObject()local p=self:SelectedPlan();return p and p.objects[self.selection or 0]end
