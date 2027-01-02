local M=MortoizesRaidCooldowns
local fights={
    LichKing={npc=37698,name="Shambling Horror",seconds={[72143]=6,[72146]=5,[72147]=5,[72148]=5}},
    Saviana={npc=39747,name="Saviana",seconds={[78722]=10}},
    Gluth={npc=15932,name="Gluth",seconds={[28371]=8}},
    NorthrendBeasts={npc=34797,name="Icehowl",seconds={[66759]=15,[67657]=15,[67658]=15,[67659]=15}}
}
local function matches(g,f)
    return type(g)=="string" and g:sub(1,5):upper()=="0XF13" and tonumber(g:sub(7,12),16)==f.npc
end
local function unitOf(m,g)
    for _,unit in ipairs({"target","focus","mouseover","boss1","boss2","boss3","boss4"}) do
        if UnitGUID(unit)==g then return unit end
    end
    for _,r in pairs(m.roster) do if r.unit and UnitGUID(r.unit.."target")==g then return r.unit.."target" end end
end
local function alive(m,g)
    local r=m.roster[g]
    return r and r.online and not r.dead and r.class=="HUNTER" and (not r.level or r.level>=60)
end
local function label(m,g,f,index,mark)
    local unit=unitOf(m,g)
    local icon=unit and GetRaidTargetIndex and GetRaidTargetIndex(unit) or mark
    local suffix=unit and (unit=="target" or unit=="focus" or unit=="mouseover") and " ("..unit..")" or ""
    return f.name.." #"..index..(icon and icon>0 and " |TInterface\\TargetingFrame\\UI-RaidTargetingIcon_"..icon..":14|t" or "")..suffix
end
local function candidates(m,s,except)
    local list,rank={},{}
    local i=0
    for name in s.cfg.order:gmatch("[^,%s]+") do i=i+1;rank[name]=i end
    for g,r in pairs(m.roster) do
        if alive(m,g) and not s.cfg.exclude[r.name] and g~=except then list[#list+1]=g end
    end
    table.sort(list,function(a,b)
        local an,bn=m.roster[a].name,m.roster[b].name
        local ar,br=rank[an] or 999,rank[bn] or 999
        if ar==br then return an<bn end
        return ar<br
    end)
    return list
end
local function available(m,s,g,now,target)
    if not alive(m,g) or (s.ready[g] or 0)>now then return false end
    local c=m:MagicCapability(g,now)
    if c and (c.H==0 or c.ready>now) then return false end
    for id,t in pairs(s.open) do if id~=target and t.primary==g and not t.stop and now<t.untilAt then return false end end
    return true
end
local function choose(m,s,g,now,except)
    local all=candidates(m,s)
    local taken={}
    for other,who in pairs(s.preferred) do if other~=g and s.live[other] then taken[who]=true end end
    if not s.preferred[g] then
        for _,who in ipairs(all) do if not taken[who] then s.preferred[g]=who;break end end
    end
    local ready={}
    for i,who in ipairs(all) do
        if who~=except and available(m,s,who,now,g) then
            local cost=who==s.preferred[g] and 0 or (taken[who] and 300 or i==3 and s.fight.npc==37698 and 50 or 100)+i
            ready[#ready+1]={guid=who,cost=cost}
        end
    end
    table.sort(ready,function(a,b)return a.cost<b.cost end)
    return ready[1] and ready[1].guid,ready[2] and ready[2].guid
end
local function localReady(g)
    local name=GetSpellInfo(19801)
    if not name or IsSpellKnown and not IsSpellKnown(19801) or GetInventoryItemID and not GetInventoryItemID("player",18) then return false end
    if HasFullControl and not HasFullControl() or IsUsableSpell and not IsUsableSpell(name) then return false end
    local start,duration,on=GetSpellCooldown(19801)
    if on==0 or duration and duration>1.6 and start and start+duration>GetTime() then return false end
    local u=unitOf(M,g)
    return not u or not IsSpellInRange or IsSpellInRange(name,u)~=0
end
local function show(m,s,g,stage,index,primary,backup,mark,untilAt,now,serial)
    m.tranqViews=m.tranqViews or {}
    if stage~='TANK' then m.tranqViews[g]=nil end
    if stage=="STOP" or (s.stopped[g] or 0)>now then return end
    local me=m.selfGUID;local r=m.roster[me]
    if not r then return end
    local mine=me==primary
    local danger=stage=="TANK" or stage=="GAP"
    if danger then
        if not (m:IsCoordinator() or r.role=="TANK" or r.mainTank or r.role=="HEAL" or r.role=="HEALER") then return end
    elseif not mine and me~=backup and not m:IsCoordinator() then return end
    local target=label(m,g,s.fight,index,mark)
    local action=stage=="TANK" and m:Text("Frenzy – defend the tank","Frenzy – tankvédelem")
        or stage=="GAP" and m:Text("No Tranq – defend the tank","Nincs Tranq – tankvédelem")
        or stage=="PRE" and m:Text("Tranq soon","Tranq hamarosan")
        or mine and m:Text("TRANQ NOW","TRANQ MOST")
        or me==backup and m:Text("Tranq standby","Tranq tartalék")
        or "Tranq – "..(m.roster[primary] and m.roster[primary].name or "?")
    local urgent=mine and stage=="NOW"
    if urgent and not localReady(g) then
        if m:IsCoordinator() then s.reject=serial else m:MagicSend("ZN|"..serial.."|"..g,true) end
        return
    end
    local text=action.." – "..target
    if danger or mine then m:ShowAlert(text,danger or urgent)
    elseif m:IsCoordinator() then m:Print(text) end
    if not danger and (mine or me==backup) then
        m.tranqViews[g]={text=text,label=target,urgent=urgent,expires=untilAt}
    end
end
local function send(m,s,t,stage,now)
    s.serial=s.serial+1;t.serial=s.serial
    local u=unitOf(m,t.guid)
    local mark=u and GetRaidTargetIndex and GetRaidTargetIndex(u) or 0
    local left=math.max(0,math.ceil((t.untilAt-now)*10))
    m:MagicSend(table.concat({"ZT",m.active.coordinatorEpoch or m.epoch or 0,s.serial,m.active.boss,
        math.floor((now-m.active.started)*10),t.guid,t.spell,t.index,stage,t.primary or "-",t.backup or "-",mark,left},"|"),true)
    show(m,s,t.guid,stage,t.index,t.primary,t.backup,mark,t.untilAt,now,t.serial)
    local r=m.roster[t.primary]
    if stage=="NOW" and r and s.cfg.whisper and not m:MagicCapability(t.primary,now) and t.primary~=m.selfGUID and SendChatMessage then
        SendChatMessage("MRC – Tranquilizing Shot: "..s.fight.name.." #"..t.index..(mark>0 and " {rt"..mark.."}" or ""),"WHISPER",nil,r.name)
    end
end
local function state(m)
    local a=m.active
    if not a or not fights[a.boss] or m.raidSetup or m.simulation or not m.db.enabled or not m.db.automatic then return end
    local s=m.tranqState
    if not s or s.pull~=a or s.leader~=m.leaderGUID then
        local cfg=m:MagicSettings(a.boss,a.mode)
        s={pull=a,leader=m.leaderGUID,cfg=cfg,fight=fights[a.boss],open={},ready={},index={},live={},preferred={},stopped={},serial=0,count=0,seen={}}
        m.tranqState=s;m.tranqViews=nil
    end
    return s
end
function M:ReceiveTranq(a,now)
    local s=state(self)
    if not s or #a~=13 or a[4]~=self.active.boss or not matches(a[6],s.fight) then return false end
    for _,i in ipairs({2,3,5,7,8,12,13}) do if not a[i]:match("^%d+$") or #a[i]>12 then return false end end
    local seq,age,g,id,index,stage=tonumber(a[3]),tonumber(a[5]),a[6],tonumber(a[7]),tonumber(a[8]),a[9]
    local mark,left=tonumber(a[12]),tonumber(a[13])
    if not s.fight.seconds[id] and not (self.active.boss=="LichKing" and id==28747 and stage=="TANK") then return false end
    if not ({STOP=true,PRE=true,NOW=true,GAP=true,TANK=true})[stage] or mark>8 or left>155 or index>100 or seq<=(s.seen[g] or 0) then return false end
    if self.active.coordinatorEpoch and tonumber(a[2])~=self.active.coordinatorEpoch or math.abs(now-self.active.started-age/10)>3 then return false end
    if stage=="NOW" and not self.roster[a[10]] then return false end
    s.seen[g]=seq
    show(self,s,g,stage,index,a[10],a[11],mark,now+left/10,now,seq)
    return true
end
local function finish(m,s,t,reason,now,actor)
    s.open[t.guid]=nil
    if not t.stop then send(m,s,t,"STOP",now) end
    if t.pre then return end
    local a=m.active
    a.tranq=a.tranq or {}
    if #a.tranq<80 then a.tranq[#a.tranq+1]={target=t.guid,spell=t.spell,primary=t.primary,original=t.original,actor=actor,reason=reason,time=now} end
    if actor and actor==t.primary and reason=="DISPEL" then
        m:PublishResult({id="tranq"..t.serial,family="TRANQ",primary=actor,target=t.guid,cast=t.cast,due=t.at,window=t.untilAt-t.at,
            result="SUCCESS",resultRevision=1,reason="TRANQUILIZING_SHOT",finished=now,autoRule={label=s.fight.name.." #"..t.index,instruction="Tranquilizing Shot"},
            evidence={{event="SPELL_DISPEL",spell=19801,time=now,source=actor,target=t.guid}}})
    end
end
local function promote(m,s,t,now)
    if t.stop or t.pre or t.gap or t.untilAt<=now then return end
    local old=t.primary;t.original=t.original or old
    local nextOne=not t.promoted and choose(m,s,t.guid,now,old)
    t.promoted=true;t.primary=nextOne or nil;t.backup=nil;t.cast=nil;t.gap=not t.primary
    send(m,s,t,t.gap and "GAP" or "NOW",now)
end
function M:TranqDecline(a,g,now)
    local s=self.tranqState;local t=s and s.open[a[3]]
    if not self.db.enabled or self.raidSetup or self.simulation or not self.db.automatic or not self:IsCoordinator() or not t or s.pull~=self.active or t.primary~=g or tonumber(a[2])~=t.serial or t.cast then return false end
    promote(self,s,t,now);return true
end
function M:TranqEvent(event,source,target,spell,extra,now)
    local s=state(self);if not s then return end
    local f=s.fight;local leader=self:IsCoordinator()
    if leader and not s.cfg.tranq then return end
    if event=="SPELL_CAST_SUCCESS" and (spell==19801 or spell==23989) and self.roster[source] then
        s.ready[source]=now+(spell==19801 and 8 or 0)
        if spell==23989 and self.magicPeers then self.magicPeers[source]=nil end
        if source==self.selfGUID then self.nextMagicReport=now+.2 end
        local t=s.open[target]
        if spell==19801 and t and t.primary==source then t.cast=now end
        return
    end
    local pre=event=="SPELL_CAST_START" and f.seconds[spell]
    local g=pre and source or target
    if not matches(g,f) then return end
    local t=s.open[g]
    local death=event=="UNIT_DIED" or event=="UNIT_DESTROYED"
    local removed=event=="SPELL_AURA_REMOVED" and f.seconds[spell]
    local dispel=event=="SPELL_DISPEL" and f.seconds[extra]
    local applied=(event=="SPELL_AURA_APPLIED" or event=="SPELL_AURA_REFRESH") and f.seconds[spell]
    if death or removed or dispel then
        s.stopped[g]=now+.4;if self.tranqViews then self.tranqViews[g]=nil end
        if death then s.live[g]=nil;s.preferred[g]=nil end
        if not t then return end
        if death then finish(self,s,t,"CANCELLED",now)
        elseif dispel and t.spell==extra then finish(self,s,t,spell==19801 and source==t.primary and "DISPEL" or "OTHER_DISPEL",now,source)
        elseif removed and t.spell==spell and not t.stop then t.stop=now;send(self,s,t,"STOP",now) end
        return
    end
    if applied or pre then s.stopped[g]=nil end
    if not leader then return end
    if t and t.primary==source and spell==19801 and (event=="SPELL_MISSED" or event=="SPELL_DISPEL_FAILED" and extra==t.spell) then promote(self,s,t,now);return end
    local frenzy=spell==28747 and event=="SPELL_AURA_APPLIED" and f.npc==37698
    local summon=event=="SPELL_SUMMON" and spell==70372 and f.npc==37698
    if not (pre or applied or frenzy or summon) then return end
    if not s.index[g] and s.count>=100 then return end
    if not s.index[g] then s.count=s.count+1;s.index[g]=s.count end
    s.live[g]=true
    if summon then choose(self,s,g,now);return end
    if frenzy then send(self,s,{guid=g,index=s.index[g],spell=spell,untilAt=now+3},"TANK",now);return end
    if t and t.stop then finish(self,s,t,"REMOVED",now);t=nil end
    if t and not t.pre then
        if applied then t.untilAt=now+f.seconds[spell] end
        return
    end
    if pre and t then return end
    local primary,backup=choose(self,s,g,now)
    t={guid=g,index=s.index[g],spell=spell,primary=primary,backup=backup,at=now,untilAt=now+(pre and 2 or f.seconds[spell]),pre=pre,gap=not primary}
    s.open[g]=t
    if pre and not primary then return end
    send(self,s,t,pre and "PRE" or primary and "NOW" or "GAP",now)
end
function M:TranqTick(now)
    local s=self.tranqState
    if not s or s.pull~=self.active or s.leader~=self.leaderGUID or not self.db.automatic or not self.db.enabled then self.tranqState=nil;self.tranqViews=nil;return end
    for g,v in pairs(self.tranqViews or {}) do if now>=v.expires then self.tranqViews[g]=nil end end
    if not self:IsCoordinator() then return end
    for g,t in pairs(s.open) do
        if t.stop then
            if now>=t.stop+.45 then finish(self,s,t,"REMOVED",now) end
        elseif now>=t.untilAt then finish(self,s,t,"EXPIRED",now)
        elseif not t.pre and not t.gap then
            if s.reject==t.serial or not alive(self,t.primary) then promote(self,s,t,now)
            elseif now>=(t.cast and t.cast+.7 or t.at+1) and not t.promoted and now>=(t.check or 0) then
                t.check=now+.3
                local unit=unitOf(self,g)
                if unit and UnitGUID(unit)==g then
                    local a,visible=self:ReadyBuffSnapshot({unit=unit,online=true})
                    if visible and UnitGUID(unit)==g and a[t.spell] then promote(self,s,t,now) end
                end
            end
        end
    end
end
