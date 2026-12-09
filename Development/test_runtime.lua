local M=MortoizesRaidCooldowns;local count=0
local function check(v,msg) count=count+1;assert(v,msg) end
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
check(M.db and M:IsCoordinator() and M.dbmAttached,"addon init and local DBM callback setup")
check(M.caps.A.DG.known and M.caps.A.HOP.cd==180,"self spellbook and talent rank")
M:ReadInspectContext();check(M.roster.A.inspect.points=="0/54/17","readonly InspectData context")
check(ElvUI[1].Options.args.mortoizesRaidCooldowns,"native ElvUI option registration")
for i=1,6 do M:ShowUI(i);M:RefreshUI() end
check(openedOptions=="mortoizesRaidCooldowns,help" and M.raidToolsFrame and not M.helpFrame,"six tabs route to ElvUI; help creates no separate window")
M:LoadOptionDraft();M:SaveOptionDraft();M:Arm(M.db.profiles[M.db.selected],now);M.db.automatic=false;check(M.armed,"legacy saved profile remains loadable")
M:SharePlan(now);for i=1,70 do now=now+0.13;M:Flush(now) end
check(#wire>=5,"paced plan transfer")
for _,m in ipairs(wire) do check(#m[2]<=240 and m[3]=="RAID","bounded raid messages") end
fire("DBM_Pull",{id="Festergut"},0);check(M.active,"DBM pull activates matching snapshot")
M:OwnCapabilities(now)
fire("DBM_TimerStart","blight","Pungent Blight",10,"icon","cd",69195,2,"Festergut")
check(M.tasks[1].primary=="A" and M.tasks[1].due==now+9,"real callback parameter ordering")
fire("DBM_TimerStart","generic","text",5,"icon","custom",nil,2,"Festergut")
local t=M.tasks[1];now=t.due
M:Tick(now);check(alerts==1,"personal action sound once")
local function event(kind,id,dest) M:HandleCombat(now,kind,"A","Alpha",0,dest,"Tank",0,id) end
event("SPELL_CAST_SUCCESS",64205,nil)
check(t.cast==now,"nil-destination cast preserved")
for _,g in ipairs({"A","B","T"}) do event("SPELL_AURA_APPLIED",70940,g) end
now=now+0.171;event("SPELL_AURA_REMOVED",64205,"A")
now=t.due+t.window+0.6;M:Tick(now);check(t.result=="SUCCESS","runtime DSac/DG separation")
fire("DBM_Wipe",{id="LichKing"});check(M.active,"unrelated boss end ignored")
fire("DBM_Kill",{id="Festergut"});check(not M.active and #M.history==1,"DBM completion archives pull")
M:ShowUI(4);M:RefreshUI()
check(M:ExportLatest():find("70940"),"full evidence export as native option text")
local before=#wire;SlashCmdList.MORTOIZESRAIDCOOLDOWNS("test");check(#wire==before,"test alert produces no network messages")
M:ArmSelected();leaderIndex=2;M:UpdateRoster();check(not M.armed and not M:IsCoordinator(),"leadership change disarms")
return count
