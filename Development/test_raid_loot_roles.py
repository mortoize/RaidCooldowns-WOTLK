"""Current TOC: optional DKP context, no protected invite calls, secure MT gate."""
import unittest
from party_clients import client

SETUP=r'''
M.raidSetup=nil;combat=false;InCombatLockdown=function()return combat end
M.CanInvitePlayers=function()return true end
GetRealmName=function()return 'Realm'end;GetGuildInfo=function()return 'Guild'end
raidCount=2
local units={player='Ember',raid1='Ember',raid2='Aegis'}
UnitName=function(u)return units[u]end
UnitGUID=function(u)return units[u]and 'GUID_'..units[u]end
GetRaidRosterInfo=function(i)return i==1 and'Ember'or'Aegis',i==1 and 2 or 0,1 end
M.InviteMemberUnit=function(_,n)return n=='Aegis'and'raid2'or n=='Ember'and'raid1'end
M.roster={GUID_Aegis={name='Aegis',unit='raid2',online=true},GUID_Ember={name='Ember',unit='raid1',online=true}}
M.selfGUID='GUID_Ember'
calls={};SetPartyAssignment=function()error('FORBIDDEN native MT')end
SetLootMethod=function(...)calls[#calls+1]={'loot',...}end
SetLootThreshold=function(...)calls[#calls+1]={'threshold',...}end
nativeMT={};GetPartyAssignment=function(_,u)return nativeMT[u]end
plan={id='p1',name='Raid',guild='Realm:Guild',raid='ICC',size=10,slots={
 {id='a',characterName='Aegis',role='TANK',mainTank=true,group=1,lootMaster=false},
 {id='b',characterName='Ember',role='DPS',group=1,lootMaster=true}}}
s={plan=plan,guild=plan.guild,states={},started=100};M.premadeSession=s
M.inviteFrame=CreateFrame('Frame');M.inviteFrame:Show()
M.inviteFrame.GetRight=function()return 800 end;M.inviteFrame.GetBottom=function()return 100 end
function provider()
 MortoizeGuildDKPRaidLootAPI={GetCapabilities=function()return {api=1,context=1}end,
 GetContext=function()return {source='ACTIVE',status='READY',realm='Realm',guild='Realm:Guild',raid='ICC',size=10,lm='Aegis',desiredMethod='group',actualMethod='group',actualThreshold=2,collectionActive=true}end}
end
'''

class RaidLootRoles(unittest.TestCase):
 def setUp(self):
  self.vm=client('Ember');self.vm.execute(SETUP)

 def test_optional_context_recovery_copy_and_effective_lm(self):
  self.vm.execute("assert(select(2,M:PremadeLootContext(plan))=='UNAVAILABLE');provider();local c=assert(M:RefreshPremadeLoot(s));assert(s.effectiveLM=='Aegis'and s.lootStatus=='APPLIED');assert(not plan.slots[1].lootMaster and plan.slots[2].lootMaster);assert(M:PremadeEffectiveLootMaster(plan.slots[1],plan));c.lm='X';assert(M:PremadeLootContext(plan).lm=='Aegis');MortoizeGuildDKPRaidLootAPI=nil;M:RefreshPremadeLoot(s);assert(s.effectiveLM==nil and s.lootStatus=='UNAVAILABLE');provider();assert(M:RefreshPremadeLoot(s).lm=='Aegis');assert(#calls==0)")

 def test_wrong_raid_simulation_and_broken_provider_are_isolated(self):
  self.vm.execute("provider();local f=MortoizeGuildDKPRaidLootAPI.GetContext;MortoizeGuildDKPRaidLootAPI.GetContext=function()local c=f();c.size=25;return c end;assert(select(2,M:PremadeLootContext(plan))=='OTHER_RAID');MortoizeGuildDKPRaidLootAPI.GetContext=function()local c=f();c.source='SIMULATION';return c end;assert(not M:PremadeLootContext(plan));MortoizeGuildDKPRaidLootAPI.GetContext=function()error('provider')end;assert(select(2,M:PremadeLootContext(plan))=='UNAVAILABLE');assert(#calls==0)")

 def test_invitation_only_prepares_secure_action_and_raw_ack(self):
  self.vm.execute("M:ApplyPremadeMember(plan.slots[1],'raid2',s);assert(not s.applied.GUID_Aegis.nativeMTRequested);M:PreparePremadeMT(s);local b=assert(M.premadeMTButton);assert(b:GetAttribute('macrotext1')=='/stopmacro [combat]\\n/clearmaintank\\n/maintank Aegis');assert(s.mtStatus=='AWAITING_CLICK');b.scripts.PreClick(b);b.scripts.PostClick(b);assert(s.mtStatus=='CLICK_SENT'and not b:GetAttribute('type1'));assert(not M:NativeMTConfirmed(s));nativeMT.raid2=true;assert(M:NativeMTConfirmed(s));M:PreparePremadeMT(s);assert(s.mtStatus=='NATIVE_CONFIRMED'and not b:IsShown());assert(#calls==0)")

 def test_stale_target_stop_combat_and_multi_mt_disarm(self):
  self.vm.execute("M:PreparePremadeMT(s);local b=M.premadeMTButton;UnitGUID=function(u)return 'REPLACED'end;b.scripts.PreClick(b);assert(not b:GetAttribute('type1'));M:StopPremade();assert(not b.prepared and not M.premadeSession);assert(not M:NativeMTConfirmed(s))")
  self.vm.execute("M.premadeSession=s;plan.slots[2].mainTank=true;plan.slots[2].role='TANK';M:PreparePremadeMT(s);assert(not M.premadeMTButton:GetAttribute('type1'));combat=true;local b=M.premadeMTButton;b.SetAttribute=function()error('combat mutation')end;b.scripts.PreClick(b);b.scripts.PostClick(b);M:PreparePremadeMT(s);assert(#calls==0)")

 def test_group_progress_never_forces_master_or_waits_for_dkp(self):
  self.vm.execute("M:ApplyPremadeRaidRoles(s);assert(s.raidRolesComplete and s.states.a=='GROUP_CONFIRMED'and s.states.b=='GROUP_CONFIRMED');assert(#calls==0);provider();s.groupRosterDirty=true;M:ApplyPremadeRaidRoles(s);assert(s.lootStatus=='APPLIED'and #calls==0)")

 def test_zero_mt_plan_clears_and_native_override_does_not_fake_confirmation(self):
  self.vm.execute("plan.slots[1].mainTank=false;nativeMT.raid2=true;M.roster.GUID_Aegis.mainTank=false;M:PreparePremadeMT(s);local b=assert(M.premadeMTButton);assert(b:GetAttribute('macrotext1')=='/stopmacro [combat]\\n/clearmaintank');assert(not M:NativeMTConfirmed(s));nativeMT.raid2=nil;assert(M:NativeMTConfirmed(s));M:PreparePremadeMT(s);assert(s.mtStatus=='NATIVE_CONFIRMED'and not b:GetAttribute('type1'));assert(#calls==0)")

if __name__=='__main__':unittest.main()
