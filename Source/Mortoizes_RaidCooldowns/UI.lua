local M=MortoizesRaidCooldowns
-- Configuration stays in ElvUI and warnings in DBM; CommandPanel owns the optional manual controls.
function M:DisplayName(guid) local r=guid and self.roster[guid];return r and r.name or guid or "—" end
function M:ProfileNames() local names={};for name in pairs(self.db.profiles) do names[#names+1]=name end;table.sort(names);return names end
function M:ShowUI(tab)
    return self:OpenOptions(({[1]="plan",[2]="assignments",[3]="raid",[4]="history",[5]="plan",[6]="help"})[tab or 1])
end
function M:RefreshUI(force)
    if self.RefreshPaladinOverview and(force or self.ppViewDirty)then self:RefreshPaladinOverview()end
    if self.RefreshWorkspace and(force or self.ppViewDirty)then self:RefreshWorkspace("paladins")end
    local E=ElvUI and ElvUI[1];local libs=E and E.Libs
    local dialog=libs and libs.AceConfigDialog;local registry=libs and libs.AceConfigRegistry
    if not dialog or not registry or not registry.NotifyChange or not dialog.OpenFrames or not dialog.OpenFrames.ElvUI then return end
    local paladinView=force;local compositionView=false
    if not force then
        if IsMouseButtonDown and IsMouseButtonDown("LeftButton") then return end
        if not dialog.GetStatusTable then return end
        local root=dialog:GetStatusTable("ElvUI")
        local selected=root.groups and root.groups.selected
        if not selected or not selected:find("mortoizesRaidCooldowns",1,true) then return end
        local status=dialog:GetStatusTable("ElvUI",{"mortoizesRaidCooldowns"})
        local tab=status.groups and status.groups.selected
        paladinView=tab=="paladins"
        compositionView=tab=="composition"
        if tab=="plan" and not self.planViewDirty then return end
        if tab=="paladins" and not self.ppViewDirty then return end
        if tab~="overview" and tab~="assignments" and tab~="raid" and tab~="plan" and tab~="paladins" and not compositionView then return end
    end
    if self.planViewDirty then self:InstallOptions()
    elseif compositionView and E.Options and E.Options.args and E.Options.args.mortoizesRaidCooldowns then
        local root=E.Options.args.mortoizesRaidCooldowns;root.args.composition=self:CompositionOptions();self:LocalizeOptions(root.args.composition)
    elseif paladinView and self.ppViewDirty and E.Options and E.Options.args and E.Options.args.mortoizesRaidCooldowns then
        local root=E.Options.args.mortoizesRaidCooldowns
        root.args.paladins=self:PaladinOptions();self:LocalizeOptions(root.args.paladins)
    end
    self.planViewDirty=nil
    if paladinView then self.ppViewDirty=nil end
    registry:NotifyChange("ElvUI")
end
function M:TaskAction(action,taskId)
    if self.raidSetup or not self:IsCoordinator() then return end
    local id=taskId or self.optionTaskId
    for _,t in ipairs(self.tasks) do if t.id==id then
        if not self.active then return end
        if action~="skip" and self.TaskTankGate and not self:TaskTankGate(t,GetTime()) then return end
        if action=="backup" then self:ActivateBackup(t,GetTime(),true)
        elseif action=="skip" then self:FinishTask(t,"CANCELLED","MANUAL_SKIP",GetTime());self:PlanChanged()
        elseif action=="call" and t.state~="FINAL" and t.primary then
            t.due=GetTime();t.called=true;t.callAt=GetTime();t.reason="MANUAL_CALL";self:CaptureTargets(t)
            self:Evidence(t,{time=GetTime(),event="MANUAL_CALL",source=self.selfGUID});if not self:Alert(t,true) then t.called=false;t.alertAttempts=0;t.alertRetryAt=GetTime()+0.5 end;self:PlanChanged()
        end
    end end
end
function M:ExportLatest()
    local h=self.history[self.historyIndex or 1];if not h then return self:Text("No recorded pull.","Még nincs rögzített pull.") end
    local out={"MRC "..self.version.." | "..h.boss.." | "..h.result.." | mode="..tostring(h.mode)}
    for _,t in ipairs(h.tasks) do
        out[#out+1]=table.concat({"TASK",t.id,t.family,t.target,t.primary or "?",t.result or "?",t.reason or "?","evidenceDropped="..(t.dropped or 0)}," | ")
        for _,e in ipairs(t.evidence or {}) do out[#out+1]=table.concat({e.time,e.event or "?",e.spell or "?",e.source or "?",e.target or "?"}," | ") end
        local guids={};for guid in pairs(t.coverage or {}) do guids[#guids+1]=guid end;table.sort(guids)
        for _,guid in ipairs(guids) do for _,interval in ipairs(t.coverage[guid]) do out[#out+1]=table.concat({"AURA",guid,interval.source or "?",interval.start,interval.stop or "open"}," | ") end end
    end
    return table.concat(out,"\n")
end
function M:RaidOptionsText()
    local roster,caps=self:SetupData();local sample=self.raidSetup~=nil
    local live=not sample and self:LiveCooldownContext();local now=GetTime()
    local count=0;for _ in pairs(roster) do count=count+1 end
    local out={sample and self:GroupRosterLabel().." - "..count..self:Text(" players; grouped by ability"," játékos; képességenként") or live and self:Text("LIVE RAID - cooldown reports","ÉLES RAID - CD-jelentések") or self:Text("RAID PLAN - live cooldown tracking is inactive","RAIDTERV - az élő CD-figyelés szünetel")}
    local families={};for f in pairs(self.abilities) do families[#families+1]=f end
    table.sort(families,function(a,b) local aa,bb=self.abilities[a],self.abilities[b];if not not aa.personal~=not not bb.personal then return not aa.personal end;return (self.warningNames[a] or a)<(self.warningNames[b] or b) end)
    local category
    local shouts=self:ShoutAssignments()
    for _,f in ipairs(families) do
        local ability=self.abilities[f];local known,unknown={},{}
        for guid,r in pairs(roster) do if r.class==ability.class then
            local c=caps[guid] and caps[guid][f]
            if c and c.known then
                local label=r.name
                if f=="BATTLESHOUT" or f=="COMMANDSHOUT" then label=label..(shouts[guid]==f and self:Text(" [assigned]"," [kiosztva]") or self:Text(" [known, not assigned]"," [ismeri, nincs kiosztva]")) end
                if not r.online then label=label.." [offline]" elseif r.dead then label=label..self:Text(" [dead]"," [halott]")
                elseif live then
                    if now-c.stamp>25 or c.source=="catalog" then label=label.." [?]"
                    elseif ability.personal then
                        local d=self.tankDefenses and self.tankDefenses[guid] and self.tankDefenses[guid][f:sub(6)]
                        label=label..((not d or now-d.stamp>10 or d.uncertain) and " [?]" or "")
                        if d and now-d.stamp<=10 and not d.uncertain then label=label..(d.active>now and self:Text(" [active]"," [aktív]") or d.unusable and " [?]" or d.ready>now and string.format(" [%.0fs]",d.ready-now) or self:Text(" [ready]"," [kész]")) end
                    else label=label..(c.ready>now and string.format(" [%.0fs]",c.ready-now) or self:Text(" [ready]"," [kész]")) end
                end
                known[#known+1]=label
            elseif not c and not sample then unknown[#unknown+1]=r.name end
        end end
        if #known>0 or #unknown>0 then
            local kind=ability.personal and "personal" or "external"
            if kind~=category then category=kind;out[#out+1]="\n|cff76b8e7"..(ability.personal and self:Text("Personal defenses","Saját védelmek") or self:Text("Raid and external abilities","Raid- és külső képességek")).."|r" end
            table.sort(known);table.sort(unknown)
            local _,_,icon=GetSpellInfo(ability.cast)
            local players=table.concat(known,", ")
            if #unknown>0 then players=players..(#known>0 and "; " or "")..self:Text("Unconfirmed: ","Nem igazolt: ")..table.concat(unknown,", ") end
            out[#out+1]="|T"..(icon or "Interface\\Icons\\INV_Misc_QuestionMark")..":16:16:0:0|t |cffd7b56d"..(self.warningNames[f] or self:FamilyName(f)).."|r ("..#known..")  —  "..players
        end
    end
    return table.concat(out,"\n")
end
function M:HistoryOptionsText()
    local h=self.history[self.historyIndex or 1]
    if not h then return self:Text("No recorded pulls.","Még nincs rögzített pull.") end
    local out={h.boss.." | "..h.result}
    for _,t in ipairs(h.tasks) do out[#out+1]=t.id.." / "..t.family.." -> "..t.target.." | "..self:DisplayName(t.primary).." | "..(t.result or "UNKNOWN").." / "..(t.reason or "") end
    return table.concat(out,"\n")
end
function M:HelpText()
    local out={};for _,section in ipairs(self:HelpSections()) do out[#out+1]=section.title;out[#out+1]=section.text end
    return table.concat(out,"\n\n")
end
function M:HelpOptions()
    local args={}
    for i,section in ipairs(self:HelpSections()) do
        args["chapter_"..i]={type="group",name=section.title,order=i,args={body={type="description",name=section.text,fontSize="medium",order=1}}}
    end
    return {type="group",name=self:Text("Help","Súgó"),childGroups="tree",order=7,args=args}
end
