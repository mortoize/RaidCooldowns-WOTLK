MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_HallsOfStone", {
    {dbmID="MaidenOfGrief", name="Maiden of Grief", npcs={27975}, iconSpell=50760},
    {dbmID="Krystallus", name="Krystallus", npcs={27977}},
    {dbmID="BrannBronzebeard", name="Brann Escort Event", npcs={28070}},
    {dbmID="SjonnirTheIronshaper", name="Sjonnir the Ironshaper", npcs={27978}, iconSpell=50834, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Static Charge", spells={50834, 59846}, target="event", window=4}}},
})
