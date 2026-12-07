local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:PaladinAddonBadge(p)
    if p.addonState=="sample" then return "" end
    if p.addonState=="present" then return "|cff86ce9bMRC/PP|r" end
    if p.addonState=="missing" then return self:Text("|cffe19292NO MRC/PP|r","|cffe19292NINCS MRC/PP|r") end
    return "|cffd7b56dMRC/PP ?|r"
end
function M:PaladinAddonDescription(p)
    if p.addonState=="sample" then return self:Text("Sample addon availability.","Minta addonállapot.") end
    if p.addonState=="present" then return self:Text("MRC/PallyPower detected. Preferred for higher-priority blessings when coverage permits.","MRC/PallyPower észlelve. Megfelelő lefedés mellett elsőbbséget kap a fontosabb blessingekhez.") end
    if p.addonState=="missing" then return self:Text("No MRC presence or PallyPower report received. Tell this paladin their assignments manually.","Nem érkezett MRC-jelenlét vagy PallyPower-jelentés. Ennek a paladinnak kézzel mondd el a kiosztását.") end
    return self:Text("Checking MRC/PallyPower presence; no reply yet.","MRC/PallyPower jelenlét ellenőrzése; még nincs válasz.")
end
function M:PaladinCapabilityNote(p)
    if p.inspected then return self:Text("Blessing and aura plan from known talents; level-appropriate spells are assumed learned. No addon is required on the assigned paladin.","Blessing- és auraterv az ismert talentekből; a szintnek megfelelő spelleket megtanultnak vesszük. A kiosztott paladinnál nem szükséges addon.") end
    if p.inferred then return self:Text("Unconfirmed baseline blessing/aura plan; capability reports take priority. Sanctuary requires talent data or a direct report.","Nem megerősített alap blessing/auraterv; a képességjelentés elsőbbséget kap. Sanctuary talentadatból vagy közvetlen jelentésből tervezhető.") end
    return self:Text("No PallyPower capability report","Nincs PallyPower-képességadat")
end
function M:PaladinStatusText()
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if self.raidSetup then return self:Text("SAMPLE: fictional capabilities, no PallyPower writes or messages.","MINTA: kitalált képességek, nincs PallyPower-írás vagy üzenet.") end
    local ok,why=self:PaladinWriteGate(true)
    if ok then why=self.ppExternalHold and self.ppExternalHold.scope==self:PaladinScope() and "manual" or self.ppStatus end
    local texts={manual={"Manual PallyPower assignment retained. Apply the automatic plan to replace it.","Kézi PallyPower-kiosztás megőrizve. Az automatikus terv alkalmazásával cserélhető."},sample={"Sample only","Csak minta"},disabled={"Automatic management disabled","Automatikus kezelés kikapcsolva"},
        leader={"View only: raid assignments require leader or assistant rank.","Csak nézet: raidben a kiosztáshoz vezetői vagy assist rang kell."},
        combat={"Combat: assignments frozen. Changes resume before the next pull.","Harc: a kiosztás rögzített. Módosítás a következő pull előtt."},
        other_manager={"BlessingCommander is loaded: automatic writes paused to avoid competing managers.","BlessingCommander betöltve: az automatikus írás szünetel, hogy ne ütközzön két kiosztó."},
        unavailable={"The loaded native PallyPower is incompatible. Without it, the built-in PLPWR adapter is used.","A betöltött natív PallyPower inkompatibilis. Nélküle a beépített PLPWR adapter működik."},
        sending={"Sending PallyPower assignments…","PallyPower-kiosztás küldése…"},
        sent={"Sent via PallyPower. The protocol has no delivery acknowledgement; buffs still require manual casts.","PallyPoweren elküldve. A protokoll nem ad kézbesítési nyugtát; a buffolás továbbra is kézi."},
        current={"Matches local PallyPower assignments; this is not proof that buffs are active.","Egyezik a helyi PallyPower-kiosztással; ez nem bizonyít aktív buffot."}}
    local t=texts[why];return t and self:Text(t[1],t[2]) or self:Text("Ready to plan","Tervezésre kész")
end
function M:PaladinOptions()
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local d=self:PaladinSettings();local scope=self:PaladinScope();local plan=self:BuildPaladinPlan(scope)
    local function blocked() return not self.raidSetup and (not self:PaladinEditor(self.selfGUID) or InCombatLockdown() or self.active~=nil or self.observedEncounter~=nil) end
    local function changed() if self.raidSetup then self.raidSetup.ppMatrix=nil else self.ppQueue=nil end;self:QueuePaladinRefresh();self:Dirty();self:InstallOptions();self:RefreshUI(true) end
    local roles={AUTO=self:Text("Automatic","Automatikus"),PROT="Protection Paladin",TANK="Tank",HEAL="Healer",CASTER="Caster DPS",MELEE="Physical DPS",HYBRID="Physical DPS + mana",UNKNOWN=self:Text("Unknown","Ismeretlen")}
    local auraValues=self:Copy(self.ppAuras);auraValues[7]=nil;auraValues[0]=self:Text("Automatic","Automatikus")
    local args={
        status={type="description",name=function() return self:PaladinStatusText() end,order=0},
        enabled={type="toggle",name=self:Text("Manage PallyPower","PallyPower kezelése"),order=1,disabled=blocked,get=function() return d.enabled end,set=function(_,v) d.enabled=v;changed() end},
        automatic={type="toggle",name=self:Text("Automatic pre-pull assignment","Automatikus pull előtti kiosztás"),order=2,disabled=blocked,get=function() return d.automatic end,set=function(_,v) d.automatic=v;changed() end},
        scope={type="select",name=self:Text("Encounter","Encounter"),order=3,disabled=blocked,
            values=function() local v={general=self:Text("General","Általános")};for _,b in ipairs(self:ViewedRaid().bosses) do v[b.id]=b.name end;local current=self.catalogBosses[self:PaladinScope()];if current then v[current.id]=current.name end;return v end,
            get=function() return self:PaladinScope() end,set=function(_,v) if self.raidSetup then self.raidSetup.ppScope=v;self.raidSetup.ppMatrix=nil else self.ppScope=v end;changed() end},
        apply={type="execute",name=self:Text("Apply to PallyPower","PallyPower beállítása"),order=4,disabled=function() return not self:PaladinWriteGate(true) end,func=function() self:ApplyPaladinPlan(false,nil,true);self:RefreshUI(true) end},
        refresh={type="execute",name=self:Text("Refresh PallyPower data","PallyPower-adatok frissítése"),order=5,disabled=function() return self.raidSetup~=nil or not PallyPower end,func=function() self:RequestPaladinData();self.ppViewDirty=true;self:Dirty() end},
        note={type="description",order=6,name=self:Text("One aura per paladin, one blessing per paladin per player. Greater Blessings provide class defaults; individual normal blessings handle role exceptions and must be renewed more often. Tank paladins keep Devotion; Sanctuary has top priority. Target a supported boss before combat or select it here. No combat-time assignment writes or automatic spellcasts.","Paladinonként egy aura, játékosonként paladinonként egy blessing. Greater a class alapja; az eltérő szerepek egyéni normál blessinget kapnak, ezeket gyakrabban kell frissíteni. Tankpaladin: fix Devotion, elsődleges Sanctuary. Harc előtt célozd a támogatott bosst, vagy válaszd ki itt. Nincs harc közbeni kiosztásátírás vagy automatikus varázslás.")},
        priority={type="select",name=self:Text("Priority aura","Elsődleges aura"),order=7,disabled=blocked,values=auraValues,get=function() return d.priority[scope] or 0 end,set=function(_,v) d.priority[scope]=v~=0 and v or nil;changed() end},
        gaps={type="description",order=8,name=self:Text("Missing aura coverage: ","Hiányzó auralefedés: ")..(#plan.missing>0 and table.concat(plan.missing,", ") or "—")},
    }
    local coverage={type="group",inline=true,name=self:Text("Maintained equivalent buffs","Biztosított helyettesítő buffok"),order=9,args={}}
    for _,b in ipairs({1,2}) do local id=b
        coverage.args["b"..id]={type="select",name=id==1 and "Mana Spring Totem" or "Battle Shout",order=id,disabled=blocked,
            values={[0]=self:Text("Keep blessing (default)","Blessing megtartása (alap)"),[-1]=self:Text("Keep blessing","Blessing megtartása"),[1]=self:Text("Maintained, normal","Biztosított, alap"),[2]=self:Text("Maintained, fully improved","Biztosított, teljesen talentelt")},
            get=function() local c=d.coverage[scope] or d.coverage.general or {};return c[id] or 0 end,
            set=function(_,v) d.coverage[scope]=d.coverage[scope] or self:Copy(d.coverage.general or {});d.coverage[scope][id]=v;changed() end}
    end
    coverage.args.note={type="description",order=3,name=self:Text("Only an explicitly maintained equal-or-stronger effect replaces a blessing. Values use original 3.3.5 rank/talent data: Might 550 vs Battle Shout 548 AP; Wisdom 92 vs Mana Spring 91 MP5 before talents. A momentary aura or class presence does not promise coverage. Priorities are editable policy defaults, not gear-specific optima.","Csak kifejezetten biztosított, legalább azonos értékű hatás vált ki blessinget. Eredeti 3.3.5 rank/talent adatok: Might 550 vs Battle Shout 548 AP; Wisdom 92 vs Mana Spring 91 MP5 talentek előtt. Pillanatnyi aura vagy classjelenlét nem vállalt lefedés. A prioritás szerkeszthető alap, nem gearre bizonyított optimum.")};args.coverage=coverage
    local providers={type="group",name=self:Text("Paladins / auras","Paladinok / aurák"),inline=true,order=10,args={}}
    for i,p in ipairs(plan.providers) do local pal=p
        providers.args["p"..i]={type="group",name=p.name,inline=true,order=i,args={
            enabled={type="toggle",name=self:Text("Managed","Kezelt"),order=1,width=0.5,disabled=blocked,get=function() return not d.excluded[pal.name] end,set=function(_,v) d.excluded[pal.name]=not v or nil;changed() end},
            aura={type="select",name=function() return __m("Aura") end,order=2,values=function() local v=self:Copy(auraValues);v[0]=self:Text("Automatic: ","Automatikus: ")..self.ppAuras[plan.auras[pal.name] or 0];return v end,disabled=function() return blocked() or pal.role=="PROT" or pal.role=="HEAL" end,
                get=function() return (pal.role=="PROT" or pal.role=="HEAL") and 1 or d.auras[scope] and d.auras[scope][pal.name] or 0 end,
                set=function(_,v) d.auras[scope]=d.auras[scope] or {};d.auras[scope][pal.name]=v~=0 and v or nil;changed() end},
            info={type="description",order=3,name=self:PaladinAddonBadge(p).."\n"..self:PaladinAddonDescription(p).."\n"..(p.reported and (self.ppAuras[plan.auras[p.name] or 0].." | "..self:Text("PallyPower: ","PallyPower: ")..(self.ppAuras[self:PaladinMatrixData(plan).auras[p.name] or 0] or "?")) or self:PaladinCapabilityNote(p))}
        }}
    end;args.providers=providers
    local classes={type="group",name=self:Text("Blessings by class","Blessingek classonként"),childGroups="tree",order=11,args={}}
    for i,r in ipairs(plan.players) do local player=r
        local group=classes.args[r.class]
        if not group then group={type="group",name=r.class,order=self.ppClasses[r.class],args={}};classes.args[r.class]=group end
        local lines={self:Text("Local plan | PP = received PallyPower assignment", "Helyi terv | PP = fogadott PallyPower-kiosztás")}
        for _,p in ipairs(plan.providers) do if p.enabled then
            local b=r.assigned[p.name] or 0
            lines[#lines+1]=p.name..": "..self.ppBlessings[b]..(self.raidSetup and "" or " | PP: "..(self.ppBlessings[self:PaladinActual(p,r)] or "?"))
        end end
        if #r.missing>0 then lines[#lines+1]=self:Text("Uncovered: ","Nem lefedett: ")..table.concat(r.missing,", ") end
        for b,a in pairs(r.alternatives or {}) do lines[#lines+1]=self.ppBlessings[b]..string.format(": %.1f vs %.1f",a.blessingValue,a.value).." | "..(a.replaces and self:Text("maintained equivalent","biztosított helyettesítés") or self:Text("blessing is stronger","a blessing erősebb")) end
        if r.role=="UNKNOWN" then lines[#lines+1]=self:Text("Unknown role: verified class/spec needs are retained. Select the role to refine priority.","Ismeretlen szerep: az igazolt class/spec igények megmaradnak. Szerepválasztással pontosíthatod a sorrendet.") end
        r.planInfo=table.concat(lines,"\n")
        group.args["r"..i]={type="group",name=r.name.." — "..(roles[r.role] or r.role),inline=true,order=i,args={
            role={type="select",name=self:Text("Role","Szerep"),order=1,values=roles,disabled=function() return blocked() or player.role=="PROT" and player.observedTank end,
                get=function() return d.roles[player.name] or "AUTO" end,set=function(_,v) d.roles[player.name]=v~="AUTO" and v or nil;changed() end},
            preferred={type="select",name=self:Text("First blessing","Elsődleges blessing"),order=2,disabled=function() return blocked() or player.role=="PROT" end,
                values=function() local v={[0]=self:Text("Automatic","Automatikus")};for _,b in ipairs(self:PaladinWanted(player,player.role)) do v[b]=self.ppBlessings[b] end;return v end,
                get=function() if player.role=="PROT" then return 4 end;for _,b in ipairs(self:PaladinWanted(player,player.role)) do if b==d.preferred[player.name] then return b end end;return 0 end,
                set=function(_,v) d.preferred[player.name]=v~=0 and v or nil;changed() end},
            plan={type="description",name=table.concat(lines,"\n"),order=3}
        }}
    end;args.classes=classes
    -- Class tabs keep the full roster visible without a single-player selector.
    local compact={type="group",name=self:Text("Players / exceptions","Játékosok / kivételek"),order=11,childGroups="tab",args={}}
    local data=self:PaladinMatrixData(plan)
    local priorityTree={type="group",name=self:Text("Class blessing priority","Class blessingprioritás"),order=8,childGroups="tree",args={intro={type="description",name=self:Text("Priority 1 first, then the next uncovered blessing. Four capable paladins cover all four blessings. Class Greater defaults are shared; individual overrides are explicit exceptions.","Első az 1. prioritás, majd a következő hiányzó blessing. Négy megfelelő paladin mind a négy blessinget lefedi. A Greater classalap közös; egyéni felülírás csak kifejezett kivétel."),order=0}}}
    for class,cid in pairs(self.ppClasses) do local cls=class;local exists=false;local protect=false
        for _,r in ipairs(plan.players) do if r.class==class then exists=true;if r.role=="PROT" then protect=true end end end
        if exists then local fixed=protect;local leaf={type="group",name=class,order=cid,args={}}
            for index=1,4 do local position=index
                leaf.args["priority"..index]={type="select",name=self:Text("Priority ","Prioritás ")..index,order=index,width=1,values=function() local choices={};for b=1,4 do if not fixed or position==1 and b==4 or position>1 and b~=4 then choices[b]=self.ppBlessings[b] end end;return choices end,
                    get=function() return self:PaladinClassWanted(cls,plan.players,d)[position] end,disabled=function() return blocked() or fixed and position==1 end,
                    set=function(_,value) if blocked() or fixed and (position==1 and value~=4 or position>1 and value==4) then return end
                        local list=self:PaladinClassWanted(cls,plan.players,d);for i,b in ipairs(list) do if b==value then list[i],list[position]=list[position],list[i];break end end;d.classPriorities=d.classPriorities or {};d.classPriorities[cls]=list;changed()
                    end}
            end
            leaf.args.reset={type="execute",name=self:Text("Class defaults","Classalap visszaállítása"),order=5,disabled=blocked,func=function() d.classPriorities[cls]=nil;changed() end}
            priorityTree.args[class]=leaf
        end
    end
    args.classPriorities=priorityTree
    for i,r in ipairs(plan.players) do local player=r;local cid=self.ppClasses[r.class]
        local group=compact.args[r.class]
        if not group then group={type="group",name=r.class,order=cid,args={}};compact.args[r.class]=group end
        local row={type="group",inline=true,name=r.name,order=i,args={}}
        if r.class=="PALADIN" and r.role=="PROT" then
            row.args.sanctuary={type="description",order=0,name=self:Text("Keep one Sanctuary on this tank. Greater Sanctuary has priority.","A tankpaladinon maradjon legalább egy Sanctuary. A Greater Sanctuary az elsődleges.")}
        end
        row.args.role=classes.args[r.class].args["r"..i].args.role;row.args.role.width=0.8
        row.args.preferred=classes.args[r.class].args["r"..i].args.preferred;row.args.preferred.width=0.8
        row.args.evidence={type="description",order=90,name=player.planInfo}
        for n,p in ipairs(plan.providers) do local pal=p
            row.args["pp"..n]={type="select",name=pal.name,order=10+n,width=0.9,
                values=function() return {[0]=self:Text("Off","Kikapcsolva"),[2]="Might",[3]="Kings",[1]="Wisdom",[4]="Sanctuary"} end,
                sorting={0,2,3,1,4},
                disabled=function() return not self:CanEditPaladinCell(pal.name) end,
                get=function() return self:EffectivePaladinBlessing(data,pal.name,cid,player.name) end,
                set=function(_,v) self:EditPaladinCell(plan,pal.name,cid,player.name,false,v) end}
        end
        group.args["r"..i]=row
    end
    local matrix=self:PaladinMatrixOptions(plan)
    local sanct={};for _,p in ipairs(plan.providers) do if p.enabled and p.bless[4] then sanct[#sanct+1]=p.name end end
    matrix.args.sanctuary={type="description",order=0.5,name="Sanctuary: "..(#sanct>0 and table.concat(sanct,", ") or self:Text("No known provider. Talent data or a direct capability report can establish Sanctuary; in a sample, select Protection on Player / exceptions.","Nincs ismert kiosztó. Sanctuary talentadatból vagy közvetlen képességjelentésből állapítható meg; mintában a Játékos / kivételek lapon választhatsz Protection szerepet."))}
    matrix.args.status=args.status;matrix.args.status.order=-4
    matrix.args.scope=args.scope;matrix.args.scope.order=-3
    matrix.args.apply=args.apply;matrix.args.apply.order=-2
    matrix.args.apply.name=self:Text("Apply automatic plan","Automatikus terv alkalmazása")
    matrix.args.apply.disabled=function() return not self.raidSetup and not self:PaladinWriteGate(true) end
    matrix.args.apply.func=function() if self.raidSetup then self.raidSetup.ppMatrix=nil else self:ApplyPaladinPlan(false,nil,true) end;self.ppViewDirty=true;self:RefreshUI(true) end
    matrix.args.refresh=args.refresh;matrix.args.refresh.order=-1
    args.status=nil;args.scope=nil;args.apply=nil;args.classes=nil
    classes=compact
    providers.inline=nil;providers.childGroups="tree"
    for _,row in pairs(providers.args) do row.inline=nil end
    args.note=nil
    local basic={type="group",name=self:Text("Automatic setup","Automatikus beállítás"),order=1,args={}}
    for _,key in ipairs({"enabled","automatic","priority","gaps"}) do basic.args[key]=args[key];args[key]=nil end
    args.basic=basic;coverage.inline=nil
    local summary=self:Text("LIVE RAID", "ÉLES RAID")
    if GetNumRaidMembers()==0 then summary=GetNumPartyMembers and GetNumPartyMembers()>0 and "PARTY" or "SOLO" end
    if self.raidSetup then summary=self:GroupRosterLabel()..": "..self.raidSetup.size end
    for _,tab in ipairs({matrix,classes,basic,providers,coverage}) do tab.args.rosterStatus={type="description",order=-10,name=summary.." | "..#plan.players..self:Text(" players, "," játékos, ")..#plan.providers.." paladin"} end
    return {type="group",name=function() return __m("PallyPower") end,order=3.5,childGroups="tab",args={matrix=matrix,classes=classes,settings={type="group",name=self:Text("Planning","Tervezés"),order=20,childGroups="tab",args=args}}}
end

function M:OpenPaladinWindow()
    if InCombatLockdown()then self.pendingPaladinWindow=true;return false end
    local f=self:OpenWorkspace("paladins",self.title.." - PallyPower",function()return M:PaladinOptions()end,1120,680,"paladins")
    if not f then return false end
    if not f.mrcPaladinMove then
        local b=CreateFrame("Button",nil,f);b:SetSize(74,22);b:SetPoint("TOPRIGHT",f,"TOPRIGHT",-45,-6);self:StyleButton(b);b:SetText(self:Text("Move","Mozgatás"));b:SetScript("OnClick",function()M:MovePanel("paladins")end);f.mrcPaladinMove=b
    end
    self:SelectWorkspaceGroup("paladins","matrix");return true
end
