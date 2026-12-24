
--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "10"
MacroBook = "1"
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

-- The Shneddick Ring goes on the left while you don't fight, as the right ring of your idle set cuts the damage you take
Idle_Ring_Slot = 'left_ring'

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

--Set default mode (TP,ACC,DT)
state.OffenseMode:options('TP','ACC','DT','PDL','SB','MEVA') -- ACC effects WS and TP modes
state.OffenseMode:set('DT')

--Modes for specific to Ninja
state.WeaponMode:options('Katana', 'Savage Blade', 'Karambit', 'Aeolian Edge', 'Abyssea', 'Ninjitsu')
state.WeaponMode:set('Katana')

elemental_ws = S{'Aeolian Edge', 'Blade: Teki', 'Blade: To','Blade: Chi','Blade: Ei','Blade: Yu'}

jobsetup (LockStylePallet,MacroBook,MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	--Set the weapon options.  This is set below in job customization section

	-- Weapon setup
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Kannagi, Gokotai), so 'Kannagi' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Kannagi'] = {
		main = { name = "Kannagi", augments = { 'Path: A' } },
		sub = "Gokotai",
	}

	sets.Weapons['Ninjitsu'] = {
		main = "Tauret",
		sub = "Kunimitsu",
		goals = { sub = "Gokotai" },
	}

	sets.Weapons['Katana'] = {
		main = "Kunimitsu",
		sub = "Kaja Katana",
	}

	sets.Weapons['Savage Blade'] = {
		main = "Naegling",
		sub = "Gleti's Knife",
		goals = { sub = "Blurred Knife +1" },
	}

	sets.Weapons['Karambit'] = {
		main = "Karambit",
		sub = "empty",
	}

	sets.Weapons['Aeolian Edge'] = {
		main = "Tauret",
		sub = "Naegling",
	}

	sets.Weapons['Abyssea'] = {
		main = "",
		sub = "",
	}

	sets.Weapons.Shield = {}
	sets.Weapons.Sleep = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = { --~ DT-49 M.Eva+749 DEF+780 MDB+35 Regen+9 Eva+586 HP+699 Refresh+1
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = "Purity Ring", --~ MDT-4 M.Eva+10
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+749 DT-49 MDB+35 DEF+780 Regen+9 Eva+586 HP+699 Refresh+1
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Nyame Mail", --~ M.Eva+139 DT-9 MDB+8 DEF+189 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = "Nyame Flanchard", --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		left_ring = "Purity Ring", --~ MDT-4 M.Eva+10
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	--Defined below based off time of day
	sets.Movement = {}

	sets.Movement.Day = { feet = "Danzo Sune-Ate" }
	sets.Movement.Night = { feet = "Hachi. Kyahan +1" }
	sets.Movement.Dusk = { feet = "Hachi. Kyahan +1" }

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

	sets.OffenseMode = {}

	--Base TP set to build off
	sets.OffenseMode.TP = { --~ Acc+298 Haste+49 STP+50 TA+7 DA+13 STR+154 DT-50 DEX+169
		goals = { ammo = "Happo Shuriken +1", head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = "Ken. Samue +1", hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, feet = "Ken. Sune-Ate +1", neck = { name = "Ninja Nodowa +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode.TP, { --~ Acc+304 Haste+44 DT-50 STP+60 M.Eva+701 DA+15 TA+7 STR+135
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Iskur Gorget", --~ STP+8 HP+30
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode.TP, { --~ Acc+408 Haste+30 STP+49 DT-50 TA+5 STR+116 DEX+183 DA+7
		goals = { ammo = "Happo Shuriken +1", head = "Ken. Jinpachi +1", body = "Ken. Samue +1", hands = "Ken. Tekko +1", legs = "Ken. Hakama +1", feet = "Ken. Sune-Ate +1", neck = { name = "Ninja Nodowa +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Seeth. Bomblet +1", --~ Acc+13 Att+13
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode.TP, { --~ Acc+298 Haste+49 STP+50 PDL+26 TA+7 DA+13 DT-50 STR+154
		goals = { ammo = "Happo Shuriken +1", neck = { name = "Ninja Nodowa +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ PDL+3 DT-3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 PDL+6 DT-9 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 PDL+4 STR+25
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 PDL+5 STR+28 DT-7
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 DT-7 STR+23 DA+1 DEX+26
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 STR+10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.DT, { --~ Acc+283 Haste+50 M.Eva+701 DT-50 STP+43 MDB+32 DA+18 STR+171
		goals = { ammo = "Happo Shuriken +1", left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 M.Eva+100 DT-10 MDB+8 REGAIN+2
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Malignance Gloves", --~ Acc+50 M.Eva+112 Haste+4 DT-5 STP+12 MDB+4
		legs = "Nyame Flanchard", --~ Acc+40 M.Eva+150 Haste+5 DT-8 MDB+7 STR+47
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.OffenseMode.SB = set_combine(sets.OffenseMode.DT, { --~ Acc+307 Haste+33 STP+43 SB+21 TA+7 DT-51 STR+136 DA+10
		goals = { ammo = "Happo Shuriken +1", neck = { name = "Ninja Nodowa +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = "Digni. Earring", --~ Acc+10 SB+5 STP+3
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.DualWield = {}

	sets.TreasureHunter = {
		head = "Volte Cap",
		body = "Volte Jupon",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+11 DT-49 HP+582 Haste+40
		goals = { ammo = "Sapience Orb", head = { name = "Herculean Helm", augments = { "\"Mag.Atk.Bns.\"+21", "\"Fast Cast\"+6" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, feet = { name = "Herculean Boots", augments = { "\"Fast Cast\"+6" } }, neck = "Voltsurge Torque", left_ear = "Etiolation Earring", right_ring = "Rahab Ring", back = { name = "Andartia's Mantle", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Haste+10 HP+100
		body = "Taeon Tabard", --~ FC+4 HP+59 Haste+4
		hands = "Nyame Gauntlets", --~ DT-7 HP+91 Haste+3
		legs = "Nyame Flanchard", --~ DT-8 HP+114 Haste+5
		feet = "Nyame Sollerets", --~ DT-7 HP+68 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Cornelia's Belt", --~ Haste+10
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 Haste+5
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}  -- 67

	sets.Precast.Utsusemi = {
		neck = "Magoraga Beads",  -- 10 FC (+6)
	}

	sets.Precast.QuickMagic = {}

	sets.Enmity = { --~ Enmity+34 DT-50 HP+614 PDT-5 MDT-2
		goals = { ammo = "Sapience Orb", body = "Emet Harness +1", hands = "Kurys Gloves", feet = "Ahosi Leggings", waist = "Kasiri Belt", right_ear = "Friomisi Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 HP+100
		body = "Emet Harness", --~ Enmity+9 HP+61 PDT-5
		hands = "Nyame Gauntlets", --~ DT-7 HP+91
		legs = "Nyame Flanchard", --~ DT-8 HP+114
		feet = "Nyame Sollerets", --~ DT-7 HP+68
		neck = "Moonlight Necklace", --~ Enmity+15
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Odnowa Earring +1", --~ DT-3 MDT-2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100
		left_ring = "Eihwaz Ring", --~ Enmity+5 HP+70
		right_ring = "Begrudging Ring", --~ Enmity+5
		back = "Solemnity Cape", --~ DT-4
	}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { --~ DT-52 M.Eva+731 DEF+810 MDB+35 Regen+9 Eva+571 HP+724 Refresh+1
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring", back = { name = "Andartia's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Eihwaz Ring", --~ HP+70
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	-- Utsusemi Set
	sets.Midcast.Utsusemi = {
		feet = "Hattori Kyahan +1",
		back = { name = "Andartia's Mantle", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10' } },
	}

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {}
	-- Cure Set
	sets.Midcast.Cure = {}

	-- Enhancing Skill
	sets.Midcast.Enhancing = {
		hands = { name = "Mochizuki Tekko +3", augments = { 'Enh. "Ninja Tool Expertise" effect' } },
	}

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = { --~ M.Acc+385 MND+190 INT+150 Enf. duration+10 DT-54
		goals = { head = "Hachiya Hatsu. +3", hands = { name = "Mochizuki Tekko +3", augments = { "Enh. \"Ninja Tool Expertise\" effect" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Andartia's Mantle", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10" } } },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 MND+37 INT+42 DT-9
		hands = "Malignance Gloves", --~ M.Acc+50 MND+42 INT+11 DT-5
		legs = "Nyame Flanchard", --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Digni. Earring", --~ M.Acc+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- High MAB for spells
	sets.Midcast.Nuke = { --~ M.Acc+364 MAB+157 INT+167 DT-53
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = { name = "Mochi. Hatsuburi +3", augments = { "Enhances \"Yonin\" and \"Innin\" effect" } }, waist = "Orpheus's Sash", right_ear = "Friomisi Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Andartia's Mantle", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "Mag. Acc.+10", "\"Fast Cast\"+10" } } },
		ammo = "Seeth. Bomblet +1", --~ MAB+7
		head = "Nyame Helm", --~ M.Acc+40 MAB+30 INT+28 DT-7
		body = "Nyame Mail", --~ M.Acc+40 MAB+30 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 MAB+30 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 MAB+30 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MAB+30 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Digni. Earring", --~ M.Acc+10
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = { waist = "Siegel Sash" }

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	sets.JA = {}
	sets.JA["Futae"] = {}  --hands="Hattori Tekko"
	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Enmity
	sets.JA["Mijin Gakure"] = {}

	sets.JA["Yonin"] = {
		head = { name = "Mochi. Hatsuburi +3", augments = { 'Enhances "Yonin" and "Innin" effect' } },
	}

	sets.JA["Innin"] = {
		head = { name = "Mochi. Hatsuburi +3", augments = { 'Enhances "Yonin" and "Innin" effect' } },
	}

	sets.JA["Issekigan"] = {}
	sets.JA["Mikage"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ DEX+146 WSD+22 Acc+317 TP Bonus+450 STR+187 Att+250 TA+10 PDL+8
		goals = { neck = { name = "Ninja Nodowa +2", augments = { "Path: A" } }, left_ear = "Odr Earring", right_ear = "Ishvara Earring", right_ring = "Epona's Ring", back = { name = "Andartia's Mantle", augments = { "AGI+20", "Accuracy+20 Attack+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Mpaca's Cap", --~ TP Bonus+200 DEX+30 STR+33 Acc+40 Att+40 TA+3
		body = "Olorun Harness", --~ WSD+10 DEX+38 STR+42 Acc+45 Att+35 DT-7
		hands = "Nyame Gauntlets", --~ DEX+42 WSD+3 Acc+40 Att+41 STR+17 DA+2
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ DEX+26 WSD+3 Acc+43 Att+39 STR+23 DT-7
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	sets.WS.WSD = set_combine( {
		sets.WS,
		left_ring = "Epaminondas's Ring",
		right_ring = "Karieyh Ring +1",
	})

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine( {
		sets.WS,
		head = "Ken. Jinpachi +1",
		body = "Ken. Samue +1",
		hands = "Ken. Tekko +1",
		legs = "Ken. Hakama +1",
		feet = "Ken. Sune-Ate +1",
	})

	sets.WS.CRIT = {
		ammo = "Yetshila +1",
		head = { name = "Adhemar Bonnet +1", augments = { 'DEX+12', 'AGI+12', 'Accuracy+20' } },
		body = "Ken. Samue +1",
		hands = { name = "Adhemar Wrist. +1", augments = { 'DEX+12', 'AGI+12', 'Accuracy+20' } },
		legs = { name = "Samnuha Tights", augments = { 'STR+10', 'DEX+10', '"Dbl.Atk."+3', '"Triple Atk."+3' } },
		feet = { name = "Herculean Boots", augments = { 'AGI+6', 'Crit.hit rate+3', 'Quadruple Attack +2', 'Accuracy+6 Attack+6' } },
		neck = { name = "Ninja Nodowa +2", augments = { 'Path: A' } },
		waist = "Windbuffet Belt +1",
		left_ear = "Ishvara Earring",
		right_ear = "Odr Earring",
		left_ring = "Gere Ring",
		right_ring = "Epona's Ring",
		back = { name = "Andartia's Mantle", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'Accuracy+10', '"Dbl.Atk."+10', 'Damage taken-5%' } },
	}

	sets.WS.MAB = set_combine( {
		sets.WS,
		ammo = { name = "Seeth. Bomblet +1", augments = { 'Path: A' } },
		neck = "Sanctity Necklace",
		waist = "Eschan Stone",
		left_ear = "Friomisi Earring",
		right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		left_ring = "Epaminondas's Ring",
		right_ring = "Dingir Ring",
		back = { name = "Andartia's Mantle", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10' } },
	})

	--WS Sets
	sets.WS["Blade: Rin"] = sets.WS.CRIT
	sets.WS["Blade: Retsu"] = {}
	sets.WS["Blade: Teki"] = sets.WS.MAB
	sets.WS["Blade: To"] = sets.WS.MAB
	sets.WS["Blade: Chi"] = sets.WS.MAB

	sets.WS["Blade: Ei"] = set_combine(sets.WS.MAB, {
		head = "Pixie Hairpin +1",
		left_ring = "Archon Ring",
	})

	sets.WS["Blade: Jin"] = sets.WS.CRIT
	sets.WS["Blade: Ten"] = {}
	sets.WS["Blade: Ku"] = {}
	sets.WS["Blade: Kamu"] = {}
	sets.WS["Blade: Yu"] = sets.WS.MAB
	sets.WS["Blade: Hi"] = set_combine(sets.WS.CRIT, {
		legs = "Olorun Brais",  -- Crit+10% STR+52, was Samnuha Tights
	})
	sets.WS["Blade: Shun"] = {}

	sets.WS["Asuran Fists"] = {
		ammo = "Yetshila +1",
		head = "Ken. Jinpachi +1",
		body = "Ken. Samue +1",
		hands = "Ken. Tekko +1",
		legs = "Ken. Hakama +1",
		feet = "Ken. Sune-Ate +1",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = "Ishvara Earring",
		right_ear = "Odr Earring",
		left_ring = "Hetairoi Ring",
		right_ring = "Gere Ring",
		back = { name = "Andartia's Mantle", augments = { 'AGI+20', 'Accuracy+20 Attack+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	sets.WS["Savage Blade"] = { --~ TP Bonus+450 STR+200 WSD+23 MND+152 Acc+262 Att+274 DA+21 DEX+125
		goals = { neck = { name = "Ninja Nodowa +2", augments = { "Path: A" } }, right_ear = "Ishvara Earring", left_ring = "Cornelia's Ring", right_ring = "Epaminondas's Ring", back = { name = "Andartia's Mantle", augments = { "AGI+20", "Accuracy+20 Attack+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Mpaca's Cap", --~ TP Bonus+200 STR+33 Acc+40 MND+17 Att+40 TA+3
		body = "Nyame Mail", --~ WSD+9 STR+42 MND+37 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ MND+40 WSD+3 STR+17 Acc+40 Att+41 DEX+42
		legs = "Nyame Flanchard", --~ STR+47 MND+32 WSD+3 Acc+40 Att+39 DA+2
		feet = "Nyame Sollerets", --~ STR+23 MND+26 WSD+3 Acc+43 Att+39 DEX+26
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Hattori Earring +1", --~ PDL+8
		left_ring = "Gere Ring", --~ STR+10 TA+5 Att+16
		right_ring = "Beithir Ring", --~ WSD+2 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7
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

--Function is called by the gearswap command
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
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

Cycle_Time = 1
function Cycle_Timer()
	Movement_By_Time = Movement_By_Time or sets.Movement
	local feet = Movement_By_Time
	if world.time >= 18*60 or world.time <= 6*60 then
		sets.Movement = set_combine(feet, feet.Night)
	elseif world.time >= 17*60 or world.time <= 7*60 then
		sets.Movement = set_combine(feet, feet.Dusk)
	else
		sets.Movement = set_combine(feet, feet.Day)
	end
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
