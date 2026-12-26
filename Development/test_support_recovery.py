"""Real support creation/recovery/Observe paths with explicit native unit state."""
import unittest
from wrath_helper_fixture import client

SETUP='''
M.db.enabled=true;M.db.automatic=true;M.raidSetup=nil;M.simulation=nil
M.active={boss='Festergut',mode=4,started=90,revision=1,coordinatorEpoch=M.epoch}
M.autoState={serial=0};M.tasks={};M.nextSupport=0
M.roster={A={name='Alpha',class='PALADIN',unit='player',online=true,role='HEAL'},
  D={name='Druid',class='DRUID',unit='raid2',online=true,role='HEAL'},
  O={name='OtherDruid',class='DRUID',unit='raid4',online=true,role='HEAL'},
  H={name='Healer',class='PRIEST',unit='raid3',online=true,role='HEAL',dead=true},
  T={name='Tank',class='WARRIOR',unit='raid1',online=true,role='TANK',dead=true}}
Units={player='A',raid1='T',raid2='D',raid3='H',raid4='O'};Dead={T=true,H=true};Visible=true;Health=100;Mana=100
function UnitGUID(u)return Units[u]end
function UnitIsDeadOrGhost(u)return Dead[Units[u]]or false end
function UnitIsGhost()return false end
function UnitIsVisible()return Visible end
function UnitHealth()return Health end;function UnitHealthMax()return 100 end
function UnitPower()return Mana end;function UnitPowerMax()return 100 end;function UnitPowerType()return 0 end
-- Seed the existing stored policy directly. UI write permission/recovery is
-- exercised by separate suites; this fixture starts with a reviewed plan.
for _,rule in ipairs(M.supportBoss.rules)do
  M:WritePolicyCell('raidDisabled',M:RuleStorageKey('RaidSupport',4),rule.id,rule.id~='14'and true or nil)
end
M:SetCapability('D','REBIRTH',true,now,600,now,'reported')
function Request(target)
  local t=assert(M:CreateSupportTask(M.supportBoss.rules[14],target or'T',nil,now))
  assert(t.family=='REBIRTH'and t.primary=='D'and t.state~='FINAL');return t
end
'''

class SupportRecoveryTests(unittest.TestCase):
    def each(self,body):
        for engine in ('lua51','luajit21'):
            with self.subTest(engine=engine):
                vm=client(engine);vm.run(SETUP);vm.run(body)

    def test_actual_death_dispatch_then_living_tank_cancels_without_cast_or_success(self):
        self.each('''M:UpdateCombatRes(now);assert(#M.tasks==1)
          local t=M.tasks[1];assert(t.target=='Tank'and t.primary=='D'and t.supportRuleId=='14')
          M:UpdateSupport(now);assert(t.state~='FINAL')
          M.roster.T.dead=false;Dead.T=false;M:UpdateSupport(now+1)
          assert(t.state=='FINAL'and t.result=='CANCELLED'and t.reason=='SUPPORT_CONDITION_RECOVERED')
          assert(not t.cast and #t.evidence==0)''')

    def test_healer_recovery_does_not_require_a_tank_role_or_health_threshold(self):
        self.each('''local t=Request('H');M.roster.H.dead=false;Dead.H=false
          M:UpdateSupport(now);assert(t.state=='FINAL'and t.result=='CANCELLED'and not t.cast)''')

    def test_missing_invisible_offline_dead_or_reused_unit_never_cancels(self):
        self.each('''local t=Request();M.roster.T.dead=false;Dead.T=false
          for _,fault in ipairs({'dead','roster_dead','offline','invisible','missing','reused','no_reader'})do
            local r=M.roster.T;r.online=true;r.unit='raid1';r.dead=false;Dead.T=false;Units.raid1='T';Visible=true
            local reader=UnitIsDeadOrGhost
            if fault=='dead'then Dead.T=true elseif fault=='roster_dead'then r.dead=true
            elseif fault=='offline'then r.online=false elseif fault=='invisible'then Visible=false
            elseif fault=='missing'then r.unit=nil elseif fault=='reused'then Units.raid1='OtherIdentity'
            elseif fault=='no_reader'then UnitIsDeadOrGhost=nil end
            M.nextSupport=0;M:UpdateSupport(now);assert(t.state~='FINAL',fault)
            UnitIsDeadOrGhost=reader
          end''')

    def test_own_resurrection_offer_remains_success_and_cast_only_waits(self):
        self.each('''local t=Request()
          M:Observe({time=now,event='SPELL_CAST_SUCCESS',spell=48477,source='D',target='T'})
          assert(t.cast and t.state~='FINAL')
          M.roster.T.dead=false;Dead.T=false;M:UpdateSupport(now+1);assert(t.state~='FINAL')
          M:Observe({time=now+1,event='SPELL_RESURRECT',spell=48477,source='D',target='T'})
          assert(t.state=='FINAL'and t.result=='SUCCESS'and t.reason=='OBSERVED_RESURRECTION_OFFER')''')

    def test_foreign_or_wrong_target_offer_does_not_claim_our_success(self):
        self.each('''local t=Request()
          M:Observe({time=now,event='SPELL_RESURRECT',spell=48477,source='O',target='T'})
          M:Observe({time=now,event='SPELL_RESURRECT',spell=48477,source='D',target='H'})
          assert(t.state~='FINAL'and not t.cast and #t.evidence==0)
          M.roster.T.dead=false;Dead.T=false;M:UpdateSupport(now)
          assert(t.result=='CANCELLED'and t.reason=='SUPPORT_CONDITION_RECOVERED')''')

    def test_thresholdless_manual_rule_never_reads_health_or_cancels(self):
        self.each('''M:SetCapability('H','PS',true,now,180,now,'reported');M.roster.H.dead=false;Dead.H=false
          M.roster.T.dead=false;Dead.T=false
          local t=WTask('PS');t.primary='H';t.supportRuleId='7';M.tasks={t}
          UnitHealth=function()error('manual defense must not read health')end
          M:UpdateSupport(now);assert(t.state~='FINAL')
          assert(not M:SupportCondition(M.supportBoss.rules[7],'T',M.roster.T,'Tank'))''')

    def test_health_mana_and_shield_keep_their_own_condition_semantics(self):
        self.each('''M.roster.T.dead=false;Dead.T=false;M.roster.H.dead=false;Dead.H=false
          local health=M.supportBoss.rules[3];Health=20
          local need,_,recovered=M:SupportCondition(health,'T',M.roster.T,'Tank');assert(need and not recovered)
          Health=70;local need,_,recovered=M:SupportCondition(health,'T',M.roster.T,'Tank');assert(not need and recovered)
          local mana=M.supportBoss.rules[2];Mana=10
          local need,_,recovered=M:SupportCondition(mana,'H',M.roster.H,'Tank');assert(need and not recovered)
          Mana=90;local need,_,recovered=M:SupportCondition(mana,'H',M.roster.H,'Tank');assert(not need and recovered)
          UnitBuff=function()end
          local need,_,recovered=M:SupportCondition(M.supportBoss.rules[1],'T',M.roster.T,'Tank');assert(need and not recovered)''')

    def test_malformed_threshold_or_native_observation_is_unknown_not_recovered(self):
        self.each('''M.roster.T.dead=false;Dead.T=false;local rule=M.supportBoss.rules[3]
          for _,value in ipairs({false,'bad',0/0,math.huge,-1,101})do
            M.SupportThreshold=function()return value end
            local need,_,recovered=M:SupportCondition(rule,'T',M.roster.T,'Tank');assert(not need and not recovered)
          end
          M.SupportThreshold=function()end
          local need,_,recovered=M:SupportCondition(rule,'T',M.roster.T,'Tank');assert(not need and not recovered)
          M.SupportThreshold=function()return 25 end
          for _,value in ipairs({false,'bad',0/0,math.huge,-1})do
            Health=value;local need,_,recovered=M:SupportCondition(rule,'T',M.roster.T,'Tank');assert(not need and not recovered)
          end''')

if __name__=='__main__':unittest.main()
