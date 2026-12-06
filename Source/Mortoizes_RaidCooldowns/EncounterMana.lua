local M=MortoizesRaidCooldowns
-- Strategy defaults, not predicted encounter lengths. Explicit overrides win.
function M:EncounterManaThreshold(boss,mode)
    return self:RuleSetting("raidThresholds",boss,"mana",mode) or (self.catalogBosses[boss] and self.catalogBosses[boss].manaDefault) or self:RuleSetting("raidThresholds","RaidSupport","2",mode) or 40
end
function M:EncounterManaOptions(boss)
    return {type="group",inline=true,name=self:Text("Healer mana support","Healer mana-támogatás"),order=0,args={
        threshold={type="range",name=self:Text("Request below mana (%)","Kérés ez alatt a mana (%) alatt"),min=5,max=80,step=5,
            disabled=function() return not self:CanEditAssignments() end,
            get=function() return self:EncounterManaThreshold(boss,self:SetupMode(boss)) end,
            set=function(_,v) if type(v)=="number" and v>=5 and v<=80 and v%5==0 then self:SetRuleSetting("raidThresholds",boss,"mana",v) end end},
        reset={type="execute",name=self:Text("Automatic strategy","Automatikus stratégia"),disabled=function() return not self:CanEditAssignments() end,func=function() self:SetRuleSetting("raidThresholds",boss,"mana",nil) end},
        assign={type="execute",order=3,name=self:Text("Assign Innervates by healer priority","Innervate-kiosztás healer-prioritással"),disabled=function()return not self:CanEditBossPlan()or InCombatLockdown()or self.active~=nil end,func=function()M:AssignInnervatesByPriority()end},
        priority={type="description",order=4,name="Holy Paladin -> Restoration Shaman -> Holy Priest -> Restoration Druid -> Discipline Priest. "..self:Text("One recipient per druid; existing assignments change only when applying this plan. Mana Tide remains subgroup-wide.","Druidonként egy címzett; a meglévő kiosztás csak e terv alkalmazásakor változik. A Mana Tide továbbra is az alcsoportnak szól.")},
        note={type="description",order=5,name=self:Text("LK: the first mana round waits for DBM stage 1.5; later uses the configured mana threshold. Hymn of Hope channels after movement; Shadowfiend needs an enemy. Divine Plea reduces healing by 50%. Lay on Hands mana reserve is manual.","LK: az első manakör DBM 1.5 fázisra vár; később a beállított mana-küszöb érvényes. Hymn of Hope kifutás után; Shadowfiendhez ellenfél kell. Divine Plea: -50% healing. LoH mana-tartalék: kézi.")}}}
end
-- Raid policy, not a claim that one spec always gains more mana per Innervate.
function M:HealerPriority(r)
    if not r or not self:IsSupportHealer(r)then return 99 end
    local spec=self:UtilitySpec(r)
    if r.class=="PALADIN"then return 1 end
    if r.class=="SHAMAN"then return 2 end
    if r.class=="PRIEST"and spec=="HOLY"then return 3 end
    if r.class=="DRUID"then return 4 end
    if r.class=="PRIEST"and spec=="DISC"then return 6 end
    return 5 -- Unknown healer spec stays visible, explicitly uncertain.
end
function M:AssignInnervatesByPriority()
    if not self:CanEditBossPlan()or InCombatLockdown()or self.active or self.groupCombat then return false end
    local roster,caps=self:SetupData();local rule=self.supportBoss.rules[2];local healers=self:PlanTargetCandidates(rule,nil,roster)
    if #healers==0 then return false end
    local druids={};for _,p in ipairs(self:AssignmentCandidates("RaidSupport",rule,roster,caps,self:SetupMode(),{}))do if p.family=="INN"then druids[#druids+1]=p end end
    table.sort(druids,function(a,b)return a.name<b.name end)
    local assigned=0
    for i,p in ipairs(druids)do if self:SetInnervateTarget("RaidSupport","2",p.guid,healers[(i-1)%#healers+1].name)then assigned=assigned+1 end end
    self.buffPlanDirty=true;self.personalSignature=nil;self:Dirty();return assigned>0
end
