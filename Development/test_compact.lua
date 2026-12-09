local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0;local function check(v,msg) checks=checks+1;assert(v,msg) end
M:LoadRaidSetup(25);M:InstallOptions()
local plan=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args
local a=plan.assignments.args.boss_Festergut.args.task_1.args
check(a.player_1.type=="toggle" and a.player_1.args==nil,"player name, ability and enabled state in one control")
check(a.up_1.width<=0.3 and a.up_1.image and a.up_1.imageWidth==32,"compact texture arrow")
check(a.summary.hidden(),"long task explanation opt-in")
plan.details.set(nil,true);check(not a.summary.hidden(),"details remain available")
check(plan.assignments.args.boss_Festergut.name=="Festergut" and not plan.assignments.args.boss_Festergut.inline,"named native encounter frame")
check(not plan.assignments.args.section_Festergut and not plan.expand and not plan.collapse,"no oversized section buttons")
local notifications=0;local tab="plan";local dragging=false
IsMouseButtonDown=function() return dragging end
ElvUI[1].Libs={AceConfigDialog={OpenFrames={ElvUI=true},GetStatusTable=function(_,app,path) return {groups={selected=path and tab or "mortoizesRaidCooldowns"}} end},AceConfigRegistry={NotifyChange=function() notifications=notifications+1 end}}
M.planViewDirty=nil
for i=1,10 do M:Dirty();M:RefreshUI() end
check(notifications==0,"ordinary cooldown changes never rebuild editable plan")
M.planViewDirty=true;dragging=true;M:RefreshUI()
check(notifications==0 and M.planViewDirty,"dragging defers structural refresh without losing it")
dragging=false;M:RefreshUI();check(notifications==1 and not M.planViewDirty,"one deferred refresh after release")
tab="assignments";M:RefreshUI();check(notifications==2,"live assignments retain refresh")
M.raidSetup=nil
local snapshot={guid="A",stamp=epoch,pointsText="51/20/0",activeGroup=1}
local reads,registrations=0,0;local owner,callback
ElvUI[1].InspectData={GetCharacter=function(_,guid) reads=reads+1;if guid=="A" then return snapshot,"U" end end,
 RegisterCallback=function(_,o,f) registrations=registrations+1;owner=o;callback=f end}
M:ReadInspectContext();M:ReadInspectContext()
check(registrations==1 and M.roster.A.inspect.points=="51/20/0","one central-service subscription, shared snapshot read")
local before=reads;callback(owner,"UPDATE","A")
check(reads==before+1,"update reads only affected character")
M.planViewDirty=nil;M.dirty=false
callback(owner,"UPDATE","STRANGER")
check(reads==before+1 and not M.dirty and not M.planViewDirty,"stranger inspect never rebuilds raid editor")
callback(owner,"UPDATE","A")
check(not M.dirty and not M.planViewDirty,"identical inspect snapshot never rebuilds editor")
snapshot.stamp=snapshot.stamp+1;callback(owner,"UPDATE","A")
check(not M.dirty and not M.planViewDirty,"timestamp-only refresh does not rebuild editor")
snapshot.pointsText="52/19/0";callback(owner,"UPDATE","A")
check(M.dirty and M.planViewDirty,"changed talents invalidate real raid editor")
M.dirty=false;M.planViewDirty=nil;M.raidSetup={}
local sampleReads=reads;callback(owner,"UPDATE","A");callback(owner,"ROSTER");callback(owner,"PURGED")
check(reads==sampleReads and not M.dirty and not M.planViewDirty,"sample is isolated from central inspect traffic")
M.raidSetup=nil;snapshot.pointsText="51/20/0"
before=reads-1
callback(owner,"PURGED")
check(not M.roster.A.inspect and snapshot.pointsText=="51/20/0","purge clears derived data, shared snapshot untouched")
check(reads==before+1,"purge does not immediately refill shared storage")
M:StartPresentation("demo")
check(#M.demoTimers==3 and M.nativeDBM.timer.active,"full native DBM package has four bars")
for _,t in ipairs(M.demoTimers) do check(t.active and t.voice==0,"secondary bars cannot overlap countdown voices") end
local originalTasks=M.tasks;now=now+15;M:UpdatePresentation(now)
check(nativeWarnings[#nativeWarnings].text:find("Innervate on",1,true),"package includes named healer mana warning")
M:StopPresentation()
local stopped=true;for _,t in ipairs(M.demoTimers) do stopped=stopped and not t.active end
check(stopped and not M.nativeDBM.timer.active,"stop clears every native test bar")
check(M.tasks==originalTasks and not M.active,"presentation creates no encounter or combat assignment")
M.raidSetup={};M.active=nil;M.observedEncounter=nil;M.outbox={};M.planDirty=false;M.dirty=false
local empty=M.outbox;local flushes=0;local oldFlush=M.Flush
M.Flush=function(...) flushes=flushes+1;return oldFlush(...) end
for i=1,600 do M.frame.scripts.OnUpdate(M.frame,1/60) end
check(flushes==0 and M.outbox==empty,"idle frames never flush or replace an empty queue")
M.Flush=oldFlush
return checks
