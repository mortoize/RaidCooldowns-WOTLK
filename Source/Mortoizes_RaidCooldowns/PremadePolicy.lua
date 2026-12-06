local M=MortoizesRaidCooldowns
local rank={TANK=1,HEAL=2,MELEE=3,RANGED=4,UNKNOWN=5}
local function normalized(s)return tostring(s or ""):upper():gsub("[^A-Z]","")end
local dps={WARRIOR={ARMS=true,FURY=true},PALADIN={RETRIBUTION=true},PRIEST={SHADOW=true},DRUID={FERALCOMBAT=true,CAT=true,BALANCE=true},SHAMAN={ENHANCEMENT=true,ELEMENTAL=true}}
function M:PremadeSpecRole(class,spec)
    local s=self:PremadeSpecKey(class,spec)
    -- Death Knight trees describe talents, not a fixed raid role.
    if class=="DEATHKNIGHT"then return nil end
    if(class=="WARRIOR"or class=="PALADIN")and s=="PROTECTION"or class=="DRUID"and s=="BEAR"then return "TANK"end
    if(class=="PALADIN"or class=="PRIEST")and s=="HOLY"or class=="PRIEST"and s=="DISCIPLINE"or(class=="SHAMAN"or class=="DRUID")and s=="RESTORATION"then return "HEAL"end
    if dps[class]and dps[class][s]or class=="MAGE"or class=="WARLOCK"or class=="HUNTER"or class=="ROGUE"then return "DPS"end
end
function M:PremadeDPSKind(class,spec)
    if class=="WARRIOR"or class=="ROGUE"or class=="PALADIN"or class=="DEATHKNIGHT"then return "MELEE"end
    if class=="MAGE"or class=="WARLOCK"or class=="PRIEST"or class=="HUNTER"then return "RANGED"end
    local s=self:PremadeSpecKey(class,spec)
    if class=="DRUID"then if s=="FERALCOMBAT"or s=="CAT"then return "MELEE"elseif s=="BALANCE"then return "RANGED"end
    elseif class=="SHAMAN"then if s=="ENHANCEMENT"then return "MELEE"elseif s=="ELEMENTAL"then return "RANGED"end end
    return "UNKNOWN"
end
function M:PremadeBuildRoleAllowed(c,build,role)
    if not c or not self:PremadeRoleAllowed(c.class,role)then return false end
    local spec=c.specs and c.specs[build];local actual=self:PremadeBuildRole(c,build);local s=self:PremadeSpecKey(c.class,spec)
    if c.class=="DEATHKNIGHT"or c.class=="DRUID"and(s=="FERALCOMBAT"or s=="CAT"or s=="BEAR")then return role=="TANK"or role=="DPS"end
    return not actual or actual==role
end
function M:PremadeSortRank(class,spec,role)
    role=role or self:PremadeSpecRole(class,spec)
    return rank[role=="DPS"and self:PremadeDPSKind(class,spec)or role]or 5
end
function M:PremadeSearchGroups(query,filter)
    local out,scores={},{};local terms=self:PremadeSearchTerms(query)
    for _,g in ipairs(self:GRMPremadeCandidates())do local found=false;local score=5
        for _,c in ipairs(g.characters)do for build=1,2 do if self:PremadeMatches(g,c,build,terms)then
            local actual=self:PremadeBuildRole(c,build);local compatible=not filter or filter=="ALL"or actual==filter
            if filter=="TANK"and c.class=="DRUID"and self:PremadeSpecKey(c.class,c.specs[build])=="FERALCOMBAT"then compatible=true end
            for _,s in ipairs(self:PremadeDraft().slots)do if s.characterKey==c.key and s.build==build and not s.roleUncertain and s.role==filter then compatible=true;actual=s.role end end
            if compatible then found=true;score=math.min(score,self:PremadeSortRank(c.class,c.specs[build],actual))end
        end end end
        if found then out[#out+1]=g;scores[g]=score end
    end
    table.sort(out,function(a,b)if scores[a]~=scores[b]then return scores[a]<scores[b]end;return(a.mainName or ""):lower()<(b.mainName or ""):lower()end);return out
end
function M:PremadeViewCharacters(g,filter,query)
    local out={};for _,c in ipairs(g and g.characters or {})do out[#out+1]=c end;local terms=self:PremadeSearchTerms(query)
    local function score(c)
        local n=5;local match=false;for build=1,2 do local role=self:PremadeBuildRole(c,build);if self:PremadeMatches(g,c,build,terms)then match=true end
            if role then local v=self:PremadeSortRank(c.class,c.specs[build],role);if filter and filter~="ALL"and role==filter then v=0 end;n=math.min(n,v)end
        end;return n+(match and 0 or 10)
    end
    table.sort(out,function(a,b)if(a.key==g.mainKey)~=(b.key==g.mainKey)then return a.key==g.mainKey end;local x,y=score(a),score(b);if x~=y then return x<y end;return a.name:lower()<b.name:lower()end);return out
end
function M:RefreshPremadeRoles(plan)
    local changed=false
    for _,s in ipairs(plan.slots)do local c=self:PremadeCharacter(s);local actual=c and self:PremadeBuildRole(c,s.build)
        local choice,role=self:PremadeSpecChoice(s.class,s.plannedSpec)
        if not choice then
            local id=c and self:PremadeDefaultSpec(c,s.build,(s.roleManual or s.mainTank)and s.role or nil)
            if id then s.plannedSpec=id;choice,role=self:PremadeSpecChoice(s.class,id);changed=true end
        end
        if choice then
            if s.role~=role then s.role=role;changed=true end
            if s.roleUncertain then s.roleUncertain=nil;changed=true end
        else
            local uncertain=s.class=="DEATHKNIGHT"and not actual and not s.roleManual and not s.mainTank or nil
            if s.roleUncertain~=uncertain then s.roleUncertain=uncertain;changed=true end
            if actual and not s.roleManual and not s.mainTank and s.role~=actual then s.role=actual;changed=true end
        end
        if s.role~="TANK"and s.mainTank then s.mainTank=false;changed=true end
    end;return changed
end
function M:PremadeCounts(plan)
    local n={TANK=0,HEAL=0,DPS=0,MELEE=0,RANGED=0,UNKNOWN=0,ROLE_UNKNOWN=0}
    for _,s in ipairs(plan.slots)do if s.roleUncertain then n.ROLE_UNKNOWN=n.ROLE_UNKNOWN+1 else n[s.role]=(n[s.role]or 0)+1
        if s.role=="DPS"then local c=self:PremadeCharacter(s);local kind=self:PremadeDPSKind(s.class,self:PremadePlannedSpec(s));n[kind]=n[kind]+1 end
    end end;return n
end
function M:SetPremadeRole(id,role)
    local s=self:PremadeSlot(id);local c=s and self:PremadeCharacter(s)
    if not s or not self:PremadeBuildRoleAllowed(c,s.build,role)then return false end
    local spec=c and self:PremadeDefaultSpec(c,s.build,role)
    if spec then s.plannedSpec=spec;s.specManual=true end
    s.role=role;s.roleManual=true;s.roleUncertain=nil;if role~="TANK"then s.mainTank=false end;self:PremadeEdited();return true
end
function M:SetPremadeFlag(id,key,value)
    local s=self:PremadeSlot(id);if not s or not({mainTank=true,assist=true,leader=true,lootMaster=true})[key]then return false end
    value=value and true or false
    if key=="mainTank"and value then local choice,role=self:PremadeSpecChoice(s.class,s.plannedSpec);if choice and role~="TANK"then return false end;local c=self:PremadeCharacter(s);if not choice and not self:PremadeBuildRoleAllowed(c,s.build,"TANK")then return false end;s.role="TANK";s.roleManual=true;s.roleUncertain=nil end
    if key=="assist"and s.leader then return false end
    if value and key~="assist"then for _,other in ipairs(self:PremadeDraft().slots)do other[key]=other==s end else s[key]=value end
    if key=="leader"and value then s.assist=false end
    local f=self.premadeFrame;if f and f.pending and f.mainKey==s.mainKey then for _,k in ipairs({"mainTank","assist","leader","lootMaster"})do f.pending[k]=s[k]end;f.pending.role=s.role end
    self:PremadeEdited();return true
end
function M:PremadeFlagText(s)
    local out={};for _,v in ipairs({{"mainTank","MT"},{"assist","Assist"},{"leader","RL"},{"lootMaster","LM"}})do if s[v[1]]then out[#out+1]=v[2]end end;return table.concat(out," / ")
end
function M:ChoosePremadeGroup(anchor,id)
    local s=self:PremadeSlot(id);if not s then return end;local list={};local plan=self:PremadeDraft();local counts={}
    for i,r in ipairs(plan.slots)do local g=r.group or math.ceil(i/5);counts[g]=(counts[g]or 0)+1 end
    for group=1,math.ceil(plan.size/5)do list[#list+1]={value=group,text="Group "..group.." - "..(counts[group]or 0).."/5"..(group==s.group and " *"or "")}end
    self:EditorChoice(anchor,"Group: "..s.characterName,list,function(group)
        if(counts[group]or 0)<5 or group==s.group then M:ManagementAction(function()return M:SetPremadeGroup(id,group)end)
        else local targets={};for _,r in ipairs(plan.slots)do if r.group==group then targets[#targets+1]={value=r.id,text=M:PremadeColoredName(r.characterName,r.class)}end end
            M:EditorChoice(anchor,M:Text("Swap with","Csere ezzel"),targets,function(other)M:ManagementAction(function()return M:SetPremadeGroup(id,group,other)end)end)
        end
        M:RefreshPremadeEditor()
    end)
end
-- Session-only native changes. Plan editing and saving have no raid side effects.
function M:ApplyPremadeRaidRoles(session)
    if self.premadeSession~=session or self.raidSetup or InCombatLockdown()or not self:CanInvitePlayers(true)or(GetNumRaidMembers()or 0)==0 then return end
    local now=GetTime()
    -- Completed sessions wake on native roster changes. Keep a slow fallback
    -- for a missed event; pending moves still reconcile on the normal tick.
    if session.raidRolesComplete and not session.groupRosterDirty and now<(session.nextMembershipCheck or 0)then return end
    local plan=session.plan;local byName,live,counts={}, {}, {};local allJoined=true
    for _,s in ipairs(plan.slots)do byName[self:InviteNameKey(s.characterName)]=s end
    for i=1,GetNumRaidMembers()do local name,level,group=GetRaidRosterInfo(i);if name then if type(group)~="number"or group<1 or group>8 then return end; local key=self:InviteNameKey(name);if not key then return end;live[key]={index=i,name=name,rank=level,group=group,guid=UnitGUID and UnitGUID("raid"..i)};counts[group]=(counts[group]or 0)+1 end end
    session.groupRosterDirty=nil;session.nextMembershipCheck=now+10
    local present={};local membershipChanged=false
    for _,s in ipairs(plan.slots)do local key=self:InviteNameKey(s.characterName);local r=live[key];present[key]=r and(r.guid or key)or false
        if not session.groupMembership or session.groupMembership[key]~=present[key]then membershipChanged=true end
    end
    if membershipChanged then
        session.groupMembership=present;session.raidRolesComplete=nil;session.groupAttempts={};session.nextRaidRole=nil
    elseif session.raidRolesComplete then
        for _,s in ipairs(plan.slots)do local r=live[self:InviteNameKey(s.characterName)];if r then session.states[s.id]=r.group==s.group and "GROUP_CONFIRMED"or "GROUP_CHANGED"end end
        return
    end
    if now<(session.nextRaidRole or 0)then return end
    local groupsReady=true;session.states=session.states or {}
    local leader,loot
    for _,s in ipairs(plan.slots)do local r=live[self:InviteNameKey(s.characterName)];if not r then allJoined=false else
        if s.leader then leader=r end;if s.lootMaster then loot=r end
        local target=s.group
        if target and r.group~=target then
            groupsReady=false
            local other
            if(counts[target]or 0)>=5 then for key,candidate in pairs(live)do local desired=byName[key];if candidate.group==target and desired and desired.group~=target and(not other or candidate.index<other.index)then other=candidate end end end
            local sourceKey=self:InviteNameKey(s.characterName);local otherKey=other and self:InviteNameKey(other.name)
            local signature=otherKey and("swap:"..(sourceKey<otherKey and sourceKey..":"..otherKey or otherKey..":"..sourceKey))or(s.id..":"..tostring(r.group)..":"..target)
            session.groupAttempts=session.groupAttempts or {};local tries=session.groupAttempts[signature]or 0
            if tries>=3 then self.managementStatus=M:Text("Group move not confirmed: ","Csoportváltás nem igazolt: ")..r.name;session.states[s.id]="GROUP_UNCONFIRMED"
            elseif other and SwapRaidSubgroup or tries<3 and not other and(counts[target]or 0)<5 and SetRaidSubgroup then
                session.groupAttempts[signature]=tries+1;session.nextRaidRole=now+2
                session.states[s.id]="GROUP_PENDING"
                if other then SwapRaidSubgroup(r.index,other.index)else SetRaidSubgroup(r.index,target)end
                return
            else session.states[s.id]="GROUP_FULL"
            end
        else session.states[s.id]="GROUP_CONFIRMED"end
    end end
    if not allJoined or not groupsReady then return end
    if loot then
        if not GetLootMethod or not SetLootMethod then return end
        local method,partyIndex,raidIndex=GetLootMethod();local match=method=="master"and raidIndex==loot.index
        if not match then
            if(session.lootTries or 0)>=3 then self.managementStatus=M:Text("Loot Master change not confirmed","Loot Master váltás nem igazolt");return end
            session.lootTries=(session.lootTries or 0)+1;session.nextRaidRole=now+5;SetLootMethod("master",loot.name,GetLootThreshold and GetLootThreshold()or nil);return
        end
    end
    -- Finish all join-time promotions before handing off the leader's invite authority.
    for _,s in ipairs(plan.slots)do local r=live[self:InviteNameKey(s.characterName)];if s.assist and(r.rank or 0)<1 then return end end
    if leader and(leader.rank or 0)<2 then
        if not PromoteToLeader then return end
        if(session.leaderTries or 0)>=3 then self.managementStatus=M:Text("RL handover not confirmed","RL átadás nem igazolt");return end
        session.leaderTries=(session.leaderTries or 0)+1;session.nextRaidRole=now+5;PromoteToLeader(leader.name)
        self.managementStatus=M:Text("RL handover requested: ","RL átadás elküldve: ")..leader.name
    else session.raidRolesComplete=true end
end
