"""Actual packaged MRC event/task/wire consumers on Lua5.1 and LuaJIT.

Every host API is isolated. These tests do not prove native client speed or
native-only callback context. MRC_TEST_ARCHIVE selects actual installer bytes.
"""
import hashlib,json,unittest,zipfile
from pathlib import Path
from wrath_helper_fixture import client

ENGINES=('lua51','luajit21')

class WrathConsumers(unittest.TestCase):
    def test_exact_vendored_payload_and_actual_cold_toc_bootstrap(self):
        root=Path(__file__).resolve().parents[1]
        lock=json.loads((root/'Development/wrath-api-vendor-lock.json').read_text('utf-8'))
        for engine in ENGINES:
            v=client(engine,'native')
            for name,expected in lock['files_sha256'].items():
                path=lock['runtime_prefix']+'/'+name
                if v.archive:
                    with zipfile.ZipFile(v.archive)as z:raw=z.read(path.removeprefix('Source/'))
                else:raw=(root/path).read_bytes()
                self.assertEqual(expected,hashlib.sha256(raw).hexdigest(),name)
            v.run('''local lib=assert(LibStub:GetLibrary('LibMortoizeWrathAPI-1.0',true))
              assert(lib.API_VERSION==1 and lib.MINOR==1 and select(2,lib:GetContractVersion())==1)
              local state,provider=lib:GetCapability('combatlog');assert(state=='available'and provider=='native')
              assert(lib:GetCapability('combatlog.nativeOnly')=='unqualified')
              WStart(1);WEmit(WLegacy('SPELL_AURA_APPLIED',33206));assert(Wrath.getterCalls==1 and #M.tasks[1].evidence==1)''')

    def test_matching_native_callback_and_full_trailing_nil_arity(self):
        for engine in ENGINES:
            for mode in ('native','namespace'):
                with self.subTest(engine=engine,mode=mode):
                    v=client(engine,mode)
                    v.run('''WStart(1);WObserveCall();local p=WLegacy('SPELL_CAST_SUCCESS',33206)
                      p.n=16;p[14]=false;WEmit(p)
                      assert(Wrath.getterCalls==1 and #Wrath.calls==1 and Wrath.calls[1].n==16 and Wrath.calls[1][14]==false)
                      assert(M.tasks[1].cast==100 and #M.tasks[1].evidence==2)''')

    def test_stale_malformed_or_throwing_native_never_changes_supplied_callback(self):
        for engine in ENGINES:
            for fault in ('timestamp','source','flags','arity','header','throw','nil','false'):
                with self.subTest(engine=engine,fault=fault):
                    v=client(engine,'native');v.v.globals().Fault=fault
                    v.run('''WStart(1);WObserveCall();local p=WLegacy('SPELL_CAST_SUCCESS',33206);local n=WModern(p)
                      if Fault=='timestamp'then n[1]=99 elseif Fault=='source'then n[4]='OTHER'
                      elseif Fault=='flags'then n[6]=0/0 elseif Fault=='arity'then n.n=n.n+1
                      elseif Fault=='header'then n[3]=nil else WConfigure(Fault)end
                      WEmit(p,n);assert(#Wrath.calls==1 and WCanon(Wrath.calls[1])==WCanon(p))
                      assert(M.tasks[1].cast==100 and #M.tasks[1].evidence==2 and Wrath.getterCalls==1)''')

    def test_multiple_consumers_and_duplicate_embedding_keep_one_library(self):
        for engine in ENGINES:
            v=client(engine,'native')
            v.run('''BeforeWrath=LibStub:GetLibrary('LibMortoizeWrathAPI-1.0');BeforeFrames=#createdFrames''')
            v.v.execute(v.source('Mortoizes_RaidCooldowns/Libs/LibMortoizeWrathAPI-1.0/LibMortoizeWrathAPI-1.0.lua'))
            v.run('''assert(rawequal(BeforeWrath,LibStub:GetLibrary('LibMortoizeWrathAPI-1.0'))and #createdFrames==BeforeFrames)
              WStart(1);local p=WLegacy('SPELL_AURA_APPLIED',33206)
              WEmit(p);Wrath.context=true;local other=WPack(BeforeWrath:GetCombatLogEventInfo(unpack(p,1,p.n)));Wrath.context=false
              assert(WCanon(other)==WCanon(p)and Wrath.getterCalls==2 and #M.tasks[1].evidence==1)
              WConfigure('absent');WEmit(p);assert(Wrath.getterCalls==2 and #M.tasks[1].evidence==2)
              WConfigure('native');WEmit(p);assert(Wrath.getterCalls==3 and #M.tasks[1].evidence==3)''')

    def test_reentrant_consumer_and_real_consumer_errors_remain_visible(self):
        for engine in ENGINES:
            v=client(engine,'native')
            v.run('''WStart(1);local original=M.HandleCombat;local seen={};local nested=false
              M.HandleCombat=function(self,...)
                local p=WPack(...)
                if not nested then nested=true;WEmit(WLegacy('SPELL_CAST_SUCCESS',33206))end
                seen[#seen+1]=p;return original(self,unpack(p,1,p.n))
              end
              WEmit(WLegacy('SPELL_AURA_APPLIED',33206))
              assert(#seen==2 and seen[1][2]=='SPELL_CAST_SUCCESS'and seen[2][2]=='SPELL_AURA_APPLIED')
              assert(Wrath.getterCalls==2 and M.tasks[1].cast==100 and #M.tasks[1].evidence==3)
              M.HandleCombat=function()error('actual consumer marker')end
              local p=WLegacy('SPELL_CAST_SUCCESS',33206);Wrath.context=true;Wrath.packet=WModern(p)
              local ok,why=pcall(M.frame.scripts.OnEvent,M.frame,'COMBAT_LOG_EVENT_UNFILTERED',unpack(p,1,p.n));Wrath.context=false
              assert(not ok and tostring(why):find('actual consumer marker',1,true))''')

    def test_existing_consumer_uses_later_compatible_minor_and_older_embed_does_not_downgrade(self):
        for engine in ENGINES:
            v=client(engine,'native')
            v.run('''OriginalShared=LibStub:GetLibrary('LibMortoizeWrathAPI-1.0');local original=OriginalShared.GetCombatLogEventInfo
              local upgrade=assert(LibStub:NewLibrary('LibMortoizeWrathAPI-1.0',2));assert(rawequal(upgrade,OriginalShared))
              upgrade.MINOR=2;upgrade.GetCombatLogEventInfo=function(self,...)Wrath.upgradeCalls=(Wrath.upgradeCalls or 0)+1;return original(self,...)end
              WStart(1);WEmit(WLegacy('SPELL_AURA_APPLIED',33206));assert(Wrath.upgradeCalls==1)''')
            v.v.execute(v.source('Mortoizes_RaidCooldowns/Libs/LibMortoizeWrathAPI-1.0/LibMortoizeWrathAPI-1.0.lua'))
            v.run('''WEmit(WLegacy('SPELL_AURA_APPLIED',33206))
              assert(OriginalShared.MINOR==2 and Wrath.upgradeCalls==2 and Wrath.getterCalls==2 and #M.tasks[1].evidence==2)''')

    def test_actual_capability_wire_is_received_without_native_peer_dependency(self):
        for engine in ENGINES:
            sender=client(engine,'native');peer=client(engine,'absent')
            sender.run('''WStart(1);WEmit(WLegacy('SPELL_CAST_SUCCESS',33206));M.outbox={};M.queuedCapabilities=nil
              M:QueueCapability('PS');now=104.13;M:Flush(now);assert(#wire==1 and wire[1][1]=='MRC1'and wire[1][3]=='RAID')''')
            packet=sender.v.globals().wire[1][2]
            peer.v.globals().Packet=packet
            peer.run('''WStart(0);M.selfGUID='B';M.roster.A.class='PRIEST';now=104.13
              assert(M:Receive(Packet,'Alpha',now));assert(M.caps.A.PS.known and M.caps.A.PS.source=='reported')
              assert(M.caps.A.PS.ready>=279.9 and M.caps.A.PS.ready<=280 and Wrath.getterCalls==0)
              assert(not M:Receive(Packet,'Outsider',now))''')

    def test_damage_bossrule_then_family_gate_and_lockout_tail_keep_original_order(self):
        for engine in ENGINES:
            v=client(engine,'native')
            v.run('''WStart(0);local order={};local damage=M.RecordTransferDamage;local automatic=M.AutoCombat;local observe=M.Observe
              M.RecordTransferDamage=function(self,...)order[#order+1]='damage';return damage(self,...)end
              M.AutoCombat=function(self,...)order[#order+1]='boss';return automatic(self,...)end
              M.Observe=function(self,...)order[#order+1]='observe';return observe(self,...)end
              WEmit(WPack(100,'SPELL_DAMAGE','A','Alpha',17,'T','Tank',18,133,'Fireball',1,100))
              assert(table.concat(order,',')=='damage,boss'and M.transferDamage.A[3].total==100)
              order={};WEmit(WLegacy('SPELL_AURA_APPLIED',25771))
              assert(table.concat(order,',')=='damage,boss,observe'and M.lockouts.T[25771]>100)''')

    def test_original_task_window_and_evidence(self):
        for engine in ENGINES:
            with self.subTest(engine=engine):
                v=client(engine)
                v.run('''WStart(1);WEmit(WLegacy('SPELL_CAST_SUCCESS',33206));assert(M.tasks[1].cast==100)
                  WEmit(WLegacy('SPELL_AURA_APPLIED',33206));now=104;WEmit(WLegacy('SPELL_AURA_REMOVED',33206))
                  M:Evaluate(M.tasks[1],104.1);assert(M.tasks[1].state=='FINAL'and M.tasks[1].result=='SUCCESS'and M.tasks[1].reason=='OBSERVED_WINDOW')
                  local revision=M.tasks[1].resultRevision;M:Evaluate(M.tasks[1],105);assert(M.tasks[1].resultRevision==revision)
                  assert(Wrath.getterCalls==0)''')

    def test_short_ingress_never_synthesizes_retained_native_event(self):
        for engine in ENGINES:
            for mode in ('absent','native','namespace','partial','throw','nil','false'):
                with self.subTest(engine=engine,mode=mode):
                    v=client(engine,mode)
                    v.run('''WStart(1);WObserveCall();Wrath.packet=WModern(WLegacy('SPELL_CAST_SUCCESS',33206))
                      WEmit({n=0});WEmit(WPack(100,'SPELL_CAST_SUCCESS'))
                      assert(#Wrath.calls==0 and M.tasks[1].cast==nil and #M.tasks[1].evidence==0 and Wrath.getterCalls==0)''')

    def test_missing_partial_and_faulty_shared_helper_preserve_full_tuple_once(self):
        variants=("LibStub=nil", "LibStub={}", "LibStub={GetLibrary=false}",
                  "LibStub=setmetatable({},{__index=function()error('stub metadata denied')end})",
                  "LibStub={GetLibrary=function()error('library lookup denied')end}",
                  "LibStub={GetLibrary=function()return setmetatable({},{__index=function()error('helper metadata denied')end})end}",
                  "LibStub={GetLibrary=function()return setmetatable({API_VERSION=1},{__index=function()error('helper method denied')end})end}",
                  "LibStub={GetLibrary=function()return {API_VERSION=2,GetCombatLogEventInfo=function()error('wrong major')end}end}",
                  "LibStub={GetLibrary=function()return {API_VERSION=1,GetCombatLogEventInfo=false}end}",
                  "LibStub={GetLibrary=function()return {API_VERSION=1,GetCombatLogEventInfo=function()error('controlled library fault')end}end}",
                  "LibStub={GetLibrary=function()return {API_VERSION=1,GetCombatLogEventInfo=function()return nil end}end}")
        for engine in ENGINES:
            for index,variant in enumerate(variants):
                with self.subTest(engine=engine,variant=index):
                    v=client(engine,'native')
                    v.run(variant)
                    v.run('''WStart(1);WObserveCall();local p=WLegacy('SPELL_CAST_SUCCESS',33206)
                      p.n=16;p[14]=false;p[15]=nil;p[16]=nil;WEmit(p)
                      assert(#Wrath.calls==1 and Wrath.calls[1].n==16 and Wrath.calls[1][14]==false and Wrath.calls[1][16]==nil)
                      assert(M.tasks[1].cast==100 and #M.tasks[1].evidence==2 and Wrath.getterCalls==0)''')

    def test_native_presence_does_not_change_context_events_or_prefilter_potions(self):
        for engine in ENGINES:
            for mode in ('absent','native','partial','throw','nil','false'):
                with self.subTest(engine=engine,mode=mode):
                    v=client(engine,mode)
                    v.run('''WStart(1);M.active=nil;M.observedEncounter=nil
                      InCombatLockdown=function()return true end
                      assert(M.castFamilies[53909]==nil);WEmit(WLegacy('SPELL_CAST_SUCCESS',53909,'A'))
                      assert(M.potionUsedInCombat and M.potionCooldownUntil==160 and #M.tasks[1].evidence==0)
                      local order={};M.observedEncounter={dungeonCalls={}}
                      local d=M.ObserveDungeonMechanic;M.ObserveDungeonMechanic=function(self,...)order[#order+1]='dungeon';return d(self,...)end
                      local death=M.ObserveDungeonDeath;M.ObserveDungeonDeath=function(self,...)order[#order+1]='death';return death(self,...)end
                      local context=M.LiveCooldownContext;M.LiveCooldownContext=function(self)order[#order+1]='context';return false end
                      WEmit(WPack(now,'UNIT_DIED',nil,nil,0,'NPC','NPC',0))
                      assert(table.concat(order,',')=='dungeon,death,context');M.LiveCooldownContext=context''')

    def test_swings_never_alias_spell_id_and_buckets_remain_bounded(self):
        for engine in ENGINES:
            for mode in ('absent','native','namespace','throw'):
                with self.subTest(engine=engine,mode=mode):
                    v=client(engine,mode)
                    v.run('''WStart(1);WEmit(WPack(100,'SWING_DAMAGE','A','Alpha',17,'T','Tank',18,33206))
                      assert(M.tasks[1].cast==nil and #M.tasks[1].evidence==0 and M.transferDamage.A[3].total==33206)
                      for n=1,40 do now=100+n*5;WEmit(WPack(now,'SWING_DAMAGE','A','Alpha',17,'T','Tank',18,1))end
                      local count=0;for _ in pairs(M.transferDamage.A)do count=count+1 end;assert(count==6)''')

    def test_mana_amount_power_tail_and_explicit_nil_removal_source(self):
        for engine in ENGINES:
            for mode in ('absent','native','namespace','throw','nil','partial'):
                with self.subTest(engine=engine,mode=mode):
                    v=client(engine,mode)
                    v.run('''WStart(1,'INN');local t=M.tasks[1];t.manaRequest=true;t.cast=100
                      WEmit(WPack(100,'SPELL_ENERGIZE','A','Alpha',17,'T','Tank',18,29166,'Innervate',8,500,0))
                      assert(t.result=='SUCCESS'and t.reason=='OBSERVED_MANA_GAIN'and t.manaGain==500)
                      WStart(1);WEmit(WLegacy('SPELL_AURA_APPLIED',33206));now=104
                      WEmit(WPack(104,'SPELL_AURA_REMOVED',nil,nil,0,'T','Tank',18,33206,'Pain Suppression',2,'BUFF'))
                      M:Evaluate(M.tasks[1],104.1);assert(M.tasks[1].result=='SUCCESS')''')

    def test_same_timestamp_callbacks_are_not_deduplicated(self):
        for engine in ENGINES:
            for mode in ('absent','native','namespace'):
                with self.subTest(engine=engine,mode=mode):
                    v=client(engine,mode)
                    v.run('''WStart(1);local p=WLegacy('SPELL_AURA_APPLIED',33206)
                      WEmit(p);WEmit(p);assert(#M.tasks[1].evidence==2 and #M.tasks[1].coverage.T==1)''')

    def test_bounded_bursts_on_actual_runtime_and_task_consumers(self):
        for engine in ENGINES:
            for mode in ('absent','native'):
                for count in (200,2000,10000):
                    for tasks in (0,32):
                        with self.subTest(engine=engine,mode=mode,count=count,tasks=tasks):
                            v=client(engine,mode)
                            v.v.globals().Count=count;v.v.globals().TaskCount=tasks
                            v.run('''WStart(TaskCount);local p=WLegacy('SPELL_AURA_REFRESH',33206)
                              for i=1,Count do WEmit(p)end
                              for _,t in ipairs(M.tasks)do assert(#t.evidence==96 and t.dropped==Count-96)end''')

    def test_legacy_task_capability_and_comm_state_match_with_native_present(self):
        for engine in ENGINES:
            outputs=[]
            for mode in ('absent','native','namespace','partial','throw','nil','false'):
                v=client(engine,mode)
                v.run('''WStart(1);WEmit(WLegacy('SPELL_CAST_SUCCESS',33206));WEmit(WLegacy('SPELL_AURA_APPLIED',33206))
                  now=104;WEmit(WLegacy('SPELL_AURA_REMOVED',33206));M:Evaluate(M.tasks[1],104.1)
                  M.outbox={};M.queuedCapabilities=nil;M:QueueCapability('PS');now=now+.13;M:Flush(now)
                  local packets={};for _,p in ipairs(wire)do packets[#packets+1]=WCanon(p)end;table.sort(packets)
                  Result=WCanon({tasks=M.tasks,caps=M.caps,lockouts=M.lockouts,wire=packets})''')
                outputs.append(v.v.globals().Result)
            self.assertTrue(all(result==outputs[0]for result in outputs),engine)

if __name__=='__main__':unittest.main(verbosity=2)
