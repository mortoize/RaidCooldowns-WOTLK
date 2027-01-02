-- Raid leader owns the plan. No secure actions are rewritten in combat.
local M=MortoizesRaidCooldowns
local ranks={A={1008,8455,10169,10170,27130,33946,43017},D={604,8450,8451,10173,10174,33944,43015}}
local spells={A=43017,D=43015}
local names={A="Amplify Magic",D="Dampen Magic"}
local function valid(r) return r and r.online and not r.dead end
local function tank(r) return r.mainTank or r.role=="TANK" or r.role=="MAINTANK" end
function M:MagicSettings(boss,mode,write)
    local db=self.db
    local key=tostring(boss)..":"..tostring(mode)
    local cfg=db.magicPlans and db.magicPlans[key]
    if not cfg then
        cfg={raid=boss=="Deathbringer" and "A" or "-",tranq=true,overrides={},pins={},exclude={},order=""}
        if write then db.magicPlans=db.magicPlans or {};db.magicPlans[key]=cfg end
    end
    return cfg
end
function M:MagicChoice(cfg,r)
    local o=cfg.overrides
    local role=tank(r) and "TANK" or r.role
    if role=="HEALER" then role="HEAL" end
    if role=="DPS" or role=="DAMAGER" then role=self:PremadeDPSKind(r.class,r.spec or self:UtilitySpec(r)) end
    local personal=o["@"..r.name]
    local choice=personal or o[role] or o["G"..(r.subgroup or 1)] or cfg.raid
    if choice=="D" and tank(r) and not personal then return "-" end
    return choice
end
-- Names are immutable within a single synchronous panel pass. Never
-- share aura data, eligibility, owner decisions or missing lookups here.
function M:MagicStatus(guid,r,choice,now,snapshot,visible,passNames)
    if not choice or choice=="-" then return "na" end
    if not valid(r) or not r.unit or UnitGUID(r.unit)~=guid then return "unknown" end
    local meter=self.LabMeter and self.LabMeter()
    if meter then
        self.LabCount(meter,"magicRequest")
        if snapshot then self.LabCount(meter,"magicPassed") end
    end
    if not snapshot then
        local cache=self.magicScan and self.magicScan[guid]
        if cache and cache.unit==r.unit and cache.at==now then snapshot,visible=cache.snapshot,cache.visible;if meter then self.LabCount(meter,"magicHit") end
        else
            if meter then self.LabCount(meter,"magicScan") end
            snapshot,visible=self:ReadyBuffSnapshot(r)
            if self.magicScan then self.magicScan[guid]={unit=r.unit,at=now,snapshot=snapshot,visible=visible} end
        end
    end
    if not visible or UnitGUID(r.unit)~=guid then return "unknown" end
    local found,buff
    for kind,list in pairs(ranks) do
        -- Highest live rank won the former ascending scan. Keep checking
        -- both kinds and the ambiguous name-only fallback after a match.
        for i=#list,1,-1 do
            local a=snapshot[list[i]]
            if a and (not a.expires or a.expires==0 or a.expires>now) then
                if found and found~=kind then return "unknown" end
                found,buff=kind,a
                break
            end
        end
        local id=spells[kind]
        local n=passNames and passNames[id]
        if not n then
            if self.WrathSpellName then n=self:WrathSpellName(id) else n=GetSpellInfo(id) end
            if passNames and n and n~="" then passNames[id]=n end
        end
        if n and snapshot[n] and not snapshot[n].id then return "unknown" end
    end
    if not found then return choice=="N" and "present" or "missing" end
    if found~=choice then return "conflict",buff end
    if buff.id~=spells[choice] then return "low",buff end
    if buff.expires and buff.expires>0 and buff.expires-now<(self.db.magicRefresh or 300) then return "expiring",buff end
    return "present",buff
end
local function wants(state) return state=="low" or state=="expiring" or state=="missing" or state=="conflict" end
function M:MagicSend(msg,urgent)
    if self.simulation or self.raidSetup or self.rosterKind~="raid" or not self.db.enabled or #msg>240 then return end
    if urgent then
        if self.WrathSendAddonMessage then self:WrathSendAddonMessage(self.prefix,msg,"RAID")
        elseif SendAddonMessage then SendAddonMessage(self.prefix,msg,"RAID") end
    else self:Queue(msg) end
end
function M:MagicCapability(guid,now)
    local r=self.roster[guid]
    if not valid(r) then return end
    local info=self.magicPeers and self.magicPeers[guid]
    if info and now-info.at<=24 then return info end
end
local function learned(m,id)
    if IsSpellKnown then return IsSpellKnown(id) and 1 or 0 end
    local n=GetSpellInfo(id)
    return n and m:BuffLearned()[n] and 1 or 0
end
function M:MagicReport(now)
    local me=self.roster[self.selfGUID]
    if not me or (me.class~="HUNTER" and me.class~="MAGE") then return end
    local h=me.class=="HUNTER"
    local rank=not h and GetNumTalents and GetTalentInfo and self:TalentRank(11247) or 0
    local c={at=now,A=not h and learned(self,43017) or 0,D=not h and learned(self,43015) or 0,
        H=h and learned(self,19801) or 0,rank=rank or 0,ready=now}
    if h and c.H==1 then
        local start,duration,on=GetSpellCooldown(19801)
        if on==0 or GetInventoryItemID and not GetInventoryItemID("player",18) then c.H=0 end
        if start and duration and duration>1.6 then c.ready=math.max(now,start+duration) end
    end
    self.magicPeers=self.magicPeers or {};self.magicPeers[self.selfGUID]=c
    if not self:IsCoordinator() then
        self:MagicSend(table.concat({"ZC",c.A,c.D,c.H,c.rank,math.ceil(c.ready-now)},"|"),h and self.active)
    end
end
function M:MagicPlan(boss,mode,now)
    local cfg=self:MagicSettings(boss,mode)
    local plan,targets,casters,load={},{},{},{}
    for g,r in pairs(self.roster) do
        if valid(r) then
            if r.class=="MAGE" and not cfg.exclude[r.name] then casters[#casters+1]=g;load[g]=0 end
            local kind=self:MagicChoice(cfg,r)
            if kind~="-" then targets[#targets+1]=g;plan[g]={kind=kind} end
        end
    end
    table.sort(targets,function(x,y)
        local a,b=self.roster[x],self.roster[y]
        if not not tank(a)~=not not tank(b) then return not not tank(a) end
        return a.name<b.name
    end)
    local same=self.magicBoss==boss and self.magicMode==mode
    local passNames={}
    for _,g in ipairs(targets) do
        local r,row=self.roster[g],plan[g]
        row.state=self:MagicStatus(g,r,row.kind,now,nil,nil,passNames)
        if spells[row.kind] and wants(row.state) then
            local previous=same and self.magicPlan and self.magicPlan[g]
            local best
            for _,who in ipairs(casters) do
                local mage=self.roster[who];local c=self:MagicCapability(who,now)
                if (not c or c[row.kind]==1) and (c or not mage.level or mage.level>=(row.kind=="A" and 77 or 76)) then
                    local score=(cfg.pins[r.name]==mage.name and 10000 or 0)+(c and 1000 or 0)
                    if previous and previous.kind==row.kind and previous.owner==who then score=score+500 end
                    if row.kind=="A" and c then score=score+100*c.rank end
                    score=score-2*load[who]+(mage.subgroup==r.subgroup and 1 or 0)
                    if not best or score>best or score==best and who<row.owner then best=score;row.owner=who end
                end
            end
            if row.owner then load[row.owner]=load[row.owner]+1 end
        end
    end
    if boss=="Valithria" and cfg.valithria and cfg.valithria==GetRealmName() then
        table.sort(casters)
        for _,who in ipairs(casters) do
            local c=self:MagicCapability(who,now)
            if not c or c.A==1 then plan.V={kind="A",owner=who};break end
        end
    end
    return plan
end
local function ordered(plan)
    local keys={};for g in pairs(plan) do keys[#keys+1]=g end
    table.sort(keys);return keys
end
function M:ApplyMagicPlan(boss,mode,plan,now)
    local old=self.magicPlan and self.magicPlan[self.selfGUID]
    local row=plan[self.selfGUID]
    if old and spells[old.kind] and self.magicBoss~=boss and (not row or row.kind~=old.kind) then
        local _,buff=self:MagicStatus(self.selfGUID,self.roster[self.selfGUID],"N",now)
        if buff and buff.id==spells[old.kind] then self:Print(self:Text("Review before next pull","Ellenőrizd a következő pull előtt").." – "..names[old.kind]) end
    end
    if not row or not old or old.kind~=row.kind or boss~=self.magicBoss then self.magicConflict=nil end
    self.magicPlan,self.magicBoss,self.magicMode,self.magicUntil=plan,boss,mode,now+25
    self.buffPlanDirty=true;self.readyBuffRosterDirty=true;self.readyBuffDirty=self.readyBuffDirty or {}
    for _,r in pairs(self.roster) do if r.unit then self.readyBuffDirty[r.unit]=true end end
    self:Dirty()
end
-- A complete snapshot is applied atomically even if fragments arrive out of order.
function M:ShareMagicPlan(boss,mode,plan,now)
    local fragments={""}
    for _,g in ipairs(ordered(plan)) do
        local row=plan[g];local record=g..","..row.kind..","..(row.owner or "-")..";"
        if #fragments[#fragments]+#record>160 then fragments[#fragments+1]="" end
        fragments[#fragments]=fragments[#fragments]..record
    end
    local sig=boss..":"..mode..":"..table.concat(fragments)
    if self.magicSignature==sig and now<(self.nextMagicSync or 0) then self.magicPlan=plan;return end
    if not self.magicSignature and not next(plan) and not self.magicPlan then return end
    self:ApplyMagicPlan(boss,mode,plan,now)
    self.magicSignature=sig;self.nextMagicSync=now+12
    self.magicSequence=(self.magicSequence or 0)+1
    for i,chunk in ipairs(fragments) do
        self:MagicSend(table.concat({"ZB",self.epoch or 0,self.magicSequence,boss,mode,i,#fragments,chunk},"|"))
    end
end
function M:ReceiveMagic(a,g,now)
    if self.raidSetup or self.rosterKind~="raid" or not self.roster[g] then return false end
    if a[1]=="ZC" and #a==6 and self:IsCoordinator() then
        for i=2,6 do if not a[i]:match("^%d+$") or tonumber(a[i])>({0,1,1,1,2,60})[i] then return false end end
        self.magicPeers=self.magicPeers or {}
        self.magicPeers[g]={A=tonumber(a[2]),D=tonumber(a[3]),H=tonumber(a[4]),rank=tonumber(a[5]),ready=now+tonumber(a[6]),at=now}
        return true
    end
    if g~=self.leaderGUID then return false end
    if a[1]=="ZT" then return self:ReceiveTranq(a,now) end
    if a[1]~="ZB" or #a~=8 or self.active or not self.catalogBosses[a[4]] then return false end
    local epoch,seq,mode,i,n=tonumber(a[2]),tonumber(a[3]),tonumber(a[5]),tonumber(a[6]),tonumber(a[7])
    for _,j in ipairs({2,3,5,6,7}) do if not a[j]:match("^%d+$") or #a[j]>12 then return false end end
    if mode~=self:InstanceMode() or n<1 or n>20 or i<1 or i>n then return false end
    local p=self.magicInbox
    if not p or epoch>p.epoch or epoch==p.epoch and seq>p.seq then
        p={epoch=epoch,seq=seq,boss=a[4],mode=mode,n=n,parts={},got=0};self.magicInbox=p
    end
    if p.epoch~=epoch or p.seq~=seq or p.boss~=a[4] or p.mode~=mode or p.n~=n or p.parts[i] then return false end
    p.parts[i]=a[8];p.got=p.got+1
    if p.got<n then return true end
    local plan={};local raw=table.concat(p.parts);local length=0
    for record,target,kind,owner in raw:gmatch("((%w+),([ADN]),([%w%-]+);)") do
        if plan[target] or not self.roster[target] and not (target=="V" and p.boss=="Valithria" and kind=="A") then return false end
        if owner~="-" and (not self.roster[owner] or self.roster[owner].class~="MAGE" or kind=="N") then return false end
        plan[target]={kind=kind,owner=owner~="-" and owner or nil};length=length+#record
    end
    if length~=#raw then return false end
    self:ApplyMagicPlan(p.boss,mode,plan,now);return true
end
local function orderedJobs(m,now)
    local list,passNames={},{}
    for g,row in pairs(m.magicPlan or {}) do
        if row.owner==m.selfGUID and g~="V" then
            local r=m.roster[g]
            if valid(r) then
                local state=m:MagicStatus(g,r,row.kind,now,nil,nil,passNames)
                if wants(state) then list[#list+1]={key="magic:"..row.kind..":"..g,name=names[row.kind],spell=spells[row.kind],
                    unit=r.name,targets={r},auras=ranks[row.kind],magicKind=row.kind,magicGUID=g,priority=tank(r) and 1 or 2} end
            end
        end
    end
    table.sort(list,function(a,b) if a.priority~=b.priority then return a.priority<b.priority end;return a.unit<b.unit end)
    return list
end
function M:MagicPersonal(rows)
    if self.raidSetup or self.simulation or not self.db.enabled then return end
    local jobs=self.magicJobs
    if jobs and jobs[1] and not self.active then
        local j=jobs[1];local list={}
        for _,entry in ipairs(jobs) do list[#list+1]=entry.name.." – "..entry.unit end
        rows[#rows+1]={family=j.magicKind=="A" and "AMPLIFY" or "DAMPEN",cast=j.spell,enemy=true,unit="target",
            target=j.unit.." ("..#jobs..")",readyNow=true,task=table.concat(list,"\n")}
    end
    if self.tranqViews then
        for _,v in pairs(self.tranqViews) do
            rows[#rows+1]={family="TRANQ",cast=19801,enemy=true,unit="target",target=v.label,task=v.text,readyNow=v.urgent}
        end
    end
end
function M:MagicClear()
    self.magicScan=nil;self.magicInbox=nil;self.magicSignature=nil;self.magicPeers=nil;self.nextMagicReport=nil
    self.magicValPull=nil;self.magicConflict=nil;self.magicNotice=nil;self.magicPlan=nil;self.magicJobs=nil;self.magicBoss=nil
    self.magicMode=nil;self.magicUntil=nil;self.magicNext=nil;self.tranqViews=nil;self.tranqState=nil
    self.buffPlanDirty=true;self.readyBuffRosterDirty=true
end
function M:MagicTick(now)
    if self.rosterKind~="raid" or not self.db.enabled or self.raidSetup or self.simulation or not self.leaderGUID then
        if self.magicLeader then self:MagicClear();self.magicLeader=nil end
        return
    end
    if self.magicLeader and self.magicLeader~=self.leaderGUID then self:MagicClear() end
    self.magicLeader=self.leaderGUID
    if self.tranqState or self.tranqViews then self:TranqTick(now) end
    if now<(self.magicNext or 0) then return end
    local meter=self.LabMeter and self.LabMeter();local started
    if meter then started=self.LabStart(meter,"magic");self.LabCount(meter,"magicPanel") end
    self.magicNext=now+1;self.magicScan={}
    if (self.active or select(2,GetInstanceInfo())=='raid') and now>=(self.nextMagicReport or 0) then self:MagicReport(now);self.nextMagicReport=now+10 end
    local combat=self.active or self.observedEncounter or InCombatLockdown()
    if self:IsCoordinator() and not combat then
        local boss=self:PersonalEncounter()
        local mode=self:InstanceMode()
        if boss and mode and self.catalogBosses[boss] then
            self:ShareMagicPlan(boss,mode,self:MagicPlan(boss,mode,now),now)
            self.magicUntil=now+25
        elseif self.magicPlan then
            if self.magicBoss and self.magicMode then self:ShareMagicPlan(self.magicBoss,self.magicMode,{},now) end
            self:ApplyMagicPlan(nil,nil,{},now);self.magicSignature=nil;self.magicPlan=nil;self.magicJobs=nil
        end
    end
    if not self.magicPlan then if meter then self.LabFinish(meter,"magic",started) end;return end
    if not combat and self.magicUntil<now and not self:IsCoordinator() then
        self.magicPlan=nil;self.magicJobs=nil;self.buffPlanDirty=true;self.readyBuffRosterDirty=true;if meter then self.LabFinish(meter,"magic",started) end;return
    end
    local row=self.magicPlan[self.selfGUID]
    if row and not combat and not self.magicConflict and self:MagicStatus(self.selfGUID,self.roster[self.selfGUID],row.kind,now)=="conflict" then
        self.magicConflict=true
        self:ShowAlert(self:Text("Review Mage buff","Ellenőrizd a Mage-buffot").." – "..(names[row.kind] or self:Text("Remove both","Egyik sem kell")),false)
    end
    local v=self.magicPlan.V
    if v and v.owner==self.selfGUID and self.active and self.active.boss=="Valithria" and self.magicValPull~=self.active then
        self:EncounterUnitScan({})
        for g,r in pairs(self.encounterUnits or {}) do
            if r.name=="Valithria" and self:MagicStatus(g,r,"A",now)=="missing" then
                self.magicValPull=self.active;self:ShowAlert("Amplify Magic – Valithria",true);break
            end
        end
    end
    if combat then if self.magicJobs then self.buffPlanDirty=true end;self.magicJobs=nil;self.magicNotice=nil;if meter then self.LabFinish(meter,"magic",started) end;return end
    local jobs=orderedJobs(self,now)
    if #jobs~=#(self.magicJobs or {}) or jobs[1] and (not self.magicJobs or jobs[1].key~=self.magicJobs[1].key) then self.buffPlanDirty=true end
    self.magicJobs=jobs
    if not jobs[1] then self.magicNotice=nil
    elseif self.magicNotice~=self.magicBoss then
        self.magicNotice=self.magicBoss
        self:ShowAlert(jobs[1].name.." ×"..#jobs.." – "..jobs[1].unit,false)
    end
    if meter then self.LabFinish(meter,"magic",started) end
end
function M:MagicSummary()
    local lines,passNames={},{};local done,total=0,0
    for _,g in ipairs(ordered(self.magicPlan or {})) do
        local row=self.magicPlan[g];local r=self.roster[g]
        if r then
            local state=self:MagicStatus(g,r,row.kind,GetTime(),nil,nil,passNames)
            total=total+1
            if state=="present" then done=done+1
            else
                local owner=self.roster[row.owner]
                local info=state=="unknown" and "?" or owner and owner.name or row.kind=="N" and r.name or self:Text("No Mage","Nincs Mage")
                lines[#lines+1]=(names[row.kind] or "–").." · "..r.name.." ← "..info
            end
        end
    end
    return (self.magicBoss or "–").."   "..done.."/"..total.."\n"..table.concat(lines,"\n")
end
function M:MagicOptions()
    local function tr(en,hu) return M:Text(en,hu) end
    local function boss() return M.magicEditBoss or "Deathbringer" end
    local function mode() return M.magicEditMode or 1 end
    local function cfg(write) return M:MagicSettings(boss(),mode(),write) end
    local function changed()
        M.magicNext=nil;M.magicSignature=nil;M:Dirty()
    end
    local function members(class)
        local out={["-"]="–"}
        for _,r in pairs(M.roster) do if not class or class==r.class then out[r.name]=r.name end end
        return out
    end
    local kinds={["-"]=tr("Off","Kikapcsolva"),A=names.A,D=names.D,N=tr("Neither","Egyik sem")}
    local inherited=M:Copy(kinds);inherited.I=tr("Inherit","Öröklés")
    local scopes={TANK="Tank",HEAL="Healer",MELEE="Melee DPS",RANGED="Ranged DPS"}
    for i=1,8 do scopes["G"..i]=tr("Group ","Csoport ")..i end
    local function who() return M.magicEditName or "-" end
    local function scope() return M.magicEditScope or "RANGED" end
    local function override(key)
        return {type="select",name=tr("Override","Eltérő beállítás"),values=inherited,
            get=function() return cfg().overrides[key()] or "I" end,
            set=function(_,v) local c=cfg(true);c.overrides[key()]=v;if v=="I" then c.overrides[key()]=nil end;changed() end}
    end
    local function player() return "@"..who() end
    local group=override(scope);group.order=7
    local individual=override(player);individual.order=9;individual.disabled=function()return who()=="-" end
    local args={
        intro={type="description",order=1,name=tr("The raid leader's plan runs on the selected encounter and difficulty. Dampen Magic also reduces healing. Select tanks individually.",
            "A raidvezető terve az aktuális bosson és nehézségen érvényes. A Dampen Magic a gyógyítást is csökkenti. Tankot név szerint jelölj ki.")},
        boss={type="select",order=2,name="Boss",values=function()
            local out={Deathbringer="Deathbringer Saurfang",Valithria="Valithria Dreamwalker",LichKing="The Lich King",Sindragosa="Sindragosa",
                Lanathel="Blood-Queen Lana'thel",Saviana="Saviana Ragefire",NorthrendBeasts="Icehowl",Gluth="Gluth",Sapphiron="Sapphiron"}
            for id,b in pairs(M.catalogBosses or {}) do if not b.support then out[id]=b.name or id end end
            return out end,get=boss,set=function(_,v) M.magicEditBoss=v end},
        mode={type="select",order=3,name=tr("Difficulty","Nehézség"),values={"10 N","25 N","10 HC","25 HC"},get=mode,set=function(_,v)M.magicEditMode=v end},
        raid={type="select",order=4,name=tr("Raid default","Raid alapbeállítás"),values=kinds,get=function()return cfg().raid end,set=function(_,v)cfg(true).raid=v;changed()end},
        refresh={type="range",order=5,min=30,max=600,step=30,name=tr("Refresh below (sec)","Frissítési határ (mp)"),get=function()return M.db.magicRefresh or 300 end,set=function(_,v)M.db.magicRefresh=v;changed()end},
        scope={type="select",order=6,name=tr("Role or group","Szerep vagy csoport"),values=scopes,get=scope,set=function(_,v)M.magicEditScope=v end},
        choice=group,member={type="select",order=8,name=tr("Player","Játékos"),values=function()return members()end,get=who,set=function(_,v)M.magicEditName=v end},
        individual=individual,
        mage={type="select",order=10,name=tr("Preferred Mage","Elsődleges Mage"),values=function()return members("MAGE")end,
            disabled=individual.disabled,get=function()return cfg().pins[who()] or "-" end,set=function(_,v)cfg(true).pins[who()]=v;changed()end},
        exclude={type="toggle",order=11,width="full",name=tr("Exclude selected player as provider","A kijelölt játékos ne legyen kiosztó"),disabled=individual.disabled,
            get=function()return cfg().exclude[who()]==true end,set=function(_,v)cfg(true).exclude[who()]=v;changed()end},
        val={type="toggle",name=tr("Amplify on Valithria – tested on this realm","Amplify Valithriára – ezen a realmen tesztelve"),width="full",order=12,
            hidden=function()return boss()~="Valithria" end,get=function()return cfg().valithria==GetRealmName() end,
            set=function(_,v)cfg(true).valithria=v and GetRealmName() or nil;changed()end},
        preview={type="execute",order=13,name=tr("Preview plan","Terv előnézete"),func=function()
            local p=M:MagicPlan(boss(),mode(),GetTime());local list={}
            for _,g in ipairs(ordered(p)) do local row=p[g];local r=M.roster[g];local mage=M.roster[row.owner]
                list[#list+1]=(r and r.name or "Valithria").." · "..(names[row.kind] or "–").." · "..(mage and mage.name or row.state or "?")
            end
            M:Print(boss().." / "..mode().."\n"..table.concat(list,"\n"))
        end},
        heading={type="header",order=14,name="Tranquilizing Shot"},
        tranq={type="toggle",order=15,name=tr("Automatic calls","Automatikus jelzések"),get=function()return cfg().tranq end,set=function(_,v)cfg(true).tranq=v;changed()end},
        order={type="input",width="full",order=16,name=tr("Hunter order (names separated by commas)","Hunter-sorrend (nevek vesszővel elválasztva)"),
            get=function()return cfg().order end,set=function(_,v)cfg(true).order=v:sub(1,240);changed()end},
        whisper={type="toggle",order=17,width="full",name=tr("Whisper Hunters without a recent MRC response","Whisper a friss MRC-válasz nélküli Huntereknek"),
            get=function()return cfg().whisper==true end,set=function(_,v)cfg(true).whisper=v end},
        description={type="description",order=18,name=tr("Shambling Horror, Saviana, Icehowl and Gluth. Only a matching dispel confirms success. Use a manual backup if no Hunter is ready.",
            "Shambling Horror, Saviana, Icehowl és Gluth. A sikert csak az adott Enrage eltávolítása igazolja. Ha nincs elérhető Hunter, kézi tartalék kell.")},
        test={type="execute",order=19,name=tr("Test alert","Jelzés tesztelése"),func=function()M:ShowAlert("TEST: Tranquilizing Shot – Shambling Horror #2",true)end},
        live={type="description",order=20,name=function()return M:MagicSummary()end}
    }
    return {type="group",name="Mage / Hunter",order=3.09,args=args}
end
