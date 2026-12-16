"""Changed kernel against frozen previous behavior, real Lua5.1/LuaJIT.
Host API fixtures are not a native WoW/FPS acceptance claim.
"""
from pathlib import Path
import importlib,os,unittest,zipfile,json
ROOT=Path(__file__).resolve().parents[1]
RUNTIME='Source/Mortoizes_RaidCooldowns/PaladinPlan.lua'
REFERENCE='Development/luajit_reference/PaladinPlan.lua'
def raw(old=False):
 if old:return (ROOT/REFERENCE).read_text(encoding='utf-8-sig')
 archive=os.environ.get('LUAJIT_KERNEL_ARCHIVE')
 if archive:
  mapping=json.loads((ROOT/'release-manifest.json').read_text(encoding='utf-8-sig'))['files']
  key=next(k for k,v in mapping.items()if v==RUNTIME)
  with zipfile.ZipFile(archive)as z:return z.read(key).decode('utf-8-sig')
 source=os.environ.get('REALMTOOLS_TEST_SOURCE')
 if source:return (Path(source)/RUNTIME.split('Source/Mortoizes_RealmTools/',1)[1]).read_text(encoding='utf-8-sig')
 return (ROOT/RUNTIME).read_text(encoding='utf-8-sig')
def vm(engine,mode='native'):
 v=importlib.import_module('lupa.'+engine).LuaRuntime(unpack_returned_tuples=True)
 if mode=='missing':v.execute('jit=nil;require=nil')
 if mode=='denied':v.execute('require=function()error("module denied")end')
 v.execute(r"""
 function Up(fn,key)for i=1,100 do local n,x=debug.getupvalue(fn,i);if not n then break end;if n==key then return x end end;error('Missing boundary '..key)end
 function Sorted(t)local k={};for x in pairs(t)do k[#k+1]=x end
  table.sort(k,function(a,b)if type(a)==type(b)and(type(a)=='number'or type(a)=='string')then return a<b end;return type(a)..tostring(a)<type(b)..tostring(b)end);return k end
 function Canon(t)if type(t)~='table'then return type(t)..':'..tostring(t)end
  local out={};for _,k in ipairs(Sorted(t))do out[#out+1]=Canon(k)..'='..Canon(t[k])end;return '{'..table.concat(out,';')..'}'end
 """)
 return v


BOOT=r"""MortoizesRaidCooldowns={}
function MortoizesRaidCooldowns:Copy(t)local out={};for k,v in pairs(t)do out[k]=v end;return out end
function MortoizesRaidCooldowns:PaladinContext()end
function MortoizesRaidCooldowns:PaladinEffectValue(b,c)return c.rank end
"""
def game(engine,old=False,mode='native'):
 v=vm(engine,mode);v.execute(BOOT);v.execute(raw(old));return v
class KernelTests(unittest.TestCase):
 def test_exact_assignments_for_forced_sanctuary_priority_quality_and_ties(self):
  for engine in ('lua51','luajit21'):
   outputs=[]
   for old in (True,False):
    v=game(engine,old);outputs.append(v.execute("""local M=MortoizesRaidCooldowns;local out={}
     for size=0,8 do for seed=1,16 do
      local providers={}
      for i=1,size do local p={name='Paladin'..i,enabled=i%5~=0,bless={},greater={},addonPriority=i%3}
       for b=1,4 do if(i+b+seed)%3~=0 then p.bless[b]={rank=(i*b+seed)%7+1};p.greater[b]=(i+b)%2==0 end end
       providers[i]=p
      end
      for _,wanted in ipairs({{4,3,2,1},{3,1,4},{2,3,4,1},{}})do
       for _,tank in ipairs({'Paladin1','none'})do
        out[#out+1]=Canon(M:MatchBlessings(providers,wanted,tank,{Paladin2=3}))
       end
      end
     end end
     return table.concat(out,'\\n')"""))
   self.assertEqual(*outputs)
 def test_custom_copy_hooks_keep_original_calls(self):
  for engine in ('lua51','luajit21'):
   outputs=[]
   for old in (True,False):
    v=game(engine,old);outputs.append(v.execute("""local M=MortoizesRaidCooldowns;local base=M.Copy;local n=0
     M.Copy=function(self,t)n=n+1;return base(self,t)end
     local providers={};for i=1,6 do providers[i]={name='P'..i,enabled=true,bless={[1]={rank=1},[2]={rank=1},[3]={rank=1},[4]={rank=1}}}end
     return Canon(M:MatchBlessings(providers,{4,3,2,1},'none'))..':'..n"""))
   self.assertEqual(*outputs)
if __name__=='__main__':unittest.main(verbosity=2)
