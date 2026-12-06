MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_TheNexus", {
    {dbmID="Commander", name="Commander Kolurg / Commander Stoutbeard", npcs={26798, 26796}, iconSpell=38619, heroicOnly=true},
    {dbmID="GrandMagusTelestra", name="Grand Magus Telestra", npcs={26731}},
    {dbmID="Anomalus", name="Anomalus", npcs={26763}},
    {dbmID="OrmorokTheTreeShaper", name="Ormorok the Tree-Shaper", npcs={26794}, iconSpell=47981},
    {dbmID="Keristrasza", name="Keristrasza", npcs={26723}, rules={{event="SPELL_CAST_SUCCESS", families={"HOF"}, heroic=true, id="1", label="Crystal Chains", spells={50997}, target="event", window=4}}},
})
