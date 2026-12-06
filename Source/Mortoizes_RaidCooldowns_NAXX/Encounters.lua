MortoizesRaidCooldowns:RegisterRaidModule("NAXX", {
    {
        iconSpell=28785, id="Anub'Rekhan", name="Anub'Rekhan", npcs={15956},
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Locust Swarm – kite tank", offset=-1, source="DBM-Naxx/ArachnidQuarter/Anub'Rekhan.lua", sourcePresent=true, tankBurst=true, target="tank", timer=28785},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Locust Swarm – kite tank – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Naxx/ArachnidQuarter/Anub'Rekhan.lua", sourcePresent=true, tankBurst=true, target="tank", timer=28785, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ArachnidQuarter/Anub'Rekhan.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=28131, id="Faerlina", name="Grand Widow Faerlina", npcs={15953},
        rules={
            {blockable=true, damageSchool="physical", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Frenzy – tankvédelem", offset=-1, source="DBM-Naxx/ArachnidQuarter/Faerlina.lua", sourcePresent=true, tankBurst=true, target="tank", timer=28131},
            {blockable=true, damageSchool="physical", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Frenzy – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Naxx/ArachnidQuarter/Faerlina.lua", sourcePresent=true, tankBurst=true, target="tank", timer=28131, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ArachnidQuarter/Faerlina.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=28622, id="Maexxna", name="Maexxna", npcs={15952},
        rules={
            {blockable=true, damageSchool="physical", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Web Spray – tankvédelem", offset=-1, source="DBM-Naxx/ArachnidQuarter/Maexxna.lua", sourcePresent=true, tankBurst=true, target="tank", timer=29484},
            {blockable=true, damageSchool="physical", earthBurst=true, families={"ES"}, id="2", kind="cd,next", label="Web Spray – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Naxx/ArachnidQuarter/Maexxna.lua", sourcePresent=true, tankBurst=true, target="tank", timer=29484, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ArachnidQuarter/Maexxna.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=32329, id="Loatheb", name="Loatheb", npcs={16011},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Inevitable Doom – raidvédelem", offset=-1, source="DBM-Naxx/PlagueQuarter/Loatheb.lua", sourcePresent=true, target="raid", timer=29204},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/PlagueQuarter/Loatheb.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=28169, id="Grobbulus", name="Grobbulus", npcs={15931},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Slime Spray – raidvédelem", offset=-1, source="DBM-Naxx/ConstructQuarter/Grobbulus.lua", sourcePresent=true, target="raid", timer=54364},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ConstructQuarter/Grobbulus.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=28863, id="Horsemen", name="The Four Horsemen", npcs={16063, 16064, 16065, 30549},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Meteor – raidvédelem", offset=-1, source="DBM-Naxx/MilitaryQuarter/Horsemen.lua", sourcePresent=true, target="raid", timer=57467},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/MilitaryQuarter/Horsemen.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=29247, id="Noth", name="Noth the Plaguebringer", note="Átoklevétel és addkezelés; nincs kötelező external rotáció.", npcs={15954},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/PlagueQuarter/Noth.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="2", label="Cripple – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Naxx/PlagueQuarter/Noth.lua", sourcePresent=true, spells={29212, 54814}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=30122, id="Heigan", name="Heigan the Unclean", note="A táncot teljesíteni kell; nincs sebzést kiváltó external-terv.", npcs={15936},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/PlagueQuarter/Heigan.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=29107, id="Razuvious", name="Instructor Razuvious", note="A tankolás az irányított addok feladata.", npcs={16061},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/MilitaryQuarter/Razuvious.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        id="Gothik", name="Gothik the Harvester", note="Oldalak és addok kezelése; nincs kötelező external rotáció.", npcs={16060},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/MilitaryQuarter/Gothik.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=28089, id="Thaddius", name="Thaddius", note="Polaritás szerinti helyezkedés; nincs kötelező external rotáció.", npcs={15928},
        rules={
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="1", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ConstructQuarter/Thaddius.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=1857, id="Patchwerk", name="Patchwerk", npcs={16028},
        rules={
            {blockable=false, damageSchool="physical", event="SPELL_DAMAGE", families={"PS", "HOSAC", "GS"}, id="1", label="Hateful Strike tank – external rotáció", source="DBM-Naxx/ConstructQuarter/Patchwerk.lua", sourcePresent=true, spells={28308, 59192}, tankBurst=true, target="event", throttle=20},
            {blockable=false, damageSchool="physical", earthBurst=true, event="SPELL_DAMAGE", families={"ES"}, id="2", label="Hateful Strike tank – external rotáció – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Naxx/ConstructQuarter/Patchwerk.lua", sourcePresent=true, spells={28308, 59192}, tankBurst=true, target="event", throttle=20, window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ConstructQuarter/Patchwerk.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=19451, id="Gluth", name="Gluth", npcs={15932},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Decimate – raid helyreállítás alatti védelem", offset=0, source="DBM-Naxx/ConstructQuarter/Gluth.lua", sourcePresent=true, target="raid", timer=28374},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/ConstructQuarter/Gluth.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=28547, id="Sapphiron", name="Sapphiron", npcs={15989}, preferredAura=5,
        rules={
            {families={"AM"}, id="1", instruction="Frost Resistance Aura + Aura Mastery", kind="cd,next", label="Life Drain ablak – Frost Aura raidvédelem", offset=-1, source="DBM-Naxx/FrostwyrmLair/Sapphiron.lua", sourcePresent=true, target="self", timer=28542},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/FrostwyrmLair/Sapphiron.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="3", label="Chill – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Naxx/FrostwyrmLair/Sapphiron.lua", sourcePresent=true, spells={28547, 55699}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=27819, id="Kel'Thuzad", manaDefault=60, name="Kel'Thuzad", npcs={15990},
        rules={
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="1", label="Frost Blast – célpont védelme", source="DBM-Naxx/FrostwyrmLair/Kel'Thuzad.lua", sourcePresent=true, spells={27808}, target="event"},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Naxx/FrostwyrmLair/Kel'Thuzad.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
})
