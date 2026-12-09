local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0
local function check(v,msg) checks=checks+1;assert(v,msg) end
local options=ElvUI[1].Options.args.mortoizesRaidCooldowns.args
check(M.db.assignmentView=="all","existing users keep the full view")
M:LoadRaidSetup(25);M.viewRaid="ICC"
local all=M:RaidAssignmentText();local rows=M:BuildRaidAssignments("ICC")
options.plan.args.view.set(nil,"self")
check(options.overview.args.live.args.view.get()=="self" and options.display.args.view.get()=="self","one setting across native tabs")
check(M:RaidAssignmentText():find("Válassz mintajátékost",1,true),"sample self does not silently impersonate a player")
local chosen
for guid,r in pairs(M.raidSetup.roster) do if r.name=="HolyPaladin01" then chosen=guid end end
options.plan.args.sampleViewer.set(nil,chosen)
local own=M:RaidAssignmentText()
check(own:find("HolyPaladin01",1,true) and not own:find("RetPaladin01",1,true) and not own:find("HolyPaladin02",1,true),"only chosen candidate lines remain")
check(#M:BuildRaidAssignments("ICC")[1].rows[1].candidates==#rows[1].rows[1].candidates,"display filter does not change allocation input")
M.optionTaskId="stale";options.display.args.view.set(nil,"all")
check(M.optionTaskId==nil and M:RaidAssignmentText()==all,"switch restores full list and clears stale control selection")
options.plan.args.view.set(nil,"self")
for guid,r in pairs(M.raidSetup.roster) do if r.name=="Mage01" then options.plan.args.sampleViewer.set(nil,guid) end end
check(M:RaidAssignmentText():find("nincs hozzád rendelt feladat",1,true),"unassigned sample player has an explicit empty state")
M.raidSetup=nil;M.active={boss="Festergut"};M.selfGUID="A"
M.tasks={
 {id="mine",family="DG",target="raid",primary="A",backup="B",due=101},
 {id="backup",family="DG",target="raid",primary="B",backup="A",due=110},
 {id="other",family="DG",target="raid",primary="B",due=120},
 {id="targetonly",family="HOP",target="Alpha",primary="B",due=130}}
local text=M:AssignmentOptionsText()
check(text:find("mine:",1,true) and text:find("backup:",1,true),"own primary and backup tasks visible")
check(not text:find("other:",1,true) and not text:find("targetonly:",1,true),"receiving a cooldown is not an assignment to cast it")
local values=options.overview.args.live.args.task.values()
check(values.mine and values.backup and not values.other,"task control matches filtered view")
M.selfGUID="T";check(M:AssignmentOptionsText():find("még nincs feladat",1,true),"empty live self view explained")
options.overview.args.live.args.view.set(nil,"all")
check(M:AssignmentOptionsText():find("other:",1,true) and #M.tasks==4,"all view restored without modifying tasks")
options.plan.args.view.set(nil,"invalid");check(M.db.assignmentView=="all","invalid selection rejected")
options.plan.args.view.set(nil,"self");local db=M.db;M:Init(db)
check(M.db.assignmentView=="self","preference survives initialization from saved data")
return checks
