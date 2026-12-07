local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local function text(label,value)if label.mrcValue~=value then label.mrcValue=value;label:SetText(value)end end
local manaColors={critical={1,.2,.2},low={1,.85,0},normal={1,1,1},unknown={.5,.5,.5}}
local manaAlertLevels={"critical","low"}
local function visible(frame,shown)if frame:IsShown()~=shown then if shown then frame:Show()else frame:Hide()end end end
local function fontProfile(size)
    local E=ElvUI and ElvUI[1];local g=E and E.db and E.db.general;local m=E and E.media
    return tostring(m and m.normFont or STANDARD_TEXT_FONT)..":"..tostring(size)..":"..tostring(g and g.fontStyle or "OUTLINE")
end
function M:TransparentPanel(name,key,width,height)
    local f=CreateFrame("Frame",name,UIParent);f:SetSize(width,height);f:SetPoint("CENTER",UIParent,"CENTER",0,key=="mana"and 140 or 40);f:SetClampedToScreen(true);f:SetMovable(true)
    -- No Default template: its inner/outer borders and theme refresh can restore a visible box.
    if f.SetTemplate then f:SetTemplate("NoBackdrop",nil,true)elseif f.SetBackdrop then f:SetBackdrop(nil)end
    f.mrcStyled=true;f.mrcTransparent=true
    f.header=CreateFrame("Button",nil,f);f.header:SetAllPoints(f);f.header:EnableMouse(false);f.header:RegisterForDrag("LeftButton")
    self:RegisterPanelPosition(f,key);return f
end
function M:UpdateCombatClock(now,preview)
    local d=self:CombatClockSettings();local f=self.combatTimeFrame;local s=self.combatClockState
    local shown=preview or d.enabled and self.db.enabled and(not d.onlyCombat or s and s.running or d.keepLast and s and(s.elapsed or 0)>0)
    if not shown then if f then visible(f,false)end;return end
    if not f then
        f=self:TransparentPanel("MRC_CombatTime","clock",160,38);self.combatTimeFrame=f
        f.value=f:CreateFontString(nil,"OVERLAY","GameFontHighlight");f.value:SetAllPoints(f);f.value:SetJustifyH("CENTER")
    end
    local elapsed=s and((s.elapsed or 0)+(s.running and math.max(0,now-s.start)or 0))or 0
    if s and not s.running and not d.keepLast then elapsed=0 end
    local seconds=math.floor(elapsed);local value=string.format("%02d:%02d",math.floor(seconds/60),seconds%60)
    if d.decimals then value=value.."."..(math.floor(elapsed*10)%10)end
    local style=fontProfile(d.fontSize or 28)
    if f.clockStyle~=style then self:StyleFont(f.value,d.fontSize or 28);f.clockStyle=style end
    text(f.value,value);if f.clockScale~=d.scale then f.clockScale=d.scale;f:SetScale(d.scale or 1)end;visible(f,true)
end
function M:HealerManaRoster()
    local out={};for guid,r in pairs(self:SetupData())do if self:IsSupportHealer(r)then out[#out+1]={guid=guid,row=r}end end
    table.sort(out,function(a,b)local x,y=a.row,b.row;if(x.subgroup or 0)~=(y.subgroup or 0)then return(x.subgroup or 0)<(y.subgroup or 0)end;return x.name<y.name end)
    return out
end
function M:ManaSupportReadiness(guid,family,now)
    local r=self.roster[guid];local c=self.caps[guid]and self.caps[guid][family]
    if not r or not r.online or r.dead then return false,"unavailable"end
    if not c or not c.known or c.source=="catalog"or c.source=="estimated"then return false,"?"end
    if guid~=self.selfGUID and now-(c.stamp or 0)>(c.source=="observed"and(c.cd or 0)+20 or 25)then return false,"?"end
    if c.unusable then return false,"unavailable"end
    local left=math.max(0,math.ceil((c.ready or now)-now));return left==0,left>0 and(left.."s")or "ready"
end
function M:HealerManaSupport(guid,target,threshold,percent,now)
    local labels={};local mode=self.active and self.active.mode or self:SetupMode()
    for caster,r in pairs(self.roster)do
        local family
        if r.class=="DRUID"and self:InnervateTargetSetting(caster,self.roster,mode)==target.name then family="INN"
        elseif r.class=="SHAMAN"and r.subgroup and r.subgroup==target.subgroup then family="MT"end
        if family then local ready,status=self:ManaSupportReadiness(caster,family,now)
            local eligible=percent and percent<=threshold and ready
            labels[#labels+1]=(eligible and "|cff76b8e7"or "|cffb0b0b0")..(family=="INN"and "Innervate: "or "Mana Tide: ")..r.name.." ("..status..(family=="MT"and ", G"..r.subgroup..", range ?"or "")..")|r"
        end
    end
    table.sort(labels);if #labels==0 then return self:Text("No assigned Innervate / subgroup Mana Tide","Nincs kijelölt Innervate / subgroup Mana Tide")end
    return table.concat(labels,"; ")
end
function M:ReadHealerMana(r)
    if self.raidSetup then return r.sampleMana or 100 end
    if not r.unit or not r.online or r.dead or UnitIsVisible and not UnitIsVisible(r.unit)then return end
    if UnitIsConnected and not UnitIsConnected(r.unit)then return end
    local maximum=UnitPowerMax and UnitPowerMax(r.unit,0)or UnitManaMax and UnitManaMax(r.unit)
    local value=UnitPower and UnitPower(r.unit,0)or UnitMana and UnitMana(r.unit)
    if not maximum or maximum<=0 or value==nil then return end
    return math.max(0,math.min(100,value/maximum*100))
end
function M:HealerManaAlertSettings(level,d)
    return {enabled=d.warnings and d[level.."Warning"],warning=true,sound=self.db.sound and d[level.."Sound"]or 0,
        voice="none",own=false,key="utility:healerMana:"..level,bar=false,countdown=0,prewarn=false}
end
function M:TestHealerManaWarning(level)
    if level~="low"and level~="critical"or InCombatLockdown()or self.active or self.groupCombat then return false end
    local d=self:HealerManaSettings();local label=level=="critical"and self:Text("Critical healer mana","Kritikus healer mana")or self:Text("Low healer mana","Alacsony healer mana")
    return self:ShowAlert("TEST: "..label.." - Healer "..(d[level]-1).."%",true,{settings=self:HealerManaAlertSettings(level,d),immediate=true})
end
-- One bounded episode per healer, evaluated from the existing mana snapshot.
-- No extra unit/aura scan, timer, cast or network traffic.
function M:UpdateHealerManaWarnings(now,d,members,present)
    local fighting=InCombatLockdown()or self.active or self.groupCombat or self.observedEncounter
    if not self.db.enabled or not d.enabled or not d.warnings or self.raidSetup or d.onlyCombat and not fighting then self.healerManaWarnings=nil;return end
    local states=self.healerManaWarnings or {};self.healerManaWarnings=states;local pending=false
    for guid in pairs(states)do if not present[guid]then states[guid]=nil end end
    for _,entry in ipairs(members)do
        local guid=entry.guid;local pct=self.healerCache[guid]and self.healerCache[guid].percent;local s=states[guid]
        if pct then
            if not s then s={};states[guid]=s end
            if pct>=math.min(100,d.low+3)then s.low=nil;s.lowReported=nil end
            if pct>=math.min(100,d.critical+3)then s.critical=nil end
            if pct<d.low and not s.low then s.low=true;if d.lowWarning then s.pending=1 end end
            if pct<d.critical and not s.critical then s.critical=true;if d.criticalWarning then s.pending=2 end end
            if s.pending==2 and (pct>=d.critical or not d.criticalWarning)then s.pending=pct<d.low and d.lowWarning and not s.lowReported and 1 or nil end
            if s.pending==1 and (pct>=d.low or not d.lowWarning)then s.pending=nil end
        elseif s then s.pending=nil;if entry.row.dead then states[guid]=nil end end
        if s and s.pending then pending=true end
    end
    if not pending or now<(self.healerManaWarningAt or 0)or now-(self.lastOwnNotification or -10)<1 then return end
    for _,level in ipairs(manaAlertLevels)do
        local band=level=="critical"and 2 or 1;local names,selected={},{}
        for _,entry in ipairs(members)do local s=states[entry.guid]
            if s and s.pending==band and #names<4 then
                names[#names+1]=entry.row.name.." "..math.floor(self.healerCache[entry.guid].percent).."%";selected[#selected+1]=s
            end
        end
        if #names>0 then
            local label=level=="critical"and self:Text("Critical healer mana","Kritikus healer mana")or self:Text("Low healer mana","Alacsony healer mana")
            self:ShowAlert(label..": "..table.concat(names,", "),true,{settings=self:HealerManaAlertSettings(level,d),immediate=true})
            -- DBM's own filters are authoritative. A filtered submission must
            -- not be retried noisily on every render.
            for _,s in ipairs(selected)do s.pending=nil;s.lowReported=true end
            self.healerManaWarningAt=now+1;return
        end
    end
end
-- Pure mana display. No aura reads, support assignment queries or inspect work.
function M:UpdateHealerMana(now)
    if now<(self.nextHealerRender or 0)then return end;self.nextHealerRender=now+.2
    local d=self:HealerManaSettings();local f=self.healerManaFrame
    local context=self.raidSetup or self.roster
    if self.healerRosterContext~=context then self.healerRosterContext=context;self.healerRosterSignature=nil;self.healerCache={}end
    if not f then
        f=self:TransparentPanel("MRC_HealerMana","mana",d.width,20);self.healerManaFrame=f;f.rows={}
        f.title=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");f.title:SetPoint("TOPLEFT",f,"TOPLEFT",0,0);f.title:SetJustifyH("LEFT")
    end
    if now>=(self.nextHealerRoster or 0)or not self.healerRosterSignature then
        self.nextHealerRoster=now+1;self.healerRoster=self:HealerManaRoster();self.healerRosterSignature=true
    end
    local members=self.healerRoster or {};self.healerCache=self.healerCache or {}
    local columns=math.max(1,math.min(d.columns,math.max(1,#members)));local rows=math.max(1,math.ceil(#members/columns))
    local title=d.showTitle or self.raidSetup~=nil
    local height=math.max(d.rowHeight,d.fontSize+2);local pitch=height+d.rowGap;local top=title and height+2 or 0
    visible(f.title,title);text(f.title,self.raidSetup and __m("Healer Mana [TEST]")or __m("Healer Mana"));local style=fontProfile(d.fontSize)
    if f.manaStyle~=style then self:StyleFont(f.title,d.fontSize,manaColors.normal);f.manaStyle=style end
    local width,totalHeight=columns*d.width+(columns-1)*d.columnGap,top+rows*pitch-d.rowGap
    if f.manaWidth~=width or f.manaHeight~=totalHeight then f.manaWidth,f.manaHeight=width,totalHeight;f:SetSize(width,totalHeight)end
    if f.manaScale~=d.scale then f.manaScale=d.scale;f:SetScale(d.scale)end
    local present={}
    for i,entry in ipairs(members)do
        local guid,r=entry.guid,entry.row;present[guid]=true
        local cache=self.healerCache[guid]or {};self.healerCache[guid]=cache
        if not cache.at or now-cache.at>=1 or self.healerDirty and self.healerDirty[r.unit]then
            cache.percent=self:ReadHealerMana(r);cache.at=now;if self.healerDirty and r.unit then self.healerDirty[r.unit]=nil end
        end
        local row=f.rows[i]
        if not row then
            row={};f.rows[i]=row;row.name=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");row.name:SetJustifyH("LEFT")
            row.percent=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");row.percent:SetJustifyH("RIGHT")
        end
        local column,line
        if d.growth=="left"or d.growth=="right"then column=(i-1)%columns;line=math.floor((i-1)/columns);if d.growth=="left"then column=columns-1-column end
        else column=math.floor((i-1)/rows);line=(i-1)%rows;if d.growth=="up"then line=rows-1-line end end
        local x,y=column*(d.width+d.columnGap),-top-line*pitch
        if row.x~=x or row.y~=y or row.width~=d.width or row.height~=height then
            row.x,row.y,row.width,row.height=x,y,d.width,height
            row.name:ClearAllPoints();row.name:SetPoint("TOPLEFT",f,"TOPLEFT",x,y);row.name:SetSize(d.width-52,height)
            row.percent:ClearAllPoints();row.percent:SetPoint("TOPLEFT",f,"TOPLEFT",x+d.width-50,y);row.percent:SetSize(50,height)
        end
        local pct=cache.percent;cache.state=pct and(pct<d.critical and "critical"or pct<d.low and "low"or "normal")or "unknown"
        if row.manaStyle~=style or row.manaState~=cache.state then
            row.manaStyle,row.manaState=style,cache.state;local color=manaColors[cache.state]
            self:StyleFont(row.name,d.fontSize,color);self:StyleFont(row.percent,d.fontSize,color)
        end
        text(row.name,r.name);text(row.percent,pct and(math.floor(pct).."%")or "?");visible(row.name,true);visible(row.percent,true)
    end
    for i=#members+1,#f.rows do visible(f.rows[i].name,false);visible(f.rows[i].percent,false)end
    for guid in pairs(self.healerCache)do if not present[guid]then self.healerCache[guid]=nil end end
    self:UpdateHealerManaWarnings(now,d,members,present)
    self:SyncPanelMoverSize(f);visible(f,true)
end
