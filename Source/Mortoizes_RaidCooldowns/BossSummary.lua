local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local function phase(rule,m,mode)
    if rule.prepareRes then return 1,-1 end
    if rule.transfer then return rule.families[1]=="HYST" and 4 or 1,0 end
    if rule.burst then local burst=m:BurstMode(rule,mode);if burst=="pull" then return 1,m:BurstDelay(rule,mode) elseif burst=="manual" then return 4,0 end end
    if rule.timer or rule.event or rule.stage or rule.burst and m:BurstMode(rule,mode)=="stage" then return 2,0 end
    if rule.combatRes or rule.threshold then return 3,0 end
    return 4,0
end
function M:BossSummaryTiming(rule,boss,mode)
    if rule.shout then return self:Text("Maintain buff","Buff fenntartása") end
    if rule.burst then
        if self:BurstMode(rule,mode)=="pull" then return "Pull +"..self:BurstDelay(rule,mode).."s" end
        if self:BurstMode(rule,mode)=="stage" then return "DBM stage "..tostring(rule.burstValue) end
        if self:BurstMode(rule,mode)=="manual" then return self:Text("Manual /mrc hero","Kézi /mrc hero") end
    end
    if rule.timer then return (GetSpellInfo(rule.timer) or rule.timer)..string.format(" %+.0fs",rule.offset or 0) end
    if rule.combatRes then return self:Text("Tank / healer down","Tank / healer halál") end
    if rule.prepareRes then return self:Text("Before pull","Pull előtt") end
    if rule.manaReserve then return self:Text("Manual mana reserve","Kézi mana-tartalék") end
    if rule.support=="mana" then return (boss=="LichKing" and self:Text("First: DBM 1.5; then ","Első: DBM 1.5; utána ") or "").."Mana <="..self:EncounterManaThreshold(boss,mode).."%" end
    if rule.threshold then return "HP <"..self:SupportThreshold(rule).."%" end
    if rule.transfer then return rule.families[1]=="HYST" and self:Text("Own cooldown","Saját CD") or self:Text("Pull / own cooldown","Pull / saját CD") end
    if rule.manual then return self:Text("Manual","Kézi") end
    local spell=rule.spells and rule.spells[1]
    return spell and (GetSpellInfo(spell) or tostring(spell)) or self:Text("State","Állapot")
end
function M:BossSummaryLiveTask(scope,rule,boss,caster)
    for _,t in ipairs(self:LiveAssignmentTasks()) do
        local source=t.supportRuleId and "RaidSupport" or t.autoRule and t.autoRule.boss or boss
        if t.ruleId==rule.id and source==scope and (not caster or t.primary==caster) and t.due and t.state~="FINAL" then return t end
    end
end
function M:BuildBossSummary(bossID)
    local boss=self.catalogBosses[bossID] or self.navigationBosses[bossID];if not boss then return end
    local mode=self:SetupMode(boss.raid);local out={boss=bossID,name=boss.name,mode=mode,rows={}}
    local live=not self.raidSetup and (self.active or self.observedEncounter);out.live=live and live.boss==bossID or false
    out.revision=self.policyRevision or self.revision or 0
    local entries=self:BuildRaidAssignments(boss.raid,true,bossID);local roster=self:SetupData();local ownedTransfers={}
    for _,entry in ipairs(entries) do if entry.boss.id==bossID then for _,row in ipairs(entry.rows) do if row.rule.transfer then ownedTransfers[row.rule.families[1]]=true end end end end
    for _,entry in ipairs(entries) do if entry.boss.id==bossID or entry.boss.support then
        for order,row in ipairs(entry.rows) do local rule=row.rule
            local shadowed=entry.boss.support and rule.transfer and ownedTransfers[rule.families[1]]
            local task=out.live and self:BossSummaryLiveTask(entry.boss.id,rule,bossID)
            if not row.disabled and not shadowed and self:RuleEnabled(rule,mode) and (not rule.generalDefense or not rule.manual or task) then
                local independent=rule.transfer and (rule.families[1]=="MD" or rule.families[1]=="TOT") or rule.prepareRes or rule.support=="mana"
                local sets={row.candidates};if independent then sets={};for _,p in ipairs(row.candidates) do local r=p.guid and roster[p.guid];if r and r.online and not r.dead then sets[#sets+1]={p} end end end
                if not independent and not self.raidSetup and not self:CanEditBossPlan() and self:PlannableTarget(rule) then
                    local others,own={},nil
                    for _,p in ipairs(row.candidates) do if p.guid==self.selfGUID then own=p else others[#others+1]=p end end
                    if own then sets={};if #others>0 then sets[1]=others end;sets[#sets+1]={own,personal=true} end
                end
                for _,providers in ipairs(sets) do
                    local independent=independent or providers.personal
                    local people,details,families,targets={},{},{},{};local familySeen={}
                    local caster=independent and providers[1].guid or providers[1] and providers[1].guid
                    local controls=self:PlanTargetControls(entry.boss.id,rule,caster,roster,mode)
                    for _,p in ipairs(providers) do
                        local first,later
                        if rule.transfer then first=self:TransferTarget(rule,p.guid,false,roster,mode);later=self:TransferTarget(rule,p.guid,true,roster,mode) end
                        if not rule.transfer or first or self:PlannableTarget(rule) then
                            local family=p.family or rule.families[1];local name=p.name..(p.confirmed and "" or " [?]")
                            people[#people+1]=(not independent and (#people+1)..". " or "")..name
                            if not familySeen[family] then familySeen[family]=true;families[#families+1]=self.warningNames[family] or self:FamilyName(family) end
                            local target=first and roster[first] and roster[first].name
                            if family=="MD" or family=="TOT" then
                                local pull=controls[1];target=target or pull and pull.selected~="" and pull.selected or "?"
                                if pull and pull.selected~="" then target=target..self:Text(" (manual)"," (kézi)") end
                                if family=="TOT" then local c=controls[2];target="Pull: "..target.."\nIn Combat: "..(c and c.selected~="" and c.selected..self:Text(" (manual)"," (kézi)") or "Auto: "..(c and c.guess or "?")..(c and c.estimated and " [?]" or "")) end
                            elseif family=="HYST" then
                                local c=controls[1];target=target or c and c.selected~="" and c.selected or "?"
                                target=c and c.selected~="" and target..self:Text(" (manual)"," (kézi)") or "Auto: "..target.." [?]"
                            end
                            if target then targets[#targets+1]=target end
                            details[#details+1]=people[#people].." - "..(self.warningNames[family] or self:FamilyName(family))..(target and " -> "..target or "")
                        end
                    end
                    if #people>0 then
                        local target=#targets>0 and table.concat(targets,"; ") or ({raid="Raid",tank="Tank",event=self:Text("Event target","Esemény célpontja"),healer="Healer",fallen="Tank / healer",self=self:Text("Self","Saját"),enemy=self:Text("Enemy","Ellenség")})[rule.target] or rule.target
                        if rule.support=="mana" and not rule.manaExtra then
                            target=providers[1].family=="MT" and self:ManaTideRecipientLabel(caster,roster) or controls[1] and controls[1].selected~="" and controls[1].selected or self:Text("Unassigned (manual only)","Nincs kiosztva (csak kézi)")
                        end
                        if rule.manaExtra and not rule.manaReserve then target=rule.manaSmart and self:Text("Smart raid targets (up to 3 / tick)","Smart raidcélpontok (max. 3 / tick)") or roster[caster].name end
                        if not rule.transfer and controls[1] then local c=controls[1]
                            if c.selected~="" and c.selected~="@healer" and c.selected~="@tank" then target=c.selected..self:Text(" (manual)"," (kézi)")
                            elseif c.guess then target="Auto: "..c.guess..(not rule.prepareRes and " [?]" or "") end
                        end
                        for _,c in ipairs(controls) do if c.invalid then target=target.." |cffe19292[!]|r";break end end
                        local section,at=phase(rule,self,mode)
                        local item={key=entry.boss.id..":"..rule.id..(independent and ":"..caster or ""),scope=entry.boss.id,ruleID=rule.id,caster=caster,mode=mode,controls=controls,section=section,kind=section,at=at,order=order,
                            when=self:BossSummaryTiming(rule,bossID,mode),call=table.concat(families," / "),players=table.concat(people,"\n"),target=target,label=rule.label,note=rule.note,detail=table.concat(details,"\n"),independent=independent}
                        local current=out.live and self:BossSummaryLiveTask(entry.boss.id,rule,bossID,independent and caster)
                        if current then local belongs=false;for _,p in ipairs(providers) do if p.guid==current.primary then belongs=true end end;if not belongs then current=nil end end
                        if current then item.when=string.format("%+.1fs",current.due-GetTime());item.at=current.due;item.players=(not independent and "1. " or "")..self:DisplayName(current.primary)..(current.backup and "\n2. "..self:DisplayName(current.backup) or "");item.target=current.target end
                        if independent and rule.transfer then item.detail=item.detail.."\n"..self:Text("Each caster repeats on their own cooldown; no provider rotation.","Minden kiosztó a saját cooldownján ismétel; nincs kiosztói rotáció.") end
                        for _,c in ipairs(controls) do item.detail=item.detail.."\n"..c.label..": "..(c.selected~="" and c.selected or "Auto: "..(c.guess or "?")).."\n"..c.reason end
                        out.rows[#out.rows+1]=item
                    end
                end
            end
        end
    end end
    local expanded={}
    for _,item in ipairs(out.rows)do local scope=self.catalogBosses[item.scope];local rule=scope and scope.rules[tonumber(item.ruleID)]
        if rule and rule.parallel then
            local found=false
            if out.live then for _,t in ipairs(self:LiveAssignmentTasks())do if t.ruleId==rule.id and t.autoRule==rule and t.due and t.state~="FINAL"then
                local copy=self:Copy(item);copy.key=item.key..":"..t.id;copy.caster=t.primary;copy.players=t.primary and self:DisplayName(t.primary)or self:Text("No available external","Nincs elérhető external");copy.target=self:MarkedRecipient(t.target);copy.controls={};copy.when=string.format("%+.1fs",t.due-GetTime());copy.at=t.due;copy.independent=true;expanded[#expanded+1]=copy;found=true
            end end end
            if not found then
                item.players=item.players:gsub("%d+%. ","");item.target=self:Text("Simultaneous targets; healer first","Egyszerre érintett célpontok; healer első");item.detail=item.detail.."\n"..self:Text("One available caster per marked target. Existing DBM/raid marks retained; no rotation.","Jelölt célpontonként egy elérhető caster. Meglévő DBM/raid mark megmarad; nem rotáció.");expanded[#expanded+1]=item
            end
        else expanded[#expanded+1]=item end
    end
    out.rows=expanded
    table.sort(out.rows,function(a,b) if a.section~=b.section then return a.section<b.section end;if a.at~=b.at then return a.at<b.at end;if a.order~=b.order then return a.order<b.order end;return a.key<b.key end)
    return out
end
function M:OpenBossTargetMenu(button)
    local row=button.row;local controls=row and row.controls
    if not controls or #controls==0 or not self:CanEditBossPlan(row.scope,row.ruleID,row.caster)then return false end
    local function selectControl(control)
        local items={};for _,choice in ipairs(control.choices)do items[#items+1]={text=(choice.value==control.selected and "* "or "")..choice.label,value=choice.value}end
        M:EditorChoice(button,control.label,items,function(value)
            M:SetBossPlanTarget(row.scope,row.ruleID,row.caster,control.field,value,row.mode);M:ShowBossSummary(M.bossSummaryID)
        end)
    end
    if #controls==1 then selectControl(controls[1])else
        local items={};for i,c in ipairs(controls)do items[#items+1]={text=c.label,value=i}end
        self:EditorChoice(button,self:Text("Target assignment","Célpont kiosztása"),items,function(i)selectControl(controls[i])end)
    end
    return true
end
function M:ShowBossSummary(bossID,anchor)
    local data=self:BuildBossSummary(bossID);if not data then return false end
    local f=self.bossSummaryFrame;self.db.bossSummary=self.db.bossSummary or {scale=1};local d=self.db.bossSummary
    if not f then
        f=self:CreateReadOnlyWindow("MRC_BossSummary",self.title,620,220);self.bossSummaryFrame=f;f.rows={};f.headings={};f.groups={}
        f.context=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.context:SetPoint("TOPLEFT",f,"TOPLEFT",10,-34);f.context:SetWidth(590);f.context:SetJustifyH("LEFT");self:StyleFont(f.context,11)
        f.scroll=CreateFrame("ScrollFrame","MRC_BossSummaryScroll",f,"UIPanelScrollFrameTemplate");f.scroll:SetPoint("TOPLEFT",f,"TOPLEFT",10,-74);f.scroll:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-28,25)
        f.content=CreateFrame("Frame",nil,f.scroll);f.content:SetWidth(576);f.content:SetHeight(1);f.scroll:SetScrollChild(f.content)
        local E=ElvUI and ElvUI[1];local S=E and E.GetModule and E:GetModule("Skins",true);local bar=f.scroll.ScrollBar or _G.MRC_BossSummaryScrollScrollBar
        if S and S.HandleScrollBar and bar then S:HandleScrollBar(bar) end
        for i,h in ipairs({self:Text("When","Mikor"),"Call",self:Text("Who / order","Ki / sorrend"),self:Text("Target","Cél")}) do
            local text=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");text:SetPoint("TOPLEFT",f,"TOPLEFT",({10,126,267,443})[i],-56);text:SetText(__m("|cffd7b56d")..h..__m("|r"));self:StyleFont(text,11);f.headings[i]=text
        end
        f.footer=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.footer:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",10,6);f.footer:SetWidth(590);f.footer:SetJustifyH("LEFT");self:StyleFont(f.footer,11)
        f.providerMeasure=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");if f.providerMeasure.SetWordWrap then f.providerMeasure:SetWordWrap(false) end;f.providerMeasure:Hide()
        f.header:SetScript("OnDragStop",function() f:StopMovingOrSizing();local p,_,rp,x,y=f:GetPoint();d.point=p;d.relativePoint=rp;d.x=x;d.y=y end)
        f:HookScript("OnHide",function() if M.bossTargetMenu and UIDROPDOWNMENU_OPEN_MENU==M.bossTargetMenu and CloseDropDownMenus then CloseDropDownMenus() end end)
    end
    self.bossSummaryID=bossID;f.anchor=anchor or f.anchor;f.data=data
    local menuRow=self.bossTargetMenu and self.bossTargetMenu.row
    if menuRow and not self:CanEditBossPlan(menuRow.scope,menuRow.ruleID,menuRow.caster) and UIDROPDOWNMENU_OPEN_MENU==self.bossTargetMenu and CloseDropDownMenus then CloseDropDownMenus() end
    -- Keep the fresh model/controls, but do not remeasure and reanchor an
    -- unchanged table every second. Actual countdown/target/rights/font changes
    -- are part of this exact scalar comparison and still render immediately.
    local E=ElvUI and ElvUI[1];local general=E and E.db and E.db.general;local media=E and E.media
    local visual={bossID,data.name,data.mode,data.live,self.raidSetup and self.raidSetup.size or false,d.scale or 1,
        self.db.language or "",media and media.normFont or "",general and general.fontSize or 12,general and general.fontStyle or "",
        UIParent.GetWidth and UIParent:GetWidth()or 1920,UIParent.GetHeight and UIParent:GetHeight()or 1080}
    for i,row in ipairs(data.rows)do
        visual[#visual+1]=row.key;visual[#visual+1]=row.section;visual[#visual+1]=row.when;visual[#visual+1]=row.call
        visual[#visual+1]=row.players;visual[#visual+1]=row.target or "?";visual[#visual+1]=#row.controls>0
        visual[#visual+1]=#row.controls>0 and self:CanEditBossPlan(row.scope,row.ruleID,row.caster)or false
        local b=f.rows[i];if b then b.row=row;b.targetButton.row=row end
    end
    local previous=f.summaryVisual;local unchanged=previous and #previous==#visual
    if unchanged then for i,value in ipairs(visual)do if previous[i]~=value then unchanged=false;break end end end
    f.summaryVisual=visual
    if unchanged then
        if not f:IsShown()then self:ShowToolWindow(f)end
        self.bossSummaryRefreshAt=GetTime()+1;return true
    end
    f.header:SetText(data.name..__m(" - RL ")..self:Text("plan","terv"));f:SetScale(d.scale or 1)
    if not f.summaryPositioned then f:ClearAllPoints();if d.point then f:SetPoint(d.point,UIParent,d.relativePoint,d.x,d.y) elseif anchor then f:SetPoint("TOPLEFT",anchor,"TOPRIGHT",8,0) else f:SetPoint("CENTER",UIParent,"CENTER",0,0) end;f.summaryPositioned=true end
    local modeText=({"10 N","25 N","10 HC","25 HC"})[data.mode] or "?";local zone=self.catalogRaids[self.navigationBosses[bossID] and self.navigationBosses[bossID].raid or ""]
    if zone and zone.kind=="party" then modeText=data.mode==2 and "5 HC" or "5 N" end
    f.context:SetText((data.live and "LIVE" or self.raidSetup and "TEST "..self.raidSetup.size or self:Text("PREVIEW","ELŐNÉZET")).." | "..modeText.." | "..#data.rows..self:Text(" calls"," call"))
    local E=ElvUI and ElvUI[1];local size=E and E.db and E.db.general and E.db.general.fontSize or 12;local y,section=0,nil
    -- Provider rows break only at the explicit numbered line boundaries. Grow
    -- the provider column when a profile font/name needs more than the base width.
    local providerWidth=170;self:StyleFont(f.providerMeasure)
    if f.providerMeasure.GetStringWidth then for _,row in ipairs(data.rows) do for line in (row.players.."\n"):gmatch("(.-)\n") do
        f.providerMeasure:SetText(line);providerWidth=math.max(providerWidth,math.ceil(f.providerMeasure:GetStringWidth())+4)
    end end end
    local screenWidth=UIParent.GetWidth and UIParent:GetWidth() or 1920;if screenWidth<1 then screenWidth=1920 end
    local growth=math.min(providerWidth-170,math.max(0,(screenWidth-20)/(d.scale or 1)-620));local width=576+growth
    f:SetWidth(620+growth);f.content:SetWidth(width);f.context:SetWidth(590+growth);f.footer:SetWidth(590+growth)
    f.headings[4]:ClearAllPoints();f.headings[4]:SetPoint("TOPLEFT",f,"TOPLEFT",443+growth,-56)
    for i,row in ipairs(data.rows) do
        if section~=row.section then section=row.section;local h=f.groups[section]
            if not h then h=f.content:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");f.groups[section]=h end
            self:StyleFont(h);h:ClearAllPoints();h:SetPoint("TOPLEFT",f.content,"TOPLEFT",0,-y);h:SetText(__m("|cffd7b56d")..({"Pull","Event","Panic",self:Text("General","Általános")})[section]..__m("|r"));h:Show();h.mrcUsed=true;y=y+size+8
        end
        local b=f.rows[i]
        if not b then
            b=CreateFrame("Frame",nil,f.content);f.rows[i]=b;b:SetWidth(576);b:EnableMouse(true);b.text={}
            for col=1,4 do local text=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");text:SetJustifyH("LEFT");text:SetJustifyV("TOP");text:SetPoint("TOPLEFT",b,"TOPLEFT",({0,116,257,433})[col],-3);text:SetWidth(({110,135,170,140})[col]);if text.SetWordWrap then text:SetWordWrap(col~=3) end;if text.SetNonSpaceWrap then text:SetNonSpaceWrap(col~=3) end;self:StyleFont(text);b.text[col]=text end
            b.providers={b.text[3]}
            b.targetButton=CreateFrame("Button",nil,b);b.targetButton:SetPoint("TOPRIGHT",b,"TOPRIGHT",0,-2);b.targetButton:SetSize(18,18);self:StyleButton(b.targetButton);b.targetButton:SetText(__m("v"));b.targetButton:SetScript("OnClick",function(button) M:OpenBossTargetMenu(button) end)
            b:SetScript("OnEnter",function(button) if GameTooltip then local r=button.row;GameTooltip:SetOwner(button,"ANCHOR_RIGHT");GameTooltip:SetText(r.label or r.call);GameTooltip:AddLine(r.when.." | "..r.call,1,1,1,true);GameTooltip:AddLine(r.detail or r.players,1,1,1,true);GameTooltip:AddLine(tostring(r.target or "?"),0.46,0.72,0.91,true);if r.note then GameTooltip:AddLine(M:LocalizeDisplay(r.note),1,1,1,true) end;GameTooltip:Show() end end)
            b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        end
        b.row=row;b.targetButton.row=row
        b:SetWidth(width);b.text[3]:SetWidth(170+growth);b.text[4]:ClearAllPoints();b.text[4]:SetPoint("TOPLEFT",b,"TOPLEFT",433+growth,-3)
        local editable=#row.controls>0
        if editable then b.targetButton:Show();if self:CanEditBossPlan(row.scope,row.ruleID,row.caster) then b.targetButton:Enable() else b.targetButton:Disable() end else b.targetButton:Hide() end
        b.text[4]:SetWidth(editable and 118 or 140)
        local height=math.max(24,size+8);local values={row.when,row.call,row.players,"|cff76b8e7"..tostring(row.target or "?").."|r"}
        for col,text in ipairs(b.text) do if col~=3 then self:StyleFont(text);text:SetHeight(0);text:SetText(values[col]);height=math.max(height,math.ceil(text:GetStringHeight())+8) end end
        -- In the 3.3.5 client a non-wrapping FontString can truncate even an
        -- explicit newline. Each provider gets its own single-line region.
        local count,providerY=0,3
        for line in (row.players.."\n"):gmatch("(.-)\n") do
            count=count+1;local text=b.providers[count]
            if not text then text=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");b.providers[count]=text;text:SetJustifyH("LEFT");text:SetJustifyV("TOP");if text.SetWordWrap then text:SetWordWrap(false) end;if text.SetNonSpaceWrap then text:SetNonSpaceWrap(false) end end
            self:StyleFont(text);text:SetWidth(170+growth);text:SetHeight(0);text:SetText(line)
            local lineHeight=math.max(size+2,math.ceil(text:GetStringHeight()))
            text:ClearAllPoints();text:SetPoint("TOPLEFT",b,"TOPLEFT",257,-providerY);text:SetHeight(lineHeight);text:Show();providerY=providerY+lineHeight+2
        end
        for n=count+1,#b.providers do b.providers[n]:Hide() end
        height=math.max(height,providerY+3)
        for col,text in ipairs(b.text) do if col~=3 then text:SetHeight(height-6) end end
        b:ClearAllPoints();b:SetPoint("TOPLEFT",f.content,"TOPLEFT",0,-y);b:SetHeight(height);b:Show();y=y+height
    end
    for _,h in pairs(f.groups) do if not h.mrcUsed then h:Hide() end;h.mrcUsed=nil end
    for i=#data.rows+1,#f.rows do f.rows[i]:Hide() end
    f.content:SetHeight(math.max(1,y));f.footer:SetText(#data.rows==0 and self:Text("No available assignments.","Nincs elérhető kiosztás.") or self:Text("Pull > Event > Panic > General | v: target. Own: local edit; others: RL/Assist. Before combat.","Pull > Event > Panic > Általános | v: célpont. Saját: helyi; mások: RL/Assist. Harc előtt."))
    local screen=UIParent.GetHeight and UIParent:GetHeight() or 1080;if screen<1 then screen=1080 end
    f:SetHeight(math.min(math.max(144,y+104),math.min(380,screen/(d.scale or 1)-60)));if not f:IsShown()then self:ShowToolWindow(f)else self:OpaqueToolWindow(f)end;self.bossSummaryRefreshAt=GetTime()+1;return true
end
function M:ToggleBossSummary(bossID,anchor)
    local f=self.bossSummaryFrame
    if f and f:IsShown() and self.bossSummaryID==bossID then f:Hide();return end
    return self:ShowBossSummary(bossID,anchor)
end
function M:UpdateBossSummary(now)
    local f=self.bossSummaryFrame
    if f and f:IsShown() and self.db.enabled and now>=(self.bossSummaryRefreshAt or 0) then self:ShowBossSummary(self.bossSummaryID) end
end
