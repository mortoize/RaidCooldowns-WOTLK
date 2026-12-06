MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_UtgardeKeep", {
    {dbmID="Keleseth", name="Prince Keleseth", npcs={23953}, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Frost Tomb", spells={48400}, target="event", window=4}}},
    {dbmID="ConstructorAndController", name="Skarvald & Dalronn", npcs={24200, 24201}},
    {dbmID="IngvarThePlunderer", name="Ingvar the Plunderer", npcs={23980, 23954}, iconSpell=42729},
})
