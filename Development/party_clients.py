"""Five original-client Lua states, each with its own player and party1..party4."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'Source/Mortoizes_RaidCooldowns'
DEV = ROOT / 'Development'
FILES = [f.replace('\\', '/') for f in (SRC / 'Mortoizes_RaidCooldowns.toc').read_text().splitlines() if f.endswith('.lua')]
MEMBERS = ['Aegis', 'Grace', 'Shade', 'Ember', 'Ash']

def metadata_fields(source=SRC, addon='Mortoizes_RaidCooldowns'):
    fields={}
    for row in (source/(addon+'.toc')).read_text('utf-8-sig').splitlines():
        if not row.startswith('##') or ':' not in row:continue
        field,value=row[2:].split(':',1);field=field.strip().lower()
        if field in ('title','notes','author','version') or field.startswith('x-'):fields[field]=value.strip()
    return fields

def client(name, joined=None, metadata=None, saved_character=None, saved_account=None, expect_initialized=True):
    v = LuaRuntime(unpack_returned_tuples=True)
    v.execute((DEV / 'mock335.lua').read_text(encoding='utf-8'))
    # Native API exposes display/custom metadata, never SavedVariables directives.
    v.globals().addonMetadata=v.table_from(metadata_fields(SRC) if metadata is None else {k.lower():x for k,x in metadata.items()})
    v.globals().documentationMetadata=v.table_from(metadata_fields(SRC.parent/'Mortoizes_RaidCooldowns_Documentation','Mortoizes_RaidCooldowns_Documentation'))
    v.execute('''metadataQueries={}
function GetAddOnMetadata(addon,field)
    metadataQueries[#metadataQueries+1]=field
    if tostring(addon):lower()=='mortoizes_raidcooldowns' then return addonMetadata[tostring(field):lower()] end
    if tostring(addon):lower()=='mortoizes_raidcooldowns_documentation' then return documentationMetadata[tostring(field):lower()] end
end''')
    def table(value):return v.table_from({k:table(x) for k,x in value.items()}) if isinstance(value,dict) else value
    if saved_character is not None:v.globals().MortoizesRaidCooldownsDB=table(saved_character)
    if saved_account is not None:v.globals().MortoizesRaidCooldownsAccountDB=table(saved_account)
    if joined is not None:
        v.globals().epoch = joined
    v.globals().localName = name
    v.execute('''
raidCount=0
names={"Aegis","Grace","Shade","Ember","Ash"}
classes={Aegis="PALADIN",Grace="PRIEST",Shade="ROGUE",Ember="MAGE",Ash="WARLOCK",Oak="DRUID"}
roles={Aegis="TANK",Grace="HEALER",Shade="DAMAGER",Ember="DAMAGER",Ash="DAMAGER",Oak="DAMAGER"}
function tokenName(u)
    if u=="player" then return localName end
    local n=tonumber(u:match("^party(%d+)$"))
    if n then for _,name in ipairs(names) do
        if name~=localName then n=n-1;if n==0 then return name end end
    end end
end
UnitName=tokenName
function UnitGUID(u) local name=tokenName(u);return name and "GUID_"..name end
function UnitClass(u) local class=classes[tokenName(u)];return class,class end
function GetNumPartyMembers() return #names-1 end
function GetPartyLeaderIndex()
    if localName=="Ember" then return 0 end
    for i=1,4 do if tokenName("party"..i)=="Ember" then return i end end
end
function UnitGroupRolesAssigned(u)
    local r=roles[tokenName(u)];return r=="TANK",r=="HEALER",r=="DAMAGER"
end
function GetInstanceInfo() return "The Forge of Souls","party",2 end
local spells={PALADIN={20911,25899,20217,25898,19742,25894,19740,25782,465,64205},WARLOCK={47884}}
function GetSpellName(i) local id=(spells[classes[localName]] or {})[i];if id then return GetSpellInfo(id) end end
function UnitBuff() end
function UnitIsVisible() return true end
function UnitFactionGroup() return "Alliance" end
''')
    for f in FILES:
        v.execute((SRC / f).read_text(encoding='utf-8'))
    loaded = []
    def load_addon(addon):
        if addon in loaded:
            return True
        folder = SRC.parent / addon
        toc = (folder / (addon + '.toc')).read_text(encoding='utf-8').splitlines()
        assert '## LoadOnDemand: 1' in toc and '## Dependencies: Mortoizes_RaidCooldowns' in toc
        private = v.table()
        run_chunk = v.eval('function(code,addon,private) return assert(loadstring(code))(addon,private) end')
        for file in toc:
            if file.endswith('.lua'):
                run_chunk((folder / file.replace('\\', '/')).read_text(encoding='utf-8'), addon, private)
        loaded.append(addon)
        v.globals().event('ADDON_LOADED', addon)
        return True
    v.globals().LoadAddOn = load_addon
    v.execute('''
M=MortoizesRaidCooldowns
function event(...) M.frame.scripts.OnEvent(M.frame,...) end
event("ADDON_LOADED","Mortoizes_RaidCooldowns")
if M.db then M.db.commandPanel.party=true;M.db.commandPanel.enabled=true end
function tick() now=now+0.2;M.frame.scripts.OnUpdate(M.frame,0.2) end
function visibleBlessing(class)
    for _,button in ipairs(M.buffFrame.buttons) do
        if button:IsShown() and button.entry and button.entry.key=="pp:"..class then return button:GetAttribute("spell") end
    end
end
''')
    if expect_initialized:
        assert 'Mortoizes_RaidCooldowns_ForgeofSouls' in loaded, loaded
        assert set(loaded) <= {'Mortoizes_RaidCooldowns_ForgeofSouls','Mortoizes_RaidCooldowns_Documentation'}, loaded
    return v



class Group:
    def __init__(self, names):
        self.clients = {name: client(name) for name in names}
        self.packets = []
        self.drop = None

    def step(self, count=1):
        for _ in range(count):
            for vm in self.clients.values():
                vm.globals().tick()
            for name, vm in self.clients.items():
                packets = list(vm.globals().wire.values())
                vm.execute("wire={}")
                for packet in packets:
                    prefix, message, channel = [packet[i] for i in (1, 2, 3)]
                    assert prefix in {"MRCcfg1", "MRC1", "MRCParty", "PLPWR", "MRCvis1", "MRCroles", "MRCtools"}
                    assert len(message.encode()) <= 254
                    self.packets.append((name, prefix, message, channel))
                    for other, receiver in self.clients.items():
                        if self.drop and self.drop(name, other, prefix, message):
                            continue
                        receiver.globals().event("CHAT_MSG_ADDON", prefix, message, channel, name)

    def until(self, predicate, limit=1200):
        for _ in range(limit):
            if predicate():
                return
            self.step()
        raise AssertionError("State did not converge: "+str(self.packets[-5:]))

    def everyone(self, expr):
        return all(vm.eval(expr) for vm in self.clients.values())

    def enter_raid(self):
        for vm in self.clients.values():
            vm.execute("""
local party=tokenName
tokenName=function(u) local i=u:match("^raid(%d+)$");return i and names[tonumber(i)] or party(u) end
UnitName=tokenName
raidCount=#names
ranks={Ember=2,Shade=1}
GetRaidRosterInfo=function(i) return names[i],ranks[names[i]] or 0,1 end
GetInstanceInfo=function() return "Onyxia's Lair","raid",1,nil,nil,nil,nil,249 end
event("RAID_ROSTER_UPDATE")
event("ZONE_CHANGED_NEW_AREA")
""")
