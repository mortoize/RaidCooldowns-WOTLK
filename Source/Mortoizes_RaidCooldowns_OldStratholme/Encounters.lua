MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_OldStratholme", {
    {dbmID="Meathook", name="Meathook", npcs={26529}, rules={{event="SPELL_CAST_SUCCESS", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Constricting Chains", spells={52696, 58823}, target="event", window=4}}},
    {dbmID="SalrammTheFleshcrafter", name="Salramm the Fleshcrafter", npcs={26530}},
    {dbmID="ChronoLordEpoch", name="Chrono-Lord Epoch", npcs={26532}},
    {dbmID="MalGanis", name="Mal'Ganis", npcs={26533}},
    {key="InfiniteCorruptor", name="Infinite Corruptor", npcs={32273}, heroicOnly=true},
})
