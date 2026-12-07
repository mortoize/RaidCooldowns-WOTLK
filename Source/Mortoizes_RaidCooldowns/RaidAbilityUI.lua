local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local colors={ready="|cff86ce9b",cooldown="|cffd7b56d",unknown="|cff76b8e7",offline="|cff888888",dead="|cffe19292"}
function M:RaidAbilityRows(personal,query)
    local roster,caps=self:SetupData();local now=GetTime();local live=not self.raidSetup and self:LiveCooldownContext();local out={};query=tostring(query or ""):lower()
    for family,a in pairs(self.abilities)do if not not a.personal==not not personal then
        local row={family=family,name=family=="DG"and self:FamilyName(family)or self.warningNames[family]or self:FamilyName(family),icon=select(3,GetSpellInfo(a.cast)),providers={},known=0,ready=0}
        for guid,r in pairs(roster)do if self:AbilityClassAllowed(a,r.class) then local c=caps[guid]and caps[guid][family]
            if c and c.known or not c and not self.raidSetup then
                local state="unknown";local remaining;if c and c.known then row.known=row.known+1 end
                if not r.online then state="offline"elseif r.dead then state="dead"elseif c and c.known then
                    if not live or now-(c.stamp or 0)<=25 and c.source~="catalog"then
                        local defense=a.personal and self.tankDefenses and self.tankDefenses[guid]and self.tankDefenses[guid][family:sub(6)]
                        if not a.personal or defense and now-(defense.stamp or 0)<=10 and not defense.uncertain and not defense.unusable then
                            remaining=math.max(0,(defense and defense.ready or c.ready or 0)-now);state=remaining>0 and "cooldown"or "ready";if state=="ready"then row.ready=row.ready+1 end
                        end
                    end
                end
                local label=M:PremadeColoredName(r.name,r.class);local suffix=remaining and remaining>0 and string.format(" %.0fs",remaining)or state=="ready"and " +"or state=="offline"and " (offline)"or state=="dead"and self:Text(" (dead)"," (halott)")or " [?]"
                row.providers[#row.providers+1]={name=r.name,label=label..colors[state]..suffix.."|r",state=state}
            end
        end end
        table.sort(row.providers,function(a,b)return a.name<b.name end)
        local matches=query==""or row.name:lower():find(query,1,true);for _,p in ipairs(row.providers)do if p.name:lower():find(query,1,true)then matches=true end end
        if #row.providers>0 and matches then out[#out+1]=row end
    end end
    table.sort(out,function(a,b)if a.name~=b.name then return a.name<b.name end;return a.family<b.family end);return out
end
function M:RaidAbilityControl(personal)
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui then return end;local kind=personal and "MRCPersonalAbilities"or "MRCRaidAbilities"
    if (gui:GetWidgetVersion(kind)or 0)<2 then gui:RegisterWidgetType(kind,function()
        local f=CreateFrame("Frame",nil,UIParent);local w={type=kind,frame=f};f.obj=w;local rows={};w.rows=rows
        local function layout()
            local width=math.max(200,f:GetWidth());local stacked=width<520;local split=stacked and width or math.min(260,width*.4);local y=0;local dataRows=M:RaidAbilityRows(personal,M.raidAbilityQuery)
            for i,data in ipairs(dataRows)do
                local row=rows[i];if not row then row=CreateFrame("Button",nil,f);rows[i]=row;row.icon=row:CreateTexture(nil,"ARTWORK");row.icon:SetPoint("TOPLEFT",row,"TOPLEFT",4,-5);row.icon:SetSize(24,24);row.name=M:EditorLabel(row,"",34,4,220,12);row.count=M:EditorLabel(row,"",34,24,220,10);row.players=M:EditorLabel(row,"",264,5,400,11);row.line=M:EditorLine(row,0,0,400)end
                row:ClearAllPoints();row:SetPoint("TOPLEFT",f,"TOPLEFT",0,-y);row:SetWidth(width);row.icon:SetTexture(data.icon);row.name:SetWidth(split-42);row.name:SetText(__m("|cffd7b56d")..data.name..__m("|r"))
                row.count:SetText(__m("|cff86ce9b")..data.ready..M:Text(" ready"," kész")..__m("|r  |  ")..data.known..M:Text(" known"," ismert"))
                local nameHeight=math.max(14,row.name.GetStringHeight and row.name:GetStringHeight()or 14)
                row.count:ClearAllPoints();row.count:SetPoint("TOPLEFT",row,"TOPLEFT",34,-nameHeight-8);row.count:SetWidth(split-42)
                row.players:ClearAllPoints();row.players:SetPoint("TOPLEFT",row,"TOPLEFT",stacked and 4 or split,stacked and(-nameHeight-29)or -5);row.players:SetWidth(stacked and width-8 or width-split-8)
                local text={};for _,p in ipairs(data.providers)do text[#text+1]=p.label end;row.players:SetText(table.concat(text,"   "))
                local playersHeight=row.players.GetStringHeight and row.players:GetStringHeight()or 28;local height=stacked and nameHeight+playersHeight+41 or math.max(44,playersHeight+12,nameHeight+26)
                row:SetHeight(height);row.line:ClearAllPoints();row.line:SetPoint("BOTTOMLEFT",row,"BOTTOMLEFT",0,0);row.line:SetWidth(width);M:EditorTip(row,data.name.."\n"..table.concat(text,"\n"));row:Show();y=y+height+3
            end
            local count=#dataRows;for i=count+1,#rows do rows[i]:Hide()end
            w:SetHeight(math.max(1,y))
        end
        w.OnAcquire=function()f:Show();layout()end;w.OnRelease=function()f:Hide()end;w.OnWidthSet=layout;w.SetText=function()layout()end
        -- AceConfig's description contract calls these on custom controls too.
        -- This table owns its profile fonts and spell images per provider row.
        w.SetFontObject=function()end;w.SetColor=function()end;w.SetImage=function()end;w.SetImageSize=function()end
        return gui:RegisterAsWidget(w)
    end,2)end;return kind
end
function M:RaidAbilityOptions()
    local args={search={type="input",name=self:Text("Ability / player","Képesség / játékos"),order=1,get=function()return M.raidAbilityQuery or ""end,set=function(_,v)M.raidAbilityQuery=v;M:RefreshUI(true)end},legend={type="description",order=2,name=self:Text("+ Ready   Seconds: cooldown   [?] Unconfirmed   Names: class colors. Availability is separate from learned capability.","+ Kész   Másodperc: CD   [?] Nem igazolt   Nevek: class-színek. A rendelkezésre állás külön állapot az ismert képességtől.")}}
    for i,personal in ipairs({false,true})do local p=personal;args[p and "personal"or "external"]={type="group",inline=true,name=p and self:Text("Personal defenses","Saját védelmek")or self:Text("Raid / external abilities","Raid / external képességek"),order=i+2,args={rows={type="description",name=function()return M:RaidOptionsText()end,order=1,width="full",dialogControl=self:RaidAbilityControl(p)}}}end
    return {type="group",name=self:Text("Raid / CDs","Raid / CD-k"),order=3,args=args}
end
