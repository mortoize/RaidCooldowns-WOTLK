local M=MortoizesRaidCooldowns
-- Only the elected coordinator allocates Rebirth. No DPS auto-resurrection.
function M:UpdateCombatRes(now)
    if not self.active or not self.db.enabled or self.raidSetup or not self:LiveCooldownContext() or now<(self.nextCombatRes or 0) then return end
    self.nextCombatRes=now+1
    local context=self.active
    if self.resContext~=context then self.resContext=context;self.resDeaths={} end
    local deaths=self.resDeaths;local targets={}
    local rule=self.supportBoss.rules[14]
    if not rule or not self:RuleEnabled(rule,self.active.mode) then return end
    for guid,r in pairs(self.roster) do
        if not r.dead then deaths[guid]=nil
        elseif r.online and r.unit and not (UnitIsGhost and UnitIsGhost(r.unit)) then
            local rank=self:IsAssignmentTank(r) and 1 or self:IsSupportHealer(r) and 2
            if rank then targets[#targets+1]={guid=guid,rank=rank,name=r.name} end
        end
    end
    table.sort(targets,function(a,b) if a.rank~=b.rank then return a.rank<b.rank end;return a.name<b.name end)
    local warned=false
    for _,target in ipairs(targets) do
        local state=deaths[target.guid] or {};deaths[target.guid]=state
        if not state.notified and not warned then
            self:ShowAlert((target.rank==1 and "Tank down: " or "Healer down: ")..target.name.."!",true,{settings=self:NotificationSettings({notificationKey="utility:death",predictive=false})})
            state.notified=true;warned=true
        end
    end
    for _,target in ipairs(targets) do
        local state=deaths[target.guid]
        -- Existing observed or synchronized requests prevent a second request per death.
        for _,task in ipairs(self.tasks) do if task.family=="REBIRTH" and task.due and self:Resolve(task.target)==target.guid and (task.due>=(state.since or now) or not state.since and (task.state~="FINAL" or task.cast and now-task.cast<30)) then state.requested=true end end
        state.since=state.since or now
        if not state.requested and self:IsCoordinator() and self.autoState then
            local task=self:CreateSupportTask(rule,target.guid,nil,now)
            if task then state.requested=true;return end
            -- Do not spend the last ready resurrection on a lower-priority death.
            return
        end
    end
end
