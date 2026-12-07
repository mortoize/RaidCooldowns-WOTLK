local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local _,V=...
local M=MortoizesRaidCooldowns
local tools={{"select","Select"},{"icon","Icon"},{"text","Text"},{"arrow","Arrow"},{"line","Line"},{"circle","Circle"},{"disc","Disc"},{"rect","Rect"},{"path","Freehand"},{"image","Image"}}
function V:OrderedBosses(instance,bosses)
    local ranks={}
    for _,raid in pairs(M.navigationRaids or {})do if raid.name==instance then
        for i,b in ipairs(raid.bosses or {})do ranks[b.name]=i end
    end end
    local list={};for name,ids in pairs(bosses)do local first=math.huge;for _,id in ipairs(ids)do first=math.min(first,id)end;list[#list+1]={name=name,rank=ranks[name]or 10000+first}end
    table.sort(list,function(a,b)if a.rank~=b.rank then return a.rank<b.rank end;return a.name<b.name end)
    local out={};for _,b in ipairs(list)do out[#out+1]=b.name end;return out
end
function V:ResetHistory()self.undoStack={};self.redoStack={};self.drag=nil end
function V:CommitHistory(before)
    if not before or not self.draft or self:Encode(before)==self:Encode(self.draft)then return end
    self.undoStack=self.undoStack or {};self.undoStack[#self.undoStack+1]=before;if #self.undoStack>30 then table.remove(self.undoStack,1)end;self.redoStack={}
end
function V:History(redo)
    if not self:CanEdit()or self.showShared then return false end;self:CancelDrawing()
    local from=redo and self.redoStack or self.undoStack;local to=redo and self.undoStack or self.redoStack
    if not from or #from==0 then return false end;to=to or {};if redo then self.undoStack=to else self.redoStack=to end
    to[#to+1]=self:Copy(self.draft);self.draft=table.remove(from);self.selection=nil;self:RefreshEditor();return true
end
function V:CancelDrawing()
    local d=self.drag;self.drag=nil;if d and d.before then self.draft=d.before end
    if self.editorCanvas then self.editorCanvas:SetScript("OnUpdate",nil)end;self.tool="select";self:RefreshEditor()
end
function V:ChangeObject(fn)
    if not self:CanEdit()or self.showShared then return false end
    local p=self:SelectedPlan();local before=self:Copy(p);fn(p,self:SelectedObject());self:CommitHistory(before);self:RefreshEditor();return true
end
function V:DuplicateSelection()
    return self:ChangeObject(function(p,o)if o and #p.objects<256 then local c=V:Copy(o);c.x=c.x+12;c.y=c.y+12;if c.x2 then c.x2=c.x2+12 end;if c.y2 then c.y2=c.y2+12 end;for _,pt in ipairs(c.points or {})do pt[1]=pt[1]+12;pt[2]=pt[2]+12 end;p.objects[#p.objects+1]=c;V.selection=#p.objects end end)
end
local function segment(x,y,a,b,c,d)
    local dx,dy=c-a,d-b;local len=dx*dx+dy*dy;local t=len>0 and math.max(0,math.min(1,((x-a)*dx+(y-b)*dy)/len))or 0
    return math.sqrt((x-a-t*dx)^2+(y-b-t*dy)^2)
end
function V:HitObject(c,p,x,y)
    for i=#p.objects,1,-1 do local o=p.objects[i];local size=o.size or 24;local dx,dy=x-o.x,y-o.y;local hit=false;local tol=math.max(5,size/2)
        if o.kind=="line"or o.kind=="arrow"then hit=segment(x,y,o.x,o.y,o.x2 or o.x+100,o.y2 or o.y)<=tol
        elseif o.kind=="path"then local a,b=o.x,o.y;for _,pt in ipairs(o.points or {})do if segment(x,y,a,b,pt[1],pt[2])<=tol then hit=true;break end;a,b=pt[1],pt[2]end
        elseif o.kind=="rect"or o.kind=="image"then local x2,y2=o.x2 or o.x+100,o.y2 or o.y;local left,right=math.min(o.x,x2),math.max(o.x,x2);local top,bottom=math.min(o.y,y2),math.max(o.y,y2)
            if o.kind=="image"then hit=x>=left and x<=right and y>=top and y<=bottom else hit=math.min(segment(x,y,left,top,right,top),segment(x,y,right,top,right,bottom),segment(x,y,right,bottom,left,bottom),segment(x,y,left,bottom,left,top))<=tol end
        elseif o.kind=="circle"or o.kind=="disc"then local r=(o.radius or size or 40)/2;local distance=math.sqrt(dx*dx+dy*dy);hit=o.kind=="disc"and distance<=r or o.kind=="circle"and math.abs(distance-r)<=tol
        elseif o.kind=="text"then
            if not c.measure then c.measure=c:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");c.measure:Hide()end
            M:StyleFont(c.measure,math.max(8,math.min(60,size*c:GetWidth()/p.width)));c.measure:SetText(o.text or "");local width=c.measure:GetStringWidth()*p.width/c:GetWidth();local height=c.measure:GetStringHeight()*p.height/c:GetHeight();hit=math.abs(dx)<=math.max(5,width/2)and math.abs(dy)<=math.max(5,height/2)
        else hit=math.abs(dx)<=size/2 and math.abs(dy)<=size/2 end
        if hit then return i end
    end
end
function V:BindEditor(c)
    c:EnableMouse(true)
    c:SetScript("OnMouseDown",function(_,button)
        if button=="RightButton"then V:CancelDrawing();return end
        if button~="LeftButton"or not V:CanEdit()or V.showShared then return end
        local p=V:SelectedPlan();if not p then return end;local before=V:Copy(p);local x,y=V:CanvasPoint(c);local hit=V:HitObject(c,p,x,y);local tool=V.tool or "select";V.selection=hit
        if hit then local o=p.objects[hit];V.drag={object=o,x=x,y=y,before=before,original=V:Copy(o)}
        elseif tool~="select"and #p.objects<256 then
            local o={kind=tool,x=x,y=y,size=(tool=="line"or tool=="arrow"or tool=="rect"or tool=="path")and 3 or V.brushSize or 28,color=V.color or 11,icon=V.icon or 25,text=V.text or "Text"}
            if tool=="circle"or tool=="disc"then o.radius=80;o.size=3 end
            if tool=="image"then o.path=V.imagePath or "Interface\\Buttons\\WHITE8X8";o.x2=x+100;o.y2=y+100 end
            if tool=="path"then o.points={{x,y}}end
            p.objects[#p.objects+1]=o;V.selection=#p.objects;V.drag={object=o,x=x,y=y,new=true,before=before}
        end
        V:RefreshEditor()
        if V.drag then c:SetScript("OnUpdate",function(_,elapsed)
            if not V:CanEdit()or V.showShared then V:CancelDrawing();return end
            local d=V.drag;if not d then c:SetScript("OnUpdate",nil);return end
            d.elapsed=(d.elapsed or 0)+(elapsed or 1/60);if d.elapsed<1/60 then return end;d.elapsed=0
            local x1,y1=V:CanvasPoint(c);if d.lastX==x1 and d.lastY==y1 then return end;d.lastX,d.lastY=x1,y1
            V:PreviewDrag(d,x1,y1);V:Render(c,V.draft,true)
        end)end
    end)
    c:SetScript("OnMouseUp",function(_,button)
        if button~="LeftButton"then return end;c:SetScript("OnUpdate",nil);local d=V.drag;if not d then return end
        if not V:CanEdit()or V.showShared then V:CancelDrawing();return end;V.drag=nil
        local x,y=V:CanvasPoint(c);V:PreviewDrag(d,x,y)
        V:CommitHistory(d.before);if not V.repeatPlacement then V.tool="select"end;V:RefreshEditor()
    end)
    c:HookScript("OnHide",function()if V.drag then V:CancelDrawing()end;c:SetScript("OnUpdate",nil)end)
end
function V:PreviewDrag(d,x,y)
    local o=d.object
    if not d.new then
        local a=d.original;local dx,dy=x-d.x,y-d.y;o.x=a.x+dx;o.y=a.y+dy
        if a.x2 then o.x2=a.x2+dx end;if a.y2 then o.y2=a.y2+dy end
        for i,pt in ipairs(a.points or {})do o.points[i]={pt[1]+dx,pt[2]+dy}end
    elseif o.kind=="line"or o.kind=="arrow"or o.kind=="rect"or o.kind=="image"then o.x2=x;o.y2=y
    elseif o.kind=="circle"or o.kind=="disc"then o.radius=math.max(4,2*math.sqrt((x-d.x)^2+(y-d.y)^2))
    elseif o.kind=="path"then local a=o.points;local pt=a[#a];if #a<2048 and(x-pt[1])^2+(y-pt[2])^2>4 then a[#a+1]={x,y}end
    else o.x=x;o.y=y end
end
function V:NativeKeys(f)
    if not SetOverrideBindingClick or not ClearOverrideBindings or not GetCurrentKeyBoardFocus or not GetMouseFocus then return end
    local commands={{"CTRL-D",function()V:DuplicateSelection()end},{"DELETE",function()V:ChangeObject(function(p,o)if o then table.remove(p.objects,V.selection);V.selection=nil end end)end},{"CTRL-Z",function()V:History(false)end},{"CTRL-Y",function()V:History(true)end},{"ESCAPE",function()V:CancelDrawing()end},{"V",function()V.tool="select";V:RefreshEditor()end}}
    f.keys={};for i,cmd in ipairs(commands)do local b=CreateFrame("Button","MRC_VisualKey"..i,f);b:SetSize(1,1);b:SetPoint("TOPLEFT",f,"TOPLEFT",0,0);b:SetAlpha(0);b:EnableMouse(false);b:SetScript("OnClick",function()if V.frame:IsShown()and f:IsShown()and not GetCurrentKeyBoardFocus()and V:CanEdit()and not V.showShared then cmd[2]()end end);f.keys[i]=b end
    local function clear()if f.bound then ClearOverrideBindings(f);f.bound=false end end
    f:HookScript("OnHide",clear);f:SetScript("OnUpdate",function(_,elapsed)
        f.keyElapsed=(f.keyElapsed or 0)+elapsed;if f.keyElapsed<.1 then return end;f.keyElapsed=0
        local enable=V:CanEdit()and not V.showShared and not GetCurrentKeyBoardFocus()and GetMouseFocus()==V.editorCanvas
        if enable and not f.bound then for i,cmd in ipairs(commands)do SetOverrideBindingClick(f,false,cmd[1],"MRC_VisualKey"..i)end;f.bound=true elseif not enable then clear()end
    end)
end
function V:NativeBrowseItems()
    local out={};local browser=self:RoomBrowser();local instance=self.expandedInstance
    if instance then
        local bosses=browser.raid[instance]or browser.dungeon[instance]or {}
        for n,boss in ipairs(self:OrderedBosses(instance,bosses))do
            for j,id in ipairs(bosses[boss])do local ch=self.chambers[id];out[#out+1]={text=(j==1 and n..". "..boss or "   ").." / "..ch.view,id=id,boss=boss}end
        end
    else
        for _,kind in ipairs({"raid","dungeon"})do local names={};for name in pairs(browser[kind])do names[#names+1]=name end;table.sort(names);for _,name in ipairs(names)do out[#out+1]={text=name,instance=name}end end
    end;return out
end
function V:NativeReplace(anchor,fn)
    M:EditorGuard(anchor,self:DraftDirty(),function()return V:SaveDraft()end,function()V:CancelDrawing();fn();V:ResetHistory();V:RefreshEditor()end)
end
function V:DeletePrivatePlan(uid)
    self:Init();if not self:CanEdit()or not self.db.library[uid]then return false end
    self.db.library[uid]=nil;if self.db.selected==uid then self.db.selected=nil end
    if self.draft and self.draft.uid==uid then self:NewPlan();if self.browserRoom then self.draft.background=self.browserRoom end;self:ResetHistory();self.showShared=false end
    self.status=M:Text("Private plan deleted","Saját terv törölve");self:RefreshEditor();return true
end
function V:ConfirmDeletePlan(anchor,uid)
    local p=self.db.library[uid];if not p then return end
    M:EditorChoice(anchor,M:Text("Delete plan? ","Terv törlése? ")..p.name,{{text=M:Text("Delete saved plan","Mentett terv törlése"),value=true},{text=M:Text("Cancel","Mégse"),value=false}},function(value)if value then V:DeletePrivatePlan(uid)end end)
end
function V:NewSelectedRoom(anchor)
    if not self:CanEdit()then return end
    self:NativeReplace(anchor,function()self:NewPlan();local id=self.browserRoom;if id then self.draft.background=id;self.draft.name=self.chambers[id].boss end end)
end
function V:RefreshNativeEditor()
    local f=self.nativeEditor;if not f or not f:IsShown()then return end
    local p=self:SelectedPlan();if not p then return end
    local ch=self.chambers[p.background];f.context:SetText(ch and(ch.instance.." / "..ch.boss.." / "..ch.view)or __m("Visual Plan"))
    if not f.name:HasFocus()then f.name:SetText(p.name)end
    f.roomCaption:SetText(self.expandedInstance or M:Text("Choose Raid / Dungeon","Válassz Raid / Dungeon"))
    M:EditorRows(f.rooms,self:NativeBrowseItems(),function(b,item)
        b:SetText(item.text);M:EditorSelectedRow(b,item.id==V.browserRoom);M:EditorTip(b,item.text)
        b:SetScript("OnClick",function()
            if item.instance then V.expandedInstance=item.instance;V:RefreshNativeEditor()
            else
                V.browserRoom=item.id
                if V:CanEdit()and not V.showShared then V:ChangeObject(function(plan)plan.background=item.id end)else V:RefreshNativeEditor()end
            end
        end)
    end)
    local saved={};for uid,plan in pairs(self.db.library)do local chamber=self.chambers[plan.background];saved[#saved+1]={uid=uid,text=plan.name,context=chamber and(chamber.instance.." / "..chamber.boss)or "?"}end
    table.sort(saved,function(a,b)if a.text~=b.text then return a.text<b.text end;return a.uid<b.uid end)
    M:EditorRows(f.library,saved,function(b,item)
        b:SetText("");if not b.caption then b.caption=M:EditorLabel(b,"",3,4,125,11);b.delete=M:EditorButton(b,"X",135,1,20,nil,22)end
        b.caption:SetText(item.text);M:EditorSelectedRow(b,self.draft and self.draft.uid==item.uid);M:EditorTip(b,item.text.."\n"..item.context)
        b:SetScript("OnClick",function()if V:CanEdit()then V:NativeReplace(b,function()V:LoadPrivatePlan(item.uid)end)end end)
        b.delete:SetScript("OnClick",function()V:ConfirmDeletePlan(b.delete,item.uid)end);M:EditorTip(b.delete,M:Text("Delete plan: ","Terv törlése: ")..item.text)
    end)
    f.libraryEmpty:SetText(#saved==0 and M:Text("No saved plans","Nincs mentett terv")or "")
    local objects={};for i,o in ipairs(p.objects)do objects[#objects+1]={index=i,text=i..". "..(o.kind=="icon"and(self.iconNames[o.icon]or "Icon")or o.kind=="text"and o.text or o.kind)}end
    M:EditorRows(f.objects,objects,function(b,item)b:SetText(item.text);M:EditorSelectedRow(b,V.selection==item.index);M:EditorTip(b,item.text);b:SetScript("OnClick",function()V.selection=item.index;V:RefreshEditor()end)end)
    local o=self:SelectedObject();f.selected:SetText(o and(self.iconNames[o.icon]or o.kind).." #"..self.selection or M:Text("No selection","Nincs kijelölés"))
    local showText=o and(o.kind=="text"or o.kind=="image")or self.tool=="text"or self.tool=="image"
    M:Visible(f.text,showText);M:Visible(f.textLabel,showText)
    if not f.text:HasFocus()then f.text:SetText(o and(o.kind=="image"and o.path or o.text)or self.tool=="image"and(self.imagePath or "Interface\\Buttons\\WHITE8X8")or self.text or __m("Text"))end
    for _,control in ipairs({f.sizeLabel,f.size,f.sizeSlider})do M:Visible(control,o~=nil)end
    if o and not f.size:HasFocus()and not f.sizeSlider.dragging then local n=(o.kind=="circle"or o.kind=="disc")and o.radius or o.size or 24;f.size:SetText(tostring(n));f.sizeSlider.updating=true;f.sizeSlider:SetValue(n);f.sizeSlider.updating=nil end
    local alpha=o and(o.kind=="disc"or o.kind=="image");for _,control in ipairs({f.alphaLabel,f.alpha,f.alphaSlider})do M:Visible(control,alpha)end
    if o and not f.alpha:HasFocus()and not f.alphaSlider.dragging then f.alpha:SetText(tostring(o.alpha or 1));f.alphaSlider.updating=true;f.alphaSlider:SetValue(o.alpha or 1);f.alphaSlider.updating=nil end
    for kind,b in pairs(f.toolButtons)do M:EditorSelectedRow(b,(self.tool or "select")==kind)end
    for _,b in ipairs(f.editButtons)do if self:CanEdit()and not self.showShared then b:Enable()else b:Disable()end end
    f.state:SetText(self.showShared and M:Text("Shared / read only","Megosztott / csak olvasható")or self:DraftDirty()and M:Text("Private draft *","Saját vázlat *")or M:Text("Saved privately","Saját terv mentve"))
    f.status:SetText((self.status or "").." | "..self:DeliveryStatus())
end
function V:ShowEditor()
    self:Init();if not self.frame then self:CreateViewer()end
    local host=self.frame;host:SetSize(1090,716);host.canvas:Hide();M:EditorWindowStyle(host,"Visual Plan");self.editorMode=true;self.showShared=false;local p=self:SelectedPlan()
    if not self.expandedInstance then local c=self.chambers[p.background];self.expandedInstance=c and c.instance end;self.browserRoom=self.browserRoom or p.background
    local f=self.nativeEditor
    if not f then
        f=CreateFrame("Frame",nil,host);self.nativeEditor=f;f:SetPoint("TOPLEFT",host,"TOPLEFT",0,-36);f:SetSize(1090,674);f.editButtons={}
        f.context=M:EditorLabel(f,"",10,5,630,11);f.name=M:RuntimeInput(f,260,24);f.name:SetPoint("TOPLEFT",f,"TOPLEFT",202,-29);f.name:SetScript("OnEnterPressed",function(e)local value=e:GetText();if #value>0 and #value<=160 then V:ChangeObject(function(p)p.name=value end)end;e:ClearFocus()end)
        local function action(text,x,fn,width)local b=M:EditorButton(f,text,x,29,width or 64,fn);f.editButtons[#f.editButtons+1]=b;return b end
        action(M:Text("New","Új"),470,function(b)V:NewSelectedRoom(b)end);action(M:Text("Save","Mentés"),542,function()V:SaveDraft();V:RefreshEditor()end)
        action("Undo",614,function()V:History(false)end);action("Redo",686,function()V:History(true)end)
        M:EditorButton(f,M:Text("Share","Megosztás"),758,29,112,function()V:Publish();V:RefreshEditor()end)
        M:EditorButton(f,"Viewer",884,29,86,function()V:ShowViewer(true)end);M:EditorButton(f,"Shared",978,29,102,function()if V.shared then V:CancelDrawing();V.showShared=not V.showShared;V:RefreshEditor()else V:Request()end end)
        M:EditorSection(f,M:Text("Room","Terem"),10,72,180,220);f.roomCaption=M:EditorLabel(f,"",18,88,164,11)
        M:EditorButton(f,"< Raid / Dungeon",18,108,164,function()V.expandedInstance=nil;V:RefreshNativeEditor()end,21);f.rooms=M:EditorScroll(f,18,135,166,146,25);f.rooms.plain=true
        M:EditorSection(f,M:Text("Private plans","Saját tervek"),10,312,180,138);f.library=M:EditorScroll(f,18,326,166,88,27);f.library.plain=true;f.libraryEmpty=M:EditorLabel(f,"",18,332,164,11)
        M:EditorButton(f,M:Text("Copy plan","Terv másolása"),18,424,164,function(b)if V:CanEdit()then V:NativeReplace(b,function()local p=V:Copy(V:SelectedPlan());V:NewPlan();p.uid=V.draft.uid;p.name=p.name.." copy";V.draft=p;V.showShared=false end)end end,20)
        M:EditorSection(f,M:Text("Tools","Eszközök"),10,470,180,188);f.toolButtons={}
        local names={select={"Kijelölés","V"},icon={"Ikon","I"},text={"Szöveg","T"},arrow={"Nyíl","A"},line={"Vonal","L"},circle={"Kör","C"},rect={"Téglalap","R"},path={"Szabadkézi","P"},disc={"Disc",""},image={"Image",""}}
        local order={"select","icon","text","arrow","line","circle","rect","path","disc","image"}
        for i,kind in ipairs(order)do local key=kind;local label=names[kind][1];local b=M:EditorListRow(f,18+((i-1)%2)*82,485+math.floor((i-1)/2)*33,78,30);b:SetText(label);M:EditorTip(b,label);b.label=label;b:SetScript("OnClick",function()if V:CanEdit()and not V.showShared then V.tool=key;V:RefreshEditor()end end);f.toolButtons[kind]=b;f.editButtons[#f.editButtons+1]=b end
        M:EditorSection(f,M:Text("Icon palette","Ikonpaletta"),202,72,668,74)
        local n=0;for _,group in ipairs(self.iconGroups)do for _,id in ipairs(group)do local icon=id;local tex=self.iconTextures[id];local b=M:EditorButton(f,"",212+n*26,87,24,function()if V:CanEdit()and not V.showShared then V.icon=icon;V.tool="icon";V:RefreshEditor()end end);local t=b:CreateTexture(nil,"ARTWORK");t:SetAllPoints();if type(tex)=="table"then t:SetTexture(tex[1]);t:SetTexCoord(tex[2],tex[3],tex[4],tex[5])else t:SetTexture(tex)end;M:EditorTip(b,self.iconNames[id]);n=n+1 end end
        f.repeatButton=M:EditorButton(f,"Repeat: OFF",212,119,160,function(b)V.repeatPlacement=not V.repeatPlacement;b:SetText(V.repeatPlacement and __m("Repeat: ON")or __m("Repeat: OFF"))end,20)
        for i,col in ipairs(self.colors)do local color=i;local b=M:EditorButton(f,"",382+(i-1)*23,119,18,function()V.color=color;if V:SelectedObject()then V:ChangeObject(function(_,o)o.color=color end)end end,18);local t=b:CreateTexture(nil,"ARTWORK");t:SetAllPoints();t:SetTexture("Interface\\Buttons\\WHITE8X8");t:SetVertexColor(unpack(col))end
        f.canvas=CreateFrame("Frame",nil,f);f.canvas:SetPoint("TOPLEFT",f,"TOPLEFT",202,-158);f.canvas:SetSize(668,454);self:BindEditor(f.canvas);self.editorCanvas=f.canvas
        M:EditorSection(f,M:Text("Objects","Objektumok"),884,72,196,220);f.objects=M:EditorScroll(f,894,88,178,192,27);f.objects.plain=true
        M:EditorSection(f,M:Text("Selected object","Kijelölt objektum"),884,312,196,300);f.selected=M:EditorLabel(f,"",894,330,176);f.textLabel=M:EditorLabel(f,"Name / text / Interface path",894,358,176,10)
        f.text=M:RuntimeInput(f,176,26);f.text:SetPoint("TOPLEFT",f,"TOPLEFT",894,-379);f.text:SetScript("OnEnterPressed",function(e)local value=e:GetText();if #value<=512 then local o=V:SelectedObject();if o then V:ChangeObject(function(_,obj)if obj.kind=="text"then obj.text=value elseif obj.kind=="image"and value:match("^Interface[\\/]")then obj.path=value end end)elseif V:CanEdit()and not V.showShared then if V.tool=="image"then V.imagePath=value else V.text=value end end end;e:ClearFocus()end)
        f.sizeLabel=M:EditorLabel(f,M:Text("Size / diameter","Méret / átmérő"),894,424,176,11);f.sizeSlider,f.size=M:EditorRange(f,894,449,176,1,600,1,function(n)V:ChangeObject(function(_,o)if o then if o.kind=="circle"or o.kind=="disc"then o.radius=n else o.size=n end end end)end)
        f.alphaLabel=M:EditorLabel(f,"Alpha",894,481,176,11);f.alphaSlider,f.alpha=M:EditorRange(f,894,506,176,0,1,.05,function(n)V:ChangeObject(function(_,o)if o then o.alpha=n end end)end)
        local b=M:EditorButton(f,M:Text("Duplicate (Ctrl+D)","Másolat (Ctrl+D)"),894,547,176,function()V:DuplicateSelection()end);f.editButtons[#f.editButtons+1]=b
        b=M:EditorButton(f,M:Text("Delete object","Objektum törlése"),894,579,176,function()V:ChangeObject(function(p,o)if o then table.remove(p.objects,V.selection);V.selection=nil end end)end);f.editButtons[#f.editButtons+1]=b
        M:EditorLine(f,10,624,1070);f.state=M:EditorLabel(f,"",10,640,280,11);f.status=M:EditorLabel(f,"",300,640,770,11)
        f:HookScript("OnHide",function()if M.editorChoice then M.editorChoice:Hide()end end);self:NativeKeys(f)
    end
    f:Show();M:ShowToolWindow(host);M:RegisterPanelPosition(host,"visual");M:SyncPanelMoverSize(host);self:RefreshEditor();return true
end
function V:SelectCurrentRoom()
    self:ShowEditor();local id=self:SuggestedMap();if id then self.expandedInstance=self.chambers[id].instance;self.browserRoom=id;self:RefreshNativeEditor()end
end
