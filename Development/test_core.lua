local M=MortoizesRaidCooldowns
local checks=0
local function check(x,msg) checks=checks+1;assert(x,msg) end
local function new()
 local m=setmetatable({roster={},caps={},tasks={},revision=0,abilities=M.abilities},{__index=M})
 assert(m:Init({}));m.epoch=100;m.selfGUID="A";m.leaderGUID="A"
 m.IsCoordinator=function(s) return s.selfGUID==s.leaderGUID end
 m.Alert=function() return true end;m.PlanChanged=function(s) s.planDirty=true end
 m.roster={A={name="Alpha",class="PALADIN",online=true},B={name="Beta",class="PALADIN",online=true},T={name="Tank",class="WARRIOR",online=true}}
 return m
end
local function row(id,f,offset,pin,target)
 return {id=id,family=f or "DG",trigger="pull",key=0,occurrence=1,offset=offset or 10,window=4,target=target or "raid",pin=pin or "",lead=5}
end
local function profile(rows) return {boss="Festergut",mode=4,rows=rows} end
local function ready(m,g,f,at,cd) m:SetCapability(g,f or "DG",true,at or 0,cd or 120,0,"reported") end
local m=new();ready(m,"A");ready(m,"B")
local plan=m:BuildPlan(profile({row("1",nil,10),row("2",nil,30)}),0)
check(plan[1].primary=="A" and plan[2].primary=="B","cooldown conflict rotates primary")
check(not plan[1].backup and not plan[2].backup,"backup cannot consume another committed primary")
plan=m:BuildPlan(profile({row("1",nil,10),row("2",nil,30,"Alpha")}),0)
check(plan[1].primary=="B" and plan[2].primary=="A","later manual pin reserved before automatic assignment")
m.roster.B.dead=true;plan=m:BuildPlan(profile({row("1",nil,10),row("2",nil,30,"Alpha")}),0)
check(not plan[1].primary,"cannot invent unavailable coverage")
m.roster.B.dead=false
check(not m:Available("A","DG",100,26),"stale peer report unknown")
check(not m:ValidateProfile(profile({row("1"),row("1")})),"duplicate id rejected")
local bad=row("1");bad.offset=0/0;check(not m:ValidateProfile(profile({bad})),"NaN rejected")
local parsed=m:ParseProfile("Festergut",4,"1;DG;timer;69195;1;-1;4;raid;;5")
check(parsed and parsed.rows[1].pin=="","empty pin survives parser")
check(not m:ParseProfile("Festergut",4,"bad"),"malformed strategy rejected")
check(not m:ValidateProfile(profile({row("1","HOP",10,"","raid")})),"single-target family requires target")
ready(m,"A","HOP",0,180);ready(m,"B","HOP",0,180)
m.lockouts={T={[25771]=120}};plan=m:BuildPlan(profile({row("1","HOP",10,"","Tank")}),0)
check(not plan[1].primary,"Forbearance blocks assignment")
m.lockouts={};plan=m:BuildPlan(profile({row("1","HOP",10,"","Tank"),row("2","HOP",30,"","Tank")}),0)
check(plan[1].primary and not plan[2].primary,"target lockout reserved across casters")
ready(m,"A","DSAC");plan=m:BuildPlan(profile({row("1","DG",10,"Alpha"),row("2","DSAC",30,"Alpha","Alpha")}),0)
check(plan[1].primary and not plan[2].primary,"DSac and DG share cooldown resource")

m=new();ready(m,"A");ready(m,"B")
assert(m:Arm(parsed,0));check(not m.tasks[1].due and not m.tasks[1].primary,"timer is unknown before event")
check(not m:StartPull("LichKing",4,0,100),"wrong boss does not start")
check(not m:StartPull("Festergut",2,0,100),"wrong mode does not start")
assert(m:StartPull("Festergut",4,0,100))
m:TimerStart("irrelevant",nil,5,0,"Festergut")
m:TimerStart("blight",69195,20,0,"Festergut")
check(m.tasks[1].due==19 and m.tasks[1].primary=="A","DBM timer drives window and plan")
m:TimerUpdate("blight",2,30,2);check(m.tasks[1].due==29,"timer update shifts uncalled task")
m:TimerStop("blight",3);m:Tick(3);check(m.tasks[1].result=="CANCELLED","timer stop cancels uncalled task on next tick")

local function runAura(family,spell,stop,all)
 local x=new();ready(x,"A",family,0,120);x:Arm(profile({row("1",family,10,"Alpha",family=="DG" and "raid" or "Tank")}),0);x:StartPull("Festergut",4,0,100)
 x:Tick(5);x:Tick(10)
 x:Observe({time=10,event="SPELL_CAST_SUCCESS",source="A",target="T",spell=family=="DG" and 64205 or spell})
 for _,target in ipairs(all and {"A","B","T"} or {"T"}) do
  x:Observe({time=10,event="SPELL_AURA_APPLIED",source="A",target=target,spell=spell})
  x:Observe({time=10,event="SPELL_AURA_REFRESH",source="A",target=target,spell=spell})
  if stop then x:Observe({time=stop,event="SPELL_AURA_REMOVED",source="A",target=target,spell=spell}) end
 end
 return x
end
m=runAura("DG",70940,nil,true)
m:Observe({time=10.171,event="SPELL_AURA_REMOVED",source="A",target="A",spell=64205});m:Tick(14.6)
check(m.tasks[1].result=="SUCCESS","short DSac does not remove DG coverage")
check(#m.tasks[1].coverage.T==1,"application + refresh remains one continuous interval")
m=runAura("DG",70940,nil,false);m:Tick(14.6)
check(m.tasks[1].result=="UNKNOWN","partial observation is not raid-wide success or player fail")
m=runAura("HOP",10278,12,false);m:Tick(14.6)
check(m.tasks[1].result=="DEVIATION" and m.tasks[1].reason=="PARTIAL_WINDOW","observed early aura end")
m=runAura("HOP",10278,nil,false);m:Tick(14.6)
check(m.tasks[1].result=="SUCCESS","single target observed coverage")
local c=m.caps.A.HOP.ready;m:Observe({time=11,event="SPELL_AURA_REFRESH",source="A",target="T",spell=10278});check(m.caps.A.HOP.ready==c,"aura refresh does not restart cooldown")
m=new();ready(m,"A");ready(m,"B");m:Arm(profile({row("1")}),0);m:StartPull("Festergut",4,0,100)
check(m.tasks[1].backup=="B","spare backup selected")
m.roster.A.dead=true;m:Tick(5);check(m.tasks[1].primary=="B" and m.tasks[1].original=="A","definite death promotes backup")
check(not m.tasks[1].called and m.tasks[1].due==10,"early backup promotion preserves the intended cast window")
m:Tick(14.6);check(m.tasks[1].result=="UNKNOWN","absent execution never invents failure")
m:EndPull("WIPE",15);check(#m.history==1 and not m.armed,"bounded pull history and explicit rearm")
local db=m.db;db.interrupted={boss="Festergut"};local x=new();x:Init(db);check(x.history[1].result=="RELOAD_GAP" and not x.active,"reload records gap, no stale runtime restore")

-- No remote verdict becomes local evidence; bridge matches current encounter and start clock.
m=runAura("HOP",10278,nil,false)
local published
MortoizesRaidFails={GetEncounterSnapshot=function() return {pullId="F1",boss="Festergut",mode=4,started=0} end,PublishAssignmentResult=function(_,v) published=v;return true end}
m:Tick(14.6);check(published and published.result=="SUCCESS" and published.pullId=="F1","versioned Fails bridge")
published=nil;MortoizesRaidFails.GetEncounterSnapshot=function() return {pullId="F2",boss="Festergut",mode=4,started=1000} end
m:PublishResult(m.tasks[1]);check(not published,"different attempt never receives result")
MortoizesRaidFails=nil

-- Wire transaction is atomic, sender-authorized and replay-resistant.
local leader=new();ready(leader,"A");ready(leader,"B");leader:Arm(profile({row("1")}),0);assert(leader:SharePlan(0))
local peer=new();peer.selfGUID="B";peer.leaderGUID="A"
local messages={};for _,msg in ipairs(leader.outbox) do messages[#messages+1]=type(msg)=="function" and msg(0) or msg end
for _,msg in ipairs(messages) do check(#msg<=240,"wire length") end
check(not peer:Receive(messages[1],"Beta",0),"self/untrusted plan rejected")
check(peer:Receive(messages[1],"Alpha",0),"authorized header accepted")
check(not peer:Receive(messages[#messages],"Alpha",0),"incomplete snapshot cannot commit")
check(not peer.armed,"incomplete transaction leaves previous state intact")
for i=2,#messages do assert(peer:Receive(messages[i],"Alpha",0)) end
check(peer.armed and peer.tasks[1].primary=="A","complete snapshot committed")
check(not peer:Receive(messages[1],"Alpha",1),"old revision rejected")
check(not peer:Receive("C|PS|1|0|180","Alpha",1),"class-mismatched capability rejected")
check(peer:Receive("C|DG|1|10|120","Alpha",1),"self-described capability accepted")
check(peer.caps.A.DG.ready==11,"cooldown delta uses local clock")
check(not peer:Receive("C|DG|1|nan|120","Alpha",1),"nonfinite network payload rejected")
check(peer:Receive("X|100|1|999","Alpha",2) and not peer.armed,"coordinator stop propagated")
local missing=new();ready(missing,"A","HOP",0,180)
check(not missing:BuildPlan(profile({row("1","HOP",10,"Alpha","Absent")}),0)[1].primary,"unknown target cannot be assigned")
local store={profiles={},defaultsInstalled=true};missing:Init(store);check(not next(store.profiles),"deleting the last profile does not resurrect defaults")
leader=new();ready(leader,"B");leader:Arm(profile({row("remote",nil,10,"Beta")}),0)
peer=new();peer.selfGUID="B";peer.leaderGUID="A";peer.notices=0;peer.Alert=function(s,task,nowCall) if nowCall then s.notices=s.notices+1 end end
leader:SharePlan(0)
for _,msg in ipairs(leader.outbox) do assert(peer:Receive(type(msg)=="function" and msg(0) or msg,"Alpha",0)) end
leader.outbox={};assert(leader:StartPull("Festergut",4,0,100));assert(peer:StartPull("Festergut",4,0,100))
leader:Tick(10);leader:SharePlan(10)
for _,msg in ipairs(leader.outbox) do assert(peer:Receive(type(msg)=="function" and msg(10) or msg,"Alpha",10)) end
check(peer.notices==1,"remote called state triggers personal NOW instead of suppressing it")
peer:Tick(10.1);check(peer.notices==1,"remote call is not alerted twice")
leader=new();ready(leader,"A");ready(leader,"B");leader:Arm(profile({row("1")}),0);leader:StartPull("Festergut",4,0,100);leader:Tick(5)
leader.caps.A.DG.ready=100;leader:Allocate(leader.tasks,6)
check(leader.tasks[1].primary=="A","preannounced assignment not silently replaced")
local sh=new();sh.roster.A.class="SHAMAN";sh.roster.B.class="SHAMAN";ready(sh,"A","HERO",0,300);ready(sh,"B","HERO",0,300)
local hp=sh:BuildPlan(profile({row("1","HERO",10),row("2","HERO",100)}),0)
check(hp[1].primary and not hp[2].primary,"two shamans cannot bypass raid recipient lockout")
sh.lockouts={T={[57724]=600}}
check(not sh:BuildPlan(profile({row("1","HERO",10)}),0)[1].primary,"known locked raid recipient prevents full-raid Hero assignment")
local pala=new();ready(pala,"A","HOSAC",0,120);ready(pala,"A","HOP",0,180)
hp=pala:BuildPlan(profile({row("1","HOSAC",10,"Alpha","Tank"),row("2","HOP",12,"Alpha","Tank")}),0)
check(hp[1].primary and not hp[2].primary,"same-paladin overlapping Hands cannot replace promised coverage")
local tooLong=row("1");tooLong.window=20;check(not pala:ValidateProfile(profile({tooLong})),"impossible nominal duration rejected")
return checks
