"""Full original-WotLK TOC with controlled host and optional exact ZIP/source."""
import importlib,os,posixpath,zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from lupa.lua51 import LuaRuntime,LuaError
HERE=Path(__file__).resolve().parent
FIELDS=('raidBindings','raidExclusions','raidOrders','raidDisabled','raidTargets','raidTransferTargets','raidTricksTargets','raidPullTargets','raidManaTargets','raidThresholds','raidBurst','raidBurstDelay')


class VM:
    def __init__(self,follower=False,archive=None,override=None,engine='lua51',prelude=None):
        self.archive=archive or os.environ.get('MRC_TEST_ARCHIVE')
        self.override=Path(override or os.environ['MRC_POLICY_TEST_SOURCE']) if override or os.environ.get('MRC_POLICY_TEST_SOURCE') else None
        backend=importlib.import_module('lupa.'+engine)
        self.v=backend.LuaRuntime(unpack_returned_tuples=True)
        self.lua_error=backend.LuaError
        self.v.execute((HERE/'mock335.lua').read_text('utf-8-sig'))
        if prelude:self.v.execute(prelude)
        self.v.globals().ReadAddonSource=self.optional_source
        self.v.execute('''
          function LoadAddOn(addon)
            if mockLoadedAddons[addon]then return true end
            local body=ReadAddonSource(addon..'/Encounters.lua')
            if not body then return nil,'MISSING'end
            assert(loadstring(body,'@'..addon..'/Encounters.lua'))()
            mockLoadedAddons[addon]=true;return true
          end
        ''')
        toc=self.source('Mortoizes_RaidCooldowns/Mortoizes_RaidCooldowns.toc')
        for name in toc.splitlines():
            name=name.strip()
            if name and not name.startswith('#'):
                self.load('Mortoizes_RaidCooldowns/'+name.replace('\\','/'))
        self.run('''
          M=MortoizesRaidCooldowns;M.frame.scripts.OnEvent(M.frame,'ADDON_LOADED','Mortoizes_RaidCooldowns')
          for _,g in ipairs({'A','B'})do for f,a in pairs(M.abilities)do if a.class=='PALADIN'then M:SetCapability(g,f,true,100,a.cd,100,'reported')end end end
          wire={};M.outbox={}
          function SavePublished()
            OldRevision=M.policyRevision;OldSending=M.policySending;OldAcks=M.policyAcks;OldPlan=M.publishedDungeonPlan
            OldDirty=M.policyDirty;OldWire=#wire;OldOutbox=M.outbox
          end
          function AssertPublishedUnchanged()
            assert(M.policyRevision==OldRevision and rawequal(M.policySending,OldSending))
            assert(rawequal(M.policyAcks,OldAcks)and rawequal(M.publishedDungeonPlan,OldPlan))
            assert(M.policyDirty==OldDirty and #wire==OldWire and rawequal(M.outbox,OldOutbox))
          end
        ''')
        if follower:self.run("M.selfGUID='B'")

    def source(self,name):
        local=name.removeprefix('Mortoizes_RaidCooldowns/')
        if self.override and name.startswith('Mortoizes_RaidCooldowns/') and (self.override/local).is_file():
            return (self.override/local).read_text('utf-8-sig')
        if self.archive:
            with zipfile.ZipFile(self.archive)as z:return z.read(name).decode('utf-8-sig')
        return (HERE.parent/'Source'/name).read_text('utf-8-sig')

    def optional_source(self,name):
        try:return self.source(name)
        except (FileNotFoundError,KeyError):return None

    def load(self,name):
        if name.endswith('.lua'):
            self.v.execute(self.source(name))
        elif name.endswith('.xml'):
            for entry in ET.fromstring(self.source(name)).iter():
                if entry.tag.rsplit('}',1)[-1]in ('Script','Include')and entry.get('file'):
                    self.load(posixpath.normpath(posixpath.dirname(name)+'/'+entry.get('file').replace('\\','/')))
        else:raise ValueError('Unsupported TOC entry '+name)

    def run(self,body):
        try:return self.v.execute(body)
        except self.lua_error as e:
            if 'assertion failed!' in str(e):raise AssertionError(str(e))from e
            raise

    def limits(self):
        for name in FIELDS:self.v.globals()[name]=name
        self.v.globals().PolicyFields=self.v.table_from(FIELDS)
        self.run('''
          NativeCatalog=M.catalogBosses;NativeBuild=M.BuildRaidAssignments;NativeStore=M.PolicyStore
          Store={};for _,field in ipairs(PolicyFields)do Store[field]={}end
          M.catalogBosses={};M.PolicyStore=function()return Store end
          M.ViewedRaid=function()return {id='ICC'}end;M.SetupMode=function()return 4 end
          Rows={};M.BuildRaidAssignments=function()return {{boss={id='Deathbringer'},rows=Rows}}end
          function SetRecords(n)
            Rows={};for i=1,n do Rows[i]={rule={id=tostring(i)},candidates={}}end
          end
          function SetBytes(n,utf8)
            local revision=(M.policyRevision or 0)+1
            local prefix=table.concat({M.epoch,M.db.serial,revision},'|')
            local fixed='J|'..prefix..'|2|Deathbringer|4|1|A|'..',DG,1'
            local length=n-#fixed;assert(length>0)
            local name=utf8 and string.rep(string.char(195,161),math.floor(length/2))..string.rep('x',length%2)or string.rep('x',length)
            Rows={{rule={id='1'},candidates={{name=name,family='DG',confirmed=true,guid='A'}}}}
            ExpectedLongMessage='J|'..prefix..'|2|Deathbringer|4|1|A|'..name..',DG,1'
            assert(#ExpectedLongMessage==n)
          end
        ''')


def packets(vm):
    values=vm.v.globals().M.policySending.messages
    return [values[i]for i in range(1,len(values)+1)]


def receive(vm,message,sender='Alpha',now=101):
    return vm.v.eval('function(msg,sender,at)now=at;return M:Receive(msg,sender,at)end')(message,sender,now)
