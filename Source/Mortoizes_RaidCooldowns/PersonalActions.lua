local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
-- Assignment visuals; protected click preparation lives in PersonalCasting.lua.
function M:PersonalSettings()
    self.db.personalActions=self.db.personalActions or {size=28,gap=4,columns=8,x=0,y=-160,boss="LordMarrowgar",locked=true}
    local d=self.db.personalActions
    -- beta34 was created disabled without a discoverable preview action.
    if not d.visibilityVersion then d.enabled=true;d.visibilityVersion=1 end
    for k,v in pairs({targetWidth=130,scale=1,alpha=1,horizontalGap=d.gap or 4,verticalGap=d.gap or 4,growth="down",handlePosition="top",visibility="instance",solo=true,party=true}) do if d[k]==nil then d[k]=v end end
    return d
end
function M:PersonalVisible()
    local d=self:PersonalSettings()
    if not self.db.enabled or not d.enabled and not (self.panelTest and self.raidSetup) then return false end
    if self.raidSetup or not d.locked then return true end
    if d.visibility=="always" then return true end
    if GetNumRaidMembers()==0 then return GetNumPartyMembers and GetNumPartyMembers()>0 and d.party or (not GetNumPartyMembers or GetNumPartyMembers()==0) and d.solo end
    if d.visibility=="raid" then return true end
    local _,kind=GetInstanceInfo();return kind=="raid"
end
function M:PersonalEncounter()
    if self.raidSetup then
        local raid=self:ViewedRaid();local selected=self.raidSetup.personalBoss
        for _,b in ipairs(raid.bosses) do if b.id==selected then return selected end end
        return raid.bosses[1] and raid.bosses[1].id
    end
    local context=self.active or self.observedEncounter or self.groupCombat and self.groupCombat.active
    if context and self.catalogBosses[context.boss] and not self.catalogBosses[context.boss].support then return context.boss end
    local raid=self:DetectedRaid();local catalog=raid and self.catalogRaids[raid]
    if not catalog then return end
    if self.navigation and self.navigation.raid==raid and self.catalogBosses[self.navigation.boss] then return self.navigation.boss end
    for _,unit in ipairs({"target","focus","boss1","boss2","boss3","boss4"}) do
        local guid=UnitGUID(unit);local npc=guid and tonumber(guid:sub(7,12),16)
        if npc then for _,b in ipairs(catalog.bosses) do for _,id in ipairs(b.npcs or {}) do if id==npc then return b.id end end end end
    end
    return self:LocationEncounter(raid)
end
function M:PersonalTargetRole(family,rule)
    if family=="SOULSTONE" then return self:RuleSetting("raidTargets","RaidSupport","15",self:SetupMode())=="@tank" and self:Text("Tank (before pull)","Tank (pull előtt)") or self:Text("Healer (before pull)","Healer (pull előtt)") end
    if family=="REBIRTH" then return self:Text("Fallen tank / healer","Halott tank / healer") end
    if rule and rule.support=="health" or not rule and family=="LOH" then return self:Text("Low-health tank","Alacsony életű tank") end
    if rule and rule.target=="healer" or not rule and (family=="INN" or family=="MT") then
        if family=="MT" then return self:Text("Low-mana healer (own group)","Kevés manájú healer (saját group)") end
        return self:Text("Low-mana healer","Kevés manájú healer")
    end
    if rule and rule.target=="tank" or not rule and (family=="PS" or family=="GS" or family=="HOSAC" or family=="ES") then return self:Text("Tank","Tank") end
    if rule and rule.target=="enemy" then return self:Text("Enemy","Ellenség") end
end
function M:PersonalPlannedTarget(rule,caster,roster,mode)
    if rule.manaExtra and not rule.manaReserve then return roster[caster] and roster[caster].name end
    if rule.support=="mana" and not rule.manaExtra then
        if roster[caster] and roster[caster].class=="SHAMAN" then return self:ManaTideRecipientLabel(caster,roster) end
        local name=self:InnervateTargetSetting(caster,roster,mode)
        for _,r in pairs(roster) do if r.name==name and self:IsSupportHealer(r) then return name end end
        return
    end
    if rule.transfer then
        local engine=not self.raidSetup and not self.active and self.groupCombat or self
        local context=engine.active
        local cast=engine.transferCasts and engine.transferCasts[caster..rule.families[1]]
        local repeated=context and context.started and cast and cast>=context.started
        local target=engine:TransferTarget(rule,caster,repeated,roster,mode)
        return target and roster[target] and roster[target].name
    end
    -- A saved recipient is already known; an event victim or Auto support
    -- recommendation remains a role until the live request identifies it.
    if not self:PlannableTarget(rule) or rule.prepareRes then return end
    local name=self:PersonalPlanValue("raidTargets",rule.boss,rule.id,caster,mode)
    if name==nil then name=self:RuleSetting("raidTargets",rule.boss,rule.id,mode) end
    if not name or name=="" or name:sub(1,1)=="@" then return end
    for _,p in ipairs(self:PlanTargetCandidates(rule,caster,roster,"raidTargets")) do if p.name==name then return name end end
end
function M:PersonalRows()
    local d=self:PersonalSettings();local roster,caps=self:SetupData()
    local guid=self.raidSetup and (self.raidSetup.viewGUID or "SAMPLE1") or self.selfGUID
    local boss=self.catalogBosses[self:PersonalEncounter() or ""];local rows,seen={},{}
    if not roster[guid] or not boss and not self.groupCombat then return rows end
    local scopes=boss and boss~=self.supportBoss and {boss,self.supportBoss} or {self.supportBoss}
    local transfers=self:TransferRuleScope(boss)
    for _,b in ipairs(scopes) do for _,rule in ipairs(b.rules) do
        local own=false
        for _,family in ipairs(rule.families) do local c=caps[guid] and caps[guid][family];if c and c.known then own=true;break end end
        if own and (not rule.transfer or b==transfers) and self:RuleEnabled(rule,self:SetupMode()) then
            for _,p in ipairs(self:AssignmentCandidates(b.id,rule,roster,caps,self:SetupMode(),{})) do
                local c=caps[guid] and caps[guid][p.family]
                if p.guid==guid and c and c.known then
                    local f=p.family=="DG" and "DSAC" or p.family
                    local a=self.abilities[f];local target=self:PersonalPlannedTarget(rule,guid,roster,self:SetupMode())
                    local unit,label;local targetRole=self:PersonalTargetRole(f,rule)
                    if a.personal or f=="FW" then unit="player";label=self:Text("Self","Saját magam")
                    elseif a.raid or f=="DSAC" or f=="DG" or f=="AM" or f=="MT" or f=="TREMOR" or f=="MANASPRING" or f=="BATTLESHOUT" or f=="DISP" then unit="player";label=self:Text("Self / group","Saját / csoport")
                    else
                        unit="target";label=target or targetRole or self:Text("Target not yet known","Célpont még nem ismert")
                    end
                    if f=="MT" and targetRole then label=target or targetRole end
                    if f=="INN" and not target then label=self:Text("Unassigned (manual only)","Nincs kiosztva (csak kézi)") end
                    local key=f
                    if not seen[key] then seen[key]=true;rows[#rows+1]={family=f,unit=unit,target=label,plannedTarget=target,targetRole=targetRole,task=rule.label,enemy=a.enemyTarget,cast=a.cast} end
                end
            end
        end
    end end
    -- Tank personal defenses remain available even when the external fallback
    -- template only lists other players as candidates.
    if self:IsAssignmentTank(roster[guid]) then for f,c in pairs(caps[guid] or {}) do
        local a=self.abilities[f]
        if a and a.personal and c.known and not seen[f] then rows[#rows+1]={family=f,unit="player",target=self:Text("Self","Saját magam"),task=self:Text("Personal tank defense","Saját tankvédelem"),cast=a.cast} end
    end end
    table.sort(rows,function(a,b) if a.family~=b.family then return a.family<b.family end;return a.unit<b.unit end)
    return rows
end
function M:PersonalTargetText(target,fallback)
    if not target or target:sub(1,1)=="@" then return fallback or self:Text("Target not yet known","Célpont még nem ismert") end
    if target=="raid" then return self:Text("Raid","Raid") end
    return self:DisplayName(self:Resolve(target) or target)
end
function M:PersonalDisplayRows()
    local rows=self:PersonalRows();local now=GetTime();local sample=self.raidSetup
    local tasks=self:LiveAssignmentTasks()
    if not sample and self:PersonalEncounter() then
        local seen={};for _,row in ipairs(rows) do seen[row.family]=true end
        for _,t in ipairs(tasks) do local f=t.family=="DG" and "DSAC" or t.family;local a=self.abilities[f]
            if a and t.primary==self.selfGUID and t.state~="FINAL" and not seen[f] then seen[f]=true;rows[#rows+1]={family=f,cast=a.cast,task=t.autoRule and t.autoRule.label or self:FamilyName(f),target=self:PersonalTargetText(t.target),targetRole=self:PersonalTargetRole(f,t.autoRule),unit="target"} end
        end
    end
    for _,row in ipairs(rows) do
        row.readyNow=false
        row.targetGUID=row.unit=="target" and self.PersonalRecipientGUID and self:PersonalRecipientGUID(row.plannedTarget) or nil
        if row.unit=="target" then row.target=row.plannedTarget or row.targetRole or self:Text("Target not yet known","Célpont még nem ismert") end
        local chosen
        if not sample then for _,t in ipairs(tasks) do
            if t.primary==self.selfGUID and t.state~="FINAL" and not t.cast and (not t.due or now<=t.due+(t.window or 4)) and (t.family==row.family or row.family=="DSAC" and t.family=="DG") then
                local active=t.called and not t.cast and t.target and t.target:sub(1,1)~="@" and t.due and now>=t.due and now<=t.due+(t.window or 4) and true or false
                if not chosen or active and not row.readyNow or active==row.readyNow and (t.due or math.huge)<(chosen.due or math.huge) then chosen=t;row.readyNow=active and true or false end
            end
        end end
        if chosen then
            local role=self:PersonalTargetRole(row.family,chosen.autoRule) or row.targetRole
            if row.readyNow or self.abilities[row.family].transfer and chosen.target and chosen.target:sub(1,1)~="@" then
                row.target=self:PersonalTargetText(chosen.target,role)
                row.targetGUID=row.unit=="target" and self.PersonalRecipientGUID and self:PersonalRecipientGUID(chosen.target) or nil
            elseif role and not row.plannedTarget then row.target=role end
            if chosen.autoRule then row.task=chosen.autoRule.label end
        end
        if sample and self.personalTestUntil and now<=self.personalTestUntil then row.readyNow=true end
    end
    return rows
end
function M:PersonalTooltip(frame)
    if not GameTooltip or not frame.row then return end
    local row=frame.row;GameTooltip:SetOwner(frame,"ANCHOR_RIGHT");GameTooltip:SetText(self.warningNames[row.family] or self:FamilyName(row.family))
    GameTooltip:AddLine(row.task,1,1,1,true);GameTooltip:AddLine(row.target,1,.82,0,true)
    GameTooltip:AddLine(row.readyNow and self:Text("NOW — use your spell","MOST — használd a képességet") or self:Text("Waiting for your assignment","A feladatodra vár"),1,1,1,true)
    GameTooltip:AddLine(frame.clickReady and self:Text("Left-click: cast on ","Bal kattintás: cast erre: ")..frame.clickName or self:Text("View only: ","Csak kijelzés: ")..(frame.clickReason or self:Text("no prepared recipient","nincs előkészített címzett")),.7,.8,1,true);GameTooltip:Show()
end
function M:StopPersonalDrag()
    local f=self.personalFrame
    if not f or not self.personalDragging and not self.personalDragPending then return end
    if InCombatLockdown() and f.hasSecureActions then self.personalDragPending=true;return end
    f:StopMovingOrSizing();self.personalDragging=nil
    self.personalDragPending=nil
    local d=self:PersonalSettings()
    -- StartMoving changes the anchor. Normalize the actual screen edge, not
    -- GetPoint's offsets (which can now be relative to any screen corner).
    if f.GetLeft and f.GetTop and f.GetBottom and UIParent.GetCenter then
        local x=f:GetLeft();local y=f.personalUp and f:GetBottom() or f:GetTop()
        local cx,cy=UIParent:GetCenter()
        local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
        if x and y and cx and cy then d.x=x-cx/scale;d.y=y-cy/scale;d.point=nil;d.relativePoint=nil end
    else
        local point,_,relative,x,y=f:GetPoint()
        d.point=point;d.relativePoint=relative;d.x=x;d.y=y
    end
    f.personalPosition=nil
end
function M:UpdatePersonalActions()
    if not self.db then return end
    local d=self:PersonalSettings();local f=self.personalFrame
    local combat=InCombatLockdown()
    if combat and f and f.hasSecureActions then
        local rows=self:PersonalVisible() and self:PersonalClickRows(self:PersonalDisplayRows()) or {}
        self:UpdateLockedPersonalActions(rows,d);return
    end
    if not self:PersonalVisible() then self:StopPersonalDrag();if f then f:Hide() end;return end
    if self.personalDragging then
        if d.locked or IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then self:StopPersonalDrag() else return end
    end
    local rows=self:PersonalDisplayRows()
    if self.PersonalClickRows then rows=self:PersonalClickRows(rows) end
    if not f then
        f=CreateFrame("Frame","MRC_PersonalAssignments",UIParent);self.personalFrame=f;f.buttons={}
        f:SetClampedToScreen(true);f:SetMovable(true);f:SetFrameStrata("MEDIUM")
        f.empty=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.empty:SetPoint("CENTER",f,"CENTER",0,0)
        f.empty:SetText(self:Text("No assignments","Nincs feladat"))
        f.handle=CreateFrame("Button",nil,f);f.handle:SetNormalFontObject("GameFontNormal");f.handle:RegisterForDrag("LeftButton")
        f.handle:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1});f.handle:SetBackdropColor(.3,.19,.02,.95)
        f.handle:SetScript("OnDragStart",function() if not InCombatLockdown() and not d.locked then f:StartMoving();M.personalDragging=true end end)
        f.handle:SetScript("OnDragStop",function() M:StopPersonalDrag();M:UpdatePersonalActions() end)
        f:SetScript("OnHide",function() M:StopPersonalDrag() end)
    end
    local up=d.growth=="up";local anchor=up and "BOTTOMLEFT" or "TOPLEFT";local grip=d.locked and 0 or 22
    local left=d.handlePosition=="left" and grip or 0;local edge=(up and d.handlePosition=="bottom" or not up and d.handlePosition=="top") and grip or 0
    local cell=d.size+d.targetWidth+4
    local w=#rows>0 and math.min(d.columns,#rows)*(cell+d.horizontalGap)-d.horizontalGap or 120
    local h=#rows>0 and math.ceil(#rows/d.columns)*(d.size+d.verticalGap)-d.verticalGap or 22
    local position=table.concat({anchor,d.point or "",d.relativePoint or "",d.x,d.y,d.scale},":")
    if f.personalPosition~=position then
        f:SetScale(d.scale);f:ClearAllPoints();f:SetPoint(d.point or anchor,UIParent,d.relativePoint or "CENTER",d.x,d.y)
        f.personalPosition=position
    end
    f.personalUp=up;f:SetAlpha(d.locked and d.alpha or 1)
    f:SetSize(w+((d.handlePosition=="left" or d.handlePosition=="right") and grip or 0),h+((d.handlePosition=="top" or d.handlePosition=="bottom") and grip or 0))
    f.handle:ClearAllPoints()
    if d.handlePosition=="left" or d.handlePosition=="right" then local side=d.handlePosition=="left" and "LEFT" or "RIGHT";f.handle:SetPoint("TOP"..side,f,"TOP"..side,0,0);f.handle:SetPoint("BOTTOM"..side,f,"BOTTOM"..side,0,0);f.handle:SetWidth(22);f.handle:SetText("::")
    else local side=d.handlePosition=="top" and "TOP" or "BOTTOM";f.handle:SetPoint(side.."LEFT",f,side.."LEFT",0,0);f.handle:SetPoint(side.."RIGHT",f,side.."RIGHT",0,0);f.handle:SetHeight(22);f.handle:SetText(#rows==0 and self:Text("Move","Mozgatás") or self:Text("My assignments — drag","Saját feladatok — mozgatás")) end
    if d.locked then f:StopMovingOrSizing();f.handle:Hide() else f.handle:Show() end
    if #rows==0 then f.empty:ClearAllPoints();f.empty:SetPoint("CENTER",f,anchor,left+w/2,(up and 1 or -1)*(edge+h/2));f.empty:Show() else f.empty:Hide() end
    for i,row in ipairs(rows) do local b=f.buttons[i]
        if not b then
            b=CreateFrame("Frame",nil,f);f.buttons[i]=b;b:EnableMouse(true)
            b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("LEFT",b,"LEFT",0,0)
            b.label=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");b.label:SetPoint("LEFT",b.icon,"RIGHT",4,0);b.label:SetJustifyH("LEFT")
            b:SetScript("OnEnter",function(frame) M:PersonalTooltip(frame) end);b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        end
        b.row=row;local _,_,icon=GetSpellInfo(row.cast);b.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark");b.icon:SetSize(d.size,d.size)
        b.icon:SetDesaturated(not row.readyNow);b.icon:SetAlpha(row.readyNow and 1 or .35)
        b.label:SetWidth(d.targetWidth);b.label:SetText((row.phase and (row.phase=="pull" and __m("Pull: ") or __m("In Combat: ")) or "")..row.target);b.label:SetAlpha(row.readyNow and 1 or .55)
        b:SetSize(cell,d.size);b:ClearAllPoints();b:SetPoint(anchor,f,anchor,left+((i-1)%d.columns)*(cell+d.horizontalGap),(up and 1 or -1)*(edge+math.floor((i-1)/d.columns)*(d.size+d.verticalGap)));b:Show()
        b.slotKey=row.family..":"..(row.phase or "");b.slotVisible=true
        if self.PreparePersonalClick then self:PreparePersonalClick(b,row) end
    end
    for i=#rows+1,#f.buttons do local b=f.buttons[i];b.slotVisible=false;b:Hide();if self.ClearPersonalClick then self:ClearPersonalClick(b) end end
    if f.overflow then f.overflow:Hide() end
    f:Show()
end
function M:PersonalOptions()
    local d=self:PersonalSettings();local args={}
    local function set(k,v)
        if InCombatLockdown() then return end
        self:StopPersonalDrag();d[k]=v
        -- Preserve the panel edge. Removing the handle frees its space for icons.
        self.personalSignature=nil;self:UpdatePersonalActions()
    end
    args.enabled={type="toggle",order=1,name=self:Text("Show my assignments","Saját feladatok megjelenítése"),get=function() return d.enabled end,set=function(_,v) set("enabled",v) end}
    for _,n in ipairs(self.sampleSizes) do local size=n;args["test"..n]={type="execute",order=1+n/100,name=self:Text("Test ","Teszt ")..n,func=function() if InCombatLockdown() then return end;d.enabled=true;self:LoadRaidSetup(size);self.personalSignature=nil;self:UpdatePersonalActions();self:RefreshUI(true) end} end
    args.stopTest={type="execute",order=1.3,name=self:Text("End test / real player","Teszt vége / saját karakter"),hidden=function() return not self.raidSetup end,func=function() if InCombatLockdown() then return end;self.raidSetup=nil;self.commandPreview=nil;self.personalSignature=nil;self.planViewDirty=true;self.ppViewDirty=true;self:Dirty();self:UpdatePersonalActions();self:UpdateCommandPanel();self:RefreshUI(true) end}
    args.visibility={type="select",order=1.4,name=self:Text("Show when","Mikor jelenjen meg"),values={instance=self:Text("In raid instance","Raid instance-ban"),raid=self:Text("In a raid group","Raidcsoportban"),always=self:Text("Always","Mindig")},get=function() return d.visibility end,set=function(_,v) set("visibility",v) end}
    for i,key in ipairs({"solo","party"}) do local k=key;args[k]={type="toggle",order=1.4+i/10,name=k=="solo" and self:Text("Show solo","Egyedül is megjelenik") or self:Text("Show in party","Partyban is megjelenik"),get=function() return d[k] end,set=function(_,v) set(k,v) end} end
    args.boss={type="select",order=2,name=self:Text("Test encounter","Teszt encounter"),hidden=function() return not self.raidSetup end,values=function() local v={};if self.raidSetup then for _,b in ipairs(self:ViewedRaid().bosses) do v[b.id]=b.name end end;return v end,get=function() return self.raidSetup and self:PersonalEncounter() end,set=function(_,v) if self.raidSetup and not InCombatLockdown() and self.catalogBosses[v] then self.raidSetup.personalBoss=v;self.personalSignature=nil;self:UpdatePersonalActions() end end}
    args.player={type="select",order=3,name=self:Text("Test as player / spec","Tesztjátékos / spec"),hidden=function() return not self.raidSetup end,disabled=function() return not self.raidSetup or InCombatLockdown() end,values=function() local v={};if not self.raidSetup then return v end;for guid,r in pairs(self.raidSetup.roster) do v[guid]=r.name.." — "..(r.spec or r.role) end;return v end,get=function() return self.raidSetup and (self.raidSetup.viewGUID or "SAMPLE1") end,set=function(_,v) if not InCombatLockdown() and self.raidSetup and self.raidSetup.roster[v] then self.raidSetup.viewGUID=v;self.personalSignature=nil;self:UpdatePersonalActions() end end}
    args.locked={type="toggle",order=4,name=self:Text("Lock position","Pozíció rögzítése"),get=function() return d.locked end,set=function(_,v) set("locked",v) end}
    for i,key in ipairs({"size","horizontalGap","verticalGap","columns","scale","alpha"}) do local k=key
        args[k]={type="range",order=4+i/10,name=({size=self:Text("Button size","Gombméret"),horizontalGap=self:Text("Horizontal spacing","Vízszintes térköz"),verticalGap=self:Text("Vertical spacing","Függőleges térköz"),columns=self:Text("Columns","Oszlopok"),scale=self:Text("Scale","Méretarány"),alpha=self:Text("Opacity","Láthatóság")})[k],min=k=="size" and 20 or k=="scale" and .5 or k=="alpha" and .2 or k=="columns" and 1 or 0,max=k=="size" and 64 or k=="scale" and 2 or k=="alpha" and 1 or k=="columns" and 16 or 20,step=(k=="scale" or k=="alpha") and .05 or 1,get=function() return d[k] end,set=function(_,v) set(k,v) end}
    end
    args.growth={type="select",order=5,name=self:Text("Growth direction","Növekedés iránya"),values={up=self:Text("Up","Felfelé"),down=self:Text("Down","Lefelé")},get=function() return d.growth end,set=function(_,v) set("growth",v) end}
    args.handlePosition={type="select",order=5.1,name=self:Text("Drag handle position","Mozgatófogantyú helye"),values={top=self:Text("Top","Fent"),bottom=self:Text("Bottom","Lent"),left=self:Text("Left","Bal"),right=self:Text("Right","Jobb")},get=function() return d.handlePosition end,set=function(_,v) set("handlePosition",v) end}
    args.move={type="execute",order=5.2,name=function() return d.locked and self:Text("Show drag handle","Mozgatófogantyú megjelenítése") or self:Text("Finish moving","Mozgatás befejezése") end,func=function() set("locked",not d.locked) end}
    args.reset={type="execute",order=8,name=self:Text("Reset position","Pozíció visszaállítása"),func=function() d.x=0;set("y",-160) end}
    args.targetWidth={type="range",order=5.3,name=self:Text("Target text width","Célpontszöveg szélessége"),min=60,max=240,step=5,get=function() return d.targetWidth end,set=function(_,v) set("targetWidth",v) end}
    args.activateTest={type="execute",order=3.1,name=self:Text("Test NOW state (5 seconds)","MOST állapot tesztje (5 mp)"),hidden=function() return not self.raidSetup end,func=function() if self.raidSetup then self.personalTestUntil=GetTime()+5;self:UpdatePersonalActions() end end}
    args.note={type="description",order=9,name=self:Text("Live: your own assignments for the automatically detected encounter. Test: select encounter and player/spec. Gray means waiting; color means your task has been called and its response window is open. Cast/completion/expiry returns it to gray. The target name appears next to the icon; an unknown event target stays unknown. Left-click casts on a known recipient prepared before combat, without changing your selected target. Tricks has separate Pull and In Combat rows. New or changed combat recipients remain view-only until combat ends; the old cast is blocked. Samples never cast.","Élesben: saját feladataid az automatikusan felismert encounterhez. Tesztben: encounter és játékos/spec választható. Szürke = várakozás; színes = téged kér a feladat, és nyitva az időablak. Cast/befejezés/lejárat után visszaszürkül. A címzett az ikon mellett látszik; ismeretlen eseménycélpontot nem találgatunk. Bal kattintás: cast a harc előtt előkészített, ismert címzettre, a kijelölt targeted változtatása nélkül. Tricks: külön Pull és In Combat sor. Harc közben új vagy változó címzett csak kijelzés harc végéig; a régi cast blokkolva van. A minta nem castol.")}
    self:PanelOptionSection(args,"visibilityHeader",10,"Visibility","Megjelenés",{"enabled","visibility","solo","party"})
    self:PanelOptionSection(args,"positionHeader",30,"Position","Pozíció",{"locked","move","reset","handlePosition","growth"})
    self:PanelOptionSection(args,"layoutHeader",50,"Size and spacing","Méretek és térközök",{"size","targetWidth","columns","scale","alpha","horizontalGap","verticalGap"})
    self:PanelOptionSection(args,"previewHeader",70,"Preview","Előnézet",{"note","test5","test10","test25","boss","player","activateTest","stopTest"})
    return {type="group",order=2.5,name=self:Text("My assignments","Saját feladatok"),disabled=function() return InCombatLockdown() end,args=args}
end
