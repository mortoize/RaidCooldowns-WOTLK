"""Transfer admission, actual-send cadence and scope on full Lua5.1 clients."""
import os,unittest
from policy_work_fixture import VM,packets,receive


def ready(count=0,party=False):
    v=VM();v.limits()
    v.run("M.policySending=nil;M.policyRevision=0;M.policyDirty=true;M.policyRejected=nil;M.policyAcks={};M.nextPolicy=0;M.nextPolicyRow=0;M.nextSend=0;wire={};M.outbox={}")
    if party:v.run("M.rosterKind='party';M.configOwner=M.selfGUID;M.configOwnerToken='test-token';M.configToken='test-token'")
    v.run(f'SetRecords({count})')
    return v


class PolicyTransferWorkTests(unittest.TestCase):
    def test_failed_admission_retries_same_row_without_skipping(self):
        v=ready();v.run("""
          assert(M:BuildPolicySnapshot());local s=M.policySending;local native=M.QueuePolicy;local tries=0
          M.QueuePolicy=function(self,msg)tries=tries+1;if tries==1 then return false end;return native(self,msg)end
          M:UpdatePolicySync(100);assert(s.index==1 and #M.outbox==0)
          now=100.13;M:UpdatePolicySync(now);assert(s.index==2 and #M.outbox==1 and M.outbox[1]==s.messages[1])
          now=100.26;M:UpdatePolicySync(now);assert(tries==3 and #M.outbox==2 and M.outbox[2]==s.messages[2])
        """)

    def test_last_row_admission_waits_for_actual_flush_and_quiet_boundary(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);local s=M.policySending;now=100.13;M:UpdatePolicySync(now)
          assert(M.policySending==s and s.index==3 and #M.outbox==2)
          now=150;M:UpdatePolicySync(now);assert(M.policyRevision==1 and #M.outbox==2)
          M:Flush(now);assert(M.policySending==s and #wire==1)
          now=150.13;M:Flush(now);assert(M.policySending==nil and M.nextPolicy==now+30 and #wire==2)
          M:UpdatePolicySync(180.129);assert(M.policyRevision==1)
          now=180.13;M:UpdatePolicySync(now);assert(M.policyRevision==2 and M.policySending)
        """)

    def test_direct_party_last_send_starts_quiet_period_without_fifo(self):
        v=ready(party=True);v.run("""
          M:UpdatePolicySync(100);assert(#wire==1 and wire[1][1]=='MRCcfg1' and #M.outbox==0)
          now=100.13;M:UpdatePolicySync(now);assert(#wire==2 and M.policySending==nil and M.nextPolicy==130.13)
          M:UpdatePolicySync(130.129);assert(M.policyRevision==1)
          now=130.13;M:UpdatePolicySync(now);assert(M.policyRevision==2)
        """)

    def test_missing_direct_channel_rejects_without_native_send(self):
        v=ready(party=True);v.run("""
          M.rosterKind='solo';local before=#wire;assert(not M:QueuePolicy('Q'));assert(#wire==before)
        """)

    def test_full_fifo_delays_admission_and_preserves_packet_order(self):
        v=ready();v.run("""
          for i=1,10 do assert(M:Queue('C|DG|1|0|120'))end
          M:UpdatePolicySync(100);local s=M.policySending;assert(s.index==1 and #M.outbox==10)
          M:Flush(100);now=100.13;M:UpdatePolicySync(now)
          assert(s.index==2 and #M.outbox==10 and M.outbox[10]==s.messages[1])
          now=100.26;M:UpdatePolicySync(now);assert(s.index==2)
        """)

    def test_explicit_dirty_change_waits_for_commit_then_rebuilds_promptly(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);local s=M.policySending;M:MarkPolicyDirty()
          now=100.13;M:UpdatePolicySync(now);assert(M.policyRevision==1 and M.policyDirty)
          now=140;M:UpdatePolicySync(now);assert(M.policyRevision==1 and M.policySending==s)
          M:Flush(now);now=140.13;M:Flush(now);assert(not M.policySending and M.policyDirty)
          now=140.26;M:UpdatePolicySync(now);assert(M.policyRevision==2 and not M.policyDirty)
        """)

    def test_unrelated_or_wrong_revision_commit_cannot_complete_transfer(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);local s=M.policySending
          M.outbox={'K|'..M.epoch..'|'..M.db.serial..'|999','C|DG|1|0|120'}
          M:Flush(100);now=100.13;M:Flush(now);assert(M.policySending==s and #wire==2)
        """)

    def test_matching_commit_packet_cannot_complete_before_all_rows_admitted(self):
        v=ready(2);v.run("""
          assert(M:BuildPolicySnapshot());local s=M.policySending
          M:Queue(s.messages[#s.messages]);M:Flush(100)
          assert(M.policySending==s and s.index==1 and M.policyRevision==1 and #wire==1)
        """)

    def test_native_send_error_keeps_fifo_packet_and_retries_before_completion(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);now=100.13;M:UpdatePolicySync(now);M:Flush(now)
          local s=M.policySending;local k=M.outbox[1];local send=SendAddonMessage
          SendAddonMessage=function()error('native-send-failure')end
          now=100.26;local ok,why=pcall(M.Flush,M,now);assert(not ok and tostring(why):find('native%-send%-failure'))
          assert(M.policySending==s and M.outbox[1]==k and #wire==1)
          SendAddonMessage=send;now=100.39;M:Flush(now)
          assert(not M.policySending and #M.outbox==0 and #wire==2 and M.nextPolicy==130.39)
        """)

    def test_direct_send_error_does_not_skip_row_or_complete(self):
        v=ready(party=True);v.run("""
          M:UpdatePolicySync(100);local s=M.policySending;local send=SendAddonMessage
          SendAddonMessage=function()error('direct-send-failure')end
          now=100.13;local ok=pcall(M.UpdatePolicySync,M,now)
          assert(not ok and M.policySending==s and s.index==2 and #wire==1)
          SendAddonMessage=send;now=100.26;M:UpdatePolicySync(now)
          assert(not M.policySending and #wire==2 and M.nextPolicy==130.26)
        """)

    def test_scope_mismatch_cancels_only_its_queued_packets(self):
        for change in ["M.epoch=M.epoch+1","M.policyRevision=M.policyRevision+1","M.db.serial=M.db.serial+1","M.configOwnerToken='new'","M.configToken='new'","M.configRosterKey='new'","M.leaderGUID='B'","M.configOwner='B'","M.selfGUID='B'","M.rosterKind='party'","M.db=M:Copy(M.db)"]:
            with self.subTest(change=change):
                v=ready();v.run("M:UpdatePolicySync(100);M:Queue('C|DG|1|0|120');local token=M.policySending;"+change+";now=100.13;M:Flush(now);assert(#wire==1 and wire[1][2]=='C|DG|1|0|120' and not M.policySending and M.policyDirty)")

    def test_disabled_and_sample_modes_cancel_pending_policy_before_flush(self):
        for change in ['M.db.enabled=false','M.raidSetup={}']:
            with self.subTest(change=change):
                v=ready();v.run("M:UpdatePolicySync(100);"+change+";now=100.13;M:Flush(now);assert(not M.policySending and #M.outbox==0 and #wire==0)")

    def test_active_pull_pauses_admission_without_discarding_current_transfer(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);local s=M.policySending;M.active={};now=150;M:UpdatePolicySync(now)
          assert(M.policySending==s and s.index==2 and M.policyRevision==1)
          M.active=nil;now=150.13;M:UpdatePolicySync(now);M:Flush(now);now=150.26;M:Flush(now)
          assert(not M.policySending and M.policyRevision==1 and M.nextPolicy==180.26)
        """)

    def test_config_session_reset_retires_queued_transfer(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);assert(#M.outbox==1);M:ResetConfigSession()
          assert(not M.policySending and #M.outbox==0);now=100.13;M:Flush(now);assert(#wire==0)
        """)

    def test_config_roster_change_retires_transfer_without_dropping_live_packets(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);M:Queue('C|DG|1|0|120');M.configRosterKey='force-change';M:ConfigRosterUpdated()
          assert(not M.policySending and #M.outbox==1 and M.outbox[1]=='C|DG|1|0|120')
        """)

    def test_valid_replacement_retires_old_packets_but_reject_preserves_transfer(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);local s=M.policySending;local q=M.outbox[1]
          SetRecords(1025);assert(not M:BuildPolicySnapshot());assert(M.policySending==s and M.outbox[1]==q)
          SetRecords(0);assert(M:BuildPolicySnapshot());assert(M.policySending~=s and #M.outbox==0 and M.policyRevision==2)
        """)

    def test_periodic_refresh_has_fresh_revision_without_waiting_for_ack(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);now=100.13;M:UpdatePolicySync(now);M:Flush(now);now=100.26;M:Flush(now)
          assert(not M.policySending and not next(M.policyAcks));now=130.26;M:UpdatePolicySync(now)
          assert(M.policyRevision==2 and M.policySending.messages[1]:find('|2|0|ICC|4',1,true))
        """)

    def test_stop_plan_retires_transfer_and_keeps_native_stop_packet(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);now=100.13;M:UpdatePolicySync(now);assert(M.policySending and #M.outbox==2)
          M:StopPlan('TEST');assert(not M.policySending and M.policyDirty and #M.outbox==1 and M.outbox[1]:match('^X|'))
          M:Flush(now);assert(#wire==1 and wire[1][2]:match('^X|'))
        """)

    def test_owner_handover_cancels_pending_packets_and_preserves_live_queue(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);M:Queue('C|DG|1|0|120')
          M.configOwner='B';M.configOwnerToken='old';M:SelectConfigOwner(100)
          assert(M.configOwner=='A' and not M.policySending and M.policyDirty and #M.outbox==1)
          M:Flush(100);assert(#wire==1 and wire[1][2]=='C|DG|1|0|120')
        """)

    def test_long_real_transfer_commits_before_next_revision_and_accepts_late_ack(self):
        leader=VM();peer=VM(follower=True,archive=os.environ.get('MRC_POLICY_PEER_ARCHIVE')or os.environ.get('MRC_TEST_ARCHIVE'))
        leader.run("""
          assert(M:SetRaidBinding('Deathbringer','1','Alpha'))
          assert(M:BuildPolicySnapshot());ExtraRecords=1024-(#M.policySending.messages-2)
          local e={};for i=1,ExtraRecords do e['Archived'..i]=true end
          M.db.raidExclusions[M:RuleStorageKey('Deathbringer',4)]={['1']=e}
          M.policySending=nil;M.policyRevision=0;M.policyDirty=true;M.nextPolicy=0;M.outbox={};wire={}
        """)
        pos=0;commit=None
        for step in range(1300):
            at=100+step*.13;leader.run(f'now={at};M:UpdatePolicySync(now);M:Flush(now)')
            wire=leader.v.globals().wire
            for i in range(pos+1,len(wire)+1):
                message=wire[i][2];self.assertTrue(receive(peer,message,now=at),message)
                if message.startswith('K|'):commit=at
            pos=len(wire)
            if commit is not None:break
        self.assertEqual(pos,1026)
        self.assertIsNotNone(commit);self.assertGreater(commit,130)
        leader.run('assert(M.policyRevision==1 and not M.policySending)')
        peer.run("assert(M.remotePolicy and M:RuleBinding('Deathbringer','1',4)=='Alpha' and M:RuleExclusions('Deathbringer','1',4).Archived1);assert(not next(M.db.raidBindings)and not next(M.db.raidExclusions))")
        # Delay ACK beyond the previous start-based periodic deadline.
        leader.run(f'now={commit+1};M:UpdatePolicySync(now);assert(M.policyRevision==1)')
        peer.run(f'now={commit+1};M:Flush(now)')
        ack=peer.v.globals().wire[len(peer.v.globals().wire)][2]
        self.assertTrue(receive(leader,ack,'Beta',commit+1))
        leader.run('assert(M.policyAcks.B==1)')
        leader.run(f'now={commit+29.999};M:UpdatePolicySync(now);assert(M.policyRevision==1 and M.policyAcks.B==1)')
        leader.run(f'now={commit+30};M:UpdatePolicySync(now);assert(M.policyRevision==2)')


if __name__=='__main__':unittest.main(verbosity=2)
