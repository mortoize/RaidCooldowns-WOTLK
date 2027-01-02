local M=MortoizesRaidCooldowns
M.warningNames={HW="Holy Wrath",REBIRTH="Rebirth",SOULSTONE="Soulstone (prepare)",ANKH="Reincarnation (self)",MOB="Mark of Blood",COMMANDSHOUT="Commanding Shout",HYST="Hysteria",MD="Misdirection",TOT="Tricks of the Trade",DG="Divine Sacrifice",DSAC="Divine Sacrifice",HOF="Hand of Freedom",HOP="Hand of Protection",HOSAC="Hand of Sacrifice",PS="Pain Suppression",GS="Guardian Spirit",ES="Earth Shield",INN="Innervate",MT="Mana Tide Totem",LOH="Lay on Hands",DISP="Dispersion",AM="Aura Mastery",HERO="Heroism / Bloodlust",SELF_SW="Shield Wall",SELF_LS="Last Stand",SELF_SB="Shield Block",SELF_ER="Enraged Regeneration",SELF_DP="Divine Protection",SELF_SELFLOH="Lay on Hands",SELF_BARK="Barkskin",SELF_SI="Survival Instincts",SELF_FR="Frenzied Regeneration",SELF_IBF="Icebound Fortitude",SELF_AMS="Anti-Magic Shell",SELF_VB="Vampiric Blood",SELF_BS="Bone Shield",SELF_UA="Unbreakable Armor",SELF_RT="Rune Tap",SELF_PACT="Death Pact"}
function M:WatchRaidCall(caster)
    return caster and (caster==self.selfGUID or self:EffectiveCallView()=="all")
end
function M:RaidCallLabel(caster,label)
    if label and caster~=self.selfGUID and self:EffectiveCallView()=="all" then return self:DisplayName(caster)..": "..label end
    return label
end
function M:WarningLabel(t)
    if self.abilities[t.family] and self.abilities[t.family].selfOnly and self:Resolve(t.target)~=t.primary then return nil end
    if t.family=="TREMOR" then
        local r=self.roster[t.primary]
        return "Tremor Totem"..(r and r.subgroup and " - group "..r.subgroup or "")
    end
    local spell=self:TaskInstruction(t) or self.warningNames[t.family] or t.family
    local a=self.abilities[t.family]
    if t.target=="raid" then return spell end
    local guid=self:Resolve(t.target)
    local recipient=guid and (self.roster[guid] or self.encounterUnits and self.encounterUnits[guid])
    if not recipient or not recipient.name then return nil end
    if a and a.personal or guid==t.primary then return spell end
    return spell.." on "..self:MarkedRecipient(recipient.name)..(t.parallel and self:IsSupportHealer(recipient)and " (Healer)"or "")
end
M.warningNames.FW="Fear Ward";M.warningNames.TREMOR="Tremor Totem"
M.warningNames.MANASPRING="Mana Spring Totem";M.warningNames.BATTLESHOUT="Battle Shout"
function M:WarningText(t,urgent,now)
    local label=self:RaidCallLabel(t.primary,self:WarningLabel(t));if not label then return nil end
    if not urgent then return label.." in "..math.max(1,math.ceil((t.due or now)-now)).." sec" end
    if t.primary~=self.selfGUID and self:EffectiveCallView()=="all" then return label.." - use now!" end
    if t.backupUsed then return label.." - your turn!" end
    local a=self.abilities[t.family]
    return label..((t.target=="raid" or a and a.personal or self:Resolve(t.target)==t.primary) and " - use now!" or "!")
end
function M:EnsureNativeDBM()
    if self.nativeDBM then return true end
    if not DBM or not DBM.NewMod then return false end
    local mod=DBM:NewMod("MortoizesRaidCooldownsPresentation")
    self.nativeDBM={mod=mod,
        quiet=mod:NewSpecialWarning("%s",true,false,nil,0),
        warning=mod:NewSpecialWarning(" %s ",true,false,nil,1),
        timer=mod:NewTimer(6,"MRC: %s","Interface\\Icons\\Spell_Holy_PowerWordBarrier",true,"MRCPersonalTimer",3,nil,false,1,3)}
    return true
end
function M:ShowAlert(text,urgent,context)
    if not text then return false,"no_text" end
    -- A future deadline is always an advance phase, even if a caller asks for
    -- an urgent warning. Audio/voice belong to the final call, never bar start.
    local task=context and context.task
    if task and type(task.due)=="number" and task.due>GetTime() then urgent=false end
    local cfg=context and context.settings
    if not cfg and self.NotificationSettings then cfg=self:NotificationSettings({notificationKey="default"});context={settings=cfg} end
    if cfg and not cfg.enabled then return true,"notification_disabled" end
    if cfg and not urgent and not cfg.prewarn then return true,"prewarn_disabled" end
    if not self:EnsureNativeDBM() then
        if not self.missingDBMReported then self:Print(self:Text("DBM-Core is required for warnings and countdowns.","A warninghoz és visszaszámláláshoz DBM-Core szükséges."));self.missingDBMReported=true end
        return false,"dbm_unavailable"
    end
    if cfg and not cfg.own and not context.immediate then return self:QueueNotification(text,urgent,context) end
    local n=self.nativeDBM
    if cfg then
        local submitted=false;local options=DBM.Options or {}
        if cfg.own and urgent and cfg.warning and text:sub(1,5)~="TEST:" then
            local owner=MortoizesRaidCooldowns;local burst=owner.ownNotificationBurst
            if not burst or GetTime()-burst.at>0.35 then burst={at=GetTime(),texts={}};owner.ownNotificationBurst=burst end
            if #burst.texts<12 then burst.texts[#burst.texts+1]=text end
            text=table.concat(burst.texts," / ")
        elseif text:sub(1,5)=="TEST:" then MortoizesRaidCooldowns.ownNotificationBurst=nil
        end
        if cfg.warning then
            local warning=urgent and cfg.sound==1 and n.warning or n.quiet
            warning:Show("[MRC] "..text);submitted=not options.DontShowSpecialWarningText
        end
        if urgent and cfg.sound>0 and not options.DontPlaySpecialWarningSound then
            if cfg.warning and cfg.sound==1 then submitted=true
            elseif DBM.PlaySpecialWarningSound then DBM:PlaySpecialWarningSound(cfg.sound);submitted=true
            elseif not cfg.warning then n.warning:Show("[MRC] "..text);submitted=true end
        end
        if urgent and cfg.voice~="none" then
            local pack=options.ChosenVoicePack2
            if pack and pack~="None" and DBM.PlaySoundFile then
                local ok,result=pcall(DBM.PlaySoundFile,DBM,"Interface\\AddOns\\DBM-VP"..pack.."\\"..cfg.voice..".ogg")
                submitted=submitted or ok and result~=false
            else self:NotificationLog(cfg.key,"voice_unavailable") end
        end
        local task=context.task
        if not submitted and task and (task.notificationTimerSubmitted or task.notificationCounted) then submitted=true end
        if not submitted and task and task.due and task.due>GetTime() and cfg.countdown>0 and self:CountdownUsable(math.min(cfg.countdown,math.ceil(task.due-GetTime()))) then return true,"countdown_pending" end
        if not submitted and cfg.own and not options.DontShowSpecialWarningText then
            n.quiet:Show("[MRC] "..text);submitted=true;self:NotificationLog(cfg.key,"own_warning_fallback")
        end
        if submitted and cfg.own then MortoizesRaidCooldowns.lastOwnNotification=GetTime() end
        self:NotificationLog(cfg.key,submitted and "dbm_submitted" or "dbm_filtered")
        return submitted,submitted and "dbm_submitted" or "dbm_filtered"
    end
    local warning=urgent and self.db.sound and n.warning or n.quiet
    warning:Show("[MRC] "..text)
    -- Submission is observable; DBM rendering and user filters are not.
    return true
end
function M:StopNativeTimer()
    self.notificationPreview=nil
    for _,s in ipairs(self.nativeDBM and self.nativeDBM.callTimers or {}) do if s.due then s.timer:Stop();s.due=nil;s.task=nil end end
    if self.nativeDBM and self.nativeDBM.due then
        self.nativeDBM.due=nil;self.nativeDBM.label=nil;self.nativeDBM.timer:Stop()
    end
end
function M:StopEncounterCountdowns()
    self:StopNativeTimer()
    if self.simulation then return end
    local owner=MortoizesRaidCooldowns;owner.assignmentTimersPaused=true;owner.assignmentCombatQuiet=nil
    if owner.StopPrepot then owner:StopPrepot() end
    for i=#(owner.notificationQueue or {}),1,-1 do
        local context=owner.notificationQueue[i].context;local task=context and context.task
        if task and not task.reminder and not task.notificationPreview then table.remove(owner.notificationQueue,i) end
    end
end
function M:StopTaskTimer(t)
    local n=self.nativeDBM;if not n then return end
    if not n.callTimers then return self:StopNativeTimer() end
    for i,s in ipairs(n.callTimers) do if s.task==t.id and s.due then s.timer:Stop();s.due=nil;s.task=nil;if i==1 then n.due=nil;n.label=nil end end end
end
function M:StartNativeTimer(due,label,now)
    if not self:EnsureNativeDBM() then return false,"dbm_unavailable" end
    local n=self.nativeDBM
    local voice=self.db.sound and 1 or 0
    if n.due==due and n.label==label and n.voice==voice then return true end
    if self.NativeBarAllowed and not self:NativeBarAllowed("assignment") then return false,"dbt_capacity" end
    if now<(n.retryAt or 0) then return false,"retry_wait" end
    self:StopNativeTimer()
    -- DBM owns the bar and schedules/cancels its built-in countdown sounds.
    n.mod.Options[n.timer.option.."CVoice"]=voice
    local result,why=n.timer:Start(math.max(0,due-now),label)
    if not result then n.retryAt=now+0.5;if self.NotificationLog then self:NotificationLog("assignment",why or "dbm_timer_filtered") end;return false,why or "dbm_timer_filtered" end
    n.due=due;n.label=label;n.voice=voice;n.retryAt=nil;return true
end
function M:StartCallTimer(index,t,label,now,cfg)
    if not self:EnsureNativeDBM() then return false end
    local n=self.nativeDBM;n.callTimers=n.callTimers or {}
    local s=n.callTimers[index]
    if not s then
        s={timer=index==1 and n.timer or n.mod:NewTimer(6,"MRC: %s",select(3,GetSpellInfo(self.abilities[t.family].cast)),true,"MRCCall"..index,3,nil,false,1,3)}
        n.callTimers[index]=s
    end
    if s.task==t.id and s.due==t.due and s.label==label then return true end
    if s.due then s.timer:Stop();s.due=nil;if index==1 then n.due=nil;n.label=nil end end
    if not self:NativeBarAllowed("assignment") or now<(s.retryAt or 0) then return false end
    n.mod.Options[s.timer.option.."CVoice"]=not DBM.PlayCountSound and cfg.countdown>0 and 1 or 0
    local result,why=s.timer:Start(t.due-now,label)
    if not result then s.retryAt=now+0.5;self:NotificationLog(cfg.key,why or "dbm_timer_filtered");return false end
    s.task=t.id;s.due=t.due;s.label=label;s.retryAt=nil;t.notificationTimerSubmitted=true
    if index==1 then n.due=t.due;n.label=label end
    return true
end
function M:RefreshCountdown(now)
    if not self.simulation and MortoizesRaidCooldowns.assignmentTimersPaused then self:StopNativeTimer();return end
    if self.presentation then return end
    local eligible={}
    if self.active and self.db.enabled then
        for _,t in ipairs(self.tasks) do
            if t.state~="FINAL" and not t.called and t.due and t.due>now and self:WatchRaidCall(t.primary) and (self.abilities[t.family].transfer or t.due-now<=math.max(t.lead or 0,5)) and (not self.TaskTankGate or self:TaskTankGate(t,now)) then
                local cfg=self:NotificationSettings(t)
                if cfg.enabled then eligible[#eligible+1]={task=t,settings=cfg} end
            end
        end
    end
    table.sort(eligible,function(a,b) if a.settings.own~=b.settings.own then return a.settings.own end;if a.task.due~=b.task.due then return a.task.due<b.task.due end;return tostring(a.task.id)<tostring(b.task.id) end)
    local count=0
    for _,entry in ipairs(eligible) do local t,cfg=entry.task,entry.settings
        local label=self:RaidCallLabel(t.primary,self:WarningLabel(t))
        if cfg.bar and label and count<3 then count=count+1;self:StartCallTimer(count,t,label,now,cfg) end
    end
    for i=count+1,#(self.nativeDBM and self.nativeDBM.callTimers or {}) do local s=self.nativeDBM.callTimers[i];if s.due then s.timer:Stop();s.due=nil;s.task=nil end end
    if count==0 then self:StopNativeTimer() end
    self:UpdateAllSpokenCountdowns(now,self)
end
function M:MoveNativeDBM()
    if InCombatLockdown() or self.active then return end
    if DBM and DBM.MoveSpecialWarning then DBM:MoveSpecialWarning() end
    if DBM and DBM.MoveWarning then DBM:MoveWarning() end
    if DBT and DBT.ShowMovableBar then DBT:ShowMovableBar() end
end

-- Buff expiry timers are independent of encounter/assignment countdowns.
function M:StopBuffCountdowns(keep,barsOnly)
    if not barsOnly then for key in pairs(self.reminderCountdowns or {}) do if not keep or not keep["clock:"..key] then self.reminderCountdowns[key]=nil end end end
    for key,state in pairs(self.buffCountdowns or {}) do
        if state.due and (not keep or not keep[key]) then state.timer:Stop();state.due=nil end
    end
end
function M:RefreshBuffCountdown(entry,status,recommended,now,keep,settings,usable)
    -- Only reuse inputs from this synchronous panel decision. Standalone
    -- callers still read the current settings and eligibility themselves.
    if self.encounterTimersEnded and not self.raidSetup then return end
    local left=status.left
    if self.prepotPull or not recommended or status.unknown or not ((status.total or 0)>0)
        or (status.missing or 0)~=0 or not left or not (left>0)
        or self.raidSetup and not (self.buffExpiryTest and self.buffExpiryTest.key==entry.key) then return end
    local d=settings or self:BuffSettings()
    if not d.alerts or not (left<=d.lead) then return end
    if settings==nil then usable=self:BuffCanRefresh(entry) end
    if not usable or not self:BuffEntryAlertsAllowed(entry) or UnitIsDeadOrGhost("player") then return end
    local cfg=self:NotificationSettings({notificationKey="buff:"..entry.key,predictive=true})
    self.reminderCountdowns=self.reminderCountdowns or {};local clock=self.reminderCountdowns[entry.key]
    local due=now+left
    if not clock or math.abs(clock.due-due)>1 then clock={id="buff:"..entry.key,notificationKey="buff:"..entry.key,due=due,primary=self.selfGUID,predictive=true,reminder=true};self.reminderCountdowns[entry.key]=clock end
    keep["clock:"..entry.key]=true
    if not cfg.bar then return end
    for other,s in pairs(self.buffCountdowns or {}) do if other~=entry.key and s.due and s.due>now then return end end
    if self.NativeBarAllowed and not self:NativeBarAllowed("buff") then return end
    if not self:EnsureNativeDBM() then return end
    self.buffCountdowns=self.buffCountdowns or {}
    local key=entry.key;local state=self.buffCountdowns[key]
    if not state then
        local option="MRCBuffExpiry"..key:gsub("[^%w]","_")
        local icon=entry.spell and select(3,GetSpellInfo(entry.spell)) or "Interface\\Icons\\INV_Misc_QuestionMark"
        state={timer=self.nativeDBM.mod:NewTimer(60,entry.potion and "Expires: %s" or "Refresh: %s",icon,true,option,3,nil,false,1,3)}
        self.buffCountdowns[key]=state
    end
    keep[key]=true
    local voice=0
    local label=(self.raidSetup and "TEST: " or "")..entry.name..(entry.unit and entry.unit~="player" and " - "..entry.unit or "")
    if not state.due or math.abs(state.due-due)>1 or state.label~=label or state.voice~=voice then
        if state.due then state.timer:Stop() end
        self.nativeDBM.mod.Options[state.timer.option.."CVoice"]=voice
        local result,why=state.timer:Start(left,label)
        if not result then state.due=nil;if self.NotificationLog then self:NotificationLog("buff:"..entry.key,why or "dbm_timer_filtered") end
        else state.due=due;state.label=label;state.voice=voice;clock.notificationTimerSubmitted=true end
    end
end
