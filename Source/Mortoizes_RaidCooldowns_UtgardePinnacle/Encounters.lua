MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_UtgardePinnacle", {
    {dbmID="SvalaSorrowgrave", name="Svala Sorrowgrave", npcs={29281}},
    {dbmID="GortokPalehoof", name="Gortok Palehoof", npcs={26687}, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Impale", spells={48261, 59268}, target="event", window=4}}},
    {dbmID="SkadiTheRuthless", name="Skadi the Ruthless", npcs={26693}, iconSpell=59322},
    {dbmID="Ymiron", name="King Ymiron", npcs={26861}},
})
