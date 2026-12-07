local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
-- Original 3.3.5 instance capacities. Never changes game difficulty.
M.premadeCapacities={ICC={10,25},RS={10,25},NAXX={10,25},OS={10,25},EOE={10,25},ULDUAR={10,25},TOC={10,25},ONY={10,25},VOA={10,25},
 ["DBM-AQ20"]={20},["DBM-AQ40"]={40},["DBM-MC"]={40},["DBM-BWL"]={40},["DBM-ZG"]={20},["DBM-Karazhan"]={10},["DBM-ZulAman"]={10},
 ["DBM-BlackTemple"]={25},["DBM-Gruul"]={25},["DBM-Hyjal"]={25},["DBM-Magtheridon"]={25},["DBM-Serpentshrine"]={25},["DBM-Sunwell"]={25},["DBM-TheEye"]={25}}
function M:PremadeSizes(raid)return self.premadeCapacities[raid]or {}end
function M:ValidPremadeSize(raid,size)for _,n in ipairs(self:PremadeSizes(raid))do if size==n then return true end end;return false end
function M:PremadeDefaults()
    local d=self:ManagementSettings();d.defaults=d.defaults or {raid="ICC",size=25,tanks=2,healers=5};return d.templates and d.templates[d.defaultTemplate]or d.defaults
end
function M:SetPremadeCapacity(raid,size)
    local p=self:PremadeDraft();if not self:ValidPremadeSize(raid,size)then return false,"Invalid instance capacity"end
    if #p.slots>size then return false,#p.slots..self:Text(" participants do not fit "," résztvevő nem fér ")..size..self:Text(" places"," helyre")end
    for i,s in ipairs(p.slots)do if(s.group or math.ceil(i/5))>math.ceil(size/5)then return false,self:Text("Move members into the remaining groups first.","Előbb helyezd át a tagokat a megmaradó csoportokba.")end end
    if p.raid~=raid or p.size~=size then p.templateId=nil end
    if not self:ValidPremadeTemplateMode(raid,p.difficulty,p.strategy)then p.difficulty="N";p.strategy="regular"end
    p.raid,p.size=raid,size;self:PremadeEdited();return true
end
function M:PremadeFreeGroup(plan)
    local counts={};for i,s in ipairs(plan.slots)do local group=s.group or math.ceil(i/5);counts[group]=(counts[group]or 0)+1 end
    for group=1,math.ceil(plan.size/5)do if(counts[group]or 0)<5 then return group end end
end
function M:SetPremadeGroup(id,group,swapID)
    local p=self:PremadeDraft();local s=self:PremadeSlot(id);if not s or type(group)~="number"or group%1~=0 or group<1 or group>math.ceil(p.size/5)then return false end
    local count=0;for i,other in ipairs(p.slots)do if other~=s and(other.group or math.ceil(i/5))==group then count=count+1 end end
    local other=swapID and self:PremadeSlot(swapID)
    if swapID and(not other or other==s or(other.group or 1)~=group)then return false,"Invalid group swap"end
    if count>=5 and not other then return false,self:Text("Group is full (5).","A csoport tele van (5).")end
    self:EnsurePremadePlaces(p)
    if other then return self:MovePremadePlace(id,other.position)end
    if s.group==group then return true end
    local used={};for _,slot in ipairs(p.slots)do used[slot.position]=true end
    for position=(group-1)*5+1,group*5 do if not used[position]then return self:MovePremadePlace(id,position)end end
    return false
end
function M:PremadeRaidChoices()
    local out={};for id in pairs(self.premadeCapacities)do local r=self.navigationRaids[id];if r then out[#out+1]={value=id,text=r.name}end end
    table.sort(out,function(a,b)return a.text<b.text end);return out
end
function M:PremadeConfigOptions()return self:PremadeTemplateOptions()end
local function slotFor(p,key)
    local group=M:PremadeGroup(key)
    for _,s in ipairs(p.slots)do if group and M:SamePremadeMain(s,group)or s.mainKey==key then return s end end
end
function M:SelectPremadeBuild(mainKey,charKey,build)
    local g=self:PremadeGroup(mainKey);local chosen
    if g then for _,c in ipairs(g.characters)do if c.key==charKey then chosen=c;break end end end
    if not chosen or(build~=1 and build~=2)then return false,"Choose a character owned by this MAIN"end
    local p=self:PremadeDraft();local s=slotFor(p,g.key);local added=not s
    if self:PremadeCharacterUsed(chosen,s)then return false,"Character already selected"end
    if not s then local ok,why=self:AddPremadeMain(g.key,charKey);if not ok then return false,why end;s=slotFor(p,g.key)
    elseif s.characterKey~=charKey then local ok,why=self:SetPremadeCharacter(s.id,charKey);if not ok then return false,why end end
    if added or not s.roleManual then local role=self:PremadeBuildRole(chosen,build);if role and self:PremadeRoleAllowed(s.class,role)then s.role=role end end
    if not self:PremadeBuildRoleAllowed(chosen,build,s.role)then s.role=self:PremadeBuildRole(chosen,build)or "DPS";s.roleManual=nil end
    if s.role~="TANK"then s.mainTank=false end
    if s.build~=build then s.plannedSpec=nil;s.specManual=nil end
    s.build=build;self.premadeSelected=s.id;self:PremadeEdited();return true
end
function M:SelectPremadeMain(key)
    local f=self.premadeFrame;local g=self:PremadeGroup(key);if not f or not g then return end
    f.characters.slider:SetValue(0);f.characters:SetVerticalScroll(0)
    f.mainKey=g.key;local s=slotFor(self:PremadeDraft(),g.key);self.premadeSelected=s and s.id
    f.pending={mainKey=g.key,characterKey=s and s.characterKey,build=s and s.build or 1,role=s and not s.roleUncertain and s.role or nil,plannedSpec=s and s.plannedSpec,roleManual=s and s.roleManual,roleUncertain=s and s.roleUncertain,assist=s and s.assist or false,mainTank=s and s.mainTank,leader=s and s.leader,lootMaster=s and s.lootMaster}
    self:RefreshPremadeEditor()
end
function M:ApplyPremadeSelection()
    local f=self.premadeFrame;local pending=f and f.pending and self:Copy(f.pending)
    if not pending or not pending.characterKey then return false,"Choose a character and build first"end
    local c=self.premadeCharacters and self.premadeCharacters[pending.characterKey];local choice,role=self:PremadeSpecChoice(c and c.class,pending.plannedSpec)
    if not choice then self.managementStatus=self:Text("Choose the specialization to bring.","Válaszd ki a hozott specializációt.");self:RefreshPremadeEditor();return false,self.managementStatus end
    local ok,why=self:SelectPremadeBuild(pending.mainKey,pending.characterKey,pending.build);if not ok then self.managementStatus=why;self:RefreshPremadeEditor();return false,why end
    local s=self:PremadeSlot(self.premadeSelected)
    s.plannedSpec=choice.id;s.specManual=true;s.role=role;s.roleManual=true;s.roleUncertain=nil;if role~="TANK"then s.mainTank=false end
    for _,key in ipairs({"mainTank","assist","leader","lootMaster"})do if pending[key]~=nil then self:SetPremadeFlag(s.id,key,pending[key])end end;self:PremadeEdited();return true
end
function M:EditPremadePendingSpec(spec)
    local f=self.premadeFrame;local v=f and f.pending;local c=v and self.premadeCharacters and self.premadeCharacters[v.characterKey]
    local choice,role=self:PremadeSpecChoice(c and c.class,spec);if not v or not choice then return false end
    v.plannedSpec=spec;v.role=role;v.roleManual=true;v.roleUncertain=nil;if role~="TANK"then v.mainTank=false end
    local s=self:PremadeSlot(self.premadeSelected)
    if s and s.characterKey==v.characterKey and s.build==v.build then return self:SetPremadeSpec(s.id,spec)end
    self:RefreshPremadeEditor();return true
end
function M:EditPremadePendingFlag(key)
    local f=self.premadeFrame;local v=f and f.pending;if not v or not v.characterKey then return false end
    local c=self.premadeCharacters[v.characterKey];local value=not v[key]
    if key=="mainTank"and value then if v.role~="TANK"then return false end end
    if key=="assist"and v.leader then return false end
    local s=self:PremadeSlot(self.premadeSelected)
    if s and s.characterKey==v.characterKey and s.build==v.build then return self:SetPremadeFlag(s.id,key,value)end
    v[key]=value;if key=="leader"and value then v.assist=false end;self:RefreshPremadeEditor();return true
end
function M:RefreshPremadeEditor()
    local f=self.premadeFrame;if not f or not f:IsShown()then return end
    local p=self:PremadeDraft();if self:RefreshPremadeRoles(p)then self.premadeDraftDirty=true end;local raid=self.navigationRaids[p.raid]
    f.raidSummary:SetText((raid and raid.name or p.raid).." | "..p.size..self:Text(" players"," fő").." "..self:PremadeTemplateModeText(p).." | "..(p.tanks or 0)..__m(" Tank / ")..(p.healers or 0)..__m(" Healer"))
    if f.templatePicker then
        local list,order=self:PremadeTemplateChoices();local selected=self:PremadeSelectedTemplate();local template=self:PremadeTemplates()[selected]
        f.templatePicker:SetList(list,order);f.templatePicker:SetValue(selected)
        if not list[selected]then f.templatePicker:SetText(self:Text("Choose template...","Template választása..."))end
        if self:ValidPremadeTemplate(template)then
            f.applyTemplate:Enable();f.templateSummary:SetText(template.size.." | "..template.tanks..__m(" Tank / ")..template.healers..__m(" Healer / ")..(template.size-template.tanks-template.healers)..__m(" DPS"))
            self:EditorTip(f.templatePicker.frame,template.name.."\n"..self:Text("Selection applies raid, capacity and role targets. Existing raid places are retained.","A választás átveszi a raidet, létszámot és szerepcélokat. A meglévő raidhelyek megmaradnak."))
        else f.applyTemplate:Disable();f.templateSummary:SetText(self:Text("Plan values are retained.","A terv értékei megmaradtak."))end
    end
    if not f.name:HasFocus()then f.name:SetText(p.name)end
    for key,b in pairs(f.filters)do self:EditorSelectedRow(b,key==(f.role or "ALL"))end
    local matches=self:PremadeSearchGroups(f.query,f.role)
    self:EditorRows(f.mains,matches,function(b,g)
        if not b.main then b:SetText("");b.main=M:EditorLabel(b,"",6,3,126);b.detail=M:EditorLabel(b,"",6,22,155,10);b.flag=M:EditorLabel(b,"",125,3,60,10)end
        b.main:SetText(M:PremadeColoredName(g.mainName,g.class or g.characters[1]and g.characters[1].class));b.detail:SetText(#g.characters..M:Text(" characters"," karakter")..(g.unresolved and " [?]"or ""));b.flag:SetText(slotFor(p,g.key)and M:Text("In raid","Raidben")or "")
        M:EditorSelectedRow(b,f.mainKey==g.key);b:SetScript("OnClick",function()M:SelectPremadeMain(g.key)end);M:EditorTip(b,g.mainName)
    end)
    f.mainState:SetText(#self:GRMPremadeCandidates()==0 and(self.premadeCandidateError or __m("GRM: nincs elérhető MAIN"))or(#matches==0 and self:Text("No matches","Nincs találat")or #matches..__m(" MAIN")))
    local g=self:PremadeGroup(f.mainKey);local s=g and slotFor(p,g.key);local pending=f.pending or {}
    f.mainTitle:SetText(__m("MAIN: ")..(g and self:PremadeColoredName(g.mainName,g.class or g.characters[1]and g.characters[1].class)or "-"));f.inRaid:SetText(s and M:Text("In raid: ","Raidben: ")..s.characterName or M:Text("Choose a MAIN, then a character.","Válassz MAIN-t, majd karaktert."))
    self:EditorRows(f.characters,self:PremadeViewCharacters(g,f.role,f.query),function(row,c)
        row:SetText("");if not row.heading then
            row.heading=M:EditorLabel(row,"",0,2,180);row.class=M:EditorLabel(row,"",0,19,180,10);row.online=M:EditorLabel(row,"",205,2,76,10);row.builds={}
            for n=1,2 do local b=M:EditorListRow(row,0,38+(n-1)*44,280,42);b.spec=M:EditorLabel(b,"",6,3,160);b.build=M:EditorLabel(b,"",6,22,170,10);b.gs=M:EditorLabel(b,"",190,14,48);b.gls=M:EditorLabel(b,"",241,14,48);row.builds[n]=b end
        end
        row.heading:SetText(M:PremadeColoredName(c.name,c.class));row.class:SetText(M:PremadeColoredName(M:PremadeClassName(c.class),c.class));row.online:SetText(c.online and __m("|cff86ce9bOnline|r")or __m("Offline"))
        for n,b in ipairs(row.builds)do local build=n;local spec=c.specs[n];local metric=c.metrics[n]
            b.spec:SetText(M:PremadeDisplaySpec(c.class,spec));local role=M:PremadeBuildRole(c,n);b.build:SetText(__m("Build ")..n.." | "..(role or __m("Role ?")));b.gs:SetText(tostring(c.scores[n]or "?"));b.gls:SetText(M:PremadeMetricDisplay(metric))
            M:EditorSelectedRow(b,pending.characterKey==c.key and pending.build==n)
            M:EditorTip(b,function()return M:PremadeMetricText({mainName=g.mainName,characterName=c.name,characterKey=c.key,build=build})end)
            b:SetScript("OnClick",function()pending.mainKey=g.key;pending.characterKey=c.key;pending.build=build;pending.plannedSpec=M:PremadeDefaultSpec(c,build);local choice,role=M:PremadeSpecChoice(c.class,pending.plannedSpec);pending.role=role;pending.roleManual=nil;pending.roleUncertain=nil;if pending.role~="TANK"then pending.mainTank=false end;f.pending=pending;M:RefreshPremadeEditor()end)
        end
    end)
    local c=pending.characterKey and self.premadeCharacters and self.premadeCharacters[pending.characterKey]
    if s and s.characterKey==pending.characterKey and s.build==pending.build then pending.role=not s.roleUncertain and s.role or nil;pending.plannedSpec=s.plannedSpec;pending.roleManual=s.roleManual;pending.roleUncertain=s.roleUncertain;for _,k in ipairs({"mainTank","assist","leader","lootMaster"})do pending[k]=s[k]end end
    local choices=self:PremadeSpecChoices(c and c.class)
    for i,b in ipairs(f.specs)do local choice=choices[i];self:Visible(b,choice~=nil)
        if choice then b.value=choice.id;b:SetText(choice.text);b:Enable();self:EditorSelectedRow(b,pending.plannedSpec==choice.id);local _,role=self:PremadeSpecChoice(c.class,choice.id);self:EditorTip(b,choice.text.." | "..(role or "?"))end
    end
    f.specState:SetText(pending.role and(self:Text("Role: ","Szerep: ")..pending.role)or self:Text("Choose a specialization.","Válassz specializációt."))
    self:Visible(f.moveGroup,s~=nil)
    for key,b in pairs(f.flags)do self:EditorSelectedRow(b,pending[key]);local allowed=c and(key~="mainTank"or pending.role=="TANK")and(key~="assist"or not pending.leader);if allowed then b:Enable()else b:Disable()end end
    f.apply:SetText(s and self:Text("Replace brought character","Hozott karakter cseréje")or self:Text("Add brought character","Hozott karakter felvétele"));if c and pending.plannedSpec then f.apply:Enable()else f.apply:Disable()end
    self:EnsurePremadePlaces(p)
    local grouped={};local groupCounts={};local counts=self:PremadeCounts(p);for _,slot in ipairs(p.slots)do local n=slot.group;grouped[n]=grouped[n]or {};grouped[n][(slot.position-1)%5+1]=slot;groupCounts[n]=(groupCounts[n]or 0)+1 end
    f.summary:SetText(#p.slots.." / "..p.size..__m(" MAIN   Tank: ")..counts.TANK.."/"..(p.tanks or "?")..__m(" - Healer: ")..counts.HEAL.."/"..(p.healers or "?")..__m(" - DPS: ")..counts.DPS..__m("\nMelee DPS: ")..counts.MELEE..__m("   Ranged DPS: ")..counts.RANGED..(counts.ROLE_UNKNOWN>0 and __m("   Role ?: ")..counts.ROLE_UNKNOWN or "")..(counts.UNKNOWN>0 and __m("   DPS ?: ")..counts.UNKNOWN or ""))
    local groups=math.ceil(p.size/5);local rh=f.groupHeight
    for n=1,8 do local card=f.groupCards[n];if n<=groups then
        card:Show();card.title:SetText(__m("Group ")..n);card.count:SetText((groupCounts[n]or 0).."/5")
        for j,row in ipairs(card.rows)do local slot=grouped[n]and grouped[n][j];row.slot=slot;row.name:SetText(slot and((slot.leader and __m("|cffd7b56dRL|r ")or "")..(slot.lootMaster and __m("|cffd7b56dLM|r ")or "")..M:PremadeColoredName(slot.characterName,slot.class))or((n-1)*5+j)..self:Text(". empty place",". szabad hely"));row.role:SetText(slot and(slot.roleUncertain and "?"or({TANK="T",HEAL="H",DPS="D"})[slot.role])or "");self:EditorSelectedRow(row,slot and slot.id==self.premadeSelected)
            row.spec:SetText(slot and M:PremadeShortSpec(slot)or "");row.name:SetWidth(slot and 92 or 135)
            for _,b in ipairs({row.assist,row.remove})do self:Visible(b,slot~=nil)end;self:Visible(row.mt,slot and slot.role=="TANK")
            if slot then self:EditorSelectedRow(row.assist,slot.assist);self:EditorSelectedRow(row.mt,slot.mainTank);M:EditorTip(row,function()local choice=M:PremadeSpecChoice(slot.class,slot.plannedSpec);return M:PremadeMetricText(slot).."\nRaid spec: "..(choice and choice.text or M:PremadeDisplaySpec(slot.class,M:PremadePlannedSpec(slot))).."\nGroup "..n.."\n"..M:PremadeFlagText(slot) end)end
        end
    else card:Hide()end end
    local height=math.ceil(groups/2)*rh;f.roster.content:SetHeight(math.max(height,f.roster:GetHeight()));f.roster.maximum=math.max(0,height-f.roster:GetHeight());f.roster.slider:SetMinMaxValues(0,f.roster.maximum);self:Visible(f.roster.slider,f.roster.maximum>0)
    f.status:SetText((self.premadeDraftDirty and "* "or "")..(self.managementStatus or self:Text("Save never starts invitations.","A mentés nem indít meghívást.")))
end
function M:OpenPremadeEditor()
    if InCombatLockdown()then self.pendingManagementPage="premade";return false end
    self:AttachPremadeGRM();self:GRMPremadeCandidates();local f=self.premadeFrame
    if not f then
        f=self:CreateReadOnlyWindow("MRC_PremadeEditor","Premade / Raid planner",1090,716);self.premadeFrame=f;f:SetPoint("CENTER",UIParent,"CENTER",0,0);self:EditorWindowStyle(f,"Premade / Raid planner")
        self:EditorLabel(f,self:Text("Plan name","Terv neve"),12,43,560,10);f.name=self:RuntimeInput(f,570,26);f.name:SetPoint("TOPLEFT",f,"TOPLEFT",12,-60);f.name:SetScript("OnTextChanged",function(e,user)if user then M:PremadeDraft().name=e:GetText();M:PremadeEdited()end end)
        f.raidSummary=self:EditorLabel(f,"",596,63,390,11)
        self:EditorButton(f,"EC",1000,60,78,function()M:OpenOptions("premade")end)
        f.templatePicker=self:EditorDropdown(f,368,94,210,function(id)M:SelectPremadeTemplate(id)end);f.templateAppliesOnSelect=true
        f.applyTemplate=self:EditorButton(f,self:Text("Reapply","Újraalkalmazás"),586,94,102,function()M:SelectPremadeTemplate(M:PremadeSelectedTemplate())end)
        f.templateSummary=self:EditorLabel(f,"",700,99,370,11)
        f.library=self:EditorButton(f,self:Text("Saved plans","Mentett tervek"),12,94,115,function()local list={};for id,p in pairs(M:ManagementSettings().premades)do list[#list+1]={value=id,text=p.name.." | "..p.size}end;table.sort(list,function(a,b)return a.text<b.text end);M:EditorChoice(f.library,"Premade",list,function(id)M:EditorGuard(f.library,M.premadeDraftDirty,function()return M:SavePremade()end,function()M:LoadPremade(id);f.mainKey=nil;f.pending=nil;M:RefreshPremadeEditor()end)end)end)
        self:EditorButton(f,self:Text("New","Új"),133,94,55,function()M:EditorGuard(f.library,M.premadeDraftDirty,function()return M:SavePremade()end,function()M:NewPremadePlan();f.pending=nil;M:RefreshPremadeEditor()end)end)
        self:EditorButton(f,self:Text("Copy","Másolat"),194,94,76,function()local p=M:Copy(M:PremadeDraft());M:NewPremadePlan();p.id=M.premadeDraft.id;p.name=p.name.." copy";M.premadeDraft=p;M:PremadeEdited()end)
        self:EditorButton(f,self:Text("Delete","Törlés"),276,94,76,function()local id=M:PremadeDraft().id;M:EditorChoice(f.library,"Premade: törlés?",{{text="Törlés",value=true},{text="Mégse",value=false}},function(v)if v then M:ManagementSettings().premades[id]=nil;M:NewPremadePlan();M:RefreshPremadeEditor()end end)end)
        self:EditorSection(f,self:Text("Find MAIN","MAIN keresése"),10,140,212,522);self:EditorSection(f,self:Text("Brought character","Hozott karakter"),232,140,316,522);self:EditorSection(f,self:Text("Planned raid","Tervezett raid"),558,140,520,522)
        self:EditorLabel(f,"MAIN / alt / class / spec",20,155,190,10);f.search=self:RuntimeInput(f,190,26);f.search:SetPoint("TOPLEFT",f,"TOPLEFT",20,-173);self:EditorTip(f.search,self:Text('Name, class or spec. Example: class:priest spec:disc. Quoted: class:"Death Knight". Terms match one character/build; matching alts appear first.','Név, class vagy spec. Példa: class:priest spec:disc. Idézőjel: class:"Death Knight". Egy karakter/build adatai egyeznek; a találó altok elöl jelennek meg.'));f.search:SetScript("OnTextChanged",function(e,user)if user then f.query=e:GetText();M:RefreshPremadeEditor()end end)
        f.filters={};for i,role in ipairs({"ALL","TANK","HEAL","DPS"})do local v=role;local b=self:EditorListRow(f,20+(i-1)*48,207,44,23);f.filters[role]=b;b:SetText(role=="ALL"and M:Text("All","Mind")or role);b:SetScript("OnClick",function()f.role=v;M:RefreshPremadeEditor()end)end
        f.mains=self:EditorScroll(f,20,237,194,400,43);f.mains.plain=true;f.mainState=self:EditorLabel(f,"",20,640,190,10)
        f.mainTitle=self:EditorLabel(f,"MAIN: -",242,158,296);f.inRaid=self:EditorLabel(f,"",242,181,296,10);self:EditorLabel(f,"Character / spec / build",242,203,184,10);self:EditorLabel(f,"GS",434,203,46,10);self:EditorLabel(f,"GLS",486,203,46,10)
        f.characters=self:EditorScroll(f,242,226,298,245,128);f.characters.plain=true;self:EditorLabel(f,self:Text("Specialization to bring","Hozott specializáció"),242,485,296,10)
        f.specs={};for i=1,6 do local b=self:EditorListRow(f,242+((i-1)%3)*100,506+math.floor((i-1)/3)*29,94,26);f.specs[i]=b;b:SetScript("OnClick",function()M:EditPremadePendingSpec(b.value)end)end
        f.specState=self:EditorLabel(f,"",242,566,296,10)
        f.flags={};for i,item in ipairs({{"mainTank","MT"},{"assist","Assist"},{"leader","RL"},{"lootMaster","LM"}})do local key=item[1];local b=self:EditorListRow(f,242+(i-1)*74,586,68,24);b:SetText(item[2]);b:SetScript("OnClick",function()M:EditPremadePendingFlag(key)end);f.flags[key]=b
            self:EditorTip(b,key=="leader"and self:Text("One RL. Handover after all planned characters join and groups/Assist/LM are applied.","Egy RL. Átadás az inv végén, az összes hozott karakter és csoport/Assist/LM beállítása után.")or key=="lootMaster"and self:Text("One Loot Master. Applied only by the active invitation session.","Egy Loot Master. Csak az aktív meghívási munkamenet alkalmazza.")or self:Text("Existing participant: changes immediately in this plan. New character: Add first.","Felvett tagnál azonnal módosítja a tervet. Új karakternél előbb Felvétel."))
        end;f.assist=f.flags.assist
        f.moveGroup=self:EditorButton(f,"Group",242,620,96,function()M:ChoosePremadeGroup(f.moveGroup,M.premadeSelected)end)
        f.apply=self:EditorButton(f,"",346,620,192,function()M:ApplyPremadeSelection()end);self:EditorTip(f.apply,"Egy MAIN = egy raidhely. A karakter/build kiválasztása még nem módosítja a névsort.")
        f.summary=self:EditorLabel(f,"",568,154,500);f.summary:SetHeight(32);f.roster=self:EditorScroll(f,568,199,500,450,26);f.groupCards={};f.groupHeight=150
        for n=1,8 do local group=n;local card=CreateFrame("Frame",nil,f.roster.content);card:SetPoint("TOPLEFT",f.roster.content,"TOPLEFT",((n-1)%2)*242,-math.floor((n-1)/2)*f.groupHeight);card:SetSize(236,146);card.title=self:EditorLabel(card,"Group "..n,0,0,130,10);card.count=self:EditorLabel(card,"",202,0,32,10);self:EditorLine(card,0,18,236);card.rows={};f.groupCards[n]=card
            for j=1,5 do local row=self:EditorListRow(card,0,21+(j-1)*24,236,23);row:SetText("");row.role=self:EditorLabel(row,"",0,6,16,10);row.name=self:EditorLabel(row,"",19,5,92,11);row.name:SetWordWrap(false);row.spec=self:EditorLabel(row,"",114,6,44,10);row.spec:SetWordWrap(false);self:StyleFont(row.spec,10,{118/255,184/255,231/255});row.assist=self:EditorListRow(row,161,1,22,21);row.assist:SetText("A");row.mt=self:EditorListRow(row,185,1,27,21);row.mt:SetText("MT");row.remove=self:EditorListRow(row,214,1,21,21);row.remove:SetText("X");card.rows[j]=row
                row.position=(n-1)*5+j;row:RegisterForDrag("LeftButton")
                row:SetScript("OnDragStart",function()if row.slot then f.dragSlot=row.slot.id;f.dragMoved=GetTime()+.25;M:ShowPremadeDrag(row.slot) end end)
                row:SetScript("OnDragStop",function()if f.dragSlot then for _,card in ipairs(f.groupCards)do for _,target in ipairs(card.rows)do if target:IsShown()and MouseIsOver and MouseIsOver(target)then M:MovePremadePlace(f.dragSlot,target.position);break end end end;f.dragSlot=nil;if f.dragGhost then f.dragGhost:Hide()end end end)
                row:SetScript("OnMouseUp",function()if f.dragSlot then local id=f.dragSlot;f.dragSlot=nil;if f.dragGhost then f.dragGhost:Hide()end;M:MovePremadePlace(id,row.position)end end)
                row:SetScript("OnClick",function()if f.dragMoved and GetTime()<f.dragMoved then f.dragMoved=nil;return end;f.dragMoved=nil;if row.slot then M:SelectPremadeMain(row.slot.mainKey);M.premadeSelected=row.slot.id;M:RefreshPremadeEditor()elseif M.premadeSelected then M:MovePremadePlace(M.premadeSelected,row.position)end end);row:RegisterForClicks("LeftButtonUp")
                row.assist:SetScript("OnClick",function()if row.slot then M:SetPremadeFlag(row.slot.id,"assist",not row.slot.assist)end end)
                row.mt:SetScript("OnClick",function()if row.slot then M:SetPremadeFlag(row.slot.id,"mainTank",not row.slot.mainTank) end end)
                row.remove:SetScript("OnClick",function()if row.slot then for k,s in ipairs(M:PremadeDraft().slots)do if s.id==row.slot.id then table.remove(M:PremadeDraft().slots,k);break end end;M:PremadeEdited()end end)
            end
        end
        f.placeHint=self:EditorLabel(f,self:Text("Drag to move / swap places. Empty place: move selected member.","Húzás: helyezés/csere. Üres hely: kijelölt tag áthelyezése."),568,651,500,10)
        self:EditorLine(f,10,676,1068);f.status=self:EditorLabel(f,"",12,692,580,11)
        self:EditorButton(f,"Groups",605,686,82,function()M:OpenPremadeGroups()end)
        self:EditorButton(f,"Composition",696,686,110,function()M:ShowPremadeComposition()end);self:EditorButton(f,self:Text("Save","Mentés"),814,686,76,function()M:SavePremade();M:RefreshPremadeEditor()end);self:EditorButton(f,self:Text("Prepare invitations","Meghívás előkészítése"),898,686,180,function()if M.premadeDraftDirty then M.managementStatus="Save first";M:RefreshPremadeEditor()else M:OpenInvitePanel()end end)
        self:RegisterPanelPosition(f,"management")
    end
    self:ShowToolWindow(f);self:RefreshPremadeEditor();return true
end

function M:PremadeJoinText(state)
    local labels={GROUP_CONFIRMED={"Group confirmed","Group visszaigazolva"},GROUP_PENDING={"Setting Group...","Group beállítása..."},GROUP_FULL={"Target Group full","A cél-Group megtelt"},
        GROUP_UNCONFIRMED={"Group not confirmed","Group nem igazolt"},GROUP_CHANGED={"Group changed manually","A Group kézzel megváltozott"},JOINED={"Joined; checking Group","Csatlakozott; Group ellenőrzése"},
        QUEUED={"Invitation queued","Meghívási sorban"},OFFLINE={"Offline","Offline"},UNKNOWN={"Online state unknown","Online állapot ismeretlen"}}
    local label=labels[state];return label and self:Text(label[1],label[2])or self:Text("Planned","Tervezett")
end
function M:RefreshPremadeGroups()
    local f=self.premadeGroupsFrame;if not f or not f:IsShown()then return end
    local session=self.premadeSession;local p=session and session.plan or self:PremadeDraft()
    local groups=math.ceil(p.size/5);local columns=groups<=5 and groups or 4;local width=(900-(columns-1)*8)/columns
    f.plan:SetText(p.name.."  |  "..p.size.." | "..tostring(p.difficulty or "N")..(not session and self.premadeDraftDirty and " *"or ""))
    f.start:SetText(session and self:Text("Stop invitations","Meghívás leállítása")or self:Text("Start saved Premade","Mentett Premade indítása"))
    f.mode:SetText(session and self:Text("Active invitations: saved plan snapshot","Aktív meghívás: mentett terv alapján")or self:Text("Draft: save before starting invitations","Vázlat: meghívás előtt mentsd el"))
    local selected,joined=nil,0;local grouped={};for _,slot in ipairs(p.slots)do grouped[slot.group]=grouped[slot.group]or {};table.insert(grouped[slot.group],slot);if slot.id==f.selected then selected=slot end;if session and session.states[slot.id]=="GROUP_CONFIRMED"then joined=joined+1 end end
    f.progress:SetText(session and(joined.." / "..#p.slots..self:Text(" Group confirmed"," Group visszaigazolva"))or(#p.slots.." / "..p.size..__m(" MAIN")))
    for n,card in ipairs(f.cards)do
        if n<=groups then
            card:ClearAllPoints();card:SetPoint("TOPLEFT",f.scroll.content,"TOPLEFT",((n-1)%columns)*(width+8),-math.floor((n-1)/columns)*278);card:SetSize(width,268);card.title:SetWidth(width-20);card:Show()
            for i,row in ipairs(card.rows)do local s=grouped[n]and grouped[n][i];row.slot=s;row:SetWidth(width-16)
                row.name:SetWidth(width-28);row.detail:SetWidth(width-28);row.state:SetWidth(width-28)
                row.name:SetText(s and self:PremadeColoredName(s.characterName,s.class)or self:Text("Empty place","Szabad hely"))
                row.detail:SetText(s and(s.roleUncertain and "?"or({TANK="Tank",HEAL="Healer",DPS="DPS"})[s.role])or "")
                row.state:SetText(s and self:PremadeJoinText(session and session.states[s.id])or "");self:EditorSelectedRow(row,s and s.id==f.selected)
            end
        else card:Hide()end
    end
    local height=math.ceil(groups/columns)*278;f.scroll.content:SetHeight(math.max(height,f.scroll:GetHeight()));f.scroll.maximum=math.max(0,height-f.scroll:GetHeight());f.scroll.slider:SetMinMaxValues(0,f.scroll.maximum);self:Visible(f.scroll.slider,f.scroll.maximum>0)
    f.selectedLabel:SetText(selected and(__m("MAIN: ")..selected.mainName.."  |  "..selected.characterName..__m("  |  Group ")..selected.group)or self:Text("Choose a raid place","Válassz raidhelyet"))
    if session or not selected then f.group:Disable()else f.group:Enable()end
end
function M:OpenPremadeGroups()
    local f=self.premadeGroupsFrame
    if not f then
        f=self:CreateReadOnlyWindow("MRC_PremadeGroups","Premade",940,690);self.premadeGroupsFrame=f;f:SetPoint("CENTER",UIParent,"CENTER",0,0);self:EditorWindowStyle(f,"Premade")
        f.plan=self:EditorLabel(f,"",20,52,580,15);f.start=self:EditorButton(f,"",650,48,270,function()if M.premadeSession then M:StopPremade()else M:ManagementAction(function()return M:StartPremade()end)end;M:RefreshPremadeGroups()end)
        f.mode=self:EditorLabel(f,"",20,88,620);f.progress=self:EditorLabel(f,"",650,88,270)
        f.scroll=self:EditorScroll(f,20,124,918,420,52);f.cards={}
        for n=1,8 do local card=self:EditorSection(f.scroll.content,"Group "..n,0,0,170,268);card.rows={};f.cards[n]=card
            for i=1,5 do local row=self:EditorListRow(card,8,18+(i-1)*48,154,47);row:SetText("");row.name=self:EditorLabel(row,"",5,2,142,12);row.detail=self:EditorLabel(row,"",5,18,142,11);row.state=self:EditorLabel(row,"",5,32,142,11);card.rows[i]=row
                row:SetScript("OnClick",function()if row.slot then f.selected=row.slot.id;M:RefreshPremadeGroups()end end)
                self:EditorTip(row,function()local s=row.slot;return s and("MAIN: "..s.mainName.."\n"..M:PremadeMetricText(s))or ""end)
            end
        end
        self:EditorSection(f,self:Text("Selected raid place","Kijelölt raidhely"),10,608,920,65);f.selectedLabel=self:EditorLabel(f,"",22,628,680)
        f.group=self:EditorButton(f,"Group...",755,625,160,function()M:ChoosePremadeGroup(f.group,f.selected)end)
        self:EditorButton(f,self:Text("Edit MAIN / character","MAIN / karakter szerkesztése"),20,565,270,function()M:OpenPremadeEditor()end)
        self:EditorButton(f,self:Text("Save","Mentés"),300,565,110,function()M:SavePremade();M:RefreshPremadeGroups()end)
        self:EditorButton(f,"AutoInvite",420,565,140,function()M:OpenInvitePanel()end)
    end
    self:ShowToolWindow(f);self:RefreshPremadeGroups();return true
end
