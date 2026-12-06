local M=MortoizesRaidCooldowns
local roles={TANK=true,HEAL=true,DPS=true}
local function namekey(s)return type(s)=="string" and s:lower() or ""end
local function same(a,b)
    if type(a)~=type(b)then return false end
    if type(a)~="table"then return a==b end
    for k,v in pairs(a)do if not same(v,b[k])then return false end end
    for k in pairs(b)do if a[k]==nil then return false end end
    return true
end
function M:InitPremadeStorage(db)
    local account=MortoizesRaidCooldownsAccountDB
    if account~=nil and(type(account)~="table"or(account.schema~=nil and account.schema~=1)or(account.premades~=nil and type(account.premades)~="table"))then return nil,"future_premade_storage"end
    if not account then account={};MortoizesRaidCooldownsAccountDB=account end
    account.schema=1;account.premades=account.premades or {}
    account.serial=math.max(0,tonumber(account.serial)or 0)
    local d=db.raidManagement
    if type(d)~="table"then d={};db.raidManagement=d end
    if not d.sharedPremadesVersion then
        local ids={};for id,p in pairs(type(d.premades)=="table"and d.premades or {})do if type(id)=="string"and type(p)=="table"then ids[#ids+1]=id end end;table.sort(ids)
        local selected=d.selected
        for _,id in ipairs(ids)do
            local copy=self:Copy(d.premades[id]);local target=id;local n=1;copy.id=target
            while account.premades[target]and not same(account.premades[target],copy)do n=n+1;target=id.."_m"..n;copy.id=target end
            if not account.premades[target]then account.premades[target]=copy end
            if selected==id then d.selected=target end
        end
        account.serial=math.max(account.serial,tonumber(d.serial)or 0)
        -- Keep the original character library as a rollback copy, never reimport it.
        d.sharedPremadesVersion=1
    end
    self.premadeStorage=account;self.premadeStorageCharacter=db;self.premadeSettingsView=nil
    return true
end
function M:ManagementSettings()
    local d=self.db.raidManagement
    if type(d)~="table"then d={};self.db.raidManagement=d end
    if self.premadeStorageCharacter~=self.db or self.premadeSettingsLocal~=d then
        local ok,why=self:InitPremadeStorage(self.db);assert(ok,why);self.premadeSettingsLocal=d
    end
    if not self.premadeSettingsView then
        local shared=self.premadeStorage
        -- Only plans and their ID counter are shared; settings/selection stay local.
        self.premadeSettingsView=setmetatable({},{__index=function(_,k)if k=="premades"or k=="serial"then return shared[k]end;return d[k]end,
            __newindex=function(_,k,v)if k=="premades"or k=="serial"then shared[k]=v else d[k]=v end end})
    end
    return self.premadeSettingsView
end
function M:ManagementGuildKey()
    return tostring(GetRealmName and GetRealmName()or "")..":"..tostring(GetGuildInfo and GetGuildInfo("player")or "")
end
function M:PremadeRoleAllowed(class,role)
    if role=="DPS"then return true end
    if role=="TANK"then return class=="WARRIOR"or class=="DEATHKNIGHT"or class=="PALADIN"or class=="DRUID"end
    return role=="HEAL"and(class=="PRIEST"or class=="PALADIN"or class=="DRUID"or class=="SHAMAN")
end
function M:GRMPremadeCandidates()
    if self.premadeCandidates then return self.premadeCandidates,self.premadeCandidateError end
    local G=_G.GRM335;local roster=G and G.Enabled and G.Roster;local store=G and G.Store
    if not roster or not store or not roster.GetAllCurrentCharacters or not store.GetMainKey then return {},self:Text("GRM is unavailable; saved plans remain available.","A GRM nem érhető el; a mentett tervek megmaradtak.")end
    self.premadeInspectKeys={};self.premadeInspectNames={}
    local groups,characters={},{}
    local views={}
    if store.GetPersonRows then
        views=store.GetPersonRows("",false,"name",true,{membership="guild",presence="any",activity="any"})or {}
    else
        -- Older GRM: only confirmed links, never promote an unresolved alt to MAIN.
        for _,entry in ipairs(roster.GetAllCurrentCharacters()or {})do
            local person=store.GetPersonIdForCharacter(entry.key);local mainKey=person and store.GetMainKey(person)
            if mainKey then local view=views[mainKey];if not view then view={id=person,mainKey=mainKey,characters={}};views[mainKey]=view end;view.characters[#view.characters+1]=entry.key end
        end
    end
    for _,view in pairs(views)do
        local mainKey=view.mainKey;local main=mainKey and roster.GetRecord(mainKey)
        if mainKey and main then
            local group={key=mainKey,mainKey=mainKey,mainName=main.name,class=main.classFile,person=view.id,characters={}};local seen={}
            local rows=view.characterRows or {};if #rows==0 then for _,key in ipairs(view.characters or {})do rows[#rows+1]={key=key,record=roster.GetRecord(key)}end end
            for _,entry in ipairs(rows)do local r=entry.record;local key=entry.key
                if r and key and not seen[key]and(r.status=="member"or r.status=="external")then
                    seen[key]=true
            local p=G.RosterProfiles and G.RosterProfiles.GetPresentation and G.RosterProfiles.GetPresentation(key)
            local c={key=key,name=r.fullName or r.name,shortName=r.name,class=r.classFile,level=r.level,online=r.online and true or false,specs={},scores={},metrics={},sources={}}
            for build=1,2 do
                c.specs[build]=p and p.specs and p.specs[build]or ""
                local score=p and p.scores and tonumber(p.scores[build]);c.scores[build]=score and score>0 and score or nil
                local metric=p and p.metrics and p.metrics[build]
                if metric then c.metrics[build]=self:PremadeMetric(metric)end
                local source=p and p.sources and p.sources[build];c.sources[build]={spec=source and source.spec,gs=source and source.gs,gls=source and source.gls}
            end
            if self.EnrichPremadeCharacter then self:EnrichPremadeCharacter(c,r,p)end
            c.activeGroup=p and p.activeTalentGroup;group.characters[#group.characters+1]=c;characters[key]=c

                end
            end
            if #group.characters>0 then groups[mainKey]=group end
        end
    end
    local out={};for _,g in pairs(groups)do
        table.sort(g.characters,function(a,b)if(a.key==g.mainKey)~=(b.key==g.mainKey)then return a.key==g.mainKey end;return namekey(a.name)<namekey(b.name)end)
        out[#out+1]=g
    end
    table.sort(out,function(a,b)return namekey(a.mainName)<namekey(b.mainName)end)
    self.premadeCandidates=out;self.premadeCharacters=characters;return out
end
function M:InvalidatePremadeCandidates()
    self.premadeCandidates=nil;self.premadeCharacters=nil
    if self.RefreshWorkspace then self:RefreshWorkspace("management");if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end end
end
function M:AttachPremadeGRM()
    if self.AttachPremadeDataService then self:AttachPremadeDataService()end
    local G=_G.GRM335;if self.premadeGRM==G or not G or not G.On then return end;self.premadeGRM=G
    for _,event in ipairs({"ROSTER_UPDATED","PROFILE_UPDATED","REPORTED_PROFILE","GUILD_CONTEXT_CHANGED","LOCAL_OPERATION","SYNC_APPLIED"})do
        local kind=event
        G.On(event,function()
            if M.premadeGRM~=G then return end
            M:InvalidatePremadeCandidates()
            if M.premadeSession and kind=="GUILD_CONTEXT_CHANGED"then M:StopPremade()
            elseif M.premadeSession and kind=="ROSTER_UPDATED"and M.RefreshInviteGuild then M:RefreshInviteGuild(false);M:UpdatePremadeInvitations()end
        end)
    end
end
function M:PremadeGroup(key)
    for _,g in ipairs(self:GRMPremadeCandidates())do if g.key==key or g.mainKey==key then return g end end
end
function M:SamePremadeMain(slot,g)
    if slot.person and g.person and tostring(slot.person)==tostring(g.person)then return true end
    if namekey(slot.mainKey)==namekey(g.mainKey)then return true end
    local a,b=self:InviteNameKey(slot.mainName),self:InviteNameKey(g.mainName);return a and a==b or false
end
function M:PremadeCharacterUsed(character,except)
    local identity=self:InviteNameKey(character.name)
    for _,s in ipairs(self:PremadeDraft().slots)do if s~=except and(namekey(s.characterKey)==namekey(character.key)or identity and identity==self:InviteNameKey(s.characterName))then return true end end
    return false
end
function M:PremadeCharacter(slot)
    self:GRMPremadeCandidates();return self.premadeCharacters and self.premadeCharacters[slot.characterKey]
end
function M:NewPremadePlan()
    local d=self:ManagementSettings();d.serial=d.serial+1
    self:PremadeTemplates();local defaults=self:PremadeDefaults();self.premadeTemplatePending=nil
    self.premadeDraft={id="p"..time().."_"..d.serial,name="Premade",guild=self:ManagementGuildKey(),size=defaults.size,raid=defaults.raid,slots={},tanks=defaults.tanks,healers=defaults.healers,difficulty=defaults.difficulty or "N",strategy=defaults.strategy or "regular",templateId=d.defaultTemplate,templateSnapshot=self:Copy(defaults)}
    self.premadeDraftDirty=true;return self.premadeDraft
end
function M:PremadeDraft()
    if self.premadeDraft then return self.premadeDraft end
    local d=self:ManagementSettings();local p=d.premades[d.selected or ""]
    if p then self.premadeDraft=self:Copy(p);for i,s in ipairs(self.premadeDraft.slots)do s.group=s.group or math.ceil(i/5)end;self.premadeDraftDirty=false;return self.premadeDraft end
    return self:NewPremadePlan()
end
function M:PremadeEdited()
    self.premadeDraftDirty=true
    if self.compositionContext and self.compositionContext.premade then self.compositionContext=self:PremadeCompositionContext();self:UpdateCompositionPanel(true)end
    self:RefreshWorkspace("management");if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end
end
function M:AddPremadeMain(key,characterKey)
    local g=self:PremadeGroup(key);if not g or not g.characters[1]then return false end
    local draft=self:PremadeDraft()
    for _,slot in ipairs(draft.slots)do if self:SamePremadeMain(slot,g)then return false,"MAIN already selected"end end
    if #draft.slots>=draft.size then return false,"Raid is full"end
    local c=g.characters[1];if characterKey then c=nil;for _,candidate in ipairs(g.characters)do if candidate.key==characterKey then c=candidate;break end end end
    if not c or self:PremadeCharacterUsed(c)then return false,"Character already selected or not owned by MAIN"end
    draft.serial=(draft.serial or 0)+1
    local group=self:PremadeFreeGroup(draft);if not group then return false,"All groups are full"end
    draft.slots[#draft.slots+1]={id="s"..draft.serial,mainKey=g.mainKey,mainName=g.mainName,person=g.person,characterKey=c.key,characterName=c.name,class=c.class,build=1,role="DPS",assist=false,mainTank=false,group=group}
    self:EnsurePremadePlaces(draft);self:PremadeEdited();return true
end
function M:PremadeSlot(id)
    for _,s in ipairs(self:PremadeDraft().slots)do if s.id==id then return s end end
end
function M:SetPremadeCharacter(id,key)
    local slot=self:PremadeSlot(id);if not slot then return false end
    local group=self:PremadeGroup(slot.mainKey);if not group then return false end
    local chosen;for _,c in ipairs(group.characters)do if c.key==key then chosen=c end end;if not chosen then return false end
    if self:PremadeCharacterUsed(chosen,slot)then return false,"Character already selected"end
    slot.characterKey=chosen.key;slot.characterName=chosen.name;slot.class=chosen.class;slot.build=1;slot.plannedSpec=nil;slot.specManual=nil;slot.roleManual=nil
    if not self:PremadeRoleAllowed(chosen.class,slot.role)then slot.role="DPS"end
    if slot.role~="TANK"or not self:PremadeRoleAllowed(chosen.class,"TANK")then slot.mainTank=false end
    self:PremadeEdited();return true
end
function M:SetPremadeMainTank(id)return self:SetPremadeFlag(id,"mainTank",true)end
function M:ValidatePremade(p)
    if type(p)~="table"or type(p.id)~="string"or type(p.name)~="string"or #p.name<1 or #p.name>160 or type(p.slots)~="table"or #p.slots>40 or not self:Finite(p.size)or p.size%1~=0 or p.size<2 or p.size>40 then return false,"Invalid premade"end
    if not self:ValidPremadeSize(p.raid,p.size)then return false,"Choose a valid instance capacity"end
    if not self:ValidPremadeTemplateMode(p.raid,p.difficulty,p.strategy)then return false,"Invalid planned difficulty or strategy"end
    if #p.slots>p.size then return false,"More characters than raid places"end
    local places={}
    local mains,characters,ids,groups,people,charKeys={}, {}, {}, {}, {}, {};local mt,leaders,loot=0,0,0
    for index,s in ipairs(p.slots)do
        local group=s.group or math.ceil(index/5)
        if type(group)~="number"or group%1~=0 or group<1 or group>math.ceil(p.size/5)then return false,"Invalid planned group"end
        if s.position~=nil then if type(s.position)~="number"or s.position%1~=0 or s.position<1 or s.position>p.size or math.ceil(s.position/5)~=group or places[s.position]then return false,"Invalid planned place"end;places[s.position]=true end
        groups[group]=(groups[group]or 0)+1;if groups[group]>5 then return false,"Five characters maximum per group"end
        if type(s.id)~="string"or ids[s.id]or type(s.mainKey)~="string"or mains[s.mainKey]or type(s.mainName)~="string"or type(s.characterKey)~="string"or type(s.characterName)~="string"or #s.characterName>64 or not roles[s.role]or(s.build~=1 and s.build~=2)then return false,"Invalid or duplicate slot"end
        local identity=self:InviteNameKey(s.characterName);local mainIdentity=self:InviteNameKey(s.mainName)or namekey(s.mainKey)
        if not identity or characters[identity]or charKeys[namekey(s.characterKey)]then return false,"Duplicate or unsupported character"end
        if mains[mainIdentity]or s.person and people[tostring(s.person)]then return false,"MAIN already selected"end
        if s.plannedSpec~=nil then local choice,role=self:PremadeSpecChoice(s.class,s.plannedSpec);if not choice or role~=s.role then return false,"Invalid planned specialization"end end
        if not self:PremadeRoleAllowed(s.class,s.role)then return false,"Invalid role"end
        for _,field in ipairs({"assist","mainTank","leader","lootMaster"})do if s[field]~=nil and type(s[field])~="boolean"then return false,"Invalid raid role flag"end end
        if s.leader then leaders=leaders+1 end;if s.lootMaster then loot=loot+1 end
        if s.mainTank then mt=mt+1;if s.role~="TANK"then return false,"Main Tank must be TANK"end end
        ids[s.id]=true;mains[mainIdentity]=true;characters[identity]=true;charKeys[namekey(s.characterKey)]=true;if s.person then people[tostring(s.person)]=true end
    end
    if leaders>1 or loot>1 then return false,"One RL and one Loot Master"end
    if mt>1 then return false,"One primary Main Tank"end
    return true
end
function M:SavePremade()
    local p=self:PremadeDraft();local ok,why=self:ValidatePremade(p);if not ok then self.managementStatus=why;return false,why end
    local d=self:ManagementSettings();d.premades[p.id]=self:Copy(p);d.selected=p.id;self.premadeDraftDirty=false
    self.managementStatus=self:Text("Saved. Start invitations separately.","Mentve. A meghívást külön indítsd el.");self:RefreshWorkspace("management");if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end;return true
end
function M:LoadPremade(id)
    local p=self:ManagementSettings().premades[id];if not p then return false end
    self.premadeTemplatePending=nil
    self.premadeDraft=self:Copy(p);for i,s in ipairs(self.premadeDraft.slots)do s.group=s.group or math.ceil(i/5)end;self.premadeDraftDirty=false;self:ManagementSettings().selected=id;return true
end
function M:StartPremade()
    if self.premadeDraftDirty then return false,"Save first"end
    local p=self:Copy(self:ManagementSettings().premades[self:ManagementSettings().selected or ""])
    if p then self:RefreshPremadeRoles(p)end
    local ok,why=self:ValidatePremade(p);if not ok then return false,why end
    if #p.slots==0 or p.guild~=self:ManagementGuildKey()then return false,"Empty plan or another guild"end
    if not self:CanInvitePlayers(true)or InCombatLockdown()or self.raidSetup then return false,"Leader required outside combat"end
    self:StopPremade();self.premadeSession={plan=self:Copy(p),handled={},states={},started=GetTime(),guild=p.guild}
    self:AttachPremadeGRM();self:UpdateRaidServiceEvents();self:RefreshInviteGuild(false);self:RequestInviteGuild();self:UpdatePremadeInvitations()
    self:RefreshWorkspace("management");if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end;return true
end
function M:StopPremade()
    self.premadeSession=nil
    if self.CancelInviteSource then self:CancelInviteSource("premade")end
    if self.UpdateRaidServiceEvents then self:UpdateRaidServiceEvents()end
end
function M:UpdatePremadeInvitations()
    local s=self.premadeSession;if not s then return end
    if s.guild~=self:ManagementGuildKey()or not self:CanInvitePlayers(true)then self:StopPremade();return end
    local guild=self.inviteGuild
    s.memberGuids=s.memberGuids or {}
    for _,slot in ipairs(s.plan.slots)do
        local key=self:InviteNameKey(slot.characterName);local unit=self:InviteMemberUnit(slot.characterName)
        if unit then
            local guid=UnitGUID(unit);s.memberGuids[slot.id]=guid
            s.states[slot.id]="JOINED";self:ApplyPremadeMember(slot,unit,s)
        else
            local old=s.memberGuids[slot.id];if old then if s.applied then s.applied[old]=nil end;s.memberGuids[slot.id]=nil;s.handled[key]=nil end
            if not s.handled[key]then
            local r=guild and guild.members[key]
            if r and self:InviteGuildFresh()and r.online then
                local ok=self:QueuePlayerInvite(r.name,"premade",s.plan.size)
                if ok then s.handled[key]=true;s.states[slot.id]="QUEUED"end
            else s.states[slot.id]=r and "OFFLINE"or "UNKNOWN"end
            end
        end
    end
    self:ApplyPremadeRaidRoles(s)
end
function M:ApplyPremadeMember(slot,unit,session)
    if InCombatLockdown()or not self:CanInvitePlayers(true)then return end
    local guid=UnitGUID(unit);if not guid or not self.roster[guid]then return end
    session.applied=session.applied or {};local state=session.applied[guid]or {};session.applied[guid]=state
    if not slot.roleUncertain and not state.role and self:CanEditGroupRole(guid)then state.role=self:SetGroupRole(guid,slot.role,slot.mainTank)and true or nil end
    if slot.mainTank and SetPartyAssignment and GetPartyAssignment and not GetPartyAssignment("MAINTANK",unit)and not state.nativeMTRequested then
        state.nativeMTRequested=true;SetPartyAssignment("MAINTANK",unit)
    end
    local raid=GetNumRaidMembers and GetNumRaidMembers()or 0
    if slot.assist and raid>0 and not state.assist then
        local index=tonumber(unit:match("^raid(%d+)$"));local rank;if index then rank=select(2,GetRaidRosterInfo(index))end
        if rank and rank>=1 then state.assist=true
        elseif (state.promoteTries or 0)<3 and(not state.promoteAt or GetTime()-state.promoteAt>=10)then
            state.promoteAt=GetTime();state.promoteTries=(state.promoteTries or 0)+1;if PromoteToAssistant then PromoteToAssistant(slot.characterName)end
        end
    end
end
function M:PremadeCompositionContext()
    local p=self:PremadeDraft();local roster={}
    for _,s in ipairs(p.slots)do local c=self:PremadeCharacter(s)
        roster[s.id]={name=s.mainName.." -> "..s.characterName,class=c and c.class or s.class,role=not s.roleUncertain and s.role or nil,mainTank=not s.roleUncertain and s.mainTank or nil,spec=self:PremadePlannedSpec(s),online=false}
    end
    return {planned=true,premade=true,roster=roster,label=p.name..(self.premadeDraftDirty and " *"or "")}
end
function M:ShowPremadeComposition()
    self.compositionContext=self:PremadeCompositionContext();self:CompositionSettings().enabled=true;self:UpdateCompositionPanel(true)
end
