MortoizesRaidCooldowns:RegisterRaidModule("ONY", {
    {
        iconSpell=18584, id="Onyxia", name="Onyxia", npcs={10184},
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Flame Breath – tankvédelem", offset=-1, source="DBM-Onyxia/Onyxia.lua", sourcePresent=true, tankBurst=true, target="tank", timer=18435},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Flame Breath – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Onyxia/Onyxia.lua", sourcePresent=true, tankBurst=true, target="tank", timer=18435, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Onyxia/Onyxia.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
})
