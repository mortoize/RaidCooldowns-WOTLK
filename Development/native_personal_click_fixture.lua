-- Test-owned protected-frame / hardware-input model. Original action dispatcher
-- is loaded separately; this fixture is not an emulation of the WoW taint engine.
local methods=getmetatable(CreateFrame("Frame")).__index
local create=CreateFrame;combat=false;hardware=false;casts={};protectedWrites=0
InCombatLockdown=function() return combat end
function methods:GetParent() return self.parent end
function methods:GetFrameLevel() return self.level or (self.parent and self.parent.GetFrameLevel and self.parent:GetFrameLevel() or 0)+1 end
function methods:SetFrameLevel(v) self.level=v end
function methods:IsProtected()
 if self.secureAction then return true end
 for _,child in ipairs(self.children or {}) do if child:IsProtected() then return true end end
 return false
end
CreateFrame=function(kind,name,parent,template)
 local secure=template and template:find("SecureActionButtonTemplate",1,true)
 assert(not (combat and secure),"secure action creation during combat")
 local f=create(kind,name,parent,template);f.parent=parent;f.secureAction=secure and true or false
 if parent then parent.children=parent.children or {};parent.children[#parent.children+1]=f end
 if secure then f:SetScript("OnClick",SecureActionButton_OnClick) end
 return f
end
for _,name in ipairs({"SetAttribute","SetPoint","ClearAllPoints","SetAllPoints","SetHitRectInsets","SetSize","SetWidth","SetHeight","SetScale","Show","Hide","SetFrameStrata","SetFrameLevel","StartMoving","StopMovingOrSizing","EnableMouse","RegisterForClicks"}) do
 local original=methods[name]
 methods[name]=function(self,...)
  assert(not (combat and self:IsProtected() and not hardware),"protected "..name.." during combat")
  if self:IsProtected() then protectedWrites=protectedWrites+1 end
  if name=="EnableMouse" then self.mouseEnabled=... end
  return original(self,...)
 end
end
function methods:GetAttribute(prefix,name,suffix)
 local a=self.attributes or {};if name==nil then return a[prefix] end
 for _,k in ipairs({prefix..name..suffix,"*"..name..suffix,prefix..name.."*","*"..name.."*",name..suffix,name}) do if a[k]~=nil then return a[k] end end
end
local unitGUID=UnitGUID
UnitGUID=function(unit)
 if M then for guid,r in pairs(M.roster) do if unit==r.name then return guid end end end
 return unitGUID(unit)
end
UnitExists=function(unit) return UnitGUID(unit)~=nil end
UnitCanAttack=function() return false end
UnitCanAssist=function(_,unit) return UnitExists(unit) end
UnitHasVehicleUI=function() return false end
SpellCanTargetItem=function() return false end
IsShiftKeyDown=function() return false end;IsControlKeyDown=function() return false end;IsAltKeyDown=function() return false end
IsModifiedClick=function() return true end -- Must not override the explicit target.
gsub=string.gsub
strsplit=function(sep,s) local out={};for word in (s..sep):gmatch("(.-)"..sep) do out[#out+1]=word end;return unpack(out) end
CastSpellByName=function(spell,unit) assert(hardware,"cast outside hardware dispatcher");casts[#casts+1]={spell=spell,unit=unit} end
CastSpellByID=function(spell,unit) assert(hardware,"cast outside hardware dispatcher");casts[#casts+1]={spell=spell,unit=unit} end
function clickRow(row,button)
 local b=row.castButton
 if not b or not b:IsShown() or not row:IsShown() or not M.personalFrame:IsShown() then return false end
 if row.castBlocker:IsShown() and row.castBlocker.mouseEnabled then return false end
 hardware=true;b:GetScript("OnClick")(b,button or "LeftButton",false);hardware=false
 return true
end
function findRow(family,phase)
 for _,b in ipairs(M.personalFrame.buttons) do if b.slotVisible and b.row.family==family and b.row.phase==phase then return b end end
end
