--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "4"
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP', 'PDL', 'ACC', 'DT', 'PDT', 'MEVA', 'CRIT', 'SB')

--Set default mode (TP,ACC,DT,PDL)
state.OffenseMode:set('DT')

--Weapons options, each by the name of the weapon
state.WeaponMode:options('Chango', 'Shining One', 'Naegling', 'Dolichenus', "Ikenga's Axe", "Agwu's Claymore", 'Loxotic Mace', 'Ternion Dagger', 'Drepanum', 'Kaja Staff', 'Karambit', 'Unlocked')
state.WeaponMode:set('Chango')

--Weapon to start on with a support job. Any other support job starts on the one above
Subjob_Weapon = { DRG = 'Naegling' }

-- Initialize Player
jobsetup(LockStylePallet, MacroBook, MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Chango'] = {
		main = "Chango",
		sub = "Utu Grip",
	}

	-- Need list: not in your gear yet (Labraunda), so 'Labraunda' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c needs lists it
	sets.Weapons['Labraunda'] = {
		main = { name = "Labraunda", augments = { 'Path: C' } },
		sub = "Utu Grip",
	}

	sets.Weapons['Shining One'] = {
		main = "Shining One",
		sub = "Utu Grip",
	}

	sets.Weapons["Agwu's Claymore"] = {
		main = "Agwu's Claymore",
		sub = "Utu Grip",
	}

	sets.Weapons['Naegling'] = {
		main = "Naegling",
		sub = "Zantetsuken",
	}

	sets.Weapons['Dolichenus'] = {
		main = "Dolichenus",
		sub = "Zantetsuken",
	}

	sets.Weapons["Ikenga's Axe"] = {
		main = "Ikenga's Axe",
		sub = "Zantetsuken",
	}

	sets.Weapons['Loxotic Mace'] = { main = "Loxotic Mace +1" }

	sets.Weapons['Ternion Dagger'] = {
		main = "Ternion Dagger +1",
		sub = "Naegling",
	}

	sets.Weapons['Drepanum'] = {
		main = "Drepanum",
		sub = "Utu Grip",
	}

	sets.Weapons['Kaja Staff'] = {
		main = "Kaja Staff",
		sub = "Utu Grip",
	}

	sets.Weapons['Karambit'] = { main = "Karambit" }

	-- Not in your gear yet (Ukonvasara), so it has your Chango and is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it
	sets.Weapons['Ukonvasara'] = {
		main = "Chango",
		sub = "Utu Grip",
	}

	-- This stops GS from chaning weapons (Abyssea Proc etc)
	sets.Weapons['Unlocked'] = {}

	-- This is used when you do not have dual wield and is not a two handed weapon
	sets.Weapons.Shield = { sub = "Blurred Shield +1" }
	sets.Weapons.Sleep = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Base set for when the player is not engaged or casting.  Other sets build off this set
	sets.Idle = { --~ DT-56 M.Eva+739 Refresh+1 Regain+4 DEF+787 MDB+43 Regen+6 HP+764 Eva+470
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Sakpata's Plate", priority = 7 }, --~ DT-10 M.Eva+139 MDB+10 DEF+194 HP+136 Eva+74
		hands = { name = "Sakpata's Gauntlets", priority = 2 }, --~ DT-8 M.Eva+112 DEF+146 MDB+6 HP+91 Eva+52
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ DT-9 M.Eva+150 MDB+9 DEF+174 HP+114 Eva+58
		feet = { name = "Sakpata's Leggings", priority = 1 }, --~ DT-6 M.Eva+150 MDB+7 DEF+125 Eva+91 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 HP+110
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	-- 'TP','PDL','ACC','DT','PDT','MEVA','CRIT','SB'

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+758 DT-51 MDB+43 DEF+797 Regen+9 HP+709 Eva+484 Refresh+1
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = { name = "Sakpata's Plate", priority = 6 }, --~ M.Eva+139 DT-10 MDB+10 DEF+194 HP+136 Eva+74
		hands = { name = "Sakpata's Gauntlets", priority = 2 }, --~ M.Eva+112 DT-8 MDB+6 DEF+146 HP+91 Eva+52
		legs = { name = "Sakpata's Cuisses", priority = 5 }, --~ M.Eva+150 DT-9 MDB+9 DEF+174 HP+114 Eva+58
		feet = { name = "Sakpata's Leggings", priority = 1 }, --~ M.Eva+150 DT-6 MDB+7 DEF+125 Eva+91 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 DEF+10
		left_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		right_ring = "Purity Ring", --~ MDT-4 M.Eva+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = {
		feet = "Hermes' Sandals",
		right_ring = "Shneddick Ring",
	}

	-- Set to be used if you get
	sets.Cursna_Received = {
		neck = "Nicander's Necklace",
		waist = "Gishdubar Sash",
		left_ring = { name = "Eshmun's Ring", bag = "wardrobe1", priority = 2 },
		right_ring = { name = "Eshmun's Ring", bag = "wardrobe2", priority = 1 },
	}

	-- ============================================================================
	-- TP (ENGAGED)
	-- ============================================================================

	-- 10 + 19 for Auspice
	sets.Subtle_Blow = {
		body = "Dagon Breast.",  -- 10 SB II
		hands = { name = "Sakpata's Gauntlets", augments = { 'Path: A' } },  -- 8 SB I
		feet = { name = "Sakpata's Leggings", augments = { 'Path: A' } },  -- 15 SB I
		left_ring = "Niqmaddu Ring",  -- 5 SB II
	}

	--WAR Double attack
	--28% Job Trait
	--5% Merits

	-- Sets the base equipset for OffenseMode
	sets.OffenseMode = { --~ Acc+317 Haste+38 DA+66 STP+34 STR+212 DT-50 Att+335 Crit+29
		goals = { body = "Dagon Breast.", left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Boii Mask +3", --~ Acc+61 Haste+7 DA+7 STR+43 DT-11 Att+71
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 Att+53
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 DA+6 STR+24 DT-8 PDL+6
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = "Pumm. Calligae +4", --~ Acc+56 Haste+4 DA+9 STP+4 STR+24 Att+45
		neck = "War. Beads +2", --~ Acc+25 DA+7 STR+15 Att+25 DEX+15
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Boii Earring", --~ DA+7 Acc+6 SB+5
		left_ring = "Moonlight Ring", --~ Acc+8 STP+5 DT-5 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DT-5 DEX+20 Att+20
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })
	--This set is used when OffenseMode is ACC and Enaged
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+455 Haste+35 DA+38 STP+24 STR+179 DT-50 DEX+184 Crit+16
		goals = { body = "Dagon Breast.", left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Boii Mask +3", --~ Acc+61 Haste+7 DA+7 STR+43 DT-11 Crit+6
		body = "Boii Lorica +2", --~ Acc+54 Haste+3 STP+10 DT-13 STR+38 DEX+34
		hands = "Pumm. Mufflers +4", --~ Acc+58 Haste+5 STR+28 DEX+47 PDT-7
		legs = "Pumm. Cuisses +4", --~ Acc+66 Haste+6 DA+11 STR+40 PDT-5
		feet = "Pumm. Calligae +4", --~ Acc+56 Haste+4 DA+9 STP+4 STR+24 DEX+31
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DT-5 DEX+20 Att+20
	})
	--This set is used when OffenseMode is CRIT and Engaged
	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, { --~ Acc+280 Haste+45 Crit+31 DA+50 Crit dmg+17 STP+21 STR+210 DEX+165
		goals = { body = "Dagon Breast.", left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Yetshila +1", --~ Crit dmg+6 Crit+2
		head = "Boii Mask +3", --~ Acc+61 Haste+7 Crit+6 DA+7 STR+43 DT-11
		body = "Hjarrandi Breast.", --~ Acc+47 Crit+13 STP+10 STR+38 DT-12 DEX+24
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 DA+6 DEX+35 STR+24 DT-8
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = "Boii Calligae +1", --~ Haste+6 Acc+27 Crit dmg+11 DEX+19 STR+16
		neck = "War. Beads +2", --~ Acc+25 DA+7 DEX+15 STR+15 Att+25
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Boii Earring", --~ DA+7 Acc+6 SB+5
		left_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
		right_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DEX+20 DT-5 Att+20
	})

	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+317 Haste+38 DT-50 DA+66 STP+34 M.Eva+554 STR+212 HP+781
		goals = { left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Boii Mask +3", --~ Acc+61 Haste+7 DT-11 DA+7 M.Eva+98 STR+43
		body = "Hjarrandi Breast.", --~ Acc+47 DT-12 STP+10 HP+228 Crit+13 M.Eva+69
		hands = "Sakpata's Gauntlets", --~ Acc+42 DT-8 Haste+4 DA+6 M.Eva+112 STR+24
		legs = "Sakpata's Cuisses", --~ Acc+42 DT-9 Haste+4 M.Eva+150 DA+7 STR+49
		feet = "Pumm. Calligae +4", --~ Acc+56 Haste+4 DA+9 M.Eva+125 STP+4 STR+24
		neck = "War. Beads +2", --~ Acc+25 DA+7 HP+100 STR+15 Att+25 DEX+15
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Boii Earring", --~ DA+7 Acc+6 SB+5
		left_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DT-5 DA+10 DEX+20 Att+20
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode, { --~ Acc+317 Haste+38 DA+66 STP+34 STR+212 DT-50 Crit+29 PDL+13
		goals = { body = "Dagon Breast.", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ring = "Sroda Ring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 STR+4
		head = "Boii Mask +3", --~ Acc+61 Haste+7 DA+7 STR+43 DT-11 Crit+6
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 DT-12 STR+38 DEX+24
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 DA+6 PDL+6 DT-8 STR+24
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 PDL+7 STR+49 DT-9
		feet = "Pumm. Calligae +4", --~ Acc+56 Haste+4 DA+9 STP+4 STR+24 DEX+31
		neck = "War. Beads +2", --~ Acc+25 DA+7 STR+15 DEX+15
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Boii Earring", --~ DA+7 Acc+6 SB+5
		left_ring = "Moonlight Ring", --~ Acc+8 STP+5 DT-5
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DT-5 DEX+20
	})

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, { --~ Acc+330 M.Eva+754 Haste+31 DT-50 DA+54 MDB+42 STP+26 STR+196
		goals = { body = "Dagon Breast.", left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Sakpata's Helm", --~ Acc+42 M.Eva+123 Haste+4 DT-7 DA+5 MDB+7
		body = "Sakpata's Plate", --~ Acc+42 M.Eva+139 DT-10 Haste+2 DA+8 MDB+10
		hands = "Sakpata's Gauntlets", --~ Acc+42 M.Eva+112 Haste+4 DT-8 DA+6 MDB+6
		legs = "Sakpata's Cuisses", --~ Acc+42 M.Eva+150 Haste+4 DT-9 DA+7 MDB+9
		feet = "Sakpata's Leggings", --~ Acc+43 M.Eva+150 DT-6 Haste+2 MDB+7 DA+4
		neck = "War. Beads +2", --~ Acc+25 DA+7 HP+100 STR+15 Att+25 DEX+15
		waist = "Null Belt", --~ Acc+30 M.Eva+30 MDB+3
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Boii Earring", --~ DA+7 Acc+6 SB+5
		left_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	-- Max SB set (SB 50 and SBII 15) Need auspice (29) to cap
	sets.OffenseMode.SB = set_combine(sets.OffenseMode, { --~ Acc+284 Haste+37 DA+51 SB+29 STP+28 STR+192 DT-50 Att+292
		goals = { left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Boii Mask +3", --~ Acc+61 Haste+7 DA+7 STR+43 DT-11 Att+71
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 Att+53
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 SB+8 DA+6 STR+24 DT-8
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = "Pumm. Calligae +4", --~ Acc+56 Haste+4 DA+9 STP+4 STR+24 Att+45
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Boii Earring", --~ DA+7 SB+5 Acc+6
		left_ring = "Niqmaddu Ring", --~ SB II+5 QA+3 STR+10 DEX+10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DT-5 DEX+20 Att+20
	})

	--These base set are used when an aftermath is active and player is enaged and correct weapon type set (Augments the current OffenseMode)
	--If you don't specify a weapon mode it will use it regardless of Mythic,Empy,Relic,Aeonic

	sets.OffenseMode.AM = {}  -- This is for Relic AM only
	sets.OffenseMode.AM1 = {}  -- All AM1 Types
	sets.OffenseMode.AM2 = {}  -- All AM2 Types
	sets.OffenseMode.AM3 = {}  -- All AM3 Types

	-- This is how you specify a Weapon Mode AM set by Weapon Mode (examples)
	sets.OffenseMode.AM['Bravura'] = {}
	sets.OffenseMode.AM1['Ukonvasara'] = {}
	sets.OffenseMode.AM2['Ukonvasara'] = {}
	sets.OffenseMode.AM3['Ukonvasara'] = {}
	sets.OffenseMode.AM3['Farsha'] = {}
	sets.OffenseMode.AM1['Conqueror'] = {}
	sets.OffenseMode.AM2['Laphria'] = {}

	sets.DualWield = {
		waist = "Reiki Yotai",
		right_ear = "Eabani Earring",
	}

	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		body = "Volte Jupon",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = set_combine(sets.Idle, {})

	-- For Cure Cast Time reduction
	sets.Precast.Cure = {}

	-- For Enhancing Cast Time reduction
	sets.Precast.Enhancing = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+14 DT-49 HP+1092 Haste+22 HP%+10
		goals = { ammo = "Sapience Orb", body = "Sacro Breastplate", hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, neck = "Voltsurge Torque", left_ear = "Etiolation Earring", left_ring = "Prolix Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Sakpata's Helm", --~ FC+8 DT-7 HP+91 Haste+4
		body = "Hjarrandi Breast.", --~ DT-12 HP+228
		hands = "Souv. Handsch. +1", --~ HP+239 Haste+4
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = "Souveran Schuhs +1", --~ HP+227 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 Haste+5
		left_ring = "Moonlight Ring", --~ DT-5 HP+110
		right_ring = "Naji's Loop", --~ FC+1
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" }, --~ DT-5
	}  --44%

	-- For instant casts (Like Raises/Reraise)
	sets.Precast.QuickMagic = {}

	sets.Precast.Enmity = {
		ammo = "Sapience Orb",  -- 2
		head = { name = "Souv. Schaller +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },  --9
		body = { name = "Souv. Cuirass +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },  --20
		hands = { name = "Souv. Handsch. +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },  --9
		legs = { name = "Souv. Diechlings +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },  --9
		feet = { name = "Souveran Schuhs +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },  --9
		neck = "Moonlight Necklace",  --15
		left_ear = "Cryptic Earring",  --4
		right_ear = "Trux Earring",  --5
		left_ring = "Petrov Ring",  --4
		right_ring = "Eihwaz Ring",  --5
	}  --91

	sets.Precast['Utsusemi: Ichi'] = {}
	sets.Precast['Utsusemi: Ni'] = {}

	-- Ranged Attack
	sets.Precast.RA = {}
	sets.Precast.RA.ACC = {}
	sets.Precast.RA.Flurry = {}
	sets.Precast.RA.Flurry_II = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {
		ammo = "Staunch Tathlum +1",  --11
		--feet={ name="Odyssean Greaves", augments={'Attack+1','"Fast Cast"+6',}}, --20
		neck = "Moonlight Necklace",  --15
		waist = "Audumbla Sash",  --10
		left_ear = "Magnetic Earring",  --8
	}

	-- Enhancing
	sets.Midcast.Enhancing = {}
	sets.Midcast.Enhancing.Others = {}

	-- Enfeebling
	sets.Midcast.Enfeebling = {}
	-- Skill Based ('Dispel','Aspir','Aspir II','Aspir III','Drain','Drain II','Drain III','Frazzle','Frazzle II','Stun','Poison','Poison II','Poisonga')
	sets.Midcast.Enfeebling.MACC = {}
	-- Potency Basted ('Paralyze','Paralyze II','Slow','Slow II','Addle','Addle II','Distract','Distract II','Distract III','Frazzle III','Blind','Blind II')
	sets.Midcast.Enfeebling.Potency = {}
	-- Duration Based ('Sleep','Sleep II','Sleepga','Sleepga II','Diaga','Dia','Dia II','Dia III','Bio','Bio II','Bio III','Silence','Gravity','Gravity II','Inundation','Break','Breakaga', 'Bind', 'Bind II')
	sets.Midcast.Enfeebling.Duration = {}

	-- Ranged Attack Gear (Normal Midshot)
	sets.Midcast.RA = {}
	sets.Midcast.RA.ACC = {}
	sets.Midcast.RA.PDL = {}
	sets.Midcast.RA.CRIT = {}
	sets.Midcast.RA.AM3 = {}

	-- Healing
	sets.Midcast.Cure = {}
	sets.Midcast.Curaga = set_combine(sets.Midcast.Cure, {})
	sets.Midcast.Regen = {}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = { waist = "Siegel Sash" }
	sets.Midcast['Utsusemi: Ichi'] = {}
	sets.Midcast['Utsusemi: Ni'] = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Dancer JA
	sets.Flourish = set_combine(sets.Idle.DT, {})
	sets.Jig = set_combine(sets.Idle.DT, {})
	sets.Step = set_combine(sets.OffenseMode.DT, { --~ Acc+455 Haste+35 DA+38 STP+24 STR+179 DT-50 DEX+184 Crit+16
		goals = { left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Boii Mask +3", --~ Acc+61 Haste+7 DA+7 STR+43 DT-11 Crit+6
		body = "Boii Lorica +2", --~ Acc+54 Haste+3 STP+10 DT-13 STR+38 DEX+34
		hands = "Pumm. Mufflers +4", --~ Acc+58 Haste+5 STR+28 DEX+47 PDT-7
		legs = "Pumm. Cuisses +4", --~ Acc+66 Haste+6 DA+11 STR+40 PDT-5
		feet = "Pumm. Calligae +4", --~ Acc+56 Haste+4 DA+9 STP+4 STR+24 DEX+31
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DT-5 DEX+20 Att+20
	})
	sets.Waltz = set_combine(sets.OffenseMode.DT, { --~ CHR+181 VIT+235 DT-51 HP+712
		goals = { left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = "Hjarrandi Helm", --~ CHR+38 VIT+44 DT-10 HP+114
		body = "Hjarrandi Breast.", --~ CHR+35 VIT+51 DT-12 HP+228
		hands = "Sakpata's Gauntlets", --~ CHR+26 VIT+47 DT-8 HP+91
		legs = "Nyame Flanchard", --~ CHR+24 VIT+30 DT-8 HP+114
		feet = "Pumm. Calligae +4", --~ CHR+38 VIT+31 HP+65
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Thrud Earring", --~ VIT+10
		left_ring = "Metamor. Ring +1", --~ CHR+6
		right_ring = "Niqmaddu Ring", --~ VIT+10
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" }, --~ DT-5
	})

	-- Job Abilities
	sets.JA = {}
	sets.JA["Mighty Strikes"] = {}
	sets.JA["Berserk"] = { -- each of these makes it last longer
		body = "Pumm. Lorica +4",
		feet = "Agoge Calligae +3",
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" },
	}
	sets.JA["Warcry"] = { head = "Agoge Mask +4" }
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Precast.Enmity
	sets.JA["Tomahawk"] = { ammo = "Thr. Tomahawk" }  -- Need to add feet
	sets.JA["Retaliation"] = {}
	sets.JA["Restraint"] = {}
	sets.JA["Blood Rage"] = { body = "Boii Lorica +2" } -- makes it last longer
	sets.JA["Brazen Rush"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ WSD+60 STR+259 Att+369 Acc+298 TP Bonus+250 DA+20 PDL+7 QA+3
		goals = { left_ring = "Karieyh Ring +1", right_ring = "Regal Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Agoge Mask +4", --~ WSD+12 Att+93 STR+40 Acc+42
		body = "Pumm. Lorica +4", --~ WSD+12 Acc+60 STR+40 Att+37
		hands = "Boii Mufflers +2", --~ WSD+8 Acc+52 Att+52 STR+19
		legs = "Boii Cuisses +2", --~ STR+48 Att+63 Acc+53 PDL+7 DA+7
		feet = "Sulev. Leggings +2", --~ WSD+7 Acc+42 Att+46 STR+29 DT-4
		neck = "War. Beads +2", --~ Acc+25 Att+25 STR+15 DA+7
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 STR+10
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" }, --~ WSD+10 STR+30 Acc+20 Att+20 DT-5
	}

	sets.WS.RA = {}

	sets.WS.WSD = {}
	sets.WS.WSD.RA = {}

	sets.WS.MEVA = set_combine(sets.WS, { --~ M.Eva+694 WSD+40 STR+248 Att+348 Acc+292 DT-47 TP Bonus+250 PDL+17
		goals = { left_ring = "Karieyh Ring +1", right_ring = "Regal Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Agoge Mask +4", --~ WSD+12 M.Eva+113 Att+93 STR+40 Acc+42
		body = "Nyame Mail", --~ M.Eva+139 WSD+9 STR+42 Att+53 DT-9 Acc+40
		hands = "Sakpata's Gauntlets", --~ M.Eva+112 Acc+42 DT-8 Att+44 PDL+6 STR+24
		legs = "Sakpata's Cuisses", --~ M.Eva+150 STR+49 DT-9 Acc+42 PDL+7 Att+44
		feet = "Sakpata's Leggings", --~ M.Eva+150 Acc+43 Att+46 STR+29 DT-6 PDL+4
		neck = "War. Beads +2", --~ Acc+25 Att+25 STR+15 DA+7
		waist = "Null Belt", --~ Acc+30 M.Eva+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 STR+10
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" }, --~ WSD+10 STR+30 DT-5 Acc+20 Att+20
	})

	-- Modes
	sets.WS.CRIT = { --~ Acc+334 Crit+31 STR+212 DEX+184 DA+53 Att+339 TP Bonus+250 Crit dmg+6
		goals = { left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Yetshila +1", --~ Crit dmg+6 Crit+2
		head = "Boii Mask +3", --~ Acc+61 Crit+6 STR+43 Att+71 DEX+32 DA+7
		body = "Hjarrandi Breast.", --~ Crit+13 Acc+47 STR+38 Att+53 DEX+24 DT-12
		hands = "Boii Mufflers +2", --~ Acc+52 DEX+42 WSD+8 Att+52 STR+19
		legs = "Boii Cuisses +2", --~ Acc+53 STR+48 Att+63 PDL+7 DA+7
		feet = "Pumm. Calligae +4", --~ Acc+56 DEX+31 DA+9 STR+24 Att+45
		neck = "War. Beads +2", --~ Acc+25 DA+7 DEX+15 STR+15 Att+25
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Boii Earring", --~ DA+7 Acc+6
		left_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
		right_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" }, bag = "wardrobe7" }, --~ Acc+30 DA+10 DEX+20 Att+20 DT-5
	}

	sets.WS.CRIT.RA = {}

	sets.WS.ACC = {}
	sets.WS.ACC.RA = {}

	sets.WS.SB = sets.Subtle_Blow

	sets.WS.SB.RA = {}

	sets.WS.PDL = {}
	sets.WS.PDL.RA = {}

	--These set are used when a weaponskill is used with that level of aftermath with the correct weapon
	--They Augment any built weaponskill set - Same formatting as the OffenseModes
	sets.WS.AM = {}
	sets.WS.AM1 = {}
	sets.WS.AM2 = {}
	sets.WS.AM3 = {}

	sets.WS.AM1['Ukonvasara'] = {}
	sets.WS.AM2['Ukonvasara'] = {}
	sets.WS.AM3['Ukonvasara'] = {}

	sets.WS.AM.RA = {}
	sets.WS.AM1.RA = {}
	sets.WS.AM2.RA = {}
	sets.WS.AM3.RA = {}

	sets.WS.AM1.RA['Some Relic Gun'] = {}
	sets.WS.AM2.RA['Some Relic Gun'] = {}
	sets.WS.AM3.RA['Some Relic Gun'] = {}

	-- Great Axe WS
	sets.WS["Ukko's Fury"] = { --~ STR+244 Acc+352 DA+43 WSD+30 Att+323 Crit+18 TP Bonus+250 DEX+179
		goals = { left_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Yetshila +1", --~ Crit dmg+6 Crit+2
		head = "Boii Mask +3", --~ STR+43 Acc+61 Crit+6 DA+7 Att+71 DEX+32
		body = "Pumm. Lorica +4", --~ STR+40 Acc+60 WSD+12 Att+37 DEX+39
		hands = "Boii Mufflers +2", --~ Acc+52 WSD+8 STR+19 Att+52 DEX+42
		legs = "Boii Cuisses +2", --~ STR+48 Acc+53 DA+7 Att+63 PDL+7
		feet = "Pumm. Calligae +4", --~ Acc+56 STR+24 DA+9 Att+45 DEX+31
		neck = "War. Beads +2", --~ STR+15 Acc+25 DA+7 Att+25 DEX+15
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Boii Earring", --~ DA+7 Acc+6
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		right_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" }, --~ STR+30 WSD+10 Acc+20 Att+20 DT-5
	}

	sets.WS["Upheaval"] = { --~ WSD+60 VIT+209 Att+369 Acc+298 STR+259 TP Bonus+250 DEX+156 DA+20
		goals = { right_ring = "Regal Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Agoge Mask +4", --~ WSD+12 VIT+40 Att+93 Acc+42 STR+40 DEX+28
		body = "Pumm. Lorica +4", --~ WSD+12 VIT+40 Acc+60 Att+37 STR+40 DEX+39
		hands = "Boii Mufflers +2", --~ VIT+42 WSD+8 Acc+52 Att+52 DEX+42 STR+19
		legs = "Boii Cuisses +2", --~ VIT+35 Att+63 Acc+53 PDL+7 STR+48 DA+7
		feet = "Sulev. Leggings +2", --~ VIT+29 WSD+7 Acc+42 Att+46 STR+29 DEX+19
		neck = "War. Beads +2", --~ Acc+25 Att+25 DA+7 STR+15 DEX+15
		waist = "Sailfi Belt +1", --~ DA+5 TA+2 STR+15 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 VIT+10 STR+10
		left_ring = "Niqmaddu Ring", --~ VIT+10 QA+3 STR+10 DEX+10
		right_ring = "Beithir Ring", --~ WSD+2 VIT+3 STR+3 DEX+3
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" }, bag = "wardrobe7" }, --~ WSD+10 Acc+20 STR+30 Att+20 DT-5
	}

	sets.WS["Full Break"] = {
		ammo = "Knobkierrie",
		head = { name = "Nyame Helm", augments = { 'Path: B' } },
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "War. Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = "Thrud Earring",
		right_ear = "Boii Earring",
		left_ring = "Karieyh Ring +1",
		right_ring = "Regal Ring",
		back = { name = "Cichol's Mantle", augments = { 'STR+20', 'Accuracy+20 Attack+20', 'STR+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	--Axe WS
	sets.WS["Ragin Axe"] = {}
	sets.WS["Smash Axe"] = {}
	sets.WS["Gale Axe"] = {}
	sets.WS["Avalanche Axe"] = {}
	sets.WS["Spinning Axe"] = {}
	sets.WS["Rampage"] = {}
	sets.WS["Calamity"] = {}
	sets.WS["Mistral Axe"] = {}
	sets.WS["Decimation"] = sets.WS.CRIT
	sets.WS["Bora Axe"] = {}
	sets.WS["Cloudsplitter"] = {}

	--Sword WS
	sets.WS["Fast Blade"] = {}
	sets.WS["Burning Blade"] = {}
	sets.WS["Red Lotus Blade"] = {}
	sets.WS["Flat Blade"] = {}
	sets.WS["Shining Blade"] = {}
	sets.WS["Seraph Blade"] = {}
	sets.WS["Circle Blade"] = {}
	sets.WS["Spirits Within"] = {}
	sets.WS["Vorpal Blade"] = {}
	sets.WS["Savage Blade"] = sets.WS.WSD

	sets.WS["Savage Blade"]['PDL'] = set_combine(sets.WS.WSD, {
		head = { name = "Sakpata's Helm", augments = { 'Path: A' } },
	})

	sets.WS["Sanguine Blade"] = {}
	sets.WS["Requiescat"] = {}

	--Polearm
	sets.WS["Impulse Drive"] = sets.WS.CRIT

	sets.WS["Leg Sweep"] = {
		head = { name = "Nyame Helm", augments = { 'Path: B' } },
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "War. Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Boii Earring",
		left_ring = "Karieyh Ring +1",
		right_ring = "Regal Ring",
		back = { name = "Cichol's Mantle", augments = { 'STR+20', 'Accuracy+20 Attack+20', 'STR+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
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
function pretarget_custom(spell, action)

end

-- Augment basic equipment sets
function precast_custom(spell)
	equipSet = {}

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
function buff_change_custom(name, gain)
	equipSet = {}

	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new, old)
	equipSet = {}

	return equipSet
end

function pet_change_custom(pet, gain)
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

function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()
	if not buffactive['Berserk'] and ja_recasts[1] == 0 then
		buff = "Berserk"
	elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
		buff = "Aggressor"
	elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
		buff = "Warcry"
	end
	if player.sub_job == 'SAM' then
		if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 then
			buff = "Hasso"
		end
	end
	return buff
end

function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
