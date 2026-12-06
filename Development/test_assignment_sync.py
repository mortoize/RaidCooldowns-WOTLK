"""Two independent Lua 5.1 clients, serialized addon messages through Receive."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]
SRC=ROOT/'Source/Mortoizes_RaidCooldowns'
files=[x for x in (SRC/'Mortoizes_RaidCooldowns.toc').read_text().splitlines() if x.endswith('.lua')]
def client(follower=False):
    v=LuaRuntime(unpack_returned_tuples=True)
    v.execute((ROOT/'Development/mock335.lua').read_text(encoding='utf-8'))
    for f in files:v.execute((SRC/f.replace('\\','/')).read_text(encoding='utf-8'))
    v.execute("""M=MortoizesRaidCooldowns;M.frame.scripts.OnEvent(M.frame,'ADDON_LOADED','Mortoizes_RaidCooldowns')
    for _,g in ipairs({'A','B'}) do for f,a in pairs(M.abilities) do if a.class=='PALADIN' then M:SetCapability(g,f,true,100,a.cd,100,'reported') end end end
    """)
    if follower:v.execute("M.selfGUID='B'")
    return v
leader,peer=client(),client(True)
checks=0
def check(vm,expr):
    global checks
    vm.execute('assert('+expr+')');checks+=1
def snapshot():
    check(leader,'M:BuildPolicySnapshot()')
    return [leader.eval('M.policySending.messages')[i] for i in range(1,len(leader.eval('M.policySending.messages'))+1)]
clock=100
def receive(vm,msg,sender='Alpha'):
    global clock
    clock+=0.13
    return vm.eval('function(msg,sender,at) now=at;return M:Receive(msg,sender,at) end')(msg,sender,clock)
check(leader,"M:SetRaidBinding('Deathbringer','1','Alpha')")
check(leader,"M:SetRaidExcluded('Deathbringer','1','Beta',true)")
check(peer,"not M:SetRaidBinding('Deathbringer','1','Beta')")
leader.execute("M.db.assignmentView='self'")
msgs=snapshot()
assert any('|A|Beta,' in msg for msg in msgs);checks+=1
assert all(len(m.encode())<=240 for m in msgs);checks+=1
assert receive(peer,msgs[0]);checks+=1
check(peer,'M.remotePolicy==nil')
assert not receive(peer,msgs[-1]);checks+=1
for msg in msgs[1:]:assert receive(peer,msg),msg
checks+=1
check(peer,"M:RuleBinding('Deathbringer','1',4)=='Alpha' and M:RuleExclusions('Deathbringer','1',4).Beta")
check(peer,'next(M.db.raidBindings)==nil and next(M.db.raidExclusions)==nil')
# Different local capability observations must not change the shared displayed ordering.
peer.execute('M.caps={}')
check(peer,"M:BuildRaidAssignments('ICC')[4].rows[1].candidates[1].name=='Alpha'")
check(peer,"#M:BuildRaidAssignments('ICC')[4].rows[1].candidates==1")
ack=peer.eval('M.outbox[#M.outbox]')
assert receive(leader,ack,'Beta');checks+=1
check(leader,'M.policyAcks.B==M.policyRevision')
assert not receive(peer,msgs[0]);checks+=1
# A nonleader cannot supply policy snapshots, including syntactically valid ones.
check(peer,"not M:ReceivePolicy({'P','1794474000','1','999','0','ICC','4'},'T',now)")
# Sample modifications never touch real policy or outbound messages.
peer.execute('oldRemote=M.remotePolicy;oldOut=#M.outbox;M:LoadRaidSetup(25)')
check(peer,"M:SetRaidExcluded('Deathbringer','1','HolyPaladin01',true)")
check(peer,'M.remotePolicy==oldRemote and #M.outbox==oldOut and next(M.db.raidExclusions)==nil')
check(peer,"not M:SetRaidBinding('Deathbringer','1','HolyPaladin01')")
peer.execute('M.raidSetup=nil')
# Empty reset replaces prior policy atomically; stale settings do not linger.
check(leader,"M:SetRaidExcluded('Deathbringer','1','Beta',false) and M:SetRaidBinding('Deathbringer','1','')")
for msg in snapshot():assert receive(peer,msg),msg
check(peer,"M:RuleBinding('Deathbringer','1',4)=='' and not M:RuleExclusions('Deathbringer','1',4).Beta")
# Exclusion clears a conflicting explicit primary and persists across saved settings.
check(leader,"M:SetRaidBinding('Deathbringer','1','Alpha') and M:SetRaidExcluded('Deathbringer','1','Alpha',true)")
check(leader,"M:RuleBinding('Deathbringer','1',4)==''")
# Live allocator cannot pick excluded players as primary OR backup, even fallback.
leader.execute("""now=100
local rule;for _,r in ipairs(M.catalogBosses.Festergut.rules) do if r.families[1]=='DG' then rule=r;break end end
assert(rule);testRule=rule
M:SetRaidExcluded('Festergut',rule.id,'Alpha',true)
M:BeginAutomatic('Festergut',4,100,epoch)
testTask=M:NewAutoTask(rule,101,'raid',100)
""")
check(leader,"testTask.primary=='B' and testTask.backup==nil")
check(leader,"not M:SetRaidExcluded('Festergut',testRule.id,'Beta',true)")
leader.execute("""M:EndPull('TEST',100);M:SetRaidExcluded('Festergut',testRule.id,'Beta',true)
M:BeginAutomatic('Festergut',4,100,epoch);testTask=M:NewAutoTask(testRule,101,'raid',100)""")
check(leader,'testTask.primary==nil and testTask.backup==nil')
# Leader change drops the old remote state, without overwriting personal settings.
peer.execute('leaderIndex=3;M:UpdateRoster()')
check(peer,'M.remotePolicy==nil and M.policyIncoming==nil')
# Timeout and malformed protocol cannot install partial data.
peer.execute('leaderIndex=1;M:UpdateRoster();M.selfGUID="B"')
assert receive(peer,msgs[0]);checks+=1
clock+=181
assert not receive(peer,msgs[1]);checks+=1
check(peer,'M.remotePolicy==nil')
# Exercise paced automatic transport, not just direct packet replay.
liveLeader,livePeer=client(),client(True)
liveLeader.execute("M:SetRaidExcluded('Deathbringer','1','Beta',true)")
positions=[0,0]
acknowledged=False
for step in range(260):
    at=100+step*0.13
    for index,vm in enumerate((liveLeader,livePeer)):
        vm.execute(f"now={at};M:UpdatePolicySync(now);M:Flush(now)")
        wire=vm.eval('wire')
        for i in range(positions[index]+1,len(wire)+1):
            packet=wire[i]
            other=livePeer if index==0 else liveLeader
            other.eval('function(msg,sender,at) now=at;M:Receive(msg,sender,at) end')(packet[2],'Alpha' if index==0 else 'Beta',at)
        positions[index]=len(wire)
    acknowledged=acknowledged or bool(liveLeader.eval('M.policyAcks and M.policyAcks.B==M.policyRevision'))
check(livePeer,"M.remotePolicy and M:RuleExclusions('Deathbringer','1',4).Beta")
assert acknowledged;checks+=1
check(livePeer,'#nativeWarnings==0 and #nativeTimers==0 and #M.history==0')
liveLeader.execute('M:LoadRaidSetup(10)')
check(liveLeader,'not M:BuildPolicySnapshot()')
# New per-task order and active state travel in the same atomic snapshot.
leader,peer=client(),client(True)
clock=100
check(leader,"M:SetRaidOrderSlot('Festergut','1',1,'Beta')")
check(leader,"M:SetRaidActive('Deathbringer','1',false)")
for msg in snapshot():assert receive(peer,msg),msg
check(peer,"M:RuleSetting('raidOrders','Festergut','1',4)[1]=='Beta'")
check(peer,"M:RuleSetting('raidDisabled','Deathbringer','1',4) and not M:RuleEnabled(M.catalogBosses.Deathbringer.rules[1],4)")
check(peer,"M:BuildRaidAssignments('ICC')[5].rows[1].candidates[1].name=='Beta'")
check(peer,'next(M.db.raidOrders)==nil and next(M.db.raidDisabled)==nil')
check(leader,"M:ResetRaidOrder('Festergut','1') and M:SetRaidActive('Deathbringer','1',true)")
for msg in snapshot():assert receive(peer,msg),msg
check(peer,"not M:RuleSetting('raidOrders','Festergut','1',4) and not M:RuleSetting('raidDisabled','Deathbringer','1',4)")
check(leader,"M:SetRuleSetting('raidThresholds','RaidSupport','2',40)")
check(leader,"M:SetRuleSetting('raidTargets','RaidSupport','2','Beta')")
for msg in snapshot():assert receive(peer,msg),msg
check(peer,"M:RuleSetting('raidThresholds','RaidSupport','2',4)==40 and M:RuleSetting('raidTargets','RaidSupport','2',4)=='Beta'")
check(peer,"M.remotePolicy.overview.RaidSupport and next(M.db.raidThresholds)==nil and next(M.db.raidTargets)==nil")
print('Two-client assignment policy / exclusion checks:',checks)
