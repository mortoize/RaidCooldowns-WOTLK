local function __m(value)local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"];return L and L:Source(value)or value end
local M=MortoizesRaidCooldowns
local voices={none=true,defensive=true,carefly=true,tauntboss=true,dispelnow=true,targetyou=true}
local defenses={DG=true,DSAC=true,AM=true,PS=true,GS=true,HOSAC=true,LOH=true,DISP=true}
local criticalUtility={HW=true,HOP=true,HOF=true,TREMOR=true,FW=true}
local profileNames={routine={"Routine / visual","Rutin / vizuális"},defensive={"Defensive","Defensive"},danger={"Danger","Veszély"},recovery={"Combat Res / attention","Combat Res / figyelem"},resource={"Mana support","Mana támogatás"},burst={"Raid burst","Raid burst"},utility={"Mechanic utility","Mechanikai utility"},observer={"RL / visual","RL / vizuális"}}
function M:NotificationDefaults(key,family,own,predictive)
    local timed=predictive or key:match("^ability:") and predictive~=false
    local out={enabled=true,warning=true,sound=0,voice="none",bar=key:match("^buff:")~=nil,countdown=0,prewarn=false,defaultProfile="routine"}
    if not own then out.bar=false;out.defaultProfile="observer";return out end
    local pack=DBM and DBM.Options and DBM.Options.ChosenVoicePack2
    local spoken=self.db.sound and pack and pack~="None" and DBM.PlaySoundFile
    local function audio(profile,voice,sound)
        out.defaultProfile=profile
        if self.db.sound then if voice and spoken then out.voice=voice else out.sound=sound end end
    end
    if key=="utility:death"or key=="utility:healercontrol"then audio("danger","carefly",3)
    elseif family and (defenses[family] or family:match("^SELF_")) then
        audio("defensive","defensive",1);out.bar=timed and true or false;out.prewarn=out.bar;out.countdown=out.bar and self.db.sound and 3 or 0
    elseif family=="REBIRTH" or family=="ANKH" then audio("recovery",nil,2)
    elseif family=="INN" or family=="MT" or family=="HOH" or family=="SF" or family=="PLEA" or family=="TORRENT" then audio("resource",nil,1)
    elseif family=="HERO" then audio("burst",nil,1);out.bar=timed and true or false;out.prewarn=out.bar;out.countdown=out.bar and self.db.sound and 3 or 0
    elseif family and criticalUtility[family] and not key:match("^buff:") then audio("utility",nil,1)
    elseif family=="MD" or family=="TOT" or family=="HYST" then out.bar=timed and true or false
    elseif family=="SOULSTONE" then out.prewarn=true end
    return out
end
function M:CountdownMaximum()
    if DBM and DBM.GetCountSounds and DBM.Options then for _,voice in pairs(DBM:GetCountSounds()) do if voice.value==DBM.Options.CountdownVoice then return tonumber(voice.max) or 3 end end end
    return 3
end
function M:CountdownUsable(number)
    if not DBM or not DBM.PlayCountSound or DBM.Options and (DBM.Options.DontPlayCountdowns or DBM.Options.CountdownVoice=="None") then return false end
    if DBM.GetCountSounds then for _,voice in pairs(DBM:GetCountSounds()) do if voice.value==DBM.Options.CountdownVoice and voice.path and number<=(voice.max or 3) then return true end end;return false end
    return true
end
function M:ManualRequestGate(family,caster,target,now)
    self.manualSendKeys=self.manualSendKeys or {}
    for k,at in pairs(self.manualSendKeys) do if now-at>2 then self.manualSendKeys[k]=nil end end
    local key=family..":"..caster..":"..target
    if self.manualSendKeys[key] and now-self.manualSendKeys[key]<0.8 then return false end
    self.manualSendKeys[key]=now;return true
end
function M:InitNotifications()
    local d=self.db.notifications
    if type(d)~="table" then d={};self.db.notifications=d end
    d.version=2;d.own=type(d.own)=="table" and d.own or {};d.others=type(d.others)=="table" and d.others or {}
end
function M:NotificationKey(t)
    if t.notificationKey then return t.notificationKey end
    local boss=t.supportRuleId and "RaidSupport" or t.autoRule and t.autoRule.boss or self.active and self.active.boss
    return t.ruleId and boss and "rule:"..boss..":"..t.ruleId or "ability:"..(t.family or "default")
end
function M:NotificationChoices()
    local out={default=self:Text("All calls: defaults","Összes call: alapbeállítás")}
    for family in pairs(self.abilities) do out["ability:"..family]=self:FamilyName(family) end
    for id,boss in pairs(self.catalogBosses) do for _,r in ipairs(rawget(boss,"rules") or {}) do if not r.retired then out["rule:"..id..":"..r.id]=boss.name.." / "..r.label end end end
    for _,entry in ipairs(self.buffEntries or {}) do out["buff:"..entry.key]="Buff: "..entry.name end
    out["utility:prepot"]="Pre-pot";out["utility:potion"]="Combat potion";out["utility:death"]="Tank / healer death";out["utility:healercontrol"]="Healer on Bone Spike"
    return out
end
function M:NotificationPredictive(key)
    if key=="utility:prepot" or key:sub(1,5)=="buff:" then return true end
    local boss,id=key:match("^rule:(.+):([^:]+)$");local b=boss and self.catalogBosses[boss]
    if b then for _,r in ipairs(b.rules or {}) do if tostring(r.id)==id then return r.timer~=nil or r.transfer==true or r.offset and r.offset>0 or r.burst and self:BurstMode(r,self:SetupMode(boss))=="pull" end end end
    return false
end
function M:NotificationSettings(t,which)
    self:InitNotifications()
    which=which or t.notificationSide
    local own=which=="own" or which==nil and (not t.primary or t.primary==self.selfGUID)
    local side=own and "own" or "others";local key=self:NotificationKey(t)
    local family=t.family or key:match("^ability:(.+)$")
    if not family then local bid,rid=key:match("^rule:(.+):([^:]+)$");local b=bid and self.catalogBosses[bid];for _,r in ipairs(b and b.rules or {}) do if tostring(r.id)==rid then family=r.families[1];break end end end
    local predictive=t.predictive
    if predictive==nil and not key:match("^ability:") then predictive=self:NotificationPredictive(key) end
    local out=self:NotificationDefaults(key,family,own,predictive)
    local store=self.db.notifications[side]
    for _,k in ipairs({"default","ability:"..(family or "default"),key}) do if type(store[k])=="table" then for field,value in pairs(store[k]) do out[field]=value end end end
    out.sound=math.max(0,math.min(3,math.floor(tonumber(out.sound) or 0)));out.countdown=math.max(0,math.min(5,self:CountdownMaximum(),math.floor(tonumber(out.countdown) or 0)))
    if not voices[out.voice] then out.voice="none" end
    out.own=own;out.key=key;out.predictive=self:NotificationPredictive(key);if t.predictive~=nil then out.predictive=t.predictive end
    if t.notificationPreview then out.enabled=true end
    if own then
        out.enabled=true
        if not out.warning and out.sound==0 and out.voice=="none" and (not out.predictive or not out.bar and out.countdown==0) then out.warning=true;out.repaired=true end
    end
    return out
end
function M:SetNotification(key,side,field,value)
    self:InitNotifications();local store=self.db.notifications[side];if not store then return false end
    if side=="own" and field=="enabled" then return false,"own_required" end
    local before=self:Copy(store[key]);store[key]=store[key] or {};store[key][field]=value
    local cfg=self:NotificationSettings({notificationKey=key},side)
    if side=="own" and cfg.repaired then store[key]=before;self.notificationMessage=self:Text("Keep at least one supported channel for your own call.","A saját callhoz legalább egy támogatott jelzési mód szükséges.");return false,"own_required" end
    self.notificationMessage=nil;self:StopNativeTimer();self:Dirty();return true
end
function M:NotificationLog(key,result)
    if self.simulation then key="TEST:"..key end
    local owner=MortoizesRaidCooldowns;owner.notificationLog=owner.notificationLog or {}
    local log=owner.notificationLog;log[#log+1]={at=GetTime(),key=key,result=result}
    if #log>100 then table.remove(log,1) end
end
function M:NativeBarAllowed(kind)
    local n=DBT and tonumber(DBT.numBars)
    if n and n>=12 then self:NotificationLog(kind,"dbt_reserved_capacity");return false end
    return true
end
function M:QueueNotification(text,urgent,context)
    local owner=MortoizesRaidCooldowns;owner.notificationQueue=owner.notificationQueue or {}
    local q=owner.notificationQueue
    if #q>=32 then self:NotificationLog(context.settings.key,"warning_queue_capacity");return false,"warning_queue_capacity" end
    q[#q+1]={text=text,urgent=urgent,context=context,at=GetTime()};return true,"queued"
end
function M:FlushNotifications(now)
    local q=self.notificationQueue
    if not q or #q==0 or now<(self.notificationFlushAt or 0) or now-(self.lastOwnNotification or -10)<1 then return end
    local first=table.remove(q,1)
    local task=first.context.task
    if task and (task.state=="FINAL" or task.due and now>task.due+(task.window or 4)) or not task and now-first.at>4 then self:NotificationLog(first.context.settings.key,"expired_before_submission");return end
    local text={first.text};local entries={first}
    -- Combine matching channels in one DBM message, retaining every call label.
    for i=1,2 do local next=q[1]
        if next and next.urgent==first.urgent and next.context.settings.warning==first.context.settings.warning and next.context.settings.sound==first.context.settings.sound and next.context.settings.voice==first.context.settings.voice then local e=table.remove(q,1);text[#text+1]=e.text;entries[#entries+1]=e else break end
    end
    first.context.immediate=true;local submitted,reason=self:ShowAlert(table.concat(text," / "),first.urgent,first.context);self.notificationFlushAt=now+0.7
    for _,e in ipairs(entries) do if e.context.task then local key=e.urgent and "alertNow" or "alertPre";e.context.task[key]={at=now,result=submitted and "dbm_submitted" or reason or "dbm_unavailable"} end end
end
function M:UpdateSpokenCountdown(tasks,now)
    local chosen,cfg
    if not self.prepotPull then
        for _,t in ipairs(tasks or {}) do if t.due and t.due>now and t.state~="FINAL" and not t.called and self:WatchRaidCall(t.primary) then
            local c=self:NotificationSettings(t)
            if c.enabled and c.countdown>0 and t.due-now<=c.countdown and (t.reminder or not self.TaskTankGate or self:TaskTankGate(t,now)) then
                if not chosen or c.own and not cfg.own or c.own==cfg.own and t.due<chosen.due then chosen,cfg=t,c end
            end
        end end
    end
    if not chosen then return end
    local number=math.ceil(chosen.due-now);local key=chosen.id..":"..tostring(chosen.due)..":"..number
    local options=DBM and DBM.Options
    if key~=self.lastSpokenNumber and now-(self.lastSpokenAt or -10)>=0.3 and self:CountdownUsable(number) then
        self.lastSpokenNumber=key;self.lastSpokenAt=now;DBM:PlayCountSound(number);chosen.notificationCounted=true
    end
end
function M:UpdateAllSpokenCountdowns(now,source)
    local owner=MortoizesRaidCooldowns;local tasks={};local seen={}
    if owner.presentation or owner.transferTest or owner.prepotPull or owner.toolTimers and owner.toolTimers.pull and owner.toolTimers.pull.due>now then return end
    if owner.encounterTest and owner.encounterTest.running then source=owner.encounterTest.engine end
    if source and source.simulation then
        source.lastSpokenAt=owner.lastSpokenAt;source.lastSpokenNumber=owner.lastSpokenNumber
        source:UpdateSpokenCountdown(source.tasks,now)
        owner.lastSpokenAt=source.lastSpokenAt;owner.lastSpokenNumber=source.lastSpokenNumber;return
    end
    if owner.notificationPreview then owner:UpdateSpokenCountdown({owner.notificationPreview},now);return end
    if not owner.assignmentTimersPaused then
        for _,engine in pairs({owner.active and owner,owner.groupCombat,source}) do if engine and not seen[engine] then seen[engine]=true;for _,t in ipairs(engine.tasks or {}) do tasks[#tasks+1]=t end end end
    end
    for _,t in pairs(owner.reminderCountdowns or {}) do tasks[#tasks+1]=t end
    if owner.notificationPreview then tasks[#tasks+1]=owner.notificationPreview end
    owner:UpdateSpokenCountdown(tasks,now)
end
function M:NotificationTestBlocked()
    return InCombatLockdown() or self.active~=nil or self.groupCombat~=nil or self.prepotPull~=nil or self.presentation~=nil or self.transferTest~=nil or self.encounterTest and self.encounterTest.running
end
function M:NotificationTestControl()
    local gui=LibStub and LibStub("AceGUI-3.0",true);if not gui then return end
    local kind="MRCSilentTestButton"
    if (gui:GetWidgetVersion(kind) or 0)<1 then gui:RegisterWidgetType(kind,function()
        local w=gui:Create(gui:GetWidgetVersion("Button-ElvUI") and "Button-ElvUI" or "Button");w.type=kind
        -- Keep the native widget/skin and callbacks, omit only its menu-click sound.
        w.frame:SetScript("OnClick",function(frame,...) gui:ClearFocus();frame.obj:Fire("OnClick",...) end)
        return w
    end,1) end
    return kind
end
function M:TestNotification(key,side)
    if self:NotificationTestBlocked() then return false end
    self:StopNativeTimer()
    local c=self:NotificationSettings({notificationKey=key},side);c.enabled=true
    local family=key:match("^ability:(.+)$")
    if not family then local boss,id=key:match("^rule:(.+):([^:]+)$");for _,r in ipairs(self.catalogBosses[boss] and self.catalogBosses[boss].rules or {}) do if tostring(r.id)==id then family=r.families[1];break end end end
    local label="TEST: "..(self:NotificationChoices()[key] or key)
    if key~="default" and not key:match("^ability:") and not c.predictive then
        c.bar=false;c.countdown=0
        local ok,why=self:ShowAlert(label.." - use now!",true,{settings=c,immediate=true});self:RefreshUI(true);return ok,why
    end
    local now=GetTime();local t={id="notification_preview",notificationKey=key,notificationSide=side,notificationPreview=true,predictive=true,reminder=true,primary=self.selfGUID,family=family or "DG",due=now+5,label=label,settings=c}
    self.notificationPreview=t
    if c.bar then self:StartCallTimer(1,t,label,now,c) end
    if c.prewarn and c.warning then self:ShowAlert(label.." - 5s",false,{task=t,settings=c,immediate=true}) end
    self:RefreshUI(true);return true
end
function M:UpdateNotificationPreview(now)
    local t=self.notificationPreview;if not t then return end
    if self:NotificationTestBlocked() then self:StopNativeTimer();return end
    if t.settings.bar and not t.notificationTimerSubmitted and now<t.due then self:StartCallTimer(1,t,t.label,now,t.settings) end
    if not t.called and now>=t.due then
        t.called=true;self:StopTaskTimer(t)
        self:ShowAlert(t.label.." - use now!",true,{task=t,settings=t.settings,immediate=true})
    end
    if now>t.due+2 then self:StopNativeTimer();self:RefreshUI(true) end
end
function M:NotificationInfoKey(info)
    for i=#(info or {}),1,-1 do local key=info[i]
        if key=="default" or type(key)=="string" and (key:match("^ability:") or key:match("^rule:") or key:match("^buff:") or key:match("^utility:")) then return key end
    end
    return "default"
end
function M:NotificationOptions()
    self:InitNotifications()
    local controls={
        selected={type="header",order=0,name=function(info) local key=self:NotificationInfoKey(info);return self:NotificationChoices()[key] or key end},
        message={type="description",order=1,name=function() return self.notificationMessage or self:Text("My calls remain required in Player and RL mode. Choose a task in the tree. Task -> ability -> defaults inheritance. Timed DBM test: advance warning, countdown, then use now after 5 seconds. Reactive tasks test the immediate call. No requests are sent.","Saját call Player és RL módban is kötelező. Válassz feladatot a fában. Feladat -> képesség -> alap öröklés. Időzített DBM-teszt: előjelzés, countdown, majd use now 5 másodperc után. Reaktív feladatnál azonnali callt tesztel. Nem küld kérést.") end}}
    for order,side in ipairs({"own","others"}) do local s=side
        local group={type="group",inline=true,name=s=="own" and self:Text("My calls (required)","Saját callok (kötelező)") or self:Text("Other calls / RL","Mások calljai / RL"),order=order+2,args={}}
        local function key(info) return self:NotificationInfoKey(info) end
        local function cfg(info) return self:NotificationSettings({notificationKey=key(info)},s) end
        local function reactive(info) local selected=key(info);return selected~="default" and not selected:match("^ability:") and not self:NotificationPredictive(selected) end
        local function field(k,o,kind,en,hu,values)
            group.args[k]={type=kind,name=self:Text(en,hu),order=o,width=1,values=values,get=function(info) if reactive(info) then if k=="countdown" then return 0 elseif k=="bar" or k=="prewarn" then return false end end;return cfg(info)[k] end,set=function(info,v) self:SetNotification(key(info),s,k,v);self:RefreshUI(true) end,
                disabled=function(info) return s=="others" and k~="enabled" and not cfg(info).enabled or (k=="bar" or k=="countdown" or k=="prewarn") and reactive(info) end}
        end
        if s=="others" then field("enabled",0,"toggle","Enabled","Bekapcsolva") end
        field("warning",1,"toggle","Warning","Warning");field("prewarn",2,"toggle","Advance warning","Előjelzés");field("bar",3,"toggle","Timer bar","Időzítőcsík")
        field("sound",4,"select","Sound","Hang",{[0]=self:Text("None","Néma"),[1]="DBM 1",[2]="DBM 2",[3]="DBM 3"})
        field("voice",5,"select","Voice","Voice",{none=self:Text("None","Néma"),defensive="Defensive",carefly=self:Text("Danger / be careful","Veszély / be careful"),tauntboss="Taunt boss",dispelnow="Dispel now",targetyou="Target you"})
        field("countdown",6,"range","Spoken countdown (seconds)","Beszélt visszaszámlálás (mp)")
        -- This ElvUI dialog passes range bounds directly to AceGUI. Its registry
        -- accepts functions, but the shared Slider (including MerfinPlus) does not.
        group.args.countdown.min=0;group.args.countdown.max=math.min(5,self:CountdownMaximum());group.args.countdown.step=1;group.args.countdown.bigStep=1
        group.args.countdown.desc=self:Text("0 = off. Whole seconds up to the selected DBM countdown voice's supported maximum. Reactive calls have no countdown.","0 = kikapcsolva. Egész másodperc, a kiválasztott DBM countdown-hang támogatott maximumáig. Reaktív callnak nincs countdownja.")
        group.args.inheritance={type="description",order=7,name=function(info) local c=cfg(info);local profile=profileNames[c.defaultProfile] or profileNames.routine
            return (self.db.notifications[s][key(info)] and self:Text("Local override","Helyi felülírás") or self:Text("Inherited settings","Örökölt beállítások")).." | "..self:Text("Default: ","Alap: ")..self:Text(profile[1],profile[2]).." | "..self:Text("Reactive calls need an immediate channel. Voice uses the selected DBM voice pack.","Reaktív callhoz azonnali csatorna kell. Voice: a DBM-ben kiválasztott voice pack.") end}
        group.args.test={type="execute",order=8,width=1.2,dialogControl=self:NotificationTestControl(),name=function(info) return reactive(info) and self:Text("DBM test (now)","DBM-teszt (azonnal)") or self:Text("DBM test (5s)","DBM-teszt (5 mp)") end,disabled=function() return self:NotificationTestBlocked() end,func=function(info) self:TestNotification(key(info),s) end}
        group.args.stop={type="execute",order=9,dialogControl=self:NotificationTestControl(),name=self:Text("Stop test","Teszt leállítása"),disabled=function() return self.notificationPreview==nil end,func=function() self:StopNativeTimer();self:RefreshUI(true) end}
        group.args.reset={type="execute",order=10,name=self:Text("Restore inheritance","Öröklés visszaállítása"),func=function(info) self.db.notifications[s][key(info)]=nil;self:StopNativeTimer();self:RefreshUI(true) end}
        controls[s]=group
    end
    controls.testStatus={type="description",order=6,name=function() return self.notificationPreview and self:Text("Local DBM test running. Final call at the end of the 5-second bar.","Helyi DBM-teszt fut. A végső call az 5 másodperces csík végén érkezik.") or "" end}
    local args={};for k,v in pairs(controls) do args[k]=v end
    local function category(name,order) return {type="group",name=name,order=order,childGroups="tree",args={intro={type="description",name=self:Text("Select a call in this branch.","Válassz callt ebből az ágból."),order=0}}} end
    local function leaf(parent,key,name,order) parent.args[key]={type="group",name=name,order=order,args=controls} end
    leaf({args=args},"default",self:Text("Defaults","Alapbeállítás"),10)
    args.abilities=category(self:Text("Abilities by class","Spellek classonként"),11)
    args.encounters=category(self:Text("Encounters / tasks","Encounterek / feladatok"),12)
    for id,raid in pairs(self.catalogRaids) do if raid.bossIDs and not raid.navigationOnly then local zone=id
        local parent=category(raid.name,#raid.bossIDs);args.encounters.args[id]=parent
        if not self.raidModules[id] then parent.args.load={type="execute",order=1,width="full",name=self:Text("Show encounter calls","Encounter-callok megjelenítése"),disabled=function() return InCombatLockdown() end,
            func=function() self:LoadRaidModule(zone,true);self:InstallOptions();self:RefreshUI(true) end} end
    end end
    args.buffs=category(self:Text("Buff reminders","Buffjelzések"),13)
    args.utility=category(__m("Utility"),14)
    local choices=self:NotificationChoices();local sorted={};for key,name in pairs(choices) do if key~="default" then sorted[#sorted+1]={key=key,name=name} end end
    table.sort(sorted,function(a,b) return a.name<b.name end)
    for i,item in ipairs(sorted) do local key=item.key
        if key:sub(1,8)=="ability:" then
            local class=self.abilities[key:sub(9)].class;local parent=args.abilities
            parent.args[class]=parent.args[class] or category(class,self.ppClasses[class] or 20)
            leaf(parent.args[class],key,item.name,i)
        elseif key:sub(1,5)=="rule:" then
            local id=key:match("^rule:(.+):[^:]+$");local boss=self.catalogBosses[id];local raid=boss.raid or "General"
            local parent=args.encounters;parent.args[raid]=parent.args[raid] or category(self.catalogRaids[raid] and self.catalogRaids[raid].name or raid,i)
            parent=parent.args[raid];parent.args[id]=parent.args[id] or category(boss.name,i)
            leaf(parent.args[id],key,item.name:sub(#boss.name+4),i)
        elseif key:sub(1,5)=="buff:" then leaf(args.buffs,key,item.name:sub(7),i)
        else leaf(args.utility,key,item.name,i) end
    end
    args.diagnostics=category(self:Text("Diagnostics","Diagnosztika"),20)
    args.diagnostics.args.log={type="description",order=1,name=function() local out={};for i=math.max(1,#(self.notificationLog or {})-9),#(self.notificationLog or {}) do local e=self.notificationLog[i];out[#out+1]=string.format("%.1f | %s | %s",e.at,e.key,e.result) end;return table.concat(out,"\n") end}
    return {type="group",name=self:Text("Notifications","Jelzések"),order=4.9,childGroups="tree",args=args}
end
