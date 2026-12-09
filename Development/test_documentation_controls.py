"""The actual TOC keeps functional diagnostics through manual/locale installation."""
from pathlib import Path
import unittest
from lupa.lua51 import LuaRuntime

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'Source/Mortoizes_RaidCooldowns'

def fixture():
    v=LuaRuntime(unpack_returned_tuples=True)
    v.execute((ROOT/'Development/mock335.lua').read_text('utf-8'))
    for name in (SOURCE/'Mortoizes_RaidCooldowns.toc').read_text('utf-8').splitlines():
        if name.endswith('.lua'):v.execute((SOURCE/name.replace('\\','/')).read_text('utf-8'))
    v.execute('''
      M=MortoizesRaidCooldowns;L=M.DocumentationLocale
      M.frame.scripts.OnEvent(M.frame,'ADDON_LOADED','Mortoizes_RaidCooldowns')
      root=ElvUI[1].Options.args.mortoizesRaidCooldowns
    ''')
    return v

class DocumentationControlsTests(unittest.TestCase):
    def test_manual_install_keeps_native_diagnostics_export_and_raid_rows(self):
        v=fixture()
        v.execute('''
          h=root.args.help.args;assert(h.installation and h.reading and h.diagnostics and h.history)
          assert(h.history.args.export.multiline and root.args.raid.args.external.args.rows.type=='description')
          M.ExportLatest=function()return 'REAL EXPORT'end
          assert(h.history.args.export.get()=='REAL EXPORT')
          assert(h.history.hidden());h.diagnostics.set(nil,true);assert(not h.history.hidden())
        ''')

    def test_repeated_install_and_language_change_retain_callbacks_and_manual(self):
        v=fixture()
        v.execute('''
          original=root.args.help.args.history
          guideState=L.guideState
          assert(L:InstallOptions()and root.args.help.args.history==original)
          assert(L:SetSelection('enUS'));assert(root.args.help.args.history==original)
          assert(L:SetSelection('huHU'));assert(root.args.help.args.history==original)
          assert(root.args.help.args.installation and L.guideState==guideState)
        ''')

    def test_options_rebuild_refreshes_functional_controls_without_duplicate_help(self):
        v=fixture()
        v.execute('''
          original=root.args.help.args.history
          M:InstallOptions();root=ElvUI[1].Options.args.mortoizesRaidCooldowns
          assert(root.args.help.args.history and root.args.help.args.history~=original)
          root.args.help.args.diagnostics.set(nil,true);assert(not root.args.help.args.history.hidden())
          local count=0;for key in pairs(root.args.help.args)do if key=='history'then count=count+1 end end
          assert(count==1 and root.args.help.args.installation)
        ''')

if __name__=='__main__':unittest.main(verbosity=2)
