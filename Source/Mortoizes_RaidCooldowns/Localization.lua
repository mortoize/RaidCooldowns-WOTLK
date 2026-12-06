local M=MortoizesRaidCooldowns
local translations={
    {"Saját Priest mana; támadható ellenfél szükséges. Alap CD 5 perc, Veiled Shadows csökkentheti.","Own Priest mana; requires an attackable enemy. Base cooldown 5 min; Veiled Shadows can reduce it."},
    {"Saját healer Paladin mana. 25% / 15s; -50% healing. A kérés ajánlás: a healer dönti el, hogy fedezett-e a healing.","Own healer Paladin mana. 25% / 15s; -50% healing. This is a suggestion: the healer decides whether healing is covered."},
    {"Saját healer mana; kizárólag igazoltan ismert Blood Elf mana-variáns.","Own healer mana; only a positively known Blood Elf mana variant."},
    {"Priestenkénti sorrend; 8s channel (glyph: 10s), tickenként legfeljebb 3 smart célpont. Kifutás után, álló helyzetben; nincs garantált healer-címzett.","Priest order; 8s channel (glyph: 10s), up to 3 smart recipients per tick. After moving, while stationary; no guaranteed healer recipient."},
    {"Kézi healer mana-tartalék; Glyph of Divinity számít. A tankmentéssel közös CD és foglalás; nem része a kötelező első körnek.","Manual healer mana reserve; Glyph of Divinity matters. Shared cooldown and reservation with tank rescue; excluded from the mandatory opening."},

    {"Gaseous Bloat – HoP a piros ooze célpontjára","Gaseous Bloat – HoP on the red ooze target"},
    {"Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.","Editable burst strategy. Manual timing: the leader's /mrc hero command; never an automatic cast."},
    {"Saját magadra fear előtt, hogy utána dispellezni tudj. A célpont nem módosítható.","Cast on yourself before fear so you can dispel afterwards. The recipient cannot be changed."},
    {"Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.","Only shamans in this subgroup. Place before fear; range and actual pulse coverage are not guaranteed."},
    {". csoport",". group"},
    {"A raidvezető kiosztási beállításai szinkronizálva. Megtekinthető RL/assist nélkül; éles módosítást a raidvezető végez. A raidvezető által nézett raid/mód névsora is megosztott; más raidhez helyi előnézet készül.","Leader assignment settings synchronized. Anyone may view them; the leader edits live settings. The leader's selected raid/mode roster is shared; other raids use a local preview."},
    {"Először a tank megfelelő saját CD-je (DBM-jelzéssel). External csak frissen igazolt kimerülés után. A lenti névsor a külső tartalék sorrendje.","First: a suitable personal tank defense, with a DBM warning. Externals require fresh exhaustion evidence. The players below are the external fallback order."},
    {"Raidvezetői kiosztás. Módosítás közvetlenül a feladat játékossorain: Fel/Le és saját aktív kapcsoló. Szinkron visszaigazolás: ","Leader assignments. Edit player order and active switches directly at each task. Sync acknowledgements: "},
    {"Várakozás a raidvezető kiosztási beállításaira (beta20+). Addig helyi előnézet látható; ez még nem igazolt közös kiosztás.","Waiting for leader assignment settings (beta20+). The current local preview is not yet a confirmed shared assignment."},
    {"Innervate vagy Mana Tide; utóbbi csak a shaman saját raid-alcsoportjában. Megfigyelt mana és healer szerep szükséges.","Innervate or Mana Tide; the latter requires the same raid subgroup. Observed mana and a healer role are required."},
    {"Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.","Burst assistance only, after personal defenses, when the shield is absent. Not a maintenance reminder or damage reduction cooldown."},
    {"Megfigyelt alacsony HP-ra sürgős külső gyógyítás, nem előre garantált tank-CD. Saját magára nem osztja.","Emergency healing for observed low health, after suitable personal defenses. External Lay on Hands is assigned to another player."},
    {"Lightning Novából ki kell futni; overcharge addot megölni. Nincs alapból sebzést kiváltó CD-kiosztás.","Move out of Lightning Nova and kill the overcharged add. No default cooldown assignment replaces these mechanics."},
    {"MINTARAID: szabadon módosítható; a módosítás csak helyi próba, nem kerül raidbe vagy mentésbe.","SAMPLE RAID: freely editable; changes stay local and temporary."},
    {"A Cuttert kerülni kell; a CD a környező raidsebzésre szól, nem Cutter-soakra.","Avoid the Cutter. This cooldown covers surrounding raid damage, not Cutter soaking."},
    {"Járműves encounter: nincs alapértelmezett játékos-external CD-kiosztás.","Vehicle encounter: no default player external cooldown assignments."},
    {"A kiosztás túl nagy a megosztáshoz; nincs visszaigazolt friss szinkron.","The assignment is too large to share; no fresh acknowledged sync."},
    {"Polaritás szerinti helyezkedés; nincs kötelező external rotáció.","Position by polarity; no mandatory external rotation."},
    {"A táncot teljesíteni kell; nincs sebzést kiváltó external-terv.","Follow the dance; externals do not replace movement."},
    {"Átoklevétel és addkezelés; nincs kötelező external rotáció.","Decurse and handle adds; no mandatory external rotation."},
    {"Oldalak és addok kezelése; nincs kötelező external rotáció.","Handle sides and adds; no mandatory external rotation."},
    {"az eseménykor azonosított játékos (előre nem ismert)","player identified when the event occurs (not known in advance)"},
    {". Minden résztvevőn beta20 vagy újabb szükséges.",". All participants need beta20 or newer."},
    {"KIKAPCSOLVA - nem hoz létre éles feladatot.","DISABLED - does not create live tasks."},
    {"Nincs alapértelmezett external CD-feladat.","No default external cooldown assignment."},
    {"Saját CD: nincs friss / használható adat","Personal defenses: no fresh / usable data"},
    {"A tankolás az irányított addok feladata.","Controlled adds handle tanking."},
    {"SAJÁT CD: ISMERETLEN / NINCS FRISS ADAT","PERSONAL DEFENSE: UNKNOWN / NO FRESH DATA"},
    {"Lay on Hands az alacsony életű tankra","Lay on Hands for a low-health tank"},
    {"SAJÁT CD: JELENLEG NEM HASZNÁLHATÓ","PERSONAL DEFENSE: CURRENTLY UNUSABLE"},
    {"raid helyreállítás alatti védelem","protection during raid recovery"},
    {"Mana a kevés manájú healernek","Mana for a low-mana healer"},
    {"Állapotfüggő raid-támogatás","State-based raid support"},
    {"Automatikus (aktuális raid)","Automatic (current raid)"},
    {"Automatikus (tank / healer)","Automatic (tank / healer)"},
    {"Guardian Spirit a célpontra","Guardian Spirit on target"},
    {"Earth Shield burst-segítség","Earth Shield burst support"},
    {"kijelölt Dispersion soaker","assigned Dispersion soaker"},
    {"Automatikus éles kiosztás","Automatic live assignments"},
    {"NINCS KIOSZTHATÓ JÁTÉKOS","NO ELIGIBLE PLAYER"},
    {"az érintett tank védelme","affected tank protection"},
    {"saját CD-adat még nincs","no personal defense data yet"},
    {"sérült célpont védelme","injured target protection"},
    {" (küldés folyamatban)"," (sending)"},
    {"Saját CD-k elfogytak","Personal defenses exhausted"},
    {"kevés manájú healer","low-mana healer"},
    {"fizikai tér tankja","physical realm tank"},
    {"Saját CD elérhető","Personal defense ready"},
    {"nyitó raidvédelem","opening raid defense"},
    {"HoP az üldözöttre","HoP on pursued player"},
    {"10 fős mintaraid","10-player sample raid"},
    {"25 fős mintaraid","25-player sample raid"},
    {"az aktuális tank","current tank"},
    {"Mana küszöb (%)","Mana threshold (%)"},
    {"Élet küszöb (%)","Health threshold (%)"},
    {"SAJÁT CD AKTÍV:","PERSONAL DEFENSE ACTIVE:"},
    {"célpont védelme","target protection"},
    {"HoP a célpontra","HoP on target"},
    {"Saját CD aktív","Personal defense active"},
    {"GS Valithriára","GS on Valithria"},
    {"az eseménynél","on the event"},
    {"állapotra vár","waiting for observed state"},
    {"érintett tank","affected tank"},
    {"külső védelem","external protection"},
    {"saját magára","self"},
    {"Valódi raid","Real raid"},
    {"DBM-esemény","DBM event"},
    {"raidvédelem","raid protection"},
    {"tankvédelem","tank protection"},
    {"elder aktív","elder active"},
    {"Raidtagok","Raid members"},
    {"Időzítés:","Timing:"},
    {"jel után ","after the event: "},
    {" játékos "," players "},
    {"MINTARAID","SAMPLE RAID"},
    {"Légifázis","Air phase"},
    {"Célpont:","Target:"},
    {" játékos"," players"},
    {"Címzett","Recipient"},
    {"élet <=","health <="},
    {"rotáció","rotation"},
    {"ablak","window"},
    {" mp"," sec"},
}
-- Translate display strings only. Never translate identifiers, saved policy or messages.
function M:LocalizeDisplay(text)
    if self.db.language~="enUS" or type(text)~="string" then return text end
    self.translationCache=self.translationCache or {};self.translationCount=self.translationCount or 0
    if self.translationCache[text] then return self.translationCache[text] end
    local original=text
    for _,pair in ipairs(translations) do
        local at=1
        while true do
            local a,b=text:find(pair[1],at,true);if not a then break end
            text=text:sub(1,a-1)..pair[2]..text:sub(b+1);at=a+#pair[2]
        end
    end
    if self.translationCount>=1024 then self.translationCache={};self.translationCount=0 end
    self.translationCache[original]=text;self.translationCount=self.translationCount+1
    return text
end
function M:LocalizeOptions(node)
    if self.helpReaderTextNodes and self.helpReaderTextNodes[node] then return end
    for _,key in ipairs({"name","desc"}) do
        local value=node[key]
        if type(value)=="string" then node[key]=self:LocalizeDisplay(value)
        elseif type(value)=="function" then node[key]=function(...) return M:LocalizeDisplay(value(...)) end end
    end
    local values=node.values
    local function translated(t)
        if type(t)~="table" then return t end
        local copy={};for k,v in pairs(t) do copy[k]=M:LocalizeDisplay(v) end;return copy
    end
    if type(values)=="table" then node.values=translated(values)
    elseif type(values)=="function" then node.values=function(...) return translated(values(...)) end end
    for _,child in pairs(node.args or {}) do self:LocalizeOptions(child) end
end
