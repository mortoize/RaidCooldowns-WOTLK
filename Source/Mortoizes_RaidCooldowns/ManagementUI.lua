local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:ManagementAction(fn)
    local ok,why=fn();if ok==false then self.managementStatus=tostring(why or "Unavailable")end
    self:RefreshWorkspace("management")
end
function M:ManagementSummary()
    local s=self.premadeSession;local queue=#(self.inviteQueue or {});local pending=0;for _ in pairs(self.invitePending or {})do pending=pending+1 end
    return (s and("INV: "..s.plan.name)or self:Text("Premade inactive","Premade inaktív")).." | "..self:Text("Chat: ","Chat: ")..(self.autoInviteEnabled and "ON"or "OFF").." | Queue "..queue.." | Pending "..pending..(self.raidOperation and(" | "..self.raidOperation.kind..": "..self.raidOperation.phase)or "").." | "..(self.managementStatus or "")
end
function M:UpdateManagementStatus(now)
    if now<(self.nextManagementStatus or 0)then return end
    if self.premadeDataDirty and not InCombatLockdown()then self.premadeDataDirty=nil;if self.premadeFrame and self.premadeFrame:IsShown()then self:RefreshPremadeEditor()end end
    self:RefreshInvitePanel()
    if self.RefreshPremadeGroups then self:RefreshPremadeGroups()end
    local w=self.workspaces and self.workspaces.management;if not w or not w.frame:IsShown()then self.nextManagementStatus=now+1;return end
    self.nextManagementStatus=now+1
    if not w.status then w.status=w.frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");w.status:SetPoint("BOTTOMLEFT",w.frame,"BOTTOMLEFT",12,7);w.status:SetWidth(900);w.status:SetJustifyH("LEFT");self:StyleFont(w.status,11);w.container.frame:SetPoint("BOTTOMRIGHT",w.frame,"BOTTOMRIGHT",-10,34)end
    local value=self:ManagementSummary();if value~=w.status.mrcText then w.status.mrcText=value;w.status:SetText(value)end
end
function M:OpenManagement(page)
    if page=="panels"then return self:OpenOptions("mana")end
    if not page or page=="premade"then return self:OpenPremadeEditor()end
    if page=="invites"then return self:OpenInvitePanel()end
    if InCombatLockdown()then self.pendingManagementPage=page or "premade";return false end
    self:AttachPremadeGRM();self:GRMPremadeCandidates()
    local f=self:OpenWorkspace("management",self.title.." - "..self:Text("Raid operations","Raidműveletek"),function()return {type="group",name=M:Text("Raid operations","Raidműveletek"),args={operations=M:RaidOperationOptions()}}end,960,660,"operations")
    if f then if not page or page=="premade"then self:SelectWorkspaceGroup("management","premade","roster")else self:SelectWorkspaceGroup("management",page)end;self:UpdateManagementStatus(GetTime());return true end
end
function M:PremadeMetricText(slot)
    local c=self:PremadeCharacter(slot);local b=slot.build or 1;local metric=self:PremadeMetric(c and c.metrics[b])
    local gs=c and c.scores[b];local gls=metric and metric.value
    local lines={slot.mainName.." -> "..slot.characterName,"Build "..b..": "..(c and self:PremadeDisplaySpec(c.class,c.specs[b])or "?"),"GS: "..tostring(gs or "?"),"GLS: "..self:PremadeMetricDisplay(metric)}
    local choice=self:PremadeSpecChoice(slot.class or c and c.class,slot.plannedSpec);if choice then lines[#lines+1]=self:Text("Planned: ","Tervezett: ")..choice.text.." | "..tostring(slot.role)end
    if c then local role,source=self:PremadeBuildRole(c,b);lines[#lines+1]="Role: "..(role or "?").." | "..tostring(source or "?");lines[#lines+1]="Spec: "..tostring(c.sources[b]and c.sources[b].spec or "?")end
    if metric then lines[#lines+1]="GLS v"..tostring(metric.version or "?").." / "..tostring(metric.profile or "?").." / "..tostring(metric.stamp or "?")..(metric.partial and " [partial]"or "")..(metric.staleModel and " [old model]"or "")end
    if metric and metric.compatibility and metric.compatibility~="current"then lines[#lines+1]="GLS status: "..metric.compatibility end
    if metric then lines[#lines+1]="Snapshot: "..tostring(metric.snapshot or "?").." | "..tostring(metric.signature or "?")..(metric.reported and " [reported]"or "")end
    if c and c.sources[b]then lines[#lines+1]=tostring(c.sources[b].spec or "").." | "..tostring(c.sources[b].gs or "").." | "..tostring(c.sources[b].gls or "")end
    return table.concat(lines,"\n")
end
function M:PremadeTableControl()
    local gui=self:WorkspaceLibraries();local kind="MRCPremadeTable";if not gui then return end
    if not gui.WidgetVersions[kind]then gui:RegisterWidgetType(kind,function()
        local f=CreateFrame("Frame",nil,UIParent);local w={type=kind,frame=f};f.obj=w;local rows={};local heads={}
        local columns={{0,.17,"MAIN"},{.17,.22,M:Text("Brought character","Hozott karakter")},{.39,.14,"Spec"},{.53,.07,"GS"},{.60,.08,"GLS"},{.68,.11,"Role"},{.79,.12,"Assist / MT"},{.91,.09,M:Text("State","Állapot")}}
        local function layout()
            local width=math.max(300,f:GetWidth());local p=M:PremadeDraft()
            for i,col in ipairs(columns)do local t=heads[i];if not t then t=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall");heads[i]=t;M:StyleFont(t,nil,{.84,.71,.43});t:SetJustifyH("LEFT")end;t:ClearAllPoints();t:SetPoint("TOPLEFT",f,"TOPLEFT",width*col[1],0);t:SetWidth(width*col[2]-4);t:SetText(col[3])end
            for i,slot in ipairs(p.slots)do local s=slot;local b=rows[i]
                if not b then b=CreateFrame("Button",nil,f);rows[i]=b;b.labels={};M:StyleButton(b)
                    for j=1,#columns do local t=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");b.labels[j]=t;t:SetJustifyH("LEFT");M:StyleFont(t)end
                    b:SetScript("OnClick",function(button)M:SelectWorkspaceGroup("management","premade","slot_"..button.slot.id)end)
                    b:SetScript("OnEnter",function(button)GameTooltip:SetOwner(button,"ANCHOR_RIGHT");GameTooltip:SetText(M:PremadeMetricText(button.slot));GameTooltip:Show()end)
                    b:SetScript("OnLeave",function()GameTooltip:Hide()end)
                end
                b.slot=s;b:ClearAllPoints();b:SetPoint("TOPLEFT",f,"TOPLEFT",0,-20-(i-1)*28);b:SetSize(width,26)
                local c=M:PremadeCharacter(s);local metric=c and c.metrics[s.build];local flags=(s.assist and "A "or "")..(s.mainTank and "MT"or "")
                local data={s.mainName,s.characterName,c and c.specs[s.build]or "?",c and c.scores[s.build]or "?",M:PremadeMetricDisplay(metric),s.role,flags,c and(c.online and "Online"or "Offline")or "?"}
                for j,col in ipairs(columns)do local t=b.labels[j];t:ClearAllPoints();t:SetPoint("LEFT",b,"LEFT",width*col[1]+3,0);t:SetWidth(width*col[2]-6);t:SetText(tostring(data[j]or "?"))end;b:Show()
            end
            for i=#p.slots+1,#rows do rows[i]:Hide()end;w:SetHeight(24+#p.slots*28)
        end
        w.OnAcquire=layout;w.OnRelease=function()for _,b in ipairs(rows)do b:Hide()end end
        w.SetText=layout;w.OnWidthSet=layout;w.SetFontObject=function()end;w.SetColor=function()end
        return gui:RegisterAsWidget(w)
    end,1)end
    return kind
end
function M:PremadeOptions()
    local draft=self:PremadeDraft();local args={};local function refresh()M:PremadeEdited()end
    local roster={type="group",name=self:Text("Roster / save / start","Névsor / mentés / indítás"),order=1,args={}}
    local a=roster.args
    a.saved={type="select",name=self:Text("Saved premade","Mentett premade"),order=1,confirm=function()return M.premadeDraftDirty and M:Text("Discard unsaved draft?","Eldobod a mentetlen vázlatot?")or false end,
        values=function()local v={};for id,p in pairs(M:ManagementSettings().premades)do v[id]=p.name end;return v end,get=function()return M:ManagementSettings().selected end,set=function(_,id)M:LoadPremade(id);M:RefreshWorkspace("management")end}
    a.new={type="execute",name=self:Text("New premade","Új premade"),order=2,confirm=function()return M.premadeDraftDirty and M:Text("Discard unsaved draft?","Eldobod a mentetlen vázlatot?")or false end,func=function()M:NewPremadePlan();M:RefreshWorkspace("management")end}
    a.name={type="input",name=self:Text("Plan name","Terv neve"),order=3,get=function()return draft.name end,set=function(_,v)if #v>0 and #v<=160 then draft.name=v;refresh()end end}
    a.size={type="range",name=self:Text("Raid places","Raidhelyek"),min=2,max=40,step=1,order=4,get=function()return draft.size end,set=function(_,v)draft.size=v;refresh()end}
    a.raid={type="select",name=function() return __m("Raid") end,order=4.1,values=function()local v={};for id,r in pairs(M.navigationRaids or {})do if r.kind~="party"then v[id]=r.name end end;return v end,get=function()return draft.raid end,set=function(_,v)draft.raid=v;refresh()end}
    a.save={type="execute",name=self:Text("Save only","Mentés (nem indít)"),order=5,func=function()M:SavePremade()end}
    a.start={type="execute",name=function()return M.premadeSession and M:Text("Stop invitations","Meghívás megállítása")or M:Text("Start saved premade now","Mentett premade indítása most")end,order=6,
        disabled=function()return not M.premadeSession and(M.premadeDraftDirty or #draft.slots==0 or not M:CanInvitePlayers(true)or InCombatLockdown()or M.raidOperation~=nil)end,
        func=function()M:ManagementAction(function()if M.premadeSession then M:StopPremade();return true end;return M:StartPremade()end)end}
    a.comp={type="execute",name=self:Text("Planned Composition","Tervezett Composition"),order=7,func=function()M:ShowPremadeComposition()end}
    a.lifecycle={type="description",name=function()return(M.premadeSession and "INV ON: "..M.premadeSession.plan.name or M.premadeDraftDirty and "DRAFT"or "SAVED / INACTIVE").." | "..#draft.slots.." / "..draft.size.." MAIN\n"..M:Text("Save never starts invitations. Select one MAIN, then the character to bring. Click a row to edit.","A mentés sosem indít meghívást. MAIN-t választasz, majd a hozott karaktert. A sorra kattintva szerkeszthetsz.")end,order=8}
    a.query={type="input",name=self:Text("Find MAIN","MAIN keresése"),order=9,get=function()return M.premadeQuery or ""end,set=function(_,v)M.premadeQuery=v;M:RefreshWorkspace("management")end}
    a.main={type="select",name="MAIN",order=10,values=function()local v={};for _,g in ipairs(M:GRMPremadeCandidates())do if not M.premadeQuery or M.premadeQuery==""or g.mainName:lower():find(M.premadeQuery:lower(),1,true)then v[g.key]=g.mainName..(g.unresolved and " [?]"or "")end end;return v end,get=function()return M.premadeMainChoice end,set=function(_,v)M.premadeMainChoice=v end}
    a.add={type="execute",name=self:Text("Add MAIN","MAIN felvétele"),order=11,disabled=function()return not M.premadeMainChoice end,func=function()M:ManagementAction(function()return M:AddPremadeMain(M.premadeMainChoice)end)end}
    a.table={type="description",name=" ",width="full",dialogControl=self:PremadeTableControl(),order=12}
    a.provider={type="description",name=function()local _,why=M:GRMPremadeCandidates();return why or "GRM: MAIN / alt | spec / GS / GLS"end,order=13}
    args.roster=roster
    for index,slot in ipairs(draft.slots)do local s=slot;local sa={}
        sa.identity={type="description",name=s.mainName.." -> "..s.characterName,order=0}
        sa.character={type="select",name=self:Text("Character to bring","Raidre hozott karakter"),order=1,values=function()local v={[s.characterKey]=s.characterName};local g=M:PremadeGroup(s.mainKey);for _,c in ipairs(g and g.characters or {})do v[c.key]=c.name end;return v end,get=function()return s.characterKey end,set=function(_,v)M:SetPremadeCharacter(s.id,v)end}
        sa.build={type="select",name=function() return __m("Build / spec") end,order=2,values=function()local c=M:PremadeCharacter(s);return {[1]="1: "..(c and c.specs[1]or "?"),[2]="2: "..(c and c.specs[2]or "?")}end,get=function()return s.build end,set=function(_,v)s.build=v;refresh()end}
        sa.score={type="description",name=function()return M:PremadeMetricText(s)end,order=3}
        sa.role={type="select",name=function() return __m("Spec") end,order=4,values=function()local v={};for _,choice in ipairs(M:PremadeSpecChoices(s.class))do v[choice.id]=choice.text end;return v end,get=function()return s.plannedSpec end,set=function(_,v)M:SetPremadeSpec(s.id,v);refresh()end}
        sa.assist={type="toggle",name=function() return __m("Assist") end,order=5,get=function()return s.assist end,set=function(_,v)s.assist=v;refresh()end}
        sa.mt={type="toggle",name=function() return __m("Main Tank") end,order=6,disabled=function()return s.role~="TANK"end,get=function()return s.mainTank end,set=function(_,v)if v then M:SetPremadeMainTank(s.id)else s.mainTank=false;refresh()end end}
        sa.remove={type="execute",name=self:Text("Remove participant","Résztvevő kivétele"),order=7,confirm=true,func=function()for i,x in ipairs(draft.slots)do if x==s then table.remove(draft.slots,i);break end end;refresh();M:SelectWorkspaceGroup("management","premade","roster")end}
        args["slot_"..s.id]={type="group",name=s.mainName,order=index+2,args=sa}
    end
    return {type="group",name=function() return __m("Premade / Raid planner") end,order=1,childGroups="tree",args=args}
end
function M:InvitePasswordControl()
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui or not gui.WidgetVersions then return end;local kind="MRCInvitePassword"
    if not gui.WidgetVersions[kind]then
        local base=self:InputWidgetControl("input")
        gui:RegisterWidgetType(kind,function()local w=gui.WidgetRegistry[base]();w.type=kind;local acquire=w.OnAcquire
            w.OnAcquire=function(self)if acquire then acquire(self)end;if self.editbox.SetPassword then self.editbox:SetPassword(true)end end
            return w end,1)
    end;return kind
end
function M:InviteOptions()
    local p=self:InviteSettings();local args={};local function changed()M.inviteAuthWait={};M:RefreshWorkspace("management")end
    args.enabled={type="toggle",name=self:Text("Chat autoinvite (session only)","Chat autoinvite (csak munkamenet)"),order=1,get=function()return M.autoInviteEnabled end,set=function(_,v)M:ManagementAction(function()return M:SetAutoInvite(v)end)end}
    local toggles={{"guildChat","Guild chat"},{"whisper","Whisper"},{"guild","Guild members"},{"friends","Friends"},{"anyone","Anyone with the password"},{"rankFilter","Selected guild ranks only"}}
    for i,item in ipairs(toggles)do local key=item[1];args[key]={type="toggle",name=item[2],order=i+1,get=function()return p[key]end,set=function(_,v)p[key]=v;changed()end}end
    args.password={type="input",name=self:Text("Password","Jelszó"),order=11,get=function()return p.password end,validate=function(_,v)if self.whisper and self.whisper:TokenConflict(v)then return self:Text("Reserved or invalid invitation word.","Foglalt vagy érvénytelen meghívási szó.")end;return true end,set=function(_,v)if #v>0 and #v<=64 and v==v:match("^%s*(.-)%s*$")and not v:find("[\r\n|]")and(not self.whisper or not self.whisper:TokenConflict(v))then p.password=v;changed()end end}
    args.minimumLevel={type="range",name=self:Text("Minimum level","Minimum szint"),min=1,max=80,step=1,order=16,get=function()return p.minimumLevel end,set=function(_,v)p.minimumLevel=v;changed()end}
    args.maximum={type="range",name=self:Text("Maximum group size","Maximális létszám"),min=2,max=40,step=1,order=17,get=function()return p.maximum end,set=function(_,v)p.maximum=v;changed()end}
    args.ranks={type="multiselect",name=self:Text("Guild ranks","Guild rankok"),order=18,values=function()local v={};for i=1,(GuildControlGetNumRanks and GuildControlGetNumRanks()or 0)do v[i]=GuildControlGetRankName(i)end;return v end,get=function(_,key)return p.ranks[key]end,set=function(_,key,v)p.ranks[key]=v;changed()end}
    args.list={type="input",multiline=6,width="full",name=self:Text("Manual invite list","Kézi meghívási névsor"),order=20,get=function()return M.manualInviteText or ""end,set=function(_,v)if #v<=4096 then M.manualInviteText=v;M.manualInvitePreview=nil end end}
    args.preview={type="execute",name=self:Text("Preview list","Lista előnézete"),order=21,func=function()M.manualInvitePreview={};local seen={};for name in (M.manualInviteText or ""):gmatch("[^%s,;]+")do local key=M:InviteNameKey(name);if key and not seen[key]and #M.manualInvitePreview<40 then seen[key]=true;M.manualInvitePreview[#M.manualInvitePreview+1]=name end end;changed()end}
    args.guildList={type="execute",name=self:Text("Preview online selected guild ranks","Kiválasztott guild rankok online előnézete"),order=22,func=function()
        M.manualInvitePreview={};if not M:InviteGuildFresh()then M:RequestInviteGuild();M.managementStatus="Waiting for guild roster"else for _,r in pairs(M.inviteGuild.members)do if r.online and p.ranks[(r.rank or 99)+1]and #M.manualInvitePreview<40 then M.manualInvitePreview[#M.manualInvitePreview+1]=r.name end end;table.sort(M.manualInvitePreview)end;changed()end}
    args.names={type="description",order=23,name=function()return tostring(#(M.manualInvitePreview or {}))..": "..table.concat(M.manualInvitePreview or {},", ")end}
    args.send={type="execute",name=self:Text("Invite previewed characters","Előnézetben lévők meghívása"),order=24,confirm=true,disabled=function()return not M:CanInvitePlayers(false)or InCombatLockdown()or #(M.manualInvitePreview or {})==0 end,func=function()for _,name in ipairs(M.manualInvitePreview)do M:QueuePlayerInvite(name,"manual",p.maximum)end;changed()end}
    args.cancel={type="execute",name=self:Text("Stop manual invite queue","Kézi meghívási sor leállítása"),order=24.5,func=function()M:CancelInviteSource("manual");changed()end}
    args.note={type="description",order=25,name=self:Text("Send this exact password in Guild chat or Whisper. Default: +. Case sensitive; no extra command word. Saving a Premade never starts invitations.","A pontos jelszót küldjék Guild chatben vagy Whisperben. Alap: +. Kis/nagybetű-érzékeny; nincs külön parancsszó. A Premade mentése nem indít meghívást.")}
    return {type="group",name=function() return __m("AutoInvite") end,order=2,args=args}
end
function M:RaidOperationOptions()
    local args={};local locked=function()return InCombatLockdown()or M.active~=nil or M.groupCombat~=nil or M.raidOperation~=nil or not M:CanInvitePlayers(true)end
    args.snapshot={type="execute",name=self:Text("Save current roster","Aktuális névsor mentése"),order=1,func=function()M:ManagementSettings().lastRoster=M:GroupRosterSnapshot();M:RefreshWorkspace("management")end}
    for i,item in ipairs({{"missing","Invite missing members","Hiányzók visszahívása"},{"reinvite","Disband and reinvite","Feloszlatás és újrahívás"},{"disband","Disband group","Csoport feloszlatása"},{"demote","Demote assistants","Assistok visszaminősítése"}})do local kind=item[1]
        args[kind]={type="execute",name=self:Text(item[2],item[3]),order=i+1,disabled=locked,func=function()M:ManagementAction(function()return M:PrepareRaidOperation(kind)end)end}
    end
    args.preview={type="description",order=10,name=function()local p=M.raidOperationPreview;if not p then return M:Text("Select an operation for a roster preview. Nothing runs before confirmation.","Válassz műveletet a névsor előnézetéhez. Megerősítés előtt semmi nem indul.")end;local names={};for _,r in ipairs(p.roster)do names[#names+1]=r.name end;return p.kind.." | "..#names.."\n"..table.concat(names,", ")end}
    args.restore={type="toggle",name=self:Text("Restore previous groups / Assist / native MT after reinvite","Korábbi csoportok / Assist / natív MT visszaállítása újrahívás után"),order=10.5,hidden=function()return not M.raidOperationPreview or M.raidOperationPreview.kind~="reinvite"end,get=function()return M.raidOperationPreview and M.raidOperationPreview.restore end,set=function(_,v)if M.raidOperationPreview then M.raidOperationPreview.restore=v end end}
    args.start={type="execute",name=self:Text("Confirm previewed operation","Előnézeti művelet megerősítése"),order=11,confirm=function()local p=M.raidOperationPreview;return p and(p.kind.." | "..#p.roster.." players")or true end,disabled=function()return locked()or not M.raidOperationPreview end,func=function()M:ManagementAction(function()return M:StartRaidOperation()end)end}
    args.stop={type="execute",name=self:Text("Stop further operations","További műveletek leállítása"),order=12,func=function()M:StopRaidOperation();M:RefreshWorkspace("management")end}
    args.refresh={type="execute",name=self:Text("Refresh progress","Haladás frissítése"),order=13,func=function()M:RefreshWorkspace("management")end}
    local manual=self:InviteOptions().args;local ma={};for _,key in ipairs({"list","preview","guildList","names","send","cancel"})do ma[key]=manual[key]end;args.manual={type="group",inline=true,name=self:Text("Manual invitations","Kézi meghívások"),order=20,args=ma}
    args.note={type="description",order=14,name=self:Text("Stopping does not undo an already removed member. Loot and difficulty are preserved. Use the normal raid UI to change those explicitly.","A leállítás nem vonja vissza a már megtörtént eltávolítást. Loot és difficulty megmarad; külön a szokásos raidfelületen állítható.")}
    return {type="group",name=self:Text("Raid operations","Raidműveletek"),order=3,args=args}
end
function M:PassivePanelOptions()
    local args={}
    for _,kind in ipairs({"mana","clock"})do local key=kind;local d=key=="mana"and self:HealerManaSettings()or self:CombatClockSettings();local a={}
        local function updated()M:UpdateRaidServiceEvents();M.nextHealerRender=0;M.nextClockObserve=0;if key=="clock"and not d.enabled then M:EndCombatClock(GetTime(),true)end;M:RefreshWorkspace("management")end
        a.enabled={type="toggle",name=self:Text("Show panel","Panel megjelenítése"),order=1,get=function()return d.enabled end,set=function(_,v)d.enabled=v;updated()end}
        a.scale={type="range",name=self:Text("Scale","Méretarány"),min=.5,max=2,step=.05,order=2,get=function()return d.scale end,set=function(_,v)d.scale=v;updated()end}
        a.move={type="execute",name=self:Text("ElvUI mover","ElvUI mozgató"),order=3,func=function()M:MovePanel(key)end}
        a.center={type="execute",name=self:Text("Center","Középre"),order=4,func=function()M:CenterPanel(key)end}
        if key=="mana"then
            for i,item in ipairs({{"width",120,400,5,"Column width","Oszlopszélesség"},{"rowHeight",14,40,1,"Row height","Sormagasság"},{"columns",1,8,1,"Columns","Oszlopok"},{"fontSize",9,24,1,"Font size","Betűméret"},{"columnGap",0,40,1,"Column gap","Oszlopköz"},{"rowGap",0,12,1,"Row gap","Sorköz"}})do local field=item[1];a[field]={type="range",name=self:Text(item[5],item[6]),min=item[2],max=item[3],step=item[4],order=5+i,get=function()return d[field]end,set=function(_,v)d[field]=v;updated()end}end
            a.growth={type="select",name=self:Text("Growth direction","Növekedési irány"),order=12,values={down=self:Text("Down","Lefelé"),up=self:Text("Up","Felfelé"),left=self:Text("Left","Balra"),right=self:Text("Right","Jobbra")},get=function()return d.growth end,set=function(_,v)d.growth=v;updated()end}
            a.showTitle={type="toggle",name=self:Text("Show title","Címsor megjelenítése"),order=13,get=function()return d.showTitle end,set=function(_,v)d.showTitle=v;updated()end}
            a.info={type="description",order=14,name=self:Text("Each healer: name and mana %. Colors use the thresholds below. No background. Up/down fills columns; left/right fills rows.","Healerenként név és mana %. A színek az alábbi küszöböket követik. Háttér nélkül. Fel/le: oszloponként; balra/jobbra: soronként.")}
            local thresholds={};a.thresholds={type="group",inline=true,name=self:Text("Mana thresholds","Mana szintek"),order=20,args=thresholds}
            for i,item in ipairs({{"low",2,100,"Yellow below (%)","Sárga ez alatt (%)"},{"critical",1,99,"Red below (%)","Piros ez alatt (%)"}})do local field=item[1]
                thresholds[field]={type="range",order=i,name=self:Text(item[4],item[5]),min=item[2],max=item[3],step=1,get=function()return d[field]end,set=function(_,v)M:SetHealerManaThreshold(field,v);updated()end}
            end
            thresholds.note={type="description",order=3,name=self:Text("Red is always below yellow. If a slider crosses the other level, the other threshold follows. A warning rearms after 3 percentage points of recovery (at most 100%).","A piros mindig a sárga alatt van. Ha egy csúszka keresztezi a másik szintet, a másik küszöb követi. A warning 3 százalékpontnyi visszatöltés után élesedik újra (legfeljebb 100%-nál).")}
            local warnings={};a.alerts={type="group",inline=true,name=self:Text("Mana warnings","Mana figyelmeztetések"),order=30,args=warnings}
            for i,item in ipairs({{"warnings","Warnings enabled","Figyelmeztetések bekapcsolva"},{"onlyCombat","Only during combat","Csak harcban"},{"lowWarning","Yellow warning","Sárga warning"},{"criticalWarning","Red warning","Piros warning"}})do local field=item[1]
                warnings[field]={type="toggle",order=i,name=self:Text(item[2],item[3]),get=function()return d[field]end,set=function(_,v)d[field]=v;M.healerManaWarnings=nil;updated()end}
            end
            for i,item in ipairs({{"low","Yellow sound","Sárga hang"},{"critical","Red sound","Piros hang"}})do local level=item[1]
                warnings[level.."Sound"]={type="select",order=4+i,name=self:Text(item[2],item[3]),values={[0]=self:Text("Silent","Néma"),[1]="DBM 1",[2]="DBM 2",[3]="DBM 3"},get=function()return d[level.."Sound"]end,set=function(_,v)d[level.."Sound"]=v;updated()end}
                warnings[level.."Test"]={type="execute",order=6+i,name=self:Text("Test ","Teszt: ")..(level=="low"and self:Text("yellow","sárga")or self:Text("red","piros")),disabled=function()return not d.warnings or not d[level.."Warning"]or InCombatLockdown()or M.active~=nil or M.groupCombat~=nil end,func=function()M:TestHealerManaWarning(level)end}
            end
            warnings.note={type="description",order=9,name=self:Text("Local DBM warnings while this panel is enabled. One warning on crossing a level; no periodic repeats. Critical comes first and several healers are combined. Samples are silent; use the test buttons. DBM filters and the addon sound switch apply.","Helyi DBM-warning bekapcsolt panelnél. Szintátlépéskor egyszer jelez, nem ismétel periodikusan. A piros elsőbbséget kap, több healer egy jelzésbe kerülhet. A tesztraid néma; a Teszt gombokkal próbálható. A DBM szűrői és az addon hangkapcsolója érvényesek.")}
            warnings.warnings.width=1.5;warnings.onlyCombat.width=1.5
            for i,level in ipairs({"low","critical"})do
                local order=3+(i-1)*4
                warnings[level.."Heading"]={type="description",name=level=="low"and self:Text("Yellow level","Sárga szint")or self:Text("Red level","Piros szint"),width="full",order=order}
                for j,suffix in ipairs({"Warning","Sound","Test"})do warnings[level..suffix].order=order+j;warnings[level..suffix].width=1.5 end
            end
            warnings.note.order=11
            local display={type="group",inline=true,name=self:Text("Display","Megjelenítés"),order=1,args={}}
            for _,field in ipairs({"enabled","showTitle","move","center"})do display.args[field]=a[field];a[field]=nil;display.args[field].width=1.5 end
            display.args.showTitle.order=2;display.args.move.order=4;display.args.center.order=5
            display.args.row={type="description",name="",width="full",order=3}
            local layout={type="group",inline=true,name=self:Text("Size and layout","Méretek és elrendezés"),order=2,args={}}
            for _,field in ipairs({"scale","width","rowHeight","columns","fontSize","columnGap","rowGap","growth","info"})do layout.args[field]=a[field];a[field]=nil;if field~="info"then layout.args[field].width=1.5 end end
            a.display=display;a.layout=layout;a.thresholds.order=3;a.alerts.order=4
        else
            a.fontSize={type="range",name=self:Text("Font size","Betűméret"),min=12,max=48,step=1,order=5,get=function()return d.fontSize end,set=function(_,v)d.fontSize=v;updated()end}
            for i,item in ipairs({{"decimals","Tenths","Tizedmásodperc"},{"onlyCombat","Only during combat","Csak harcban"},{"keepLast","Keep last duration","Utolsó idő megtartása"}})do local field=item[1];a[field]={type="toggle",name=self:Text(item[2],item[3]),order=6+i,get=function()return d[field]end,set=function(_,v)d[field]=v;updated()end}end
            a.reset={type="execute",name=self:Text("Reset local timer","Helyi időmérő nullázása"),order=11,disabled=function()return InCombatLockdown()or M.combatClockState and M.combatClockState.running end,func=function()M:ResetCombatClock()end}
        end
        args[key]={type="group",name=key=="mana"and "Healer Mana"or "Combat Time",order=key=="mana"and 1 or 2,args=a}
    end
    return {type="group",name=self:Text("Transparent panels","Átlátszó panelek"),order=4,childGroups="tree",args=args}
end
function M:ManagementOptions()
    return {type="group",name=self.title.." - "..self:Text("Raid management","Raidkezelés"),childGroups="tree",args={premade=self:PremadeOptions(),invites=self:InviteOptions(),operations=self:RaidOperationOptions(),panels=self:PassivePanelOptions()}}
end

function M:ManagementEntryOptions()
    local args={}
    for i,key in ipairs({"premade","invites","operations"})do local page=key
        args[page]={type="execute",name=self:LauncherActions()[page],order=i,width="full",func=function()M:OpenManagement(page)end}
    end
    args.note={type="description",order=4,name=self:Text("Premade: GRM MAIN -> brought character, spec/GS/GLS and planned composition. AutoInvite: Guild/Whisper, code, filters and manual lists. Saving a premade never starts invitations.","Premade: GRM MAIN -> hozott karakter, spec/GS/GLS és tervezett comp. AutoInvite: Guild/Whisper, kód, szűrők és kézi listák. A premade mentése nem indít meghívást.")}
    return {type="group",name=function() return __m("Premade / AutoInvite") end,order=1.8,args=args}
end
