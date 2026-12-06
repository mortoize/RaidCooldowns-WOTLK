local M=MortoizesRaidCooldowns
local colors={available="|cff86ce9b",partial="|cffd7b56d",missing="|cffe19292",unknown="|cff76b8e7"}
local signs={available="+",partial="~",missing="-",unknown="?"}
local specs={HOLY=1,PROT=2,RET=3,BALANCE=1,FERAL=2,RESTO=3,ENH=2,ELEMENTAL=1,DISC=1,SHADOW=3,ARMS=1,FURY=2,BLOOD=1,FROST=2,UNHOLY=3,ASSASSINATION=1,COMBAT=2,SUBTLETY=3,ARCANE=1,FIRE=2,AFFLICTION=1,DEMO=2,DESTRUCTION=3,BEAST=1,MM=2,SURVIVAL=3}
function M:CompositionStateLabel(state)
    return self:Text(({available="Available",partial="Weaker variant",missing="Missing",unknown="Unknown"})[state],({available="Megvan",partial="Gyengébb változat",missing="Hiányzik",unknown="Ismeretlen"})[state])
end
function M:CompositionTalent(r,source,planned)
    local t=source.talent;if not t then return true,source.quality end
    if planned then return nil end
    if self.raidSetup then
        local tab=specs[r.spec]
        if r.class=="PRIEST" and r.spec=="HOLY" then tab=2 elseif r.class=="WARRIOR" and r.spec=="PROT" then tab=3 elseif r.class=="MAGE" and r.spec=="FROST" then tab=3 end
        if tab then return tab==t.tab,source.quality end
        return nil
    end
    local amount
    if r.name==UnitName("player") then
        local cache=self.compositionTalentRead
        amount=cache and cache[t.spell]
        if amount==nil then amount=self:TalentRank(t.spell);if cache then cache[t.spell]=amount end end
    else
        local info=r.inspect
        if not info or not info.ranks or not info.stamp or math.abs(time()-info.stamp)>300 or info.state=="M" then return nil end
        amount=tonumber(info.ranks:match(";"..t.tab..":"..t.row..":"..t.col..":(%d+);")) or 0
    end
    if not amount or amount==0 then return false end
    return true,source.quality+(amount<t.rank and 1 or 0)
end
function M:CompositionPet(r,source,planned)
    if not source.pets then return true end
    if planned then return nil end
    if self.raidSetup then return nil end
    local unit=r.unit;local pet=unit=="player" and "pet" or unit and unit:gsub("^(raid)(%d+)$","raidpet%2"):gsub("^(party)(%d+)$","partypet%2")
    local family=pet and UnitCreatureFamily and UnitCreatureFamily(pet)
    if not family then return nil end
    for _,name in ipairs(source.pets) do if family==name then return true end end
    return false
end
function M:BuildComposition(context)
    local planned=context and context.planned
    local roster,caps
    if planned then roster=context.roster or {};caps={} else roster,caps=self:SetupData() end
    local result={effects={},cooldowns={},sample=not planned and self.raidSetup~=nil,planned=planned and true or nil,label=context and context.label};local seen={}
    local learned={}
    if not planned and not self.raidSetup then learned=self.ownDefinitionClass==select(2,UnitClass("player")) and self.ownSpellRanks or self:LearnedPaladinSpells() end
    self.compositionTalentRead={}
    for _,category in ipairs(self.compositionCatalog) do
        local row={id=category.id,name=category.name,kind=category.kind,providers={},unknown={},sources=category.sources,status="missing"};local byName={};local best=1000
        for _,source in ipairs(category.sources) do for _,r in pairs(roster) do if (planned or r.online) and r.class==source.class then
            local known,quality=self:CompositionTalent(r,source,planned);local pet=self:CompositionPet(r,source,planned)
            if not planned and not self.raidSetup and r.name==UnitName("player") and not source.talent and not source.pets then
                local learnedRank=learned[GetSpellInfo(source.id)]
                known=learnedRank~=nil;if learnedRank and learnedRank<(source.spellRank or 1) then quality=(quality or source.quality)+1 end
            end
            if known and pet then
                local p=byName[r.name];if not p then p={name=r.name,spells={}};byName[r.name]=p;row.providers[#row.providers+1]=p end
                p.spells[source.name]=true;best=math.min(best,quality or source.quality)
            elseif known==nil or pet==nil then row.unknown[r.name]=true end
        end end end
        table.sort(row.providers,function(a,b) return a.name<b.name end)
        if #row.providers>0 then row.status=best>category.best and "partial" or "available"
        elseif next(row.unknown) then row.status="unknown" end
        row.planned=planned;result.effects[#result.effects+1]=row;seen[row.id]=row
    end
    for family,a in pairs(self.abilities) do if family~="DG" and family~="SELF_SELFLOH" and not seen[a.cast] then
        local recovery=family=="REBIRTH" or family=="SOULSTONE" or family=="ANKH"
        seen[a.cast]=true;local row={id="ability:"..family,name=self.warningNames[family] or self:FamilyName(family),kind=recovery and "Combat Res" or "Cooldowns & abilities",providers={},unknown={},sources={{name=self:FamilyName(family)}},status="missing",
            note=family=="SOULSTONE" and self:Text("Prepare Soulstone before death; this is not an in-combat resurrection cast.","Soulstone előkészítés halál előtt; nem harc közben castolható feltámasztás.") or family=="ANKH" and self:Text("Self-resurrection only.","Kizárólag saját feltámadás.") or nil}
        for guid,r in pairs(roster) do if (planned or r.online) and self:AbilityClassAllowed(a,r.class) then local c=caps[guid] and caps[guid][family]
            if planned then
                local base={HW=true,REBIRTH=true,SOULSTONE=true,ANKH=true,MD=true,TOT=true,INN=true,LOH=true,BATTLESHOUT=true,COMMANDSHOUT=true,MANASPRING=true,FW=true,TREMOR=true}
                if base[family] then c={known=true,source="planned",stamp=GetTime()} end
            end
            if c and c.known and (planned or self.raidSetup or c.source~="estimated" and c.source~="catalog" and GetTime()-(c.stamp or 0)<=(c.source=="observed" and c.cd+20 or 25)) then row.providers[#row.providers+1]={name=r.name,spells={[self:FamilyName(family)]=true}}
            elseif not c or c.source=="estimated" or c.source=="catalog" or GetTime()-(c.stamp or 0)>25 then row.unknown[r.name]=true end
        end end
        if #row.providers>0 then row.status="available" elseif next(row.unknown) then row.status="unknown" end
        row.planned=planned;result.cooldowns[#result.cooldowns+1]=row
    end end
    self.compositionTalentRead=nil;table.sort(result.cooldowns,function(a,b) return a.name<b.name end);return result
end
function M:CompositionDetail(row,limit)
    local lines={colors[row.status]..(row.planned and self:Text("Planned: ","Tervezett: ") or "")..self:CompositionStateLabel(row.status).."|r | "..#row.providers.." provider"}
    if row.note then lines[#lines+1]=row.note end
    for i,p in ipairs(row.providers) do if not limit or i<=limit then local names={};for s in pairs(p.spells) do names[#names+1]=s end;table.sort(names);lines[#lines+1]="|cff76b8e7"..p.name.."|r: "..table.concat(names,", ") end end
    if limit and #row.providers>limit then lines[#lines+1]="+"..(#row.providers-limit)..self:Text(" providers in tooltip"," provider a tooltipben") end
    local unknown={};for name in pairs(row.unknown) do unknown[#unknown+1]=name end;table.sort(unknown)
    if #unknown>0 then local total=#unknown;if limit then while #unknown>limit do table.remove(unknown) end end;lines[#lines+1]=self:Text("Unconfirmed talent / pet: ","Nem ismert talent / pet: ")..table.concat(unknown,", ")..(total>#unknown and " (+"..(total-#unknown)..")" or "") end
    if #row.providers==0 and #unknown==0 then lines[#lines+1]=self:Text("No provider in this composition.","Nincs provider ebben a compban.") end
    return table.concat(lines,"\n")
end
function M:CompositionSettings()
    self.db.composition=self.db.composition or {enabled=false,scale=1,x=0,y=40,showCooldowns=false}
    local d=self.db.composition
    if d.minimapIcon==nil then d.minimapIcon=true end
    if not self:Finite(d.minimapAngle) then d.minimapAngle=195 end
    d.minimap=d.minimap or {}
    return self.db.composition
end
function M:ToggleComposition()
    self.compositionContext=nil;local d=self:CompositionSettings();d.enabled=not d.enabled;self:UpdateCompositionPanel(true)
end
function M:PlaceCompositionMinimap()
    local b=self.compositionMinimap
    -- An external minimap button bar owns its own anchors after reparenting.
    if not b or not Minimap or b:GetParent()~=Minimap then return end
    local d=self:CompositionSettings();local angle=math.rad(d.minimapAngle)
    d.minimap.minimapPos=d.minimapAngle
    if self.compositionMinimapLibrary then
        if not self.compositionMinimapLibrary.disabled then self.compositionMinimapLibrary:Refresh("MRC_RaidComposition",d.minimap);b:SetFrameLevel(Minimap:GetFrameLevel()+8) end
        return
    end
    b:ClearAllPoints();b:SetPoint("CENTER",Minimap,"CENTER",math.cos(angle)*(Minimap:GetWidth()/2+4),math.sin(angle)*(Minimap:GetHeight()/2+4))
    b:SetFrameLevel(Minimap:GetFrameLevel()+8)
end
function M:CreateCompositionMinimap()
    local d=self:CompositionSettings()
    local broker=LibStub and LibStub("LibDataBroker-1.1",true)
    local icons=LibStub and LibStub("LibDBIcon-1.0",true)
    if broker and icons then
        if icons.disabled then return end
        local name="MRC_RaidComposition"
        local object=broker:GetDataObjectByName(name) or broker:NewDataObject(name,{type="launcher",label="Raid Cooldowns",icon="Interface\\AddOns\\Mortoizes_RaidCooldowns\\Media\\RaidTools.tga"})
        object.label="Raid Cooldowns"
        object.OnClick=function(button,mouse) M:ClickCompositionLauncher(button,mouse) end
        object.OnTooltipShow=function(tooltip) M:CompositionLauncherTooltip(tooltip) end
        d.minimap.minimapPos=d.minimapAngle
        if not icons:IsRegistered(name) then
            -- Create once even when initially hidden; visibility is applied below
            -- before the next rendered frame, without deferred duplicate launchers.
            local hide=d.minimap.hide;d.minimap.hide=false;icons:Register(name,object,d.minimap);d.minimap.hide=hide
        end
        local b=icons.GetMinimapButton and icons:GetMinimapButton(name) or icons.objects and icons.objects[name]
        if not b then return end
        self.compositionMinimapLibrary=icons;self.compositionLauncher=object
        return b
    end
    -- Older DBM installations may omit broker libraries. Match the original
    -- minimap launcher geometry instead of applying a rectangular panel skin.
    local b=CreateFrame("Button","MRC_CompositionMinimap",Minimap);b:SetSize(31,31);b:SetFrameStrata("MEDIUM")
    b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetTexture("Interface\\AddOns\\Mortoizes_RaidCooldowns\\Media\\RaidTools.tga")
    b:SetScript("OnEnter",function(button) if not button.dragging then GameTooltip:SetOwner(button,"ANCHOR_LEFT");M:CompositionLauncherTooltip(GameTooltip);GameTooltip:Show() end end)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    return b
end
function M:UpdateCompositionMinimap()
    if not Minimap or not self.db then return end
    local d=self:CompositionSettings();local b=self.compositionMinimap
    if not b then
        b=self:CreateCompositionMinimap();if not b then return end;self.compositionMinimap=b
        self:StyleCompositionLauncher(b);b:RegisterForClicks("LeftButtonUp","RightButtonUp","MiddleButtonUp");b:RegisterForDrag("LeftButton")
        b:SetScript("OnClick",function(button,mouse) M:ClickCompositionLauncher(button,mouse) end)
        b:SetScript("OnDragStart",function(button)
            if InCombatLockdown() or button:GetParent()~=Minimap then return end
            button.dragging=true;button.isMoving=true;button.icon:SetTexCoord(0,1,0,1);if GameTooltip then GameTooltip:Hide() end;button:SetScript("OnUpdate",function(icon)
                if icon:GetParent()~=Minimap then icon.dragging=nil;icon.isMoving=nil;icon.icon:SetTexCoord(0,1,0,1);icon:SetScript("OnUpdate",nil);return end
                local cx,cy=Minimap:GetCenter();if not cx or not cy then return end
                local x,y=GetCursorPosition();local scale=Minimap:GetEffectiveScale()
                if x and y and scale and scale>0 then M:CompositionSettings().minimapAngle=math.deg(math.atan2(y/scale-cy,x/scale-cx));M:PlaceCompositionMinimap() end
            end)
        end)
        b:SetScript("OnDragStop",function(button) if button.dragging then button.suppressClickUntil=GetTime()+.1 end;button.dragging=nil;button.isMoving=nil;button.icon:SetTexCoord(0,1,0,1);button:SetScript("OnUpdate",nil) end)
        b:SetScript("OnHide",function(button) button.dragging=nil;button.isMoving=nil;button.icon:SetTexCoord(0,1,0,1);button:SetScript("OnUpdate",nil) end)
        Minimap:HookScript("OnSizeChanged",function() M:PlaceCompositionMinimap() end);Minimap:HookScript("OnShow",function() M:PlaceCompositionMinimap() end)
        self:PlaceCompositionMinimap()
    end
    local visible=self.db.enabled and d.minimapIcon and not (self.compositionMinimapLibrary and self.compositionMinimapLibrary.disabled) and true or false
    d.minimap.hide=not visible;d.minimap.minimapPos=d.minimapAngle
    if self.compositionMinimapLibrary then b.db=d.minimap end
    if b.launcherEnabled~=visible then b.launcherEnabled=visible;if visible then b:Show() else b:Hide() end end
end
