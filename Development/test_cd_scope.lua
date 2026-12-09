local M=MortoizesRaidCooldowns
local checks=0;local function check(v,msg) checks=checks+1;assert(v,msg) end
local reads=0
GetSpellCooldown=function() reads=reads+1;return 0,0,1 end
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
check(reads==0,"startup reads learned abilities but no cooldowns")
M.frame.scripts.OnUpdate(M.frame,10)
check(reads==0,"raid instance outside encounter has no periodic cooldown polling")
M.outbox={};M:SendCapabilities(now);M:SendTankDefenses(now)
check(#M.outbox==0,"no cooldown telemetry queued before pull")
check(not M:Receive("C|HOP|1|0|300","Beta",now),"cooldown report ignored outside encounter")
check(not M:Receive("D|DP|1|0|0","Beta",now),"personal report ignored outside encounter")
M:BeginDBM({id="Festergut"},0)
check(M:LiveCooldownContext() and reads>0,"pull immediately primes live cooldown data")
M.outbox={};M:SendCapabilities(now);M:SendTankDefenses(now)
check(#M.outbox>0,"telemetry enabled during actual raid encounter")
local count=reads;M.frame.scripts.OnUpdate(M.frame,8)
check(reads>count,"live encounter polling continues")
fire("DBM_Wipe",{id="Festergut"});count=reads
M.frame.scripts.OnUpdate(M.frame,10)
check(not M:LiveCooldownContext() and reads==count,"wipe stops polling immediately")
local before=#wire
for i=1,40 do now=now+0.2;M:Flush(now) end
local leaked=false
-- Inspect exact protocol prefix; policy messages remain allowed before pulls.
for i=before+1,#wire do local first=wire[i][2]:sub(1,2);if first=="C|" or first=="D|" then leaked=true end end
check(not leaked,"queued cooldown closures cannot transmit after wipe")
M.observedEncounter={boss="Festergut",mode=4,started=now};M.active=nil
check(M:LiveCooldownContext(),"DBM-observed follower may report before urgent assignment arrives")
local instance=GetInstanceInfo
GetInstanceInfo=function() return "City","none",0 end
check(not M:LiveCooldownContext(),"encounter marker cannot enable tracking outside raid instance")
GetInstanceInfo=instance;raidCount=0
check(not M:LiveCooldownContext(),"solo player never enables raid telemetry")
raidCount=3;M.raidSetup={}
check(not M:LiveCooldownContext(),"sample preview never enables live telemetry")
return checks
