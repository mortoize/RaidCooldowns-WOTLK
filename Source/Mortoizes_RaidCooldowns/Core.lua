local M={version="0.1.10-RC1",schema=1,roster={},caps={},tasks={},history={},revision=0}
MortoizesRaidCooldowns=M
M.title="|cff76b8e7Mortoize's|r |cffd7b56dRaid Cooldowns|r"
function M:Copy(v) if type(v)~="table" then return v end local t={} for k,x in pairs(v) do t[k]=self:Copy(x) end return t end
function M:Finite(n) return type(n)=="number" and n==n and n~=math.huge and n~=-math.huge end
function M:Text(en,hu) return self.db and self.db.language=="huHU" and hu or en end
function M:Dirty() self.dirty=true;self.displayRevision=(self.displayRevision or 0)+1 end
-- Input validity is separate from UI dirtiness and periodic policy resync.
function M:InvalidatePolicyInput()
    self.policyInputGeneration=(self.policyInputGeneration or 0)+1
    if self.policyRejected then self.policyDirty=true;self.policyRejected=nil end
end
function M:MarkPolicyDirty()
    self:InvalidatePolicyInput();self.policyDirty=true
end
function M:Init(db)
    if type(db)~="table" or (db.schema and db.schema>self.schema) then return nil,"future_schema" end
    if self.InitPremadeStorage then
        if GetAddOnMetadata and GetAddOnMetadata("Mortoizes_RaidCooldowns","X-MRC-Premade-Storage")~="1"then return nil,"Premade storage update requires a full client restart / Teljes kliensrestart szükséges."end
        local ok,why=self:InitPremadeStorage(db);if not ok then return nil,why end
    end
    db.assignmentView=db.assignmentView=="self" and "self" or "all"
    db.schema=1;db.language=db.language or "huHU";db.profiles=db.profiles or {};db.history=db.history or {}
    db.serial=(tonumber(db.serial) or 0)+1;db.sound=db.sound~=false;db.enabled=db.enabled~=false
    self.db=db;self.history=db.history;self.tasks={};self.active=nil;self.armed=false
    -- Runtime clocks, cooldowns and active assignments never survive reload as fresh data.
    if db.interrupted then table.insert(self.history,1,{boss=db.interrupted.boss,result="RELOAD_GAP",tasks={}});db.interrupted=nil end
    while #self.history>20 do table.remove(self.history) end
    if self.InitTemplates then self:InitTemplates() end
    if self.InitPaladins then self:InitPaladins() end
    if self.InitNotifications then self:InitNotifications() end
    if self.InitCommandPanel then self:InitCommandPanel() end
    if self.InitRaidServices then self:InitRaidServices()end
    self:Dirty();return true
end
function M:ValidateProfile(p)
    if type(p)~="table" or type(p.boss)~="string" or not p.boss:match("^[%w_%-']+$") or #p.boss>60 then return nil,"boss" end
    if not self:Finite(p.mode) or p.mode<1 or p.mode>4 or p.mode%1~=0 then return nil,"mode" end
    if type(p.rows)~="table" or #p.rows<1 or #p.rows>32 then return nil,"rows (1..32)" end
    local ids={}
    for _,r in ipairs(p.rows) do
        if type(r.id)~="string" or not r.id:match("^%w+$") or #r.id>16 or ids[r.id] then return nil,"id" end;ids[r.id]=true
        if not self.abilities[r.family] or (r.trigger~="pull" and r.trigger~="timer") then return nil,"family/trigger" end
        for _,k in ipairs({"key","occurrence","offset","window","lead"}) do if not self:Finite(r[k]) then return nil,k end end
        if r.key<0 or r.key>1000000 or r.key%1~=0 or r.occurrence<1 or r.occurrence>100 or r.occurrence%1~=0 then return nil,"trigger key/count" end
        if r.offset < -30 or r.offset>1800 or (r.trigger=="pull" and r.offset<0) or r.window<1 or r.window>40 or r.lead<0 or r.lead>30 then return nil,"time" end
        if r.window>(self.abilities[r.family].responseWindow or self.abilities[r.family].duration) then return nil,"window exceeds nominal effect duration" end
        if type(r.target)~="string" or #r.target<1 or #r.target>24 or r.target:find("[%s;|]") then return nil,"target" end
        if type(r.pin)~="string" or #r.pin>24 or r.pin:find("[%s;|]") then return nil,"pin" end
        if r.family=="DSAC" and (r.pin=="" or r.pin~=r.target) then return nil,"DSAC: pin=target required" end
        if not self.abilities[r.family].raid and r.target=="raid" then return nil,"single target required" end
    end
    return true
end
function M:ParseProfile(boss,mode,text)
    local p={boss=boss,mode=tonumber(mode),rows={}}
    for line in (text.."\n"):gmatch("(.-)\n") do
        line=line:gsub("\r","")
        if line:match("%S") then
            local a={};for v in (line..";"):gmatch("(.-);") do a[#a+1]=v:match("^%s*(.-)%s*$") end
            if #a~=10 then return nil,"10 columns: id;family;trigger;key;count;offset;window;target;pin;lead" end
            p.rows[#p.rows+1]={id=a[1],family=a[2],trigger=a[3],key=tonumber(a[4]),occurrence=tonumber(a[5]),offset=tonumber(a[6]),window=tonumber(a[7]),target=a[8],pin=a[9],lead=tonumber(a[10])}
        end
    end
    local ok,why=self:ValidateProfile(p);if not ok then return nil,why end;return p
end
function M:ProfileText(p)
    local out={};for _,r in ipairs(p.rows) do out[#out+1]=table.concat({r.id,r.family,r.trigger,r.key,r.occurrence,r.offset,r.window,r.target,r.pin,r.lead},";") end
    return table.concat(out,"\n")
end
function M:Resolve(name)
    for guid,r in pairs(self.roster) do if name==guid or name==r.name then return guid end end
    for guid,r in pairs(self.authorityRoster or {}) do if name==guid or name==r.name then return guid end end
    for guid,r in pairs(self.encounterUnits or {}) do if name==guid or name==r.name then return guid end end
end
function M:SetCapability(guid,family,known,ready,cd,now,source)
    if not self.roster[guid] or not self.abilities[family] or not self:Finite(now) or not self:Finite(ready) or not self:Finite(cd) or cd<1 or cd>1800 then return false end
    self.caps[guid]=self.caps[guid] or {}
    local old=self.caps[guid][family];source=source or "reported";known=known==true
    local inputChanged=not old or old.known~=known or old.ready~=ready or old.cd~=cd or old.stamp~=now or old.source~=source
    local changed=not old or old.known~=known or old.cd~=cd or old.source~=source or now-old.stamp>25 or
        (old.ready~=ready and not (old.ready<=now and ready<=now))
    if old then old.known=known;old.ready=ready;old.cd=cd;old.stamp=now;old.source=source
    else self.caps[guid][family]={known=known,ready=ready,cd=cd,stamp=now,source=source} end
    self.caps[guid][family].unusable=nil
    if inputChanged then self:InvalidatePolicyInput() end
    if changed then self:Dirty() end;return true
end
function M:Available(guid,family,at,now)
    local r=self.roster[guid];local c=self.caps[guid] and self.caps[guid][family]
    if not r or r.dead or not r.online then return false,"unavailable" end
    if not c or c.source=="catalog" or not c.known or c.source~="estimated" and now-c.stamp>(c.source=="observed" and c.cd+20 or 25) then return false,"unknown" end
    if c.unusable or c.ready>at then return false,"cooldown" end
    return true,c
end
