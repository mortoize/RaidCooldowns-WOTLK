MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_AzjolNerub", {
    {dbmID="Krikthir", name="Krik'thir the Gatewatcher", npcs={28684}, iconSpell=52592},
    {dbmID="Hadronox", name="Hadronox", npcs={28921}, iconSpell=53400, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Leech Poison", spells={53030, 59417}, target="event", window=4}}},
    {dbmID="Anubarak", name="Anub'arak (Party)", npcs={29120}},
})
