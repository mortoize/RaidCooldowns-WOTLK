-- Generic widget shell; the installed AceConfig registry/dialog do the traversal.
table.wipe=function(t) for k in pairs(t) do t[k]=nil end end
function wipe(t) return table.wipe(t) end
function geterrorhandler() return function(message) error(message) end end
function string.split(separator,text)
 local out={};local start=1
 while true do local i,j=text:find(separator,start,true);if not i then out[#out+1]=text:sub(start);break end;out[#out+1]=text:sub(start,i-1);start=j+1 end
 return unpack(out)
end
NORMAL_FONT_COLOR={r=1,g=1,b=1};StaticPopupDialogs={};ACCEPT='Accept';CANCEL='Cancel'
GameFontHighlightSmall={GetFont=function() return 'font',11 end};GameFontHighlight=GameFontHighlightSmall;GameFontHighlightLarge=GameFontHighlightSmall
HELP_WIDGETS={};HELP_LABELS={};local widget={}
local function nop() end
function widget:SetUserData(key,value) self.userdata[key]=value end
function widget:GetUserData(key) return self.userdata[key] end
function widget:GetUserDataTable() return self.userdata end
function widget:SetCallback(event,fn) self.callbacks[event]=fn end
function widget:AddChild(child) self.children[#self.children+1]=child end
function widget:ReleaseChildren() self.children={} end
function widget:SetText(text) self.text=text;HELP_LABELS[#HELP_LABELS+1]={kind=self.type,text=text} end
function widget:SetTree(tree) self.tree=tree end
function widget:SetStatusTable(status) self.status=status end
function widget:SelectByValue(value) self.value=value;self.callbacks.OnGroupSelected(self,'OnGroupSelected',value) end
function widget:SetTabs(tabs) self.tabs=tabs end
function widget:SelectTab(value) self.callbacks.OnGroupSelected(self,'OnGroupSelected',value) end
function widget:SetWidth(value) self.width=value end
function widget:SetHeight(value) self.height=value end
function widget:GetWidth() return self.width or 800 end
function widget:GetHeight() return self.height or 600 end
HELP_GUI={}
function HELP_GUI:Create(kind)
 local f=setmetatable({type=kind,userdata={},callbacks={},children={},frame=CreateFrame('Frame'),content=CreateFrame('Frame'),text=CreateFrame('FontString')},{__index=function(_,key) return widget[key] or nop end})
 HELP_WIDGETS[#HELP_WIDGETS+1]=f;return f
end
function HELP_GUI:Release() end
function HELP_GUI:GetWidgetVersion() return 999 end
HELP_REGISTRY={RegisterCallback=nop};HELP_DIALOG={};local old=LibStub
LibStub=setmetatable({NewLibrary=function(_,name) return name=='AceConfigRegistry-3.0-ElvUI' and HELP_REGISTRY or HELP_DIALOG end},{__call=function(_,name,...)
 if name=='AceGUI-3.0' then return HELP_GUI end
 if name=='AceConfigRegistry-3.0-ElvUI' then return HELP_REGISTRY end
 if name=='CallbackHandler-1.0' then return {New=function() return {Fire=nop} end} end
 if old then return old(name,...) end
end})
