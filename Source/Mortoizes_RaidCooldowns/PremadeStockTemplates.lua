local M=MortoizesRaidCooldowns
M.premadeStockVersion=1
-- BEGIN STOCK CATALOG
M.stockPremadeTemplates={
    {name="Naxx 10 N",raid="NAXX",size=10,tanks=2,healers=3,difficulty="N",strategy="regular",note="25 főnél egy harmadik Tank/helyettesítő build tervezési tartalék; nem minden bossnál aktív Tank.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="naxx-10-n-regular",originVersion=1},
    {name="Naxx 25 N",raid="NAXX",size=25,tanks=3,healers=6,difficulty="N",strategy="regular",note="25 főnél egy harmadik Tank/helyettesítő build tervezési tartalék; nem minden bossnál aktív Tank.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="naxx-25-n-regular",originVersion=1},
    {name="EoE 10 N",raid="EOE",size=10,tanks=2,healers=2,difficulty="N",strategy="regular",note="A második Tank rugalmas hely; a tényleges stratégia szerint DPS buildre válthat.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="eoe-10-n-regular",originVersion=1},
    {name="EoE 25 N",raid="EOE",size=25,tanks=2,healers=5,difficulty="N",strategy="regular",note="A második Tank rugalmas hely; a tényleges stratégia szerint DPS buildre válthat.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="eoe-25-n-regular",originVersion=1},
    {name="VoA 10 N",raid="VOA",size=10,tanks=2,healers=2,difficulty="N",strategy="regular",note="Alap szervezési keret; nem kötelező minimális létszám.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="voa-10-n-regular",originVersion=1},
    {name="VoA 25 N",raid="VOA",size=25,tanks=2,healers=5,difficulty="N",strategy="regular",note="Alap szervezési keret; nem kötelező minimális létszám.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="voa-25-n-regular",originVersion=1},
    {name="Ony 10 N",raid="ONY",size=10,tanks=2,healers=3,difficulty="N",strategy="regular",note="Biztonságosabb kiinduló gyógyítói keret, farmhoz szerkeszthető.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="ony-10-n-regular",originVersion=1},
    {name="Ony 25 N",raid="ONY",size=25,tanks=2,healers=5,difficulty="N",strategy="regular",note="Biztonságosabb kiinduló gyógyítói keret, farmhoz szerkeszthető.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="ony-25-n-regular",originVersion=1},
    {name="OS 10 N 0D",raid="OS",size=10,tanks=2,healers=2,difficulty="N",strategy="0D",note="A 0D stratégia; nem külön instance-nehezség.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="os-10-n-0D",originVersion=1},
    {name="OS 25 N 0D",raid="OS",size=25,tanks=2,healers=5,difficulty="N",strategy="0D",note="A 0D stratégia; nem külön instance-nehezség.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="os-25-n-0D",originVersion=1},
    {name="OS 10 N 3D",raid="OS",size=10,tanks=2,healers=3,difficulty="N",strategy="3D",note="Kontrollált drake-kezelésre tett javaslat; nem zerg sablon és nem Heroic.",noteEN="Controlled 3D strategy, not a zerg template or Heroic instance mode.",originID="os-10-n-3D",originVersion=1},
    {name="OS 25 N 3D",raid="OS",size=25,tanks=3,healers=6,difficulty="N",strategy="3D",note="Kontrollált drake-kezelésre tett javaslat; nem zerg sablon és nem Heroic.",noteEN="Controlled 3D strategy, not a zerg template or Heroic instance mode.",originID="os-25-n-3D",originVersion=1},
    {name="Ulduar 10 N",raid="ULDUAR",size=10,tanks=2,healers=3,difficulty="N",strategy="regular",note="A harmadik 25 fős Tank rugalmas hely; bossfüggő váltásokkal.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="ulduar-10-n-regular",originVersion=1},
    {name="Ulduar 25 N",raid="ULDUAR",size=25,tanks=3,healers=6,difficulty="N",strategy="regular",note="A harmadik 25 fős Tank rugalmas hely; bossfüggő váltásokkal.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="ulduar-25-n-regular",originVersion=1},
    {name="Ulduar 10 HM",raid="ULDUAR",size=10,tanks=2,healers=3,difficulty="N",strategy="hard-mode",note="Encounterenkénti Hard Mode cél; nem állít raid Heroic nehézséget.",noteEN="Encounter Hard Mode goals; instance difficulty remains Normal.",originID="ulduar-10-n-hard-mode",originVersion=1},
    {name="Ulduar 25 HM",raid="ULDUAR",size=25,tanks=3,healers=6,difficulty="N",strategy="hard-mode",note="Encounterenkénti Hard Mode cél; nem állít raid Heroic nehézséget.",noteEN="Encounter Hard Mode goals; instance difficulty remains Normal.",originID="ulduar-25-n-hard-mode",originVersion=1},
    {name="ToC 10 N",raid="TOC",size=10,tanks=2,healers=2,difficulty="N",strategy="regular",note="Normal szervezési kiindulókeret.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="toc-10-n-regular",originVersion=1},
    {name="ToC 25 N",raid="TOC",size=25,tanks=2,healers=5,difficulty="N",strategy="regular",note="Normal szervezési kiindulókeret.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="toc-25-n-regular",originVersion=1},
    {name="ToGC 10 HC Progress",raid="TOC",size=10,tanks=2,healers=3,difficulty="HC",strategy="progress",note="25 HC-n külön add-Tank keret; Anub'arak P3 gyógyítása speciális, nem teljes HP-ra töltés.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="toc-10-hc-progress",originVersion=1},
    {name="ToGC 25 HC Progress",raid="TOC",size=25,tanks=3,healers=6,difficulty="HC",strategy="progress",note="25 HC-n külön add-Tank keret; Anub'arak P3 gyógyítása speciális, nem teljes HP-ra töltés.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="toc-25-hc-progress",originVersion=1},
    {name="ICC 10 N",raid="ICC",size=10,tanks=2,healers=2,difficulty="N",strategy="regular",note="Guild-közeli alap; bossfüggő heal/offspec váltás megengedett.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="icc-10-n-regular",originVersion=1},
    {name="ICC 25 N",raid="ICC",size=25,tanks=2,healers=4,difficulty="N",strategy="regular",note="Guild-közeli alap; bossfüggő heal/offspec váltás megengedett.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="icc-25-n-regular",originVersion=1},
    {name="ICC 10 HC Progress",raid="ICC",size=10,tanks=2,healers=3,difficulty="HC",strategy="progress",note="Konzervatívabb progress célértékek. Nem a korábban elfogadott guild referencia felülírása.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="icc-10-hc-progress",originVersion=1},
    {name="ICC 25 HC Progress",raid="ICC",size=25,tanks=2,healers=5,difficulty="HC",strategy="progress",note="Konzervatívabb progress célértékek. Nem a korábban elfogadott guild referencia felülírása.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="icc-25-hc-progress",originVersion=1},
    {name="ICC 10 HC Guild 8/12",raid="ICC",size=10,tanks=2,healers=2,difficulty="HC",strategy="guild-reference",note="Korábban elfogadott guild referencia. ICC10: 8/12 HC cél, nem teljes Bane/12 HC garancia.",noteEN="Guild reference: 8/12 HC goal, not a full 12/12 HC composition.",originID="icc-10-hc-guild-reference",originVersion=1},
    {name="ICC 25 HC Guild",raid="ICC",size=25,tanks=2,healers=4,difficulty="HC",strategy="guild-reference",note="Korábban elfogadott guild referencia. ICC10: 8/12 HC cél, nem teljes Bane/12 HC garancia.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="icc-25-hc-guild-reference",originVersion=1},
    {name="RS 10 N",raid="RS",size=10,tanks=2,healers=3,difficulty="N",strategy="regular",note="Két realm lefedése; a healer-arány a tényleges comp szerint finomítható.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="rs-10-n-regular",originVersion=1},
    {name="RS 25 N",raid="RS",size=25,tanks=2,healers=5,difficulty="N",strategy="regular",note="Két realm lefedése; a healer-arány a tényleges comp szerint finomítható.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="rs-25-n-regular",originVersion=1},
    {name="RS 10 HC Progress",raid="RS",size=10,tanks=2,healers=3,difficulty="HC",strategy="progress",note="25 HC: külön Living Inferno/Living Ember feladat tervezési Tank kerete; más stratégia szerkesztett másolatban.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="rs-10-hc-progress",originVersion=1},
    {name="RS 25 HC Progress",raid="RS",size=25,tanks=3,healers=6,difficulty="HC",strategy="progress",note="25 HC: külön Living Inferno/Living Ember feladat tervezési Tank kerete; más stratégia szerkesztett másolatban.",noteEN="Editable WotLK starting template. Adjust role targets to your raid.",originID="rs-25-hc-progress",originVersion=1},
}
-- END STOCK CATALOG
function M:PremadeTemplateModes(raid)
    if raid=="ICC"or raid=="TOC"or raid=="RS"then return {N="Normal",HC="Heroic"},{"N","HC"}end
    return {N="Normal"},{"N"}
end
function M:PremadeTemplateStrategies(raid,difficulty)
    local list={regular=self:Text("Standard","Általános")};local order={"regular"}
    local function add(id,text)list[id]=text;order[#order+1]=id end
    if raid=="OS"then for n=0,3 do add(n.."D",n.."D")end
    elseif raid=="ULDUAR"then add("hard-mode","Hard Mode")
    elseif difficulty=="HC"and(raid=="ICC"or raid=="RS"or raid=="TOC")then
        add("progress","Progress");if raid=="ICC"then add("guild-reference",self:Text("Guild reference","Guild referencia"))end
    end
    return list,order
end
function M:ValidPremadeTemplateMode(raid,difficulty,strategy)
    local modes=self:PremadeTemplateModes(raid);local strategies=self:PremadeTemplateStrategies(raid,difficulty or "N")
    return modes[difficulty or "N"]~=nil and strategies[strategy or "regular"]~=nil
end
function M:PremadeTemplateModeText(t)
    local text=(t.difficulty or "N");local strategies=self:PremadeTemplateStrategies(t.raid,t.difficulty or "N")
    if t.strategy and t.strategy~="regular"then text=text.." / "..(strategies[t.strategy]or t.strategy)end
    return text
end
function M:EnsurePremadeStockTemplates(d,restore)
    if type(d.stockTemplateState)~="table"then d.stockTemplateState={}end
    if not restore and d.stockCatalogVersion==self.premadeStockVersion then return end
    for _,reference in ipairs(self.stockPremadeTemplates)do
        local origin=reference.originID;local state=d.stockTemplateState[origin];if type(state)~="table"then state=nil end
        if not state or restore and(not state.id or not d.templates[state.id])then
            local existing
            for id,t in pairs(d.templates)do if type(t)=="table"and t.originID==origin then existing=id;break end end
            if not existing then
                local base="stock:"..origin;existing=base;local n=1
                while d.templates[existing]do n=n+1;existing=base..":"..n end
                d.templates[existing]=self:Copy(reference)
            end
            d.stockTemplateState[origin]={id=existing,version=reference.originVersion}
        end
    end
    d.stockCatalogVersion=self.premadeStockVersion
end
function M:RestorePremadeStockTemplates()
    self:PremadeTemplates();local d=self:ManagementSettings();self:EnsurePremadeStockTemplates(d,true)
    local e=self:PremadeTemplateEditorState();e.status=self:Text("Missing WotLK templates restored. Existing edits and plans are retained.","Hiányzó WotLK template-ek visszaállítva. A meglévő módosítások és tervek megmaradtak.")
    self:RefreshPremadeTemplateUI();if self.RefreshPremadeEditor then self:RefreshPremadeEditor()end
    return true
end
