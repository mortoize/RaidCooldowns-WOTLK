local M=MortoizesRaidCooldowns
local W=type(LibStub)=="table" and LibStub.GetLibrary and LibStub:GetLibrary("LibMortoizeWhisper-1.0",true)
if not W then return end
M.whisper=W
-- Read-only view: help must not initialize/migrate saved management settings.
local function settings()
    local d=M.db and M.db.raidManagement
    return type(d)=="table" and type(d.invites)=="table" and d.invites or {}
end
local function token()
    local p=settings()
    if p.password~=nil then return p.password end
    local word,code=W:Trim(p.word),W:Trim(p.code)
    if word=="inv" and code=="" or word=="" and code=="" then return "+" end
    return word~="" and word..(code~="" and " "..code or "") or code
end
local function audience(ctx)
    if ctx.localOnly then return true end
    if not ctx.character or (M.WrathIsIgnored and M:WrathIsIgnored(ctx.character)or not M.WrathIsIgnored and IsIgnored and IsIgnored(ctx.character))then return false end
    local p=settings()
    if p.whisper==false then return false end
    local member,friend
    if GetNumGuildMembers and GetGuildRosterInfo then
        for i=1,GetNumGuildMembers(true) do
            local n,_,rank,level=GetGuildRosterInfo(i)
            if n and n:lower()==ctx.character:lower() then
                member={rank=rank or 99,level=tonumber(level)}
            end
        end
    end
    if M.WrathFriendInfo then friend=M:WrathFriendInfo(ctx.character)
    elseif GetNumFriends and GetFriendInfo then
        for i=1,GetNumFriends() do local n,level=GetFriendInfo(i);if n and n:lower()==ctx.character:lower() then friend={level=tonumber(level)} end end
    end
    local allowed=p.anyone==true or p.guild~=false and member and (not p.rankFilter or p.ranks and p.ranks[member.rank+1]) or p.friends and friend
    local level=member and member.level or friend and friend.level
    if not allowed or (p.minimumLevel or 1)>1 and (not level or level<p.minimumLevel) then return false end
    if M.premadeSession then
        local found=false
        for _,slot in ipairs(M.premadeSession.plan.slots or {}) do
            if slot.characterName and M:InviteNameKey(slot.characterName)==M:InviteNameKey(ctx.character) then found=true;break end
        end
        if not found then return false end
    end
    return true
end
local p={apiVersion=1,id="invite",module="MRC",version=M.version,
    title={enUS="Raid invitation",huHU="Meghívás"},token=token,visible=audience,executeHidden=true}
p.status=function()
    if not M.db or not M.db.enabled then return "unavailable" end
    if W:TokenConflict(token()) then return "restricted","RESERVED_TOKEN" end
    return M.autoInviteEnabled and "ready" or "inactive"
end
p.stamp=function() return tostring(token()).."/"..tostring(M.autoInviteEnabled).."/"..tostring(W.settings.publishInviteWord).."/"..tostring(not M.InviteGuildFresh or M:InviteGuildFresh()) end
p.helpWhenUnavailable=true
p.topics={"conditions","states"}
p.help=function(ctx,topic)
    if topic and topic~="conditions" and topic~="states" then return {W:T("Topic not found. Use ?help invite.","Nincs ilyen téma. Használd: ?help invite.",ctx.language)} end
    if topic=="conditions" then return {
        W:T("The organizer starts AutoInvite in MRC. The exact invitation word, enabled whisper channel, allowed guild rank/friends/audience and minimum level are checked.","Az AutoInvite-ot a szervező indítja az MRC-ben. A pontos meghívási szó, az engedélyezett whispercsatorna, guildrang/barátok/kérdezők és minimum szint ellenőrzött.",ctx.language),
        W:T("An active Premade accepts its selected characters only. Native invite rights, combat, group membership and free raid places are checked again before sending.","Az aktív Premade csak a kiválasztott karaktereit fogadja. Küldés előtt újra ellenőrzi a natív meghívási jogot, combatot, csoporttagságot és szabad raidhelyet.",ctx.language),
        W:T("A custom word is private unless the organizer explicitly shares it with eligible requesters. Help does not start AutoInvite or queue an invitation.","Az egyedi szó privát, amíg a szervező kifejezetten meg nem osztja az engedett kérdezőkkel. A súgó nem indít AutoInvite-ot és nem tesz meghívást sorba.",ctx.language)} end
    if topic=="states" then return {
        W:T("Waiting for guild data is temporary; the current request has a bounded wait. Full means waiting for a raid place; invited means a native invitation was sent, not that the player joined.","A guildadatra várás átmeneti; az aktuális kérés csak korlátozott ideig vár. A full szabad raidhelyre várást jelent; az invited elküldött natív meghívás, nem csatlakozás.",ctx.language),
        W:T("Joined is observed membership. Cancelled, rejected or unconfirmed needs the organizer. Stopping AutoInvite cancels unsent work; it is not replayed after restart.","A joined megfigyelt csoporttagság. Cancelled, rejected vagy unconfirmed esetén a szervező segít. Az AutoInvite leállítása törli az el nem küldött munkát; újraindításkor nem ismétli meg.",ctx.language)} end
    if not M.autoInviteEnabled then return {
        W:T("The organizer must start AutoInvite in MRC. No stopped request is saved for later.","Az AutoInvite-ot a szervezőnek kell indítania az MRC-ben. Leállított állapotban a kérés nem marad későbbre.",ctx.language),
        "?help invite conditions | ?help invite states"} end
    local word=token()
    local fresh=not M.InviteGuildFresh or M:InviteGuildFresh()
    local share=ctx.localOnly or word=="+" or W.settings.publishInviteWord==true and fresh
    return {share and W:T("Send exactly: ","Pontosan ezt küldd: ",ctx.language)..word or W:T("Ask the raid organizer for the invitation word.","A meghívási szót a raid szervezőjétől kérd.",ctx.language),
        W:T("AutoInvite is active; current sender, raid and capacity checks still apply.","Az AutoInvite aktív; a küldő-, raid- és létszámfeltételek továbbra érvényesek.",ctx.language),
        "?help invite conditions | ?help invite states"}
end
p.execute=function(ctx,root,arg,text) M:HandleInviteChat("WHISPER",text,ctx.character) end
W:RegisterProvider(p);M.whisperProvider=true
local original=M.InviteReport
function M:InviteReport(name,channel,status,reason)
    local key=self:InviteNameKey(name);local previous
    for _,row in ipairs(self.inviteActivity or {}) do if row.key==key then previous={channel=row.channel,status=row.status,reason=row.reason};break end end
    original(self,name,channel,status,reason)
    local source=channel or previous and previous.channel
    if source~="WHISPER" or previous and previous.status==status and previous.reason==reason then return end
    if status=="WAITING" then
        W:Notice(name,reason=="full" and W:T("Your invitation is waiting for a free raid place.","A meghívásod szabad raidhelyre vár.") or W:T("Your invitation request is waiting for verified guild data.","A meghívási kérésed igazolt guildadatra vár."))
    elseif status=="REJECTED" or status=="UNCONFIRMED" or status=="CANCELLED" then
        W:Notice(name,W:T("The invitation could not be completed. Ask the raid organizer.","A meghívás nem teljesült. Kérj segítséget a raid szervezőjétől."))
    end
end
