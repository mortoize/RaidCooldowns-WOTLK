local _,V=...
local M=MortoizesRaidCooldowns
local function num(n,min,max)return type(n)=="number" and n==n and n>=min and n<=max end
function V:ValidatePlan(p)
    if type(p)~="table" or p.schema~=1 or type(p.uid)~="string" or #p.uid>128 or #p.uid<1 or type(p.name)~="string" or #p.name>160 or not num(p.background,1,63999) or p.background%1~=0 or not num(p.width,1,2048) or not num(p.height,1,2048) or type(p.objects)~="table" or #p.objects>256 then return false,"invalid plan" end
    local points=0
    for _,o in ipairs(p.objects)do
        if type(o)~="table" or not num(o.x,-4096,4096) or not num(o.y,-4096,4096) or not num(o.size or 24,1,1024) then return false,"invalid object" end
        if not ({icon=true,text=true,line=true,arrow=true,circle=true,disc=true,rect=true,path=true,image=true,legacy=true})[o.kind]then return false,"unknown object"end
        if o.kind=="icon" and not num(o.icon,1,29) or o.text and (type(o.text)~="string" or #o.text>1024) or o.path and (type(o.path)~="string" or #o.path>512 or not o.path:match("^Interface[\\/]")) then return false,"invalid content"end
        if o.x2 and not num(o.x2,-4096,4096) or o.y2 and not num(o.y2,-4096,4096) then return false,"invalid endpoint"end
        if o.radius and not num(o.radius,1,2048) or o.alpha and not num(o.alpha,0,1) then return false,"invalid dimensions"end
        if o.points then if type(o.points)~="table"then return false,"invalid path"end;for _,pt in ipairs(o.points)do points=points+1;if points>2048 or type(pt)~="table"or not num(pt[1],-4096,4096)or not num(pt[2],-4096,4096)then return false,"path limit"end end end
        if o.color and (type(o.color)~="number"or o.color%1~=0 or o.color<1 or o.color>20)then return false,"invalid color"end
    end
    return true
end
function V:ImportLegacy()
    -- Legacy account tables are owned by this MRC module's native TOC.
    -- No retired addon, foreign editor or migration addon is loaded.
    local added=0
    for _,source in ipairs({"VMTR_WotLK_Visual_Plan","VMRT_VICC"})do local old=_G[source]
        if type(old)=="table" and type(old.VisNote)=="table" then
            -- Preserve settings, sync metadata and unknown fields as well as raw note objects.
            if not self.db.imports[source]then self.db.imports[source]=self:Copy(old)end
            for _,raw in ipairs(type(old.VisNote.data)=="table" and old.VisNote.data or {})do if type(raw)=="table"and type(raw[1])=="string"and not self.db.library[raw[1]]then
                local p=self:FromLegacy(raw);self.db.library[p.uid]=p;added=added+1
            end end
        end
    end
    self.imported=added
end
local oldColors={{0,0,0},{.5,.5,.5},{.53,0,.08},{.93,.11,.14},{1,.5,.15},{1,.95,0},{.13,.7,.3},{0,.64,.91},{.25,.28,.8},{.64,.29,.64},{1,1,1},{.76,.76,.76},{.73,.48,.34},{1,.68,.79},{1,.79,.05},{.94,.89,.69},{.71,.9,.11},{.6,.85,.92},{.44,.57,.75},{.78,.75,.9}}
V.colors=oldColors
function V:FromLegacy(raw)
    local p={schema=1,uid=raw[1],background=tonumber(raw[2])or 1,name=raw.name or raw[1],width=788,height=535,objects={},legacyRaw=self:Copy(raw),disableUpdate=raw.disableUpdate}
    local i=3
    while i<=#raw do local t=raw[i];local o={x=tonumber(raw[i+1])or 0,y=tonumber(raw[i+2])or 0,size=tonumber(raw[i+4])or 24,color=tonumber(raw[i+3])or 11}
        if t=="I"then o.kind="icon";o.icon=tonumber(raw[i+3])or 1;o.color=11;i=i+5
        elseif t=="T"then o.kind="text";o.text=tostring(raw[i+5]or "");i=i+6
        elseif t=="D"then o.kind="path";o.points={};local x,y=o.x,o.y;local values={};for n in tostring(raw[i+5]):gmatch("[^,]+")do values[#values+1]=tonumber(n)or 0 end
            for j=1,#values-1,2 do x=x+values[j];y=y+values[j+1];o.points[#o.points+1]={x,y}end;i=i+6
        elseif t=="O"then local kind=tonumber(raw[i+7]);o.kind=({[1]="circle",[2]="disc",[3]="line",[4]="rect",[5]="arrow",[6]="line"})[kind]or "legacy";o.x2=tonumber(raw[i+5]);o.y2=tonumber(raw[i+6]);if kind==1 then o.radius=o.size;o.size=tonumber(raw[i+5])or 2 elseif kind==2 then o.radius=o.size;o.alpha=(tonumber(raw[i+5])or 100)/100 elseif kind==4 then o.alpha=o.size/100;o.size=2 end;i=i+8
        elseif t=="G"then o.kind="image";o.x2=tonumber(raw[i+3]);o.y2=tonumber(raw[i+4]);o.alpha=(tonumber(raw[i+5])or 100)/100;o.path=tostring(raw[i+6]or "");o.color=11;o.size=24;i=i+7
        else i=i+1;o=nil end
        if o then p.objects[#p.objects+1]=o end
    end
    return p
end
-- Bounded typed serialization. Incoming content is data, never Lua source.
function V:Encode(value)
    local count,seen,bytes=0,{},0
    local function part(s)bytes=bytes+#s;if bytes>98304 then error("payload limit")end;return s end
    local function pack(v,depth)
        count=count+1;if depth>12 or count>24000 then error("data limit")end
        if type(v)=="number"then if not num(v,-1e12,1e12)then error("number")end;return part("n"..tostring(v)..":")
        elseif type(v)=="boolean"then return part(v and "y"or "z")
        elseif type(v)=="string"then if #v>32768 then error("string limit")end;return part("s"..#v..":"..v)
        elseif type(v)=="table"then if seen[v]then error("cycle")end;seen[v]=true;local keys={};for k in pairs(v)do if type(k)~="string"and type(k)~="number"or #keys>=12000 then error("key limit")end;keys[#keys+1]=k end
            table.sort(keys,function(a,b)if type(a)~=type(b)then return type(a)<type(b)end;return a<b end);local out={part("t"..#keys..":")};for _,k in ipairs(keys)do out[#out+1]=pack(k,depth+1);out[#out+1]=pack(v[k],depth+1)end;seen[v]=nil;return table.concat(out)
        end;error("unsupported value")
    end
    local ok,result=pcall(pack,value,0);if not ok or #result>98304 then return nil,"payload limit"end
    -- NUL and newline are escaped; all other bytes are valid original addon data.
    result=result:gsub("%%","%%25"):gsub("%z","%%00"):gsub("\n","%%0A"):gsub("\r","%%0D")
    if #result>98304 then return nil,"payload limit"end;return result
end
function V:Decode(data)
    if type(data)~="string"or #data>98304 then return nil end
    data=data:gsub("%%(%x%x)",function(x)return string.char(tonumber(x,16))end)
    local pos,count=1,0
    local function read(depth)
        count=count+1;if count>24000 or depth>12 then error("limit")end
        local t=data:sub(pos,pos);pos=pos+1;if t=="y"then return true elseif t=="z"then return false end
        local endpos=data:find(":",pos,true);if not endpos or endpos-pos>24 then error("header")end;local n=tonumber(data:sub(pos,endpos-1));pos=endpos+1
        if t=="n"then if not num(n,-1e12,1e12)then error("number")end;return n end
        if not num(n,0,32768)or n%1~=0 then error("length")end
        if t=="s"then if pos+n-1>#data then error("short")end;local s=data:sub(pos,pos+n-1);pos=pos+n;return s
        elseif t=="t"then local out={};for _=1,n do local k=read(depth+1);if type(k)~="string"and type(k)~="number"or out[k]~=nil then error("key")end;out[k]=read(depth+1)end;return out end;error("type")
    end
    local ok,result=pcall(read,0);if ok and pos==#data+1 then return result end
end
function V:Hash(s)local a,b=1,0;for i=1,#s do a=(a+s:byte(i))%65521;b=(b+a)%65521 end;return string.format("%08x",b*65536+a)end
