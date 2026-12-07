local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:PersonalRecipientGUID(value)
    if not value or value=="raid" or value:sub(1,1)=="@" then return end
    for guid,r in pairs(self:SetupData()) do if value==guid or value==r.name then return guid end end
end
-- ToT exposes both real actions. Combat-log state never rewrites a cast target.
function M:PersonalClickRows(rows)
    local found=false;for _,row in ipairs(rows) do if row.family=="TOT" then found=true;break end end
    if not found then return rows end
    local out={};local roster=self:SetupData();local caster=self.raidSetup and self.raidSetup.viewGUID or self.selfGUID
    local boss=self.catalogBosses[self:PersonalEncounter() or ""];local scope=self:TransferRuleScope(boss);local rule
    for _,r in ipairs(scope and scope.rules or {}) do if r.transfer and r.families[1]=="TOT" then rule=r;break end end
    local engine=not self.raidSetup and not self.active and self.groupCombat or self
    local context=engine.active;local cast=engine.transferCasts and engine.transferCasts[(caster or "").."TOT"]
    local repeated=context and context.started and cast and cast>=context.started and true or false
    for _,row in ipairs(rows) do
        if row.family=="TOT" and rule then
            for _,phase in ipairs({"pull","combat"}) do
                local copy={};for k,v in pairs(row) do copy[k]=v end
                local guid=engine:TransferTarget(rule,caster,phase=="combat",roster,self:SetupMode())
                copy.phase=phase;copy.targetGUID=guid;copy.target=guid and roster[guid] and roster[guid].name or self:Text("Target not yet known","Célpont még nem ismert")
                copy.readyNow=row.readyNow and repeated==(phase=="combat") or false
                out[#out+1]=copy
            end
        else out[#out+1]=row end
    end
    return out
end
local function tooltip(frame) M:PersonalTooltip(frame.visualRow or frame) end
local function leave() if GameTooltip then GameTooltip:Hide() end end
function M:ClearPersonalClick(row)
    if InCombatLockdown() then return end
    local b=row.castButton
    if b then
        for _,field in ipairs({"type1","*type1","spell1","*spell1","item1","*item1","unit1","*unit1"}) do b:SetAttribute(field,nil) end
        b:Hide()
        b.bindingSignature=nil
    end
    row.preparedClick=nil;row.clickReady=false;row.clickName=nil
    row:EnableMouse(true)
end
function M:UpdatePersonalClickGate(row,entry)
    local p=row.preparedClick;local r=entry.targetGUID and self.roster[entry.targetGUID]
    local ok=self.db.enabled and self:PersonalVisible() and not self.raidSetup and p and
        self.selfGUID==p.actor and UnitGUID("player")==p.actor and entry.family==p.family and entry.targetGUID==p.guid and r and r.name==p.name
    if ok and (not r.online or (self.abilities[entry.family].resurrect and not r.dead or not self.abilities[entry.family].resurrect and r.dead)) then ok=false end
    row.clickReady=ok and true or false;row.clickName=p and p.name
    row.clickReason=self.raidSetup and self:Text("TEST - no cast","TEST - nincs cast") or not entry.targetGUID and self:Text("no known recipient","nincs ismert címzett") or
        p and self:Text("recipient unavailable or changed; prepare after combat","a címzett nem elérhető vagy változott; előkészítés harc után") or self:Text("prepare this recipient after combat","ez a címzett harc után készíthető elő")
    -- This ordinary child catches input; it is not a protected action button.
    -- It can only block the fixed action, never select a different action.
    if row.castBlocker then if ok then row.castBlocker:Hide() else row.castBlocker:Show() end end
end
function M:PreparePersonalClick(row,entry)
    if InCombatLockdown() then self:UpdatePersonalClickGate(row,entry);return end
    if self.abilities[entry.family] and self.abilities[entry.family].manaEnemy then self:ClearPersonalClick(row);return end
    local roster,caps=self:SetupData();local guid=entry.targetGUID;local r=guid and roster[guid]
    local c=caps[self.selfGUID] and caps[self.selfGUID][entry.family];local a=self.abilities[entry.family]
    if self.raidSetup or UnitGUID("player")~=self.selfGUID or not c or not c.known or not r or entry.enemy then
        self:ClearPersonalClick(row);self:UpdatePersonalClickGate(row,entry);return
    end
    local spell=GetSpellInfo(entry.cast);if not spell then self:ClearPersonalClick(row);return end
    local b=row.castButton
    if not b then
        b=CreateFrame("Button",nil,row,"SecureActionButtonTemplate");row.castButton=b;b.visualRow=row
        b:SetAllPoints(row);b:SetHitRectInsets(0,0,0,0);b:EnableMouse(true)
        b:SetFrameLevel(row:GetFrameLevel()+2);b:RegisterForClicks("LeftButtonUp");b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        b:SetScript("OnEnter",tooltip);b:SetScript("OnLeave",leave)
        local blocker=CreateFrame("Frame",nil,b);row.castBlocker=blocker;blocker.visualRow=row
        blocker:SetAllPoints(b);blocker:EnableMouse(true)
        blocker:SetScript("OnMouseDown",function() end);blocker:SetScript("OnMouseUp",function() end)
        if blocker.SetFrameLevel and b.GetFrameLevel then blocker:SetFrameLevel(b:GetFrameLevel()+1) end
        blocker:SetScript("OnEnter",tooltip);blocker:SetScript("OnLeave",leave)
        self.personalFrame.hasSecureActions=true
    end
    local kind=a.prepareRes and a.item and "item" or "spell";local value=kind=="item" and "item:"..a.item or spell
    local signature=table.concat({self.selfGUID,entry.family,guid,r.name,kind,value},"|")
    if b.bindingSignature~=signature then
        self:ClearPersonalClick(row)
        for _,prefix in ipairs({"","*"}) do
            b:SetAttribute(prefix.."type1",kind);b:SetAttribute(prefix..kind.."1",value);b:SetAttribute(prefix.."unit1",r.name)
        end
        b:SetAttribute("checkselfcast",false);b:SetAttribute("checkfocuscast",false);b.bindingSignature=signature
    end
    row.preparedClick={actor=self.selfGUID,family=entry.family,guid=guid,name=r.name}
    -- Icon, spacing and label share one secure hardware-click surface. The
    -- passive visual row must not intercept part of the action rectangle.
    row:EnableMouse(false)
    b:Show();self:UpdatePersonalClickGate(row,entry)
end
local function paint(self,b,row,d)
    b.row=row;local _,_,icon=GetSpellInfo(row.cast);b.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    b.icon:SetDesaturated(not row.readyNow);b.icon:SetAlpha(row.readyNow and 1 or .35)
    b.label:SetText((row.phase and (row.phase=="pull" and __m("Pull: ") or __m("In Combat: ")) or "")..row.target);b.label:SetAlpha(row.readyNow and 1 or .55)
    self:UpdatePersonalClickGate(b,row)
end
function M:UpdateLockedPersonalActions(rows,d)
    local f=self.personalFrame;local byKey={}
    for _,row in ipairs(rows) do byKey[row.family..":"..(row.phase or "")]=row end
    for _,b in ipairs(f.buttons) do if b.slotVisible then
        local row=byKey[b.slotKey]
        if row then byKey[b.slotKey]=nil
        else row={family=b.row.family,cast=b.row.cast,phase=b.row.phase,task=b.row.task,target=self:Text("No active assignment","Nincs aktív feladat"),readyNow=false} end
        paint(self,b,row,d)
    end end
    local extra={};for _,row in ipairs(rows) do local key=row.family..":"..(row.phase or "");if byKey[key] then extra[#extra+1]=row;byKey[key]=nil end end
    -- Newly encountered families remain visible as ordinary read-only rows.
    -- They cannot create, move or replace any protected action in combat.
    local overflow=f.overflow
    if #extra==0 then if overflow then overflow:Hide() end;return end
    if not overflow then
        overflow=CreateFrame("Frame",nil,UIParent);f.overflow=overflow;overflow.buttons={};overflow:SetFrameStrata("MEDIUM")
    end
    local up=d.growth=="up";local cell=d.size+d.targetWidth+4
    overflow:ClearAllPoints();overflow:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT",f,up and "TOPLEFT" or "BOTTOMLEFT",0,up and 2 or -2)
    overflow:SetScale(d.scale);overflow:SetSize(math.min(d.columns,#extra)*(cell+d.horizontalGap),math.ceil(#extra/d.columns)*(d.size+d.verticalGap))
    for i,row in ipairs(extra) do local b=overflow.buttons[i]
        if not b then
            b=CreateFrame("Frame",nil,overflow);overflow.buttons[i]=b;b:EnableMouse(true)
            b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("LEFT",b,"LEFT",0,0)
            b.label=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");b.label:SetPoint("LEFT",b.icon,"RIGHT",4,0);b.label:SetJustifyH("LEFT");self:StyleFont(b.label)
            b:SetScript("OnEnter",tooltip);b:SetScript("OnLeave",leave)
        end
        b:SetSize(cell,d.size);b.icon:SetSize(d.size,d.size);b.label:SetWidth(d.targetWidth)
        b:ClearAllPoints();b:SetPoint(up and "BOTTOMLEFT" or "TOPLEFT",overflow,up and "BOTTOMLEFT" or "TOPLEFT",((i-1)%d.columns)*(cell+d.horizontalGap),(up and 1 or -1)*math.floor((i-1)/d.columns)*(d.size+d.verticalGap))
        paint(self,b,row,d);b:Show()
    end
    for i=#extra+1,#overflow.buttons do overflow.buttons[i]:Hide() end
    overflow:Show()
end
