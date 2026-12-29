
--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "11"
MacroBook = "8"
MacroSet = "2"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP','ACC','DT','PDL','SB','MEVA') -- ACC effects WS and TP modes

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

--Set default mode (TP,ACC,DT)
state.OffenseMode:set('DT')

--Command to Lock Style and Set the correct macros
jobsetup (LockStylePallet,MacroBook,MacroSet)

BlueNuke = S{'Spectral Floe','Entomb', 'Magic Hammer', 'Tenebral Crush','Embalming Earth'}
BlueACC = S{'Cruel Joke','Dream Flower'}
BlueHealing = S{'Magic Fruit','Healing Breeze','Wild Carrot','Plenilune Embrace'}
BlueSkill = S{'Occultation','Erratic Flutter','Nat. Meditation','Cocoon','Barrier Tusk','Metallic Body','Mighty Guard'}
BlueTank = S{}

--Weapons specific to Blue Mage
state.WeaponMode:options('Naegling', 'Black Halo')
state.WeaponMode:set('Naegling')

--Enable JobMode for UI
UI_Name = 'Mode'

--Modes for specific to Blue Mage
state.JobMode:options('AoE','Melee')
state.JobMode:set('Melee')

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	--Set the weapon options.  This is set below in job customization section

	-- Weapon setup
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Almace, Sakpata's Sword), so 'Almace' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Almace'] = {
		main = "Almace",
		sub = { name = "Sakpata's Sword", augments = { 'Path: A' } },
	}

	sets.Weapons['Naegling'] = {
		main = "Naegling",
		sub = "Zantetsuken",
		--sub={ name="Machaera +2", augments={'TP Bonus +1000',}},
	}

	sets.Weapons['Black Halo'] = {
		main = "Maxentius",
		sub = "Bunzi's Rod",
	}

	-- Wishlist: not in your gear yet (Nibiru Cudgel), so 'Cleave' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Cleave'] = {
		main = { name = "Nibiru Cudgel", augments = { 'MP+50', 'INT+10', '"Mag.Atk.Bns."+15' } },
		sub = { name = "Nibiru Cudgel", augments = { 'MP+50', 'INT+10', '"Mag.Atk.Bns."+15' } },
	}

	sets.Weapons.Shield = { sub = "Genmei Shield" }

	sets.Weapons.Shield = {}
	sets.Weapons.Sleep = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT,Refresh,Regen and movement gear
	sets.Idle = { --~ PDT-66 MDT-51 M.Eva+606 Refresh+1 Regain+10 DEF+818 MDB+49 Regen+6 HP+529 Eva+500
		goals = { body = "Hashishin Mintan +3", hands = "Hashi. Bazu. +3", legs = "Hashishin Tayt +3", feet = "Hashi. Basmak +3", waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Gleti's Cuirass", --~ PDT-9 M.Eva+102 Regain+3 DEF+184 MDB+15 HP+91
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Gleti's Breeches", --~ PDT-8 M.Eva+112 Regain+3 DEF+165 MDB+14 HP+79
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 MDB+5 HP+68 Eva+119
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 DEF+10 HP+100
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4 DEF+17
	}

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ DT-56 M.Eva+739 Refresh+1 Regain+2 DEF+790 MDB+35 Regen+9 HP+699 Eva+586
		goals = { body = "Hashishin Mintan +3", hands = "Hashi. Bazu. +3", legs = "Hashishin Tayt +3", feet = "Hashi. Basmak +3", waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Falcon Eye", --~ HP+10
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Nyame Mail", --~ M.Eva+139 DT-9 MDB+8 DEF+189 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = "Nyame Flanchard", --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	sets.Movement = {
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' }, priority = 1 },
	}

	-- Set to be used if you get cursna casted on you
	sets.Cursna_Received = {
		neck = "Nicander's Necklace",
		waist = "Gishdubar Sash",
		left_ring = { name = "Eshmun's Ring", bag = "wardrobe1", priority = 2 },
		right_ring = { name = "Eshmun's Ring", bag = "wardrobe2", priority = 1 },
	}

	-- ============================================================================
	-- TP (ENGAGED)
	-- ============================================================================

	sets.Subtle_Blow = {
		neck = "Bathy Choker +1",
		left_ring = { name = "Chirich Ring +1", bag = "wardrobe2" },
	}

	sets.OffenseMode = { --~ Acc+310 Haste+49 STP+66 DA+23 DT-51 STR+125 DEX+183 PDL+17
		goals = { neck = { name = "Mirage Stole +2", augments = { "Path: A" } }, waist = "Reiki Yotai", right_ear = { name = "Hashi. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+15", "Mag. Acc.+15", "\"Dbl.Atk.\"+5" } }, left_ring = "Epona's Ring", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.TP = { --~ Acc+310 Haste+49 STP+66 DA+23 DT-51 STR+125 DEX+183 PDL+17
		goals = { waist = "Windbuffet Belt +1", right_ear = "Telos Earring", left_ring = "Epona's Ring", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.DT = set_combine(sets.OffenseMode.TP, { --~ Acc+360 Haste+49 DT-50 STP+66 M.Eva+701 DA+23 STR+125 DEX+183
		goals = { waist = "Windbuffet Belt +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	sets.OffenseMode.ACC = set_combine(sets.OffenseMode.DT, { --~ Acc+418 Haste+40 STP+64 DT-50 STR+106 DEX+196 DA+7 PDL+17
		goals = { waist = "Windbuffet Belt +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Falcon Eye", --~ Acc+13 DEX+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode.DT, { --~ Acc+310 Haste+45 STP+71 DA+20 DT-50 PDL+23 DEX+195 STR+107
		goals = { waist = "Windbuffet Belt +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ PDL+3 DT-3 STR+3
		head = "Malignance Chapeau", --~ Acc+50 Haste+6 STP+8 DEX+40 PDL+3 DT-6
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 PDL+6 DT-9 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 PDL+4 STR+25
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 PDL+5 STR+28 DT-7
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 PDL+2 DT-4
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.DT, { --~ Acc+354 Haste+50 M.Eva+724 DT-51 STP+71 DA+20 MDB+29 STR+108
		goals = { waist = "Reiki Yotai", left_ear = "Telos Earring", left_ring = "Chirich Ring +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Malignance Chapeau", --~ Acc+50 M.Eva+123 Haste+6 DT-6 STP+8 MDB+5
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Malignance Gloves", --~ Acc+50 M.Eva+112 Haste+4 DT-5 STP+12 MDB+4
		legs = "Malignance Tights", --~ Acc+50 Haste+9 M.Eva+150 DT-7 STP+10 MDB+7
		feet = "Malignance Boots", --~ Acc+50 M.Eva+150 Haste+3 DT-4 STP+9 MDB+5
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.OffenseMode.SB = set_combine(sets.OffenseMode, { --~ Acc+314 Haste+48 STP+65 SB+21 DT-50 DA+12 STR+110 DEX+183
		goals = { neck = { name = "Mirage Stole +2", augments = { "Path: A" } }, waist = "Reiki Yotai", right_ear = { name = "Hashi. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+15", "Mag. Acc.+15", "\"Dbl.Atk.\"+5" } }, left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Null Masque", priority = 3 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Malignance Tabard", priority = 2 }, --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = { name = "Malignance Gloves", priority = 1 }, --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ Haste+5 DT-5
		right_ear = "Digni. Earring", --~ Acc+10 SB+5 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.DualWield = {
		waist = "Reiki Yotai",
		left_ear = "Eabani Earring",
	}

	-- Note that the Mote library will unlock these gear spots when used.
	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		body = "Volte Jupon",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells
	-- 10% FC from sword
	sets.Precast.FastCast = { --~ FC+13 DT-42 HP+492 Haste+23
		goals = { ammo = "Impatiens", head = { name = "Carmine Mask +1", augments = { "Accuracy+20", "Mag. Acc.+12", "\"Fast Cast\"+4" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = "Aya. Cosciales +2", feet = { name = "Carmine Greaves +1", augments = { "HP+80", "MP+80", "Phys. dmg. taken -4" } }, neck = "Voltsurge Torque", waist = "Witful Belt", left_ear = "Etiolation Earring", left_ring = "Lebeche Ring", right_ring = "Weather. Ring", back = { name = "Rosmerta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Jhakri Coronal +2", --~ Haste+3
		body = "Taeon Tabard", --~ FC+4 HP+59 Haste+4
		hands = "Nyame Gauntlets", --~ DT-7 HP+91 Haste+3
		legs = "Nyame Flanchard", --~ DT-8 HP+114 Haste+5
		feet = "Nyame Sollerets", --~ DT-7 HP+68 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 Haste+5
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Jhakri Ring",
		back = "Solemnity Cape", --~ DT-4
	}  -- 79 and 10% Quick Magic

	sets.Precast.BlueMagic = set_combine(sets.Precast.FastCast, { goals = sets.Precast.FastCast.goals })

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {
		--Total = 15 merits + 84 gear = 99 - Cap is 105
		ammo = "Staunch Tathlum +1",  -- 11
		hands = { name = "Amalric Gages +1", augments = { 'INT+12', 'Mag. Acc.+20', '"Mag.Atk.Bns."+20' } },  --11
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } },  -- 20
		feet = { name = "Amalric Nails +1", augments = { 'MP+80', 'Mag. Acc.+20', '"Mag.Atk.Bns."+20' } },  --16
		waist = "Rumination Sash",  --10
	}

	-- Cure Set
	sets.Midcast.Cure = { --~ Cure+18 MND+198 DT-51 VIT+182 Haste+39 Cure II+1 Conserve MP+9 FC+1
		goals = { body = "Hashishin Mintan +3", legs = "Hashishin Tayt +3", feet = { name = "Medium's Sabots", augments = { "MP+50", "MND+10", "\"Conserve MP\"+7", "\"Cure\" potency +5%" } }, neck = "Incanter's Torque", left_ear = "Mendi. Earring", right_ear = "Hashi. Earring +1", left_ring = "Lebeche Ring", right_ring = "Menelaus's Ring", back = { name = "Rosmerta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = "Null Masque", --~ MND+50 VIT+50 DT-10 Haste+10
		body = "Nyame Mail", --~ MND+37 VIT+42 DT-9 Haste+3
		hands = "Telchine Gloves", --~ Cure+10 MND+33 VIT+23 Haste+3
		legs = "Nyame Flanchard", --~ MND+32 DT-8 VIT+30 Haste+5
		feet = "Nyame Sollerets", --~ MND+26 DT-7 VIT+24 Haste+3
		neck = "Elite Royal Collar", --~ DT-5 VIT+10
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = "Alabaster Earring", --~ DT-5 Haste+5
		right_ear = "Regal Earring", --~ MND+10
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Lehko's Ring", --~ Haste+10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	}  --35 %

	-- Enhancing Skill
	sets.Midcast.Enhancing = { --~ DT-50 Enh. skill+12 Conserve MP+14 Haste+28 FC+4
		goals = { body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Olympus Sash", left_ear = "Mimir Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Rosmerta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 Haste+10
		body = { name = "Gyve Doublet", priority = 4 }, --~ Conserve MP+6 Haste+3
		hands = { name = "Nyame Gauntlets", priority = 2 }, --~ DT-7 Haste+3
		legs = "Malignance Tights", --~ DT-7 Haste+9
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Calamitous Earring", --~ Conserve MP+4
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Kishar Ring", --~ FC+4
		back = "Perimede Cape", --~ Enh. skill+7
	}

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = {}

	sets.Midcast.Nuke = { --~ M.Acc+369 MAB+168 INT+192 DT-52 M.Dmg+25
		goals = { ammo = "Pemphredo Tathlum", head = "Hashishin Kavuk +3", body = "Hashishin Mintan +3", hands = "Hashi. Bazu. +3", legs = "Hashishin Tayt +3", feet = "Hashi. Basmak +3", waist = "Orpheus's Sash", left_ear = "Friomisi Earring", left_ring = "Shiva Ring +1", back = { name = "Rosmerta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Jhakri Coronal +2", --~ M.Acc+44 MAB+41 INT+36
		body = "Egbesu Frock", --~ M.Acc+45 MAB+30 INT+45 M.Dmg+10 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 MAB+30 INT+28 DT-7
		legs = "Slate Slops", --~ M.Acc+50 INT+48 MAB+30 M.Dmg+15 DT-6
		feet = "Nyame Sollerets", --~ M.Acc+40 MAB+30 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Regal Earring", --~ MAB+7 INT+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- Blue Magic
	sets.Midcast.BlueMagic = {}
	sets.Midcast.BlueMagic.Skill = set_combine(sets.Midcast.Enhancing, { --~ M.Acc+417 BLUESKILL+10 DT-50
		goals = { body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Olympus Sash", left_ear = "Mimir Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Rosmerta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Hydrocera", --~ M.Acc+6
		head = { name = "Null Masque", priority = 4 }, --~ M.Acc+50 DT-10
		body = { name = "Malignance Tabard", priority = 3 }, --~ M.Acc+50 DT-9
		hands = { name = "Malignance Gloves", priority = 2 }, --~ M.Acc+50 DT-5
		legs = "Malignance Tights", --~ M.Acc+50 DT-7
		feet = "Malignance Boots", --~ M.Acc+50 DT-4
		neck = { name = "Null Loop", priority = 1 }, --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Hashishin Earring", --~ BLUESKILL+10 M.Acc+7
		left_ring = "Murky Ring", --~ DT-10 M.Acc+4
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.BlueMagic.Nuke = set_combine(sets.Midcast.Nuke, { goals = sets.Midcast.Nuke.goals })
	sets.Midcast.BlueMagic.Healing = set_combine(sets.Midcast.Cure, { goals = sets.Midcast.Cure.goals })
	sets.Midcast.BlueMagic.Enmity = set_combine(sets.Enmity, {})

	sets.Midcast.BlueMagic.ACC = set_combine(sets.Idle, { --~ M.Acc+400 MND+214 INT+157 Enf. duration+10 DT-50
		goals = { ammo = "Pemphredo Tathlum", head = "Hashishin Kavuk +3", body = "Hashishin Mintan +3", hands = "Hashi. Bazu. +3", legs = "Hashishin Tayt +3", feet = "Hashi. Basmak +3", left_ear = "Telos Earring", right_ear = "Hashi. Earring +1", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 MND+45 INT+45 DT-7
		hands = "Malignance Gloves", --~ M.Acc+50 MND+42 INT+11 DT-5
		legs = "Slate Slops", --~ M.Acc+50 MND+48 INT+48 DT-6
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Digni. Earring", --~ M.Acc+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		neck = "Nodens Gorget",
		waist = "Siegel Sash",
		left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" },
		right_ring = { name = "Stikini Ring +1", bag = "wardrobe2" },
	})

	sets.Midcast["Refresh"] = set_combine(sets.Midcast.Enhancing, { waist = "Gishdubar Sash" })

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast["Feather Tickle"] = set_combine(sets.Midcast.BlueMagic.ACC, {
		ammo = "Pemphredo Tathlum",
		head = { name = "Carmine Mask +1", augments = { 'Accuracy+20', 'Mag. Acc.+12', '"Fast Cast"+4' } },
		body = "Hashishin Mintan +3",
		hands = "Hashi. Bazu. +3",
		legs = "Hashishin Tayt +3",
		feet = "Hashi. Basmak +3",
		neck = "Null Loop",
		waist = "Null Belt",
		left_ear = "Crep. Earring",
		right_ear = "Hashi. Earring +1",
		left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" },
		right_ring = "Weather. Ring",
		back = { name = "Rosmerta's Cape", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10', 'Spell interruption rate down-10%' } },
	})

	sets.Midcast["Reaving Wind"] = set_combine(sets.Midcast.BlueMagic.ACC, {
		ammo = "Pemphredo Tathlum",
		head = { name = "Carmine Mask +1", augments = { 'Accuracy+20', 'Mag. Acc.+12', '"Fast Cast"+4' } },
		body = "Hashishin Mintan +3",
		hands = "Hashi. Bazu. +3",
		legs = "Hashishin Tayt +3",
		feet = "Hashi. Basmak +3",
		neck = "Null Loop",
		waist = "Null Belt",
		left_ear = "Crep. Earring",
		right_ear = "Hashi. Earring +1",
		left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" },
		right_ring = "Weather. Ring",
		back = { name = "Rosmerta's Cape", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10', 'Spell interruption rate down-10%' } },
	})

	sets.Midcast["Cruel Joke"] = set_combine(sets.Midcast.BlueMagic.ACC, {
		ammo = "Pemphredo Tathlum",
		head = { name = "Carmine Mask +1", augments = { 'Accuracy+20', 'Mag. Acc.+12', '"Fast Cast"+4' } },
		body = "Hashishin Mintan +3",
		hands = "Hashi. Bazu. +3",
		legs = "Hashishin Tayt +3",
		feet = "Hashi. Basmak +3",
		neck = "Null Loop",
		waist = "Null Belt",
		left_ear = "Crep. Earring",
		right_ear = "Hashi. Earring +1",
		left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" },
		right_ring = "Weather. Ring",
		back = { name = "Rosmerta's Cape", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10', 'Spell interruption rate down-10%' } },
	})

	sets.Midcast['Entomb'] = set_combine(sets.Midcast.BlueMagic.Nuke, { neck = "Quanpur Necklace" })

	sets.Diffusion = { feet = { name = "Luhlaza Charuqs +1", augments = { 'Enhances "Diffusion" effect' } } }

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA["Azure Lore"] = {}
	sets.JA["Chain Affinity"] = {}
	sets.JA["Burst Affinity"] = {}
	sets.JA["Diffusion"] = {}
	sets.JA["Efflux"] = {}
	sets.JA["Unbridled Learning"] = {}
	sets.JA["Unbridled Wisdom"] = {}

	-- Dancer JA Section

	sets.Flourish = set_combine(sets.Idle.DT, {})
	sets.Jig = set_combine(sets.Idle.DT, {})
	sets.Step = set_combine(sets.OffenseMode.DT, { --~ Acc+418 Haste+40 STP+64 DT-50 STR+106 DEX+196 DA+7 PDL+17
		goals = { waist = "Windbuffet Belt +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Falcon Eye", --~ Acc+13 DEX+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.Samba = set_combine(sets.Idle.DT, {})

	sets.Waltz = set_combine(sets.OffenseMode.DT, { --~ CHR+170 Waltz+10 VIT+199 DT-50 HP+589 PDT-9
		goals = { ammo = "Yamarang", hands = "Slither Gloves +1", legs = "Dashing Subligar", waist = "Windbuffet Belt +1", back = { name = "Rosmerta's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "DEX+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = "Null Masque", --~ CHR+28 VIT+50 DT-10 HP+100
		body = "Gleti's Cuirass", --~ Waltz+10 CHR+26 VIT+39 HP+91 PDT-9
		hands = "Nyame Gauntlets", --~ CHR+24 VIT+44 DT-7 HP+91
		legs = "Nyame Flanchard", --~ CHR+24 VIT+30 DT-8 HP+114
		feet = "Nyame Sollerets", --~ CHR+38 VIT+24 DT-7 HP+68
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Regal Earring", --~ CHR+10
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Metamor. Ring +1", --~ CHR+6
		back = "Twilight Cape", --~ HP+25
	})  -- 30% Potency

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	sets.WS = { --~ WSD+30 Acc+325 Att+266 STR+173 TP Bonus+250 DA+27 DT-43 TA+2
		goals = { head = "Hashishin Kavuk +3", neck = { name = "Mirage Stole +2", augments = { "Path: A" } }, right_ear = "Ishvara Earring", left_ring = "Epaminondas's Ring", right_ring = "Epona's Ring", back = { name = "Rosmerta's Cape", augments = { "MND+20", "Accuracy+20 Attack+20", "MND+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 Att+41 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 Att+39 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Beithir Ring", --~ WSD+2 STR+3
		right_ring = "Ilabrat Ring", --~ Att+25
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}

	-- This will augement the WS sets when in the Subtle Blow statnce
	sets.WS.SB = sets.Subtle_Blow

	sets.WS['Black Halo'] = {
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Hashishin Kavuk +3",
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "Mirage Stole +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Ishvara Earring",
		left_ring = "Epaminondas's Ring",
		right_ring = "Epona's Ring",
		back = { name = "Rosmerta's Cape", augments = { 'MND+20', 'Accuracy+20 Attack+20', 'MND+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	sets.WS['Expiacion'] = {
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Hashishin Kavuk +3",
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "Mirage Stole +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Ishvara Earring",
		left_ring = "Epaminondas's Ring",
		right_ring = "Epona's Ring",
		back = { name = "Rosmerta's Cape", augments = { 'MND+20', 'Accuracy+20 Attack+20', 'MND+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	sets.WS['Chant du Cygne'] = {
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = { name = "Adhemar Bonnet +1", augments = { 'DEX+12', 'AGI+12', 'Accuracy+20' } },
		body = { name = "Gleti's Cuirass", augments = { 'Path: A' } },
		hands = { name = "Gleti's Gauntlets", augments = { 'Path: A' } },
		legs = { name = "Gleti's Breeches", augments = { 'Path: A' } },
		feet = { name = "Gleti's Boots", augments = { 'Path: A' } },
		neck = { name = "Mirage Stole +2", augments = { 'Path: A' } },
		waist = "Fotia Belt",
		left_ear = "Odr Earring",
		right_ear = "Hashi. Earring +1",
		left_ring = "Lehko's Ring",
		right_ring = "Epona's Ring",
		back = { name = "Rosmerta's Cape", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'DEX+10', '"Dbl.Atk."+10', 'Damage taken-5%' } },
	}
end

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-------------------------------------------------------------------------------------------------------------------
-- DO NOT EDIT BELOW THIS LINE UNLESS YOU NEED TO MAKE JOB SPECIFIC RULES
-------------------------------------------------------------------------------------------------------------------

-- Called when the player's subjob changes.
function sub_job_change_custom(new, old)
	-- Typically used for Macro pallet changing
end

--Adjust custom precast actions
function pretarget_custom(spell,action)

end

-- Augment basic equipment sets
function precast_custom(spell)
	equipSet = {}
	if spell.type == 'WeaponSkill' then
		if state.OffenseMode.value == "MEVA" then
			equipSet = set_combine(equipSet, { neck="Warder's Charm +1", })
		end
	end
	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}

	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = {}

	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	equipSet = {}

	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}

	return equipSet
end

function pet_change_custom(pet,gain)
	equipSet = {}

	return equipSet
end

function pet_midcast_custom(spell)
	equipSet = {}

	return equipSet
end

function pet_aftercast_custom(spell)
	equipSet = {}

	return equipSet
end

--Function is called when a self command is issued
function self_command_custom(command)
	if command == 'jobmode' then
		if state.JobMode.value == 'AoE' then
			send_command('input //aset spellset magic;input /macro book 8;wait .1; input /macro set 2')
		else
			send_command('input //aset spellset tp;input /macro book 8;wait .1; input /macro set 1')
		end
	end
end

function check_buff_JA()
	buff = 'None'
	--local ja_recasts = windower.ffxi.get_ability_recasts()
	return buff
end

function check_buff_SP()
	buff = 'None'
	local sp_recasts = windower.ffxi.get_spell_recasts()
	if not buffactive['Phalanx'] and sp_recasts[517] == 0 and player.mp >= 19 then
		buff = "Metallic Body"
	elseif not buffactive['Aquaveil'] and sp_recasts[55] == 0 and player.mp > 12 then
		buff = "Aquaveil"
	elseif not buffactive['Defense Boost'] and sp_recasts[547] == 0 and player.mp > 10 then
		buff = "Cocoon"
	end
	return buff
end

-- Function is called when the job lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
