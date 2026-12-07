local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local tankClass={WARRIOR=true,PALADIN=true,DEATHKNIGHT=true,DRUID=true}
local healClass={PRIEST=true,PALADIN=true,SHAMAN=true,DRUID=true}
local valid={TANK=true,HEAL=true,DPS=true}
local function normalize(v) return ({TANK="TANK",MAINTANK="TANK",tank="TANK",HEAL="HEAL",HEALER="HEAL",healer="HEAL",DPS="DPS",DAMAGER="DPS",melee="DPS",caster="DPS"})[v] end
function M:RoleAllowed(r,role)
    return r and (role=="AUTO" or role=="DPS" or role=="TANK" and tankClass[r.class] or role=="HEAL" and healClass[r.class]) and true or false
end
function M:AttachRoleService()
    local lib=LibStub and LibStub("LibGroupTalents-1.0",true)
    if not lib or lib==self.roleLibrary or type(lib.GetUnitRole)~="function" then return end
    self.roleLibrary=lib
    if type(lib.RegisterCallback)=="function" then
        lib.RegisterCallback(self,"LibGroupTalents_RoleChange","GroupTalentRoleChanged")
    end
    return true
end
function M:GroupTalentRoleChanged(_,guid)
    if not self.raidSetup and self.roster[guid] then self:RefreshGroupRoles() end
end
function M:GroupRoleOwnerChanged()
    local old=self.roleRemote
    if not old or self.configOwner~=self.leaderGUID or not self.configOwnerToken then return end
    local epoch,serial=self.configOwnerToken:match("^(%d+):(%d+):")
    if tonumber(epoch)~=old.epoch or tonumber(serial)~=old.serial then
        self.groupRoleOverrides=nil;self.groupMainTank=nil;self.roleRemote=nil;self.roleIncoming=nil;self.roleRequestAt=GetTime()+.5;self:RefreshGroupRoles()
    end
end
function M:RoleTalent(r,id)
    local ranks=r.inspect and r.inspect.ranks
    if type(ranks)=="table" then local n=ranks[id] or ranks[tostring(id)];if type(n)=="number" then return n>0 end end
    if r.unit=="player" and GetTalentInfo and GetNumTalents then
        local wanted=GetSpellInfo(id)
        for tab=1,3 do for i=1,GetNumTalents(tab) do local name,_,_,_,rank=GetTalentInfo(tab,i);if wanted and name==wanted then return (rank or 0)>0 end end end
    end
    return false
end
function M:ResolveGroupRole(guid,r,native)
    local override=self.localGroupRole and guid==self.selfGUID and self.localGroupRole or self.groupRoleOverrides and self.groupRoleOverrides[guid]
    if override and self:RoleAllowed(r,override) then return override,guid==self.selfGUID and self.localGroupRole and "local" or "manual" end
    self.roleMemory=self.roleMemory or {}
    local build=r.inspect and tostring(r.inspect.activeGroup)..":"..tostring(r.inspect.points) or r.spec
    local function remember(role,source) self.roleMemory[guid]={role=role,class=r.class,build=build};return role,source end
    native=normalize(native);if native then return remember(native,r.nativeMainTank and "native MT" or "native") end
    local paladinRole=self.db and self.db.paladins and self.db.paladins.roles and self.db.paladins.roles[r.name]
    local manual=({PROT="TANK",TANK="TANK",HEAL="HEAL",HEALER="HEAL",RET="DPS",CASTER="DPS",MELEE="DPS"})[paladinRole]
    if manual and self:RoleAllowed(r,manual) then return manual,"Paladin override" end
    local lib=self.roleLibrary
    if lib and r.unit then local ok,result=pcall(lib.GetUnitRole,lib,r.unit);local role=ok and normalize(result);if role then return remember(role,"talents") end end
    local spec=self:UtilitySpec(r);local role
    if r.class=="DEATHKNIGHT" then
        local score=0;for _,id in ipairs({49182,49042,55129}) do if self:RoleTalent(r,id) then score=score+1 end end
        if score>=2 then role="TANK" end
    elseif r.class=="DRUID" and spec=="FERAL" then
        if self:RoleTalent(r,33853) and self:RoleTalent(r,57873) then role="TANK" end
    elseif (r.class=="PALADIN" or r.class=="WARRIOR") and spec=="PROT" then role="TANK"
    elseif r.class=="PALADIN" and spec=="HOLY" or r.class=="PRIEST" and (spec=="DISC" or spec=="HOLY") or (r.class=="DRUID" or r.class=="SHAMAN") and spec=="RESTO" then role="HEAL"
    elseif r.class=="MAGE" or r.class=="WARLOCK" or r.class=="ROGUE" or r.class=="HUNTER" then role="DPS" end
    self.roleMemory=self.roleMemory or {};local old=self.roleMemory[guid]
    if role then self.roleMemory[guid]={role=role,class=r.class,build=build};return role,"talents" end
    if old and old.class==r.class and (not build or not old.build or build==old.build) then return old.role,"last known" end
    return nil,"unknown"
end
function M:RefreshGroupRoles()
    if self.raidSetup then return end
    local changed=false
    for guid,r in pairs(self.authorityRoster or self.roster) do
        local role,source=self:ResolveGroupRole(guid,r,r.nativeRole)
        local mt=self.groupMainTank and self.groupMainTank~="" and guid==self.groupMainTank or not self.groupMainTank and r.nativeMainTank or false
        if r.role~=role or r.roleSource~=source or (r.mainTank and true or false)~=mt then changed=true end
        r.role=role;r.roleSource=source;r.mainTank=mt
    end
    if changed then self.planViewDirty=true;self.inlineCache=nil;self.buffPlanDirty=true;self:QueuePaladinRefresh(true);self:Dirty() end
    return changed
end
function M:RoleRosterChanged(oldKind,oldLeader)
    self:AttachRoleService()
    if oldKind and oldKind~=self.rosterKind or oldLeader and oldLeader~=self.leaderGUID then
        self.groupRoleOverrides=nil;self.groupMainTank=nil;self.roleIncoming=nil;self.roleRemote=nil;self.localGroupRole=nil
    end
    for guid in pairs(self.roleMemory or {}) do if not self.roster[guid] then self.roleMemory[guid]=nil end end
    for guid in pairs(self.groupRoleOverrides or {}) do if not self.roster[guid] then self.groupRoleOverrides[guid]=nil end end
    if self.groupMainTank and not self.roster[self.groupMainTank] then self.groupMainTank=nil end
    self:RefreshGroupRoles()
    if next(self.groupRoleOverrides or {}) or self.roleRemote then self.roleRequestAt=GetTime()+.5 end
end
function M:CanEditGroupRole(guid)
    return self.raidSetup~=nil or self.db.enabled and not InCombatLockdown() and not self.active and not self.groupCombat and (guid==self.selfGUID or self:GroupController())
end
function M:SetGroupRole(guid,role,mainTank)
    local roster=self:SetupData();local r=roster[guid]
    if not r or not self:CanEditGroupRole(guid) or not self:RoleAllowed(r,role) then return false end
    if mainTank and (not tankClass[r.class] or not self:GroupController()) then return false end
    if self.raidSetup then
        r.sampleRole=r.sampleRole or r.role
        r.role=role=="AUTO" and (r.sampleRole or r.role) or role;r.roleSource="sample"
        if mainTank then for g,p in pairs(roster) do p.mainTank=g==guid end;r.role="TANK" end
        self.planViewDirty=true;self:Dirty();return true
    end
    if not self:GroupController() then self.localGroupRole=role~="AUTO" and role or nil;self:RefreshGroupRoles();return true end
    if self.selfGUID~=self.leaderGUID and self:GroupChannel() then
        return self:QueueAux("MRCroles",table.concat({"P",self.roleRemote and self.roleRemote.revision or 0,guid,role,mainTank and 1 or 0},"|"),"WHISPER",self.roster[self.leaderGUID].name)
    end
    self.groupRoleOverrides=self.groupRoleOverrides or {};self.groupRoleOverrides[guid]=role~="AUTO" and role or nil
    if mainTank then self.groupMainTank=guid;self.groupRoleOverrides[guid]="TANK" end
    self:RefreshGroupRoles();self:SendGroupRoles();return true
end
function M:SendGroupRoles(target)
    if self.selfGUID~=self.leaderGUID or self.raidSetup or InCombatLockdown() then return false end
    local channel=target and "WHISPER" or self:GroupChannel();if not channel then return true end
    self.roleRevision=(self.roleRevision or 0)+1;local rev=self.roleRevision;local token=tostring(self.epoch)..":"..tostring(self.db.serial)
    local rows={};for guid,role in pairs(self.groupRoleOverrides or {}) do if self.roster[guid] then rows[#rows+1]=guid..":"..role end end;table.sort(rows)
    local n=#rows;if n>40 then return false end
    if #(self.auxQueue or {})+n+2>128 then self.roleRequestAt=GetTime()+2;return false end
    self:QueueAux("MRCroles",table.concat({"B",token,rev,n,self.groupMainTank or ""},"|"),channel,target)
    for _,row in ipairs(rows) do self:QueueAux("MRCroles",table.concat({"R",token,rev,row},"|"),channel,target) end
    self:QueueAux("MRCroles",table.concat({"E",token,rev,n},"|"),channel,target)
    return true
end
function M:ClearGroupMainTank()
    if not self:GroupController() or not self:CanEditGroupRole(self.selfGUID) then return false end
    if self.raidSetup then for _,r in pairs(self:SetupData())do r.mainTank=nil end;self:Dirty();return true end
    if self.selfGUID~=self.leaderGUID and self:GroupChannel() then return self:QueueAux("MRCroles","M|"..tostring(self.roleRemote and self.roleRemote.revision or 0),"WHISPER",self.roster[self.leaderGUID].name) end
    self.groupMainTank=nil;self:RefreshGroupRoles();self:SendGroupRoles();return true
end
function M:ReceiveGroupRoles(msg,sender,channel)
    if self.raidSetup or not self.db.enabled or type(msg)~="string" or #msg>240 then return false end
    local guid=self:GroupMember(sender);if not guid or guid==self.selfGUID then return false end
    if channel~=self:GroupChannel() and channel~="WHISPER" then return false end
    local a={};for s in (msg.."|"):gmatch("(.-)|") do a[#a+1]=s end
    if a[1]=="Q" and #a==1 and self.selfGUID==self.leaderGUID then
        self.roleQueries=self.roleQueries or {};if GetTime()<(self.roleQueries[guid] or 0) then return false end;self.roleQueries[guid]=GetTime()+5;return self:SendGroupRoles(sender)
    elseif a[1]=="M" and #a==2 and self.selfGUID==self.leaderGUID and self:GroupController(guid) then
        if tonumber(a[2])~=(self.roleRevision or 0) then self:SendGroupRoles(sender);return false end
        return self:ClearGroupMainTank()
    elseif a[1]=="P" and #a==5 and self.selfGUID==self.leaderGUID and self:GroupController(guid) then
        if tonumber(a[2])~=(self.roleRevision or 0) then self:SendGroupRoles(sender);return false end
        return self:SetGroupRole(a[3],a[4],a[5]=="1")
    end
    if guid~=self.leaderGUID then return false end
    local rev=tonumber(a[3]);local epoch,serial=tostring(a[2]):match("^(%d+):(%d+)$");epoch=tonumber(epoch);serial=tonumber(serial)
    if not epoch or not serial or not rev or rev%1~=0 or rev<1 or rev>1e9 then return false end
    if self.configOwner==self.leaderGUID and self.configOwnerToken then local e,s=self.configOwnerToken:match("^(%d+):(%d+):");if tonumber(e)~=epoch or tonumber(s)~=serial then return false end end
    local old=self.roleRemote
    if old and (epoch<old.epoch or epoch==old.epoch and (serial<old.serial or serial==old.serial and rev<=old.revision)) then return false end
    if a[1]=="B" and #a==5 then
        local n=tonumber(a[4]);if not n or n%1~=0 or n<0 or n>40 or a[5]~="" and not self.roster[a[5]] then return false end
        self.roleIncoming={token=a[2],revision=rev,count=n,mainTank=a[5],roles={},received=0,at=GetTime(),epoch=epoch,serial=serial,guid=guid};return true
    end
    local p=self.roleIncoming;if not p or p.guid~=guid or p.token~=a[2] or p.revision~=rev or GetTime()-p.at>20 then return false end
    if a[1]=="R" and #a==4 then
        local target,role=a[4]:match("^(.-):([A-Z]+)$");local r=target and self.roster[target]
        if not r or p.roles[target] or not valid[role] or not self:RoleAllowed(r,role) or p.received>=p.count then self.roleIncoming=nil;return false end
        p.roles[target]=role;p.received=p.received+1;return true
    elseif a[1]=="E" and #a==4 and tonumber(a[4])==p.count and p.received==p.count then
        if p.mainTank~="" and p.roles[p.mainTank]~="TANK" then self.roleIncoming=nil;return false end
        self.groupRoleOverrides=p.roles;self.groupMainTank=p.mainTank~="" and p.mainTank or nil;self.roleRemote=p;self.roleIncoming=nil;self:RefreshGroupRoles();return true
    end
    return false
end
function M:GroupRoleTick(now)
    if self.roleIncoming and now-self.roleIncoming.at>20 then self.roleIncoming=nil end
    if self.roleRequestAt and now>=self.roleRequestAt and not InCombatLockdown() then
        self.roleRequestAt=nil
        if self.selfGUID==self.leaderGUID then self:SendGroupRoles()
        elseif self.leaderGUID and self.roster[self.leaderGUID] then self:QueueAux("MRCroles","Q","WHISPER",self.roster[self.leaderGUID].name) end
    end
end
function M:GroupRoleOptions()
    local args={note={type="description",order=0,name=function() if self.selfGUID~=self.leaderGUID and self.leaderGUID and GetTime()>(self.roleUIRequestAt or 0) then self.roleUIRequestAt=GetTime()+10;self.roleRequestAt=GetTime() end;return self:Text("Auto reads native roles and available talent evidence. Manual changes affect this group; Blood/Feral alone is not a tank role.","Auto: natív szerep és elérhető talentadat. A kézi szerep ehhez a csoporthoz szól; Blood/Feral önmagában nem tank.")end}}
    args.autoTank={type="execute",order=.5,name=function() return __m("Main tank: Auto") end,disabled=function()return not self:GroupController() or not self:CanEditGroupRole(self.selfGUID)end,func=function()self:ClearGroupMainTank();self:InstallOptions()end}
    local members={};for guid,r in pairs(self:SetupData()) do members[#members+1]={guid=guid,r=r} end;table.sort(members,function(a,b)return a.r.name<b.r.name end)
    for i,p in ipairs(members) do local guid,r=p.guid,p.r
        args[guid]={type="group",inline=true,name=r.name.." - "..r.class,order=i,args={
            role={type="select",order=1,name=self:Text("Role","Szerep"),disabled=function() return not self:CanEditGroupRole(guid) end,
                values=function() local v={AUTO="Auto",DPS="DPS"};if tankClass[r.class] then v.TANK="Tank" end;if healClass[r.class] then v.HEAL="Healer" end;return v end,
                get=function() return self.raidSetup and r.role or guid==self.selfGUID and self.localGroupRole or self.groupRoleOverrides and self.groupRoleOverrides[guid] or "AUTO" end,
                set=function(_,v) self:SetGroupRole(guid,v);self:InstallOptions() end},
            source={type="description",order=2,name=function()return (r.role or "?").." | "..(r.roleSource or "sample") end},
            tank={type="execute",order=3,name=function() return __m("Main tank") end,hidden=not tankClass[r.class],disabled=function()return not self:CanEditGroupRole(guid) or not self:GroupController() end,
                func=function()self:SetGroupRole(guid,"TANK",true);self:InstallOptions()end}}}
    end
    return {type="group",name=self:Text("Group roles / Main tank","Csoportszerepek / Main tank"),order=1.6,args=args}
end
