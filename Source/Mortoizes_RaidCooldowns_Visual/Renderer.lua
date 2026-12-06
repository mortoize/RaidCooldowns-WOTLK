local _,V=...
local M=MortoizesRaidCooldowns
local function texture(canvas)
    canvas.used=(canvas.used or 0)+1;canvas.pool=canvas.pool or {};local t=canvas.pool[canvas.used]
    if not t then t=canvas:CreateTexture(nil,"ARTWORK");canvas.pool[canvas.used]=t end;t:ClearAllPoints();t:SetTexCoord(0,1,0,1);t:SetAlpha(1);t:SetVertexColor(1,1,1);t:Show();return t
end
function V:Dot(c,x,y,size,color,alpha)
    if (c.used or 0)>=6000 then return end
    local t=texture(c);t:SetTexture("Interface\\Buttons\\WHITE8X8");t:SetSize(size,size);t:SetPoint("CENTER",c,"TOPLEFT",x,-y);t:SetVertexColor(unpack(color));t:SetAlpha(math.max(0,math.min(1,alpha or 1)))
end
function V:Segment(c,x,y,x2,y2,size,color)
    local dist=math.sqrt((x2-x)^2+(y2-y)^2);local n=math.min(256,math.max(1,math.ceil(dist/math.max(1,size*.65))))
    for i=0,n do self:Dot(c,x+(x2-x)*i/n,y+(y2-y)*i/n,size,color)end
end
function V:Render(c,p,editing)
    for _,t in ipairs(c.pool or {})do t:Hide()end;for _,t in ipairs(c.labels or {})do t:Hide()end;c.used=0;c.labelUsed=0;c.labels=c.labels or {}
    if not c.background then c.background=c:CreateTexture(nil,"BACKGROUND");c.note=c:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");c.note:SetPoint("TOPLEFT",c,"TOPLEFT",4,-4);c.note:SetWidth(500);M:StyleFont(c.note)end
    c.background:Hide();c.note:SetText("");if not p then c.note:SetText(M:Text("No plan selected. Create or request a plan.","Nincs kiválasztott terv. Készíts vagy kérj egy tervet."));return end
    local width,height=c:GetWidth(),c:GetHeight();local sx,sy=width/p.width,height/p.height
    local map=self.maps[p.background];local bg=map and map[2] and map[2][1]
    if bg then local fit=math.min(width/bg.width,height/bg.height);c.background:ClearAllPoints();c.background:SetPoint("CENTER",c,"CENTER",0,0);c.background:SetSize(bg.width*fit,bg.height*fit);c.background:SetTexture(bg.path);c.background:SetTexCoord(0,bg.width/(bg.textureWidth or bg.width),0,bg.height/(bg.textureHeight or bg.height));c.background:Show()
        local chamber=self.chambers[p.background];if chamber and chamber.camera=="perspective"then c.note:SetText(M:Text("Perspective view","Perspektivikus nézet"))end
    else c.note:SetText(M:Text("Unknown room ID: ","Ismeretlen teremazonosító: ")..tostring(p.background)..M:Text(". Select a room on the left; original coordinates retained.",". Válassz termet a bal oldalon; az eredeti koordináták megmaradtak."))end
    for i,o in ipairs(p.objects or {})do if i<=256 then
        local x,y=o.x*sx,o.y*sy;local size=(o.size or 24)*sx;local color=self.colors[o.color or 11]or self.colors[11];local x2,y2=(o.x2 or o.x+100)*sx,(o.y2 or o.y)*sy
        if o.kind=="icon"then local tex=self.iconTextures[o.icon];if tex then local t=texture(c);t:SetPoint("CENTER",c,"TOPLEFT",x,-y);t:SetSize(size,size);if type(tex)=="table"then t:SetTexture(tex[1]);t:SetTexCoord(tex[2],tex[3],tex[4],tex[5])else t:SetTexture(tex)end end
        elseif o.kind=="text"then c.labelUsed=c.labelUsed+1;local t=c.labels[c.labelUsed];if not t then t=c:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");c.labels[c.labelUsed]=t end;t:ClearAllPoints();t:SetPoint("CENTER",c,"TOPLEFT",x,-y);t:SetText(o.text or "");M:StyleFont(t,math.max(8,math.min(60,size)),color);t:Show()
        elseif o.kind=="line"or o.kind=="arrow"then self:Segment(c,x,y,x2,y2,size,color);if o.kind=="arrow"then local angle=math.atan2(y2-y,x2-x);for _,a in ipairs({angle+2.6,angle-2.6})do self:Segment(c,x2,y2,x2+math.cos(a)*14,y2+math.sin(a)*14,size,color)end end
        elseif o.kind=="path"then local a,b=x,y;for j,pt in ipairs(o.points or {})do if j>2048 then break end;local px,py=pt[1]*sx,pt[2]*sy;self:Segment(c,a,b,px,py,size,color);a,b=px,py end
        elseif o.kind=="circle"or o.kind=="disc"then local radius=(o.radius or o.size or 40)*sx/2
            if o.kind=="disc"then local t=texture(c);t:SetTexture("Interface\\AddOns\\Mortoizes_RaidCooldowns_Visual\\media\\circle256");t:SetPoint("CENTER",c,"TOPLEFT",x,-y);t:SetSize(radius*2,radius*2);t:SetVertexColor(unpack(color));t:SetAlpha(math.max(0,math.min(1,o.alpha or .4)))
            else for n=0,95 do self:Dot(c,x+radius*math.cos(n*math.pi/48),y+radius*math.sin(n*math.pi/48),math.min(size,5),color)end end
        elseif o.kind=="rect"then self:Segment(c,x,y,x2,y,size,color);self:Segment(c,x2,y,x2,y2,size,color);self:Segment(c,x2,y2,x,y2,size,color);self:Segment(c,x,y2,x,y,size,color)
        elseif o.kind=="image"and o.path and o.path:match("^Interface[\\/]")then local t=texture(c);local path=o.path:gsub("MTR_WotLK_Visual_Plan","Mortoizes_RaidCooldowns_Visual");t:SetTexture(path);t:SetPoint("TOPLEFT",c,"TOPLEFT",math.min(x,x2),-math.min(y,y2));t:SetSize(math.max(1,math.abs(x2-x)),math.max(1,math.abs(y2-y)));t:SetAlpha(math.max(0,math.min(1,o.alpha or 1)))end
        if editing and self.selection==i then self:Dot(c,x,y,5,{.84,.71,.43})end
    end end
end
function V:CanvasPoint(c)
    local x,y=GetCursorPosition();local scale=c:GetEffectiveScale();local p=self:SelectedPlan()
    return math.max(0,math.min(p.width,(x/scale-c:GetLeft())*p.width/c:GetWidth())),math.max(0,math.min(p.height,(c:GetTop()-y/scale)*p.height/c:GetHeight()))
end
function V:RefreshEditor()
    if self.RefreshNativeEditor then self:RefreshNativeEditor()end
    if self.editorCanvas and self.editorCanvas:IsShown()then self:Render(self.editorCanvas,self:SelectedPlan(),true)end
    if self.frame and self.frame:IsShown()and self.frame.canvas:IsShown()then self:Render(self.frame.canvas,self:SelectedPlan(),false)end
end
function V:BindEditor(c)
    c:EnableMouse(true)
    c:SetScript("OnMouseDown",function(_,button)
        if not V:CanEdit()or V.showShared or button~="LeftButton"then return end
        local p=V:SelectedPlan();local x,y=V:CanvasPoint(c);local tool=V.tool or "select"
        if tool=="select"then local best,dist;for i,o in ipairs(p.objects)do local d=(o.x-x)^2+(o.y-y)^2;if not dist or d<dist then best,dist=i,d end end;V.selection=best
            if best and dist<1600 then local o=p.objects[best];V.drag={object=o,x=x,y=y,ox=o.x,oy=o.y,x2=o.x2,y2=o.y2}end
        elseif #p.objects<256 then local o={kind=tool,x=x,y=y,size=(tool=="line"or tool=="arrow"or tool=="rect"or tool=="path")and 3 or V.brushSize or 28,color=V.color or 11,icon=V.icon or 25,text=V.text or "Text"}
            if tool=="circle"or tool=="disc"then o.radius=80;o.size=3 end
            if tool=="image"then o.path=V.imagePath or "Interface\\Buttons\\WHITE8X8";o.x2=x+100;o.y2=y+100 end
            if tool=="path"then o.points={{x,y}}end
            p.objects[#p.objects+1]=o;V.selection=#p.objects;V.drag={object=o,x=x,y=y,new=true}
        end
        V:RefreshEditor();if V.drag then c:SetScript("OnUpdate",function()if not V:CanEdit()then V.drag=nil;c:SetScript("OnUpdate",nil);return end;local d=V.drag;if not d then return end;local nx,ny=V:CanvasPoint(c);if d.object.kind=="path"and d.new then local a=d.object.points;local prev=a[#a];if #a<2048 and (nx-prev[1])^2+(ny-prev[2])^2>16 then a[#a+1]={nx,ny}end end end)end
    end)
    c:SetScript("OnMouseUp",function()
        c:SetScript("OnUpdate",nil);local d=V.drag;V.drag=nil;if not d or not V:CanEdit()then return end
        local x,y=V:CanvasPoint(c);local o=d.object
        if not d.new then o.x=d.ox+x-d.x;o.y=d.oy+y-d.y;if d.x2 then o.x2=d.x2+x-d.x;o.y2=d.y2+y-d.y end;for _,pt in ipairs(o.points or {})do pt[1]=pt[1]+x-d.x;pt[2]=pt[2]+y-d.y end
        elseif o.kind=="line"or o.kind=="arrow"or o.kind=="rect"or o.kind=="image"then o.x2=x;o.y2=y
        elseif o.kind=="circle"or o.kind=="disc"then o.radius=math.max(4,2*math.sqrt((x-o.x)^2+(y-o.y)^2))end
        V:RefreshEditor();if M.workspaces and M.workspaces.visual then M:RefreshWorkspace("visual")else M:InstallOptions()end
    end)
    c:HookScript("OnHide",function()V.drag=nil;c:SetScript("OnUpdate",nil)end)
end
