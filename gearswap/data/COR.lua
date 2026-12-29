--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "18" -- Sub Job macro pallets can be defined in the sub_job_change_custom function below
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Add CRIT the base modes to allow AM3 Critical Builds
state.OffenseMode:options('TP', 'ACC', 'DT', 'PDL', 'CRIT', 'MEVA', 'SB')
state.OffenseMode:set('TP')

--Modes for specific to Corsair
state.WeaponMode:options('Savage Blade', 'Aeolian Edge', 'Evisceration', 'Damage 1')
state.WeaponMode:set('Savage Blade')

--Enable JobMode for UI.
UI_Name = 'TP Mode'

--Melee or Ranged Mode
state.JobMode:options('Standard', 'Melee', 'Ranged', 'Subtle Blow')
state.JobMode:set('Standard')

-- Initialize Player
jobsetup(LockStylePallet, MacroBook, MacroSet)

-- Threshold for Ammunition Warning
Ammo_Warning_Limit = 99

function get_sets()
	-- ============================================================================
	-- AMMO AND INSTRUMENTS
	-- ============================================================================

	-- Ammo Selection
	Ammo.Bullet.RA = "Chrono Bullet"  -- TP Ammo
	Ammo.Bullet.WS = "Chrono Bullet"  -- Physical Weaponskills
	Ammo.Bullet.CRIT = "Chrono Bullet"  -- Critical Hit Mode
	Ammo.Bullet.PDL = "Chrono Bullet"  -- Physical Damage Mode
	Ammo.Bullet.SB = "Chrono Bullet"  -- Subtle Blow Mode
	Ammo.Bullet.MAB = "Living Bullet"  -- Magical Weaponskills
	Ammo.Bullet.MACC = "Chrono Bullet"  -- Magic Accuracy
	Ammo.Bullet.QD = "Hauksbok Bullet"  -- Quick Draw

	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	--Set the weapon options.  This is set below in job customization section

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Savage Blade'] = {
		main = "Naegling",
		sub = { name = "Gleti's Knife", augments = { 'Path: A' } },
		range = "Compensator",
		goals = { range = { name = "Anarchy +2", augments = { 'Delay:+60', 'TP Bonus +1000' } } },
	}

	sets.Weapons['Evisceration'] = {
		main = "Tauret",
		sub = { name = "Gleti's Knife", augments = { 'Path: A' } },
		range = "Compensator",
		goals = { range = { name = "Fomalhaut", augments = { 'Path: A' } } },
	}

	-- Wishlist: not in your gear yet (Rostam, Fomalhaut), so 'Fomalhaut' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Fomalhaut'] = {
		main = { name = "Rostam", augments = { 'Path: A' }, bag = "Wardrobe 4" },
		sub = { name = "Rostam", augments = { 'Path: C' }, bag = "Wardrobe 2" },
		range = { name = "Fomalhaut", augments = { 'Path: A' } },
	}

	-- Wishlist: not in your gear yet (Rostam, Death Penalty), so 'Death Penalty' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Death Penalty'] = {
		main = { name = "Rostam", augments = { 'Path: A' }, bag = "Wardrobe 4" },
		sub = "Tauret",
		range = { name = "Death Penalty", augments = { 'Path: A' } },
	}

	sets.Weapons['Aeolian Edge'] = {
		main = "Tauret",
		sub = "Gleti's Knife",
		range = "Compensator",
		ammo = Ammo.Bullet.MAG_WS,
		goals = { range = { name = "Anarchy +2", augments = { 'Delay:+60', 'TP Bonus +1000' } }, main = { name = "Rostam", augments = { 'Path: A' }, bag = "Wardrobe 4" } },
	}

	-- Hits often for almost nothing, to break weapons without killing, as in the assault Deserter
	sets.Weapons['Damage 1'] = {
		main = "Qutrub Knife",
		sub = "Ethereal Dagger",
	}

	sets.Weapons.Melee = { sub = { name = "Gleti's Knife", augments = { 'Path: A' } } }

	sets.Weapons['Subtle Blow'] = {
		sub = { name = "Gleti's Knife", augments = { 'Path: A' } },  -- Used for SB II
	}

	sets.Weapons.Ranged = { sub = { name = "Kustawi +1", augments = { 'Path: A' } } }

	sets.Weapons.Shield = { sub = { name = "Nusku Shield", priority = 1 } }

	sets.Weapons.Sleep = { range = "Earp" }
	Ammo.Bullet.MAG_WS = "Living Bullet"  -- Magic Weapon Skills

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT,Refresh,Regen with NO movement gear
	sets.Idle = { --~ PDT-56 MDT-50 M.Eva+731 Refresh+1 Regain+4 DEF+800 MDB+35 Regen+6 HP+619 Eva+566
		goals = { body = "Adamantite Armor", waist = "Carrier's Sash", left_ear = "Sanare Earring", right_ring = "Shadow Ring", back = { name = "Camulus's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Phys. dmg. taken-10%" } } },
		ammo = Ammo.Bullet.RA,
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+740 DT-49 MDB+35 DEF+810 Regen+9 Eva+580 HP+674 Refresh+1
		goals = { body = "Adamantite Armor", waist = "Carrier's Sash", left_ear = "Sanare Earring", right_ring = "Shadow Ring", back = { name = "Camulus's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Phys. dmg. taken-10%" } } },
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Nyame Mail", --~ M.Eva+139 DT-9 MDB+8 DEF+189 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = "Nyame Flanchard", --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})
	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Movement = {
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } },
		left_ring = "Murky Ring",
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

	sets.Subtle_Blow = {
		neck = "Bathy Choker +1",
		right_ring = { name = "Chirich Ring +1", bag = "wardrobe2" },
	}

	--The following sets augment the base TP set above for Dual Wielding
	sets.DualWield = {
		waist = "Reiki Yotai",
		right_ear = "Eabani Earring",
	}

	sets.OffenseMode = { --~ Acc+304 Haste+54 STP+68 DA+17 DT-50 STR+121 DEX+183 PDL+17
		goals = { legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring" },
		ammo = Ammo.Bullet.RA,
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Iskur Gorget", --~ STP+8
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--Base TP set to build off when melee'n
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	--This set is used when OffenseMode is DT and Enaged
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+54 DT-50 STP+68 M.Eva+701 DA+17 STR+121 DEX+183
		goals = { legs = "Chas. Culottes +3", left_ear = "Telos Earring", right_ring = "Epona's Ring" },
		head = { name = "Null Masque", priority = 3 }, --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = { name = "Malignance Tabard", priority = 2 }, --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = { name = "Malignance Gloves", priority = 1 }, --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Iskur Gorget", --~ STP+8 HP+30
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ Haste+5 DT-5 HP+100
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is PDL and Enaged
	sets.OffenseMode.PDL = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+54 STP+68 DA+17 DT-50 PDL+17 STR+121 DEX+183
		goals = { left_ear = "Telos Earring", right_ring = "Epona's Ring" },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 PDL+6 DT-9 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 PDL+4 STR+25
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 PDL+5 STR+28 DT-7
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 PDL+2 DT-4
		neck = "Iskur Gorget", --~ STP+8
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is CRIT and Enaged
	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, { --~ Acc+313 Haste+47 STP+57 Crit+22 DEX+206 DT-50 DA+12 STR+109
		goals = { hands = "Chasseur's Gants +3", feet = "Osh. Leggings +1", waist = "Reiki Yotai", left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Camulus's Mantle", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "Rng.Acc.+10", "Crit.hit rate+10", "Damage taken-5%" } } },
		head = "Malignance Chapeau", --~ Acc+50 Haste+6 STP+8 DEX+40 DT-6 STR+11
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DEX+49 DT-9 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Mummu Kecks +2", --~ Acc+45 Haste+6 Crit+7 STR+33 DT-5 DEX+11
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Chas. Earring +1", --~ Acc+14 Crit+5
		left_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+409 Haste+40 STP+59 DT-50 STR+106 DEX+193 DA+7 Crit+15
		goals = { legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring" },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Chas. Earring +1", --~ Acc+14 Crit+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	-- Subtle Blow Set
	sets.OffenseMode.SB = set_combine(sets.OffenseMode, { --~ Acc+306 Haste+34 SB+30 STP+44 DA+14 DT-51 STR+116 DEX+170
		goals = { body = "Adamantite Armor", legs = "Chas. Culottes +3", left_ear = "Telos Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = { name = "Null Masque", priority = 3 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Malignance Tabard", priority = 2 }, --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = { name = "Malignance Gloves", priority = 1 }, --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Mummu Gamash. +2", --~ Acc+42 Haste+4 SB+9 DEX+37 Crit+5 STR+16
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Digni. Earring", --~ Acc+10 SB+5 STP+3
		left_ring = "Defending Ring", --~ DT-10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is MEVA and Enaged
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.DT, { --~ Acc+294 Haste+50 M.Eva+724 DT-50 STP+59 DA+22 MDB+29 STR+136
		goals = { legs = "Chas. Culottes +3", waist = "Carrier's Sash", left_ear = "Telos Earring", back = { name = "Camulus's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Phys. dmg. taken-10%" } } },
		head = "Nyame Helm", --~ Acc+47 M.Eva+123 Haste+6 DT-7 DA+3 MDB+5
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Malignance Gloves", --~ Acc+50 M.Eva+112 Haste+4 DT-5 STP+12 MDB+4
		legs = "Malignance Tights", --~ Acc+50 Haste+9 M.Eva+150 DT-7 STP+10 MDB+7
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Iskur Gorget", --~ STP+8 HP+30
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.TreasureHunter = { waist = "Chaac Belt" }

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- 70 snapshot is Cap.  Need 60 due to 10 from gifts
	-- Snapshot / Rapidshot
	-- Rapid shot is like quick magic
	-- Snapshot is like Fast Cast
	-- Flurry is 15% Snapshot
	-- Flurry II 30% Snapshot

	--No flurry - 60 Snapshot needed
	sets.Precast.RA = { --~ Snapshot+39 Rapid Shot+5 DT-37
		goals = { head = "Chass. Tricorne +3", body = "Oshosi Vest +1", hands = { name = "Carmine Fin. Ga. +1", augments = { "Rng.Atk.+20", "\"Mag.Atk.Bns.\"+12", "\"Store TP\"+6" } }, legs = { name = "Adhemar Kecks +1", augments = { "AGI+12", "\"Rapid Shot\"+13", "Enmity-6" } }, feet = "Meg. Jam. +2", neck = { name = "Comm. Charm +2", augments = { "Path: A" } }, left_ear = "Tuisto Earring", right_ear = "Etiolation Earring", left_ring = "Dingir Ring", back = { name = "Camulus's Mantle", augments = { "HP+60", "HP+20", "\"Snapshot\"+10" } } },
		ammo = Ammo.Bullet.RA,
		head = { name = "Nzame Visor", priority = 2 }, --~ Snapshot+7 DT-3
		body = { name = "Nzame Jerkin", priority = 4 }, --~ Snapshot+9 DT-6
		hands = { name = "Ikenga's Gloves", priority = 1 }, --~ Snapshot+7
		legs = { name = "Ikenga's Trousers", priority = 3 }, --~ Snapshot+8
		feet = "Ikenga's Clogs", --~ Snapshot+5
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Yemaya Belt", --~ Rapid Shot+5
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5
		right_ear = "Odnowa Earring +1", --~ DT-3
		left_ring = "Crepuscular Ring", --~ Snapshot+3
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4
	}  -- Totals 59/43

	-- Flurry - 45 Snapshot Needed
	sets.Precast.RA.Flurry = set_combine(sets.Precast.RA, {
		body = "Laksa. Frac +4",  -- 0/20
	})  -- Totals 45/63

	-- Flurry II - 30 Snapshot Needed
	sets.Precast.RA.Flurry_II = set_combine(sets.Precast.RA.Flurry, {
		feet = { name = "Pursuer's Gaiters", augments = { 'Rng.Acc.+10', '"Rapid Shot"+10', '"Recycle"+15' } },  -- 0/10
	})  -- Totals 35/73

	-- Fast Cast for Magic
	sets.Precast.FastCast = { --~ FC+11 DT-49 HP+592 Haste+30
		goals = { head = { name = "Carmine Mask +1", augments = { "Accuracy+20", "Mag. Acc.+12", "\"Fast Cast\"+4" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+14", "Mag. Acc.+13", "\"Mag.Atk.Bns.\"+13", "\"Fast Cast\"+2" } }, feet = { name = "Carmine Greaves +1", augments = { "HP+80", "MP+80", "Phys. dmg. taken -4" } }, neck = "Voltsurge Torque", right_ear = "Etiolation Earring", left_ring = "Lebeche Ring", back = { name = "Camulus's Mantle", augments = { "HP+60", "HP+20", "\"Fast Cast\"+10" } } },
		head = "Null Masque", --~ DT-10 Haste+10 HP+100
		body = "Taeon Tabard", --~ FC+4 HP+59 Haste+4
		hands = "Nyame Gauntlets", --~ DT-7 HP+91 Haste+3
		legs = "Nyame Flanchard", --~ DT-8 HP+114 Haste+5
		feet = "Nyame Sollerets", --~ DT-7 HP+68 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 Haste+5
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}  -- 65 FC

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	-- Ranged Attack Gear (Normal Midshot)
	sets.Midcast.RA = set_combine(sets.Midcast, { --~ R.Acc+394 STP+72 AGI+190 Crit+10 PDL+20 DT-51
		goals = { legs = "Chas. Culottes +3", left_ear = "Telos Earring", back = { name = "Camulus's Mantle", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "Rng.Acc.+10", "\"Store TP\"+10", "Phys. dmg. taken-10%" } } },
		ammo = Ammo.Bullet.RA,
		head = "Malignance Chapeau", --~ R.Acc+50 AGI+33 STP+8 PDL+3 DT-6
		body = "Malignance Tabard", --~ R.Acc+50 AGI+42 STP+11 PDL+6 DT-9
		hands = "Malignance Gloves", --~ R.Acc+50 STP+12 AGI+24 PDL+4 DT-5
		legs = "Malignance Tights", --~ R.Acc+50 AGI+42 STP+10 PDL+5 DT-7
		feet = "Malignance Boots", --~ R.Acc+50 AGI+49 STP+9 PDL+2 DT-4
		neck = "Null Loop", --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Alabaster Earring", --~ DT-5
		right_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ STP+10 Crit+10
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	sets.Midcast.RA.ACC = set_combine(sets.Midcast.RA, { --~ R.Acc+404 AGI+190 STP+68 PDL+20 DT-51
		goals = { legs = "Chas. Culottes +3", left_ear = "Telos Earring", back = { name = "Camulus's Mantle", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "Rng.Acc.+10", "\"Store TP\"+10", "Phys. dmg. taken-10%" } } },
		head = "Malignance Chapeau", --~ R.Acc+50 AGI+33 STP+8 PDL+3 DT-6
		body = "Malignance Tabard", --~ R.Acc+50 AGI+42 STP+11 PDL+6 DT-9
		hands = "Malignance Gloves", --~ R.Acc+50 AGI+24 STP+12 PDL+4 DT-5
		legs = "Malignance Tights", --~ R.Acc+50 AGI+42 STP+10 PDL+5 DT-7
		feet = "Malignance Boots", --~ R.Acc+50 AGI+49 STP+9 PDL+2 DT-4
		neck = "Null Loop", --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ R.Acc+10 STP+6
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	-- Ranged PDL
	sets.Midcast.RA.PDL = set_combine(sets.Midcast.RA, { left_ring = "Sroda Ring" })

	-- Ranged Attack Gear (Critical Build)
	sets.Midcast.RA.SB = set_combine(sets.Midcast.RA, {
		-- 10 II from gleti's Knife
		head = "Ikenga's Hat",  -- 5 II
		hands = "Ikenga's Gloves",  -- 15
		left_ring = "Chirich Ring +1",  -- 10
		right_ring = "Chirich Ring +1",  -- 10
	})

	-- Ranged CRIT
	sets.Midcast.RA.CRIT = set_combine(sets.Midcast.RA, {
		head = "Ikenga's Hat",
		legs = "Ikenga's Trousers",
		feet = "Osh. Leggings +1",
		waist = "K. Kachina Belt +1",
		right_ear = "Chas. Earring +1",
		left_ring = "Chirich Ring +1",
		right_ring = "Chirich Ring +1",
		back = { name = "Camulus's Mantle", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'Rng.Acc.+10', 'Crit.hit rate+10', 'Damage taken-5%' } },
	})

	-- Ranged Attack Gear (Triple Shot Midshot)
	sets.Midcast.RA.TripleShot = set_combine(sets.Midcast.RA, {
		head = "Oshosi Mask +1",  -- Missing
		body = "Chasseur's Frac +3",  --14
		hands = "Lanun Gants +4",  -- Tripple shot becomes Quad shot
		legs = "Osh. Trousers +1",  -- Missing
		feet = "Osh. Leggings +1",  --3
	})  --28

	sets.Midcast.Utsusemi = set_combine(sets.Idle, {})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Quick Draw Gear Sets
	sets.QuickDraw = {}

	sets.QuickDraw.ACC = { --~ M.Acc+418 CHR+125 DT-50 HP+354
		goals = { neck = { name = "Comm. Charm +2", augments = { "Path: A" } }, back = { name = "Camulus's Mantle", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "Rng.Acc.+10", "\"Store TP\"+10", "Phys. dmg. taken-10%" } } },
		ammo = Ammo.Bullet.QD,
		head = "Null Masque", --~ M.Acc+50 CHR+28 DT-10 HP+100
		body = "Malignance Tabard", --~ M.Acc+50 CHR+24 DT-9 HP+68
		hands = "Malignance Gloves", --~ M.Acc+50 CHR+21 DT-5 HP+57
		legs = "Malignance Tights", --~ M.Acc+50 CHR+12 DT-7 HP+45
		feet = "Malignance Boots", --~ M.Acc+50 CHR+40 DT-4 HP+34
		neck = "Null Loop", --~ M.Acc+50 DT-5 HP+50
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Chas. Earring +1", --~ M.Acc+14
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.QuickDraw.DMG = { --~ MAB+153 M.Acc+365 AGI+148 DT-53
		goals = { body = { name = "Lanun Frac +3", augments = { "Enhances \"Loaded Deck\" effect" } }, feet = "Chass. Bottes +3", neck = { name = "Comm. Charm +2", augments = { "Path: A" } }, waist = "Orpheus's Sash", left_ear = "Friomisi Earring", left_ring = "Dingir Ring", back = { name = "Camulus's Mantle", augments = { "AGI+20", "Mag. Acc+20 /Mag. Dmg.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		ammo = Ammo.Bullet.QD,
		head = "Nyame Helm", --~ MAB+30 M.Acc+40 AGI+23 DT-7
		body = "Nyame Mail", --~ MAB+30 M.Acc+40 AGI+33 DT-9
		hands = "Nyame Gauntlets", --~ MAB+30 M.Acc+40 AGI+12 DT-7
		legs = "Nyame Flanchard", --~ MAB+30 M.Acc+40 AGI+34 DT-8
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 AGI+46 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Hermetic Earring", --~ MAB+3 M.Acc+7
		right_ear = "Chas. Earring +1", --~ M.Acc+14
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.QuickDraw.STP = {
		ammo = Ammo.Bullet.QD,
		head = "Malignance Chapeau",
		body = "Malignance Tabard",
		hands = "Malignance Gloves",
		legs = "Chas. Culottes +3",
		feet = "Malignance Boots",
		neck = "Iskur Gorget",
		waist = "Yemaya Belt",
		left_ear = "Telos Earring",
		right_ear = "Crep. Earring",
		left_ring = "Crepuscular Ring",
		right_ring = "Ilabrat Ring",
		back = { name = "Camulus's Mantle", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'Rng.Acc.+10', '"Store TP"+10', 'Phys. dmg. taken-10%' } },
	}

	-- Quick Draw
	sets.QuickDraw["Fire Shot"] = set_combine(sets.QuickDraw.DMG, {})
	sets.QuickDraw["Ice Shot"] = set_combine(sets.QuickDraw.DMG, {})
	sets.QuickDraw["Wind Shot"] = set_combine(sets.QuickDraw.DMG, {})
	sets.QuickDraw["Earth Shot"] = set_combine(sets.QuickDraw.DMG, {})
	sets.QuickDraw["Thunder Shot"] = set_combine(sets.QuickDraw.DMG, {})
	sets.QuickDraw["Water Shot"] = set_combine(sets.QuickDraw.DMG, {})
	sets.QuickDraw["Light Shot"] = set_combine(sets.QuickDraw.DMG, {})

	sets.QuickDraw["Dark Shot"] = set_combine(sets.QuickDraw.DMG, {
		head = "Pixie Hairpin +1",
		right_ring = "Archon Ring",
	})

	-- Job Abilities
	sets.JA = {}

	sets.JA["Wild Card"] = {
		feet = { name = "Lanun Bottes +4", augments = { 'Enhances "Wild Card" effect' } },
	}

	sets.JA["Phantom Roll"] = {}

	sets.JA["Random Deal"] = {
		body = { name = "Lanun Frac +3", augments = { 'Enhances "Loaded Deck" effect' } },
	}

	sets.JA["Snake Eye"] = {
		legs = { name = "Lanun Trews +3", augments = { 'Enhances "Snake Eye" effect' } },
	}

	sets.JA["Fold"] = {}  -- Use gloves for bust
	sets.JA["Triple Shot"] = {}  -- Gear to be worn during Midshot
	sets.JA["Cutting Cards"] = {}
	sets.JA["Crooked Cards"] = {}

	sets.JA["Double-Up"] = {
		right_ring = "Luzaf's Ring",  -- 16 yalm range
	}

	sets.Waltz = set_combine(sets.OffenseMode.DT, { --~ CHR+169 VIT+201 DT-53 HP+679 MDT-2
		goals = { hands = "Slither Gloves +1", legs = "Dashing Subligar", left_ear = "Telos Earring", right_ring = "Epona's Ring" },
		ammo = "Yamarang",
		head = { name = "Null Masque", priority = 4 }, --~ CHR+28 VIT+50 DT-10 HP+100
		body = { name = "Nyame Mail", priority = 7 }, --~ CHR+35 VIT+42 DT-9 HP+136
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ CHR+24 VIT+44 DT-7 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ CHR+24 VIT+30 DT-8 HP+114
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ CHR+38 VIT+24 DT-7 HP+68
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100
		right_ear = "Odnowa Earring +1", --~ DT-3 VIT+3 MDT-2
		left_ring = "Metamor. Ring +1", --~ CHR+6
		right_ring = { name = "Eihwaz Ring", priority = 2 }, --~ HP+70
		back = "Solemnity Cape", --~ DT-4
	})  -- 20% Potency

	sets.Fold = { hands = { name = "Lanun Gants +4", augments = { 'Enhances "Fold" effect' } } }

	--Base Set used for all rolls
	sets.PhantomRoll = {
		main = { name = "Rostam", augments = { 'Path: C' }, bag = "Wardrobe 2", priority = 1 },  -- +8 Effect and 60 sec Duration
		sub = { name = "Nusku Shield", priority = 2 },
		range = "Compensator",  -- 20 sec Duration
		head = { name = "Lanun Tricorne +4", augments = { 'Enhances "Winning Streak" effect' } },  -- 50% Job ability Bonus
		hands = "Chasseur's Gants +3",  --60 sec Duration
		neck = "Regal Necklace",  -- 20 sec Duration
		right_ring = "Luzaf's Ring",  -- 16 yalm range
		back = { name = "Camulus's Mantle", augments = { 'HP+60', 'HP+20', '"Snapshot"+10' } },  -- 30 sec Duration
	}

	sets.PhantomRoll["Fighter's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Monk's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Healer's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Wizard's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Warlock's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Rogue's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Gallant's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Chaos Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Beast Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Choral Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Hunter's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Samurai Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Ninja Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Drachen Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Evoker's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Magus's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Corsair's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Puppet Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Dancer's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Scholar's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Bolter's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Caster's Roll"] = set_combine(sets.PhantomRoll, { legs = "Chas. Culottes +3" })
	sets.PhantomRoll["Tactician's Roll"] = set_combine(sets.PhantomRoll, { body = "Chasseur's Frac +3" })
	sets.PhantomRoll["Allies' Roll"] = set_combine(sets.PhantomRoll, { hands = "Chasseur's Gants +3" })
	sets.PhantomRoll["Miser's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Companion's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Avenger's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Naturalist's Roll"] = sets.PhantomRoll
	sets.PhantomRoll["Courser's Roll"] = set_combine(sets.PhantomRoll, { feet = "Chass. Bottes +3" })
	sets.PhantomRoll["Blitzer's Roll"] = set_combine(sets.PhantomRoll, { head = "Chass. Tricorne +3" })

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	-- Melee Base set
	sets.WS = {
		ammo = Ammo.Bullet.WS,
		head = { name = "Nyame Helm", augments = { 'Path: B' } },
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = "Chasseur's Gants +3",
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "Comm. Charm +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Ishvara Earring",
		left_ring = "Regal Ring",
		right_ring = "Epaminondas's Ring",
		back = { name = "Camulus's Mantle", augments = { 'STR+20', 'Accuracy+20 Attack+20', 'STR+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	-- Critical Hit set used in OffenseMode.CRIT
	sets.WS.CRIT = set_combine(sets.WS, { --~ Acc+347 Crit+45 DEX+216 STR+134 DA+21 TP Bonus+250 Att+63 WSD+7
		goals = { hands = "Chasseur's Gants +3", neck = { name = "Comm. Charm +2", augments = { "Path: A" } }, right_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Camulus's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 Att+53 STR+26 DEX+25 WSD+7 DA+3
		body = "Mummu Jacket +2", --~ Acc+46 Crit+9 DEX+48 STR+28
		hands = "Mummu Wrists +2", --~ Acc+43 DEX+53 Crit+6 DA+6 STR+16
		legs = "Mummu Kecks +2", --~ Acc+45 Crit+7 STR+33 DEX+11 DT-5
		feet = "Mummu Gamash. +2", --~ Acc+42 DEX+37 Crit+5 STR+16
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Chas. Earring +1", --~ Crit+5 Acc+14
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Mummu Ring", --~ Crit+3 Acc+6
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	-- Accuracy sets used in OffenseMode.ACC
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+389 DEX+216 TP Bonus+250 STR+118 WSD+7 Att+78
		goals = { hands = "Chasseur's Gants +3", neck = { name = "Comm. Charm +2", augments = { "Path: A" } }, right_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Camulus's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Mummu Jacket +2", --~ Acc+46 DEX+48 STR+28
		hands = "Malignance Gloves", --~ Acc+50 DEX+56 STR+25
		legs = "Mummu Kecks +2", --~ Acc+45 DEX+11 STR+33
		feet = "Malignance Boots", --~ Acc+50 DEX+40 STR+6
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Mummu Ring", --~ Acc+6
		right_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		back = "Null Shawl", --~ Acc+50
	})

	-- Equipment to augment WS for Physical Damage Limit (Capped Attack)
	sets.WS.PDL = set_combine(sets.WS, { --~ Acc+352 WSD+19 STR+159 PDL+9 TP Bonus+250 DA+21 DT-50 TA+4
		goals = { hands = "Chasseur's Gants +3", neck = { name = "Comm. Charm +2", augments = { "Path: A" } }, right_ear = "Ishvara Earring", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring", back = { name = "Camulus's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ WSD+7 Acc+47 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Acc+40 DA+5 DT-9
		hands = "Malignance Gloves", --~ PDL+4 Acc+50 STR+25 DT-5
		legs = "Malignance Tights", --~ PDL+5 Acc+50 STR+28 DT-7
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Chas. Earring +1", --~ Acc+14
		left_ring = "Hetairoi Ring", --~ TA+2
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.SB = sets.Subtle_Blow

	sets.WS.MAB = set_combine(sets.WS, {
		ammo = Ammo.Bullet.MAB,
		feet = { name = "Lanun Bottes +4", augments = { 'Enhances "Wild Card" effect' } },
		waist = "Eschan Stone",
		left_ear = "Friomisi Earring",
		right_ear = "Crematio Earring",
		back = { name = "Camulus's Mantle", augments = { 'AGI+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	sets.WS.MEVA = set_combine(sets.WS, { --~ M.Eva+754 Acc+362 DT-53 WSD+25 Att+251 STR+155 TP Bonus+250 DA+19
		goals = { hands = "Chasseur's Gants +3", waist = "Carrier's Sash", right_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Camulus's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ M.Eva+123 WSD+7 Acc+47 Att+53 DT-7 STR+26
		body = "Nyame Mail", --~ M.Eva+139 WSD+9 STR+42 Att+53 DT-9 Acc+40
		hands = "Nyame Gauntlets", --~ M.Eva+112 Acc+40 DT-7 Att+41 WSD+3 STR+17
		legs = "Nyame Flanchard", --~ M.Eva+150 STR+47 Acc+40 DT-8 Att+39 WSD+3
		feet = "Nyame Sollerets", --~ M.Eva+150 Acc+43 DT-7 Att+39 WSD+3 STR+23
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30 M.Eva+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Chas. Earring +1", --~ Acc+14
		left_ring = "Ilabrat Ring", --~ Att+25
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7
	})

	-- Ranged Base Set (Augments the sets.WS)
	sets.WS.RA = {
		head = { name = "Lanun Tricorne +4", augments = { 'Enhances "Winning Streak" effect' } },
		body = "Nzame Jerkin",  -- WSD+10% AGI+43, was Ikenga's Vest
		hands = "Chasseur's Gants +3",
		legs = "Ikenga's Trousers",
		feet = "Ikenga's Clogs",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Ishvara Earring",
		left_ring = "Regal Ring",
		right_ring = "Dingir Ring",
		back = { name = "Camulus's Mantle", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	sets.WS.RA.ACC = set_combine(sets.WS.RA, {})

	sets.WS.RA.PDL = set_combine(sets.WS.RA, {
		head = "Ikenga's Hat",
		legs = "Ikenga's Trousers",
		feet = "Ikenga's Clogs",
		left_ring = "Sroda Ring",
	})

	sets.WS.RA.CRIT = set_combine(sets.WS.RA, {})

	--These set are used when a weaponskill is used with that level of aftermath with the correct weapon
	--They Augment any built weaponskill set - Same formatting as the OffenseModes
	sets.WS.AM = {}
	sets.WS.AM1 = {}
	sets.WS.AM2 = {}
	sets.WS.AM3 = {}

	sets.WS.RA.AM = {}
	sets.WS.RA.AM1 = {}
	sets.WS.RA.AM2 = {}
	sets.WS.RA.AM3 = {}
	sets.WS.RA.AM1['Armageddon'] = {}
	sets.WS.RA.AM2['Armageddon'] = {}
	sets.WS.RA.AM3['Armageddon'] = {}

	sets.WS['Aeolian Edge'] = set_combine(sets.WS.MAB, {
		right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
	})

	sets.WS["Savage Blade"] = set_combine(sets.WS, { left_ring = "Sroda Ring" })

	sets.WS["Fast Blade"] = set_combine(sets.WS, {})
	sets.WS["Burning Blade"] = set_combine(sets.WS, {})
	sets.WS["Flat Blade"] = set_combine(sets.WS, {})
	sets.WS["Shining Blade"] = set_combine(sets.WS, {})
	sets.WS["Circle Blade"] = set_combine(sets.WS, {})
	sets.WS["Spirits Within"] = set_combine(sets.WS, {})
	sets.WS["Requiescat"] = set_combine(sets.WS, {})

	-- Ranged WS
	sets.WS["Hot Shot"] = set_combine(sets.WS, sets.WS.RA, {})
	sets.WS["Split Shot"] = set_combine(sets.WS, sets.WS.RA, {})

	sets.WS["Sniper Shot"] = set_combine(sets.WS, sets.WS.RA, {
		-- MAX ACC for skillchaining
		head = "Chass. Tricorne +3",
		body = "Chasseur's Frac +3",
		hands = "Chasseur's Gants +3",
		legs = "Chas. Culottes +3",
		feet = "Ikenga's Clogs",
		neck = "Iskur Gorget",
		waist = { name = "Tellen Belt", augments = { 'Path: A' } },
		left_ear = "Telos Earring",
		right_ear = "Crep. Earring",
		left_ring = "Crepuscular Ring",
		right_ring = "Karieyh Ring",
		back = { name = "Camulus's Mantle", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	sets.WS["Numbing Shot"] = set_combine(sets.WS, sets.WS.RA, {})
	sets.WS["Slug Shot"] = set_combine(sets.WS, sets.WS.RA, {})

	sets.WS["Last Stand"] = set_combine(sets.WS, sets.WS.RA, {})

	sets.WS["Wildfire"] = set_combine(sets.WS.MAB, {})

	sets.WS["Leaden Salute"] = set_combine(sets.WS.MAB, {
		head = "Pixie Hairpin +1",
		waist = "Svelt. Gouriz +1",  -- Changes based off elemental function
		right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ring = "Archon Ring",
	})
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
	if spell.english == 'Fold' and buffactive['Bust'] == 2 then
		equipSet = set_combine(equipSet, sets.Fold)
	end
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}
	if spell.english == 'Fold' and buffactive['Bust'] == 2 then
		equipSet = set_combine(equipSet, sets.Fold)
	end
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name, gain)
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = Job_Mode_Check({})
	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new, old)
	equipSet = Job_Mode_Check({})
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

--Function is called when a self command is issued
function self_command_custom(command)
end

function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()
	if player.sub_job == 'WAR' then
		if not buffactive['Berserk'] and ja_recasts[1] == 0 then
			buff = "Berserk"
		elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
			buff = "Aggressor"
		elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
			buff = "Warcry"
		end
	end
	return buff
end

function check_buff_SP()
	buff = 'None'
	return buff
end

function Job_Mode_Check(equipSet)
	if state.WeaponMode.value == 'Damage 1' then
		-- keep both weak daggers on, whatever the job mode
	elseif state.JobMode.value == 'Melee' then
		equipSet = set_combine(equipSet, sets.Weapons.Melee)
	elseif state.JobMode.value == 'Ranged' then
		equipSet = set_combine(equipSet, sets.Weapons.Ranged)
	elseif state.JobMode.value == 'Subtle Blow' then
		equipSet = set_combine(equipSet, sets.Weapons['Subtle Blow'])
	end
	if DualWield == false then
		if TwoHand == false then
			equipSet = set_combine(equipSet, sets.Weapons.Shield)
		end
	end
	return equipSet
end

function user_file_unload()
	--send_command('lua u autocor')
end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
