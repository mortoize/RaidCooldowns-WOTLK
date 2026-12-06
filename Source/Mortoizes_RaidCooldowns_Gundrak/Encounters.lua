MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_Gundrak", {
    {dbmID="Sladran", name="Slad'ran", npcs={29304}, rules={{event="SPELL_CAST_START", families={"DG", "DSAC"}, heroic=true, id="1", label="Poison Nova", spells={55081, 59842}, target="raid", window=4}}},
    {dbmID="Moorabi", name="Moorabi", npcs={29305}, iconSpell=55098},
    {dbmID="BloodstoneAnnihilator", name="Drakkari Colossus", npcs={29307}, iconSpell=59451},
    {dbmID="Galdarah", name="Gal'darah", npcs={29306}, iconSpell=59824},
    {dbmID="Eck", name="Eck the Ferocious", npcs={29932}, heroicOnly=true},
})
