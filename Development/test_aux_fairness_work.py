"""Bounded auxiliary service in real MRC FIFO/direct transfer slots."""
import os,unittest
from policy_work_fixture import VM,receive


def ready(count=100,party=False):
    v=VM();v.limits();v.run(f"SetRecords({count});M.policySending=nil;M.policyRevision=0;M.policyDirty=true;M.policyAcks={{}};M.nextPolicy=0;M.nextSend=0;M.nextPolicyRow=0;M.auxSendAt=0;M.auxNormalBurst=0;M.auxQueue={{}};M.auxLow={{}};M.outbox={{}};wire={{}};Timed={{}};local send=SendAddonMessage;SendAddonMessage=function(...)Timed[#Timed+1]={{now,...}};return send(...)end")
    if party:v.run("M.rosterKind='party';M.configOwner=M.selfGUID;M.configOwnerToken='own';M.configToken='own'")
    return v


def raid40(v):
    v.run("""
      Names={};GUIDs={};for i=1,40 do GUIDs[i]=i==1 and 'A'or i==2 and 'B'or i==3 and 'T'or 'G'..i;Names[i]=i==1 and 'Alpha'or i==2 and 'Beta'or i==3 and 'Tank'or 'Member'..i end
      UnitGUID=function(u)if u=='player'then return 'A'end;local i=u and u:match('^raid(%d+)$');return i and GUIDs[tonumber(i)]end
      UnitName=function(u)if u=='player'then return 'Alpha'end;local i=u and u:match('^raid(%d+)$');return i and Names[tonumber(i)]end
      UnitClass=function(u)return 'Class',UnitGUID(u)=='T'and 'WARRIOR'or 'PALADIN'end
      GetNumRaidMembers=function()return 40 end
      GetRaidRosterInfo=function(i)return Names[i],i==1 and 2 or 0,1,80,nil,GUIDs[i]=='T'and 'WARRIOR'or 'PALADIN',nil,true,false end
      M:UpdateRoster();for i=4,40 do for f,a in pairs(M.abilities)do if a.class=='PALADIN'then M:SetCapability(GUIDs[i],f,false,100,a.cd,100,'sample')end end end;M.outbox={};M.auxQueue={};M.auxLow={};wire={};Timed={}
    """)


class AuxFairnessWorkTests(unittest.TestCase):
    def test_auxiliary_uses_policy_slot_without_removing_policy_row(self):
        v=ready();v.run("""
          assert(M:QueueAux('MRCroles','Q','RAID'));M:UpdatePolicySync(100);local s=M.policySending;local head=M.outbox[1]
          M:Flush(100);assert(#wire==1 and wire[1][1]=='MRCroles'and M.outbox[1]==head and M.policySending==s)
          now=100.119;M:Flush(now);assert(#wire==1)
          now=100.12;M:Flush(now);assert(#wire==2 and wire[2][1]=='MRC1' and wire[2][2]==head)
        """)

    def test_direct_policy_slot_substitution_retains_admission_index(self):
        v=ready(party=True);v.run("""
          assert(M:QueueAux('MRCroles','Q','PARTY'));M:UpdatePolicySync(100);local s=M.policySending
          assert(s.index==1 and #wire==1 and wire[1][1]=='MRCroles' and #M.outbox==0)
          now=100.13;M:UpdatePolicySync(now);assert(s.index==2 and #wire==2 and wire[2][1]=='MRCcfg1')
        """)

    def test_nonleader_raid_config_owner_substitutes_only_its_direct_policy_row(self):
        v=ready();v.run("""
          M.leaderGUID='B';M.configOwner='A';M.configOwnerToken='own';M.configToken='own'
          M:QueueAux('normal','Q','RAID');M:UpdatePolicySync(100);local s=M.policySending
          assert(s.index==1 and wire[1][1]=='normal')
          now=100.13;M:UpdatePolicySync(now);assert(s.index==2 and wire[2][1]=='MRCcfg1'and wire[2][3]=='RAID')
          M:QueueAux('normal','second','RAID');now=100.3;assert(M:QueuePolicy('Q'))
          assert(#wire==3 and wire[3][1]=='MRCcfg1'and wire[3][2]=='S|own|Q'and #M.auxQueue==1)
        """)

    def test_urgent_strings_and_late_functions_precede_policy_in_original_order(self):
        v=ready();v.run("""
          M:UpdatePolicySync(100);local p=M.outbox[1]
          M:Queue('B|urgent');M:Queue(function(at)return 'U|'..at end);M:Queue('E|urgent')
          assert(M.outbox[1]=='B|urgent' and type(M.outbox[2])=='function'and M.outbox[3]=='E|urgent' and M.outbox[4]==p)
          M:QueueAux('MRCroles','Q','RAID');M:Flush(100);now=100.13;M:Flush(now);now=100.26;M:Flush(now)
          assert(#wire==3 and wire[1][2]=='B|urgent'and wire[2][2]=='U|100.13'and wire[3][2]=='E|urgent')
          now=100.39;M:Flush(now);assert(wire[4][1]=='MRCroles')
        """)

    def test_auxiliary_does_not_run_ahead_of_unknown_or_dynamic_urgent_queue(self):
        for packet in ["'Y|ack'","function(at)return 'C|DG|1|0|120'end"]:
            with self.subTest(packet=packet):
                v=ready();v.run("M:UpdatePolicySync(100);M:Queue("+packet+");M:QueueAux('MRCroles','Q','RAID');M:Flush(100);assert(#wire==1 and wire[1][1]=='MRC1'and #M.auxQueue==1)")

    def test_normal_four_then_low_one_preserves_each_queue_order(self):
        v=ready();v.run("""
          for i=1,8 do M:QueueAux('normal',tostring(i),'RAID')end
          for i=1,2 do M:QueueAux('low',tostring(i),'RAID',nil,true)end
          for i=0,9 do now=100+i*.2;M:FlushAux(now)end
          local want={'normal1','normal2','normal3','normal4','low1','normal5','normal6','normal7','normal8','low2'}
          assert(#wire==#want);for i,w in ipairs(want)do assert(wire[i][1]..wire[i][2]==w)end
        """)

    def test_credit_exhaustion_and_replenishment_bound_auxiliary_substitution(self):
        v=ready(1000);v.run("""
          for i=1,128 do M:QueueAux('normal','Q','RAID')end
          M:UpdatePolicySync(100);local s=M.policySending;s.auxCredit=0
          M:Flush(100);assert(wire[1][1]=='MRC1'and s.auxCredit==0)
          now=100.2;M:UpdatePolicySync(now);M:Flush(now);assert(s.auxCredit==0)
          now=100.4;M:UpdatePolicySync(now);M:Flush(now);assert(s.auxCredit==1)
          now=100.6;M:UpdatePolicySync(now);M:Flush(now);assert(s.auxCredit==0 and wire[4][1]=='normal')
          for i=4,300 do now=100+i*.2;M:UpdatePolicySync(now);M:Flush(now)end
          local p,a=0,0;for _,w in ipairs(wire)do if w[1]=='MRC1'then p=p+1 else a=a+1 end end
          assert(a<=math.floor(p/3) and s.auxCredit>=0 and s.auxCredit<=53)
        """)

    def test_role_header_waits_for_whole_snapshot_budget_without_low_draining_it(self):
        v=ready(1000);v.run("""
          M:QueueAux('MRCroles','B|token|1|40|','RAID')
          for i=1,40 do M:QueueAux('MRCroles','R|token|1|G'..i..':HEAL','RAID')end
          M:QueueAux('MRCroles','E|token|1|40','RAID');M:QueueAux('low','Q','RAID',nil,true)
          M:UpdatePolicySync(100);local s=M.policySending;s.auxCredit=52
          M:Flush(100);assert(#wire==1 and wire[1][1]=='MRC1'and #M.auxLow==1)
          now=100.2;M:UpdatePolicySync(now);M:Flush(now)
          now=100.4;M:UpdatePolicySync(now);M:Flush(now);assert(s.auxCredit==53)
          now=100.6;M:UpdatePolicySync(now);M:Flush(now)
          assert(wire[4][1]=='MRCroles' and wire[4][2]=='B|token|1|40|')
        """)

    def test_aux_native_error_retains_packet_and_credit_then_recovers(self):
        v=ready();v.run("""
          M:QueueAux('MRCroles','Q','RAID');M:UpdatePolicySync(100);local s=M.policySending;local p=M.auxQueue[1];local send=SendAddonMessage
          SendAddonMessage=function()error('aux-native-error')end
          local ok,why=pcall(M.Flush,M,100);assert(not ok and tostring(why):find('aux%-native%-error'))
          assert(M.auxQueue[1]==p and s.auxCredit==53 and #wire==0)
          SendAddonMessage=send;now=100.2;M:Flush(now);assert(#wire==1 and #M.auxQueue==0 and s.auxCredit==52)
        """)

    def test_role_snapshot_that_arrives_after_credit_exhaustion_waits_before_begin(self):
        v=ready(1000);v.run("""
          assert(M:BuildPolicySnapshot());M.policySending.auxCredit=0
          M:QueueAux('MRCroles','B|token|1|0|','RAID');M:QueueAux('MRCroles','E|token|1|0','RAID')
          M:QueueAux('low','Q','RAID',nil,true)
          for i=0,8 do now=100+i*.2;M:UpdatePolicySync(now);M:Flush(now)end
          assert(#wire==9 and #M.auxLow==1);for _,w in ipairs(wire)do assert(w[1]=='MRC1')end
          now=101.8;M:UpdatePolicySync(now);M:Flush(now);assert(wire[10][1]=='MRCroles'and wire[10][2]=='B|token|1|0|')
          now=102;M:UpdatePolicySync(now);M:Flush(now);assert(wire[11][2]=='E|token|1|0')
        """)

    def test_invalid_scope_and_departed_whisper_drop_without_spending_credit(self):
        for invalid in ["M.auxQueue[1].leader='other'","M.auxQueue[1].kind='party'","M.auxQueue[1][4]='Absent'"]:
            with self.subTest(invalid=invalid):
                v=ready();v.run("M:QueueAux('MRCroles','Q','WHISPER','Beta');M:UpdatePolicySync(100);local s=M.policySending;"+invalid+";M:Flush(100);assert(#M.auxQueue==0 and s.auxCredit==53 and #wire==1 and wire[1][1]=='MRC1')")

    def test_active_and_group_combat_keep_auxiliary_behind_policy(self):
        for state in ['M.active={}','M.groupCombat={}']:
            with self.subTest(state=state):
                v=ready();v.run("M:QueueAux('MRCroles','Q','RAID');M:UpdatePolicySync(100);"+state+";M:Flush(100);assert(#M.auxQueue==1 and #wire==1 and wire[1][1]=='MRC1')")

    def test_disabled_sample_empty_and_throttle_preserve_native_guards(self):
        v=ready();v.run("""
          M:FlushAux(100);assert(#wire==0)
          M:QueueAux('normal','1','RAID');M:QueueAux('normal','2','RAID');M:FlushAux(100)
          M:FlushAux(100.149);assert(#wire==1);now=100.15;M:FlushAux(now);assert(#wire==2)
          M:QueueAux('normal','3','RAID');M.db.enabled=false;M:FlushAux(100.3)
          assert(not M.auxQueue and not M.auxLow and #wire==2)
          M.db.enabled=true;M:QueueAux('normal','4','RAID');M.raidSetup={};M:FlushAux(100.5)
          assert(not M.auxQueue and #wire==2)
        """)

    def test_auxiliary_and_urgent_queue_caps_are_preserved(self):
        v=ready();v.run("""
          for i=1,128 do assert(M:QueueAux('normal','Q','RAID')and M:QueueAux('low','Q','RAID',nil,true))end
          assert(not M:QueueAux('normal','Q','RAID')and not M:QueueAux('low','Q','RAID',nil,true))
          assert(not M:QueueAux('normal',string.rep('x',241),'RAID'))
          for i=1,150 do assert(M:Queue('P|'..i))end
          assert(not M:Queue('U|urgent')and #M.outbox==150)
        """)

    def test_credit_cap_prevents_idle_policy_from_accumulating_unbounded_burst(self):
        v=ready(1000);v.run("""
          for i=0,200 do now=100+i*.2;M:UpdatePolicySync(now);M:Flush(now)end
          assert(M.policySending.auxCredit==53)
          M:QueueAux('normal','Q','RAID');now=140.2;M:UpdatePolicySync(now);M:Flush(now)
          assert(M.policySending.auxCredit==52 and wire[#wire][1]=='normal')
        """)

    def test_visual_join_native_producer_reaches_group_without_renderer_takeover(self):
        v=ready(party=True);v.run("""
          M.leaderGUID='B';M.selfGUID='A';M.visualRequestAt=100;M:VisualJoinTick(100)
          assert(#M.auxLow==1 and M.auxLow[1][1]=='MRCvis1'and M.auxLow[1][2]=='Q'and M.auxLow[1][4]=='Beta')
          M:UpdatePolicySync(100);assert(#wire==1 and wire[1][1]=='MRCvis1'and not M.visualPlan)
        """)

    def test_urgent_api_timestamps_and_late_payloads_do_not_regress_under_refill(self):
        v=ready(1000);v.run("""
          for i=0,800 do
            now=100+i*.02
            if i%25==0 then local seq=i;assert(M:Queue(function(at)return 'U|'..seq..'|'..at end))end
            if i%5==0 then M:QueueAux('normal','Q','RAID');M:QueueAux('low','Q','RAID',nil,true)end
            M:UpdatePolicySync(now);M:Flush(now)
          end
          for i=801,810 do now=100+i*.02;M:UpdatePolicySync(now);M:Flush(now)end
          local count=0;local prior=0;local aux=0
          for _,w in ipairs(Timed)do
            if w[2]=='MRC1'and w[3]:match('^U|')then
              local seq,at=w[3]:match('^U|(%d+)|([%d%.]+)$');seq=tonumber(seq);at=tonumber(at)
              assert(seq==count*25 and math.abs(at-w[1])<.0001 and w[1]-(100+seq*.02)<.141)
              count=count+1
            elseif w[2]~='MRC1'then aux=aux+1 end
            if prior>0 then assert(w[1]-prior>=.119999)end;prior=w[1]
          end
          assert(count==33 and aux>20 and #M.auxLow>0)
        """)

    def test_runtime_frame_order_services_aux_without_losing_native_policy_ack(self):
        leader=VM();peer=VM(follower=True);leader.run("M:QueueAux('MRCroles','Q','RAID');Timed={};local send=SendAddonMessage;SendAddonMessage=function(...)Timed[#Timed+1]={now,...};return send(...)end")
        pos=0;got_aux=False;committed=False
        for i in range(2400):
            at=100+i*.02;leader.run(f'now={at};M.frame.scripts.OnUpdate(M.frame,.02)')
            wire=leader.v.globals().wire
            for j in range(pos+1,len(wire)+1):
                p=wire[j]
                if p[1]=='MRC1' and p[2].startswith(('P|','J|','K|')):
                    self.assertTrue(receive(peer,p[2],now=at));committed|=p[2].startswith('K|')
                elif p[1]=='MRCroles':got_aux=True
            pos=len(wire)
            if got_aux and committed:break
        self.assertTrue(got_aux and committed)
        peer.run(f'now={at};M:Flush(now)');ack=peer.v.globals().wire[len(peer.v.globals().wire)][2]
        self.assertTrue(receive(leader,ack,'Beta',at));leader.run('assert(M.policyAcks.B==M.policyRevision)')

    def test_actual_maximum_role_policy_and_low_queue_commit_inside_receiver_limits(self):
        leader=VM();peer=VM(follower=True,archive=os.environ.get('MRC_POLICY_PEER_ARCHIVE')or os.environ.get('MRC_TEST_ARCHIVE'));raid40(leader);raid40(peer);peer.run("M.selfGUID='B'")
        leader.run("""
          M.groupRoleOverrides={};for g,r in pairs(M.roster)do M.groupRoleOverrides[g]=g=='T'and 'TANK'or 'HEAL'end;M.groupMainTank='T'
          assert(M:SendGroupRoles());assert(#M.auxQueue==42)
          assert(M:BuildPolicySnapshot());local extra=1024-(#M.policySending.messages-2);local e={}
          for i=1,extra do e['Archived'..i]=true end;M.db.raidExclusions[M:RuleStorageKey('Deathbringer',4)]={['1']=e}
          M.policySending=nil;M.policyRevision=0;M.policyDirty=true;M.nextPolicy=0;M.nextPolicyRow=0;M.nextSend=0;M.auxSendAt=0;M.outbox={};wire={}
          for i=1,128 do M:QueueAux('MRCvis1','Q','WHISPER','Beta',true)end
        """)
        pos=0;begin_role=None;end_role=None;begin_policy=None;end_policy=None;low=0;times=[]
        for step in range(3600):
            at=100+step*.13;leader.run(f'now={at};M:UpdatePolicySync(now);M:Flush(now);M:FlushAux(now)')
            wire=leader.v.globals().wire
            for j in range(pos+1,len(wire)+1):
                p=wire[j];times.append(at)
                if p[1]=='MRCroles':
                    peer.v.globals().message=p[2];peer.run(f"now={at};assert(M:ReceiveGroupRoles(message,'Alpha','RAID'))")
                    if p[2].startswith('B|'):begin_role=at
                    if p[2].startswith('E|'):end_role=at
                elif p[1]=='MRC1':
                    self.assertTrue(receive(peer,p[2],now=at),p[2])
                    if p[2].startswith('P|'):begin_policy=at
                    if p[2].startswith('K|'):end_policy=at
                elif p[1]=='MRCvis1':low+=1
            pos=len(wire)
            if end_role and end_policy and low==128:break
        self.assertIsNotNone(end_role);self.assertIsNotNone(end_policy);self.assertEqual(low,128)
        self.assertLess(end_role-begin_role,20);self.assertLess(end_policy-begin_policy,600)
        self.assertTrue(all(b-a>=.11999 for a,b in zip(times,times[1:])))
        peer.run("assert(M.remotePolicy and M:RuleExclusions('Deathbringer','1',4).Archived1 and M.groupMainTank=='T');local n=0;for g,r in pairs(M.groupRoleOverrides)do n=n+1;assert(r==(g=='T'and 'TANK'or 'HEAL'))end;assert(n==40 and not next(M.db.raidExclusions))")
        peer.run(f'now={at};M:Flush(now)');ack=peer.v.globals().wire[len(peer.v.globals().wire)][2]
        self.assertTrue(receive(leader,ack,'Beta',at));leader.run('assert(M.policyAcks.B==1)')


if __name__=='__main__':unittest.main(verbosity=2)
