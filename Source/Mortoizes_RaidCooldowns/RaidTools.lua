local M=MortoizesRaidCooldowns
function M:RaidToolsSettings()
    local d=self.db.raidTools;if type(d)~="table" then d={};self.db.raidTools=d end
    if not d.watchOpenVersion then d.autoReady=true;d.watchOpenVersion=1 end
    d.autoReady=true -- The response window is required, including legacy RUIS templates.
    d.autoPull=false -- Pull never opens the ready-check sidekick.
    local defaults={rows=2,enabled=true,scale=1,gap=4,pullLeft=10,pullRight=20,pullMiddle=0,breakMinutes=5,autoPull=false,autoReady=true,closeCombat=true,chat=false,countdown=3,finalSound=1}
    for k,v in pairs(defaults) do if d[k]==nil then d[k]=v end end
    for _,k in ipairs({"pullLeft","pullRight","pullMiddle"}) do local n=tonumber(d[k]);d[k]=math.floor(math.max(0,math.min(120,n and n==n and n or defaults[k]))) end
    d.breakMinutes=math.floor(math.max(1,math.min(60,tonumber(d.breakMinutes) or 5)))
    for k,limit in pairs({rows={1,3},scale={.5,1.5},gap={0,20},countdown={0,5},finalSound={0,3}})do local n=tonumber(d[k]);d[k]=math.max(limit[1],math.min(limit[2],n and n==n and n or defaults[k]))end
    d.rows=math.floor(d.rows)
    return d
end
function M:CanUseRaidTools()
    return self.db.enabled and not self.raidSetup and not self.toolsMovePreview and self:GroupController()
end
function M:CanUseRaidMarks()
    if not self.db.enabled or self.raidSetup or self.toolsMovePreview then return false end
    -- Original party marks are available to every member. Raid ranks still apply.
    if GetNumRaidMembers()==0 and GetNumPartyMembers and GetNumPartyMembers()>0 then return true end
    return self:GroupController()
end
function M:NativePullTank(guid)
    if not IsPartyLFG or not IsPartyLFG() or not UnitGroupRolesAssigned then return false end
    local r=(self.authorityRoster or self.roster)[guid or self.selfGUID]
    if not r or not r.unit then return false end
    local tank=UnitGroupRolesAssigned(r.unit);return tank==true or tank==1 or tank=="TANK"
end
function M:CanStartToolTimer(kind)
    if not self.db.enabled or self.raidSetup or self.toolsMovePreview or InCombatLockdown() or not DBM then return false end
    if DBM.IsEnabled and not DBM:IsEnabled() then return false end
    local exception=kind=="pull" and self:NativePullTank()
    if not self:GroupController() and not exception then return false end
    local zone;if IsInInstance then zone=select(2,IsInInstance()) end;if zone=="pvp" or zone=="arena" then return false end
    if DBM.IsEncounterInProgress and DBM:IsEncounterInProgress() then return false end
    if kind=="break" and IsPartyLFG and IsPartyLFG() then return false end
    if self:GroupChannel() and DBM.GetRaidRank and DBM:GetRaidRank()==0 and not exception then return false end
    return true
end
function M:NativeTimerCancel(kind)
    local channel=self:GroupChannel();local id=kind=="pull" and "PullTimerCountdownDummy" or "BreakTimerCountdownDummy"
    -- A native slash with zero also schedules a misleading chat message.
    local prefix=kind=="pull" and "DBMv4-PT" or "DBMv4-BT"
    local message=kind=="pull" and "0\t"..tostring(DBM and DBM.GetCurrentArea and DBM:GetCurrentArea() or 0) or "0"
    if channel then SendAddonMessage(prefix,message,channel) end
    if DBM and DBM.CHAT_MSG_ADDON then DBM:CHAT_MSG_ADDON(prefix,message,channel or "PARTY",UnitName("player"))
    elseif DBM and DBM.GetModByName then local mod=DBM:GetModByName(id);if mod then if mod.timer then mod.timer:Stop() end;if mod.text then mod.text:Cancel() end end end
    if DBT and DBT.CancelBar then DBT:CancelBar(id) end
    self.toolTimers=self.toolTimers or {};local old=self.toolTimers[kind]
    if old and old.timer then old.timer:Stop() end;self.toolTimers[kind]=nil
end
function M:ObserveToolTimer(id,duration,boss,stop)
    if not self.db or not self.db.enabled then return end
    if stop then for kind,t in pairs(self.toolTimers or {})do if t.id==id then self.toolTimers[kind]=nil end end;return end
    local s=tostring(id).." "..tostring(boss)
    local kind=s:find("PullTimerCountdownDummy",1,true) and "pull" or s:find("BreakTimerCountdownDummy",1,true) and "break"
    if not kind then return end
    self.toolTimers=self.toolTimers or {};local old=self.toolTimers[kind]
    if stop then if old and old.id==id then self.toolTimers[kind]=nil end;return end
    duration=tonumber(duration);if not duration or duration<=0 or duration>3600 then return end
    if kind=="pull" and self.pendingToolPull and math.abs(duration-self.pendingToolPull.wireSeconds)<1 then self.pendingToolPull.localSeen=true end
    if old and old.id==id and math.abs(old.due-GetTime()-duration)<.15 then return end
    self.toolTimers[kind]={id=id,due=GetTime()+duration,native=true}
end
function M:LocalToolTimer(kind,seconds)
    if not self:EnsureNativeDBM() then return false end
    if DBM.Options and DBM.Options.DontShowUserTimers then return false end
    self:NativeLocalToolStop(kind)
    local n=self.nativeDBM;local label=kind=="pull" and "Pull" or self:Text("Break","Szünet")
    self.toolNativeTimers=self.toolNativeTimers or {}
    local timer=self.toolNativeTimers[kind]
    if not timer then timer=n.mod:NewTimer(10,label.." %s","Interface\\Icons\\INV_Misc_PocketWatch_01",true,"MRCTools"..kind,3,nil,false,0,0);self.toolNativeTimers[kind]=timer end
    if n.mod.Options then n.mod.Options[timer.option.."CVoice"]=0 end
    if not (kind=="pull" and DBM.Options and DBM.Options.DontShowPT2) then timer:Start(seconds,label) end;self.toolTimers=self.toolTimers or {};self.toolTimers[kind]={id="MRCTools"..kind,due=GetTime()+seconds,timer=timer}
    return true
end
function M:NativeLocalToolStop(kind)
    if kind=="pull" then self.pendingToolPull=nil end
    local old=self.toolTimers and self.toolTimers[kind];if old and old.timer then old.timer:Stop() end
    if self.toolTimers then self.toolTimers[kind]=nil end
end
function M:ToolFinal(label)
    local d=self:RaidToolsSettings()
    return self:ShowAlert(label,true,{immediate=true,settings={enabled=true,own=true,key="tools",warning=true,sound=d.finalSound,voice="none"}})
end
function M:ApplyToolEvent(kind,value)
    if kind=="PULL_NOW" then self:NativeLocalToolStop("pull");self:ToolFinal("Pull now!")
    elseif kind=="SHORT_PULL" then self:LocalToolTimer("pull",value)
    elseif kind=="PULL_STOP" then self:NativeLocalToolStop("pull")
    elseif kind=="BREAK_STOP" then self:NativeLocalToolStop("break") end
end
function M:ReceiveToolEvent(msg,sender,channel)
    if not self.db.enabled or self.raidSetup or channel~=self:GroupChannel() then return false end
    local guid=self:GroupMember(sender);if not guid or guid==self.selfGUID then return false end
    local token,kind,value=msg:match("^(%d+:%d+)|([A-Z_]+)|(%d+)$");value=tonumber(value)
    if not token or not (kind=="PULL_NOW" and value==0 or kind=="SHORT_PULL" and value>=1 and value<=2 or (kind=="PULL_STOP" or kind=="BREAK_STOP") and value==0) then return false end
    if not self:GroupController(guid) and not (kind~="BREAK_STOP" and self:NativePullTank(guid)) then return false end
    self.toolReceived=self.toolReceived or {};local last=self.toolReceived[guid]
    local epoch,seq=token:match("^(%d+):(%d+)$");epoch=tonumber(epoch);seq=tonumber(seq)
    if last and (epoch<last[1] or epoch==last[1] and seq<=last[2]) then return false end
    self.toolReceived[guid]={epoch,seq};self:ApplyToolEvent(kind,value);return true
end
function M:SendToolEvent(kind,value)
    self.toolSerial=(self.toolSerial or 0)+1;local msg=tostring(self.epoch)..":"..self.toolSerial.."|"..kind.."|"..value
    local ch=self:GroupChannel();if ch then SendAddonMessage("MRCtools",msg,ch) end
    self:ApplyToolEvent(kind,value)
end
function M:StartToolPull(seconds)
    if not self:CanStartToolTimer("pull") then return false,"permission" end
    seconds=tonumber(seconds);if not seconds or seconds%1~=0 or seconds<0 or seconds>120 then return false,"range" end
    local command=SlashCmdList and SlashCmdList.DEADLYBOSSMODSPULL
    local mainCommand=not command and SlashCmdList and SlashCmdList.DEADLYBOSSMODS
    if mainCommand then command=function(value)mainCommand("pull "..value)end end
    if seconds>=3 and not command then return false,"dbm_command_unavailable" end
    if GetTime()<(self.toolGestureAt or 0) then return false,"rapid_repeat" end
    if seconds<3 then
        self.toolGestureAt=GetTime()+1.1;self.encounterTimersEnded=nil
        self:NativeTimerCancel("pull");self:SendToolEvent(seconds==0 and "PULL_NOW" or "SHORT_PULL",seconds)
        if self:RaidToolsSettings().chat and self:GroupChannel() then SendChatMessage(seconds==0 and "Pull now!" or "Pull in "..seconds.." sec",self:GroupChannel()) end
        return true
    end
    self:NativeLocalToolStop("pull")
    self.pendingToolPull={seconds=seconds,wireSeconds=seconds,sentSeconds={[seconds]=true},repairAt=GetTime()+.25,retryAt=GetTime()+1.25,deadline=GetTime()+seconds,retries=0}
    local ok,why=pcall(command,tostring(seconds))
    if not ok then self.pendingToolPull=nil;return false,"dbm_command_error" end
    self.encounterTimersEnded=nil;self.toolGestureAt=GetTime()+1.1;return true,"requested"
end
function M:ObservePullReceipt(message,sender,channel)
    local p=self.pendingToolPull;if not p or channel~=self:GroupChannel() or self:GroupMember(sender)~=self.selfGUID then return end
    local seconds=tonumber(type(message)=="string" and message:match("^([%d%.]+)\t"))
    if seconds and p.sentSeconds[seconds] then self.pendingToolPull=nil end
end
function M:StartToolBreak(minutes)
    if not self:CanStartToolTimer("break") then return false,"permission" end
    minutes=tonumber(minutes);if not minutes or minutes%1~=0 or minutes<1 or minutes>60 then return false,"range" end
    local command=SlashCmdList and SlashCmdList.DEADLYBOSSMODSBREAK
    if not command then command=SlashCmdList and SlashCmdList.DEADLYBOSSMODS end
    if not command then return false,"dbm_command_unavailable" end
    if GetTime()<(self.breakGestureAt or 0) then return false,"rapid_repeat" end;self.breakGestureAt=GetTime()+1.1
    if SlashCmdList.DEADLYBOSSMODSBREAK then command(tostring(minutes)) else command("break "..minutes) end
    return true,"requested"
end
function M:StopToolTimer(kind)
    if not self:CanStartToolTimer(kind) or kind~="pull" and kind~="break" then return false end
    if kind=="pull" then self.pendingToolPull=nil end
    self:NativeTimerCancel(kind);self:SendToolEvent(kind=="pull" and "PULL_STOP" or "BREAK_STOP",0);return true
end
function M:RaidToolTick(now)
    local pending=self.pendingToolPull
    if pending and now>=pending.repairAt then
        pending.repairAt=math.huge
        -- Native /pull broadcasts once. Repair only the local receipt if its
        -- loopback event/bar has not arrived; DBM still owns filters/anti-spam.
        if not pending.localSeen and self:CanStartToolTimer("pull") and DBM.CHAT_MSG_ADDON and not (DBM.Options and (DBM.Options.DontShowUserTimers or DBM.Options.DontShowPT2)) then
            local message=pending.wireSeconds.."\t"..tostring(DBM.GetCurrentArea and DBM:GetCurrentArea() or 0)
            pcall(DBM.CHAT_MSG_ADDON,DBM,"DBMv4-PT",message,self:GroupChannel() or "PARTY",UnitName("player"))
        end
    end
    if pending and self.pendingToolPull==pending and now>=pending.retryAt then
        local remaining=math.floor((pending.deadline-now)*100)/100
        local channel=self:GroupChannel()
        if pending.retries>=2 or remaining<3 or not channel or not self:CanStartToolTimer("pull") then self.pendingToolPull=nil
        else
            -- Observe the real CHAT_MSG_ADDON loopback as acknowledgement. Never
            -- retry a confirmed send, extend its deadline, or repeat slash chat.
            pending.retries=pending.retries+1;pending.wireSeconds=remaining;pending.sentSeconds[remaining]=true;pending.retryAt=now+1.25
            SendAddonMessage("DBMv4-PT",remaining.."\t"..tostring(DBM.GetCurrentArea and DBM:GetCurrentArea() or 0),channel)
        end
    end
    if not self.db.enabled then self:NativeLocalToolStop("pull");self:NativeLocalToolStop("break");return end
    for kind,t in pairs(self.toolTimers or {}) do
        local left=t.due-now
        if left<=0 then self.toolTimers[kind]=nil;if not t.native then self:ToolFinal(kind=="pull" and "Pull now!" or self:Text("Break finished","Szünet vége")) end
        elseif not t.native then local num=math.ceil(left);if num~=t.number and num<=self:RaidToolsSettings().countdown and not (DBM.Options and DBM.Options.DontPlayPTCountdown) and self:CountdownUsable(num) then t.number=num;DBM:PlayCountSound(num) end end
    end
    if self.toolsFrame and self.toolsFrame:IsShown() then self:UpdateToolClocks(now) end
end
