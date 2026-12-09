local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0;local function check(v,msg) checks=checks+1;assert(v,msg) end
M:LoadRaidSetup(25);M.viewRaid="ICC"
local p=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args
check(not p.overrides and p.assignments.childGroups=="tree","single full-list editor")
local count=0
for _,raid in ipairs(M.raidCatalog) do
 M.viewRaid=raid.id;M:InstallOptions();p=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args
 for _,boss in ipairs(raid.bosses) do
 local group=p.assignments.args["boss_"..boss.id]
 check(group and not group.inline,"every encounter has an inline block")
 for _,rule in ipairs(boss.rules) do
  local row=group.args["task_"..rule.id];count=count+1
  check(row and row.inline and row.args.active,"each task owns its controls")
 end
end end
check(count==358,"all template tasks covered")
M.viewRaid="ICC";M:InstallOptions();p=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args
local row=p.assignments.args.boss_Deathbringer.args.task_1
local a=row.args
check(not row.hidden() and not a.player_1.hidden(),"selected raid task and first slot visible")
local function players() return M:InlineAssignmentRows().Deathbringer["1"].players end
local first,second=players()[1].name,players()[2].name
a.up_2.func()
check(players()[1].name==second and players()[2].name==first,"swap at displayed positions without duplication")
check(M.raidSetup.raidOrders["Deathbringer:2"]["1"][1]==second and not next(M.db.raidOrders),"sample order stays local")
a.player_1.set(nil,false)
check(players()[1].name==second and not a.player_1.get() and M:InlineAssignmentRows().Deathbringer["1"].candidates[1].name~=second,"exclusion updates this task immediately")
a.active.set(nil,false)
check(not a.active.get() and not row.hidden() and a.summary.name():find("KIKAPCSOLVA",1,true),"disabled task stays visible and recoverable")
check(not M:RuleEnabled(M.catalogBosses.Deathbringer.rules[1],2),"disabled rule rejected by live rule gate")
a.active.set(nil,true);a.player_1.set(nil,true);a.reset.func()
check(a.active.get() and M:RuleSetting("raidOrders","Deathbringer","1",2)==nil,"reactivate and reset")
check(not p.assignments.args.boss_Halion,"other raids hidden without a boss selector")
-- Invalid callbacks and self filtering cannot modify another rule.
check(not M:SetRaidOrderSlot("Deathbringer","1",99,first) and not M:SetRaidOrderSlot("Deathbringer","1",1,"Mage01"),"invalid slot and wrong class rejected")
M.db.assignmentView="self";M.raidSetup.viewGUID="SAMPLE3";M:Dirty()
a.active.set(nil,false);check(row.hidden(),"inactive task absent from own assignments")
M.db.assignmentView="all";M.raidSetup=nil;M:Dirty()
-- Check real priority and backup ordering with three eligible players.
M.roster.C={name="Charlie",class="PALADIN",online=true}
-- The generic inspect fixture reports Protection for both paladins. Give the
-- intended healer an explicit role before checking healer-first backup order.
M:SetGroupRole("B","HEAL")
for _,guid in ipairs({"A","B","C"}) do for f,ab in pairs(M.abilities) do if ab.class=="PALADIN" then M:SetCapability(guid,f,true,now,ab.cd,now,"reported") end end end
local rule=M.catalogBosses.Festergut.rules[1]
check(M:SetRaidOrderSlot("Festergut",rule.id,1,"Charlie"),"real order editable")
check(M:BeginAutomatic("Festergut",4,now,epoch),"real encounter starts")
local t=M:NewAutoTask(rule,now+1,"raid",now)
check(t.primary=="C" and t.backup=="B","primary and backup honor manual rotation")
check(not M:SetRaidActive("Festergut",rule.id,false),"no combat-time settings rewrite")
M:EndPull("TEST",now)
for _,q in ipairs(M.catalogBosses.Festergut.rules) do M:SetRaidActive("Festergut",q.id,false) end
for _,q in ipairs(M.supportBoss.rules) do M:SetRaidActive("RaidSupport",q.id,false) end
check(#M:AutoProfile(M.catalogBosses.Festergut,4).rows==0 and not M:BeginAutomatic("Festergut",4,now,epoch),"disabled encounter tasks create no live calls")
M.selfGUID="B"
check(a.active.disabled() and not M:SetRaidActive("Deathbringer","1",false),"nonleader cannot mutate real assignments")
-- A sample's active switches must never suppress a real encounter.
M.selfGUID="A";M:LoadRaidSetup(25)
for _,q in ipairs(M.catalogBosses.Festergut.rules) do M:SetRaidActive("Festergut",q.id,false) end
check(M:BeginAutomatic("Festergut",2,now,epoch) and not M.raidSetup,"sample disabled flags cannot affect actual pull")
M:EndPull("TEST",now);M:LoadRaidSetup(25);M.selfGUID="B";M:BeginDBM({id="Festergut"},0)
check(not M.raidSetup,"ordinary member also leaves sample mode on real DBM pull")
-- Help is sectioned and covers the exact new controls in both languages.
for _,lang in ipairs({"huHU","enUS"}) do
 M.db.language=lang;local help=M:HelpOptions();local sections=M:HelpSections()
 check(#sections==15 and help.childGroups=="tree" and help.args.chapter_1.args.body.type=="description","readable navigable help chapters including raid tools")
 check(#M:HelpText()>5000,"usable detailed guide")
end
return checks
