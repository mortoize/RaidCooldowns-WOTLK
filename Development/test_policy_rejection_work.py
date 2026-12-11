"""Bounded rejection cache with explicit producers, scope and temporal recovery."""
import os,unittest
from policy_work_fixture import VM,receive


def ready(kind='records',native_catalog=False,editor=False,caps=False):
    vm=VM();vm.run('NativeViewedRaid=M.ViewedRaid;NativeSetupMode=M.SetupMode');vm.limits()
    vm.v.globals().NativeCatalogEnabled=native_catalog
    vm.v.globals().EditorEnabled=editor
    vm.v.globals().KeepCaps=caps
    vm.v.globals().Kind=kind
    vm.run('''
      if NativeCatalogEnabled then M.catalogBosses=NativeCatalog end
      if not KeepCaps then M.caps={}end
      if EditorEnabled then
        M.configOwner=M.selfGUID;M.configOwnerToken=M.configToken
        local info=GetRaidRosterInfo;GetRaidRosterInfo=function(i)local name,rank=info(i);return name,i==2 and 1 or rank end
        PeerToken=M.epoch..':'..M.db.serial..':1:B';M.configPeers.B={token=PeerToken,at=100,joined=epoch}
      end
      M.policyRevision=7;M.policyFloor=7;M.policyDirty=true;M.policySending=nil;M.policyAcks={B=7};M.nextPolicy=0
      if Kind=='bytes'then SetBytes(241)else SetRecords(1025)end
      Attempts=0;local build=M.BuildPolicySnapshot
      M.BuildPolicySnapshot=function(self,...)Attempts=Attempts+1;return build(self,...)end
      function Tick(at)now=at;M:UpdatePolicySync(at)end
    ''')
    return vm


class PolicyRejectionWorkTests(unittest.TestCase):
    def test_static_rejected_generation_is_not_rebuilt_on_each_update(self):
        for kind in ('records','bytes'):
            with self.subTest(limit=kind):
                vm=ready(kind)
                vm.run('''
                  for i=0,99 do Tick(100+i*.02)end
                  assert(Attempts==1 and M.policyRejected and M.policyError and M.policyDirty)
                  assert(M.policyRevision==7 and M.policyAcks.B==7 and M.policySending==nil)
                  assert(#wire==0 and #M.outbox==0)
                ''')

    def test_explicit_input_change_wakes_parked_generation_and_commits(self):
        vm=ready()
        vm.run('''Tick(100);assert(Attempts==1);local generation=M.policyInputGeneration or 0
          SetRecords(0);M:MarkPolicyDirty();assert(M.policyRejected==nil);Tick(100.1)
          assert(Attempts==2 and M.policyInputGeneration>generation and M.policyRejected==nil)
          assert(M.policyRevision==8 and not M.policyError and not M.policyDirty)
        ''')

    def test_native_policy_setter_wakes_without_relying_on_dirty_boolean_edge(self):
        vm=ready(native_catalog=True)
        vm.run('''Tick(100);assert(M.policyDirty);SetRecords(0)
          assert(M:SetRaidBinding('Deathbringer','1','Alpha'));Tick(100.1)
          assert(Attempts==2 and M.policyRevision==8 and M.policyRejected==nil)
        ''')

    def test_resync_and_stale_requests_do_not_bypass_same_input_parking(self):
        vm=ready(editor=True)
        vm.run('''
          Tick(100);local generation=M.policyInputGeneration
          assert(M:ReceivePolicy({'Q'},'B',100.1));Tick(100.1);assert(Attempts==1)
          local message=table.concat({'E',M.configOwnerToken,PeerToken,1,M.epoch,M.db.serial,6,4,'B','Deathbringer','1','Alpha',''},'|')
          assert(not M:ReceiveConfigMessage(message,'Beta','RAID',100.2));Tick(100.2)
          assert(Attempts==1 and M.policyInputGeneration==generation and M.policyRevision==7)
        ''')

    def test_capability_stamp_change_wakes_but_exact_repeat_does_not(self):
        vm=ready()
        vm.run('''
          M:SetCapability('A','DG',true,100,100,100,'reported');Tick(100)
          local generation=M.policyInputGeneration;local display=M.displayRevision
          assert(M:SetCapability('A','DG',true,100,100,100,'reported'));Tick(100.05)
          assert(Attempts==1 and M.policyInputGeneration==generation)
          SetRecords(0);assert(M:SetCapability('A','DG',true,100,100,100.1,'reported'));Tick(100.1)
          assert(Attempts==2 and M.policyInputGeneration>generation and M.policyRevision==8)
          assert(M.displayRevision==display)
        ''')

    def test_valid_policy_capability_updates_keep_existing_periodic_cadence(self):
        vm=ready()
        vm.run('''
          SetRecords(0);assert(M:BuildPolicySnapshot());M.policySending=nil;M.outbox={};M.nextPolicy=130
          local attempts=Attempts;assert(not M.policyDirty and not M.policyRejected)
          M:SetCapability('A','DG',true,100,100,100.1,'reported');Tick(100.1)
          assert(Attempts==attempts and not M.policyDirty and M.nextPolicy==130)
        ''')

    def test_freshness_deadline_and_fallback_retry_boundaries_allow_recovery(self):
        vm=ready()
        vm.run('''
          M:SetCapability('A','DG',false,100,100,100,'reported');Tick(100)
          Tick(124.999);Tick(125);assert(Attempts==1)
          SetRecords(0);Tick(125.001);assert(Attempts==2 and M.policyRevision==8)
        ''')
        vm=ready()
        vm.run('''Tick(100);SetRecords(0);Tick(129.999);assert(Attempts==1)
          Tick(130);assert(Attempts==2 and M.policyRevision==8)
        ''')

    def test_volatile_rule_recheck_is_bounded_and_not_permanently_parked(self):
        for kind in ('shout','aura'):
            with self.subTest(dependency=kind):
                vm=ready();vm.v.globals().Volatile=kind
                vm.run('''
                  if Volatile=='shout'then Rows[1].rule.shout=true else Rows[1].rule.families={'AM'}end
                  Tick(100);Tick(100.999);assert(Attempts==1)
                  SetRecords(0);Tick(101);assert(Attempts==2 and M.policyRevision==8)
                ''')

    def test_scope_and_generator_changes_wake_current_rejection(self):
        changes={
            'epoch':'M.epoch=M.epoch+1','serial':'M.db.serial=M.db.serial+1',
            'database':'M.db=M:Copy(M.db)','session':'M.sessionAssignments={}',
            'view':'M.viewRaid="NAXX"','difficulty':'M.dungeonDifficulty=2',
            'native_instance':"GetInstanceInfo=function()return 'Naxxramas','raid',3 end",
            'generator':'local f=M.BuildRaidAssignments;M.BuildRaidAssignments=function(...)return f(...)end',
        }
        for case,change in changes.items():
            with self.subTest(scope=case):
                vm=ready();vm.run('Tick(100);SetRecords(0)');vm.run(change+';Tick(100.1);assert(Attempts==2 and M.policyRevision==8)')

    def test_clock_reversal_and_builder_override_do_not_leave_stale_parking(self):
        vm=ready();vm.run('Tick(100);Tick(99.9);assert(Attempts==2)')
        vm=ready()
        vm.run('''Tick(100);local calls=0;M.BuildPolicySnapshot=function()calls=calls+1;return false end
          Tick(100.1);Tick(100.2);assert(calls==2 and M.policyRejected==nil and M.policyRevision==7)
        ''')

    def test_input_changed_during_build_is_not_cached_as_current_rejection(self):
        vm=ready()
        vm.run('''
          local generator=M.BuildRaidAssignments;local once=false
          M.BuildRaidAssignments=function(self,...)
            if not once then once=true;self:InvalidatePolicyInput()end
            return generator(self,...)
          end
          Tick(100);assert(Attempts==1 and M.policyRejected==nil)
          Tick(100.1);assert(Attempts==2 and M.policyRejected)
          Tick(100.2);assert(Attempts==2)
        ''')

    def test_missing_module_and_native_errors_are_not_permanent_rejections(self):
        for case in ('actual_error','unreported_failure','raid_error'):
            with self.subTest(module=case):
                vm=ready();vm.v.globals().Missing=case
                vm.run('''
                  if Missing=='raid_error'then M.raidModuleErrors={Broken='missing'}
                  else
                    M.dungeonModules.Dungeon_Missing={addon='MissingFixture',name='Missing fixture'}
                    Store.raidBindings['Dungeon_Missing:Boss:1']={['1']='Alpha'}
                    if Missing=='unreported_failure'then M.LoadDungeonModule=function()return false end end
                  end
                  Tick(100);Tick(100.1);assert(Attempts==2 and M.policyRejected==nil)
                ''')
        vm=ready()
        vm.run('''Tick(100);local token={};M.BuildRaidAssignments=function()error(token)end
          local ok,err=pcall(Tick,100.1);assert(not ok and rawequal(err,token)and M.policyRejected==nil)
          assert(M.policyRevision==7 and M.policyAcks.B==7)
        ''')

    def test_guard_false_does_not_retain_a_previous_rejection(self):
        for case,change in [('active','M.active={}'),('sample','M.raidSetup={}'),('owner','M.IsPolicyOwner=function()return false end')]:
            with self.subTest(guard=case):
                vm=ready();vm.run('Tick(100)');vm.run(change+';assert(M:BuildPolicySnapshot()==false and M.policyRejected==nil and M.policyRevision==7)')

    def test_successful_catalog_registration_invalidates_in_place_inputs(self):
        vm=ready(native_catalog=True)
        vm.run('''
          Tick(100);local generation=M.policyInputGeneration or 0;SetRecords(0)
          M.dungeonModules.Dungeon_ParkTest={name='Park test',instance=123,addon='Fixture'}
          assert(M:RegisterDungeonModule('Dungeon_ParkTest',{{key='Boss',name='Boss',rules={{id='1',spells={123},families={'DG'}}}}}))
          assert(M.policyInputGeneration>generation);Tick(100.1)
          assert(Attempts==2 and M.policyRevision==8)
        ''')

    def test_unchanged_roster_rebuilds_do_not_invalidate_parked_input(self):
        vm=ready()
        vm.run('''
          Tick(100);local generation=M.policyInputGeneration
          M:UpdateRoster();Tick(100.1)
          assert(Attempts==1 and M.policyInputGeneration==generation)
          local dead=UnitIsDeadOrGhost;UnitIsDeadOrGhost=function(u)return u=='raid2'or dead(u)end
          SetRecords(0);M:UpdateRoster();Tick(100.2)
          assert(Attempts==2 and M.policyRevision==8)
        ''')

    def test_party_countdown_retries_at_one_second_without_input_event(self):
        vm=ready('bytes')
        vm.run('''
          M.rosterKind='party';M.configOwner=M.selfGUID;M.configOwnerToken=M.configToken
          M.dungeonZone='Dungeon_Test';M.catalogRaids.Dungeon_Test={id='Dungeon_Test',kind='party',bosses={}}
          M.SetupMode=function()return 1 end;M:SetCapability('A','DG',true,150,100,100,'reported')
          Tick(100);Tick(100.999);assert(Attempts==1)
          SetRecords(0);Tick(101);assert(Attempts==2 and M.policyRevision==8)
        ''')

    def test_editor_rollback_cannot_park_the_restored_session(self):
        vm=ready('bytes',native_catalog=True,editor=True)
        vm.run('''
          M.policyDirty=false;M.nextPolicy=130
          local bad=Rows;M.BuildRaidAssignments=function(self)
            return {{boss={id='Deathbringer'},rows=self.sessionAssignments and bad or {}}}
          end
          local message=table.concat({'E',M.configOwnerToken,PeerToken,1,M.epoch,M.db.serial,7,4,'B','Deathbringer','1','Alpha',''},'|')
          assert(not M:ReceiveConfigMessage(message,'Beta','RAID',100))
          assert(M.sessionAssignments==nil and M.policyRejected and not M.policyDirty and Attempts==1)
          Tick(100.1);assert(Attempts==2 and M.policyRevision==8 and M.policyRejected==nil)
          assert(next(M.db.raidBindings)==nil)
        ''')

    def test_actual_raid_module_loader_invalidates_same_catalog_tables(self):
        vm=ready(native_catalog=True)
        vm.run('''
          Tick(100);local generation=M.policyInputGeneration or 0;SetRecords(0)
          local selected
          for id,raid in pairs(M.catalogRaids)do
            if raid.bossIDs and not M.raidModules[id] and ReadAddonSource(raid.addon..'/Encounters.lua')then selected=id;break end
          end
          assert(selected and M:LoadRaidModule(selected,true))
          assert(M.policyInputGeneration>generation);Tick(100.1)
          assert(Attempts==2 and M.policyRevision==8)
          generation=M.policyInputGeneration;assert(M:LoadRaidModule(selected,true))
          assert(M.policyInputGeneration==generation)
        ''')

    def test_template_view_control_marks_new_input_and_keeps_real_callback(self):
        vm=ready(native_catalog=True)
        vm.run('''
          M.ViewedRaid=NativeViewedRaid;M.SetupMode=NativeSetupMode
          SetRecords(0);local options=M:TemplatePlanOptions();SetRecords(1025)
          Tick(100);local generation=M.policyInputGeneration or 0;SetRecords(0)
          local install=M.InstallOptions;local refreshed=0
          M.InstallOptions=function(self,...)assert(self.policyInputGeneration>generation);refreshed=refreshed+1;return install(self,...)end
          options.args.raid.set(nil,'AUTO')
          assert(M.policyInputGeneration>generation and M.viewRaid==nil);Tick(100.1)
          assert(Attempts==2 and M.policyRevision==8 and refreshed==1)
        ''')

    def test_native_scope_capture_does_not_change_underscore_global(self):
        vm=ready()
        vm.run('''local token={};_=token;Tick(100);Tick(100.1);assert(rawequal(_,token)and Attempts==1)''')

    def test_config_session_roster_and_owner_producers_invalidate_generation(self):
        changes={
            'session':'M:ResetConfigSession()',
            'roster':'M.authorityRoster.B.rank=1;M:ConfigRosterUpdated()',
            'owner':'M:SelectConfigOwner(100.1)',
        }
        for case,change in changes.items():
            with self.subTest(producer=case):
                vm=ready();vm.run('Tick(100);BeforeGeneration=M.policyInputGeneration;SetRecords(0)')
                vm.run(change+';assert(M.policyInputGeneration>BeforeGeneration);Tick(100.1);assert(Attempts==2 and M.policyRevision==8 and M.policyRejected==nil)')

    def test_observed_freshness_and_sample_capability_use_distinct_deadlines(self):
        vm=ready()
        vm.run('''
          M:SetCapability('A','DG',false,100,1,100,'observed');Tick(100);Tick(121);assert(Attempts==1)
          SetRecords(0);Tick(121.001);assert(Attempts==2 and M.policyRevision==8)
        ''')
        vm=ready()
        vm.run('''
          M:SetCapability('A','DG',false,100,1,100,'sample');Tick(100);Tick(125);assert(Attempts==1)
          SetRecords(0);Tick(129.999);assert(Attempts==1);Tick(130);assert(Attempts==2 and M.policyRevision==8)
        ''')

    def test_real_saved_overflow_parks_then_native_removal_reaches_peer_ack(self):
        leader=VM();peer=VM(follower=True,archive=os.environ.get('MRC_POLICY_PEER_ARCHIVE'))
        leader.run('''
          assert(M:BuildPolicySnapshot());M.policySending=nil;M.outbox={};M.policyDirty=true;M.policyAcks={B=1}
          local key=M:RuleStorageKey('Deathbringer',4)
          M.db.raidExclusions[key]={['1']={}}
          for i=1,1025 do M.db.raidExclusions[key]['1']['Archived'..i]=true end
          Attempts=0;local build=M.BuildPolicySnapshot
          M.BuildPolicySnapshot=function(self,...)Attempts=Attempts+1;return build(self,...)end
          for i=0,9 do now=100+i*.05;M:UpdatePolicySync(now)end
          assert(Attempts==1 and M.policyRejected and M.policyRevision==1 and M.policyAcks.B==1)
          for i=1,1025 do assert(M:SetRaidExcluded('Deathbringer','1','Archived'..i,false))end
        ''')
        positions=[0,0];acknowledged=False
        for step in range(400):
            at=100.5+step*.13
            leader.run(f'now={at};M:UpdatePolicySync(now);M:Flush(now)')
            wire=leader.v.globals().wire
            for i in range(positions[0]+1,len(wire)+1):
                self.assertTrue(receive(peer,wire[i][2],now=at))
            positions[0]=len(wire)
            peer.run(f'now={at};M:Flush(now)')
            wire=peer.v.globals().wire
            for i in range(positions[1]+1,len(wire)+1):
                self.assertTrue(receive(leader,wire[i][2],sender='Beta',now=at))
            positions[1]=len(wire)
            if leader.v.eval('M.policyAcks and M.policyAcks.B==2'):
                acknowledged=True;break
        self.assertTrue(acknowledged)
        leader.run('assert(Attempts==2 and M.policyRevision==2 and M.policyRejected==nil and not M.policyError)')
        peer.run("assert(M.remotePolicy.revision==2 and not M:RuleExclusions('Deathbringer','1',4).Archived1);assert(next(M.db.raidExclusions)==nil)")

    def test_parked_new_input_keeps_existing_transfer_pumping_and_old_ack_valid(self):
        vm=VM()
        vm.run('''
          assert(M:BuildPolicySnapshot());local sending=M.policySending
          local key=M:RuleStorageKey('Deathbringer',4);M.db.raidExclusions[key]={['1']={}}
          for i=1,1025 do M.db.raidExclusions[key]['1']['Archived'..i]=true end
          M.policyDirty=true;assert(M:BuildPolicySnapshot()==false and M.policyRejected)
          local index=sending.index;now=100.1;M:UpdatePolicySync(now);M:Flush(now)
          assert(M.policySending==sending and sending.index==index+1 and #wire==1)
          assert(M:ReceivePolicy({'Y',tostring(M.epoch),tostring(M.db.serial),'1'},'B',100.2))
          assert(M.policyRevision==1 and M.policyAcks.B==1 and M.policyRejected)
        ''')

    def test_native_difficulty_change_rebuilds_real_policy_with_new_header(self):
        vm=VM()
        vm.run('''
          assert(M:BuildPolicySnapshot());M.policySending=nil;M.outbox={};M.policyDirty=true;M.nextPolicy=0
          local key=M:RuleStorageKey('Deathbringer',4);M.db.raidExclusions[key]={['1']={}}
          for i=1,1025 do M.db.raidExclusions[key]['1']['Archived'..i]=true end
          now=100;M:UpdatePolicySync(now);assert(M.policyRejected and M.policyRevision==1)
          M.db.raidExclusions[key]['1']={}
          GetInstanceInfo=function()return 'ICC','raid',3 end
          now=100.1;M:UpdatePolicySync(now)
          assert(M.policyRevision==2 and M.policyRejected==nil)
          assert(M.policySending.messages[1]:match('|ICC|3$'))
        ''')


if __name__=='__main__':unittest.main(verbosity=2)
