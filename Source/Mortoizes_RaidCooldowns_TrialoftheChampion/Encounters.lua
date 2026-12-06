MortoizesRaidCooldowns:RegisterDungeonModule("Dungeon_TrialoftheChampion", {
    {dbmID="GrandChampions", name="Grand Champions", npcs={34657, 34701, 34702, 34703, 34705, 35569, 35570, 35571, 35572, 35617}, iconSpell=67594},
    {dbmID="EadricthePure", name="Eadric the Pure", npcs={35119}, iconSpell=66935},
    {dbmID="Confessor", name="Argent Confessor Paletress", npcs={34928}, iconSpell=66537, rules={{event="SPELL_AURA_APPLIED", families={"HOSAC", "PS", "GS"}, heroic=true, id="1", label="Old Wounds", spells={66620, 67679}, target="event", window=4}}},
    {dbmID="BlackKnight", name="The Black Knight", npcs={35451, 10000}, iconSpell=67781},
})
