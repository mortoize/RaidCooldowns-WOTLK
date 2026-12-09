"""Provider behavior with native effects recorded in isolated Lua 5.1."""
import os
from pathlib import Path
import unittest
import zipfile
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]
ADDON='Mortoizes_RaidCooldowns'
def source(name):
    archive=os.environ.get('WHISPER_TEST_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive)as z:return z.read(ADDON+'/'+name).decode('utf-8-sig')
    return (ROOT/'Source'/ADDON/name).read_text('utf-8-sig')
def runtime():
    v=LuaRuntime(unpack_returned_tuples=True)
    v.execute((ROOT/'Development/IntegrationFixtures/integration_whisper335.lua').read_text('utf-8'))
    v.execute((ROOT/'Development/IntegrationFixtures/integration_libstub.lua').read_text('utf-8'))
    v.execute(source('Libs/LibMortoizeWhisper-1.0/LibMortoizeWhisper-1.0.lua'))
    v.execute(source('WhisperProvider.lua'),ADDON,v.globals().A)
    v.execute("W=LibStub('LibMortoizeWhisper-1.0');W.settings.language='huHU';W.ready=true")
    return v
class WhisperInviteHelpTests(unittest.TestCase):
    def test_invite_help_preserves_password_audience_and_state(self):
        v=runtime();v.execute("MortoizesRaidCooldowns.db.raidManagement.invites.password='secret-word';MortoizesRaidCooldowns.autoInviteEnabled=true")
        lines=v.eval("table.concat(W:BuildHelp('invite',W:Context('Requester','huHU'),true),' ')")
        self.assertNotIn('secret-word',lines)
        v.execute('W.settings.publishInviteWord=true')
        self.assertIn('secret-word',v.eval("table.concat(W:BuildHelp('invite',W:Context('Requester','huHU'),true),' ')"))
        v.execute('MortoizesRaidCooldowns.autoInviteEnabled=false')
        self.assertNotIn('secret-word',v.eval("table.concat(W:BuildHelp('invite',W:Context('Requester','huHU'),true),' ')"))
        self.assertIn('Premade',v.eval("W:Catalogue('invite','huHU')"));self.assertEqual(0,v.eval('Invites or 0'))
    def test_unknown_invite_topic_and_reserved_word_fail_closed(self):
        v=runtime();v.execute('MortoizesRaidCooldowns.autoInviteEnabled=true')
        self.assertIn('téma',v.eval("W:Preview('invite nonsense','huHU')"))
        v.execute("MortoizesRaidCooldowns.db.raidManagement.invites.password='?grm';Event('CHAT_MSG_WHISPER','?grm','Requester');Drain()")
        self.assertEqual(0,v.eval('Invites or 0'));self.assertIn('foglalt',v.eval("W:Preview('invite','huHU')"))
if __name__=='__main__':unittest.main(verbosity=2)
