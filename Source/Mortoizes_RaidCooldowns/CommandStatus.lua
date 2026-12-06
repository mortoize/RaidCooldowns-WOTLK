local M=MortoizesRaidCooldowns
-- Reports contain learned spells and cooldowns. Receiving or requesting a
-- report never grants permission to send a manual ability request.
function M:SendPanelCapabilities(prefix,header,channel,now)
    local body=""
    for family,c in pairs(self.caps[self.selfGUID] or {}) do if c.source=="self" then
        local row=table.concat({family,c.known and 1 or 0,math.max(0,math.ceil(c.ready-now)),math.ceil(c.cd)},",")..";"
        if #header+#body+#row>240 then SendAddonMessage(prefix,header..body,channel);body="" end
        body=body..row
    end end
    if body~="" then SendAddonMessage(prefix,header..body,channel) end
end

function M:ReadPanelCapabilities(guid,body,now,source)
    local member=self.roster[guid]
    if not member or not body or body=="" or body:sub(-1)~=";" then return false end
    local rows={}
    for row in body:gmatch("([^;]*);") do
        local family,known,left,cd=row:match("^([%w_]+),([01]),(%d+),(%d+)$")
        left,cd=tonumber(left),tonumber(cd)
        local ability=family and self.abilities[family]
        if not ability or not self:AbilityClassAllowed(ability,member.class) or not left or left>7200 or not cd or cd<1 or cd>1800 then return false end
        rows[#rows+1]={family,known=="1",left,cd}
    end
    for _,row in ipairs(rows) do
        local previous=self.caps[guid] and self.caps[guid][row[1]]
        if source=="party" and self.dungeonZone and self:IsPolicyOwner() and (not previous or previous.known~=row[2]) then self.policyDirty=true end
        self:SetCapability(guid,row[1],row[2],now+row[3],row[4],now,source)
    end
    return #rows>0
end

function M:RefreshRaidPanelCapabilities(now)
    if now<(self.nextRaidPanelQuery or 0) then return end
    self.nextRaidPanelQuery=now+8
    self:SendRaidPanelReport(now)
    SendAddonMessage(self.prefix,"CQ","RAID")
end

function M:SendRaidPanelReport(now)
    if now<(self.nextRaidPanelReport or 0) then return end
    self.nextRaidPanelReport=now+6
    self:OwnCapabilities(now,"cached")
    self:SendPanelCapabilities(self.prefix,"CS|","RAID",now)
end

function M:ReceiveRaidPanelState(parts,guid,now)
    if self.rosterKind~="raid" or self.raidSetup or not self.roster[guid] then return false end
    if parts[1]=="CQ" and #parts==1 then
        -- One broadcast serves every observer, including the player who asked.
        self.nextRaidPanelQuery=now+8
        self:SendRaidPanelReport(now)
        return true
    end
    if parts[1]=="CS" and #parts==2 and self:CommandPanelVisible() then
        return self:ReadPanelCapabilities(guid,parts[2],now,"reported")
    end
    return false
end

function M:CommandAvailability(family,players)
    local roster,caps=self:SetupData();local out={total=0,ready=0,estimated=0}
    local now=GetTime()
    for _,p in ipairs(players) do
        local c=caps[p.guid] and caps[p.guid][family];local r=roster[p.guid]
        if c and c.known then
            out.total=out.total+1;if c.source=="estimated" then out.estimated=out.estimated+1 end
            local ready,state=self:CommandReady(p.guid,family)
            if ready then out.ready=out.ready+1
            elseif state and state:match("^%d+s$") and r and r.online and (not r.dead or self.abilities[family].selfRes) and c.ready>now then
                if not out.nextReady or c.ready<out.nextReady then out.nextReady=c.ready;out.duration=c.cd end
            elseif state=="?" then out.unknown=true end
        end
    end
    return out
end
function M:DecorateCommandCooldown(button,family,players)
    if not button.count then
        button.cooldown=CreateFrame("Cooldown",nil,button,"CooldownFrameTemplate");button.cooldown:SetAllPoints(button)
        button.count=button:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall");button.count:SetPoint("BOTTOMRIGHT",button,"BOTTOMRIGHT",0,0)
    end
    local s=self:CommandAvailability(family,players)
    local label=s.ready.."/"..s.total
    if s.ready==0 and s.nextReady then
        local seconds=math.max(1,math.ceil(s.nextReady-GetTime()-1e-6))
        label=seconds<60 and seconds.."s" or string.format("%d:%02d",math.floor(seconds/60),seconds%60)
    elseif s.total==0 or s.ready==0 and s.unknown then label="?" end
    button.count:SetText((s.estimated>0 and "~" or "")..label);button.status=s
    -- The sweep denotes the next observed recovery only when none is ready.
    if CooldownFrame_SetTimer then
        if s.ready==0 and s.nextReady and s.duration and s.duration>0 then self:UpdateCooldownSweep(button.cooldown,s.nextReady-s.duration,s.duration,1)
        else self:UpdateCooldownSweep(button.cooldown,0,0,0) end
    end
end
