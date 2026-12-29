--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "19"
MacroBook = "19"
MacroSet = "1"

--Uses Items Automatically
AutoItem = false

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP', 'ACC', 'DT', 'PDL', 'SB', 'MEVA') -- ACC effects WS and TP modes

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

-- Set to true to run organizer on job changes
Organizer = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

--Set Mode to Damage Taken as Default
state.OffenseMode:set('DT')

--Modes for specific to Ninja
state.WeaponMode:options('Decimation', 'Unlocked', 'Locked')
state.WeaponMode:set('Decimation')

--Enable JobMode for UI.
UI_Name = 'Pet'

--Modes for specific Pets
state.JobMode:options('None', 'FatsoFargann', 'ScissorlegXerin', 'GenerousArthur', 'BlackbeardRandy', 'AcuexFamiliar')
state.JobMode:set('FatsoFargann')

-- Initialize Player
jobsetup(LockStylePallet, MacroBook, MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Decimation'] = {
		main = "Dolichenus",
		sub = "Ikenga's Axe",
	}

	-- Wishlist: not in your gear yet (Pangu), so 'Pangu' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Pangu'] = {
		main = "Pangu",
		sub = "Ikenga's Axe",
	}

	sets.Weapons['Shield'] = {}
	sets.Weapons['Sleep'] = {}
	sets.Weapons['Unlocked'] = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = { --~ PDT-66 MDT-51 M.Eva+606 Refresh+1 Regain+10 DEF+818 MDB+49 Regen+6 HP+529 Eva+500
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 5 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Gleti's Cuirass", priority = 3 }, --~ PDT-9 M.Eva+102 Regain+3 DEF+184 MDB+15 HP+91
		hands = { name = "Nyame Gauntlets", priority = 4 }, --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = { name = "Gleti's Breeches", priority = 2 }, --~ PDT-8 M.Eva+112 Regain+3 DEF+165 MDB+14 HP+79
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 M.Eva+150 DEF+122 MDB+5 HP+68 Eva+119
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 6 }, --~ DT-5 DEF+10 HP+100
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4 DEF+17
	}

	sets.Idle.Pet = set_combine(sets.Idle, {
		body = "Nyame Mail",
		legs = "Nyame Flanchard",
		hands = { name = "Gleti's Gauntlets", augments = { 'Path: A' } },
		feet = { name = "Gleti's Boots", augments = { 'Path: A' } },
		right_ear = "Nukumi Earring +1",
		right_ring = "C. Palug Ring",
		back = { name = "Artio's Mantle", augments = { 'Pet: M.Acc.+20 Pet: M.Dmg.+20', 'Eva.+20 /Mag. Eva.+20', 'Pet: Mag. Acc.+10', 'Pet: "Regen"+10', 'Pet: Damage taken -5%' } },
	})

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+748 DT-54 MDB+35 DEF+780 Regen+9 HP+819 Eva+595 Refresh+1
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = { name = "Nyame Mail", priority = 7 }, --~ M.Eva+139 DT-9 MDB+8 DEF+189 Eva+102 HP+136
		hands = { name = "Nyame Gauntlets", priority = 2 }, --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 DEF+10
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 HP+110
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})
	sets.Idle.Resting = set_combine(sets.Idle, {})

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = {
		--feet="Hermes' Sandals",
		right_ring = "Shneddick Ring",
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

	sets.OffenseMode = { --~ Acc+304 Haste+44 STP+64 DA+20 TA+7 DT-50 STR+140 DEX+178
		goals = { right_ring = "Epona's Ring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Anu Torque", --~ STP+7 Att+20
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--Base TP set to build off
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+358 Haste+54 DT-50 STP+72 M.Eva+701 DA+20 STR+130 HP+564
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = { name = "Malignance Tabard", priority = 3 }, --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = { name = "Malignance Gloves", priority = 2 }, --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = { name = "Moonlight Ring", priority = 6 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+415 Haste+30 STP+54 DT-50 TA+5 STR+116 DEX+183 DA+7
		goals = { right_ring = "Epona's Ring" },
		ammo = "Hesperiidae", --~ Acc+10
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode, { --~ Acc+298 Haste+49 STP+55 DA+18 TA+7 DT-50 STR+159 PDL+18
		goals = { right_ring = "Epona's Ring" },
		ammo = "Crepuscular Pebble", --~ PDL+3 DT-3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 PDL+6 DT-9 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 PDL+4 STR+25
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 PDL+5 STR+28 DT-7
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 DT-7 STR+23 DA+1 DEX+26
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		right_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		left_ring = "Gere Ring", --~ TA+5 STR+10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, { --~ Acc+301 Haste+40 M.Eva+724 DT-50 STP+61 DA+21 MDB+29 TA+7
		goals = { right_ring = "Epona's Ring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Malignance Chapeau", --~ Acc+50 M.Eva+123 Haste+6 DT-6 STP+8 MDB+5
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Malignance Gloves", --~ Acc+50 M.Eva+112 Haste+4 DT-5 STP+12 MDB+4
		legs = "Malignance Tights", --~ Acc+50 Haste+9 M.Eva+150 DT-7 STP+10 MDB+7
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	-- Cap is 75% - 50% limit in I or II
	sets.OffenseMode.SB = {}

	sets.DualWield = {
		waist = "Reiki Yotai",
		left_ear = "Eabani Earring",
	}

	sets.TreasureHunter = {}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = {}

	sets.Precast.Enmity = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	-- Pet Moves

	-- Default
	sets.Pet_Midcast = {
		head = { name = "Nyame Helm", augments = { 'Path: B' } },
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Gleti's Boots", augments = { 'Path: A' } },
		neck = { name = "Bst. Collar +2", augments = { 'Path: A' } },
		waist = "Incarnation Sash",
		left_ear = "Ferine Earring",
		right_ear = "Nukumi Earring +1",
		right_ring = "C. Palug Ring",
		back = { name = "Artio's Mantle", augments = { 'Pet: Acc.+20 Pet: R.Acc.+20 Pet: Atk.+20 Pet: R.Atk.+20', 'Accuracy+20 Attack+20', 'Accuracy+10', '"Store TP"+10', 'Damage taken-5%' } },
	}

	-- TP based Ready moves
	sets.Pet_Midcast.TP = set_combine(sets.Pet_Midcast, {})

	-- Magic Attack Bonus Ready moves
	sets.Pet_Midcast.MAB = set_combine(sets.Pet_Midcast, {})

	-- Debuff moves that need MACC
	sets.Pet_Midcast.MACC = set_combine(sets.Pet_Midcast, {
		ammo = { name = "Hesperiidae", augments = { 'Path: A' } },
		left_ear = "Crep. Earring",
		back = { name = "Artio's Mantle", augments = { 'Pet: M.Acc.+20 Pet: M.Dmg.+20', 'Eva.+20 /Mag. Eva.+20', 'Pet: Mag. Acc.+10', 'Pet: "Regen"+10', 'Pet: Damage taken -5%' } },
	})

	sets.Pet_Midcast.Multi = set_combine(sets.Pet_Midcast, {})

	-- Example for a specific move overwrite
	sets.Pet_Midcast['TP Drainkiss'] = set_combine(sets.Pet_Midcast.MACC, {})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- This uses a set Jug based off the Pet selected in the "JobMode"
	sets.Jugs = {}
	sets.Jugs['FatsoFargann'] = { ammo = "C. Plasma Broth" }
	sets.Jugs['AcuexFamiliar'] = { ammo = "Venomous Broth" }
	sets.Jugs['GenerousArthur'] = { ammo = "Dire Broth" }
	sets.Jugs['BlackbeardRandy'] = { ammo = "Meaty Broth" }
	sets.Jugs['ScissorlegXerin'] = { ammo = "Spicy Broth" }

	-- Ready JA command
	sets.Ready = {
		hands = "Nukumi Manoplas +1",
		legs = { name = "Gleti's Breeches", augments = { 'Path: A' } },
	}

	-- Job Abilities
	sets.JA = {}

	sets.JA['Familiar'] = set_combine(sets.Idle, {
		legs = { name = "Ankusa Trousers +3", augments = { 'Enhances "Familiar" effect' } },
	})

	sets.JA['Charm'] = set_combine(sets.Idle, {
		legs = { name = "Ankusa Trousers +3", augments = { 'Enhances "Familiar" effect' } },
	})

	sets.JA['Gauge'] = set_combine(sets.Idle, {})
	sets.JA['Tame'] = set_combine(sets.Idle, { head = "Totemic Helm +3" })

	sets.JA['Reward'] = set_combine(sets.Idle, {
		ammo = "Pet Food Theta",
		head = "Bison Warbonnet",
		body = "Tot. Jackcoat +3",
		legs = { name = "Ankusa Trousers +3", augments = { 'Enhances "Familiar" effect' } },
		feet = { name = "Ankusa Gaiters +3", augments = { 'Enhances "Beast Healer" effect' } },
		left_ear = "Ferine Earring",
	})

	sets.JA['Call Beast'] = set_combine(sets.Idle, {
		hands = { name = "Ankusa Gloves +3", augments = { 'Enhances "Beast Affinity" effect' } },
	})

	sets.JA['Feral Howl'] = set_combine(sets.Idle, {
		body = { name = "An. Jackcoat +3", augments = { 'Enhances "Feral Howl" effect' } },
	})

	sets.JA['Unleash'] = set_combine(sets.Idle, {})

	sets.JA['Bestial Loyalty'] = set_combine(sets.Idle, {
		hands = { name = "Ankusa Gloves +3", augments = { 'Enhances "Beast Affinity" effect' } },
	})

	sets.JA['Killer Instinct'] = set_combine(sets.Idle, {
		head = { name = "Ankusa Helm +3", augments = { 'Enhances "Killer Instinct" effect' } },
	})

	-- Pet Commands
	sets.JA['Fight'] = set_combine(sets.Idle, {})
	sets.JA['Heel'] = set_combine(sets.Idle, {})
	sets.JA['Leave'] = set_combine(sets.Idle, {})
	sets.JA['Stay'] = set_combine(sets.Idle, {})
	sets.JA['Snarl'] = set_combine(sets.Idle, {})
	sets.JA['Ready'] = set_combine(sets.Idle, {})  -- This is not called for a Ready Move
	sets.JA['Spur'] = set_combine(sets.Idle, { feet = "Nukumi Ocreae +1" })
	sets.JA['Run Wild'] = set_combine(sets.Idle, {})

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ WSD+33 Acc+319 STR+193 Att+257 TP Bonus+250 DA+24 TA+7 DT-43
		goals = { neck = "Bst. Collar +2", right_ear = "Nukumi Earring +1", right_ring = "Epona's Ring" },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 Att+41 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 Att+39 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 STR+10
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	sets.WS.SB = set_combine(sets.WS, {
		-- This maximize SB
	})

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+397 DEX+179 WSD+17 STR+137 TP Bonus+250 Att+129
		goals = { neck = "Bst. Collar +2", right_ear = "Nukumi Earring +1", right_ring = "Epona's Ring" },
		ammo = "Hesperiidae", --~ Acc+10
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Olorun Harness", --~ Acc+45 DEX+38 WSD+10 STR+42 Att+35
		hands = "Malignance Gloves", --~ Acc+50 DEX+56 STR+25
		legs = "Malignance Tights", --~ Acc+50 STR+28
		feet = "Malignance Boots", --~ Acc+50 DEX+40 STR+6
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Gere Ring", --~ STR+10 Att+16
		right_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.PDL = set_combine(sets.WS, { --~ PDL+45 Acc+313 STR+200 TP Bonus+250 TA+7 DA+12 WSD+2 DT-8
		goals = { neck = "Bst. Collar +2", right_ear = "Nukumi Earring +1", right_ring = "Epona's Ring" },
		ammo = "Crepuscular Pebble", --~ PDL+3 STR+3 DT-3
		head = "Gleti's Mask", --~ PDL+6 STR+33 Acc+41
		body = "Gleti's Cuirass", --~ PDL+9 STR+39 Acc+41
		hands = "Gleti's Gauntlets", --~ PDL+7 Acc+41 STR+20
		legs = "Gleti's Breeches", --~ PDL+8 STR+49 Acc+41
		feet = "Gleti's Boots", --~ PDL+5 Acc+41 STR+28
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = { name = "Nukumi Earring", augments = { "Accuracy+6", "Mag. Acc.+6" }, bag = "wardrobe4" }, --~ PDL+7 Acc+6
		left_ring = "Gere Ring", --~ TA+5 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	--WS Sets
	sets.WS["Ragin Axe"] = set_combine(sets.WS, {})
	sets.WS["Smash Axe"] = set_combine(sets.WS, {})
	sets.WS["Gale Axe"] = set_combine(sets.WS, {})
	sets.WS["Avalanche Axe"] = set_combine(sets.WS, {})
	sets.WS["Spinning Axe"] = set_combine(sets.WS, {})
	sets.WS["Rampage"] = set_combine(sets.WS, {})
	sets.WS["Calamity"] = set_combine(sets.WS, {})
	sets.WS["Mistral Axe"] = set_combine(sets.WS, {})
	sets.WS["Decimation"] = set_combine(sets.WS, { --~ Acc+314 STR+199 Att+296 DA+28 PDL+27 TA+7 WSD+16 DEX+135
		goals = { neck = "Bst. Collar +2", right_ear = "Nukumi Earring +1", right_ring = "Epona's Ring" },
		ammo = "Coiste Bodhar", --~ DA+3 Att+15 STR+4
		head = "Nyame Helm", --~ Acc+47 STR+26 Att+53 WSD+7 DA+3 DEX+25
		body = "Nyame Mail", --~ STR+42 Acc+40 Att+53 DA+5 WSD+9 DEX+24
		hands = "Gleti's Gauntlets", --~ Acc+41 STR+20 Att+41 PDL+7 DEX+42
		legs = "Gleti's Breeches", --~ STR+49 Acc+41 Att+41 PDL+8
		feet = "Gleti's Boots", --~ Acc+41 STR+28 Att+41 PDL+5 DEX+29
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Sherida Earring", --~ DA+5 STR+5 DEX+5
		right_ear = { name = "Nukumi Earring", augments = { "Accuracy+6", "Mag. Acc.+6" }, bag = "wardrobe4" }, --~ PDL+7 Acc+6
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Ilabrat Ring", --~ Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})
	sets.WS["Bora Axe"] = set_combine(sets.WS, {})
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
	if spell.name:contains('Maneuver') then
		equipSet = sets.JA.Maneuver
	elseif spell.type == 'WeaponSkill' then
		if state.OffenseMode.value == "MEVA" then
			equipSet = { neck = "Warder's Charm +1", }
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

	return choose_gear()
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name, gain)
	equipSet = {}

	return choose_gear()
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return choose_gear()
end

--Function is called when the player changes states
function status_change_custom(new, old)
	equipSet = {}

	return choose_gear()
end

-- Called when the pet dies or is summoned
function pet_change_custom(pet, gain)
	equipSet = {}

	return equipSet
end

-- Called during a pet midcast
function pet_midcast_custom(spell)
	equipSet = {}
	local message = 'Pet Not Set'
	if Ready_Standard[spell.name] then
		equipSet = set_combine(equipSet, sets.Pet_Midcast)
		message = 'Pet Standard Set'
	end
	if Ready_TP[spell.name] then
		equipSet = set_combine(equipSet, sets.Pet_Midcast.TP)
		message = 'Pet TP Set'
	end
	if Ready_Magic[spell.name] then
		equipSet = set_combine(equipSet, sets.Pet_Midcast.MAB)
		message = 'Pet Magic Set'
	end
	if Ready_Debuff[spell.name] then
		equipSet = set_combine(equipSet, sets.Pet_Midcast.MACC)
		message = 'Pet Magic Accuracy Set'
	end
	if Ready_Multi[spell.name] then
		equipSet = set_combine(equipSet, sets.Pet_Midcast.Multi)
		message = 'Pet Multi-Attack Set'
	end
	info(message)
	return equipSet
end

-- Called after the performs an action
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

	return buff
end

function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

--Custom Function
function choose_gear()
	equipSet = {}

	return equipSet
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
