MortoizesRaidCooldowns:RegisterRaidModule("EOE", {
    {
        iconSpell=56505, id="Malygos", name="Malygos", npcs={28859},
        rules={
            {families={"DG"}, id="1", kind="cd,next", label="Vortex – raidvédelem", offset=-1, source="DBM-EyeOfEternity/Malygos.lua", sourcePresent=true, target="raid", timer=56105},
            {abilitySource=true, burst=true, burstDefault="manual", burstValue=0, families={"HERO"}, id="2", label="Heroism / Bloodlust – burst", note="Szerkeszthető burst-stratégia. Kézi időzítés: a raidvezető /mrc hero parancsa; nem automatikus varázslás.", once=true, source="DBM-EyeOfEternity/Malygos.lua", sourcePresent=true, spells={32182, 2825}, target="raid", window=10},
        },
    },
})
