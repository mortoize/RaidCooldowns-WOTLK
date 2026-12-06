MortoizesRaidCooldowns:RegisterRaidModule("VOA", {
    {
        iconSpell=60880, id="Archavon", name="Archavon the Stone Watcher", npcs={31125},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Stomp – raidvédelem", offset=-1, source="DBM-VoA/Archavon.lua", sourcePresent=true, target="raid", timer=60880},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-VoA/Archavon.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=65279, id="Emalon", name="Emalon the Storm Watcher", note="Lightning Novából ki kell futni; overcharge addot megölni. Nincs alapból sebzést kiváltó CD-kiosztás.", npcs={33993},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-VoA/Emalon.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=66684, id="Koralon", name="Koralon the Flame Watcher", npcs={35013},
        rules={
            {blockable=false, damageSchool="mixed", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Meteor Fists – tankvédelem", offset=-1, source="DBM-VoA/Koralon.lua", sourcePresent=true, tankBurst=true, target="tank", timer=66725},
            {families={"DG"}, id="2", kind="cd,next", label="Burning Breath – raidvédelem", offset=-1, source="DBM-VoA/Koralon.lua", sourcePresent=true, target="raid", timer=66665},
            {blockable=false, damageSchool="mixed", earthBurst=true, families={"ES"}, id="3", kind="cd,next", label="Meteor Fists – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-VoA/Koralon.lua", sourcePresent=true, tankBurst=true, target="tank", timer=66725, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="4", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-VoA/Koralon.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=72004, id="Toravon", name="Toravon the Ice Watcher", npcs={38433}, preferredAura=5,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Whiteout – raidvédelem", offset=-1, source="DBM-VoA/Toravon.lua", sourcePresent=true, target="raid", timer=72034},
            {families={"AM"}, id="2", instruction="Frost Resistance Aura + Aura Mastery", kind="cd,next", label="Whiteout – Frost Resistance Aura + AM", offset=-1, source="DBM-VoA/Toravon.lua", sourcePresent=true, target="self", timer=72034},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-VoA/Toravon.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="4", label="Frostbite – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-VoA/Toravon.lua", sourcePresent=true, spells={72004, 72120}, target="event", throttle=15, window=4},
        },
    },
})
