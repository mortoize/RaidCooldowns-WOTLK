local M=MortoizesRaidCooldowns
function M:PaladinWriteGate(manual)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if self.raidSetup then return false,"sample" end
    if not self.db or not self.db.enabled or not self.db.paladins.enabled then return false,"disabled" end
    if not self:PaladinEditor(self.selfGUID) or GetNumRaidMembers()>0 and not self:IsCoordinator() and not manual then return false,"leader" end
    if InCombatLockdown() or self.active or self.groupCombat or self.observedEncounter then return false,"combat" end
    if IsAddOnLoaded and IsAddOnLoaded("BlessingCommander") then return false,"other_manager" end
    local p=PallyPower
    if not p or p.commPrefix~="PLPWR" or type(p.SendMessage)~="function" or type(p.CanControl)~="function" or
        type(PallyPower_Assignments)~="table" or type(PallyPower_NormalAssignments)~="table" or type(PallyPower_AuraAssignments)~="table" then return false,"unavailable" end
    for class,cid in pairs(self.ppClasses) do if not p.ClassID or p.ClassID[cid]~=class then return false,"unavailable" end end
    for i,id in ipairs({19742,19740,20217,20911}) do if not p.Spells or p.Spells[i]~=GetSpellInfo(id) then return false,"unavailable" end end
    for i,id in ipairs({465,7294,19746,19876,19888,19891}) do if not p.Auras or p.Auras[i]~=GetSpellInfo(id) then return false,"unavailable" end end
    return true
end
function M:QueuePaladinRefresh(request,report)
    self.buffPlanDirty=true
    if not self.db or not self.db.paladins or self.raidSetup then return end
    -- Roster/talent/context changes invalidate unsent cells immediately.
    if not (report and self.ppQueueManual) then self.ppQueue=nil end
    self.ppSanctuaryAt=GetTime()+0.6
    self.ppPending=GetTime()+0.6
    self.ppViewAt=self.ppPending
    if request then self.ppRequest=true end
end
function M:PaladinTarget()
    if self.navigation then return end
    if not self.db.paladins.automatic or self.raidSetup or InCombatLockdown() or self.active or self.groupCombat then return end
    local guid=UnitGUID("target")
    local npc=guid and tonumber(guid:sub(7,12),16)
    if not npc then return end
    local raid=self:DetectedRaid();if not raid then return end
    for _,b in ipairs(self.catalogRaids[raid].bosses) do for _,id in ipairs(b.npcs or {}) do if id==npc then
        if self.ppScope~=b.id then self.ppScope=b.id;self:QueuePaladinRefresh();self:Dirty() end
        return
    end end end
end
-- Observe native PP after it has applied its authorization and mutations.
-- No parser replacement, no repeated table scan, no echo of received edits.
function M:AttachPaladinBridge()
    local pp=PallyPower
    if not pp or self.ppHooked==pp or not hooksecurefunc or type(pp.ParseMessage)~="function" or type(pp.SendMessage)~="function" then return end
    self.ppHooked=pp
    hooksecurefunc(pp,"ParseMessage",function(_,sender,msg)
        M:ReceivePaladinWire("PLPWR",msg,sender)
    end)
    hooksecurefunc(pp,"SendMessage",function(_,msg)
        if not M.ppSending then M:PaladinReceive("PLPWR",msg,UnitName("player"),true) end
    end)
end
function M:PaladinReceive(prefix,msg,sender,localEdit)
    if prefix~="PLPWR" or self.raidSetup or not self.db or type(msg)~="string" then return end
    if sender==UnitName("player") and not localEdit then return end
    local guid=self:Resolve(sender)
    local present=guid and (self.roster[guid] or self.authorityRoster and self.authorityRoster[guid])
    if not present then return end
    self:ObservePaladinAddonReport(guid,msg)
    local accepted=self:PaladinAcceptedEdit(msg,sender)
    if accepted then
        -- A party paladin publishes its own class rows and replays its exceptions
        -- after SELF. Those rows cannot cancel a different paladin's pending work.
        local ownRows=self.rosterKind=="party" and not localEdit and present.class=="PALADIN"
        if ownRows and msg:match("^NASSIGN ") then
            for row in (msg:sub(9).."@"):gmatch("(.-)@") do
                if row:match("^(%S+) ")~=sender then ownRows=false;break end
            end
        else ownRows=ownRows and msg:match("^%u+ (%S+) ")==sender end
        if not ownRows then
            self:PaladinManualHold(sender)
        elseif not (self.configPeers and self.configPeers[guid]) then
            -- PLPWR may arrive before this provider's MRC presence packet.
            -- Keep native/manual edits protected until its identity is known.
            local hold=self.ppExternalHold
            if not hold or hold.scope~=self:PaladinScope() then
                self:PaladinManualHold(sender);hold=self.ppExternalHold;hold.awaitPeers={}
            end
            -- An earlier real edit remains authoritative. Several unknown
            -- providers must each be identified before automatic work resumes.
            if hold.awaitPeers then hold.awaitPeers[guid]=true end
        end
        self.ppSanctuaryAt=GetTime()+0.6
        self.buffPlanDirty=true;self.ppViewDirty=true;self:Dirty()
    end
    if PallyPower and present.class=="PALADIN" and (msg:match("^NASSIGN ") or msg:match("^ASSIGN ") or msg:match("^MASSIGN ")) then
        -- Native PP also accepts a paladin's own edits in a raid. Its post-hook
        -- may observe a real change even when MRC would not authorize the sender.
        self.ppSanctuaryAt=GetTime()+0.6
    end
    if present.class=="PALADIN" and (msg:match("^SELF ") or msg:match("^ASELF ")) then self:QueuePaladinRefresh(false,true)
    elseif msg:match("^ASSIGN ") or msg:match("^NASSIGN ") or msg:match("^AASSIGN ") or msg:match("^MASSIGN ") then
        -- Native PP still validates authority. A view refresh never republishes it.
        self.buffPlanDirty=true;self.ppViewAt=GetTime()+0.6
    end
end
function M:PaladinPeerKnown(guid)
    self:MarkPaladinAddon(guid)
    local hold=self.ppExternalHold
    if self.rosterKind=="party" and hold and hold.awaitPeers and hold.awaitPeers[guid] and self.configPeers and self.configPeers[guid] then
        hold.awaitPeers[guid]=nil
        if not next(hold.awaitPeers) then self.ppExternalHold=nil;self:QueuePaladinRefresh() end
    end
end
-- An MRC paladin publishes its own automatic rows using its live spellbook.
-- The party coordinator covers providers that only speak native PallyPower.
function M:PaladinAutoWriter(guid)
    if self.rosterKind~="party" or guid==self.selfGUID then return true end
    return self:IsPolicyOwner() and not (self.configPeers and self.configPeers[guid])
end

function M:ApplyPaladinPlan(automatic,prepared,manual)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if automatic and self.ppExternalHold and self.ppExternalHold.scope==self:PaladinScope() then self.ppStatus="manual";return false,"manual" end
    local ok,why=self:PaladinWriteGate(manual);if not ok then self.ppStatus=why;return false,why end
    if not manual or not prepared then self.ppExternalHold=nil end
    local plan=prepared or self:BuildPaladinPlan();local queue={}
    local function push(kind,p,c,t,v)
        local msg=kind=="AASSIGN" and kind.." "..p.." "..v or kind=="ASSIGN" and kind.." "..p.." "..c.." "..v or kind.." "..p.." "..c.." "..t.." "..v
        if #msg<=240 then queue[#queue+1]={kind=kind,p=p,c=c,t=t,v=v,msg=msg} end
    end
    for _,p in ipairs(plan.providers) do if p.enabled and (p.reported or p.inferred) and self:CanControlPaladin(p.name) and (not automatic or self:PaladinAutoWriter(p.guid)) then
        local name=p.name
        for cid=1,10 do
            local value=plan.greater[name] and plan.greater[name][cid] or 0
            local old=PallyPower_Assignments[name] and PallyPower_Assignments[name][cid] or 0
            if old~=value then push("ASSIGN",name,cid,nil,value) end
            local desired=plan.normal[name] and plan.normal[name][cid] or {}
            local previous=PallyPower_NormalAssignments[name] and PallyPower_NormalAssignments[name][cid] or {}
            for target in pairs(previous) do if not desired[target] then push("NASSIGN",name,cid,target,0) end end
            for target,b in pairs(desired) do if previous[target]~=b then push("NASSIGN",name,cid,target,b) end end
        end
        local aura=plan.auras[name]
        if aura and PallyPower_AuraAssignments[name]~=aura then push("AASSIGN",name,nil,nil,aura) end
    end end
    self.ppQueue=#queue>0 and queue or nil;self.ppQueueLeader=self.leaderGUID;self.ppQueueScope=plan.scope;self.ppStatus=#queue>0 and "sending" or "current"
    self.ppQueueManual=manual;self.ppQueueAutomatic=automatic
    self.ppLastPlan=plan;self.buffPlanDirty=true;self.ppViewDirty=true;self:Dirty();return true
end
function M:RequestPaladinData(now)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if self.raidSetup or not PallyPower or type(PallyPower.SendMessage)~="function" then return false end
    now=now or GetTime();if now<(self.ppNextRequest or 0) then return false end
    self.ppNextRequest=now+16;self.ppRequest=nil;self:SendStandalonePaladinSelf();self:SendPaladinMessage("REQ")
    self.ppViewAt=now+0.6;return true
end
function M:UpdatePaladins(now)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if self.ppRequest then self:RequestPaladinData(now) end
    local ok,why=self:PaladinWriteGate(self.ppQueueManual and self.ppQueue~=nil)
    if not ok then
        if self.ppQueue and #self.ppQueue>0 then self.ppQueue=nil;self.ppPending=now+1 end
        self.ppStatus=why
        -- Combat deferral is resumed by PLAYER_REGEN_ENABLED / DBM end.
        self.ppPending=nil
        return
    end
    if self.ppPending and now>=self.ppPending then
        self.ppPending=nil
        if self.ppRequest and now>=(self.ppNextRequest or 0) then
            self.ppRequest=nil;self.ppNextRequest=now+16;self:SendPaladinMessage("REQ")
        end
        if self.db.paladins.automatic then self:ApplyPaladinPlan(true) end
    end
    local q=self.ppQueue
    if not q or #q==0 or now<(self.ppNextSend or 0) then return end
    if self.ppQueueLeader~=self.leaderGUID or self.ppQueueScope~=(self.ppScope or "general") then self.ppQueue=nil;return end
    local row=table.remove(q,1)
    if self.ppQueueAutomatic and not self:PaladinAutoWriter(self:Resolve(row.p)) then self:QueuePaladinRefresh();return end
    if not self:CanControlPaladin(row.p) then self.ppQueue=nil;self.ppStatus="leader";return end
    self.ppSending=true
    self:SendPaladinMessage(row.msg)
    self.ppSending=nil
    if row.kind=="ASSIGN" then
        PallyPower_Assignments[row.p]=PallyPower_Assignments[row.p] or {};PallyPower_Assignments[row.p][row.c]=row.v
    elseif row.kind=="NASSIGN" then
        PallyPower_NormalAssignments[row.p]=PallyPower_NormalAssignments[row.p] or {}
        local t=PallyPower_NormalAssignments[row.p];t[row.c]=t[row.c] or {};t[row.c][row.t]=row.v~=0 and row.v or nil
    else PallyPower_AuraAssignments[row.p]=row.v end
    self.ppNextSend=now+0.15
    if #q==0 then
        self.ppQueue=nil;self.ppStatus="sent";self.ppSanctuaryAt=now+0.6
        if PP_IsPally and type(PallyPower.UpdateLayout)=="function" then PallyPower:UpdateLayout() end
        self.buffPlanDirty=true;self.ppViewDirty=true;self:Dirty()
    end
end
function M:PaladinActual(p,r)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local cid=self.ppClasses[r.class]
    local n=PallyPower_NormalAssignments and PallyPower_NormalAssignments[p.name]
    return n and n[cid] and n[cid][r.name] or PallyPower_Assignments and PallyPower_Assignments[p.name] and PallyPower_Assignments[p.name][cid] or 0
end
