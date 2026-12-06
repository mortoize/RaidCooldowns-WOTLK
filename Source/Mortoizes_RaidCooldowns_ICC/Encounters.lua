MortoizesRaidCooldowns:RegisterRaidModule("ICC", {
    {
        iconSpell=69146, id="LordMarrowgar", name="Lord Marrowgar", npcs={36612}, planHeroic=true, preferredAura=5,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Bone Storm – nyitó raidvédelem", offset=-1, source="DBM-Icecrown/TheLowerSpire/LordMarrowgar.lua", sourcePresent=true, target="raid", timer=69076},
            {event="SPELL_SUMMON", families={"PS", "HOSAC", "GS"}, id="2", label="Bone Spike – sérült célpont védelme", parallel=true, source="DBM-Icecrown/TheLowerSpire/LordMarrowgar.lua", sourcePresent=true, sourceTarget=true, spells={69062, 72669, 72670}, target="event"},
            {abilitySource=true, burst=true, burstDefault="pull", burstValue=10, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/TheLowerSpire/LordMarrowgar.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        cleaveSeal=1, iconSpell=70674, id="Deathwhisper", manaDefault=60, name="Lady Deathwhisper", npcs={36855}, planHeroic=true, preferredAura=5,
        rules={
            {families={"DG"}, id="1", kind="cd,var", label="Frostbolt Volley – raidvédelem", offset=-1, source="DBM-Icecrown/TheLowerSpire/Deathwhisper.lua", sourcePresent=true, target="raid", timer=72905},
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="2", kind="cast", label="P2 Frostbolt – tankvédelem", offset=0, source="DBM-Icecrown/TheLowerSpire/Deathwhisper.lua", sourcePresent=true, tankBurst=true, target="tank", timer=72007},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="3", kind="cast", label="P2 Frostbolt – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=0, source="DBM-Icecrown/TheLowerSpire/Deathwhisper.lua", sourcePresent=true, tankBurst=true, target="tank", timer=72007, window=4},
            {abilitySource=true, burst=true, burstDefault="stage", burstValue=2, families={"HERO"}, id="4", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/TheLowerSpire/Deathwhisper.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="5", label="Frostbolt Volley – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Icecrown/TheLowerSpire/Deathwhisper.lua", sourcePresent=true, spells={72905}, target="event", throttle=15, window=4},
        },
    },
    {
        cleaveSeal=true, iconSpell=69705, id="GunshipBattle", name="Gunship Battle", npcs={36939, 37215}, planHeroic=true,
        rules={
            {blockable=false, damageSchool="physical", event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="1", label="Wounding Strike – érintett tank", source="DBM-Icecrown/TheLowerSpire/GunshipBattle.lua", sourcePresent=true, spells={69651}, tankBurst=true, target="event"},
            {blockable=false, damageSchool="physical", earthBurst=true, event="SPELL_AURA_APPLIED", families={"ES"}, id="2", label="Wounding Strike – érintett tank – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Icecrown/TheLowerSpire/GunshipBattle.lua", sourcePresent=true, spells={69651}, tankBurst=true, target="event", window=4},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/TheLowerSpire/GunshipBattle.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=72444, id="Deathbringer", name="Deathbringer Saurfang", npcs={37813}, planHeroic=true,
        rules={
            {event="SPELL_AURA_APPLIED", families={"HOP"}, id="1", label="Boiling Blood – HoP a célpontra", nonTank=true, source="DBM-Icecrown/TheLowerSpire/Deathbringer.lua", sourcePresent=true, spells={72385, 72441, 72442, 72443}, target="event"},
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="2", label="Mark of the Fallen Champion – külső védelem", source="DBM-Icecrown/TheLowerSpire/Deathbringer.lua", sourcePresent=true, spells={72293}, target="event"},
            {burst=true, burstDefault="event", event="SPELL_AURA_APPLIED", families={"HERO"}, id="3", label="Frenzy – Heroism / Bloodlust", once=true, source="DBM-Icecrown/TheLowerSpire/Deathbringer.lua", sourcePresent=true, spells={72737}, target="raid", window=10},
        },
    },
    {
        iconSpell=69195, id="Festergut", name="Festergut", npcs={36626}, planHeroic=true,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Pungent Blight – Divine Sacrifice / DG", offset=-1, source="DBM-Icecrown/ThePlagueworks/Festergut.lua", sourcePresent=true, target="raid", timer=69195},
            {blockable=true, damageSchool="physical", event="SPELL_AURA_APPLIED_DOSE", families={"PS", "HOSAC", "GS"}, id="2", label="3. Inhale – tankvédelem", source="DBM-Icecrown/ThePlagueworks/Festergut.lua", sourcePresent=true, spells={69166, 71912}, stacks=3, tankBurst=true, target="tank"},
            {blockable=true, damageSchool="physical", earthBurst=true, event="SPELL_AURA_APPLIED_DOSE", families={"ES"}, id="3", label="3. Inhale – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Icecrown/ThePlagueworks/Festergut.lua", sourcePresent=true, spells={69166, 71912}, stacks=3, tankBurst=true, target="tank", window=4},
            {abilitySource=true, burst=true, burstDefault="pull", burstValue=10, families={"HERO"}, id="4", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/ThePlagueworks/Festergut.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=69674, id="Rotface", name="Rotface", npcs={36627}, planHeroic=true,
        rules={
            {families={"DG"}, id="1", kind="cast", label="Unstable Ooze Explosion – raidvédelem", offset=-1, source="DBM-Icecrown/ThePlagueworks/Rotface.lua", sourcePresent=true, target="raid", timer=69839},
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="2", label="Mutated Infection – célpont védelme", source="DBM-Icecrown/ThePlagueworks/Rotface.lua", sourcePresent=true, spells={69674, 71224, 73022, 73023}, target="event"},
            {abilitySource=true, burst=true, burstDefault="pull", burstValue=10, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/ThePlagueworks/Rotface.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {event="SPELL_AURA_APPLIED", families={"HOF"}, id="4", label="Sticky Ooze – Hand of Freedom on tank", onlyTank=true, source="DBM-Icecrown/ThePlagueworks/Rotface.lua", sourcePresent=true, spells={71208}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=70447, id="Putricide", manaDefault=60, name="Professor Putricide", npcs={36678}, planHeroic=true,
        rules={
            {event="SPELL_AURA_APPLIED", families={"PS", "HOSAC", "GS"}, id="1", label="Volatile Ooze Adhesive – célpont védelme", source="DBM-Icecrown/ThePlagueworks/Putricide.lua", sourcePresent=true, spells={70447, 72836, 72837, 72838}, target="event"},
            {blockable=false, damageSchool="mixed", event="SPELL_AURA_APPLIED_DOSE", families={"PS", "HOSAC", "GS"}, id="2", label="Mutated Plague 3+ – tankvédelem", source="DBM-Icecrown/ThePlagueworks/Putricide.lua", sourcePresent=true, spells={72451, 72463, 72671, 72672}, stacks=3, tankBurst=true, target="event"},
            {event="SPELL_AURA_APPLIED_DOSE", families={"DG"}, id="3", label="Mutated Plague 3+ – raidvédelem", source="DBM-Icecrown/ThePlagueworks/Putricide.lua", sourcePresent=true, spells={72451, 72463, 72671, 72672}, stacks=3, target="raid"},
            {blockable=false, damageSchool="mixed", earthBurst=true, event="SPELL_AURA_APPLIED_DOSE", families={"ES"}, id="4", label="Mutated Plague 3+ – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Icecrown/ThePlagueworks/Putricide.lua", sourcePresent=true, spells={72451, 72463, 72671, 72672}, stacks=3, tankBurst=true, target="event", window=4},
            {abilitySource=true, burst=true, burstDefault="stage", burstValue=3, families={"HERO"}, id="5", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/ThePlagueworks/Putricide.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {event="SPELL_AURA_APPLIED", families={"HOP"}, id="6", label="Gaseous Bloat – HoP a piros ooze célpontjára", nonTank=true, source="DBM-Icecrown/ThePlagueworks/Putricide.lua", sourcePresent=true, spells={70672, 72455, 72832, 72833}, target="event"},
        },
    },
    {
        iconSpell=72999, id="BPCouncil", name="Blood Prince Council", npcs={37970, 37972, 37973}, planHeroic=true, preferredAura=6,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Empowered Shock Vortex – raidvédelem", offset=-1, source="DBM-Icecrown/TheCrimsonHall/BPCouncil.lua", sourcePresent=true, target="raid", timer=72039},
            {event="SPELL_CAST_START", families={"AM"}, id="2", instruction="Fire Resistance Aura + Aura Mastery", label="Empowered Flames – Fire Resistance Aura + AM", source="DBM-Icecrown/TheCrimsonHall/BPCouncil.lua", sourcePresent=true, spells={72040}, target="self"},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/TheCrimsonHall/BPCouncil.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
    {
        iconSpell=71772, id="Lanathel", manaDefault=50, name="Blood-Queen Lana'thel", npcs={37955}, planHeroic=true, preferredAura=4,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Légifázis / Bloodbolt Whirl – raidvédelem", offset=4, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, target="raid", timer=73070},
            {families={"AM"}, id="2", instruction="Shadow Resistance Aura + Aura Mastery", kind="cd,next", label="Légifázis – Shadow Resistance Aura + AM", offset=4, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, target="self", timer=73070},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="3", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {families={"FW"}, id="4", kind="next", label="Incite Terror – Fear Ward", note="Saját magadra fear előtt, hogy utána dispellezni tudj. A célpont nem módosítható.", offset=-8, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="5", kind="next", label="Incite Terror – Tremor Totem / 1. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=1, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="6", kind="next", label="Incite Terror – Tremor Totem / 2. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=2, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="7", kind="next", label="Incite Terror – Tremor Totem / 3. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=3, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="8", kind="next", label="Incite Terror – Tremor Totem / 4. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=4, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="9", kind="next", label="Incite Terror – Tremor Totem / 5. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=5, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="10", kind="next", label="Incite Terror – Tremor Totem / 6. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=6, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="11", kind="next", label="Incite Terror – Tremor Totem / 7. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=7, target="self", timer=73070, window=4},
            {families={"TREMOR"}, id="12", kind="next", label="Incite Terror – Tremor Totem / 8. csoport", note="Csak az adott alcsoport shamanjai. Fear előtt tedd le; a hatótáv és a pulse tényleges lefedése nem garantált.", offset=-3, source="DBM-Icecrown/TheCrimsonHall/Lanathel.lua", sourcePresent=true, subgroup=8, target="self", timer=73070, window=4},
        },
    },
    {
        cleaveSeal=true, friendlyNPC={id=36789, name="Valithria"}, iconSpell=70633, id="Valithria", manaDefault=70, name="Valithria Dreamwalker", npcs={36789}, planHeroic=true, preferredAura=6,
        rules={
            {event="SPELL_AURA_APPLIED", families={"DG"}, id="1", label="Lay Waste – raidvédelem", source="DBM-Icecrown/FrostwingHalls/Valithria.lua", sourcePresent=true, spells={69325, 71730}, target="raid"},
            {event="SPELL_AURA_APPLIED", families={"AM"}, id="2", instruction="Fire Resistance Aura + Aura Mastery", label="Lay Waste – Fire Resistance Aura + AM", source="DBM-Icecrown/FrostwingHalls/Valithria.lua", sourcePresent=true, spells={69325, 71730}, target="self"},
            {abilitySource=true, event="SPELL_CAST_SUCCESS", families={"GS"}, id="3", label="Heroism / Bloodlust heal burst – GS Valithriára", source="DBM-Icecrown/FrostwingHalls/Valithria.lua", sourcePresent=true, spells={32182, 2825}, target="Valithria", window=8},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="4", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/FrostwingHalls/Valithria.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {delay=0, event="SPELL_AURA_APPLIED", families={"HOF"}, id="5", label="Frostbolt Volley – Hand of Freedom on tank", movement=true, onlyTank=true, source="DBM-Icecrown/FrostwingHalls/Valithria.lua", sourcePresent=true, spells={70759}, target="event", throttle=15, window=4},
        },
    },
    {
        iconSpell=69762, id="Sindragosa", manaDefault=60, name="Sindragosa", npcs={36853}, planHeroic=true, preferredAura=5,
        rules={
            {blockable=false, damageSchool="magic", families={"PS", "HOSAC", "GS"}, id="1", kind="cd,next", label="Frost Breath – tankvédelem", offset=-1, source="DBM-Icecrown/FrostwingHalls/Sindragosa.lua", sourcePresent=true, tankBurst=true, target="tank", timer=69649},
            {families={"DG"}, id="2", kind="cd,next", label="Mystic Buffet / P3 – raidvédelem", offset=-1, source="DBM-Icecrown/FrostwingHalls/Sindragosa.lua", sourcePresent=true, target="raid", timer=70128},
            {families={"AM"}, id="3", instruction="Frost Resistance Aura + Aura Mastery", kind="cd,next", label="Mystic Buffet / P3 – Frost Resistance Aura + AM", offset=-1, source="DBM-Icecrown/FrostwingHalls/Sindragosa.lua", sourcePresent=true, target="self", timer=70128},
            {blockable=false, damageSchool="magic", earthBurst=true, families={"ES"}, id="4", kind="cd,next", label="Frost Breath – tankvédelem – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", offset=-1, source="DBM-Icecrown/FrostwingHalls/Sindragosa.lua", sourcePresent=true, tankBurst=true, target="tank", timer=69649, window=4},
            {abilitySource=true, burst=true, burstDefault="stage", burstValue=2, families={"HERO"}, id="5", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/FrostwingHalls/Sindragosa.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
            {families={"HOF"}, id="6", label="Air phase – Hand of Freedom on slowed tanks", note="DBM air phase: only named living tanks with an observed Frost Breath slow. Movement help, independent of defensive cooldown exhaustion.", source="DBM-Icecrown/FrostwingHalls/Sindragosa.lua", sourcePresent=true, spells={69649, 71056, 71057, 71058, 73061, 73062, 73063, 73064}, stage=1.5, target="event", window=4},
        },
    },
    {
        iconSpell=70337, id="LichKing", manaDefault=70, name="The Lich King", npcs={36597}, planHeroic=true, preferredAura=4,
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Infest – Divine Sacrifice / DG rotáció", offset=-1, source="DBM-Icecrown/TheFrozenThrone/LichKing.lua", sourcePresent=true, target="raid", timer=70541},
            {blockable=false, damageSchool="mixed", delay=3, event="SPELL_CAST_SUCCESS", families={"PS", "HOSAC", "GS"}, id="2", label="Soul Reaper – az érintett tank védelme", source="DBM-Icecrown/TheFrozenThrone/LichKing.lua", sourcePresent=true, spells={69409, 73797, 73798, 73799}, tankBurst=true, target="event", window=6},
            {event="SPELL_CAST_SUCCESS", families={"PS", "HOSAC", "GS"}, id="3", label="Harvest Soul – célpont védelme", normal=true, source="DBM-Icecrown/TheFrozenThrone/LichKing.lua", sourcePresent=true, spells={68980, 74325, 74326, 74327}, target="event"},
            {event="SPELL_CAST_SUCCESS", families={"DG"}, heroic=true, id="4", label="Harvest Souls – raidvédelem", source="DBM-Icecrown/TheFrozenThrone/LichKing.lua", sourcePresent=true, spells={73654, 74295, 74296, 74297}, target="raid"},
            {blockable=false, damageSchool="mixed", delay=3, earthBurst=true, event="SPELL_CAST_SUCCESS", families={"ES"}, id="5", label="Soul Reaper – az érintett tank védelme – Earth Shield burst-segítség", note="Csak a bursthöz, saját CD-k után, hiányzó pajzsra; nem fenntartási figyelmeztetés és nem sebzéscsökkentő CD.", source="DBM-Icecrown/TheFrozenThrone/LichKing.lua", sourcePresent=true, spells={69409, 73797, 73798, 73799}, tankBurst=true, target="event", window=4},
            {abilitySource=true, burst=true, burstDefault="stage", burstValue=3, families={"HERO"}, id="6", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-Icecrown/TheFrozenThrone/LichKing.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
}, {location={map="IcecrownCitadel", floors={[3]="Deathbringer",[4]="Sindragosa",[6]="Lanathel",[7]="LichKing",[8]="LichKing"},
    rooms={["Deathbringer's Rise"]="Deathbringer", Frostmourne="LichKing", ["Oratory of the Damned"]="Deathwhisper", ["Putricide's Laboratory of Alchemical Horrors and Fun"]="Putricide", ["Royal Quarters"]="Lanathel", ["The Frost Queen's Lair"]="Sindragosa", ["The Frozen Throne"]="LichKing"}},
    initialProfile={name="Festergut research", plan={boss="Festergut", mode=4, rows={{family="DG", id="1", key=69195, lead=5, occurrence=1, offset=-1, pin="", target="raid", trigger="timer", window=4}, {family="DG", id="2", key=69195, lead=5, occurrence=2, offset=-1, pin="", target="raid", trigger="timer", window=4}, {family="DG", id="3", key=69195, lead=5, occurrence=3, offset=-1, pin="", target="raid", trigger="timer", window=4}}}},
})
