local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0
local function check(v,msg) checks=checks+1;assert(v,msg) end
local function count(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
local tasks,roster,caps,history,revision,serial=M.tasks,M.roster,M.caps,M.history,M.revision,M.db.serial
local oldStart,oldTick,oldObserve=M.StartPull,M.Tick,M.Observe
M.StartPull=function() error("sample must not start encounters") end
M.Tick=function() error("sample must not simulate time") end
M.Observe=function() error("sample must not fabricate observations") end
local bosses,rules=0,0
for _,raid in ipairs(M.raidCatalog) do bosses=bosses+#raid.bosses;for _,b in ipairs(raid.bosses) do rules=rules+#b.rules end end
check(#M.raidCatalog==9 and bosses==57 and rules==358,"complete Wrath main-encounter inventory")
for _,n in ipairs({5,10,25}) do
 check(M:LoadRaidSetup(n),"one-click sample setup")
 check(count(M.raidSetup.roster)==n and not M.raidSetup.time and not M.raidSetup.model and not M.raidSimulation,"only a roster, no clock or combat model")
 for _,raid in ipairs(M.raidCatalog) do
  M.viewRaid=raid.id
  local plan=M:BuildRaidAssignments(raid.id)
  check(#plan==#raid.bosses,"all raid encounters shown together")
  local text=M:RaidAssignmentText()
  for _,entry in ipairs(plan) do
   check(text:find(entry.boss.name,1,true),"encounter visible")
   for _,row in ipairs(entry.rows) do
    local possible=false
    for guid,caps in pairs(M.raidSetup.caps) do for _,family in ipairs(row.rule.families) do if caps[family] and caps[family].known and (family~="AM" or M:PaladinAMAllowed(M.raidSetup.roster[guid],row.rule)) then possible=true end end end
    check(row.rule.subgroup or #row.candidates>0 or not possible,"available sample abilities assigned; absent specs remain honest gaps")
    for _,c in ipairs(row.candidates) do check(M.raidSetup.roster[c.guid].class==M.abilities[c.family].class and c.confirmed,"eligible sample class and talent") end
   end
  end
 end
 check(M.tasks==tasks and M.roster==roster and M.caps==caps and M.history==history and M.revision==revision and M.db.serial==serial and not M.active,"preview does not change live state")
end
check(#wire==0 and #nativeTimers==0 and #nativeWarnings==0 and M.commandFrame:IsShown(),"sample opens command panel without network or DBM playback")
M.StartPull=oldStart;M.Tick=oldTick;M.Observe=oldObserve
M.viewRaid="ICC";M:LoadRaidSetup(10)
check(#M:BuildRaidAssignments("ICC")==12,"all twelve ICC bosses")
check(M:RaidAssignmentText():find("Hand of Protection",1,true) and M:RaidAssignmentText():find("Soul Reaper",1,true) and M:RaidAssignmentText():find("Divine Sacrifice",1,true),"HoP, tank and raid assignments visible")
check(M:SetRaidBinding("Deathbringer","1","RetPaladin01"),"optional caster override")
local p=M:BuildRaidAssignments("ICC")
check(p[4].rows[1].candidates[1].name=="RetPaladin01","override actually changes first assignee")
check(not next(M.db.raidBindings),"sample names never saved as real assignments")
check(not M:SetRaidBinding("Deathbringer","1","Mage01"),"wrong-class override rejected")
for _,r in pairs(M.raidSetup.roster) do if r.class=="PALADIN" then r.online=false end end
check(M:RaidAssignmentText():find("NINCS KIOSZTHATÓ",1,true),"missing class is visible, not invented")
M.raidSetup=nil
check(M:SetRaidBinding("Deathbringer","1","Alpha") and M:RuleBinding("Deathbringer","1",4)=="Alpha","live binding saves per mode")
M:LoadRaidSetup(10);check(#M:BuildRaidAssignments("ICC")[4].rows[1].candidates>0,"sample auto assignment is independent of real names")
local options=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args
check(not options.overrides and not options.arm and not options.share and not options.simulation,"simple default UI")
options.real.func();check(not M.raidSetup and M:RuleBinding("Deathbringer","1",4)=="Alpha","exit restores live bindings")
M.selfGUID="T";check(M:LoadRaidSetup(25),"non-leader can preview full assignment")
M.selfGUID="A";M.raidSetup=nil
InCombatLockdown=function() return true end
check(not M:LoadRaidSetup(10),"combat prevents preview replacement")
InCombatLockdown=function() return false end
-- Regression: every panel must use the same roster context without fake combat.
local liveOptions=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.overview.args.live.args
local oldNow=now
for _,size in ipairs({5,10,25}) do
 check(M:LoadRaidSetup(size),"load context fixture")
 local text=M:RaidOptionsText()
 local label=size==5 and "MINTAPARTY" or "MINTARAID"
 check(text:find(label.." - "..size,1,true),"CD panel labels sample size")
 for guid,player in pairs(M.raidSetup.roster) do
  local eligible=false;for _,c in pairs(M.raidSetup.caps[guid]) do if c.known then eligible=true end end
  check(not eligible or text:find(player.name,1,true),"eligible players appear under their abilities")
 end
 check(not text:find("Alpha",1,true),"real roster does not leak into sample")
 check((size==25 or not text:find("Pain Suppression",1,true)) and not text:find("Unbreakable Armor",1,true),"known and absent sample talents distinguished")
 now=now+1000
 check(M:RaidOptionsText()==text,"sample capabilities never expire or count down")
 check(M:LivePanelStatus():find(label,1,true),"live panel labels sample context")
 check(M:AssignmentOptionsText():find("Raidkiosztás",1,true),"sample live panel directs to actual assignments")
 for _,key in ipairs({"refresh","current","task","call","backup","skip"}) do
  check(liveOptions[key].hidden(),"live control hidden in sample")
 end
 local plan=M:RaidAssignmentText()
 check(not plan:find("→",1,true) and plan:find("\n  1. ",1,true),"rotation uses separate numbered lines without unsupported arrow glyphs")
 check(M.roster==roster and M.caps==caps and M.tasks==tasks,"panel reads preserve live data")
end
now=oldNow
-- Even a direct callback may not turn a sample view into a live operation.
local savedTasks=M.tasks
M.tasks={{id="guard",family="DG",target="raid",primary="A",state="PLANNED"}}
M.active={boss="Festergut"};M:TaskAction("call","guard")
check(not M.tasks[1].called,"sample action guard")
M.raidSetup=nil
check(not liveOptions.call.hidden(),"active real encounter exposes live controls")
check(M:AssignmentOptionsText():find("guard",1,true),"active task is visible")
M.active=nil
check(not M:AssignmentOptionsText():find("guard",1,true),"ended tasks do not appear as live")
check(liveOptions.task.hidden(),"no task selector without encounter")
M.tasks=savedTasks
local realText=M:RaidOptionsText()
check(realText:find("RAIDTERV",1,true) and realText:find("Alpha",1,true) and not realText:find("HolyPaladin01",1,true),"return restores real roster display")
return checks
