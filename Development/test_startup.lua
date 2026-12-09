local M=MortoizesRaidCooldowns
local checks=0;local function check(v,msg) checks=checks+1;assert(v,msg) end
local guid,class=UnitGUID,UnitClass
UnitGUID=function() return nil end
UnitClass=function() return nil,nil end
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
check(M.db~=nil,"store initializes before player identity")
check(M.nativeDBM==nil and DBM.callbacks.DBM_Pull~=nil,"DBM attachment completes despite missing identity")
check(ElvUI[1].Options.args.mortoizesRaidCooldowns~=nil,"options installation not aborted")
check(not M:OwnTankDefenses(now),"missing identity defers collection")
check(not M:StoreTankDefense(nil,{},{}),"nil GUID cannot become a table key")
M.frame.scripts.OnUpdate(M.frame,9)
check(not next(M.tankDefenses or {}),"early update creates no fictitious character")
UnitGUID=guid
check(not M:OwnTankDefenses(now),"GUID alone is insufficient before class exists")
UnitClass=class
GetSpellName=function(i) return i==1 and "Spell498" or nil end
M.frame.scripts.OnEvent(M.frame,"PLAYER_ENTERING_WORLD")
M:BeginDBM({id="Festergut"},0)
check(M.selfGUID=="A" and M.tankDefenses.A.DP.known,"world entry immediately retries and learns own defense")
check(M.caps.A.SELF_DP.known,"deferred collection feeds planner")
GetSpellName=function() return nil end
M.frame.scripts.OnEvent(M.frame,"SPELLS_CHANGED")
check(not M.tankDefenses.A.DP.known,"spell changes refresh personal catalog")
return checks
