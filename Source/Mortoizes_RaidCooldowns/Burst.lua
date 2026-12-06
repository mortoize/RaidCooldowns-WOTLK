local M=MortoizesRaidCooldowns
function M:BurstMode(rule,mode)
    local choice=self:RuleSetting("raidBurst",rule.boss,rule.id,mode)
    return choice and choice~="default" and choice or rule.burstDefault
end
function M:BurstDelay(rule,mode)
    return self:RuleSetting("raidBurstDelay",rule.boss,rule.id,mode) or (rule.burstDefault=="pull" and rule.burstValue or 10)
end
function M:StartBurstTasks(now,stage,manual)
    local s=self.autoState
    if not s or not self.active or not self:IsCoordinator() then return false end
    local created=false
    for _,rule in ipairs(s.boss.rules) do if rule.burst and self:RuleEnabled(rule,self.active.mode) then
        local mode=self:BurstMode(rule,self.active.mode)
        local matches=manual or stage and mode=="stage" and stage==rule.burstValue or not stage and not manual and mode=="pull"
        if matches and not s.fired[rule.id] then
            local due=manual and now+5 or stage and now+8 or self.active.started+self:BurstDelay(rule,self.active.mode)
            -- A late DBM recovery must not issue an obsolete opening burst call.
            if due>=now then
                local t=self:NewAutoTask(rule,due,"raid",now)
                if t then self:PlanChanged();created=true end
            end
        end
    end end
    return created
end
function M:BurstTaskOptions(boss,rule,args)
    local blocked=function() return not self:CanEditAssignments() end
    if rule.burst then
        local default=rule.burstDefault=="pull" and self:Text("Opening burst","Nyitó burst") or rule.burstDefault=="stage" and self:Text("DBM phase ","DBM fázis ")..rule.burstValue or rule.burstDefault=="event" and rule.label or self:Text("Leader call: /mrc hero","Vezetői hívás: /mrc hero")
        args.timing={type="select",name=self:Text("Burst timing","Burst időzítése"),order=3,disabled=blocked,
            values={default=self:Text("Template: ","Sablon: ")..default,pull=self:Text("After pull","Pull után"),manual=self:Text("Leader call: /mrc hero","Vezetői hívás: /mrc hero")},
            get=function() return self:RuleSetting("raidBurst",boss.id,rule.id,self:SetupMode()) or "default" end,
            set=function(_,v) self:SetRuleSetting("raidBurst",boss.id,rule.id,v) end}
        args.delay={type="range",name=self:Text("Seconds after pull","Pull utáni másodperc"),min=5,max=300,step=5,order=4,disabled=blocked,
            hidden=function() return self:BurstMode(rule,self:SetupMode())~="pull" end,
            get=function() return self:BurstDelay(rule,self:SetupMode()) end,
            set=function(_,v) self:SetRuleSetting("raidBurstDelay",boss.id,rule.id,v) end}
        args.burstNote={type="description",order=5,name=self:Text("One burst call per pull. The leader can use /mrc hero in combat. Manual templates wait for this command; they do not guess a stable phase. Exhaustion/Sated still block assignment.","Pullonként egy burst-hívás. A vezető harc közben is használhatja: /mrc hero. A kézi sablon erre vár; nem talál ki stabil fázist. Exhaustion/Sated mellett nincs kiosztás.")}
    end
end
