local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:EnsurePremadePlaces(plan)
    local used={};local pending={}
    for i,s in ipairs(plan.slots)do
        s.group=s.group or math.ceil(i/5)
        local n=s.position
        if type(n)=="number"and n%1==0 and n>=1 and n<=plan.size and math.ceil(n/5)==s.group and not used[n]then used[n]=true else pending[#pending+1]=s;s.position=nil end
    end
    for _,s in ipairs(pending)do for n=(s.group-1)*5+1,math.min(s.group*5,plan.size)do if not used[n]then s.position=n;used[n]=true;break end end end
end
function M:MovePremadePlace(id,position)
    local p=self:PremadeDraft();local s=self:PremadeSlot(id)
    if not s or type(position)~="number"or position%1~=0 or position<1 or position>p.size then return false end
    self:EnsurePremadePlaces(p);if s.position==position then return true end
    local old=s.position;if not old then return false end
    for _,other in ipairs(p.slots)do if other~=s and other.position==position then other.position=old;other.group=math.ceil(old/5);break end end
    s.position=position;s.group=math.ceil(position/5);self:PremadeEdited();return true
end
function M:PremadeTemplates()
    local d=self:ManagementSettings()
    if type(d.templates)~="table"then d.templates={}end
    if not self:ValidPremadeTemplate(d.templates[d.defaultTemplate])then
        local ids={};for id,t in pairs(d.templates)do if type(id)=="string"and self:ValidPremadeTemplate(t)then ids[#ids+1]=id end end;table.sort(ids)
        if not ids[1]then
            local v=self:Copy(d.defaults or {raid="ICC",size=25,tanks=2,healers=5});v.name=v.name or self:Text("Default","Alap")
            if not self:ValidPremadeTemplate(v)then v={name=self:Text("Default","Alap"),raid="ICC",size=25,tanks=2,healers=5}end
            local id="default";local n=0;while d.templates[id]do n=n+1;id="default"..n end;d.templates[id]=v;ids[1]=id
        end
        d.defaultTemplate=ids[1]
    end
    self:EnsurePremadeStockTemplates(d)
    return d.templates
end
function M:ValidPremadeTemplate(v)
    return type(v)=="table"and type(v.name)=="string"and v.name:find("%S")and #v.name<=80 and self:ValidPremadeSize(v.raid,v.size)and self:ValidPremadeTemplateMode(v.raid,v.difficulty,v.strategy)and self:Finite(v.tanks)and self:Finite(v.healers)and v.tanks%1==0 and v.healers%1==0 and v.tanks>=0 and v.healers>=0 and v.tanks+v.healers<=v.size
end
function M:PremadeTemplateChoices()
    local list,order={},{};for id,t in pairs(self:PremadeTemplates())do if self:ValidPremadeTemplate(t)then list[id]=t.name.." | "..t.size.." "..self:PremadeTemplateModeText(t);order[#order+1]=id end end
    table.sort(order,function(a,b)if list[a]==list[b]then return a<b end;return list[a]<list[b]end);return list,order
end
-- Browse, edit, default and application are four independent states.
function M:PremadeTemplateEditorState()
    local templates=self:PremadeTemplates()
    if not self.premadeTemplateEditor then
        local _,ids=self:PremadeTemplateChoices();local id=self:ManagementSettings().defaultTemplate
        if not templates[id]then id=ids[1]end
        self.premadeTemplateEditor={id=id,draft=self:Copy(templates[id]or self:PremadeDefaults()),dirty=false}
    end
    return self.premadeTemplateEditor
end
function M:RequestPremadeTemplateEdit(id,isNew)
    local e=self:PremadeTemplateEditorState();local t=id and self:PremadeTemplates()[id]
    if not isNew and not t then return false end
    if not isNew and e.id==id then return true end
    if e.dirty then e.pending={id=id,new=isNew};e.delete=nil;self:RefreshPremadeTemplateUI();return false end
    e.id=isNew and nil or id;e.draft=self:Copy(isNew and self:PremadeDefaults()or t)
    if isNew then e.draft.name=self:Text("New template","Új template");e.draft.originID=nil;e.draft.originVersion=nil end
    e.dirty=isNew and true or false;e.pending=nil;e.delete=nil;e.status=nil
    self:RefreshPremadeTemplateUI();return true
end
function M:ResolvePremadeTemplateEdit(action)
    local e=self:PremadeTemplateEditorState();local pending=e.pending;if not pending then return false end
    if action=="cancel"then e.pending=nil;self:RefreshPremadeTemplateUI();return true end
    if action=="save"and not self:SavePremadeTemplateEdit(false)then return false end
    if action~="save"and action~="discard"then return false end
    e.pending=nil;e.dirty=false;return self:RequestPremadeTemplateEdit(pending.id,pending.new)
end
function M:EditPremadeTemplateField(field,value)
    local e=self:PremadeTemplateEditorState();local t=e.draft
    if field=="name"then if type(value)~="string"then return false end
    elseif field=="raid"then if #self:PremadeSizes(value)==0 then return false end
    elseif field=="size"then if not self:ValidPremadeSize(t.raid,value)then return false end
    elseif field=="difficulty"then local modes=self:PremadeTemplateModes(t.raid);if not modes[value]then return false end
    elseif field=="strategy"then local strategies=self:PremadeTemplateStrategies(t.raid,t.difficulty or "N");if not strategies[value]then return false end
    elseif field=="tanks"or field=="healers"then
        local other=field=="tanks"and "healers"or "tanks"
        if not self:Finite(value)or value%1~=0 or value<0 or value>t.size-(t[other]or 0)then return false end
    else return false end
    t[field]=value
    if field=="raid"or field=="difficulty"then
        local modes=self:PremadeTemplateModes(t.raid);if not modes[t.difficulty or "N"]then t.difficulty="N"end
        local strategies=self:PremadeTemplateStrategies(t.raid,t.difficulty or "N");if not strategies[t.strategy or "regular"]then t.strategy="regular"end
    end
    if field=="raid"and not self:ValidPremadeSize(value,t.size)then t.size=self:PremadeSizes(value)[1]end
    if field=="raid"or field=="size"then
        t.tanks=math.max(0,math.min(t.size,tonumber(t.tanks)or 0));t.healers=math.max(0,math.min(t.size-t.tanks,tonumber(t.healers)or 0))
    end
    e.dirty=true;e.delete=nil;e.status=nil;self:RefreshPremadeTemplateUI();return true
end
function M:CommitPremadeTemplateCounts(tanks,healers)
    local e=self:PremadeTemplateEditorState();local t=e.draft
    if not self:Finite(tanks)or not self:Finite(healers)or tanks%1~=0 or healers%1~=0 or tanks<0 or healers<0 or tanks+healers>t.size then
        e.status=self:Text("Enter whole Tank/Healer counts within capacity.","Egész Tank/Healer számokat adj meg, a kapacitáson belül.");return false
    end
    if t.tanks~=tanks or t.healers~=healers then t.tanks,t.healers=tanks,healers;e.dirty=true;e.delete=nil end
    e.status=nil
    return true
end
function M:SavePremadeTemplateEdit(asCopy)
    local e=self:PremadeTemplateEditorState();local t=self:Copy(e.draft)
    t.difficulty=t.difficulty or "N";t.strategy=t.strategy or "regular"
    if asCopy then t.originID=nil;t.originVersion=nil end
    if type(t.name)=="string"then t.name=t.name:match("^%s*(.-)%s*$")end
    if not self:ValidPremadeTemplate(t)then e.status=self:Text("Enter a name and valid capacity / role targets.","Adj nevet és érvényes kapacitást / szerepcélokat.");self:RefreshPremadeTemplateUI();return false end
    local d=self:ManagementSettings();local templates=self:PremadeTemplates();local id=e.id
    if asCopy or not id or not templates[id]then repeat d.templateSerial=(d.templateSerial or 0)+1;id="t"..d.templateSerial until not templates[id]end
    templates[id]=t;e.id=id;e.draft=self:Copy(t);e.dirty=false;e.delete=nil
    e.status=self:Text("Template saved. Apply it in Premade separately.","Template mentve. A Premade-ben külön alkalmazd.")
    self:RefreshPremadeTemplateUI();if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end;return true,id
end
function M:SetDefaultPremadeTemplate(id)
    local e=self:PremadeTemplateEditorState();local t=self:PremadeTemplates()[id]
    if e.dirty or not self:ValidPremadeTemplate(t)then return false end
    local d=self:ManagementSettings();d.defaultTemplate=id;d.defaults=self:Copy(t)
    e.status=self:Text("Default for new plans. Existing plans are unchanged.","Új tervek alapja. A meglévő tervek változatlanok.");self:RefreshPremadeTemplateUI();return true
end
function M:DeletePremadeTemplateEdit(confirm)
    local e=self:PremadeTemplateEditorState();local templates=self:PremadeTemplates();local _,ids=self:PremadeTemplateChoices()
    if not e.id or not templates[e.id]or #ids<=1 then return false end
    if not confirm then e.delete=true;e.pending=nil;self:RefreshPremadeTemplateUI();return false end
    if not e.delete then return false end
    local id=e.id;local nextID;for _,key in ipairs(ids)do if key~=id then nextID=key;break end end
    local removed=templates[id];templates[id]=nil
    local d=self:ManagementSettings();if d.defaultTemplate==id then d.defaultTemplate=nextID;d.defaults=self:Copy(templates[nextID])end
    if removed.originID then d.stockTemplateState[removed.originID]={version=removed.originVersion,deleted=true}end
    -- Saved plans retain their applied scalar values and snapshot, including old IDs.
    e.id=nextID;e.draft=self:Copy(templates[nextID]);e.dirty=false;e.delete=nil
    e.status=self:Text("Template deleted; saved raid plans are retained.","Template törölve; a mentett raidtervek megmaradtak.")
    self:RefreshPremadeTemplateUI();if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end;return true
end
function M:StagePremadeTemplate(id)
    if not self:ValidPremadeTemplate(self:PremadeTemplates()[id])then return false end
    self.premadeTemplatePending={plan=self:PremadeDraft().id,id=id};self:RefreshPremadeEditor();return true
end
function M:SelectPremadeTemplate(id)
    local ok,why=self:ApplyPremadeTemplate(id)
    self.premadeTemplatePending=nil
    self.managementStatus=ok and self:Text("Template applied to this plan.","Template alkalmazva erre a tervre.")or why
    self:RefreshPremadeEditor();return ok,why
end
function M:PremadeSelectedTemplate()
    local p=self:PremadeDraft();local pending=self.premadeTemplatePending
    if pending and pending.plan~=p.id then self.premadeTemplatePending=nil;pending=nil end
    return pending and pending.id or p.templateId
end
function M:ApplyPremadeTemplate(id)
    local t=self:PremadeTemplates()[id];if not self:ValidPremadeTemplate(t)then return false,"Invalid template"end
    local p=self:PremadeDraft();if #p.slots>t.size then return false,self:Text("Participants exceed template capacity.","A résztvevők nem férnek el a template-ben.")end
    for i,s in ipairs(p.slots)do if(s.position or (s.group or math.ceil(i/5))*5)>t.size then return false,self:Text("Move members into the remaining groups first.","Előbb helyezd át a tagokat a megmaradó csoportokba.")end end
    p.raid,p.size,p.tanks,p.healers,p.templateId=t.raid,t.size,t.tanks,t.healers,id
    p.difficulty,p.strategy=t.difficulty or "N",t.strategy or "regular"
    p.templateSnapshot=self:Copy(t);self.premadeTemplatePending=nil;self:PremadeEdited();return true
end
function M:PremadeTemplateOptions()
    return {type="group",name=function() return __m("Premade") end,order=1.8,args={editor={type="description",name=" ",width="full",order=1,dialogControl=self:PremadeTemplateControl()}}}
end

function M:ShowPremadeDrag(slot)
    local f=self.premadeFrame;local ghost=f.dragGhost
    if not ghost then
        ghost=CreateFrame("Frame",nil,UIParent);f.dragGhost=ghost;ghost:SetSize(200,26);ghost:SetFrameStrata("TOOLTIP");self:StyleFrame(ghost);ghost:EnableMouse(false);ghost.label=self:EditorLabel(ghost,"",6,5,188,11)
        ghost:SetScript("OnUpdate",function()if not f.dragSlot then ghost:Hide();return end;local x,y=GetCursorPosition();local scale=UIParent:GetEffectiveScale();ghost:ClearAllPoints();ghost:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",x/scale+12,y/scale+10)end)
        f:HookScript("OnHide",function()f.dragSlot=nil;ghost:Hide()end)
    end
    ghost.label:SetText(self:PremadeColoredName(slot.characterName,slot.class));ghost:Show()
end
