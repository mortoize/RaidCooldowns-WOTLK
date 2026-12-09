local M=MortoizesRaidCooldowns
local checks=0
local function check(v,msg) checks=checks+1;assert(v,msg) end
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local frameBaseline=#createdFrames
local tasks,history,revision=M.tasks,M.history,M.revision
check(M:StartPresentation("demo"),"native demo starts")
check(M.alert==nil and M.hud==nil and M.presentationPanel==nil and #createdFrames==frameBaseline,"DBM presentation creates no additional frames")
check(nativeWarnings[1].text:find("TEST:"),"DBM special warning receives labelled text")
local timer=nativeTimers[1]
check(timer.active and timer.seconds==6 and timer.voice==1,"DBM bar owns countdown")
now=103;M:UpdatePresentation(now);now=104;M:UpdatePresentation(now)
check(timer.starts==1,"no manual per-number countdown or restarted bar")
now=106;M:UpdatePresentation(now)
check(not timer.active and nativeWarnings[#nativeWarnings].text:find("use now!") and alerts==1,"native NOW warning and timer stop")
now=109;M:UpdatePresentation(now);now=112;M:UpdatePresentation(now)
check(nativeWarnings[#nativeWarnings].text:find("your turn!"),"native backup example")
check(M.tasks==tasks and M.history==history and M.revision==revision and #wire==0 and not M.active,"demo isolated from raid state")
M:StartPresentation("move")
check(nativeMoves.special and nativeMoves.warning and nativeMoves.bars,"actual DBM mover APIs invoked")
check(#createdFrames==frameBaseline and M.hud==nil,"move opens DBM movers only")
M:StopPresentation();check(not M.presentation and #createdFrames==frameBaseline,"demo stops without creating or closing custom windows")
M.db.sound=false;M:StartPresentation("demo");check(timer.voice==0,"native timer mute option")
M:StopPresentation();M.db.sound=true;DBM.Options.DontPlayCountdowns=true;M:StartPresentation("demo")
check(timer.voice==0,"DBM global mute honoured by DBM timer")
M:StopPresentation();DBM.Options.DontPlayCountdowns=false
local native=DBM;DBM=nil;M.nativeDBM=nil
check(not M:StartPresentation("demo") and M.alert==nil,"missing DBM does not silently substitute own frame")
DBM=native
InCombatLockdown=function() return true end
check(not M:StartPresentation("demo"),"combat blocks demo")
InCombatLockdown=function() return false end
M:StartPresentation("move");M:ArmSelected();fire("DBM_Pull",{id="Festergut"},0)
check(M.active and not M.presentation,"real pull stops demo")
now=120;fire("DBM_TimerBegin","blight","Blight",6,"icon","cd",69195,2,"Festergut")
local t;for _,row in ipairs(M.tasks) do if row.due and row.family=="DG" then t=row;break end end;t.primary=M.selfGUID;M:RefreshCountdown(now);timer=M.nativeDBM.timer
check(timer.active and timer.seconds==5,"live bar uses assignment deadline, not boss expiry")
fire("DBM_TimerPause","blight");check(not timer.active,"pause cancels native scheduled countdown")
now=now+5;fire("DBM_TimerResume","blight");check(timer.active and timer.seconds==5,"resume restarts corrected native countdown")
t.primary="T";M:RefreshCountdown(now);check(not timer.active,"others never trigger personal countdown")
t.primary=M.selfGUID;M:RefreshCountdown(now);now=t.due;M:Tick(now)
check(not timer.active and nativeWarnings[#nativeWarnings].text:find("use now!"),"actual call uses DBM warning")
M:EndPull("WIPE",now)
local root=ElvUI[1].Options.args.mortoizesRaidCooldowns
check(root.args.plan and root.args.overview.args.live and root.args.display,"real ElvUI configuration groups")
local p=root.args.plan.args
check(p.setup10 and p.setup25 and p.raid and p.assignments,"native roster-only preview and full raid overview")
check(not p.simulation and not p.arm and not p.share and not p.mode and not p.task and not p.person,"no event simulator, arm/share workflow or mandatory task editing")
check(not p.overrides and p.assignments.childGroups=="tree" and not p.assignments.inline,"native encounter panels")
local old=M.db.selected
local inline=p.assignments.args.boss_Festergut.args.task_1.args
check(inline.player_1.type=="toggle" and inline.up_1.type=="execute","controls beside the task")
inline.down_1.func();inline.up_2.func()
check(M:RuleSetting("raidOrders","Festergut","1",4)[1]=="Alpha" and M.db.selected==old,"player binding saved without changing legacy data")
M.selfGUID="T";check(not root.args.overview.args.live.disabled and not p.setup10.disabled(),"viewer can inspect and load sample without leader rights")
local path;ElvUI[1].ToggleOptionsUI=function(_,v) path=v end
SlashCmdList.MORTOIZESRAIDCOOLDOWNS("")
check(path=="mortoizesRaidCooldowns,plan","slash opens native ElvUI plan page")
local options=ElvUI[1].Options.args.mortoizesRaidCooldowns.args
check(options.help.args.history.args.export.multiline and options.raid.args.external.args.rows.type=="description","history/export and raid CDs stay native")
check(not options.overview.args.live.args.live and not options.display.args.hud,"no standalone launchers or HUD settings")
local frameCount=#createdFrames
for _,entry in ipairs({"test","move","done","raid","hud raid","help",""}) do SlashCmdList.MORTOIZESRAIDCOOLDOWNS(entry) end
check(#createdFrames==frameCount and not M.window and not M.export and not M.hud and not M.presentationPanel,"all public display entrypoints remain inside native hosts")
local refreshed=0;local selectedTab="assignments";local dialogOpen=true
ElvUI[1].Libs={AceConfigDialog={OpenFrames={ElvUI=true},GetStatusTable=function(_,app,path) return {groups={selected=path and selectedTab or "mortoizesRaidCooldowns"}} end,Close=function() dialogOpen=false end},AceConfigRegistry={NotifyChange=function(_,app) assert(app=="ElvUI");refreshed=refreshed+1 end}}
M:RefreshUI();check(refreshed==1,"visible raid assignments refresh in native ElvUI")
selectedTab="plan";M.planViewDirty=true;M:RefreshUI();check(refreshed==2,"inline plan refreshes received and edited assignments")
M:StartPresentation("demo");check(not dialogOpen and #createdFrames==frameCount,"demo closes only native options, creates no controls")
return checks
