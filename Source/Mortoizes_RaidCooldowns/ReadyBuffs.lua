local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local definitions={
 {key="food",ids={57325,57327,57329,57332,57334,57356,57358,57360,57365,57367,57371,57399,59230}},
 {key="flask",ids={53755,53758,53760,54212,67016,67017,67018,17627},battle={33721,53746,28497,53748,60346,60344,60341,60345,60340,53749},guardian={60343,53751,53764,60347,53763,53747}},
 {key="stats",ids={48469,48470,1126},classes={DRUID=true}},
 {key="kings",ids={20217,25898},classes={PALADIN=true}},
 {key="stamina",ids={48161,48162,1243},classes={PRIEST=true}},
 {key="intellect",ids={42995,43002,1459,57567},classes={MAGE=true,WARLOCK=true},mana=true},
 {key="spirit",ids={48073,48074,14752,57567},classes={PRIEST=true,WARLOCK=true},mana=true},
 {key="mp5",ids={48936,48938,19742,58777,58774},classes={PALADIN=true,SHAMAN=true},mana=true},
 {key="attack",ids={48932,48934,19740,47436,6673},classes={PALADIN=true,WARRIOR=true},physical=true},
 {key="strength",ids={57623,57330,58646,58643,8075},classes={DEATHKNIGHT=true,SHAMAN=true},physical=true},
 {key="health",ids={47440,469,47982,47983,6307},classes={WARRIOR=true,WARLOCK=true}},
 {key="shadow",ids={48169,48170,976,48943},classes={PRIEST=true,PALADIN=true}},
 {key="armor",ids={48942,465,58754,58753},classes={PALADIN=true,SHAMAN=true}},
 {key="sanctuary",ids={25899,20911},classes={PALADIN=true},tank=true,talent="PROT"},
 {key="mageMagic",ids={43017,43015},classes={MAGE=true}},
}
local colors={present={.35,.8,.48,"+"},expiring={.9,.72,.35,"~"},missing={.9,.25,.25,"!"},unknown={.45,.65,.8,"?"},na={.3,.3,.3,"-"},unavailable={.55,.4,.4,"x"}}
M.readyBuffDefinitions=definitions
function M:OpenReadyBuffs(reason)
    local d=self:RaidToolsSettings()
    if reason=="PULL" then return end
    if self.readyBuffReason=="MANUAL" then return end
    self.readyBuffReason=reason or "MANUAL";self:EnsureReadyBuffOwner();self:UpdateReadyBuffVisibility();self.readyBuffRosterDirty=true;self:PrimeReadyBuffs()
end
function M:EnsureReadyBuffOwner()
    -- Opening a sidekick must not rerun toolbar layout, scale or mover sizing.
    if not self.raidToolsFrame or not self.readyBuffFrame then self:UpdateRaidToolsUI()
    elseif self.db.enabled and self:RaidToolsSettings().enabled then self.raidToolsFrame:Show()end
end
function M:ToggleReadyBuffs()
    self:RaidToolsSettings().enabled=true
    if self.readyBuffReason then self:CloseReadyBuffs() else self.readyBuffReason="MANUAL";self.readyBuffRosterDirty=true end
    self:EnsureReadyBuffOwner();self:UpdateReadyBuffVisibility();if self.readyBuffReason then self:PrimeReadyBuffs()end
end
function M:UpdateReadyBuffVisibility()
    local f=self.readyBuffFrame;if not f then return end
    if self.db.enabled and self:RaidToolsSettings().enabled and (self.readyBuffReason or self.toolsMovePreview) then local shown=f:IsShown();f:Show();if not shown then self.readyBuffRosterDirty=true end
    else f:Hide();self.readyBuffDirty=nil end
end
function M:CloseReadyBuffs()
    self.readyBuffReason=nil;self.readyCheckActive=nil;self.readyResponses=nil
    for _,row in ipairs(self.readyBuffFrame and self.readyBuffFrame.rows or {}) do row.ready:SetText("") end
    self:UpdateReadyBuffVisibility()
end
function M:ReadyResponse(unit,status)
    local guid=unit and (UnitGUID(unit) or self:GroupMember(unit))
    if not guid then return end
    self.readyResponses=self.readyResponses or {}
    self.readyResponses[guid]=(status==true or status==1 or status=="ready") and "+" or status=="waiting" and "?" or "!"
    local r=self.roster[guid];local key=r and r.unit or unit
    self.readyBuffDirty=self.readyBuffDirty or {};self.readyBuffDirty[key]=true
end
function M:ReadyBuffEvent(event,unit,status)
    if event=="READY_CHECK" then
        self.readyResponses={};self.readyCheckActive=true
        self:ReadyResponse(unit,true);self.readyBuffRosterDirty=true
        if self.readyBuffReason=="MANUAL" then self:PrimeReadyBuffs() else self:OpenReadyBuffs("READY") end
    elseif event=="READY_CHECK_CONFIRM" and self.readyCheckActive then self:ReadyResponse(unit,status)
    elseif event=="PLAYER_REGEN_DISABLED" then if self:RaidToolsSettings().closeCombat and self.readyBuffReason~="MANUAL" then self.readyBuffReason=nil;self:UpdateReadyBuffVisibility() end
    elseif event=="UNIT_AURA" or event=="UNIT_FLAGS" or event=="UNIT_CONNECTION" then
        if self.readyBuffFrame and self.readyBuffFrame:IsShown() then self.readyBuffDirty=self.readyBuffDirty or {};self.readyBuffDirty[unit]=true end
    elseif event=="RAID_ROSTER_UPDATE" or event=="PARTY_MEMBERS_CHANGED" or event=="READY_CHECK_FINISHED" then
        if event=="READY_CHECK_FINISHED" and self.readyCheckActive then
            for guid,r in pairs(self.roster) do
                local value=GetReadyCheckStatus and r.unit and GetReadyCheckStatus(r.unit)
                if value=="ready" or value=="notready" or value=="afk" then self:ReadyResponse(r.unit,value)
                elseif not self.readyResponses[guid] then self:ReadyResponse(r.unit,false) end
                self.readyBuffDirty=self.readyBuffDirty or {};self.readyBuffDirty[r.unit or guid]=true
            end
        end
        if self.readyBuffFrame and self.readyBuffFrame:IsShown() then self.readyBuffRosterDirty=true end
    end
end
function M:ReadyBuffSnapshot(r)
    local m=self.LabMeter and self.LabMeter()
    if m then self.LabCount(m,"readyRequest") end
    local a={};local visible=r.unit and UnitGUID(r.unit) and (not UnitIsVisible or UnitIsVisible(r.unit)) and r.online~=false
    if not visible then if m then self.LabCount(m,"readyUnknown") end;return a,false end
    if m then self.LabCount(m,"readyScan") end
    local snapshot,why;if self.WrathAuraSnapshot then snapshot,why=self:WrathAuraSnapshot(r.unit,"HELPFUL",40)end
    if why=="unit-changed"then if m then self.LabCount(m,"readyUnknown") end;return a,false end
    if snapshot then
        if m then self.LabCount(m,"readyNative");self.LabCount(m,"readyRows",#snapshot.records) end
        for _,row in ipairs(snapshot.records)do
            local buff={name=row.name,icon=row.icon,duration=row.duration or 0,expires=row.expirationTime or 0,caster=row.sourceUnit,id=row.spellId}
            a[row.name]=buff;if row.spellId then a[row.spellId]=buff end
        end
        return a,true
    end
    local last=0
    for i=1,40 do local name,_,icon,_,_,duration,expires,caster,_,_,id=UnitBuff(r.unit,i);if not name then break end
        if m then last=i end
        local buff={name=name,icon=icon,duration=duration or 0,expires=expires or 0,caster=caster,id=id};a[name]=buff;if id then a[id]=buff end
    end
    if m then self.LabCount(m,"readyRows",last) end
    return a,true
end
local spellCache={}
local function spell(id)
    local cached=spellCache[id];if not cached then local name,icon;if M.WrathSpellNameIcon then name,icon=M:WrathSpellNameIcon(id)else local n,_,i=GetSpellInfo(id);name,icon=n,i end;cached={name=name,icon=icon};spellCache[id]=cached end;return cached
end
local function findAura(a,ids)
    if not ids then return end
    for i=1,#ids do
        local id=ids[i]
        if a[id] then return a[id] end
        local name=spell(id).name
        if name and a[name] then return a[name] end
    end
end
function M:ReadyBuffCell(r,def,auras,visible,providers,passNames)
    if def.key=="mageMagic" then
        local wanted=self.magicPlan and not self.raidSetup and self.magicPlan[r.guid]
        if not wanted or not self.MagicStatus then return "na" end
        local state,buff=self:MagicStatus(r.guid,r,wanted.kind,GetTime(),auras,visible,passNames)
        if state=="low" or state=="conflict" then state="missing" end
        return state,buff
    end
    if def.tank and not self:IsAssignmentTank(r) then return "na" end
    local mana=r.class~="WARRIOR" and r.class~="ROGUE" and r.class~="DEATHKNIGHT"
    local spec=r.readySpec;if spec==nil then spec=r.spec or self:UtilitySpec(r)end
    local physical=r.class=="WARRIOR" or r.class=="ROGUE" or r.class=="DEATHKNIGHT" or r.class=="HUNTER" or spec=="FERAL" or spec=="ENH" or spec=="RET" or r.role=="TANK"
    if def.mana and not mana or def.physical and not physical then return "na" end
    if not visible then return "unknown" end
    local aura=findAura(auras,def.ids)
    if def.key=="flask" and not aura then local b,g=findAura(auras,def.battle),findAura(auras,def.guardian);if b or g then local first=b or g;aura={name=(b and b.name or "-").." + "..(g and g.name or "-"),icon=first.icon,second=b and g and g.icon,expires=b and g and math.min(b.expires,g.expires)or first.expires,caster=first.caster,partial=not(b and g)}end end
    if aura and aura.partial then return "missing",aura end
    if aura then return aura.expires>0 and aura.expires-GetTime()<300 and "expiring" or "present",aura end
    if def.classes and not providers[def.key] then return "unavailable" end
    if providers[def.key]=="unknown" then return "unknown" end
    return "missing"
end
function M:ReadyBuffHeaderTooltip(button,index)
    local def=definitions[index];local names=self.readyBuffProviderNames and self.readyBuffProviderNames[def.key]or {known={},unknown={}}
    local have,missing,unknown,total=0,0,0,0
    for _,r in ipairs(self.readyBuffMembers or {})do local c=r.readyStates and r.readyStates[index];local state=c and c.state or "unknown"
        if state~="na"then total=total+1;if state=="unknown"then unknown=unknown+1 elseif(state=="present"or state=="expiring")and not c.partial then have=have+1 else missing=missing+1 end end
    end
    GameTooltip:SetOwner(button,"ANCHOR_TOP");GameTooltip:SetText(spell(def.ids[1]).name or def.key)
    for _,id in ipairs(def.ids)do GameTooltip:AddLine(spell(id).name or tostring(id),1,1,1)end
    if def.battle then GameTooltip:AddLine(__m("Flask / Battle + Guardian Elixir"),.84,.71,.43)end
    GameTooltip:AddLine(def.classes and(__m("Providers: ")..(#names.known>0 and table.concat(names.known,", ")or "-")..(#names.unknown>0 and " | ?: "..table.concat(names.unknown,", ")or ""))or __m("Self provided"),.84,.71,.43,true)
    GameTooltip:AddLine(__m("Present: ")..have.."/"..total..__m(" | Missing: ")..missing..__m(" | Unknown: ")..unknown,1,1,1,true);GameTooltip:Show()
end
function M:CreateReadyBuffFrame()
    local f=CreateFrame("Frame","MRC_ReadyBuffs",UIParent);self.readyBuffFrame=f
    if f.SetTemplate then f:SetTemplate("Default",nil,true)else self:StyleFrame(f)end
    local E=ElvUI and ElvUI[1];local color=E and E.media and E.media.backdropcolor or {.06,.07,.08};if f.SetBackdropColor then f:SetBackdropColor(color[1],color[2],color[3],.97)end
    f:SetFrameStrata("DIALOG");f:Hide();f.rows={};f.headerBanks={};f.section=self:EditorSection(f,"Buff Watch",6,14,360,100)
    f.close=self:EditorButton(f,"X",0,0,18,function()M:CloseReadyBuffs()end,16);f.close:ClearAllPoints();f.close:SetPoint("TOPRIGHT",f,"TOPRIGHT",0,0)
    for bank=1,2 do local headers={};f.headerBanks[bank]=headers
        for i,def in ipairs(definitions)do local index=i;local b=CreateFrame("Frame",nil,f);b:EnableMouse(true);b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetAllPoints();b.icon:SetTexture(spell(def.ids[1]).icon);b.status=self:EditorLabel(b,"",0,0,14,9);b.status:ClearAllPoints();b.status:SetPoint("BOTTOMRIGHT");headers[i]=b
            b:SetScript("OnEnter",function()M:ReadyBuffHeaderTooltip(b,index)end);b:SetScript("OnLeave",function()GameTooltip:Hide()end)
        end
        headers.player=self:EditorLabel(f,"Player",12,25,100,11);headers.rule=self:EditorLine(f,12,40,350)
    end
    f.headers=f.headerBanks[1];return f
end
function M:LayoutReadyBuffs()
    local f=self.readyBuffFrame;local count=#(self.readyBuffMembers or {});local E=ElvUI and ElvUI[1];local font=E and E.db and E.db.general and E.db.general.fontSize or 12
    local icon=font>=14 and 18 or 16;local step=icon+2;local rowHeight=math.max(18,font+3);local banks=count>12 and self:RaidToolsSettings().watchColumns==2 and 2 or 1;local rows=math.max(1,math.ceil(count/banks));local bankWidth=132+(#definitions+1)*step+8
    local width=24+banks*bankWidth+(banks-1)*12;local height=55+rows*rowHeight
    f:SetSize(width,height);f.section:SetSize(width-12,height-20);f.layout={icon=icon,step=step,rowHeight=rowHeight,banks=banks,rows=rows,bankWidth=bankWidth}
    for bank,headers in ipairs(f.headerBanks)do local base=12+(bank-1)*(bankWidth+12)
        headers.player:ClearAllPoints();headers.player:SetPoint("TOPLEFT",f,"TOPLEFT",base,-25);self:Visible(headers.player,bank<=banks)
        headers.rule:ClearAllPoints();headers.rule:SetPoint("TOPLEFT",f,"TOPLEFT",base,-40);headers.rule:SetWidth(bankWidth);self:Visible(headers.rule,bank<=banks)
        for i,b in ipairs(headers)do b:SetSize(icon,icon);b:ClearAllPoints();b:SetPoint("TOPLEFT",f,"TOPLEFT",base+132+(i-1)*step+(i>2 and step or 0),-24);self:Visible(b,bank<=banks and (definitions[i].key~="mageMagic" or not self.raidSetup and self.magicPlan and next(self.magicPlan)~=nil))end
    end
    for i=count+1,#f.rows do f.rows[i]:Hide()end
    for i,row in ipairs(f.rows)do if i<=count then self:LayoutReadyBuffRow(row,i)end end
end
function M:LayoutReadyBuffRow(row,index)
    local f=self.readyBuffFrame;local d=f.layout;local bank=math.floor((index-1)/d.rows);local r=(index-1)%d.rows
    row:SetSize(d.bankWidth,d.rowHeight);row:ClearAllPoints();row:SetPoint("TOPLEFT",f,"TOPLEFT",12+bank*(d.bankWidth+12),-43-r*d.rowHeight);row.name:SetWidth(106)
    if row.rule then row.rule:ClearAllPoints();row.rule:SetPoint("TOPLEFT",row,"TOPLEFT",0,-d.rowHeight+1);row.rule:SetWidth(d.bankWidth)end
    for j,b in ipairs(row.cells)do b:SetSize(j==2 and d.icon*2+2 or d.icon,d.icon);b:ClearAllPoints();b:SetPoint("LEFT",row,"LEFT",132+(j-1)*d.step+(j>2 and d.step or 0),0);b.icon:SetSize(d.icon,d.icon);b.second:SetSize(d.icon,d.icon)end
end
function M:CreateReadyBuffRow(index)
    local f=self.readyBuffFrame;local row=CreateFrame("Frame",nil,f);f.rows[index]=row;row.cells={};row.name=self:EditorLabel(row,"",0,0,104,11);row.name:ClearAllPoints();row.name:SetPoint("LEFT",row,"LEFT",18,0);row.ready=self:EditorLabel(row,"",0,0,16,11);row.ready:ClearAllPoints();row.ready:SetPoint("LEFT",row,"LEFT",0,0);row.tint=row:CreateTexture(nil,"BACKGROUND");row.tint:SetAllPoints();row.tint:SetTexture("Interface\\Buttons\\WHITE8X8")
    row.rule=self:EditorLine(row,0,17,350)
    for j=1,#definitions do local b=CreateFrame("Frame",nil,row);b:EnableMouse(true);b.glow=b:CreateTexture(nil,"BACKGROUND");b.glow:SetAllPoints();b.glow:SetTexture("Interface\\Buttons\\WHITE8X8");b.glow:SetVertexColor(.84,.71,.43,.9);b.glow:Hide()
        b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetPoint("LEFT");b.second=b:CreateTexture(nil,"ARTWORK");b.second:SetPoint("RIGHT");b.second:Hide();b.icon:Hide();row.cells[j]=b
        b:SetScript("OnEnter",function()local r=b.member;local aura=b.aura;GameTooltip:SetOwner(b,"ANCHOR_RIGHT");GameTooltip:SetText((r and r.name or "?").."\n"..(aura and aura.name or spell(definitions[j].ids[1]).name or definitions[j].key))
            if b.magicWanted then GameTooltip:AddLine(b.magicWanted,1,.8,0) end;GameTooltip:AddLine(tostring(b.state)..(aura and aura.partial and __m(" | Elixir 1/2")or "")..(aura and aura.expires>0 and " | "..math.max(0,math.ceil(aura.expires-GetTime()))..__m("s")or ""),1,1,1,true);GameTooltip:Show()end)
        b:SetScript("OnLeave",function()GameTooltip:Hide()end)
    end
    self:LayoutReadyBuffRow(row,index);return row
end
function M:RenderReadyBuffRow(row,r,providers,passNames)
    local a,visible=self:ReadyBuffSnapshot(r);r.readyAt=nil;r.readyStates=r.readyStates or {};local uncertain=not visible;local now=GetTime()
    -- Each aura has two aliases. Only its numeric alias contributes deadlines.
    for key,aura in pairs(a) do
        if type(key)=="number" and aura.expires>now then
            -- Only the earliest future transition can wake this row.
            local at=aura.expires-300
            if at<=now then at=aura.expires end
            if not r.readyAt or at<r.readyAt then r.readyAt=at end
        end
    end
    for i,def in ipairs(definitions)do local b=row.cells[i];local state,aura=self:ReadyBuffCell(r,def,a,visible,providers,passNames);local cell=r.readyStates[i]or {};r.readyStates[i]=cell;cell.state=state;cell.partial=aura and aura.partial;b.state=state;b.aura=aura;b.member=r
        if def.key=="mageMagic" then
            local wanted=self.magicPlan and self.magicPlan[r.guid]
            self:Visible(b,state~="na")
            if wanted and state~="na" then
                local id=wanted.kind=="A" and 43017 or wanted.kind=="D" and 43015
                b.magicWanted=id and spell(id).name or self:Text("Neither","Egyik sem")
                if not b.mark then b.mark=self:EditorLabel(b,"",0,0,16,10);b.mark:ClearAllPoints();b.mark:SetPoint("CENTER") end
                b.mark:SetText(state=="present" and "|cff55ff55+|r" or state=="unknown" and "?" or "|cffff5555!|r")
                if not aura and id then aura=spell(id) end
            end
        end
        if state=="unknown"then uncertain=true end
        local icon=aura and aura.icon;local second=aura and aura.second
        if b.texture~=icon then b.texture=icon;b.icon:SetTexture(icon);self:Visible(b.icon,icon~=nil)end
        if b.secondTexture~=second then b.secondTexture=second;b.second:SetTexture(second);self:Visible(b.second,second~=nil)end
        self:Visible(b.glow,state=="expiring")
    end
    local response=self.readyResponses and (self.readyResponses[r.guid]or "?")or "";row.ready:SetText(response);row.ready:SetTextColor(unpack(response=="+"and {.35,.85,.45}or response=="!"and {1,.25,.25}or {.9,.75,.35}));local value=r.name..(uncertain and " ?"or "");if row.label~=value then row.label=value;row.name:SetText(value)end
    local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[r.class];if c and row.class~=r.class then row.class=r.class;self:StyleFont(row.name,11,{.92,.92,.92});row.tint:SetVertexColor(c.r,c.g,c.b,.22)end;row:Show()
end
function M:ReadyBuffHeaders()
    local f=self.readyBuffFrame;if not f then return end
    for _,headers in ipairs(f.headerBanks)do for i,def in ipairs(definitions)do local b=headers[i];local state=self.readyBuffProviders and self.readyBuffProviders[def.key];local absent=def.classes and not state or false
        if b.providerState~=tostring(state)then b.providerState=tostring(state);b.icon:SetDesaturated(absent);b.icon:SetVertexColor(absent and .4 or 1,absent and .4 or 1,absent and .4 or 1);b.status:SetText(state=="unknown"and "?"or "")end
    end end
end
-- First open is a complete snapshot, like the original ready-check table.
-- Later aura changes stay dirty-unit bounded; hidden panels do no polling.
function M:PrimeReadyBuffs()
    local f=self.readyBuffFrame;if not f or not f:IsShown()then return end
    self.readyBuffRosterDirty=true;self.readyBuffAt=0;self:ReadyBuffTick(GetTime(),true)
end
function M:ReadyBuffTick(now,initial)
    local f=self.readyBuffFrame;if not self.db.enabled or not f or not f:IsShown()or now<(self.readyBuffAt or 0)then return end;self.readyBuffAt=now+.2
    local m=self.LabMeter and self.LabMeter();local t
    if m then t=self.LabStart(m,"ready");self.LabCount(m,"readyPanel") end
    if self.readyBuffRosterDirty then
        self.readyBuffRosterDirty=nil;local old={};for _,r in ipairs(self.readyBuffMembers or {})do old[r.guid]=r end
        local members,providers,names={}, {}, {};self.readyBuffDirty=self.readyBuffDirty or {}
        for _,def in ipairs(definitions)do names[def.key]={known={},unknown={}}end
        for guid,r in pairs(self:SetupData())do
            local spec=r.spec or self:UtilitySpec(r);local p=old[guid];local changed=not p or p.name~=r.name or p.unit~=r.unit or p.class~=r.class or p.spec~=spec or p.online~=r.online or p.role~=r.role
            p=p or {};p.guid=guid;p.name=r.name;p.class=r.class;p.unit=r.unit;p.online=r.online;p.role=r.role;p.mainTank=r.mainTank;p.subgroup=r.subgroup;p.spec=spec;p.readySpec=spec or false;members[#members+1]=p
            if changed then self.readyBuffDirty[p.unit or guid]=true end
            for _,def in ipairs(definitions)do if def.classes and def.classes[p.class]and p.online~=false then
                if not def.talent or spec==def.talent then providers[def.key]=true;names[def.key].known[#names[def.key].known+1]=p.name
                elseif not spec then if not providers[def.key]then providers[def.key]="unknown"end;names[def.key].unknown[#names[def.key].unknown+1]=p.name end
            end end
        end
        table.sort(members,function(a,b)if(a.subgroup or 1)~=(b.subgroup or 1)then return(a.subgroup or 1)<(b.subgroup or 1)end;return a.name<b.name end)
        self.readyBuffMembers=members;self.readyBuffProviders=providers;self.readyBuffProviderNames=names;self:LayoutReadyBuffs();self:ReadyBuffHeaders()
    end
    local processed=0
    local passNames
    for i,r in ipairs(self.readyBuffMembers or {})do local key=r.unit or r.guid
        if r.readyAt and now>=r.readyAt then self.readyBuffDirty[key]=true;r.readyAt=nil end
        if initial or not f.rows[i]or f.rows[i].cells[1].member~=r then self.readyBuffDirty[key]=true end
        if self.readyBuffDirty and self.readyBuffDirty[key]and processed<(initial and 40 or 4) then self.readyBuffDirty[key]=nil;processed=processed+1;local row=f.rows[i]or self:CreateReadyBuffRow(i);if self.magicPlan and not passNames then passNames={} end
            self:RenderReadyBuffRow(row,r,self.readyBuffProviders,passNames)
        elseif f.rows[i]and f.rows[i].cells[1].member~=r then self.readyBuffDirty[key]=true end
    end
    if m then self.LabFinish(m,"ready",t) end
end
