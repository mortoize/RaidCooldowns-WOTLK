local M=MortoizesRaidCooldowns
local function trim(s)return type(s)=="string"and s:match("^%s*(.-)%s*$")or ""end
function M:InviteSettings()
    local d=self:ManagementSettings();if type(d.invites)~="table"then d.invites={}end;local p=d.invites
    for k,v in pairs({guildChat=true,whisper=true,guild=true,friends=false,anyone=false,rankFilter=false,minimumLevel=1,maximum=40})do if p[k]==nil then p[k]=v end end
    if not p.passwordVersion then
        if p.password==nil then local old=trim(p.word);local code=trim(p.code);p.password=old=="inv"and code==""and "+"or old~=""and(old..(code~=""and " "..code or ""))or code~=""and code or "+"end
        p.passwordVersion=1
    end
    p.ranks=type(p.ranks)=="table"and p.ranks or {}
    return p
end
function M:InviteNameKey(name)
    name=trim(name);if #name<2 or #name>64 or name:find("[%s|;,%c]")then return end
    local char,realm=name:match("^([^%-]+)%-(.+)$");char=char or name
    local own=tostring(GetRealmName and GetRealmName()or ""):gsub("%s",""):lower()
    if realm and realm:gsub("%s",""):lower()~=own then return end
    return char:lower().."-"..own
end
function M:InviteMemberUnit(name)
    local key=self:InviteNameKey(name);if not key then return end
    local now=GetTime();local raid=GetNumRaidMembers and GetNumRaidMembers()or 0;local party=GetNumPartyMembers and GetNumPartyMembers()or 0
    local cache=self.inviteMembers
    if not cache or cache.raid~=raid or cache.party~=party or now>=cache.expires then
        cache={raid=raid,party=party,expires=now+1,units={}};self.inviteMembers=cache
        local function add(unit)local k=self:InviteNameKey(UnitName(unit));if k then cache.units[k]=unit end end
        add("player")
        for _,r in pairs(self.roster or {})do if r.unit then add(r.unit)end end
        for i=1,(raid>0 and raid or party)do add((raid>0 and "raid"or "party")..i)end
    end
    local unit=cache.units[key]
    -- Group unit tokens can change before the next roster event; never trust a stale token.
    if unit and key==self:InviteNameKey(UnitName(unit))then return unit end
end
function M:InviteGroupSize()
    local raid=GetNumRaidMembers and GetNumRaidMembers()or 0;if raid>0 then return raid,true end
    return (GetNumPartyMembers and GetNumPartyMembers()or 0)+1,false
end
function M:CanInvitePlayers(automatic)
    if not self.db or not self.db.enabled or self.raidSetup or IsPartyLFG and IsPartyLFG()then return false end
    local count,raid=self:InviteGroupSize();if count<=1 then return true end
    local leader=raid and IsRaidLeader and IsRaidLeader()or not raid and IsPartyLeader and IsPartyLeader()
    if not IsRaidLeader and not IsPartyLeader then leader=self.selfGUID and self.selfGUID==self.leaderGUID end
    if leader then return true end
    return not automatic and raid and IsRaidOfficer and IsRaidOfficer()and true or false
end
function M:InviteGuildFresh()
    return self.inviteGuild and self.inviteGuild.guild==self:ManagementGuildKey()and GetTime()-self.inviteGuild.at<=30
end
function M:RefreshInviteGuild(confirmed)
    if not GetNumGuildMembers or not GetGuildRosterInfo then return false end
    local G=_G.GRM335
    local recent=G and G.State and G.State.guildReady and G.Roster and G.Roster.lastScanAt and math.abs(time()-G.Roster.lastScanAt)<=15
    if not confirmed and not recent then return false end
    local total=GetNumGuildMembers(true)or 0;if total<1 then return false end
    local members={};local n=0
    for i=1,total do
        local name,_,rank,level,_,_,_,_,online,_,class=GetGuildRosterInfo(i);local key=self:InviteNameKey(name)
        if key then n=n+1;members[key]={name=name,rank=rank,level=level,class=class,online=online==true or online==1}end
    end
    if n~=total then return false end
    self.inviteGuild={at=GetTime(),guild=self:ManagementGuildKey(),members=members};return true
end
function M:RequestInviteGuild()
    if GuildRoster and GetTime()>=(self.nextInviteGuildRequest or 0)then self.nextInviteGuildRequest=GetTime()+15;GuildRoster();return true end
end
-- Bounded, session-only request status. Passwords and chat contents are not logged.
function M:InviteReport(name,channel,status,reason)
    local key=self:InviteNameKey(name);if not key then return end
    self.inviteActivity=self.inviteActivity or {};local row
    for _,r in ipairs(self.inviteActivity)do if r.key==key then row=r;break end end
    if not row then row={key=key,name=name};table.insert(self.inviteActivity,1,row);if #self.inviteActivity>32 then table.remove(self.inviteActivity)end end
    row.channel=channel or row.channel;row.status=status;row.reason=reason;row.at=GetTime()
end
function M:InviteReason(reason)
    local text={guild_unknown={"Waiting for guild data","Guildadat frissítésére vár"},level_unknown={"Level unknown; waiting for observed data","Szint ismeretlen; megfigyelt adatra vár"},
        level={"Below the minimum level","A minimum szint alatt"},rank={"Guild rank excluded","A guildrang nincs engedélyezve"},sender={"Sender not allowed","A feladó nincs engedélyezve"},channel={"Channel disabled","A csatorna tiltott"},
        denied={"Ignored sender","Tiltott feladó"},outside_premade={"Character is outside the active Premade","A karakter nincs az aktív Premade-ben"},rights={"Invite authority unavailable","Nincs meghívási jog"},
        queued={"Queued","Meghívási sorban"},pending={"Invitation pending","Meghívva; válaszra vár"},member={"Joined","Csatlakozott"},full={"Waiting for a free raid place","Szabad raidhelyre vár"},
        rate_limit={"Invite rate limit","Meghívási korlát"},expired={"Data not confirmed before timeout","Az adat nem igazolódott az időkorláton belül"},changed={"Invite settings changed","A meghívási feltételek megváltoztak"},
        UNCONFIRMED={"Invitation not confirmed","A meghívás nem igazolódott"},DECLINED={"Invitation declined","A meghívást elutasította"},IN_GROUP={"Already in another group","Már másik groupban van"},OFFLINE={"Offline","Offline"},UNKNOWN_PLAYER={"Unknown character","Ismeretlen karakter"}}
    local t=text[reason];return t and self:Text(t[1],t[2])or tostring(reason or "")
end
function M:WaitInviteAuthorization(name,channel,reason,auth)
    local key=self:InviteNameKey(name);if not key then return false end
    local p=self:InviteSettings();self.inviteAuthWait=self.inviteAuthWait or {}
    for _,r in ipairs(self.inviteAuthWait)do if r.key==key then return true end end
    if #self.inviteAuthWait>=32 then self:InviteReport(name,channel,"REJECTED","rate_limit");return false end
    self.inviteAuthWait[#self.inviteAuthWait+1]={key=key,name=name,channel=channel,expires=auth and auth.expires or GetTime()+45,password=p.password,guild=self:ManagementGuildKey()}
    self:InviteReport(name,channel,"WAITING",reason);self:RequestInviteGuild();return true
end
function M:InviteNameListed(list,name)
    local key=self:InviteNameKey(name);if not key then return false end
    for token in tostring(list or ""):gmatch("[^%s,;]+")do if self:InviteNameKey(token)==key then return true end end
    return false
end
function M:InviteFriends()
    if self.inviteFriends then return self.inviteFriends end
    local out={};for i=1,(GetNumFriends and GetNumFriends()or 0)do local name,level=GetFriendInfo(i);local key=self:InviteNameKey(name);if key then out[key]={level=level}end end
    self.inviteFriends=out;return out
end
function M:InviteSenderAllowed(name,channel)
    local p=self:InviteSettings();local key=self:InviteNameKey(name);if not key then return false,"name"end
    if IsIgnored and IsIgnored(name)then return false,"denied"end
    local r=self:InviteGuildFresh()and self.inviteGuild.members[key]
    local rankOK=r and(not p.rankFilter or p.ranks[(r.rank or 99)+1])
    local friendRecord=self:InviteFriends()[key];local friend=p.friends and friendRecord
    if channel=="GUILD"then
        if not p.guildChat or not p.guild then return false,"channel"end
        if not r then return false,"guild_unknown"end
        if not rankOK then return false,"rank"end
    else
        if channel~="WHISPER"or not p.whisper then return false,"channel"end
        if not(p.guild and rankOK or friend or p.anyone)then
            return false,p.guild and not self:InviteGuildFresh()and "guild_unknown"or "sender"
        end
    end
    local level=tonumber(r and r.level or friendRecord and friendRecord.level)
    if (p.minimumLevel or 1)>1 then
        if not level or level<1 then return false,p.guild and not self:InviteGuildFresh()and "guild_unknown"or "level_unknown"end
        if level<p.minimumLevel then return false,"level"end
    end
    if self.premadeSession then
        local found=false;for _,s in ipairs(self.premadeSession.plan.slots)do if self:InviteNameKey(s.characterName)==key then found=true end end
        if not found then return false,"outside_premade"end
    end
    return true
end
function M:InviteMessageMatches(msg)
    local p=self:InviteSettings();return trim(p.password)~=""and trim(msg)==p.password
end
function M:SetAutoInvite(enabled)
    if enabled and self.whisper and self.whisper:TokenConflict(self:InviteSettings().password)then return false,self:Text("This invitation word is reserved by a whisper command.","Ezt a meghívási szót egy whisper parancs használja.")end
    if enabled and(not self:CanInvitePlayers(true)or InCombatLockdown()or self.raidOperation)then return false,"Leader required outside combat"end
    self.autoInviteEnabled=enabled and true or false;self.inviteAuthWait={}
    if enabled then self:RefreshInviteGuild(false);self:RequestInviteGuild()else self:CancelInviteSource("chat")end
    self:UpdateRaidServiceEvents();self:RefreshWorkspace("management");return true
end
function M:HandleInviteChat(channel,msg,name)
    if not self.autoInviteEnabled or not self:InviteMessageMatches(msg)then return end
    if self.whisper and self.whisper:TokenConflict(self:InviteSettings().password)then return end
    local key=self:InviteNameKey(name);if not key then return end
    if not self:CanInvitePlayers(true)then self:InviteReport(name,channel,"REJECTED","rights");return end
    self.inviteChatAt=self.inviteChatAt or {};if GetTime()-(self.inviteChatAt[key]or -100)<5 then return end;self.inviteChatAt[key]=GetTime()
    local allowed,why=self:InviteSenderAllowed(name,channel)
    if allowed then return self:QueuePlayerInvite(name,"chat",self:InviteSettings().maximum,{channel=channel,password=self:InviteSettings().password})end
    if why=="guild_unknown"or why=="level_unknown"then return self:WaitInviteAuthorization(name,channel,why)end
    self:InviteReport(name,channel,"REJECTED",why)
end
function M:QueuePlayerInvite(name,source,maximum,auth)
    local key=self:InviteNameKey(name);if not key or not self:CanInvitePlayers(source=="premade"or source=="chat")then return false,"rights/name"end
    if self:InviteMemberUnit(name)then if source=="chat"then self:InviteReport(name,auth and auth.channel,"JOINED","member")end;return true,"member"end
    self.inviteQueue=self.inviteQueue or {};self.invitePending=self.invitePending or {};self.inviteLast=self.inviteLast or {}
    if self.invitePending[key]then self.invitePending[key].sources[source]=true;return true,"pending"end
    for _,r in ipairs(self.inviteQueue)do if r.key==key then r.sources[source]=true;if auth then r.chat=auth end;r.maximum=math.min(r.maximum,tonumber(maximum)or 40);if source=="chat"then self:InviteReport(name,auth and auth.channel,"QUEUED","queued")end;return true,"queued"end end
    if #self.inviteQueue>=64 or GetTime()-(self.inviteLast[key]or -100)<30 then if source=="chat"then self:InviteReport(name,auth and auth.channel,"REJECTED","rate_limit")end;return false,"rate_limit"end
    self.inviteQueue[#self.inviteQueue+1]={name=name,key=key,sources={[source]=true},maximum=math.max(2,math.min(40,tonumber(maximum)or 40)),guild=self:ManagementGuildKey(),chat=auth}
    if source=="chat"then self:InviteReport(name,auth and auth.channel,"QUEUED","queued")end
    self:UpdateRaidServiceEvents();return true
end
function M:CancelInviteSource(source)
    for i=#(self.inviteQueue or {}),1,-1 do local r=self.inviteQueue[i];r.sources[source]=nil;if not next(r.sources)then table.remove(self.inviteQueue,i)end end
    for _,r in pairs(self.invitePending or {})do r.sources[source]=nil end
    if self.inviteRaidSources then self.inviteRaidSources[source]=nil;if not next(self.inviteRaidSources)then self.inviteRaidSources=nil;self.inviteNeedRaid=nil end end
    -- Already-sent invitations remain pending, but no longer authorize another action.
end
function M:InvitationTick(now)
    if not self.autoInviteEnabled and not self.premadeSession and not self.raidOperation and not next(self.invitePending or {})and #(self.inviteQueue or {})==0 then return end
    if not self:CanInvitePlayers(true)then
        if self.autoInviteEnabled then self:SetAutoInvite(false)end
        if self.premadeSession then self:StopPremade()end
    end
    if self.premadeSession and now>=(self.nextPremadeCheck or 0)then self.nextPremadeCheck=now+1;self:UpdatePremadeInvitations()end
    for key,p in pairs(self.invitePending or {})do
        if self:InviteMemberUnit(p.name)then self.invitePending[key]=nil;self:InviteReport(p.name,nil,"JOINED","member")
        elseif now>=p.expires then self.invitePending[key]=nil;self.inviteResults=self.inviteResults or {};self.inviteResults[key]="UNCONFIRMED";self:InviteReport(p.name,nil,"UNCONFIRMED","UNCONFIRMED")end
    end
    if self.inviteAuthWait then for i=#self.inviteAuthWait,1,-1 do local r=self.inviteAuthWait[i]
        local p=self:InviteSettings()
        if not self.autoInviteEnabled or r.password~=p.password or r.guild~=self:ManagementGuildKey()then self:InviteReport(r.name,r.channel,"CANCELLED","changed");table.remove(self.inviteAuthWait,i)
        elseif now>=r.expires then self:InviteReport(r.name,r.channel,"UNCONFIRMED","expired");table.remove(self.inviteAuthWait,i)
        else local allowed,why=self:InviteSenderAllowed(r.name,r.channel)
            if allowed then self:QueuePlayerInvite(r.name,"chat",p.maximum,{channel=r.channel,password=r.password,expires=r.expires});table.remove(self.inviteAuthWait,i)
            elseif why=="guild_unknown"or why=="level_unknown"then self:InviteReport(r.name,r.channel,"WAITING",why);self:RequestInviteGuild()
            else self:InviteReport(r.name,r.channel,"REJECTED",why);table.remove(self.inviteAuthWait,i)end
        end
    end end
    local count,raid=self:InviteGroupSize()
    if self.inviteConverting and raid then self.inviteConverting=nil end
    if self.inviteNeedRaid and next(self.inviteRaidSources or {})and not raid and count>1 and self:CanInvitePlayers(true)and not InCombatLockdown()then
        if not self.inviteConverting then self.inviteConverting=now;ConvertToRaid()elseif now-self.inviteConverting>10 then self.managementStatus="Raid conversion not confirmed";self.inviteConverting=nil;self.inviteNeedRaid=nil end
        return
    end
    if raid then self.inviteNeedRaid=nil;self.inviteRaidSources=nil end
    if InCombatLockdown()or self.inviteConverting or self.raidOperation and self.raidOperation.phase=="disband"or now<(self.nextPlayerInvite or 0)then return end
    local queue=self.inviteQueue;if not queue or #queue==0 then return end
    local r=queue[1]
    if r.sources.chat then r.maximum=math.min(r.maximum,self:InviteSettings().maximum)end
    if r.sources.chat and r.chat then
        local valid=self.autoInviteEnabled and r.chat.password==self:InviteSettings().password
        local allowed,why;if valid then allowed,why=self:InviteSenderAllowed(r.name,r.chat.channel)else why="changed"end
        if not allowed then
            r.sources.chat=nil
            if why=="guild_unknown"or why=="level_unknown"then self:WaitInviteAuthorization(r.name,r.chat.channel,why,r.chat)else self:InviteReport(r.name,r.chat.channel,"REJECTED",why)end
            if not next(r.sources)then table.remove(queue,1);return end
        end
    end
    if self.premadeSession then
        r.maximum=math.min(r.maximum,self.premadeSession.plan.size)
        if r.sources.chat then
            local allowed=false;for _,s in ipairs(self.premadeSession.plan.slots)do if self:InviteNameKey(s.characterName)==r.key then allowed=true end end
            if not allowed then r.sources.chat=nil;if not next(r.sources)then table.remove(queue,1);return end end
        end
    end
    if r.guild~=self:ManagementGuildKey()or not self:CanInvitePlayers(r.sources.premade or r.sources.chat)then table.remove(queue,1);return end
    if self:InviteMemberUnit(r.name)then table.remove(queue,1);return end
    local pending=0;for _ in pairs(self.invitePending)do pending=pending+1 end
    if count+pending>=r.maximum or not raid and count+pending>=5 then if r.sources.chat then self:InviteReport(r.name,r.chat and r.chat.channel,"WAITING","full")end;return end
    if InviteUnit then
        self.invitePending[r.key]={name=r.name,expires=now+30,sources=r.sources};self.inviteLast[r.key]=now;self.nextPlayerInvite=now+1
        table.remove(queue,1);self.inviteNeedRaid=true;self.inviteRaidSources=self.inviteRaidSources or {}
        for source in pairs(r.sources)do self.inviteRaidSources[source]=true end
        self:InviteReport(r.name,r.chat and r.chat.channel or r.sources.premade and "Premade"or "Manual","INVITED","pending")
        InviteUnit(r.name)
    end
end
function M:GroupRosterSnapshot()
    local out={};local n,raid=self:InviteGroupSize()
    for i=1,(raid and n or n-1)do
        local unit=(raid and "raid"or "party")..i;local name=UnitName(unit)
        if name and self:InviteNameKey(name)~=self:InviteNameKey(UnitName("player"))and not(UnitIsUnit and UnitIsUnit(unit,"player"))then
            local rank,group,mt;if raid then local _,r,g,_,_,_,_,_,_,assignment=GetRaidRosterInfo(i);rank=r;group=g;mt=assignment=="MAINTANK"end
            out[#out+1]={name=name,rank=rank,group=group,mainTank=mt}
        end
    end
    return out
end
function M:PrepareRaidOperation(kind)
    if kind~="missing"and kind~="reinvite"and kind~="disband"and kind~="demote"then return false end
    if InCombatLockdown()or self.active or self.groupCombat or not self:CanInvitePlayers(kind~="missing")then return false,"Rights/combat"end
    local list=kind=="missing"and self:ManagementSettings().lastRoster or self:GroupRosterSnapshot()
    if not list or #list==0 then return false,"No saved roster"end
    self.raidOperationPreview={kind=kind,roster=self:Copy(list),guild=self:ManagementGuildKey(),at=GetTime()};return true
end
function M:StartRaidOperation()
    local p=self.raidOperationPreview
    if not p or self.raidOperation or GetTime()-p.at>120 or p.guild~=self:ManagementGuildKey()or InCombatLockdown()or self.active or self.groupCombat or not self:CanInvitePlayers(p.kind~="missing")then return false,"Preview expired / rights / combat"end
    if p.kind~="missing"and next(self.invitePending or {})then return false,"Wait for pending invitations"end
    self.raidOperationPreview=nil
    if p.kind=="missing"then for _,r in ipairs(p.roster)do if not self:InviteMemberUnit(r.name)then self:QueuePlayerInvite(r.name,"manual",40)end end;return true end
    self:SetAutoInvite(false);self:StopPremade();self:CancelInviteSource("manual")
    if p.kind=="reinvite"or p.kind=="disband"then self:ManagementSettings().lastRoster=self:Copy(p.roster)end
    p.index=1;p.phase="disband";p.next=GetTime();p.started=p.next;self.raidOperation=p;self:UpdateRaidServiceEvents();return true
end
function M:StopRaidOperation()
    self.reinviteMT=nil;if self.InvalidatePremadeMT then self:InvalidatePremadeMT()end
    self.raidOperation=nil;self.raidOperationPreview=nil;self:CancelInviteSource("reinvite");self:UpdateRaidServiceEvents()
end
function M:RaidOperationTick(now)
    local op=self.raidOperation;if not op or now<(op.next or 0)then return end
    if InCombatLockdown()or self.active or self.groupCombat then return end
    if op.guild~=self:ManagementGuildKey()or not self:CanInvitePlayers(true)then self:StopRaidOperation();return end
    if now-op.started>180 then self.managementStatus="Operation timed out; use missing-member invite";self:StopRaidOperation();return end
    op.next=now+.4
    if op.phase=="disband"then
        local r=op.roster[op.index]
        if r then
            op.index=op.index+1;local unit=self:InviteMemberUnit(r.name)
            if unit and not(UnitIsUnit and UnitIsUnit(unit,"player"))then
                if op.kind=="demote"then if r.rank==1 and DemoteAssistant then DemoteAssistant(r.name)end
                elseif UninviteUnit then UninviteUnit(r.name)end
            end
        else
            if op.kind~="demote"then for _,entry in ipairs(op.roster)do if self:InviteMemberUnit(entry.name)then return end end end
            if op.kind~="reinvite"then self.managementStatus="Operation finished";self:StopRaidOperation();return end
            local count=self:InviteGroupSize();if count>1 then return end
            op.phase="invite";for _,entry in ipairs(op.roster)do self:QueuePlayerInvite(entry.name,"reinvite",40)end
        end
    elseif op.phase=="invite"then
        local missing=0;for _,r in ipairs(op.roster)do local unit=self:InviteMemberUnit(r.name)
            if not unit then missing=missing+1
            elseif op.restore then
                op.restored=op.restored or {};local guid=UnitGUID(unit)
                if guid and not op.restored[guid]then
                    local index=tonumber(unit:match("^raid(%d+)$"))
                    if index then
                        if r.group and SetRaidSubgroup then SetRaidSubgroup(index,r.group)end
                        if r.rank==1 and PromoteToAssistant then PromoteToAssistant(r.name)end
                        -- Native MT restoration requires the secure UI action.
                        op.restored[guid]=true
                    end
                end
            end
        end
        if missing==0 then
            if op.restore then
                if not self.reinviteMT then
                    local slots={};for _,r in ipairs(op.roster)do slots[#slots+1]={characterName=r.name,role=r.mainTank and'TANK'or'DPS',mainTank=r.mainTank}end
                    self.reinviteMT={plan={slots=slots},guild=op.guild,started=op.started}
                end
                self:PreparePremadeMT(self.reinviteMT)
                if not self:NativeMTConfirmed(self.reinviteMT)then self.managementStatus=self:Text('Apply Main Tank in AutoInvite','Alkalmazd a Main Tank jelölést az AutoInvite ablakban');return end
            end
            self.managementStatus="Reinvite completed";self:StopRaidOperation()
        end
    end
end
function M:InviteSystemMessage(message)
    if type(message)~="string"then return end
    for _,item in ipairs({{"ERR_DECLINE_GROUP_S","DECLINED"},{"ERR_ALREADY_IN_GROUP_S","IN_GROUP"},{"ERR_PLAYER_OFFLINE_S","OFFLINE"},{"ERR_BAD_PLAYER_NAME_S","UNKNOWN_PLAYER"}})do
        local template=_G[item[1]]
        if type(template)=="string"and template:find("%s",1,true)then
            local pattern=template:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])","%%%1"):gsub("%%%%s","(.+)")
            local name=message:match("^"..pattern.."$");local key=self:InviteNameKey(name)
            if key and self.invitePending and self.invitePending[key]then
                self.invitePending[key]=nil;self.inviteResults=self.inviteResults or {};self.inviteResults[key]=item[2];self:InviteReport(name,nil,item[2],item[2]);return
            end
        end
    end
end
