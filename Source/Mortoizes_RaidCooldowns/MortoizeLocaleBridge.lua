-- Original 3.3.5a locale and EC adapter. No collector locale mutation.
local ADDON,NS=...
local L=_G["Mortoizes_RaidCooldowns_DocumentationLocale"]
local A=MortoizesRaidCooldowns
if not A then return end
L.legacySelection=function()return MortoizesRaidCooldownsDB and MortoizesRaidCooldownsDB.language end
L.rootKey="mortoizesRaidCooldowns";L.helpKey="help"
L.standalone=false
L.title=A.title or A.DisplayName or A.Name or ADDON
A.DocumentationLocale=L
local function text(en,hu,language)return L:Text(en,hu,language)end
local function branch()return L:Language()=="huHU"and"hu"or"en"end
local function open(first,second)return L:OpenHelp(first==A and second or first)end
A.Text=function(_,en,hu)return text(en,hu)end
A.OpenHelp=open
A.HelpSections=function()local pages=L:Pages();return pages end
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
