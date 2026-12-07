local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local function entryKey(raid,mode) return raid..":"..tostring(mode or 1) end
-- Choose the first applicable boss once per real instance/difficulty entry.
-- Uses the same local selection path as a click; never publishes a raid destination.
function M:SelectFirstInstanceBoss()
    if not self.db then return false end
    local raid,mode=self:DetectedNavigationRaid()
    if not raid then self.instanceEntryBossKey=nil;return false end
    if not self.db.enabled or self.raidSetup then return false end
    local key=entryKey(raid,mode)
    if self.instanceEntryBossKey==key then
        -- PLAYER_ENTERING_WORLD can clear PP scope on a duplicate loading event.
        -- Restore the chosen boss rather than replacing a later manual selection.
        if not self.ppScope and self.navigation and self.navigation.raid==raid then
            return self:SetNavigationBoss(self.navigation.boss,false,true)
        end
        return false
    end
    if self.active or self.observedEncounter or self.navigationObserved then
        self.instanceEntryBossKey=key;return false
    end
    local zone=self.navigationRaids[raid]
    if not zone or #zone.bosses==0 then return false end
    local boss=self:NavigationBossList(raid)[1]
    if not boss then return false end
    return self:SetNavigationBoss(boss.id,false,true)
end
-- Raid destination preview only. Never starts encounters or combat timers.
function M:DetectedNavigationRaid()
    local raid,mode=self:DetectedRaid();if raid then return raid,mode end
    local name,kind=GetInstanceInfo();if kind~="raid" then return end
    for _,r in ipairs(self.extraNavigationRaids or {}) do for _,alias in ipairs(r.aliases) do if name==alias then return r.id,mode end end end
end
function M:NavigationDBMBoss(mod)
    local raid=self:DetectedNavigationRaid();local r=raid and self.navigationRaids[raid]
    if not r or not mod then return end
    if r.kind=="party" and (not mod.addon or mod.addon.modId~=r.pack) or mod.addon and mod.addon.modId and mod.addon.modId~=(r.pack or r.id) then return end
    for _,b in ipairs(r.kind=="party" and self:NavigationBossList(raid) or r.bosses) do if tostring(mod.id)==(b.dbmID or b.id) then return b.id end end
end
function M:IsHeroicKill(boss,mode)
    local zone=self.navigationRaids[boss.raid]
    if zone.kind=="party" then return mode==2 end
    return mode>=3
end
function M:NavigationIcon(boss)
    local spell=boss.iconSpell
    if not spell then for _,r in ipairs(boss.rules or {}) do if r.timer then spell=r.timer;break end end end
    return spell and select(3,GetSpellInfo(spell)) or "Interface\\Icons\\INV_Misc_Head_Dragon_01"
end

-- Planned difficulty is metadata, never a SetRaidDifficulty request or kill evidence.
function M:BossHasHeroic(boss)
    local b=self.navigationBosses[boss]
    return b and b.planHeroic==true or false
end
function M:BossPlanScope(boss)
    local b=self.navigationBosses[boss];if not b then return end
    if self.raidSetup and self.raidSetup.size==5 then return b.raid..":5" end
    local mode=self:SetupMode();return b.raid..":"..((mode==2 or mode==4) and "25" or "10")
end
function M:PlannedBossHeroic(boss)
    if not self:BossHasHeroic(boss) then return false end
    local key=self:BossPlanScope(boss)
    if self.raidSetup then return self.raidSetup.bossPlans and self.raidSetup.bossPlans[key] and self.raidSetup.bossPlans[key][boss] or false end
    local remote=self.sharedBossPlans and self.sharedBossPlans[key]
    if remote and remote[boss]~=nil then return remote[boss] end
    -- A member never presents their old personal plan as the current raid plan.
    if not self:CommandOfficer(self.selfGUID) then return false end
    return self.db.bossPlans and self.db.bossPlans[key] and self.db.bossPlans[key][boss] or false
end
function M:CanPlanBoss(boss)
    if not self:BossHasHeroic(boss) or InCombatLockdown() or self.active or self.observedEncounter then return false end
    if self.raidSetup then return not self.panelTest or self.panelTest.mode~="party" or self.panelTest.receiving or self:PanelTestLeader(UnitName("player")) end
    return self:CommandOfficer(self.selfGUID) and self:DetectedNavigationRaid()==self.navigationBosses[boss].raid
end
function M:SetBossHeroicPlan(boss,heroic)
    if type(heroic)~="boolean" or not self:CanPlanBoss(boss) then return false end
    local key=self:BossPlanScope(boss)
    local store=self.raidSetup or self.db;store.bossPlans=store.bossPlans or {};store.bossPlans[key]=store.bossPlans[key] or {};store.bossPlans[key][boss]=heroic
    if self.raidSetup then
        if self.SendPanelTest then self:SendPanelTest("H",{boss,heroic and "1" or "0"}) end
    else
        self.sharedBossPlans=self.sharedBossPlans or {};self.sharedBossPlans[key]=self.sharedBossPlans[key] or {};self.sharedBossPlans[key][boss]=heroic
        local mode=self:SetupMode();mode=(mode==2 or mode==4) and 2 or 1
        self:NavigationPacket("NH",boss,mode+(heroic and 2 or 0))
    end
    self.bossPanelSignature=nil;self:Dirty();self:UpdateBossPanel();return true
end
function M:BossPanelTooltip(button,planning)
    local b=self.navigationBosses[button.boss];if not b then return end
    GameTooltip:SetOwner(button,"ANCHOR_RIGHT")
    local d=self:BossPanelSettings()
    GameTooltip:SetText((not d.iconsOnly or d.hoverNames) and b.name or self:Text("Raid plan","Raidterv"))
    if self:BossHasHeroic(b.id) then
        GameTooltip:AddLine(self:Text("Planned: ","Tervezett: ")..(self:PlannedBossHeroic(b.id) and "HC" or "N"),1,0.8,0.2)
        GameTooltip:AddLine(self:Text("HC/N button: RL/assist edits the plan. Does not change instance difficulty.","HC/N gomb: RL/assist módosítja a tervet. Nem váltja át az instance nehézségét."),1,1,1,true)
    end
    local mark=button.killMark
    if mark then GameTooltip:AddLine(self:Text("Defeated: ","Megölve: ")..(self:IsHeroicKill(b,mark) and "HC" or "N"),0.4,1,0.5) end
    if b.navigationOnly then GameTooltip:AddLine(self:Text("Boss navigation; no encounter-specific cooldown template.","Bossnavigáció; nincs encounter-specifikus CD-sablon."),1,0.8,0.2,true) end
    if not planning then
        local hint=self.navigationRaids[b.raid].kind=="party" and self:Text("Click to preview this encounter.","Kattintással megnyitható az encounter előnézete.") or self:Text("Click: preview next boss. RL/assist shares with the raid.","Kattintás: következő boss előnézete. RL/assist megosztja a raiddel.")
        GameTooltip:AddLine(hint,1,1,1,true)
    end
    GameTooltip:Show()
end

function M:BossPanelSettings()
    self.db.bossPanel=self.db.bossPanel or {}
    local d=self.db.bossPanel
    for k,v in pairs({enabled=true,locked=true,follow=true,visibility="instance",columns=1,width=230,height=32,iconSize=24,fontSize=12,showTitle=true,summaryButton=true,iconsOnly=false,hoverNames=true,gap=3,scale=1,alpha=1,x=300,y=80}) do if d[k]==nil then d[k]=v end end
    return d
end
function M:NavigationProgress(raid)
    local now=time();local cache=self.navProgressCache
    if cache and cache.raid==raid and cache.untilTime>GetTime() then return cache.rows end
    local rows;local name=self.navigationRaids[raid] and self.navigationRaids[raid].name
    if self:DetectedNavigationRaid()==raid then name=GetInstanceInfo() end
    self.db.navigationKills=self.db.navigationKills or {}
    for k,v in pairs(self.db.navigationKills) do if v.expires<=now then self.db.navigationKills[k]=nil end end
    if GetNumSavedInstances and GetSavedInstanceInfo then for i=1,GetNumSavedInstances() do
        local n,id,reset,difficulty,locked=GetSavedInstanceInfo(i)
        if n==name and id and locked and reset and reset>0 and self:InstanceLockoutMatches(difficulty) then
            local key=raid..":"..tostring(id);local state=self.db.navigationKills[key]
            if not state then state={expires=now+reset,rows={}};self.db.navigationKills[key]=state end
            rows=state.rows;break
        end
    end end
    self.navSessionKills=self.navSessionKills or {};self.navSessionKills[raid]=self.navSessionKills[raid] or {}
    if rows then for boss,mode in pairs(self.navSessionKills[raid]) do rows[boss]=mode end;self.navSessionKills[raid]={} else rows=self.navSessionKills[raid] end
    self.navProgressCache={raid=raid,rows=rows,untilTime=GetTime()+10};return rows
end
function M:NavigationPacket(kind,boss,mode)
    local raid=self:DetectedNavigationRaid();if not raid or not self:CommandOfficer(self.selfGUID) or self.raidSetup then return end
    if self.navigationRaids[raid].kind=="party" then return end
    self.navSequence=(self.navSequence or 0)+1
    self:Queue(table.concat({kind,raid,mode or self:SetupMode(),boss or "-",time(),self.navSequence},"|"))
end
function M:NavigationSelectedBoss()
    if self.raidSetup then return self.raidSetup.personalBoss end
    local raid=self:DetectedNavigationRaid()
    for _,context in ipairs({self.active or false,self.navigationObserved or false,self.observedEncounter or false,self.navigation or false}) do
        local b=context and self.navigationBosses[context.boss]
        if b and b.raid==raid then return b.id end
    end
end
function M:FollowTargetBoss()
    if not self.db.enabled or self.raidSetup then return false end
    local raid=self:DetectedNavigationRaid();local zone=raid and self.navigationRaids[raid]
    local guid=UnitGUID("target")
    if not zone or not guid or not guid:match("^0[xX][fF]1[35]") then return false end
    local npc=tonumber(guid:sub(7,12),16);if not npc then return false end
    for _,b in ipairs(zone.bosses) do for _,id in ipairs(b.npcs or {}) do if npc==id then
        if self.ReconcileEncounterEnd then self:ReconcileEncounterEnd(GetTime(),true) end
        if self.active or self.observedEncounter then return false end
        if self.navigation and self.navigation.boss==b.id and self.navigation.mode==self:SetupMode() then return false end
        return self:SetNavigationBoss(b.id,false,true)
    end end end
    return false
end
function M:SetNavigationBoss(boss,shared,fromTarget)
    local b=self.navigationBosses[boss];local raid,mode=self:DetectedNavigationRaid()
    if not b then return false end
    if self.raidSetup then self.raidSetup.personalBoss=boss;if self.catalogRaids[b.raid] then self.viewRaid=b.raid end;self.raidSetup.ppScope=self.catalogBosses[boss] and boss or "general";self.buffPlanDirty=true;self.ppViewDirty=true;self.planViewDirty=true;self.personalSignature=nil;self.bossPanelSignature=nil;self:Dirty();if shared and self.SendPanelTest then self:SendPanelTest("B") end;return b~=nil end
    if not b or b.raid~=raid or self.active or self.observedEncounter or InCombatLockdown() and not fromTarget then return false end
    self.navigation={boss=boss,raid=raid,mode=mode};self.ppScope=self.catalogBosses[boss] and boss or "general";if self.catalogRaids[raid] then self.viewRaid=raid end
    self.instanceEntryBossKey=entryKey(raid,mode)
    self:QueuePaladinRefresh();self.planViewDirty=true;self.ppViewDirty=true;self.buffPlanDirty=true;self.personalSignature=nil;self.bossPanelSignature=nil;self:Dirty()
    if shared then self:NavigationPacket("NV",boss,mode) end
    return true
end
function M:RecordNavigationKill(boss)
    if self.raidSetup then return end
    local b=self.navigationBosses[boss];local ctx=self.navigationObserved and self.navigationObserved.boss==boss and self.navigationObserved or self.active or self.observedEncounter
    local raid,mode=self:DetectedNavigationRaid()
    if not b or b.raid~=raid or not ctx or ctx.boss~=boss then return end
    mode=ctx.mode or mode;if not mode or mode<1 or mode>4 then return end
    self:NavigationProgress(raid)[boss]=mode;self.bossPanelSignature=nil
    self:NavigationPacket("NK",boss,mode)
end
function M:ReceiveNavigation(a,guid,now)
    if self.raidSetup or a[1]=="NV" and not self:BossPanelSettings().follow then return false end
    local raid,mode=self:DetectedNavigationRaid();if not raid or a[2]~=raid then return false end
    if a[1]=="NQ" then
        if #a~=2 or not self:IsCoordinator() or now<(self.navReplyAt or 0) then return false end
        self.navReplyAt=now+3
        for _,b in ipairs(self.navigationRaids[raid].bosses) do if self:BossHasHeroic(b.id) then local base=(mode==2 or mode==4) and 2 or 1;self:NavigationPacket("NH",b.id,base+(self:PlannedBossHeroic(b.id) and 2 or 0)) end end
        if self.navigation then self:NavigationPacket("NV",self.navigation.boss,mode) end
        for boss,m in pairs(self:NavigationProgress(raid)) do self:NavigationPacket("NK",boss,m) end
        return true
    end
    if #a~=6 or not self:CommandOfficer(guid) then return false end
    local m,stamp,seq=tonumber(a[3]),tonumber(a[5]),tonumber(a[6]);local b=self.navigationBosses[a[4]]
    if not b or b.raid~=raid or not m or m%1~=0 or m<1 or m>4 or not self:Finite(stamp) or math.abs(time()-stamp)>30 or not seq or seq%1~=0 or seq<1 or seq>1e9 then return false end
    if a[1]=="NH" and (not self:BossHasHeroic(b.id) or (m==2 or m==4)~=(mode==2 or mode==4)) then return false end
    self.navSeen=self.navSeen or {};local old=self.navSeen[guid]
    if old and (stamp<old.stamp or stamp==old.stamp and seq<=old.seq) then return false end
    self.navSeen[guid]={stamp=stamp,seq=seq}
    if a[1]=="NH" then local key=self:BossPlanScope(b.id);self.sharedBossPlans=self.sharedBossPlans or {};self.sharedBossPlans[key]=self.sharedBossPlans[key] or {};self.sharedBossPlans[key][b.id]=m>=3;self.db.bossPlans=self.db.bossPlans or {};self.db.bossPlans[key]=self.db.bossPlans[key] or {};self.db.bossPlans[key][b.id]=m>=3;self.bossPanelSignature=nil;self:Dirty();return true end
    if a[1]=="NV" then if m~=mode then return false end;return self:SetNavigationBoss(b.id,false) end
    self:NavigationProgress(raid)[b.id]=m;self.bossPanelSignature=nil;return true
end
function M:NavigationRosterChanged()
    local raid=self:DetectedNavigationRaid()
    if self.navigation and self.navigation.raid~=raid then self.navigation=nil end
    self.navProgressCache=nil;self.bossPanelSignature=nil
    if GetNumRaidMembers()==0 then
        local current=raid and self.navSessionKills and self.navSessionKills[raid]
        self.navSessionKills=current and {[raid]=current} or {};self.navSeen={};self.sharedBossPlans=nil;return
    end
    if raid and GetTime()>=(self.navQueryAt or 0) then self.navQueryAt=GetTime()+5;self:Queue("NQ|"..raid) end
end
function M:UpdateBossPanel()
    local d=self:BossPanelSettings();local raid=self.raidSetup and self:ViewedRaid().id or self:DetectedNavigationRaid()
    local visible=self.db.enabled and (d.enabled or self.panelTest and self.raidSetup) and raid and (self.raidSetup or not d.locked or d.visibility=="always" or d.visibility=="instance" or d.visibility=="raid" and (GetNumRaidMembers()>0 or GetNumPartyMembers and GetNumPartyMembers()>0))
    local f=self.bossFrame
    if not visible or not self.navigationRaids[raid] or #self.navigationRaids[raid].bosses==0 then if f then self:StopBossDrag();f:Hide() end;return end
    if not f then
        f=CreateFrame("Frame","MRC_BossPanel",UIParent);self.bossFrame=f;f.buttons={};f:SetMovable(true);f:SetClampedToScreen(true)
        f.title=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");f.title:SetJustifyH("LEFT")
        f.handle=CreateFrame("Button",nil,f);f.handle:SetNormalFontObject("GameFontNormalSmall");f.handle:RegisterForDrag("LeftButton")
        f.handle:SetScript("OnDragStart",function() if not M:BossPanelSettings().locked then M.bossDragging=true;f:StartMoving() end end)
        f.handle:SetScript("OnDragStop",function() M:StopBossDrag() end)
        f.summary=CreateFrame("Button",nil,f);M:StyleButton(f.summary);f.summary:SetText(__m("RL ")..M:Text("plan","terv"))
        f.summary:SetScript("OnClick",function(b) local viewed=M:ViewedRaid();local boss=M:NavigationSelectedBoss() or viewed.bosses[1] and viewed.bosses[1].id;if boss then M:ToggleBossSummary(boss,b) end end)
    end
    if self.bossDragging then if not d.locked then return end;self:StopBossDrag() end
    local selected=self:NavigationSelectedBoss()
    local width=d.iconsOnly and d.iconSize+8 or math.max(d.width,d.iconSize+80);local height=math.max(d.height,d.iconSize+8)
    local E=ElvUI and ElvUI[1];local media=E and E.media or {};local font=media.normFont or "Fonts\\FRIZQT__.TTF"
    local kills=self.raidSetup and {} or self:NavigationProgress(raid)
    local signature=table.concat({raid,self:SetupMode() or 1,selected or "",d.columns,width,height,d.iconSize,d.fontSize,tostring(d.showTitle),tostring(d.summaryButton),tostring(d.iconsOnly),tostring(d.hoverNames),d.gap,d.scale,d.alpha,d.x,d.y,tostring(d.locked),font,media.hexvaluecolor or "",self.db.language or ""},":")
    for _,b in ipairs(self.navigationRaids[raid].bosses) do signature=signature..":"..tostring(kills[b.id] or "")..":"..tostring(self:PlannedBossHeroic(b.id)) end
    if signature==self.bossPanelSignature then f:Show();return end
    f:SetScale(d.scale);f:SetAlpha(d.alpha);f:ClearAllPoints();f:SetPoint(d.point or "TOPLEFT",UIParent,d.relativePoint or "CENTER",d.x,d.y)
    local zone=self.navigationRaids[raid]
    local bosses=zone.kind=="party" and self:NavigationBossList(raid) or zone.bosses;local grip=d.locked and 0 or 20;local header=(d.showTitle or d.summaryButton) and d.fontSize+12 or 0
    f:SetSize(math.min(d.columns,#bosses)*(width+d.gap)-d.gap,math.ceil(#bosses/d.columns)*(height+d.gap)-d.gap+grip+header)
    f.title:ClearAllPoints();f.title:SetPoint("TOPLEFT",f,"TOPLEFT",4,-grip);self:StyleFont(f.title,d.fontSize);f.title:SetSize(math.min(d.columns,#bosses)*(width+d.gap)-8,header);f.title:SetText(self.navigationRaids[raid].name);if d.showTitle then f.title:Show() else f.title:Hide() end
    if d.summaryButton then f.title:SetWidth(math.max(1,math.min(d.columns,#bosses)*(width+d.gap)-74));if width<100 then f.title:Hide() end end
    f.handle:ClearAllPoints();f.handle:SetPoint("TOPLEFT",f,"TOPLEFT",0,0);f.handle:SetSize(d.width,20);f.handle:SetText(M:Text("Bosses - drag","Bossok - mozgatás"));if d.locked then f.handle:Hide() else f.handle:Show() end
    f.summary:ClearAllPoints();f.summary:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,-grip);f.summary:SetSize(math.min(62,width),header);if width<70 then f.summary:SetText("RL") else f.summary:SetText(__m("RL ")..self:Text("plan","terv")) end;if d.summaryButton then f.summary:Show() else f.summary:Hide() end
    for i,boss in ipairs(bosses) do
        local button=f.buttons[i]
        if not button then
            button=CreateFrame("Button",nil,f);f.buttons[i]=button;button:SetNormalFontObject("GameFontNormalSmall")
            if button.SetTemplate then button:SetTemplate("Transparent") end
            button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            button.icon=button:CreateTexture(nil,"ARTWORK");if button.icon.SetTexCoord then button.icon:SetTexCoord(0.08,0.92,0.08,0.92) end
            button.label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");button.label:SetJustifyH("LEFT")
            button.status=button:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");button.status:SetJustifyH("RIGHT")
            button.plan=CreateFrame("Button",nil,button);button.plan:SetNormalFontObject("GameFontNormalSmall")
            if button.plan.SetTemplate then button.plan:SetTemplate("Transparent") end
            button.plan:SetScript("OnClick",function(b) M:SetBossHeroicPlan(b.boss,not M:PlannedBossHeroic(b.boss)) end)
            button.plan:SetScript("OnEnter",function(b) M:BossPanelTooltip(b,true) end)
            button.plan:SetScript("OnLeave",function() GameTooltip:Hide() end)
            button:RegisterForClicks("LeftButtonUp","RightButtonUp")
            button:SetScript("OnClick",function(b,mouse) if mouse~="RightButton" then M:SetNavigationBoss(b.boss,true);M:UpdateBossPanel();M:UpdatePersonalActions();M:UpdateBuffWatch() end;M:ShowBossSummary(b.boss,b) end)
            button:SetScript("OnEnter",function(b) M:BossPanelTooltip(b) end)
            button:SetScript("OnLeave",function() GameTooltip:Hide() end)
        end
        button.boss=boss.id;button:ClearAllPoints();button:SetPoint("TOPLEFT",f,"TOPLEFT",((i-1)%d.columns)*(width+d.gap),-grip-header-math.floor((i-1)/d.columns)*(height+d.gap));button:SetSize(width,height)
        local mark=kills[boss.id];local chosen=selected==boss.id;button.selected=chosen;button.killMark=mark;button.plan.boss=boss.id;button.plan.killMark=mark
        button.plan:ClearAllPoints();button.plan:SetPoint(d.iconsOnly and "BOTTOMRIGHT" or "RIGHT",button,d.iconsOnly and "BOTTOMRIGHT" or "RIGHT",-2,d.iconsOnly and 2 or 0);button.plan:SetSize(24,16);button.plan:SetText(self:PlannedBossHeroic(boss.id) and __m("|cffffbb33HC|r") or "N");if self:BossHasHeroic(boss.id) then button.plan:Show() else button.plan:Hide() end
        button.icon:ClearAllPoints();button.icon:SetPoint("LEFT",button,"LEFT",4,0);button.icon:SetSize(d.iconSize,d.iconSize);button.icon:SetTexture(self:NavigationIcon(boss));button.icon:SetDesaturated(mark~=nil)
        button.label:ClearAllPoints();button.label:SetPoint("LEFT",button,"LEFT",d.iconSize+10,0);button.label:SetSize(math.max(1,width-d.iconSize-76),height);self:StyleFont(button.label,d.fontSize)
        button.label:SetText((chosen and "|cff66ccff" or mark and "|cff66dd88" or __m("|cffeeeeee"))..boss.name..__m("|r"))
        button.status:ClearAllPoints();button.status:SetPoint("RIGHT",button,"RIGHT",-30,0);button.status:SetSize(36,height);self:StyleFont(button.status,math.max(9,d.fontSize-1));button.status:SetText(mark and (self:IsHeroicKill(boss,mark) and "|cff66dd88K:HC|r" or "|cff66dd88K:N|r") or chosen and "|cff76b8e7>|r" or "")
        if d.iconsOnly then button.label:Hide();button.status:Hide() else button.label:Show();button.status:Show() end
        if button.SetBackdropBorderColor then local c=chosen and (media.rgbvaluecolor or {0.2,0.65,1}) or media.bordercolor or {0.15,0.15,0.15};button:SetBackdropBorderColor(c[1],c[2],c[3],1) end
        button:Show()
    end
    for i=#bosses+1,#f.buttons do f.buttons[i]:Hide() end
    self.bossPanelSignature=signature;f:Show()
end
function M:StopBossDrag()
    if not self.bossDragging or not self.bossFrame then return end
    local f=self.bossFrame;f:StopMovingOrSizing();local p,_,rp,x,y=f:GetPoint();local d=self:BossPanelSettings();d.point=p;d.relativePoint=rp;d.x=x;d.y=y;self.bossDragging=nil;self.bossPanelSignature=nil
end
function M:BossPanelOptions()
    local d=self:BossPanelSettings();local args={}
    local function set(k,v) self:StopBossDrag();d[k]=v;self.bossPanelSignature=nil;self:UpdateBossPanel() end
    args.summaryButton={type="toggle",name=self:Text("RL summary button","RL összefoglaló gomb"),order=8,get=function() return d.summaryButton end,set=function(_,v) set("summaryButton",v) end}
    for i,k in ipairs({"enabled","locked","follow","showTitle","iconsOnly","hoverNames"}) do local key=k;args[key]={type="toggle",order=i,name=self:Text(({enabled="Show boss panel",locked="Lock position",showTitle="Show raid title",hoverNames="Boss name on mouseover",iconsOnly="Icons only",follow="Follow shared raid destination"})[key],({enabled="Bosspanel megjelenítése",locked="Pozíció rögzítése",showTitle="Raidnév megjelenítése",hoverNames="Bossnév rámutatáskor",iconsOnly="Csak ikonok",follow="Közös raidcél követése"})[key]),get=function() return d[key] end,set=function(_,v) set(key,v) end} end
    args.planNote={type="description",order=8,name=self:Text("N/HC badge: planned difficulty, editable by RL/assist before combat. K:N / K:HC is the observed kill. The plan never changes instance difficulty. Heroic planning is available for ICC, Trial of the Crusader and Halion; Ulduar hard modes are not a Heroic instance mode.","N/HC jelvény: tervezett nehézség, harc előtt RL/assist módosíthatja. K:N / K:HC a megfigyelt ölés. A terv nem vált instance-nehézséget. HC-tervezés: ICC, Trial of the Crusader és Halion; az Ulduar hard mode nem Heroic instance-mód.")}
    args.visibility={type="select",order=7,name=self:Text("Visibility","Megjelenés"),values={instance=self:Text("In supported instance","Támogatott instában"),raid=self:Text("In a grouped dungeon or raid","Instában, partyval vagy raiddel")},get=function() return d.visibility end,set=function(_,v) set("visibility",v) end}
    for i,v in ipairs({{"columns",1,4,1},{"width",140,400,5},{"height",20,72,1},{"iconSize",16,64,1},{"fontSize",9,20,1},{"gap",0,20,1},{"scale",0.5,2,0.05},{"alpha",0.2,1,0.05}}) do local k=v[1];args[k]={type="range",order=10+i,name=self:Text(({columns="Columns",width="Row width",iconSize="Icon size",fontSize="Font size",height="Row height",gap="Spacing",scale="Scale",alpha="Opacity"})[k],({columns="Oszlopok",width="Sorszélesség",iconSize="Ikonméret",fontSize="Betűméret",height="Sormagasság",gap="Térköz",scale="Méretarány",alpha="Átlátszatlanság"})[k]),min=v[2],max=v[3],step=v[4],get=function() return d[k] end,set=function(_,x) set(k,x) end} end
    args.auto={type="execute",order=30,name=self:Text("Clear destination / automatic detection","Kijelölés törlése / automatikus felismerés"),func=function() self.navigation=nil;self.ppScope="general";if self.raidSetup then self.raidSetup.personalBoss=nil;self.raidSetup.ppScope=nil end;self:QueuePaladinRefresh();self.buffPlanDirty=true;self.personalSignature=nil;self.bossPanelSignature=nil;self:Dirty();self:UpdateBossPanel() end}
    args.test={type="execute",order=31,name=self:Text("Test with sample group","Teszt mintacsoporttal"),func=function() if not self.raidSetup then self:LoadRaidSetup(self:DefaultSampleSize()) end;self.bossPanelSignature=nil;self:UpdateBossPanel() end}
    self:PanelOptionSection(args,"visibilityHeader",10,"Visibility","Megjelenés",{"enabled","visibility","showTitle","iconsOnly","hoverNames","follow","summaryButton"})
    self:PanelOptionSection(args,"geometryHeader",30,"Position and size","Pozíció és méret",{"locked","columns","width","height","iconSize","fontSize","gap","scale","alpha"})
    self:PanelOptionSection(args,"previewHeader",50,"Boss selection and preview","Bosskijelölés és előnézet",{"planNote","auto","test"})
    return {type="group",order=4.7,name=function() return __m("Boss Panel") end,args=args}
end
