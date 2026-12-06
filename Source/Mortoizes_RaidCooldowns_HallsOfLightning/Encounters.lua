MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_HallsOfLightning", {
    {dbmID="Bjarngrin", name="General Bjarngrim", npcs={28586}, iconSpell=52027},
    {dbmID="Volkhan", name="Volkhan", npcs={28587}},
    {dbmID="Ionar", name="Ionar", npcs={28546}, iconSpell=52658},
    {dbmID="Loken", name="Loken", npcs={28923}, iconSpell=52960, rules={{event="SPELL_CAST_START", families={"DG", "DSAC"}, heroic=true, id="1", label="Lightning Nova", spells={52960, 59835}, target="raid", window=4}}},
})
