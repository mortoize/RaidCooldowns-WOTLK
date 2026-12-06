-- Boss chambers only. Overhead sources are preferred after visual review.
-- Changed camera/framing gets a new stable ID; never silently move old assignments.
local addonName, private = ...
if private.disabled then return end
local folder = "Interface\\AddOns\\" .. addonName .. "\\rooms\\"
private.backgroundSources = {}
private.chambers = {}
private.replacedChambers = {}
private.maps[100] = {"Lord Marrowgar", {{kind="image", scope="boss_chamber", path=folder .. "room_100.tga", width=1024, height=539, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[100] = "https://i.imgur.com/rapZ3s3.jpeg"
private.chambers[100] = {instance="Icecrown Citadel", category="raid", boss="Lord Marrowgar", view="Main", camera="overhead", scope="boss_chamber"}
private.maps[101] = {"Lady Deathwhisper - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_101.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[101] = "https://cdn.raidplan.io/raid/wow.icecrown/map/02.deathwhisper-main.jpg"
private.chambers[101] = {instance="Icecrown Citadel", category="raid", boss="Lady Deathwhisper", view="Main", camera="perspective", scope="boss_chamber"}
private.maps[102] = {"Lady Deathwhisper - Left - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_102.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[102] = "https://cdn.raidplan.io/raid/wow.icecrown/map/02.deathwhisper-left.jpg"
private.chambers[102] = {instance="Icecrown Citadel", category="raid", boss="Lady Deathwhisper", view="Left", camera="perspective", scope="boss_chamber"}
private.maps[103] = {"Lady Deathwhisper - Right - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_103.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[103] = "https://cdn.raidplan.io/raid/wow.icecrown/map/02.deathwhisper-right.jpg"
private.chambers[103] = {instance="Icecrown Citadel", category="raid", boss="Lady Deathwhisper", view="Right", camera="perspective", scope="boss_chamber"}
private.maps[104] = {"Gunship Battle", {{kind="image", scope="boss_chamber", path=folder .. "room_104.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[104] = "https://cdn.raidplan.io/raid/wow.icecrown/map/03.gunship-ship.jpg"
private.chambers[104] = {instance="Icecrown Citadel", category="raid", boss="Gunship Battle", view="Ship", camera="overhead", scope="boss_chamber"}
private.maps[10105] = {"Deathbringer Saurfang - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10105.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10105] = "https://cdn.raidplan.io/raid/wow.icecrown/map/04.saurfang-alt.jpg"
private.chambers[10105] = {instance="Icecrown Citadel", category="raid", boss="Deathbringer Saurfang", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10106] = {"Festergut - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10106.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10106] = "https://cdn.raidplan.io/raid/wow.icecrown/map/05.festergut-alt.jpg"
private.chambers[10106] = {instance="Icecrown Citadel", category="raid", boss="Festergut", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10107] = {"Rotface - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10107.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10107] = "https://cdn.raidplan.io/raid/wow.icecrown/map/06.rotface-alt.jpg"
private.chambers[10107] = {instance="Icecrown Citadel", category="raid", boss="Rotface", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10108] = {"Professor Putricide - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10108.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10108] = "https://cdn.raidplan.io/raid/wow.icecrown/map/07.putricide-alt.jpg"
private.chambers[10108] = {instance="Icecrown Citadel", category="raid", boss="Professor Putricide", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10109] = {"Blood Prince Council - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10109.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10109] = "https://cdn.raidplan.io/raid/wow.icecrown/map/08.council-side.jpg"
private.chambers[10109] = {instance="Icecrown Citadel", category="raid", boss="Blood Prince Council", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10111] = {"Blood-Queen Lana'thel - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10111.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10111] = "https://cdn.raidplan.io/raid/wow.icecrown/map/09.lanathel-alt.jpg"
private.chambers[10111] = {instance="Icecrown Citadel", category="raid", boss="Blood-Queen Lana'thel", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10112] = {"Valithria Dreamwalker - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10112.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10112] = "https://cdn.raidplan.io/raid/wow.icecrown/map/10.valithria-alt.jpg"
private.chambers[10112] = {instance="Icecrown Citadel", category="raid", boss="Valithria Dreamwalker", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10113] = {"Sindragosa - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10113.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[10113] = "https://cdn.raidplan.io/raid/wow.icecrown/map/11.sindragosa-alt.jpg"
private.chambers[10113] = {instance="Icecrown Citadel", category="raid", boss="Sindragosa", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[114] = {"The Lich King", {{kind="image", scope="boss_chamber", path=folder .. "room_114.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[114] = "https://cdn.raidplan.io/raid/wow.icecrown/map/12.lichking-main.jpg"
private.chambers[114] = {instance="Icecrown Citadel", category="raid", boss="The Lich King", view="Main", camera="overhead", scope="boss_chamber"}
private.maps[115] = {"The Lich King - Down", {{kind="image", scope="boss_chamber", path=folder .. "room_115.tga", width=1024, height=577, textureWidth=1024, textureHeight=1024}}}
private.backgroundSources[115] = "https://cdn.raidplan.io/raid/wow.icecrown/map/12.lichking-down.jpg"
private.chambers[115] = {instance="Icecrown Citadel", category="raid", boss="The Lich King", view="Down", camera="overhead", scope="boss_chamber"}
private.maps[10200] = {"The Northrend Beasts - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[10200] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[10200] = {instance="Trial of the Crusader", category="raid", boss="The Northrend Beasts", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10201] = {"Lord Jaraxxus - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[10201] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[10201] = {instance="Trial of the Crusader", category="raid", boss="Lord Jaraxxus", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10202] = {"Faction Champions - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[10202] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[10202] = {instance="Trial of the Crusader", category="raid", boss="Faction Champions", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[10203] = {"Twin Val'kyr - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[10203] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[10203] = {instance="Trial of the Crusader", category="raid", boss="Twin Val'kyr", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[204] = {"Anub'arak - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_204.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[204] = "https://cdn.raidplan.io/raid/wow.togc/map/05.anubarak-side.jpg"
private.chambers[204] = {instance="Trial of the Crusader", category="raid", boss="Anub'arak", view="Side", camera="perspective", scope="boss_chamber"}
private.maps[300] = {"Flame Leviathan", {{kind="image", scope="boss_chamber", path=folder .. "room_300.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[300] = "https://cdn.raidplan.io/raid/wow.ulduar/map/01.leviathan-main.jpg"
private.chambers[300] = {instance="Ulduar", category="raid", boss="Flame Leviathan", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[301] = {"Ignis the Furnace Master", {{kind="image", scope="boss_chamber", path=folder .. "room_301.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[301] = "https://cdn.raidplan.io/raid/wow.ulduar/map/02.ignis-main.jpg"
private.chambers[301] = {instance="Ulduar", category="raid", boss="Ignis the Furnace Master", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[302] = {"Razorscale", {{kind="image", scope="boss_chamber", path=folder .. "room_302.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[302] = "https://cdn.raidplan.io/raid/wow.ulduar/map/03.razorscale-zoomed.jpg"
private.chambers[302] = {instance="Ulduar", category="raid", boss="Razorscale", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[303] = {"XT-002 Deconstructor", {{kind="image", scope="boss_chamber", path=folder .. "room_303.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[303] = "https://cdn.raidplan.io/raid/wow.ulduar/map/04.xt-main.jpg"
private.chambers[303] = {instance="Ulduar", category="raid", boss="XT-002 Deconstructor", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[304] = {"Assembly of Iron - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_304.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[304] = "https://cdn.raidplan.io/raid/wow.ulduar/map/05.assembly-main.jpg"
private.chambers[304] = {instance="Ulduar", category="raid", boss="Assembly of Iron", view="Overhead", camera="perspective", scope="boss_chamber"}
private.maps[305] = {"Kologarn - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_305.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[305] = "https://cdn.raidplan.io/raid/wow.ulduar/map/06.kologarn-main.jpg"
private.chambers[305] = {instance="Ulduar", category="raid", boss="Kologarn", view="Overhead", camera="perspective", scope="boss_chamber"}
private.maps[306] = {"Auriaya - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_306.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[306] = "https://cdn.raidplan.io/raid/wow.ulduar/map/07.auriaya-zoomed.jpg"
private.chambers[306] = {instance="Ulduar", category="raid", boss="Auriaya", view="Stairs", camera="perspective", scope="boss_chamber"}
private.maps[307] = {"Hodir", {{kind="image", scope="boss_chamber", path=folder .. "room_307.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[307] = "https://cdn.raidplan.io/raid/wow.ulduar/map/08.hodir-main.jpg"
private.chambers[307] = {instance="Ulduar", category="raid", boss="Hodir", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[308] = {"Thorim", {{kind="image", scope="boss_chamber", path=folder .. "room_308.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[308] = "https://cdn.raidplan.io/raid/wow.ulduar/map/09.thorim-arena.jpg"
private.chambers[308] = {instance="Ulduar", category="raid", boss="Thorim", view="Arena", camera="overhead", scope="boss_chamber"}
private.maps[312] = {"Freya", {{kind="image", scope="boss_chamber", path=folder .. "room_312.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[312] = "https://cdn.raidplan.io/raid/wow.ulduar/map/10.freya-main.jpg"
private.chambers[312] = {instance="Ulduar", category="raid", boss="Freya", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[313] = {"Mimiron", {{kind="image", scope="boss_chamber", path=folder .. "room_313.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[313] = "https://cdn.raidplan.io/raid/wow.ulduar/map/11.mimiron-hole.jpg"
private.chambers[313] = {instance="Ulduar", category="raid", boss="Mimiron", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[314] = {"General Vezax - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_314.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[314] = "https://cdn.raidplan.io/raid/wow.ulduar/map/12.vezax-main.jpg"
private.chambers[314] = {instance="Ulduar", category="raid", boss="General Vezax", view="Overhead", camera="perspective", scope="boss_chamber"}
private.maps[315] = {"Yogg-Saron - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_315.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[315] = "https://cdn.raidplan.io/raid/wow.ulduar/map/13.yogg-main.jpg"
private.chambers[315] = {instance="Ulduar", category="raid", boss="Yogg-Saron", view="Boss", camera="perspective", scope="boss_chamber"}
private.maps[316] = {"Yogg-Saron - Brain", {{kind="image", scope="boss_chamber", path=folder .. "room_316.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[316] = "https://cdn.raidplan.io/raid/wow.ulduar/map/13.yogg-brain.jpg"
private.chambers[316] = {instance="Ulduar", category="raid", boss="Yogg-Saron", view="Brain", camera="overhead", scope="boss_chamber"}
private.maps[320] = {"Algalon the Observer", {{kind="image", scope="boss_chamber", path=folder .. "room_320.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[320] = "https://cdn.raidplan.io/raid/wow.ulduar/map/14.algalon-circle.jpg"
private.chambers[320] = {instance="Ulduar", category="raid", boss="Algalon the Observer", view="Circle", camera="overhead", scope="boss_chamber"}
private.maps[400] = {"Anub'Rekhan", {{kind="image", scope="boss_chamber", path=folder .. "room_400.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[400] = "https://cdn.raidplan.io/raid/naxx/map/anubrekhan-overhead.jpg"
private.chambers[400] = {instance="Naxxramas", category="raid", boss="Anub'Rekhan", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[401] = {"Grand Widow Faerlina", {{kind="image", scope="boss_chamber", path=folder .. "room_401.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[401] = "https://cdn.raidplan.io/raid/naxx/map/faerlina.jpg"
private.chambers[401] = {instance="Naxxramas", category="raid", boss="Grand Widow Faerlina", view="Default", camera="overhead", scope="boss_chamber"}
private.maps[402] = {"Maexxna", {{kind="image", scope="boss_chamber", path=folder .. "room_402.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[402] = "https://cdn.raidplan.io/raid/naxx/map/maexxna-overhead.jpg"
private.chambers[402] = {instance="Naxxramas", category="raid", boss="Maexxna", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[403] = {"Noth the Plaguebringer", {{kind="image", scope="boss_chamber", path=folder .. "room_403.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[403] = "https://cdn.raidplan.io/raid/naxx/map/noth.jpg"
private.chambers[403] = {instance="Naxxramas", category="raid", boss="Noth the Plaguebringer", view="Default", camera="overhead", scope="boss_chamber"}
private.maps[404] = {"Heigan the Unclean - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_404.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[404] = "https://cdn.raidplan.io/raid/naxx/map/heigan-room.jpg"
private.chambers[404] = {instance="Naxxramas", category="raid", boss="Heigan the Unclean", view="Boss Room", camera="perspective", scope="boss_chamber"}
private.maps[405] = {"Loatheb - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_405.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[405] = "https://cdn.raidplan.io/raid/naxx/map/loatheb.jpg"
private.chambers[405] = {instance="Naxxramas", category="raid", boss="Loatheb", view="Default", camera="perspective", scope="boss_chamber"}
private.maps[406] = {"Instructor Razuvious", {{kind="image", scope="boss_chamber", path=folder .. "room_406.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[406] = "https://cdn.raidplan.io/raid/naxx/map/razuvious.jpg"
private.chambers[406] = {instance="Naxxramas", category="raid", boss="Instructor Razuvious", view="Default", camera="overhead", scope="boss_chamber"}
private.maps[407] = {"Gothik the Harvester - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_407.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[407] = "https://cdn.raidplan.io/raid/naxx/map/gothik-split.jpg"
private.chambers[407] = {instance="Naxxramas", category="raid", boss="Gothik the Harvester", view="Split View", camera="perspective", scope="boss_chamber"}
private.maps[408] = {"The Four Horsemen", {{kind="image", scope="boss_chamber", path=folder .. "room_408.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[408] = "https://cdn.raidplan.io/raid/naxx/map/horsemen-overhead.jpg"
private.chambers[408] = {instance="Naxxramas", category="raid", boss="The Four Horsemen", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[409] = {"Patchwerk - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_409.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[409] = "https://cdn.raidplan.io/raid/naxx/map/patchwerk.jpg"
private.chambers[409] = {instance="Naxxramas", category="raid", boss="Patchwerk", view="Default", camera="perspective", scope="boss_chamber"}
private.maps[410] = {"Grobbulus", {{kind="image", scope="boss_chamber", path=folder .. "room_410.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[410] = "https://cdn.raidplan.io/raid/naxx/map/grobbulus.jpg"
private.chambers[410] = {instance="Naxxramas", category="raid", boss="Grobbulus", view="Default", camera="overhead", scope="boss_chamber"}
private.maps[411] = {"Gluth - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_411.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[411] = "https://cdn.raidplan.io/raid/naxx/map/gluth-room.jpg"
private.chambers[411] = {instance="Naxxramas", category="raid", boss="Gluth", view="Boss Room", camera="perspective", scope="boss_chamber"}
private.maps[412] = {"Thaddius - Perspective", {{kind="image", scope="boss_chamber", path=folder .. "room_412.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[412] = "https://cdn.raidplan.io/raid/naxx/map/thaddius.jpg"
private.chambers[412] = {instance="Naxxramas", category="raid", boss="Thaddius", view="Default", camera="perspective", scope="boss_chamber"}
private.maps[413] = {"Sapphiron", {{kind="image", scope="boss_chamber", path=folder .. "room_413.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[413] = "https://cdn.raidplan.io/raid/naxx/map/sapphiron.jpg"
private.chambers[413] = {instance="Naxxramas", category="raid", boss="Sapphiron", view="Default", camera="overhead", scope="boss_chamber"}
private.maps[414] = {"Kel'Thuzad", {{kind="image", scope="boss_chamber", path=folder .. "room_414.tga", width=768, height=427, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[414] = "https://cdn.raidplan.io/raid/naxx/map/kelthuzad-overhead.jpg"
private.chambers[414] = {instance="Naxxramas", category="raid", boss="Kel'Thuzad", view="Overhead", camera="overhead", scope="boss_chamber"}
private.maps[10500] = {"Sartharion - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10500.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[10500] = "https://cdn.raidplan.io/raid/wow.obsidian/map/01.sartharion-full.jpg"
private.chambers[10500] = {instance="The Obsidian Sanctum", category="raid", boss="Sartharion", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[510] = {"Malygos", {{kind="image", scope="boss_chamber", path=folder .. "room_510.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[510] = "https://cdn.raidplan.io/raid/wow.eoe/map/01.malygos-above.jpg"
private.chambers[510] = {instance="The Eye of Eternity", category="raid", boss="Malygos", view="Above", camera="overhead", scope="boss_chamber"}
private.maps[16004] = {"Grand Champions - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[16004] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[16004] = {instance="Trial of the Champion", category="dungeon", boss="Grand Champions", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[16005] = {"Eadric the Pure - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[16005] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[16005] = {instance="Trial of the Champion", category="dungeon", boss="Eadric the Pure", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[16006] = {"Argent Confessor Paletress - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[16006] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[16006] = {instance="Trial of the Champion", category="dungeon", boss="Argent Confessor Paletress", view="Top-down", camera="overhead", scope="boss_chamber"}
private.maps[16007] = {"The Black Knight - Top-down", {{kind="image", scope="boss_chamber", path=folder .. "room_10200.tga", width=768, height=432, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[16007] = "https://cdn.raidplan.io/raid/wow.togc/map/01.beasts-side.jpg"
private.chambers[16007] = {instance="Trial of the Champion", category="dungeon", boss="The Black Knight", view="Top-down", camera="overhead", scope="boss_chamber"}
private.replacedChambers[105] = "Deathbringer Saurfang"
private.replacedChambers[106] = "Festergut"
private.replacedChambers[107] = "Rotface"
private.replacedChambers[108] = "Professor Putricide"
private.replacedChambers[109] = "Blood Prince Council"
private.replacedChambers[110] = "Blood Prince Council"
private.replacedChambers[111] = "Blood-Queen Lana'thel"
private.replacedChambers[112] = "Valithria Dreamwalker"
private.replacedChambers[113] = "Sindragosa"
private.replacedChambers[200] = "The Northrend Beasts"
private.replacedChambers[201] = "Lord Jaraxxus"
private.replacedChambers[202] = "Faction Champions"
private.replacedChambers[203] = "Twin Val'kyr"
private.replacedChambers[500] = "Sartharion"
private.replacedChambers[6004] = "Grand Champions"
private.replacedChambers[6005] = "Eadric the Pure"
private.replacedChambers[6006] = "Argent Confessor Paletress"
private.replacedChambers[6007] = "The Black Knight"
private.maps[20000] = {"Prince Keleseth", {{kind="image", scope="boss_chamber", path=folder .. "room_20000.tga", width=138, height=116, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20000] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardeKeep.blp"
private.chambers[20000] = {instance="Utgarde Keep", category="dungeon", boss="Prince Keleseth", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20001] = {"Skarvald the Constructor & Dalronn the Controller", {{kind="image", scope="boss_chamber", path=folder .. "room_20001.tga", width=123, height=109, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20001] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardeKeep.blp"
private.chambers[20001] = {instance="Utgarde Keep", category="dungeon", boss="Skarvald the Constructor & Dalronn the Controller", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20002] = {"Ingvar the Plunderer", {{kind="image", scope="boss_chamber", path=folder .. "room_20002.tga", width=78, height=77, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20002] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardeKeep.blp"
private.chambers[20002] = {instance="Utgarde Keep", category="dungeon", boss="Ingvar the Plunderer", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20100] = {"Commander Kolurg (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20100.tga", width=79, height=94, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20100] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheNexus.blp"
private.chambers[20100] = {instance="The Nexus", category="dungeon", boss="Commander Kolurg", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=true, scope="boss_chamber"}
private.maps[20101] = {"Commander Stoutbeard (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20100.tga", width=79, height=94, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20101] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheNexus.blp"
private.chambers[20101] = {instance="The Nexus", category="dungeon", boss="Commander Stoutbeard", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=true, scope="boss_chamber"}
private.maps[20102] = {"Grand Magus Telestra", {{kind="image", scope="boss_chamber", path=folder .. "room_20102.tga", width=94, height=89, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20102] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheNexus.blp"
private.chambers[20102] = {instance="The Nexus", category="dungeon", boss="Grand Magus Telestra", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20103] = {"Anomalus", {{kind="image", scope="boss_chamber", path=folder .. "room_20103.tga", width=88, height=76, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20103] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheNexus.blp"
private.chambers[20103] = {instance="The Nexus", category="dungeon", boss="Anomalus", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20104] = {"Ormorok the Tree-Shaper", {{kind="image", scope="boss_chamber", path=folder .. "room_20104.tga", width=144, height=137, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20104] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheNexus.blp"
private.chambers[20104] = {instance="The Nexus", category="dungeon", boss="Ormorok the Tree-Shaper", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20105] = {"Keristrasza", {{kind="image", scope="boss_chamber", path=folder .. "room_20105.tga", width=232, height=219, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20105] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheNexus.blp"
private.chambers[20105] = {instance="The Nexus", category="dungeon", boss="Keristrasza", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20200] = {"Krik'thir the Gatewatcher", {{kind="image", scope="boss_chamber", path=folder .. "room_20200.tga", width=185, height=109, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20200] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AzjolNerub.blp"
private.chambers[20200] = {instance="Azjol-Nerub", category="dungeon", boss="Krik'thir the Gatewatcher", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20201] = {"Hadronox", {{kind="image", scope="boss_chamber", path=folder .. "room_20201.tga", width=139, height=96, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20201] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AzjolNerub.blp"
private.chambers[20201] = {instance="Azjol-Nerub", category="dungeon", boss="Hadronox", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20202] = {"Anub'arak", {{kind="image", scope="boss_chamber", path=folder .. "room_20202.tga", width=159, height=150, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20202] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AzjolNerub.blp"
private.chambers[20202] = {instance="Azjol-Nerub", category="dungeon", boss="Anub'arak", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20300] = {"Elder Nadox", {{kind="image", scope="boss_chamber", path=folder .. "room_20300.tga", width=106, height=109, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20300] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AhnKahet.blp"
private.chambers[20300] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Elder Nadox", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20301] = {"Prince Taldaram", {{kind="image", scope="boss_chamber", path=folder .. "room_20301.tga", width=97, height=88, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20301] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AhnKahet.blp"
private.chambers[20301] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Prince Taldaram", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20302] = {"Jedoga Shadowseeker", {{kind="image", scope="boss_chamber", path=folder .. "room_20302.tga", width=90, height=83, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20302] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AhnKahet.blp"
private.chambers[20302] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Jedoga Shadowseeker", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20303] = {"Herald Volazj", {{kind="image", scope="boss_chamber", path=folder .. "room_20303.tga", width=165, height=151, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20303] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AhnKahet.blp"
private.chambers[20303] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Herald Volazj", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20304] = {"Amanitar (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20304.tga", width=126, height=97, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20304] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/AhnKahet.blp"
private.chambers[20304] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Amanitar", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=true, scope="boss_chamber"}
private.maps[20400] = {"Trollgore", {{kind="image", scope="boss_chamber", path=folder .. "room_20400.tga", width=65, height=99, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20400] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/DrakTharonKeep.blp"
private.chambers[20400] = {instance="Drak'Tharon Keep", category="dungeon", boss="Trollgore", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20401] = {"Novos the Summoner", {{kind="image", scope="boss_chamber", path=folder .. "room_20401.tga", width=115, height=95, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20401] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/DrakTharonKeep.blp"
private.chambers[20401] = {instance="Drak'Tharon Keep", category="dungeon", boss="Novos the Summoner", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20402] = {"King Dred", {{kind="image", scope="boss_chamber", path=folder .. "room_20402.tga", width=107, height=107, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20402] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/DrakTharonKeep.blp"
private.chambers[20402] = {instance="Drak'Tharon Keep", category="dungeon", boss="King Dred", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20403] = {"The Prophet Tharon'ja", {{kind="image", scope="boss_chamber", path=folder .. "room_20403.tga", width=89, height=91, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20403] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/DrakTharonKeep.blp"
private.chambers[20403] = {instance="Drak'Tharon Keep", category="dungeon", boss="The Prophet Tharon'ja", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20500] = {"Erekem", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20500] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20500] = {instance="The Violet Hold", category="dungeon", boss="Erekem", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20501] = {"Moragg", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20501] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20501] = {instance="The Violet Hold", category="dungeon", boss="Moragg", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20502] = {"Ichoron", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20502] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20502] = {instance="The Violet Hold", category="dungeon", boss="Ichoron", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20503] = {"Xevozz", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20503] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20503] = {instance="The Violet Hold", category="dungeon", boss="Xevozz", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20504] = {"Lavanthor", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20504] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20504] = {instance="The Violet Hold", category="dungeon", boss="Lavanthor", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20505] = {"Zuramat the Obliterator", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20505] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20505] = {instance="The Violet Hold", category="dungeon", boss="Zuramat the Obliterator", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20506] = {"Cyanigosa", {{kind="image", scope="boss_chamber", path=folder .. "room_20500.tga", width=391, height=376, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20506] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/VioletHold.blp"
private.chambers[20506] = {instance="The Violet Hold", category="dungeon", boss="Cyanigosa", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20600] = {"Slad'ran", {{kind="image", scope="boss_chamber", path=folder .. "room_20600.tga", width=95, height=115, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20600] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/Gundrak.blp"
private.chambers[20600] = {instance="Gundrak", category="dungeon", boss="Slad'ran", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20601] = {"Drakkari Colossus", {{kind="image", scope="boss_chamber", path=folder .. "room_20601.tga", width=102, height=150, textureWidth=128, textureHeight=256}}}
private.backgroundSources[20601] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/Gundrak.blp"
private.chambers[20601] = {instance="Gundrak", category="dungeon", boss="Drakkari Colossus", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20602] = {"Moorabi", {{kind="image", scope="boss_chamber", path=folder .. "room_20602.tga", width=87, height=100, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20602] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/Gundrak.blp"
private.chambers[20602] = {instance="Gundrak", category="dungeon", boss="Moorabi", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20603] = {"Gal'darah", {{kind="image", scope="boss_chamber", path=folder .. "room_20603.tga", width=181, height=135, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20603] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/Gundrak.blp"
private.chambers[20603] = {instance="Gundrak", category="dungeon", boss="Gal'darah", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20604] = {"Eck the Ferocious (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20604.tga", width=91, height=89, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20604] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/Gundrak.blp"
private.chambers[20604] = {instance="Gundrak", category="dungeon", boss="Eck the Ferocious", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=true, scope="boss_chamber"}
private.maps[20700] = {"Krystallus", {{kind="image", scope="boss_chamber", path=folder .. "room_20700.tga", width=134, height=88, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20700] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofStone.blp"
private.chambers[20700] = {instance="Halls of Stone", category="dungeon", boss="Krystallus", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20701] = {"Maiden of Grief", {{kind="image", scope="boss_chamber", path=folder .. "room_20701.tga", width=64, height=80, textureWidth=64, textureHeight=128}}}
private.backgroundSources[20701] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofStone.blp"
private.chambers[20701] = {instance="Halls of Stone", category="dungeon", boss="Maiden of Grief", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20702] = {"Tribunal of Ages", {{kind="image", scope="boss_chamber", path=folder .. "room_20702.tga", width=100, height=99, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20702] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofStone.blp"
private.chambers[20702] = {instance="Halls of Stone", category="dungeon", boss="Tribunal of Ages", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20703] = {"Sjonnir the Ironshaper", {{kind="image", scope="boss_chamber", path=folder .. "room_20703.tga", width=132, height=89, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20703] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofStone.blp"
private.chambers[20703] = {instance="Halls of Stone", category="dungeon", boss="Sjonnir the Ironshaper", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20800] = {"General Bjarngrim", {{kind="image", scope="boss_chamber", path=folder .. "room_20800.tga", width=148, height=154, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20800] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofLightning.blp"
private.chambers[20800] = {instance="Halls of Lightning", category="dungeon", boss="General Bjarngrim", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20801] = {"Volkhan", {{kind="image", scope="boss_chamber", path=folder .. "room_20801.tga", width=130, height=102, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20801] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofLightning.blp"
private.chambers[20801] = {instance="Halls of Lightning", category="dungeon", boss="Volkhan", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20802] = {"Ionar", {{kind="image", scope="boss_chamber", path=folder .. "room_20802.tga", width=95, height=84, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20802] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofLightning.blp"
private.chambers[20802] = {instance="Halls of Lightning", category="dungeon", boss="Ionar", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20803] = {"Loken", {{kind="image", scope="boss_chamber", path=folder .. "room_20803.tga", width=142, height=177, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20803] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UlduarHallsofLightning.blp"
private.chambers[20803] = {instance="Halls of Lightning", category="dungeon", boss="Loken", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20900] = {"Drakos the Interrogator", {{kind="image", scope="boss_chamber", path=folder .. "room_20900.tga", width=106, height=82, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20900] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheOculus.blp"
private.chambers[20900] = {instance="The Oculus", category="dungeon", boss="Drakos the Interrogator", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20901] = {"Varos Cloudstrider", {{kind="image", scope="boss_chamber", path=folder .. "room_20901.tga", width=76, height=86, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20901] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/TheOculus.blp"
private.chambers[20901] = {instance="The Oculus", category="dungeon", boss="Varos Cloudstrider", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20902] = {"Mage-Lord Urom - Central ring", {{kind="image", scope="boss_chamber", path=folder .. "room_20902.tga", width=288, height=264, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20902] = "https://wow.zamimg.com/images/wow/maps/enus/original/4228-3.jpg"
private.chambers[20902] = {instance="The Oculus", category="dungeon", boss="Mage-Lord Urom", view="Central ring", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20903] = {"Mage-Lord Urom - West platform", {{kind="image", scope="boss_chamber", path=folder .. "room_20903.tga", width=192, height=279, textureWidth=256, textureHeight=512}}}
private.backgroundSources[20903] = "https://wow.zamimg.com/images/wow/maps/enus/original/4228-3.jpg"
private.chambers[20903] = {instance="The Oculus", category="dungeon", boss="Mage-Lord Urom", view="West platform", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20904] = {"Mage-Lord Urom - East platform", {{kind="image", scope="boss_chamber", path=folder .. "room_20904.tga", width=203, height=259, textureWidth=256, textureHeight=512}}}
private.backgroundSources[20904] = "https://wow.zamimg.com/images/wow/maps/enus/original/4228-3.jpg"
private.chambers[20904] = {instance="The Oculus", category="dungeon", boss="Mage-Lord Urom", view="East platform", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20905] = {"Mage-Lord Urom - South platform", {{kind="image", scope="boss_chamber", path=folder .. "room_20905.tga", width=356, height=131, textureWidth=512, textureHeight=256}}}
private.backgroundSources[20905] = "https://wow.zamimg.com/images/wow/maps/enus/original/4228-3.jpg"
private.chambers[20905] = {instance="The Oculus", category="dungeon", boss="Mage-Lord Urom", view="South platform", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20906] = {"Ley-Guardian Eregos - Aerial arena", {{kind="image", scope="boss_chamber", path=folder .. "room_20906.tga", width=382, height=380, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20906] = "https://wow.zamimg.com/images/wow/maps/enus/original/4228-4.jpg"
private.chambers[20906] = {instance="The Oculus", category="dungeon", boss="Ley-Guardian Eregos", view="Aerial arena", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21000] = {"Svala Sorrowgrave", {{kind="image", scope="boss_chamber", path=folder .. "room_21000.tga", width=104, height=86, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21000] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardePinnacle.blp"
private.chambers[21000] = {instance="Utgarde Pinnacle", category="dungeon", boss="Svala Sorrowgrave", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21001] = {"Gortok Palehoof", {{kind="image", scope="boss_chamber", path=folder .. "room_21001.tga", width=53, height=107, textureWidth=64, textureHeight=128}}}
private.backgroundSources[21001] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardePinnacle.blp"
private.chambers[21001] = {instance="Utgarde Pinnacle", category="dungeon", boss="Gortok Palehoof", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21002] = {"Skadi the Ruthless", {{kind="image", scope="boss_chamber", path=folder .. "room_21002.tga", width=73, height=204, textureWidth=128, textureHeight=256}}}
private.backgroundSources[21002] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardePinnacle.blp"
private.chambers[21002] = {instance="Utgarde Pinnacle", category="dungeon", boss="Skadi the Ruthless", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21003] = {"King Ymiron", {{kind="image", scope="boss_chamber", path=folder .. "room_21003.tga", width=94, height=76, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21003] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/UtgardePinnacle.blp"
private.chambers[21003] = {instance="Utgarde Pinnacle", category="dungeon", boss="King Ymiron", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21100] = {"Meathook - Wave site 1", {{kind="image", scope="boss_chamber", path=folder .. "room_21100.tga", width=71, height=56, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21100] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21100] = {instance="The Culling of Stratholme", category="dungeon", boss="Meathook", view="Wave site 1", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21101] = {"Meathook - Wave site 2", {{kind="image", scope="boss_chamber", path=folder .. "room_21101.tga", width=70, height=53, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21101] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21101] = {instance="The Culling of Stratholme", category="dungeon", boss="Meathook", view="Wave site 2", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21102] = {"Meathook - Wave site 3", {{kind="image", scope="boss_chamber", path=folder .. "room_21102.tga", width=68, height=58, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21102] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21102] = {instance="The Culling of Stratholme", category="dungeon", boss="Meathook", view="Wave site 3", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21103] = {"Meathook - Wave site 4", {{kind="image", scope="boss_chamber", path=folder .. "room_21103.tga", width=65, height=52, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21103] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21103] = {instance="The Culling of Stratholme", category="dungeon", boss="Meathook", view="Wave site 4", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21104] = {"Meathook - Wave site 5", {{kind="image", scope="boss_chamber", path=folder .. "room_21104.tga", width=67, height=52, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21104] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21104] = {instance="The Culling of Stratholme", category="dungeon", boss="Meathook", view="Wave site 5", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21105] = {"Salramm the Fleshcrafter - Wave site 1", {{kind="image", scope="boss_chamber", path=folder .. "room_21100.tga", width=71, height=56, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21105] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21105] = {instance="The Culling of Stratholme", category="dungeon", boss="Salramm the Fleshcrafter", view="Wave site 1", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21106] = {"Salramm the Fleshcrafter - Wave site 2", {{kind="image", scope="boss_chamber", path=folder .. "room_21101.tga", width=70, height=53, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21106] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21106] = {instance="The Culling of Stratholme", category="dungeon", boss="Salramm the Fleshcrafter", view="Wave site 2", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21107] = {"Salramm the Fleshcrafter - Wave site 3", {{kind="image", scope="boss_chamber", path=folder .. "room_21102.tga", width=68, height=58, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21107] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21107] = {instance="The Culling of Stratholme", category="dungeon", boss="Salramm the Fleshcrafter", view="Wave site 3", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21108] = {"Salramm the Fleshcrafter - Wave site 4", {{kind="image", scope="boss_chamber", path=folder .. "room_21103.tga", width=65, height=52, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21108] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21108] = {instance="The Culling of Stratholme", category="dungeon", boss="Salramm the Fleshcrafter", view="Wave site 4", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21109] = {"Salramm the Fleshcrafter - Wave site 5", {{kind="image", scope="boss_chamber", path=folder .. "room_21104.tga", width=67, height=52, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21109] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21109] = {instance="The Culling of Stratholme", category="dungeon", boss="Salramm the Fleshcrafter", view="Wave site 5", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21110] = {"Chrono-Lord Epoch", {{kind="image", scope="boss_chamber", path=folder .. "room_21110.tga", width=87, height=80, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21110] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21110] = {instance="The Culling of Stratholme", category="dungeon", boss="Chrono-Lord Epoch", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21111] = {"Mal'Ganis", {{kind="image", scope="boss_chamber", path=folder .. "room_21111.tga", width=87, height=80, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21111] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21111] = {instance="The Culling of Stratholme", category="dungeon", boss="Mal'Ganis", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21112] = {"Infinite Corruptor (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_21112.tga", width=56, height=66, textureWidth=64, textureHeight=128}}}
private.backgroundSources[21112] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/CoTOldStratholme.blp"
private.chambers[21112] = {instance="The Culling of Stratholme", category="dungeon", boss="Infinite Corruptor", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=true, scope="boss_chamber"}
private.maps[21200] = {"Bronjahm", {{kind="image", scope="boss_chamber", path=folder .. "room_21200.tga", width=62, height=65, textureWidth=64, textureHeight=128}}}
private.backgroundSources[21200] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHTheForgeOfSouls.blp"
private.chambers[21200] = {instance="The Forge of Souls", category="dungeon", boss="Bronjahm", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21201] = {"Devourer of Souls", {{kind="image", scope="boss_chamber", path=folder .. "room_21201.tga", width=73, height=76, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21201] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHTheForgeOfSouls.blp"
private.chambers[21201] = {instance="The Forge of Souls", category="dungeon", boss="Devourer of Souls", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21300] = {"Forgemaster Garfrost", {{kind="image", scope="boss_chamber", path=folder .. "room_21300.tga", width=86, height=88, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21300] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHPitOfSaron.blp"
private.chambers[21300] = {instance="Pit of Saron", category="dungeon", boss="Forgemaster Garfrost", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21301] = {"Ick & Krick", {{kind="image", scope="boss_chamber", path=folder .. "room_21301.tga", width=77, height=62, textureWidth=128, textureHeight=64}}}
private.backgroundSources[21301] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHPitOfSaron.blp"
private.chambers[21301] = {instance="Pit of Saron", category="dungeon", boss="Ick & Krick", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21302] = {"Scourgelord Tyrannus", {{kind="image", scope="boss_chamber", path=folder .. "room_21302.tga", width=75, height=69, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21302] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHPitOfSaron.blp"
private.chambers[21302] = {instance="Pit of Saron", category="dungeon", boss="Scourgelord Tyrannus", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21400] = {"Falric", {{kind="image", scope="boss_chamber", path=folder .. "room_21400.tga", width=139, height=140, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21400] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHHallsOfReflection.blp"
private.chambers[21400] = {instance="Halls of Reflection", category="dungeon", boss="Falric", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[21401] = {"Marwyn", {{kind="image", scope="boss_chamber", path=folder .. "room_21400.tga", width=139, height=140, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21401] = "https://raw.githubusercontent.com/korman/wow_addons/master/Atlas_WrathoftheLichKing/Images/FHHallsOfReflection.blp"
private.chambers[21401] = {instance="Halls of Reflection", category="dungeon", boss="Marwyn", view="Chamber", camera="overhead", artStyle="minimap", heroicOnly=false, scope="boss_chamber"}
private.maps[20003] = {"Prince Keleseth - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20003.tga", width=215, height=182, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20003] = "https://wow.zamimg.com/images/wow/maps/enus/original/206-1.jpg"
private.chambers[20003] = {instance="Utgarde Keep", category="dungeon", boss="Prince Keleseth", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20004] = {"Skarvald the Constructor & Dalronn the Controller - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20004.tga", width=208, height=220, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20004] = "https://wow.zamimg.com/images/wow/maps/enus/original/206-2.jpg"
private.chambers[20004] = {instance="Utgarde Keep", category="dungeon", boss="Skarvald the Constructor & Dalronn the Controller", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20005] = {"Ingvar the Plunderer - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20005.tga", width=140, height=133, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20005] = "https://wow.zamimg.com/images/wow/maps/enus/original/206-3.jpg"
private.chambers[20005] = {instance="Utgarde Keep", category="dungeon", boss="Ingvar the Plunderer", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20106] = {"Commander Kolurg - Floor plan (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20106.tga", width=156, height=117, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20106] = "https://wow.zamimg.com/images/wow/maps/enus/original/4265-1.jpg"
private.chambers[20106] = {instance="The Nexus", category="dungeon", boss="Commander Kolurg", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=true, scope="boss_chamber"}
private.maps[20107] = {"Commander Stoutbeard - Floor plan (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20106.tga", width=156, height=117, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20107] = "https://wow.zamimg.com/images/wow/maps/enus/original/4265-1.jpg"
private.chambers[20107] = {instance="The Nexus", category="dungeon", boss="Commander Stoutbeard", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=true, scope="boss_chamber"}
private.maps[20108] = {"Grand Magus Telestra - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20108.tga", width=116, height=108, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20108] = "https://wow.zamimg.com/images/wow/maps/enus/original/4265-1.jpg"
private.chambers[20108] = {instance="The Nexus", category="dungeon", boss="Grand Magus Telestra", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20109] = {"Anomalus - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20109.tga", width=100, height=78, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20109] = "https://wow.zamimg.com/images/wow/maps/enus/original/4265-1.jpg"
private.chambers[20109] = {instance="The Nexus", category="dungeon", boss="Anomalus", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20110] = {"Ormorok the Tree-Shaper - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20110.tga", width=110, height=94, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20110] = "https://wow.zamimg.com/images/wow/maps/enus/original/4265-1.jpg"
private.chambers[20110] = {instance="The Nexus", category="dungeon", boss="Ormorok the Tree-Shaper", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20111] = {"Keristrasza - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20111.tga", width=185, height=183, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20111] = "https://wow.zamimg.com/images/wow/maps/enus/original/4265-1.jpg"
private.chambers[20111] = {instance="The Nexus", category="dungeon", boss="Keristrasza", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20203] = {"Hadronox - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20203.tga", width=425, height=356, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20203] = "https://wow.zamimg.com/images/wow/maps/enus/original/4277-2.jpg"
private.chambers[20203] = {instance="Azjol-Nerub", category="dungeon", boss="Hadronox", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20204] = {"Anub'arak - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20204.tga", width=121, height=274, textureWidth=128, textureHeight=512}}}
private.backgroundSources[20204] = "https://wow.zamimg.com/images/wow/maps/enus/original/4277-3.jpg"
private.chambers[20204] = {instance="Azjol-Nerub", category="dungeon", boss="Anub'arak", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20305] = {"Elder Nadox - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20305.tga", width=189, height=177, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20305] = "https://wow.zamimg.com/images/wow/maps/enus/original/4494-1.jpg"
private.chambers[20305] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Elder Nadox", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20306] = {"Prince Taldaram - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20306.tga", width=131, height=99, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20306] = "https://wow.zamimg.com/images/wow/maps/enus/original/4494-1.jpg"
private.chambers[20306] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Prince Taldaram", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20307] = {"Jedoga Shadowseeker - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20307.tga", width=165, height=139, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20307] = "https://wow.zamimg.com/images/wow/maps/enus/original/4494-1.jpg"
private.chambers[20307] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Jedoga Shadowseeker", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20308] = {"Herald Volazj - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20308.tga", width=349, height=300, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20308] = "https://wow.zamimg.com/images/wow/maps/enus/original/4494-1.jpg"
private.chambers[20308] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Herald Volazj", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20309] = {"Amanitar - Floor plan (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20309.tga", width=192, height=176, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20309] = "https://wow.zamimg.com/images/wow/maps/enus/original/4494-1.jpg"
private.chambers[20309] = {instance="Ahn'kahet: The Old Kingdom", category="dungeon", boss="Amanitar", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=true, scope="boss_chamber"}
private.maps[20404] = {"Trollgore - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20404.tga", width=134, height=164, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20404] = "https://wow.zamimg.com/images/wow/maps/enus/original/4196-1.jpg"
private.chambers[20404] = {instance="Drak'Tharon Keep", category="dungeon", boss="Trollgore", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20405] = {"Novos the Summoner - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20405.tga", width=98, height=128, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20405] = "https://wow.zamimg.com/images/wow/maps/enus/original/4196-1.jpg"
private.chambers[20405] = {instance="Drak'Tharon Keep", category="dungeon", boss="Novos the Summoner", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20406] = {"King Dred - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20406.tga", width=182, height=173, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20406] = "https://wow.zamimg.com/images/wow/maps/enus/original/4196-1.jpg"
private.chambers[20406] = {instance="Drak'Tharon Keep", category="dungeon", boss="King Dred", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20407] = {"The Prophet Tharon'ja - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20407.tga", width=203, height=116, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20407] = "https://wow.zamimg.com/images/wow/maps/enus/original/4196-2.jpg"
private.chambers[20407] = {instance="Drak'Tharon Keep", category="dungeon", boss="The Prophet Tharon'ja", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20507] = {"Erekem - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20507] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20507] = {instance="The Violet Hold", category="dungeon", boss="Erekem", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20508] = {"Moragg - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20508] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20508] = {instance="The Violet Hold", category="dungeon", boss="Moragg", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20509] = {"Ichoron - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20509] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20509] = {instance="The Violet Hold", category="dungeon", boss="Ichoron", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20510] = {"Xevozz - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20510] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20510] = {instance="The Violet Hold", category="dungeon", boss="Xevozz", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20511] = {"Lavanthor - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20511] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20511] = {instance="The Violet Hold", category="dungeon", boss="Lavanthor", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20512] = {"Zuramat the Obliterator - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20512] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20512] = {instance="The Violet Hold", category="dungeon", boss="Zuramat the Obliterator", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20513] = {"Cyanigosa - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20507.tga", width=536, height=434, textureWidth=1024, textureHeight=512}}}
private.backgroundSources[20513] = "https://wow.zamimg.com/images/wow/maps/enus/original/4415-1.jpg"
private.chambers[20513] = {instance="The Violet Hold", category="dungeon", boss="Cyanigosa", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20605] = {"Slad'ran - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20605.tga", width=109, height=111, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20605] = "https://wow.zamimg.com/images/wow/maps/enus/original/4416-1.jpg"
private.chambers[20605] = {instance="Gundrak", category="dungeon", boss="Slad'ran", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20606] = {"Drakkari Colossus - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20606.tga", width=77, height=91, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20606] = "https://wow.zamimg.com/images/wow/maps/enus/original/4416-1.jpg"
private.chambers[20606] = {instance="Gundrak", category="dungeon", boss="Drakkari Colossus", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20607] = {"Moorabi - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20607.tga", width=104, height=102, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20607] = "https://wow.zamimg.com/images/wow/maps/enus/original/4416-1.jpg"
private.chambers[20607] = {instance="Gundrak", category="dungeon", boss="Moorabi", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20608] = {"Gal'darah - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20608.tga", width=185, height=218, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20608] = "https://wow.zamimg.com/images/wow/maps/enus/original/4416-1.jpg"
private.chambers[20608] = {instance="Gundrak", category="dungeon", boss="Gal'darah", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20609] = {"Eck the Ferocious - Floor plan (Heroic)", {{kind="image", scope="boss_chamber", path=folder .. "room_20609.tga", width=91, height=103, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20609] = "https://wow.zamimg.com/images/wow/maps/enus/original/4416-1.jpg"
private.chambers[20609] = {instance="Gundrak", category="dungeon", boss="Eck the Ferocious", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=true, scope="boss_chamber"}
private.maps[20704] = {"Krystallus - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20704.tga", width=160, height=169, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20704] = "https://wow.zamimg.com/images/wow/maps/enus/original/4264-1.jpg"
private.chambers[20704] = {instance="Halls of Stone", category="dungeon", boss="Krystallus", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20705] = {"Maiden of Grief - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20705.tga", width=118, height=122, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20705] = "https://wow.zamimg.com/images/wow/maps/enus/original/4264-1.jpg"
private.chambers[20705] = {instance="Halls of Stone", category="dungeon", boss="Maiden of Grief", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20706] = {"Tribunal of Ages - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20706.tga", width=105, height=91, textureWidth=128, textureHeight=128}}}
private.backgroundSources[20706] = "https://wow.zamimg.com/images/wow/maps/enus/original/4264-1.jpg"
private.chambers[20706] = {instance="Halls of Stone", category="dungeon", boss="Tribunal of Ages", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20707] = {"Sjonnir the Ironshaper - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20707.tga", width=209, height=88, textureWidth=256, textureHeight=128}}}
private.backgroundSources[20707] = "https://wow.zamimg.com/images/wow/maps/enus/original/4264-1.jpg"
private.chambers[20707] = {instance="Halls of Stone", category="dungeon", boss="Sjonnir the Ironshaper", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20804] = {"General Bjarngrim - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20804.tga", width=298, height=341, textureWidth=512, textureHeight=512}}}
private.backgroundSources[20804] = "https://wow.zamimg.com/images/wow/maps/enus/original/4272-1.jpg"
private.chambers[20804] = {instance="Halls of Lightning", category="dungeon", boss="General Bjarngrim", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20805] = {"Volkhan - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20805.tga", width=275, height=165, textureWidth=512, textureHeight=256}}}
private.backgroundSources[20805] = "https://wow.zamimg.com/images/wow/maps/enus/original/4272-2.jpg"
private.chambers[20805] = {instance="Halls of Lightning", category="dungeon", boss="Volkhan", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20806] = {"Ionar - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20806.tga", width=183, height=156, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20806] = "https://wow.zamimg.com/images/wow/maps/enus/original/4272-2.jpg"
private.chambers[20806] = {instance="Halls of Lightning", category="dungeon", boss="Ionar", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20807] = {"Loken - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20807.tga", width=199, height=346, textureWidth=256, textureHeight=512}}}
private.backgroundSources[20807] = "https://wow.zamimg.com/images/wow/maps/enus/original/4272-2.jpg"
private.chambers[20807] = {instance="Halls of Lightning", category="dungeon", boss="Loken", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[20907] = {"Varos Cloudstrider - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_20907.tga", width=177, height=176, textureWidth=256, textureHeight=256}}}
private.backgroundSources[20907] = "https://wow.zamimg.com/images/wow/maps/enus/original/4228-2.jpg"
private.chambers[20907] = {instance="The Oculus", category="dungeon", boss="Varos Cloudstrider", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21004] = {"Svala Sorrowgrave - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21004.tga", width=197, height=175, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21004] = "https://wow.zamimg.com/images/wow/maps/enus/original/1196-1.jpg"
private.chambers[21004] = {instance="Utgarde Pinnacle", category="dungeon", boss="Svala Sorrowgrave", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21005] = {"Gortok Palehoof - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21005.tga", width=73, height=166, textureWidth=128, textureHeight=256}}}
private.backgroundSources[21005] = "https://wow.zamimg.com/images/wow/maps/enus/original/1196-2.jpg"
private.chambers[21005] = {instance="Utgarde Pinnacle", category="dungeon", boss="Gortok Palehoof", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21006] = {"Skadi the Ruthless - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21006.tga", width=71, height=276, textureWidth=128, textureHeight=512}}}
private.backgroundSources[21006] = "https://wow.zamimg.com/images/wow/maps/enus/original/1196-2.jpg"
private.chambers[21006] = {instance="Utgarde Pinnacle", category="dungeon", boss="Skadi the Ruthless", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21007] = {"King Ymiron - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21007.tga", width=200, height=142, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21007] = "https://wow.zamimg.com/images/wow/maps/enus/original/1196-2.jpg"
private.chambers[21007] = {instance="Utgarde Pinnacle", category="dungeon", boss="King Ymiron", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21113] = {"Chrono-Lord Epoch - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21113.tga", width=153, height=92, textureWidth=256, textureHeight=128}}}
private.backgroundSources[21113] = "https://wow.zamimg.com/images/wow/maps/enus/original/4100-1.jpg"
private.chambers[21113] = {instance="The Culling of Stratholme", category="dungeon", boss="Chrono-Lord Epoch", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21114] = {"Mal'Ganis - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21114.tga", width=192, height=167, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21114] = "https://wow.zamimg.com/images/wow/maps/enus/original/4100-1.jpg"
private.chambers[21114] = {instance="The Culling of Stratholme", category="dungeon", boss="Mal'Ganis", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21202] = {"Bronjahm - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21202.tga", width=63, height=59, textureWidth=64, textureHeight=64}}}
private.backgroundSources[21202] = "https://wow.zamimg.com/images/wow/maps/enus/original/4809-1.jpg"
private.chambers[21202] = {instance="The Forge of Souls", category="dungeon", boss="Bronjahm", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21203] = {"Devourer of Souls - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21203.tga", width=85, height=80, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21203] = "https://wow.zamimg.com/images/wow/maps/enus/original/4809-1.jpg"
private.chambers[21203] = {instance="The Forge of Souls", category="dungeon", boss="Devourer of Souls", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21303] = {"Forgemaster Garfrost - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21303.tga", width=133, height=103, textureWidth=256, textureHeight=128}}}
private.backgroundSources[21303] = "https://wow.zamimg.com/images/wow/maps/enus/original/4813.jpg"
private.chambers[21303] = {instance="Pit of Saron", category="dungeon", boss="Forgemaster Garfrost", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21304] = {"Ick & Krick - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21304.tga", width=132, height=100, textureWidth=256, textureHeight=128}}}
private.backgroundSources[21304] = "https://wow.zamimg.com/images/wow/maps/enus/original/4813.jpg"
private.chambers[21304] = {instance="Pit of Saron", category="dungeon", boss="Ick & Krick", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21305] = {"Scourgelord Tyrannus - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21305.tga", width=106, height=105, textureWidth=128, textureHeight=128}}}
private.backgroundSources[21305] = "https://wow.zamimg.com/images/wow/maps/enus/original/4813.jpg"
private.chambers[21305] = {instance="Pit of Saron", category="dungeon", boss="Scourgelord Tyrannus", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21402] = {"Falric - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21402.tga", width=181, height=171, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21402] = "https://wow.zamimg.com/images/wow/maps/enus/original/4820.jpg"
private.chambers[21402] = {instance="Halls of Reflection", category="dungeon", boss="Falric", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.maps[21403] = {"Marwyn - Floor plan", {{kind="image", scope="boss_chamber", path=folder .. "room_21402.tga", width=181, height=171, textureWidth=256, textureHeight=256}}}
private.backgroundSources[21403] = "https://wow.zamimg.com/images/wow/maps/enus/original/4820.jpg"
private.chambers[21403] = {instance="Halls of Reflection", category="dungeon", boss="Marwyn", view="Floor plan", camera="overhead", artStyle="floorplan", heroicOnly=false, scope="boss_chamber"}
private.catalogGroups = {{"Icecrown Citadel",100,101,102,103,104,10105,10106,10107,10108,10109,10111,10112,10113,114,115},{"Trial of the Crusader",10200,10201,10202,10203,204},{"Ulduar",300,301,302,303,304,305,306,307,308,312,313,314,315,316,320},{"Naxxramas",400,401,402,403,404,405,406,407,408,409,410,411,412,413,414},{"The Obsidian Sanctum",10500},{"The Eye of Eternity",510},{"Trial of the Champion",16004,16005,16006,16007},{"Utgarde Keep",20000,20003,20001,20004,20002,20005},{"The Nexus",20100,20106,20101,20107,20102,20108,20103,20109,20104,20110,20105,20111},{"Azjol-Nerub",20200,20201,20203,20202,20204},{"Ahn'kahet: The Old Kingdom",20300,20305,20301,20306,20302,20307,20303,20308,20304,20309},{"Drak'Tharon Keep",20400,20404,20401,20405,20402,20406,20403,20407},{"The Violet Hold",20500,20507,20501,20508,20502,20509,20503,20510,20504,20511,20505,20512,20506,20513},{"Gundrak",20600,20605,20601,20606,20602,20607,20603,20608,20604,20609},{"Halls of Stone",20700,20704,20701,20705,20702,20706,20703,20707},{"Halls of Lightning",20800,20804,20801,20805,20802,20806,20803,20807},{"The Oculus",20900,20901,20907,20902,20903,20904,20905,20906},{"Utgarde Pinnacle",21000,21004,21001,21005,21002,21006,21003,21007},{"The Culling of Stratholme",21100,21101,21102,21103,21104,21105,21106,21107,21108,21109,21110,21113,21111,21114,21112},{"The Forge of Souls",21200,21202,21201,21203},{"Pit of Saron",21300,21303,21301,21304,21302,21305},{"Halls of Reflection",21400,21402,21401,21403}}
