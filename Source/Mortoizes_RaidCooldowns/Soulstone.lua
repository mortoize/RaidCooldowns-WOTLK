local M=MortoizesRaidCooldowns
function M:SoulstoneTargetOption()
    return {type="select",name=self:Text("Pre-pull Soulstone recipient","Pull előtti Soulstone címzettje"),order=1.1,
        values={["@healer"]=self:Text("Healer (default)","Healer (alap)"),["@tank"]=self:Text("Tank","Tank")},
        disabled=function() return not self:CanEditAssignments() end,
        get=function() return self:RuleSetting("raidTargets","RaidSupport","15",self:SetupMode()) or "@healer" end,
        set=function(_,v) if v=="@healer" or v=="@tank" then self:SetRuleSetting("raidTargets","RaidSupport","15",v);self.nextSoulstone=nil;self.buffPlanDirty=true end end}
end
function M:SoulstoneAssignment(guid,sample)
    local roster=self:SetupData();local me=roster[guid]
    if not me or me.class~="WARLOCK" then return nil,"not_warlock" end
    local rule=self.supportBoss.rules[15];local mode=self:SetupMode()
    if not self:RuleEnabled(rule,mode) then return nil,"disabled" end
    local covered,owners={},{};local unknown=false
    local names={};for _,id in ipairs(self.abilities.SOULSTONE.auras) do names[GetSpellInfo(id)]=true end
    if not sample then for id,r in pairs(roster) do if r.online and not r.dead then
        local unit=r.unit
        if not unit or not UnitBuff or UnitIsVisible and not UnitIsVisible(unit) then unknown=true
        else for i=1,40 do
            local name,_,_,_,_,_,_,caster=UnitBuff(unit,i);if not name then break end
            if names[name] then
                covered[id]=true
                local owner=caster and UnitGUID(caster)
                if owner then owners[owner]=true else unknown=true end
                break
            end
        end end
    end end end
    if owners[guid] then return nil,"already_applied" end
    if unknown then return nil,"coverage_unknown" end
    local role=self:RuleSetting("raidTargets","RaidSupport","15",mode) or "@healer"
    local excluded=self:RuleExclusions("RaidSupport","15",mode)
    local casters,targets={},{}
    for id,r in pairs(roster) do if r.online and not r.dead then
        if r.class=="WARLOCK" and not owners[id] and not excluded[r.name] then casters[#casters+1]={guid=id,name=r.name} end
        if not covered[id] and (self:IsAssignmentTank(r) or self:IsSupportHealer(r)) then targets[#targets+1]={guid=id,name=r.name} end
    end end
    table.sort(casters,function(a,b) return a.name<b.name end);table.sort(targets,function(a,b)
        local x,y=self:HealerPriority(roster[a.guid]),self:HealerPriority(roster[b.guid]);if x~=y then return x<y end;return a.name<b.name
    end)
    for _,caster in ipairs(casters) do
        local choice=self:PersonalPlanValue("raidTargets","RaidSupport","15",caster.guid,mode) or role
        for i,target in ipairs(targets) do local r=roster[target.guid]
            if choice=="@tank" and self:IsAssignmentTank(r) or choice=="@healer" and self:IsSupportHealer(r) then
                table.remove(targets,i);if caster.guid==guid then return target.guid,"assigned" end;break
            end
        end
    end
    return nil,"no_target"
end
function M:UpdateSoulstone(now)
    if now<(self.nextSoulstone or 0) then return end
    self.nextSoulstone=now+2
    local old=self.soulstonePreparation;local state
    local d=self:BuffSettings();local _,kind=GetInstanceInfo()
    local inGroupInstance=kind=="raid" and GetNumRaidMembers()>0 or kind=="party" and GetNumRaidMembers()==0 and GetNumPartyMembers and GetNumPartyMembers()>0
    if self.db.enabled and d.enabled and not self.raidSetup and inGroupInstance and not self.active and not self.groupCombat and not self.observedEncounter and not InCombatLockdown() then
        local target=self:SoulstoneAssignment(self.selfGUID,false)
        local me=self.roster[self.selfGUID]
        if target and me and self:BuffLearned()[GetSpellInfo(47884)] then
            local start,duration,enabled
            if GetItemCooldown then start,duration,enabled=GetItemCooldown(36895) end
            if enabled~=0 and (not duration or duration<=1.6 or start+duration<=now) then
                local has=GetItemCount and GetItemCount(36895)>0
                state={target=target,name=self.roster[target].name,create=not has}
            end
        end
    end
    local key=state and state.target..":"..tostring(state.create)
    if key~=(old and old.target..":"..tostring(old.create)) then self.buffPlanDirty=true;self.nextSoulstoneWarning=nil end
    self.soulstonePreparation=state
    if state and d.alerts and now>=(self.nextSoulstoneWarning or 0) then
        self:ShowAlert((state.create and "Create Soulstone - prepare for " or "Soulstone on ")..state.name.." - before pull!",false,{settings=self:NotificationSettings({family="SOULSTONE",predictive=false})})
        self.nextSoulstoneWarning=now+d.repeatSeconds
    end
end
function M:BuffSoulstoneEntry(entries,roster,guid,sample)
    local state=self.soulstonePreparation
    if sample then local target=self:SoulstoneAssignment(guid,true);state=target and {target=target,name=roster[target].name} end
    if not state then return end
    local target=roster[state.target];if not target then return end
    entries[#entries+1]={key="soulstone",name=state.create and "Create Soulstone" or "Soulstone",spell=state.create and 47884 or nil,
        item=not state.create and 36895 or nil,unit=state.create and "player" or target.name,targets={target},auras=self.abilities.SOULSTONE.auras,preparation=true}
end
