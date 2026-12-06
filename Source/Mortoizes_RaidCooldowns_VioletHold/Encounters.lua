MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_VioletHold", {
    {dbmID="Erekem", name="Erekem", npcs={29315}},
    {dbmID="Ichoron", name="Ichoron", npcs={29313}},
    {dbmID="Lavanthor", name="Lavanthor", npcs={29312}},
    {dbmID="Moragg", name="Moragg", npcs={29316}, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Optic Link", spells={54396}, target="event", window=4}}},
    {dbmID="Xevoss", name="Xevozz", npcs={29266}},
    {dbmID="Zuramat", name="Zuramat the Obliterator", npcs={29314}, iconSpell=54343},
    {dbmID="Cyanigosa", name="Cyanigosa", npcs={31134}, iconSpell=59374},
})
