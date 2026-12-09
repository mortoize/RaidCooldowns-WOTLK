local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local n=0;local function check(v,msg) n=n+1;assert(v,msg) end
M:LoadRaidSetup(25);M.viewRaid="ICC";M:InstallOptions()
local root=ElvUI[1].Options.args.mortoizesRaidCooldowns
local plan=root.args.plan.args
local function nodes(node) if not node or node.dialogControl=="MRCEditorSection"then return 0 end;local total=1;for _,c in pairs(node.args or {}) do total=total+nodes(c) end;return total end
local generalTransfers=0
for _,rule in ipairs(M.supportBoss.rules) do if rule.transfer then
    local row=plan.assignments.args.boss_RaidSupport.args["task_"..rule.id]
    check(row and nodes(row)<40,"core transfer editor contains only eligible controls")
    generalTransfers=generalTransfers+nodes(row)
end end
local added=nodes(root.args.help)+nodes(root.args.notifications)+nodes(root.args.raid)+nodes(root.args.overview)
local seen={};local function unique(node) if seen[node] then return 0 end;seen[node]=true;local total=1;for _,child in pairs(node.args or {}) do total=total+unique(child) end;return total end
local featureUnique=unique(root.args.help)+unique(root.args.notifications)+unique(root.args.raid)+unique(root.args.overview)
check(featureUnique<800,"tree leaf pages share bounded notification controls; composition uses actual effect cards")
local classPriorityControls=nodes(root.args.paladins.args.settings.args.classPriorities)
check(classPriorityControls<75,"class priority editor only allocates current class rows")
local pullControls=0
for id,boss in pairs(M.catalogBosses) do local group=plan.assignments.args["boss_"..id]
    if group then for _,rule in ipairs(boss.rules) do if rule.transfer and (rule.families[1]=="MD" or rule.families[1]=="TOT") then
        local row=group.args["task_"..rule.id];local expected,actual=0,0
        for _,r in pairs(M:SetupData()) do if r.class==M.abilities[rule.families[1]].class and r.online and not r.dead then expected=expected+1 end end
        for key in pairs(row.args) do if key:match("^pull_") then actual=actual+1 end end
        check(actual==expected,"Pull editors allocate only their eligible casters")
        if not boss.support then pullControls=pullControls+actual end
    end end end
end
local manaControls=0
for _,rule in ipairs(M.supportBoss.rules) do if rule.manaExtra then manaControls=manaControls+nodes(plan.assignments.args.boss_RaidSupport.args["task_"..rule.id]) end end
check(manaControls<500,"new mana editors remain bounded by eligible providers")
check(nodes(root)-generalTransfers-added-classPriorityControls-pullControls-manaControls-nodes(root.args.tools)-nodes(root.args.roles)-nodes(root.args.management)-nodes(root.args.premade)-nodes(root.args.autoinvite)-nodes(root.args.watch)-nodes(root.args.launcher)-nodes(root.args.mana)-nodes(root.args.clock)<2700,"unchanged assignment base bounded; new independent tools/roles/management controls counted separately")
check(not plan.assignments.args.boss_Halion,"other raids have no hidden widget trees")
local task=plan.assignments.args.boss_LordMarrowgar.args.task_1.args
check(task.playerStart.width=="full" and task.playerStart.order<task.player_1.order and task.playerStart.order>task.reset.order,"first player begins on new row after task controls")
check(task.up_1.image and task.up_1.imageWidth==32 and task.up_1.name=="","native execute image, no inline texture markup")
check(not plan.assignments.args.section_LordMarrowgar and plan.assignments.args.boss_LordMarrowgar.name=="Lord Marrowgar","named inline group produces native bordered section")
local rows=M:InlineAssignmentRows().LordMarrowgar["1"].players
check(task["player_"..#rows] and not task["player_"..(#rows+1)],"exact eligible player slots, no unused controls")
check(not root.args.history and root.args.help.args.history.hidden(),"pull diagnostics not a main tab and initially hidden")
root.args.help.args.diagnostics.set(nil,true)
check(not root.args.help.args.history.hidden() and root.args.help.args.history.args.export,"historical export remains available")
plan.raid.set(nil,"RS")
local rs=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args.assignments.args
check(rs.boss_Halion and not rs.boss_LordMarrowgar,"raid switch builds requested raid only")
local text=M:RaidOptionsText()
check(text:find("|TInterface",1,true),"ability icons present with fallback")
local start=text:find("Pain Suppression",1,true)
local nextSpell=text:find("\n",start+1,true) or #text
local block=text:sub(start,nextSpell-1)
check(block:find("DiscPriest01",1,true) and not block:find("ShadowPriest01",1,true) and not block:find("HolyPriest01",1,true),"ability group lists eligible priests, not all class members")
check(not text:find("Unbreakable Armor",1,true),"unlearned sample abilities omitted")
M.raidSetup=nil;M.active={boss="Festergut",mode=4,started=now};M:SetCapability("T","SELF_SW",true,now,300,now,"reported")
M.tankDefenses={}
check(M:RaidOptionsText():find("Tank [?]",1,true),"personal ability without live defense details is unknown without rendering error")
return n
