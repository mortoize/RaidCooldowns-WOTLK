"""Atomic policy candidate publication; protocol/cap boundaries remain intact."""
import os,unittest
from policy_work_fixture import VM,packets,receive


class PolicyCandidateWorkTests(unittest.TestCase):
    def test_byte_rejection_preserves_revision_ack_transfer_and_plan(self):
        vm=VM();vm.limits()
        vm.run('''
          M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7}
          M.policySending={messages={'old'},index=1};M.publishedDungeonPlan={prior=true}
          M.outbox={'existing'};SetBytes(241);SavePublished()
          assert(M:BuildPolicySnapshot()==false);AssertPublishedUnchanged();assert(M.policyError==true)
        ''')

    def test_record_cap_before_at_and_after_boundary_preserves_atomic_state(self):
        for count in (1023,1024,1025):
            with self.subTest(records=count):
                vm=VM();vm.limits();vm.v.globals().Count=count
                vm.run('''
                  M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7}
                  M.policySending={messages={'old'},index=1};M.publishedDungeonPlan={prior=true}
                  SetRecords(Count);SavePublished();local result=M:BuildPolicySnapshot()
                  if Count>1024 then assert(result==false and M.policyError);AssertPublishedUnchanged()
                  else assert(result==true and M.policyRevision==8 and not M.policyError and M.policyDirty==false)
                    assert(#M.policySending.messages==Count+2 and M.policySending.index==1)
                    assert(next(M.policyAcks)==nil and not rawequal(M.policyAcks,OldAcks))
                    assert(M.publishedDungeonPlan==nil and M.policySending.messages[#M.policySending.messages]=='K|'..M.epoch..'|'..M.db.serial..'|8')end
                ''')

    def test_byte_cap_before_at_and_after_boundary_counts_utf8_bytes(self):
        for size in (239,240,241):
            for utf8 in (False,True):
                with self.subTest(bytes=size,encoding='utf8'if utf8 else'ascii'):
                    vm=VM();vm.limits();vm.v.globals().Size=size;vm.v.globals().Utf8=utf8
                    vm.run('''
                      M.policyRevision=7;M.policyDirty=false;M.policyAcks={B=7};M.policyError=true
                      M.policySending={messages={'old'},index=1};SetBytes(Size,Utf8);SavePublished()
                      local result=M:BuildPolicySnapshot()
                      if Size>240 then assert(result==false and M.policyError);AssertPublishedUnchanged()
                      else assert(result==true and M.policyRevision==8 and not M.policyError and not M.policyDirty)
                        local prefix=M.epoch..'|'..M.db.serial..'|8'
                        local expected={'P|'..prefix..'|2|ICC|4','J|'..prefix..'|1|Deathbringer|4|1|O|-',ExpectedLongMessage,'K|'..prefix}
                        assert(#M.policySending.messages==#expected)
                        for i,message in ipairs(expected)do assert(M.policySending.messages[i]==message and #message<=240)end
                        assert(#wire==OldWire and rawequal(M.outbox,OldOutbox))end
                    ''')

    def test_empty_candidate_has_exact_header_commit_and_one_revision(self):
        vm=VM();vm.limits()
        vm.run('''
          M.policyRevision=nil;M.policyDirty=true;M.policyError=true;SetRecords(0)
          assert(M:BuildPolicySnapshot()==true and M.policyRevision==1 and not M.policyError and not M.policyDirty)
          local prefix=M.epoch..'|'..M.db.serial..'|1';assert(#M.policySending.messages==2)
          assert(M.policySending.messages[1]=='P|'..prefix..'|0|ICC|4'and M.policySending.messages[2]=='K|'..prefix)
          assert(next(M.policyAcks)==nil and #wire==0 and #M.outbox==0)
        ''')

    def test_repeated_rejected_candidates_do_not_consume_revisions_or_reset_ack(self):
        vm=VM();vm.limits()
        vm.run('''
          M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7};M.policySending={messages={'old'},index=1}
          SetBytes(241);SavePublished()
          for i=1,100 do assert(M:BuildPolicySnapshot()==false);AssertPublishedUnchanged()end
          assert(M.policyError)
        ''')

    def test_last_valid_ack_is_accepted_and_unpublished_revision_is_rejected(self):
        vm=VM();vm.limits()
        vm.run('''
          M.policyRevision=7;M.policyDirty=true;M.policyAcks={};SetBytes(241)
          assert(M:BuildPolicySnapshot()==false)
          assert(not M:ReceivePolicy({'Y',tostring(M.epoch),tostring(M.db.serial),'8'},'B',100))
          assert(M:ReceivePolicy({'Y',tostring(M.epoch),tostring(M.db.serial),'7'},'B',100))
          assert(M.policyAcks.B==7 and M.policyRevision==7)
        ''')

    def test_transient_guard_failures_do_not_publish_or_clear_previous_error(self):
        for case,change in [('sample','M.raidSetup={}'),('active','M.active={}'),('owner','M.IsPolicyOwner=function()return false end')]:
            with self.subTest(guard=case):
                vm=VM();vm.limits()
                vm.run('''M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7};M.policyError=true
                  M.policySending={messages={'old'},index=1};M.publishedDungeonPlan={prior=true};SavePublished()''')
                vm.run(change+';assert(M:BuildPolicySnapshot()==false);AssertPublishedUnchanged();assert(M.policyError)')

    def test_serialization_error_preserves_published_state_and_error_identity(self):
        vm=VM();vm.limits()
        vm.run('''
          M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7};M.policyError=true
          M.policySending={messages={'old'},index=1};M.publishedDungeonPlan={prior=true}
          M.catalogBosses={Deathbringer={id='Deathbringer',raid='ICC',rules={{id='1',burst=true}}}}
          local key=M:RuleStorageKey('Deathbringer',4);Store.raidBurst[key]={['1']={invalid=true}}
          SetRecords(0);SavePublished();local ok,err=pcall(M.BuildPolicySnapshot,M)
          assert(not ok and type(err)=='string');AssertPublishedUnchanged();assert(M.policyError)
        ''')

    def test_correction_publishes_next_revision_and_clears_error_only_on_success(self):
        vm=VM();vm.limits()
        vm.run('''
          M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7};SetBytes(241);SavePublished()
          assert(M:BuildPolicySnapshot()==false and M.policyError);AssertPublishedUnchanged()
          SetBytes(240);assert(M:BuildPolicySnapshot()==true and M.policyRevision==8)
          assert(not M.policyError and not M.policyDirty and next(M.policyAcks)==nil)
          assert(not rawequal(M.policySending,OldSending))
        ''')

    def test_real_policy_reaches_peer_atomically_and_acknowledges_after_commit(self):
        leader,peer=VM(),VM(follower=True,archive=os.environ.get('MRC_POLICY_PEER_ARCHIVE'))
        leader.run("assert(M:SetRaidBinding('Deathbringer','1','Alpha'));assert(M:BuildPolicySnapshot())")
        messages=packets(leader)
        self.assertTrue(receive(peer,messages[0]));peer.run('assert(M.remotePolicy==nil)')
        self.assertFalse(receive(peer,messages[-1]))
        for i,message in enumerate(messages[1:],1):self.assertTrue(receive(peer,message,now=101+i*.13))
        peer.run("assert(M.remotePolicy.revision==1 and M:RuleBinding('Deathbringer','1',4)=='Alpha');assert(next(M.db.raidBindings)==nil)")
        ack=peer.v.globals().M.outbox[len(peer.v.globals().M.outbox)]
        self.assertTrue(receive(leader,ack,sender='Beta',now=110))
        leader.run('assert(M.policyAcks.B==1 and M.policyRevision==1)')

    def test_party_byte_failure_keeps_published_dungeon_overview_until_valid_commit(self):
        vm=VM();vm.limits()
        vm.run('''
          M.rosterKind='party';M.dungeonZone='Dungeon_Test'
          M.configOwner=M.selfGUID;M.configOwnerToken=M.configToken
          M.catalogRaids.Dungeon_Test={id='Dungeon_Test',kind='party',bosses={}}
          M.dungeonModules.Dungeon_Test=true;M.SetupMode=function()return 1 end
          M.policyRevision=7;M.policyDirty=true;M.policyAcks={B=7};M.publishedDungeonPlan={prior=true}
          M.policySending={messages={'old'},index=1};SetBytes(241);SavePublished()
          assert(M:BuildPolicySnapshot()==false);AssertPublishedUnchanged()
          SetRecords(0);assert(M:BuildPolicySnapshot()==true and M.policyRevision==8)
          assert(M.publishedDungeonPlan.raid=='Dungeon_Test'and M.publishedDungeonPlan.mode==1)
          assert(next(M.publishedDungeonPlan.overview)==nil and not rawequal(M.publishedDungeonPlan,OldPlan))
        ''')

    def test_editor_rejected_candidate_restores_session_and_retries_next_revision(self):
        vm=VM();vm.limits()
        vm.run('''
          M.catalogBosses=NativeCatalog
          M.policyRevision=7;M.policyFloor=7;M.policyDirty=false;M.policyAcks={B=7}
          M.policySending={messages={'old'},index=1};M.publishedDungeonPlan={prior=true}
          local rosterInfo=GetRaidRosterInfo
          GetRaidRosterInfo=function(i)local name,rank=rosterInfo(i);return name,i==2 and 1 or rank end
          M.configOwner=M.selfGUID;M.configOwnerToken=M.configToken
          local token=M.epoch..':'..M.db.serial..':1:B'
          M.configPeers.B={token=token,at=100,joined=epoch}
          local build=M.BuildPolicySnapshot;local attempts=0
          M.BuildPolicySnapshot=function(self,...)attempts=attempts+1;return build(self,...)end
          SetBytes(241);SavePublished();local oldSession=M.sessionAssignments;local oldFloor=M.policyFloor
          local message=table.concat({'E',M.configOwnerToken,token,1,M.epoch,M.db.serial,7,4,'B','Deathbringer','1','Alpha',''},'|')
          assert(not M:ReceiveConfigMessage(message,'Beta','RAID',100))
          assert(M.policyRevision==7 and rawequal(M.policySending,OldSending)and rawequal(M.policyAcks,OldAcks))
          assert(attempts==1 and M.policyError)
          assert(M.sessionAssignments==oldSession and M.policyFloor==oldFloor and M.policyDirty==OldDirty)
          assert(rawequal(M.publishedDungeonPlan,OldPlan)and next(M.db.raidBindings)==nil)
          assert(#wire==1 and wire[1][2]=='F|'..M.configOwnerToken..'|B|'..token..'|1|rejected|7')
          M.PolicyStore=NativeStore;M.BuildRaidAssignments=NativeBuild
          local retry=table.concat({'E',M.configOwnerToken,token,2,M.epoch,M.db.serial,7,4,'B','Deathbringer','1','Alpha',''},'|')
          assert(M:ReceiveConfigMessage(retry,'Beta','RAID',101))
          assert(M.policyRevision==8 and M.policyFloor==8 and not M.policyDirty and not M.policyError)
          assert(attempts==2)
          assert(M:RuleBinding('Deathbringer','1',4)=='Alpha'and next(M.db.raidBindings)==nil)
          assert(#wire==2 and wire[2][2]=='F|'..M.configOwnerToken..'|B|'..token..'|2|ok|8')
        ''')

    def test_failed_build_then_corrected_real_snapshot_reaches_previous_peer(self):
        leader,peer=VM(),VM(follower=True,archive=os.environ.get('MRC_POLICY_PEER_ARCHIVE'))
        leader.run('assert(M:BuildPolicySnapshot())')
        for i,message in enumerate(packets(leader)):self.assertTrue(receive(peer,message,now=101+i*.13))
        leader.limits()
        leader.run('SetBytes(241);SavePublished();assert(M:BuildPolicySnapshot()==false);AssertPublishedUnchanged()')
        leader.run("M.catalogBosses=NativeCatalog;M.BuildRaidAssignments=NativeBuild;M.PolicyStore=NativeStore;assert(M:SetRaidBinding('Deathbringer','1','Alpha'));assert(M:BuildPolicySnapshot()and M.policyRevision==2)")
        messages=packets(leader)
        self.assertTrue(receive(peer,messages[0],now=160))
        peer.run('assert(M.remotePolicy.revision==1)')
        for i,message in enumerate(messages[1:],1):self.assertTrue(receive(peer,message,now=160+i*.13))
        peer.run("assert(M.remotePolicy.revision==2 and M:RuleBinding('Deathbringer','1',4)=='Alpha')")
        ack=peer.v.globals().M.outbox[len(peer.v.globals().M.outbox)]
        self.assertTrue(receive(leader,ack,sender='Beta',now=180))
        leader.run('assert(M.policyAcks.B==2 and M.policyRevision==2)')


if __name__=='__main__':unittest.main(verbosity=2)
