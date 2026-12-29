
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

-- The Shneddick Ring goes on the left while you don't fight, as the right ring of your idle set cuts the damage you take
Idle_Ring_Slot = 'left_ring'

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP','ACC','DT','PDL','SB','MEVA') -- ACC effects WS and TP modes

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

-- Set to true to run organizer on job changes
Organizer = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

--Set Mode to Damage Taken as Default
state.OffenseMode:set('DT')

--Modes for specific to Ninja
state.WeaponMode:options('God Hands','Pole','Club')
state.WeaponMode:set('God Hands')

-- Initialize Player
jobsetup (LockStylePallet,MacroBook,MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['God Hands'] = {
		main = "Godhands",
		range = { name = "Neo Animator", augments = { 'Path: A' } },
		ammo = "Automat. Oil +3",
	}

	sets.Weapons['Club'] = {}

	sets.Weapons['Pole'] = {}

	sets.Weapons.Shield = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = { --~ PDT-56 MDT-50 M.Eva+731 Refresh+1 Regain+4 DEF+800 MDB+35 Regen+6 HP+619 Eva+566
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Regal Ring", back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.Pet = {}
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+740 DT-49 MDB+35 DEF+810 Regen+9 Eva+580 HP+674 Refresh+1
		goals = { waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Regal Ring", back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Nyame Mail", --~ M.Eva+139 DT-9 MDB+8 DEF+189 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = "Nyame Flanchard", --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = { feet = "Hermes' Sandals" }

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

	sets.OffenseMode = { --~ Acc+295 Haste+45 STP+50 TA+8 DT-48 STR+141 DEX+175 DA+7
		goals = { neck = "Combatant's Torque", waist = "Moonbow Belt +1", left_ear = "Mache Earring +1", right_ear = { name = "Kara. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+12", "Mag. Acc.+12", "\"Store TP\"+4" } }, back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Mpaca's Boots", --~ Acc+40 Haste+3 TA+3 STR+28 Att+40 DEX+32
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+343 Haste+45 DT-51 STP+51 M.Eva+716 DA+13 STR+133 TA+5
		goals = { neck = "Combatant's Torque", waist = "Moonbow Belt +1", left_ear = "Mache Earring +1", right_ear = { name = "Kara. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+12", "Mag. Acc.+12", "\"Store TP\"+4" } }, back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 M.Eva+15 HP+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+405 Haste+30 STP+54 DT-50 TA+5 STR+116 DEX+183 DA+7
		goals = { neck = "Combatant's Torque", waist = "Moonbow Belt +1", left_ear = "Mache Earring +1", right_ear = { name = "Kara. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+12", "Mag. Acc.+12", "\"Store TP\"+4" } }, back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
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
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, { --~ Acc+343 Haste+45 DT-51 STP+51 M.Eva+716 DA+13 STR+133 TA+5
		goals = { neck = "Combatant's Torque", waist = "Moonbow Belt +1", left_ear = "Mache Earring +1", right_ear = { name = "Kara. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+12", "Mag. Acc.+12", "\"Store TP\"+4" } }, back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 M.Eva+15 HP+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.TP, { --~ Acc+313 Haste+41 M.Eva+731 DT-50 STP+41 MDB+35 DA+15 STR+152
		goals = { waist = "Moonbow Belt +1", left_ear = "Mache Earring +1", right_ear = { name = "Kara. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+12", "Mag. Acc.+12", "\"Store TP\"+4" } }, back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 M.Eva+100 DT-10 MDB+8 REGAIN+2
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Malignance Gloves", --~ Acc+50 M.Eva+112 Haste+4 DT-5 STP+12 MDB+4
		legs = "Nyame Flanchard", --~ Acc+40 M.Eva+150 Haste+5 DT-8 MDB+7 STR+47
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Null Belt", --~ Acc+30 M.Eva+30 MDB+3
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	-- Cap is 75% - 50% in either I or II
	sets.OffenseMode.SB = { --~ Acc+311 Haste+31 STP+52 SB+16 DT-50 DA+10 STR+114 SB II+5
		goals = { head = "Volte Tiara", hands = "Volte Mittens", feet = "Volte Spats", waist = "Moonbow Belt +1", left_ear = "Mache Earring +1", right_ear = "Kara. Earring +1", right_ring = "Chirich Ring +1", back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 Haste+6 DA+3 STR+26 Att+53 DT-7
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Digni. Earring", --~ Acc+10 SB+5 STP+3
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5
		left_ring = "Niqmaddu Ring", --~ SB II+5 QA+3 STR+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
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

	sets.Pet_Midcast = {}
	sets.Pet_Midcast['Bone Crusher'] = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA['Overdrive'] = set_combine(sets.Idle, {})
	sets.JA['Activate'] = set_combine(sets.Idle, {})
	sets.JA['Repair'] = set_combine(sets.Idle, {})
	sets.JA['Role Reversal'] = set_combine(sets.Idle, {})
	sets.JA['Ventriloquy'] = set_combine(sets.Idle, {})
	sets.JA['Tactical Switch'] = set_combine(sets.Idle, {})
	sets.JA['Cooldown'] = set_combine(sets.Idle, {})
	sets.JA['Deus Ex Automata'] = set_combine(sets.Idle, {})
	sets.JA['Maintenance'] = set_combine(sets.Idle, {})
	sets.JA['Heady Artifice'] = set_combine(sets.Idle, {})

	-- Pet commands
	sets.JA['Deploy'] = set_combine(sets.Idle, {})
	sets.JA['Deactivate'] = set_combine(sets.Idle, {})
	sets.JA['Retrieve'] = set_combine(sets.Idle, {})
	sets.JA.Maneuver = set_combine(sets.Idle, {})

	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Precast.Enmity

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ Acc+343 WSD+18 TP Bonus+450 STR+182 Att+229 DA+19 TA+8 QA+3
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ear = "Mache Earring +1", left_ring = "Regal Ring", back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Mpaca's Cap", --~ TP Bonus+200 STR+33 Acc+40 Att+40 TA+3
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 Att+41 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 Att+39 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	sets.WS.SB = set_combine(sets.WS, {
		-- This maximize SB
	})

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+387 DEX+189 WSD+17 STR+137 TP Bonus+250 Att+88
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ear = "Mache Earring +1", left_ring = "Regal Ring", back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Olorun Harness", --~ Acc+45 DEX+38 WSD+10 STR+42 Att+35
		hands = "Malignance Gloves", --~ Acc+50 DEX+56 STR+25
		legs = "Malignance Tights", --~ Acc+50 STR+28
		feet = "Malignance Boots", --~ Acc+50 DEX+40 STR+6
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Niqmaddu Ring", --~ DEX+10 STR+10
		right_ring = "Lehko's Ring", --~ DEX+10
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.PDL = set_combine(sets.WS, { --~ Acc+368 TP Bonus+450 STR+171 WSD+13 PDL+9 TA+8 DA+11 QA+3
		goals = { neck = "Fotia Gorget", waist = "Moonbow Belt +1", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ear = "Mache Earring +1", left_ring = "Regal Ring", back = { name = "Visucius's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dbl.Atk.\"+10", "Damage taken-5%" } } },
		head = "Mpaca's Cap", --~ TP Bonus+200 STR+33 Acc+40 TA+3
		body = "Olorun Harness", --~ WSD+10 STR+42 Acc+45 DT-7
		hands = "Malignance Gloves", --~ PDL+4 Acc+50 STR+25 DT-5
		legs = "Malignance Tights", --~ PDL+5 Acc+50 STR+28 DT-7
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Gere Ring", --~ TA+5 STR+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	-- Weapon skills that like Weapon skill damage: the Olorun Harness (WSD+10%) beats Mpaca's Doublet here.
	-- Victory Smite and Shijin Spiral keep Mpaca's crit rate and Triple Attack.
	sets.WS.WSD = set_combine(sets.WS, { goals = sets.WS.goals })

	--WS Sets
	sets.WS["Combo"] = set_combine(sets.WS.WSD, {})
	sets.WS["Shoulder Tackle"] = set_combine(sets.WS.WSD, {})
	sets.WS["One Inch Punch"] = set_combine(sets.WS.WSD, {})
	sets.WS["Backhand Blow"] = set_combine(sets.WS.WSD, {})
	sets.WS["Raging Fists"] = set_combine(sets.WS.WSD, {})
	sets.WS["Spinning Attack"] = set_combine(sets.WS.WSD, {})
	sets.WS["Howling Fist"] = set_combine(sets.WS.WSD, { --~ Acc+340 VIT+171 STR+192 Att+229 TP Bonus+450 TA+18 DA+15 QA+3
		head = "Mpaca's Cap", --~ TP Bonus+200 Acc+40 VIT+26 Att+40 STR+33 TA+3
		body = "Nyame Mail", --~ Acc+40 VIT+42 Att+53 STR+42 DA+5 WSD+9
		hands = "Mpaca's Gloves", --~ Acc+40 VIT+38 Att+40 TA+3 STR+20 DEX+44
		legs = "Mpaca's Hose", --~ Acc+40 STR+49 VIT+32 Att+40 TA+4
		feet = "Mpaca's Boots", --~ Acc+40 VIT+23 Att+40 STR+28 TA+3 DEX+32
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Niqmaddu Ring", --~ QA+3 VIT+10 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})
	sets.WS["Dragon Kick"] = set_combine(sets.WS.WSD, {})
	sets.WS["Asuran Fists"] = set_combine(sets.WS.WSD, {})
	sets.WS["Tornado Kick"] = set_combine(sets.WS.WSD, {})
	sets.WS["Victory Smite"] = set_combine(sets.WS, { --~ Acc+345 STR+179 Crit+35 TA+22 Att+216 TP Bonus+450 DEX+163 DA+7
		head = "Mpaca's Cap", --~ STR+33 Acc+40 TP Bonus+200 Crit+4 TA+3 Att+40
		body = "Mpaca's Doublet", --~ STR+39 Acc+40 Crit+7 TA+4 Att+40 DEX+37
		hands = "Mpaca's Gloves", --~ Acc+40 STR+20 Crit+5 TA+3 Att+40 DEX+44
		legs = "Mpaca's Hose", --~ STR+49 Acc+40 Crit+6 TA+4 Att+40
		feet = "Mpaca's Boots", --~ STR+28 Acc+40 Crit+3 TA+3 Att+40 DEX+32
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})
	sets.WS["Shijin Spiral"] = set_combine(sets.WS, { --~ Acc+374 DEX+182 Att+149 TA+12 STR+167 DA+13 PDL+10 QA+3
		head = "Nyame Helm", --~ Acc+47 DEX+25 Att+53 WSD+7 DA+3 STR+26
		body = "Malignance Tabard", --~ DEX+49 Acc+50 PDL+6 STR+19 DT-9
		hands = "Malignance Gloves", --~ DEX+56 Acc+50 PDL+4 STR+25 DT-5
		legs = "Mpaca's Hose", --~ Acc+40 Att+40 TA+4 STR+49
		feet = "Mpaca's Boots", --~ DEX+32 Acc+40 Att+40 TA+3 STR+28
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ DEX+10 Acc+11
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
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
	equipSet = {}
	if spell.name:contains('Maneuver') then
		equipSet = sets.JA.Maneuver
	elseif spell.type == 'WeaponSkill' then
		if state.OffenseMode.value == "MEVA" then
			equipSet = { neck="Warder's Charm +1", }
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
function buff_change_custom(name,gain)
	equipSet = {}

	return choose_gear()
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return choose_gear()
end

--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}

	return choose_gear()
end

-- Called when the pet dies or is summoned
function pet_change_custom(pet,gain)
	equipSet = {}

	return equipSet
end

-- Called during a pet midcast
function pet_midcast_custom(spell)
	equipSet = {}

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
