"""Completed-session polling, native roster wakeup and rejoin confirmation."""
from pathlib import Path
import argparse,json
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--source',type=Path);args=parser.parse_args()
source=args.source or ROOT/'Source/Mortoizes_RaidCooldowns'
v=LuaRuntime(unpack_returned_tuples=True)
v.execute('''MortoizesRaidCooldowns={db={enabled=true}};M=MortoizesRaidCooldowns;clock=100;reads=0;writes=0;authority=true;combat=false
function GetTime()return clock end;function GetRealmName()return "Realm"end;function InCombatLockdown()return combat end
function GetNumRaidMembers()return 25 end;function IsRaidLeader()return authority end
groups={};guids={};for i=1,25 do groups[i]=math.ceil(i/5);guids[i]="guid"..i end
function GetRaidRosterInfo(i)reads=reads+1;return "Player"..i,0,groups[i]end
function UnitGUID(unit)return guids[tonumber(unit:match("raid(%d+)"))]end
function SetRaidSubgroup(index,group)writes=writes+1;requested={index,group}end
function M:Text(a,b)return a end
local slots={};for i=1,25 do slots[i]={id="s"..i,characterName="Player"..i,group=math.ceil(i/5)}end
s={plan={slots=slots,size=25},states={},raidRolesComplete=true};M.premadeSession=s
''')
for name in ['Invitations.lua','PremadePolicy.lua','DKPLootBridge.lua','PremadeNativeRoles.lua','RaidServices.lua']:
    v.execute((source/name).read_text('utf-8-sig'))
checks=v.execute('''
local checks=0;local function check(x,msg)checks=checks+1;assert(x,msg)end
function M:UpdatePremadeInvitations()self:ApplyPremadeRaidRoles(s)end
M:ApplyPremadeRaidRoles(s);check(reads==25 and s.raidRolesComplete,"initial membership snapshot")
reads=0;for i=1,100 do M:ApplyPremadeRaidRoles(s)end;check(reads==0 and writes==0,"completed unchanged session performs no per-tick roster reads")
clock=109;M:ApplyPremadeRaidRoles(s);check(reads==0,"fallback is not polled early")
clock=110;M:ApplyPremadeRaidRoles(s);check(reads==25,"missed-event fallback reads after ten seconds")
reads=0;M:RaidServiceEvent("RAID_ROSTER_UPDATE");check(reads==25,"native roster event bypasses completed fallback gate")
-- A rejoined GUID must go through the normal bounded group move/ack path.
guids[1]="rejoined-guid";groups[1]=6;reads=0
M:RaidServiceEvent("RAID_ROSTER_UPDATE")
check(reads==25 and writes==1 and requested[1]==1 and requested[2]==1,"rejoin schedules required native group move")
check(s.states.s1=="GROUP_PENDING" and not s.raidRolesComplete,"sent move is not a fabricated confirmation")
clock=113;groups[1]=1;M:RaidServiceEvent("RAID_ROSTER_UPDATE")
check(s.raidRolesComplete and s.states.s1=="GROUP_CONFIRMED","native roster read confirms completed placement")
reads=0;authority=false;s.groupRosterDirty=true;M:ApplyPremadeRaidRoles(s)
check(reads==0 and writes==1,"authority loss never enters native group processing")
authority=true;combat=true;M:ApplyPremadeRaidRoles(s)
check(reads==0 and writes==1,"combat keeps protected group writes blocked")
return checks
''')
print(json.dumps({'passed':True,'checks':checks,'lua':'5.1','native_effects':'recorders only','live_client_tested':False}))
