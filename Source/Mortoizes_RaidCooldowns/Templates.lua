local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
M.abilityLabels={HW="Holy Wrath",REBIRTH="Rebirth",SOULSTONE="Soulstone (prepare)",ANKH="Reincarnation (self)",MOB="Mark of Blood",COMMANDSHOUT="Commanding Shout",BATTLESHOUT="Battle Shout",HYST="Hysteria",MD="Misdirection",TOT="Tricks of the Trade",ES="Earth Shield",INN="Innervate",MT="Mana Tide Totem",LOH="Lay on Hands",DISP="Dispersion",DG="Divine Sacrifice / Divine Guardian",DSAC="Divine Sacrifice (party)",HOF="Hand of Freedom",HOP="Hand of Protection",HOSAC="Hand of Sacrifice",PS="Pain Suppression",GS="Guardian Spirit",AM="Aura Mastery",HERO="Heroism / Bloodlust"}
function M:InitTemplates()
    self.abilityLabels.FW="Fear Ward";self.abilityLabels.TREMOR="Tremor Totem"
    self.db.raidBurst=self.db.raidBurst or {};self.db.raidBurstDelay=self.db.raidBurstDelay or {};self.db.raidTargets=self.db.raidTargets or {}
    self.db.raidBindings=self.db.raidBindings or {}
    self.db.raidExclusions=self.db.raidExclusions or {}
    self.db.raidOrders=self.db.raidOrders or {};self.db.raidDisabled=self.db.raidDisabled or {}
    self.db.automatic=self.db.automatic~=false
    self:InitRaidModules()
    if self.InitTransfers then self:InitTransfers() end
    if self.InitSupport then self:InitSupport() end
end
function M:InstanceMode()
    local _,kind,mode,_,_,dynamic,isDynamic=GetInstanceInfo()
    -- ICC/RS may return only the raid size in field 3 (notably on Warmane).
    -- Field 6 identifies the actual per-encounter heroic toggle in these raids.
    if kind=="raid" and (isDynamic==true or isDynamic==1) and dynamic==1 and (mode==1 or mode==2) then return mode+2 end
    return mode
end
function M:InstanceLockoutMatches(difficulty)
    local mode=self:InstanceMode()
    if not difficulty or difficulty==mode then return true end
    local _,kind,_,_,_,_,dynamic=GetInstanceInfo()
    -- Dynamic N/HC bosses share one raid ID at each size, including mixed runs.
    return kind=="raid" and (dynamic==true or dynamic==1) and mode and mode>=1 and mode<=4 and
        difficulty>=1 and difficulty<=4 and difficulty%2==mode%2 or false
end
function M:DetectedRaid()
    local name,kind,mode,_,_,_,_,instance=GetInstanceInfo()
    mode=self:InstanceMode()
    if kind=="party" then
        local id=self.dungeonZone
        return id and self.catalogRaids[id] and id or nil,mode
    end
    if kind~="raid" then return nil,mode end
    local realName=GetRealZoneText and GetRealZoneText()
    for _,r in pairs(self.navigationRaids or self.raidCatalog) do if r.kind~="party" then
        if r.instance and instance==r.instance or name==r.name or name==r.id or realName==r.name then return r.id,mode end
        for _,alias in ipairs(r.aliases or {}) do if name==alias or realName==alias then return r.id,mode end end
    end end
    return nil,mode
end
function M:ViewedRaid()
    local detected=self.active and self.catalogBosses[self.active.boss] and self.catalogBosses[self.active.boss].raid or self:DetectedRaid()
    return self.catalogRaids[self.viewRaid or detected or (self.raidSetup and "ICC" or "General")]
end
function M:SetupMode(scope)
    if self.raidSetup then return self.raidSetup.mode end
    if self.policyEditMode then return self.policyEditMode end
    if scope then
        local boss=self.catalogBosses[scope]
        local zone=boss and boss.raid or scope
        if self.dungeonModules[zone] then return self.dungeonZone==zone and self.dungeonDifficulty or 2 end
    end
    local _,mode=self:DetectedRaid();return mode and mode>=1 and mode<=4 and mode or 1
end
function M:RuleEnabled(rule,mode,includeDisabled)
    mode=mode or self:SetupMode() or 1
    local boss=self.catalogBosses[rule.boss]
    local zone=boss and self.catalogRaids[boss.raid]
    local dungeon=zone and zone.kind=="party"
    local heroic=mode>=(dungeon and 2 or 3)
    return not rule.retired and not (rule.heroic and not heroic or rule.normal and heroic) and (includeDisabled or not self:RuleSetting("raidDisabled",rule.boss,rule.id,mode))
end
function M:RuleStorageKey(boss,mode)
    if boss=="RaidSupport" then
        local party=self.raidSetup and self.raidSetup.size==5 or not self.raidSetup and self.rosterKind=="party"
        if party then return "RaidSupport:party" end
    end
    return boss..":"..mode
end
function M:RuleBinding(boss,rule,mode)
    local bindings=self:AssignmentPolicy()
    local b=bindings[self:RuleStorageKey(boss,mode)]
    return b and b[rule] or ""
end
-- Received policy is session-only; it never overwrites personal saved settings.
function M:AssignmentPolicy()
    local p=self:PolicyStore()
    return p.raidBindings or p.bindings,p.raidExclusions or p.exclusions
end
function M:RuleExclusions(boss,rule,mode)
    if self.raidSetup then return self.raidSetup.exclusions and self.raidSetup.exclusions[boss..":"..rule] or {} end
    local _,exclusions=self:AssignmentPolicy()
    local b=exclusions[self:RuleStorageKey(boss,mode)]
    return b and b[rule] or {}
end
function M:RuleSetting(field,boss,rule,mode)
    local source=self.raidSetup or self:PolicyStore()
    local t=source[field];local b=t and t[self:RuleStorageKey(boss,mode)]
    return b and b[rule]
end
function M:SetRuleSetting(field,boss,rule,value)
    if not self:CanEditAssignments() or not self.catalogBosses[boss] or not (self.catalogBosses[boss].rules[tonumber(rule)] or field=="raidThresholds" and rule=="mana" and not self.catalogBosses[boss].support) then return false end
    local op=self.policyFieldCodes[field]
    if op then
        local queued=self:ProposePolicyEdit(op,boss,rule,value==true and "1" or value and tostring(value) or "")
        if queued~=nil then return queued end
    elseif field~="raidOrders" or not self.raidSetup and not self:IsPolicyOwner() then return false end
    local key=self:RuleStorageKey(boss,self:SetupMode(boss))
    self:WritePolicyCell(field,key,rule,value)
    if field=="raidTargets" and value and boss=="RaidSupport" and (rule=="4" or rule=="5") then
        local other=rule=="4" and "5" or "4"
        if self:RuleSetting(field,boss,other,self:SetupMode(boss))==value then self:WritePolicyCell(field,key,other,nil) end
    end
    self:Dirty();return true
end
function M:SetRaidActive(boss,rule,active)
    return self:SetRuleSetting("raidDisabled",boss,rule,not active or nil)
end
function M:ResetRaidOrder(boss,rule)
    if not self:CanEditAssignments() then return false end
    local queued=self:ProposePolicyEdit("R",boss,rule)
    if queued~=nil then return queued end
    local b=self.catalogBosses[boss];local r=b and b.rules[tonumber(rule)]
    if not r then return false end
    self:WriteStandingOrder(boss,r,nil);self:Dirty();return true
end
function M:SetRaidOrderSlot(boss,ruleId,index,name,includeInactive,swapWith)
    if not self:CanEditAssignments() then return false end
    local b=self.catalogBosses[boss];local rule=b and b.rules[tonumber(ruleId)]
    if not rule or type(index)~="number" or index%1~=0 then return false end
    local candidates={}
    for _,entry in ipairs(self:BuildRaidAssignments(b.support and self:ViewedRaid().id or b.raid,true)) do if entry.boss.id==boss then for _,row in ipairs(entry.rows) do if row.rule.id==ruleId then candidates=includeInactive and row.players or row.candidates end end end end
    if index<1 or index>#candidates then return false end
    local list,found={},nil
    for i,c in ipairs(candidates) do list[i]=c.name;if c.name==name then found=i end end
    if not found then return false end
    if swapWith then
        index=nil
        for i,n in ipairs(list) do if n==swapWith then index=i;break end end
        if not index then return false end
    end
    local queued=self:ProposePolicyEdit("O",boss,ruleId,name,list[index]..","..(includeInactive and "1" or "0"))
    if queued~=nil then return queued end
    list[index],list[found]=list[found],list[index]
    self:WriteStandingOrder(boss,rule,list);self:Dirty();return true
end
function M:AbilityOrderKey(rule)
    local out,seen={},{}
    for _,family in ipairs(rule.families) do
        family=(family=="DG" or family=="DSAC") and "DSAC" or family
        if not seen[family] then seen[family]=true;out[#out+1]=family end
    end
    return table.concat(out,"/")
end
function M:StandingOrderScopes(boss)
    local b=self.catalogBosses[boss];local raid=b and not b.support and self.catalogRaids[b.raid] or self:ViewedRaid()
    local scopes,seen={},{}
    local function add(scope) if scope and not seen[scope.id] then seen[scope.id]=true;scopes[#scopes+1]=scope end end
    for _,entry in ipairs(raid and raid.bosses or {}) do add(self.catalogBosses[entry.id]) end;add(self.supportBoss);add(b)
    return scopes,raid
end
function M:StandingOrder(boss,rule,mode)
    local b=self.catalogBosses[boss];local raid=b and not b.support and self.catalogRaids[b.raid] or self:ViewedRaid();local group=self:AbilityOrderKey(rule)
    local party=raid and raid.kind=="party" or self.raidSetup and self.raidSetup.size==5 or not self.raidSetup and self.rosterKind=="party"
    local modes=party and {mode} or (mode==1 or mode==3) and {1,3} or {2,4}
    local key=(raid and raid.id or boss)..":"..(party and "party" or modes[1])..":"..group
    local source=self.raidSetup or self:PolicyStore()
    local cache=self.standingOrderCache
    if not cache or cache.revision~=self.displayRevision or cache.source~=source then cache={revision=self.displayRevision,source=source,values={}};self.standingOrderCache=cache end
    if cache.values[key]~=nil then return cache.values[key] or nil end
    local scopes=self:StandingOrderScopes(boss)
    -- Old per-boss lists remain saved. Resolve conflicting legacy preferences
    -- in stable raid/boss order instead of changing priority with the caller.
    for _,scope in ipairs(scopes) do for _,r in ipairs(scope.rules) do if self:AbilityOrderKey(r)==group then
        for _,m in ipairs(modes) do local order=self:RuleSetting("raidOrders",scope.id,r.id,m)
            if order and #order>0 then cache.values[key]=order;return order end
        end
    end end end
    cache.values[key]=false
end
function M:WriteStandingOrder(boss,rule,list)
    local scopes,raid=self:StandingOrderScopes(boss);local group=self:AbilityOrderKey(rule)
    local party=raid and raid.kind=="party" or self.raidSetup and self.raidSetup.size==5 or not self.raidSetup and self.rosterKind=="party"
    local mode=self:SetupMode(boss);local modes=party and {mode} or (mode==1 or mode==3) and {1,3} or {2,4}
    for _,scope in ipairs(scopes) do for _,r in ipairs(scope.rules) do if self:AbilityOrderKey(r)==group and not r.shout then
        for _,m in ipairs(modes) do
            local key=self:RuleStorageKey(scope.id,m)
            self:WritePolicyCell("raidOrders",key,r.id,list)
            if not self.raidSetup then self:WritePolicyCell("raidBindings",key,r.id,"") end
        end
        if self.raidSetup then self.raidSetup.bindings[scope.id..":"..r.id]="" end
    end end end
end
function M:CanEditAssignments()
    return self:MayWriteAssignments()
end
function M:SetRaidExcluded(boss,ruleId,name,excluded)
    if not self:CanEditAssignments() then return false end
    local b=self.catalogBosses[boss];local rule=b and b.rules[tonumber(ruleId)]
    if not rule then return false end
    local valid=false;local roster=self:SetupData()
    for _,r in pairs(roster) do if r.name==name then
        for _,f in ipairs(rule.families) do if r.class==self.abilities[f].class then valid=true end end
    end end
    -- A departed player can still be removed from the exclusion list.
    if not valid and not (not excluded and self:RuleExclusions(boss,ruleId,self:SetupMode(boss))[name]) then return false end
    local queued=self:ProposePolicyEdit("X",boss,ruleId,name,excluded and "1" or "0")
    if queued~=nil then return queued end
    local list
    if self.raidSetup then
        self.raidSetup.exclusions=self.raidSetup.exclusions or {}
        local key=boss..":"..ruleId;self.raidSetup.exclusions[key]=self.raidSetup.exclusions[key] or {};list=self.raidSetup.exclusions[key]
        if excluded and self.raidSetup.bindings[key]==name then self.raidSetup.bindings[key]="" end
    else
        local key=self:RuleStorageKey(boss,self:SetupMode(boss))
        list=self:Copy(self:RuleExclusions(boss,ruleId,self:SetupMode(boss)))
        list[name]=excluded and true or nil
        self:WritePolicyCell("raidExclusions",key,ruleId,list,name)
        if excluded and self:RuleBinding(boss,ruleId,self:SetupMode(boss))==name then self:WritePolicyCell("raidBindings",key,ruleId,"") end
    end
    list[name]=excluded and true or nil;self:Dirty();return true
end
function M:SetupData()
    local s=self.raidSetup
    return s and s.roster or self.roster,s and s.caps or self.caps
end
function M:AssignmentCandidates(boss,rule,roster,caps,mode,usage,includeInactive)
    if rule.shout then return (self:ShoutCandidates(rule.families[1])) end
    local out={};local pin=self.raidSetup and ((self.raidSetup.bindings or {})[boss..":"..rule.id] or "") or self:RuleBinding(boss,rule.id,mode)
    local excluded=self:RuleExclusions(boss,rule.id,mode)
    for guid,r in pairs(roster) do if (not rule.subgroup or r.subgroup==rule.subgroup) and (includeInactive or r.online and not r.dead and not excluded[r.name]) then
        for priority,f in ipairs(rule.families) do
            local a=self.abilities[f];local c=caps[guid] and caps[guid][f]
            local fresh=c and (c.source=="sample" or GetTime()-(c.stamp or 0)<=(c.source=="observed" and c.cd+20 or 25))
            local specOK=((f~="HYST" and f~="MOB") or not r.spec or r.spec=="BLOOD") and (f~="PS" or not r.spec or r.spec=="DISC") and (f~="GS" or not r.spec or r.spec=="HOLY") and (f~="DISP" or not r.spec or r.spec=="SHADOW")
            if self:AbilityClassAllowed(a,r.class) and (not rule.manaSelf or self:IsSupportHealer(r)) and (not a.confirmedOnly or c and c.known and c.source~="estimated") and specOK and not (f=="AM" and self.PaladinAMAllowed and not self:PaladinAMAllowed(r,rule)) and not (fresh and not c.known) then
                local quality=priority
                if self:AbilityOrderKey(rule)=="DSAC" then local dg=caps[guid] and caps[guid].DG;quality=dg and dg.known and 1 or 2 end
                out[#out+1]={guid=guid,name=r.name,family=f,confirmed=fresh and c.known and c.source~="estimated" or false,pinned=pin~="" and pin==r.name,score=quality+(r.role=="TANK" and 20 or 0)}
                break
            end
        end
    end end
    local ranks={} for i,name in ipairs(self:StandingOrder(boss,rule,mode) or {}) do ranks[name]=i end
    table.sort(out,function(a,b)
        if a.pinned~=b.pinned then return a.pinned end
        local ar,br=ranks[a.name] or 999,ranks[b.name] or 999
        if ar~=br then return ar<br end
        if a.confirmed~=b.confirmed then return a.confirmed end
        if a.score~=b.score then return a.score<b.score end
        return a.name<b.name
    end)
    if not includeInactive and pin~="" and (#out==0 or not out[1].pinned) then return {},pin end
    if out[1] then usage[out[1].guid]=(usage[out[1].guid] or 0)+1 end
    return out
end
function M:BuildRaidAssignments(raidId,includeSupport,onlyBoss)
    local raid=self.catalogRaids[raidId];local roster,caps=self:SetupData();local mode=self:SetupMode(raidId);local result={}
    if not raid then return result end
    local bosses={};for _,b in ipairs(raid.bosses) do if not onlyBoss or b.id==onlyBoss then bosses[#bosses+1]=b end end
    if includeSupport and self.supportBoss then bosses[#bosses+1]=self.supportBoss end
    for _,boss in ipairs(bosses) do
        local entry={boss=boss,rows={}};local usage={}
        for _,rule in ipairs(boss.rules) do if not rule.retired and (self.raidSetup or self:RuleEnabled(rule,mode,true)) then
            local disabled=self:RuleSetting("raidDisabled",boss.id,rule.id,mode) and true or false
            local players=self:AssignmentCandidates(boss.id,rule,roster,caps,mode,self:Copy(usage),true)
            local candidates,missing=self:AssignmentCandidates(boss.id,rule,roster,caps,mode,disabled and self:Copy(usage) or usage)
            local shared=self.remotePolicy
            if not self.raidSetup and not self:IsPolicyOwner() and shared and shared.guid==self:PolicyOwner() and shared.raid==raidId and shared.mode==mode and shared.overview[boss.id] and shared.overview[boss.id][rule.id] then
                candidates=shared.overview[boss.id][rule.id];missing=nil
            end
            entry.rows[#entry.rows+1]={rule=rule,candidates=candidates,missing=missing,disabled=disabled,players=players}
        end end
        result[#result+1]=entry
    end
    return result
end
function M:RaidAssignmentText()
    local raid=self:ViewedRaid();local roster=self:SetupData();local count=0
    for _ in pairs(roster) do count=count+1 end
    local out={raid.name.." | "..count..self:Text(" players"," játékos").." | "..self:GroupRosterLabel(),self:Text("Automatic assignments. Numbered players show the rotation; live calls select a ready player. ? = unconfirmed class suggestion.","Automatikus kiosztás. A számozott játékosok adják a rotációt; élesben az elérhető játékos kapja a feladatot. ? = nem igazolt classjavaslat.")}
    local shared=self.remotePolicy
    if not self.raidSetup and not self:IsPolicyOwner() and shared and shared.guid==self:PolicyOwner() and shared.raid==raid.id and shared.mode==self:SetupMode(raid.id) then
        out[#out+1]="Raidvezetői névsor - "..math.floor(math.max(0,GetTime()-shared.at)).." mp óta. Éles hívásnál a tényleges CD és célpont számít."
    end
    local own=self.db.assignmentView=="self";local viewer=self:AssignmentViewer();local visible=0
    local viewerName=viewer and roster[viewer] and roster[viewer].name
    if own then out[#out+1]=self:Text("My assignments","Saját feladataim")..(viewerName and " - "..viewerName or "") end
    for _,entry in ipairs(self:BuildRaidAssignments(raid.id,true)) do
        local heading=false
        if not own then
            out[#out+1]="|cffd7b56d"..entry.boss.name.."|r";heading=true
            if #entry.rows==0 then out[#out+1]=entry.boss.note or "Nincs alapértelmezett external CD-feladat." end
        end
        for _,row in ipairs(entry.rows) do
            local people={}
            for i,c in ipairs(row.candidates) do if not own or viewer and (c.guid==viewer or c.name==viewerName) then people[#people+1]="  "..i..". "..c.name.." - "..(self.abilityLabels[c.family] or c.family)..(row.rule.transfer and self:TransferPlayerLabel(row.rule,c.guid) or "")..(c.confirmed and "" or " [?]") end end
            if not own or not row.disabled and #people>0 then
            visible=visible+1
            if not heading then out[#out+1]="|cffd7b56d"..entry.boss.name.."|r";heading=true end
            local target=({healer="kevés manájú healer",raid="raid",tank="az aktuális tank",event="az eseménykor azonosított játékos (előre nem ismert)",self="saját magára"})[row.rule.target] or row.rule.target
            local scope=row.rule.heroic and " [Heroic]" or row.rule.normal and " [Normal]" or ""
            local timing=row.rule.delay and " / jel után "..row.rule.delay.." mp" or row.rule.timer and " / DBM-esemény "..string.format("%+d",row.rule.offset or 0).." mp" or " / az eseménynél"
            out[#out+1]="- "..row.rule.label..(row.disabled and " [KIKAPCSOLVA]" or "")..scope..timing.." | Célpont: "..target.."\n"..(#people>0 and table.concat(people,"\n") or "|cffff7777NINCS KIOSZTHATÓ JÁTÉKOS"..(row.missing and " ("..row.missing..")" or "").."|r")
            local excluded={};for name in pairs(self:RuleExclusions(entry.boss.id,row.rule.id,self:SetupMode(entry.boss.id))) do excluded[#excluded+1]=name end;table.sort(excluded)
            if not own and #excluded>0 then out[#out+1]="   Kizárva: "..table.concat(excluded,", ") end
            if row.rule.note then out[#out+1]="   "..row.rule.note end
            end
        end
    end
    if own and visible==0 then out[#out+1]=self.raidSetup and not viewer and self:Text("Select a sample player to preview their assignments.","Válassz mintajátékost a saját nézet kipróbálásához.") or self:Text("No assignments for you in this raid.","Ebben a raidben nincs hozzád rendelt feladat.") end
    if self.active then out[#out+1]="ÉLES: "..self.active.boss.."\n"..self:AssignmentOptionsText() end
    return table.concat(out,"\n\n")
end
function M:SetRaidBinding(boss,ruleId,name)
    if not self:CanEditAssignments() then return false end
    local b=self.catalogBosses[boss];local rule=b and b.rules[tonumber(ruleId)]
    if not rule then return false end
    local roster=self:SetupData();local valid=name==""
    for _,r in pairs(roster) do if r.name==name then for _,f in ipairs(rule.families) do if r.class==self.abilities[f].class then valid=true end end end end
    if not valid or self:RuleExclusions(boss,ruleId,self:SetupMode(boss))[name] then return false end
    local queued=self:ProposePolicyEdit("B",boss,ruleId,name)
    if queued~=nil then return queued end
    if self.raidSetup then self.raidSetup.bindings[boss..":"..ruleId]=name
    else self:WritePolicyCell("raidBindings",self:RuleStorageKey(boss,self:SetupMode(boss)),ruleId,name) end
    self:Dirty();return true
end
function M:InlineAssignmentRows()
    local raid=self:ViewedRaid();local key=raid.id..":"..self:SetupMode(raid.id)..":"..tostring(self.displayRevision or 0)
    if self.inlineCache and self.inlineCache.key==key then return self.inlineCache.rows end
    local rows={}
    for _,entry in ipairs(self:BuildRaidAssignments(raid.id,true)) do
        rows[entry.boss.id]={};for _,row in ipairs(entry.rows) do rows[entry.boss.id][row.rule.id]=row end
    end
    self.inlineCache={key=key,rows=rows};return rows
end
function M:InlineRowVisible(row)
    if not row then return false end
    if self.db.assignmentView~="self" then return true end
    if row.disabled then return false end
    local guid=self:AssignmentViewer();local roster=self:SetupData();local name=guid and roster[guid] and roster[guid].name
    for _,c in ipairs(row.candidates) do if guid and (c.guid==guid or c.name==name) then return true end end
    return false
end
function M:InlineRowText(boss,row)
    if not row then return "" end
    local rule=row.rule;local roster=self:SetupData();local guid=self:AssignmentViewer();local name=guid and roster[guid] and roster[guid].name
    local own=self.db.assignmentView=="self"
    local target=({healer="kevés manájú healer",raid="raid",tank="az aktuális tank",event="az eseménykor azonosított játékos (előre nem ismert)",self="saját magára"})[rule.target] or rule.target
    local timing=rule.delay and "jel után "..rule.delay.." mp" or rule.timer and "DBM-esemény "..string.format("%+d",rule.offset or 0).." mp" or "az eseménynél"
    if rule.support then
        target=self:RuleSetting("raidTargets","RaidSupport",rule.id,self:SetupMode()) or target
        timing=rule.threshold and (rule.support=="mana" and "mana <= " or "élet <= ")..self:SupportThreshold(rule).."%" or "hiányzó / legfeljebb 1 töltetű Earth Shield"
    end
    if rule.combatRes then target=self:Text("Tank, then healer; DPS by officer request only","Tank, utána healer; DPS csak vezetői kérésre");timing=self:Text("On death, only with a ready Rebirth","Halálkor, csak kész Rebirth esetén") end
    if rule.prepareRes then target=self:RuleSetting("raidTargets","RaidSupport",rule.id,self:SetupMode())=="@tank" and "Tank" or "Healer";timing=self:Text("Before pull only; existing Soulstone respected","Kizárólag pull előtt; meglévő Soulstone megmarad") end
    if rule.transfer then
        local caster=row.candidates[1] and row.candidates[1].guid;local mode=self:SetupMode(boss.id)
        local first=self:TransferTarget(rule,caster,false,roster,mode);local repeatTarget=self:TransferTarget(rule,caster,true,roster,mode)
        target=first and roster[first].name or "?"
        timing=self:Text("Pull, then actual cooldown; repeat target: ","Pull, utána tényleges CD; ismétlés célpontja: ")..(repeatTarget and roster[repeatTarget].name or "?")
    end
    local out={(row.disabled and "KIKAPCSOLVA - nem hoz létre éles feladatot.\n" or "").."Célpont: "..target.." | Időzítés: "..timing}
    if #row.candidates==0 then out[#out+1]="|cffff7777NINCS KIOSZTHATÓ JÁTÉKOS"..(row.missing and " ("..row.missing..")" or "").."|r" end
    if rule.tankBurst then out[#out+1]="Először a tank megfelelő saját CD-je (DBM-jelzéssel). External csak frissen igazolt kimerülés után. A lenti névsor a külső tartalék sorrendje." end
    if rule.tankBurst and not rule.earthBurst then
        local tanks={}
        for id,r in pairs(roster) do if r.role=="TANK" then
            local names={};local _,caps=self:SetupData()
            for _,d in ipairs(self.personalDefenses[r.class] or {}) do
                local c=caps[id] and caps[id][d.family]
                if not d.heal and (not d.school or d.school==rule.damageSchool) and (not d.blockable or rule.blockable) and c and c.known then names[#names+1]=self:FamilyName(d.family) end
            end
            tanks[#tanks+1]=(r.name or id)..": "..(#names>0 and table.concat(names," / ") or "saját CD-adat még nincs")
        end end
        table.sort(tanks);for _,text in ipairs(tanks) do out[#out+1]=text end
    end
    if rule.note then out[#out+1]=rule.note end
    return table.concat(out,"\n")
end
function M:InlineTaskOptions(boss,rule,order)
    if boss.support and rule.manual and not rule.generalDefense then return self:UtilityTaskOptions(boss,rule,order) end
    local function row() local rows=self:InlineAssignmentRows();return rows[boss.id] and rows[boss.id][rule.id] end
    local function people()
        local v={};local roster=self:SetupData()
        for _,r in pairs(roster) do for _,f in ipairs(rule.families) do if r.class==self.abilities[f].class then v[r.name]=r.name end end end
        return v
    end
    local function blocked() return not self:CanEditAssignments() end
    local args={
        active={type="toggle",name=self:Text("Assignment active","Aktív kiosztás"),order=0,disabled=blocked,
            get=function() return not self:RuleSetting("raidDisabled",boss.id,rule.id,self:SetupMode(boss.id)) end,
            set=function(_,v) self:SetRaidActive(boss.id,rule.id,v) end},
        summary={type="description",name=function() return self:InlineRowText(boss,row()) end,fontSize="small",order=1,hidden=function() return not self.planDetails end},
        playerStart={type="description",name="",width="full",order=9},
        reset={type="execute",name=self:Text("Automatic order","Automatikus sorrend"),order=2,disabled=blocked,func=function() self:ResetRaidOrder(boss.id,rule.id) end},
    }
    local function player(i) local r=row();return r and r.players[i] end
    local initial=row();local slots=initial and #initial.players or 0
    for i=1,slots do local position=i
        local function current() return player(position) end
        local function name() local c=current();return c and c.name end
        local function move(delta)
            local c=current();local r=row();local other=r and r.players[position+delta]
            if c and other then self:SetRaidOrderSlot(boss.id,rule.id,position+delta,c.name,true) end
        end
        local function hidden()
            local c=current();if not c then return true end
            if self.db.assignmentView~="self" then return false end
            local guid=self:AssignmentViewer();local roster=self:SetupData();local n=guid and roster[guid] and roster[guid].name
            return not (guid and (c.guid==guid or c.name==n))
        end
        args["player_"..position]={type="toggle",order=10+position*4,width=1.9,hidden=hidden,disabled=blocked,
            name=function() local c=current();return c and position..". "..c.name.." - "..(self.abilityLabels[c.family] or c.family)..(rule.transfer and self:TransferPlayerLabel(rule,c.guid) or "")..(c.confirmed and "" or " [?]") or "" end,
            desc=self:Text("Checked: this player's assignment is active.","Pipa: a játékos kiosztása aktív."),
            get=function() return name() and not self:RuleExclusions(boss.id,rule.id,self:SetupMode(boss.id))[name()] or false end,
            set=function(_,v) if name() then self:SetRaidExcluded(boss.id,rule.id,name(),not v) end end}
        args["up_"..position]={type="execute",name="",image="Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Up",imageWidth=32,imageHeight=32,imageCoords={0.15,0.85,0.15,0.85},desc=self:Text("Move up","Előrébb"),order=11+position*4,width=0.30,hidden=hidden,
            disabled=function() return blocked() or position==1 end,func=function() move(-1) end}
        args["down_"..position]={type="execute",name="",image="Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up",imageWidth=32,imageHeight=32,imageCoords={0.15,0.85,0.15,0.85},desc=self:Text("Move down","Hátrébb"),order=12+position*4,width=0.30,hidden=hidden,
            disabled=function() local r=row();return blocked() or not r or position>=#r.players end,func=function() move(1) end}
        args["break_"..position]={type="description",name="",width="full",order=13+position*4,hidden=hidden}

    end
    if self.SupportTaskOptions then self:SupportTaskOptions(boss,rule,args) end
    if not rule.transfer and not rule.prepareRes and self:PlannableTarget(rule) then args.target=self:PlanTargetOption(boss.id,rule) end
    if self.TransferTaskOptions then self:TransferTaskOptions(boss,rule,args) end
    if self.BurstTaskOptions then self:BurstTaskOptions(boss,rule,args) end
    return {type="group",inline=true,name=rule.label..(rule.heroic and " [Heroic]" or rule.normal and " [Normal]" or ""),order=order,
        hidden=function() return not self:InlineRowVisible(row()) end,args=args}

end
function M:InlineAssignmentOptions()
    self.db.raidSections=self.db.raidSections or {}
    local args={}
    local order=0
    for _,raid in ipairs({self:ViewedRaid()}) do for _,boss in ipairs(raid.bosses) do
        order=order+1
        local b=boss;local raidId=raid.id;local taskArgs={}
        if self.EncounterManaOptions then taskArgs.mana=self:EncounterManaOptions(b.id) end
        for i,rule in ipairs(b.rules) do taskArgs["task_"..rule.id]=self:InlineTaskOptions(b,rule,i) end
        if #b.rules==0 then taskArgs.note={type="description",name=b.note or "Nincs alapértelmezett external CD-feladat.",order=1} end
        args["boss_"..b.id]={type="group",name=b.name,order=order,args=taskArgs,hidden=function()
            if self:ViewedRaid().id~=raidId then return true end
            if self.db.assignmentView~="self" then return false end
            for _,row in pairs(self:InlineAssignmentRows()[b.id] or {}) do if self:InlineRowVisible(row) then return false end end
            return true
        end}
    end end
    if self.supportBoss then
        local tasks={};for i,rule in ipairs(self.supportBoss.rules) do if not rule.retired then tasks["task_"..rule.id]=self:InlineTaskOptions(self.supportBoss,rule,i) end end
        tasks.roster={type="group",name=self:Text("Raid members","Raidtagok"),inline=true,order=100,args={text={type="description",name=function() return self:RaidSetupRosterText() end,order=1}}}
        args.boss_RaidSupport={type="group",name=self:Text("General / raid support","Általános / raid-támogatás"),order=0.5,args=tasks}
    end
    args.empty={type="description",order=0,name=function()
        return self.raidSetup and not self:AssignmentViewer() and self:Text("Select a sample player to preview their assignments.","Válassz mintajátékost a saját nézet kipróbálásához.") or self:Text("No assignments for you in this raid.","Ebben a raidben nincs hozzád rendelt feladat.")
    end,hidden=function()
        if self.db.assignmentView~="self" then return true end
        for _,rows in pairs(self:InlineAssignmentRows()) do for _,row in pairs(rows) do if self:InlineRowVisible(row) then return true end end end
        return false
    end}
    return {type="group",name=self:Text("Encounters","Encounterek"),childGroups="tree",order=6,args=args}
end
function M:TemplatePlanOptions()
    local blocked=function() return self.active~=nil or InCombatLockdown() end
    return {type="group",name=self:Text("Raid assignments","Raidkiosztás"),order=1,args={
        details={type="toggle",name=self:Text("Show task details","Feladatleírások"),order=5.6,get=function() return self.planDetails end,set=function(_,v) self.planDetails=v;self:Dirty() end},
        info={type="description",name=self:Text("Automatic assignments, grouped by encounter. Change the player order, exclusions or active switch directly at each task.","Automatikus kiosztás encounterenként. Minden alkalmas játékos külön sor: Fel/Le állítja a sorrendet, a mellette lévő kapcsoló az ő kiosztását aktiválja. A teljes feladatnak külön Aktív kiosztás kapcsolója van."),order=1},
        view=self:AssignmentViewOption(1.1),
        sampleViewer={type="select",name=self:Text("Sample player to view","Mintajátékos nézőpontja"),order=1.2,hidden=function() return not self.raidSetup or self.db.assignmentView~="self" end,
            values=function() local v={} for guid,r in pairs(self.raidSetup and self.raidSetup.roster or {}) do v[guid]=r.name end return v end,
            get=function() return self.raidSetup and self.raidSetup.viewGUID end,
            set=function(_,v) if self.raidSetup and self.raidSetup.roster[v] then self.raidSetup.viewGUID=v;self:Dirty() end end},
        raid={type="select",name=self:Text("Raid or dungeon","Raid vagy dungeon"),order=2,
            values=function()
                local v={AUTO=self:Text("Current instance","Aktuális instance")}
                for _,r in pairs(self.navigationRaids or self.raidCatalog) do v[r.id]=r.name end
                for id,meta in pairs(self.dungeonModules or {}) do v[id]=meta.name.." (5)" end
                return v
            end,get=function() return self.viewRaid or "AUTO" end,
            set=function(_,v)
                if self.dungeonModules and self.dungeonModules[v] and not self:LoadDungeonModule(v,true) then return end
                if self.catalogRaids[v] and self.catalogRaids[v].bossIDs and not self:LoadRaidModule(v,true) then return end
                self.viewRaid=v~="AUTO" and v or nil
                if self.raidSetup then
                    local raid=self:ViewedRaid()
                    if self.raidSetup.size==5 then self.raidSetup.mode=raid.kind=="party" and (raid.id==self.dungeonZone and self.dungeonDifficulty or 2) or 1 end
                    if raid and raid.bosses[1] then self:SetNavigationBoss(raid.bosses[1].id,true) end
                    self:RefreshTestPanels()
                end
                self:MarkPolicyDirty();self:Dirty();self:InstallOptions()
            end},
        setup5={type="execute",name=self:Text("5-player sample party","5 fős mintaparty"),order=2.9,disabled=blocked,func=function() self:LoadRaidSetup(5) end},
        setup10={type="execute",name=function() return __m("10 fős mintaraid") end,order=3,disabled=blocked,func=function() self:LoadRaidSetup(10) end},
        setup25={type="execute",name=function() return __m("25 fős mintaraid") end,order=4,disabled=blocked,func=function() self:LoadRaidSetup(25) end},
        real={type="execute",name=self:Text("Use current group","Aktuális csoport használata"),order=5,hidden=function() return not self.raidSetup end,func=function() self:StopPanelTest();self:InstallOptions() end},
        sampleTanks={type="select",name=self:Text("Sample tanks","Mintatankok"),order=4.2,hidden=function() return not self.raidSetup or self.raidSetup.size==5 end,disabled=blocked,values={PALABDK="Protection Paladin + Blood DK",WARRBDK="Protection Warrior + Blood DK",BEARBDK="Feral Bear + Blood DK"},get=function() return self.raidSetup and self.raidSetup.tankPreset end,set=function(_,v) if self.raidSetup then self:LoadRaidSetup(self.raidSetup.size,v,self.raidSetup.variant) end end},
        sampleVariant={type="select",name=self:Text("Sample composition","Mintafelállás"),order=4.3,hidden=function() return not self.raidSetup end,disabled=blocked,values=function()
            local party=self.raidSetup and self.raidSetup.size==5
            return {MAIN=party and self:Text("Standard party","Alap party") or self:Text("Guild ICC composition","Guild ICC-felállás"),SUPPORT=self:Text("Alternative ability coverage","Kiegészítő képességteszt")}
        end,get=function() return self.raidSetup and self.raidSetup.variant end,set=function(_,v) if self.raidSetup then self:LoadRaidSetup(self.raidSetup.size,self.raidSetup.tankPreset,v) end end},
        context={type="description",order=5.1,name=function()
            local roster=self:SetupData();local count=0;for _ in pairs(roster) do count=count+1 end
            return self:ViewedRaid().name.." | "..count.." játékos | "..self:GroupRosterLabel().."\n"..self:AssignmentSyncStatus()
        end},
        assignments=self:InlineAssignmentOptions(),
        automatic={type="toggle",name=function() return __m("Automatikus éles kiosztás") end,order=5.5,get=function() return self.db.automatic end,set=function(_,v) self.db.automatic=v end,disabled=blocked},
    }}
end
