MortoizesRaidCooldowns:RegisterRaidModule("RS", {
    {
        iconSpell=74505, id="Baltharus", name="Baltharus the Warborn", npcs={39751},
        rules={
            {blockable=false, damageSchool="physical", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Blade Tempest – tankvédelem", offset=-1, source="DBM-ChamberOfAspects/Ruby/Baltharus.lua", sourcePresent=true, tankBurst=true, target="tank", timer=75125},
            {blockable=false, damageSchool="physical", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Blade Tempest – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-ChamberOfAspects/Ruby/Baltharus.lua", sourcePresent=true, tankBurst=true, target="tank", timer=75125, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-ChamberOfAspects/Ruby/Baltharus.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=74453, id="Saviana", name="Saviana Ragefire", npcs={39747},
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Flame Breath – tankvédelem", offset=-1, source="DBM-ChamberOfAspects/Ruby/Saviana.lua", sourcePresent=true, tankBurst=true, target="tank", timer=74403},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Flame Breath – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-ChamberOfAspects/Ruby/Saviana.lua", sourcePresent=true, tankBurst=true, target="tank", timer=74403, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-ChamberOfAspects/Ruby/Saviana.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=74384, id="Zarithrian", name="General Zarithrian", npcs={39746},
        rules={
            {blockable=false, damageSchool="physical", event="SPELL_AURA_APPLIED_DOSE", families={"PS", "HOSAC", "GS"}, id="1", label="Cleave Armor – tankvédelem", source="DBM-ChamberOfAspects/Ruby/Zarithrian.lua", sourcePresent=true, spells={74367}, stacks=3, tankBurst=true, target="event"},
            {blockable=false, damageSchool="physical", earthBurst=true, event="SPELL_AURA_APPLIED_DOSE", families={"ES"}, id="2", label="Cleave Armor – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-ChamberOfAspects/Ruby/Zarithrian.lua", sourcePresent=true, spells={74367}, stacks=3, tankBurst=true, target="event", window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-ChamberOfAspects/Ruby/Zarithrian.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=74562, id="Halion", manaDefault=60, name="Halion", npcs={39863}, planHeroic=true, preferredAura=6,
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Fiery Breath – fizikai tér tankja", npc=39863, offset=-1, source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, tankBurst=true, target="tank", timer=74525},
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="2", kind="cd,next", label="Dark Breath – twilight tank", npc=40142, offset=-1, source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, tankBurst=true, target="tank", timer=74806},
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="3", label="Soul Consumption – célpont védelme", source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, spells={74792}, target="event"},
            {families={"DG"}, id="4", kind="next", label="Twilight Cutter ablak – Dusk Shroud raidvédelem", note="A Cuttert kerülni kell; a CD a környező raidsebzésre szól, nem Cutter-soakra.", offset=-1, source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, target="raid", timer=74769},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="5", kind="cd,next", label="Fiery Breath – fizikai tér tankja – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", npc=39863, offset=-1, source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, tankBurst=true, target="tank", timer=74525, window=4},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="6", kind="cd,next", label="Dark Breath – twilight tank – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", npc=40142, offset=-1, source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, tankBurst=true, target="tank", timer=74806, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="7", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {abilitySource=true, families={"HOF"}, id="8", label="Hand of Freedom – manual movement assistance", manual=true, note="Leader request on selected player. No automatic claim that special encounter restraints can be removed.", source="DBM-ChamberOfAspects/Ruby/Halion.lua", sourcePresent=true, spells={1044}, target="event"},
        },
    },
})
