"""Actual TOC/data/projector/queue tests; source or MRC_TEST_ARCHIVE bytes."""
import hashlib
import json
from pathlib import Path
import unittest
from policy_work_fixture import VM

HERE=Path(__file__).resolve().parent
PINS={'BuffWatch.txt':'6f48d98edab18557377a22c13868103fbb701007b4fd8c29798c9d1eeaafc079',
      'ReadyBuffs.txt':'3f98fa1d622e02742640435d904193f2d27840de8c1ddca45f678791c0c7a6a9'}
BOOT=r'''
Rows={};legacyAuraReads=0;nativeAuraReads=0;guid='A'
function UnitGUID()return guid end
function UnitExists()return true end
function UnitIsVisible()return true end
function UnitName()return 'Alpha'end
function Aura(id,n,expiry,caster)
 return{name=n or('Spell'..id),icon='icon'..id,spellId=id,applications=0,
   duration=10,expirationTime=expiry or 120,sourceUnit=caster or 'player',isStealable=false,auraInstanceID=id}
end
function UnitBuff(u,i)
 legacyAuraReads=legacyAuraReads+1;local a=Rows[i]
 if a then return a.name,'Rank',a.icon,a.applications,a.dispelName,a.duration,a.expirationTime,a.sourceUnit,a.isStealable,true,a.spellId end
end
C_UnitAuras={GetAuraDataByIndex=function(u,i,f)nativeAuraReads=nativeAuraReads+1;assert(f=='HELPFUL');return Rows[i]end}
function Canon(v)
 if type(v)=='table'then local t={};for k,x in pairs(v)do t[#t+1]=tostring(k)..'='..Canon(x)end;table.sort(t);return '{'..table.concat(t,';')..'}'end
 return type(v)..':'..tostring(v)
end
'''


class Backlog(unittest.TestCase):
    def run_each(self,body,boot=False):
        for engine in ('lua51','luajit21'):
            with self.subTest(engine=engine):
                v=VM(engine=engine)
                if boot:v.run(BOOT)
                v.run(body)

    def test_baseline_pins_and_additive_cold_toc(self):
        pin=json.loads((HERE/'wrath_backlog_baseline/PIN.json').read_text('utf-8'))
        self.assertEqual(PINS,pin['files'])
        for name,expected in PINS.items():self.assertEqual(expected,hashlib.sha256((HERE/'wrath_backlog_baseline'/name).read_bytes()).hexdigest())
        self.run_each("assert(type(M.WrathAuraSnapshot)=='function'and type(M.WrathSpellNameIcon)=='function'and M.wrathAuraPilot==nil and M.wrathChatPilot==nil)")

    def test_actual_ready_and_buffcoverage_source_order_and_alias_identity(self):
        self.run_each('''
        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140),Aura(13,'Spell13',0,'raid1')}
        local r={unit='player',online=true,name='Alpha'}
        local old,visible=M:ReadyBuffSnapshot(r);assert(visible and nativeAuraReads==0)
        M:SetWrathAuraPilot(true);local a,ok=M:ReadyBuffSnapshot(r)
        assert(ok and Canon(a)==Canon(old)and rawequal(a[12],a.Spell11)and a.Spell11.id==12 and a[13].expires==0 and a[13].caster=='raid1')
        M:SetWrathAuraPilot(false);local entry={key='test',auras={11},targets={r}}
        local b=M:BuffCoverage(entry,{})
        M:SetWrathAuraPilot(true);local c=M:BuffCoverage(entry,{})
        assert(Canon(b)==Canon(c)and c.left==40 and c.missing==0)
        ''',True)

    def test_default_no_native_empty_and_40_41_coverage(self):
        self.run_each('''
        for i=1,41 do Rows[i]=Aura(i)end
        local r={unit='player',online=true};local a=M:ReadyBuffSnapshot(r)
        assert(nativeAuraReads==0 and a[40]and not a[41])
        M:SetWrathAuraPilot(true);a=M:ReadyBuffSnapshot(r)
        assert(a[40]and not a[41]and nativeAuraReads==40)
        Rows={};local b,visible=M:ReadyBuffSnapshot(r);assert(visible and next(b)==nil)
        ''',True)

    def test_frozen_original_actual_aura_projectors_match_both_candidate_modes(self):
        code='''
        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140),Aura(13,'Spell13',0,'raid1')}
        local r={unit='player',online=true,name='Alpha'}
        Result=Canon({ready=M:ReadyBuffSnapshot(r),coverage=M:BuffCoverage({key='test',auras={11,13},targets={r}},{})})
        '''
        for engine in ('lua51','luajit21'):
            v=VM(engine=engine);v.run(BOOT);v.run(code);legacy=v.v.globals().Result
            v.run('M:SetWrathAuraPilot(true)');v.run(code);self.assertEqual(legacy,v.v.globals().Result)
            for name in ('BuffWatch','ReadyBuffs'):v.v.execute((HERE/'wrath_backlog_baseline'/(name+'.txt')).read_text('utf-8-sig'))
            v.run(code);self.assertEqual(legacy,v.v.globals().Result)

    def test_compiling_native_first_instead_of_last_mutation_is_caught(self):
        for engine in ('lua51','luajit21'):
            v=VM(engine=engine);v.run(BOOT)
            source=v.source('Mortoizes_RaidCooldowns/ReadyBuffs.lua')
            needle='a[row.name]=buff;if row.spellId then a[row.spellId]=buff end'
            self.assertIn(needle,source)
            mutant=source.replace(needle,'a[row.name]=a[row.name]or buff;if row.spellId then a[row.spellId]=buff end',1)
            v.v.execute(mutant)
            with self.assertRaises(AssertionError):
                v.run("Rows={Aura(1,'Same'),Aura(2,'Same')};M:SetWrathAuraPilot(true);local a=M:ReadyBuffSnapshot({unit='player',online=true});assert(a.Same.id==2)")

    def test_native_malformed_whole_fallback_preserves_projection(self):
        self.run_each('''
        Rows={Aura(1),Aura(2)};local r={unit='player',online=true};local before=M:ReadyBuffSnapshot(r)
        local valid=C_UnitAuras.GetAuraDataByIndex
        C_UnitAuras.GetAuraDataByIndex=function(u,i,f)if i==2 then return false end;return valid(u,i,f)end
        legacyAuraReads=0;M:SetWrathAuraPilot(true);local after,visible=M:ReadyBuffSnapshot(r)
        assert(visible and Canon(before)==Canon(after)and legacyAuraReads==3)
        ''',True)

    def test_native_identity_change_is_unknown_and_never_legacy_new_unit(self):
        self.run_each('''
        Rows={Aura(1)};C_UnitAuras.GetAuraDataByIndex=function(u,i)guid='B';return Rows[i]end
        M:SetWrathAuraPilot(true);local a,visible=M:ReadyBuffSnapshot({unit='player',online=true})
        assert(not visible and next(a)==nil and legacyAuraReads==0)
        guid='A';local b=M:BuffCoverage({key='test',auras={1},targets={{unit='player',online=true,name='Alpha'}}},{})
        assert(b.unknown and b.total==1 and b.missing==0 and legacyAuraReads==0)
        ''',True)

    def test_partial_or_missing_shared_capture_keeps_legacy(self):
        self.run_each('''
        Rows={Aura(1)};M:SetWrathAuraPilot(true)
        local lib=LibStub:GetLibrary('LibMortoizeWrathAPI-1.0');lib.CaptureUnitAuras=nil
        local a,visible=M:ReadyBuffSnapshot({unit='player',online=true});assert(visible and a[1]and nativeAuraReads==0)
        lib.CaptureUnitAuras=function()return 'ok',{records={false},count=1,guid='A',filter='HELPFUL',limit=40}end
        local b=M:ReadyBuffSnapshot({unit='player',online=true});assert(b[1])
        ''',True)

    def test_scalar_spell_name_icon_fallback_does_not_change_full_tuple(self):
        self.run_each('''
        local calls=0;GetSpellInfo=function(id)calls=calls+1;return 'Legacy'..id,'Rank','legacyicon',99,false,0,1000,0,30 end
        C_Spell={GetSpellName=function(id)return 'Native'..id end,GetSpellInfo=function(id)return{name='Native'..id,iconID=123}end}
        assert(M:WrathSpellName(5)=='Native5');local n,i=M:WrathSpellNameIcon(5);assert(n=='Native5'and i==123 and calls==0)
        C_Spell={GetSpellInfo=function()return{}end};n,i=M:WrathSpellNameIcon(5);assert(n=='Legacy5'and i=='legacyicon')
        local full={GetSpellInfo(5)};assert(full[2]=='Rank'and full[4]==99 and full[7]==1000 and full[9]==30)
        ''')

    def test_item_and_container_nil_zero_are_valid_not_duplicate_requests(self):
        self.run_each('''
        local old=0;GetItemInfo=function()old=old+1;return 'legacy'end;GetContainerNumSlots=function()old=old+1;return 20 end
        GetContainerItemLink=function()old=old+1;return 'legacy'end
        C_Item={GetItemInfo=function()return nil end};C_Container={GetContainerNumSlots=function()return 0 end,GetContainerItemLink=function()return nil end}
        assert(M:WrathItemName(1)==nil and M:WrathContainerSlots(0)==0 and M:WrathContainerLink(0,1)==nil and old==0)
        C_Item.GetItemInfo=function()error('provider')end;assert(M:WrathItemName(1)=='legacy'and old==1)
        C_Container.GetContainerNumSlots=function()return '20'end;assert(M:WrathContainerSlots(0)==20 and old==2)
        ''')

    def test_social_exact_name_level_zero_false_and_fault_fallback(self):
        self.run_each('''
        local reads=0;GetNumFriends=function()reads=reads+1;return 1 end
        GetFriendInfo=function()return 'Same-Realm',80 end;IsIgnored=function()reads=reads+1;return true end
        C_FriendList={GetFriendInfo=function(n)return{name=n,level=0}end,IsIgnored=function()return false end}
        local f=M:WrathFriendInfo('Same-Realm');assert(f.level==0 and not M:WrathIsIgnored('Same-Realm')and reads==0)
        C_FriendList.GetFriendInfo=function()return{name='Same-OtherRealm',level=80}end
        f=M:WrathFriendInfo('Same-Realm');assert(f.level==80 and reads==1)
        C_FriendList.IsIgnored=function()error('fault')end;assert(M:WrathIsIgnored('Same-Realm')and reads==2)
        C_FriendList.GetFriendInfo=function()return nil end;assert(M:WrathFriendInfo('Same-Realm')==nil and reads==2)
        ''')

    def test_solid_color_exact_byte_and_quantization_exception(self):
        self.run_each('''
        local t={};function t:SetTexture(v)self.file=v end;function t:SetVertexColor(...)self.vertex={...}end
        function t:SetColorTexture(...)self.native={...}end
        assert(M:WrathSolidColor(t,{1,0,0,1})and t.native[1]==1 and t.file==nil)
        t.native=nil;assert(not M:WrathSolidColor(t,{.123,.456,.789,.5})and t.native==nil and t.vertex[1]==.123)
        M.wrathSolidColorPilot=true;assert(M:WrathSolidColor(t,{.123,.456,.789,.5})and t.native[4]==.5)
        t.SetColorTexture=function()error('setter')end;assert(not M:WrathSolidColor(t,{1,0,0,1})and t.vertex[1]==1)
        ''')

    def test_actual_renderer_6000_cap_pool_reset_alpha_and_native_writer(self):
        for engine in ('lua51','luajit21'):
            v=VM(engine=engine)
            v.v.globals().VisualPrivate=v.v.table()
            v.v.execute(v.source('Mortoizes_RaidCooldowns_Visual/Renderer.lua'),'Visual',v.v.globals().VisualPrivate)
            v.run('''
            local c=CreateFrame('Frame');function c:CreateTexture()
              local t={};function t:ClearAllPoints()end;function t:SetTexCoord(...)self.uv={...}end
              function t:SetAlpha(a)self.alpha=a end;function t:SetVertexColor(...)self.vertex={...}end
              function t:SetTexture(p)self.file=p end;function t:SetColorTexture(...)self.native={...}end
              function t:SetPoint(...)self.point={...}end;function t:SetSize(...)self.size={...}end;function t:Show()self.shown=true end
              return t
            end
            VisualPrivate:Dot(c,3,4,2,{1,0,0,.8},.5)
            local t=c.pool[1];assert(t.native[1]==1 and t.native[4]==.8 and t.alpha==.5 and t.vertex[1]==1 and t.uv[2]==1)
            c.used=0;VisualPrivate:Dot(c,5,6,3,{.123,.456,.789,.5},.7);assert(c.pool[1]==t and t.vertex[1]==.123 and t.alpha==.7)
            c.used=6000;VisualPrivate:Dot(c,0,0,1,{1,1,1});assert(c.used==6000)
            ''')

    def test_group_events_enter_actual_legacy_coalescing_path(self):
        self.run_each('''
        local scans=0;local old=M.UpdateRoster;M.UpdateRoster=function(self,only)scans=scans+1;return old(self,only)end
        local ready=0;M.ReadyBuffEvent=function()ready=ready+1 end
        M.frame.scripts.OnEvent(M.frame,'GROUP_ROSTER_UPDATE')
        M.frame.scripts.OnEvent(M.frame,'RAID_ROSTER_UPDATE')
        assert(scans==2 and ready<=1)
        ''')

    def test_actual_outbox_wire_legacy_and_native_session_and_no_retry_on_error(self):
        self.run_each('''
        M:WrathSendAddonMessage('MRC1','C|binary\0x','RAID');assert(wire[#wire][2]=='C|binary\0x')
        local native=0;C_ChatInfo={SendAddonMessage=function(p,t,c,target)native=native+1;return SendAddonMessage(p,t,c,target)end}
        M.wrathChatPilot=true;M.outbox={};M:Queue('C|payload');M.nextSend=0;M:Flush(100.2)
        assert(native==1 and #M.outbox==0 and wire[#wire][2]=='C|payload')
        local before=#wire;C_ChatInfo.SendAddonMessage=function()native=native+1;error('native sender')end
        M:Queue('C|next');M.nextSend=0;local ok=pcall(M.Flush,M,101);assert(not ok and #wire==before and #M.outbox==1)
        M.wrathChatPilot=nil;M.nextSend=0;M:Flush(102);assert(#wire==before+1 and #M.outbox==0)
        ''')

    def test_broken_same_arity_helper_cannot_change_combat_callback(self):
        self.run_each('''
        CombatLogGetCurrentEventInfo=function()return end
        local lib=LibStub:GetLibrary('LibMortoizeWrathAPI-1.0')
        lib.GetCombatLogEventInfo=function(...)return 99,'BAD','source','Name',1,'dest','Other',2 end
        local got;M.HandleCombat=function(self,...)got={n=select('#',...),...}end
        M:HandleCombatLogEvent(100,'SPELL_DAMAGE','source','Name',1,'dest','Other',2)
        assert(got.n==8 and got[1]==100 and got[2]=='SPELL_DAMAGE')
        CombatLogGetCurrentEventInfo=nil;LibStub={GetLibrary=function()error('must bypass')end}
        M:HandleCombatLogEvent(101,'SPELL_DAMAGE','source','Name',1,'dest','Other',2);assert(got[1]==101)
        ''')


    def test_lab_meter_isolation_last_match_existing_caches_and_exact_cleu(self):
        self.run_each('''
        local m={version=1,mode='baseline',counts={},starts={},finishes={}}
function m:Count(owner,k,n)
 assert(owner=='MRC' and k:match('^[A-Za-z0-9_]+$') and #k<=24 and type(n)=='number')
 self.counts[k]=(self.counts[k] or 0)+n
end
function m:Start(owner,k)
 assert(owner=='MRC');self.starts[k]=(self.starts[k] or 0)+1;return 0
end
function m:Finish(owner,k,t)
 assert(owner=='MRC' and t==0);self.finishes[k]=(self.finishes[k] or 0)+1
end
MortoizeLabMeter=m
local c=m.counts

        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140),Aura(43017,'Spell43017',0,'raid1')}
        local r={unit='player',online=true,name='Alpha',guid='A'}
        local a,v=M:ReadyBuffSnapshot(r)
        assert(v and a.Spell11.id==12 and a[43017].caster=='raid1')
        assert(M:MagicStatus('A',r,'A',100,a,v)=='present')
        assert(c.readyRequest==1 and c.readyRows==3 and c.magicPassed==1 and legacyAuraReads==4)
        M.magicScan={}
        for i=1,2 do assert(M:MagicStatus('A',r,'A',100)=='present') end
        assert(c.magicHit==1 and c.magicScan==1 and c.magicRequest==3 and legacyAuraReads==8)
        local entry={key='test',auras={11},targets={r}}
        local cache={}
        local first=Canon(M:BuffCoverage(entry,cache))
        assert(first==Canon(M:BuffCoverage(entry,cache)) and c.watchHit==1 and c.watchRequest==2)
        assert(c.watchScan==1 and c.watchRows==3 and legacyAuraReads==12)
        r.online=false;local _,visible=M:ReadyBuffSnapshot(r);assert(not visible and c.readyUnknown==1 and legacyAuraReads==12)
        r.online=true;guid='B';assert(M:MagicStatus('A',r,'A',100)=='unknown')
        guid='A';Rows={};assert(M:MagicStatus('A',r,'A',101)=='missing')
        local handled=0;M.HandleCombat=function(self,...)handled=handled+1;assert(select('#',...)==10 and select(10,...)==nil) end
        CombatLogGetCurrentEventInfo=nil;C_CombatLog=nil
        local function event()M:HandleCombatLogEvent(100,'SPELL_DAMAGE','source','Name',1,'dest','Other',2,1,nil)end
        M:HandleCombatLogEvent();event()
        assert(c.cleu==2 and c.cleuLegacy==1 and c.cleuShort==1 and m.finishes.cleu==2)
        CombatLogGetCurrentEventInfo=function()end
        local lib=LibStub:GetLibrary('LibMortoizeWrathAPI-1.0')
        lib.GetCombatLogEventInfo=function(_,...)return ... end
        m.mode='candidate';event()
        lib.GetCombatLogEventInfo=function()error('fault')end
        m.mode='verify';event()
        assert(c.cleuMatch==1 and c.cleuGetter==2 and c.cleuFallback==1 and c.cleuError==1)
        for _,bad in ipairs({true,{},{version=1},{version=2,Count=m.Count},{version=1,Count=error,Start=error,Finish=error}}) do
            MortoizeLabMeter=bad;event()
        end
        MortoizeLabMeter=nil;event()
        assert(handled==9 and c.cleu==4)
        ''',True)

    def test_refresh_names_and_elixirs(self):
        self.run_each('''
        local targets={}
        for i=1,25 do targets[i]={name='P'..i,unit='raid'..i,online=true} end
        Rows={Aura(11,'B',138),Aura(12,'G',115),Aura(13,'B',170)}
        local calls=0
        GetSpellInfo=function(id) calls=calls+1;return id==11 and 'B' or 'G' end
        C_Spell=nil
        local e={key='flask',targets=targets,auras={},battleAuras={11},guardianAuras={12}}
        local s=M:BuffCoverage(e,{})
        assert(calls==2 and s.total==25 and s.missing==0 and s.left==15)
        local modern=0
        C_Spell={GetSpellName=function(id) modern=modern+1;if id==11 then return 'Changed' end;error('partial') end}
        s=M:BuffCoverage(e,{})
        assert(modern==2 and calls==3 and s.missing==25)
        C_Spell={GetSpellInfo=function(id) return {name=id==11 and 'B' or 'G'} end}
        s=M:BuffCoverage(e,{})
        assert(calls==3 and s.left==15)
        local shared={}
        C_Spell=nil
        GetSpellInfo=function()return nil end
        assert(M:BuffCoverage(e,{},shared).missing==25)
        GetSpellInfo=function(id)return id==11 and 'B' or 'G' end
        assert(M:BuffCoverage(e,{},shared).missing==0)
        ''',True)

    def test_watch_panel_phases_nested_safe_and_single_name_per_refresh(self):
        self.run_each('''
        local calls=0
        UnitName=function() calls=calls+1;return 'Alpha' end
        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140)}
        local targets={}
        for i=1,25 do targets[i]={name='Alpha',unit='raid'..i,online=true} end
        local noop=function()end
        local function button()
            return {icon={SetDesaturated=noop,SetAlpha=noop},time={SetText=noop},
                count={SetText=noop,Hide=noop}}
        end
        M.buffFrame={buttons={button(),button()}}
        M.buffEntries={}
        for i=1,2 do M.buffEntries[i]={key='test'..i,ownerGUID='A',auras={11},targets=targets} end
        M.db={enabled=true}
        M.BuffSettings=function()return {locked=true,lead=5}end
        M.BuffScope=function()return true end
        M.BuffCanRefresh=function()return true end
        M.RefreshBuffCountdown=nil;M.StopBuffCountdowns=nil
        InCombatLockdown=function()return true end
        CooldownFrame_SetTimer=nil
        local m={version=1,Count=noop}
        local stack,seen={},{}
        function m:Start(owner,key)
            stack[#stack+1]=key
            if key=='watch_scan' then assert(stack[#stack-1]=='watch_coverage') end
            return #stack-1
        end
        function m:Finish(owner,key,t)
            assert(owner=='MRC' and stack[#stack]==key and t==#stack-1)
            stack[#stack]=nil
            seen[key]=(seen[key]or 0)+1
        end
        local function panel()
            calls=0
            M:UpdateBuffWatch()
            assert(calls==1 and #stack==0)
            for _,b in ipairs(M.buffFrame.buttons) do
                assert(b.status.total==25 and b.status.missing==0 and b.status.left==40)
            end
        end
        panel();assert(legacyAuraReads==3)
        MortoizeLabMeter=m
        panel();assert(legacyAuraReads==6 and seen.watch==1 and not seen.watch_scan and not seen.watch_coverage)
        m.watchPhases=true
        panel();assert(legacyAuraReads==9)
        M:SetWrathAuraPilot(true)
        panel();assert(nativeAuraReads==3 and legacyAuraReads==9)
        C_UnitAuras.GetAuraDataByIndex=error
        panel();assert(legacyAuraReads==12)
        assert(seen.watch==4 and seen.watch_scan==3 and seen.watch_coverage==6 and seen.watch_decide==6 and seen.watch_draw==6)
        m.Start=error;m.Finish=error;panel()
        m.Start=function()return 0 end;panel()
        m.Finish=nil;panel()
        ''',True)


    def test_watch_label_reuse_and_external_changes(self):
        self.run_each('''
        local calls=0
        UnitName=function() calls=calls+1;return 'Alpha' end
        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140)}
        local targets={}
        for i=1,25 do targets[i]={name='Alpha',unit='raid'..i,online=true} end
        local noop=function()end
        local function button()
            return {icon={SetDesaturated=noop,SetAlpha=noop},time={SetText=noop},
                count={SetText=noop,Hide=noop}}
        end
        M.buffFrame={buttons={button(),button()}}
        M.buffEntries={}
        for i=1,2 do M.buffEntries[i]={key='test'..i,ownerGUID='A',auras={11},targets=targets} end
        M.db={enabled=true}
        M.BuffSettings=function()return {locked=true,lead=5}end
        M.BuffScope=function()return true end
        M.BuffCanRefresh=function()return true end
        M.RefreshBuffCountdown=nil;M.StopBuffCountdowns=nil
        InCombatLockdown=function()return true end
        CooldownFrame_SetTimer=nil

        local writes=0
        local function set(f,value) writes=writes+1; f.text=value end
        local function get(f)return f.text end
        for _,b in ipairs(M.buffFrame.buttons) do
            b.time.SetText=set;b.time.GetText=get;b.count.GetText=get;b.count.SetText=set;b.count.Show=noop
        end
        M:UpdateBuffWatch()
        local b=M.buffFrame.buttons[1]
        assert(writes==4 and b.time.text=="40s" and b.count.text=="")
        M:UpdateBuffWatch();assert(writes==4)
        b.time.text="skin";M:UpdateBuffWatch();assert(writes==5 and b.time.text=="40s")
        local e=M.buffEntries[1];e.consumable=true;e.item=123
        GetItemCount=function()return 5 end
        M.BuffCoverage=function(_,entry)
            if entry==e then return {missing=1,total=1,left=0} end
            return {missing=0,total=1,left=40}
        end
        M:UpdateBuffWatch();assert(writes==7 and b.time.text=="!" and b.count.text=="5")
        M:UpdateBuffWatch();assert(writes==7)
        e.potion=true
        M:UpdateBuffWatch();assert(writes==9 and b.time.text=="0" and b.count.text=="")
        b.time.GetText=nil;M:UpdateBuffWatch();assert(writes==10)
        ''',True)

    def test_watch_visibility_seal_and_power(self):
        self.run_each('''local original=M.BuffCanRefresh

        local calls=0
        UnitName=function() calls=calls+1;return 'Alpha' end
        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140)}
        local targets={}
        for i=1,25 do targets[i]={name='Alpha',unit='raid'..i,online=true} end
        local noop=function()end
        local function button()
            return {icon={SetDesaturated=noop,SetAlpha=noop},time={SetText=noop},
                count={SetText=noop,Hide=noop}}
        end
        M.buffFrame={buttons={button(),button()}}
        M.buffEntries={}
        for i=1,2 do M.buffEntries[i]={key='test'..i,ownerGUID='A',auras={11},targets=targets} end
        M.db={enabled=true}
        M.BuffSettings=function()return {locked=true,lead=5}end
        M.BuffScope=function()return true end
        M.BuffCanRefresh=function()return true end
        M.RefreshBuffCountdown=nil;M.StopBuffCountdowns=nil
        InCombatLockdown=function()return true end
        CooldownFrame_SetTimer=nil


        local changes,choices,reads=0,0,0
        local c=M.buffFrame.buttons[1].count
        c.IsShown=function(self)return self.visible end
        c.Show=function(self) changes=changes+1;self.visible=1 end
        c.Hide=function(self) changes=changes+1;self.visible=nil end
        local e=M.buffEntries[1]
        e.item=1;e.consumable=true
        M:UpdateBuffWatch();M:UpdateBuffWatch();assert(changes==1 and c.visible)
        c.visible=nil;M:UpdateBuffWatch();assert(changes==2 and c.visible)
        e.item=nil;e.consumable=nil;e.seal=true;e.actor=targets[1];e.spell=11
        M.RecommendedSeal=function() choices=choices+1;if choices==1 then return 11 end end
        M:UpdateBuffWatch();assert(changes==3 and choices==1 and M.buffFrame.buttons[1].recommended)
        M:UpdateBuffWatch();assert(changes==3 and choices==2 and not M.buffFrame.buttons[1].recommended)
        GetSpellInfo=function()reads=reads+1;return "Spell11",nil,nil,nil,nil,6 end
        IsUsableSpell=function()return false,true end
        M.Text=function(_,en)return en end
        local ok,reason=original(M,e)
        assert(not ok and reason=="Not enough runic power" and reads==1)
        ''',True)

    def test_watch_countdown_decision_scope_and_live_recovery(self):
        self.run_each('''
        local calls=0
        UnitName=function() calls=calls+1;return 'Alpha' end
        Rows={Aura(11,'Spell11',110),Aura(12,'Spell11',140)}
        local targets={}
        for i=1,25 do targets[i]={name='Alpha',unit='raid'..i,online=true} end
        local noop=function()end
        local function button()
            return {icon={SetDesaturated=noop,SetAlpha=noop},time={SetText=noop},
                count={SetText=noop,Hide=noop}}
        end
        M.buffFrame={buttons={button(),button()}}
        M.buffEntries={}
        for i=1,2 do M.buffEntries[i]={key='test'..i,ownerGUID='A',auras={11},targets=targets} end
        M.db={enabled=true}
        M.BuffSettings=function()return {locked=true,lead=5}end
        M.BuffScope=function()return true end
        M.BuffCanRefresh=function()return true end

        InCombatLockdown=function()return true end
        CooldownFrame_SetTimer=nil
        local settings,checks,groups=0,0,0
        local left,usable=40,true
        M.BuffSettings=function()settings=settings+1;return {locked=true,alerts=true,lead=50} end
        M.BuffCanRefresh=function()checks=checks+1;return usable end
        M.BuffEntryAlertsAllowed=function()groups=groups+1;return true end
        M.NotificationSettings=function()return {bar=false}end
        M.BuffCoverage=function()return {total=1,missing=0,left=left} end
        UnitIsDeadOrGhost=function()return false end
        M:UpdateBuffWatch()
        assert(settings==1 and checks==2 and groups==2)
        assert(M.reminderCountdowns.test1.due==140)
        usable=false;M:UpdateBuffWatch()
        assert(checks==4 and not next(M.reminderCountdowns))
        usable=true;left=51;M:UpdateBuffWatch()
        assert(checks==6 and groups==2 and not next(M.reminderCountdowns))
        left=50;M:UpdateBuffWatch()
        assert(M.reminderCountdowns.test2.due==150 and checks==8 and groups==4)
        M.prepotPull=true;M:UpdateBuffWatch()
        assert(not next(M.reminderCountdowns) and checks==10 and groups==4)
        M.prepotPull=nil
        local keep={}
        M:RefreshBuffCountdown(M.buffEntries[1],{total=1,left=3},true,100,keep)
        assert(keep["clock:test1"] and checks==11 and settings==6 and groups==5)
        for _,status in ipairs({{total=1,left=0},{total=1,left=0/0},{total=1,left=5,unknown=true},
                                {total=1,left=1,missing=1},{total=0,left=3}}) do
            M:RefreshBuffCountdown(M.buffEntries[1],status,true,100,{})
        end
        assert(checks==11 and groups==5)
        ''',True)


    def test_callback_all_fields_nil_holes_and_extra_tail(self):
        self.run_each('''
local lib=LibStub:GetLibrary("LibMortoizeWrathAPI-1.0")
CombatLogGetCurrentEventInfo=function()end
lib.GetCapability=function()return 'available','native'end
local counts={}
MortoizeLabMeter={version=1,Count=function(_,_,k,n)counts[k]=(counts[k]or 0)+n end}
local function pack(...)return {n=select('#',...),...}end
local received
M.HandleCombat=function(_,...)received=pack(...)end
for n=8,34 do
 local args={}
 local mt={__eq=function()return true end}
 for j=1,n-1 do if j%3~=2 then args[j]=j end end
 args[4]=setmetatable({},mt)
 for diff=0,n+1 do
  lib.GetCombatLogEventInfo=function(_,...)
   local a=pack(...)
   if diff==4 then a[4]=setmetatable({},mt)
   elseif diff>0 then a[diff]=false end
   return unpack(a,1,diff==n+1 and n-1 or n)
  end
  counts={};received=nil
  M:HandleCombatLogEvent(unpack(args,1,n))
  assert(received.n==n and counts[diff==0 and 'cleuMatch' or 'cleuFallback']==1)
  for j=1,n do assert(rawequal(args[j],received[j]))end
 end
end
''')


    def test_watch_expiry_storage_all_classes_both_scans_and_hunter(self):
        self.run_each('''
        local names={"DRUID","SHAMAN","WARRIOR","PALADIN","PRIEST","HUNTER","MAGE","ROGUE","DEATHKNIGHT","WARLOCK"}
        GetSpellInfo=function(id)return "Spell"..id end
        GetTime=function()return 100 end
        UnitPower=function()return 100 end
        UnitPowerMax=function()return 100 end
        M.HunterManaSettings=function()return {enter=10,leave=50} end
        local target={unit="player",online=true,name="Alpha"}
        local hunter={spell=11}
        for _,pilot in ipairs({true,false}) do
            M:SetWrathAuraPilot(pilot)
            for _,class in ipairs(names) do
                target.class=class
                local entry={targets={target},auras={11}}
                local flask={targets={target},key="flask",battleAuras={11},guardianAuras={12}}
                for _,exp in ipairs({0,90,100,150}) do
                    Rows={Aura(11,nil,300),Aura(12,nil,120),Aura(13,'Spell11',exp)}
                    local old,compact={},{expiryOnly=true}
                    for _,e in ipairs({entry,flask})do
                        assert(Canon(M:BuffCoverage(e,old))==Canon(M:BuffCoverage(e,compact)))
                    end
                    assert(old.player.Spell11.expires==exp and compact.player.Spell11==exp)
                    assert(Canon(M:HunterAspectCoverage(hunter,old))==Canon(M:HunterAspectCoverage(hunter,compact)))
                    local fresh={expiryOnly=true};M:HunterAspectCoverage(hunter,fresh)
                    assert(Canon(M:BuffCoverage(flask,old))==Canon(M:BuffCoverage(flask,fresh)))
                end
            end
        end
        ''',True)

    def test_magic_pass_name_reads_are_bounded_and_do_not_cache_evidence(self):
        self.run_each('''
        M.db={};M.roster={};UnitGUID=function(unit)return unit end
        for i=1,25 do
            local u='raid'..i
            M.roster[u]={unit=u,guid=u,name=u,role='HEAL',class='PRIEST',online=true}
        end
        local calls,native=0,0
        GetSpellInfo=function(id) calls=calls+1;return 'Spell'..id end
        C_Spell=nil
        M.magicPlan=M:MagicPlan('Deathbringer',1,100)
        assert(calls==2 and legacyAuraReads==25)
        for i=1,25 do assert(M.magicPlan['raid'..i].state=='missing') end
        local expected=Canon(M.magicPlan)
        local text=M:MagicSummary()
        assert(calls==4 and legacyAuraReads==50)
        for _,api in ipairs({{}, {GetSpellName=error}, {GetSpellInfo=function()return {name=1}end},
            {GetSpellName=function(id)native=native+1;return 'Spell'..id end}}) do
            C_Spell=api;calls=0
            assert(Canon(M:MagicPlan('Deathbringer',1,100))==expected)
            assert(M:MagicSummary()==text)
            assert(calls==(native>0 and 0 or 4))
        end
        assert(native==4 and legacyAuraReads==250)
        local r=M.roster.raid1
        local names={}
        local entry={magicGUID='raid1',magicKind='A'}
        InCombatLockdown=function()return false end
        assert(M:BuffCoverage(entry,{},names).missing==1)
        Rows={Aura(43017,nil,10000)}
        GetTime=function()return 100 end
        assert(M:BuffCoverage(entry,{},names).missing==0)
        assert(native==6)
        local def={key='mageMagic'}
        local found={[43017]={id=43017,expires=10000}}
        names={}
        assert(M:ReadyBuffCell(r,def,found,true,{},names)=='present')
        assert(M:ReadyBuffCell(r,def,{},true,{},names)=='missing')
        assert(native==8)
        r.unit='raid2'
        assert(M:ReadyBuffCell(r,def,found,true,{},names)=='unknown')
        r.unit='raid1'
        names={};C_Spell=nil;GetSpellInfo=function()end
        assert(M:MagicStatus('raid1',r,'A',100,{},true,names)=='missing')
        assert(not next(names))
        GetSpellInfo=function(id)return 'Spell'..id end
        assert(M:MagicStatus('raid1',r,'A',100,{Spell43017={}},true,names)=='unknown')
        ''',True)

    def test_magic_last_live_rank_and_conflict(self):
        self.run_each('''
        local r={unit='player',online=true}
        local a={[1008]={id=1008,expires=700},[43017]={id=43017,expires=900}}
        local function state()return M:MagicStatus('A',r,'A',100,a,true)end
        M.db={magicRefresh=300}
        local s,b=state();assert(s=='present' and b.id==43017)
        a[43017].expires=100
        s,b=state();assert(s=='low' and b.id==1008)
        a[604]={id=604,expires=0};assert(state()=='unknown')
        a[604]=nil;a[GetSpellInfo(43015)]={};assert(state()=='unknown')
        ''',True)

if __name__=='__main__':unittest.main(verbosity=2)
