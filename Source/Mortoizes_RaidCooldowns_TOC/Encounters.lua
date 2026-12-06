MortoizesRaidCooldowns:RegisterRaidModule("TOC", {
    {
        iconSpell=66331, id="NorthrendBeasts", name="Northrend Beasts", npcs={34796, 35144, 34799, 34797}, planHeroic=true,
        rules={
            {blockable=false, damageSchool="bleed", event="SPELL_AURA_APPLIED_DOSE", families={"PS", "HOSAC", "GS"}, id="1", label="Impale – tankvédelem", source="DBM-Coliseum/NorthrendBeasts.lua", sourcePresent=true, spells={67477, 66331, 67478, 67479}, stacks=2, tankBurst=true, target="event"},
            {families={"DG"}, id="2", kind="cd,next", label="Staggering Stomp – raidvédelem", offset=-1, source="DBM-Coliseum/NorthrendBeasts.lua", sourcePresent=true, target="raid", timer=66330},
            {families={"DG"}, id="3", kind="cd,next", label="Arctic Breath – raidvédelem", offset=-1, source="DBM-Coliseum/NorthrendBeasts.lua", sourcePresent=true, target="raid", timer=66689},
            {blockable=false, damageSchool="bleed", earthBurst=true, event="SPELL_AURA_APPLIED_DOSE", families={"ES"}, id="4", label="Impale – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Coliseum/NorthrendBeasts.lua", sourcePresent=true, spells={67477, 66331, 67478, 67479}, stacks=2, tankBurst=true, target="event", window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="5", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Coliseum/NorthrendBeasts.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=66877, id="Jaraxxus", name="Lord Jaraxxus", npcs={34780}, planHeroic=true,
        rules={
            {event="SPELL_AURA_APPLIED", families={"GS"}, id="1", label="Incinerate Flesh – Guardian Spirit a célpontra", source="DBM-Coliseum/Jaraxxus.lua", sourcePresent=true, spells={67051, 67050, 67049, 66237}, target="event"},
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC"}, id="2", label="Legion Flame – célpont védelme", source="DBM-Coliseum/Jaraxxus.lua", sourcePresent=true, spells={66197, 68123, 68124, 68125}, target="event"},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Coliseum/Jaraxxus.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=65816, id="Champions", name="Faction Champions", npcs={34458, 34451, 34459, 34448, 34449, 34445, 34456, 34447, 34441, 34454, 34444, 34455, 34450, 34453, 34461, 34460, 34469, 34467, 34468, 34471, 34465, 34466, 34473, 34472, 34470, 34463, 34474, 34475}, planHeroic=true,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Bladestorm – raidvédelem", offset=-1, source="DBM-Coliseum/Champions.lua", sourcePresent=true, target="raid", timer=65947},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Coliseum/Champions.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {abilitySource=true, families={"HOF"}, id="3", label="Hand of Freedom – manual movement assistance", manual=true, note="Leader request on selected player. No automatic claim that special encounter restraints can be removed.", source="DBM-Coliseum/Champions.lua", sourcePresent=true, spells={1044}, target="event"},
        },
    },
    {
        iconSpell=65916, id="ValkTwins", name="Twin Val'kyr", npcs={34497, 34496}, planHeroic=true,
        rules={
            {event="SPELL_CAST_START", families={"DG"}, id="1", label="Light Vortex – raidvédelem", source="DBM-Coliseum/Twins.lua", sourcePresent=true, spells={66046, 67206, 67207, 67208}, target="raid"},
            {event="SPELL_CAST_START", families={"DG"}, id="2", label="Dark Vortex – raidvédelem", source="DBM-Coliseum/Twins.lua", sourcePresent=true, spells={66058, 67182, 67183, 67184}, target="raid"},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Coliseum/Twins.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=66134, id="Anub'arak_Coliseum", name="Anub'arak", npcs={34564}, planHeroic=true,
        rules={
            {delay=5, event="SPELL_AURA_APPLIED", families={"HOP"}, id="1", label="Pursue – HoP az üldözöttre", nonTank=true, source="DBM-Coliseum/Anub'arak.lua", sourcePresent=true, spells={67574}, target="event"},
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="2", kind="cd,next", label="Freezing Slash – tankvédelem", offset=-1, source="DBM-Coliseum/Anub'arak.lua", sourcePresent=true, tankBurst=true, target="tank", timer=66012},
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="3", label="Penetrating Cold – célpont védelme", source="DBM-Coliseum/Anub'arak.lua", sourcePresent=true, spells={66013, 67700, 68509, 68510}, target="event"},
            {burst=true, burstDefault="event", event="SPELL_CAST_START", families={"HERO"}, id="4", label="P3 Leeching Swarm – Heroism / Bloodlust", once=true, source="DBM-Coliseum/Anub'arak.lua", sourcePresent=true, spells={66118, 67630, 68646, 68647}, target="raid", window=10},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="5", kind="cd,next", label="Freezing Slash – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Coliseum/Anub'arak.lua", sourcePresent=true, tankBurst=true, target="tank", timer=66012, window=4},
        },
    },
})
