local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0
local function check(v,msg) checks=checks+1;assert(v,msg) end
M:LoadRaidSetup(25);local sample=M.raidSetup
M.raidSetup=nil;M.roster=sample.roster;M.caps=sample.caps;M.selfGUID="SAMPLE3";M.leaderGUID=M.selfGUID
local nativeGUID=UnitGUID
local currentBoss,currentRule
UnitGUID=function(unit)
 if unit=="boss1" then return string.format("0xF130%06X000001",currentRule and currentRule.npc or currentBoss and currentBoss.npcs[1] or 36626) end
 if unit=="boss1target" then return "SAMPLE1" end
 return nativeGUID(unit)
end
for _,raid in ipairs(M.raidCatalog) do for _,boss in ipairs(raid.bosses) do for mode=1,4 do
 currentBoss=boss;currentRule=nil;M.active=nil;M.autoState=nil;M.tasks={};M.outbox={};M.caps=M:Copy(sample.caps)
 if #boss.rules>0 then
  check(M:BeginAutomatic(boss.id,mode,now,epoch),"auto-start without editor/arm/share: "..boss.id)
  for _,rule in ipairs(boss.rules) do if M:RuleEnabled(rule,mode) then
   currentRule=rule
   local before=#M.tasks
   if rule.transfer then
    M:UpdateTransfers(now)
   elseif rule.manual then
    check(#M:CommandCandidates("HOF",boss.id)>0,"manual movement template has selectable casters")
   elseif rule.stage then
    local old=UnitDebuff;sample.roster.SAMPLE1.unit="raid1"
    UnitDebuff=function(u,i) if u=="raid1" and i==1 then return "Frost Breath",nil,nil,nil,nil,nil,nil,nil,nil,nil,rule.spells[1] end end
    M:StartMovementTasks(now,rule.stage);UnitDebuff=old
   elseif rule.burst and rule.burstDefault~="event" then
    M:StartBurstTasks(now,rule.burstDefault=="stage" and rule.burstValue or nil,rule.burstDefault=="manual")
   elseif rule.timer then
    local kind=rule.kind:match("^[^,]+")
    M:AutoTimer("T"..rule.id,rule.timer,10,now,boss.id,1,"begin",kind)
    local after=#M.tasks
    M:AutoTimer("T"..rule.id,rule.timer,10,now,boss.id,1,"start",kind)
    check(#M.tasks==after,"Begin/Start does not duplicate: "..boss.id..rule.id)
   else
    M:AutoCombat(rule.event,rule.sourceTarget and "SAMPLE8" or "NPC",rule.onlyTank and "SAMPLE1" or "SAMPLE8",rule.spells[1],rule.stacks or 1,now)
    if rule.parallel then M:UpdateAutoTasks(now+.31)end -- Simultaneous targets collect for 300ms.
   end
   local found=false
   for _,t in ipairs(M.tasks) do if t.autoRule==rule and t.due then
    found=true;check(t.family and M.abilities[t.family] and t.target~="event" and t.target~="tank","resolved task: "..boss.id..rule.id)
   end end
   check(found or rule.manual,"every rule has executable trigger: "..boss.id..rule.id)
  end end
  M:EndPull("TEST",now)
 end
end end end
-- Multiple same-spell DBM timers must not count cast/active as the next CD.
currentBoss=M.catalogBosses.LordMarrowgar;currentRule=nil;M:BeginAutomatic("LordMarrowgar",4,now,epoch)
M:AutoTimer("cast",69076,3,now,"LordMarrowgar",nil,"begin","cast")
check(not M.timerCounts[69076],"wrong DBM kind ignored")
M:AutoTimer("storm",69076,45,now,"LordMarrowgar",nil,"begin","cd")
check(M.timerCounts[69076]==1,"CD occurrence recognised")
M:EndPull("TEST",now)
-- A concrete target creates a concrete HoP call; never a guessed tank.
M.caps=M:Copy(sample.caps);currentBoss=M.catalogBosses.Deathbringer
M:BeginAutomatic("Deathbringer",4,now,epoch);M:AutoCombat("SPELL_AURA_APPLIED","NPC","SAMPLE8",72443,nil,now)
local hop
for _,t in ipairs(M.tasks) do if t.family=="HOP" and t.due then hop=t end end
check(hop and hop.primary and hop.target=="Mage01","Boiling Blood auto binds observed target and caster")
local n=#M.tasks;M:AutoCombat("SPELL_AURA_APPLIED","NPC","SAMPLE8",72443,nil,now);check(#M.tasks==n,"duplicate target aura deduped")
M:AutoCombat("SPELL_AURA_APPLIED","NPC","SAMPLE1",72443,nil,now);check(#M.tasks==n,"HoP never auto assigned to active tank role")
check(type(M.outbox[1])=="function" and M.outbox[1](now):sub(1,2)=="U|","targeted call goes ahead of snapshot queue")
local message=M.outbox[1](now);check(#message<=240,"urgent call fits addon channel")
-- Receive through the actual comm parser as an ordinary raid member.
M.active=nil;M.autoState=nil;M.tasks={};M.inRate={};M.receivedVersion=nil
M.selfGUID="SAMPLE8";M.observedEncounter={boss="Deathbringer",mode=4,started=now}
check(M:Receive(message,"HolyPaladin01",now),"ordinary member receives immediate concrete assignment")
check(M.tasks[1].target=="Mage01" and M.tasks[1].family=="HOP","urgent row retains family and target")
check(not M:Receive(message,"HolyPaladin01",now),"urgent replay rejected")
M.receivedVersion=nil;check(not M:Receive(message,"RetPaladin01",now),"non-leader cannot send assignments")
M.active=nil;M.observedEncounter=nil;M.receivedVersion=nil;check(not M:Receive(message,"HolyPaladin01",now),"no call outside observed encounter")
-- Cooldown and explicit talent absence must not become available because of class.
M.selfGUID=M.leaderGUID;M.caps=M:Copy(sample.caps);M.tasks={};currentBoss=M.catalogBosses.Festergut
for guid,cs in pairs(M.caps) do if cs.DG then cs.DG.known=false end end
M:BeginAutomatic("Festergut",4,now,epoch);M:AutoTimer("blight",69195,8,now,"Festergut",1,"begin","cd")
for _,t in ipairs(M.tasks) do if t.due and t.family=="DG" then check(not t.primary,"known missing talent never assigned live") end end
M:EndPull("TEST",now)
M.active={boss="Sindragosa"}
check(M:TaskInstruction({family="AM",key=70128})=="Frost Resistance Aura + Aura Mastery","remote assignment retains actual aura instruction from event key")
M.active=nil
check(not M:AcceptEncounterTimer("LordMarrowgar",69076,"active") and M:AcceptEncounterTimer("LordMarrowgar",69076,"cd"),"followers also filter same-spell non-CD timers")
-- Putricide red ooze: all four difficulty IDs bind the observed target.
for _,spell in ipairs({70672,72455,72832,72833}) do
 M.active=nil;M.autoState=nil;M.tasks={};M.outbox={};M.caps=M:Copy(sample.caps)
 M.selfGUID="SAMPLE3";M.leaderGUID=M.selfGUID;currentBoss=M.catalogBosses.Putricide
 M:BeginAutomatic("Putricide",4,now,epoch)
 local before=#M.tasks
 M:AutoCombat("SPELL_CAST_START","NPC",nil,spell,nil,now)
 check(#M.tasks==before,"red ooze cast cannot guess target")
 M:AutoCombat("SPELL_AURA_APPLIED","NPC","SAMPLE8",spell,nil,now)
 local h
 for _,task in ipairs(M.tasks) do if task.family=="HOP" and task.due then h=task end end
 check(h and h.primary and h.target=="Mage01","red ooze HoP binds real target "..spell)
 check(M:WarningText(h,true,now)=="Hand of Protection on Mage01!","red ooze named English DBM warning")
 local n=#M.tasks;M:AutoCombat("SPELL_AURA_APPLIED","NPC","SAMPLE8",spell,nil,now)
 check(#M.tasks==n,"red ooze duplicate aura does not duplicate HoP")
 M:AutoCombat("SPELL_AURA_APPLIED","NPC","UNKNOWN",spell,nil,now)
 check(#M.tasks==n,"unknown red ooze target creates no guessed HoP")
 M:EndPull("TEST",now)
end
return checks
