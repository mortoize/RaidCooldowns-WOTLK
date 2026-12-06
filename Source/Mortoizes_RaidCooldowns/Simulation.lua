local M=MortoizesRaidCooldowns
-- A sample roster only. No simulation clock, model pull, events or observations.
M.sampleSizes={5,10,25}
function M:DefaultSampleSize()
    if self.raidSetup then return self.raidSetup.size end
    return self.rosterKind=="party" and 5 or 25
end
function M:GroupRosterLabel()
    if self.raidSetup then
        if self.raidSetup.size==5 then return self:Text("SAMPLE PARTY","MINTAPARTY") end
        return self:Text("SAMPLE RAID","MINTARAID")
    end
    if GetNumRaidMembers()>0 then return "RAID" end
    if GetNumPartyMembers and GetNumPartyMembers()>0 then return "PARTY" end
    return "SOLO"
end
function M:SupportedSampleSize(size)
    for _,n in ipairs(self.sampleSizes) do if n==size then return true end end
    return false
end
function M:LoadRaidSetup(size,tanks,variant)
    if not self:SupportedSampleSize(size) or self.active or InCombatLockdown() then return false end
    tanks=tanks or "PALABDK";variant=variant or "MAIN"
    local list={
        {"Tank01","PALADIN","TANK","PROT"},{"Tank02","DEATHKNIGHT","TANK","BLOOD"},
        {"HolyPaladin01","PALADIN","HEAL","HOLY"},{"RetPaladin01","PALADIN","DPS","RET"},
        {"DiscPriest01","PRIEST","HEAL","DISC"},{"BalanceDruid01","DRUID","DPS","BALANCE"},
        {"Shaman01","SHAMAN","HEAL","RESTO"},{"Mage01","MAGE","DPS","FIRE"},{"Hunter01","HUNTER","DPS","MM"},{"ShadowPriest01","PRIEST","DPS","SHADOW"}}
    -- Guild's final ICC10/25 Warmane composition (ICC10 comp Warmane-en).
    if size==10 then list[5]={"CombatRogue01","ROGUE","DPS","COMBAT"};list[8]={"DemonologyWarlock01","WARLOCK","DPS","DEMO"} end
    if size==25 then
        for _,r in ipairs({
            {"HolyPaladin02","PALADIN","HEAL","HOLY"},{"RetPaladin02","PALADIN","DPS","RET"},
            {"AfflictionWarlock01","WARLOCK","DPS","AFFLI"},{"CombatRogue01","ROGUE","DPS","COMBAT"},
            {"RetPaladin03","PALADIN","DPS","RET"},{"FireMage02","MAGE","DPS","FIRE"},
            {"Hunter02","HUNTER","DPS","MM"},{"BalanceDruid02","DRUID","DPS","BALANCE"},
            {"DemonologyWarlock01","WARLOCK","DPS","DEMO"},{"FuryWarrior02","WARRIOR","DPS","FURY"},
            {"CombatRogue02","ROGUE","DPS","COMBAT"},{"FuryWarrior01","WARRIOR","DPS","FURY"},
            {"UnholyDK01","DEATHKNIGHT","DPS","UNHOLY"},{"ShadowPriest02","PRIEST","DPS","SHADOW"},
            {"FeralDruid01","DRUID","DPS","FERAL"}}) do list[#list+1]=r end
    end
    if tanks=="WARRFROST" then tanks="WARRBDK" elseif tanks=="BEARUNHOLY" then tanks="BEARBDK" end
    if tanks=="WARRBDK" then list[1]={"WarriorTank01","WARRIOR","TANK","PROT"}
    elseif tanks=="BEARBDK" then list[1]={"BearTank01","DRUID","TANK","FERAL"} end
    if size==5 then
        list={list[1],list[3],{"CombatRogue01","ROGUE","DPS","COMBAT"},list[8],list[9]}
    end
    if variant=="SUPPORT" then
        if size==5 then list[2]={"DiscPriest01","PRIEST","HEAL","DISC"};list[4]={"DemonologyWarlock01","WARLOCK","DPS","DEMO"}
        elseif size==10 then list[3]={"DiscPriest01","PRIEST","HEAL","DISC"};list[4]={"FuryWarrior01","WARRIOR","DPS","FURY"};list[8]={"HolyPriest01","PRIEST","HEAL","HOLY"}
        else list[11]={"HolyPriest01","PRIEST","HEAL","HOLY"} end
    end
    local s={tankPreset=tanks,variant=variant,size=size,mode=size==25 and 2 or 1,roster={},caps={},bindings={}}
    local zone=self.viewRaid or self.dungeonZone
    if size==5 and zone and self.dungeonModules[zone] then s.mode=zone==self.dungeonZone and self.dungeonDifficulty or 2 end
    local healerIndex=0;local sampleMana={100,69,29,70,30,85}
    for i,r in ipairs(list) do
        local guid="SAMPLE"..i;s.roster[guid]={name=r[1],class=r[2],role=r[3],spec=r[4],mainTank=i==1,subgroup=math.ceil(i/5),online=true,dead=false};s.caps[guid]={}
        if r[3]=="HEAL"then healerIndex=healerIndex+1;s.roster[guid].sampleMana=sampleMana[(healerIndex-1)%#sampleMana+1]end
        for f,a in pairs(self.abilities) do if a.class==r[2] then
            local has=((f~="HYST" and f~="MOB") or r[4]=="BLOOD") and (f~="PS" or r[4]=="DISC") and (f~="GS" or r[4]=="HOLY") and (f~="DISP" or r[4]=="SHADOW") and (f~="AM" or r[3]=="HEAL") and (f~="ES" and f~="MT" or r[3]=="HEAL")
            if a.personal then
                has=r[3]=="TANK" and (f~="SELF_BS" or r[4]=="UNHOLY") and (f~="SELF_UA" or r[4]=="FROST") and (f~="SELF_VB" and f~="SELF_RT" or r[4]=="BLOOD")
            end
            s.caps[guid][f]={known=has,ready=0,cd=a.cd,stamp=GetTime(),source="sample"}
        end end
    end
    -- Preserve the agreed groups, including healer / Mana Tide placement.
    local ordered=size==10 and {1,2,4,5,10,3,7,9,6,8} or {1,2,4,25,10,12,15,22,20,14,21,23,9,17,24,3,11,5,7,6,18,19,8,16,13}
    if variant=="SUPPORT" and size==10 then ordered={1,2,4,5,9,3,7,8,6,10} end
    if size==5 then ordered={1,2,3,4,5} end
    for position,index in ipairs(ordered) do s.roster["SAMPLE"..index].subgroup=math.ceil(position/5) end
    self.raidSetup=s;self.commandPreview=true;self.ppSelectedPlayer=nil;self.planViewDirty=true;self.ppViewDirty=true;self:Dirty();self:InstallOptions();self:RefreshUI(true);self:UpdateCommandPanel();if self.UpdatePersonalActions then self:UpdatePersonalActions() end;return true
end
function M:RaidSetupRosterText()
    local roster=self:SetupData();local lines={}
    for _,r in pairs(roster) do lines[#lines+1]=r.name.." — "..r.class.." / "..(r.spec or r.role or "?") end
    table.sort(lines);return table.concat(lines,"\n")
end
