"""Portable actual-TOC MRC CLEU consumers; no external addon fixture or client access."""
from pathlib import Path
from policy_work_fixture import VM

HERE=Path(__file__).resolve().parent
HOST=r'''
strmatch=string.match
Wrath={getterCalls=0,mode='absent',packet=nil,calls={},context=false}
function WPack(...)return {n=select('#',...),...}end
function WCopy(x)if type(x)~='table'then return x end;local o={};for k,v in pairs(x)do o[k]=WCopy(v)end;return o end
function WCanon(x)
 if type(x)~='table'then return type(x)..':'..tostring(x)end
 local rows={};for k,v in pairs(x)do rows[#rows+1]=WCanon(k)..'='..WCanon(v)end;table.sort(rows);return'{'..table.concat(rows,';')..'}'
end
function WNativeGet()
 Wrath.getterCalls=Wrath.getterCalls+1
 assert(Wrath.context,'native getter escaped actual event callback')
 if Wrath.mode=='throw'then error('controlled native getter failure')end
 if Wrath.mode=='nil'then return nil end
 if Wrath.mode=='false'then return false end
 local p=Wrath.packet or{n=0};return unpack(p,1,p.n)
end
function WModern(p)
 return WPack(p[1],p[2],false,p[3],p[4],p[5],1,p[6],p[7],p[8],2,unpack(p,9,p.n))
end
function WConfigure(mode)
 Wrath.mode=mode;CombatLogGetCurrentEventInfo=nil;C_CombatLog=nil
 if mode=='native'or mode=='throw'or mode=='nil'or mode=='false'then CombatLogGetCurrentEventInfo=WNativeGet
 elseif mode=='namespace'then C_CombatLog={GetCurrentEventInfo=WNativeGet}
 elseif mode=='partial'then C_CombatLog={GetCurrentEventInfo=false};CombatLogGetCurrentEventInfo=false end
end
'''
SETUP=r'''
function WLegacy(kind,id,target)
 return WPack(now,kind,'A','Alpha',17,target or'T','Tank',18,id,'Spell'..tostring(id),2,'BUFF')
end
function WEmit(packet,native)
 Wrath.context=true;Wrath.packet=native or WModern(packet)
 local result=WPack(pcall(M.frame.scripts.OnEvent,M.frame,'COMBAT_LOG_EVENT_UNFILTERED',unpack(packet,1,packet.n)))
 Wrath.context=false
 assert(result[1],result[2]);return unpack(result,2,result.n)
end
function WTask(family)
 return{id='t',family=family or'PS',state='PLANNED',result='UNKNOWN',resultRevision=1,
 primary='A',target='Tank',due=100,lead=5,window=4,evidence={},coverage={}}
end
function WStart(count,family)
 M.simulation=nil;M.raidSetup=nil;M.db.enabled=true;M.db.automatic=true
 M.active={boss='Festergut',mode=4,started=90,revision=1,coordinatorEpoch=M.epoch}
 M.autoState={boss={rules={}},seen={}};M.tasks={};M.outbox={};wire={}
 for i=1,count or 1 do M.tasks[i]=WTask(family);M.tasks[i].id='t'..i end
end
function WObserveCall()
 local original=M.HandleCombat
 M.HandleCombat=function(self,...)
  Wrath.calls[#Wrath.calls+1]=WPack(...);return original(self,...)
 end
end
'''

def client(engine='lua51',mode='absent',prelude='',archive=None):
    vm=VM(engine=engine,archive=archive,prelude=HOST+prelude)
    vm.run(SETUP)
    vm.v.globals().Mode=mode
    vm.run('WConfigure(Mode)')
    return vm
