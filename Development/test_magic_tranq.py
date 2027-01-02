"""Mage plans and Enrage handling on both supported runtimes."""
import unittest
from wrath_helper_fixture import client

SETUP = """
M.db.enabled=true;M.db.automatic=true;M.raidSetup=nil;M.simulation=nil
M.rosterKind='raid';M.leaderGUID='L';M.selfGUID='L';M.active=nil
M.roster={}
for i,g in ipairs({'L','A','B','C','T'}) do
 M.roster[g]={name=g,class=i==1 and 'MAGE' or i==5 and 'WARRIOR' or 'HUNTER',unit=g,role=i==5 and 'TANK' or 'HEAL',online=true}
end
function UnitGUID(u)return M.roster[u] and u end
function M:ReadyBuffSnapshot(r)return {},true end
function M:IsCoordinator()return self.selfGUID==self.leaderGUID end
function M:InstanceMode()return 4 end
function M:ShowAlert(text) alert=text end
function M:MagicSend(msg) assert(#msg<=240);last=msg end
function M:PublishResult(t)result=t end
x='0xF130'..string.format('%06X',37698)..'000001';y=x:sub(1,-2)..'2'
function pull()
 M.active={boss='LichKing',mode=4,started=90,revision=1,coordinatorEpoch=7}
end
function apply(g) M:TranqEvent('SPELL_AURA_APPLIED',g,g,72143,nil,100) end
"""

class Plans(unittest.TestCase):
    def check_lua(self, code):
        for engine in ('lua51','luajit21'):
            with self.subTest(engine=engine):
                vm=client(engine)
                vm.run(SETUP)
                vm.run(code)

    def test_magic(self):
        self.check_lua("""
local c=M:MagicSettings('Deathbringer',4,true)
local p=M:MagicPlan('Deathbringer',4,100)
assert(p.T.owner=='L' and p.T.kind=='A')
c.raid='D';assert(M:MagicChoice(c,M.roster.T)=='-')
c.overrides['@T']='D';assert(M:MagicChoice(c,M.roster.T)=='D')
assert(M:MagicSettings('Deathbringer',1).raid=='A')
local function check(id,expires,kind,visible)
 return M:MagicStatus('T',M.roster.T,kind or 'D',100,{[id]={id=id,expires=expires}},visible~=false)
end
assert(check(43015,600)=='present' and check(43015,140)=='expiring')
assert(check(43017,600)=='conflict' and check(604,600)=='low')
assert(check(43015,600,'N')=='conflict' and check(43015,600,'D',false)=='unknown')
c.exclude.L=true;assert(not M:MagicPlan('Deathbringer',4,100).T.owner)
assert(M:MagicOptions().args.raid)
""")

    def test_fragments(self):
        self.check_lua("""
M.selfGUID='A';M.catalogBosses={Deathbringer={}}
local function part(i,s,g)return M:ReceiveMagic({'ZB','7','2','Deathbringer','4',i,'2',s},g,100)end
assert(not part('1','T,A,L;','B'))
assert(part('2','A,D,L;','L') and not M.magicPlan)
assert(part('1','T,A,L;','L') and M.magicPlan.T.owner=='L')
assert(not part('1','T,A,L;','L'))
""")

    def test_enrage(self):
        self.check_lua("""
pull()
M:TranqEvent('SPELL_AURA_APPLIED',x,x,72737,nil,99)
assert(not last)
M:TranqEvent('SPELL_CAST_START',x,x,72143,nil,99)
assert(last:find('|PRE|'))
apply(x);apply(y)
local s=M.tranqState
assert(s.open[x].primary=='A' and s.open[x].backup=='C' and s.open[y].primary=='B')
M:TranqEvent('SPELL_CAST_SUCCESS','A',x,19801,nil,100.1)
M:TranqEvent('SPELL_DISPEL','A',x,19801,12345,100.2)
assert(not result and s.open[x])
M:TranqEvent('SPELL_AURA_REMOVED',x,x,72143,nil,100.3)
M:TranqEvent('SPELL_DISPEL','A',x,19801,72143,100.4)
assert(result and result.primary=='A' and not s.open[x])
M:TranqEvent('SPELL_MISSED','B',y,19801,nil,100.5)
assert(s.open[y].primary=='C')
M:TranqEvent('UNIT_DIED',nil,y,nil,nil,101)
assert(not s.open[y] and M.active.tranq[2].reason=='CANCELLED')
""")

    def test_runtime_events(self):
        self.check_lua("""
function M:LiveCooldownContext()return true end
function M:AutoCombat()end
function M:RecordTransferDamage()end
function M:Observe()end
M.tasks={}
for _,f in ipairs({{'Gluth',15932,28371},{'Saviana',39747,78722},{'NorthrendBeasts',34797,67658}}) do
 pull();M.active.boss=f[1];result=nil
 local g='0xF130'..string.format('%06X',f[2])..'000001'
 local function log(e,src,id,extra)M:HandleCombatLogEvent(100,e,src,'actor',0,g,'boss',0,id,'spell',1,extra,'Enrage',1)end
 log('SPELL_AURA_APPLIED',g,19451,'BUFF');assert(not M.tranqState.open[g])
 log('SPELL_AURA_APPLIED',g,f[3],'BUFF');assert(M.tranqState.open[g])
 log('SPELL_DISPEL','A',19801,f[3]);assert(result and result.primary=='A')
end
""")

    def test_plan_lifecycle(self):
        self.check_lua("""
M.catalogBosses={Deathbringer={}}
function M:PersonalEncounter()return 'Deathbringer' end
function M:MagicReport()end
function InCombatLockdown()return false end
M:MagicTick(100)
assert(#M.magicJobs==5 and M.magicJobs[1].unit=='T')
local rows={};M:MagicPersonal(rows);assert(rows[1].cast==43017)
M:MagicSettings('Deathbringer',4,true).raid='-';M.magicSignature=nil
M:MagicTick(101)
assert(not next(M.magicPlan) and #M.magicJobs==0)
""")

    def test_fallback(self):
        self.check_lua("""
pull();apply(x)
local t=M.tranqState.open[x]
M:TranqTick(101.1);assert(t.primary=='A')
M.roster.A.dead=true;M:TranqTick(101.2)
assert(t.primary and t.primary~='A')
M.roster[t.primary].dead=true;M:TranqTick(101.3)
assert(t.gap and last:find('|GAP|'))
M:TranqTick(107);assert(not result and M.active.tranq[1].reason=='EXPIRED')
""")

if __name__ == '__main__':
    unittest.main()
