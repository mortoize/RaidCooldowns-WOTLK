local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local short={"War","Rog","Pri","Dru","Pal","Hun","Mag","Wlk","Sha","DK"}
local blessing={19742,19740,20217,20911}
local auraIDs={465,7294,19746,19876,19888,19891,32223}
local rowHeight=64
function M:ChoosePaladinAssignment(anchor,plan,p,cid,target,aura)
    self:EditPaladinCell(plan,p.name,cid,target,aura);self:RefreshPaladinOverview()
end
function M:RestorePaladinOverviewPlan()
    if InCombatLockdown()or not self.raidSetup and not self:PaladinWriteGate(true)then return false end
    if self.raidSetup then self.raidSetup.ppMatrix=nil else self:ApplyPaladinPlan(false,nil,true)end
    self.ppViewDirty=true;self:RefreshUI(true);self:RefreshPaladinOverview();return true
end
function M:RefreshPaladinOverview()
    local f=self.paladinFrame;if not f or not f:IsShown()then return end
    local plan=self:BuildPaladinPlan();local data=self:PaladinMatrixData(plan);local present={};for _,r in ipairs(plan.players)do present[self.ppClasses[r.class]]=true end
    local columns={};for cid=1,10 do if present[cid]then columns[#columns+1]=cid end end;columns[#columns+1]=0
    local width=208+#columns*62;local count=math.max(1,#plan.providers);f:SetSize(width,154+count*rowHeight);f.section:SetSize(width-20,36+count*rowHeight);self:EditorWindowStyle(f,"PallyPower - "..self:Text("Assignments","Kiosztás"))
    for _,h in ipairs(f.headings)do h:Hide()end
    for j,cid in ipairs(columns)do local h=f.headings[j];if not h then h=self:EditorLabel(f,"",0,68,58,11);f.headings[j]=h end;h:ClearAllPoints();h:SetPoint("TOPLEFT",f,"TOPLEFT",190+(j-1)*62,-68);h:SetText(cid==0 and __m("Aura")or short[cid]);h:SetJustifyH("CENTER");self:StyleFont(h,11,{215/255,181/255,109/255});h:Show()end
    for _,row in ipairs(f.rows)do row:Hide()end
    for i,p in ipairs(plan.providers)do
        local row=f.rows[i];if not row then row=CreateFrame("Frame",nil,f);row.label=self:EditorLabel(row,"",0,7,168);row.spec=self:EditorLabel(row,"",0,27,168,10);row.cells={};row.rule=self:EditorLine(row,0,50,width-40);f.rows[i]=row end
        if not row.addon then row.addon=self:EditorLabel(row,"",0,43,168,9) end
        row:ClearAllPoints();row:SetPoint("TOPLEFT",f,"TOPLEFT",20,-88-(i-1)*rowHeight);row:SetSize(width-40,rowHeight);row.rule:SetWidth(width-40);row.rule:ClearAllPoints();row.rule:SetPoint("TOPLEFT",row,"TOPLEFT",0,-rowHeight+2)
        local record=self:SetupData()[p.guid];local spec=record and(record.spec or self:UtilitySpec(record))or p.role
        row.label:SetText(p.name);row.spec:SetText(({HOLY="Holy",RET="Retribution",PROT="Protection",HEAL="Holy"})[spec]or spec or "?");row.addon:SetText(self:PaladinAddonBadge(p));row:Show();for _,b in ipairs(row.cells)do b:Hide()end
        for j,cid in ipairs(columns)do local isAura=cid==0;local option=self:PaladinCell(plan,p,isAura and nil or cid,nil,isAura,j);local b=row.cells[j]
            if not b then b=self:EditorListRow(row,0,6,30,38);b.rule:Hide();b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("TOP",b,"TOP",0,0);b.icon:SetSize(24,24);b.count=self:EditorLabel(b,"",-8,26,48,9);b.count:SetJustifyH("CENTER");row.cells[j]=b end
            b:ClearAllPoints();b:SetPoint("TOPLEFT",row,"TOPLEFT",184+(j-1)*62,6-18)
            local value=isAura and(data.auras[p.name]or 0)or(data.greater[p.name]and data.greater[p.name][cid]or 0)
            b:SetText(value>0 and ""or "-");if value>0 then b.icon:SetTexture(option.image());b.icon:Show()else b.icon:Hide()end
            local exceptions=not isAura and self:PaladinClassExceptions(data,p.name,cid)or {};b.count:SetText(#exceptions>0 and #exceptions..__m(" kivétel")or "")
            if option.disabled()then b:Disable()else b:Enable()end;b:RegisterForClicks("LeftButtonUp")
            b:SetScript("OnClick",function()M:ChoosePaladinAssignment(b,plan,p,cid,nil,isAura)end)
            self:EditorTip(b,function()local id=isAura and auraIDs[value]or not isAura and self.ppGreaterSpells[value];local text=p.name.." / "..(isAura and "Aura"or "Greater").."\n"..(id and GetSpellInfo(id)or "-");text=text.."\n"..M:PaladinAddonDescription(p);if p.inferred then text=text.."\n"..M:PaladinCapabilityNote(p)end;for _,e in ipairs(exceptions)do text=text.."\n"..e.name..": "..self.ppBlessings[e.blessing]end;return text..M:Text("\nClick: next assignment. Individual exceptions: EC.","\nKattintás: következő kiosztás. Egyéni kivételek: EC.")..(option.disabled()and "\nRead only"or "")end);b:Show()
        end
    end
    local coverage=self:PaladinCoverageSummary(plan,data);f.status:SetWidth(width-40);f.status:SetText(#plan.players..__m(" player - ")..#plan.providers..__m(" Paladin  |  Priority: ")..coverage.priorityComplete.."/"..coverage.total..(self.ppQueue and __m(" | Pending")or ""));if InCombatLockdown()or not self.raidSetup and not self:PaladinWriteGate(true)then f.automatic:Disable()else f.automatic:Enable()end;self:SyncPanelMoverSize(f)
end
function M:OpenPaladinWindow()
    if InCombatLockdown()then self.pendingPaladinWindow=true;return false end
    local f=self.paladinFrame
    if not f then
        f=self:CreateReadOnlyWindow("MRC_PaladinOverview","PallyPower",890,430);self.paladinFrame=f;f:SetPoint("CENTER",UIParent,"CENTER",0,0);self:EditorWindowStyle(f,"PallyPower - Kiosztás")
        f.section=self:EditorSection(f,"Blessings / Auras",10,54,870,340);self:EditorLabel(f,"Paladin",20,68,160,11);f.rows={};f.headings={};f.status=self:EditorLabel(f,"",20,0,850,11);f.status:ClearAllPoints();f.status:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",20,12);f.automatic=self:EditorButton(f,self:Text("Automatic plan","Automatikus terv"),20,0,180,function()M:RestorePaladinOverviewPlan()end);f.automatic:ClearAllPoints();f.automatic:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",20,34);self:RegisterPanelPosition(f,"paladins")
    end
    self:ShowToolWindow(f);self:RefreshPaladinOverview();return true
end
