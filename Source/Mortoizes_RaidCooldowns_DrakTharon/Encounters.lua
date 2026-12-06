MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_DrakTharon", {
    {dbmID="Trollgore", name="Trollgore", npcs={26630}},
    {dbmID="NovosTheSummoner", name="Novos the Summoner", npcs={26631}, iconSpell=59856},
    {dbmID="KingDred", name="King Dred", npcs={27483}, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Grievous Bite", spells={48920}, target="event", window=4}}},
    {dbmID="ProphetTharonja", name="The Prophet Tharon'ja", npcs={26632}},
})
