local M=MortoizesRaidCooldowns
-- One stable, named secure button. No timer or invitation callback invokes it.
local function disarm(b)
 if InCombatLockdown()then return end
 b:SetAttribute('type1',nil);b:SetAttribute('macrotext1',nil);b.prepared=nil;b:Hide()
end
local function context(self,session)
 if self.raidSetup or not self.db or not self.db.enabled or not session or(session~=self.premadeSession and session~=self.reinviteMT)or not self:CanInvitePlayers(true)or session.guild~=self:ManagementGuildKey()then return end
 local target,count=nil,0
 for _,slot in ipairs(session.plan.slots)do if slot.mainTank then count=count+1;target=slot end end
 if count>1 or target and target.role~='TANK'then return end
 local unit=target and self:InviteMemberUnit(target.characterName)
 local guid=unit and UnitGUID(unit)
 if target and(not guid or not UnitIsConnected(unit))then return end
 local name=target and UnitName(unit)
 if name and(not name:match('^[^%s;|%c]+$')or #name>100)then return end
 return {session=session,actor=UnitGUID('player'),guid=guid,name=name,
  signature=tostring(session.started)..':'..tostring(name or'CLEAR')..':'..tostring(guid or''),
  macro='/stopmacro [combat]\n/clearmaintank'..(name and'\n/maintank '..name or'')}
end
function M:NativeMTConfirmed(session)
 local p=context(self,session);if not p then return false end
 local found=0
 for i=1,(GetNumRaidMembers()or 0)do local unit='raid'..i
  if GetPartyAssignment and GetPartyAssignment('MAINTANK',unit)then
   found=found+1;if not p.guid or UnitGUID(unit)~=p.guid then return false end
  end
 end
 return found==(p.guid and 1 or 0)
end
function M:InvalidatePremadeMT()
 local b=self.premadeMTButton;if b then disarm(b)end
end
function M:PreparePremadeMT(session)
 if InCombatLockdown()then return end
 session=session or self.premadeSession or self.reinviteMT
 local b=self.premadeMTButton;local f=self.inviteFrame
 if not f or not f:IsShown()then if b then disarm(b)end;return end
 local p=context(self,session)
 if p and self:NativeMTConfirmed(session)then session.mtStatus='NATIVE_CONFIRMED';p=nil end
 if not p or not f or not f:IsShown()then if b then disarm(b)end;return end
 if not b then
  b=CreateFrame('Button','MRC_PremadeNativeMT',UIParent,'SecureActionButtonTemplate,SecureHandlerStateTemplate');self.premadeMTButton=b
  b:SetSize(250,24);b:RegisterForClicks('AnyUp');self:StyleButton(b)
  local label=b:CreateFontString(nil,'OVERLAY');label:SetAllPoints();self:StyleFont(label,12);label:SetText(self:Text('Apply native Main Tank','Main Tank jelölés alkalmazása'));b.label=label
  b:SetAttribute('_onstate-combat',[[if newstate == '1' then self:SetAttribute('type1',nil);self:SetAttribute('macrotext1',nil) end]])
  if RegisterStateDriver then RegisterStateDriver(b,'combat','[combat] 1; 0')end
  b:SetScript('PreClick',function(button)
   if InCombatLockdown()then return end
   local ok,current=pcall(context,M,button.prepared and button.prepared.session)
   local old=button.prepared
   if not ok or not current or not old or not M.inviteFrame or not M.inviteFrame:IsShown()or current.actor~=old.actor or current.signature~=old.signature or current.macro~=old.macro or button:GetAttribute('type1')~='macro'or button:GetAttribute('macrotext1')~=old.macro then disarm(button);return end
   button.clickSession=current.session
  end)
  b:SetScript('PostClick',function(button)
   if InCombatLockdown()then return end
   if button.clickSession then button.clickSession.mtStatus='CLICK_SENT';button.clickSession=nil end
   disarm(button)
  end)
 end
 b.clickSession=nil;b.prepared=p;b:SetAttribute('type1',nil);b:SetAttribute('macrotext1',p.macro);b:SetAttribute('type1','macro')
 b:ClearAllPoints();b:SetPoint('BOTTOMRIGHT',UIParent,'BOTTOMLEFT',f:GetRight()-18,f:GetBottom()+82)
 b:SetFrameStrata('DIALOG');b:Show();session.mtStatus=session.mtStatus=='CLICK_SENT'and'CLICK_SENT'or'AWAITING_CLICK'
end
