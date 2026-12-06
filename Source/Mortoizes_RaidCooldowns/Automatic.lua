local M=MortoizesRaidCooldowns
local function contains(t,value) for _,v in ipairs(t or {}) do if v==value then return true end end end
local function cid(guid) return type(guid)=="string" and tonumber(guid:sub(9,12),16) end
function M:EncounterEntity(guid)
    return self.roster[guid] or self.encounterUnits and self.encounterUnits[guid]
end
function M:EncounterUnitScan(rule)
    local units={"boss1","boss2","boss3","boss4","target","focus"}
    for _,r in pairs(self.roster) do if r.unit then units[#units+1]=r.unit.."target" end end
    local boss=self.active and self.catalogBosses[self.active.boss]
    for _,unit in ipairs(units) do
        local guid=UnitGUID(unit);local npc=cid(guid)
        local friendly=boss and boss.friendlyNPC
        if friendly and npc==friendly.id then
            self.encounterUnits=self.encounterUnits or {};self.encounterUnits[guid]={name=friendly.name,unit=unit,online=true,dead=UnitIsDeadOrGhost(unit) and true or false}
        end
        if boss and npc and (rule.npc and npc==rule.npc or not rule.npc and contains(boss.npcs,npc)) then
            local target=UnitGUID(unit.."target");local r=target and self.roster[target]
            if r and r.online and not r.dead then return r.name end
        end
    end
end
function M:AutoProfile(boss,mode)
    local p={boss=boss.id,mode=mode,rows={}}
    for _,rule in ipairs(boss.rules) do if self:RuleEnabled(rule,mode) then
        p.rows[#p.rows+1]={id="c"..rule.id,ruleId=rule.id,family=rule.families[1],trigger="timer",key=rule.timer or rule.spells[1],occurrence=1,offset=rule.offset or 0,window=rule.window or 4,lead=5,target=({tank="@tank",event="@event",self="@self"})[rule.target] or rule.target,pin="",waitingTemplate=true}
    end end
    for _,rule in ipairs(self.supportBoss.rules) do if not rule.manual and not rule.transfer and self:RuleEnabled(rule,mode) then
        p.rows[#p.rows+1]={id="support"..rule.id,supportPlaceholder=rule.id,family=rule.families[1],trigger="timer",key=rule.spells[1],occurrence=1,offset=0,window=rule.window,lead=0,target="@target",pin="",waitingTemplate=true}
    end end
    return p
end
function M:BeginAutomatic(bossId,mode,started,epoch)
    local boss=self.catalogBosses[bossId]
    if not boss or boss.support or self.active or not self:IsCoordinator() then return false end
    self.raidSetup=nil;self:Dirty()
    local profile=self:AutoProfile(boss,mode)
    if #profile.rows==0 then return false end
    local ok=self:Arm(profile,GetTime());if not ok then return false end
    self.autoState={boss=boss,serial=0,seen={},fired={},usage={},stopped=false};self.encounterUnits={}
    self.raidSetup=nil
    local ok=self:StartPull(bossId,mode,started,epoch)
    if ok then self:StartBurstTasks(GetTime());self:UpdateTransfers(GetTime()) end
    return ok
end
function M:NewAutoTask(rule,due,target,now)
    local state=self.autoState;if not state then return end
    state.fired=state.fired or {}
    if rule.once and state.fired[rule.id] then return end
    -- Stable, unique identity per occurrence; never mutate a published placeholder.
    for i=#self.tasks,1,-1 do if self.tasks[i].waitingTemplate and self.tasks[i].ruleId==rule.id then table.remove(self.tasks,i) end end
    if #self.tasks>=32 then for i,old in ipairs(self.tasks) do if old.state=="FINAL" then table.remove(self.tasks,i);break end end end
    if #self.tasks>=32 then self:NotificationLog("rule:"..tostring(rule.boss)..":"..rule.id,"task_capacity_32");return end
    if rule.once then state.fired[rule.id]=true end
    state.serial=state.serial+1
    local t={id="a"..state.serial,ruleId=rule.id,state="PLANNED",result="UNKNOWN",resultRevision=1,evidence={},coverage={}}
    self.tasks[#self.tasks+1]=t
    t.waitingTemplate=nil;t.autoRule=rule;t.due=due;t.target=target or "@target";t.family=rule.families[1];t.pin="";t.lead=5;t.window=rule.window or 4;t.offset=rule.offset or 0;t.trigger="timer";t.key=rule.timer or rule.spells[1];t.occurrence=1
    self:AssignAutoTask(t,now)
    return t
end
function M:AssignAutoTask(t,now)
    local rule=t.autoRule;if not rule or rule.transfer or t.called or t.promoted or t.cast then return end
    local oldTarget,oldFamily=t.target,t.family
    if rule.target=="tank" then
        local chosen=self:RuleSetting("raidTargets",rule.boss,rule.id,self.active.mode)
        local r=chosen and self.roster[self:Resolve(chosen)]
        t.target=chosen and (r and r.online and not r.dead and self:IsAssignmentTank(r) and r.name or "@tank_unavailable") or self:EncounterUnitScan(rule) or "@tank"
    elseif self.autoState and self.autoState.boss and self.autoState.boss.friendlyNPC and rule.target==self.autoState.boss.friendlyNPC.name then self:EncounterUnitScan(rule);t.target=rule.target
    elseif rule.target=="raid" then t.target="raid" end
    local target=self:Resolve(t.target)
    if rule.nonTank and target and self.roster[target] and self.roster[target].role=="TANK" then t.target="@nonTank" end
    if rule.tankBurst and not rule.earthBurst and target then
        local d,reason=self:PersonalDefenseState(target,t.due,now,rule.damageSchool,false,rule.blockable)
        t.tankGate=reason
        if d then
            local r=self.roster[target]
            t.family=d.family;t.pin=r.name;t.primary=nil;t.backup=nil
            t.autoEligible={[target]=d.family};t.autoRank={[target]=1}
            t.window=math.min(rule.window or 4,d.duration)
            if oldTarget~=t.target or oldFamily~=t.family then self.autoState.serial=self.autoState.serial+1;t.id="a"..self.autoState.serial;t.prewarn=nil end
            self:Allocate(self.tasks,now);return
        end
    end
    local pin=self:RuleBinding(self.active.boss,rule.id,self.active.mode)
    -- The overview and live path use the same per-encounter rotation ordering.
    local candidates={};local usage={}
    for _,q in ipairs(self.autoState.boss.rules) do if self:RuleEnabled(q,self.active.mode) then
        local list=self:AssignmentCandidates(self.active.boss,q,self.roster,self.caps,self.active.mode,usage)
        if q.id==rule.id then candidates=list;break end
    end end
    if rule.parallel then
        local usable={};local blocked=self.autoState.parallelBlocked or {}
        for _,c in ipairs(candidates)do if not blocked[c.guid]then usable[#usable+1]=c end end
        candidates=usable
    end
    if rule.earthBurst then
        local r=target and self.roster[target];local charges,owner,observed
        if r then charges,owner,observed=self:SupportBuff(r,"ES") end
        local filtered={}
        if observed and charges==nil then for _,c in ipairs(candidates) do if self:SupportCasterAllowed(c,target,owner) then filtered[#filtered+1]=c end end end
        candidates=filtered
    end
    t.autoEligible={};t.autoRank={};for i,c in ipairs(candidates) do t.autoEligible[c.guid]=c.family;t.autoRank[c.guid]=i end
    t.pin=pin;t.primary=nil
    for _,c in ipairs(candidates) do
        if (pin=="" or c.name==pin) and self:Available(c.guid,c.family,t.due,now) then
            -- Respect assignments already reserved for the same spell/cooldown.
            local clash=false
            for _,other in ipairs(self.tasks) do
                if other~=t and other.primary==c.guid and other.due and other.state~="FINAL" and (other.family==c.family or (other.family=="DG" or other.family=="DSAC") and (c.family=="DG" or c.family=="DSAC")) and math.abs(other.due-t.due)<self.caps[c.guid][c.family].cd then clash=true end
            end
            if not clash then t.family=c.family;t.pin=c.name;break end
        end
    end
    if rule.target=="tank" then
        local caster=self:Resolve(t.pin)
        local chosen=self:PersonalPlanValue("raidTargets",rule.boss,rule.id,caster,self.active.mode)
        if chosen~=nil then
            local r=chosen~="" and self.roster[self:Resolve(chosen)]
            t.target=chosen~="" and (r and r.online and not r.dead and self:IsAssignmentTank(r) and r.name or "@tank_unavailable") or self:EncounterUnitScan(rule) or "@tank"
        end
    end
    if rule.target=="self" then t.target=t.pin~="" and t.pin or "@self" end
    if oldTarget~=t.target or oldFamily~=t.family then self.autoState.serial=self.autoState.serial+1;t.id="a"..self.autoState.serial end
    self:Allocate(self.tasks,now)
end
function M:AutoTimer(id,key,duration,now,boss,count,source,kind)
    local s=self.autoState;if not s or not self.active or boss~=self.active.boss or not self:IsCoordinator() then return false end
    if not self:Finite(duration) or duration<0 or duration>1800 then return true end
    local old=self.timers[id]
    local n=count or (old and (old.paused or old.ends>now) and old.count) or (self.timerCounts[key] or 0)+1
    for _,rule in ipairs(s.boss.rules) do if rule.timer==key and self:RuleEnabled(rule,self.active.mode) and (","..(rule.kind or "cd,next")..","):find(","..tostring(kind)..",",1,true) then
        local existing
        for _,t in ipairs(self.tasks) do if t.autoRule==rule and t.timer==id and t.timerOccurrence==n then existing=t;break end end
        if not existing then
            local t=self:NewAutoTask(rule,now+duration+(rule.offset or 0),rule.target,now)
            if t then t.occurrence=n;t.timer=id;t.timerOccurrence=n;if t.due-now<=6 then self:SendAutoCall(t,now) end end
        end
    end end
    -- Only accepted timers are allowed to advance occurrence counts.
    local relevant=false;for _,t in ipairs(self.tasks) do if t.autoRule and t.timer==id and t.timerOccurrence==n then relevant=true end end
    if relevant then self:TimerStart(id,key,duration,now,boss,n,source) end
    return true
end
function M:MarkedRecipient(name)
    local guid=self:Resolve(name);local r=guid and self.roster[guid]
    local mark=r and r.unit and GetRaidTargetIndex and GetRaidTargetIndex(r.unit)
    return mark and "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_"..mark..":14|t "..name or name,mark
end
function M:QueueParallelExternal(rule,guid,spell,now)
    local s=self.autoState;if not s then return end
    s.parallelBlocked=s.parallelBlocked or {};s.parallelBlocked[guid]=true
    s.parallel=s.parallel or {};local wave=s.parallel[rule.id]
    if not wave then wave={rule=rule,due=now+.3,targets={}};s.parallel[rule.id]=wave end
    wave.targets[guid]=spell
end
function M:ReleaseParallelMarks(target)
    local s=self.autoState;local owned=s and s.parallelOwned;if not owned then return end
    for guid,mark in pairs(owned)do if not target or target==guid then
        local r=self.roster[guid]
        if not self.raidSetup and self:GroupController()and r and r.unit and UnitGUID(r.unit)==guid and GetRaidTargetIndex and GetRaidTargetIndex(r.unit)==mark and SetRaidTarget then SetRaidTarget(r.unit,0)end
        owned[guid]=nil
    end end
end
function M:FlushParallelExternals(now)
    local s=self.autoState;if not s or not s.parallel then return end
    for id,wave in pairs(s.parallel)do if now>=wave.due then
        s.parallel[id]=nil;local victims,used={},{}
        for guid,r in pairs(self.roster)do
            local mark=r.unit and GetRaidTargetIndex and GetRaidTargetIndex(r.unit);if mark then used[mark]=true end
            if wave.targets[guid]and r.online and not r.dead and not(r.unit and UnitIsDeadOrGhost and UnitIsDeadOrGhost(r.unit))then victims[#victims+1]={guid=guid,row=r,mark=mark}end
        end
        table.sort(victims,function(a,b)
            local x,y=self:IsSupportHealer(a.row),self:IsSupportHealer(b.row);if x~=y then return x end
            if x then local p,q=self:HealerPriority(a.row),self:HealerPriority(b.row);if p~=q then return p<q end end
            return a.row.name<b.row.name
        end)
        local healers={}
        for _,v in ipairs(victims)do
            -- DBM / existing raid marks win. Only an authorized coordinator may
            -- fill an unmarked target; never steal an occupied raid marker.
            if not v.mark and not self.raidSetup and self:GroupController()and v.row.unit and UnitGUID(v.row.unit)==v.guid and SetRaidTarget then
                for mark=8,1,-1 do if not used[mark]then SetRaidTarget(v.row.unit,mark);used[mark]=true;v.mark=mark;s.parallelOwned=s.parallelOwned or {};s.parallelOwned[v.guid]=mark;break end end
            end
            local t=self:NewAutoTask(wave.rule,now+.1,v.row.name,now)
            if t then t.key=wave.targets[v.guid];t.parallel=true;t.lead=0;self:SendAutoCall(t,now)end
            if self:IsSupportHealer(v.row)then healers[#healers+1]=self:MarkedRecipient(v.row.name)end
        end
        if #victims>0 then self:PlanChanged()end
        if #healers>0 and self:EffectiveCallView()=="all"then
            -- RL observation follows optional others channels and their queue;
            -- it must not compete with mandatory personal external calls.
            self:ShowAlert(self:Text("Healer on Bone Spike: ","Healer Bone Spike-on: ")..table.concat(healers,", "),true,{settings=self:NotificationSettings({notificationKey="utility:healercontrol"},"others")})
        end
    end end
end
function M:AutoCombat(event,source,target,spell,amount,now)
    local s=self.autoState
    -- A recipient client has no coordinator autoState. Its own CLEU evidence
    -- must still cancel a released/dead target before the pending call fires.
    if self.active and self.active.boss=="LordMarrowgar"and (event=="SPELL_AURA_REMOVED"and spell==69065 or event=="UNIT_DIED"or event=="UNIT_DESTROYED")then
        if s and s.parallelBlocked then s.parallelBlocked[target]=nil end
        for _,wave in pairs(s and s.parallel or {})do wave.targets[target]=nil end
        for _,t in ipairs(self.tasks)do if t.autoRule and t.autoRule.parallel and self:Resolve(t.target)==target and not t.cast and t.state~="FINAL"then self:FinishTask(t,"CANCELLED","TARGET_RELEASED",now)end end
        self:ReleaseParallelMarks(target);self:Dirty();return
    end
    if not s or not self.active or not self:IsCoordinator() then return end
    local rules=s.boss.rules
    if s.eventRulesSource~=rules or s.eventRulesBoss~=s.boss then
        s.eventRulesSource=rules;s.eventRulesBoss=s.boss;s.eventRules={}
        for _,rule in ipairs(rules) do if rule.event then
            local list=s.eventRules[rule.event] or {};s.eventRules[rule.event]=list;list[#list+1]=rule
        end end
    end
    local relevant=s.eventRules[event];if not relevant then return end
    for _,rule in ipairs(relevant) do
        if (not rule.burst or self:BurstMode(rule,self.active.mode)=="event") and self:MovementSpellMatches(rule,spell) and self:RuleEnabled(rule,self.active.mode) and (not rule.stacks or tonumber(amount) and tonumber(amount)>=rule.stacks) then
            local recipient=rule.sourceTarget and source or target
            local r=recipient and self.roster[recipient]
            if rule.target~="event" or r and r.online and not r.dead and not (rule.nonTank and r.role=="TANK") and (not rule.onlyTank or r.role=="TANK" or r.role=="MAINTANK") then
                local token=rule.id..":"..(rule.target=="event" and recipient or "raid")
                if (not s.seen[token] or now-s.seen[token]>=(rule.throttle or 5)) and (rule.families[1]~="HOF" or not r or self:SupportBuff(r,"HOF")==nil) then
                    s.seen[token]=now
                    if rule.parallel then self:QueueParallelExternal(rule,recipient,spell,now)
                    else local t=self:NewAutoTask(rule,now+(rule.delay or 0.25),rule.target=="event" and r.name or rule.target,now)
                        if t then t.key=spell;self:PlanChanged();self:SendAutoCall(t,now) end
                    end
                end
            end
        end
    end
end
function M:UpdateAutoTasks(now)
    if not self.autoState or not self.active or not self:IsCoordinator() then return end
    self:FlushParallelExternals(now)
    for _,t in ipairs(self.tasks) do if t.autoRule and t.due and not t.called and t.state~="FINAL" and now>=t.due-t.lead then
        local old=(t.primary or "")..":"..t.target..":"..t.family
        if not t.primary or t.target:sub(1,1)=="@" or t.autoRule.target=="tank" then self:AssignAutoTask(t,now) end
        if old~=(t.primary or "")..":"..t.target..":"..t.family then self:PlanChanged();if t.due-now<=6 then self:SendAutoCall(t,now) end end
    end end
end

-- A target is often known only at aura application. Send that one assignment ahead
-- of the paced full snapshot so a HoP/Sac call is not delayed by the whole plan.
function M:SendAutoCall(t,now)
    if self.TaskTankGate and not self:TaskTankGate(t,now) then return false end
    if not self:IsCoordinator() or not self.active or not t.primary or not self:Resolve(t.target) and t.target~="raid" then return false end
    self.outbox=self.outbox or {};if #self.outbox>=150 then return false end
    self.revision=self.revision+1;self.active.revision=self.revision
    local revision=self.revision;local boss=self.active.boss;local mode=self.active.mode;local started=self.active.started
    local due=t.due
    local wire={"U",self.epoch,self.db.serial,revision,boss,mode,0,t.id,t.family,t.target,t.primary,"",t.window,t.lead,t.key}
    local packet=function(at)
        wire[2]=self.epoch;wire[3]=self.db.serial;wire[7]=at-started;wire[12]=string.format("%.2f",due-at)
        return table.concat(wire,"|")
    end
    self.autoCallPackets=self.autoCallPackets or setmetatable({},{__mode="k"})
    local position=1
    while self.outbox[position] and self.autoCallPackets[self.outbox[position]] do position=position+1 end
    self.autoCallPackets[packet]=true;table.insert(self.outbox,position,packet)
    return true
end
function M:ReceiveAutoCall(a,guid,now)
    if #a~=15 or guid~=self.leaderGUID then return false end
    local epoch,serial,revision,mode,elapsed,remaining,window,lead=tonumber(a[2]),tonumber(a[3]),tonumber(a[4]),tonumber(a[6]),tonumber(a[7]),tonumber(a[12]),tonumber(a[13]),tonumber(a[14])
    for _,v in ipairs({epoch or false,serial or false,revision or false,mode or false,elapsed or false,remaining or false,window or false,lead or false}) do if not self:Finite(v) then return false end end
    if epoch<1 or epoch>1e12 or serial<1 or serial>1e9 or revision<1 or revision>1e9 or epoch%1~=0 or serial%1~=0 or revision%1~=0 or remaining < -math.min(10,window) or remaining>30 or elapsed<0 or elapsed>36000 then return false end
    local observed=self.active or self.observedEncounter
    if not observed or observed.boss~=a[5] or observed.mode~=mode or math.abs(observed.started-(now-elapsed))>10 then return false end
    local previous=self.receivedVersion
    if previous and previous.guid==guid and (epoch<previous.epoch or epoch==previous.epoch and (serial<previous.serial or serial==previous.serial and revision<=previous.revision)) then return false end
    local caster=self.roster[a[11]];local ability=self.abilities[a[9]]
    if not caster or not ability or not self:AbilityClassAllowed(ability,caster.class) or a[10]~="raid" and not self:Resolve(a[10]) then return false end
    if ability.selfOnly and self:Resolve(a[10])~=a[11] then return false end
    local row={id=a[8],family=a[9],target=a[10],pin=caster.name,trigger="pull",key=tonumber(a[15]),occurrence=1,offset=0,window=window,lead=lead}
    if not self:ValidateProfile({boss=a[5],mode=mode,rows={row}}) then return false end
    for _,rule in ipairs(self.catalogBosses[a[5]]and self.catalogBosses[a[5]].rules or {})do
        if rule.parallel and contains(rule.spells,row.key)and contains(rule.families,row.family)then row.parallel=true;row.autoRule=rule;row.ruleId=rule.id;break end
    end
    local old
    for _,t in ipairs(self.tasks) do if t.id==row.id then old=t;break end end
    if old and (old.called or old.cast or old.state=="FINAL") then return false end
    if not old and #self.tasks>=32 then return false end
    local t=old or row
    for k,v in pairs(row) do t[k]=v end
    t.primary=a[11];t.due=now+remaining;t.state="PLANNED";t.result="UNKNOWN";t.resultRevision=1;t.evidence=t.evidence or {};t.coverage=t.coverage or {}
    if not self.active and self.groupCombat then self:StopGroupCombat(true) end
    if not self.active then self.active={boss=a[5],mode=mode,started=observed.started,id=tostring(epoch),revision=revision,coordinatorEpoch=epoch};self.tasks={};self.timers={};self.timerCounts={};self.db.interrupted={boss=a[5]};old=nil end
    if not old then self.tasks[#self.tasks+1]=t end
    self.receivedVersion={guid=guid,epoch=epoch,serial=serial,revision=revision};self.incoming=nil;self:Dirty();return true
end

function M:TaskInstruction(t)
    if t.autoRule and t.autoRule.instruction then return t.autoRule.instruction end
    local b=self.active and self.catalogBosses[self.active.boss]
    if b then for _,r in ipairs(b.rules) do
        if r.instruction and contains(r.families,t.family) and (r.timer==t.key or contains(r.spells,t.key)) then return r.instruction end
    end end
end

function M:AcceptEncounterTimer(bossId,key,kind)
    local boss=self.catalogBosses and self.catalogBosses[bossId];if not boss then return true end
    local found=false
    for _,r in ipairs(boss.rules) do if r.timer==key then
        found=true
        if (","..(r.kind or "cd,next")..","):find(","..tostring(kind)..",",1,true) then return true end
    end end
    return not found
end

function M:StartMovementTasks(now,stage)
    local s=self.autoState
    if not s or not self.active or not self:IsCoordinator() then return end
    for _,rule in ipairs(s.boss.rules) do if rule.stage==stage and self:RuleEnabled(rule,self.active.mode) then
        for guid,r in pairs(self.roster) do if r.online and not r.dead and r.unit and (r.role=="TANK" or r.role=="MAINTANK") then
            local slowed=false
            for i=1,40 do local name,_,_,_,_,_,_,_,_,_,id=UnitDebuff(r.unit,i)
                if not name then break end
                if contains(rule.spells,id) then slowed=true;break end
            end
            local token=rule.id..":"..guid
            if slowed and self:SupportBuff(r,"HOF")==nil and (not s.seen[token] or now-s.seen[token]>=30) then
                s.seen[token]=now
                local t=self:NewAutoTask(rule,now,r.name,now)
                if t then self:PlanChanged();self:SendAutoCall(t,now) end
            end
        end end
    end end
end

function M:MovementSpellMatches(rule,spell)
    if contains(rule.spells,spell) then return true end
    if not rule.movement then return false end
    local name=GetSpellInfo(spell);if not name then return false end
    for _,id in ipairs(rule.spells) do if name==GetSpellInfo(id) then return true end end
    return false
end
