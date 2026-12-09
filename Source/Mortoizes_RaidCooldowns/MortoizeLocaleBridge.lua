-- Original 3.3.5a locale and EC adapter. No collector locale mutation.
local ADDON,NS=...
local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"]
local A=MortoizesRaidCooldowns
if not A then return end
L.legacySelection=function()return MortoizesRaidCooldownsDB and MortoizesRaidCooldownsDB.language end
L.rootKey="mortoizesRaidCooldowns";L.helpKey="help"
L.standalone=false
L.title="|cff76b8e7Mortoize's|r |cffd7b56dRaid Cooldowns|r"
A.DocumentationLocale=L
local function text(en,hu,language)return L:Text(en,hu,language)end
local function branch()return L:Language()=="huHU"and"hu"or"en"end
local function open(first,second)return L:OpenHelp(first==A and second or first)end
A.Text=function(_,en,hu)return text(en,hu)end
A.OpenHelp=open
A.HelpSections=function()local pages=L:Pages();return pages end
-- The manual replaces prose only; operational diagnostics keep their callbacks.
local install=L.InstallOptions
function L:InstallOptions(...)
 local E=ElvUI and ElvUI[1]
 local root=E and E.Options and E.Options.args and E.Options.args[self.rootKey]
 local args=root and root.args and root.args[self.helpKey]and root.args[self.helpKey].args
 local controls=self.mrcDiagnosticControls or{}
 for _,key in ipairs({"diagnostics","history"})do if args and args[key]then controls[key]=args[key]end end
 self.mrcDiagnosticControls=controls
 local result=install(self,...)
 if result and self.installedHelp then
  for key,control in pairs(controls)do self.installedHelp.args[key]=control end
 end
 return result
end
local function wrap(object,name)
 local old=object and object[name]
 if type(old)~="function"then return end
 object[name]=function(...)
  local function pack(...)return{n=select("#",...),...}end
  local result=pack(old(...));L:InstallOptions();return unpack(result,1,result.n)
 end
end
for _,name in ipairs({"InstallOptions","BuildOptions","InsertOptions","RebuildOptions","RegisterOptions"})do wrap(A,name)end
L:Start()
