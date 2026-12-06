-- Optional MRH v1 boundary. No network handler, automatic invite or score producer.
local M=MortoizesRaidCooldowns
local providers={}
local instanceMap={KARA="DBM-Karazhan",ZA="DBM-ZulAman",AQ20="DBM-AQ20",MC="DBM-MC",BWL="DBM-BWL",AQ40="DBM-AQ40"}
local A={schemaVersion=1};MortoizesRaidCooldownsCalendarAPI=A
local function result(ok,code,data)return {ok=ok and true or false,errorCode=code,userMessage=code or "",schemaVersion=1,data=data}end
local function provider(eventID)
 local p=providers.MRH;if not p or p.schemaVersion~=1 then return nil,"PROVIDER" end
 local snapshot=p.GetCandidateSnapshot(eventID);if not snapshot or not snapshot.ok then return nil,"PERMISSION" end;return snapshot.data
end
local function plannedID(offer)
 for _,choice in ipairs(M:PremadeSpecChoices(offer.class)) do
  local key=M:PremadeSpecKey(offer.class,offer.spec);if offer.class=="DRUID" and key=="FERALCOMBAT" then key=offer.role=="TANK" and "BEAR" or "CAT" end
  if M:PremadeSpecKey(offer.class,choice.spec)==key and (not choice.role or choice.role==offer.role) then return choice.id end
 end
end
local function publicSlot(slot,snapshot)
 for _,player in ipairs(snapshot.candidates) do if player.playerKey==slot.mainKey then
  for _,offer in ipairs(player.offers) do if offer.characterKey==slot.characterKey and offer.build==slot.build and (not slot.plannedSpec or slot.plannedSpec==plannedID(offer)) and slot.role==offer.role then
   return {playerKey=player.playerKey,mainName=player.mainName,offerID=offer.id,characterKey=offer.characterKey,characterName=offer.characterName,class=offer.class,build=offer.build,spec=offer.spec,role=slot.role,group=slot.group,position=slot.position,assist=slot.assist and true or false,mainTank=slot.mainTank and true or false,leader=slot.leader and true or false,lootMaster=slot.lootMaster and true or false}
  end end
 end end
end
function A.GetCapabilities()return result(true,nil,{version=M.version,candidateSource=true,publicationExport=true,privateImport=true,capacities={10,20,25,40}})end
function A.RegisterCandidateProvider(name,api)
 if name~="MRH" or type(api)~="table" or api.schemaVersion~=1 or type(api.GetCandidateSnapshot)~="function" then return result(false,"PROVIDER") end
 providers[name]=api;return result(true)
end
function A.ListSavedPlans(eventID)
 local snapshot,why=provider(eventID);if not snapshot then return result(false,why) end
 local list={};for id,p in pairs(M:ManagementSettings().premades) do if p.calendar and p.calendar.eventID==eventID and p.calendar.scope==snapshot.scope then list[#list+1]={id=id,name=p.name,revision=p.calendarRevision or 1} end end
 table.sort(list,function(a,b)return a.name<b.name end);return result(true,nil,list)
end
function A.PreviewCandidateUpdate(context,snapshot)
 snapshot=snapshot or provider(context.eventID);if not snapshot or snapshot.eventID~=context.eventID then return result(false,"PERMISSION") end
 local changed={};local draft=M.premadeDraft
 if draft and draft.calendar and draft.calendar.eventID==context.eventID then for _,slot in ipairs(draft.slots) do if not publicSlot(slot,snapshot) then changed[#changed+1]={slotID=slot.id,characterName=slot.characterName,reason="OFFER_WITHDRAWN_OR_CHANGED"} end end end
 return result(true,nil,{context=M:Copy(context),snapshot=M:Copy(snapshot),affected=changed})
end
function A.ApplyCandidateUpdate(preview)
 if not preview or not preview.snapshot then return result(false,"PREVIEW") end
 local fresh,why=provider(preview.context.eventID);if not fresh then return result(false,why) end
 M.calendarCandidateSnapshot=M:Copy(fresh);M.premadeCandidates=nil;M.premadeCharacters=nil
 -- Existing slots/flags remain visible; export blocks withdrawn offers until explicitly replaced.
 if M.premadeDraft and M.premadeDraft.calendar then M.premadeDraft.calendar.revisions=M:Copy(fresh.revisions);M:PremadeEdited() end
 return result(true,nil,{affected=preview.affected})
end
function A.OpenEventPremade(context)
 local snapshot,why=provider(context.eventID);if not snapshot or context.scope~=snapshot.scope then return result(false,why or "SCOPE") end
 local instance=instanceMap[context.instance] or context.instance
 if not M:ValidPremadeSize(instance,context.capacity) then return result(false,"UNSUPPORTED_MRC_INSTANCE_CAPACITY") end
 if M.premadeDraftDirty and (not M.premadeDraft or not M.premadeDraft.calendar or M.premadeDraft.calendar.eventID~=context.eventID) then return result(false,"SAVE_OR_DISCARD_CURRENT_MRC_DRAFT") end
 local current=M.premadeDraft
 if not current or not current.calendar or current.calendar.eventID~=context.eventID then
  local plans=A.ListSavedPlans(context.eventID);local chosen=plans.data and plans.data[1]
  if chosen then M:LoadPremade(chosen.id)
  else
   local draft=M:NewPremadePlan();draft.name=context.title or "MRH";draft.raid=instance;draft.size=context.capacity;draft.slots={}
   -- Select an existing matching template; never invent a second template engine.
   for id,t in pairs(M:PremadeTemplates()) do if t.raid==instance and t.size==context.capacity then draft.templateId=id;draft.templateSnapshot=M:Copy(t);draft.tanks=t.tanks;draft.healers=t.healers;draft.difficulty=t.difficulty;draft.strategy=t.strategy;break end end
   draft.calendar={provider="MRH",eventID=context.eventID,scope=context.scope,revisions=M:Copy(snapshot.revisions)}
  end
 end
 M.calendarCandidateSnapshot=M:Copy(snapshot);M.premadeCandidates=nil;M.premadeCharacters=nil
 M:OpenPremadeEditor();return result(true,nil,{planID=M.premadeDraft.id,eventID=context.eventID})
end
function A.ExportSavedPlan(eventID,planID,revision)
 local snapshot,why=provider(eventID);if not snapshot then return result(false,why) end
 local plan=M:ManagementSettings().premades[planID]
 if not plan or not plan.calendar or plan.calendar.eventID~=eventID or plan.calendar.scope~=snapshot.scope or (plan.calendarRevision or 1)~=revision then return result(false,"SAVED_PLAN_REVISION") end
 if plan.size~=snapshot.capacity or plan.raid~=(instanceMap[snapshot.instance] or snapshot.instance) then return result(false,"EVENT_CAPACITY_OR_INSTANCE_CHANGED") end
 local ok,code=M:ValidatePremade(plan);if not ok then return result(false,code) end
 local out={eventID=eventID,scope=snapshot.scope,planID=plan.id,planName=plan.name,planRevision=plan.calendarRevision or 1,capacity=plan.size,instance=plan.raid,referenceID=plan.templateId,referenceVersion=plan.templateSnapshot and (plan.templateSnapshot.version or plan.templateSnapshot.stockVersion) or 1,slots={}}
 for _,slot in ipairs(plan.slots) do local exported=publicSlot(slot,snapshot);if not exported then return result(false,"OFFER_WITHDRAWN_OR_CHANGED") end;out.slots[#out.slots+1]=exported end
 return result(true,nil,out)
end
function A.PreviewPrivateDraftImport(transfer)
 if type(transfer)~="table" or type(transfer.draft)~="table" then return result(false,"DRAFT") end
 local d=transfer.draft;local snapshot,why=provider(transfer.eventID);if not snapshot or d.eventID~=transfer.eventID or d.scope~=snapshot.scope or type(d.slots)~="table" or #d.slots>snapshot.capacity then return result(false,why or "DRAFT") end
 local seen={};for _,s in ipairs(d.slots) do if type(s)~="table" or seen[s.playerKey] or not s.offerID then return result(false,"DRAFT_SLOT") end;seen[s.playerKey]=true end
 return result(true,nil,{eventID=transfer.eventID,draft=M:Copy(d),context={eventID=transfer.eventID,scope=snapshot.scope,capacity=snapshot.capacity,instance=snapshot.instance,provider="MRH",title=d.planName}})
end
function A.ApplyPrivateDraftImport(preview)
 if M.premadeDraftDirty then return result(false,"SAVE_OR_DISCARD_CURRENT_MRC_DRAFT") end
 local valid=A.PreviewPrivateDraftImport({eventID=preview.eventID,draft=preview.draft});if not valid.ok then return valid end
 local snapshot=provider(preview.eventID);local open=A.OpenEventPremade(preview.context);if not open.ok then return open end
 local plan=M:Copy(M:PremadeDraft());plan.slots={};plan.serial=0
 for _,s in ipairs(preview.draft.slots) do
  plan.serial=plan.serial+1;plan.slots[#plan.slots+1]={id="s"..plan.serial,mainKey=s.playerKey,mainName=s.mainName,characterKey=s.characterKey,characterName=s.characterName,class=s.class,build=s.build,plannedSpec=plannedID(s),role=s.role,group=s.group,position=s.position,assist=s.assist,mainTank=s.mainTank,leader=s.leader,lootMaster=s.lootMaster}
 end
 local ok,why=M:ValidatePremade(plan);if not ok then return result(false,why) end
 for _,s in ipairs(plan.slots) do if not publicSlot(s,snapshot) then return result(false,"OFFER_WITHDRAWN_OR_CHANGED") end end
 M.premadeDraft=plan;M:PremadeEdited();return result(true)
end
function A.OpenInvitePreparation(context)
 local snapshot,why=provider(context.eventID);if not snapshot then return result(false,why) end
 local export=A.ExportSavedPlan(context.eventID,context.planID,context.revision);if not export.ok then return export end
 if M.premadeDraftDirty then return result(false,"SAVE_OR_DISCARD_CURRENT_MRC_DRAFT") end
 M:LoadPremade(context.planID);M.calendarCandidateSnapshot=M:Copy(snapshot);M.premadeCandidates=nil;M.premadeCharacters=nil;M:OpenInvitePanel();return result(true) -- NEVER StartPremade.
end
local originalCandidates=M.GRMPremadeCandidates
local originalNew,originalLoad=M.NewPremadePlan,M.LoadPremade
function M:NewPremadePlan()
 local leavingEvent=self.premadeDraft and self.premadeDraft.calendar or self.calendarCandidateSnapshot
 local p=originalNew(self);if leavingEvent then self.premadeCandidates=nil;self.premadeCharacters=nil;self.calendarCandidateSnapshot=nil end;return p
end
function M:LoadPremade(id)
 local wasEvent=self.premadeDraft and self.premadeDraft.calendar or self.calendarCandidateSnapshot
 local ok=originalLoad(self,id);if ok and (wasEvent or self.premadeDraft and self.premadeDraft.calendar) then self.premadeCandidates=nil;self.premadeCharacters=nil;self.calendarCandidateSnapshot=nil end;return ok
end
function M:GRMPremadeCandidates()
 local p=self.premadeDraft
 if not p or not p.calendar then return originalCandidates(self) end
 local snapshot=self.calendarCandidateSnapshot
 if not snapshot or snapshot.eventID~=p.calendar.eventID then return {},"Refresh MRH candidate data" end
 if self.premadeCandidates then return self.premadeCandidates end
 local groups,characters={},{}
 for _,player in ipairs(snapshot.candidates) do
  local g={key=player.playerKey,mainKey=player.playerKey,mainName=player.mainName,characters={}};local byKey={}
  for _,o in ipairs(player.offers) do
   local c=byKey[o.characterKey]
   if not c then c={key=o.characterKey,name=o.characterName,shortName=o.characterName,class=o.class,specs={},scores={},metrics={},sources={},online=false};byKey[c.key]=c;characters[c.key]=c;g.characters[#g.characters+1]=c end
   c.specs[o.build]=o.spec;local obs=o.observation;if obs then c.scores[o.build]=obs.gs;c.metrics[o.build]={value=obs.gls,modelVersion=obs.modelVersion,stamp=obs.observedAt,source=obs.source};c.sources[o.build]={spec=obs.source,gs=obs.source,gls=obs.source} end
  end
  if #g.characters>0 then groups[#groups+1]=g end
 end
 self.premadeCandidates=groups;self.premadeCharacters=characters;return groups
end
local originalSave=M.SavePremade
function M:SavePremade()
 local p=self:PremadeDraft()
 if p.calendar then
  local snapshot,why=provider(p.calendar.eventID);if not snapshot then return false,why end
  for _,s in ipairs(p.slots) do if not publicSlot(s,snapshot) then self.managementStatus="Offer withdrawn or changed; refresh MRH";return false,self.managementStatus end end
  local previous=self:ManagementSettings().premades[p.id];p.calendarRevision=(previous and previous.calendarRevision or 0)+1
 end
 return originalSave(self)
end
