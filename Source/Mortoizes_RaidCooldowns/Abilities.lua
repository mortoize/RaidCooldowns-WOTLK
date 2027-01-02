local M=MortoizesRaidCooldowns
-- Reference constants; actual self cooldown is read through the original client API.
M.abilities={
 HOH={class="PRIEST",cast=64901,casts={64901},auras={64904},cd=360,duration=8,responseWindow=4,selfOnly=true,mana=true,manaChannel=true},
 SF={class="PRIEST",cast=34433,casts={34433},auras={},cd=300,duration=15,responseWindow=4,selfOnly=true,mana=true,manaEnemy=true},
 PLEA={class="PALADIN",cast=54428,casts={54428},auras={54428},cd=60,duration=15,responseWindow=4,selfOnly=true,mana=true},
 TORRENT={class="RACIAL",classes={PALADIN=true,PRIEST=true},cast=28730,casts={28730},auras={},cd=120,duration=1,responseWindow=4,selfOnly=true,mana=true,confirmedOnly=true},
 HW={class="PALADIN",cast=48817,casts={2812,10318,27139,48816,48817},auras={},cd=30,duration=3,manualOnly=true},
 REBIRTH={class="DRUID",cast=48477,casts={20484,20739,20742,20747,20748,26994,48477},auras={},cd=600,duration=0,responseWindow=8,resurrect=true},
 SOULSTONE={class="WARLOCK",cast=47884,learn={693,20752,20755,20756,20757,27238,47884},casts={20707,20762,20763,20764,20765,27239,47883},auras={20707,20762,20763,20764,20765,27239,47883},cd=900,duration=900,item=36895,prepareRes=true},
 ANKH={class="SHAMAN",cast=20608,casts={20608,21169},auras={},cd=1800,duration=0,selfRes=true},
 MOB={class="DEATHKNIGHT",cast=49005,casts={49005},auras={49005},cd=180,duration=20,enemyTarget=true,applyOnly=true},
 COMMANDSHOUT={class="WARRIOR",cast=47440,casts={469,47439,47440},auras={469,47439,47440},cd=1,duration=120,raid=true},
 HYST={class="DEATHKNIGHT",cast=49016,casts={49016},auras={49016},cd=180,duration=30,transfer=true,allowSelf=true,applyOnly=true},
 MD={class="HUNTER",cast=34477,casts={34477},auras={35079},cd=30,duration=4,transfer=true},
 TOT={class="ROGUE",cast=57934,casts={57934},auras={57933},cd=30,duration=6,transfer=true},
 MANASPRING={class="SHAMAN",cast=58774,casts={5675,10495,10496,10497,25570,58771,58773,58774},auras={58777},cd=1,duration=300},
 BATTLESHOUT={class="WARRIOR",cast=47436,casts={6673,5242,6192,11549,11550,11551,25289,2048,47436},auras={47436},cd=1,duration=120},
 FW={class="PRIEST",cast=6346,casts={6346},auras={6346},cd=180,duration=180,applyOnly=true,selfOnly=true},
 TREMOR={class="SHAMAN",cast=8143,casts={8143},auras={},cd=1,duration=120,partyOnly=true,selfOnly=true},
 ES={class="SHAMAN",cast=49284,casts={974,32593,32594,49283,49284},auras={974,32593,32594,49283,49284},cd=1,duration=600,applyOnly=true},
 INN={class="DRUID",cast=29166,casts={29166},auras={29166},cd=180,duration=10,mana=true},
 MT={class="SHAMAN",cast=16190,casts={16190},auras={},cd=300,duration=12,partyOnly=true,mana=true},
 LOH={class="PALADIN",cast=48788,casts={633,2800,10310,27154,48788},auras={},cd=1200,duration=0,responseWindow=5,healOnly=true},
 DISP={class="PRIEST",cast=47585,casts={47585},auras={47585},cd=120,duration=6},
 AM={class="PALADIN",cast=31821,casts={31821},auras={31821},cd=120,duration=6},
 DG={class="PALADIN",cast=64205,casts={64205},auras={70940},cd=120,duration=6,raid=true,talent=53530},
 DSAC={class="PALADIN",cast=64205,casts={64205},auras={64205},cd=120,duration=10,raid=false},
 HOF={class="PALADIN",cast=1044,casts={1044},auras={1044},cd=25,duration=6},
 HOP={class="PALADIN",cast=10278,casts={1022,5599,10278},auras={1022,5599,10278},cd=300,duration=10,lockout=25771},
 HOSAC={class="PALADIN",cast=6940,casts={6940},auras={6940},cd=120,duration=12},
 PS={class="PRIEST",cast=33206,casts={33206},auras={33206},cd=180,duration=8},
 GS={class="PRIEST",cast=47788,casts={47788},auras={47788},cd=180,duration=10},
 HERO={class="SHAMAN",cast=32182,casts={32182,2825},auras={32182,2825},cd=300,duration=40,raid=true,lockout=57723},
}
M.castFamilies={};M.auraFamilies={};M.lockoutSpells={[25771]=120,[57723]=600,[57724]=600}
for family,a in pairs(M.abilities) do
    for _,id in ipairs(a.casts) do M.castFamilies[id]=M.castFamilies[id] or {};table.insert(M.castFamilies[id],family) end
    for _,id in ipairs(a.auras) do M.auraFamilies[id]=M.auraFamilies[id] or {};table.insert(M.auraFamilies[id],family) end
end
local utilityNames={AMPLIFY="Amplify Magic",DAMPEN="Dampen Magic",TRANQ="Tranquilizing Shot"}
function M:FamilyName(family) if utilityNames[family] then return utilityNames[family] end;if family=="DG" then return "Divine Sacrifice / Divine Guardian" end;local a=self.abilities[family];if not a then return family end;if self.WrathSpellName then return self:WrathSpellName(a.auras[1]or a.cast)or family end;return GetSpellInfo and GetSpellInfo(a.auras[1]or a.cast)or family end
function M:AbilityClassAllowed(a,class)
    return a and (a.class==class or a.classes and a.classes[class]) or false
end
function M:TalentRank(id)
    local wanted=GetSpellInfo(id);if not wanted then return nil end
    for tab=1,3 do for i=1,GetNumTalents(tab) do local name,_,_,_,rank=GetTalentInfo(tab,i);if name==wanted then return rank end end end
    return 0
end
function M:OwnCapabilities(now,localRead)
    local live=localRead or not self.LiveCooldownContext or self:LiveCooldownContext()
    local guid=UnitGUID("player");local _,class=UnitClass("player")
    if localRead=="cached" and self.ownDefinitions and self.ownDefinitionClass==class then
        for family,d in pairs(self.ownDefinitions) do
            local start,duration,enabled=0,0,1;local has=d.has
            if d.spell then start,duration,enabled=GetSpellCooldown(d.spell) end
            if family=="SOULSTONE" then if GetItemCount and GetItemCount(36895)>0 and GetItemCooldown then start,duration,enabled=GetItemCooldown(36895) else enabled=0 end end
            local ready=now
            if enabled==0 then ready=now+d.cd elseif start and duration and duration>1.6 then ready=start+duration end
            if self:SetCapability(guid,family,has,ready,d.cd,now,"self") then self.caps[guid][family].unusable=enabled==0 end
        end
        return
    end
    self.ownDefinitions={};self.ownDefinitionClass=class
    local known,ranks={},{};local i=1
    while true do
        local name,rank=GetSpellName(i,BOOKTYPE_SPELL or "spell");if not name then break end
        known[name]=true;ranks[name]=math.max(ranks[name] or 0,tonumber(type(rank)=="string" and rank:match("%d+")) or 1);i=i+1
    end
    self.ownKnownSpells=known;self.ownSpellRanks=ranks
    for family,a in pairs(self.abilities) do
        if self:AbilityClassAllowed(a,class) then
            local spell;for _,id in ipairs(a.learn or a.casts) do local n=GetSpellInfo(id);if n and known[n] then spell=n end end
            local has=spell~=nil
            if family=="DG" then has=has and (self:TalentRank(53530) or 0)==2 end
            local cd=a.cd
            if family=="SF" then cd=300-60*(self:TalentRank(15274) or 0) end
            if family=="HOH" then self.abilities.HOH.duration=8 end
            if family=="HOH" and GetGlyphSocketInfo then for socket=1,6 do local enabled,_,glyph=GetGlyphSocketInfo(socket);if enabled and glyph==63246 then self.abilities.HOH.duration=10 end end end
            if family=="HW" then
                if GetGlyphSocketInfo then for socket=1,6 do local enabled,_,glyph=GetGlyphSocketInfo(socket);if enabled and glyph==56420 then cd=cd-15 end end end
                local rank=self:TalentRank(31825) or 0;cd=cd*(1-(rank==2 and 0.33 or rank==1 and 0.17 or 0))
            end
            if family=="HOP" then cd=300-60*(self:TalentRank(20175) or 0) end
            if family=="TOT" then cd=30-5*(self:TalentRank(58414) or 0) end
            if family=="PS" then cd=180*(1-0.1*(self:TalentRank(47508) or 0)) end
            if family=="LOH" then
                cd=1200-120*(self:TalentRank(20234) or 0)
                if GetGlyphSocketInfo then for socket=1,6 do local enabled,_,glyph=GetGlyphSocketInfo(socket);if enabled and glyph==57955 then cd=cd-300 end end end
            end
            self.ownDefinitions[family]={spell=spell,has=has,cd=cd}
            local start,duration,enabled=0,0,1
            if spell and live then start,duration,enabled=GetSpellCooldown(spell) end
            if family=="SOULSTONE" and live then
                if GetItemCount and GetItemCount(36895)>0 and GetItemCooldown then start,duration,enabled=GetItemCooldown(36895) else enabled=0 end
            end
            if family=="ANKH" then cd=1800-420*(self:TalentRank(16184) or 0) end
            self.ownDefinitions[family].cd=cd
            local ready=now
            if enabled==0 then ready=now+cd elseif start and duration and duration>1.6 then ready=start+duration end
            if self:SetCapability(guid,family,has,ready,cd,now,live and "self" or "catalog") then self.caps[guid][family].unusable=enabled==0 end
        end
    end
end
