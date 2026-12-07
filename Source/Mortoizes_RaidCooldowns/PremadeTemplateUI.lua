local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local function place(frame,parent,x,y,width,height)
    frame:ClearAllPoints();frame:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);frame:SetWidth(width);if height then frame:SetHeight(height)end
end
local function enabled(button,on)if on then button:Enable()else button:Disable()end end
function M:RefreshPremadeTemplateUI()
    local f=self.premadeTemplateUI;if f and f:IsShown()and f.refresh then f.refresh()end
end
function M:PremadeTemplateControl()
    local E=ElvUI and ElvUI[1];local gui=E and E.Libs and E.Libs.AceGUI or LibStub and(LibStub("AceGUI-3.0-ElvUI",true)or LibStub("AceGUI-3.0",true))
    if not gui then return end;local kind="MRCPremadeTemplates"
    if not(gui.GetWidgetVersion and gui:GetWidgetVersion(kind)or gui.WidgetVersions and gui.WidgetVersions[kind])then gui:RegisterWidgetType(kind,function()
        local f=CreateFrame("Frame",nil,UIParent);local w={type=kind,frame=f};f.obj=w
        f.library=M:EditorSection(f,M:Text("Saved templates","Mentett template-ek"),0,12,200,365)
        f.details=M:EditorSection(f,M:Text("Template details","Template adatai"),216,12,450,260)
        f.list=M:EditorScroll(f.library,10,16,180,300,48);f.list.plain=true
        f.new=M:EditorButton(f.library,M:Text("New template","Új template"),10,330,180,function()M:RequestPremadeTemplateEdit(nil,true)end)
        f.restore=M:EditorButton(f.library,M:Text("Restore missing WotLK templates","Hiányzó WotLK template-ek"),10,360,180,function()M:RestorePremadeStockTemplates()end)
        M:EditorTip(f.restore,M:Text("Restore deleted stock templates. Existing edits and your default are retained.","A törölt gyári template-ek visszaállítása. A meglévő módosítások és saját alapértelmezés megmarad."))
        f.nameLabel=M:EditorLabel(f.details,M:Text("Template name","Template neve"),12,18,200)
        -- Use the same complete native EditBox widget as ordinary EC inputs.
        -- Its OnTextChanged forwards text, without depending on an optional user flag.
        local inputGui=LibStub("AceGUI-3.0",true)
        local function input(parent,width)
            local c=inputGui:Create(M:InputWidgetControl("input"));c:SetLabel("");c:DisableButton(true);c:SetWidth(width);c.frame:SetParent(parent);c.frame:Show()
            local edit=c.editbox;M:StyleFont(edit,nil,{.88,.9,.92});edit:EnableMouse(true)
            if edit.EnableKeyboard then edit:EnableKeyboard(true)end
            return c,edit
        end
        f.numericOnly=true;f.nameControl,f.name=input(f.details,400);f.nameControl:SetMaxLetters(80)
        f.nameControl:SetCallback("OnTextChanged",function(_,_,text)if not f.refreshing and f.name:HasFocus()then M:EditPremadeTemplateField("name",text)end end)
        f.raidLabel=M:EditorLabel(f.details,"Raid",12,76,200)
        f.sizeLabel=M:EditorLabel(f.details,M:Text("Capacity","Kapacitás"),240,76,150)
        f.raid=M:EditorDropdown(f.details,12,94,220,function(id)M:EditPremadeTemplateField("raid",id)end)
        f.size=M:EditorDropdown(f.details,240,94,150,function(n)M:EditPremadeTemplateField("size",n)end)
        f.modeLabel=M:EditorLabel(f.details,M:Text("Difficulty goal","Tervezett nehézség"),12,140,200)
        f.mode=M:EditorDropdown(f.details,12,160,220,function(value)M:EditPremadeTemplateField("difficulty",value)end)
        f.strategyLabel=M:EditorLabel(f.details,M:Text("Strategy","Stratégia"),240,140,200)
        f.strategy=M:EditorDropdown(f.details,240,160,220,function(value)M:EditPremadeTemplateField("strategy",value)end)
        local raids,raidOrder={},{};for _,item in ipairs(M:PremadeRaidChoices())do raids[item.value]=item.text;raidOrder[#raidOrder+1]=item.value end
        f.raid:SetList(raids,raidOrder)
        f.ranges={}
        for _,field in ipairs({"tanks","healers"})do
            local key=field;local r={};f.ranges[key]=r
            r.label=M:EditorLabel(f.details,key=="tanks"and M:Text("Tank target","Tank célérték")or M:Text("Healer target","Healer célérték"),12,140,200)
            r.control,r.edit=input(f.details,100);r.control:SetMaxLetters(2)
            r.control:SetCallback("OnEnterPressed",function()
                if f.commitInputs()then r.edit:ClearFocus()end;M:RefreshPremadeTemplateUI();return true
            end)
            r.edit:HookScript("OnEditFocusLost",function()if not f.refreshing and f:IsShown()then f.commitInputs();M:RefreshPremadeTemplateUI()end end)
        end
        f.commitInputs=function()
            return M:CommitPremadeTemplateCounts(tonumber(f.ranges.tanks.edit:GetText()),tonumber(f.ranges.healers.edit:GetText()))
        end
        f.summary=M:EditorLabel(f.details,"",12,210,400)
        f.defaultLabel=M:EditorLabel(f.details,"",12,236,400)
        f.actions={
            M:EditorButton(f,M:Text("Save","Mentés"),0,0,100,function()if f.commitInputs()then M:SavePremadeTemplateEdit(false)else M:RefreshPremadeTemplateUI()end end),
            M:EditorButton(f,M:Text("Copy","Másolat"),0,0,100,function()if f.commitInputs()then M:SavePremadeTemplateEdit(true)else M:RefreshPremadeTemplateUI()end end),
            M:EditorButton(f,M:Text("Set as default","Legyen alapértelmezett"),0,0,100,function()M:SetDefaultPremadeTemplate(M:PremadeTemplateEditorState().id)end),
            M:EditorButton(f,M:Text("Delete","Törlés"),0,0,100,function()M:DeletePremadeTemplateEdit(false)end),
        }
        f.confirm=M:EditorLabel(f,"",0,0,400)
        f.savePending=M:EditorButton(f,M:Text("Save and continue","Mentés és tovább"),0,0,130,function()if f.commitInputs()then M:ResolvePremadeTemplateEdit("save")else M:RefreshPremadeTemplateUI()end end)
        f.discard=M:EditorButton(f,M:Text("Discard changes","Módosítások elvetése"),0,0,130,function()M:ResolvePremadeTemplateEdit("discard")end)
        f.cancel=M:EditorButton(f,M:Text("Cancel","Mégse"),0,0,90,function()local e=M:PremadeTemplateEditorState();e.pending=nil;e.delete=nil;M:RefreshPremadeTemplateUI()end)
        f.deleteConfirm=M:EditorButton(f,M:Text("Delete template","Template törlése"),0,0,130,function()M:DeletePremadeTemplateEdit(true)end)
        f.status=M:EditorLabel(f,"",0,0,600)
        f.note=M:EditorLabel(f,M:Text("Save keeps raid plans unchanged. Select and apply the template in Premade.","A mentés nem ír át raidtervet. A Premade-ben válaszd ki, majd alkalmazd a template-et."),0,0,600)
        f.refresh=function()
            if f.refreshing then return end;f.refreshing=true
            local e=M:PremadeTemplateEditorState();local t=e.draft;local d=M:ManagementSettings();local list,order=M:PremadeTemplateChoices()
            local width=math.max(240,f:GetWidth());local stacked=width<650;local left=stacked and width or math.min(220,width*.30);local x=stacked and 0 or left+16;local right=stacked and width or width-x
            local top=stacked and 214 or 12;local split=right>=380;local inner=right-24;local column=split and(inner-12)/2 or inner
            place(f.library,f,0,12,left,stacked and 186 or 404)
            place(f.list,f.library,10,16,left-20,stacked and 120 or 306);f.list.slider:SetHeight(f.list:GetHeight())
            place(f.list.slider,f.list, f.list:GetWidth()-14,0,14,f.list:GetHeight())
            place(f.new,f.library,10,stacked and 148 or 336,(left-28)/2,26)
            place(f.restore,f.library,18+(left-28)/2,stacked and 148 or 336,(left-28)/2,26)
            f.restore:SetText(M:Text("WotLK restore","WotLK alapok"))
            local rows={};for _,id in ipairs(order)do rows[#rows+1]={id=id,data=M:PremadeTemplates()[id]}end
            M:EditorRows(f.list,rows,function(b,row)
                if not b.name then b:SetText("");b.name=M:EditorLabel(b,"",5,4,150);b.detail=M:EditorLabel(b,"",5,25,150,10);b.name:SetWordWrap(false);b.detail:SetWordWrap(false)end
                b.name:SetWidth(left-52);b.detail:SetWidth(left-52);b.name:SetText((row.id==d.defaultTemplate and __m("|cffd7b56d*|r ")or "")..row.data.name)
                b.detail:SetText(row.data.size.." "..(row.data.difficulty or "N").." | "..row.data.tanks..__m(" Tank / ")..row.data.healers..__m(" Healer")..(row.data.originID and __m(" | WotLK")or ""))
                M:EditorSelectedRow(b,e.id==row.id);b:SetScript("OnClick",function()M:RequestPremadeTemplateEdit(row.id,false)end)
                M:EditorTip(b,row.data.name..(row.data.note and "\n"..M:Text(row.data.noteEN or row.data.note,row.data.note)or "")..(row.id==d.defaultTemplate and M:Text("\nDefault for new plans","\nÚj tervek alapértelmezettje")or ""))
            end)
            local raidY=78;local sizeY=split and raidY or raidY+58;local modeY=sizeY+60;local strategyY=split and modeY or modeY+58
            local rangesY=strategyY+64;local healerY=split and rangesY or rangesY+60;local detailsHeight=healerY+120
            place(f.details,f,x,top,right,detailsHeight)
            place(f.nameControl.frame,f.details,12,36,inner,26);f.nameControl:SetWidth(inner);if not f.name:HasFocus()then f.nameControl:SetText(t.name or "")end
            place(f.raidLabel,f.details,12,raidY,column);place(f.raid.frame,f.details,12,raidY+18,column)
            place(f.sizeLabel,f.details,split and column+24 or 12,sizeY,column);place(f.size.frame,f.details,split and column+24 or 12,sizeY+18,column)
            f.raid:SetWidth(column);f.size:SetWidth(column);f.raid:SetValue(t.raid)
            local sizes,sizeOrder={},{};for _,n in ipairs(M:PremadeSizes(t.raid))do sizes[n]=tostring(n)..M:Text(" players"," fő");sizeOrder[#sizeOrder+1]=n end;f.size:SetList(sizes,sizeOrder);f.size:SetValue(t.size)
            place(f.modeLabel,f.details,12,modeY,column);place(f.mode.frame,f.details,12,modeY+18,column);f.mode:SetWidth(column)
            local modes,modeOrder=M:PremadeTemplateModes(t.raid);f.mode:SetList(modes,modeOrder);f.mode:SetValue(t.difficulty or "N")
            local strategyX=split and column+24 or 12
            place(f.strategyLabel,f.details,strategyX,strategyY,column);place(f.strategy.frame,f.details,strategyX,strategyY+18,column);f.strategy:SetWidth(column)
            local strategies,strategyOrder=M:PremadeTemplateStrategies(t.raid,t.difficulty or "N");f.strategy:SetList(strategies,strategyOrder);f.strategy:SetValue(t.strategy or "regular")
            for i,key in ipairs({"tanks","healers"})do
                local r=f.ranges[key];local rx=split and(i-1)*(column+12)+12 or 12;local ry=key=="tanks"and rangesY or healerY
                local countWidth=math.min(100,column)
                place(r.label,f.details,rx,ry,column);place(r.control.frame,f.details,rx,ry+21,countWidth,26);r.control:SetWidth(countWidth)
                if not r.edit:HasFocus()then r.control:SetText(tostring(t[key]or 0))end
            end
            place(f.summary,f.details,12,healerY+62,inner);f.summary:SetText((t.tanks or 0)..__m(" Tank / ")..(t.healers or 0)..__m(" Healer / ")..math.max(0,(t.size or 0)-(t.tanks or 0)-(t.healers or 0))..__m(" DPS"))
            place(f.defaultLabel,f.details,12,healerY+87,inner);f.defaultLabel:SetText(e.id==d.defaultTemplate and M:Text("Default for new plans","Új tervek alapértelmezettje")or M:Text("Saved separately from the default","Az alapértelmezéstől külön szerkeszthető"))
            local actionTop=top+detailsHeight+12;local columns=right>=560 and 3 or(right>=320 and 2 or 1);local actionWidth=(right-(columns-1)*8)/columns
            for i,b in ipairs(f.actions)do place(b,f,x+((i-1)%columns)*(actionWidth+8),actionTop+math.floor((i-1)/columns)*32,actionWidth,26)end
            local valid=M:ValidPremadeTemplate(t);enabled(f.actions[1],valid);enabled(f.actions[2],valid)
            enabled(f.actions[3],e.id and not e.dirty and e.id~=d.defaultTemplate);enabled(f.actions[4],e.id and #order>1)
            local y=actionTop+math.ceil(#f.actions/columns)*32+8
            local confirm=e.pending or e.delete
            M:Visible(f.confirm,confirm);M:Visible(f.savePending,e.pending~=nil);M:Visible(f.discard,e.pending~=nil);M:Visible(f.deleteConfirm,e.delete);M:Visible(f.cancel,confirm)
            if confirm then
                local replacement;for _,id in ipairs(order)do if id~=e.id then replacement=M:PremadeTemplates()[id].name;break end end
                f.confirm:SetText(e.pending and M:Text("Unsaved changes. Save, discard or cancel?","Mentetlen módosítások. Mentés, elvetés vagy mégse?")or M:Text("Delete template? Saved raid plans remain.","Törlöd a template-et? A mentett raidtervek megmaradnak.")..(e.id==d.defaultTemplate and M:Text(" New default: "," Új alapértelmezett: ")..tostring(replacement)or ""))
                place(f.confirm,f,x,y,right,48);y=y+50
                local buttons=e.pending and {f.savePending,f.discard,f.cancel}or {f.deleteConfirm,f.cancel}
                for i,b in ipairs(buttons)do place(b,f,x+((i-1)%columns)*(actionWidth+8),y+math.floor((i-1)/columns)*32,actionWidth,26)end
                enabled(f.savePending,valid);y=y+math.ceil(#buttons/columns)*32+8
            end
            place(f.status,f,x,y,right,40);f.status:SetText(e.status or(e.dirty and M:Text("Unsaved template changes","Mentetlen template-módosítások")or ""));y=y+44
            place(f.note,f,0,math.max(y,stacked and 0 or 392),width,48)
            w:SetHeight(math.max(y,stacked and 0 or 392)+52);f.refreshing=nil
        end
        f:HookScript("OnHide",function()for _,e in ipairs({f.name,f.ranges.tanks.edit,f.ranges.healers.edit})do M:ReleaseInputFocus(e,true)end end)
        local function ownsInputs()return M.premadeTemplateUI==f end
        local function bindInputs()
            for _,edit in ipairs({f.name,f.ranges.tanks.edit,f.ranges.healers.edit})do
                local e=edit;M:BindInputFocus(e,ownsInputs,function()return e.backdrop or e end)
            end
        end
        f:HookScript("OnShow",bindInputs)
        w.OnAcquire=function()M.premadeTemplateUI=f;bindInputs();f:Show();f.refresh()end
        w.OnRelease=function()f:Hide();if M.premadeTemplateUI==f then M.premadeTemplateUI=nil end end
        w.OnWidthSet=f.refresh;w.SetText=f.refresh
        w.SetFontObject=function()end;w.SetColor=function()end;w.SetImage=function()end;w.SetImageSize=function()end
        return gui:RegisterAsWidget(w)
    end,1)end
    return kind
end
