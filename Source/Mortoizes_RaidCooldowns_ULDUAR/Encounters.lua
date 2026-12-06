MortoizesRaidCooldowns:RegisterRaidModule("ULDUAR", {
    {
        iconSpell=62475, id="FlameLeviathan", name="Flame Leviathan", note="Járműves encounter: nincs alapértelmezett játékos-external CD-kiosztás.", npcs={33113},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/FlameLeviathan.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=63472, id="Ignis", name="Ignis the Furnace Master", npcs={33118},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Flame Jets", offset=-1, source="DBM-Ulduar/Ignis.lua", sourcePresent=true, target="raid", timer=63472},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Ignis.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=64733, id="Razorscale", name="Razorscale", npcs={33186},
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Flame Breath", offset=-1, source="DBM-Ulduar/Razorscale.lua", sourcePresent=true, tankBurst=true, target="tank", timer=64021},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Flame Breath – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Ulduar/Razorscale.lua", sourcePresent=true, tankBurst=true, target="tank", timer=64021, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Razorscale.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {abilitySource=true, families={"HOF"}, id="4", label="Hand of Freedom – manual movement assistance", manual=true, note="Leader request on selected player. No automatic claim that special encounter restraints can be removed.", source="DBM-Ulduar/Razorscale.lua", sourcePresent=true, spells={1044}, target="event"},
        },
    },
    {
        iconSpell=62776, id="XT002", name="XT-002 Deconstructor", npcs={33293},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Tympanic Tantrum", offset=-1, source="DBM-Ulduar/XT002.lua", sourcePresent=true, target="raid", timer=62776},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/XT002.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=63486, id="IronCouncil", name="Assembly of Iron", npcs={32867, 32927, 32857},
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cast", label="Fusion Punch", offset=0, source="DBM-Ulduar/IronCouncil.lua", sourcePresent=true, tankBurst=true, target="tank", timer=61903},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="2", kind="cast", label="Fusion Punch – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=0, source="DBM-Ulduar/IronCouncil.lua", sourcePresent=true, tankBurst=true, target="tank", timer=61903, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/IronCouncil.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=64002, id="Kologarn", name="Kologarn", npcs={32930},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Shockwave", offset=-1, source="DBM-Ulduar/Kologarn.lua", sourcePresent=true, target="raid", timer=63982},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Kologarn.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=64386, id="Auriaya", name="Auriaya", npcs={33515},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Sonic Screech", offset=-1, source="DBM-Ulduar/Auriaya.lua", sourcePresent=true, target="raid", timer=64688},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Auriaya.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=62526, id="Thorim", name="Thorim", npcs={32865},
        rules={
            {blockable=false, damageSchool="physical", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Unbalancing Strike", offset=-1, source="DBM-Ulduar/Thorim.lua", sourcePresent=true, tankBurst=true, target="tank", timer=62130},
            {blockable=false, damageSchool="physical", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Unbalancing Strike – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Ulduar/Thorim.lua", sourcePresent=true, tankBurst=true, target="tank", timer=62130, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Thorim.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="4", label="Frost Nova / Frostbolt Volley – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Ulduar/Thorim.lua", sourcePresent=true, spells={62597, 62605, 62580, 62604}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=62869, id="Freya", name="Freya", npcs={32906},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Ground Tremor (elder aktív)", offset=-1, source="DBM-Ulduar/Freya.lua", sourcePresent=true, target="raid", timer=62859},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Freya.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {abilitySource=true, families={"HOF"}, id="3", label="Hand of Freedom – manual movement assistance", manual=true, note="Leader request on selected player. No automatic claim that special encounter restraints can be removed.", source="DBM-Ulduar/Freya.lua", sourcePresent=true, spells={1044}, target="event"},
        },
    },
    {
        iconSpell=63631, id="Mimiron", manaDefault=60, name="Mimiron", npcs={33432},
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Plasma Blast", offset=-1, source="DBM-Ulduar/Mimiron.lua", sourcePresent=true, tankBurst=true, target="tank", timer=64529},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Plasma Blast – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Ulduar/Mimiron.lua", sourcePresent=true, tankBurst=true, target="tank", timer=64529, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Mimiron.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {abilitySource=true, families={"HOF"}, id="4", label="Hand of Freedom – manual movement assistance", manual=true, note="Leader request on selected player. No automatic claim that special encounter restraints can be removed.", source="DBM-Ulduar/Mimiron.lua", sourcePresent=true, spells={1044}, target="event"},
        },
    },
    {
        iconSpell=62660, id="GeneralVezax", name="General Vezax", npcs={33271},
        rules={
            {blockable=true, damageSchool="physical", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Surge of Darkness", offset=-1, source="DBM-Ulduar/GeneralVezax.lua", sourcePresent=true, tankBurst=true, target="tank", timer=62662},
            {blockable=true, damageSchool="physical", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Surge of Darkness – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Ulduar/GeneralVezax.lua", sourcePresent=true, tankBurst=true, target="tank", timer=62662, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/GeneralVezax.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=63138, id="YoggSaron", manaDefault=70, name="Yogg-Saron", npcs={33288},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Deafening Roar (0 keeper)", offset=-1, source="DBM-Ulduar/YoggSaron.lua", sourcePresent=true, target="raid", timer=64189},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/YoggSaron.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="3", label="Apathy – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Ulduar/YoggSaron.lua", sourcePresent=true, spells={64156}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=61968, id="Hodir", name="Hodir", npcs={32845, 32926}, preferredAura=5,
        rules={
            {event="SPELL_AURA_APPLIED", families={"DG"}, id="1", label="Frozen Blows – raidvédelem", source="DBM-Ulduar/Hodir.lua", sourcePresent=true, spells={62478, 63512}, target="raid"},
            {event="SPELL_AURA_APPLIED", families={"AM"}, id="2", instruction="Frost Resistance Aura + Aura Mastery", label="Frozen Blows – Frost Resistance Aura + AM", source="DBM-Ulduar/Hodir.lua", sourcePresent=true, spells={62478, 63512}, target="self"},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Hodir.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="4", label="Freeze – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Ulduar/Hodir.lua", sourcePresent=true, spells={62469}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=64412, id="Algalon", name="Algalon the Observer", npcs={32871},
        rules={
            {families={"DISP"}, id="1", kind="cast", label="Big Bang – kijelölt Dispersion soaker", offset=-3, source="DBM-Ulduar/Algalon.lua", sourcePresent=true, target="self", timer=64584},
            {blockable=false, damageSchool="mixed", event="SPELL_AURA_APPLIED_DOSE", families={"PS", "HOSAC", "GS"}, id="2", label="Phase Punch – tankvédelem", source="DBM-Ulduar/Algalon.lua", sourcePresent=true, spells={64412}, stacks=3, tankBurst=true, target="event"},
            {blockable=false, damageSchool="mixed", earthBurst=true, event="SPELL_AURA_APPLIED_DOSE", families={"ES"}, id="3", label="Phase Punch – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Ulduar/Algalon.lua", sourcePresent=true, spells={64412}, stacks=3, tankBurst=true, target="event", window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="4", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Ulduar/Algalon.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
})
