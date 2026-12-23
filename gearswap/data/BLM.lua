--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "20"
MacroSet = "1"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Use "gs c food" to use the specified food item
Food = "Tropical Crepe"

--Set default mode (TP,ACC,DT)
state.OffenseMode:options('TP','ACC','DT','PDT','MEVA')
state.OffenseMode:set('DT')

--Weapon Modes
state.WeaponMode:options('Nuke','Unlocked')
state.WeaponMode:set('Nuke')

--Command to Lock Style and Set the correct macros
jobsetup (LockStylePallet,MacroBook,MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	sets.Weapons = {}

	sets.Weapons['Nuke'] = {
		main = { name = "Mpaca's Staff", augments = { 'Path: A' } },
		sub = "Enki Strap",
	}

	sets.Weapons.Shield = {}

	sets.Weapons['Unlocked'] = {
		main = { name = "Mpaca's Staff", augments = { 'Path: A' } },
		sub = "Enki Strap",
	}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	--Standard Idle set with -DT,Refresh,Regen and movement gear
	sets.Idle = { --~ DT-50 M.Eva+734 Refresh+4 MDB+41 DEF+758 Regen+9 Eva+561 HP+589
		goals = { head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", waist = "Carrier's Sash", right_ear = "Etiolation Earring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Agwu's Robe", --~ Refresh+3 M.Eva+123 MDB+9 DEF+154 Eva+83 HP+61
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Lugalbanda Earring", --~ MDB+5 M.Eva+10 DEF+3
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	-- 'TP','ACC','DT','PDT','MEVA'
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDT = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+734 DT-50 MDB+41 Refresh+4 DEF+758 Regen+9 Eva+561 HP+589
		goals = { head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", waist = "Carrier's Sash", right_ear = "Etiolation Earring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Agwu's Robe", --~ M.Eva+123 Refresh+3 MDB+9 DEF+154 Eva+83 HP+61
		hands = "Nyame Gauntlets", --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = "Nyame Flanchard", --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Lugalbanda Earring", --~ MDB+5 M.Eva+10 DEF+3
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	-- Set is only applied when sublimation is charging
	sets.Idle.Sublimation = set_combine(sets.Idle, {
		waist = "Embla Sash",  -- +3 Submlimation when active
	})

	sets.Idle.Resting = set_combine(sets.Idle, {})

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = { left_ring = "Murky Ring", right_ring = "Shneddick Ring", feet = "Herald's Gaiters" }

	-- Set to be used if you get
	sets.Cursna_Received = {
		neck = "Nicander's Necklace",
		waist = "Gishdubar Sash",
		left_ring = { name = "Eshmun's Ring", bag = "wardrobe1", priority = 2 },
		right_ring = { name = "Eshmun's Ring", bag = "wardrobe2", priority = 1 },
	}

	sets.MP_Recover = { body = "Spaekona's Coat +3" }

	-- ============================================================================
	-- TP (ENGAGED)
	-- ============================================================================

	sets.OffenseMode = {}
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, {})

	sets.TreasureHunter = {}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+42 DT-15 HP+263 Haste+20
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = { name = "Merlinic Hood", augments = { "\"Mag.Atk.Bns.\"+27", "\"Fast Cast\"+6", "INT+2", "Mag. Acc.+8" } }, body = { name = "Merlinic Jubbah", augments = { "Mag. Acc.+23", "\"Fast Cast\"+7", "\"Mag.Atk.Bns.\"+14" } }, hands = { name = "Merlinic Dastanas", augments = { "\"Fast Cast\"+7", "\"Mag.Atk.Bns.\"+5" } }, feet = { name = "Merlinic Crackows", augments = { "\"Fast Cast\"+7", "CHR+10", "Mag. Acc.+8" } }, waist = "Embla Sash", right_ear = "Etiolation Earring", right_ring = "Weather. Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Volte Beret", --~ FC+6 Haste+6 HP+27
		body = { name = "Agwu's Robe", priority = 3 }, --~ FC+8 HP+61 Haste+3
		hands = "Agwu's Gages", --~ FC+6 HP+38 Haste+3
		legs = { name = "Agwu's Slops", priority = 1 }, --~ FC+7 Haste+5 HP+50
		feet = "Agwu's Pigaches", --~ FC+4 Haste+3 HP+27
		neck = { name = "Null Loop", priority = 2 }, --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Malignance Earring", --~ FC+4
		right_ear = "Loquac. Earring", --~ FC+2
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}  -- 80% FC

	-- Used for Enhancing Magic
	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, { goals = sets.Precast.FastCast.goals })

	sets.Precast["Impact"] = set_combine(sets.Precast.FastCast, {
		ammo = "Sapience Orb",
		body = "Twilight Cloak",
		neck = "Voltsurge Torque",
	})

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {}

	-- Cure Set
	sets.Midcast.Cure = {}

	-- Enhancing Skill
	sets.Midcast.Enhancing = { --~ Enh. skill+28 DT-51 Haste+25 FC+6 PDT-7 MDT+1
		main = "Daybreak",
		sub = "Ammurapi Shield",
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = "Nyame Mail", --~ DT-9 Haste+3
		hands = "Agwu's Gages", --~ FC+6 Haste+3
		legs = "Nyame Flanchard", --~ DT-8 Haste+5
		feet = "Nyame Sollerets", --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Alabaster Earring", --~ DT-5 Haste+5
		left_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	}

	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.Enhancing.Status = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+28 DT-51 Haste+25 FC+6 PDT-7 MDT+1
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = "Nyame Mail", --~ DT-9 Haste+3
		hands = "Agwu's Gages", --~ FC+6 Haste+3
		legs = "Nyame Flanchard", --~ DT-8 Haste+5
		feet = "Nyame Sollerets", --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Alabaster Earring", --~ DT-5 Haste+5
		right_ear = "Andoaa Earring", --~ Enh. skill+5
		left_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	})

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = { --~ M.Acc+382 MND+204 INT+178 Enf. duration+10 DT-54
		main = "Daybreak",
		sub = "Ammurapi Shield",
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 MND+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MND+8 INT+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.Midcast.Enfeebling.MACC = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+382 MND+204 INT+178 Enf. duration+10 DT-54
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 MND+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 MND+32 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8 MND+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Potency = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+370 MND+214 INT+188 Enf. duration+10 DT-54
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ MND+50 M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ MND+45 M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ MND+40 M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ MND+32 M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ MND+8 M.Acc+10 INT+8
		right_ear = "Regal Earring", --~ MND+10 INT+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Duration = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+382 MND+204 INT+178 Enf. duration+10 DT-54
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 MND+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MND+8 INT+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Drain = set_combine(sets.Midcast.Enfeebling, { --~ Drain+43 M.Acc+296 INT+183 Dark skill+20 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Erra Pendant", --~ Drain+5 Dark skill+10 M.Acc+17
		waist = "Fucho-no-Obi", --~ Drain+8
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Aspir = set_combine(sets.Midcast.Enfeebling, { --~ Drain+43 M.Acc+296 INT+183 Dark skill+20 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Erra Pendant", --~ Drain+5 Dark skill+10 M.Acc+17
		waist = "Fucho-no-Obi", --~ Drain+8
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Dark = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+371 INT+183 Drain+30 Dark skill+10 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.MACC = set_combine(sets.Midcast.Enfeebling.MACC, { --~ M.Acc+371 INT+183 Drain+30 Dark skill+10 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.Absorb = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+345 INT+172 Drain+30 made for Absorb Dark skill+10 DT-50 MDT-2
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Wicce Petasos +3", body = "Wicce Coat +3", hands = "Wicce Gloves +3", legs = "Wicce Chausses +3", feet = "Wicce Sabots +3", neck = "Incanter's Torque", left_ring = "Weather. Ring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Alabaster Earring", --~ DT-5
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2
		left_ring = "Kishar Ring", --~ made for Absorb M.Acc+5
		right_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.Enhancing = set_combine(sets.Midcast.Enhancing, { --~ Dark skill+34 HP+595 DT-49 PDT-7 MDT-1
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", right_ring = "Stikini Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ HP+100 DT-10
		body = "Nyame Mail", --~ HP+136 DT-9
		hands = "Nyame Gauntlets", --~ HP+91 DT-7
		legs = "Spaekona's Tonban", --~ Dark skill+17 HP+20
		feet = "Nyame Sollerets", --~ HP+68 DT-7
		neck = "Null Loop", --~ HP+50 DT-5
		waist = "Eschan Stone", --~ HP+20
		left_ear = "Alabaster Earring", --~ HP+100 DT-5
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2
		left_ring = "Gelatinous Ring +1", --~ PDT-7 HP+10 MDT+1
		right_ring = "Evanescence Ring", --~ Dark skill+10
		back = "Perimede Cape", --~ Dark skill+7
	})

	sets.Midcast.Nuke = { --~ M.Acc+365 MAB+182 INT+191 M.Dmg+38 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Ea Hat +1", body = "Wicce Coat +3", legs = "Wicce Chausses +3", neck = { name = "Src. Stole +2", augments = { "Path: A" } }, waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, right_ring = "Freke Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Jhakri Coronal +2", --~ M.Acc+44 MAB+41 INT+36
		body = "Egbesu Frock", --~ M.Acc+45 MAB+30 INT+45 M.Dmg+10 DT-7
		hands = "Agwu's Gages", --~ M.Acc+40 MAB+35 INT+33 M.Dmg+20
		legs = "Nyame Flanchard", --~ M.Acc+40 MAB+30 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MAB+30 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12 MAB+8 M.Dmg+8
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.Midcast.Burst = set_combine(sets.Midcast.Nuke, { --~ M.Acc+356 MAB+176 INT+185 MB+34 M.Dmg+48 DT-51
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = "Ea Hat +1", body = "Wicce Coat +3", legs = "Wicce Chausses +3", neck = { name = "Src. Stole +2", augments = { "Path: A" } }, waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, right_ring = "Freke Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Nyame Helm", --~ M.Acc+40 MAB+30 INT+28 MB+5 DT-7
		body = "Nyame Mail", --~ M.Acc+40 MAB+30 INT+42 MB+7 DT-9
		hands = "Agwu's Gages", --~ M.Acc+40 MAB+35 INT+33 MB+8 M.Dmg+20
		legs = "Agwu's Slops", --~ M.Acc+40 MAB+35 INT+49 MB+9 M.Dmg+20
		feet = "Nyame Sollerets", --~ M.Acc+40 MAB+30 INT+25 MB+5 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Wicce Earring +1", --~ M.Acc+12 MAB+8 M.Dmg+8
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Nuke.Earth = { neck = "Quanpur Necklace" }

	sets.Midcast['Impact'] = set_combine(sets.Midcast.Nuke, {
		hands = "Wicce Gloves +3",
		legs = "Wicce Chausses +3",
		feet = "Wicce Sabots +3",
		left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" },
		right_ring = { name = "Stikini Ring +1", bag = "wardrobe2" },
	})

	-- Misc Sets
	sets.Midcast.CuragaSet = sets.Midcast.Cure

	sets.Midcast.Cursna = {}

	--Used for elemental Bar Magic Spells
	sets.Midcast.Enhancing.Elemental = {}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		neck = "Nodens Gorget",
		waist = "Siegel Sash",
		right_ring = "Stikini Ring +1",
	})

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, { head = "Amalric Coif +1" })

	sets.Midcast.Refresh = set_combine(sets.Midcast.Enhancing, { head = { name = "Amalric Coif +1" } })

	-- Aspir Set
	sets.Midcast.Aspir = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA["Collimated Fervor"] = {}
	sets.JA["Convert"] = {}
	sets.JA["Bolster"] = {}
	sets.JA["Full Circle"] = {}
	sets.JA["Lasting Emanation"] = {}
	sets.JA["Ecliptic Attrition"] = {}
	sets.JA["Life Cycle"] = {}
	sets.JA["Blaze of Glory"] = {}
	sets.JA["Dematerialzie"] = {}
	sets.JA["Theurgic Focus"] = {}
	sets.JA["Concentric Pulse"] = {}
	sets.JA["Mending Halation"] = {}
	sets.JA["Radial Arcana"] = {}
	sets.JA["Widened Compass"] = {}
	sets.JA["Entrust"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	sets.WS = {}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}

	sets.WS["Myrkr"] = {
		ammo = { name = "Ghastly Tathlum +1", augments = { 'Path: A' } },
		head = { name = "Amalric Coif +1", augments = { 'MP+80', 'Mag. Acc.+20', '"Mag.Atk.Bns."+20' } },
		body = { name = "Amalric Doublet +1", augments = { 'MP+80', 'Mag. Acc.+20', '"Mag.Atk.Bns."+20' } },
		hands = { name = "Vanya Cuffs", augments = { 'MP+50', '"Cure" potency +7%', 'Enmity-6' } },
		legs = { name = "Amalric Slops +1", augments = { 'MP+80', 'Mag. Acc.+20', '"Mag.Atk.Bns."+20' } },
		feet = { name = "Vanya Clogs", augments = { 'MP+50', '"Cure" potency +7%', 'Enmity-6' } },
		neck = "Sanctity Necklace",
		waist = "Luminary Sash",
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Etiolation Earring",
		left_ring = "Etana Ring",
		right_ring = { name = "Metamor. Ring +1", augments = { 'Path: A' } },
		back = { name = "Taranus's Cape", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'INT+10', '"Mag.Atk.Bns."+10', 'Phys. dmg. taken-10%' } },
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
	local equipSet = {}

	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	local equipSet = {}
	if spell.skill == 'Elemental Magic' and not Elemental_Enfeeble:contains(spell.name) and player.MPP < 30 then
		windower.add_to_chat(8,'Player Less than 30% MP - Recover MP!')
		equipSet = sets.MP_Recover
	end
	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	local equipSet = {}

	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	local equipSet = {}

	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	local equipSet = {}

	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new,old)
	local equipSet = {}

	return equipSet
end

function pet_change_custom(pet,gain)
	local equipSet = {}

	return equipSet
end

function pet_midcast_custom(spell)
	local equipSet = {}

	return equipSet
end

function pet_aftercast_custom(spell)
	local equipSet = {}

	return equipSet
end

--Function is called when a self command is issued
function self_command_custom(command)

end

--Function used to automate Job Ability use - Checked first
function check_buff_JA()
	local buff = 'None'
	--local ja_recasts = windower.ffxi.get_ability_recasts()
	return buff
end

--Function used to automate Spell use
function check_buff_SP()
	local buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

-- Function is called when the job lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
