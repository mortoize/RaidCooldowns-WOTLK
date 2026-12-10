"""SavedVariables roundtrips across isolated original-client Lua 5.1 states."""
import argparse,json,tempfile,zipfile
from pathlib import Path
import party_clients as clients

def plain(value):
    if hasattr(value,'items'):return {k:plain(v) for k,v in value.items()}
    return value

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--archive',type=Path);args=parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='mrc-shared-') as tmp:
        if args.archive:
            with zipfile.ZipFile(args.archive) as z:z.extractall(tmp)
            clients.SRC=Path(tmp)/'Mortoizes_RaidCooldowns'
            clients.FILES=[s for s in (clients.SRC/'Mortoizes_RaidCooldowns.toc').read_text('utf-8-sig').splitlines() if s.endswith('.lua')]
        def boot(account,character):
            v=clients.client('Ember')
            def table(x):return v.table_from({k:table(y) for k,y in x.items()}) if isinstance(x,dict) else x
            v.globals().MortoizesRaidCooldownsAccountDB=table(account) if account is not None else None
            v.globals().saved=table(character)
            v.execute('assert(M:Init(saved));M.premadeDraft=nil')
            return v
        a={'raidManagement':{'premades':{'p1':{'id':'p1','name':'A','guild':'Realm:Guild','raid':'ICC','size':25,'slots':{},'tanks':2,'healers':5}},'selected':'p1','serial':4},'language':'huHU'}
        v=boot(None,a)
        v.execute('assert(M:ManagementSettings().premades.p1.name=="A");assert(not M.premadeSession and not M.autoInviteEnabled)')
        account=plain(v.globals().MortoizesRaidCooldownsAccountDB);a=plain(v.globals().saved)
        b={'raidManagement':{'premades':{'p1':{'id':'p1','name':'B','guild':'Other:Guild','raid':'ICC','size':10,'slots':{}}},'selected':'p1','serial':8},'language':'enUS'}
        v=boot(account,b)
        v.execute('''local d=M:ManagementSettings();assert(d.premades.p1.name=='A' and d.premades.p1_m2.name=='B' and d.selected=='p1_m2');assert(saved.raidManagement.premades.p1.name=='B');assert(d.serial==8)
        assert(M:LoadPremade('p1'));assert(M:PremadeDraft().name=='A');assert(not M:StartPremade());assert(not M.premadeSession)
        d.premades.p1.name='Edited';d.premades.p1_m2=nil
        local p=M:NewPremadePlan();p.name='New';assert(M:SavePremade());assert(d.premades[p.id].name=='New');saved.newPlan=p.id
        assert(saved.language=='enUS' and saved.raidManagement.premades.p1.name=='B')''')
        account=plain(v.globals().MortoizesRaidCooldownsAccountDB);b=plain(v.globals().saved)
        v=boot(account,a)
        v.execute("local d=M:ManagementSettings();assert(d.premades.p1.name=='Edited' and not d.premades.p1_m2);assert(saved.language=='huHU');assert(not M.premadeSession)")
        account=plain(v.globals().MortoizesRaidCooldownsAccountDB)
        v=boot(account,b)
        v.execute("assert(not M:ManagementSettings().premades.p1_m2);assert(M:LoadPremade(saved.newPlan));assert(M:PremadeDraft().name=='New')")
        # A third character with the same original plan must not overwrite edits.
        c={'raidManagement':{'premades':{'p1':{'id':'p1','name':'A','guild':'Realm:Guild','raid':'ICC','size':25,'slots':{},'tanks':2,'healers':5}},'selected':'p1'}}
        v=boot(account,c)
        v.execute("assert(M:ManagementSettings().premades.p1.name=='Edited');assert(M:ManagementSettings().premades[M:ManagementSettings().selected].name=='A')")
        # Reject a future account schema before touching either saved table.
        future={'schema':99,'premades':{'keep':{'name':'Keep'}}};v=clients.client('Ember')
        v.execute("MortoizesRaidCooldownsAccountDB={schema=99,premades={keep={name='Keep'}}};local char={};local ok=M:Init(char);assert(not ok and next(char)==nil and MortoizesRaidCooldownsAccountDB.schema==99)")
        v.execute("GetAddOnMetadata=function()return nil end;MortoizesRaidCooldownsAccountDB=nil;local char={};local ok,why=M:Init(char);assert(not ok and why:find('restart') and next(char)==nil and MortoizesRaidCooldownsAccountDB==nil)")
    print(json.dumps({'passed':True,'scenarios':7,'isolated_lua51_savedvariables_roundtrips':True,'archive':bool(args.archive),'live_client_tested':False}))

if __name__=='__main__':main()
