local function __m(value) local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
function M:AutoInviteConfigOptions()
    local original=self:InviteOptions();local a=original.args
    local function group(name,order,keys)local g={type="group",inline=true,name=name,order=order,args={}};for _,k in ipairs(keys)do g.args[k]=a[k]end;return g end
    return {type="group",name=function() return __m("AutoInvite") end,order=1.9,args={
        channels=group(self:Text("Channels / password","Csatornák / jelszó"),1,{"guildChat","whisper","password","note"}),
        senders=group(self:Text("Allowed senders","Engedélyezett feladók"),2,{"guild","friends","anyone","rankFilter","ranks"}),
        limits=group(self:Text("Limits","Korlátok"),3,{"minimumLevel","maximum"}),
        status={type="description",order=4,name=function()return M:ManagementSummary()end}}}
end
function M:RefreshInvitePanel()
    local f=self.inviteFrame;if not f or not f:IsShown()then return end
    f.chat:SetText(self.autoInviteEnabled and self:Text("Stop Chat AutoInvite","Chat AutoInvite leállítása")or self:Text("Start Chat AutoInvite","Chat AutoInvite indítása"))
    f.premade:SetText(self.premadeSession and self:Text("Stop Premade","Premade leállítása")or self:Text("Start saved Premade","Mentett Premade indítása"))
    local p=self:ManagementSettings().premades[self:ManagementSettings().selected or ""];f.plan:SetText(p and(p.name.." | "..#p.slots.." / "..p.size)or self:Text("Choose a saved plan","Válassz mentett tervet"))
    local d=self:InviteSettings();f.settings:SetText((d.guildChat and __m("Guild ")or "")..(d.whisper and __m("Whisper")or "").." | "..d.password..__m(" | max ")..d.maximum)
    f.status:SetText(self:ManagementSummary())
    local session=self.premadeSession;self:RefreshPremadeLoot(session)
    if f.raidStatus then
        f.raidStatus:SetText(session and('LM: '..tostring(session.effectiveLM or'-')..' | Loot: '..self:PremadeOperationText(session.lootStatus)..'\nMT: '..self:PremadeOperationText(session.mtStatus))or self:Text('Start the saved plan to apply raid roles.','A raidszerepek alkalmazásához indítsd el a mentett tervet.'))
    end
    self:PreparePremadeMT()
    if f.inputs then
        for key,input in pairs(f.inputs)do if not input:HasFocus()then input:SetText(tostring(d[key]or ""))end end
        for key,b in pairs(f.toggles)do local selected=d[key]and true or false;M:EditorSelectedRow(b,selected);b:SetText((selected and __m("[x] ")or "[ ] ")..b.caption)end
        f.ranks:SetText(self:Text("Guild ranks...","Guildrangok...")..(d.rankFilter and " *"or ""))
        f.activity:SetText(self:Text("Character / channel / state","Karakter / csatorna / állapot"))
        for i,row in ipairs(f.activityRows)do local r=(self.inviteActivity or {})[i]
            row:SetText(r and(r.name.."  |  "..tostring(r.channel or "-").."  |  "..self:InviteReason(r.reason))or "")
        end
    end
end
function M:OpenInvitePanel()
    local f=self.inviteFrame
    if not f then
        f=self:CreateReadOnlyWindow("MRC_InviteControl","AutoInvite",800,650);self.inviteFrame=f;f:SetPoint("CENTER",UIParent,"CENTER",0,0)
        self:EditorWindowStyle(f,"AutoInvite");f.inputs={};f.toggles={}
        f:HookScript('OnHide',function()M:InvalidatePremadeMT()end)
        self:EditorSection(f,"Chat AutoInvite",10,48,780,78)
        f.chat=self:EditorButton(f,"",20,65,300,function()M:ManagementAction(function()return M:SetAutoInvite(not M.autoInviteEnabled)end);M:RefreshInvitePanel()end)
        f.settings=self:EditorLabel(f,"",335,69,440)
        self:EditorLabel(f,self:Text("Session only. Saving settings never starts invitations.","Csak erre a munkamenetre. A beállítások mentése nem indít meghívást."),20,101,750)
        self:EditorSection(f,self:Text("Channels / password","Csatornák / jelszó"),10,149,380,150)
        self:EditorSection(f,self:Text("Senders / limits","Feladók / korlátok"),410,149,380,150)
        local function input(key,label,x,y,width)
            M:EditorLabel(f,label,x,y,width);local e=M:RuntimeInput(f,width,24);e:SetPoint("TOPLEFT",f,"TOPLEFT",x,-y-21);f.inputs[key]=e
            e:SetScript("OnTextChanged",function(b,user)if not user then return end;local value=b:GetText()
                if key=="password"then if #value<1 or #value>64 or value~=value:match("^%s*(.-)%s*$")or value:find("[\r\n|]")then return end
                else value=tonumber(value);if not value or value%1~=0 or value<(key=="maximum"and 2 or 1)or value>(key=="maximum"and 40 or 80)then return end end
                M:InviteSettings()[key]=value
            end)
        end
        local function toggle(key,label,x,y,width)
            local b=M:EditorListRow(f,x,y,width,25);b.caption=label;f.toggles[key]=b;b:SetScript("OnClick",function()local d=M:InviteSettings();d[key]=not d[key];M:RefreshInvitePanel()end)
        end
        input("password",self:Text("Password","Jelszó"),24,166,348)
        toggle("guildChat","Guild chat",24,226,164);toggle("whisper","Whisper",204,226,168)
        toggle("guild",self:Text("Guild members","Guildtagok"),424,166,164);toggle("friends","Friends",602,166,164)
        toggle("anyone",self:Text("Anyone with the password","Bárki a jelszóval"),424,198,342)
        input("minimumLevel",self:Text("Minimum level","Minimum szint"),424,232,100);input("maximum",self:Text("Maximum size","Max. létszám"),545,232,100)
        toggle("rankFilter",self:Text("Rank filter","Rangszűrés"),24,260,164)
        f.ranks=self:EditorButton(f,"",204,260,168,function()
            local list={};local d=M:InviteSettings();for i=1,(GuildControlGetNumRanks and GuildControlGetNumRanks()or 0)do list[#list+1]={value=i,text=(d.ranks[i]and "[x] "or "[ ] ")..GuildControlGetRankName(i)}end
            M:EditorChoice(f.ranks,M:Text("Allowed guild ranks","Engedélyezett guildrangok"),list,function(i)d.ranks[i]=not d.ranks[i];M:RefreshInvitePanel()end)
        end)
        self:EditorSection(f,self:Text("Recent requests","Legutóbbi kérések"),10,323,780,146)
        f.activity=self:EditorLabel(f,"",22,337,750);f.activityRows={}
        for i=1,5 do f.activityRows[i]=self:EditorLabel(f,"",22,358+(i-1)*20,750,11)end
        self:EditorSection(f,self:Text("Saved Premade","Mentett Premade"),10,492,780,100)
        f.plan=self:EditorButton(f,"",20,512,370,function()
            local items={};for id,p in pairs(M:ManagementSettings().premades)do items[#items+1]={text=p.name.." | "..p.size,value=id}end;table.sort(items,function(a,b)return a.text<b.text end)
            M:EditorChoice(f.plan,"Saved Premade",items,function(id)M:EditorGuard(f.plan,M.premadeDraftDirty,function()return M:SavePremade()end,function()M:LoadPremade(id);M:RefreshInvitePanel()end)end)
        end)
        f.premade=self:EditorButton(f,"",410,512,370,function()if M.premadeSession then M:StopPremade()else M:ManagementAction(function()return M:StartPremade()end)end;M:RefreshInvitePanel()end)
        f.raidStatus=self:EditorLabel(f,'',20,544,500,11);f.raidStatus:SetHeight(40)
        self:EditorButton(f,"EC: AutoInvite",20,608,150,function()M:OpenOptions("autoinvite")end)
        self:EditorButton(f,"Premade",180,608,120,function()M:OpenPremadeGroups()end)
        f.status=self:EditorLabel(f,"",316,613,465,11);f.status:SetHeight(24)
    end
    self:ShowToolWindow(f);self:RefreshInvitePanel();return true
end
