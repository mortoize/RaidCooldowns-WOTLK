local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0;local function check(v,msg) checks=checks+1;assert(v,msg) end
M.roster.T.role="TANK"
local function seed(class,ready)
 M.roster.T.class=class;M.tankDefenses=M.tankDefenses or {};M.tankDefenses.T={}
 for _,d in ipairs(M.personalDefenses[class]) do M:StoreTankDefense("T",d,{known=true,ready=ready or now+120,active=0,stamp=now}) end
end
for class,list in pairs(M.personalDefenses) do
 seed(class)
 check(M:TankExternalAllowed("T",now,now,"physical"),class.." exhausted")
 local d=list[1];M.tankDefenses.T[d.id].ready=now
 local selected,reason=M:PersonalDefenseState("T",now,now,"physical")
 check(selected==d and reason=="TANK_CD_READY",class.." personal first")
 check(not M:TankExternalAllowed("T",now,now,"physical"),class.." ready suppresses external")
 M.tankDefenses.T[d.id].active=now+4
 check(select(2,M:PersonalDefenseState("T",now,now,"physical"))=="TANK_CD_ACTIVE",class.." no stacking active")
 M.tankDefenses.T[d.id].active=0;M.tankDefenses.T[d.id].ready=now+120;M.tankDefenses.T[d.id].stamp=now-11
 check(not M:TankExternalAllowed("T",now,now,"physical"),class.." stale is not exhausted")
 M.tankDefenses.T[d.id]=nil
 check(not M:TankExternalAllowed("T",now,now,"physical"),class.." missing is not exhausted")
end
seed("DEATHKNIGHT");M.tankDefenses.T.AMS.ready=now
check(M:TankExternalAllowed("T",now,now,"physical"),"AMS does not protect physical")
check(not M:TankExternalAllowed("T",now,now,"magic"),"AMS protects magic")
M.tankDefenses.T.AMS.ready=now+120;M.tankDefenses.T.RT.ready=now
check(M:TankExternalAllowed("T",now,now,"magic"),"Rune Tap is not pre-burst mitigation")
check(not M:TankExternalAllowed("T",now,now,"magic",true),"Rune Tap counted for low-health support")
M.tankDefenses.T.RT.known=false;M.tankDefenses.T.VB.known=false;M.tankDefenses.T.UA.known=false
check(M:TankExternalAllowed("T",now,now,"magic",true),"unlearned talents do not block")
check(not M:ReceiveTankDefense({"D","SW","1","0","0"},"T",now),"wrong class rejected")
check(not M:ReceiveTankDefense({"D","IBF","1","-1","0"},"T",now),"negative CD rejected")
check(not M:ReceiveTankDefense({"D","IBF","1","nan","0"},"T",now),"NaN rejected")
check(not M:ReceiveTankDefense({"D","IBF","1","0","0"},"missing",now),"non-roster rejected")
check(M:ReceiveTankDefense({"D","IBF","?","0","0"},"T",now),"uncertain report accepted as unknown")
check(not M:TankExternalAllowed("T",now,now,"magic"),"uncertain report not exhausted")
check(M:ReceiveTankDefense({"D","IBF","1","0","0"},"T",now),"own-class report accepted")
check(M.caps.T.SELF_IBF.known,"report feeds standard planner")
-- Real automatic task -> own personal spell -> native countdown and warning.
seed("DEATHKNIGHT");M:StoreTankDefense("T",M.personalDefenses.DEATHKNIGHT[1],{known=true,ready=now,active=0,stamp=now})
M:BeginAutomatic("Sindragosa",4,now,epoch)
local rule=M.catalogBosses.Sindragosa.rules[1]
local oldScan=M.EncounterUnitScan;M.EncounterUnitScan=function() return "Tank" end
local t=M:NewAutoTask(rule,now+3,"Tank",now)
check(t and t.family=="SELF_IBF" and t.primary=="T" and t.target=="Tank","automatic own IBF assignment")
check(not t.backup,"no other DK assigned a self CD on this tank")
local leader=M.selfGUID;M.selfGUID="T";M:RefreshCountdown(now)
check(M.nativeDBM.timer.active and M.nativeDBM.timer.text:find("Icebound Fortitude"),"personal spell native DBM countdown")
M:Alert(t,true)
check(nativeWarnings[#nativeWarnings].text:find("Icebound Fortitude") and nativeWarnings[#nativeWarnings].text:find("use now!"),"personal spell native DBM NOW warning")
M.selfGUID=leader
M.outbox=M.outbox or {};local sent=#M.outbox;check(M:SendAutoCall(t,now) and #M.outbox==sent+1,"personal assignment uses urgent sync")
local message=M.outbox[1](now);local fields={};for v in (message.."|"):gmatch("(.-)|") do fields[#fields+1]=v end
local savedTasks=M.tasks;M.tasks={};M.receivedVersion=nil
check(M:ReceiveAutoCall(fields,M.leaderGUID,now),"viewer receives personal assignment")
check(M.tasks[1].primary=="T" and M.tasks[1].family=="SELF_IBF","synced task retains caster and spell")
M.tasks=savedTasks
-- Fresh personal readiness closes every external warning path.
local ext={id="external",family="HOSAC",target="Tank",primary=leader,due=now+2,lead=5,window=4,state="PLANNED",autoRule=rule}
M.tasks={ext};M:RefreshCountdown(now)
check(not M.nativeDBM.timer.active,"external countdown suppressed while own ready")
local n=#nativeWarnings;M:Alert(ext,true)
check(#nativeWarnings==n and not M:SendAutoCall(ext,now),"external warning and urgent message suppressed")
M.tasks={t};M:Observe({time=now,event="SPELL_CAST_SUCCESS",source="T",target="T",spell=48792})
M:Observe({time=now,event="SPELL_AURA_APPLIED",source="T",target="T",spell=48792})
M:Evaluate(t,t.due+t.window)
check(t.result=="SUCCESS","personal success requires observed aura window")
M:EndPull("TEST",now);M.EncounterUnitScan=oldScan
-- ES only has encounter-triggered supplemental rows, never maintenance.
check(not M:RuleEnabled(M.supportBoss.rules[1],4,true),"ES maintenance cannot revive")
local es
for _,q in ipairs(M.catalogBosses.Sindragosa.rules) do if q.earthBurst then es=q end end
check(es and es.families[1]=="ES" and es.tankBurst,"ES separate burst healing row")
check(not M.abilities.PWS,"no PW:S reminder family")
-- External fallback is issued only after the relevant personal pool is exhausted.
seed("DEATHKNIGHT");M:BeginAutomatic("Sindragosa",4,now,epoch);M:OwnCapabilities(now)
M.EncounterUnitScan=function() return "Tank" end
local fallback=M:NewAutoTask(rule,now+2,"Tank",now)
check(fallback and fallback.family=="HOSAC" and fallback.primary,"known exhausted personal pool enables assigned external")
M.roster.S={name="Shaman",class="SHAMAN",unit="raid4",online=true}
M:SetCapability("S","ES",true,now,1,now,"reported")
UnitBuff=function() return nil end
local shield=M:NewAutoTask(es,now+2,"Tank",now)
check(shield and shield.primary=="S" and shield.family=="ES","burst ES assigned only with observed absent shield")
M:EndPull("TEST",now);M:BeginAutomatic("Sindragosa",4,now,epoch)
UnitBuff=function(unit,i) if unit=="raid3" and i==1 then return "Earth Shield",nil,nil,1,nil,nil,now+600,"raid4",nil,nil,49284 end end
shield=M:NewAutoTask(es,now+2,"Tank",now)
check(not shield.primary,"existing one-charge Earth Shield is not a maintenance call")
M:EndPull("TEST",now);M.EncounterUnitScan=oldScan
M:LoadRaidSetup(25)
check(M.raidSetup.caps.SAMPLE2.SELF_VB.known and not M.raidSetup.caps.SAMPLE2.SELF_UA.known and not M.raidSetup.caps.SAMPLE2.SELF_BS.known,"sample Blood talents stay internally consistent")
M.raidSetup=nil
-- Original-client spellbook and usable state, not assumed talent/spec.
local oldClass,oldGUID=UnitClass,UnitGUID
UnitClass=function() return "DK","DEATHKNIGHT" end;UnitGUID=function(u) return u=="player" and "T" or nil end
GetSpellName=function(i) return i==1 and "Spell48792" or nil end
GetSpellCooldown=function() return now-10,60,1 end
IsUsableSpell=function() return true end
M.active={boss="Sindragosa",mode=4,started=now}
M:OwnTankDefenses(now)
check(M.tankDefenses.T.IBF.known and M.tankDefenses.T.IBF.ready==now+50,"actual spellbook and cooldown")
check(not M.tankDefenses.T.VB.known and not M.tankDefenses.T.BS.known,"unlearned spec CDs remain absent")
GetSpellCooldown=function() return 0,0,1 end;IsUsableSpell=function() return false end
M:OwnTankDefenses(now)
check(not M:TankExternalAllowed("T",now,now,"magic"),"resource/stance unusability is not invented exhaustion")
UnitClass,UnitGUID=oldClass,oldGUID
return checks
