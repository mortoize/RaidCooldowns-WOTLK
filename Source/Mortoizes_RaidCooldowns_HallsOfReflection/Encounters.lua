MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_HallsOfReflection", {
    {dbmID="Falric", name="Falric", npcs={38112}},
    {dbmID="Marwyn", name="Marwyn", npcs={38113}, iconSpell=72362, rules={{event="SPELL_AURA_APPLIED", families={"DG", "DSAC"}, heroic=true, id="1", label="Corrupted Flesh", spells={72436, 72363}, target="raid", window=4}}},
    {dbmID="LichKingEvent", name="Escape from Arthas", npcs={}},
})
