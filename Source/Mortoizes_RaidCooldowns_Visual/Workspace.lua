local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local _,V=...
local M=MortoizesRaidCooldowns
local function sorted(t)local a={};for k in pairs(t)do a[#a+1]=k end;table.sort(a);return a end
function V:DraftDirty()
    if not self.draft then return false end
    local saved=self.db.library[self.draft.uid];if not saved then return true end
    local a=self:Encode(self.draft);local b=self:Encode(saved);return a~=b
end
function V:LoadPrivatePlan(uid)
    local p=self.db.library[uid];if not p or not self:CanEdit()then return false end
    self.draft=self:Copy(p);self.db.selected=uid;self.showShared=false;self.selection=nil;self:RefreshEditor();M:RefreshWorkspace("visual");return true
end
function V:RoomBrowser()
    if self.roomBrowser then return self.roomBrowser end
    local root={raid={},dungeon={}}
    for id,c in pairs(self.chambers)do
        local kind=c.category=="dungeon"and "dungeon"or "raid";local instances=root[kind]
        instances[c.instance]=instances[c.instance]or {};local bosses=instances[c.instance]
        bosses[c.boss]=bosses[c.boss]or {};bosses[c.boss][#bosses[c.boss]+1]=id
    end
    for _,instances in pairs(root)do for _,bosses in pairs(instances)do for _,ids in pairs(bosses)do table.sort(ids,function(a,b)local x,y=self.chambers[a],self.chambers[b];if(x.camera=="overhead")~=(y.camera=="overhead")then return x.camera=="overhead"end;return a<b end)end end end
    self.roomBrowser=root;return root
end
function V:RoomPage(instance,boss,ids)
    local key=instance..":"..boss;self.browserViews=self.browserViews or {};local selected=self.browserViews[key]or ids[1]
    local function changed()M:RefreshWorkspace("visual")end
    local args={
        context={type="description",name=instance.." / "..boss,order=0},
        view={type="select",name=M:Text("Room / view","Terem / nézet"),order=1,values=function()local v={};for _,id in ipairs(ids)do local c=V.chambers[id];v[id]=c.view.." / "..c.camera end;return v end,get=function()return V.browserViews[key]or ids[1]end,set=function(_,id)V.browserViews[key]=id;changed()end},
        create={type="execute",name=M:Text("New private plan for this room","Új saját terv ehhez a teremhez"),order=3,confirm=function()return V:DraftDirty()and M:Text("Discard unsaved draft?","Eldobod a mentetlen vázlatot?")or false end,
            disabled=function()return not V:CanEdit()end,func=function()local p=V:NewPlan();if p then p.background=V.browserViews[key]or ids[1];p.name=boss;V.status=M:Text("New private draft","Új saját vázlat");M:SelectWorkspaceGroup("visual","editor")end end},
        note={type="description",name=M:Text("Browsing does not replace the open draft. Create or load explicitly.","A böngészés nem cseréli le a nyitott vázlatot. Külön hozz létre vagy tölts be tervet."),order=4}}
    local map=self.maps[selected];local bg=map and map[2]and map[2][1]
    if bg then args.image={type="description",name=" ",image=bg.path,imageWidth=300,imageHeight=170,order=2}end
    local allowed={};for _,id in ipairs(ids)do allowed[id]=true end;local n=10
    for _,uid in ipairs(sorted(self.db.library))do local p=self.db.library[uid];if allowed[p.background]then local id=uid;n=n+1;args["plan"..n]={type="execute",name=p.name,order=n,confirm=function()return V:DraftDirty()and M:Text("Discard unsaved draft?","Eldobod a mentetlen vázlatot?")or false end,disabled=function()return not V:CanEdit()end,func=function()V:LoadPrivatePlan(id);M:SelectWorkspaceGroup("visual","editor")end}end end
    return {type="group",name=boss,args=args}
end
function V:WorkspaceOptions()
    self:Init();local legacy=self:Options();local edit=legacy.args
    -- Keep the real renderer and edit callbacks. Context browsing is independent.
    for _,key in ipairs({"maps","library","new","import","suggestion","mover","center"})do edit[key]=nil end
    local properties={}
    for _,key in ipairs({"icon","text","image","size","color","object","radius","alpha","copyObject","removeObject"})do properties[key]=edit[key];edit[key]=nil end
    edit.name.order=1;edit.shared.order=2;edit.tool.order=3;edit.canvas.order=4;edit.save.order=5;edit.copyPlan.order=6;edit.deletePlan.order=7
    edit.status.name=function()return (V.status or "").." | "..V:DeliveryStatus()end
    edit.savedState={type="description",order=-1,name=function()return V.showShared and M:Text("Shared / read only","Megosztott / csak olvasható")or V:DraftDirty()and M:Text("Private draft / unsaved","Saját vázlat / mentetlen")or M:Text("Saved private plan","Mentett saját terv")end}
    if edit.deletePlan then edit.deletePlan.confirm=true end
    edit.viewer.func=function()V:ShowViewer()end
    local args={editor={type="group",name=M:Text("Editor","Szerkesztő"),order=1,args=edit},properties={type="group",name=M:Text("Selected object","Kijelölt objektum"),order=1.1,args=properties}}
    local query=(self.browserQuery or ""):lower()
    for _,kind in ipairs({"raid","dungeon"})do
        local group={type="group",name=kind=="raid"and "Raid"or "Dungeon",childGroups="tree",order=kind=="raid"and 2 or 3,args={}}
        local instances=self:RoomBrowser()[kind]
        for i,instance in ipairs(sorted(instances))do
            local ins={type="group",name=instance,childGroups="tree",order=i,args={}}
            for j,boss in ipairs(self:OrderedBosses(instance,instances[instance]))do
                if query==""or(instance.." "..boss):lower():find(query,1,true)then
                    local page=self:RoomPage(instance,boss,instances[instance][boss]);page.order=j;ins.args["b"..self:Hash(boss)]=page
                end
            end
            if next(ins.args)then group.args["i"..self:Hash(instance)]=ins end
        end
        args[kind]=group
    end
    local library={type="group",name=M:Text("Private library","Saját könyvtár"),order=4,args={}}
    local n=0;for _,uid in ipairs(sorted(self.db.library))do local id=uid;local p=self.db.library[id]
        if query==""or p.name:lower():find(query,1,true)then n=n+1;library.args["p"..n]={type="execute",name=p.name,order=n,confirm=function()return V:DraftDirty()and M:Text("Discard unsaved draft?","Eldobod a mentetlen vázlatot?")or false end,disabled=function()return not V:CanEdit()end,func=function()V:LoadPrivatePlan(id);M:SelectWorkspaceGroup("visual","editor")end}end
    end
    library.args.import={type="execute",name=M:Text("Import older plans","Korábbi tervek importálása"),order=1000,disabled=function()return not V:CanEdit()end,func=function()V:ImportLegacy();M:RefreshWorkspace("visual")end}
    args.library=library
    return {type="group",name=function() return __m("Visual Plan") end,childGroups="tree",args=args}
end
function V:SelectCurrentRoom()
    local id=self:SuggestedMap();local c=id and self.chambers[id]
    if not c then self.status=M:Text("No supported chamber for this encounter","Ehhez az encounterhez nincs támogatott terem");M:RefreshWorkspace("visual");return false end
    self.browserQuery="";if self.frame and self.frame.search then self.frame.search:SetText("")end
    self.browserViews=self.browserViews or {};self.browserViews[c.instance..":"..c.boss]=id
    M:RefreshWorkspace("visual");M:SelectWorkspaceGroup("visual",c.category=="dungeon"and "dungeon"or "raid","i"..self:Hash(c.instance),"b"..self:Hash(c.boss));return true
end
function V:ShowEditor()
    if not self:CanEdit()then return self:ShowViewer()end
    self:Init();if not self.frame then self:CreateViewer()end
    self.frame:SetSize(960,680);self.frame.canvas:Hide()
    local f=M:OpenWorkspace("visual","Visual Plan",function()return V:WorkspaceOptions()end,960,680,"visual",self.frame)
    if not f then return false end
    local w=M.workspaces.visual;w.container.frame:Show();w.container.frame:SetPoint("TOPLEFT",f,"TOPLEFT",10,-64)
    if not f.search then
        f.search=M:RuntimeInput(f,300,22);f.search:SetPoint("TOPLEFT",f,"TOPLEFT",12,-34)
        f.search:SetScript("OnTextChanged",function(box,user)if user then V.browserQuery=box:GetText();M:RefreshWorkspace("visual")end end)
        f.current=CreateFrame("Button",nil,f);f.current:SetSize(190,22);f.current:SetPoint("TOPLEFT",f,"TOPLEFT",324,-34);M:StyleButton(f.current);f.current:SetText(M:Text("Current encounter","Aktuális encounter"));f.current:SetScript("OnClick",function()V:SelectCurrentRoom()end)
        f.compact=CreateFrame("Button",nil,f);f.compact:SetSize(140,22);f.compact:SetPoint("TOPRIGHT",f,"TOPRIGHT",-12,-34);M:StyleButton(f.compact);f.compact:SetText(M:Text("Compact raid view","Kompakt raidnézet"));f.compact:SetScript("OnClick",function()V:ShowViewer()end)
    end
    f.search:Show();f.current:Show();f.compact:Show();self.editorMode=true;return true
end
