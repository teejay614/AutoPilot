
--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "7"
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
state.OffenseMode:options('TP','ACC','DT','PDL','SB','MEVA','CRIT') -- ACC effects WS and TP modes

--Set Mode to Damage Taken as Default
state.OffenseMode:set('DT')

--Modes for weapons.  You must define the set in sets.Weapons['X']
state.WeaponMode:options('Godhands', 'Karambit', 'Pole', 'Club')
state.WeaponMode:set('Godhands')

-- Initialize Player
jobsetup (LockStylePallet,MacroBook,MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon sets
	-- Wishlist: not in your gear yet (Verethragna), so 'Verethragna' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Verethragna'] = { main = { name = "Verethragna", augments = { 'Path: A' } } }
	sets.Weapons['Godhands'] = { main = { name = "Godhands", augments = { 'Path: A' } } }
	sets.Weapons['Karambit'] = { main = "Karambit" }

	sets.Weapons['Pole'] = {
		main = "Malignance Pole",
		sub = "Alber Strap",
	}

	sets.Weapons['Club'] = { main = "Warp Cudgel" }

	sets.Weapons.Shield = {}
	sets.Weapons.Sleep = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Idle sets
	sets.Idle = { --~ DT-56 M.Eva+739 Refresh+1 Regain+4 DEF+780 MDB+35 Regen+6 HP+664 Eva+581
		goals = { body = "Adamantite Armor", left_ear = "Sanare Earring", right_ring = "Shadow Ring" },
		ammo = "Falcon Eye", --~ HP+10
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.Resting = set_combine(sets.Idle, {})
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ DT-56 M.Eva+739 Refresh+1 Regain+2 DEF+790 MDB+35 Regen+9 HP+699 Eva+586
		goals = { body = "Adamantite Armor", waist = "Carrier's Sash", left_ear = "Sanare Earring", right_ring = "Shadow Ring" },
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

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = { feet = "Hermes' Sandals" }

	-- Set to be used if you get cursed
	sets.Cursna_Received = {
		neck = "Nicander's Necklace",
		waist = "Gishdubar Sash",
		left_ring = { name = "Eshmun's Ring", bag = "wardrobe1", priority = 2 },
		right_ring = { name = "Eshmun's Ring", bag = "wardrobe2", priority = 1 },
	}

	-- ============================================================================
	-- TP (ENGAGED)
	-- ============================================================================

	-- Engaged Sets
	sets.OffenseMode = {}

	sets.OffenseMode.TP = { --~ Acc+293 Haste+40 STP+56 DA+18 DT-50 STR+141 TA+5 DEX+174
		goals = { head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = "Ken. Samue +1", hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Hesy. Hose +4", augments = { "Enhances \"Hundred Fists\" effect" } }, feet = "Anch. Gaiters +4", neck = { name = "Mnk. Nodowa +2", augments = { "Path: A" } }, waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.ACC = set_combine(sets.OffenseMode.TP, { --~ Acc+418 Haste+30 STP+54 DT-50 TA+5 STR+116 DEX+186 DA+7
		goals = { head = "Ken. Jinpachi +1", body = "Ken. Samue +1", hands = "Ken. Tekko +1", legs = "Ken. Hakama +1", feet = "Ken. Sune-Ate +1", neck = { name = "Mnk. Nodowa +2", augments = { "Path: A" } }, waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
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
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.DT = set_combine(sets.OffenseMode.TP, { --~ Acc+343 Haste+45 DT-51 STP+58 M.Eva+716 DA+16 STR+142 TA+5
		goals = { legs = "Bhikku Hose +3", neck = { name = "Mnk. Nodowa +2", augments = { "Path: A" } }, waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 M.Eva+15 HP+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode.DT, { --~ Acc+305 Haste+40 STP+64 DT-50 DA+12 PDL+20 TA+5 STR+127
		goals = { neck = { name = "Mnk. Nodowa +2", augments = { "Path: A" } }, waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Crepuscular Pebble", --~ PDL+3 DT-3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 PDL+6 DT-9 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 PDL+4 STR+25
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 PDL+5 STR+28 DT-7
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 PDL+2 DT-4
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is SB and Enaged (Augments the TP base set)
	-- MNK gets 35 Native Subtle Blow
	-- Cap is 75% - 50% caps either I or II
	sets.OffenseMode.SB = set_combine(sets.OffenseMode[state.OffenseMode.value], { --~ Acc+309 Haste+42 STP+57 SB+16 SB II+10 DA+15 DT-48 STR+135
		goals = { legs = "Bhikku Hose +3", neck = { name = "Mnk. Nodowa +2", augments = { "Path: A" } }, waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ring = "Chirich Ring +1" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Black Belt", --~ Haste+12 SB+5 STR+7 PDT-5
		left_ear = "Sherida Earring", --~ SB II+5 DA+5 STP+5 STR+5 DEX+5
		right_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		left_ring = "Niqmaddu Ring", --~ SB II+5 QA+3 STR+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})  -- 35 + 16% SB I + %25 SB II = 76 one under

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.DT, { --~ Acc+313 Haste+41 M.Eva+731 DT-50 STP+48 MDB+35 DA+18 STR+161
		goals = { legs = "Bhikku Hose +3", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 M.Eva+100 DT-10 MDB+8 REGAIN+2
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Malignance Gloves", --~ Acc+50 M.Eva+112 Haste+4 DT-5 STP+12 MDB+4
		legs = "Nyame Flanchard", --~ Acc+40 M.Eva+150 Haste+5 DT-8 MDB+7 STR+47
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Null Belt", --~ Acc+30 M.Eva+30 MDB+3
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, { --~ Acc+289 Haste+40 Crit+19 STP+45 DEX+180 TA+7 STR+160 DT-49
		goals = { feet = "Ken. Sune-Ate +1" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 DEX+28 STR+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DEX+49 DT-9 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Mpaca's Hose", --~ Haste+9 Acc+40 Crit+6 TA+4 STR+49 Att+40
		feet = "Mpaca's Boots", --~ Acc+40 Haste+3 Crit+3 TA+3 DEX+32 STR+28
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Sherida Earring", --~ DA+5 STP+5 DEX+5 STR+5
		left_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	-- Augments the OffenseMode when in DT stance
	sets.Foot_Work = { feet = "Anch. Gaiters +4" }

	--Impetus set has priority over any other modes
	sets.Impetus = { body = "Bhikku Cyclas +3" }

	sets.Boost = { waist = "Ask Sash" }

	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		body = "Volte Jupon",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Enmity = { --~ Enmity+34 DT-50 HP+614 PDT-5 MDT-2
		goals = { ammo = "Sapience Orb", body = "Emet Harness +1", hands = "Kurys Gloves", legs = "Bhikku Hose +3", feet = "Ahosi Leggings", right_ear = "Trux Earring" },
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
	}  -- 61

	-- Used for Magic Spells
	sets.Precast = {}

	sets.Precast.FastCast = { --~ FC+10 DT-50 HP+595 Haste+31 HP%+10
		goals = { ammo = "Sapience Orb", head = { name = "Herculean Helm", augments = { "\"Mag.Atk.Bns.\"+21", "\"Fast Cast\"+6" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, feet = { name = "Herculean Boots", augments = { "\"Fast Cast\"+6" } }, neck = "Voltsurge Torque", left_ear = "Etiolation Earring", left_ring = "Prolix Ring", right_ring = "Rahab Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 6 }, --~ DT-10 Haste+10 HP+100
		body = { name = "Taeon Tabard", priority = 2 }, --~ FC+4 HP+59 Haste+4
		hands = { name = "Nyame Gauntlets", priority = 5 }, --~ DT-7 HP+91 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ DT-7 HP+68 Haste+3
		neck = { name = "Null Loop", priority = 1 }, --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = { name = "Alabaster Earring", priority = 7 }, --~ DT-5 HP+100 Haste+5
		left_ring = "Naji's Loop", --~ FC+1
		right_ring = "Murky Ring", --~ DT-10
		back = { name = "Anchoret's Mantle", priority = 4 }, --~ HP+80
	}  -- FC 66

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	sets.JA = {}

	sets.JA["Hundred Fists"] = {
		legs = { name = "Hesy. Hose +4", augments = { 'Enhances "Hundred Fists" effect' } },
	}

	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Enmity
	sets.JA["Focus"] = {}
	sets.JA["Dodge"] = {}

	sets.JA["Chakra"] = {
		ammo = "Iron Gobbet",
		head = "Null Masque",
		body = "Anch. Cyclas +4",
		hands = { name = "Hes. Gloves +3", augments = { 'Enhances "Invigorate" effect' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "Unmoving Collar +1", augments = { 'Path: A' } },
		waist = "Plat. Mog. Belt",
		left_ear = "Tuisto Earring",
		right_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		left_ring = "Regal Ring",
		right_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		back = { name = "Segomo's Mantle", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'Accuracy+10', '"Dbl.Atk."+10', 'Magic dmg. taken-10%' } },
	}

	sets.JA["Boost"] = {}
	sets.JA["Counterstance"] = {}
	sets.JA["Chi Blast"] = { head = { name = "Hes. Crown +4", augments = { 'Enhances "Penance" effect' } } }
	sets.JA["Mantra"] = {}
	sets.JA["Footwork"] = {}
	sets.JA["Perfect Counter"] = {}
	sets.JA["Impetus"] = {}
	sets.JA["Inner Strength"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ WSD+24 Acc+337 TP Bonus+450 STR+187 Att+252 DA+21 TA+8 QA+3
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Mpaca's Cap", --~ TP Bonus+200 STR+33 Acc+40 Att+40 TA+3
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 Att+41 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 Att+39 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Sherida Earring", --~ DA+5 STR+5
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	-- 35% SB I for MNK
	-- Belt SB II 15%
	-- Mpaca Legs -- SB II 5%
	-- Earring / Ring SB II 10%
	-- Need 4% SB
	sets.WS.SB = set_combine(sets.WS, {
		ammo = "Coiste Bodhar",  -- SB 3
		legs = "Mpaca's Hose",  -- SB II 5
		-- This maximize SB
		waist = "Moonbow Belt +1",  -- SB II 15
		left_ear = "Sherida Earring",  -- SB II 5
		right_ear = { name = "Schere Earring", augments = { 'Path: A' } },  -- SB 3
		left_ring = "Niqmaddu Ring",  -- SB II 5
	})

	sets.WS.MEVA = set_combine(sets.WS, { --~ M.Eva+754 Acc+344 WSD+31 DT-48 Att+265 STR+175 TP Bonus+250 DA+19
		goals = { waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ M.Eva+123 WSD+7 Acc+47 Att+53 DT-7 STR+26
		body = "Nyame Mail", --~ M.Eva+139 WSD+9 STR+42 Att+53 DT-9 Acc+40
		hands = "Nyame Gauntlets", --~ M.Eva+112 Acc+40 DT-7 Att+41 WSD+3 STR+17
		legs = "Nyame Flanchard", --~ M.Eva+150 STR+47 Acc+40 DT-8 Att+39 WSD+3
		feet = "Nyame Sollerets", --~ M.Eva+150 Acc+43 DT-7 Att+39 WSD+3 STR+23
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30 M.Eva+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7
	})

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+401 DEX+191 WSD+17 STR+142 TP Bonus+250 Att+104
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Falcon Eye", --~ Acc+13 DEX+3
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Olorun Harness", --~ Acc+45 DEX+38 WSD+10 STR+42 Att+35
		hands = "Malignance Gloves", --~ Acc+50 DEX+56 STR+25
		legs = "Mummu Kecks +2", --~ Acc+45 DEX+11 STR+33
		feet = "Malignance Boots", --~ Acc+50 DEX+40 STR+6
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Mummu Ring", --~ Acc+6
		right_ring = "Gere Ring", --~ STR+10 Att+16
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.PDL = set_combine(sets.WS, { --~ Acc+362 WSD+19 TP Bonus+450 STR+176 PDL+9 TA+8 DA+13 QA+3
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ WSD+6
		head = "Mpaca's Cap", --~ TP Bonus+200 STR+33 Acc+40 TA+3
		body = "Olorun Harness", --~ WSD+10 STR+42 Acc+45 DT-7
		hands = "Malignance Gloves", --~ PDL+4 Acc+50 STR+25 DT-5
		legs = "Malignance Tights", --~ PDL+5 Acc+50 STR+28 DT-7
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Sherida Earring", --~ DA+5 STR+5
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Gere Ring", --~ TA+5 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.Kicks = {
		ammo = "Crepuscular Pebble",
		head = "Mpaca's Cap",
		body = "Olorun Harness",  -- WSD+10%, was Ken. Samue +1
		hands = { name = "Ryuo Tekko +1", augments = { 'STR+12', 'DEX+12', 'Accuracy+20' } },
		legs = { name = "Hesy. Hose +4", augments = { 'Enhances "Hundred Fists" effect' } },
		feet = "Anch. Gaiters +4",
		neck = { name = "Mnk. Nodowa +2", augments = { 'Path: A' } },
		waist = "Moonbow Belt +1",
		left_ear = "Sherida Earring",
		right_ear = "Odr Earring",
		--left_ring="Niqmaddu Ring",
		right_ring = "Gere Ring",
		back = { name = "Segomo's Mantle", augments = { 'STR+20', 'Accuracy+20 Attack+20', 'STR+10', 'Crit.hit rate+10', 'Damage taken-5%' } },
	}

	-- Weapon skills that like Weapon skill damage: the Olorun Harness (WSD+10%) beats Mpaca's Doublet here.
	-- Victory Smite and Shijin Spiral keep Mpaca's crit rate and Triple Attack.
	sets.WS.WSD = set_combine(sets.WS, { goals = sets.WS.goals })

	--WS Sets
	sets.WS["Combo"] = set_combine(sets.WS.WSD, {})
	sets.WS["Shoulder Tackle"] = set_combine(sets.WS.WSD, {})
	sets.WS["One Inch Punch"] = set_combine(sets.WS.WSD, {})
	sets.WS["Backhand Blow"] = set_combine(sets.WS.WSD, {})

	sets.WS["Raging Fists"] = set_combine(sets.WS.WSD, {
		feet = "Ken. Sune-Ate +1",
		neck = "Mnk. Nodowa +2",
	})

	sets.WS["Spinning Attack"] = set_combine(sets.WS.WSD, {})

	sets.WS["Howling Fist"] = set_combine(sets.WS.WSD, { --~ Acc+334 VIT+171 Att+252 STR+197 TP Bonus+450 TA+18 DA+17 DEX+145
		goals = { feet = "Ken. Sune-Ate +1", neck = "Mnk. Nodowa +2", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ Att+23 WSD+6
		head = "Mpaca's Cap", --~ TP Bonus+200 Acc+40 VIT+26 Att+40 STR+33 TA+3
		body = "Nyame Mail", --~ Acc+40 VIT+42 Att+53 STR+42 DA+5 WSD+9
		hands = "Mpaca's Gloves", --~ Acc+40 VIT+38 Att+40 TA+3 STR+20 DEX+44
		legs = "Mpaca's Hose", --~ Acc+40 STR+49 VIT+32 Att+40 TA+4
		feet = "Mpaca's Boots", --~ Acc+40 VIT+23 Att+40 STR+28 TA+3 DEX+32
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Sherida Earring", --~ DA+5 STR+5 DEX+5
		left_ring = "Niqmaddu Ring", --~ QA+3 VIT+10 STR+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS["Dragon Kick"] = sets.WS.Kicks
	sets.WS["Asuran Fists"] = set_combine(sets.WS.WSD, {})
	sets.WS["Tornado Kick"] = sets.WS.Kicks
	sets.WS["Victory Smite"] = set_combine(sets.WS, { --~ Acc+334 STR+184 Crit+35 TA+22 Att+239 TP Bonus+450 DEX+158 DA+12
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Mpaca's Cap", --~ STR+33 Acc+40 TP Bonus+200 Crit+4 TA+3 Att+40
		body = "Mpaca's Doublet", --~ STR+39 Acc+40 Crit+7 TA+4 Att+40 DEX+37
		hands = "Mpaca's Gloves", --~ Acc+40 STR+20 Crit+5 TA+3 Att+40 DEX+44
		legs = "Mpaca's Hose", --~ STR+49 Acc+40 Crit+6 TA+4 Att+40
		feet = "Mpaca's Boots", --~ STR+28 Acc+40 Crit+3 TA+3 Att+40 DEX+32
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Sherida Earring", --~ DA+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS["Shijin Spiral"] = set_combine(sets.WS, { --~ Acc+368 DEX+187 Att+172 TA+12 STR+172 DA+15 PDL+10 QA+3
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ Att+23 WSD+6
		head = "Nyame Helm", --~ Acc+47 DEX+25 Att+53 WSD+7 DA+3 STR+26
		body = "Malignance Tabard", --~ DEX+49 Acc+50 PDL+6 STR+19 DT-9
		hands = "Malignance Gloves", --~ DEX+56 Acc+50 PDL+4 STR+25 DT-5
		legs = "Mpaca's Hose", --~ Acc+40 Att+40 TA+4 STR+49
		feet = "Mpaca's Boots", --~ DEX+32 Acc+40 Att+40 TA+3 STR+28
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ DEX+10 Acc+11
		right_ear = "Sherida Earring", --~ DA+5 DEX+5 STR+5
		left_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
		right_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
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
function pretarget_custom(spell,action)

end

-- Augment basic equipment sets
function precast_custom(spell)
	local equipSet = {}
	if spell.type == 'WeaponSkill' then
		if buffactive.Impetus then
			equipSet = sets.Impetus
		end
	end
	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	local equipSet = {}

	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	local equipSet = {}

	return choose_gear()
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	local equipSet = {}

	return choose_gear()
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	local equipSet = {}

	return choose_gear()
end

--Function is called when the player changes states
function status_change_custom(new,old)
	local equipSet = {}

	return choose_gear()
end

-- Called when the pet dies or is summoned
function pet_change_custom(pet,gain)
	local equipSet = {}

	return equipSet
end

-- Called during a pet midcast
function pet_midcast_custom(spell)
	local equipSet = {}

	return equipSet
end

-- Called after the performs an action
function pet_aftercast_custom(spell)
	local equipSet = {}

	return equipSet
end

--Function is called when a self command is issued
function self_command_custom(command)

end

function check_buff_JA()
	local buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()

	-- Sub job has least priority
	if player.sub_job == 'WAR' then
		if not buffactive['Berserk'] and ja_recasts[1] == 0 then
			buff = "Berserk"
		elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
			buff = "Aggressor"
		elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
			buff = "Warcry"
		end
	end

	-- Mantra Max priority
	if player.hpp < 51 and ja_recasts[15] == 0 then
		buff = "Chakra"
	elseif not buffactive.Impetus and ja_recasts[31] == 0 then
		buff = "Impetus"
	elseif not buffactive.Footwork and ja_recasts[21] == 0 then
		buff = "Footwork"
	elseif not buffactive.Mantra and ja_recasts[19] == 0 then
		buff = "Mantra"
	elseif not buffactive.Dodge and ja_recasts[14] == 0 then
		buff = "Dodge"
	elseif not buffactive.Focus and ja_recasts[13] == 0 then
		buff = "Focus"
	end

	return buff
end

function check_buff_SP()
	local buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

--Custom Function
function choose_gear()
	local equipSet = {}
	if player.status == "Engaged" then
		if buffactive['Impetus'] then
			equipSet = sets.Impetus
		end
		if buffactive['Footwork'] then
			equipSet = set_combine(equipSet, sets.Foot_Work)
		end
	end
	if buffactive['Boost'] then
		equipSet = set_combine(equipSet, sets.Boost)
	end
	return equipSet
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
