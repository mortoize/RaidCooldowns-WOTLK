local M=MortoizesRaidCooldowns
local families={"DSAC","HW","HERO","AM","PS","HOSAC","GS","HOP","HOF","INN","MT","LOH","ES","FW","TREMOR","DISP","MANASPRING","BATTLESHOUT","MD","TOT","HYST","COMMANDSHOUT","MOB","REBIRTH","SOULSTONE","ANKH","HOH","SF","PLEA","TORRENT"}
local personal={};for f,a in pairs(M.abilities) do if a.personal then personal[#personal+1]=f end end;table.sort(personal)
for _,f in ipairs(personal) do families[#families+1]=f end
local targeted={REBIRTH=true,SOULSTONE=true,HYST=true,MD=true,TOT=true,PS=true,HOSAC=true,GS=true,HOP=true,HOF=true,INN=true,LOH=true,ES=true}
local function commandIconTooltip(b)
    local row=b.mrcRow;local f,list,rule,control=row.family,row.list,row.rule,row.control
    GameTooltip:SetOwner(b,"ANCHOR_RIGHT");GameTooltip:SetText(M:FamilyName(f));GameTooltip:AddLine(M:Text("~ = estimated from class/spec or an earlier observed cast; no live peer report. You can call it, but readiness is not confirmed.","~ = class/spec vagy korábbi megfigyelt cast alapján becsült, nincs élő kliensjelentés. Callolható, de a készenlét nem igazolt."),1,0.8,0.2,true);if not control then GameTooltip:AddLine(M:Text("View only. The party leader, raid leader or raid assistants can request abilities.","Megfigyelő mód. Képességet a partyvezető, a raidvezető vagy az assist kérhet."),1,0.8,0.2,true) end;if M.CommandAvailability then local stats=M:CommandAvailability(f,list);GameTooltip:AddLine(stats.ready.." / "..stats.total..M:Text(" ready (known providers)"," kész (ismert kiosztók)"),1,1,1) end;if control then GameTooltip:AddLine(M:Text("Icon: request the first available player. Name: request that player. Targeted spells use your selected raid member.","Ikon: első elérhető játékos kérése. Név: konkrét játékos kérése. Célzott képességhez célozd ki a raidtagot."),1,1,1,true) end;if f=="HERO" then GameTooltip:AddLine(M:Text("Blocked while any living online raid member has Exhaustion / Sated, or their state cannot be observed.","Tiltva, ha bármelyik élő online raidtagon Exhaustion / Sated van, vagy az állapota nem látható."),1,0.8,0.2,true) end;for _,p in ipairs(list) do local ready,state=M:CommandReady(p.guid,f);GameTooltip:AddLine(p.name..(ready and "" or " — "..state),1,1,1) end;if rule then GameTooltip:AddLine(rule.label,1,1,1,true) end;if f=="MT" then for _,p in ipairs(list) do GameTooltip:AddLine(p.name.." - "..M:ManaTideRecipientLabel(p.guid),0.46,0.72,0.91,true) end;GameTooltip:AddLine(M:Text("Recipients must be within totem range. Subgroup membership does not prove range.","A totem hatótávján belül kell lenni. A subgroup-tagság nem igazolja a hatótávot."),1,0.8,0.2,true) end;GameTooltip:Show()
end
function M:InitCommandPanel()
    local fresh=not self.db.commandPanel
    self.db.commandPanel=self.db.commandPanel or {enabled=true,visibility="encounter",officersOnly=false,locked=true,scale=1,rowHeight=28,nameWidth=100,columns=5,alpha=1,x=0,y=180,hidden={}}
    self.db.commandPanel.iconSide=self.db.commandPanel.iconSide or "left"
    self.db.commandPanel.handlePosition=self.db.commandPanel.handlePosition or "top"
    self.db.commandPanel.abilityColumns=self.db.commandPanel.abilityColumns or 1
    for k,v in pairs({growth="down",horizontalGap=8,verticalGap=3,playerGap=3,solo=true,party=true,ownDefenses=true}) do if self.db.commandPanel[k]==nil then self.db.commandPanel[k]=v end end
    if self.db.commandPanel.showNames==nil then self.db.commandPanel.showNames=true end
    if fresh then for _,f in ipairs(personal) do self.db.commandPanel.hidden[f]=true end end
end
function M:CommandContext()
    if self.raidSetup or not self:LiveCooldownContext() then return end
    return self.active or self.observedEncounter or self.groupCombat and self.groupCombat.active
end
function M:CommandOfficer(guid)
    if not guid then return false end
    for i=1,GetNumRaidMembers() do
        if UnitGUID("raid"..i)==guid then local _,rank=GetRaidRosterInfo(i);return rank==1 or rank==2 end
    end
    return false
end
function M:CanRequestPanelAbility()
    if GetNumRaidMembers()>0 then return self:CommandOfficer(self.selfGUID) end
    if GetNumPartyMembers and GetNumPartyMembers()>0 then return self.selfGUID~=nil and self.selfGUID==self.leaderGUID end
    return self:SmallGroupCommands()
end
function M:CommandCandidates(family,boss,displayRoster)
    if (family=="BATTLESHOUT" or family=="COMMANDSHOUT") and self.CommandShoutCandidates then return self:CommandShoutCandidates(family) end
    local roster,caps=self:SetupData();local rule;local candidates,seen={},{}
    local b=family=="MOB" and self.supportBoss or self.catalogBosses[boss or ""]
    if family=="MOB" and not self:RuleEnabled(b.rules[6],self:SetupMode()) then return {},b.rules[6] end
    local specific=false
    for _,r in ipairs(b and b.rules or {}) do if self:RuleEnabled(r,self:SetupMode()) then
        for _,f in ipairs(r.families) do if f==family or family=="DSAC" and f=="DG" then specific=true;break end end
    end end
    if not specific then b=self.supportBoss end
    for _,r in ipairs(b and b.rules or {}) do if self:RuleEnabled(r,self:SetupMode()) then
        for _,f in ipairs(r.families) do if f==family or family=="DSAC" and f=="DG" then
            rule=rule or r
            if not displayRoster then
                displayRoster={}
                for guid,member in pairs(roster) do local copy={};for k,v in pairs(member) do copy[k]=v end;copy.online=true;copy.dead=false;displayRoster[guid]=copy end
            end
            local single=self:Copy(r);single.families={family}
            -- Provider membership is learned knowledge, not the freshness of its
            -- current cooldown. Do not turn a stale negative into a class guess.
            local membership={}
            for guid in pairs(displayRoster) do
                local c=caps[guid] and caps[guid][family]
                membership[guid]={[family]={known=c and c.known or false,source="sample"}}
                local dg=caps[guid] and caps[guid].DG
                if dg then membership[guid].DG={known=dg.known,source="sample"} end
            end
            for _,p in ipairs(self:AssignmentCandidates(b.id,single,displayRoster,membership,self:SetupMode(),{})) do
                if not seen[p.guid] then
                    local c=caps[p.guid][family]
                    p.confirmed=c.source~="estimated" and (c.source=="sample" or GetTime()-(c.stamp or 0)<=(c.source=="observed" and c.cd+20 or 25))
                    candidates[#candidates+1]=p;seen[p.guid]=true
                end
            end
            break
        end end
    end end
    if not rule then
        for guid,r in pairs(roster) do if self:AbilityClassAllowed(self.abilities[family],r.class) and (not self:SmallGroupCommands() or not self.db.commandPanel.hidden[family] or not self.abilities[family].personal or guid==self.selfGUID) then
            local c=caps[guid] and caps[guid][family]
            if c and c.known then candidates[#candidates+1]={guid=guid,name=r.name,family=family,confirmed=true} end
        end end
        table.sort(candidates,function(a,b) return a.name<b.name end)
    end
    return candidates,rule
end
function M:CommandReady(guid,family)
    local roster,caps=self:SetupData();local r=roster[guid];local c=caps[guid] and caps[guid][family]
    if not r or not r.online or r.dead and not self.abilities[family].selfRes then return false,"—" end
    if not c or not c.known then return false,"?" end
    if c.source=="catalog" then return false,"?" end
    if c.source~="sample" and c.source~="estimated" and not (guid==self.selfGUID and c.source=="self") then
        if GetTime()-(c.stamp or 0)>(c.source=="observed" and c.cd+20 or 25) then return false,"?" end
    end
    local left=math.ceil((c.ready or 0)-GetTime()-1e-6)
    if c.unusable then return false,self:Text("Unavailable","Nem használható") end
    if self.abilities[family].personal and self.tankDefenses and self.tankDefenses[guid] and self.tankDefenses[guid][family:sub(6)] and not self:TaskTankGate({family=family,primary=guid,target=guid,due=GetTime()},GetTime()) then return false,"?" end
    if left>0 then return false,tostring(left).."s" end
    if self.abilities[family].prepareRes and not self.raidSetup and (self:CommandContext() or InCombatLockdown()) then return false,"Before pull only" end
    if self.abilities[family].selfRes and not self.raidSetup and (not r.dead or r.unit and UnitIsGhost and UnitIsGhost(r.unit)) then return false,"Self resurrection only" end
    if self.abilities[family].personal and self:TargetLocked({family=family,target=guid},GetTime()) then return false,"—" end
    if family=="HERO" and not self.raidSetup then
        if self:TargetLocked({family="HERO",target="raid"},GetTime()) then return false,"Exhaustion / Sated" end
        for _,member in pairs(self.roster) do if member.online and not member.dead and (not member.unit or UnitIsVisible and not UnitIsVisible(member.unit)) then return false,"?" end end
    end
    return true,c.source=="estimated" and "~" or ""
end
function M:SendManualRequest(family,caster)
    if self:SmallGroupCommands() then return self:SendGroupCommand(family,caster) end
    local ctx=self:CommandContext();local now=GetTime()
    if not ctx or not self:CommandOfficer(self.selfGUID) then return false end
    if family=="HERO" then self:ReadLockouts(now) end
    local found=false;for _,p in ipairs(self:CommandCandidates(family,ctx.boss)) do if p.guid==caster then found=true end end
    if not found or not self:CommandReady(caster,family) then return false end
    local target=targeted[family] and UnitGUID("target") or "raid"
    if self.abilities[family].mana and self.abilities[family].selfOnly then target=caster end
    if family=="INN" then local assigned=self:InnervateTargetSetting(caster,self.roster,ctx.mode);if assigned and assigned~="" then target=self:Resolve(assigned) end end
    if self.abilities[family].enemyTarget then target=self:CommandEnemyTarget();if not target or not self:EnemyRequestAllowed(target) then return false end end
    if family=="HYST" and target and self.roster[target] and not self:IsHysteriaTarget(self.roster[target],true) then target=nil end
    if self.abilities[family].transfer and (not target or not self.roster[target]) then target=self:CommandTransferTarget(family,caster,ctx.boss) end
    if self.abilities[family].transfer and not self.abilities[family].allowSelf and target==caster then return false end
    if targeted[family] and (not target or not self.roster[target] or (self.abilities[family].resurrect and not self.roster[target].dead or not self.abilities[family].resurrect and self.roster[target].dead) or not self.roster[target].online) then
        self:Print(self:Text("Select the intended raid member as your target first.","Előbb célozd ki a kérést fogadó buff raidtagját."));return false
    end
    if family=="LOH" and self.autoState and self.active and self:IsCoordinator() and self.roster[target] and self:IsSupportHealer(self.roster[target]) then return self:RequestManaReserve(caster,target,now) end
    if targeted[family] and not self.abilities[family].resurrect and not self:TaskTankGate({family=family,target=target,due=now},now) then
        self:Print(self:Text("Tank externals require fresh evidence that personal defenses are exhausted.","Tank externalhoz friss adat kell az elfogyott saját védelmekről."));return false
    end
    if not self:ManualRequestGate(family,caster,target,now) then return false end
    self.manualSequence=(self.manualSequence or 0)+1
    local a={"M",ctx.boss,ctx.mode,string.format("%.2f",now-ctx.started),self.epoch,self.db.serial,self.manualSequence,family,caster,target}
    self.nextManualSend=now+0.8
    if caster==self.selfGUID then return self:ReceiveManualRequest(a,self.selfGUID,now) end
    if self:WatchRaidCall(caster) then self:ReceiveManualRequest(a,self.selfGUID,now) end
    SendAddonMessage(self.prefix,table.concat(a,"|"),"RAID")
    self:Print(self:Text("Request sent: ","Kérés elküldve: ")..self.roster[caster].name.." — "..self.warningNames[family]);return true
end
function M:RequestNextCommand(family,players)
    if not self.commandPreview and not self:CanRequestPanelAbility() then return false end
    if family=="HERO" and not self.commandPreview then self:ReadLockouts(GetTime()) end
    for _,p in ipairs(players) do if self:CommandReady(p.guid,family) then
        if self.commandPreview then self.commandTestCaster=p.name;self:TestManualRequest(family);self:Print("TEST: "..p.name.." — "..self.warningNames[family]);return true end
        return self:SendManualRequest(family,p.guid)
    end end
    return false
end
function M:TestManualRequest(family)
    if self.panelTest and self.raidSetup and not self.panelTest.receiving then return self:SendPanelTest("C",{family}) end
    local label=self.warningNames[family]
    if family=="MOB" then label=label.." on "..self:SampleEnemyName()
    elseif family=="HYST" then
        local roster=self:SetupData();local target=self:TransferDPS("HYST",nil,roster);if not target then self:Print(self:Text("No eligible physical DPS target.","Nincs alkalmas fizikai DPS-célpont."));return false end
        label=label.." on "..roster[target].name
    elseif targeted[family] then
        local names={};for _,r in pairs(self:SetupData()) do if r.role=="TANK" then names[#names+1]=r.name end end;table.sort(names)
        label=label.." on "..(names[1] or UnitName("player") or "Player")
    end
    self:ShowAlert("TEST: "..label.." - use now!",true)
end
function M:ReceiveManualRequest(a,sender,now)
    local ctx=self:CommandContext();if not ctx or #a~=10 or not self:CommandOfficer(sender) then return false end
    local mode,age,epoch,serial,seq=tonumber(a[3]),tonumber(a[4]),tonumber(a[5]),tonumber(a[6]),tonumber(a[7])
    for _,n in ipairs({mode or false,age or false,epoch or false,serial or false,seq or false}) do if not self:Finite(n) then return false end end
    if a[2]~=ctx.boss or mode~=ctx.mode or age<0 or math.abs(now-ctx.started-age)>3 or epoch<1 or serial<1 or seq<1 or seq>1e9 or epoch%1~=0 or serial%1~=0 or seq%1~=0 then return false end
    local family,caster,target=a[8],a[9],a[10];local ability=self.abilities[family]
    local allowed=false;for _,f in ipairs(families) do if f==family then allowed=true end end
    if not allowed or not self:WatchRaidCall(caster) or not ability or not self.roster[caster] or not self:AbilityClassAllowed(ability,self.roster[caster].class) then return false end
    -- Resolve the actually learned rank/name (including Heroism vs Bloodlust).
    if caster==self.selfGUID then self:OwnCapabilities(now,true) end
    local c=self.caps[caster] and self.caps[caster][family]
    if caster==self.selfGUID and (not c or not c.known or not self:CommandReady(caster,family)) then return false end
    if targeted[family] then
        local r=self.roster[target];if not r or not r.online or (ability.resurrect and not r.dead or not ability.resurrect and r.dead) or family=="HYST" and not self:IsHysteriaTarget(r,true) then return false end
        if (family=="HOSAC" or self.abilities[family].transfer and not self.abilities[family].allowSelf) and target==caster then return false end
        if not ability.resurrect and not self:TaskTankGate({family=family,target=target,due=now},now) then return false end
    elseif ability.enemyTarget then if not self:CommandEnemyTarget(target) or not self:EnemyRequestAllowed(target) then return false end
    elseif ability.mana and ability.selfOnly then if target~=caster then return false end
    elseif target~="raid" then return false end
    self:ReadLockouts(now)
    if self:TargetLocked({family=family,target=target},now) then return false end
    self.manualSeen=self.manualSeen or {};local key=sender;local old=self.manualSeen[key]
    if old and old.started==ctx.started and (epoch<old.epoch or epoch==old.epoch and (serial<old.serial or serial==old.serial and seq<=old.seq)) then return false end
    self.manualSeen[key]={started=ctx.started,epoch=epoch,serial=serial,seq=seq}
    local label=family=="DG" and "Divine Sacrifice" or self.warningNames[family]
    if family=="AM" then
        local boss=self.catalogBosses[ctx.boss]
        for _,r in ipairs(boss and boss.rules or {}) do if r.families[1]=="AM" and r.instruction and self:RuleEnabled(r,ctx.mode) then label=r.instruction;break end end
    end
    if ability.enemyTarget then local _,name=self:CommandEnemyTarget(target);label=label.." on "..name end
    if targeted[family] then label=label.." on "..self.roster[target].name end
    return self:ShowAlert(self:RaidCallLabel(caster,label).." - use now!",true,{settings=self:NotificationSettings({family=family,primary=caster,predictive=false})})
end
function M:CommandPanelVisible()
    local d=self.db.commandPanel
    if not self.db.enabled or not d.enabled and not (self.panelTest and self.raidSetup) then return false end
    if self.commandPreview then return true end
    if not d.locked and not InCombatLockdown() then return true end
    if self.raidSetup then return false end
    if GetNumRaidMembers()==0 then return self:SmallGroupCommands() end
    if d.officersOnly and not self:CommandOfficer(self.selfGUID) then return false end
    if d.visibility=="always" then return true end
    if GetNumRaidMembers()==0 then return false end
    if d.visibility=="raid" then return true end
    if d.visibility=="instance" then local _,kind=GetInstanceInfo();return kind=="raid" end
    return self:CommandContext()~=nil
end
function M:StopCommandDrag()
    local frame=self.commandFrame
    if not frame or not self.commandDragging then return end
    frame:StopMovingOrSizing();self.commandDragging=nil
    self:SaveCommandAnchor()
    frame.mrcPosition=nil

end
function M:SetCommandLocked(locked)
    self:StopCommandDrag()
    self.db.commandPanel.locked=locked and true or false
    if locked and self.commandFrame then
        self.commandFrame.handle:EnableMouse(false)
        self.commandFrame.handle:Hide()
    end
    self:UpdateCommandPanel()
end
function M:SaveCommandAnchor()
    local frame=self.commandFrame;local d=self.db.commandPanel
    local anchor=d.growth=="up" and "BOTTOMLEFT" or "TOPLEFT"
    if frame and frame.GetLeft and frame.GetTop and frame.GetBottom and UIParent.GetCenter then
        local x=frame:GetLeft();local y=d.growth=="up" and frame:GetBottom() or frame:GetTop()
        local cx,cy=UIParent:GetCenter()
        local scale=frame:GetEffectiveScale()/UIParent:GetEffectiveScale()
        if x and y and cx and cy then d.x=x*scale-cx;d.y=y*scale-cy;d.relativePoint="CENTER" end
    elseif frame then local _,_,relative,x,y=frame:GetPoint();d.x=x;d.y=y;d.relativePoint=relative end
    d.point=anchor
end
function M:CreateCommandPanel()
    local frame=CreateFrame("Frame","MortoizesRaidCooldownsCommands",UIParent)
    frame:SetMovable(true);frame:SetClampedToScreen(true);frame:SetFrameStrata("MEDIUM")
    frame.rows={};self.commandFrame=frame
    local handle=CreateFrame("Button",nil,frame);frame.handle=handle;handle:SetHeight(20);handle:SetPoint("TOPLEFT");handle:SetPoint("TOPRIGHT")
    handle:EnableMouse(true)
    handle:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    handle:SetBackdropColor(0.3,0.19,0.02,0.95)
    handle:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    handle:SetNormalFontObject("GameFontNormalSmall");handle:SetText(M:Text("Raid Cooldowns — drag","Raid Cooldowns — mozgatás"));handle:RegisterForDrag("LeftButton")
    handle:SetScript("OnDragStart",function() if not M.db.commandPanel.locked and not InCombatLockdown() then frame:StartMoving();M.commandDragging=true end end)
    handle:SetScript("OnDragStop",function() M:StopCommandDrag() end)
    frame:SetScript("OnHide",function() M:StopCommandDrag() end)
    frame.empty=frame:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    frame.empty:SetPoint("CENTER");frame.empty:SetText(M:Text("No abilities to show yet","Még nincs itt megjeleníthető képesség"))
    return frame
end
function M:UpdateCommandPanel()
    -- Locking must be applied even while a mouse button is still held down.
    if self.db.commandPanel.locked and self.commandFrame then
        self:StopCommandDrag();self.commandFrame.handle:EnableMouse(false);self.commandFrame.handle:Hide()
    end
    if not self:CommandPanelVisible() then if self.commandFrame then self:StopCommandDrag();self.commandFrame:Hide() end;return end
    if not self.raidSetup and GetNumRaidMembers()>0 and not self:LiveCooldownContext() then
        self:OwnCapabilities(GetTime(),"cached");self:RefreshRaidPanelCapabilities(GetTime())
    end
    if self.commandDragging then
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then self:StopCommandDrag() else return end
    end
    if IsMouseButtonDown and IsMouseButtonDown("LeftButton") then return end
    if not self.raidSetup then for _,r in pairs(self.roster) do if r.unit then r.dead=UnitIsDeadOrGhost(r.unit) and true or false;r.online=UnitIsConnected(r.unit) and true or false end end end
    local frame=self.commandFrame or self:CreateCommandPanel();local d=self.db.commandPanel
    local positionKey=table.concat({d.scale,d.alpha,tostring(d.locked),d.growth,d.relativePoint or "CENTER",d.x,d.y},":")
    if frame.mrcPosition~=positionKey then
        frame:SetScale(d.scale);frame:SetAlpha(d.locked and d.alpha or 1)
        if not self.commandDragging then frame:ClearAllPoints();frame:SetPoint(d.growth=="up" and "BOTTOMLEFT" or "TOPLEFT",UIParent,d.relativePoint or "CENTER",d.x,d.y) end
        frame.mrcPosition=positionKey
    end
    if not d.edgeAnchored then d.edgeAnchored=true end
    frame.handle:EnableMouse(not d.locked)
    if d.locked then frame.handle:Hide() else frame.handle:Show() end
    local small=self:SmallGroupCommands()
    if small then self:OwnCapabilities(GetTime(),"cached");self:ReadLockouts(GetTime());self:RefreshGroupCapabilities() end
    local ctx=self:CommandContext();local boss=not small and (ctx and ctx.boss or self.ppScope) or nil
    local control=self.commandPreview or self:CanRequestPanelAbility()
    local displayRoster={}
    for guid,r in pairs(self:SetupData()) do local copy={};for k,v in pairs(r) do copy[k]=v end;copy.online=true;copy.dead=false;displayRoster[guid]=copy end
    local entries={};local count=0
    for _,family in ipairs(families) do if not d.hidden[family] or small and d.ownDefenses and self.abilities[family].personal then
        local players,rule=self:CommandCandidates(family,boss,displayRoster)
        if #players>0 then entries[#entries+1]={family=family,players=players,rule=rule};count=math.max(count,math.min(d.columns,#players)) end
    end end
    -- An empty live panel is not a verdict on the character's level or class.
    -- Keep its anchor available only while the user is positioning it.
    if #entries==0 and d.locked and not self.raidSetup and not self.commandPreview then frame:Hide();return end
    local shape={d.rowHeight,d.nameWidth,d.columns,d.abilityColumns,d.horizontalGap,d.verticalGap,d.playerGap,d.iconSide,d.handlePosition,d.growth,tostring(d.showNames),tostring(d.locked),self.db.language or ""}
    for _,e in ipairs(entries) do shape[#shape+1]=e.family;shape[#shape+1]=tostring((select(3,GetSpellInfo(self.abilities[e.family].cast))));for _,p in ipairs(e.players) do shape[#shape+1]=p.guid..":"..p.name end end
    local shapeKey=table.concat(shape,"|");local layout=frame.mrcShape~=shapeKey
    local width=d.rowHeight+(d.showNames and count*(d.nameWidth+d.playerGap) or 0)
    local columns=math.max(1,math.min(d.abilityColumns,#entries))
    local contentWidth=columns*(width+d.horizontalGap)-d.horizontalGap
    if #entries==0 then contentWidth=180;frame.empty:Show() else frame.empty:Hide() end
    local bandHeight=0
    local grip=d.locked and 0 or 22;local position=d.handlePosition
    local left=position=="left" and grip or 0
    local upward=d.growth=="up"
    local y=(upward and position=="bottom" or not upward and position=="top") and grip or 0;local index=0
    for _,entry in ipairs(entries) do
        local family,players,rule=entry.family,entry.players,entry.rule
            index=index+1;local row=frame.rows[index]
            if not row then
                row=CreateFrame("Frame",nil,frame);row.players={};frame.rows[index]=row
                row.icon=CreateFrame("Button",nil,row);row.icon.texture=row.icon:CreateTexture(nil,"ARTWORK");row.icon.texture:SetAllPoints()
                row.icon.mrcRow=row;row.icon:Enable()
                row.icon.mrcClick=function(b) local r=b.mrcRow;if r.control and r.available then M:RequestNextCommand(r.family,r.list) end end
                row.icon:SetScript("OnEnter",commandIconTooltip)
                row.icon:SetScript("OnLeave",function() GameTooltip:Hide() end)
            end
            row.family=family;row.list=players;row.rule=rule;row.control=control
            if row.mrcControl~=control then row.icon:SetScript("OnClick",control and row.icon.mrcClick or nil);row.mrcControl=control end
            if layout then row:ClearAllPoints();row:SetPoint(upward and "BOTTOMLEFT" or "TOPLEFT",frame,upward and "BOTTOMLEFT" or "TOPLEFT",left+((index-1)%columns)*(width+d.horizontalGap),upward and y or -y) end
            local lines=d.showNames and math.ceil(#players/d.columns) or 1;if layout then row:SetSize(width,lines*d.rowHeight+(lines-1)*d.playerGap) end;row:Show()
            if layout then row.icon:SetSize(d.rowHeight,d.rowHeight);row.icon:ClearAllPoints();row.icon:SetPoint("TOPLEFT",row,"TOPLEFT",d.iconSide=="right" and width-d.rowHeight or 0,0);row.icon.texture:SetTexture(select(3,GetSpellInfo(self.abilities[family].cast)) or "Interface\\Icons\\INV_Misc_QuestionMark") end
            local f=family;local list=players
            local available=false;for _,p in ipairs(players) do if self:CommandReady(p.guid,f) then available=true;break end end
            if row.available~=available then row.icon.texture:SetDesaturated(not available);row.icon:SetAlpha(available and 1 or 0.4) end
            row.available=available
            if self.DecorateCommandCooldown then self:DecorateCommandCooldown(row.icon,f,players) end
            -- Keep hover and readiness visuals independent of request permission.
            for i,p in ipairs(d.showNames and players or {}) do
                local button=row.players[i]
                if not button then
                    button=CreateFrame("Button",nil,row);button:SetNormalFontObject("GameFontHighlightSmall");button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight");row.players[i]=button;button.mrcRow=row;button:Enable()
                    button.mrcClick=function(b) local r=b.mrcRow;if r.control and b.mrcReady then if M.commandPreview then M:TestManualRequest(r.family) else M:SendManualRequest(r.family,b.mrcGuid) end end end
                end
                if button.mrcControl~=control then button:SetScript("OnClick",control and button.mrcClick or nil);button.mrcControl=control end
                if layout then button:ClearAllPoints();button:SetPoint("TOPLEFT",row,"TOPLEFT",(d.iconSide=="right" and width-d.rowHeight-((i-1)%d.columns+1)*(d.nameWidth+d.playerGap) or d.rowHeight+d.playerGap+((i-1)%d.columns)*(d.nameWidth+d.playerGap)),-math.floor((i-1)/d.columns)*(d.rowHeight+d.playerGap));button:SetSize(d.nameWidth,d.rowHeight) end
                local ready,state=self:CommandReady(p.guid,f);local guid=p.guid
                local label=i..". "..p.name..(state~="" and " "..state or "")
                if button.mrcLabel~=label then button:SetText(label);button.mrcLabel=label end
                if button.mrcReady~=ready then button:SetAlpha(ready and 1 or 0.4) end
                button.mrcReady=ready;button.mrcGuid=guid;button:Show()
            end
            for i=(d.showNames and #players or 0)+1,#row.players do row.players[i]:Hide() end
            bandHeight=math.max(bandHeight,lines*d.rowHeight+(lines-1)*d.playerGap)
            if index%columns==0 or index==#entries then y=y+bandHeight+d.verticalGap;bandHeight=0 end
    end
    for i=index+1,#frame.rows do frame.rows[i]:Hide() end
    local side=position=="left" or position=="right"
    local totalWidth=contentWidth+(side and grip or 0)
    local height=math.max(24,y+((upward and position=="top" or not upward and position=="bottom") and grip or 0))
    if layout then frame:SetSize(totalWidth,height) end
    if layout then frame.handle:ClearAllPoints() end
    if layout then frame.handle:SetPoint("TOPLEFT",frame,"TOPLEFT",position=="right" and contentWidth or 0,position=="bottom" and -(height-grip) or 0) end
    if layout then frame.handle:SetSize(side and 20 or totalWidth,side and height or 20) end
    if layout then frame.handle:SetText((side or totalWidth<100) and "::" or self:Text("Drag to move","Húzd a mozgatáshoz")) end
    frame.mrcShape=shapeKey;frame:Show()
end
function M:CommandPanelOptions()
    local d=self.db.commandPanel
    local function change() self:UpdateCommandPanel() end
    local args={
        note={type="description",order=0,name=self:Text("Everyone can track cooldowns. The party leader or raid leader and assistants can request an ability. ~ marks an estimate and ? means readiness is unknown.","A cooldownokat minden csoporttag követheti. Képességet a partyvezető, raidben az RL és az assist kérhet. A ~ becslést, a ? ismeretlen állapotot jelöl.")},
        enabled={type="toggle",name=self:Text("Show panel","Panel megjelenítése"),order=1,get=function() return d.enabled end,set=function(_,v) d.enabled=v;change() end},
        solo={type="toggle",name=self:Text("My abilities while solo","Saját képességek egyedül"),order=1.1,get=function() return d.solo end,set=function(_,v) d.solo=v;change() end},
        party={type="toggle",name=self:Text("Show in party","Megjelenítés partyban"),order=1.2,get=function() return d.party end,set=function(_,v) d.party=v;change() end},
        ownDefenses={type="toggle",name=self:Text("Own defenses in solo / party","Saját védelmek solo / party módban"),order=1.3,get=function() return d.ownDefenses end,set=function(_,v) d.ownDefenses=v;change() end},
        visibility={type="select",name=self:Text("Show when","Mikor jelenjen meg"),order=2,values={encounter=self:Text("During encounter","Encounter alatt"),instance=self:Text("In raid instance","Raid instance-ban"),raid=self:Text("In a raid group","Raidcsoportban"),always=self:Text("Always","Mindig")},get=function() return d.visibility end,set=function(_,v) d.visibility=v;change() end},
        officers={type="toggle",name=self:Text("Only show for RL/assist","Csak RL/assist lássa"),order=3,get=function() return d.officersOnly end,set=function(_,v) d.officersOnly=v;change() end},
        locked={type="toggle",name=self:Text("Lock position","Pozíció rögzítése"),order=4,disabled=InCombatLockdown,get=function() return d.locked end,set=function(_,v) self:SetCommandLocked(v) end},
        showNames={type="toggle",name=self:Text("Show player names","Játékosnevek megjelenítése"),order=4.3,get=function() return d.showNames end,set=function(_,v) d.showNames=v;change() end},
        move={type="execute",name=function() return d.locked and self:Text("Move panel","Panel mozgatása") or self:Text("Finish moving","Mozgatás befejezése") end,order=4.4,disabled=InCombatLockdown,func=function() d.enabled=true;self:SetCommandLocked(not d.locked) end},
        test={type="toggle",name=self:Text("Local preview / DBM test","Helyi előnézet / DBM-teszt"),order=5,disabled=InCombatLockdown,get=function() return self.commandPreview or false end,set=function(_,v) self.commandPreview=v;change() end},
        iconSide={type="select",name=self:Text("Ability icon side","Képességikon oldala"),order=4.1,values={left=self:Text("Left","Bal"),right=self:Text("Right","Jobb")},get=function() return d.iconSide end,set=function(_,v) d.iconSide=v;change() end},
        handlePosition={type="select",name=self:Text("Drag handle position","Mozgatófogantyú helye"),order=4.2,values={top=self:Text("Top","Fent"),bottom=self:Text("Bottom","Lent"),left=self:Text("Left","Bal"),right=self:Text("Right","Jobb")},get=function() return d.handlePosition end,set=function(_,v) d.handlePosition=v;change() end},
        growth={type="select",name=self:Text("Growth direction","Növekedés iránya"),order=4.5,values={down=self:Text("Downwards","Lefelé"),up=self:Text("Upwards","Felfelé")},get=function() return d.growth end,set=function(_,v) d.growth=v;self:SaveCommandAnchor();d.edgeAnchored=true;change() end},
        reset={type="execute",name=self:Text("Reset position","Pozíció visszaállítása"),order=6,func=function() d.point=d.growth=="up" and "BOTTOMLEFT" or "TOPLEFT";d.relativePoint="CENTER";d.edgeAnchored=true;d.x=0;d.y=180;change() end},
    }
    for i,s in ipairs({{"scale","Scale","Méretarány",0.5,2,0.05},{"rowHeight","Icon / row size","Ikon / sorméret",20,48,1},{"nameWidth","Player width","Játékosnév szélessége",70,180,5},{"columns","Players per line","Játékos soronként",2,10,1},{"abilityColumns","Ability columns","Képességoszlopok",1,8,1},{"horizontalGap","Horizontal gap","Vízszintes térköz",0,60,1},{"verticalGap","Vertical gap","Függőleges térköz",0,40,1},{"playerGap","Player button gap","Játékosgombok térköze",0,30,1},{"alpha","Opacity","Láthatóság",0.2,1,0.05}}) do
        local spec=s;args[spec[1]]={type="range",name=self:Text(spec[2],spec[3]),order=6+i,min=spec[4],max=spec[5],step=spec[6],get=function() return d[spec[1]] end,set=function(_,v) d[spec[1]]=v;change() end}
    end
    local choices={type="group",name=self:Text("Abilities","Spellek"),inline=true,order=20,args={}}
    local classes={all=self:Text("All classes","Minden kaszt")}
    for _,f in ipairs(families) do
        local class=self.abilities[f].class
        classes[class]=LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class
    end
    choices.args.classFilter={type="select",order=0,width="full",name=self:Text("Class","Kaszt"),values=classes,
        get=function() return self.panelAbilityClass or "all" end,set=function(_,class) self.panelAbilityClass=class end}
    for i,f in ipairs(families) do local family=f;choices.args[f]={type="toggle",order=i,width=1.5,name=self.warningNames[f],
        hidden=function() return self.panelAbilityClass and self.panelAbilityClass~="all" and self.panelAbilityClass~=self.abilities[family].class end,get=function() return not d.hidden[family] end,set=function(_,v) d.hidden[family]=not v or nil;change() end} end
    args.abilities=choices
    for _,size in ipairs(self.sampleSizes) do local n=size
        args["sample"..size]={type="execute",name=self:Text("Preview: ","Előnézet: ")..size,order=5+size/100,disabled=function() return InCombatLockdown() or self.active~=nil end,
            func=function() if self:LoadRaidSetup(n) then self.commandPreview=true;change() end end}
    end
    args.endPreview={type="execute",name=self:Text("Stop preview / return to real raid","Előnézet vége / valódi raid"),order=5.5,
        func=function() self.commandPreview=nil;self.raidSetup=nil;self:Dirty();self:InstallOptions();change() end}
    self:PanelOptionSection(args,"visibilityHeader",10,"Visibility","Megjelenés",{"enabled","visibility","officers","solo","party","ownDefenses","showNames"})
    self:PanelOptionSection(args,"positionHeader",30,"Position","Pozíció",{"locked","move","reset","handlePosition","growth","iconSide"})
    self:PanelOptionSection(args,"layoutHeader",50,"Size and spacing","Méretek és térközök",{"scale","alpha","rowHeight","nameWidth","columns","abilityColumns","horizontalGap","verticalGap","playerGap"})
    self:PanelOptionSection(args,"previewHeader",70,"Preview","Előnézet",{"test","sample5","sample10","sample25","endPreview"})
    args.abilities.order=90
    return {type="group",name=self:Text("Command panel","Vezérlőpanel"),order=4,args=args}
end
