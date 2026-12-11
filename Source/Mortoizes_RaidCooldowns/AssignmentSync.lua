local M=MortoizesRaidCooldowns
-- P/J/K: atomic, bounded policy snapshot. Separate from live B/R/E/U revisions.
-- Received policy is ephemeral, leader-owned, and contains no combat evidence.
local function integer(v,max)
    local n=tonumber(v);return M:Finite(n) and n>=0 and n<=max and n%1==0 and n or nil
end
local function newer(e,s,v,p)
    return not p or e>p.epoch or e==p.epoch and (s>p.serial or s==p.serial and v>p.revision)
end

local inputKeys={"db","sessionAssignments","caps","catalogBosses","catalogRaids","navigationRaids","raidCatalog","dungeonModules",
    "viewRaid","worldRaid","dungeonZone","dungeonDifficulty","configOwner","configOwnerToken","configRosterKey","leaderGUID","selfGUID",
    "rosterKind","roleRevision","policyRevision","policyEditMode","BuildPolicySnapshot","ViewedRaid","SetupMode","PolicyStore",
    "BuildRaidAssignments","AssignmentCandidates","SetupData","PaladinAMAllowed","ShoutCandidates"}
local function nativeScope()
    local name,kind,mode,unusedA,unusedB,dynamic,isDynamic,instance
    if GetInstanceInfo then name,kind,mode,unusedA,unusedB,dynamic,isDynamic,instance=GetInstanceInfo() end
    return name,kind,mode,dynamic,isDynamic,instance,GetRealZoneText and GetRealZoneText()
end
local function inputContext(m)
    local r={generation=m.policyInputGeneration or 0,at=GetTime(),epoch=m.epoch,serial=m.db and m.db.serial,enabled=m.db and m.db.enabled}
    for _,key in ipairs(inputKeys) do r[key]=m[key] end
    r.zone,r.instanceKind,r.mode,r.dynamic,r.isDynamic,r.instance,r.realZone=nativeScope()
    return r
end
local function sameInput(m,r)
    if not r or r.generation~=(m.policyInputGeneration or 0) or r.epoch~=m.epoch or r.serial~=(m.db and m.db.serial)
        or r.enabled~=(m.db and m.db.enabled) then return false end
    for _,key in ipairs(inputKeys) do if r[key]~=m[key] then return false end end
    local zone,kind,mode,dynamic,isDynamic,instance,realZone=nativeScope()
    return r.zone==zone and r.instanceKind==kind and r.mode==mode and r.dynamic==dynamic
        and r.isDynamic==isDynamic and r.instance==instance and r.realZone==realZone
end
local function rejectedInputCurrent(m,now)
    local r=m.policyRejected
    return r and m:Finite(now) and now>=r.at and now<r.retryAt and sameInput(m,r) or false
end
local function reject(m,r,reason,volatile,incomplete)
    m.policyError=true
    local now=GetTime()
    if incomplete or not m:Finite(now) or not m:Finite(r.at) or not sameInput(m,r)
        or type(m.raidModuleErrors)=="table" and next(m.raidModuleErrors)
        or type(m.dungeonModuleErrors)=="table" and next(m.dungeonModuleErrors) then return false end
    local retryAt=now+(volatile and 1 or 30)
    for _,caps in pairs(m.caps or {}) do if type(caps)=="table" then
        for _,c in pairs(caps) do if type(c)=="table" then
            if c.source~="sample" and m:Finite(c.stamp) then
                local ttl=c.source=="observed" and m:Finite(c.cd) and c.cd+20 or 25
                local expiry=c.stamp+ttl+0.001
                if expiry>now then retryAt=math.min(retryAt,expiry)
                elseif expiry>=r.at then retryAt=now end
            end
            if reason=="bytes" and m.rosterKind=="party" and m.dungeonZone and m:Finite(c.ready) and c.ready>now then
                retryAt=math.min(retryAt,now+1)
            end
        end end
    end end
    r.at,r.retryAt,r.reason=now,retryAt,reason;m.policyRejected=r
    return false
end
function M:AssignmentSyncStatus()
    if self.raidSetup and self.raidSetup.size==5 then return self:Text("Sample party assignments are temporary.","A mintaparty kiosztásai ideiglenesek.") end
    if self.raidSetup then return "MINTARAID: szabadon módosítható; a módosítás csak helyi próba, nem kerül raidbe vagy mentésbe." end
    if self.rosterKind=="solo" then return self:Text("Local settings","Helyi beállítások") end
    if self.policyError then return self:Text("Assignment snapshot exceeds the transfer limit.","A kiosztás mérete meghaladja az átviteli korlátot.") end
    local status=self.configEditStatus
    if status=="pending" then return self:Text("Edit sent. Waiting for the committed assignments.","A módosítás elküldve. Várakozás a jóváhagyott kiosztásra.") end
    if status=="conflict" then return self:Text("The shared plan changed. Check the updated value and repeat your edit.","Közben megváltozott a közös terv. Ellenőrizd a friss értéket, majd ismételd meg a módosítást.") end
    if status=="rejected" or status=="timeout" then return self:Text("The edit was not confirmed. Check your rank and the current plan before retrying.","A módosításra nem érkezett megerősítés. Újrapróbálás előtt ellenőrizd a rangodat és az aktuális tervet.") end
    if self:IsPolicyOwner() then
        local n,total=0,0
        for guid,r in pairs(self.authorityRoster or self.roster) do
            if guid~=self.selfGUID and r.online then
                total=total+1
                if not self.policyDirty and self.policyAcks and self.policyAcks[guid]==self.policyRevision then n=n+1 end
            end
        end
        return self:Text("You coordinate the shared assignments. Peers confirmed: ","Nálad van a közös kiosztás. Fogadói visszaigazolás: ")..n.."/"..total
    end
    local p=self.remotePolicy
    if p and p.guid==self:PolicyOwner() then
        if self:ConfigEditor(self.selfGUID) and p.editorToken and p.editorToken==self.configOwnerToken then
            return self:Text("Shared assignments are synchronized. You can edit before combat.","A közös kiosztás szinkronban van. Harc előtt szerkesztheted.")
        end
        return self:Text("Viewing shared assignments. Editing requires permission and a compatible coordinator.","Közös kiosztás megtekintése. A szerkesztéshez jogosultság és kompatibilis koordinátor szükséges.")
    end
    return self:Text("Waiting for the group assignments. Local preview is available.","Várakozás a csoport kiosztására. A helyi előnézet elérhető.")
end
-- A transfer remains in flight until its final K reaches the native send API.
-- Content invalidation may queue a follow-up, but must not reset its revision.
local transferKeys={"db","epoch","policyRevision","configToken","configOwnerToken","configRosterKey","leaderGUID","selfGUID","rosterKind"}
local function transferContext(m)
    local c={owner=m:PolicyOwner(),serial=m.db.serial}
    for _,key in ipairs(transferKeys) do c[key]=m[key] end
    return c
end
local function transferPacket(s,message)
    if type(message)~="string" then return false end
    return message=="K|"..s.prefix or message:sub(1,#s.prefix+3)=="P|"..s.prefix.."|" or message:sub(1,#s.prefix+3)=="J|"..s.prefix.."|"
end
function M:CancelPolicyTransfer()
    local s=self.policySending
    if not s then return end
    self.policySending=nil;self.policyDirty=true
    if s.prefix then for i=#(self.outbox or {}),1,-1 do
        if transferPacket(s,self.outbox[i]) then table.remove(self.outbox,i) end
    end end
end
function M:CheckPolicyTransfer()
    local s=self.policySending;local c=s and s.context
    if not c then return s end
    local current=self.db and self.db.enabled and not self.raidSetup and self:PolicyOwner()==c.owner and self:IsPolicyOwner() and self.db.serial==c.serial
    if current then for _,key in ipairs(transferKeys) do if self[key]~=c[key] then current=false;break end end end
    if not current then self:CancelPolicyTransfer();return end
    return s
end
function M:PolicyPacketSent(message,now)
    local s=self:CheckPolicyTransfer()
    if s and s.prefix and transferPacket(s,message) then
        s.policyPackets=(s.policyPackets or 0)+1
        if s.policyPackets%3==0 then s.auxCredit=math.min(53,(s.auxCredit or 53)+1) end
    end
    if s and s.prefix and s.index>=#s.messages and message==s.messages[#s.messages] then
        self.policySending=nil;self.nextPolicy=now+30
    end
end
function M:BuildPolicySnapshot()
    self.policyRejected=nil
    if self.raidSetup or self.active or not self:IsPolicyOwner() then return false end
    local context=inputContext(self);local incomplete,volatile=false,false
    local records={}
    local store=self:PolicyStore()
    local party=self.rosterKind=="party"
    local configured={}
    for _,field in ipairs({"raidBindings","raidExclusions","raidOrders","raidDisabled","raidTargets","raidTransferTargets","raidTricksTargets","raidPullTargets","raidManaTargets","raidThresholds","raidBurst","raidBurstDelay"}) do
        for key in pairs(store[field] or {}) do configured[key]=true end
    end
    for key in pairs(configured) do
        local zone=key:match("^(Dungeon_%w+):[^:]+:[12]$")
        if zone and self.dungeonModules[zone] and not self.catalogRaids[zone] then
            if not self:LoadDungeonModule(zone) then incomplete=true end
        end
    end
    for boss,b in pairs(self.catalogBosses) do for mode=1,(party and b.support and 1 or b.raid and self.dungeonModules[b.raid] and 2 or 4) do
        local key=self:RuleStorageKey(boss,mode)
        if configured[key] then
            local mana=store.raidThresholds[key] and store.raidThresholds[key].mana
            if mana and not b.support and b.rules[1] then records[#records+1]={boss,mode,b.rules[1].id,"Y",mana} end
            for _,rule in ipairs(b.rules) do
                if boss=="RaidSupport" and rule.support=="mana" then
                    for caster,target in pairs(store.raidManaTargets and store.raidManaTargets[key] and store.raidManaTargets[key][rule.id] or {}) do
                        records[#records+1]={boss,mode,rule.id,"G",caster..","..(target=="" and "-" or target)}
                    end
                end
                for field,kind in pairs({raidBurst="Z",raidBurstDelay="N"}) do
                    local value=store[field] and store[field][key] and store[field][key][rule.id]
                    if rule.burst and value then records[#records+1]={boss,mode,rule.id,kind,value} end
                end
                if rule.transfer then
                    for field,kind in pairs({raidTargets="V",raidTransferTargets="W"}) do
                        local value=store[field] and store[field][key] and store[field][key][rule.id]
                        if value and value~="" then records[#records+1]={boss,mode,rule.id,kind,value} end
                    end
                end
                if rule.transfer and rule.families[1]=="TOT" then
                    for caster,target in pairs(store.raidTricksTargets and store.raidTricksTargets[key] and store.raidTricksTargets[key][rule.id] or {}) do
                        records[#records+1]={boss,mode,rule.id,"L",caster..","..(target=="" and "-" or target)}
                    end
                end
                if rule.transfer and (rule.families[1]=="MD" or rule.families[1]=="TOT") then
                    for caster,target in pairs(store.raidPullTargets and store.raidPullTargets[key] and store.raidPullTargets[key][rule.id] or {}) do
                        records[#records+1]={boss,mode,rule.id,"I",caster..","..(target=="" and "-" or target)}
                    end
                end
                if not rule.transfer and (b.support or rule.target=="tank") then
                    local threshold=store.raidThresholds[key] and store.raidThresholds[key][rule.id]
                    local target=store.raidTargets[key] and store.raidTargets[key][rule.id]
                    if threshold then records[#records+1]={boss,mode,rule.id,"H",threshold} end
                    if target and target~="" then records[#records+1]={boss,mode,rule.id,"V",target} end
                end
                if store.raidDisabled[key] and store.raidDisabled[key][rule.id] then records[#records+1]={boss,mode,rule.id,"D","-"} end
                for i,name in ipairs(store.raidOrders[key] and store.raidOrders[key][rule.id] or {}) do records[#records+1]={boss,mode,rule.id,"T",i..","..name} end
                local pin=store.raidBindings[key] and store.raidBindings[key][rule.id]
                if pin and pin~="" then records[#records+1]={boss,mode,rule.id,"B",pin} end
                for name,value in pairs(store.raidExclusions[key] and store.raidExclusions[key][rule.id] or {}) do
                    if value then records[#records+1]={boss,mode,rule.id,"X",name} end
                end
            end
        end
    end end
    local raid=self:ViewedRaid();local mode=self:SetupMode()
    local dungeon=party and self.dungeonZone and self.catalogRaids[self.dungeonZone]
    if dungeon then raid=dungeon end
    if not party and raid.kind=="party" then
        local current=self:DetectedRaid()
        raid=self.catalogRaids[current]
        if not raid or raid.kind=="party" then raid=self.catalogRaids.General end
    end
    local overview={}
    for _,entry in ipairs((dungeon or not party) and self:BuildRaidAssignments(raid.id,not party) or {}) do for _,row in ipairs(entry.rows) do
        if row.rule.shout then volatile=true end
        for _,family in ipairs(row.rule.families or {}) do if family=="AM" then volatile=true end end
        -- Core transfer candidates are derived from shared policy and cooldowns.
        -- Older clients can still consume the existing raid overview rows.
        if not (entry.boss.support and row.rule.transfer) then
            local candidates=dungeon and self:Copy(row.candidates) or row.candidates
            if dungeon then
                overview[entry.boss.id]=overview[entry.boss.id] or {}
                overview[entry.boss.id][row.rule.id]=candidates
            end
            records[#records+1]={entry.boss.id,mode,row.rule.id,"O","-"}
            for _,c in ipairs(candidates) do
                local value=c.name..","..c.family..","..(c.confirmed and "1" or "0")
                if dungeon then
                    local cap=self.caps[c.guid] and self.caps[c.guid][c.family]
                    c.ready=cap and cap.ready or 0
                    value=value..","..math.max(0,math.ceil(c.ready-GetTime()))
                end
                records[#records+1]={entry.boss.id,mode,row.rule.id,"A",value}
            end
        end
    end end
    if #records>1024 then return reject(self,context,"records",volatile,incomplete) end
    -- Keep the candidate private until every record and byte limit passes.
    -- A rejected build must not invalidate ACKs for the published revision.
    local revision=(self.policyRevision or 0)+1
    local prefix=table.concat({self.epoch,self.db.serial,revision},"|")
    local messages={"P|"..prefix.."|"..#records.."|"..(dungeon and dungeon.id or party and "PARTY" or raid.id).."|"..mode}
    for i,row in ipairs(records) do messages[#messages+1]="J|"..prefix.."|"..i.."|"..table.concat(row,"|") end
    messages[#messages+1]="K|"..prefix
    for _,message in ipairs(messages) do if #message>240 then return reject(self,context,"bytes",volatile,incomplete) end end
    self:CancelPolicyTransfer()
    self.policyError=nil;self.policyRevision=revision
    self.publishedDungeonPlan=dungeon and {raid=dungeon.id,mode=mode,overview=overview} or nil
    self.policySending={messages=messages,index=1,prefix=prefix,context=transferContext(self),auxCredit=53,policyPackets=0};self.policyDirty=false;self.policyAcks={};return true
end
function M:UpdatePolicySync(now)
    self:CheckPolicyTransfer()
    if not self.db.enabled or self.raidSetup or self.active or self.observedEncounter and self.observedEncounter.navigationOnly or not self:PolicyOwner() or self.rosterKind=="solo" then return end
    if self:IsPolicyOwner() then
        local parked=rejectedInputCurrent(self,now)
        if not self.policySending and not parked and (self.policyDirty or self.policyRejected or now>=(self.nextPolicy or 0)) then
            self.policyRejected=nil;self.nextPolicy=now+30;self:BuildPolicySnapshot()
        end
        local s=self.policySending
        if s and s.index<=#s.messages and #(self.outbox or {})<10 and now>=(self.nextPolicyRow or 0) then
            self.nextPolicyRow=now+0.13
            if self:QueuePolicy(s.messages[s.index]) then s.index=s.index+1 end
        end
    elseif now>=(self.nextPolicyRequest or 0) then
        self.nextPolicyRequest=now+30;self:QueuePolicy("Q")
    end
end
function M:ReceivePolicy(a,guid,now)
    if a[1]=="Q" then
        if #a~=1 or not self:IsPolicyOwner() then return false end
        -- Requests cannot restart a pending transfer or force unlimited broadcasts.
        if now>=(self.policyRequestAt or 0) then self.policyRequestAt=now+10;self.policyDirty=true end
        return true
    end
    local e,s,v=integer(a[2],1e12),integer(a[3],1e9),integer(a[4],1e9)
    if not e or e==0 or not s or s==0 or not v or v==0 then return false end
    if a[1]=="Y" then
        if #a~=4 or not self:IsPolicyOwner() or e~=self.epoch or s~=self.db.serial or v~=self.policyRevision then return false end
        self.policyAcks=self.policyAcks or {};self.policyAcks[guid]=v;self.planViewDirty=true;self:Dirty();return true
    end
    if guid~=self:PolicyOwner() then return false end
    local old=self.remotePolicy
    if old and old.guid==guid and not newer(e,s,v,old) then return false end
    if a[1]=="P" then
        local count=integer(a[5],1024)
        local mode=integer(a[7],4)
        local validZone=self.rosterKind=="party" and (a[6]=="PARTY" or self.dungeonModules[a[6]] and mode and mode<=2) or self.rosterKind~="party" and self.catalogRaids[a[6]]
        if #a~=7 or not count or not validZone or not mode or mode==0 then return false end
        local stage=self.policyIncoming
        if stage and stage.guid==guid and not newer(e,s,v,stage) then return false end
        self.policyIncoming={guid=guid,epoch=e,serial=s,revision=v,count=count,rows={},at=now,lastRow=now,raid=a[6],mode=mode};return true
    end
    local p=self.policyIncoming
    if not p or p.guid~=guid or p.epoch~=e or p.serial~=s or p.revision~=v or now-p.lastRow>180 or now-p.at>600 then return false end
    if a[1]=="J" then
        if #a~=10 then return false end
        local i,mode=integer(a[5],p.count),integer(a[7],4)
        local isOverview=a[9]=="O" or a[9]=="A"
        local zoneID=a[6]:match("^(Dungeon_[%w]+):")
        if self.rosterKind=="party" and isOverview then
            if zoneID~=p.raid or mode~=p.mode or not self.dungeonModules[p.raid] then return false end
            if p.raid~=self.dungeonZone or not self.catalogRaids[p.raid] then
                if not i or i==0 or p.rows[i] then return false end
                p.rows[i]={kind="offzone"};p.lastRow=now;return true
            end
        end
        if not self.catalogBosses[a[6]] and zoneID and self.dungeonModules[zoneID] then self:LoadDungeonModule(zoneID) end
        local boss=self.catalogBosses[a[6]];local rule=boss and boss.rules[tonumber(a[8]) or 0]
        local name=a[10]
        if not i or i==0 or not mode or mode==0 or not rule or rule.id~=a[8] or not ({B=true,X=true,O=true,A=true,D=true,T=true,H=true,Y=true,V=true,W=true,L=true,I=true,G=true,Z=true,N=true})[a[9]] or #name<1 or #name>60 or name:find("[%s;|]") or p.rows[i] then return false end
        local family,confirmed,rank,threshold,ready,caster
        if a[9]=="A" then
            if self.rosterKind=="party" then
                local delay
                name,family,confirmed,delay=name:match("^([^,]+),(%w+),([01]),(%d+)$")
                delay=integer(delay,7200)
                if not delay then return false end
                ready=p.at+delay
            else
                name,family,confirmed=name:match("^([^,]+),(%w+),([01])$")
            end
            if not name or #name>24 or not self.abilities[family] then return false end
            local valid=false;for _,f in ipairs(rule.families) do if f==family then valid=true end end
            if not valid then return false end
        elseif a[9]=="Y" then
            threshold=integer(name,80);if boss.support or a[8]~="1" or not threshold or threshold<5 or threshold%5~=0 then return false end
        elseif a[9]=="H" then
            threshold=integer(name,80)
            if not boss.support or not rule.threshold or not threshold or threshold<5 or threshold%5~=0 then return false end
        elseif a[9]=="Z" then
            if not rule.burst or not ({default=true,pull=true,manual=true})[name] then return false end
        elseif a[9]=="N" then
            threshold=integer(name,300)
            if not rule.burst or not threshold or threshold<5 or threshold%5~=0 then return false end
        elseif a[9]=="L" or a[9]=="I" or a[9]=="G" then
            caster,name=name:match("^([^,]+),([^,]+)$")
            local valid=a[9]=="G" and boss.id=="RaidSupport" and rule.support=="mana" or a[9]~="G" and rule.transfer and (rule.families[1]=="TOT" or a[9]=="I" and rule.families[1]=="MD")
            if not valid or not caster or #caster>24 or not name or #name>24 then return false end
        elseif a[9]=="V" or a[9]=="W" then
            if (a[9]=="W" and not rule.transfer) or not (boss.support or rule.transfer or rule.target=="tank") or #name>24 or name:find(",",1,true) then return false end
        elseif a[9]=="T" then
            local number;number,name=name:match("^(%d+),([^,]+)$");rank=integer(number,40)
            if not rank or rank==0 or not name or #name>24 then return false end
        elseif a[9]=="O" or a[9]=="D" then if name~="-" then return false end
        elseif #name>24 or name:find(",",1,true) then return false end
        if self.rosterKind=="party" and (boss.support and mode~=1 or zoneID and mode>2) then return false end
        if (a[9]=="A" or a[9]=="O") and (not boss.support and boss.raid~=p.raid or mode~=p.mode or not self:RuleEnabled(rule,mode,true)) then return false end
        p.rows[i]={caster=caster,ready=ready,threshold=threshold,rank=rank,family=family,confirmed=confirmed=="1",boss=a[6],key=self:RuleStorageKey(a[6],mode),rule=a[8],kind=a[9],name=name};p.lastRow=now;return true
    elseif a[1]=="K" and #a==4 then
        local transferTargets,tricksTargets,pullTargets,manaTargets={},{},{},{}
        local bindings,exclusions,overview,orders,disabled,thresholds,targets,burst,burstDelay={},{},{},{},{},{},{},{},{}
        for i=1,p.count do
            local row=p.rows[i];if not row then return false end
            if row.kind=="B" then
                bindings[row.key]=bindings[row.key] or {};if bindings[row.key][row.rule] then return false end
                bindings[row.key][row.rule]=row.name
            elseif row.kind=="L" or row.kind=="I" or row.kind=="G" then
                local store=row.kind=="G" and manaTargets or row.kind=="I" and pullTargets or tricksTargets
                store[row.key]=store[row.key] or {};store[row.key][row.rule]=store[row.key][row.rule] or {}
                local players=store[row.key][row.rule];if players[row.caster]~=nil then return false end;players[row.caster]=row.name=="-" and "" or row.name
            elseif row.kind=="H" or row.kind=="Y" or row.kind=="V" or row.kind=="W" or row.kind=="Z" or row.kind=="N" then
                local store=(row.kind=="H" or row.kind=="Y") and thresholds or row.kind=="Z" and burst or row.kind=="N" and burstDelay or row.kind=="W" and transferTargets or targets
                store[row.key]=store[row.key] or {};if store[row.key][row.rule]~=nil then return false end
                store[row.key][row.kind=="Y" and "mana" or row.rule]=(row.kind=="H" or row.kind=="Y" or row.kind=="N") and row.threshold or row.name
            elseif row.kind=="D" then
                disabled[row.key]=disabled[row.key] or {};if disabled[row.key][row.rule] then return false end;disabled[row.key][row.rule]=true
            elseif row.kind=="T" then
                orders[row.key]=orders[row.key] or {};orders[row.key][row.rule]=orders[row.key][row.rule] or {};local list=orders[row.key][row.rule]
                if list[row.rank] then return false end
                for _,name in pairs(list) do if name==row.name then return false end end
                list[row.rank]=row.name
            elseif row.kind=="O" then
                overview[row.boss]=overview[row.boss] or {}
                if overview[row.boss][row.rule] then return false end
                overview[row.boss][row.rule]={}
            elseif row.kind=="A" then
                local list=overview[row.boss] and overview[row.boss][row.rule]
                if not list or #list>=40 then return false end
                for _,c in ipairs(list) do if c.name==row.name then return false end end
                list[#list+1]={name=row.name,guid=self:Resolve(row.name),family=row.family,confirmed=row.confirmed,ready=row.ready}
            elseif row.kind=="X" then
                exclusions[row.key]=exclusions[row.key] or {};exclusions[row.key][row.rule]=exclusions[row.key][row.rule] or {}
                if exclusions[row.key][row.rule][row.name] then return false end
                exclusions[row.key][row.rule][row.name]=true
            end
        end
        local bosses={}
        local zone=self.catalogRaids[p.raid]
        if zone and (self.rosterKind~="party" or self.dungeonZone==p.raid) then
            for _,b in ipairs(zone.bosses) do bosses[#bosses+1]=b end
            if self.rosterKind~="party" then bosses[#bosses+1]=self.supportBoss end
        end
        for _,boss in ipairs(bosses) do for _,rule in ipairs(boss.rules) do
            if not (boss.support and rule.transfer) and self:RuleEnabled(rule,p.mode,true) and not (overview[boss.id] and overview[boss.id][rule.id]) then return false end
        end end
        for _,rules in pairs(orders) do for _,list in pairs(rules) do
            local count=0;for _ in pairs(list) do count=count+1 end
            for i=1,count do if not list[i] then return false end end
        end end
        p.raidManaTargets=manaTargets;p.raidPullTargets=pullTargets;p.raidTricksTargets=tricksTargets;p.raidTransferTargets=transferTargets;p.raidBurst=burst;p.raidBurstDelay=burstDelay;p.raidThresholds=thresholds;p.raidTargets=targets;p.raidOrders=orders;p.raidDisabled=disabled;p.overview=overview;p.bindings=bindings;p.exclusions=exclusions;p.rows=nil
        self.remotePolicy=p;self.policyIncoming=nil;self:ConfigSnapshotApplied(p)
        self:QueuePolicy(table.concat({"Y",e,s,v},"|"));self.planViewDirty=true;self:Dirty();return true
    end
    return false
end
