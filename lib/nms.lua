-- Made by tools/nms.py, December 2026. Don't change it by hand. The notorious monsters of every zone, for lib/nmlist.lua and the Hunts page.
-- Which NMs there are, how they appear, places, times and drops are facts players gathered on BG Wiki (https://www.bg-wiki.com). None of its text is here.
-- Regions, placeholders and what the wiki leaves out are from LandSandBoat (https://github.com/LandSandBoat/server), copyright the LandSandBoat developers,
-- free software under the GNU General Public License, version 3: see LICENSE. The numbers of the enemies are from the game's own files.
-- How long some with a placeholder stay away is from players on https://wiki.ffo.jp, see tools/nm_waits.py: the list of those is by hikaruoshino, MIT licence.
-- A zone: @number|name|region|expansion. Then its NMs: name|kind|numbers|place|minutes until it is back, first-last|placeholders|their numbers|
-- what it takes to make it appear, or when|s: shares its timer, o: lib/hunt.lua knows more, a: a time some players saw|drops. Empty is not known.
return [[
@100|West Ronfaure|Ronfaure|Original areas
Amanita|own|06F|H-7|60-70|||||Tenax Strap
Fungus Beetle|holder|0E7|I-8/9||Scarab Beetle|0D2|||Clipeus
Gougetooth Ganzaga||1D8|I-9||||||
Jaggedy-Eared Jack|holder|127|G-9/10, H-9/10||Forest Hare|126|||Rabbit Charm
Lancing Lamorak|item|1D9 1DA 1DB|G/H-6, H-8, H-10||||Voidwatch: White stratum abyssite IV, Voidstone||Athos's Boots, Blithe Mantle, Brego Gloves, Riftsand, Crystal Petrifact
Marauder Dvogzog|quest|1C9|E-8||||Prestige of the Papsque||
@101|East Ronfaure|Ronfaure|Original areas
Bigmouth Billy|holder|11C|I-7/9||Carrion Worm|11A 11B|||Black Rock, Iron Ore, Mythril Ore, Translucent Rock, White Rock
Capricornus|item|19E|I-7||||Voidwalker: Colorful abyssite||Fierce Belt
Gawky Gawain||19A|I-11||||||
Hugemaw Harold|item|22F 230 231|H-9, J-8, J-10||||Unity, 200 accolades||Setae Ring, Megasco Earring, Harold's Coffer, Harold's Ore, Indi-Frailty
Krabkatoa|item|19C|||||Voidwalker: Blue abyssite||Acubens Helm, Karka Ring, Krabkatoa Shell, Igneous Barnacle
Quagmire Pugil|item|19F 1A0 1A1 1A2|||||Voidwalker: Clear abyssite||
Rambukk|own|084|G-8, H-8/9|15-60|||||Bukktooth
Sarimanok|item|1A7 1A8 1A9|G-10, H-5, I-6||||Voidwatch: Crimson stratum abyssite, Voidstone||Chimera Hairpin, Crystal Petrifact
Sunderclaw|item|1A3 1A4 1A5 1A6|||||Voidwalker: Clear abyssite||
Swamfisk|holder|115 17B|I-8, I-10||Pugil|113 114 177 178 179 17A|||Gelong Staff
Yacumama|item|19D|||||Voidwalker: Colorful abyssite||Backlash Torque
Yilbegan|item|19B|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@102|La Theine Plateau|Zulkheim|Original areas
Bloodtear Baldurf|holder|136|H/I-9|1260-1440|Lumbering Lambert||||Viking Shield, Lumbering Horn, Ram Horn, Ram Skin
Chesma|item|1DD|E-5, E-7, H-7, I-9||||Voidwalker: Colorful abyssite||Halting Stole
Dawon|item|1DB|||||Voidwalker: Grey abyssite||Succor Ring, Leonine Mask, Pelt of Dawon
Goblin Archaeologist|item|1D2|J-8||||||Gold Beastcoin
Ironhorn Baldurno|item|232 233 234|G-8, G-9, I-9||||Unity, 400 accolades||Thorfinn Shield, Thorfinn Shield +1, Bleating Mantle, Grit Earring, Baldurno's Coffer, Baldurno's Horn, Gain-STR, Stonera II, Ice Carol II, Earth Carol II
Lumbering Lambert|holder|135|G/I-9|120-120|Battering Ram||||Lumbering Horn, Ram Horn, Ram Skin
Nihniknoovi|item|1D3|I/J-6, L-7, L-10/11||||Fallen Egg||Van Pendant
Prickly Sheep|item|1E2 1E3 1E4 1E5|||||Voidwalker: Clear abyssite||
Slumbering Samwell|own|0D5|H-7||||||Samwell's Shank
Stachysaurus|item|1E6 1E7 1E8|E-5, I-11, L-8||||Voidwatch: White stratum abyssite V, Voidstone||Hreysti Helm, Ogier's Gauntlets, Brego Helm, Riftsand, Crystal Petrifact
Tammuz|item|1DC|||||Voidwalker: Colorful abyssite||Repelling Collar
Tumbling Truffle|holder|0FB|K-6|18-18|Poison Funguar|0FA||a|Fungus Hat
Void Hare|item|1DE 1DF 1E0 1E1|||||Voidwalker: Clear abyssite||
Yilbegan|item|1DA|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@103|Valkurm Dunes|Zulkheim|Original areas
Doman|quest|1CF|B-7||||Yomi Okuri||
Golden Bat|holder|1CC|B-8, C-6/7|5-5|Giant Bat|1CA|||Night Cape, Fiend Blood
Hippomaritimus|own|0F7|H/I-9|60-90|||||Channeling Robe
Ig-Alima|item|1FC 1FD 1FE|F-8, K-7, K-8||||Voidwatch: White stratum abyssite VI, Voidstone||Borealis, Hoarfrost Blade, Ogier's Surcoat, Wroth Scythe, Dhampyr Sword, Heavy Metal, Riftdross, Riftcinder, Crystal Petrifact
Marchelute|quest|1CE|B-8||||Messenger from Beyond||Tavnazia Pass
Metal Shears|own|039|J-6|60-70|||||Stately Crab Sh.
Onryo|quest|1D0|B-7||||Yomi Okuri||
Valkurm Emperor|holder|14E|E/F-8/9|15-15|Damselfly|14A||a|Empress Hairpin
Valkurm Imperator|item|22B 22C 22D|D-6, E-8, K-9||||Unity, 1,500 accolades||Imp. Wing Hairpin, Imp. Wing Hair. +1, Regal Pumps, Regal Pumps +1, Imperator's Coffer, Imperator's Wing
@104|Jugner Forest|Norvallen|Original areas
Belphoebe|item|1F0 1F1 1F2|F-9, I-7, J-5||||Voidwatch: Crimson stratum abyssite III, Voidstone||Tefnut Wand, Carabineer Dagger, Crystal Petrifact
Capricornus|item|1E7|F-10, G-7, K-7||||Voidwalker: Colorful abyssite||Fierce Belt
Cernunnos|quest|1DD|E-6||||Wings of the Goddess 10 - Daughter of a Knight||
Duessa|other|0F9 0FA 0FB 0FC 0FD|||||with Fradubio||
Emperor Arthro|item|1F3 1F4 1F5|I-6, I-9, J-11||||Unity, 1,800 accolades||Sailfi Belt, Sailfi Belt +1, Augury Cuisses, Augury Cuisses +1, Arthro's Coffer, Arthro's Shell
Fradubio|holder|0F8|H/I-10||Fraelissa|0F7|||Bellicose Mantle
Fraelissa|own|0F7|H/I-10|60-60|||||Almogavar Bow
Giollemitte B Feroun|quest|1D2|F-5||||A Timely Visit||
King Arthro|own|010|G-5|1260-1440|||||Velocious Belt, Magic Cuisses
Krabkatoa|item|1E5|||||Voidwalker: Blue abyssite||Acubens Helm, Karka Ring, Krabkatoa Shell, Igneous Barnacle
Meteormauler Zhagtegg|own|0D6|G-12|1260-1260|||||Garde Pick
Panzer Percival|holder|181 1BA|L-6/7, J-5|60-60|Stag Beetle|17D 1B5|||Neckchopper
Quagmire Pugil|item|1E8 1E9 1EA 1EB|||||Voidwalker: Clear abyssite||
Sappy Sycamore|own|15B|J-6/7|60-70|||||Seeker Earring
Skeleton Esquire|quest|1D3|F-5||||A Timely Visit||
Sunderclaw|item|1EC 1ED 1EE 1EF|||||Voidwalker: Clear abyssite||
Supplespine Mujwuj|holder|113|J-10/11||Orcish Grunt|125|||Blue Jasper
Yacumama|item|1E6|||||Voidwalker: Colorful abyssite||Backlash Torque
Yilbegan|item|1E4|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@105|Batallia Downs|Norvallen|Original areas
Ahtu|own|169|J-11|120-240|||||Engraved Key, Dryad Root, Mistletoe
Aither|item|1A3|||||Voidwalker: Clear abyssite||
Badshah|quest|193 194 195 196 197|||||A Chocobo's Tale||
Beorht|item|1A8|||||Voidwalker: Clear abyssite||
Cherufe|item|1AB 1AC 1AD|G-8, I-9, J-10||||Voidwatch: White stratum abyssite, Voidstone||Egoist's Tathlum, Tyrant's Ring, Silver Mirror, Crystal Petrifact
Deorc|item|1A4|||||Voidwalker: Clear abyssite||
Eorthe|item|1A5|||||Voidwalker: Clear abyssite||
Eyegouger|holder|138|I-8, J-8||Ba|12F|||Brawn Earring
Lacus|item|1AA|||||Voidwalker: Clear abyssite||
Lanky Lenglen|own|19D|||||||
Lumber Jack|item|00C|E-5||||Weeping Willow||Lightning Mantle, Bloodsword, Vile Elixir, Reraiser, Hi-Reraiser, Beetle Blood
Lumber Jill|item|1AE 1AF 1B0|E-5, H-9, J-7||||Unity, 2,100 accolades||Grounded Mantle, Ground. Mantle +1, Sangarius, Sangarius +1, Jill's Coffer, Jill's Spittle
Prankster Maverix|holder|158|I/J-10||Evil Weapon|153|||Volant Belt
Pruina|item|1A7|||||Voidwalker: Clear abyssite||
Puretos|item|1A6|||||Voidwalker: Clear abyssite||
Skirling Liger||072|F/G-6||||||Stormer Earring
Skuld|item|1A2|||||Voidwalker: Colorful abyssite||Veela Cape
Sobbing Sapling|other||||||with Weeping Willow||Treant Bulb
Sturmtiger|quest|190|||||Chasing Quotas||
Suparna|quest|191|J-11||||San d'Oria Mission 9-1||
Suparna Fledgling|other|192|||||with Suparna||
Thunor|item|1A9|||||Voidwalker: Clear abyssite||
Tottering Toby|holder|0B4|G-6/7|10-10|Stalking Sapling|099||a|Stumbling Sandals
Urd|item|1A1|||||Voidwalker: Colorful abyssite||Choreia Earring
Vegnix Greenthumb|quest|19E|F-5||||Crystalline Mission 3 - Gatherer of Light (I)||
Verthandi|item|1A0|||||Voidwalker: Yellow abyssite||Veela Ring, Verthandi's Gem, Ethereal Squama, Eye of Verthandi
Weeping Willow|own|006|E-5|1260-1440|||||
Yilbegan|item|19F|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@106|North Gustaberg|Gustaberg|Original areas
Bedrock Barry|own|112|F-8/9|60-60|||||Flawed Garnet
Blobdingnag|item|1D9|||||Voidwalker: Orange abyssite||Blobnag Ring, Beguiling Collar, Muculent Ingot, Baby Blobdingnag
Deathly Stinger||1D7|J-7||||||
Gambilox Wanderling|quest|1C8 2AD|F-7||||As Thick as Thieves||
Globster|item|1E6 1E7 1E8 1E9|||||Voidwalker: Clear abyssite||
Ground Guzzler|item|1E2 1E3 1E4 1E5|||||Voidwalker: Clear abyssite||
Lamprey Lord|item|1E1|||||Voidwalker: Colorful abyssite||Hirudinea Earring
Maighdean Uaine|holder|136 142|I/J-5/6||Walking Sapling|135 141|||Optical Earring
Sallow Seymour|item|1EA 1EB 1EC|F-10, K-6, M-8||||Voidwatch: Indigo stratum abyssite, Voidstone||Apathy Gorget, Crystal Petrifact
Shoggoth|item|1E0|||||Voidwalker: Colorful abyssite||Jinx Ampulla
Stinging Sophie|holder|091 0A9|I/J-6/7||Maneating Hornet|090 0A8|||Beestinger
Yilbegan|item|1D8|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@107|South Gustaberg|Gustaberg|Original areas
Bhishani|item|1D3 1D4 1D5|J-10, K-7, L-9||||Voidwatch: White stratum abyssite IV, Voidstone||Rubeus Boots, Sheltered Ring, Praeco Beret, Riftsand, Crystal Petrifact
Bounding Belinda|item|27F 280 281|E-7, G-7, G-8||||Unity, 200 accolades||Emico Mantle, Salire Belt, Adsilio Boots, Adsilio Boots +1, Belinda's Coffer, Belinda's Hide, Thundaja, Gain-AGI
Bubbly Bernie|item|006|E-10||||Quus||Steam Clock
Carnero|holder|07D 08A|I-8/9||Ornery Sheep|07C|||Katayama, Fresh Blood
Grylio||1D2|E-8||||||
Leaping Lizzy|holder|17C 190|E/F-8||Rock Lizard|17B|||Bounding Boots
Tococo|own|122|G/H-7|60-70|||||Armiger's Lace
@108|Konschtat Highlands|Zulkheim|Original areas
Bendigeit Vran|own|1A1|G-6, F-7, H-6/7/8, I-6/7/8||||at new moon||Rogetsurin
Chesma|item|1AB|J-6, E-7, F-10||||Voidwalker: Colorful abyssite||Halting Stole
Dawon|item|1A9|||||Voidwalker: Grey abyssite||Succor Ring, Leonine Mask, Pelt of Dawon
Forger|quest|19F|D-8||||Forge Your Destiny||Bomb Steel
Ghillie Dhu||023|J-10/11||||||Estramacon
Goblin Archaeologist|item|19E|I-7||||||Gold Beastcoin
Gwynn ap Nudd|item|1B4 1B5 1B6|G-4, I-11, J-8||||Voidwatch: White stratum abyssite V, Voidstone||Rubeus Gloves, Stoicheion Medal, Praeco Slacks, Riftsand, Crystal Petrifact
Haty|own|1A0|F/G-8, J-8/9||||at full moon||Rogetsurin
Highlander Lizard|own|0CB|E-7/9|20-30|||||Immortal Molt
Prickly Sheep|item|1B0 1B1 1B2 1B3|||||Voidwalker: Clear abyssite||
Rampaging Ram|holder|12E|H/I-6, H/I-8||Tremor Ram||||Rampaging Horn, Ram Horn, Ram Skin
Sleepy Mabel|item|200 201 202|F-5, G-9, H-8||||Unity, 400 accolades||Damani Horn, Damani Horn +1, Mouflon Ring, Acipayam Belt, Mabel's Coffer, Sleepy Mabel's Fur, Indi-Haste, Strength Potion, Mary's Milk, Midrium Ore, Red Rock
Steelfleece Baldarich|holder|12F|H/I-6, H/I-8|1260-1440|Rampaging Ram||||Viking Shield, Rampaging Horn, Ram Horn, Ram Skin
Stray Mary|holder|0D3 15D|F-6/8, G-6/8|40-40|Mad Sheep|0CF 158||a|Mary's Horn, Mary's Milk
Tammuz|item|1AA|||||Voidwalker: Colorful abyssite||Repelling Collar
Thunderhead||1A7|F-7||||||
Void Hare|item|1AC 1AD 1AE 1AF|||||Voidwalker: Clear abyssite||
Yilbegan|item|1A8|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@109|Pashhow Marshlands|Derfland|Original areas
Ballistosporer||1E6|I-6||||||
Blobdingnag|item|1E8|||||Voidwalker: Orange abyssite||Blobnag Ring, Beguiling Collar, Muculent Ingot, Baby Blobdingnag
Bloodpool Vorax|holder|153|E/F-5|16-16|Thread Leech|14E||a|Bloodbead Amulet, Beastman Blood, Fiend Blood, Carbuncle's Ruby
Bo'Who Warmonger|own|1A8|K-10|1260-1260|||||Tortoise Shield
Globster|item|1F5 1F6 1F7 1F8|||||Voidwalker: Clear abyssite||
Ground Guzzler|item|1F1 1F2 1F3 1F4|||||Voidwalker: Clear abyssite||
Jolly Green|holder|0D1|I-7/8, J-8|20-20|Goobbue|0D0|||Shaman's Belt
Joyous Green|item|1FC 1FD 1FE|H-9, I-6, J-9||||Unity, 1,800 accolades||Acuity Belt, Acuity Belt +1, Canto Necklace, Canto Necklace +1, Joyous's Coffer, Joyous's Moss
Lamprey Lord|item|1F0|||||Voidwalker: Colorful abyssite||Hirudinea Earring
Murk-veined Baneberry|item|1F9 1FA 1FB|E-10, J-8, K-5||||Voidwatch: Indigo stratum abyssite III, Voidstone||Jing. Great Sword, Rancor Collar, Crystal Petrifact
Ni'Zho Bladebender|holder|075|E-12, J-9|15-15|Veteran Quadav|03C 06D||a|Muffle Earring
Shoggoth|item|1EF|||||Voidwalker: Colorful abyssite||Jinx Ampulla
Toxic Tamlyn|own|12E|G-8||||||Mahogany Htwd.
Yilbegan|item|1E7|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@110|Rolanberry Fields|Derfland|Original areas
Aither|item|1DE|||||Voidwalker: Clear abyssite||
Beorht|item|1E3|||||Voidwalker: Clear abyssite||
Black Triple Stars|holder|0C4 0D8|I-9/10|45-45|Midnight Wings|0C0 0D4|from 18:00 to 6:00|a|Beastman Blood
Chuglix Berrypaws|quest|1D9|D-11||||Crystalline Mission 3||
Deorc|item|1DF|||||Voidwalker: Clear abyssite||
Drooling Daisy|holder|1CC|D-11|20-20|Ochu|1CB|||Dodge Headband
Eldritch Edge|holder|176|K-9||Evil Weapon|175 178|||Helenus's Earring
Eorthe|item|1E0|||||Voidwalker: Clear abyssite||
Lacus|item|1E5|||||Voidwalker: Clear abyssite||
Pruina|item|1E2|||||Voidwalker: Clear abyssite||
Puretos|item|1E1|||||Voidwalker: Clear abyssite||
Ravenous Crawler|own|136|J-8, F-9||||||Survivor Earring
Silk Caterpillar|other|006|K-7||||||Silkworm Egg
Simurgh|own|1D2|E-11|60-120|||||Arcana Breaker, Trotter Boots, Damascus Ingot, Vile Elixir, Reraiser
Skuld|item|1DD|||||Voidwalker: Colorful abyssite||Veela Cape
Strix|item|1E9 1EA 1EB|E-11, F-8, J-8||||Unity, 2,100 accolades||Magesmasher, Magesmasher +1, Jute Boots, Jute Boots +1, Strix's Coffer, Strix's Tailfeather
Thunor|item|1E4|||||Voidwalker: Clear abyssite||
Urd|item|1DC|||||Voidwalker: Colorful abyssite||Choreia Earring
Verthandi|item|1DB|||||Voidwalker: Yellow abyssite||Veela Ring, Verthandi's Gem, Ethereal Squama, Eye of Verthandi
Yatagarasu|item|1E6 1E7 1E8|E-10, F-8, G-7||||Voidwatch: White stratum abyssite, Voidstone||Corvax Sash, Lenore's Hairpin, Silver Mirror, Crystal Petrifact
Yilbegan|item|1DA|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@111|Beaucedine Glacier|Fauregandi|Original areas
Calcabrina|own|0F5|I-7, G-9, J-5|90-100|||||Malebolge Mand.
Erebus|item|117|H-10||||Voidwalker: Colorful abyssite||Nyx Gorget
Feuerunke|item|116|||||Voidwalker: Colorful abyssite||Pagondas Earring
Gargantua|holder|0CF|J-8/9|20-20|Stone Golem|0CE|||Elemental Charm, Golem Shard, Mythril Ore
Gjenganger|item|118 119 11A 11B|||||Voidwalker: Clear abyssite||
Gorehound|item|11C 11D 11E 11F|||||Voidwalker: Clear abyssite||
Humbaba||0DE|G-9/10, H-8, I-7, I-9||||||Radiant Velvet
Kirata|holder|0AC|H-10|20-20|Tundra Tiger|0AB|||Boreas Cesti, Blk. Tiger Fang, Tiger Hide
Largantua|item|123 124 125|J-7, K-8, K-9||||Unity, 2,100 accolades||Emet Harness, Emet Harness +1, Warder's Charm, Warder's Charm +1, Largantua's Coffer, Largantua's Shard, Diorite
Lord Ruthven|item|115|||||Voidwalker: Purple abyssite||Strigoi Ring, Marching Belt, Befouled Silver, Ruthven's Nail
Nue|holder|063|F-7|60-60|Tundra Tiger|062|||Blk. Tiger Fang, Nue Fang, Tiger Hide
Yilbegan|item|114|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@112|Xarcabard|Valdeaunia|Original areas
Barbaric Weapon|holder|03B|G-8||Cursed Weapon|024 039|||Rover's Gloves
Beist|item|112 113 114|I-7, I-8, I-9||||Unity, 2,100 accolades||Adorned Helm, Adorned Helm +1, Hime Domaru, Hime Domaru +1, Beist's Coffer, Beist's Blood
Biast|holder|014|H/I-9, I-10|1260-1260|Shadow Dragon||||Patroclus's Helm, Dragon Scales
Boreal Coeurl|own|0EB|J-6|5-5|||||
Boreal Hound|own|0EA|G-10|5-5|||||
Boreal Tiger|own|0EC|I-5|5-5|||||
Chaos Elemental|quest|0E9|E-2||||The Three Magi||Glowstone, Light Cluster, Light Crystal
Duke Focalor|own|0B2|G-7|15-30|||||Tenebrium
Erebus|item|109|F-7, I-8, G-9||||Voidwalker: Colorful abyssite||Nyx Gorget
Ereshkigal|own|05B|F-7/8|1260-1440|||in dark weather||Lucent Cape, Cotton Cloth
Feuerunke|item|108|||||Voidwalker: Colorful abyssite||Pagondas Earring
Gjenganger|item|10A 10B 10C 10D|||||Voidwalker: Clear abyssite||
Gorehound|item|10E 10F 110 111|||||Voidwalker: Clear abyssite||
Koenigstiger|quest|0ED|E-7||||Unbridled Passion||
Lord Ruthven|item|107|||||Voidwalker: Purple abyssite||Strigoi Ring, Marching Belt, Befouled Silver, Ruthven's Nail
Shadow Eye|holder|0D4|E-7/8||Evil Eye|0CE|||Moon Amulet, Ahriman Lens, Ahriman Tears
Timeworn Warrior|holder|04D|G-10||Lost Soul||||Jasper Tathlum
Yilbegan|item|106|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@115|West Sarutabaruta|Sarutabaruta|Original areas
Bakru||164|J-6||||||
Farruca Fly|item|167|||||Voidwalker: Colorful abyssite||Alert Ring
Jyeshtha|item|168|||||Voidwalker: Colorful abyssite||Fatality Belt
Numbing Norman|own|14C|F-5/6||||||Pike
Nunyenunc|holder|105|H-5, I-6||Carrion Crow|104|||Pilgrim's Wand
Orcus|item|166|||||Voidwalker: Brown abyssite||Corneus Ring, Bobcat Belt, Kidney Stone, Orcus Mandible
Raker Bee|item|16D 16E 16F 170|||||Voidwalker: Clear abyssite||
Rummager Beetle|item|169 16A 16B 16C|||||Voidwalker: Clear abyssite||
Tom Tit Tat|holder|0D4 0E6|I-6||Mandragora|0D3 0E5|||Fruit Punches, Saruta Cotton, 4Leaf Mandra Bud, 2Leaf Mandra Bud
Virvatuli|item|171 172 173|E-10, H-5, I-11||||Voidwatch: Jade stratum abyssite, Voidstone||Irrwisch Ring, Crystal Petrifact
Yilbegan|item|165|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@116|East Sarutabaruta|Sarutabaruta|Original areas
Bolster||1CF|H-5||||||
Duke Decapod||175|G-4||||||Pelte
Prickly Pitriv|item|27C 27D 27E|G-9, I-7, J-9||||Unity, 200 accolades||Dew Silk Cape, Dew Silk Cape +1, Crested Torque, Charitoni Sling, Pitriv's Coffer, Pitriv's Thread
Rw Nw Prt M Hrw|item|1D0 1D1 1D2|G-11, H-6, J-5||||Voidwatch: White stratum abyssite IV, Voidstone||Ogier's Leggings, Witful Belt, Riftsand, Crystal Petrifact
Sharp-Eared Ropipi|holder|089 09C|J-10/11||Savanna Rarab|088 09B|||Entrancing Ribbon
Spiny Spipi|holder|131|I-7, J-7||Crawler|130|||Mist Silk Cape, Silk Thread
@117|Tahrongi Canyon|Kolshushu|Original areas
Chesma|item|1CE|F-5, G-8, I-5||||Voidwalker: Colorful abyssite||Halting Stole
Dawon|item|1CC|||||Voidwalker: Grey abyssite||Succor Ring, Leonine Mask, Pelt of Dawon
Goblin Archaeologist|item|1C3|I-6||||||Gold Beastcoin
Habrok|own|02D|F-11||||in wind weather||Besieger Mantle
Herbage Hunter|holder|184|G-5|30-30|Canyon Crawler|183||a|Precision Bandana
Prickly Sheep|item|1D3 1D4 1D5 1D6|||||Voidwalker: Clear abyssite||
Serpopard Ishtar|holder|073 0F2|H-5/6, H/I-8|26-26|Wild Dhalmel|070 0EE||a|Cerulean Pendant, Dhalmel Hide, Dhalmel Meat, Giant Femur, Papaka Grass, Sage
Serpopard Ninlil|item|223 224 225|E-9, H-8, I-9||||Unity, 400 accolades||Narmar Boomerang, Nekhen Ring, Cloud Hairpin, Cloud Hairpin +1, Ninlil's Coffer, Ninlil's Bone
Smierc|item|1D7 1D8 1D9|I-9, I-12, J-6||||Voidwatch: White stratum abyssite V, Voidstone||Devourer, Praeco Doublet, Athos's Gloves, Riftsand, Crystal Petrifact
Tammuz|item|1CD|||||Voidwalker: Colorful abyssite||Repelling Collar
Void Hare|item|1CF 1D0 1D1 1D2|||||Voidwalker: Clear abyssite||
Yara Ma Yha Who|item|1C4|J-10||||Distilled Water||Fasting Ring
Yilbegan|item|1CB|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@118|Buburimu Peninsula|Kolshushu|Original areas
Abyssdiver|item|1FA 1FB 1FC|H-7, K-6, K-9||||Unity, 1,500 accolades||Wingcutter, Wingcutter +1, Macabre Gaunt., Macabre Gaunt. +1, Abyssdiver's Coffer, Abyssdiver Feather
Backoo|own|045|E-9|50-60|||by day||Mandra Scale
Botulus Rex|item|1F7 1F8 1F9|H-9, J-9, F-9||||Voidwatch: White stratum abyssite VI, Voidstone||Gerra's Staff, Supernal Knife, Asteria, Athos's Tabard, Rubeus Jacket, Beaivi's Scepter, Riftcinder, Riftdross, Heavy Metal, Crystal Petrifact
Buburimboo|holder|1CB|K-7|15-15|Shoal Pugil|1CA||a|Buburimu Gorget
Helldiver|holder|16B|K/L-9|30-30|Zu|16A||a|Wingedge
Wake Warder Wanda|own|0BC|G/H-9|60-60|||||Melampus Staff
@119|Meriphataud Mountains|Aragoneu|Original areas
Chonchon|own|052|E/F-9|90-120|||||Headlong Belt
Coo Keja the Unseen|own|132|K-7/8|1260-1260|||||Ajase Beads
Daggerclaw Dracos|holder|0B2|K-10/11|30-30|Raptor|0AF||a|Sonic Knuckles
Farruca Fly|item|1E0|||||Voidwalker: Colorful abyssite||Alert Ring
Jyeshtha|item|1E1|||||Voidwalker: Colorful abyssite||Fatality Belt
Lord Asag|item|1EA 1EB 1EC|D-5, E-4, H-11||||Voidwatch: Jade stratum abyssite III, Voidstone||Tonatiuh Axe, Cadushi Grip, Crystal Petrifact
Naa Zeku the Unwaiting|holder|080|G-10, J-11||Yagudo Persecutor|07B|||Ataraxy Earring
Orcus|item|1DF|||||Voidwalker: Brown abyssite||Corneus Ring, Bobcat Belt, Kidney Stone, Orcus Mandible
Patripatan|holder|14C|K-4||Coeurl|148|||Nous Arbalest
Raker Bee|item|1E6 1E7 1E8 1E9|||||Voidwalker: Clear abyssite||
Rummager Beetle|item|1E2 1E3 1E4 1E5|||||Voidwalker: Clear abyssite||
Waraxe Beak|own|0BC|K-9/11|1260-1440|||||Monsoon Tekko
Warblade Beak|item|1ED 1EE 1EF|G-9, I-9, K-11||||Unity, 1,800 accolades||Shigure Tekko, Shigure Tekko +1, Handler's Earring, Handler's Earring +1, Warblade's Coffer, Warblade's Hide
Yilbegan|item|1DE|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@120|Sauromugue Champaign|Aragoneu|Original areas
Aither|item|17F|||||Voidwalker: Clear abyssite||
Arke|item|18A 18B 18C|G-8, J-9, L-7||||Unity, 2,100 accolades||Ababinili, Ababinili +1, Pukulatmuj, Pukulatmuj +1, Arke's Coffer, Arke's Wing
Balam-Agab||179|I-7||||||
Bashe|holder|034|L-8/10||Hill Lizard|02E|||Affinity Earring
Beorht|item|184|||||Voidwalker: Clear abyssite||
Blighting Brand|holder|118|G-7||Evil Weapon|114|||Cass. Earring
Climbpix Highrise|quest|173|G-8||||As Thick as Thieves||Grapnel
Deadly Dodo|holder|073|I/K-6||Tabar Beak|071|||Dodo Skin
Deorc|item|180|||||Voidwalker: Clear abyssite||
Dribblix Greasemaw|quest|17A|I-9||||Crystalline Mission 3 - Gatherer of Light (I)||
Eorthe|item|181|||||Voidwalker: Clear abyssite||
Goji|item|187 188 189|G-6, I-6, K-10||||Voidwatch: White stratum abyssite, Voidstone||Romanus Cape, Grotesque Cesti, Silver Mirror, Crystal Petrifact
Lacus|item|186|||||Voidwalker: Clear abyssite||
Old Sabertooth|quest|048|||||The Fanged One||
Pruina|item|183|||||Voidwalker: Clear abyssite||
Puretos|item|182|||||Voidwalker: Clear abyssite||
Roc|own|172|I-10|1260-1440|||||Dryad Staff, Crimson Blade, Damascus Ingot
Skuld|item|17E|||||Voidwalker: Colorful abyssite||Veela Cape
Thunderclaw Thuban|own|050|K-10|90-120|||||Psyche Earring
Thunor|item|185|||||Voidwalker: Clear abyssite||
Urd|item|17D|||||Voidwalker: Colorful abyssite||Choreia Earring
Verthandi|item|17C|||||Voidwalker: Yellow abyssite||Veela Ring, Verthandi's Gem, Ethereal Squama, Eye of Verthandi
Yilbegan|item|17B|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@126|Qufim Island|Qufim|Original areas
Atkorkamuy|own|0AD|F/G-8|30-30|||||Aptant: Durus, Aptant: Tachus
Dosetsu Tree|own|148|F-8, G-9, I-7/8|1260-1260|||in lightning weather||Raikiri
Ingaevon|quest|149|E-6||||Regaining Trust||
Jester Malatrix|item|15F 160 161|G-7, G-8, I-8||||Unity, 1,500 accolades||Buramgh, Buramgh +1, Evalach, Evalach +1, Malatrix's Coffer, Malatrix's Shard
Kaggen|item|150 151 152|G-6, H-6, I-7||||Voidwatch: White stratum abyssite III, Voidstone||Mantis Eye, Phasmida Belt, Mekira Meikogai, Kaggen's Cuticle, Heavy Metal, Crystal Petrifact
Kraken|other|005 006|||||fished up||Egret Fishing Rod
Qoofim|own|11D|G-6|60-120|||||Sylph Earring
Seed Mandragora|quest|14B 14C 14D 14E 14F 1D4 1D5 1D6 1D7 1D8 1D9|||||Crystalline Mission 4 - Gatherer of Light (II)||
Slippery Sucker|holder|04D|H-8|16-16|Giant Ranger, Giant Ascetic, Giant Trapper, Giant Hunter|040 041 042 044||a|Mystique Earring
Trickster Kinetix|holder|0E1|G-7||Dancing Weapon|0E0|||Tabar
@127|Behemoth's Dominion|Qufim|Original areas
Ancient Weapon|quest|029|G-9||||Zilart Mission 5 - Headstone Pilgrimage||
Behemoth|item|020|E-7||||Beastly Shank||Comet Tail, Thundercloud, Behemoth Hide, Reraiser, Vile Elixir, Savory Shank
Doglix Muttsnout|quest|028|||||The Talekeeper's Gift||
Gudanna||02B|E-8||||||
King Behemoth|item|021|E-7||||Savory Shank||Defending Ring, Pixie Earring, A.Abjuration: Ft., E.Abjuration: Lg., M.Abjuration: Lg., W.Abjuration: Hd., Behemoth Hide, Behemoth Horn, Behemoth Meat, Behemoth Tongue, Shining Cloth
Legendary Weapon|quest|02A|G-9||||Zilart Mission 5 - Headstone Pilgrimage||
Moxnix Nightgoggle|quest|027|||||The Talekeeper's Gift||
Picklix Longindex|quest|026|||||The Talekeeper's Gift||
Pil|item|02C 02D 02E|E-7, H-8, J-10||||Voidwatch: White stratum abyssite III, Voidstone||Aliyat Chakram, Dilaram's Sollerets, Toci's Harness, Pil's Tuille, Heavy Metal, Crystal Petrifact
Sovereign Behemoth|item|02F 030 031|E-8, G-8, J-9||||Unity, 3,100 accolades||Antitail, Antitail +1, Loricate Torque, Loricate Torque +1, Defending Ring, Dominance Earring, Domin. Earring +1, Sovereign's Coffer, Sovereign's Hide, Beastly Shank, Savory Shank, Beitetsu
@139|Horlais Peak|Ronfaure|Original areas
Aries|other|0B8 0BA 0BC|||||battlefield||
Armsmaster Dekbuk|other|088 08F 096 16F 176 17D 184 18B 192 199 1A0 1A7 1AE 1B5 1BC 1C3 1CA 1D1|||||battlefield||
Bisan|other|02F 032 035|||||battlefield||
Chlevnik|other|09D 09F 0A1|||||battlefield||
Cottontail|other|056 057 058 059 05A 05B 05C 05F 060 061 062 063 064 065 068 069 06A 06B 06C 06D 06E 0E9 0EA 0EB 0EC 0ED 0EE 0EF 0F2 0F3 0F4 0F5 0F6 0F7 0F8 0FB 0FC 0FD 0FE 0FF 100 101 104 105 106 107 108 109 10A 10D 10E 10F 110 111 112 113 116 117 118 119 11A 11B 11C 11F 120 121 122 123 124 125 128 129 12A 12B 12C 12D 12E 131 132 133 134 135 136 137 13A 13B 13C 13D 13E 13F 140 143 144 145 146 147 148 149 14C 14D 14E 14F 150 151 152 155 156 157 158 159 15A 15B 15E 15F 160 161 162 163 164 167 168 169 16A 16B 16C 16D|||||battlefield||
Darokbok of Clan Reaper|other|007 00D 013 242|||||battlefield||
Derakbak of Clan Wolf|other|009 00F 015 244|||||battlefield||
Evil Oscar|other|0BE 0C0 0C2|||||battlefield||
Fighting Sheep|other|07C 07D 07E 080 081 082 084 085 086|||||battlefield||
Gerjis|other|0A3 0A5 0A7|||||battlefield||
Helltail Harry|other|055 05E 067 0E8 0F1 0FA 103 10C 115 11E 127 130 139 142 14B 154 15D 166|||||battlefield||
Houndfly|other|038 039 03A 03B 03C 03D 03E 03F 042 043 044 045 046 047 048 049 04C 04D 04E 04F 050 051 052 053|||||battlefield||
Huntfly|other|037 041 04B|||||battlefield||
Invulnerable Mazzgozz|other|08B 092 099 172 179 180 187 18E 195 19C 1A3 1AA 1B1 1B8 1BF 1C6 1CD 1D4|||||battlefield||
Jagidbod of Clan Reaper|other|008 00E 014 243|||||battlefield||
Keeneyed Aufwuf|other|08A 091 098 171 178 17F 186 18D 194 19B 1A2 1A9 1B0 1B7 1BE 1C5 1CC 1D3|||||battlefield||
Longarmed Gottditt|other|089 090 097 170 177 17E 185 18C 193 19A 1A1 1A8 1AF 1B6 1BD 1C4 1CB 1D2|||||battlefield||
Mind's-eyed Klugwug|other|08D 094 09B 174 17B 182 189 190 197 19E 1A5 1AC 1B3 1BA 1C1 1C8 1CF 1D6|||||battlefield||
Orcish Onager|other|0A9 0AB 0AD|||||battlefield||
Pilwiz|other|02E 031 034|||||battlefield||
Reaper Clan Warmachine|other|00A 010 016 245|||||battlefield||
Undefeatable Sappdapp|other|08C 093 09A 173 17A 181 188 18F 196 19D 1A4 1AB 1B2 1B9 1C0 1C7 1CE 1D5|||||battlefield||
Wolf Clan Warmachine|other|00B 011 017 246|||||battlefield||
@140|Ghelsba Outpost|Ronfaure|Original areas
Bloody Vrukwuk|other|00B|H-7||||with Warchief Vatgit||
Carrion Dragon|quest|11D 11E|||||Mirror, Mirror||
Cyranuce M Cutauleon|quest|110|||||The Holy Crest||
Fodderchief Vokdek|quest|006 12C|||||Save the Children||
Fogweaver Mozzfuzz|other|00A|H-7||||with Warchief Vatgit||
Kalamainu|other|115|||||battlefield||
Kilioa|other|116|||||battlefield||
Orcish Barricader|own|091|I-5|60-90|||||Lantern Shield
Orcish Wallbreacher|own|090|I-5|60-90|||||Strike Baghnakhs
Strongarm Zodvad|quest|008|||||Save the Children||
Sureshot Snatgat|quest|007 12D|||||Save the Children||
Thousandarm Deshglesh|holder|0AA|J-6/7||Orcish Grunt, Orcish Stonechucker, Orcish Neckchopper|0A7 0A8 0A9|||Obelisk, Plate Belt
Toadbolster|other|11A|||||battlefield||
Toadcushion|other|11B|||||battlefield||
Toadpillow|other|118|||||battlefield||
Toadsquab|other|119|||||battlefield||
Warchief Vatgit|own|009|H-7|16-16|||||
@141|Fort Ghelsba|Ronfaure|Original areas
Chariotbuster Byakzak|holder|090||1260-1440|Orcish Panzer||||Auriga Xiphos
Hundredscar Hajwaj|holder|04C|G-9||Orcish Grappler|049|||Coarse Leggings, Wild Cudgel
Kegpaunch Doshgnosh|own|0AA|H-9/10|60-90|||||Frugal Cape
Orcish Panzer|own|08E|H-8|60-70|||||
@142|Yughott Grotto|Ronfaure|Original areas
Ashmaker Gotblut|holder|054|G/H-9||Orcish Grunt, Orcish Stonechucker|050 051|||Hermit's Wand, Priest's Robe
@143|Palborough Mines|Gustaberg|Original areas
Be'Hya Hundredwall|holder|13A|map 3, J-9|20-20|Old Quadav, Copper Quadav|138 139||a|Qdv. Silv. Ingot
Bu'Ghi Howlblade|holder|0ED|map 2, I-7||Copper Beetle|0EC|||Marine Shield, Scale Gorget
Ni'Ghu Nestfender|quest|176|map 3, G-10||||The Talekeeper's Truth||Mottled Qdv. Egg
No'Mho Crimsonarmor|own|169|map 3, G-10|1260-1440|||||Bonze's Circlet, Pixie Mace
Qu'Vho Deathhurler|own|088|map 2, H-6||||||Guerilla Gloves
Zi'Ghi Boneeater|holder|108|map 3, H-7/8|16-16|Veteran Quadav|105||a|Braveheart, Coarse Gauntlets
@144|Waughroon Shrine|Gustaberg|Original areas
Bi'Fho Jestergrin|other|0AC 0B3 0BA 229 230 237 23E 245 24C 253 25A 261 268 26F 276 27D 284 28B|||||battlefield||
Da'Shu Knightslayer|other|009 00D 011|||||battlefield||
Ea'Tho Cruelheart|other|0AE 0B5 0BC 22B 232 239 240 247 24E 255 25C 263 26A 271 278 27F 286 28D|||||battlefield||
Go'Bha Slaughterer|other|00A 00E 012|||||battlefield||
Ka'Nha Jabbertongue|other|0AB 0B2 0B9 228 22F 236 23D 244 24B 252 259 260 267 26E 275 27C 283 28A|||||battlefield||
Ku'Jhu Graniteskin|other|007 00B 00F|||||battlefield||
Ku'Tya Hotblood|other|0AD 0B4 0BB 22A 231 238 23F 246 24D 254 25B 262 269 270 277 27E 285 28C|||||battlefield||
Maat's Pet|other|029 02B 02D|||||battlefield||
Metsanhaltija|other|047 048 04B 04C 04F 050|||||battlefield||
Metsanneitsyt|other|046 04A 04E|||||battlefield||
Platoon Scorpion|other|0E2 0E3 0E4 0E5 0E6 0E7 0E9 0EA 0EB 0EC 0ED 0EE 0F0 0F1 0F2 0F3 0F4 0F5|||||battlefield||
Sa'Nha Soulsaver|other|008 00C 010|||||battlefield||
Tartaruga Gigante|other|0BE 0C0 0C2|||||battlefield||
The Waughroon Kid|other|0C4 0C6 0C8|||||battlefield||
Yo'Bhu Hideousmask|other|0A9 0B0 0B7 226 22D 234 23B 242 249 250 257 25E 265 26C 273 27A 281 288|||||battlefield||
@145|Giddeus|Sarutabaruta|Original areas
Eyy Mon the Ironbreaker|own|006|map 2, G-7|5-5|||||Aspir Knife
Hoo Mjuu the Torrent|holder|17B|H-10|60-60|Yagudo Mendicant|179||a|Monster Signa, Zealot's Mitts
Juu Duzu the Whirlwind|holder|0A4|J-12||Yagudo Persecutor|0A0|||Hunter's Longbow, Light Soleas
Quu Xijo the Illusory|own|107|G-12|60-70|||||Ephemeral Cloth
Vaa Huja the Erudite|quest|1BB|||||Dark Legacy||
Vuu Puqu the Beguiler|holder|1BA|H/I-14|20-20|Yagudo Piper|1B9|||Bird Whistle, Bonze's Circlet
Zhuu Buxu the Silent|own|007 1EB|H-7|5-5|||||Parana Shield
@146|Balga's Dais|Sarutabaruta|Original areas
Aa Nawu the Thunderblade|other|089 090 097 191 198 19F 1A6 1AD 1B4 1BB 1C2 1C9 1D0 1D7 1DE 1E5 1EC 1F3|||||battlefield||
Bitoso|other|031 033 035|||||battlefield||
Buu Xolo the Bloodfaced|other|007 00D 013 266|||||battlefield||
Chaa Paqa the Profound|other|00A 010 016|||||battlefield||
Cuu Doko the Blizzard|other|086 08D 094 18E 195 19C 1A3 1AA 1B1 1B8 1BF 1C6 1CD 1D4 1DB 1E2 1E9 1F0|||||battlefield||
Domovoi|other|04D 04E 04F 050 051 052 053 056 057 058 059 05A 05B 05C 05F 060 061 062 063 064 065 107 108 109 10A 10B 10C 10D 110 111 112 113 114 115 116 119 11A 11B 11C 11D 11E 11F 122 123 124 125 126 127 128 12B 12C 12D 12E 12F 130 131 134 135 136 137 138 139 13A 13D 13E 13F 140 141 142 143 146 147 148 149 14A 14B 14C 14F 150 151 152 153 154 155 158 159 15A 15B 15C 15D 15E 161 162 163 164 165 166 167 16A 16B 16C 16D 16E 16F 170 173 174 175 176 177 178 179 17C 17D 17E 17F 180 181 182 185 186 187 188 189 18A 18B|||||battlefield||
Dromiceiomimus|other|0A0 0A1 0A3 0A4 0A6 0A7|||||battlefield||
Dvorovoi|other|04C 055 05E 106 10F 118 121 12A 133 13C 145 14E 157 160 169 172 17B 184|||||battlefield||
Juu Zeni the Poisonmist|other|009 00F 015|||||battlefield||
Macan Gadangan|other|0A9 0AB 0AD|||||battlefield||
Myrmidon Apu-apu|other|06A 070 076|||||battlefield||
Myrmidon Epa-epa|other|06B 071 077|||||battlefield||
Myrmidon Spo-spo|other|069 06F 075|||||battlefield||
Nenaunir|other|037 03E 045|||||battlefield||
Nenaunir's Wife|other|038 039 03A 03B 03C 03F 040 041 042 043 046 047 048 049 04A|||||battlefield||
Nuu Kofu the Gentle|other|008 00E 014|||||battlefield||
Opo-opo Heir|other|068 06E 074|||||battlefield||
Opo-opo Monarch|other|067 06D 073|||||battlefield||
Voo Tolu the Ghostfist|other|085 08C 093 18D 194 19B 1A2 1A9 1B0 1B7 1BE 1C5 1CC 1D3 1DA 1E1 1E8 1EF|||||battlefield||
Wyrm|other|09A 09C 09E|||||battlefield||
Yoo Mihi the Haze|other|08A 091 098 192 199 1A0 1A7 1AE 1B5 1BC 1C3 1CA 1D1 1D8 1DF 1E6 1ED 1F4|||||battlefield||
Zuu Xowu the Darksmoke|other|087 08E 095 18F 196 19D 1A4 1AB 1B2 1B9 1C0 1C7 1CE 1D5 1DC 1E3 1EA 1F1|||||battlefield||
@147|Beadeaux|Derfland|Original areas
Bi'Gho Headtaker|holder|017|G-6/7||Brass Quadav|016|||Plantbane, Power Crossbow
Da'Dha Hundredmask|holder|063|F/G-9||Copper Quadav|062|||Mithran Scimitar, Parrying Knife
De'Vyu Headhunter|own|111|I-9/10|15-15|||||Bdx. Chest Key, Quadav Charm
Ga'Bhu Unvanquished|holder|12A|J-5||Emerald Quadav|129|||Duel Rapier, Valkyrie's Mask
Ge'Dha Evileye|holder|07A|E-10/11|20-20|Old Quadav|077||a|Faerie Tunic, Holy Phial
Go'Bhu Gascon|own|0DF|F-6|20-20|||||Bdx. Chest Key, Qdv. Augury Shell
Magnes Quadav|quest|1C8 1CA|||||For the Birds||
Mimic|other|1C7|||||failed lockpicking attempt||Bdx. Coffer Key
Nickel Quadav|quest|1C9 1CB|||||For the Birds||
Zo'Khu Blackcloud|holder|0EC|F-11|20-20|Zircon Quadav|0EA||a|Faerie Shield, Marine Hat
@148|Qulun Dome|Derfland|Original areas
Adaman Quadav|own|010|I-6|20-20|||||Drk. Testimony
De'Pha Unscarred|quest|017|F-8||||An Affable Adamantking?||
Diamond Quadav|own|012 014 03F|I-6|1260-1440|||||Dodge Cape, Diamond, Whm. Testimony
Hu'Rhe Marrowgorger|quest|016|F-8||||An Affable Adamantking?||
Ka'Ghi Trovetaker|quest|019|F-8||||An Affable Adamantking?||
Mu'Zha Infernoblade|quest|015|F-8||||An Affable Adamantking?||
No'Bhu Unyielding|quest|01A|F-8||||An Affable Adamantking?||
Ruby Quadav|own|009 011|I-6, J-7|20-20|||||Rdm. Testimony, Ruby
So'Hyu Quakemaker|quest|018|F-8||||An Affable Adamantking?||
Za'Dha Adamantking|holder|013 040|I-6|2880-10080|Diamond Quadav||||Mistilteinn, Beetle Blood, Damascene Cloth, Phil. Stone, Phoenix Feather, Plt. Beastcoin, Platinum Ore, Raxa, Reraiser, Whm. Testimony
@149|Davoi|Norvallen|Original areas
Barakbok|quest|1BE|K-9/10||||The Doorman||
Bilopdop|quest|1BF|||||The First Meeting||
Blubbery Bulge|holder|190|E-10||Davoi Mush|18F|||Slime Oil
Deloknok|quest|1C0|||||The First Meeting||
Dirtyhanded Gochakzuk|own|1A9|H-8|5-5|||||Curse Wand
Gavotvut|quest|1BD|K-9/10||||The Doorman||
Hawkeyed Dnatbat|holder|02F|L-9|20-20|Orcish Cursemaker|028 02B||a|Archer's Knife, Assassin's Bow
Hematic Cyst|quest|1C4|J-11||||Tea with a Tonberry?||
One-eyed Gwajboj|quest|1C2|||||Under Oath||Well Weight
Poisonhand Gnadgad|holder|07C|G-6||Orcish Beastrider, Orcish Nightraider, Orcish Impaler|067 068 076|||Jujitsu Gi, Jujitsu Sitabaki
Purpleflash Brukdok|quest|1C1|E-9||||The Crimson Trial||Dav. Storage Key
Steelbiter Gudrud|holder|041|K-9/10||Orcish Impaler|03A|||Lizard Piercer, Sentinel's Mantle
Three-eyed Prozpuz|quest|1C3|||||Under Oath||
Tigerbane Bakdak|holder|056|J-7||War Lizard|055|||Warrior's Axe, Tigerhunter, Absorb-VIT, Absorb-AGI
@150|Monastic Cavern|Norvallen|Original areas
Bugaboo|quest|0BC|||||The Circle of Time||
Chillgaze Foddrud|quest|0BF|||||An Understanding Overlord?||
Grimbolt Onkzok|quest|0C3|||||An Understanding Overlord?||
Orcish Hexspinner|own|095|J-7|20-20|||||Quake, Stone III, Stone IV, Stonega II, Stonega III
Orcish Overlord|own|0BA 0BE 0F1|J-7|1260-1440|||||Glorious Sword, Gold Orcmask
Orcish Warlord|own|06F 096|I-8, J-7|20-20|||||Quake, Stone III, Stone IV, Stonega II, Stonega III, Stun
Overlord Bakgodek|holder|0BB 0F2|J-7||Orcish Overlord||||Highlander's Targe, Juggernaut, Damascene Cloth, Damascus Ingot
Rictusgrin Prakpok|quest|0C0|||||An Understanding Overlord?||
Sevenskewer Krugglug|quest|0C4|||||An Understanding Overlord?||
Shatterskull Mippdapp|quest|0C2|||||An Understanding Overlord?||
Siegebreaker Wujroj|quest|0C1|||||An Understanding Overlord?||
@151|Castle Oztroja|Aragoneu|Original areas
Huu Xalmo the Savage|quest|1AC|map 4, H-8||||True Strength||Xalmo Feather
Lii Jixa the Somnolist|own|0B8|map 2, I-8|90-90|||||Ceres' Spica
Mee Deggi the Punisher|holder|058|map 6, H-8||Yagudo Drummer, Yagudo Interrogator|056 057|||Impact Knuckles, Ochimusha Kote
Moo Ouzi the Swiftblade|holder|068|H/I-9|20-20|Yagudo Theologist|065||a|Barbarian's Sword, Demonic Sword
Odontotyrannus|quest|1AD|H-8||||A Boy's Dream||Odontotyrannus
Quu Domi the Gallant|holder|09E|map 5, H-8||Yagudo Herald, Yagudo Oracle|09B 09C|||Sarutobi Kyahan, Strider Sword
Saa Doyi the Fervid|own|013|H-8|60-90|||||T. Tama-hagane
Tzee Xicu the Manifest|holder|1A9|map 4, H-5|2880-2880|Yagudo Avatar||||Astral Signa, Daylight Dagger, Damascene Cloth, Mahogany Log, Malboro Fiber, Petrified Log, Phil. Stone, Phoenix Feather, Plt. Beastcoin, Platinum Ore, Ram Horn, Raxa, Smn. Testimony
Yaa Haqa the Profane|holder|0F2|map 2, I-10||Yagudo Zealot, Yagudo Prior|0EE 0F1|||Earth Doublet, Frost Robe
Yagudo Abbot|own|0E7 0ED 166 16A 16E 176 17A 17E|||||||White Cloak, Auspice, Reraise
Yagudo Avatar|own|1A6|map 4, H-5|1260-1440|||||Oak Staff, Walrus Staff, Air Spirit, Plt. Beastcoin
Yagudo High Priest|own|19F 1A5|map 4, G-5, G-6, H-5, H-6|25-25|||||Cure V, Curaga IV, Raise II, Regen III, Reraise III, Shellra IV, Whm. Testimony
Yagudo Muralist|quest|1AF|J-8||||Picture Perfect||Yagudo Feather, Yagudo Necklace
Yagudo Templar|own|1A4|map 4, H-5|20-20|||||Sam. Testimony
@152|Altar Room|Aragoneu|Original areas
Duu Masa the Onecut|quest|005|G-8||||A Moral Manifest?||
Fee Jugu the Ramfist|quest|006|G-8||||A Moral Manifest?||
Goo Pake the Bloodhound|quest|009|G-8||||A Moral Manifest?||
Kee Taw the Nightingale|quest|008|G-8||||A Moral Manifest?||
Laa Yaku the Austere|quest|004|G-8||||A Moral Manifest?||
Poo Yozo the Babbler|quest|007|G-8||||A Moral Manifest?||
Yagudo Avatar|quest|001 017 030|G-8||||A Moral Manifest?||
@157|Middle Delkfutt's Tower|Qufim|Original areas
Eurytos|holder|024|H-6||Giant Gatekeeper, Giant Guard|025 026|||Maple Shield, Gigas Bracelets, Gigas Necklace, Gigas Socks
Gerwitz's Scythe|quest|155|||||Blade of Evil||
Ogygos|holder|130|F-8||Gigas Wallwatcher|131|||Ogygos's Brc., Mahogany Shield, Gigas Necklace, Gigas Socks
Ophion|holder|0F1|G-8/9||Gigas Kettlemaster|0EF|||Maple Shield, Gigas Necklace, Gigas Socks
Polybotes|holder|05E|F-9||Giant Gatekeeper|05F|||Maple Shield, Gigas Bracelets, Gigas Necklace, Gigas Socks
Rhoikos|holder|10B|I/J-7||Gigas Quarrier|10C|||Maple Shield, Gigas Necklace, Gigas Socks
Rhoitos|holder|081|J-6||Giant Guard|083|||Maple Shield, Gigas Necklace, Gigas Socks
Scythe Victim|quest|156 157|||||Blade of Evil||
@158|Upper Delkfutt's Tower|Qufim|Original areas
Alkyoneus|item|060|H-8||||Moldy Buckler||Alkyoneus's Brc., Mahogany Shield, Gigas Necklace, Gigas Socks
Autarch|own|068|H-7, I-6|30-180|||||Kinship Axe
Enkelados|holder|001 027|F-8, J-8||Gigas Bonecutter|004 02A|||Enkelados's Brc., Mahogany Shield, Gigas Necklace, Gigas Socks
Ixtab|holder|05B 080|F-6||Phasma||||Cheviot Cloth
Mimas|own|023|H-7|15-15|||||Huge Moth Axe, Gigas Necklace, Gigas Socks
Pallas|item|03C|H-8||||Hoary Battle Horn||Pallas's Bracelets, Mahogany Shield, Gigas Necklace, Gigas Socks
Porphyrion|own|02D|H-8|5-10|||||Delkfutt Key
@161|Castle Zvahl Baileys|Valdeaunia|Original areas
Dark Spark|quest|124|F-8||||Borghertz Artifact Hands Quests||
Demon Banneret|quest|127 129|||||Better the Demon You Know||
Demon Secretary|quest|128 12A|||||Better the Demon You Know||
Duke Haborym|own|0FB|map 3, G-7|1260-1440|||||Brb. Scythe, Absorb-DEX
Grand Duke Batym|own|0FF|map 3, G-8|1260-1440|||||Demonslicer
Likho||02A|G-7||||||Likho Talon
Marquis Allocen|own|0F1|map 3, H-7|1260-1440|||||Corsair's Knife
Marquis Amon|own|0F6|map 3, G-7|1260-1440|||||Lion Crossbow, Firaga, Fire III
Marquis Andrealphus|quest|126|||||Better the Demon You Know||
Marquis Naberius|own|0CC|map 3, I-6|60-120|||||Yel. Brass Chain
Marquis Sabnock|holder|0D1|||Doom Demon, Abyssal Demon|0CE 0CF|||Astrolabe
@162|Castle Zvahl Keep|Valdeaunia|Original areas
Baron Vapula|holder|0C3|map 3, I-7||Demon Wizard|0C2|||Aeroga III, Demon Horn, Demon Skull, Thundaga II
Baronet Romwe|holder|0DA|map 3, G-8||Demon Pawn|0D9|||Demon's Axe
Count Bifrons|holder|0C9|map 3, I-9||Demon Knight|0C8|||Goshisho's Scythe
Viscount Morax|holder|0CF|map 3, G-10||Demon Warlock|0CD|||Dark Spirit
@165|Throne Room|Valdeaunia|Original areas
Henchman Moogle|other|02F 030 031 032 033 034 035 036 037 039 03A 03B 03C 03D 03E 03F 040 041 043 044 045 046 047 048 049 04A 04B|||||battlefield||
@166|Ranguemont Pass|Fauregandi|Original areas
Arcus Blades|item|09F|||||Epiphany, Strange Apparatus||
Gloom Eye|holder|034|F-8/9|60-90|Seeker Bats|030|||Wit Pendant
Hyakume|holder|054|J-8|18-18|Hecteyes|||a|Booster Earring
Metallic Slime|quest|09E|||||Blighted Gloom||
Mucoid Mass|own|05D|J-10|90-100|||||Spellcaster's Ecu
Taisaijin|other|040|G/H-9||||Taisai turns into it when left alone||Spelunker's Hat, Refresh, Refresh II
Tros|quest|09D|D-5||||Painful Memory||
@167|Bostaunieux Oubliette|Ronfaure|Original areas
Arioch|holder|0B9|map 2, J-7, K-8||Werebat|0B8|||Arioch Fang
Bloodsucker|own|0E6||60-60|||||Bloodbead Ring, Pigeon's Blood
Bodach|quest|0E7|||||The Walls of Your Mind||
Drexerion the Condemned|own|05A|map 2, H-9/10|3600-4320|||||Flagel. Crossbow, Shadow Mask
Garbage Gel|item|0E8 0E9 0EA|J-7, J-10, F-8||||Unity, 1,800 accolades||Gelatinous Ring, Gelatinous Ring +1, Emeici, Emeici +1, Garbage's Coffer, G. Gel's Mucus
Manes|holder|0DF|map 3, H-8||Gespenst|0DE 0E5|from 18:00 to 6:00||Taffeta Cloth
Phanduron the Condemned|own|05F|map 2, H-9/10|3600-4320|||||Ascalon, Shadow Mask
Sewer Syrup|holder|03B|map 2, I-9||Mousse|03A|||Jelly Ring
Shii|holder|043|map 2, I-8||Garm||from 18:00 to 6:00||Sukesada
@169|Toraimarai Canal|Sarutabaruta|Original areas
Brazen Bones|own|133|map 2, H-9||||||Laran's Pendant
Canal Moocher|holder|08A|H-8||Bouncing Ball|087|||Aptant: Pera
Hinge Oil|own|||16-16|||||Slime Oil
Konjac|holder|0C0|G-6||Mousse|0BD|||Aptant: Durus, Aptant: Aecus
Magic Sludge|quest|04C|||||The Root of the Problem||
Oni Carcass|own|093|E-9|1260-1440|||||Onikiri
@184|Lower Delkfutt's Tower|Qufim|Original areas
Akvan|item|0F6 0F7 0F8|G-9, F-5/6, I-6||||Voidwatch: White stratum abyssite III, Voidstone||Omphalos Bullet, Sceamol Band, Heka's Kalasiris, Akvan's Pennon, Heavy Metal, Crystal Petrifact
Disaster Idol|quest|0F1|H-5||||Promathia Mission 5-3 - Three Paths||
Epialtes|holder|001|G-8||Giant Gatekeeper|002|||Gigas Bracelets, Maple Shield, Gigas Necklace, Gigas Socks
Eurymedon|holder|0EA|F-10||Giant Sentry|0EE|||Maple Shield, Gigas Bracelets, Gigas Socks
Fomorian Spear|quest|0F3 0F4|||||Hyper Active||
Hippolytos|holder|077|E-8||Giant Guard|079|||Gigas Bracelets, Maple Shield, Gigas Socks
Illusory Pot|quest|0F5|J-9||||Chameleon Capers||
Orna|quest|0F2|||||Hyper Active||
Tyrant|own|034|J-8||||||Aramid Fiber
@190|King Ranperre's Tomb|Ronfaure|Original areas
Airi|other|138 139|||||with Vrtra||
Ankou|own|0FD|J-8||||from 20:00 to 4:00||Astaroth Cane
Arcus Blades|quest|140|map 2, E-7||||Epiphany||
Barbastelle|own|109|J-6|50-90|||||Felling Axe
Cemetery Cherry|own|12A|map 3, H-8|3600-4320|||||Living Rod, Divine Log, Petrified Log, Rosewood Log
Corrupted Soffeil|quest|13B|H-8||||San d'Oria Mission 6-2||
Corrupted Ulbrig|quest|13C|H-8||||San d'Oria Mission 6-2||
Corrupted Yorgos|quest|13A|H-8||||San d'Oria Mission 6-2||
Crypt Ghost|holder|0D4|G-8||Tomb Bat|0D3|||Martial Slacks, Rnp. Chest Key
Gwyllgi|holder|0D0|H-7/8||Nachzehrer||||Gosha Sarashi
Hahava|item|13D 13E 13F|||||Voidwatch: Voidwatch||Mextli Harness, Ganesha's Mask, Ganesha's Mala, Hahava's Mail
Iruci|other|136 137|||||with Vrtra||
Pey|other|134 135|||||with Vrtra||
Spook|own||I-10||||from 20:00 to 4:00||Traveler's Mantle
Vrtra|own|133|map 3, K-9|4320-7200|||||Reviler's Helm, Cashmere Wool, Damascene Cloth, Dragon Blood, Dragon Meat, Dragon Scales, Wyrm Horn, Cashmere Thrd.
@191|Dangruf Wadi|Gustaberg|Original areas
Celaeno|item|13F 140 141|H-4, I-12, J-8||||Voidwatch: Indigo stratum abyssite IV, Voidstone||Anhur Robe, Phineus' Gun, Langeleik, Celaeno's Cloth, Silver Mirror, Riftsand, Crystal Petrifact
Chocoboleech|item|13D|J-6, F-9, E-10||||Fresh Blood||Gassan
Geyser Lizard|holder|006|E-7, H-3, F-8, E-10||||||Steam Scale Mail
Teporingo|holder|020|H/I-9|10-10|Hoarder Hare|01F||a|Succubus Grip
@192|Inner Horutoto Ruins|Sarutabaruta|Original areas
Maltha|own|065|F-9, G-10|90-120|||||Trailer's Tunica
Nocuous Weapon|holder|099|map 3, I-9|15-15|Boggart|095 097||a|Disciple Grip
Slendlix Spindlethumb|holder|089|D-11|15-15|Goblin Leecher|087||a|Circe's Hat
@193|Ordelle's Caves|Zulkheim|Original areas
Agar Agar|own|09D|map 2, G/H-8||||||Soarer Earring
Aroma Leech|item|18C|||||||Balm Sachet, Mille. Sachet, Olibanum Sachet, Attar Sachet, Sweet Sachet, Civet Sachet, Musk Sachet, Black Drop, Blue Drop, Clear Drop, Green Drop, Purple Drop, Red Drop, White Drop, Yellow Drop
Bombast|own|184|map 3, G-9|60-90|||||Ardent Earring
Donggu|holder|039|map 2, H-7|15-15|Fly Agaric||||Fidelity Earring
Gerwitz's Axe|quest|187|||||Dark Puppet||Gerwitz's Axe
Gerwitz's Soul|quest|189|||||Dark Puppet||
Gerwitz's Sword|quest|188|||||Dark Puppet||Gerwitz's Sword
Krabimanjaro|item|18E 18F 190|||||Voidwatch: Crimson stratum abyssite II, Voidstone||Carapacho Cuffs, Percept Bow, Crystal Petrifact
Metallic Slime|quest|18D|||||Blighted Gloom||
Morbolger|own|17F|map 3, H-10|60-120|||||Morbolger Vine
Necroplasm|quest|18A|||||Eco-Warrior (San d'Oria)||
Polevik|quest|186|||||Sharpening the Sword||
@194|Outer Horutoto Ruins|Sarutabaruta|Original areas
Ah Puch|holder|03F|map 5, G-7/8|30-30|Ghoul|||a|Spiro Staff
Bomb King|own|0FE 12E 132|map 2, J-6, I-7, G-7|8-8||||s|Bomb Ring
Custom Cardian|quest|16C 16D 16E 16F 170 171 172 173 174 175 176 177 178 179 17A|||||Kupo Mission 6||
Desmodont|holder|01E|G-6|15-15|Stink Bats||||Fidelity Mantle
Doppelganger Dio|own|100 130 134|map 2, J-6, I-7, G-7|8-8||||s|Cruel Scythe
Doppelganger Gog|own|0FF 12F 133|map 2, J-6, I-7, G-7|8-8||||s|Cruel Spear
Jack of Batons|quest|166|||||Windurst Mission 6-1||Jack of Batons
Jack of Coins|quest|168|||||Windurst Mission 6-1||Jack of Coins
Jack of Cups|quest|165|||||Windurst Mission 6-1||Jack of Cups
Jack of Swords|quest|167|||||Windurst Mission 6-1||Jack of Swords
Legalox Heftyhind|own|021|I-7|10-10|||||Hefty Oak Lbr.
Queen of Coins|quest|16A|||||Windurst Mission 8-2||Queen of Coins
Queen of Swords|quest|169 1CB|||||Windurst Mission 8-2||Queen of Swords
Voidwrought|item|17B 17C 17D|||||Voidwatch: Jade stratum abyssite IV, Voidstone||Fazheluo R. Mail, Strendu Ring, Strendu Mantle, Voidwrought Plate, Silver Mirror, Riftsand, Crystal Petrifact
@195|The Eldieme Necropolis|Norvallen|Original areas
Cwn Cyrff|holder|076|map 2, D-5/6||Tomb Wolf|075|||Swan Bilbo
Dog Guardian|quest|149|||||The Requiem||
Gasha|item|153 154 155|map 2, J-6, J-10, L-9||||Voidwatch: White stratum abyssite II, Voidstone||Misuuchi Kappa, Osseus Plate, Silver Mirror, Riftsand
Lich C Magnus|quest|001|||||Blue Ribbon Blues||Lilith's Rod, Bone Chip
Namorodo|quest|150 151 152|||||Girl in the Looking Glass||
Owl Guardian|quest|14A|||||The Requiem||
Skull of Envy|other|007|map 2, A-8|||||s|Envy Spear
Skull of Gluttony|other|002|map 2, J-6|||||s|Gluttony Sword
Skull of Greed|other|003|map 2, K-7|||||s|Greed Scimitar
Skull of Lust|other|005|map 2, K-12|||||s|Lust Dagger
Skull of Pride|other|006|map 3, I-10|||||s|Pride Staff
Skull of Sloth|other|004|map 2, G-10|||||s|Sloth Wand
Skull of Wrath|other|008|map 2, E-6|||||s|Wrath Tabar
Sturm|quest|14B|D-4||||A New Dawn||
Taifun|quest|14C|D-4||||A New Dawn||
Trombe|quest|14D|D-4||||A New Dawn||
Yum Kimil|quest|148|||||The Requiem||
@196|Gusgen Mines|Zulkheim|Original areas
Aroma Fly|item|135|I-8, I-9, F-7, H-8/9||||||Balm Sachet, Musk Sachet, Mille. Sachet, Olibanum Sachet, Civet Sachet, Attar Sachet, Sweet Sachet, Black Drop, White Drop, Clear Drop, Green Drop, Red Drop, Purple Drop, Yellow Drop, Blue Drop
Asphyxiated Amsel|own|00C|map 3, F/G-6||||||Malgust Ring
Blind Moby|quest|006|||||Bastok Mission 3-2||Glocolite
Burned Bergmann|own|00A|map 3, I-6||||||Malflame Ring
Crushed Krause|own|008|map 2, J-9||||||Maldust Ring
Foul Meat|own|0FC 120|map 3, H/I-8, I-9|1440-2160|||||Clay Amulet
Juggler Hecatomb|own|0D8|map 4, H-7|1260-1440|||||Heavy Halberd
Lorbulcrud|item|136 137 138|||||Voidwatch: Indigo stratum abyssite II, Voidstone||Fulcrum Pole, Veisa Collar, Crystal Petrifact
Pudding|quest|132 133|||||Eco-Warrior (Bastok)||
Pulverized Pfeffer|own|009|F-7||||||Malfrost Ring
Smothered Schmidt|own|007|J-7||||||Malflood Ring
Wandering Ghost|quest|131|||||Ghosts of the Past||Miner's Pendant
Wounded Wurfel|own|00B|map 3, H-6||||||Malflash Ring
@197|Crawlers' Nest|Derfland|Original areas
Aqrabuamelu|own|120|map 2, E-7/8|120-130|||||Aptant: Ishis, Aptant: Pera
Awd Goggie|item|007|map 2, E-7||||Rolanberry 864||Crawler Egg, Royal Jelly, Silk Thread
Demonic Tiphia|holder|10E|map 2, G-6/7||Wespe||||Tiphia Sting, Royal Jelly
Dreadbug|quest|129|||||A Boy's Dream||Giant Shell Bug
Drone Crawler|item|003 004|map 2, H-7||||Rolanberry 881||Crawler Egg, Rolanberry 874, Silk Thread
Dynast Beetle|own|0B8|map 3, E-8|90-120|||||Dasra's Ring
Guardian Crawler|item|001 002|J-9||||Rolanberry||Crawler Egg, Rolanberry 881, Silk Thread
Matron Crawler|item|006|F-7||||Rolanberry 874||Crawler Egg, Rolanberry 864, Silk Thread
Mellonia|item|12C 12D 12E|map 2, F-6, F-8, I-7||||Voidwatch: White stratum abyssite II, Voidstone||Oynos Knife, Whetted Molar, Silver Mirror, Riftsand, Crystal Petrifact
Mimic|other|12A|||||failed lockpicking attempt||Nest Coffer Key
Queen Crawler|item|005|map 3, D-7||||Rolanberry 874||Crawler Egg, Rolanberry 864, Silk Thread
@198|Maze of Shakhrami|Kolshushu|Original areas
Argus|own|1C2|map 2, J-8/9, K-8|60-120||||s|Peacock Amulet
Aroma Crawler|item|1E1|F-5, J-6, I-8||||||Balm Sachet, Mille. Sachet, Olibanum Sachet, Attar Sachet, Sweet Sachet, Civet Sachet, Musk Sachet, Black Drop, White Drop, Clear Drop, Green Drop, Red Drop, Purple Drop, Yellow Drop, Blue Drop
Dark Elemental||1E0|||||||Dark Cluster
Gloombound Lurker|own|0F5|map 2, K-7|60-90|||||Penumbral Brass
Ichorous Ire|quest|001|map 2, H-4||||Blast from the Past||Burnite Shell
Leech King|own|1CD|map 2, K-10|60-120||||s|Bloodbead Earring, Carbuncle's Ruby, Fiend Blood
Lesath|own|16D|G/H-9|60-180|||||Esse Earring
Lost Soul|quest|1E2|||||Equipped for All Occasions||
Ogbunabali|item|1E3 1E4 1E5|||||Voidwatch: Jade stratum abyssite II, Voidstone||Pipilaka Belt, Mantodea Harpe, Crystal Petrifact
Trembler Tabitha|holder|036|F-8|15-15|Maze Maker|034|||Grimy Brz. Sheet
Wyrmfly|quest|1DD 1DE 1DF|||||Eco-Warrior (Windurst)||
@200|Garlaige Citadel|Aragoneu|Original areas
Chandelier|quest|075|I-6||||Hitting the Marquisate||Chandelier Coal
Frogamander|own|0B7|map 3, H-8|120-120|||||Selemnus Belt
Guardian Statue|quest|0E3|G-8||||Peace for the Spirit||Nail Puller
Hazmat|holder|068|map 2, I-8||Explosure|063|||Promptitude Solea
Hovering Hotpot|holder|0D4|map 3, J-8|10-10|Fallen Major, Fallen Mage|0D0 0D2|||Sleight Kukri
Mephitas|item|13D 13E 13F|I-6, G-7, H-8||||Unity, 2,100 accolades||Mephitas's Ring +1, Mephitas's Ring, Ternion Dagger +1, Ternion Dagger, Mephitas's Coffer, Mephitas's Claw, Venomous Claw
Old Two-Wings|own|05A|map 2, G-7/8|1260-1440|||||Bat Cape, Fiend Blood
Roly-Poly|item|13A 13B 13C|||||Voidwatch: White stratum abyssite II, Voidstone||Wiglen Gorget, Putrid Cuspid, Silver Mirror, Riftsand, Crystal Petrifact
Serket|own|130|F-7, I-7|1260-1440|||||Serket Ring, Serket Shield, Triple Dagger, Hi-Reraiser, Reraiser, Venomous Claw, Vile Elixir
Skewer Sam|own|05B|map 2, G-7/8|1260-1440|||||Wind Spear, Cockatrice Skin
@204|Fei'Yin|Fauregandi|Original areas
Altedour I Tavnazia|quest|024|H-8||||Pieuje's Decision||Tavnazian Mask, Treasury Gold
Arcus Blades|item|159|||||Epiphany, Strange Apparatus||
Borealis Shadow|item|14B 14F 153|I-7, J-8, F-9||||Unity, 2,400 accolades||Fists of Fury, Fists of Fury +1, Beheader, Beheader +1, Deliverance, Deliverance +1, Borealis's Coffer, Ethereal Incense
Capricious Cassie|own|149|map 2, G-6|90-120|||||Aiming Bracelets, Amity Cape, Cassie Earring
Carousing Celine|item|156 157 158|I-7, J-8, F-9||||Unity, 2,400 accolades||Odnowa Earring, Odnowa Earring +1, Celine's Coffer, Celine's Vine
Dabotz's Ghost|quest|148|F-5||||Scattered into Shadow||
Eastern Shadow|holder|135|G-6/7|960-1920|Specter||||Vali's Bow
Goliath|holder|0F5 0F7 0FB 0FD|map 2, F-6/7||Colossus|0F4 0F6 0F8 0F9 0FA 0FC 0FE|||Granite
Jenglot|own|028|H-8|120-120|||||Aptant: Secan, Aptant: Haelan
Mind Hoarder|holder|03B|H/I-9||Clockwork Pod||||Lleu's Charm
Miser Murphy|quest|031|||||Peace for the Spirit||Antique Coin
Northern Shadow|holder|12E|F-6|960-1800|Specter||||Executioner
Sluagh|own|00B|||||||Ensang. Cloth
Southern Shadow|holder|140|F-7/8|960-1800|Specter||||Master Shield
Western Shadow|holder|127|E/F-7|960-1800|Specter||||Retaliators
@206|Qu'Bia Arena|Fauregandi|Original areas
Anansi|other|0CD 0D7 0E1|||||battlefield||
Beelzebub|other|100 10A 114|||||battlefield||
Death Clan Destroyer|other|023 031 03F|||||battlefield||
Gladiatorial Weapon|other|049 04A 04B 04D 04E 04F 051 052 053|||||battlefield||
Hell Fly|other|101 102 103 104 105 106 107 108 10B 10C 10D 10E 10F 110 111 112 115 116 117 118 119 11A 11B 11C|||||battlefield||
Nephiyl Keepcollapser|other|092 097 09C 1A3 1A8 1AD 1B2 1B7 1BC 1C1 1C6 1CB 1D0 1D5 1DA 1DF 1E4 1E9|||||battlefield||
Nephiyl Moatfiller|other|093 098 09D 1A4 1A9 1AE 1B3 1B8 1BD 1C2 1C7 1CC 1D1 1D6 1DB 1E0 1E5 1EA|||||battlefield||
Nephiyl Pinnacletosser|other|094 099 09E 1A5 1AA 1AF 1B4 1B9 1BE 1C3 1C8 1CD 1D2 1D7 1DC 1E1 1E6 1EB|||||battlefield||
Nephiyl Rampartbreacher|other|091 096 09B 1A2 1A7 1AC 1B1 1B6 1BB 1C0 1C5 1CA 1CF 1D4 1D9 1DE 1E3 1E8|||||battlefield||
Rallbrog of Clan Death|other|01D 01E 01F 02B 02C 02D 039 03A 03B|||||battlefield||
Rojgnoj's Left Hand|other|017 025 033|||||battlefield||
Rojgnoj's Right Hand|other|018 026 034|||||battlefield||
Son of Anansi|other|0CF 0D0 0D1 0D2 0D3 0D4 0D5 0D6 0D9 0DA 0DB 0DC 0DD 0DE 0DF 0E0 0E3 0E4 0E5 0E6 0E7 0E8 0E9 0EA|||||battlefield||
Vangknok of Clan Death|other|01A 01B 01C 028 029 02A 036 037 038|||||battlefield||
Warlord Rojgnoj|other|016 024 032 269|||||battlefield||
Worgbut of Clan Death|other|020 021 022 02E 02F 030 03C 03D 03E|||||battlefield||
Yukvok of Clan Death|other|019 027 035|||||battlefield||
@220|Ship bound for Selbina|Ferries|Original areas
Enagakure|quest|00F|||||I'll Take the Big Box||
Sea Horror|holder|00E|||Sea Monk||||Monsoon Kyahan
@221|Ship bound for Mhaura|Ferries|Original areas
Sea Horror|holder|00E|||Sea Monk||||Monsoon Kyahan
@222|Provenance||Original areas
Asb|other|00F 015 01B 021 027 02D|||||battlefield||
Crystal Fetter|other|002 003 004 006 007 008 00A 00B 00C|||||battlefield||
Pil|other|00E 014 01A 020 026 02C|||||battlefield||
Provenance Watcher|other|001 005 009|||||battlefield||Plenitas Virga, Sanus Ensis, Adamas, Drachenhorn, Hyaline Hat, Tessera Saio, C.Abjuration: Bd., F.Abjuration: Bd., L.Abjuration: Bd., S.Abjuration: Bd., T.Abjuration: Bd.
Rukh|other|010 016 01C 022 028 02E|||||battlefield||
Sarbaz|other|00D 013 019 01F 025 02B|||||battlefield||
Shah|other|011 017 01D 023 029 02F|||||battlefield||
Wazir|other|012 018 01E 024 02A 030|||||battlefield||
@227|Ship bound for Selbina|Ferries|Original areas
Blackbeard||011|||||||Sea Rob. Cudgel
Enagakure|quest|012|||||I'll Take the Big Box||
@228|Ship bound for Mhaura|Ferries|Original areas
Silverhook||011|||||||Seawolf Cudgel
@113|Cape Teriggan|Vollbow|Rise of the Zilart
Axesarion the Wanderer|quest|15E|H-5||||Zilart Mission 5: Headstone Pilgrimage||
Frostmane|holder|138|G-5/6||Greater Manticore|133 134 135 136|||Lockheart
Glazemane|item|176 177 178|I-7, H-8, I-8||||Unity, 2,400 accolades||Kustawi, Kustawi +1, Ushenzi, Ushenzi +1, Glazemane's Coffer, Glazemane's Fang
Killer Jonny|holder|074|H-7|120-120|Velociraptor|066|||Fendoir
Kreutzet|own|15D|I-8|540-720|||in wind weather||Sirocco Kukri
Stolas|quest|168|||||From Saplings Grow||
Tegmine|own|0A8|H-8/9|120-130|||||Aptant: Bellum, Aptant: Durus
Vedrfolnir|item|173 174 175|I-7, H-8, I-8||||Unity, 2,400 accolades||Jugo Kukri, Jugo Kukri +1, Marin Staff, Marin Staff +1, Vedrfolnir's Coffer, Vedrfolnir's Wing
Zmey Gorynych|own|0FB|G-6/7|60-120|||||Aptant: Primus, Aptant: Durus
@114|Eastern Altepa Desert|Kuzotz|Rise of the Zilart
Cactrot Rapido|own|17B||1260-1440|||||Arco de Velocidad, Arete del Sol
Cactrot Veloz|item|1A6 1A7 1A8|G-10, I-5, J-9||||Unity, 1,800 accolades||Arete del Luna, Arete del Luna +1, Mengado, Mengado +1, Veloz's Needle, Veloz's Coffer
Centurio XII-I|own|0D4|G-9/10, H-9/10|1260-1260|||||Intruder Earring
Decurio I-III|quest|16B|||||A Craftsman's Work||
Donnergugi|holder|06C|I-5/6||Sand Beetle|067|||Thunder Coral
Dune Widow|holder|0EC|G-8|60-60|Giant Spider|0EB|||Spider Torque, Spider Web
Nandi|own|137|F-8|60-70|||||Rathe Earring
Sabotender Corrido|own|0BE|H-10|120-120|||||Aptant: Ishis, Aptant: Tachus
Tsuchigumo|quest|16C 16D|H-5/6||||20 in Pirate Years||
@121|The Sanctuary of Zi'Tah|Li'Telor|Rise of the Zilart
Bastet|own|166|E/F-8/9|90-120|||||Bastet Fang
Blest Bones|own|1DD 1DE 1DF|||||from 17:00 to 7:00||
Cath Palug|item|1E3 1E6 1E9|E-9, F-8, G-10||||Voidwatch: Ashen stratum abyssite II, Voidstone||Ruach Crown, Vimukti Mantle, Silver Mirror, Riftsand, Crystal Petrifact
Doomed Pilgrims|quest|007|I-7||||Zilart Mission 5: Headstone Pilgrimage||
Elusive Edwin|own|053|J-9/10||||||Forte Earring
Greenman|quest|1CF|F-6||||The Weight of Your Limits||
Guardian Treant|quest|006|L-10||||Forge Your Destiny||
Holey Horror|own|1E0 1E1 1E2|||||from 17:00 to 7:00||
Huwasi|own|07E|F-9, H-8, H-11|120-120|||||Imperial Topaz
Isonade|quest|1C5|||||The Sacred Katana||
Keeper of Halidom|holder|092|J-7|60-60|Goobbue Gardener|091|||Daihannya
Keeper of Heiligtum|item|1EC 1ED 1EE|J-11, K-9, J-10||||Unity, 1,800 accolades||Kunimune, Kunimune +1, Zoar Subligar, Zoar Subligar +1, Heiligtum's Coffer, Heiligtum's Moss
Noble Mold|other|1BE|E-11||||Myxomycete turns into it when left alone||Rain Hat
Ruebezahl|item|1D9|G-8||||Elite Training: Chapter 5||
Skeleton Scuffler|own|1DA 1DB 1DC|F-8||||from 17:00 to 7:00||
@122|Ro'Maeve|Li'Telor|Rise of the Zilart
Douma Weapon|item|0DB 0E2 0E9|I-10, G-11, C-9||||Unity, 2,100 accolades||Shomonjijoe, Shomonjijoe +1, Rigorous Grip, Rigorous Grip +1, Douma's Coffer, Douma's Shard, Beitetsu
Eldhrimnir|quest|0C6|||||Orastery Woes||
Fired Urn|own|0CF 0D0 0D1|K/L-9||||||
Lode Golem|own|0CC 0CD 0CE|||||||
Martinet|own|053|C-9|120-120|||||Aptant: Aecus, Aptant: Pera
Mimic King|item|0D2 0D5 0D8|E-7, I-9, K-7||||Voidwatch: Ashen stratum abyssite II, Voidstone||Salubrious Grip, Affronter Cuisses, Silver Mirror, Riftsand, Crystal Petrifact
Mokkurkalfi|quest|001 002|||||Bastok Mission 7-1: The Final Image||
Nargun|own|0AF|D-5||||||Aptant: Arkhe, Aptant: Pera
Nightmare Vase|holder|036 040|F-8||Magic Flagon|023 02C 035 03F|||Shinogi, Phil. Stone
Rogue Receptacle|holder|097|N-9||Magic Flagon|094|||Lyricist's Gonnelle
Shikigami Weapon|own|0C7|F-8, J-9|1260-1260|||||Yinyang Robe
Steely Weapon|own|0C9 0CA 0CB|||||||
@123|Yuhtunga Jungle|Elshimo Lowlands|Rise of the Zilart
Bayawak|own|16C|J-7|90-120|||in fire weather||Slick Dart
Carthi|quest|007|L-6||||Zilart Mission 5: Headstone Pilgrimage||
Holy Moly|item|1D9 1DC 1DF|F-11, G-6, J-7||||Voidwatch: Ashen stratum abyssite, Voidstone||Balladeer's Cape, Valseur's Ring, Silver Mirror, Crystal Petrifact
Koropokkur|own|025|F/G-7|60-90|||||Aega's Doublet
Meww the Turtlerider|own|101|F/G-11|1260-1260|||||Oliphant
Mischievous Micholas|holder|07D|G-9|60-60|Young Opo-opo|07C|||Kidney Dagger
Nasus|quest|1D3 1D4 1D5 1D6 1D7|||||Tuning Out||
Pyuu the Spatemaker|own|110|I-5, J-5, E-8, H-9|90-120|||||Sahagin Gold
Rose Garden|other|14D|I-7||||Overgrown Rose turns into it when left alone||Vilma's Ring
Sybaritic Samantha|item|1E8 1E9 1EA|F-11, F-10, I-6||||Unity, 1,500 accolades||Unmoving Collar, Unmoving Collar +1, Metamorph Ring, Metamor. Ring +1, Saman. Coffer, Samantha's Vine
Tipha|quest|006|L-6||||Zilart Mission 5: Headstone Pilgrimage||
Voluptuous Vilma|other|14E|I-7||||Rose Garden turns into it when left alone||Vilma's Ring
@124|Yhoator Jungle|Elshimo Uplands|Rise of the Zilart
Acolnahuacatl|own|0DD|F/G-10|120-120|||||Echo Cape
Bisque-heeled Sunberry|own|154|J-11|60-120|||||Rancor Handle
Bright-handed Kunberry|own|196|I-9|1260-1260|||||Resentment Cape
Edacious Opo-opo|item|1C3|K-10||||Pamamas, Wild Pamamas||Nanban Kariginu
Hoar-knuckled Rimberry|holder|112|H-10||Tonberry Creeper, Tonberry Shadower|10D 111|||Sarabande Earring
Kappa Akuso|quest|1A8|||||True Will||
Kappa Biwa|quest|1AA|||||True Will||
Kappa Bonze|quest|1A9|||||True Will||
Powderer Penny|own|080|H-8/9|90-120|||||Chary Earring
Woodland Mender|item|1E5 1E6 1E7|G-10, H-7, I-10||||Unity, 1,800 accolades||Pouwhenua, Pouwhenua +1, Rosette Jaseran, Ros. Jaseran +1, Mender's Coffer, Mender's Log
Woodland Sage|own|064|I-7|1260-1440|||||Sunlight Pole, Ebony Log, Mahogany Log, Petrified Log, Rosewood Log
@125|Western Altepa Desert|Kuzotz|Rise of the Zilart
Cactuar Cantautor|holder|158|F/G-11|60-60|Cactuar|157|||Kung Fu Shoes, Cactuar Needle, Cactus Arm, Cactus Stems
Calchas|holder|14B|F-9||Tulwar Scorpion|149|||Fuchingiri
Celphie|holder|0ED|I-7||Desert Dhalmel|0EC|||Dhalmel Whistle
Dahu|own|06B|F/I/L-6, D-10|60-60|||in earth weather||Dahu Hair
Eastern Sphinx|quest|1B6|||||Bastok Mission 6-1 - Return of the Talekeeper||
King Uropygid|item|1CC 1CD 1CE|F-10, F-8, J-6||||Unity, 2,100 accolades||Stinger Helm, Stinger Helm +1, Uropygid's Coffer, Uropygid's Needle, Sti. Bul. Pouch
King Vinegarroon|own|167|G-11|1260-1440|||in earth weather||Ace's Helm, Heavy Shell, Venomous Claw
Maharaja|quest|1B8|||||Inheritance||
Picolaton|holder|1A6|E/F/G-8||Phorusrhacos|19E 1A5 1AF|||Thrk. Breastplate
Sabotender Campeador|item|1BA 1C0 1C6|G-10, H-5, L-6||||Voidwatch: Ashen stratum abyssite, Voidstone||Psychist Shield, Savateur's Gaiters, Silver Mirror
Sabotender Enamorado|quest|1B5|||||Sand'Oria Mission 6-1 - Leaute's Last Wishes||
Western Sphinx|quest|1B7|||||Bastok Mission 6-1 - Return of the Talekeeper||
@128|Valley of Sorrows|Vollbow|Rise of the Zilart
Adamantoise|item|021|H-8||||Blue Pondweed||Heavy Cuirass, Sipar, Red Pondweed, Adaman Ore, Adamantoise Egg, Adamantoise Shell
Aspidochelone|item|022|H-8||||Red Pondweed||Heavy Cuirass, Sipar, A.Abjuration: Bd., D.Abjuration: Ft., M.Abjuration: Ft., W.Abjuration: Bd., Adaman Ingot, Adaman Ore, Adamantoise Egg, Adamantoise Shell
Tolba|item|024 025 026|G-8, F-9, G-9||||Unity, 3,100 accolades||Forfend, Forfend +1, Malison, Malison +1, Obviation Cuirass, Obviat. Cuirass +1, Tolba's Coffer, Tolba's Shell, Blue Pondweed
@130|Ru'Aun Gardens|Tu'Lia|Rise of the Zilart
Aello|item|121 125 129|G-5, I-11, J-6||||Voidwatch: Ashen stratum abyssite III, Voidstone||Ephemeron, Swiftwing, Strophadic Earring, Whirlwind Dirs, Hvy. Metal Pouch, Crystal Petrifact
Byakko|item|11E|E-5||||Gem of the West, Autumnstone||Byakko's Axe, Byakko's Haidate, Zephyr, A.Abjuration: Hd., D.Abjuration: Lg., E.Abjuration: Ft., N.Abjuration: Hn., Beetle Blood, Behemoth Hide, Damascus Ingot, Divine Log, Malboro Fiber, Oxblood, Seal of Byakko
Despot|holder|102|H-9/10||Groundskeeper||||Scarecrow Scythe, Obl. Abjuration, Gem of the West
Genbu|item|11C|J-4/5||||Gem of the North, Winterstone||Arctic Wind, Genbu's Kabuto, Genbu's Shield, A.Abjuration: Hn., A.Abjuration: Hd., M.Abjuration: Hn., Seal of Genbu, W.Abjuration: Ft., Adamantoise Shell, Adaman Ingot, Beetle Blood, Divine Log, Oxblood, Venomous Claw
Seiryu|item|11D|L-8||||Gem of the East, Springstone||East Wind, Seiryu's Kote, Seiryu's Sword, A.Abjuration: Lg., D.Abjuration: Hd., M.Abjuration: Hd., W.Abjuration: Hn., Angel Skin, Beetle Blood, Damascene Cloth, Divine Log, Dragon Blood, Dragon Heart, Dragon Meat, Dragon Talon, Oxblood, Seal of Seiryu
Suzaku|item|11F|E-9||||Gem of the South, Summerstone||Antarctic Wind, Suzaku's Scythe, Suzaku's Sune-Ate, A.Abjuration: Lg., D.Abjuration: Hn., E.Abjuration: Hd., N.Abjuration: Ft., Beetle Blood, Damascene Cloth, Ocl. Ingot, Seal of Suzaku, Shining Cloth, Siren's Hair, Venomous Claw
@134|Dynamis - Beaucedine|Dynamis|Rise of the Zilart
Angra Mainyu|item|001|J-5||||Leering Bijou||Fiendish Tome (21)
Arch Angra Mainyu|item|012|J-5||||Fiendish Tome: Chapter 21, Fiendish Tome: Chapter 22, Fiendish Tome: Chapter 23, Fiendish Tome: Chapter 24, Fiendish Tome: Chapter 25||Avesta Bangles, Chtonic Staff, Oneiros Cluster
Ascetox Ratgums|holder|13D|||Vanguard Shaman||||Leering Bijou
Be'Zhe Keeprazer|holder|079|||Vanguard Undertaker||||Leering Bijou
Bhuu Wjato the Firepool|holder|0DC|||Vanguard Prelate||||Leering Bijou
Bordox Kittyback|holder|14A|||Vanguard Welldigger||||Leering Bijou
Brewnix Bittypupils|holder|133|||Vanguard Alchemist||||Leering Bijou
Caa Xaza the Madpiercer|holder|0E0|||Vanguard Visionary||||Leering Bijou
Cavanneche|item|011|F-7||||Odious Mirror||Khthonios Helm, Fiendish Tome (25)
Cobraclaw Buchzvotch|holder|08A|||Vanguard Grappler||||Leering Bijou
Dagourmarche|item|00A|G-10||||Traitor's Fortune Parchment||Atst. of Bravery, Atst. of Fortitude, Atst. of Virtue
De'Bho Pyrohand|holder|04C|||Vanguard Thaumaturge||||Leering Bijou
Deathcaller Bidfbid|holder|099|||Vanguard Dollmaster||||Leering Bijou
Drakefeast Wubmfub|holder|0C1|||Vanguard Impaler||||Leering Bijou
Draklix Scalecrust|holder|155|||Vanguard Dragontamer||||Leering Bijou
Droprix Granitepalms|holder|12B|||Vanguard Pitfighter||||Leering Bijou
Elvaanlopper Grokdok|holder|0AF|||Vanguard Gutslasher||||Leering Bijou
Fire Pukis|other|002|J-5||||with Angra Mainyu||
Foo Peku the Bloodcloak|holder|0CC|||Vanguard Skirmisher||||Leering Bijou
Ga'Fho Venomtouch|holder|037|||Vanguard Constable||||Leering Bijou
Galkarider Retzpratz|holder|095|||Vanguard Predator||||Leering Bijou
Gibberox Pimplebeak|holder|141|||Vanguard Enchanter||||Leering Bijou
Go'Tyo Magenapper|holder|052|||Vanguard Drakekeeper||||Leering Bijou
Goublefaupe|item|006|I-7||||Despot's Fortune Parchment||Atst. of Force, Atst. of Glory, Atst. of Right., Atst. of Invuln.
Gu'Khu Dukesniper|holder|069|||Vanguard Mason||||Leering Bijou
Gu'Nha Wallstormer|holder|01A|||Vanguard Vindicator||||Leering Bijou
Guu Waji the Preacher|holder|0EF|||Vanguard Exemplar||||Leering Bijou
Heavymail Djidzbad|holder|0A8|J-7||Vanguard Trooper||||Leering Bijou
Hee Mida the Meticulous|holder|104|||Vanguard Salvager||||Leering Bijou
Hitaume|item|010|G-8||||Odious Tree Root||Khthonios Gloves, Fiendish Tome (24)
Humegutter Adzjbadj|holder|084|||Vanguard Footsoldier||||Leering Bijou
Jeunoraider Gepkzip|holder|088|||Vanguard Backstabber||||Leering Bijou
Ji'Fhu Infiltrator|holder|02E|||Vanguard Purloiner||||Leering Bijou
Ji'Khu Towercleaver|holder|06E|||Vanguard Hatamoto||||Leering Bijou
Knii Hoqo the Bisector|holder|108|||Vanguard Persecutor||||Leering Bijou
Koo Saxu the Everfast|holder|0D7|||Vanguard Priest||||Leering Bijou
Kuu Xuka the Nimble|holder|0F5|||Vanguard Assassin||||Leering Bijou
Lockbuster Zapdjipp|holder|0A3|J-8||Vanguard Pillager||||Leering Bijou
Maa Zaua the Wyrmkeeper|holder|0E3|||Vanguard Partisan||||Leering Bijou
Mi'Rhe Whisperblade|holder|073|||Vanguard Kusa||||Leering Bijou
Mildaunegeux|item|008|H-11||||Villain's Fortune Parchment||Atst. of Might, Atst. of Accuracy, Atst. of Legerity
Mithraslaver Debhabob|holder|0B9|||Vanguard Hawker||||Leering Bijou
Moltenox Stubthumbs|holder|126|||Vanguard Smithy||||Leering Bijou
Morblox Chubbychin|holder|16E|||Vanguard Necromancer||||Leering Bijou
Mu'Gha Legionkiller|holder|05D|||Vanguard Defender||||Leering Bijou
Na'Hya Floodmaker|holder|022|||Vanguard Protector||||Leering Bijou
Nee Huxa the Judgmental|holder|0F3|||Vanguard Inciter||||Leering Bijou
Nu'Bhi Spiraleye|holder|047|||Vanguard Minstrel||||Leering Bijou
Petro Pukis|other|005|J-5||||with Angra Mainyu||
Pignonpausard|item|00F|H-7||||Odious Bell||Khthonios Mask, Fiendish Tome (23)
Poison Pukis|other|003|J-5||||with Angra Mainyu||
Puu Timu the Phantasmal|holder|10B|||Vanguard Oracle||||Leering Bijou
Quiebitiel|item|007|G-11||||Sadist's Fortune Parchment||Atst. of Celerity, Atst. of Sacrifice, Atst. of Harmony
Routsix Rubbertendon|holder|167|||Vanguard Pathfinder||||Leering Bijou
Ruffbix Jumbolobes|holder|14F|||Vanguard Armorer||||Leering Bijou
Ryy Qihi the Idolrobber|holder|0E9|||Vanguard Liberator||||Leering Bijou
Shisox Widebrow|holder|17F|||Vanguard Ronin||||Leering Bijou
Skinmask Ugghfogg|holder|0B2|I-7||Vanguard Neckchopper||||Leering Bijou
Slinkix Trufflesniff|holder|17A|||Vanguard Ambusher||||Leering Bijou
So'Gho Adderhandler|holder|063|||Vanguard Beasttender||||Leering Bijou
So'Zho Metalbender|holder|058|||Vanguard Militant||||Leering Bijou
Soo Jopo the Fiendking|holder|0F8|||Vanguard Ogresoother||||Leering Bijou
Spinalsucker Galflmall|holder|09D|||Vanguard Vexer||||Leering Bijou
Swypestix Tigershins|holder|145|||Vanguard Hitman||||Leering Bijou
Ta'Hyu Gallanthunter|holder|041|||Vanguard Vigilante||||Leering Bijou
Taquede|item|00D|G-9||||Odious Talisman||Ryuga Sune-Ate, Fiendish Tome (22)
Taruroaster Biggsjig|holder|0B6|||Vanguard Mesmerizer||||Leering Bijou
Tocktix Thinlids|holder|15B|||Vanguard Tinkerer||||Leering Bijou
Ultrasonic Zeknajak|holder|0BE|||Vanguard Bugler||||Leering Bijou
Velosareon|item|009|J-8||||Deluder's Fortune Parchment||Atst. of Transcen., Atst. of Vigor, Atst. of Decisiv.
Whistrix Toadthroat|holder|174|||Vanguard Maestro||||Leering Bijou
Wind Pukis|other|004|J-5||||with Angra Mainyu||
Wraithdancer Gidbnod|holder|08F|||Vanguard Amputator||||Leering Bijou
Xaa Chau the Roctalon|holder|0D1|||Vanguard Sentinel||||Leering Bijou
Xhoo Fuza the Sublime|holder|0FF|||Vanguard Chanter||||Leering Bijou
@135|Dynamis - Xarcabard|Dynamis|Rise of the Zilart
Animated Claymore|item|01A|H-8||||Intricate Goad||Intricate Fragment
Animated Dagger|item|018|H-8||||Ornate Goad||Ornate Fragment
Animated Great Axe|item|01C|G-9||||Seraphic Goad||Seraphic Fragment
Animated Gun|item|024|E-8||||Ethereal Goad||Ethereal Fragment
Animated Hammer|item|021|H-8||||Heavenly Goad||Heavenly Frag.
Animated Horn|item|025|H/I-8||||Mysterial Goad||Mysterial Frag.
Animated Knuckles|item|017|H-8||||Mystic Goad||Mystic Fragment
Animated Kunai|item|01F|G-9||||Demoniac Goad||Demoniac Frag.
Animated Longbow|item|023|E-7||||Snarled Goad||Snarled Fragment
Animated Longsword|item|019|G-8||||Holy Goad||Holy Fragment
Animated Scythe|item|01E|G-8/9||||Tenebrous Goad||Tenebrous Frag.
Animated Shield|item|026|H-9||||Supernal Goad||Supernal Fragment
Animated Spear|item|01D|G-8/9||||Stellar Goad||Stellar Fragment
Animated Staff|item|022|H-8||||Celestial Goad||Celestial Frag.
Animated Tabar|item|01B|G-9||||Runaeic Goad||Runaeic Fragment
Animated Tachi|item|020|G-9||||Divine Goad||Divine Fragment
Arch Dynamis Lord|item|00F 010 011 012 013 014 015 016|E-8||||Fiendish Tome: Chapter 26, Fiendish Tome: Chapter 27, Fiendish Tome: Chapter 28, Fiendish Tome: Chapter 29, Fiendish Tome: Chapter 30||Sagasinger, Archon Cape, Archon Ring, Talekeeper
Baron Avnas|item|00C|I-5||||Vial of Odious Blood||Demonry Ring, Fiendish Tome (29)
Count Haagenti|item|00D|F-7||||Odious Pen||Demonry Stone, Fiendish Tome (30)
Count Raum|holder|08B|H-8||||||Shrouded Bijou
Count Vine|holder|108|G-8||||||Shrouded Bijou
Count Zaebos|holder|0C9|G-8/9||||||Shrouded Bijou
Duke Berith|holder|0B1|G/H-8||||||Shrouded Bijou
Duke Gomory|holder|080|H-8||||||Shrouded Bijou
Duke Haures|item|009|J-7||||Odious Skull||Demonry Sash, Fiendish Tome (27)
Duke Scox|holder|0F1|G-8/9||||||Shrouded Bijou
Dynamis Lord|item|001 002 003 004 005 006|E-8||||Shrouded Bijou||Shadow Ring, Shadow Mantle, Fiendish Tome (26)
Effigy Prototype|own|164|||||||
Icon Prototype|own|165|||||||
King Zagan|holder|0FE|G-8||||||Shrouded Bijou
Marquis Andras|holder|0D6|G-9||||||Shrouded Bijou
Marquis Caim|item|00A|J-6||||Odious Horn||Demonry Core, Fiendish Tome (28)
Marquis Cimeries|holder|0EF|G-10||||||Shrouded Bijou
Marquis Decarabia|holder|02F|H-8||||||Shrouded Bijou
Marquis Gamygyn|holder|113|G-8||||||Shrouded Bijou
Marquis Nebiros|holder|131|F-8||||||Shrouded Bijou
Marquis Orias|holder|0A7|H-8||||||Shrouded Bijou
Marquis Sabnak|holder|0B8|G/H-8||||||Shrouded Bijou
Prince Seere|holder|09C|H-8||||||Shrouded Bijou
Prototype Eye|own|167|I-7||||||
Statue Prototype|own|166|||||||
Tombstone Prototype|own|163|||||||
@153|The Boyahda Tree|Li'Telor|Rise of the Zilart
Agas|quest|1B1|map 2, H-8||||Searching for the Right Words||Ahriman Lens, Ahriman Tears
Ancient Goobbue|own|182|map 3, G-9|1260-1440|||||Daihannya, Grt. Boyahda Moss
Aquarius|holder|060|H-10||Robber Crab|05B 05F 064|||Fransisca
Ayapec|item|1BC 1BD 1BE|D-6, I-10, H-6||||Unity, 2,100 accolades||Hike Khat, Hike Khat +1, Perun, Perun +1, Ayapec's Coffer, Ayapec's Shell
Beet Leafhopper|quest|1B2|J-8||||Shoot First, Ask Questions Later||Insect Wing
Ellyllon|holder|023|H-11||Death Cap|022|||Mushroom Helm, King Truffle, Reishi Mushroom
Hidhaegg|item|1BF 1C0 1C1|||||Unity, 3,100 accolades||Combuster, Combuster +1, Loess Barbuta, Loess Barbuta +1, Nullis, Nullis +1, Hidhaegg's Coffer, Hidhaegg's Scale, Dragon Scales
Leshonki|holder|18C|map 4, G-9||Boyahda Sapling|184 186 188 18D 190|||Leshonki Bulb
Modron|item|1B3 1B6 1B9|||||Voidwatch: Ashen stratum abyssite II, Voidstone||Evergreen Earring, Strobilus, Silver Mirror, Riftsand, Crystal Petrifact
Unut|holder|07D|E-5||Moss Eater|07B 08B 095 09C|||Luna Subligar
Voluptuous Vivian|holder|1AB|map 4, G-5, H-6||Demonic Rose|1AA|||Black Ribbon, Vivian Ring
@154|Dragon's Aery|Li'Telor|Rise of the Zilart
Fafnir|item|012|J-7||||Honey Wine||Aegishjalmr, Andvaranauts, Balmung, Hrotti, Ridill, A.Abjuration: Ft., A.Abjuration: Hn., E.Abjuration: Hn., N.Abjuration: Hd., Dragon Blood, Dragon Heart, Dragon Meat, Dragon Scales, Dragon Talon, Sweet Tea, Wyrm Beard
Nidhogg|item|013|J-7||||Sweet Tea||A.Abjuration: Bd., E.Abjuration: Bd., M.Abjuration: Bd., N.Abjuration: Lg., Dragon Blood, Dragon Heart, Dragon Meat, Dragon Scales, Dragon Talon, Wyrm Beard
@159|Temple of Uggalepih|Elshimo Uplands|Rise of the Zilart
Azure-toothed Clawberry|item|164 16B 172|||||Unity, 2,100 accolades||Asteria Mitts, Asteria Mitts +1, Lamassu Mitts, Lamassu Mitts +1, Clawberry's Coffer, Clawberry's Coat
Beryl-footed Molberry|item|149|map 2, I-7/8||||Tonberry Rattle||Hototogisu
Bonze Marberry|own|006|map 3, J-9|5-5|||||Cursed Key
Cleuvarion M Resoaix|quest|147|||||Knight Stalker||
Crimson-toothed Pawberry|item|14D|map 4, H-6||||Uggalepih Offering||Carbuncle Mitts, Light Spirit
Death from Above|item|14A|F-10||||Bee Larvae||Hornetneedle, Royal Jelly
Flauros|holder|101|K-6||Torama|105|||Flauros Whisker, H.Q. Coeurl Hide
Habetrot|item|14B|map 2, I-6||||La Theine Cabbage||Twincoon
Manipulator|own|0AB|map 2, I-10, J-10|120-120|||||Hard Shield, Doll Shard
Neith|item|152 158 15E|||||Voidwatch: Ashen stratum abyssite, Voidstone||Prolix Ring, Calcitrant Stole, Silver Mirror
Nio-A|quest|00F|||||San d'Oria Mission 8-2: Lightbringer||
Nio-Hum|quest|010|||||San d'Oria Mission 8-2: Lightbringer||
Rompaulion S Citalle|quest|148|||||Knight Stalker||
Sacrificial Goblet|item|150|map 3, I-8||||Uggalepih Whistle||Charging Shield
Sozu Rogberry|item|10F|map 3, G-8||||Flickering Lantern||Thief's Knife
Sozu Sarberry|holder|04A|F-8||Tonberry Cutter|047|||Hocho, Fuma Shuriken, Manji Shuriken, Hojo: Ni, Kurayami: Ni, Tonko: Ni
Sozu Terberry|holder|083|map 2, G-8||Tonberry Harrier|080|||Light Spirit
Tonberry Kinq|holder|0C5|map 2, E-7||Tonberry Dismayer|0C3|||Light Spirit, Water Spirit
Trompe L'Oeil|quest|007|G-8||||A Question of Taste||Mythril Ore, Golem Shard
Yallery Brown|quest|151|G-9||||Axe the Competition||
@160|Den of Rancor|Elshimo Uplands|Rise of the Zilart
Azrael|item|1AF 1B0 1B1|H-5, G-10, G-9||||Unity, 2,400 accolades||Aizkora, Aizkora +1, Alhazen Hat, Alhazen Hat +1, Azrael's Coffer, Azrael's Eye
Bistre-hearted Malberry|holder|10D|E-9/10, F-9/10||Tonberry Beleaguerer|0F4|||Skirnir's Wand, Flood, Water III, Water IV, Waterga II, Waterga III
Carmine-tailed Janberry|holder|053|map 2, G-8, H-9||Tonberry Imprecator|056 05F|||Asklepios, Water Spirit
Celeste-eyed Tozberry|holder|030|J-7/8||Tonberry Trailer|02E 031|||Kitsutsuki, Dried Mugwort
Friar Rush|holder|040|D/E-5||Bifrons||||Bomb Core, Bomb Arm, Bomb Ash
Hakutaku|item|1AD|map 3, H-8||||Hakutaku Eye Cluster||Optical Hat, Hi-Reraiser, Vile Elixir, Vile Elixir +1
Mokumokuren|quest|1AE|I-13||||Souls in Shadow||
Ogama|holder|18E|map 3, F-9||Doom Toad|18D 193|||Amanojaku
Rancor Torch|quest|006|||||Everyone's Grudging||
Sozu Bliberry|holder|021|I-6||Tonberry Imprecator||||Tonberry Board
Tawny-fingered Mugberry|holder|0DE|I-9||Tonberry Slasher|0D3|||Ugg. Necklace, Dried Mugwort
Tonberry Decapitator|own|19D 1AA|F-6, G-7, G-8|24-24|||||Fudo, Nin. Testimony, Hojo: Ni, Tonko: Ni
Tonberry Pontifex|own|1AB|map 5, H-8|1260-1440|||||Blm. Testimony, Dried Mugwort
Tonberry Tracker|own|1A9 1AC|map 5, G-8|24-24|||||Thief's Kote, Thf. Testimony
@163|Sacrificial Chamber|Elshimo Uplands|Rise of the Zilart
Cyaneous-toed Yallberry|other|012 019 020 04E 055 05C 063 06A 071 078 07F 086 08D 094 09B 0A2 0A9 0B0|||||battlefield||
Grav'iton|other|001 006 00B 121|||||battlefield||
Hyohh the Conchblower|other|027 02D 033 0B7 0BD 0C3 0C9 0CF 0D5 0DB 0E1 0E7 0ED 0F3 0F9 0FF 105 10B|||||battlefield||
Molyb'iton|other|002 007 00C|||||battlefield||
Pevv the Riverleaper|other|028 02E 034 0B8 0BE 0C4 0CA 0D0 0D6 0DC 0E2 0E8 0EE 0F4 0FA 100 106 10C|||||battlefield||
Qull the Fallstopper|other|025 02B 031 0B5 0BB 0C1 0C7 0CD 0D3 0D9 0DF 0E5 0EB 0F1 0F7 0FD 103 109|||||battlefield||
Rauu the Whaleswooner|other|026 02C 032 0B6 0BC 0C2 0C8 0CE 0D4 0DA 0E0 0E6 0EC 0F2 0F8 0FE 104 10A|||||battlefield||
Sable-tongued Gonberry|other|010 017 01E 04C 053 05A 061 068 06F 076 07D 084 08B 092 099 0A0 0A7 0AE|||||battlefield||
Tungs'iton|other|003 008 00D|||||battlefield||
Virid-faced Shanberry|other|011 018 01F 04D 054 05B 062 069 070 077 07E 085 08C 093 09A 0A1 0A8 0AF|||||battlefield||
@168|Chamber of Oracles|Kuzotz|Rise of the Zilart
Centurio V-III|other|001 004 007|||||battlefield||
Centurio XI-I|other|019 01E 023 064 069 06E 073 078 07D 082 087 08C 091 096 09B 0A0 0A5 0AA|||||battlefield||
Goblin Enforcer|other|04B 051 057 102|||||battlefield||
Goblin Intimidator|other|04A 050 056 101|||||battlefield||
Goblin Repossessor|other|049 04F 055 100|||||battlefield||
Hoplomachus XI-XXVI|other|018 01D 022 063 068 06D 072 077 07C 081 086 08B 090 095 09A 09F 0A4 0A9|||||battlefield||
Nanaa Mihgo|other|046 04C 052 0FF|||||battlefield||
Princeps V-XI|other|003 006 009|||||battlefield||
Purson|other|040 042 044|||||battlefield||
Retiarius XI-XIX|other|017 01C 021 062 067 06C 071 076 07B 080 085 08A 08F 094 099 09E 0A3 0A8|||||battlefield||
Sabotender Amante|other|026 027 02A 02B 02E 02F|||||battlefield||
Sabotender Campeon|other|025 029 02D|||||battlefield||
Secutor XI-XXXII|other|016 01B 020 061 066 06B 070 075 07A 07F 084 089 08E 093 098 09D 0A2 0A7|||||battlefield||
Triarius V-VIII|other|002 005 008|||||battlefield||
@170|Full Moon Fountain|Sarutabaruta|Rise of the Zilart
Ace of Cups|quest|004 00A 010 0CB|||||Windurst Mission 9-2||Ace of Cups
Yali|other|009 00F 015|||||battlefield||
@173|Korroloka Tunnel|Gustaberg|Rise of the Zilart
Cargo Crab Colin|holder|09C|map 4, H-7/8||Clipper|0B2 0B4|||Nadrs
Dame Blanche|holder|131|map 5, G-9, I-10||Bogy|130|||Sarcenet Cloth
Falcatus Aranei|holder|0CF|map 3, J-7||Huge Spider|0CE 0D3|||Webcutter, Spider Web
Jammer Leech|quest|0AE 0AF 0B0|G-9||||Personal Hygiene||Carbuncle's Ruby, Beastman Blood
Korroloka Leech|quest|16B 16C 16D|||||Ayame and Kaede||
Metallic Slime|quest|16F|||||Blighted Gloom||
Morion Worm|item|16E|J-8, J-9, F-9, F-10||||Iron Ore||Morion Tathlum, Darksteel Ore, Iron Ore
Thoon|own|15B|E-8, F-9|60-60|||||Impetus Earring
@174|Kuftal Tunnel|Vollbow|Rise of the Zilart
Amemet|holder|060|map 2, I-9, J-10||Sand Lizard|052 05F|||Amemet Skin
Arachne|holder|129|map 4, F/G-9||Recluse Spider|124 128 12C|||Arachne Web
Bloodthirster Madkix|holder|0EF|map 2, M-8/9||Goblin Mercenary|0EE|||Acha d'Armas
Cancer|item|137|H-7||||Quus||Arondight
Dervo's Ghost|quest|007|||||Bastok Mission 8-2: Enter the Talekeeper||
Gizerl's Ghost|quest|008|||||Bastok Mission 8-2: Enter the Talekeeper||
Gordov's Ghost|quest|006|||||Bastok Mission 8-2: Enter the Talekeeper||
Guivre|own|13A|map 2, I-9/10|1260-1440|||||Guivre's Skull, Wyvern Skin, Wyvern Wing
Kettenkaefer|quest|13B|||||The Potential Within||
Pelican|holder|0B5|map 3, G-9||Greater Cockatrice|0B4|||Astral Aspis
Phantom Worm|item|139|map 4, I-6/7, H-6/7||||Darksteel Ore||Phtm. Tathlum, Adaman Ore, Darksteel Ore, Iron Ore
Sabotender Mariachi|holder|03C|map 2, E-9/10||Sabotender Sediendo|03B 042|||Bano del Sol
Specter Worm|item|148 149 14A|F-9, H-5, J-11||||Unity, 2,100 accolades||Ghastly Tathlum +1, Ghastly Tathlum, Kladenets +1, Kladenets, Specter's Coffer, Specter's Ore
Tangaroa|item|13C 140 144|||||Voidwatch: Ashen stratum abyssite, Voidstone||Paguroidea Ring, Mollusca Mantle, Riftsand, Silver Mirror
Yowie|holder|11C|map 4, H-8||Deinonychus|119 11B|||Yowie Skin
@176|Sea Serpent Grotto|Elshimo Lowlands|Rise of the Zilart
Abyss Sahagin|own|1B1 1BE|map 5, H-8, H-10|16-21|||||Brd. Testimony, Bewitching Etude, Chocobo Mazurka, Foe Requiem VI, Goddess's Hymnus, Herculean Etude, Knight's Minne IV, Logical Etude, Maiden's Virelai, Sage Etude, Swift Etude, Uncanny Etude, Valor Minuet IV, Victory March, Vital Etude, Warding Round
Bakunawa|item|1C7 1CA 1CD|map 4, J-8, I-10, D-9||||Unity, 2,100 accolades||Bathy Choker, Bathy Choker +1, Demersal Degen, Demers. Degen +1, Bakunawa's Coffer, Bakunawa's Ink
Charybdis|holder|19A|map 4, H-11|480-480|Devil Manta|196 199|||Joyeuse, Oxblood
Coral Sahagin|own|1BF|map 5, H-10|16-21|||||Whm. Testimony, Banish III, Cure V, Raise II, Regen III, Reraise III, Shellra IV
Denn the Orcavoiced|holder|160|map 4, I-10||Coastal Sahagin|15D|||Brd. Testimony
Fyuu the Seabellow|holder|09D|L-11||Riparian Sahagin|093 09A|||Frog Trousers
Glyryvilu|quest|1C6|K-6||||An Undying Pledge||
Masan|holder|02F|H-7||Royal Leech|02C|||Pigeon's Blood
Mouu the Waverider|holder|0F4|map 3, I/J-6||Bog Sahagin|0F3|||Monsoon Spear
Namtar|holder|048|D-7/8|60-60|Ghast||||Namtar Bone
Novv the Whitehearted|own|14D|map 4, J/K-7/8||||||Minstrel's Coat, Curaga IV, Cure V, Regen III, Shellra IV
Ocean Sahagin|own|1C0|map 5, H-10|1260-1440|||||Colossal Lance, Drg. Testimony
Pahh the Gullcaller|holder|0E5|map 3, J-9||Bog Sahagin||||Calamar
Qull the Shellbuster|holder|0AD|map 2, J-10||Brook Sahagin|0A8 0AB|||Exocets
Sea Hog|holder|134|map 3, F-9||Razorjaw Pugil|132 133|||Southern Pearl
Seww the Squidlimbed|holder|0BD|map 2, F-7|60-60|Riparian Sahagin|0BA|||Mermaid Tail
Voll the Sharkfinned|holder|13C|map 3, E-10||Marsh Sahagin|13A|||Msn. Jinpachi
Water Leaper|quest|1C5|map 5, H-6||||Methods Create Madness||
Worr the Clawfisted|holder|12D|map 3, D-9||Marsh Sahagin|12A|||Pagures
Wuur the Sandcomber|holder|057|H-9||Spring Sahagin|054|||Holy Ampulla
Yarr the Pearleyed|holder|144|map 4, L-6||Lagoon Sahagin|142|||Whm. Testimony
Zuug the Shoreleaper|holder|194|map 4, F-10||Delta Sahagin|191|||Narval
@177|Ve'Lugannon Palace|Tu'Lia|Rise of the Zilart
Brigandish Blade|item|168|H-12||||Curtana||Lib. Abjuration, Gem of the South
Steam Cleaner|other|169|||||with Detector||Indra Katars, Freya's Tear, Gem of the East, Lib. Abjuration
Uptala|item|16B 16E 171|D-5, G-13, M-8||||Voidwatch: Ashen stratum abyssite III, Voidstone||Murasamemaru, Bizen-osafune, Ace's Mail, Arbuda Grip, Hvy. Metal Pouch, Crystal Petrifact
Zipacna|own|16A|E/K-3/4|120-240|||||Ushikirimaru, Obl. Abjuration, Gem of the North
@178|The Shrine of Ru'Avitau|Tu'Lia|Rise of the Zilart
Faust|own|042|map 5, F/G-11|180-240|||||Tonbo-Giri, Obl. Abjuration, Summerstone
Kirin|item|16E|F-8||||Seal of Genbu, Seal of Byakko, Seal of Seiryu, Seal of Suzaku||Kirin's Osode, Kirin's Pole, D.Abjuration: Bd., N.Abjuration: Bd., W.Abjuration: Lg., Damascus Ingot, Ocl. Ingot, Shining Cloth, D.Abjuration: Hd.
Mother Globe|own|05C|map 5, I/J-8/9|180-360|||||Shiranui, Obl. Abjuration, Springstone
Olla Grande|item|16D|map 5, I/J-6||||Olla Media, Olla Pequena, Ro'Maeve Water||Skofnung, Freya's Tear, Lib. Abjuration, Winterstone
Olla Pequena|item|16B|map 4, J-6||||Flask of Ro'Maeve Spring Water||
Qilin|item|174 179 17E|F-6, F-9, J-6||||Voidwatch: Ashen stratum abyssite III, Voidstone||Coruscanti, Lux Pugio, Houyi's Gorget, Fajin Boots, Hvy. Metal Pouch, Crystal Petrifact
Slave Globe|other|05D 05E 05F 060 061 062|||||with Mother Globe||
Ullikummi|item|072|map 6, F-8/9||||Diorite||Ulfhedinn Axe, Autumnstone, Obl. Abjuration
@180|La'Loff Amphitheater|Tu'Lia|Rise of the Zilart
Ark Angel's Mandragora|other|00A 00B 00C 01C 024 02C 03A 03B 03C 04C 054 05C 06A 06B 06C 07C 084 08C 09A 09B 09C 0AC 0B4 0BC 0CA 0CB 0CC 0DC 0E4 0EC 0FA 0FB 0FC 10C 114 11C|||||battlefield||
Ark Angel's Tiger|other|007 008 009 01B 023 02B 037 038 039 04B 053 05B 067 068 069 07B 083 08B 097 098 099 0AB 0B3 0BB 0C7 0C8 0C9 0DB 0E3 0EB 0F7 0F8 0F9 10B 113 11B|||||battlefield||
@185|Dynamis - San d'Oria|Dynamis|Rise of the Zilart
Arch Overlord Tombstone|item|0ED|I-7/8||||Fiendish Tome: Chapter 1, Fiendish Tome: Chapter 2, Fiendish Tome: Chapter 3, Fiendish Tome: Chapter 4, Fiendish Tome: Chapter 5||Oneiros Lance, Oneiros Cest, Oneiros Helm
Battlechoir Gitchfotch|other|002|I-7/8||||with Overlord's Tombstone||
Bladeburner Rokgevok|item|0E7|L-10||||Odious Scale||Oneiros Sash, Fiendish Tome (2)
Bloodfist Voshgrosh|item|0EA|G-10||||Odious Cryptex||Oneiros Belt, Fiendish Tome (4)
Overlord's Tombstone|item|001|I-7/8||||Barbaric Bijou||Fiendish Tome (1)
Reapertongue Gadgquok|own|01E|L-6/7||||||Barbaric Bijou
Soulsender Fugbrag|other|003|I-7/8||||with Overlord's Tombstone||
Spellspear Djokvukk|item|0EB|B/C-6||||Odious Strongbox||Oneiros Cape, Fiendish Tome (5)
Steelshank Kratzvatz|item|0E8|I-11||||Square of Odious Leather||Oneiros Cappa, Fiendish Tome (3)
Voidstreaker Butchnotch|own|044|I-9||||||Barbaric Bijou
Wyrmgnasher Bjakdek|own|038|K-9||||||Barbaric Bijou
@186|Dynamis - Bastok|Dynamis|Rise of the Zilart
Arch Gu'Dha Effigy|item|0F0|H-10||||Fiendish Tome: Chapter 6, Fiendish Tome: Chapter 7, Fiendish Tome: Chapter 8, Fiendish Tome: Chapter 9, Fiendish Tome: Chapter 10||Oneiros Axe, Oneiros Annulet, Oneiros Barbut
Bu'Bho Truesteel|item|0EF|J-7||||Odious Letterbox||Oneiros Pebble, Fiendish Tome (10)
Gi'Pha Manameister|own|074|I-6||||||Steelwall Bijou
Gu'Dha Effigy|item|001|H-10||||Steelwall Bijou||Fiendish Tome (6)
Gu'Nhi Noondozer|own|047|I/J-9||||||Steelwall Bijou
Ko'Dho Cannonball|own|076|J-7||||||Steelwall Bijou
Ra'Gho Darkfount|item|0EC|D-7||||Odious Backscale||Mujin Obi, Fiendish Tome (8)
Va'Zhe Pummelsong|item|0EE|F-5||||Odious Engraving||Oneiros Harp, Fiendish Tome (9)
Ze'Vho Fallsplitter|own|04B|H/I-7||||||Steelwall Bijou
Zo'Pha Forgesoul|item|0EB|E-8||||Odious Charm||Oneiros Rope, Fiendish Tome (7)
@187|Dynamis - Windurst|Dynamis|Rise of the Zilart
Arch Tzee Xicu Idol|item|12D|K-13||||Fiendish Tome: Chapter 11, Fiendish Tome: Chapter 12, Fiendish Tome: Chapter 13, Fiendish Tome: Chapter 14, Fiendish Tome: Chapter 15||Mujin Tanto, Mujin Necklace, Oneiros Headgear
Fuu Tzapo the Blessed|item|12A|E-5||||Odious Feather||Oneiros Earring, Fiendish Tome (13)
Haa Pevi the Stentorian|own|07E|I-11||||||Divine Bijou
Loo Hepe the Eyepiercer|own|0B1|K-7||||||Divine Bijou
Maa Febi the Steadfast|other|002|K-13||||with Tzee Xicu Idol||
Muu Febi the Steadfast|other|003|K-13||||with Tzee Xicu Idol||
Naa Yixo the Stillrage|item|12B|G-3||||Canteen of Odious Holy Water||Mujin Band, Fiendish Tome (14)
Tee Zaksa the Ceaseless|item|12C|H-7||||Odious Quipu||Oneiros Torque, Fiendish Tome (15)
Tzee Xicu Idol|item|001|K-13||||Divine Bijou||Fiendish Tome (11)
Wuu Qoho the Razorclaw|own|0BD|J-6||||||Divine Bijou
Xoo Kaza the Solemn|own|0CF|K-5||||||Divine Bijou
Xuu Bhoqa the Enigma|item|128|E-7||||Odious Necklace||Oneiros Ring, Fiendish Tome (12)
@188|Dynamis - Jeuno|Dynamis|Rise of the Zilart
Anvilix Sootwrists|own|0D0|||||||Roving Bijou
Arch Goblin Golem|item|0EB|H-10/11||||Fiendish Tome: Chapter 16, Fiendish Tome: Chapter 17, Fiendish Tome: Chapter 18, Fiendish Tome: Chapter 19, Fiendish Tome: Chapter 20||Oneiros Knife, Oneiros Grip, Oneiros Coif
Bandrix Rockjaw|own|05C|||||||Roving Bijou
Blazox Boneybod|own|0DF|||||||Roving Bijou
Bootrix Jaggedelbow|own|0D1|||||||Roving Bijou
Buffrix Eargone|own|071 075 07B|||||||Roving Bijou
Cloktix Longnail|own|01E|||||||Roving Bijou
Distilix Stickytoes|own|0D6|||||||Roving Bijou
Elixmix Hooknose|own|05B|||||||Roving Bijou
Eremix Snottynostril|own|0D7|||||||Roving Bijou
Feralox Honeylips|item|0E6|G-6||||Odious Die||Oneiros Tathlum, Fiendish Tome (18)
Gabblox Magpietongue|own|00D|||||||Roving Bijou
Goblin Golem|item|001|H-10/11||||Roving Bijou||Fiendish Tome (16)
Goblin Statue|own|025 026 027 07D 07E 09C 0CB|||||||
Hermitrix Toothrot|own|02F|||||||Roving Bijou
Humnox Drumbelly|own|072 076 07C|||||||Roving Bijou
Jabbrox Grannyguise|own|0D8|||||||Roving Bijou
Jabkix Pigeonpecs|own|023|||||||Roving Bijou
Karashix Swollenskull|own|0A0 0B0|||||||Roving Bijou
Kikklix Longlegs|own|08A 08F|||||||Roving Bijou
Lurklox Dhalmelneck|own|083|||||||Roving Bijou
Mobpix Mucousmouth|own|0D2|||||||Roving Bijou
Morgmox Moldnoggin|own|03A 049|||||||Roving Bijou
Mortilox Wartpaws|own|0AE|||||||Roving Bijou
Prowlox Barrelbelly|own|0E2|||||||Roving Bijou
Quicktrix Hexhands|item|0E5|H-6||||Odious Cup||Mujin Mantle, Fiendish Tome (17)
Rutrix Hamgams|own|0BE|||||||Roving Bijou
Scourquix Scaleskin|item|0E8|I-6||||Odious Mask||Oneiros Pearl, Fiendish Tome (19)
Scruffix Shaggychest|own|0DD|||||||Roving Bijou
Slystix Megapeepers|own|0E4|||||||Roving Bijou
Smeltix Thickhide|own|022|||||||Roving Bijou
Snypestix Eaglebeak|own|0CC|||||||Roving Bijou
Sparkspox Sweatbrow|own|03C 041|||||||Roving Bijou
Ticktox Beadyeyes|own|082|||||||Roving Bijou
Trailblix Goatmug|own|084|||||||Roving Bijou
Tufflix Loglimbs|own|01B|||||||Roving Bijou
Tymexox Ninefingers|own|0DE|||||||Roving Bijou
Wasabix Callusdigit|own|024|||||||Roving Bijou
Wilywox Tenderpalm|item|0EA|H-5||||Odious Grenade||Mujin Stud, Fiendish Tome (20)
Wyrmwix Snakespecs|own|030|||||||Roving Bijou
@201|Cloister of Gales|Vollbow|Rise of the Zilart
Ogmios|other|004 005 006|||||battlefield||
@203|Cloister of Frost|Fauregandi|Rise of the Zilart
Dryad|other|004 005 006 007 008 009 00A 00B 00C 00D 00E 00F 010 011 012 013 014 015|||||battlefield||
@205|Ifrit's Cauldron|Elshimo Uplands|Rise of the Zilart
Ash Dragon|own|0FB|map 8, F-8/9|4320-4320|||||Murasame, Dragon Blood, Dragon Heart, Dragon Scales, Dragon Talon
Bomb Bastard|other|10B|||||with Bomb Queen||
Bomb Prince|other|108 10A|||||with Bomb Queen||
Bomb Princess|other|107 109|||||with Bomb Queen||
Bomb Queen|item|106|map 7, I-10||||Bomb Queen Core, Bomb Queen Ash||Avengers, Bomb Queen Ring
Cailleach Bheur|quest|10D|H/I-7||||Blood and Glory||
Coca|item|117 118 119|I-7, F-10, H-6||||Unity, 2,100 accolades||Gae Derg +1, Gae Derg, Ajax, Ajax +1, Coca's Coffer, Coca's Wing
Foreseer Oramix|holder|0A6|map 3, G-9||Goblin Alchemist|09F 0A0 0AA 0AD|||Power Staff, Cure V, Curaga IV, Shell IV, Regen III
Ildebrann|item|10E 111 114|||||Voidwatch: Ashen stratum abyssite, Voidstone||Glassblower's Belt, Gram, Silver Mirror
Lindwurm|holder|075|map 5, F-8, G-9||Eotyrannus|070 074|||Valiant Knife, Lindwurm Skin
Magma|quest|002|H-7||||Bastok Mission 6-2: The Pirates' Cove||Frag Rock
Salamander|quest|001|H-7||||Bastok Mission 6-2: The Pirates' Cove||
Tarasque|item|10C|map 6, I-7||||Rattling Egg||Ascention, Tarasque Skin
Tyrannic Tunnok|holder|067|map 7, E-10||Sulfur Scorpion|064 069|||Lohar, Venomous Claw
Vouivre|holder|0EA|map 3, H-6/7, I-6/7||Hurricane Wyvern|0DE 0E2|||Gae Bolg, Wyvern Scales, Wyvern Skin, Wyvern Wing
@208|Quicksand Caves|Kuzotz|Rise of the Zilart
Ancient Vessel|quest|1CA|||||Zilart Mission 12 - The Mithra and the Crystal||
Antican Consul|own|1C9|map 8, E-8|1260-1440|||||Berserker's Axe, Antican Pauldron, Darksteel Ore, War. Testimony
Antican Legatus|own|1C8|map 8, E-8|20-20|||||Company Sword, Antican Pauldron, Darksteel Ore, Pld. Testimony
Antican Magister|holder|0E4|map 3, C-6||Antican Hastatus|0E1|||Arcanabane, Mythril Ore, Antican Pauldron
Antican Praefectus|holder|061|J-12||Antican Princeps|060|||Save the Queen, Mythril Ore, Antican Pauldron
Antican Praetor|own|1B5 1C7|map 8, E-8, H-8|20-20|||||Stone IV, Stonega III, Blm. Testimony, Darksteel Ore, Iron Ore, Antican Robe
Antican Proconsul|holder|0ED|map 3, G-10, H-11||Antican Signifer|0EC|||Stone IV, Stonega III, Mythril Ore, Antican Robe
Antican Tribunus|holder|12B|map 6, H-6, J-8||Antican Aedilis|128|||Pharaoh's Bow
Centurio IV-VII|quest|003|||||Bastok Mission 8-1 - The Chains That Bind Us||
Centurio X-I|holder|036|H-9/10||Antican Signifer|035|||Shaman's Cloak, Quake, Stone III, Stone IV, Stonega II, Stonega III, Adaman Ore, Darksteel Ore, Mythril Ore, Iron Ore, Antican Robe
Centurio XX-I|item|1D7 1D8 1D9|H-12, I-5, I-9||||Unity, 2,100 accolades||Cohort Cloak, Cohort Cloak +1, Kentarch Belt, Kentarch Belt +1, Centurio's Coffer, Centurio's Armor
Diamond Daig|holder|0F6|map 4, H-8||Helm Beetle|0F9 0FC 0FF 102 106|in earth weather||Prt. Bangles
Girtablulu|quest|1CD|||||Old Wounds||
Hastatus XI-XII|holder|179|map 7, J-7||Antican Triarius|175|||Xhifhut Head
Honor|quest|002|||||San d'Oria Mission 8-1 - Coming of Age||
Malleator Maurok|item|1CE 1D1 1D4|map 3, G-9||||Voidwatch: Ashen stratum abyssite, Voidstone||Pandinus Beret, Chela Cape, Silver Mirror
Nussknacker|holder|0DB|map 3, J-5, K-6||Sand Lizard|0D5|in earth weather||Sand Gloves
Princeps IV-XLV|quest|005|||||Bastok Mission 8-1 - The Chains That Bind Us||
Proconsul XII|own|1CC|map 7, H-6, K-6, I-10, L-10|120-120|||||Dainslaif
Sabotender Bailarin|holder|050|map 2, H-8||Sabotender Bailaor|04E|||Bailathorn
Sabotender Bailarina|holder|193|map 7, F-7||Spelunking Sabotender|18E 192 196|||Dune Boots
Sagittarius X-XIII|holder|075|map 2, H-9, I-10||Antican Princeps|070|||Loxley Bow
Triarius IV-XIV|quest|004|||||Bastok Mission 8-1 - The Chains That Bind Us||
Triarius X-XV|holder|154|map 5, I-7||Antican Triarius|155 159 15D 161|||Pendragon Axe
Tribunus VII-I|item|1CB|map 3, D-9||||Antican Tag||Tungi
Valor|quest|001|||||San d'Oria Mission 8-1 - Coming of Age||
@212|Gustav Tunnel|Vollbow|Rise of the Zilart
Amikiri|holder|0CE|map 2, F-7||Antares||||Kamewari, Venomous Claw
Baobhan Sith|holder|097|map 2, J-7||Erlik|096|||Cheviot Cloth
Baronial Bat|quest|0F1|||||Cloak and Dagger||
Bompupu|quest|0FA 0FB 0FC 0FD 152|F-10||||A Shantotto Ascension Mission 6: Enemy of the Empire (II)||
Bune|own|00A|G-10|1260-1440|||||Enhancing Sword
Gigaplasm|quest|0E2|||||Bastok Mission 9-1: The Salt of the Earth||Slime Oil
Goblinsavior Heronox|holder|029|I/J-8||Goblin Reaper|025|||Eisentaenzer
Gorattz|quest|0F6 0F7 0F8 0F9 151|F-10||||A Shantotto Ascension Mission 6: Enemy of the Empire (II)||
Macroplasm|quest|0E3 0E4|||||Bastok Mission 9-1: The Salt of the Earth||Slime Oil
Microplasm|quest|0E5 0E6 0E7 0E8|||||Bastok Mission 9-1: The Salt of the Earth||Slime Oil
Nanoplasm|quest|0E9 0EA 0EB 0EC 0ED 0EE 0EF 0F0|||||Bastok Mission 9-1: The Salt of the Earth||Slime Oil
Renfred|quest|0F2 0F3 0F4 0F5 150|F-10||||A Shantotto Ascension Mission 6: Enemy of the Empire (II)||
Taxim|holder|0AE|map 2, G-8||Doom Warlock|0AA|||Cocytus Pole, Freeze, Blizzaga II, Blizzaga III, Blizzard III, Blizzard IV
Ungur|holder|0BB|map 2, E-9||Typhoon Wyvern|0BA 0D8|||Ungur Boomerang
Wyvernhunter Bambrox|item|0FE 107 110|map 2, H-6, G-8, F-7||||Unity, 2,400 accolades||Imati, Imati +1, Pixquizpan, Pixquizpan +1, Bambrox's Coffer, Bambrox's Shawl
Wyvernpoacher Drachlox|holder|048|map 2, H-9||Goblin Mercenary|041|||Othinus' Bow
@213|Labyrinth of Onzozo|Kolshushu|Rise of the Zilart
Hellion|holder|083|J-6/7||Tainted Flesh||||A l'Outrance
Lord of Onzozo|holder|043|H-8||Flying Manta|042|||Octave Club
Megapod Megalops|quest|0C5|||||Bugi Soden||
Mysticmaker Profblix|own|01D|I-9|120-150|||||Moldavite Earring
Narasimha|holder|078|F/G-6||Labyrinth Manticore|077 07B|||Narasimha Hide, Manticore Fang, Manticore Hair, Manticore Hide
Ose|holder|09E|H-6||Torama|099 09C|||Assault Jerkin, Ose Whisker, Coeurl Meat, H.Q. Coeurl Hide
Peg Powler|holder|061|G-7||Flying Manta|060|||Schwarz Axt, Shall Shell, Pearl
Soulstealer Skullnix|holder|09A|H-4||Goblin Bandit|0AD|||Kard
Ubume|quest|0C4|||||Yomi Okuri||
Voso|item|0C6 0C7 0C8|G-6, H-7, I-5||||Unity, 1,800 accolades||Agony Jerkin, Agony Jerkin +1, Refined Grip, Refined Grip +1, Voso's Coffer, Voso's Hide
@1|Phanauet Channel|Norvallen|Chains of Promathia
Aipaloovik|other|006|||||fished up||Shall Shell, Pugil Scales
Stubborn Dredvodd|own|00F|||||||Carect Ring, Gargoyle Boots, Tathlum Belt
Vodyanoi|own|00E||720-900|||from 20:00 to 4:00||Nokizaru Hakama, War Hose
@2|Carpenters' Landing|Norvallen|Chains of Promathia
Bullheaded Grosvez|quest|139|||||Behind the Smile||
Cryptonberry Assassin|quest|12F 130 131|||||Promathia Mission 7-4 - Calm Before the Storm||
Cryptonberry Executor|quest|12E|I-9||||Promathia Mission 7-4 - Calm Before the Storm||
Hercules Beetle|item|13B|G-7||||Honey||Black Hose
Mycophile|item|13A|I-11||||Danceshroom, Sleepshroom, Woozyshroom||Mycophile Cuffs
Orcfeltrap|item|13C 13D 13E|H-9, I-9, I-11||||Unity, 1,500 accolades||Shinjutsu-no-Obi, Shinjutsu-no-Obi +1, Tancho, Tancho +1, Orcfeltrap's Coffer, Orcfeltrap's Leaf
Orctrap|holder|10C|I-10|60-60|Birdtrap|10B|||Hojutsu Belt, Nikkariaoe
Overgrown Ivy|quest|12D|H-10||||Promathia Mission 3-3 - The Road Forks||
Para|quest|134 135 136 137 138|||||Elderly Pursuits||
Tempest Tigon|own|0B9|G-9|60-120|||||Elan Earring
@3|Manaclipper|Kolshushu|Chains of Promathia
Cyclopean Conch|other|006|||||fished up||Uragnite Shell
Harajnite|other|005|||||fished up||Harajnite Shell, Uragnite Shell
Zoredonite|own|00E|||||||Healing Mace, Kosshin, Nebimonite Belt, Zoredonite Ring
@4|Bibiki Bay|Kolshushu|Chains of Promathia
Dalham|quest|148|||||Promathia Mission 7-4: Calm Before the Storm||
Intuila|item|16D 16E 16F|G-8, H-10, I-6||||Unity, 1,500 accolades||Assiduity Pants, Assid. Pants +1, Nourish. Earring, Nourish. Earring +1, Intuila's Coffer, Intuila's Hide
Intulo|holder|08E|H/I-7|60-60|Eft|08D|||Curaga Earring, Magic Slacks
Locus Fiddler Crab|holder|125 126 145 146|G-10||Locus Ghost Crab||||Aurum Shell
Splacknuck|holder|0B0|F-6||Tartarus Eft|0AF|||Knack Pendant
@5|Uleguerand Range|Valdeaunia|Chains of Promathia
Black Coney|item|180|K-11||||San d'Orian Carrot||Selene's Bow
Bonnacon|holder|168|D-8||Buffalo|167|||Cure Clogs, Tredecim Scythe
Camahueto|item|18D 18E 18F|G-10, D-9, D-8||||Unity, 2,400 accolades||Hygieia Clogs, Hygieia Clogs +1, Triska Scythe, Triska Scythe +1, Cama. Coffer, Camahueto's Fur
Father Frost|other|072|K-9||||Snow Maiden turns into it when left alone||Purgatory Collar
Frost Flambeau|own|02A|F-10/11|120-150|||||Aptant: Geoc, Aptant: Fyrst
Geush Urvan|item|17E|K-7||||Haunted Muleta||Toreador's Cape
Isarukitsck|item|181 185 189|G-11, G-10, J-10/11||||Voidwatch: Hyacinth stratum abyssite, Voidstone||Arciten Gauntlets, Brawny Adargas, L.Abjuration: Hn., T.Abjuration: Hn., Riftsand, Crystal Petrifact
Jormungand|own|111|G-7/8|4320-7200|||||Mercurial Pole, Adaman Ingot, Beetle Blood, Behemoth Hide, Damascene Cloth, Divine Log, Dragon Blood, Dragon Heart, Dragon Meat, Dragon Talon, Molybdenum Ore, Oxblood, Siren's Hair, Wyrm Horn
Magnotaur|holder|110|F-5||Molech|10F|||Pygme Sainti
Mountain Worm|own||F-8/9|1260-1260|||||Heavy Gauntlets
Skvader|holder|04A|I-10||Polar Hare|048|||Aptant: Haelan, Aptant: Geoc
Snow Maiden|other|071|K-9||||Morozko turns into it when left alone||Purgatory Collar
White Coney|item|17F|K-11||||San d'Orian Carrot||Selene's Bow
@6|Bearclaw Pinnacle|Valdeaunia|Chains of Promathia
Apis|other|03A 03C 03E|||||battlefield||
Bearclaw Leveret|other|005 006 007 008 009 00C 00D 00E 00F 010 013 014 015 016 017|||||battlefield||
Bearclaw Rabbit|other|004 00B 012|||||battlefield||
@7|Attohwa Chasm|Aragoneu|Chains of Promathia
Alastor Antlion|other|168|||||||Rostrum Pumps
Ambusher Antlion|holder|169|E-8/9||Trench Antlion|11B|||Archer's Jupon
Citipati|holder|112|F-8/9||Corse|111|||Druid's Slops, Harpe
Feeler Antlion|item|162|F-10||||Antlion Trap||Antlion Jaw
Fjalar|item|16A 16E 172|I-9, K-7, K-10||||Voidwatch: Hyacinth stratum abyssite, Voidstone||Manea's Armet, Zaffre Cape, C.Abjuration: Lg., F.Abjuration: Lg., Riftsand, Crystal Petrifact
Lioumere|quest|08F|K-8||||Promathia Mission 3-3 - The Road Forks||
Muut|item|176 17F 188|F-7, E-8, G-9||||Unity, 2,100 accolades||Anathema Harpe, Anathema Harpe +1, Kachimusha Kote, Kachi. Kote +1, Muut's Coffer, Muut's Vestment
Sargas|own|0E5|G-9|90-120|||||Aptant: Primus, Aptant: Aecus
Sekhmet|own|04A|J-9|60-90|||||Layqa Seraweels
Tiamat|own|153|E-9|4320-7200|||||Crier's Gaiters, Noritsune Kote, Adaman Ingot, Beetle Blood, Behemoth Hide, Damascene Cloth, Damascus Ingot, Divine Log, Dragon Blood, Dragon Heart, Dragon Meat, Dragon Talon, Malboro Fiber, Oxblood, Siren's Hair, Wyrm Horn
Xolotl|own|147|E-7|1260-1440|||from 20:00 to 4:00||Bandomusha Kote, Perseus's Harpe, Zoolater Hat
Xolotl's Hound Warrior|other|148|||||with another NM||
Xolotl's Sacrifice|other|149|||||with another NM||
@8|Boneyard Gully|Aragoneu|Chains of Promathia
Armored Hunter|other|014 01A 020|||||battlefield||
Race Runner|other|022 024 026|||||battlefield||
Shikaree X's Rabbit|other|005 00A 00F 068 06E 074 08C 091 096 09B 0A0 0A5 0AA 0AF 0B4 0B9 0BE 0C3 0C8 0CD 0D2|||||battlefield||
Shrewd Hunter|other|013 019 01F|||||battlefield||
Swift Hunter|other|012 018 01E|||||battlefield||
Tuchulcha|other|011 017 01D|||||battlefield||
@9|Pso'Xja|Fauregandi|Chains of Promathia
Gargoyle-Iota|quest|097|H-7||||A Reputation in Ruins||
Gargoyle-Kappa|quest|098|H-7||||A Reputation in Ruins||
Gargoyle-Lambda|quest|099|I-8||||A Reputation in Ruins||
Gargoyle-Mu|quest|09A|I-8||||A Reputation in Ruins||
Golden-Tongued Culberry|item|160|map 3, J-9||||Odorous Knife, Odorous Knife +1||Uggalepih Pendant
Gyre-Carlin|holder|0F0 0FB 108|map 11, G-8, H-7, I-8||Diremite|0EF 0FA 107|||Concealing Cuffs, Rikonodo, Florid Stone
Nunyunuwi|quest|119|||||Promathia Mission 5-1 - The Enduring Tumult of War||
@10|The Shrouded Maw|Fauregandi|Chains of Promathia
Diremite Dominator|other|01D 01E 01F 020 021 022 024 025 026 027 028 029 02B 02C 02D 02E 02F 030|||||battlefield||Gray Chip, Avatar Blood, Bloodthread
Pasuk|other|016 018 01A|||||battlefield||
@11|Oldton Movalpolos|Movalpolos|Chains of Promathia
Bugallug|quest|0B8|||||A Question of Faith||
Bugbear Muscleman|own|032|F-10||||||Rgd. Gld. Thread
Bugbear Porterman|quest|0BF 0C0 0C1 0C2|G-8||||A Generous General?||
Bugbear Strongman|holder|097 09B|I/J-11|60-60|Bugbear Bondman||||Aikido Koshita, Shm. Haidate
Dread Dealing Dredodak|quest|0BE|G-8||||A Generous General?||
Goblin Preceptor|quest|0BC 114|G-8||||A Generous General?||
Goblin Wolfman|item|0BB|G-13, I-11, I-9||||Goblin Drink||Parade Gorget
Grimoire Guru Grimogek|quest|0BD|G-8||||A Generous General?||
@12|Newton Movalpolos|Movalpolos|Chains of Promathia
Bugbear Matman|item|0CA|I-9||||Air Tank, Moblin Showman||Rutter Sabatons, Sylvan Stone, Kopparnickel Ore, Bugbear Mask
Goblin Collector|item|0C9|J-7||||Premium Bag||Barbarian Mittens
Swashstox Beadblinker|holder|08E 095|I-9||Goblin Swordsman|08B 092|||Dst. Codpiece, Pch. Collar, Sylvan Stone
Sword Sorcerer Solisoq|own|06A|H-11||||||Aptant: Primus, Aptant: Arkhe, Aptant: Fyrst
@13|Mine Shaft #2716|Movalpolos|Chains of Promathia
Bugbby|other|005 00A 00F|||||battlefield||
Bugboy|other|025 027 029|||||battlefield||
Moblin Clergyman|other|012 014 016 019 01B 01D 020 022 024|||||battlefield||
Moblin Fantocciniman|other|02B 032 039|||||battlefield||
Moblin Wisewoman|other|011 013 015 018 01A 01C 01F 021 023|||||battlefield||
Swipostik|other|004 009 00E 09E|||||battlefield||
Trikotrak|other|003 008 00D 09D|||||battlefield||
Twilotak|other|010 017 01E 0B9|||||battlefield||
@16|Promyvion - Holla|Promyvion|Chains of Promathia
Cerebrator|own|123|K/L-5||||||Teal Memosphere, Cerebrator Rem.
Memory Receptacle|other|01D 059 060 067 06E 088 091 09A 0BC 0C5 0CE|||||||
Stray|other|01E 01F 020 05A 05B 05C 05D 05E 061 062 063 064 065 068 069 06A 06B 06C 06F 070 071 072 073 089 08A 08B 08C 08D 08E 08F 092 093 094 095 096 097 098 09B 09C 09D 09E 09F 0A0 0A1 0BD 0BE 0BF 0C0 0C1 0C2 0C3 0C6 0C7 0C8 0C9 0CA 0CB 0CC 0CF 0D0 0D1 0D2 0D3 0D4 0D5|||||||
@18|Promyvion - Dem|Promyvion|Chains of Promathia
Memory Receptacle|other|01C 052 059 060 067 081 08A 093 0D0 0D9 0E2|||||||
Satiator|own|143|G-11/12, H-11, E-4/5|60-360|||||Beryl Memosphere, Satiator Remnant
Stray|other|01D 01E 01F 053 054 055 056 057 05A 05B 05C 05D 05E 061 062 063 064 065 068 069 06A 06B 06C 082 083 084 085 086 087 088 08B 08C 08D 08E 08F 090 091 094 095 096 097 098 099 09A 0D1 0D2 0D3 0D4 0D5 0D6 0D7 0DA 0DB 0DC 0DD 0DE 0DF 0E0 0E3 0E4 0E5 0E6 0E7 0E8 0E9|||||||
@20|Promyvion - Mea|Promyvion|Chains of Promathia
Coveter|own|150|F-7, J/K-10||||||Coveter Remnant, Indigo Memosphere
Memory Receptacle|other|013 045 04C 053 05A 0A0 0A9 0B2 0F0 0F9 102|||||||
Stray|other|014 015 016 046 047 048 049 04A 04D 04E 04F 050 051 054 055 056 057 058 05B 05C 05D 05E 05F 0A1 0A2 0A3 0A4 0A5 0A6 0A7 0AA 0AB 0AC 0AD 0AE 0AF 0B0 0B3 0B4 0B5 0B6 0B7 0B8 0B9 0F1 0F2 0F3 0F4 0F5 0F6 0F7 0FA 0FB 0FC 0FD 0FE 0FF 100 103 104 105 106 107 108 109|||||||
@22|Promyvion - Vahzl|Promyvion|Chains of Promathia
Deviator|item|089|L-10||||Cerebrator Remnant||Rec. of Suffering, White Memosphere
Memory Receptacle|other|03B 040 06F 076 0B0 0B7 0BE 0C5 111 11A 123|||||||
Offspring|other|003 004|||||with Propagator||
Ponderer|quest|001|D-6||||Desires of Emptiness||
Propagator|quest|002|J-8||||Desires of Emptiness||
Provoker|item|149|E-7||||Satiator Remnant||Rec. of Anxiety, White Memosphere
Solicitor|quest|005|M-6||||Desires of Emptiness||
Stray|other|03C 03D 03E 041 042 043 070 071 072 073 074 077 078 079 07A 07B 0B1 0B2 0B3 0B4 0B5 0B8 0B9 0BA 0BB 0BC 0BF 0C0 0C1 0C2 0C3 0C6 0C7 0C8 0C9 0CA 112 113 114 115 116 117 118 11B 11C 11D 11E 11F 120 121 124 125 126 127 128 129 12A|||||||
Wailer|item|0E2|L-6||||Coveter Remnant||Rec. of Animosity, White Memosphere
@24|Lufaise Meadows|Tavnazian Archipelago|Chains of Promathia
Abhac|quest|007|||||The Big One (Quest)||
Abununnu|item|104 107 10A|H-9, F-8, G-7||||Voidwatch: Hyacinth stratum abyssite, Voidstone||Dies Irae, Lefay Brais, S.Abjuration: Hn., L.Abjuration: Hn., Riftsand, Crystal Petrifact
Amaltheia|item|103|K-6||||Relic Shield||Amaltheia Hide
Asrai|quest|006|||||The Big One (Quest)||
Baumesel|quest|101|||||Petals for Parelbriaux||
Blackbone Frazdiz|quest|0FF|||||A Bitter Past||Silver Beastcoin
Cetic Parasite|quest|00A|||||The Big One (Quest)||
Colorful Leshy|other|0F2|G-6||||Leshy turns into it when left alone||Harvest Earring, Petrified Log, Rosewood Log
Defoliate Leshy|other|0F3|G-6||||Colorful Leshy turns into it when left alone||Heims Earring
Ferrocrab|quest|00B|||||The Big One (Quest)||
Flockbock|own|076|J-7, H-10, J/K-9|60-120|||||Woolly Pelage
Immanibugard|item|10D 10E 10F|G-7, J-9, K-9||||Unity, 1,500 accolades||Apeile Ring, Apeile Ring +1, Hippomenes Socks, Hippo. Socks +1, Immani. Coffer, Immani. Hide
Kurrea|item|102|G-8||||Adamantoise Soup||Galliard Trousers
Megalobugard|holder|0DD|G/H-8|60-60|Gigantobugard|0BF 0C8 0DB|||Caitiff's Socks, Hercules' Ring, M-bugard Tusk
Nakki|quest|00C|||||The Big One (Quest)||
Padfoot|own|020 03A 05F 0B7 0E4|F-7, G-7, H-8, H-9|1260-1440|||||Assailant's Ring, Astral Earring
Petrocrab|quest|009|||||The Big One (Quest)||
Sengann|other|0AA|F-8||||||Lineadach
Splinterspine Grukjuk|quest|0FE|||||A Hard Day's Knight||Silver Beastcoin
Vermillion Fishfly|item|110 111 112 113 114 115 116 117 118 119 11A 11B 11C 11D 11E 11F 120 121 122 123 124 125 126 127 128 129 12A 12B 12C 12D|G-7, J-9, K-9||||Unity, 2,100 accolades||Blistering Sallet, Blistering Sallet +1, Cacoethic Ring, Cacoethic Ring +1, Vermillion's Coffer, Vermillion's Wing
Vu-Murt|quest|008|||||The Big One (Quest)||
Yal-un Eke|own|050|I/J-8/9||||in fog from 2:00 to 7:00||Beacon Cuffs
@25|Misareaux Coast|Tavnazian Archipelago|Chains of Promathia
Alsha|quest|11A 16F|||||Knocking on Forbidden Doors||
Bloody Coffin|quest|118|||||The Call of the Sea||
Boggelmann|quest|119|||||Calm Before the Storm||
Goaftrap|own|031|L-12|90-120|||||Altdorf's Earring
Gration|item|11B|H-8||||Hickory Shield, Picaroon's Shield||Tatami Shield
Odqan|holder|079 08E|J-7, G-8||Atomic Cluster||in fog||Atlaua's Ring, Bravo's Subligar, Cluster Core
Okyupete|holder|0E7|G-5/6|60-60|Diatryma|0DF||a|Shepherd's Chain
Tiyanak|item|126 127 128|G-8, F-8, I-11||||Unity, 1,800 accolades||Lugra Cloak, Lugra Cloak +1, Lugra Earring, Lugra Earring +1, Tiyanak's Coffer, Tiyanak's Fang
Tsui-Goab|item|11D 120 123|J-8, I-7, J-10||||Voidwatch: Hyacinth stratum abyssite, Voidstone||Ihwa Huaraches, Nirastamo, C.Abjuration: Hn., F.Abjuration: Hn., Riftsand, Crystal Petrifact
Upyri|own|0C2|E/F-7/8|1260-1440|||||Vampire Boots, Vampire Cloak, Vampire Earring, Vampire Mask
Volatile Cluster|item|129 12A 12B|G-8, F-8, I-11||||Unity, 2,400 accolades||Aurist's Cape, Aurist's Cape +1, Norifusa, Norifusa +1, Volatile's Coffer, V. Cluster's Ash
Warder Aglaia|quest|115|||||A Place to Return||
Warder Euphrosyne|quest|116|||||A Place to Return||
Warder Thalia|quest|117|||||A Place to Return||
Ziphius|item|11C|H-5||||Slice of Carp||Hospitaler Earring
@27|Phomiuna Aqueducts|Tavnazian Archipelago|Chains of Promathia
Duendes' Amoroso|other|065|map 2, D-4||||with Tres Duendes||
Eba|own|091|map 2, D-12|480-720||||s|Fomor Tunic
Mahisha|own|04D|map 2, K-4, L-5|480-720||||s|Sinister Mask
Minotaur|own|051|map 2, J-2|20-20|||||
Tres Duendes|own|064|map 2, D-4|1260-1440|||||Chiroptera Dagger, Niokiyotsuna, Vampiric Claws
@28|Sacrarium|Tavnazian Archipelago|Chains of Promathia
Balor|item|0A4|map 2, F-5||||Fomor Codex||Swift Belt
Caithleann|item|0A9|map 2, F-11||||Fomor Codex||Swift Belt
Elel|other|02C|J-8||||||Frenzy Sallet, Magical Mitts
Indich|item|0AA|map 2, G-11||||Fomor Codex||Swift Belt
Keremet|own|091|map 2, L-8|20-30|||||Sealion Crest Key
Lobais|item|0A6|map 2, H-5||||Fomor Codex||Swift Belt
Luaith|item|0A5|map 2, G-5||||Fomor Codex||Swift Belt
Mariselle's Pupil|other|043 044|||||with Old Professor Mariselle||
Old Professor Mariselle|quest|042|||||The Secrets of Worship||
@29|Riverne - Site #B01|Tavnazian Archipelago|Chains of Promathia
Bahamut|quest|09C 09D 0F1|||||Storms of Fate||Bahamut's Staff, Dragon Staff, Bahamut's Mask, Bahamut's Hose, Bahamut Zaghnal, Cashmere Cloth, Cashmere Thrd., Divine Log, Kunwu Iron, Kunwu Ore, Molybdenum Ore, Siren's Hair, Wyrm Horn
Book Browser Bokabraq|quest|09A|||||Go!_Go!_Gobmuffin!||
Boroka|own|083|F-8|1260-1440|||||Auditory Torque, Boroka Earring, Horomusha Kote, Skulker's Cape
Chemical Cook Chemachiq|quest|099|||||Go!_Go!_Gobmuffin!||
Imdugud|holder|06B|M-7||Nimbus Hippogryph|06A|||Heavy Lance, Knightly Earring
Ouryu|item|09E|I-9||||Cloud Evoker||Herald's Gaiters, Hegira Wristbands, Ischemia Chasu., Scuff. Cosciales, Metalsinger Belt, Domes. Earring
Spell Spitter Spilospok|quest|098|||||Go!_Go!_Gobmuffin!||
Unstable Cluster|item|09B|J-9||||Clustered Tar||Soboro Sukehiro
@30|Riverne - Site #A01|Tavnazian Archipelago|Chains of Promathia
Aiatar|holder|0D2|G-7||Flamedrake|0D1|||Falconer's Hose, Sable Cuisses
Arcane Phantasm|quest|0DF|C-7||||Confessions of a Bellmaker||Minstrel's Dagger
Carmine Dobsonfly|own|086 087 088 089 08A 08B 08C 08D 08E 08F|G-11|1260-1440|||||Dobson Bandana, Jaeger Ring, Voyager Sallet
Heliodromos|own|00E 00F 010|M-11|720-900|||||Mountain Gaiters
Ouryu|item|0DA|I-9||||Cloud Evoker||Imanotsurugi, Tutelary, Adaman Ingot, Beetle Blood, Behemoth Hide, Damascene Cloth, Damascus Ingot, Divine Log, Dragon Blood, Dragon Meat, Dragon Talon, Kunwu Ore, Malboro Fiber, Monarch's Orb, Oxblood, Siren's Hair, Wyrm Horn
Shieldtrap|item|0E0|I-9||||Shield Bug||Sennight Bangles
@31|Monarch Linn|Tavnazian Archipelago|Chains of Promathia
Hamadryad|other|00D 00F 011|||||battlefield||
@32|Sealion's Den|Tavnazian Archipelago|Chains of Promathia
Omega|other|006 00D 014 05E 060 062 064 066 068 06A 06C 06E 070 072 074 076 078 07A|||||battlefield||Denouements, Culminus, Terminal Helm, Terminal Plate, Cessance Earring, Consumm. Torque
Ultima|other|007 00E 015 05F 061 063 065 067 069 06B 06D 06F 071 073 075 077 079 07B|||||battlefield||Denouements, Culminus, Terminal Helm, Terminal Plate, Cessance Earring, Consumm. Torque
@33|Al'Taieu|Lumoria|Chains of Promathia
Absolute Virtue|item|1EC|||||||Ninurta's Sash, Aureole, Futsuno Mitama, Bellona's Ring, Mars's Ring, Minerva's Ring, Raphael's Rod, Sin of Indignation, Sin of Indolence, Sin of Indulgence, Sin of Infatuation, Sin of Insolence, Sin of Intemper., Sin of Invidious.
Aw'euvhi|own|1AB 1AD 1AF 1B1 1B3 1B5 1B7 1B9 1BB||5-5|||||Euvhi Organ, Luminian Tissue
Jailer of Hope|item|1C6|D-9||||First Virtue, Deed of Placidity, High-Quality Phuabo Organ||Hope Staff, Hope Torque, Fifth Virtue
Jailer of Justice|item|1C7|F-11||||Second Virtue, Deed of Moderation, High-Quality Xzomit Organ||Justice Sword, Justice Torque, Fourth Virtue
Jailer of Love|item|1D0|K-12||||Fourth Virtue, Fifth Virtue, Sixth Virtue||Novio Earring, Novia Earring, Love Halberd, Love Torque, Aura of Adulation, Aura of Voracity
Jailer of Prudence|item|1CE 1CF|L-8||||Third Virtue, Deed of Sensibility, High-Quality Hpemde Organ||Prudence Rod, Prudence Torque, Sixth Virtue
Om'yovra|own|0EC 0ED 0EE 0EF 1AC 1AE 1B0 1B2 1B4 1B6 1B8 1BA 1BC||30-30|||||Yovra Organ
Qn'hpemde|other|1E3 1E4 1E5 1E6 1E7 1E8 1E9 1EA 1EB|||||with Jailer of Love||
Qn'xzomit|other|1C8 1C9 1CA 1CB 1CC 1CD 1DA 1DB 1DC 1DD 1DE 1DF 1E0 1E1 1E2|||||with Jailer of Justice||
Ru'aern|quest|1BD 1BE 1BF 1C0 1C1 1C2 1C3 1C4 1C5|L-10, H-13, D-10||||Promathia Mission 8-1: Garden of Antiquity||
Ul'yovra|own|0F0 0F1||60-60|||||Yovra Organ
@34|Grand Palace of Hu'Xzoi|Lumoria|Chains of Promathia
Ix'aern|item|14F|G-7, I-7||||High-Quality Aern Organs||Merciful Cape, H.Q. Aern Organ, Deed of Placidity, Vice of Antipathy
Ix'ghrah|quest|14D|map 2, H-8||||Promathia Mission 8-2: A Fate Decided||
Jailer of Temperance|holder|14E|F-13, C-8, H-4, J-13||Eo'zdei||||Temperance Axe, Temp. Torque, First Virtue
Qn'aern|other|150 151|||||with Ix'aern||
@35|The Garden of Ru'Hmet|Lumoria|Chains of Promathia
Ix'aern|item|1BA 1BE|F-8, J-8, F-10, J-10||||||Altruistic Cape, Deed of Moder., Vice of Avarice
Ix'zdei|quest|1B3 1B4 1B5 1B6|H-8||||Promathia Mission 8-3: When Angels Fall||
Jailer of Faith|item|1BD|map 2, E-7, F-11, H-5, J-11||||High-Quality Euvhi Organ||Faith Baghnakhs, Faith Torque, Third Virtue
Jailer of Fortitude|item|1B7|C-7, F-13, H-4, J-13||||Ghrah M Chip||Fortitude Axe, Fortitude Torque, Second Virtue
Kf'ghrah|other|1B8 1B9|||||with Jailer of Fortitude||
Qn'aern|other|1BB 1BC|||||with Ix'aern||
Qn'zdei|own|001 002 003 004 005 006 007 008 009 00A 00B 00C 0BC 0BD 0BE 0BF||5-5|||||
@36|Empyreal Paradox|Lumoria|Chains of Promathia
Metus|other|031 032 033|||||battlefield||
Promathia|other|001 002 003 004 005 006 013 014 015 016 017 018 019 01A 01B 01C 01D 01E 01F 020 021 022 023 024 025 026 027 028 029 02A 02B 02C 02D 02E 02F 030 063 064|||||battlefield||Fettering Blade, Venery Bow, Gyve Doublet, Gyve Trousers, Laic Mantle
@39|Dynamis - Valkurm|Dynamis|Chains of Promathia
Adamantking Image|own|117 235|||||||
Arch Christelle|item|14A|G-9||||Fnd. Tome II (1), Fnd. Tome II (2), Fnd. Tome II (3), Fnd. Tome II (4)||Moepapa Ring, Moepapa Annulet, Moepapa Pendant
Avatar Idol|own|130 24E|||||||
Cirrate Christelle|item|001|G-9||||Creeper's Juju||Fnd. Tome II (1)
Fairy Ring|own|08C|J-6|20-20|||||Odorless Fungus
Goblin Statue|own|149 267|||||||
Lost Fairy Ring|item|1D8|C-7||||Nightmare Log||Moepapa Stone, Fnd. Tome II (3)
Lost Nant'ina|item|15F|G-7||||Nightmare Bud||Moepapa Medal, Fnd. Tome II (2)
Lost Stcemqestcint|item|1C7|E-7||||Nightmare Water||Moepapa Mace, Fnd. Tome II (4)
Nant'ina|own|075|J-7|20-20|||||Absorbent Moss
Stcemqestcint|own|05B|J-7|20-20|||||Redolent Root
Vanguard Backstabber|own|0ED 20D|||||||Forgotten Touch
Vanguard Bugler|own|0F5 207|||||||Forgotten Touch
Vanguard Dollmaster|own|0F6 208|||||||Forgotten Touch
Vanguard Footsoldier|own|0E6 204|||||||Forgotten Touch
Vanguard Grappler|own|0E9 20A|||||||Forgotten Touch
Vanguard Gutslasher|own|0EB 213|||||||Forgotten Touch
Vanguard Hawker|own|0EE 20E|||||||Forgotten Touch
Vanguard Impaler|own|0F2 214|||||||Forgotten Touch
Vanguard Mesmerizer|own|0F0 20B|||||||Forgotten Touch
Vanguard Neckchopper|own|0F1 206|||||||Forgotten Touch
Vanguard Pillager|own|0E7 205|||||||Forgotten Touch
Vanguard Predator|own|0E8 20C|||||||Forgotten Touch
Vanguard Trooper|own|0EA 212|||||||Forgotten Touch
Vanguard Vexer|own|0F4 211|||||||Forgotten Touch
Warchief Tombstone|own|0FE 21C|||||||
@40|Dynamis - Buburimu|Dynamis|Chains of Promathia
Adamantking Image|own|064 076 183 192|||||||
Aitvaras|own|137|J-8|20-20|||||Shadescale Heart
Alklha|own|136|J-7|20-20|||||Shadescale Talon
Apocalyptic Beast|item|001|G-7||||Revelatory Juju||Fnd. Tome II (5)
Arch Apocalyptic Beast|item|138|G-7||||Fnd. Tome II (5), Fnd. Tome II (6), Fnd. Tome II (7), Fnd. Tome II (8), Fnd. Tome II (9)||Tjukurrpa Belt, Tjukurrpa Annulet, Tjukurrpa Ring
Avatar Idol|own|089 09B 1A2 1B0|||||||
Baa Dava the Bibliophage|holder|096|H-8||||||Cagebeast Blood
Barong|own|135|G-9|20-20|||||Shadescale Femur
Doo Peku the Fleetfoot|holder|095|||||||Cagebeast Blood
Elvaansticker Bxafraff|holder|03C|||||||Cagebeast Blood
Flamecaller Zoeqdoq|holder|03B|||||||Cagebeast Blood
Gi'Bhe Fleshfeaster|holder|060|I-7||||||Cagebeast Blood
Goblin Statue|own|00F 01E 02D 148 156|||||||
Hamfist Gukhbuk|holder|04D|||||||Cagebeast Blood
Koo Rahi the Levinblade|holder|085|||||||Cagebeast Blood
Lost Aitvaras|item|262|F-10||||Nightmare Chop||Tjukurrpa Axe, Fnd. Tome II (9)
Lost Alklha|item|208|D/E-7||||Nightmare Loin||Tjukurrpa Gauntlets, Fnd. Tome II (8)
Lost Barong|item|1D0|K-9/10||||Nightmare Roast||Tjukurrpa Mantle, Fnd. Tome II (7)
Lost Stihi|item|1F0|K-8||||Nightmare Shank||Tjukurrpa Medal, Fnd. Tome II (6)
Lyncean Juwgneg|holder|04E|||||||Cagebeast Blood
Qu'Pho Bloodspiller|holder|05F|I-7||||||Cagebeast Blood
Ree Nata the Melomanic|holder|084|||||||Cagebeast Blood
Shamblix Rottenheart|holder|01A|||||||Cagebeast Blood
Stihi|own|134|I-6|20-20|||||Shadescale Skull
Te'Zha Ironclad|holder|072|||||||Cagebeast Blood
Va'Rhu Bodysnatcher|holder|071|||||||Cagebeast Blood
Vanguard Backstabber|own|038 160|||||||Forgotten Step
Vanguard Bugler|own|037 15F|||||||Forgotten Step
Vanguard Dollmaster|own|04B 16F|||||||Forgotten Step
Vanguard Footsoldier|own|042 043 167 168|||||||Forgotten Step
Vanguard Grappler|own|044 169 16A|||||||Forgotten Step
Vanguard Gutslasher|own|04A 16E|||||||Forgotten Step
Vanguard Hawker|own|035 15D|||||||Forgotten Step
Vanguard Impaler|own|039 161|||||||Forgotten Step
Vanguard Mesmerizer|own|02E 02F 157 158|||||||Forgotten Step
Vanguard Neckchopper|own|033 034 15C|||||||Forgotten Step
Vanguard Pillager|own|032 15B|||||||Forgotten Step
Vanguard Predator|own|047 16C|||||||Forgotten Step
Vanguard Trooper|own|048 049 16D|||||||Forgotten Step
Vanguard Vexer|own|030 031 159 15A|||||||Forgotten Step
Warchief Tombstone|own|041 052 166 174|||||||
Woodnix Shrillwhistle|holder|00A|||||||Cagebeast Blood
@41|Dynamis - Qufim|Dynamis|Chains of Promathia
Adamantking Image|own|029 033 03D 1A0 1AA 1B4|||||||
Antaeus|item|001|F-6||||Undying Juju||Fnd. Tome II (10)
Arch Antaeus|item|0FB|F-6||||Fnd. Tome II (10), Fnd. Tome II (11), Fnd. Tome II (12), Fnd. Tome II (13)||Aife's Annulet, Aife's Ring, Aife's Pumps
Avatar Idol|own|047 051 05B 1C8 1D2 1DC|||||||
Goblin Statue|own|065 06F 079 165 17A 183 18C|||||||
Lost Scolopendra|item|131|H-8||||Nightmare Shell||Aife's Mantle, Fnd. Tome II (12), Fnd. Tome II (11)
Lost Stringes|item|10D|I-11||||Nightmare Blood||Aife's Medal, Fnd. Tome II (11), Fnd. Tome II (12)
Lost Suttung|item|13E|H-6||||Nightmare Shard||Aife's Bow, Fnd. Tome II (13)
Scolopendra|own|087|F-8|20-20|||||Sea Monk Venom
Stringes|own|0A8|G-6|20-20|||||Perforated Wing
Suttung|own|0E5|E-5|20-20|||||Undying Moiety
Vanguard Backstabber|own|01B 158|||||||Frgtn. Journey
Vanguard Bugler|own|00F 14C|||||||Frgtn. Journey
Vanguard Dollmaster|own|010 14E|||||||Frgtn. Journey
Vanguard Footsoldier|own|002 149|||||||Frgtn. Journey
Vanguard Grappler|own|00C 154|||||||Frgtn. Journey
Vanguard Gutslasher|own|01A 14D|||||||Frgtn. Journey
Vanguard Hawker|own|018 156|||||||Frgtn. Journey
Vanguard Impaler|own|006 143|||||||Frgtn. Journey
Vanguard Mesmerizer|own|016 155|||||||Frgtn. Journey
Vanguard Neckchopper|own|017 141|||||||Frgtn. Journey
Vanguard Pillager|own|00D 14A|||||||Frgtn. Journey
Vanguard Predator|own|005 142|||||||Frgtn. Journey
Vanguard Trooper|own|00E 14B|||||||Frgtn. Journey
Vanguard Vexer|own|004 140|||||||Frgtn. Journey
Warchief Tombstone|own|00B 015 01F 148 153 15C|||||||
@42|Dynamis - Tavnazia|Dynamis|Chains of Promathia
Diabolos Club|item|004|I-5||||Herald's Juju||Fnd. Tome II (14)
Diabolos Diamond|item|003|I-5||||Herald's Juju||Fnd. Tome II (14)
Diabolos Heart|item|002|I-5||||Herald's Juju||Fnd. Tome II (14)
Diabolos Letum|item|050|I-5||||Fnd. Tome II (14), Fnd. Tome II (15), Fnd. Tome II (16), Fnd. Tome II (17)||Portus Ring, Portus Annulet, Portus Collar, Alucinor Mitts
Diabolos Nox|item|04F|I-5||||Fnd. Tome II (14), Fnd. Tome II (15), Fnd. Tome II (16), Fnd. Tome II (17)||Portus Ring, Portus Annulet, Portus Collar, Alucinor Mitts
Diabolos Somnus|item|04E|I-5||||Fnd. Tome II (14), Fnd. Tome II (15), Fnd. Tome II (16), Fnd. Tome II (17)||Portus Ring, Portus Annulet, Portus Collar, Alucinor Mitts
Diabolos Spade|item|001|I-5||||Herald's Juju||Fnd. Tome II (14)
Diabolos Umbra|item|051|I-5||||Fnd. Tome II (14), Fnd. Tome II (15), Fnd. Tome II (16), Fnd. Tome II (17)||Portus Ring, Portus Annulet, Portus Collar, Alucinor Mitts
Effigy Prototype|own|018|I-9||||||
Icon Prototype|own|03A|F-8||||||
Prototype Eye|own|084|||||||
Statue Prototype|own|04D|||||||
Tombstone Prototype|own|02C|F-10||||||
@46|Open sea route to Al Zahbi|Ferries|Treasures of Aht Urhgan
Gugru Orobon|other|006|||||fished up||Orobon Lure
Northern Piranu|other|007|||||fished up||Otori, Spagyric Nails, Orobon Lure
@47|Open sea route to Mhaura|Ferries|Treasures of Aht Urhgan
Gugru Orobon|other|006|||||fished up||Orobon Lure
Southern Piranu|other|007|||||fished up||Kugui, Spagyric Nails, Orobon Lure
@51|Wajaom Woodlands|Mamool Ja Savagelands|Treasures of Aht Urhgan
Berried Chigoe|quest|130|||||Totoroon's Treasure Hunt||Beast Blood, Phil. Stone
Chelicerata|own|04C|K-9||||||Aptant: Tachus, Aptant: Arkhe
Chigoe's Nit|other|131 132 133 134|||||with Berried Chigoe||
Dark Bugler|other|136 137 138|||||with Dark Rider||
Dark Esquire|other|139 13A 13B|||||with Dark Rider||Bomb Arm, Bomb Ash
Dark Rider||135|||||||
Gharial|own|0D0|E-8|120-120|||||Tartaglia
Gotoh Zha the Redolent|item|13E|F-5||||Sheep Botfly||Aurum Cuisses, Enkidu's Mittens, Light Grip, Naglering, Water Grip, G. Zha's Necklace
Hydra|own|0F3|F-10|2880-4320|||||Berserker's Torque, Sirius Axe, Hydra Fang
Iriz Ima|item|13D|J-8||||Senorita Pamama||Avocat Pigaches, Ferrara, Iriz Ima's Hide
Jaded Jody|own|10A|E-11/12|120-120|||||Jet Seraweels, Scogan's Knuckles, Jody's Acid
Kubool Ja's Mhuufya|item|1EB 1EC 1ED|K-9, I-9, I-8||||Unity, 2,100 accolades||Zwazo Earring, Zwazo Earring +1, Mdomo Axe, Mdomo Axe +1, Mhuufya's Coffer, Mhuufya's Beak
Percipient Zoraal Ja|other|056|||||with Zoraal Ja's Pkuucha||
Thu'ban|item|1F1 1F2 1F3|K-9, I-8, I-9||||Unity, 3,100 accolades||Habilitator, Habilitator +1, Tatena. Sune., Tatena. Sune. +1, Vim Torque, Vim Torque +1, Thu'ban's Coffer, Thu'ban's Scale
Tinnin|item|13F|J-13||||Monkey Wine||Alkalurops, Enkidu's Cap, Enkidu's Harness, Hachiryu Sune-Ate, Oracle's Cap, Shusui, Hydra Fang, Hydra Meat, Hydra Scale, Tinnin's Fang
Vulpangue|item|13C|D-10||||Hellcage Butterfly||Karura Hachigane, Sylphid Epee, Vulpangue's Wing
Zoraal Ja's Pkuucha|holder|055|I-9||Lesser Colibri|054|||Fowling Earring, Zoraal Ja's Axe
@52|Bhaflau Thickets|West Aht Urhgan|Treasures of Aht Urhgan
Berried Chigoe|quest|0D2|||||Totoroon's Treasure Hunt||Beast Blood, Phil. Stone
Chigoe's Nit|other|0D3 0D4 0D5 0D6|||||with Berried Chigoe||
Dark Bugler|other|0D8 0D9 0DA|||||with Dark Rider||
Dark Esquire|other|0DB 0DC 0DD|||||with Dark Rider||Bomb Arm, Bomb Ash
Dark Rider||0D7|||||||
Dea|item|12B|F-7||||Olzhiryan Cactus||Cletine, Oracle's Pigaches, Enkidu's Subligar, Fire Grip, Dark Grip, Dea's Horn
Emergent Elm|holder|0A8|G-6, H-7||Olden Treant|0A6|||Arborist Nails, Gloom Claymore
Harvestman|own|02C|I-9|1260-1440|||||Aptant: Bellum, Aptant: Primus
Lividroot Amooshah|item|12A|H-9||||Oily Blood||Nobushi Kyahan, Reikyo Hairpin, Amoosh.'s Tendril
Mahishasura|holder|062|G-8, H-7||Marid|061|||Veuglaire
Nis Puk|holder|0C3|map 2, H-9||Sea Puk||||Tempest Belt
Plague Chigoe|quest|0D1|I-8||||The Prankster||
@54|Arrapago Reef|Arrapago Islands|Treasures of Aht Urhgan
Bloody Bones|holder|0FF|map 2, I-6|1260-1440|Draugar Servant|0FE|||Ace's Locket, Blackjack
Bukki|quest|1B2 28A|map 2, K-10||||The Die Is Cast||
Dimgruzub|item|1DB 1DE 1E1|G-8, I-10||||Voidwatch: Amber stratum abyssite, Voidstone||Aluh Jambiya, Ghadhab Nails, F.Abjuration: Lg., C.Abjuration: Hn., T.Abjuration: Hn., Riftsand, Crystal Petrifact
Euryale|own|128|I-6||||||Lyft Jambiya
Giant Orobon|other|006|||||fished up||Orobon Lure
Lamia Exon|other||||||with Medusa||
Lamia No.19|own|1D4|E-11, F-9||||||Templar Mace, Exorcist Hose
Lamia Palace Guard|other||||||archaic mirror||
Lamie No.7|own|078|map 2, E-10||||||Corsair's Scimitar
Lamie No.8|own|051|map 2, I-10||||||Mrc. Turban
Lamie No.9|own|156|map 3, J-6|4320-4320|||||Evoker's Gages
Lil' Apkallu|item|1D7|I-9||||Greenling||Hakke Habaki, Numerist Pumps, Lil' Apkallu's Egg
Medusa|own|1CE|map 3, G-5|60-60|||||Mrc. Dastanas, Medusa's Armlet
Merrow No.5|own|0A0|map 2, F-6|2880-4320|||||Volunteer's Nails
Nuhn|item|1DA|map 3, G-6||||Rose Scampi||Enkidu's Mittens, Light Grip, Oninohocho, Oracle's Pigaches, Wind Grip, Nuhn's Esca
Ornery Orobon|quest|1D3|map 2, E-11||||The Art of War||
Velionis|item|1D8|G-11||||Golden Teeth||Corsair's Belt, White Joker
Zareehkl the Jubilant|item|1D9|map 2, I-10||||Merrow No. 11 Molting||Zareehkl Jambiya, Zareehkl Scythe, Zrkl.'s Neckpiece
@55|Ilrusi Atoll|Arrapago Islands|Treasures of Aht Urhgan
D5J2-MERROW|other|069 06A|||||battlefield||
D5R3-MERROW|other|067 068|||||battlefield||
D5S1-MERROW|other|06B 06C|||||battlefield||
K22B6-LAMIA|other|061 062|||||battlefield||
K22H3-LAMIA|other|063 064|||||battlefield||
K22P2-LAMIA|other|065 066|||||battlefield||
@57|Talacca Cove|Arrapago Islands|Treasures of Aht Urhgan
Giant Orobon|other|006|||||fished up||Orobon Lure
Medusa|other|0A3 0A8 0AD|F-6||||battlefield||
Valkeng|other|01F 020 021 0E7|||||battlefield||
@58|Silver Sea route to Nashmau|Ferries|Treasures of Aht Urhgan
Orobon|other|006|||||fished up||Orobon Lure
Proteus|other|011|||||fished up||Phantom Fleuret, Shark Necklace
@59|Silver Sea route to Al Zahbi|Ferries|Treasures of Aht Urhgan
Almighty Apkallu||011|||||||Birdman Cape, Skanda Boots
Orobon|other|006|||||fished up||Orobon Lure
@61|Mount Zhayolm|Halvung Territory|Treasures of Aht Urhgan
Anantaboga|item|191|E-6||||Raw Buffalo||Hacchonenbutsu, Trilling Dagger, Anantaboga's Heart
Ancient Bombs|quest|18E|||||Totoroon's Treasure Hunt||Mythril Ore
Brass Borer|item|18F|I-7||||Shadeleaf||Lion Tamer, Ritterhentzes, B. Borer's Cocoon
Cerberus|own|182|I-8|2880-4320|||||Algol, Cerberus Claw, Cerberus Hide, Cerberus Meat
Chary Apkallu|own|09C|K-8||||||Aptant: Arkhe, Aptant: Ishis
Claret|item|190|J-8||||Pectin||Almah Torque, Kerykeion, Claret Globule
Dark Bugler|other|184 185 186|||||with Dark Rider||
Dark Esquire|other|187 188 189|||||with Dark Rider||Bomb Arm, Bomb Ash
Dark Rider||183|||||||
Energetic Eruca|holder|18A|H-9, I-10||Magmatic Eruca|04A|||Astral Staff, Hanzo Tekko, Silk Thread
Fahrafahr the Bloodied|holder|06F|G-7||Hilltroll Puppetmaster||||Lyft Ferule
Garfurlar the Rabid|other|18C|H-8||||besieged||Genie Gages, Trance Belt
Garharlor the Unruly|other|18B|H-8||||besieged||Genie Gages, Trance Belt
Garhorlur the Brutal|other|18D|H-8||||besieged||
Giant Orobon|other|006|||||fished up||Orobon Lure
Grand Grenade|item|1AD 1AE 1AF|D-5, C-6, E-7||||Unity, 2,400 accolades||Loxotic Mace, Loxotic Mace +1, Seething Bomblet, Seeth. Bomblet +1, G. Grenade's Coffer, G. Grenade's Ash, Beitetsu
Ignamoth|holder|15F|||Wamoura|15E|||Octant
Khromasoul Bhurborlor|item|192|G-7/8||||Vinegar Pie||Dark Grip, Enkidu's Subligar, Oracle's Gloves, Ice Grip, Simba Buckler, Bblr.'s Vambrace
Sarama|item|1B0 1B1 1B2|D-5, C-6, E-7||||Unity, 3,100 accolades||Montante, Montante +1, Tanmogayi, Tanmogayi +1, Tatena. Haidate, Tatena. Haidate +1, Sarama's Coffer, Sarama's Hide
Sarameya|item|19D|I-12||||Buffalo Corpse||Aurum Armet, Foolkiller, Hachiryu Haidate, Oracle's Cap, Oracle's Robe, Pachipachio, Cerberus Claw, Cerberus Hide, Cerberus Meat, Sarameya's Hide
Troll Speculator|quest|122|L-6||||Finding Faults||
Vanasarvik|item|19E 1A3 1A8|M-6, J-8, L-8||||Voidwatch: Amber stratum abyssite, Voidstone||Aredan Earring, Seiokona Beret, L.Abjuration: Hn., S.Abjuration: Hn., Ormolu Ingot, Riftsand, Crystal Petrifact
@62|Halvung|Halvung Territory|Treasures of Aht Urhgan
Achamoth|item|1B0|G-4||||Rock Juice||Aurum Sabatons, Ice Grip, Oracle's Braconi, Organics, Thunder Grip, Acham.'s Antenna
Achamoth Nympha|other|1B3 1B4|||||Achamothcampa turns into it when left alone||
Achamothcampa|other|1B1 1B2|||||with Achamoth||
Big Bomb|item|0E9|map 2, I-8||||Smoky Flask||Fire Bomblet, Horrent Mace
Copper Borer|own|034|I-13||||||Wyg. Klt. Mantle
Dextrose|item|1AE|map 2, J-6||||Granulated Sugar||Achilles' Spear, Ruby Seraweels, Dextrose's Blubber
Dorgerwor the Astute|own|13A|I-6|1440-4320|||||Mrc. Mantle
Farlarder the Shrewd|own|139|D-8||||||Mrc. Subligar
Flammeri||090|C/H-7||||||Musanto
Gurfurlur the Menacing|own|1A8|map 2, K-11|1260-1440|||||Mercenary's Ring, Jotnar Ring, Gurfurlur's Helmet
Hilltroll Mirror Guard|other||||||with Archaic Mirror||
Kirlirger the Abhorrent|own|116|map 2, H-6||||||Mercenary's Boots
Mythril Mouth Monamaq|own|110|map 2, H-9||||||Volunt. Earring
Reacton|item|1AF|H-6||||Bone Charcoal||Magic Strap, Reacton Arm, Reacton's Ashes
Troll Mythril Guard||111 112|H-9||||||
Woodtroll Mirror Guard|other|199 19B 19D 19F 1A1 1A3 1A5 1A7|||||with Archaic Mirror||
@63|Lebros Cavern|Halvung Territory|Treasures of Aht Urhgan
Jorporbor the Hellraker|item|08A|||||Operation: Black Pearl||
@64|Navukgo Execution Chamber|Halvung Territory|Treasures of Aht Urhgan
Valkeng|other|023 025 027 05F|||||battlefield||
Watch Wamoura|other|001 003 005|||||battlefield||
@65|Mamook|Mamool Ja Savagelands|Treasures of Aht Urhgan
Carpophagous Puk|quest|1A8|G-8||||The Art of War||
Chamrosh|item|1AF|J-10||||Floral Nectar||Dragoon's Earring, Erato's Cape, Chamrosh's Beak
Darting Kachaal Ja|own|118|map 2, I-8|1440-4320|||||Volunteer's Belt
Devout Radol Ja|own|04C|I-7|1440-4320|||||Volunteer's Khud
Dragonscaled Bugaal Ja|own|0AA|D/E-7|1440-4320|||||Beast Bazubands
Firedance Magmaal Ja|holder|143|F-8||Watch Wyvern|13A 13D|||Lyft Hexagun
Gulool Ja Ja|own|1A3||60-60|||||Volunteer's Ring, Ja Ja's Chestplt.
Hundredfaced Hapool Ja|own|0D1 0D2 0D3 0D4 0D5|F-8|1440-4320|||||Ryumon
Iriri Samariri|item|1B0|F-7||||Samariri Corpsehair||Paddock Trousers, Toad Mittens, Iriri Samariri's Hat
Mamool Ja|quest|19F|E-8||||Two Horn the Savage||
Mamool Ja Chamberlain|other|1A4 1A5|||||with Gulool Ja Ja||
Mamool Ja Conservator|other||||||with Archaic Mirror||
Mamool Ja Palatine|other|1A6 1A7|||||with Gulool Ja Ja||
Mamool Ja Treasurer|other|190 192 194 196 198 19A 19C 19E|||||with Archaic Mirror||
Tyrannobugard||0AB 0AC 0AD|D-7, E-7||||||
Venomfang||00A|L-9||||||Aptant: Tachus, Aptant: Pera
Yalungur|item|1B5 1BB 1C1|I-7, J-8, L-8||||Voidwatch: Amber stratum abyssite, Voidstone||Ereptor Lance, Gardyloo Trousers, C.Abjuration: Hn., F.Abjuration: Hn., Riftsand, Crystal Petrifact
Zizzy Zillah|holder|062|I-9||Ziz|061|||Fencing Bracers, Namikirimaru
@66|Mamool Ja Training Grounds|Mamool Ja Savagelands|Treasures of Aht Urhgan
Chigoe|other|081 082 0AE 0AF 0B0|||||battlefield||
@67|Jade Sepulcher|Mamool Ja Savagelands|Treasures of Aht Urhgan
Shadowhand Kajeel Ja|other|01C 022 028|||||battlefield||
Whitetattoo Rahool Ja|other|01E 024 02A|||||battlefield||
@68|Aydeewa Subterrane|Mamool Ja Savagelands|Treasures of Aht Urhgan
Bluestreak Gyugyuroon|holder|19C|map 3, J-8, I/J-9||Qiqirn Archaeologist|0D3|||Qiqirn Collar, Peacemaker
Chigre|item|1BA|map 2, E-8||||Spoilt Blood||Blood Ring, Insect Ring, Chigre
Crystal Eater|item|19B|||||||Brigand's Mask, Rapture Earring
Lizardtrap|own|18C|G-8|120-130|||||Fenrir's Crown
Morta|item|1BB 1C2 1C9|||||Voidwatch: Amber stratum abyssite II, Voidstone||Aytanri, Gibbous Axe, Hedera Cotehardie, Kudzu Aketon, Belladonna Sap, C.Abjuration: Lg., F.Abjuration: Lg., L.Abjuration: Lg., S.Abjuration: Lg., T.Abjuration: Lg., Heavy Metal, Riftcinder, Riftdross, Crystal Petrifact
Nosferatu|item|19D|map 2, F-9||||Pure Blood||Aurum Gauntlets, Earth Grip, Enkidu's Leggings, Labrys, Wind Grip, Nosferatu's Claw
Nosferatu Bats|other|19E 19F 1A0|||||with Nosferatu||
Nosferatu Murk|other|1A4 1A5 1A6|||||with Nosferatu||
Nosferatu Wolf|other|1A1 1A2 1A3|||||with Nosferatu||
Pandemonium Warden|item|1A7 1A8|map 7, K-6||||Pandemonium Key||Dorje, Hachiryu Haramaki, Nanatsusaya, Shlng. Baghnakhs, Cerberus Claw, Cerberus Hide, Khimaira Horn, Khimaira Mane, Hydra Fang, Hydra Scale, Mulcibar's Scoria
Tumult Curator|item|1D0 1D1 1D2 1D3 1D4 1D5 1D6 1D7 1D8 1D9 1DA 1DB 1DC 204 205 206 207 208 209 20A 20B 20C 20D 20E 20F 210 238 239 23A 23B 23C 23D 23E 23F 240 241 242 243 244|map 2, J-9, K-7, L-8||||Unity, 4,100 accolades||Comeuppances, Comeuppances +1, Contemplator, Contemplator +1, Tatena. Haramaki, Tatena. Harama. +1, Tumult's Coffer, Mulcibar's Scoria, Tumult's Blood
@69|Leujaoam Sanctum|Arrapago Islands|Treasures of Aht Urhgan
Coney|other|033 034 035 036 037 038 039 03A 03B 03C 03D 03E 03F 040 041 042 043 044 045 046|||||battlefield||
@72|Alzadaal Undersea Ruins|Ruins of Alzadaal|Treasures of Aht Urhgan
Armed Gears|item|032|map 5, G/H-11||||Ferrite||Aurum Sabatons, Earth Grip, Oracle's Gloves, Thunder Grip, Tomoe, A. Gears' Fragment
Boompadu|own|005|map 5, I-7|120-150|||||Surge Subligar
Cheese Hoarder Gigiroon|item|02C|map 5, F-8||||Rodent Cheese||Armadillo Cuisses, Beast Slayer, Gigiroon's Cape
Cookieduster Lipiroon|holder|016|map 5, E/F-8||Qiqirn Goldsmith|00E 014|||Lyft Crossbow
Nepionic Soulflayer|quest|001|G-7||||Transformations||
Ob|item|02B|map 10, G-7||||Cog Lubricant||Guignol Earring, Ob's Arm, Attuner, Barrier Module II, Coiler, Disruptor, Drum Magazine, Equalizer, Eraser, Mana Channeler, Percolator, Smoke Screen, Steam Jacket, Tact. Processor, Target Marker, Vivi-Valve
Oupire|own|02A|map 5, I-10|240-300|||||Narigitsune, Ebur Pigment
Vidmapire|item|034 035 036|map 5, F-7, F-10, I-10||||Unity, 2,400 accolades||Raicho, Raicho +1, Fi Follet Cape, Fi Follet Cape +1, Vidmapire's Coffer, Vidmapire's Claw
Wulgaru|item|033|map 5, G-6||||Opalus Gem||Hissho Hachimaki, Riot Shield, Wulgaru's Head
@75|Bhaflau Remnants|Ruins of Alzadaal|Treasures of Aht Urhgan
Chigoe|other|115 116 117 118 119|||||battlefield||
@76|Silver Sea Remnants|Ruins of Alzadaal|Treasures of Aht Urhgan
Don Poroggo|item|09C|||||Zhayolm Card||Enyo's Brstplate, Nemain's Robe
@78|Hazhalm Testing Grounds|Arrapago Islands|Treasures of Aht Urhgan
Odin|other|236 256 294|||||battlefield||Hofud, Valkyrie's Fork, Valhalla Helm, Valhalla Brstplate
@79|Caedarva Mire|Arrapago Islands|Treasures of Aht Urhgan
Aynu-kaysey|own|12B|H-8|120-240|||||Cinquedea
Brekekekex|item|195 19E 1A7|F-11, I-9, I-11||||Voidwatch: Amber stratum abyssite, Voidstone||Punishing Gloves, Slipor Sash, L.Abjuration: Lg., S.Abjuration: Lg., T.Abjuration: Lg., Riftsand, Crystal Petrifact
Caedarva Toad|quest|159|||||The Wayward Automaton||
Dark Bugler|other|151 152 153|||||with Dark Rider||
Dark Esquire|other|154 155 156|||||with Dark Rider||
Dark Rider||150|||||||
Experimental Lamia|item|191|F-7||||Myrrh||Aurum Cuisses, Earth Grip, Enkidu's Leggings, Mekki Shakki, Water Grip, Ex. Lamia Armband
Khimaira|own|18D|map 4, I-7|2880-4320|||||Hauteclaire, Seveneyes, Khimaira Horn, Khimaira Mane, Khimaira Tail
Lamia Deathdancer|quest|14F|I-7||||Finding Faults||
Lamia No.27|quest|15C 24D|K-8||||Not Meant to Be||
Mahjlaef the Paintorn|item|190|H-7||||Exorcism Treatise||Aurum Gauntlets, Fire Grip, Legion Scutum, Oracle's Braconi, Thunder Grip, Mahjlaef's Staff
Merrow Shadowdancer|other|192|||||with Experimental Lamia||
Moshdahn|quest|15D|K-8||||Not Meant to Be||
Peallaidh|holder|157|J-9||Wild Karakul|049|||Nightmare Gloves
Ravin Raven|quest|15B|||||Totoroon's Treasure Hunt||Elm Log
Shedu|item|1B0 1B1 1B2|map 4, H-7, G-8, I-7||||Unity, 3,100 accolades||Flyssa, Flyssa +1, Septoptic, Septoptic +1, Tatena. Gote, Tatena. Gote +1, Shedu's Coffer, Shedu's Mane
Tyger|item|18F|H-8||||Singed Buffalo||Antares, Aurum Armet, Aurum Cuirass, Enforcer, Enkidu's Cap, Hachiryu Kote, Khimaira Horn, Khimaira Mane, Khimaira Tail, Tyger's Tail
Verdelet|item|18E|J-6||||Mint Drop||Muse Tariqah, Solitaire Cape, Verdelet's Wing
Vidhuwa the Wrathborn||166|G/H-8||||||Lyft Scythe
Zikko|item|158|map 2, G-10||||Weight||Templar Hammer, Immortal's Sash
@80|Southern San d'Oria [S]|The Ronfaure Front|Wings of the Goddess
Jagidbod of Clan Reaper|other|0AA|||||battlefield||
@81|East Ronfaure [S]|The Ronfaure Front|Wings of the Goddess
Ancilla Beetle||179 17A 17B 17C 17D 17E|I-9||||||
Capricornus|item|189|||||Voidwalker: Colorful abyssite||Fierce Belt
Cottus|item|2D6 2D7 2D8|G-10, H-5, I-6||||Voidwatch: Crimson stratum abyssite, Voidstone||Roller's Ring, Crystal Petrifact
Dark Ixion|own|177|||||||Azoth, Ixion Cape, Ixion Cloak, Dark Ixion Horn, Dark Ixion Tail
Faygorger Ram|other|180 181|||||with Faytrapper Vashgash||
Faygorger Sheep|other|182 183 184 185|||||with Faytrapper Vashgash||
Faytrapper Vashgash|quest|17F|||||Succor to the Sidhe||
Goblin Picaroon|own|16E 16F 170 171 172 173|||||||
Goblintrap|holder|130|G-10||Battrap||||Wilhelm's Earring
Jagidbod of Clan Reaper|other|216|||||battlefield||
Krabkatoa|item|187|||||Voidwalker: Blue abyssite||Acubens Helm, Karka Ring, Krabkatoa Shell, Igneous Barnacle
Melusine|own|09B|K-5||||||Ebon Pigment, Furia Pigment
Myradrosh|own|0F3|I-9||||||Restorer Cloak
Orcish Guard|other|175 176|||||with Orcish Transporter||
Orcish Transporter|other|174|||||||
Quagmire Pugil|item|18A 18B 18C 18D|||||Voidwalker: Clear abyssite||
Queenbug||178|I-9||||||
Sandworm|own|16D|||||||
Skogs Fru|holder|15A|H-10||Ladybug|114 13A 13B 13C|||Ecphoria Ring
Sunderclaw|item|18E 18F 190 191|||||Voidwalker: Clear abyssite||
Yacumama|item|188|||||Voidwalker: Colorful abyssite||Backlash Torque
Yilbegan|item|186|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@82|Jugner Forest [S]|The Norvallen Front|Wings of the Goddess
Boll Weevil|own|0F4|K-9||||||Nasatya's Ring
Capricornus|item|194|||||Voidwalker: Colorful abyssite||Fierce Belt
Dark Ixion|own|17C|||||||Azoth, Ixion Cape, Ixion Cloak, Dark Ixion Horn, Dark Ixion Tail
Drumskull Zogdregg|holder|125|I/J-10||Orcish Veteran||||Aptant: Secan, Aptant: Geoc
Greater Gnole|item|17E 17F 180 181 182 183|E-11||||Red-labeled crate||
Jagidbod of Clan Reaper|other|221|||||battlefield||
Kholomodumo|item|2E2 2E3 2E4|F-9, I-7, J-5||||Voidwatch: Crimson stratum abyssite III, Voidstone||Genesis Locket, Genesis Shield, Kholomo. Hide, Crystal Petrifact
Krabkatoa|item|192|||||Voidwalker: Blue abyssite||Acubens Helm, Karka Ring, Krabkatoa Shell, Igneous Barnacle
Quagmire Pugil|item|195 196 197 198|||||Voidwalker: Clear abyssite||
Sunderclaw|item|199 19A 19B 19C|||||Voidwalker: Clear abyssite||
Voirloup|own|057|G-9||||||Lyft Sainti
Vulkodlac|item|177|H-11||||Gnole Pellets||Sothic Rope
Yacumama|item|193|||||Voidwalker: Colorful abyssite||Backlash Torque
Yilbegan|item|191|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
Zmag Ognjeni Vuk|item|17D|E-11||||Red-labeled crate||
@83|Vunkerl Inlet [S]|The Derfland Front|Wings of the Goddess
Big Bang|holder|0A5|E/F-10||Ignis Djinn|0A3 0A4|||Aptant: Bellum
Gaunab|item|2C3 2C4 2C5|F-5, G-8, G-13||||Voidwatch: White stratum abyssite VI, Starlight Voidwatcher's emblem, Voidstone||Athos's Chapeau, Ogier's Breeches, Stoertebeker, Riftsand, Crystal Petrifact
Jagidbod of Clan Reaper|other|203|||||battlefield||
Judgmental Julika|own|0EE|G-13|150-150|||||Creve-coeur
Pallas|holder|042|K-6||Gigas Helmsman|039 03E|||Pallas's Shield, Pallas's Bracelets
Procrustes||171|G-4||||||
Warabouc|own|06F|I-9|120-120|||||Aptant: Geoc, Aptant: Aecus
@84|Batallia Downs [S]|The Norvallen Front|Wings of the Goddess
Aither|item|1B3|||||Voidwalker: Clear abyssite||
Beorht|item|1B8|||||Voidwalker: Clear abyssite||
Burlibix Brawnback|holder|077|G-5||Goblin Blastmaster|076|||Sortie Ring
Chaneque|own|14A|I-9|90-120|||||Birdbanes
Dark Ixion|own|1A1|||||||Azoth, Ixion Cape, Ixion Cloak, Dark Ixion Horn, Dark Ixion Tail
Deorc|item|1B4|||||Voidwalker: Clear abyssite||
Eorthe|item|1B5|||||Voidwalker: Clear abyssite||
Habergoass|holder|143|I-10||Ba||||Kyoshu Kyahan
Jagidbod of Clan Reaper|other|23F|||||battlefield||
La Velue|holder|128|G/H-7/8|60-60|Smilodon|112|||Amakura
Lacus|item|1BA|||||Voidwalker: Clear abyssite||
Pruina|item|1B7|||||Voidwalker: Clear abyssite||
Puretos|item|1B6|||||Voidwalker: Clear abyssite||
Sandworm|own|19D|||||||
Scythefang Liger||1A2|K-7||||||
Skuld|item|1B2|||||Voidwalker: Colorful abyssite||Veela Cape
Taweret|item|301 302 303|G-8, I-9, J-10||||Voidwatch: White stratum abyssite, Voidstone||Castellan's Shield, Justiciar's Torque, Silver Mirror, Crystal Petrifact
Thunor|item|1B9|||||Voidwalker: Clear abyssite||
Tusked Tigon||1A3 1A4 1A5 1A6 1A7 1A8|K-7||||||
Urd|item|1B1|||||Voidwalker: Colorful abyssite||Choreia Earring
Verthandi|item|1B0|||||Voidwalker: Yellow abyssite||Veela Ring, Verthandi's Gem, Ethereal Squama, Eye of Verthandi
Yilbegan|item|1AF|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@85|La Vaule [S]|The Norvallen Front|Wings of the Goddess
Agrios|own|11F|I-6|120-240|||||Sparth, Iwatsubute, Oak Strongbox
All-seeing Onyx Eye|own|11D|J-11|120-240|||||Namioyogi, Mirror Tiara, Evrgrn. Strongbox
Ashmaker Gotblut|holder|04C|K-9||Orcish Augur|04A|||Marabout Sandals
Cogtooth Skagnogg|own|11E|I-9|120-240|||||Llwyd's Clogs, Murderer, Holly Strongbox
Coinbiter Cjaknokk|own|116|F-6|120-240|||||Bandolero Scarf, Merveilleuse, Maple Strongbox
Draketrader Zlodgodd|own|117|G-7|120-240|||||Skystrider, Orca Strap, Magn. Strongbox
Falsespinner Bhudbrodd|own|120|E-8|120-240|||||Rainmaker, Elm Strongbox
Feeblescheme Bhogbigg|own|118|E-10|120-240|||||Catalyst, Viator Cape, Beech Strongbox
Hawkeyed Dnatbat|holder|039|L-9||Orcish Bowshooter||||Grand Crossbow
Jagidbod of Clan Reaper|other|1BD|||||battlefield||
Rugaroo|own|121|H-10|120-300|||||Danzo Tekko, Vendetta, Willow Strongbox
Shatterskull Mippdapp|holder|076|G-6||||||Kensei Sitabaki
@88|North Gustaberg [S]|The Gustaberg Front|Wings of the Goddess
Ankabut|holder|029|L-7|60-480|Huge Spider||||Tsugumi
Blobdingnag|item|196|||||Voidwalker: Orange abyssite||Blobnag Ring, Beguiling Collar, Muculent Ingot, Baby Blobdingnag
Globster|item|1A3 1A4 1A5 1A6|||||Voidwalker: Clear abyssite||
Gloomanita|holder|09D|G/H-6|60-60|Coppercap|09C||a|Viperine Pick
Goblin Picaroon|own|17A 17B 17C 17D 17E 17F|||||||
Ground Guzzler|item|19F 1A0 1A1 1A2|||||Voidwalker: Clear abyssite||
Lamprey Lord|item|19E|||||Voidwalker: Colorful abyssite||Hirudinea Earring
Olgoi-Khorkhoi|own|0C3|J-4||||||Poppet Katars
Peaseblossom|own|138|E-10||||||Ebon Pigment, Furia Pigment
Pixie Impaler|other|18B 18C 18D 18E 18F 190 191 192 193 194|||||with Stabnix Skewerfinger||
Quadav Guard|other|181 182|||||with Quadav Transporter||
Quadav Transporter|other|180|||||||
Sandworm|own|179|||||||
Shoggoth|item|19D|||||Voidwalker: Colorful abyssite||Jinx Ampulla
Stabnix Skewerfinger|quest|18A|||||Succor to the Sidhe||
Ushumgal|item|2E8 2E9 2EA|F-10, K-6, M-8||||Voidwatch: Indigo stratum abyssite, Voidstone||Accursed Belt, Crystal Petrifact
Yilbegan|item|195|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@89|Grauberg [S]|The Gustaberg Front|Wings of the Goddess
Dark Ixion|own|160|H-11||||||Azoth, Ixion Cloak, Ixion Cape
Kotan-kor Kamuy|holder|0CA|G-7||Grauberg Hippogryph|0C6 0C7 0C8 0CB 0CC 0CD 0CE 0CF|||Cradle Horn
Migratory Hippogryph|quest|15C|F-5||||The Unfinished Waltz||
Ocythoe|item|2B1 2B2 2B3|D-14, G-7, G-11||||Voidwatch: White stratum abyssite VI, Starlight Voidwatcher's emblem, Voidstone||Rubeus Bandeau, Athos's Tights, Patientia Lance, Riftsand, Crystal Petrifact
Quadav Guard|other|15E 15F|||||with Quadav Transporter||
Quadav Transporter|other|15D|||||||
Ru'Bha Stonewall|quest|168|||||Succor to the Sidhe||
Sarcopsylla|own|070|G/H-10|120-120|||||Morana Pigaches
Scitalis|holder|0DB|F-9||Ajattara|0DA|||Saurian Helm
Sentinel Wivre|other|169 16A 16B 16C|||||with Ru'Bha Stonewall||
Vasiliceratops|holder|07D|H-13, I-12/13||Wivre||||Lyft Voulge
@90|Pashhow Marshlands [S]|The Derfland Front|Wings of the Goddess
Blobdingnag|item|13A|||||Voidwalker: Orange abyssite||Blobnag Ring, Beguiling Collar, Muculent Ingot, Baby Blobdingnag
Croque-mitaine|own|06D|I-7||||||Aptant: Tachus, Aptant: Haelan
Globster|item|147 148 149 14A|||||Voidwalker: Clear abyssite||
Groot Slang||127|G-8||||||
Ground Guzzler|item|143 144 145 146|||||Voidwalker: Clear abyssite||
Kinepikwa|item|123|G-10||||Peiste Pellets||Taster's Cape
Lamprey Lord|item|142|||||Voidwalker: Colorful abyssite||Hirudinea Earring
Melancholic Moira|item|28E 28F 290|E-10, J-8, K-5||||Voidwatch: Indigo stratum abyssite III, Voidstone||Anger Bomblet, Appetence Crown, Moira's Molar, Crystal Petrifact
Nommo|holder|09C|G-6||Lou Carcolh|097|||Lyft Lance
Poison Peiste||128 129 12A 12B 12C 12D|G-8||||||
Shoggoth|item|141|||||Voidwalker: Colorful abyssite||Jinx Ampulla
Sugaar|holder|00B|E-11||Virulent Peiste|006 007 008 009 00A|||Aoide's Pumps
Yilbegan|item|139|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@91|Rolanberry Fields [S]|The Derfland Front|Wings of the Goddess
Agathos|item|2CD 2CE 2CF|E-10, F-8, G-7||||Voidwatch: White stratum abyssite, Voidstone||Kaikias' Cape, Eurus' Ledelsens, Silver Mirror, Crystal Petrifact
Aither|item|183|||||Voidwalker: Clear abyssite||
Beorht|item|188|||||Voidwalker: Clear abyssite||
Dark Ixion|own|171|||||||Azoth, Ixion Cape, Ixion Cloak, Dark Ixion Horn, Dark Ixion Tail
Delicieuse Delphine|holder|148|F-11||Ochu|147|||Stimulus Sabots
Deorc|item|184|||||Voidwalker: Clear abyssite||
Dyinyinga|holder|05F|J-9||Scabrous Slug|05E|||Mahant Sandals
Eorthe|item|185|||||Voidwalker: Clear abyssite||
Erle|holder|081|G-8||Death Jacket||||Courser's Pugio
Lacus|item|18A|||||Voidwalker: Clear abyssite||
Lamina|own|022|I-5|90-120|||||Kusha's Ring
Pruina|item|187|||||Voidwalker: Clear abyssite||
Puretos|item|186|||||Voidwalker: Clear abyssite||
Sandworm|own|16D|||||||
Sapphirine Quadav|own|14C 155|||||||Dnc. Testimony, Barsleep, Paralyze, Protectra, Sneak, Quadav Backplate
Skuld|item|182|||||Voidwalker: Colorful abyssite||Veela Cape
Thunor|item|189|||||Voidwalker: Clear abyssite||
Urd|item|181|||||Voidwalker: Colorful abyssite||Choreia Earring
Verthandi|item|180|||||Voidwalker: Yellow abyssite||Veela Ring, Verthandi's Gem, Ethereal Squama, Eye of Verthandi
Yilbegan|item|17F|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@92|Beadeaux [S]|The Derfland Front|Wings of the Goddess
Ba'Tho Mercifulheart|holder|064|H-6||Adaman Quadav|063|||Moliones's Sickle, H. Qdv. Chestplate
Blifnix Oilycheeks|own|13C|map 2, G-7||||||Goblin Cracker, Amanokakoyumi, Iron Letterbox
Bres|own|135|map 2, K-8||||||Emissary Boots, Useshi, Brass Letterbox
Da'Dha Hundredmask|holder|093|H-10||Gold Quadav|094|||Patrician's Cuffs
Di'Zho Spongeshell|own|136|E-10||||||Balisarde, Patriot's Ring, Shakudo Letterbox
Ea'Tho Cruelheart|holder|015|F/G-9||Adaman Quadav|014|||Moliones's Ring
Ga'Lhu Nevermolt|own|134|K-8/9||||||Terror Shield, Sinfender, Bronze Letterbox
Mu'Nhi Thimbletail|own|138|M-6||||||Demagogue's Sash, Farseer, Pig Iron Letterbox
Observant Zekka|own|137|map 2, J-6||||||Kebbie, Piper's Torque, Paktong Letterbox
Ra'Dha Scarscute|own|143|H-9||||||Fleetwing, Louhi's Mask, Wrt. Irn. Letterbox
Va'Gho Bloodbasked|own|142|I-7||||||Malagigi's Trousers, Osoraku, Cst. Irn. Letterbox
@93|Ruhotz Silvermines|The Gustaberg Front|Wings of the Goddess
Guivre||03A|||||||Black Tathlum, Zahak's Mail, Guivre's Skull
Lambton Worm||03B|||||||Fragarach, Ancient Torque, Mrgn. Cotehardie, Venomous Claw
@95|West Sarutabaruta [S]|The Sarutabaruta Front|Wings of the Goddess
Belladonna|own|069|G-7/8|90-100|||||Virtuoso Belt
Cosmos Cocora|item|18B|G-10||||Green-labeled crate||
Cosmos Stamen|item|18C 18D 18E 18F 190 191|G-10||||Green-labeled crate||
Dark Ixion|own|18A|||||||Azoth, Ixion Cape, Ixion Cloak, Dark Ixion Horn, Dark Ixion Tail
Farruca Fly|item|1B1|||||Voidwalker: Colorful abyssite||Alert Ring
Goblin Picaroon|own|181 182 183 184 185 186|||||||
Jeduah|holder|0CF|I-10||Tiny Lycopodium|0CE|||Anthos Xiphos
Jyeshtha|item|1B2|||||Voidwalker: Colorful abyssite||Fatality Belt
Orcus|item|1B0|||||Voidwalker: Brown abyssite||Corneus Ring, Bobcat Belt, Kidney Stone, Orcus Mandible
Pancimanci|item|309 30A 30B|E-10, H-5, I-11||||Voidwatch: Jade stratum abyssite, Voidstone||Impatiens, Crystal Petrifact
Raker Bee|item|1B7 1B8 1B9 1BA|||||Voidwalker: Clear abyssite||
Ramponneau|holder|171|I-9/10|90-90|Toad|16D|||Summoning Belt
Rummager Beetle|item|1B3 1B4 1B5 1B6|||||Voidwalker: Clear abyssite||
Sandworm|own|180|||||||
Tiffenotte|own|14D|G-5||||||Furia Pigment, Ebon Pigment
Yilbegan|item|1AF|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@96|Fort Karugo-Narugo [S]|The Sarutabaruta Front|Wings of the Goddess
Amaranth||0DA|E-9||||||
Dark Ixion|own|0D9|||||||Azoth, Ixion Cape, Ixion Cloak, Dark Ixion Horn, Dark Ixion Tail
Demoiselle Desolee|holder|089|G/H-4/5||Dragonfly||||Aptant: Bellum
Emela-ntouka|own|0A2|H-6|90-120|||||Avis
Honey Fly||0DB 0DC 0DD 0DE 0DF 0E0|E-9||||||
Kalasutrax|item|23C 23D 23E|D-12, I-11, K-8||||Voidwatch: White stratum abyssite VI, Starlight Voidwatcher's emblem, Voidstone||Ogier's Helm, Rubeus Spats, Kakesu, Riftsand, Crystal Petrifact
Kirtimukha|holder|043|I-10||Rafflesia|042|||Kogitsunemaru
Ratatoskr|holder|02B|H-10/11|60-60|Vorpal Bunny||||Ratatoskr Pelt
@97|Meriphataud Mountains [S]|The Aragoneu Front|Wings of the Goddess
Akupara|item|2D2 2D3 2D4|D-5, E-4, H-11||||Voidwatch: Jade stratum abyssite III, Voidstone||Scuta Cape, Deluxe Animator, Akupara Shell, Crystal Petrifact
Bloodlapper|item|169|L-11||||Gnat Pellets||Vicious Mufflers
Brummbar||16D|I-8||||||
Brummer||16E 16F 170 171 172 173|I-8||||||
Centipedal Centruroides|holder|0B5|H-9||Mountain Scolopendrid|0B4|||Lyft Tabar
Farruca Fly|item|17C|||||Voidwalker: Colorful abyssite||Alert Ring
Hemodrosophila|holder|09A|E-7||Gnat||||Atesh Pole
Jyeshtha|item|17D|||||Voidwalker: Colorful abyssite||Fatality Belt
Muq Shabeel|own|021|K-4|90-90|||||Aptant: Fyrst, Aptant: Haelan
Orcus|item|17B|||||Voidwalker: Brown abyssite||Corneus Ring, Bobcat Belt, Kidney Stone, Orcus Mandible
Raker Bee|item|182 183 184 185|||||Voidwalker: Clear abyssite||
Rummager Beetle|item|17E 17F 180 181|||||Voidwalker: Clear abyssite||
Sandworm|own|168|||||||
Yilbegan|item|17A|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@98|Sauromugue Champaign [S]|The Aragoneu Front|Wings of the Goddess
Aither|item|12D|||||Voidwalker: Clear abyssite||
Balam-Quitz|holder|0B3|K-7||Lynx||||Thunderer's Mantle
Beorht|item|132|||||Voidwalker: Clear abyssite||
Coquecigrue|own|041|H/I-6||||||Coquecigr. Skin
Deorc|item|12E|||||Voidwalker: Clear abyssite||
Eorthe|item|12F|||||Voidwalker: Clear abyssite||
Gugalanna|item|27F 280 281|G-6, I-6, K-10||||Voidwatch: White stratum abyssite, Voidstone||Phrenic Torque, Bruiser's Earring, Silver Mirror, Crystal Petrifact
Herensugue|own|08B|K-6||||||Herensugue Skin
Hyakinthos|own|105|H-10|90-120|||||Lava's Ring
Iqi-Balam||119|L-8||||||
Lacus|item|134|||||Voidwalker: Clear abyssite||
Pruina|item|131|||||Voidwalker: Clear abyssite||
Puretos|item|130|||||Voidwalker: Clear abyssite||
Raid Raptor||11A 11B 11C 11D 11E 11F|L-8||||||
Sandworm|own|115|||||||
Skuld|item|12C|||||Voidwalker: Colorful abyssite||Veela Cape
Thunor|item|133|||||Voidwalker: Clear abyssite||
Urd|item|12B|||||Voidwalker: Colorful abyssite||Choreia Earring
Verthandi|item|12A|||||Voidwalker: Yellow abyssite||Veela Ring, Verthandi's Gem, Ethereal Squama, Eye of Verthandi
Yilbegan|item|129|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@99|Castle Oztroja [S]|The Aragoneu Front|Wings of the Goddess
Aa Xalmo the Savage|holder|07B|H-8||Yagudo Sentinel||||Deae Gratia
Asterion|own|13D|I-8||||||Bedivere's Hose, Alastor, Bam. Tea Basket
Dee Zelko the Esoteric||137|H-9||||||Grandeur, Grenadier Belt, Bam. Grass Basket
Duu Masa the Onecut|holder|046|H-8||||||Naraenten Beads
Duu Nazo the Spryfooted|other|143 144 145 146|||||with Suu Xicu the Cantabile||
Fleshgnasher|own|13A|J-8|120-240|||||Basilisk, Caloyer Cape, Bam. Flwr. Basket
Loo Kutto the Pensive|own|139|H-8|240-300|||||Skirmisher's Ring, Mukademaru, Bamboo Bugcage
Maa Illmu the Bestower||13C|map 3, I-8||||||Cruadin, Clearpath, Bam. Char. Basket
Marquis Forneus|own|138|map 7, G-8|300-360|||||Shark Strap, Faucheuse, Bam. Med. Basket
Suu Xicu the Cantabile||13E|H-7||||||Failnaught, Silktone, Bam. Snakecage
Vee Ladu the Titterer||13B 13F 140 141 142|H-9||||||Harpy Shield, Yagentoshiro, Bamboo Birdcage
Zhuu Buxu the Silent|holder|05D|H-10||||||Sangoma Lappa
@129|Ghoyu's Reverie|The Sarutabaruta Front|Wings of the Goddess
Serket||042|||||||Antares Harness, Serket Ring, Serket Shield, Triple Dagger, White Tathlum, Hi-Reraiser, Reraiser, Scorpion Claw, Scorpion Shell, Venomous Claw, Vile Elixir, Vile Elixir +1
@136|Beaucedine Glacier [S]|The Fauregandi Front|Wings of the Goddess
Amphiptere|own|041 06C 10B|||||||Amphiptere Claw, Amphiptere Hide, Amph. Whisker
Becut|holder|054|||||||Aptant: Arkhe, Aptant: Primus
Came-cruse|own|0FB|H-8||||||Aptant: Fyrst, Aptant: Secan
Count Halphas|quest|10C|||||Betrayal at Beaucedine||
Dark Demon|quest|10D 10E 10F 110|||||Betrayal at Beaucedine||
Erebus|item|119|||||Voidwalker: Colorful abyssite||Nyx Gorget
Feuerunke|item|118|||||Voidwalker: Colorful abyssite||Pagondas Earring
Gjenganger|item|11A 11B 11C 11D|||||Voidwalker: Clear abyssite||
Gorehound|item|11E 11F 120 121|||||Voidwalker: Clear abyssite||
Grand'Goule|holder|0D2|F-9||Gargouille|0CB 0CC 0CD|||Unshomaru
Lord Ruthven|item|117|||||Voidwalker: Purple abyssite||Strigoi Ring, Marching Belt, Befouled Silver, Ruthven's Nail
Orcish Bloodletter|quest|115 346|||||Songbirds in a Snowstorm||
Scylla|own|040|J-7|240-300|||||Papilio Kirpan, Angel Skin, Ebur Pigment, Oxblood, Ruszor Hide, Shagreen
Yilbegan|item|116|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
@137|Xarcabard [S]|The Valdeaunia Front|Wings of the Goddess
Erebus|item|0E7|G-7, I-7, I-9||||Voidwalker: Colorful abyssite||Nyx Gorget
Feuerunke|item|0E6|||||Voidwalker: Colorful abyssite||Pagondas Earring
Gjenganger|item|0E8 0E9 0EA 0EB|||||Voidwalker: Clear abyssite||
Gorehound|item|0EC 0ED 0EE 0EF|||||Voidwalker: Clear abyssite||
Graoully|holder|012|||Dire Gargouille|010|||Lyft Scimitar
Greater Amphiptere|own|0DA 0DB 0DC|||||||Amphiptere Claw, Amphiptere Hide, Amph. Whisker
Lord Ruthven|item|0E5|||||Voidwalker: Purple abyssite||Strigoi Ring, Marching Belt, Befouled Silver, Ruthven's Nail
Prince Orobas||05E|G-8||||||Lyft Claymore
Tikbalang|own|0BF|F-8||||||Lyft Pole
Torvotaur||0E3|F/G-8||||||
Yilbegan|item|0E4|||||Voidwalker: Black abyssite||Agrona's Leggings, Galdr Ring, Lucky Coin, Zilant Ring, Coral Fragment, Demon Horn, Earth Ore, Ice Ore, Mythril Ore, Petrified Log, Darksteel Ingot, Platinum Ingot, Scarlet Kadife, Wind Ore
Zirnitra|own|0D9|H-6|240-300|||||Hightail Bullet, Iridium, Molybdenum Ore, Amphiptere Hide, Ebur Pigment
@164|Garlaige Citadel [S]|The Aragoneu Front|Wings of the Goddess
Buarainech|own|039|H-7|240-240|||||Blunt Lance, Shrewd Pumps, Cobalt Ore, Scintillant Ingot, Wolfram Steel
Citadel Pipistrelles|own|01E|H-7||||||Aptant: Ishis, Aptant: Bellum
Elatha|own|030|map 3, F-9|240-300|||||Bricta's Cuffs, Dull Claymore, Cobalt Ore, Ocl. Ingot, Scintillant Ingot, Wolfram Steel
Khadem Quemquoma||048|H-8||||||
Laidly Laurence|item|19E 19F 1A0|||||Voidwatch: White stratum abyssite II, Voidstone||Jurfu Cloak, Pavor Gauntlets, Silver Mirror, Riftsand, Crystal Petrifact
Wildfire||049 04A 04B 04C 04D 04E|H-8||||||
@171|Crawlers' Nest [S]|The Derfland Front|Wings of the Goddess
Abatwa|holder|02B|map 2, I-7||Witch Hazel||||Aptant: Secan, Aptant: Ishis
Cap Chomper||062 063 064 065 066 067|L-8||||||
Goldcap||061|G-10||||||
Lugh|own|04C|map 2, E-7/8|240-300|||||Chipped Scimitar, Setanta's Led., Wolfram Steel
Morille Mortelle|holder|008|map 2, I-10||Witch Hazel||||Spurrer Beret
Nympha Eunomia|item|1A9 1AB 1AD|map 2, F-6, F-8, I-7||||Voidwatch: White stratum abyssite II, Voidstone||Magma Gauntlets, Ban, Silver Mirror, Riftsand, Crystal Petrifact
@175|The Eldieme Necropolis [S]|The Norvallen Front|Wings of the Goddess
Ethniu|own|04D|map 2, K-7|240-300|||||Bahram Cuisses, Edgeless Knife, Cobalt Ore, Ocl. Ingot, Scintillant Ingot, Wolfram Steel
Giltine|item|252 253 254|map 2, J-6, J-10, L-9||||Voidwatch: White stratum abyssite II, Voidstone||Ultio Grip, Galvanic Slops, Silver Mirror, Riftsand, Crystal Petrifact
Jagidbod of Clan Reaper|other|192|||||battlefield||
Laelaps|own|077|H-8||||||Aptant: Haelan
Orcish Guard|other|105 106|||||with Orcish Transporter||
Orcish Transporter|other|104|||||||
Tethra|own|0C5|K-12||||||Bloodbead Gorget, Cracked Staff, Cobalt Ore, Ocl. Ingot, Scintillant Ingot, Wolfram Steel
@182|Walk of Echoes|The Threshold|Wings of the Goddess
Albino Antlion|other|039 03A 03B 03C 03D 03E 03F 040 12F 130 131 132 133 134 135 136|||||battlefield||
Anguis|other|06C 162|||||battlefield||
Anhanguera|other|070 166|||||battlefield||
Annihilative Adenium|other|076 077 078 16C 16D 16E|||||battlefield||
Anthracite Antlion|other|031 032 033 034 035 036 037 038 127 128 129 12A 12B 12C 12D 12E|||||battlefield||
Barra Edinazu|other|0D3 0D4 1C9 1CA|||||battlefield||
Bedraggled Bale|other|059 05A 05B 05C 05D 05E 05F 060 14F 150 151 152 153 154 155 156|||||battlefield||
Begrimed Bale|other|051 052 053 054 055 056 057 058 147 148 149 14A 14B 14C 14D 14E|||||battlefield||
Berry Syrup|other|02A 02B 02C 02D 120 121 122 123|||||battlefield||
Caldera Crab|other|001 002 003 0F7 0F8 0F9|||||battlefield||
Canis Dirus|other|061 062 157 158|||||battlefield||
Coeurl Mystic|other|0D5 0D6 0D7 0D8 1CB 1CC 1CD 1CE|||||battlefield||
Coeurl Prentice|other|0D9 0DA 0DB 0DC 0DD 0DE 1CF 1D0 1D1 1D2 1D3 1D4|||||battlefield||
Coeurl Tiro|other|0DF 0E0 0E1 0E2 0E3 0E4 1D5 1D6 1D7 1D8 1D9 1DA|||||battlefield||
Cyanic Crab|other|004 005 006 007 008 009 00A 00B 00C 0FA 0FB 0FC 0FD 0FE 0FF 100 101 102|||||battlefield||
Damask Crab|other|00D 00E 00F 010 011 012 013 014 015 103 104 105 106 107 108 109 10A 10B|||||battlefield||
Electrified Yanthu|other|0F1 0F2 0F3 1E7 1E8 1E9|||||battlefield||
Elemental Gyves|other|1F3 1F4 1F5 1F6 1F7 1F8 1F9 1FA 1FB 1FC|||||battlefield||
Entombed Yanthu|other|0F4 0F5 0F6 1EA 1EB 1EC|||||battlefield||
Glaciated Yanthu|other|0EE 0EF 0F0 1E4 1E5 1E6|||||battlefield||
Grenade Syrup|other|01A 01B 01C 01D 01E 01F 020 021 022 023 024 025 026 027 028 029 110 111 112 113 114 115 116 117 118 119 11A 11B 11C 11D 11E 11F|||||battlefield||
Ironclad Harbinger|other|0AE 1A4|||||battlefield||
Ironclad Vaporizer|other|0AF 1A5|||||battlefield||
Jebutoise|other|04F 050 145 146|||||battlefield||
Killer Korrigan|other|085 086 087 088 089 08A 17B 17C 17D 17E 17F 180|||||battlefield||
Leucosia|other|0C1 1B7|||||battlefield||
Ligeia|other|0C0 1B6|||||battlefield||
Lilith Ascendant|other|1F2 262 263|||||battlefield||
Lunatic Lycopodium|other|07F 080 081 082 083 084 175 176 177 178 179 17A|||||battlefield||
Malicious Magpie|other|0CB 0CC 0CD 0CE 0CF 0D0 0D1 0D2 1C1 1C2 1C3 1C4 1C5 1C6 1C7 1C8|||||battlefield||
Mingyi|other|0E5 1DB|||||battlefield||
Morbid Molasses|other|016 017 018 019 10C 10D 10E 10F|||||battlefield||
Murderous Mandragora|other|08B 08C 08D 08E 08F 090 181 182 183 184 185 186|||||battlefield||
Myin|other|0E8 1DE|||||battlefield||
Myrmeleontide|other|02E 02F 030 124 125 126|||||battlefield||
Natrix|other|046 13C|||||battlefield||
Ne|other|0EA 1E0|||||battlefield||
Pardus|other|063 064 065 066 067 068 069 06A 06B 159 15A 15B 15C 15D 15E 15F 160 161|||||battlefield||
Pernicious Pachypodium|other|079 07A 07B 07C 07D 07E 16F 170 171 172 173 174|||||battlefield||
Pteranodon|other|071 072 073 074 075 167 168 169 16A 16B|||||battlefield||
Raidne|other|0C2 1B8|||||battlefield||
Saltopus|other|047 048 049 04A 04B 04C 04D 04E 13D 13E 13F 140 141 142 143 144|||||battlefield||
Sanguine Sapsucker|other|0C3 0C4 0C5 0C6 0C7 0C8 0C9 0CA 1B9 1BA 1BB 1BC 1BD 1BE 1BF 1C0|||||battlefield||
Scorched Yanthu|other|0EB 0EC 0ED 1E1 1E2 1E3|||||battlefield||
Sin|other|0E7 1DD|||||battlefield||
Sitke|other|0E6 1DC|||||battlefield||
Tapana|other|091 187|||||battlefield||
Tapana's Minion|other|092 093 094 095 096 097 098 099 09A 09B 09C 09D 09E 09F 0A0 0A1 0A2 0A3 0A4 0A5 0A6 0A7 0A8 0A9 0AA 0AB 0AC 0AD 188 189 18A 18B 18C 18D 18E 18F 190 191 192 193 194 195 196 197 198 199 19A 19B 19C 19D 19E 19F 1A0 1A1 1A2 1A3|||||battlefield||
Varanus|other|06D 06E 06F 163 164 165|||||battlefield||
Yahhta|other|0E9 1DF|||||battlefield||
@15|Abyssea - Konschtat|Abyssea|Abyssea
Alkonost|item|143|H-6||||Giant Bugard Tusk||Mesmeric Cape
Arimaspi|item|151|K-6||||Clouded Lens||Searing Sash
Ashtaerh the Gallvexed|item|03E|J-11||||Murmuring Glob||Pedant Cape
Bakka|own|185|J/K-5|10-15|||||Goetia Chain, Glyph Axe, Bakka's Wing
Balaur|own|15E|L-7|10-15|||||Ravager's Gorget, Praeda Sabatons, Balaur Skull
Bloodeye Vileberry|item|19C 19F 1A2|K-4||||Twisted Tonberry crown||Augur's Gaiters, Ace's Hose, Kanja Hachimaki
Bloodguzzler|item|0F3|G-5||||Eft Blood||Graiai Earring
Bombadeel|item|07E|F-9||||Snakeskin Moss||Thiazi's Belt
Clingy Clare|item|122|J-8||||Tiny Morbol Vine||Salvus Mantle
Depths Digester|item|005|||||Colorful demilune abyssite||Susurrus Gauntlets, Theurgia Clogs
Eccentric Eve|item|15F 19D 1A0|I-7||||Fragrant treant petal, Fetid rafflesia stalk, Decaying morbol tooth, Turbid slime oil, Venomous peiste claw||Ocelot Gloves, Danzo Sune-Ate, Senshin Hachimaki, Vision Stone, Vision Card
Fear Gorta|item|179|L-5/6||||Moonglow Cloth||Hecate's Crown
Fistule|own|101|G-3|15-20|||||Lightsome Cap, Scathacha, Rokugo Hachimaki, Vision Card, Vision Stone
Gangly Gean|own|05F|E/F-10|10-15|||||Iga Erimaki, Noesis Helm
Guimauve|holder|100|G-4||Licorice||||Savant's Treatise, Clout Boots
Hadal Satiator|item|001|||||Azure demilune abyssite||Torrent Subligar, Augur's Brais, Vision Jewel, Vision Stone
Hexenpilz|item|0B5|G-8||||Oblivispore||Sunbeam Cape
Keratyrannos|item|0D7|G-6||||Armored Dragonhorn||Odium Ring
Khalamari|own|0A4|E-7|10-15|||||Charis Necklace, Varangian Helm
Kukulkan|item|0D8 19E 1A1|H-5||||Tattered hippogryph wing, Cracked wivre horn, Mucid Ahriman eyeball||Anguinus Belt, Shunten Hachimaki, Kukulkan's Skin, Kukulkan's Fang, Vision Coin, Vision Jewel
Lentor|item|0E5|F-6||||Giant Slug Eyestalk||Missile Boots
Meanderer|item|006 007 008 009 00A 00B|||||Clear demilune abyssite||Forbidden Key
Pavan|own|012 013 014 015 016||20-20|||||
Raskovnik|own|0C7|F/G-7|10-15|||||Ferine Mantle, Cavaros Mantle
Sarcophilus|item|06F|G-9||||Ripped Eft Skin||Bersail Cap
Siranpa-kamuy|item|132|J-8||||Rotting Eyeball||Blason Ring
Tonberry Lieje|own|19B|K-4|10-15|||||Caller's Sash, Belenos' Mantle, Lieje Lantern
Turul|own|00C||10-15|||||Loki's Kaftan, Searing Cape, Nierenschutz, Vision Coin, Vision Jewel
@45|Abyssea - Tahrongi|Abyssea|Abyssea
Abas|item|184|K-10||||Eft Egg||Maestria Mask, Quiv. Eft Egg
Adze|own|190|G-5|10-15|||||Impulse Belt, Estoqueur's Collar
Alectryon|item|185|H-8||||Chunk of Cockatrice Tailmeat, Quivering Eft Egg||Hoard Ring
Bhumi|own|170 171 172 173 174||20-20|||||Forbidden Key
Cannered Noz|item|180|F-6||||Baleful Skull||Exorcised Skull
Chloris|item|189 19A 19D|I-8||||Torn bat wing, Veinous hecteyes eyelid, Mossy adamantoise shell, Gory scorpion claw||Augur's Gloves, Ludic Mitts, Issen Hachimaki, 2Lf. Chloris Bud, Balance Coin, Balance Card
Chukwa|own|18E|F-4/5|10-15|||||Siege Bow, Creed Collar, Chukwa's Egg
Cuelebre|own|18C|F-8/9|10-15|||||Tantra Necklace, Auric Dagger, Cuelebre's Horn
Gancanagh|item|182|H-8||||Alkaline Humus||Thew Bomblet, Acidic Humus
Glavoid|item|18A 19B 19E|I-5||||Luxuriant manticore mane, Fat-lined cockatrice skin, Sticky gnat wing, Sodden sandworm husk||Brisk Mask, Tokon Hachimaki, Regurg. Wing, Glavoid Shell, Balance Card, Balance Stone
Halimede|item|17D|G-12||||High-quality Clionid Wing||Tiresias' Cape, Shriveled Wing
Hedetet|item|183|F-7||||Venomous Scorpion Stinger, Acidic Humus||Ost Cerveliere
Hungerer|item|177 178 179 17A 17B 17C|||||Clear demilune abyssite||
Iratham|own|199|||||from 17:00 to 21:00||Aquiline Belt, Timarli Jawshan, Meridian Ring, Balance Stone, Balance Card
Lachrymater|item|188|G-10||||Moaning Vestige||Witchstone
Lacovie|item|18B 19C 19F|F-5||||Chipped sandworm tooth, Overgrown mandragora flower||Goading Belt, Hero's Galea, Saika Hachimaki, Balance Stone, Balance Jewel
Manananggal|own|192|I-12|10-15|||||Corvus Torque, Bale Belt, Manan. Necklet
Mictlantecuhtli|own|18D|F/G-4|10-15|||||Serpentes Cuffs, Unkai Nodowa, Mictlan. Habit
Minhocao|own|18F|I-6|10-15|||||Vermeil Bhuj, Sylvan Scarf
Muscaliet|item|187|J-6||||Resilient Mane, Smooth Whisker||Lithe Boots
Myrmecoleon|item|193|G-10||||Lachrymater||Tactical Mantle, Owleyes, Kengo Hachimaki, Balance Stone, Balance Coin
Ophanim|item|17F|G-9||||Bloodshot Hecteye, Shriveled Wing, Tarnished Pincer||Wicca Subligar
Quetzalli|own|191|||||from 9:00 to 21:00||Metallon Mantle, Ziel Charm
Rubicund Adenium|quest|001 002 003|H-7||||A Sterling Specimen||
Tefenet|item|186|G-6||||Shocking whisker||Sentry Belt, Smooth Whisker
Treble Noctules|item|181|I-9||||Bloody Fang, Exorcised Skull||Metanoia Ring
Usurper|item|175|||||Viridian demilune abyssite||Ocelot Trousers, Entois Trousers, Hako Hachimaki, Balance Jewel, Balance Stone
Vetehinen|item|17E|H-10||||High-quality Limule Pincer||Bifrost Ring, Tarnished Pincer
Yearner|item|176|||||Colorful demilune abyssite||Eisen Grip, Praeda Gauntlets
@132|Abyssea - La Theine|Abyssea|Abyssea
Adamastor|item|225|C-4||||Trophy Shield||Nifty Mantle
Akash|own|242 243 244 245 246||20-20|||||Forbidden Key
Baba Yaga|item|229|H-7||||Piceous Scale||Aristo Belt
Briareus|item|22E 238 23B|G-6||||Dented Gigas shield, Warped Gigas armband, Severed Gigas collar||Hakke Hachimaki, Inmicus Cuisses, Briareus's Sash, Helm of Briareus, Voyage Stone, Voyage Jewel
Brooder|item|21B|||||Colorful demilune abyssite||Libeccio Mantle, Serpentes Sabots
Carabosse|item|22F 239 23C|H-7||||Pellucid fly eye, Shimmering pixie pinion||Afflictors, Teutates Subligar, Ryoshi Hachimaki, Carabosse's Gem, Voyage Coin, Voyage Card
Chasmic Hornet|own|233|F-8|10-15|||||Lancer's Torque, Terebellum Mantle, Chasmic Stinger
Dozing Dorian|item|222|L-6||||Dried Chigoe||Ultion Mantle
Grandgousier|item|227|F-10||||Massive Armband||Cognition Belt
Hadhayosh|item|230 23A 23D|J-8||||Blood-smeared Gigas helm, Bloodied saber tooth, Glittering pixie choker, Marbled mutton chop||Harmony Cape, Matre Bragezenn, Timarli Dastanas, Voyage Coin, Voyage Jewel
Irrlicht|own|236|G-9|10-15|||||Raider's Belt, Symbios Gloves
Karkinos|other|00A|H-7||||fished up||Nusku's Sash, Shitotsu Hachimaki, Tyrfing, Voyage Coin, Voyage Jewel
Keesha Poppo|own|235|L-7|10-15|||||Cirque Necklace, Susurrus Sabatons
La Theine Liege|item|228|I-7||||Transparent Insect Wing||Sharpeye Mantle
Lugarhoo|item|22D|H-11||||Filthy Gnole Claw||Poise Shoes
Mangy-tailed Marvin|own|231|E-5|10-15|||||Orison Cape, Adler Ring, Marvin's Pelage
Meditator|item|21C 21D 21E 21F 220 221|||||Clear demilune abyssite||Forbidden Key
Megamaw Mikey|own|232|L-8|10-15|||||Aoidos' Belt, Plaga Scythe, Mikey's Nugget
Megantereon|item|224|C-7||||Gargantuan Black Tiger Fang||Tumbler Trunks
Nahn|other|009|H-7||||fished up||Mavi Scarf, Nguul
Nguruvilu|item|22A|I-12||||Winter Puk Egg||Ruffian Leggings
Ovni|own|237|K-5|15-20|||||Bullwhip Belt, Augur's Jaseran, Shaolin Belt, Voyage Card, Voyage Stone
Pantagruel|item|226|F-7||||Oversized Sock||Arctier's Torque
Piasa|own|234|E/F-7/8|10-15|||||Navarch's Choker, Seigneur Shield
Poroggo Dom Juan|item|22B|J-11||||Bug-eaten Hat||Barcarolle Medal, Dried Squid
Ruminator|item|21A|||||Scarlet demilune abyssite||Heafoc Mitts, Hochomasamune, Kensho Hachimaki, Voyage Card, Voyage Stone
Toppling Tuber|item|22C|F-7||||Giant Agaricus||Cognizant Belt
Trudging Thomas|item|223|J-8||||R. Mutton Chop||Fortis Mantle
@215|Abyssea - Attohwa|Abyssea|Abyssea
Aggressor Antlion|own|1B2|E-7/8|10-15|||||Magnus Pole, Goetia Seal: Hd., Aoid. Seal: Hd., Caller Seal: Hd., Cirque Seal: Hd.
Amun|own|1AF|H/I-8/9|10-15|||||Cantabank's Horn, Tantra Seal: Hd., Creed Seal: Hd., Iga Seal: Hd., Nvrch. Seal: Hd.
At'euvhi|item|18F 190 191 192 193 194|||||Clear demilune abyssite||
Berstuk|item|19D|G-9||||Extended Eyestalk||Sagacity Lappas, Tantra Seal: Hd., Raid. Seal: Hd., Iga Seal: Hd., Charis Seal: Hd.
Blazing Eruca|item|196|J-10||||Eruca Egg||Vihuela, Goetia Seal: Hd., Bale Seal: Hd., Iga Seal: Hd., Cirque Seal: Hd.
Drekavac|item|19A|G-7||||Wailing Rags||Ney
Es'euvhi|item|18E|||||Colorful demilune abyssite||Awilda's Gun, Agasaya's Collar
Gaizkin|item|198|H-8/9||||Undying Ooze||Jinx Discus, Tantra Seal: Hd., Aoid. Seal: Hd., Lncr. Seal: Hd., Svnt. Seal: Hd.
Gieremund|own|1B0|F-6|10-15|||||Yoshihiro, Rvg. Seal: Hd., Raid. Seal: Hd., Lncr. Seal: Hd., Charis Seal: Hd.
Granite Borer|item|195|K-10||||Withered Cocoon||Volley Earring, Rvg. Seal: Hd., Orison Seal: Hd., Nvrch. Seal: Hd., Charis Seal: Hd.
Ironclad Cleaver|own|1B5|G-9|10-15|||||Lancer's Pelerine, Tandava Crackows, Tantra Tathlum, Velox Harness, Wieldance Jewel, Wieldance Card
Itzpapalotl|item|1A5 1A9 1AD|K-10||||Venomous wamoura feeler, Bulbous crawler cocoon, Distended chigoe abdomen||Heofon Knuckles, Ace's Leggings, Vision Stone, Vision Card, Ardor Stone, Ardor Coin, Itzpapa. Scale
Kampe|item|19C|F-10||||Gory Pincer||Heed Ring, Rvg. Seal: Hd., Bale Seal: Hd., Unkai Seal: Hd., Lncr. Seal: Hd.
Kharon|item|199|F-7||||Bone Chips||Elementa Grip, Ferine Seal: Hd., Sylvan Seal: Hd., Caller Seal: Hd., Mavi Seal: Hd.
Lusca|item|18D|||||Jade demilune abyssite||Clement Skean, Khloros Blade, Vision Card, Vision Coin, Ardor Stone, Ardor Card
Maahes|item|19E|J-9||||Coeurl Round||Vallus Grip
Mielikki|item|1A1|K-8||||Great Root||Bloom Buckler, Ferine Seal: Hd., Caller Seal: Hd., Nvrch. Seal: Hd., Cirque Seal: Hd.
Nightshade|item|19F|K-8||||Withered Bud||Airy Ring, Creed Seal: Hd., Aoid. Seal: Hd., Sylvan Seal: Hd., Mavi Seal: Hd.
Pallid Percy|item|197|J-7||||Blanched Silver||Incantor Stone, Estq. Seal: Hd., Raid. Seal: Hd., Creed Seal: Hd., Unkai Seal: Hd.
Smok|item|1A2 1A6 1AA|E-9||||Hollow dragon eye||Cybele Pants, Bale Choker, Sylvan Chlamys, Wieldance Stone, Ardor Stone
Svarbhanu|item|19B|E-9||||Cracked Dragonscale||Killer Shortbow
Tejas|own|188 189 18A 18B 18C||20-20|||||
Titlacauan|item|1A3 1A7 1AB|F-7||||Blotched doomed tongue, Cracked skeleton clavicle, Writhing ghost finger, Rusted hound collar||Virtus Crossbow, Barbarus Bhuj, Vision Jewel, Vision Stone, Ardor Jewel, Ardor Card
Tunga|own|1AE|K-9/10|10-15|||||Hikmet Hat, Magnus Axe
Ulhuadshi|item|1A4 1A8 1AC|J-7||||Mucid worm segment, Shriveled hecteyes stalk||Ame-no-ohabari, Eradico Mitts, Vision Coin, Vision Jewel, Wieldance Coin, Wieldance Stone, Ulhuadshi's Fang
Warbler|own|1B1|E-7|10-15|||||Toki, Estq. Seal: Hd., Ferine Seal: Hd., Sylvan Seal: Hd., Svnt. Seal: Hd.
Wherwetrice|item|1A0|I-8||||Mangled Cockatrice Skin||Divinus Grip, Estq. Seal: Hd., Goetia Seal: Hd., Orison Seal: Hd., Svnt. Seal: Hd.
Whiro|own|1B3|K-8/9|10-15|||||Fluid Crossbow, Orison Seal: Hd., Bale Seal: Hd., Unkai Seal: Hd., Mavi Seal: Hd.
Yaanei|own|1B4|J-8/9||||||Aias Bonnet, Estoqueur's Cape, Ferine Necklace
@216|Abyssea - Misareaux|Abyssea|Abyssea
Abyssic Cluster|own|21E|E-7|10-15|||||Chrys. Torque
Amhuluk|item|20D 212 217|G-9||||Jagged apkallu beak, Clipped bird wing, Bloodied bat fur||Cleofun Axe, Rapidus Sax, Balance Coin, Balance Jewel, Ardor Coin, Ardor Jewel
Asanbosam|own|21C|G-8/9|10-15|||||Magnus Scythe, Creed Seal: Lg., Aoid. Seal: Lg., Sylvan Seal: Lg., Mavi Seal: Lg.
Athamas|own|220|I-7|10-15|||||Diabolos's Rope, Tantra Seal: Lg., Raid. Seal: Lg., Iga Seal: Lg., Charis Seal: Lg.
Avalerion|item|207|G-8||||Mocking Beak||Spiral Ring, Tantra Seal: Lg., Aoid. Seal: Lg., Lncr. Seal: Lg., Svnt. Seal: Lg.
Cep-Kamuy|item|204|F-4/5||||Orobon Cheekmeat||Kemas Earring, Orison Seal: Lg., Bale Seal: Lg., Unkai Seal: Lg., Mavi Seal: Lg.
Cirein-croin|item|20C 211 216|G/H-5||||Glistening orobon liver, Doffed Poroggo hat||Hannibal's Sword, Molva Maul, Balance Jewel, Balance Stone, Wieldance Stone, Wieldance Card, Cirein. Lantern
Flame Skimmer|own|21F|G-5/6|10-15|||||Magnus Lance, Ferine Seal: Lg., Caller Seal: Lg., Nvrch. Seal: Lg., Cirque Seal: Lg.
Funereal Apkallu|item|202|H-7||||Apkallu Down||Crudelis Belt, Goetia Seal: Lg., Aoid. Seal: Lg., Caller Seal: Lg., Cirque Seal: Lg.
Gukumatz|own|21B|J-11|10-15|||||Magnus Toporok, Orison Seal: Lg., Goetia Seal: Lg., Estq. Seal: Lg., Svnt. Seal: Lg.
Heqet|own|21D|I-6|10-15|||||Aeolus Arrow, Rvg. Seal: Lg., Bale Seal: Lg., Unkai Seal: Lg., Lncr. Seal: Lg.
Ironclad Observer|item|205|F-8||||Spheroid Plate||Quint Spear
Ironclad Pulverizer|item|20F 210 214 215 219 21A|F-7/8||||Scalding ironclad spike, Blazing cluster soul||Bustle Dirs, Unkai Sugemino, Savant's Chain, Wieldance Coin, Ardor Coin
Ironclad Severer|own|222|D-6|10-15|||||Taranis's Harness, Caller's Pendant, Goetia Mantle, Cirque Sash, Wieldance Jewel, Ardor Jewel
Jala|own|1F3 1F4 1F5 1F6 1F7||20-20|||||
Karkatakam|item|208|H/I-5||||High-Quality Crab Meat, High-Quality Rock Salt||Ebullient Cape
Kutharei|own|221|G-10/11|20-60|||||Raider's Bmrng., Navarch's Mantle, Laurel Wreath
Manohra|item|203|H-9||||Avian Remex||Bloodgem Earring, Rvg. Seal: Lg., Raid. Seal: Lg., Lncr. Seal: Lg., Charis Seal: Lg.
Mi'ghrah|item|1FA 1FB 1FC 1FD 1FE 1FF|||||Clear demilune abyssite||
Minax Bugard|item|200|J/K-11||||Bewitching Tusk||Erebus's Lance, Tantra Seal: Lg., Creed Seal: Lg., Iga Seal: Lg., Nvrch. Seal: Lg.
Mx'ghrah|item|1F9|||||Colorful demilune abyssite||Magnus Claymore, Apollo's Flute
Nehebkau|item|206|I-11||||Hardened Raptor Skin||Curatio Grip, Estq. Seal: Lg., Raid. Seal: Lg., Creed Seal: Lg., Unkai Seal: Lg.
Nonno|item|209|L-12||||Worm-Eaten Bud||Macero Grip, Goetia Seal: Lg., Bale Seal: Lg., Iga Seal: Lg., Cirque Seal: Lg.
Npfundlwa|item|20B|J-8||||Black Rabbit Tail||Quire Grip, Rvg. Seal: Lg., Orison Seal: Lg., Nvrch. Seal: Lg., Charis Seal: Lg.
Sirrush|item|201|I-12||||Molt Scraps||Danger Grip, Estq. Seal: Lg., Ferine Seal: Lg., Sylvan Seal: Lg., Svnt. Seal: Lg.
Sobek|item|20E 213 218|J-12||||Bloodstained bugard fang, Gnarled lizard nail, Molted peiste skin||Kamome, Skogul Lance, Balance Card, Balance Stone, Ardor Stone, Ardor Card, Sobek's Skin
Tristitia|item|1F8|||||Sapphire demilune abyssite||Corbenic Sword, Murti Bow, Balance Card, Balance Coin, Wieldance Coin, Wieldance Jewel
Tuskertrap|item|20A|G-4||||Spotted Flyfrond||Noetic Torque, Ferine Seal: Lg., Sylvan Seal: Lg., Caller Seal: Lg., Mavi Seal: Lg.
@217|Abyssea - Vunkerl|Abyssea|Abyssea
Armillaria|item|1C0|F-7||||Shockshroom||Pax Grip, Rvg. Seal: Ft., Raid. Seal: Ft., Lncr. Seal: Ft., Charis Seal: Ft.
Ayravata|own|1D4|I-8|10-15|||||Accolade Sword, Vertex Bolt
Bukhis|item|1C3 1C7 1CB|G-10||||Ingrown taurus nail, Ossified gargouille hand, Imbrued vampyr fang||Chthonic Staff, Ishikirimaru, Voyage Card, Voyage Stone, Ardor Stone, Ardor Jewel, Bukhis's Wing
Chhir Batti|item|1BF|F-6||||Djinn Ashes||Fulcio Grip, Orison Seal: Ft., Bale Seal: Ft., Unkai Seal: Ft., Mavi Seal: Ft.
Div-e Sepid|own|1D3|E-11|10-15|||||Sapientia Sabots, Rvg. Seal: Ft., Orison Seal: Ft., Nvrch. Seal: Ft., Charis Seal: Ft.
Durinn|item|1C5 1C9 1CD|E-12||||Decayed dvergr tooth, Pulsating soulflayer beard, Chipped imp's olifant||Crisis Scythe, Ballerines, Voyage Stone, Voyage Jewel, Wieldance Jewel, Wieldance Card
Dvalinn|item|1BA|D-11||||Dented Skull||Solemn Ring, Ferine Seal: Ft., Caller's Seal: Ft., Nvrch. Seal: Ft., Cirque Seal: Ft.
Fulmotondro|own|1AA 1AB 1AC 1AD 1AE||20-20|||||
Gnawtooth Gary|item|1C2|F-12||||High-Quality Rabbit Hide||Clarus Stone, Goetia Seal: Ft., Aoid. Seal: Ft., Caller's Seal: Ft., Cirque Seal: Ft.
Hanuman|own|1D5|H-7|10-15|||||Magnus Hammer, Tantra Seal: Ft., Aoid. Seal: Ft., Lncr. Seal: Ft., Svnt. Seal: Ft.
Hm'zdei|item|1B0|||||Colorful demilune abyssite||Magnus Sainti, Crooner's Cithara
Hrosshvalur|own|1D2|J/K-6|10-15|||||Magnus Dagger, Ferine Seal: Ft., Sylvan Seal: Ft., Caller's Seal: Ft., Mavi Seal: Ft.
Iktomi|own|1D6|I-11|10-15|||||Ample Gloves, Estq. Seal: Ft., Raid. Seal: Ft., Creed Seal: Ft., Unkai Seal: Ft.
Iku-Turso|item|1B9|J-7||||Moonbeam Clam||Caecus Grip, Tantra Seal: Ft., Iga Seal: Ft., Raid. Seal: Ft., Charis Seal: Ft.
Ironclad Executioner|own|1D0|H/I-8|10-15|||||Mavi Tathlum, Charis Feather, Pluviale, Creed Baudrier, Wieldance Stone, Wieldance Coin
Kadraeth the Hatespawn|item|1BB|E-10||||Stiffened Tentacle||Qirmiz Tathlum, Creed Seal: Ft., Aoid. Seal: Ft., Sylvan Seal: Ft., Mavi Seal: Ft.
Karkadann|item|1C6 1CA 1CE|G-7/8||||Warped smilodon choker, Malodorous marid fur||Ambusher's Hose, Orison Locket, Iga Dochugappa, Wieldance Card, Ardor Card
Ketea|item|1AF|||||Crimson demilune abyssite||Exequy Gun, Schellenband, Voyage Card, Voyage Coin, Ardor Coin, Ardor Jewel
Khalkotaur|item|1B7|H-10||||Gnarled Taurus Horn||Vox Grip, Rvg. Seal: Ft., Bale Seal: Ft., Unkai Seal: Ft., Lncr. Seal: Ft.
Lord Varney|own|1D1|H-10|10-15|||||Magnus Sword, Goetia Seal: Ft., Bale Seal: Ft., Iga Seal: Ft., Cirque Seal: Ft.
Pascerpot|item|1C1|G-12||||Crawler Floatstone||Sirona's Ring, Tantra Seal: Ft., Creed Seal: Ft., Iga Seal: Ft., Nvrch. Seal: Ft.
Quasimodo|item|1B8|F/G-11||||Gargouille Stone||Bounty Sickle, Orison Seal: Ft., Goetia Seal: Ft., Estq. Seal: Ft., Svnt. Seal: Ft.
Rakshas|item|1BC|G-8||||Black Whisker||Fetter Lance
Sedna|item|1C4 1C8 1CC|K-6||||Glossy sea monk sucker, Shimmering pugil scale||Sekirei, Dornen Schuhs, Voyage Coin, Voyage Jewel, Ardor Coin, Ardor Card, Sedna's Tusk
Seps|item|1BD|G-13||||Opaque Wing||Syrinx, Estq. Seal: Ft., Ferine Seal: Ft., Sylvan Seal: Ft., Svnt. Seal: Ft.
Sippoy||1CF|E-7||||||Veloce Zuchetto, Ravager's Orb, Aoidos' Matinee
Vu'zdei|item|1B1 1B2 1B3 1B4 1B5 1B6|||||Clear demilune abyssite||
Xan|item|1BE|I-12||||Fortune Wing||Emphatikos Rope
@218|Abyssea - Altepa|Abyssea|Abyssea
Amarok|item|1A7|E-6||||High-Quality Dhalmel Hide, Tiger King's Hide, Sharabha Hide||Wave Gages, Creed Seal: Bd., Charis Seal: Bd., Nvrch. Seal: Bd., Goetia Seal: Bd.
Ansherekh|own|1AF|F/G-8|10-15|||||Navarch's Earring, Furor Cesti, Tiger King Hide
Battlerigged Chariot|own|1AD|E-10|10-15|||||Deceit Mask, Suppressor Gun, Ferine Earring
Bennu|item|19A 19E 1A2|I-8||||Resplendent roc quill||Snow Sachet, Honorbound, Ardor Coin, Ardor Card
Brulo|item|1B4|||||Emerald demilune abyssite||Maleficus, Flame Sachet, Clearview Earring, Colorless Soul
Bugul Noz|item|1B3|E-10||||Sabulous Clay||Etamin Gambieras, Oasis Water, Caller Seal: Hn., Sylvan Seal: Hn., Mavi Seal: Hn., Ferine Seal: Hn.
Chickcharney|item|1B1|I-9||||High-Quality Cockatrice Skin||Skald Breloque, Raid. Seal: Hn., Unkai Seal: Hn., Estq. Seal: Hn., Creed Seal: Hn.
Cuijatender|own|1A4|E-9|10-20|||||Soil Belt, Thunder Sachet, Beneficus, Revitalizer
Dragua|item|199 19D 1A1|G-9||||Bloodied dragon ear||Soil Sachet, Charmer's Merlin, Dragua's Scale, Wieldance Card, Wieldance Coin
Earth Elemental|item|1B9 1BA 1BB|||||Clear demilune abyssite||
Emperador de Altepa|item|1AB|F-11||||Oasis Water, Giant Mistletoe||Strand Gages, Tantra Seal: Bd., Mavi Seal: Bd., Estq. Seal: Bd., Aoid. Seal: Bd.
Fire Elemental|item|1B6 1B7 1B8|||||Clear demilune abyssite||
Hazhdiha|own|1A8|H-10|10-15|||||Unkai Mimikazari, Darklinn Scythe
Hedjedjet|own|1A3|G/H-5/6|10-15|||||Soulscourge, Thunder Belt, Ardor Card, Ardor Jewel
Ironclad Smiter|item|1A5|D-12||||Tablilla Mercury, Smoldering Arm||Skeld Sword, Iron Plate, Bale Seal: Bd., Unkai Seal: Bd., Iga Seal: Bd., Svnt. Seal: Bd.
Koios|item|1B5|||||Colorful demilune abyssite||Mavi Earring, Savant's Earring, Rvg. Seal: Bd., Ferine Seal: Bd., Caller Seal: Bd., Cirque Seal: Bd.
Long-Barreled Chariot|own|1A6|D-11/12|10-15|||||Stanch Cuisses, Orison Earring
Orthrus|item|198 19C 1A0|F-6||||Steaming cerberus tongue||Atheling Mantle, Kikugosaku, Orthrus's Claw, Ardor Stone, Ardor Jewel
Ouzelum|own|1A9|I/J-8/9|10-15|||||Kogara, Goetia Earring
Rani|item|197 19B 19F|D-10||||Broken iron giant spike, Rusted chariot gear||Uther's Grip, Hecate's Earring, Epona's Ring
Sharabha|item|1AE|G-5||||Sand-caked Fang||Keen Ring, Goetia Seal: Hn., Bale Seal: Hn., Iga Seal: Hn., Cirque Seal: Hn., Sharabha Hide
Shaula|item|1AA|H-5||||High-Quality Scorpion Claw, Vadleany Fluid||Wild Gages, Orison Seal: Bd., Raid. Seal: Bd., Sylvan Seal: Bd., Lncr. Seal: Bd.
Tablilla|item|1AC|C-11||||Sandy Shard||Cenobite's Coiffe, Rvg. Seal: Hn., Orison Seal: Hn., Nvrch. Seal: Hn., Charis Seal: Hn., Tablilla Mercury
Vadleany|item|1B2|H-6||||Ladybird Leaf||Frisky Sabots, Tantra Seal: Hn., Aoid. Seal: Hn., Lncr. Seal: Hn., Svnt. Seal: Hn., Vadleany Fluid
Waugyl|item|1B0|F-9||||Puppet's Blood||Mageblade, Potentia Cape
@253|Abyssea - Uleguerand|Abyssea|Abyssea
Anemic Aloysius|item|1B2|K-7/8||||Whiteworm Clay||Amicus Grip, Haven Hose
Apademak|item|197 19B 19F|F-6||||Torn khimaira wing||Phurba, Magoraga Beads, Ardor Coin, Ardor Jewel, Apademak Horn
Audumbla|item|1B4|J-10||||High-Quality Buffalo Horn||Miseria Ring, Tantra Seal: Hn., Raid. Seal: Hn., Iga Seal: Hn., Charis Seal: Hn., Audumbla Hide
Awahondo|own|1A9|K-6/7|10-15|||||Angr Harpe, Caller's Earring
Blanga|item|1AA|D-8||||Benumbed Eye, Rimed Wing||Tide Gages, Raid. Seal: Bd., Creed Seal: Bd., Aoid. Seal: Bd., Sylvan Seal: Bd.
Chillwing Hwitti|item|1B3|E-9||||Imp Sentry's Horn||Feud Pendant, Ferine Seal: Hn., Caller Seal: Hn., Nvrch. Seal: Hn., Cirque Seal: Hn., Rimed Wing
Chione|item|1AC|||||Colorful demilune abyssite||Creed Earring, Charis Earring, Goetia Seal: Bd., Unkai Seal: Bd., Lncr. Seal: Bd., Nvrch. Seal: Bd.
Dhorme Khimaira|item|1A7|F-6||||Snow God Core, Sisyphus Fragment, High-Quality Marid Hide||Tropic Gages, Rvg. Seal: Bd., Bale Seal: Bd., Mavi Seal: Bd., Svnt. Seal: Bd.
Empousa|own|1A2|D/E-8/9|10-15|||||Vougier's Contus, Breeze Belt, Ardor Card, Ardor Stone
Ice Elemental|item|1B8 1B9 1BA|||||Clear demilune abyssite||
Impervious Chariot|own|1A6|F-8/9|10-15|||||Draconis Lance, Aoidos' Earring
Indrik|own|1A3|J-10/11|10-15|||||Taurine Cesti, Light Belt, Ardor Coin, Ardor Stone
Ironclad Triturator|item|1A5|H-8||||Bevel Gear, Gear Fluid||Brook Gages, Iron Plate, Tantra Seal: Bd., Ferine Seal: Bd., Cirque Seal: Bd., Charis Seal: Bd.
Isgebind|item|198 19C 1A0|I-5||||Begrimed dragon hide||Isador, Triplus Dagger, Snow Belt, Isgebind's Heart
Koghatu|item|1AD|G-8||||Helical Gear||Trigger Gloves, Orison Seal: Hn., Goetia Seal: Hn., Estq. Seal: Hn., Svnt. Seal: Hn., Bevel Gear
Kur|own|1A8|I-5|10-15|||||Vision Bow, Tantra Earring
Ogopogo|item|1A4|||||Vermillion demilune abyssite||Burattinaios, Aqua Belt, Siegel Sash, Colorless Soul
Pantokrator|item|196 19A 19E|G-7||||Warped iron giant nail, Dented chariot shield||Pan's Horn, Zelus Tiara, Torero Torque
Refitted Chariot|own|1AE|F/G-9|10-15|||||Runic Anelace, Areion's Gamashes, Iga Mimikazari
Resheph|item|199 19D 1A1|K-7||||Decaying diremite fang||Carabinier's Axe, Light Sachet, Wieldance Jewel, Wieldance Stone
Sisyphus|own|1B0|F/G-6|10-15|||||Kriegsmesser, Bale Earring, Sisyphus Fragment
Upas-Kamuy|item|1AF|G-5/6||||Gelid Arm||Primal Belt, Creed Seal: Hn., Aoid. Seal: Hn., Sylvan Seal: Hn., Mavi Seal: Hn., Snow God Core
Veri Selen|item|1B1|H-5||||Ice Wyvern Scale||Vita Cape, Bale Seal: Hn., Rvg. Seal: Hn., Unkai Seal: Hn., Lncr. Seal: Hn.
Water Elemental|item|1B5 1B6 1B7|||||Clear demilune abyssite||
Yaguarogui|item|1AB|K-11||||Audumbla Hide, High-Quality Black Tiger Hide||Weald Gages, Orison Seal: Bd., Estq. Seal: Bd., Iga Seal: Bd., Caller Seal: Bd.
@254|Abyssea - Grauberg|Abyssea|Abyssea
Air Elemental|item|1D8 1D9 1DA|||||Clear demilune abyssite||
Alfard|item|1C4 1C8 1CC|I/J-8||||Venomous hydra fang||Widowmaker, Bloodbead Ecu, Ardor Card, Ardor Stone, Alfard's Fang
Amphitrite|item|1C6 1CA 1CE|F-10||||Variegated uragnite shell||Chimeric Fleuret, Aqua Sachet, Wieldance Card, Wieldance Jewel
Assailer Chariot|own|1D1|K-7|10-15|||||Tristan's Brstplate, Cirque Earring
Azdaja|item|1C5 1C9 1CD|C-8||||Vacant bugard eye||Felibre's Dague, Shadow Sachet, Wieldance Coin, Wieldance Stone, Azdaja's Horn
Bomblix Flamefinger|item|1BC|J/K-11||||Goblin Oil, Goblin Gunpowder||Savanna Gages, Estq. Seal: Bd., Nvrch. Seal: Bd., Cirque Seal: Bd., Svnt. Seal: Bd.
Burstrox Powderpate|item|1C2|I/J-12||||Goblin Rope||Argos Shield, Brute Gauntlets, Goblin Gunpowder
Dark Elemental|item|1DB 1DC 1DD|||||Clear demilune abyssite||
Deelgeed|own|1D2|F-9/10|10-15|||||Warlord's Axe, Estq. Earring
Fleshflayer Killakriq|own|1D0|J-11/12|10-15|||||Oirandori, Siriti, Flame Belt
Fuath|own|1CF|F/G-5/6|10-15|||||Woeborn, Breeze Sachet, Ardor Coin, Ardor Jewel
Gamayun|item|1D7|||||Colorful demilune abyssite||Celeritas Pole, Ravager's Earring, Tantra Seal: Bd., Raid. Seal: Bd., Aoid. Seal: Bd., Caller Seal: Bd.
Ika-Roa|item|1C0|H-10||||High-Quality Pugil Scale||Nisse Slacks, Rvg. Seal: Hn., Raid. Seal: Hn., Lncr. Seal: Hn., Charis Seal: Hn.
Ironclad Sunderer|item|1B9|J-6||||Teekesselchen Fragment, Darkflame Arm||Miramar Gun, Iron Plate, Creed Seal: Bd., Ferine Seal: Bd., Sylvan Seal: Bd., Charis Seal: Bd.
Jaculus|own|1D5|I-8/9|10-15|||||Asa-arashi, Lancer's Earring, Jaculus Wing
Lorelei|item|1C1|F-6||||Fay Teardrop||Centaurus Earring, Tantra Seal: Hn., Creed Seal: Hn., Iga Seal: Hn., Nvrch. Seal: Hn., Naiad's Lock
Maere|item|1D6|J-5, L-5||||Indigo demilune abyssite||Acinaces, Gifted Earring, Shadow Belt, Colorless Soul
Melo Melo|own|1D3|F/G-11|10-15|||||Artio's Axe, Raider's Earring
Minaruja|item|1BE|I-10||||Pursuer's Wing||Blur Mantle, Orison Seal: Hn., Bale Seal: Hn., Unkai Seal: Hn., Mavi Seal: Hn., Minaruja Skull
Ningishzida|item|1BA|I/J-7||||Jaculus Wing, Minaruja Skull, High-Quality Wivre Hide||Thicket Gages, Rvg. Seal: Bd., Orison Seal: Bd., Unkai Seal: Bd., Mavi Seal: Bd.
Raja|item|1C3 1C7 1CB|J-5||||Shattered iron giant chain, Warped chariot plate||Ace's Mufflers, Schutzen Mittens, Portent Pants
Rencounter Chariot|own|1D4|L-5|10-15|||||Sylvan Earring, Cascade Belt
Teekesselchen|item|1BD|I-5||||Bubbling Oil||Invidia Torque, Goetia Seal: Hn., Aoid. Seal: Hn., Caller Seal: Hn., Cirque Seal: Hn., Teekess. Fragment
Teugghia|item|1BB|G-5||||Naiad's Lock, Unseelie Eye||Torrid Gages, Goetia Seal: Bd., Bale Seal: Bd., Iga Seal: Bd., Lncr. Seal: Bd.
Xibalba|item|1BF|D-8||||Decaying Molar||Derobade Mittens, Estq. Seal: Hn., Ferine Seal: Hn., Sylvan Seal: Hn., Svnt. Seal: Hn., Ominous Skull
@258|Rala Waterways|The Adoulin Islands|Seekers of Adoulin
Resilient Slug|holder|057|L-6/L-7||New Moon Bats|||o|Celestite (Inhibit)
Stoneskin Slime|own|025|D-8/D-9|17-20||||o|Celestite (Conceal)
@259|Rala Waterways [U]|The Adoulin Islands|Seekers of Adoulin
Morimar|other|0DC|||||battlefield||Brutality, Ferocity, Lilitu Headpiece, Loyalist Sabatons
@260|Yahse Hunting Grounds|East Ulbuka Territory|Seekers of Adoulin
Bothersome Chapuli|quest|16B|I-6/7||||Hop to It||Chapuli Horn, Chapuli Wing
Jolly Twitherym|own|028|J-6|17-20||||o|Ruwa Gauntlets, Egbesu Clogs, Celestite (Fervor)
Startled Uragnite|own|16A|||||||
@261|Ceizak Battlegrounds|East Ulbuka Territory|Seekers of Adoulin
Colkhab|other|183|H-6||||wildskeeper reive||Icoyoca, Tlamini, Xux Trousers, Xux Hat, Ik Cape, Kuakuakait, Hatxiik, Kuku Stone, Huani Collar, Phawaylla Earring, Kaabnax Hat, Kaabnax Trousers, Taikogane, Beitetsu
Feral Chapuli|own|049|H-9|17-20||||o|Celestite (Fervor)
Mastop|item|195|G-8||||Celadon Yggrete Shard IV||Rigor Baghnakhs, Dimmet Scythe, Yaskomo's Pole, Contriver's Cape, Celadon Yggzi IV, Airlixir, Airlixir +1
Supernal Chapuli|item|193|J-9||||Celadon Yggrete Shard II||Bokwus Gloves, Miki. Cuisses, Heartseeker Earring, Celadon Yggzi II, Airlixir, Airlixir +1
Tax'et|item|196|G-10||||Celadon Yggrete Shard V||Bereaver, Uguisumaru, Steadfast Shield, Locus Ring, Celadon Yggzi V, Airlixir, Airlixir +1
Transcendent Scorpion|item|194|I-10||||Celadon Yggrete Shard III||Manibozho Jerkin, Steelflash Earring, Celadon Yggzi III, Airlixir, Airlixir +1
Unfettered Twitherym|item|192|J-7||||Celadon Yggrete Shard I||Manibozho Boots, Mikinaak Helm, Inq. Bead Necklace, Celadon Yggzi I, Pluton Case
@262|Foret de Hennetiel|East Ulbuka Territory|Seekers of Adoulin
Aberrant Uragnite|item|1B2|J-7/8||||Zaffre Yggrete Shard II||Bokwus Slops, Mikinaak Greaves, Mephitis Grip, Zaffre Yggzi II, Airlixir, Airlixir +1
Cunning Craklaw|quest|165|J-9||||Poisoning the Well||
Divagating Jagil|item|1B3|J-10||||Zaffre Yggrete Shard III||Miki. Breastplate, Dudgeon Earring, Zaffre Yggzi III, Airlixir, Airlixir +1
Faded Craklaw|item|1B1|H-6||||Zaffre Yggrete Shard I||Bokwus Circlet, Manibozho Gloves, Psystorm Earring, Zaffre Yggzi I, Airlixir, Airlixir +1
Insidio|item|1B6 227|J-11||||||
Ironshell Craklaw|holder|03A|J-7||Hoary Craklaw|||o|Celestite (Regen)
Krabakarpo|item|1B5|F-9||||Zaffre Yggrete Shard V||Brethren Axe, Mondaha Cudgel, Alternator, Zaffre Yggzi V, Airlixir, Airlixir +1
Nerrivik|item|1B4|H-10||||Zaffre Yggrete Shard IV||Aphotic Kukri, Ophidian Trident, Speleogen Bow, Asperity Necklace, Zaffre Yggzi IV, Airlixir, Airlixir +1
Numbing Blossom|||||||||
Pungent Patricia|quest|1B7|J-10||||Not-So-Clean Bill||
Spellward Orobon|own|0CE|G-11/H-11|17-20||||o|Nzame Bracers, Ruwa Hose, Celestite (Fervor)
Tchakka|other|1A1|F-10||||wildskeeper reive||Macoquetza, Suijingiri KM, Zoquittihuitz, Chocaliztli Mask, Chocaliztli Boots, Azukinagamitsu, Atoyac, Ejekamal Boots, Ejekamal Mask, Tuilha Cape, Atetepeyorg, Cho'j Band, Atzintli Necklace, Kalboron Stone, Pluton, Beitetsu
@263|Yorcia Weald|East Ulbuka Territory|Seekers of Adoulin
Hyoscya|item|191|F-7/8||||Russet Yggrete Shard V||Lekboza, Twebuliij, Pulfanxa, Magneto, Russet Yggzi V, Airlixir, Airlixir +1
Ircinraq|item|190|I-10||||Russet Yggrete Shard IV||Usonmunku, Isuka, Iqabi Necklace, Russet Yggzi IV, Airlixir, Airlixir +1
Laevvid|item|18E|J-9||||Russet Yggrete Shard II||Zanhi Ring, Qaaxo Mask, Xaddi Cuisses, Russet Yggzi II, Airlixir, Airlixir +1
Morseiu|item|18F|H-7||||Russet Yggrete Shard III||Samanisi Cape, Artsieq Jubbah, Russet Yggzi III, Airlixir, Airlixir +1
Numbing Blossom|own|00B 00C 00D 0CC 0CD 0CE 0E6 0E7 0E8 0EC 0ED 0EE 0F1 0F2 0F3 0F4 0F5 0F6 0F7 0F8 0F9 0FA|||||||
Ravenous Snapweed|holder|0A7|J-10||Snapweed|||o|Nzame Jerkin, Olorun Brais, Celestite (Store TP)
Voracious Rafflesia|own|0DB|H-9|17-20||||o|Egbesu Mitts
Xag'Nar|item|18D|J-7||||Russet Yggrete Shard I||Inlamvuyeso, Artsieq Cuffs, Qaaxo Leggings, Russet Yggzi I, Airlixir, Airlixir +1
Yumcax|other|182|E-9||||wildskeeper reive||Tamaxchi, Ixtab, Barataria Ring, Pahtli Cape, Ocachi Gorget, Buremte Hat, Buremte Gloves, Kunaji Ring, Iximulew Cape, Quanpur Necklace, Chuq'aba Belt, Riftborn Boulder, Beitetsu
@265|Morimar Basalt Fields|East Ulbuka Territory|Seekers of Adoulin
Achuka|other|26F|E-5||||wildskeeper reive||Tlalpoloani, Camatlatia, Quauhpilli Helm, Quauhpilli Gloves, Otomi Helm, Otomi Gloves, Xiutleato, Maochinoli, Achaq Grip, Buquwik Cape, Cuamiz Collar, Aqreqaq Bomblet, Riftborn Boulder
Burgeoning Flames|quest|281 282|K-6||||Elementary, My Dear Sylvie||
Deranged Ameretat|item|283|J-6||||Ergon Locus, Silver luopan||
Ironhide Matamata|holder|177|E-7||Sinewy Matamata|||o|
Kurma|item|280|F-10||||Alizarin Yggrete Shard V||Bloodbath Axe, Soothsayer Staff, Refraction Cape, Alizarin Yggzi V, Airlixir, Airlixir +1
Perdurable Raptor|item|27D|H-11||||Alizarin Yggrete Shard II||Bokwus Boots, Manibozho Beret, Bladeborn Earring, Alizarin Yggzi II, Airlixir, Airlixir +1
Shimmering Tarichuk|item|27E|J-11||||Alizarin Yggrete Shard III||Bokwus Robe, Lifestorm Earring, Alizarin Yggzi III, Airlixir, Airlixir +1
Spellward Ameretat|own|1BB|H-5|17-20||||o|Olorun Mask, Ruwa Leggings, Celestite (Fervor), Ameretat Vine
Steam Spout|own|08F 0A4 0AB 0D8 118 142 16D 180 195|||||||
Tutewehiwehi|item|27F|E-7/8||||Alizarin Yggrete Shard IV||Halachuinic Sword, Kiji, Surefire Arquebus, Honed Tathlum, Alizarin Yggzi IV, Airlixir, Airlixir +1
Volatile Matamata|item|27C|J-8||||Alizarin Yggrete Shard I||Manibozho Brais, Miki. Gauntlets, Zoran's Belt, Alizarin Yggzi I, Airlixir, Airlixir +1
@266|Marjami Ravine|East Ulbuka Territory|Seekers of Adoulin
Broxa|item|132|K-6||||Phlox Yggrete Shard I||Kuwunga Earring, Xaddi Gauntlets, Artsieq Boots, Phlox Yggzi I, Airlixir, Airlixir +1
Elusive Stryx|own|08A|G-8|17-20||||o|Nzame Visor, Olorun Boots, Celestite (Fervor)
Hakawai|item|136|G-9||||Phlox Yggrete Shard III||Fucho-no-Obi, Xaddi Mail, Phlox Yggzi III, Airlixir, Airlixir +1
Hurkan|other|125|I-6||||wildskeeper reive||Xbalanque, Hunahpu, Uk'uxkaj Cap, Uk'uxkaj Boots, Tzacab Grip, Animikii Bullet, Kayapa Cape, Kaquljaan, Jukukik Feather, Jaq'ij Sash, Paqichikaji Ring, Pluton
Ironbeak Inguza|item|137|D-11||||Phlox Yggrete Shard IV||Sabebus, Gwati Earring, Vunetshelo, Phlox Yggzi IV, Airlixir, Airlixir +1
Mligni-Vorgut|quest|139 1EA|I-10||||The Weatherspoon War||
Plaguevein Bats|item|133 134 135|M-11||||Phlox Yggrete Shard II||Paeapua, Qaaxo Tights, Artsieq Hat, Phlox Yggzi II, Airlixir, Airlixir +1
Podarge|item|138|E-6||||Phlox Yggrete Shard V||Shokudaikiri, Emxgha, Mubvum. Mantle, Rinda Shield, Phlox Yggzi V, Airlixir, Airlixir +1
Swiftwing Tulfaire|holder|026|K-12/L-12||Tulfaire|||o|Celestite (Velocity)
Velkk Sentinel|quest|131|||||The Good, the Bad, the Clement||
@267|Kamihr Drifts|East Ulbuka Territory|Seekers of Adoulin
Azeman|item|0FF|H-9||||Aster Yggrete Shard II||Xaddi Headgear, Artsieq Hose, Gevaudan Belt, Airlixir, Airlixir +1, Aster Yggzi II
Calydontis|item|0FE|I-10||||Aster Yggrete Shard I||Qaaxo Mitaines, Xaddi Boots, Nguruve Ring, Airlixir, Airlixir +1, Aster Yggzi I
Cherti|item|101|G-8||||Aster Yggrete Shard IV||Kbiroj, Gabaxorea, Cibitshavore, Airlixir, Airlixir +1, Aster Yggzi IV
Fierce Yztarg|own|08A|G-8/H-8|17-20||||o|Egbesu Beret, Nzame Socks, Celestite (Fervor), Gelid Aggregate, Oversized Fang
Keenfang Raaz|holder|016|I-11||Cicatricose Raaz|||o|Celestite (Counter)
Kumhau|other|0EE|I-6||||wildskeeper reive||Quiahuiz Helm, Toro Cape, Ajjub Bow, Baqil Staff, Dosis Tathlum, Zuuxowu Grip, Cetl Belt
Mirka|item|102|F-8||||Aster Yggrete Shard V||Idaraaja, Tumafyrig, Tinhaspa, Kumalo, Airlixir, Airlixir +1, Aster Yggzi V
Sinaa|item|100|I-11||||Aster Yggrete Shard III||Imbodla Necklace, Qaaxo Harness, Airlixir, Airlixir +1, Aster Yggzi III
@268|Sih Gates|East Ulbuka Territory|Seekers of Adoulin
Belligerent Acuex|holder|06D|I-11||Fulvous Jagil|||o|Celestite (Grit)
Bruteforce Lyngbakr|own|01F|H-8/I-8|17-20||||o|Celestite (Conceal)
Fomor Pioneer|quest|080|E-6||||Scaredy-Cats||
Furious Arundmite|item|0E6|map 2, F-9||||Sliced Thread||Flax Sash, Respite Cloak
@269|Moh Gates|East Ulbuka Territory|Seekers of Adoulin
Counterspell Leech|own|016|I-8/I-9|17-20||||o|Celestite (Conceal)
Ethereal Umbril|holder|049|F-7/G-7||Disturbed Matamata|||o|Celestite (Casting)
Staumarth|quest|091 16E|K-8||||Forging New Bonds||
Stinkskin|item|0E5|map 2, G-10||||Cracked Matamata Shell||Atalanta, Blacksh. Hairpin
@270|Cirdas Caverns|East Ulbuka Territory|Seekers of Adoulin
Ancestral Rage|quest|200|M-8/9||||The Communion||
Everlasting Marolith|holder|05B|F-9||Tunnel Lizard|||o|Celestite (Refresh)
Swiftstrike Toad|own|038|D-12/E-12|17-20||||o|Celestite (Conceal)
Vemosia|item|223|map 2, F-9||||Slashed Vine||Chanter's Shield, Wisent Kecks, Foe Lullaby II, Enlight, Aero V, Myoshu: Ichi, Army's Paeon VI, Fire Ore, Gain-VIT, Gain-CHR, Indi-Malaise, Indi-Vex, Star Sapphire, Wind Ore, Earth Ore, Beech Log
@272|Dho Gates|East Ulbuka Territory|Seekers of Adoulin
Bruiser Crab|holder|030|K-7||Firth Umbril|||o|Celestite (Stalwart)
Dreadpincer|item|0B2|map 2, J-9||||Wrecked Pincer||Herkuleskeule, Hibern. Earring
Runic Worm|own|027|H-8/I-8|17-20||||o|Celestite (Conceal)
@273|Woh Gates|East Ulbuka Territory|Seekers of Adoulin
Cowll Hippogryph|item|117|map 2, G-10||||Sullied Feather||Highwing Helm, Soku. Sune-Ate
Duskblade Dullahan|holder|100|map 2, G-8||Bound Twitherym|||o|Celestite (Might)
Evanescent Bat|own|0E0|map 2, H-7|17-20||||o|Celestite (Conceal)
@274|Outer Ra'Kaznar|Ra'Kaznar|Seekers of Adoulin
Suspended Sculpture|own|077 078 079 07A 07B 07C 07D 07E 0EC 0ED 0EE 0EF 0F0 0F1 0F2 0F3|||||||
@276|Ra'Kaznar Inner Court|Ra'Kaznar|Seekers of Adoulin
Suspended Sculpture|own|031 0DA 0E8|||||||
@288|Escha - Zi'Tah|Escha|Rhapsodies of Vana'diel
Abyssdiver|holder|1A0|||Eschan Vulture||||Eschalixir, Eschalixir +1
Aglaophotis|item|1B8 1B9 1BA|||||Aglaophotis bud, Tribulens||Eschite Gauntlets, Psycloth Vest, Naga Kyahan, Marked Gorget
Angrboda|item|1C4 1C5 1C6|||||Angrboda's necklace, Tribulens||Lucidity Sash, Despair Mail, Vanya Hood, Rawhide Trousers
Azi Dahaka|other|215|||||domain invasion||
Azi Dahaka's Dragon|other|216 217 218 219 21A 21B 21C 21D 21E 21F 220|||||with Azi Dahaka||
Beist|holder|1AE|||Eschan Shadow Dragon||||Eschalixir, Eschalixir +1
Blazewing|item|1D6 1D7 1D8 203 204 205|||||Blazewing's pincer, Tribulens||Falcon Eye, Kubira Meikogai
Brittlis|item|1F1 1F2 1F3|||||Brittilis's ring, Tribulens||Purity Ring, Nibiru Faussar, Nibiru Harp, Sensui
Cunnast|item|1C7 1C8 1C9|||||Cunnast's talon, Tribulens||Vanya Robe, Despair Fin. Gaunt., Rawhide Boots, Willpower Grip
Emperor Arthro|other|006|||||fished up||Eschalixir, Eschalixir +1
Eschan Jewelweed|holder|1AF 1B0 1B1|||||||Eschalixir, Eschalixir +1
Ferrodon|item|1CD 1CE 1CF|||||Ferrodon's scale, Tribulens||Despair Greaves, Subtlety Spec., Pursuer's Doublet, Vanya Slops
Fleetstalker|item|1FA 1FB 1FC|||||Fleetstalker's claw, Tribulens||Penetrating Cape, Sweller's Harness, Router, Shrieker's Cuffs
Gestalt|item|1C1 1C2 1C3|||||Gestalt's retina, Tribulens||Psycloth Boots, Despair Helm, Disperser's Cape, Rawhide Gloves
Gulltop|item|1D0 1D1 1D2|||||Gulltop's shell, Tribulens||Pursuer's Cuffs, Naga Somen, Vanya Clogs, Infused Earring
Hugemaw Harold|holder|19D|||Eschan Worm||||Eschalixir, Eschalixir +1
Immanibugard|holder|1AD|||Eschan Bugard||||Eschalixir, Eschalixir +1
Ionos|item|1E8 1E9 1EA|||||Ionos's webbing, Tribulens||Nibiru Sainti, Nibiru Bow, Nibiru Sickle, Thauma. Cape
Jester Malatrix|holder|1AC|||Eschan Weapon||||Eschalixir, Eschalixir +1
Kamohoalii|item|1F4 1F5 1F6|||||Kamohoalii's fin, Tribulens||Nibiru Tabar, Nibiru Cudgel, Forefathers' Grip
Keeper of Heiligtum|holder|1A1|||Eschan Goobbue||||Eschalixir, Eschalixir +1
Lustful Lydia|item|1B5 1B6 1B7|||||Lydia's vine, Tribulens||Eschite Breast., Naga Hakama, Psycloth Tiara, Seraphic Ampulla
Muut|holder|1A2|||Eschan Corse||||Eschalixir, Eschalixir +1
Nosoi|item|1EE 1EF 1F0|||||Nosoi's feather, Tribulens||Nibiru Blade, Calamitous Earring, Mijin, Nibiru Shield
Pazuzu|item|1E2 1E3 1E4 20F 210 211|||||Pazuzu's blade hilt, Tribulens||Empath Necklace, Makora Meikogai
Prickly Pitriv|holder|19E|||Eschan Crawler||||Eschalixir, Eschalixir +1
Revetaur|item|1CA 1CB 1CC|||||Revetaur's horn, Tribulens||Pursuer's Beret, Vanya Cuffs, Despair Cuisses, Grenade Core
Sensual Sandy|item|1EB 1EC 1ED|||||Sandy's lasher, Tribulens||Nibiru Knife, Nibiru Lance, Nibiru Gun, Sinew Belt
Serpopard Ninlil|holder|19F|||Eschan Dhalmel||||Eschalixir, Eschalixir +1
Shockmaw|item|1FD 1FE 1FF|||||Shockmaw's blubber, Tribulens||Inspirited Boots, Doyen Pants, Dampener's Torque, Annealed Lance
Tangata Manu|item|1BB 1BC 1BD|||||Tangata's wing, Tribulens||Eschite Cuisses, Psycloth Manillas, Mendi. Earring, Rawhide Mask
Umdhlebi|item|1F7 1F8 1F9|||||Umdhlebi's flower, Tribulens||Nibiru Chopper, Nibiru Staff, Sapience Orb
Vidala|item|1BE 1BF 1C0|||||Vidala's claw, Tribulens||Overbearing Ring, Psycloth Lappas, Rawhide Vest, Eschite Greaves
Voso|holder|1AB|||Eschan Coeurl||||Eschalixir, Eschalixir +1
Vyala|item|1D3 1D4 1D5|||||Vyala's prey, Tribulens||Resonance Ring, Pursuer's Pants, Naga Samue
Wepwawet|item|1B2 1B3 1B4|||||Wepwawet's tooth, Tribulens||Naga Tekko, Pursuer's Gaiters, Clemency Grip, Eschite Helm
Wrathare|item|1E5 1E6 1E7 212 213 214|||||Wrathare's carrot, Tribulens||Warden's Ring, Enforcer's Harness
@289|Escha - Ru'Aun|Escha|Rhapsodies of Vana'diel
Amymone|item|1F4 1F5 1F6|||||Amymone's tooth||Compensator, Deathbane, Shijo, Bidenhander, Ve.Abjuration: Hd., Jo.Abjuration: Lg., Gr.Abjuration: Lg., Tr.Abjuration: Hd.
Ark Angel EV|item|287 288 289|||||Ark Angel EV's sash||Deacon Sword, Elis Tome
Ark Angel GK|item|28A 28B 28C|||||Ark Angel GK's bangle||Deacon Blade, Seki Sh. Pouch
Ark Angel HM|item|278 279 27A|||||Ark Angel HM's coat||Deacon Saber, Kerygma Belt, Lithelimb Cap
Ark Angel MR|item|27E 27F 280|||||Ark Angel MR's buckle||Deacon Tabar, Enuma Mantle
Ark Angel TT|item|27B 27C 27D|||||Ark Angel TT's necklace||Deacon Scythe, Rahab Ring, Fravashi Mantle
Asida|item|1BE 1BF 1C0|||||Asida's gel||Balarama Grip, Vertigo Ring, Bu.Abjuration: Ft., Gr.Abjuration: Hn.
Bia|item|1A3 1A4 1A5|||||Bia's glove||Albin Bane, Reti Pendant, Cr.Abjuration: Hn., Gr.Abjuration: Ft.
Byakko|item|257 258 259 26C 26D 26E|||||Byakko's Pride||Jokushunoibuki, Jokushuono, Jokushu Haidate, Jokushu Chain
Duke Vepar|item|239 23A 23B|||||Duke Vepar's signet||Eshus, Obatala Subligar, Shango Robe, Yemaya Belt, Sh.Abjuration: Bd., Cr.Abjuration: Bd., Cy.Abjuration: Bd., Va.Abjuration: Bd.
Emputa|item|1B8 1B9 1BA|||||Emputa's wing||Fortified Ring, Assuage Earring, Cy.Abjuration: Hn.
Eschan Porxie|holder|1A0 1A1 1A2|||Eschan Il'aern||||Porxie Wing, Porxie Pork, Eschalixir +1, Eschalixir
Genbu|item|25A 25B 25C 26F 270 271|||||Genbu's Honor||Genmeinoibuki, Genmei Shield, Genmei Kabuto, Genmei Earring
Hanbi|item|1DC 1DD 1DE|||||Hanbi's nail||Enchufla, Espiritus, Akademos, Rhomphaia, Ar.Abjuration: Hd., Bu.Abjuration: Lg., Va.Abjuration: Hd., Cr.Abjuration: Lg.
Kammavaca|item|209 20A 20B|||||Kammavaca's binding||Kali, Ichigohitofuri, Midnights, Sh.Abjuration: Lg., Cy.Abjuration: Lg., Ab.Abjuration: Hd.
Khon|item|1AC 1AD 1AE|||||Khon's scepter||Sokolski Mantle, Caro Necklace, Ab.Abjuration: Hn., Ve.Abjuration: Ft.
Khun|item|1B2 1B3 1B4|||||Khun's crown||Grunfeld Rope, Halasz Earring, Sh.Abjuration: Ft., Va.Abjuration: Hn.
Kirin|item|263 264 265|I-10||||Kirin's Fervor||
Kouryu|other|269 26A 26B|||||||Reiki Cloak, Reikiono, Reikikon, Reikiko, Reiki Yotai, Reiki Osode
Ma|item|1A9 1AA 1AB|||||Ma's lance||Giuoco Grip, Philidor Mantle, Tr.Abjuration: Hn., Cr.Abjuration: Ft.
Met|item|1AF 1B0 1B1|||||Met's ring||Amar Cluster, Evans Earring, Ve.Abjuration: Hn., Va.Abjuration: Ft.
Naga Raja|other|2A6|||||domain invasion||
Naga Raja's Lamia||2A7 2A8 2A9 2AA 2AB 2AC 2AD 2AE 2AF 2B0 2B1|||||||
Naphula|item|200 201 202|||||Naphula's bracelet||Solstice, Skullrender, Vijaya Bow, Cy.Abjuration: Hd., Sh.Abjuration: Hd., Tr.Abjuration: Lg., Ve.Abjuration: Lg.
Pakecet|item|218 219 21A|||||Pakecet's blubber||Xucau Mantle, Tutyr Sabots, Uac Jerkin, Kurys Gloves, Bu.Abjuration: Bd., Jo.Abjuration: Bd., Tr.Abjuration: Bd., Ve.Abjuration: Bd.
Palila|item|1C7 1C8 1C9|||||Palila's talon||Nixxer, Aizushintogo, Hammerfists, Instigator, Ab.Abjuration: Lg., Bu.Abjuration: Hd., Cr.Abjuration: Hd.
Peirithoos|item|1BB 1BC 1BD|||||Peirithoos's hoof||Ishvara Earring, Hydrocera, Cy.Abjuration: Ft., Jo.Abjuration: Hn.
Ruea|item|1A6 1A7 1A8|||||Ruea's stone||Petrov Ring, Diemer Gorget, Bu.Abjuration: Hn., Ab.Abjuration: Ft.
Sava Savanovic|item|1C4 1C5 1C6|||||Sava Savanovic's cape||Nodens Gorget, Evanescence Ring, Ar.Abjuration: Ft., Jo.Abjuration: Ft.
Seiryu|item|25D 25E 25F 272 273 274|||||Seiryu's Nobility||Kobonoibuki, Koboto, Kobo Kote, Kobo Obi
Suzaku|item|260 261 262 275 276 277|||||Suzaku's Benefaction||Shukuyunoibuki, Shukuyu Sune-Ate, Shukuyu Ring
Tenodera|item|1C1 1C2 1C3|||||Tenodera's scythe||Sulla Belt, Mantoptera Eye, Sh.Abjuration: Hn., Tr.Abjuration: Ft.
Vir'ava|item|23F 240 241|||||Vir'ava's stalk||Sucellus, Lempo Earring, Abnoba Kaftan, Selvans Subligar, Ab.Abjuration: Bd., Ar.Abjuration: Bd., Gr.Abjuration: Bd.
Warder of Courage|item|290 291 292|||||Primal nazar||Alber Strap, Dacnomania, Habile Mazrak, Molybdosis, Telos Earring, Zendik Robe
Warder of Dignity|holder|19D|||Eschan Limule||||Impassive Mantle, Thereoid Greaves, Henic Torque
Warder of Faith|holder|176|||Eschan Euvhi||||Barathrum, Bilious Torque, Maenadic Gambieras
Warder of Fortitude|holder|173|||Eschan Ghrah||||Decimus Torque, Dedition Earring
Warder of Hope|holder|17E|||Eschan Phuabo||||Redan Gloves, Refoccilation Stone, Yarak Torque
Warder of Justice|holder|177|||Eschan Xzomit||||Agelast Torque, Flanged Grip, Halitus Helm
Warder of Love|holder|181|||Eschan Yovra||||Baetyl Pendant, Passion Jacket, Maskirova Torque
Warder of Loyalty|holder|19E|||Eschan Clionid||||Vatic Byrnie, Deceiver's Torque, Lissome Necklace
Warder of Mercy|holder|19F|||Eschan Murex||||Welkin Crown, Melic Torque, Rufescent Ring
Warder of Prudence|holder|17F 180|||Eschan Hpemde||||Relucent Cape, Querkening Brais, Acantha Torque
Warder of Temperance|holder|172|||Eschan Zdei||||Carnal Torque, Darraigner's Brais, Speaker's Ring
Wasserspeier|item|1B5 1B6 1B7|||||Wasserspeier's horn||Porous Rope, Quarrel Mantle, Ar.Abjuration: Hn.
Yilan|item|1EB 1EC 1ED|||||Yilan's scale||Iris, Lathi, Emissary, Queller Rod, Ar.Abjuration: Lg., Gr.Abjuration: Hd., Jo.Abjuration: Hd., Va.Abjuration: Lg.
@291|Reisenjima|Far East|Rhapsodies of Vana'diel
Albumen|item|278 279 27A|||||Albumen's flower||Skaoi Boots, Ynglinga Sallet, Freydis, Steinthor
Ascended Beetle|holder|1D6|||Rampaging Beetle||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Crystal
Ascended Chapuli|holder|1D3|||Agitated Chapuli||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Crystal
Ascended Chigoe|holder|1DF|||Arboreal Chigoe||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Crystal
Ascended Cyhiraeth|holder|1DA|||Asphyxiating Cyhiraeth||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Grass
Ascended Faaz|holder|1E1|||Indomitable Faaz||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Crystal
Ascended Gefyrst|holder|1E2|||Water Elemental||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Grass
Ascended Hippogryph|holder|1E0|||Quarrelsome Hippogryph||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper
Ascended Lucani|holder|1D8|||Lucani||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper
Ascended Luckybug|holder|1D7|||Glowering Ladybug||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Grass
Ascended Mantis|holder|1D5|||Territorial Mantis||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper
Ascended Mosquito|holder|1D4|||Devouring Mosquito||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Grass
Ascended Naraka|holder|1DC|||Perfervid Naraka, Ignoble Skeleton||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Crystal
Ascended Panopt|holder|1DD|||||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Grass
Ascended Poroggo|holder|1DE|||Lentic Toad||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper
Ascended Porxie|holder|1D9|||Porxie||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Void Crystal
Ascended Tiger|holder|1DB|||Snaggletoothed Tiger||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper
Ascended Ungeweder|holder|1E3|||Thunder Elemental, Water Elemental||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper
Bashmu|item|221 222 223|||||Bashmu's trinket||Aganoshe, Grioavolr, Sarissapho. Belt
Belphegor|item|1FD 1FE 1FF|||||Belphegor's crown||Asklepian Belt, Odyssean Cuisses, Herculean Boots
Crom Dubh|item|1E5 1E6 1E7|||||Crom Dubh's helm||Channeler's Stone, Merlinic Shalwar, Odyssean Gauntlets
Dazzling Dolores|item|1F7 1F8 1F9|||||Dazzling Dolores's vine||Merlinic Hood, Niobid Strap, Odyssean Greaves
Erinys|item|2BA 2BB 2BC|||||Erinys's beak||Hodadenon, Iktomi Dastanas, Wochowsen, Sayadio's Kaftan
Gajasimha|item|215 216 217|||||Gajasimha's mane||Condemners, Obschine, Persis Ring, Teller
Golden Kist|item|1E8 1E9 1EA|||||Golden Kist's key||Tantalic Cape, Valorous Greaves
Heavenly Veela|holder|1E4|||Wanton Danaid, Officious Unseelie||||Frayed Sack (Pel), Frayed Sack (Tau), Frayed Sack (Fer), Fern Stone, Pellucid Stone, Taupe Stone, Voidsnapper, Void Grass, Void Crystal
Ironside|item|218 219 21A|||||Ironside's maul||Colada, Homeric Gorget, Kanaria
Kabandha|item|200 201 202|||||Kabandha's wing||Merlinic Dastanas, Scintillating Cape
Maju|item|224 225 226|||||Maju's claw||Hetairoi Ring, Merlinic Jubbah, Odyss. Chestplate, Perimede Cape
Mauve-wristed Gomberry|item|1EB 1EC 1ED 1EE 1EF 1F0 1F1 1F2 1F3 1F4 1F5 1F6|||||Mauve-wristed Gomberry's knife||Chironic Hat, Valorous Mitts, Begrudging Ring
Neak|item|22A 22B 22C|||||Neak's treasure||Agema Cape, Herculean Vest, Luminary Sash
Ogdoad|other|006|G-9||||fished up||Exemplar
Old Shuck|item|21E 21F 220|||||Old Shuck's tuft||Digirbalag, Gada, Phalangite Mantle
Onychophora|item|29F 2A0 2A1|||||Onychophora's soil||Firangi, Gozuki Mezuki, Lembing, Navon Crackows
Oryx|item|20F 210 211|||||Oryx's plumage||Potent Grip, Herculean Helm
Quetzalcoatl|other|2CC|||||domain invasion||
Sabotender Royal|item|209 20A 20B|||||Sabotender Royal's needle||Chironic Slippers, Deino Collar, Odyssean Helm
Sang Buaya|item|206 207 208|||||Sang Buaya's tusk||Chironic Gloves, Thureous Earring, Valorous Mask
Sarsaok|item|21B 21C 21D|||||Sarsaok's hoard||Pemphredo Tathlum, Umaru, Zulfiqar
Schah|item|263 264 265|||||Schah's gambit||Takoba, Oranyan, Nzingha Cuirass, Ahosi Leggings
Selkit|item|203 204 205|||||Selkit's pincer||Apate Ring, Herculean Trousers, Merlinic Crackows
Strophadia|item|212 213 214|||||Strophadia's pearl||Holliday, Reienkyo, Skinflayer, Digni. Earring
Taelmoth the Diremaw|item|1FA 1FB 1FC|||||Taelmoth's staff||Clotharius Torque, Herculean Gloves, Valorous Hose
Teles|item|22D 22E 22F|||||Teles's hymn||Composer's Mitts, Composer's Sabots, Misanthropy, Sangoma
Vinipata|item|24E 24F 250|||||Vinipata's blade||Shishio, Taka, Izcalli, Ipoca Beret
Yakshi|item|227 228 229|||||Yakshi's scroll||Ainia Collar, Chironic Doublet, Thrace Strap, Valorous Mail
Zduhac|item|20C 20D 20E|||||Zduhac's talon||Chironic Hose, Expeditious Pinion
Zerde|item|230 231 232|||||Zerde's cup||Arjuna Breeches, Mrigavyadha Gloves, Suwaiyas, Vedic Coat
@294|Dynamis - San d'Oria [D]|Dynamis|Rhapsodies of Vana'diel
Aurix|other|001|||||||Rusted I. Card, Beastmen's Medal, Black. I. Card, Kindred's Medal, Old I. Card, Demon's Medal
Disjoined Elvaan ???|other|2BB 2C5 2CE 2D9 2E3 2EC 2F6 300 31E|I-8||||disjoined boss||Old I. Card, Demon's Medal
Halphas|other|2A0|M-5||||zone boss||Volte Doublet, Volte Beret, Volte Gloves, Volte Brais, Volte Gaiters, Kindred's Medal, Black. I. Card
Overseer's Tombstone|other|14A|I-8||||mid-boss||Rusted I. Card, Beastmen's Medal
@295|Dynamis - Bastok [D]|Dynamis|Rhapsodies of Vana'diel
Aurix|other|001|||||||Rusted I. Card, Beastmen's Medal, Black. I. Card, Kindred's Medal, Old I. Card, Demon's Medal
Disjoined Galka ???|other|2B0 2BC 2C7 2D0 2D9 2E3 2ED 2F7 316|H-9||||disjoined boss||Old I. Card, Demon's Medal
Ka'Rho Fearsinger|other|167|K-8||||zone boss||Volte Tiara, Volte Harness, Volte Mittens, Volte Tights, Volte Spats, Kindred's Medal, Black. I. Card
Mu'Sha Effigy|other|002|F-5||||mid-boss||Rusted I. Card, Beastmen's Medal
@296|Dynamis - Windurst [D]|Dynamis|Rhapsodies of Vana'diel
Aurix|other|001|||||||Rusted I. Card, Beastmen's Medal, Black. I. Card, Kindred's Medal, Old I. Card, Demon's Medal
Disjoined Tarutaru ???|other|2B5 2C0 2CA 2D4 2DE 2E8 2F2 2FC 319|H-7||||disjoined boss||Old I. Card, Demon's Medal
Evincing Idol|other|002|F-5||||mid-boss||Rusted I. Card, Beastmen's Medal
Fii Pexu the Eternal|other|15D|C-13||||zone boss||Volte Salade, Volte Haubert, Volte Moufles, Volte Brayettes, Volte Sollerets, Kindred's Medal, Black. I. Card
@297|Dynamis - Jeuno [D]|Dynamis|Rhapsodies of Vana'diel
Aurix|other|001|||||||Rusted I. Card, Beastmen's Medal, Black. I. Card, Kindred's Medal, Old I. Card, Demon's Medal
Disjoined Mithra ???|other|291 2A1 2A9 2B2 2BB 2C3 2CE 2DB 2F7|H-10||||disjoined boss||Old I. Card, Demon's Medal
Impish Golem|other|002|C-6||||mid-boss||Rusted I. Card, Beastmen's Medal
Obstatrix|other|154|I-10||||zone boss||Volte Cap, Volte Jupon, Volte Bracers, Volte Hose, Volte Boots, Kindred's Medal, Black. I. Card
]]
