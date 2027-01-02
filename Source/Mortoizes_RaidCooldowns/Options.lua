-- Route only this addon's ElvUI pages through the optional owned adapter.
local function MortoizeSelectGroup(dialog, app, ...)
 local engine = ElvUI and ElvUI[1]
 if app == 'ElvUI' and engine and engine.Mortoize and type(engine.Mortoize.SelectOptionsPath) == 'function' and type(engine.MortoizeOpenOptions) == 'function' then
  return engine:MortoizeOpenOptions({...})
 end
 return dialog:SelectGroup(app, ...)
end
-- End owned options route adapter.
local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:LoadOptionDraft()
    local p=self.db.profiles[self.db.selected]
    self.optionDraft={name=self.db.selected or "New",profile=self:Copy(p or {boss="Festergut",mode=4,rows={}}),index=1}
    self.optionMessage=nil
    return self.optionDraft
end
function M:OptionDraft() return self.optionDraft or self:LoadOptionDraft() end
function M:OptionRow()
    local d=self:OptionDraft();return d.profile.rows[d.index]
end
function M:SaveOptionDraft()
    if self.active or InCombatLockdown() then return false end
    local d=self:OptionDraft();local name=d.name:match("^%s*(.-)%s*$")
    local ok,why=self:ValidateProfile(d.profile)
    if #name<1 or #name>60 then ok=false;why="name (1..60)" end
    if not ok then self.optionMessage=self:Text("Invalid plan: ","Hibás terv: ")..tostring(why);return false end
    self.db.profiles[name]=self:Copy(d.profile);self.db.selected=name;d.name=name
    self.optionMessage=self:Text("Saved. Arm again to apply changes.","Mentve. A változásokhoz élesítsd újra a tervet.");self:Dirty();return true
end
function M:AssignmentViewer()
    if self.raidSetup then return self.raidSetup.viewGUID end
    return self.selfGUID
end
function M:ShowAssignmentTask(t)
    if self.db.assignmentView~="self" then return true end
    local guid=self:AssignmentViewer()
    return guid~=nil and (t.primary==guid or t.backup==guid)
end
function M:AssignmentViewOption(order)
    return {type="select",name=self:Text("Assignment and DBM view","Kiosztások és DBM-hívások nézete"),order=order,
        values={all=self:Text("RL mode — all assignments","RL mód – mindenki feladatai"),self=self:Text("Player mode — my assignments","Player mód – saját feladataim")},
        get=function() return self.db.assignmentView end,
        set=function(_,v) if v=="all" or v=="self" then self.db.assignmentView=v;self.db.callView=nil;self.optionTaskId=nil;self:StopNativeTimer();self:Dirty();self:RefreshUI(true) end end}
end
function M:LivePanelStatus()
    if self.raidSetup then return self:GroupRosterLabel()..self:Text(" - no active encounter"," - nincs aktív encounter") end
    local context=self.active or self.observedEncounter and self.observedEncounter.dungeonCalls and self.observedEncounter or self.groupCombat and self.groupCombat.active
    if not context then return self:Text("No active encounter","Nincs aktív encounter") end
    if context.boss=="RaidSupport" then return self:Text("Group combat — general assignments","Csoportharc – általános kiosztások") end
    local boss=self.catalogBosses[context.boss]
    return self:Text("LIVE: ","ÉLES: ")..(boss and boss.name or context.boss)
end
function M:AssignmentOptionsText()
    if self.raidSetup then
        return self:Text("The sample only supplies a roster. Its automatic assignments are on Raid assignments, and its abilities are on Raid / CDs. No events, calls or pull results are simulated.","A mintaraid csak játékoslistát ad. Az automatikus kiosztást a Raidkiosztás, a mintaképességeket a Raid / CD-k lapon látod. Nincs eseménylejátszás, éles hívás vagy szimulált pulleredmény.")
    end
    local calls=self.observedEncounter and self.observedEncounter.dungeonCalls
    if not self.active and not calls and not self.groupCombat then
        return self:Text("During party and raid combat, current assignments, targets and deadlines appear here. The full plan is on Raid assignments.","Party- és raidharc közben itt láthatók az aktuális feladatok, célpontok és határidők. A teljes terv a Raidkiosztás lapon található.")
    end
    local out={self:Text("Who / ability / target / when / backup / status","Ki / képesség / célpont / mikor / tartalék / állapot")}
    for _,t in ipairs(self:LiveAssignmentTasks()) do if self:ShowAssignmentTask(t) then
        out[#out+1]=t.id..": "..self:DisplayName(t.primary).." - "..self:FamilyName(t.family).." -> "..(t.target=="@target" and (t.family=="INN" or t.family=="MT") and "healer" or t.target=="@target" and (t.family=="ES" or t.family=="LOH") and "tank" or t.target).." | "..(t.due and string.format("%+.1fs",t.due-GetTime()) or (t.family=="ES" or t.family=="INN" or t.family=="MT" or t.family=="LOH") and "állapotra vár" or "DBM ...").." | "..self:DisplayName(t.backup).." | "..(t.reason or t.tankGate and self:TankGateText(t.tankGate) or t.problem or calls and t.due and (t.cast and "CAST" or GetTime()>t.due+t.window and "EXPIRED") or t.state or "PLANNED")
    end
    end
    if #out==1 then out[#out+1]=self:Text("No assignments in the selected view yet.","A kiválasztott nézetben még nincs feladat.") end
    return table.concat(out,"\n\n")
end
-- Keep option paths stable while giving the native AceConfig flow layout
-- explicit section boundaries and enough room for translated labels.
function M:PanelOptionSection(args,key,order,en,hu,controls)
    args[key]={type="header",name=self:Text(en,hu),order=order,width="full"}
    for i,id in ipairs(controls) do
        local option=args[id]
        option.order=order+i
        if option.type~="description" then option.width=1.5 end
    end
end

function M:OpenOptions(page)
    if page=="passive"then page="mana"elseif page=="composition"then page="launcher"elseif page=="assignments"then page="overview"elseif page=="management"then page="premade"end
    if page=="history" then self.showDiagnostics=true;page="help" end
    local E=ElvUI and ElvUI[1]
    if not E or not E.MortoizeOpenOptions then self:Print(self:Text("ElvUI is required for configuration.","A konfigurációhoz ElvUI szükséges."));return false end
    if InCombatLockdown() then self.pendingOptionsPage=page or "overview";self:Print(self:Text("ElvUI configuration will open after combat.","Az ElvUI konfiguráció harc után nyílik meg."));return false end
    if self.HideToolWindows then self:HideToolWindows()end
    self:InstallOptions()
    local dialog=E.Libs and E.Libs.AceConfigDialog
    if dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI and dialog.SelectGroup then MortoizeSelectGroup(dialog, "ElvUI","mortoizesRaidCooldowns",page or "overview")
    else E:MortoizeOpenOptions("mortoizesRaidCooldowns,"..(page or "overview")) end
    return true
end
function M:LanguageOption(order)
    return {type="select",name=self:Text("UI language","Felület nyelve"),order=order,
        values={huHU="Magyar",enUS="English"},get=function() return self.db.language end,
        set=function(_,v) if v=="huHU" or v=="enUS" then self.db.language=v;self:Dirty();self:InstallOptions();self:RefreshUI(true) end end}
end
function M:InstallOptions()
    local E=ElvUI and ElvUI[1];if not E then return end
    local function install()
        if not E.Options or not E.Options.args then return end
        local locked=function() return M.active~=nil or InCombatLockdown() end
        local control=function() return M.raidSetup~=nil or not M:IsCoordinator() end
        local hideLiveControls=function() return M.raidSetup~=nil or not M.active end
        local plan=M:TemplatePlanOptions()
        local assignments={type="group",name=M:Text("Live assignments","Éles feladatok"),order=2,args={
            mode={type="description",name=function() return M:LivePanelStatus() end,order=0},
            view=M:AssignmentViewOption(0.1),
            all={type="description",name=function() return M:AssignmentOptionsText() end,fontSize="medium",order=1},
            overview={type="execute",name=M:Text("Open raid assignments","Raidkiosztás megnyitása"),order=1.5,func=function() M:OpenOptions("plan") end},
            refresh={type="execute",hidden=hideLiveControls,name=M:Text("Refresh","Frissítés"),order=2,func=function() M:RefreshUI(true) end},
            current={type="execute",hidden=hideLiveControls,name=M:Text("Current plan","Aktuális terv"),order=3,func=function() M.preview=nil;M:RefreshUI(true) end},
            task={type="select",hidden=hideLiveControls,name=M:Text("Task to control","Vezérelt feladat"),order=4,values=function() local t={} for _,v in ipairs(M.tasks) do if M:ShowAssignmentTask(v) then t[v.id]=v.id.." / "..v.family.." / "..M:DisplayName(v.primary) end end return t end,get=function() return M.optionTaskId end,set=function(_,v) M.optionTaskId=v end},
            call={type="execute",hidden=hideLiveControls,name=M:Text("Call now","Előhívás most"),order=5,disabled=function() return control() or not M.active or not M.optionTaskId or M.preview~=nil end,func=function() M:TaskAction("call",M.optionTaskId) end},
            backup={type="execute",hidden=hideLiveControls,name=M:Text("Activate backup","Tartalék aktiválása"),order=6,disabled=function() return control() or not M.active or not M.optionTaskId or M.preview~=nil end,func=function() M:TaskAction("backup",M.optionTaskId) end},
            skip={type="execute",hidden=hideLiveControls,name=M:Text("Skip","Kihagyás"),order=7,disabled=function() return control() or not M.active or not M.optionTaskId or M.preview~=nil end,func=function() M:TaskAction("skip",M.optionTaskId) end}}}
        local raid=M:RaidAbilityOptions()
        local history={type="group",name=M:Text("Pulls / Export","Pullok / Export"),order=4,args={
            pull={type="select",name=function() return __m("Pull") end,order=1,values=function() local t={} for i,h in ipairs(M.history) do t[i]=i.." / "..h.boss.." / "..h.result end return t end,get=function() return M.historyIndex or 1 end,set=function(_,v) M.historyIndex=v end},
            summary={type="description",name=function() return M:HistoryOptionsText() end,order=2,fontSize="medium"},
            export={type="input",name=M:Text("Copy export (Ctrl+A / Ctrl+C)","Export másolása (Ctrl+A / Ctrl+C)"),order=3,width="full",multiline=12,get=function() return M:ExportLatest() end,set=function() end}}}
        local display={type="group",name=M:Text("DBM / Display","DBM / Megjelenítés"),order=5,args={
            language=M:LanguageOption(0),
            explanation={type="description",name=M:Text("Combat warnings are always English. Only DBM renders warnings and countdowns. Configuration stays in ElvUI. The optional transparent command panel sends manual requests.","A harci jelzések mindig angol nyelvűek. Warning és visszaszámlálás kizárólag a DBM-ben. A konfiguráció az ElvUI-ban marad. Az opcionális átlátszó vezérlőpanel kézi kéréseket küld."),order=1},
            view=M:AssignmentViewOption(1.1),
            calls={type="select",name=M:Text("DBM warning filter","DBM-warningok külön szűrője"),order=1.2,
                values={auto=M:Text("Follow RL / Player mode","RL / Player mód követése"),self=M:Text("My calls","Csak saját"),all=M:Text("Everyone's calls","Mindenki hívásai")},
                get=function() return M.db.callView or "auto" end,
                set=function(_,v) if v=="auto" or v=="self" or v=="all" then M.db.callView=v~="auto" and v or nil;M:StopNativeTimer() end end},
            test={type="execute",dialogControl=M:NotificationTestControl(),name=M:Text("DBM test","DBM teszt"),order=2,func=function() M:StartPresentation("demo") end},
            move={type="execute",name=M:Text("DBM movers","DBM mozgatók"),order=3,func=function() M:StartPresentation("move") end},
            done={type="execute",dialogControl=M:NotificationTestControl(),name=M:Text("Stop test","Teszt leállítása"),order=3.1,func=function() M:StopPresentation() end},
            status={type="description",name=function() return M.presentation and M:Text("Demo running — only DBM displays are used.","Bemutató fut — csak DBM-megjelenítéssel.") or M:Text("No demo running.","Nem fut bemutató.") end,order=3.2},
            sound={type="toggle",name=M:Text("Recommended default audio","Ajánlott alapjelzések hangja"),desc=M:Text("Danger/defensive/urgent requests may use audio; routine buffs and other RL calls stay visual. Per-call overrides on Notifications remain authoritative.","Veszély/defensive/sürgős kérés kaphat hangot; rutin buff és mások RL-callja vizuális marad. A Jelzések egyéni felülírásai elsőbbséget élveznek."),order=4,get=function() return M.db.sound end,set=function(_,v) M.db.sound=v;M:StopNativeTimer();M:RefreshUI(true) end},
            enabled={type="toggle",name=M:Text("Monitoring","Figyelés"),order=4.1,get=function() return M.db.enabled end,set=function(_,v) if not v then M:StopNativeTimer();M:StopPlan("DISABLED") end;M.db.enabled=v;if M.UpdateRaidToolsUI then M:UpdateRaidToolsUI() end end}}}
        local help=M:HelpOptions()
        history.name=M:Text("Diagnostics / pull log","Diagnosztika / pullnapló");history.inline=true;history.order=100
        help.args.diagnostics={type="toggle",name=M:Text("Show diagnostics","Diagnosztika megjelenítése"),order=99,
            get=function() return M.showDiagnostics end,set=function(_,v) M.showDiagnostics=v;M:Dirty() end}
        history.hidden=function() return not M.showDiagnostics end
        help.args.history=history
        plan.args.language=M:LanguageOption(0)
        local overview={type="group",name=M:Text("General settings","Általános beállítások"),order=-1,args={
            status={type="description",name=function() return M.title.."\n"..M:LivePanelStatus() end,order=0},
            language=M:LanguageOption(1)}}
        assignments.inline=true;assignments.order=20;overview.args.live=assignments
        overview.args.intro={type="description",name=M:Text("Choose a page in the tree. Your own calls remain required in Player and RL mode.","Válassz oldalt a fában. Saját call Player és RL nézetben is kötelező."),order=-10}
        E.Options.args.mortoizesRaidCooldowns={type="group",name=M.title,order=96.1,childGroups="tree",args={overview=overview,plan=plan,raid=raid,tools=M.RaidToolsOptions and M:RaidToolsOptions() or nil,mana=M:PassivePanelOptions().args.mana,clock=M:PassivePanelOptions().args.clock,watch=M:BuffWatchOptions(),launcher=M:LauncherOptions(3.08),autoinvite=M:AutoInviteConfigOptions(),premade=M:PremadeConfigOptions(),notifications=M:NotificationOptions(),paladins=M:PaladinOptions(),commands=M:CommandPanelOptions(),personal=M:PersonalOptions(),buffs=M.BuffOptions and M:BuffOptions() or nil,panelTest=M.PanelTestOptions and M:PanelTestOptions() or nil,bosses=M.BossPanelOptions and M:BossPanelOptions() or nil,display=display,help=help}}
        E.Options.args.mortoizesRaidCooldowns.args.mana.order=4;E.Options.args.mortoizesRaidCooldowns.args.clock.order=4.1
        local pages=E.Options.args.mortoizesRaidCooldowns.args
        for _,key in ipairs({"clock","launcher"})do local page=pages[key];page.args={layout={type="group",inline=true,name=page.name,order=1,args=page.args}}end
        if M.MagicOptions then pages.magic=M:MagicOptions() end
        M:LocalizeOptions(E.Options.args.mortoizesRaidCooldowns)
        M:PrepareEditorSections(E.Options.args.mortoizesRaidCooldowns)
        if M.PrepareInputOptions then M:PrepareInputOptions(E.Options.args.mortoizesRaidCooldowns) end
    end
    local plugin=LibStub and LibStub("LibElvUIPlugin-1.0",true)
    if plugin and not self.pluginRegistered then plugin:RegisterPlugin("Mortoizes_RaidCooldowns",install);self.pluginRegistered=true end
    install()
end
