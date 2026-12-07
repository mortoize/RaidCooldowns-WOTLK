local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local blessingSpells={19742,19740,20217,20911}
local auraSpells={465,7294,19746,19876,19888,19891,32223}
function M:PaladinManualHold(sender)
    self.ppExternalHold={scope=self:PaladinScope(),sender=sender}
    self.ppQueue=nil;self.ppPending=nil;self.ppViewAt=GetTime()+0.6
end
function M:PaladinAcceptedEdit(msg,sender)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local pp=PallyPower;if not pp or not pp.CheckRaidLeader then return false end
    if not self:PaladinEditor(self:Resolve(sender)) then return false end
    local function valid(p,c,t,v,aura)
        local present=false;for _,r in pairs(self.roster) do if r.name==p and r.class=="PALADIN" then present=true end end
        if not present then return false end
        v=tonumber(v);if not v or v%1~=0 or v<0 or v>(aura and 7 or 4) then return false end
        if not aura then c=tonumber(c);if not c or c%1~=0 or c<1 or c>11 then return false end end
        if t then local found=false;for _,r in pairs(self.roster) do if r.name==t then found=true end end;if not found then return false end end
        return true
    end
    local p,c,v=msg:match("^ASSIGN (%S+) (%d+) (%d+)$")
    if p then return valid(p,c,nil,v) end
    p,v=msg:match("^AASSIGN (%S+) (%d+)$");if p then return valid(p,nil,nil,v,true) end
    p,v=msg:match("^MASSIGN (%S+) (%d+)$");if p then return valid(p,1,nil,v) end
    if msg:sub(1,8)=="NASSIGN " then
        local any=false
        for piece in (msg:sub(9).."@"):gmatch("(.-)@") do
            local who,cls,target,value=piece:match("^(%S+) (%d+) (%S+) (%d+)$")
            if not who or not valid(who,cls,target,value) then return false end;any=true
        end
        return any
    end
    if msg=="CLEAR" then return true end
    return false
end
function M:PaladinMatrixData(plan)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if self.raidSetup then
        if self.raidSetup.ppMatrix and self.raidSetup.ppMatrix.scope==nil then self.raidSetup.ppMatrix.scope=plan.scope end
        if not self.raidSetup.ppMatrix or self.raidSetup.ppMatrix.scope~=plan.scope then
            self.raidSetup.ppMatrix={scope=plan.scope,greater=self:Copy(plan.greater),normal=self:Copy(plan.normal),auras=self:Copy(plan.auras)}
        end
        return self.raidSetup.ppMatrix
    end
    return {greater=PallyPower_Assignments or {},normal=PallyPower_NormalAssignments or {},auras=PallyPower_AuraAssignments or {}}
end
function M:EffectivePaladinBlessing(data,name,cid,target)
    local value=target and data.normal[name] and data.normal[name][cid] and data.normal[name][cid][target]
    if tonumber(value) and value>0 then return value end
    return data.greater[name] and data.greater[name][cid] or 0
end
function M:PaladinCoverageSummary(plan,data)
    local out={total=#plan.players,complete=0,priorityComplete=0,expectedCount=0,missing={},providers={}}
    for _,p in ipairs(plan.providers) do out.providers[p.name]={targets=0,normal=0,greater=0}
        for _,b in pairs(data.greater[p.name] or {}) do if b>0 then out.providers[p.name].greater=out.providers[p.name].greater+1 end end
    end
    for _,r in ipairs(plan.players) do local have={};local cid=self.ppClasses[r.class]
        for _,p in ipairs(plan.providers) do local b=self:EffectivePaladinBlessing(data,p.name,cid,r.name)
            if b>0 then have[b]=true;local work=out.providers[p.name];work.targets=work.targets+1
                local n=data.normal[p.name] and data.normal[p.name][cid] and data.normal[p.name][cid][r.name]
                if n and n>0 and n~=(data.greater[p.name] and data.greater[p.name][cid] or 0) then work.normal=work.normal+1 end
            end
        end
        local missing={};for _,b in ipairs(r.wanted) do if not have[b] then missing[#missing+1]=self.ppBlessings[b] end end
        local priorityOK,anyExpected=true,false;for _,b in pairs(r.assigned or {}) do anyExpected=true;out.expectedCount=out.expectedCount+1;if not have[b] then priorityOK=false end end
        if priorityOK and anyExpected then out.priorityComplete=out.priorityComplete+1 end
        if #missing==0 then out.complete=out.complete+1 else out.missing[#out.missing+1]=r.name..": "..table.concat(missing,", ") end
    end
    return out
end
function M:PaladinClassExceptions(data,name,cid)
    local out={};local base=data.greater[name] and data.greater[name][cid] or 0
    for target,b in pairs(data.normal[name] and data.normal[name][cid] or {}) do if b>0 and b~=base then out[#out+1]={name=target,blessing=b} end end
    table.sort(out,function(a,b) return a.name<b.name end);return out
end
function M:CanEditPaladinCell(name)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    if self.raidSetup then return not InCombatLockdown() end
    if self.ppQueue then return false end
    return self:PaladinWriteGate(true) and self:CanControlPaladin(name)
end
local function tankBlessing(greater,normal,provider,tank)
    local row=normal[provider] and normal[provider][5]
    local value=row and row[tank] or 0
    if value~=0 then return value end
    return greater[provider] and greater[provider][5]
end

-- Before all spell reports arrive, a manual edit must also preserve an existing
-- Sanctuary assignment. Recovery only selects a confirmed, managed provider.
function M:MissingTankSanctuary(plan,greater,normal,tank,previous)
    if tank.class~="PALADIN" or tank.role~="PROT" then return end
    local candidate
    for _,p in ipairs(plan.providers) do
        local alreadyAssigned=previous and tankBlessing(previous.greater,previous.normal,p.name,tank.name)==4
        if p.bless[4] or alreadyAssigned then
            if tankBlessing(greater,normal,p.name,tank.name)==4 then return end
            if (alreadyAssigned or p.enabled) and (not candidate or p.name==tank.name) then candidate=p end
        end
    end
    return candidate
end

-- Native edits may already have been applied by PallyPower's parser. Restore
-- just the missing tank blessing through the ordinary pre-combat diff queue.
function M:RestoreTankSanctuary()
    if self.raidSetup or not self:PaladinWriteGate(true) then return end
    local plan=self:BuildPaladinPlan()
    local data=self:PaladinMatrixData(plan)
    local greater,normal=data.greater,data.normal
    local changed=false
    for _,tank in ipairs(plan.players) do
        local p=self:MissingTankSanctuary(plan,greater,normal,tank)
        if p and self:PaladinAutoWriter(p.guid) and self:CanControlPaladin(p.name) then
            if not changed then greater,normal=self:Copy(greater),self:Copy(normal) end
            local name=p.name
            greater[name]=greater[name] or {}
            normal[name]=normal[name] or {}
            local row=normal[name][5] or {};normal[name][5]=row
            local useGreater=p.greater[4]~=false
            local base=greater[name][5] or 0
            if base==0 and p.normal[4]~=false then
                for _,other in ipairs(plan.players) do
                    if other.class=="PALADIN" and other.name~=tank.name and (row[other.name] or 0)==0 then useGreater=false;break end
                end
            end
            if useGreater then
                if base>0 and base~=4 then
                    for _,other in ipairs(plan.players) do
                        if other.class=="PALADIN" and other.name~=tank.name and (row[other.name] or 0)==0 then row[other.name]=base end
                    end
                end
                greater[name][5]=4;row[tank.name]=nil
            else row[tank.name]=4 end
            changed=true
        end
    end
    if changed then
        plan.greater,plan.normal,plan.auras=greater,normal,data.auras
        self:ApplyPaladinPlan(false,plan,true)
    end
end
M.ppManualOrder={0,2,3,1,4}
function M:PaladinCellAllowed(plan,p,cid,target,value,data)
    return type(value)=="number" and value%1==0 and value>=0 and value<=4
end
function M:EditPaladinCell(plan,name,class,target,aura,selected)
    if not self:CanEditPaladinCell(name) then return false end
    local provider;for _,p in ipairs(plan.providers) do if p.name==name then provider=p end end;if not provider then return false end
    if aura and (provider.role=="PROT" or provider.role=="HEAL") then return false end
    local data=self:PaladinMatrixData(plan)
    local old=aura and data.auras[name] or self:EffectivePaladinBlessing(data,name,class,target)
    local value=selected
    if value==nil then
        if aura then for n=1,8 do local c=(old+n)%8;if provider.auras[c] then value=c;break end end
        else for i,b in ipairs(self.ppManualOrder) do if b==old then value=self.ppManualOrder[i%5+1];break end end end
    end
    if aura then if not provider.auras[value] then return false end
    elseif not self:PaladinCellAllowed(plan,provider,class,target,value,data) then return false end
    local changed=self:Copy(plan);changed.greater=self:Copy(data.greater);changed.normal=self:Copy(data.normal);changed.auras=self:Copy(data.auras)
    for _,p in ipairs(changed.providers) do if p.name==name then p.enabled=true;p.reported=true end end
    if aura then changed.auras[name]=value
    else
        changed.greater[name]=changed.greater[name] or {};changed.normal[name]=changed.normal[name] or {}
        local normal=changed.normal[name][class] or {};changed.normal[name][class]=normal
        local base=changed.greater[name][class] or 0
        if not target then
            changed.greater[name][class]=value;changed.normal[name][class]={}
        elseif value==0 then
            -- Native NASSIGN 0 inherits the class buff. Remove the baseline and
            -- preserve other players explicitly so this player's OFF is real.
            if base>0 then
                for _,r in ipairs(plan.players) do if self.ppClasses[r.class]==class and r.name~=target and (not normal[r.name] or normal[r.name]==0) then normal[r.name]=base end end
                changed.greater[name][class]=0
            end
            normal[target]=nil
        else normal[target]=value~=base and value or nil end
    end
    if not aura and class==5 then
        local current=self.raidSetup and plan or self:BuildPaladinPlan()
        for _,tank in ipairs(current.players) do
            if (not target or target==tank.name) and self:MissingTankSanctuary(current,changed.greater,changed.normal,tank,data) then
                self:Print(self:Text("Keep one Sanctuary assignment on ", "Legalább egy Sanctuary-kiosztás szükséges erre a tankpaladinra: ")..tank.name)
                return false
            end
        end
    end
    if self.raidSetup then
        for _,key in ipairs({"greater","normal","auras"}) do for k in pairs(data[key]) do data[key][k]=nil end;for k,v in pairs(changed[key]) do data[key][k]=v end end
        if self.SendPanelTest then self:SendPanelTest("P",{name,class or 1,target or "-",aura and 1 or 0,value}) end
    else
        self:PaladinManualHold(UnitName("player"));if not self:ApplyPaladinPlan(false,changed,true) then return false end
    end
    self.buffPlanDirty=true;self.ppViewDirty=true;self:Dirty();self:RefreshUI(true);return true
end
function M:PaladinIconControl()
    local gui=LibStub and LibStub("AceGUI-3.0",true)
    if not gui then return nil end
    local kind="MRCPaladinIcon"
    if not gui:GetWidgetVersion(kind) then gui:RegisterWidgetType(kind,function()
        local widget=gui:Create("Icon");widget.type=kind
        local label=widget.SetLabel
        widget.SetLabel=function(w,text) label(w,type(text)=="string" and text:match("^%d+ normal$") and text or nil) end
        return widget
    end,1) end
    return kind
end
function M:PaladinCell(plan,p,cid,target,aura,order)
    local function value()
        local d=self:PaladinMatrixData(plan)
        if aura then return d.auras[p.name] or 0 end
        if target then return self:EffectivePaladinBlessing(d,p.name,cid,target) end
        return d.greater[p.name] and d.greater[p.name][cid] or 0
    end
    local function spellID()
        if aura then return auraSpells[value()] end
        local data=self:PaladinMatrixData(plan)
        local normal=target and data.normal[p.name] and data.normal[p.name][cid] and data.normal[p.name][cid][target]
        local current=value()
        if not target and current==0 then local exceptions=self:PaladinClassExceptions(data,p.name,cid);if exceptions[1] then return blessingSpells[exceptions[1].blessing] end end
        return ((not normal or normal==0) and (not p.greater or p.greater[current]~=false) and self.ppGreaterSpells or blessingSpells)[current]
    end
    local function spellName()
        local id=spellID()
        return id and GetSpellInfo(id) or self:Text("No assignment","Nincs kiosztás")
    end
    local function exceptions() return not target and not aura and self:PaladinClassExceptions(self:PaladinMatrixData(plan),p.name,cid) or {} end
    return {type="execute",order=order,width=0.35,name=function() local n=#exceptions();return n>0 and n.." normal" or spellName() end,dialogControl=self:PaladinIconControl(),descStyle="tooltip",imageWidth=24,imageHeight=24,
        image=function() local id=spellID();return id and select(3,GetSpellInfo(id)) or "Interface\\Buttons\\UI-GroupLoot-Pass-Up" end,
        desc=function() local lines={spellName(),p.name.." / "..(target or aura and "Aura" or "Greater")..": "..((aura and self.ppAuras or self.ppBlessings)[value()] or "?")}
            for _,r in ipairs(exceptions()) do lines[#lines+1]="Normal: "..r.name.." - "..self.ppBlessings[r.blessing] end
            lines[#lines+1]=self:Text("Click: Off > Might > Kings > Wisdom > Sanctuary. Manual choices do not rearrange other paladins.","Kattintás: Ki > Might > Kings > Wisdom > Sanctuary. A kézi választás nem rendezi át a többi paladint.");return table.concat(lines,"\n") end,
        disabled=function() return not self:CanEditPaladinCell(p.name) or aura and (p.role=="PROT" or p.role=="HEAL") end,
        func=function() self:EditPaladinCell(plan,p.name,cid,target,aura) end}
end
function M:PaladinMatrixOptions(plan)
    local PallyPower,PallyPower_Assignments,PallyPower_NormalAssignments,PallyPower_AuraAssignments,AllPallys=self:PaladinContext()
    local args={note={type="description",order=0,name=self:Text("Rows: paladins. Columns: classes, then aura. Icons show the received PallyPower assignments; click to cycle. A Protection paladin must keep one Sanctuary assignment. Individual exceptions are on the Players tab. Automatic plan explicitly replaces manual assignments.","Sorok: paladinok. Oszlopok: classok, majd aura. A fogadott PallyPower-kiosztás ikonjai kattintással válthatók. Tankpaladinon legalább egy Sanctuary-kiosztásnak maradnia kell. Egyéni kivételek a Játékosok lapon. Az automatikus terv alkalmazása felülírja a kézi kiosztást.")}}
    local data=self:PaladinMatrixData(plan);local coverage=self:PaladinCoverageSummary(plan,data)
    args.coverage={type="description",order=0.1,name=(coverage.priorityComplete==coverage.total and coverage.expectedCount>0 and "|cff86ce9b" or "|cffe19292")..self:Text("Priority coverage: ","Prioritás szerinti lefedés: ")..coverage.priorityComplete.."/"..coverage.total.."|r | "..self:Text("All four blessings: ","Mind a négy blessing: ")..coverage.complete.."/"..coverage.total.."\n"..self:Text("Four distinct blessings for everyone when providers permit. Scarcity follows class priority; Greater is the class default. '1 normal' means one individual exception, never spell rank. Hover for its recipient and blessing.","Mindenkinek mind a négy külön blessing, ha van megfelelő provider. Hiánynál classprioritás; Greater a classalap. Az '1 normal' egyetlen egyéni kivétel, nem spell rank. Tooltipben a címzett és a blessing.")}
    if #coverage.missing>0 then args.missing={type="group",inline=true,name=self:Text("Missing assignments","Hiányzó kiosztások"),order=0.2,args={list={type="description",name=table.concat(coverage.missing,"\n"),order=1}}} end
    local heading={type="group",inline=true,name="",order=1,args={name={type="description",name=function() return __m("Paladin") end,width=0.8,order=0}}}
    local short={"War","Rog","Pri","Dru","Pal","Hun","Mag","Wlk","Sha","DK"}
    local present={};for _,r in ipairs(plan.players) do present[self.ppClasses[r.class]]=true end
    for i,name in ipairs(short) do if present[i] then local class;for c,id in pairs(self.ppClasses) do if id==i then class=c end end;local order={};for _,b in ipairs(plan.classPriorities and plan.classPriorities[class] or {}) do order[#order+1]=self.ppBlessings[b] end;heading.args["c"..i]={type="description",name=name,width=0.35,order=i,desc=table.concat(order," -> ")} end end
    heading.args.aura={type="description",name=function() return __m("Aura") end,width=0.35,order=11};args.heading=heading
    for i,p in ipairs(plan.providers) do
        local work=coverage.providers[p.name];local aura=data.auras[p.name] or 0
        local status=work.targets==0 and (aura>0 and self:Text("Aura only","Csak aura") or self:Text("No assignment","Nincs kiosztás")) or work.greater.."G / "..work.normal.."N"
        local badge=self:PaladinAddonBadge(p)
        local row={type="group",inline=true,name="",order=i+1,args={name={type="description",name=p.name..(badge~="" and "\n"..badge or "").."\n|cffabb4bf"..status.."|r",desc=self:PaladinAddonDescription(p),width=0.8,order=0}}}
        for cid=1,10 do if present[cid] then row.args["c"..cid]=self:PaladinCell(plan,p,cid,nil,false,cid) end end
        row.args.aura=self:PaladinCell(plan,p,nil,nil,true,11);args["p"..i]=row
    end
    return {type="group",name=self:Text("Assignments","Kiosztás"),order=1,args=args}
end
