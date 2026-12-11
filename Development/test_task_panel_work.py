"""Bounded task family routes and exact default/native font semantics."""
import unittest
from task_panel_fixture import client

class TaskPanelWorkTests(unittest.TestCase):
    def test_absent_family_lists_do_not_create_empty_iterators_per_task(self):
        for spell in (70940,25771):
            with self.subTest(spell=spell):
                v=client();v.v.globals().Spell=spell
                v.run('''StartTasks(32);local original=ipairs;local empty=0
                  ipairs=function(values)if next(values)==nil then empty=empty+1 end;return original(values)end
                  M:Observe({time=102,event='SPELL_AURA_REFRESH',spell=Spell,source='A',target='T'})
                  ipairs=original;assert(empty==0)''')

    def test_full_mixed_observation_state_matches_the_frozen_native_tracking(self):
        states=[]
        for legacy in (False,True):
            v=client(legacy=legacy)
            v.run('''StartTasks(32)
              for _,event in ipairs({'SPELL_CAST_SUCCESS','SPELL_AURA_APPLIED','SPELL_AURA_REFRESH','SPELL_AURA_REMOVED','SPELL_HEAL','SPELL_RESURRECT','SPELL_DAMAGE'})do
               for _,spell in ipairs({64205,70940,1022,10278,6940,25771,57723,999999})do
                M:Observe({time=102,event=event,spell=spell,source='A',target='T'})
               end
              end
              Result=Canon({tasks=M.tasks,caps=M.caps,lockouts=M.lockouts,wire=wire})''')
            states.append(v.v.globals().Result)
        self.assertEqual(states[0],states[1])

    def test_task_finalization_is_idempotent_and_manual_capacity_stays_32(self):
        v=client();v.run('''StartTasks(32);local t=M.tasks[1];local revision=t.resultRevision
          M:FinishTask(t,'SUCCESS','Observed',103);M:FinishTask(t,'DEVIATION','Later duplicate',104)
          assert(t.result=='SUCCESS'and t.reason=='Observed'and t.resultRevision==revision+1)
          local current=M.tasks;local p=M:Copy(M.profile);p.rows[33]=M:Copy(p.rows[1]);p.rows[33].id='t33'
          local ok,why=M:ValidateProfile(p);assert(not ok and why=='rows (1..32)'and M.tasks==current)
          M.autoState={serial=0,fired={}};local count=#M.tasks
          -- With one final task the existing automatic route may reclaim it.
          t.state='PLANNED';assert(not M:NewAutoTask({id='capacity',families={'DG'}},103,'raid',103)and #M.tasks==count)''')

    def test_warm_fonts_reuse_signatures_and_still_restore_the_owned_color(self):
        v=client();v.run('''local text=CreateFrame('FontString');M:StyleFont(text,12,{.2,.3,.4})
          local original=tostring;local calls=0;tostring=function(...)calls=calls+1;return original(...)end
          Counts={};for n=1,100 do text.color={1,0,0};M:StyleFont(text,12)end;tostring=original
          assert(calls==0 and not Counts.SetFont and Counts.SetTextColor==100 and text.color[1]==.2 and text.color[2]==.3 and text.color[3]==.4)''')

    def test_font_size_style_profile_and_external_reset_reapply_exactly(self):
        v=client();v.run('''local text=CreateFrame('FontString');local e=ElvUI[1];M:StyleFont(text)
          for n=1,4 do
           if n==1 then e.media.normFont='ChangedFont'elseif n==2 then e.db.general.fontSize=15 elseif n==3 then e.db.general.fontStyle='MONOCHROME'else text.mrcFont=nil end
           Counts={};M:StyleFont(text);assert(Counts.SetFont==1)
           assert(text.font[1]==e.media.normFont and text.font[2]==e.db.general.fontSize and text.font[3]==e.db.general.fontStyle)
           M:StyleFont(text);assert(Counts.SetFont==1)
          end''')

    def test_explicit_and_profile_size_values_keep_the_frozen_signature_semantics(self):
        states=[]
        for legacy in (False,True):
            v=client(legacy=legacy);v.run('''local text=CreateFrame('FontString');local rows={}
              for _,size in ipairs({9,12,'12',17,12,0})do M:StyleFont(text,size);rows[#rows+1]=Canon({font=text.font,signature=text.mrcFont})end
              ElvUI[1].db.general.fontSize=18;M:StyleFont(text);rows[#rows+1]=Canon({font=text.font,signature=text.mrcFont})
              Result=table.concat(rows,';')''');states.append(v.v.globals().Result)
        self.assertEqual(states[0],states[1])

    def test_unsupported_mutable_font_owner_keeps_the_legacy_tostring_route(self):
        v=client();v.run('''local text=CreateFrame('FontString');local value='First';local e=ElvUI[1]
          e.media.normFont=setmetatable({},{__tostring=function()return value end});M:StyleFont(text)
          local first=text.mrcFont;value='Second';Counts={};M:StyleFont(text)
          assert(text.mrcFont~=first and text.mrcFont:find('Second',1,true)and Counts.SetFont==1)''')

    def test_missing_and_returning_native_profile_and_nan_sizes_preserve_fallbacks(self):
        v=client();v.run('''local text=CreateFrame('FontString');local e=ElvUI;ElvUI=nil;M:StyleFont(text)
          assert(text.font[1]==STANDARD_TEXT_FONT and text.font[2]==12 and text.font[3]=='OUTLINE')
          ElvUI=e;e[1].media.normFont='Returned';M:StyleFont(text);assert(text.font[1]=='Returned')
          local nan=0/0;local ok,why=pcall(M.StyleFont,M,text,nan);assert(ok,'original NaN style raised: '..tostring(why))
          local signature=text.mrcFont;Counts={};ok,why=pcall(M.StyleFont,M,text,nan);assert(ok,'repeated NaN style raised: '..tostring(why))
          assert(text.mrcFont==signature and not Counts.SetFont)''')

    def test_many_sizes_remain_correct_without_retaining_an_unbounded_signature_map(self):
        retained=[]
        for legacy in (False,True):
            v=client(legacy=legacy);v.run('''local text=CreateFrame('FontString');M:StyleFont(text)
              collectgarbage('collect');local before=collectgarbage('count')
              for n=1,20000 do M:StyleFont(text,1000+n)end
              for n=1,5 do collectgarbage('collect')end
              RetainedKB=collectgarbage('count')-before;assert(text.font[2]==21000)
              M:StyleFont(text,12);assert(text.font[2]==12 and text.mrcFont=='NativeFont:12:OUTLINE')''')
            retained.append(v.v.globals().RetainedKB)
        # Both routes grow Lua5.1's interned string table; compare the added
        # retained cost to the identical original workload, not zero VM growth.
        self.assertLess(retained[0]-retained[1],16)

    def test_sixteenth_size_is_cached_and_seventeenth_keeps_a_complete_fallback(self):
        v=client();v.run('''local text=CreateFrame('FontString');ElvUI[1].media.normFont='BoundaryProfile'
          for n=1,16 do M:StyleFont(text,600+n)end
          local original=tostring;local calls=0;tostring=function(...)calls=calls+1;return original(...)end
          M:StyleFont(text,616);assert(calls==0)
          M:StyleFont(text,617);M:StyleFont(text,617);tostring=original
          assert(calls==2 and text.font[2]==617 and text.mrcFont=='BoundaryProfile:617:OUTLINE')''')

    def test_hidden_panels_keep_profile_colors_fonts_and_unchanged_style_counts(self):
        v=client();v.run('''BuildPanels();for _,key in ipairs(PanelKeys)do assert(M[key]);M[key]:Hide()end
          Counts={};now=now+1.01;M:StyleActivePanels();assert(not Counts.SetFont and not Counts.SetTemplate)
          ElvUI[1].media.normFont='ChangedHidden';Counts={};now=now+1.01;M:StyleActivePanels()
          assert(Counts.SetFont and Counts.SetFont>0)
          assert(M.bossFrame.title.font and M.bossFrame.title.font[1]=='ChangedHidden')
          for text in pairs(M.styledTexts)do if text.SetFont then assert(text.font and text.font[1]=='ChangedHidden')end end
          for _,key in ipairs(PanelKeys)do M[key]:Show()end
          Counts={};now=now+1.01;M:StyleActivePanels();assert(not Counts.SetFont and not Counts.SetTemplate)''')

    def test_native_panel_style_cadence_combat_pause_and_return_are_preserved(self):
        v=client();v.run('''BuildPanels();Counts={};M:StyleActivePanels();assert(next(Counts)==nil)
          local original=InCombatLockdown;InCombatLockdown=function()return true end
          ElvUI[1].media.normFont='CombatFont';now=now+2;M:StyleActivePanels();assert(next(Counts)==nil)
          InCombatLockdown=original;M:StyleActivePanels();assert(Counts.SetFont and Counts.SetFont>0)''')

if __name__=='__main__':unittest.main(verbosity=2)
