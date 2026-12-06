local M=MortoizesRaidCooldowns

local function available(member)
    return member and member.online and not member.dead and
        (not member.unit or UnitIsConnected(member.unit) and not UnitIsDeadOrGhost(member.unit))
end

-- Freeze the last shared assignment order for the pull. Every client listens
-- to its own combat log; no addon packet requests a dungeon mechanic warning.
function M:PrepareDungeonCalls(observed)
    local boss=self.catalogBosses[observed.boss]
    if not self.db.enabled or not self.db.automatic or self.rosterKind~="party" or observed.mode~=2 or
        not boss or boss.raid~=self.dungeonZone or #boss.rules==0 then return end
    local plan=self:IsPolicyOwner() and self.publishedDungeonPlan or self.remotePolicy
    if not plan or plan.raid~=boss.raid or plan.mode~=observed.mode or not plan.overview[boss.id] then return end
    local rows={}
    for _,rule in ipairs(boss.rules) do
        if self:RuleEnabled(rule,observed.mode) then rows[rule.id]=plan.overview[boss.id][rule.id] end
    end
    observed.dungeonCalls={rows=rows,seen={},cooldowns={},tasks={},slots={}}
end

function M:ObserveDungeonMechanic(event,source,target,spell,now)
    local observed=self.observedEncounter
    local state=observed and observed.dungeonCalls
    if not state or not self.db.enabled or not self.db.automatic or self.raidSetup or self.rosterKind~="party" then return end
    if self.roster[source] and event=="SPELL_CAST_SUCCESS" then
        for _,family in ipairs(self.castFamilies[spell] or {}) do
            local cap=self.caps[source] and self.caps[source][family]
            state.cooldowns[source..family]=now+(cap and cap.cd or self.abilities[family].cd)
            for _,task in ipairs(state.tasks) do
                if task.primary==source and task.family==family and now<=task.due+task.window then
                    task.cast=now;task.state="FINAL";self:Dirty()
                end
            end
        end
        return
    end
    local npc=type(source)=="string" and source:match("^0[xX][fF]130(%x%x%x%x%x%x)%x%x%x%x%x%x$")
    if not npc then return end
    local boss=self.catalogBosses[observed.boss]
    local matched=false
    for _,id in ipairs(boss.npcs) do if tonumber(npc,16)==id then matched=true;break end end
    if not matched then return end
    for _,rule in ipairs(boss.rules) do
        if rule.event==event and now>=(state.seen[rule.id] or 0) then
            for _,id in ipairs(rule.spells) do if id==spell then
                local victim=self.roster[target]
                if rule.target=="event" and not available(victim) then return end
                state.seen[rule.id]=now+rule.window
                for _,candidate in ipairs(state.rows[rule.id] or {}) do
                    local guid=self:Resolve(candidate.name)
                    local member=self.roster[guid]
                    local family=candidate.family
                    if candidate.confirmed and available(member) and now>=(candidate.ready or 0) and
                        (family~="HOSAC" or guid~=target or rule.target~="event") and now>=(state.cooldowns[guid..family] or 0) then
                        if guid==self.selfGUID and not self.simulation then
                            self:OwnCapabilities(now,"cached")
                            if not self:CommandReady(guid,family) then return end
                        end
                        local task={id=rule.id,autoRule=rule,family=family,primary=guid,target=rule.target=="event" and victim.name or "raid",
                            due=now,window=rule.window,called=true,state="CALLED"}
                        local slot=state.slots[rule.id] or #state.tasks+1
                        state.slots[rule.id]=slot;state.tasks[slot]=task
                        self:Dirty()
                        if self:WatchRaidCall(guid) then self:Alert(task,true) end
                        return
                    end
                end
            end end
        end
    end
end
