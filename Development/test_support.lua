local M=MortoizesRaidCooldowns
M.frame.scripts.OnEvent(M.frame,"ADDON_LOADED","Mortoizes_RaidCooldowns")
local checks=0;local function check(v,msg) checks=checks+1;assert(v,msg) end
local map={player="A",raid1="A",raid2="S",raid3="D",raid4="T",raid5="H",raid6="Z",raid7="U"}
UnitGUID=function(u) return map[u] end
local hp={T=100,U=100,H=100};local mana={H=100,Z=100}
local buffs={};local visible=true
UnitIsVisible=function() return visible end
UnitHealth=function(u) return hp[map[u]] or 100 end;UnitHealthMax=function() return 100 end
UnitPower=function(u) return mana[map[u]] or 100 end;UnitPowerMax=function() return 100 end;UnitPowerType=function() return 0 end
UnitBuff=function(u,i)
 local b=buffs[map[u]] and buffs[map[u]][i]
 if b then return "Aura",nil,nil,b.charges,nil,nil,nil,b.caster,nil,nil,b.spell end
end
M.roster={A={name="Alpha",class="PALADIN",unit="raid1",subgroup=1,online=true},S={name="Shaman",class="SHAMAN",unit="raid2",subgroup=1,online=true,role="HEAL"},D={name="Druid",class="DRUID",unit="raid3",subgroup=2,online=true},T={name="Tank",class="WARRIOR",unit="raid4",subgroup=1,online=true,role="TANK"},H={name="Healer",class="PRIEST",unit="raid5",subgroup=1,online=true,role="HEAL"},Z={name="Damage",class="MAGE",unit="raid6",subgroup=1,online=true},U={name="OtherTank",class="WARRIOR",unit="raid7",subgroup=2,online=true,role="TANK"}}
M.selfGUID="A";M.leaderGUID="A";M.caps={}
M:WritePolicyCell("raidManaTargets",M:RuleStorageKey("RaidSupport",4),"2",{Druid="Healer"})
local function capabilities()
 for _,v in ipairs({{"A","LOH"},{"S","ES"},{"S","MT"},{"D","INN"}}) do local a=M.abilities[v[2]];M:SetCapability(v[1],v[2],true,now,a.cd,now,"reported") end
end
local function start(id)
 if M.active then M:EndPull("TEST",now) end
 now=now+30;M.nextSupport=0;capabilities()
 for _,guid in ipairs({"T","U"}) do for _,d in ipairs(M.personalDefenses.WARRIOR) do M:StoreTankDefense(guid,d,{known=true,ready=now+120,active=0,stamp=now}) end end
 for _,r in ipairs(M.supportBoss.rules) do M:SetRaidActive("RaidSupport",r.id,r.id==id) end
 M:BeginAutomatic("Festergut",4,now,epoch)
end
local function recent()
 for i=#M.tasks,1,-1 do if M.tasks[i].supportRuleId then return M.tasks[i] end end
end
start("1");M:UpdateSupport(now)
local t=recent();check(not t,"Earth Shield maintenance retired")
check(not M:RuleEnabled(M.supportBoss.rules[1],4,true),"retired shield task cannot be enabled")
local count
buffs={};hp.T=100;hp.U=100;mana.H=20
start("2");M:UpdateSupport(now);t=recent()
check(t and t.family=="INN" and t.primary=="D" and t.target=="Healer","lowest observed low-mana healer receives Innervate")
check(type(M.outbox[1])=="function" and M.outbox[1](now):find("|Healer|",1,true),"urgent support includes concrete recipient")
count=#M.tasks;now=now+1;M:UpdateSupport(now);check(#M.tasks==count,"mana trigger is latched")
start("2");M.caps.D.INN.ready=now+180;M:UpdateSupport(now);t=recent()
check(t and t.family=="MT" and t.primary=="S","same subgroup can receive Mana Tide fallback")
start("2");M.caps.D.INN.ready=now+180;M.roster.S.subgroup=2;M:UpdateSupport(now)
check(not recent(),"Mana Tide cannot be assigned across subgroups")
M.roster.S.subgroup=1
start("2");buffs.H={{spell=29166,charges=0,caster="raid3"}};M:UpdateSupport(now)
check(not recent(),"existing Innervate prevents redundant mana cooldown")
buffs={};mana.H=100;mana.Z=10
start("2");M:UpdateSupport(now);check(not recent(),"low mana DPS is not automatically treated as healer")
M:EndPull("TEST",now);M:SetRuleSetting("raidTargets","RaidSupport","2","Damage");M:BeginAutomatic("Festergut",4,now,epoch);M.nextSupport=0;M:UpdateSupport(now)
check(not recent(),"mana support never treats an explicitly selected DPS as healer")
M:EndPull("TEST",now);M:SetRuleSetting("raidTargets","RaidSupport","2",nil)
-- Exercise the actual configurable UI threshold, not a hard-coded critical-mana value.
local manaOption=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args.assignments.args.boss_RaidSupport.args.task_2.args.threshold
for _,threshold in ipairs({20,30,40}) do
 if M.active then M:EndPull("TEST",now) end
 manaOption.set(nil,threshold)
 check(M:SupportThreshold(M.supportBoss.rules[2])==threshold,"configured mana threshold persists: "..threshold)
 mana.H=threshold+1;mana.Z=100;buffs={};start("2");M:UpdateSupport(now)
 check(not recent(),"no mana call above threshold: "..threshold)
 mana.H=threshold;now=now+1;M:UpdateSupport(now);local call=recent()
 check(call and call.target=="Healer" and call.family=="INN","mana call exactly at threshold: "..threshold)
 check(M:WarningText(call,true,now)=="Innervate on Healer!","English warning identifies healer")
 local count=#M.tasks;mana.H=threshold-1;now=now+1;M:UpdateSupport(now)
 check(#M.tasks==count,"no repeated call below threshold")
 mana.H=threshold+10;now=now+1;M:UpdateSupport(now)
 check(call.state=="FINAL" and call.reason=="SUPPORT_CONDITION_RECOVERED","recovery cancels pending request")
 now=now+21;capabilities();mana.H=threshold;M:UpdateSupport(now)
 check(recent()~=call and recent().target=="Healer","later low-mana episode rearms")
end
M:EndPull("TEST",now);manaOption.set(nil,30);M:SetRuleSetting("raidThresholds","RaidSupport","2",nil)
start("3");hp.T=20;M:UpdateSupport(now);t=recent()
check(t and t.family=="LOH" and t.primary=="A" and t.target=="Tank","low tank health triggers LoH")
M:Observe({time=now,event="SPELL_CAST_SUCCESS",spell=48788,source="A",target="T"})
check(t.state~="FINAL","LoH cast alone is not successful healing evidence")
M:Observe({time=now,event="SPELL_HEAL",spell=48788,source="A",target="U"})
check(t.state~="FINAL","wrong recipient heal does not complete task")
M:Observe({time=now,event="SPELL_HEAL",spell=48788,source="A",target="T"})
check(t.result=="SUCCESS" and t.reason=="OBSERVED_HEAL","observed matching LoH heal completes task")
start("3");hp.T=20;M:UpdateSupport(now);local pending=recent()
check(pending and pending.window==5,"instant LoH has a response window, not a fake aura duration")
hp.T=80;M:UpdateSupport(now+1)
check(pending.state=="FINAL" and pending.reason=="SUPPORT_CONDITION_RECOVERED","recovered target cancels an unfulfilled heal request")
hp.T=20
start("3");visible=false;M:UpdateSupport(now);check(not recent(),"unobservable health does not trigger")
visible=true;hp.T=0;M:UpdateSupport(now+1);check(not recent(),"dead target is not a heal assignment")
hp.T=20;M.roster.T.dead=true;M:UpdateSupport(now+2);check(not recent(),"roster death respected")
M.roster.T.dead=false
start("3");M.caps.A.LOH.known=false;M:UpdateSupport(now);check(not recent(),"no known ready external means no fabricated call")
M:EndPull("TEST",now);M:LoadRaidSetup(25);local oldTasks=M.tasks;M:UpdateSupport(now+100)
check(M.tasks==oldTasks and not M.active,"sample never runs state-triggered combat")
local p=ElvUI[1].Options.args.mortoizesRaidCooldowns.args.plan.args.assignments.args.boss_RaidSupport.args
check(not p.task_1 and p.task_2.args.threshold and p.task_3.args.target,"support has same per-player UI plus threshold and target")
p.task_2.args.threshold.set(nil,40);check(M:SupportThreshold(M.supportBoss.rules[2])==40 and not (M.db.raidThresholds["RaidSupport:4"] or {})["2"],"sample thresholds stay local")
p.task_2.args.threshold.set(nil,99);check(M:SupportThreshold(M.supportBoss.rules[2])==40,"invalid threshold rejected")
M.raidSetup=nil;local oldCount=#M:BuildRaidAssignments("ICC")
check(#M:BuildRaidAssignments("ICC",true)==oldCount+1,"shared support block does not invent additional boss encounters")
check(M:FamilyName("MT") and M:FamilyName("LOH"),"instant and totem ability names have cast fallback")
M.roster.H.role=nil;M.roster.H.inspect={points="57/14/0",stamp=epoch}
check(M:IsSupportHealer(M.roster.H),"fresh healer talents support original-client role detection")
M.roster.H.inspect.stamp=epoch-301;check(not M:IsSupportHealer(M.roster.H),"stale talents do not invent healer role")
local oldTalent=M.TalentRank
M.TalentRank=function(_,id) return id==20234 and 2 or 0 end
GetSpellName=function(i) return i==1 and "Spell48788" or nil end
GetGlyphSocketInfo=function(i) if i==1 then return true,2,57955 end end
GetSpellCooldown=function() return now-10,600,1 end
M.active={boss="Festergut",mode=4,started=now}
M:OwnCapabilities(now)
check(M.caps.A.LOH.known and M.caps.A.LOH.cd==660,"LoH talent and minor glyph cooldown modifiers")
check(M.caps.A.LOH.ready==now+590,"actual running cooldown read from client")
M.TalentRank=oldTalent
return checks
