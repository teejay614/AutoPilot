--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "6"
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Set the default offense mode. Options: TP, ACC, DT, CRIT, Mummu
state.OffenseMode:options('TP', 'ACC', 'DT', 'CRIT', 'Mummu')

--Set default mode (TP,ACC,DT,PDL)
state.OffenseMode:set('DT')

--Weapons options
state.WeaponMode:options('Naegling', 'Evisceration', 'Voluspa', 'Empy', 'Fishing')
state.WeaponMode:set('Evisceration')

-- Initialize Player
jobsetup(LockStylePallet, MacroBook, MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Aeneas), so 'Aeneas' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Aeneas'] = {
		main = { name = "Aeneas", augments = { 'Path: A' } },
		sub = "Gleti's Knife",
	}

	sets.Weapons['Naegling'] = {
		main = "Naegling",
		sub = "Gleti's Knife",
		goals = { sub = "Crepuscular Knife" },
	}

	sets.Weapons['Evisceration'] = {
		main = "Tauret",
		sub = "Gleti's Knife",
		goals = { sub = { name = "Aeneas", augments = { 'Path: A' } } },
	}

	sets.Weapons['Voluspa'] = {
		main = "Voluspa knife",
		sub = "Gleti's Knife",
	}

	sets.Weapons['Empy'] = {
		main = "Kartika",
		sub = "Gleti's Knife",
	}

	sets.Weapons.Shield = {}
	sets.Weapons.Sleep = { sub = "Mpu Gandring" }

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = { --~ DT-51 M.Eva+748 DEF+780 MDB+35 Regen+9 HP+829 Eva+595 Refresh+1
		ammo = "Falcon Eye", --~ HP+10
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Nyame Mail", priority = 7 }, --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = { name = "Nyame Gauntlets", priority = 2 }, --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 HP+110
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.Resting = set_combine(sets.Idle, {})
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+748 DT-51 MDB+35 DEF+780 Regen+9 HP+829 Eva+595 Refresh+1
		goals = { waist = "Carrier's Sash" },
		ammo = "Falcon Eye", --~ HP+10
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

	sets.Idle.Fishing = { range = "Lu Shang's F. Rod" }
	sets.Weapons.Fishing = sets.Idle.Fishing

	sets.Movement = {
		feet = "Fajin Boots",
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

	sets.OffenseMode = {}

	--Base TP set to build off
	sets.OffenseMode.TP = { --~ Acc+304 Haste+44 STP+65 DA+20 TA+7 DT-50 STR+140 DEX+178
		goals = { head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = { name = "Adhemar Jacket +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, neck = { name = "Asn. Gorget +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", right_ear = "Skulk. Earring +1" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Iskur Gorget", --~ STP+8
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode.TP, { --~ Acc+304 Haste+54 DT-50 STP+75 M.Eva+701 DA+20 STR+130 DEX+188
		goals = { body = "Adamantite Armor", neck = { name = "Asn. Gorget +2", augments = { "Path: A" } }, right_ear = "Skulk. Earring +1" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Null Masque", priority = 3 }, --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = { name = "Malignance Tabard", priority = 2 }, --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = { name = "Malignance Gloves", priority = 1 }, --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Iskur Gorget", --~ STP+8 HP+30
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Murky Ring", --~ DT-10 Acc+4
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	sets.OffenseMode.CRIT = { --~ Acc+295 Haste+46 Crit+23 STP+45 DA+17 DEX+188 STR+156 DT-48
		ammo = "Yetshila +1", --~ Crit dmg+6 Crit+2
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 DEX+28 STR+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DEX+49 DT-9 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Mummu Kecks +2", --~ Acc+45 Haste+6 Crit+7 STR+33 DT-5 DEX+11
		feet = "Gleti's Boots", --~ Acc+41 Haste+3 Crit+4 REGAIN+2 DEX+29 STR+28
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Sherida Earring", --~ DA+5 STP+5 DEX+5 STR+5
		left_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	-- The same idea as CRIT, with the Mummu set bonus.
	sets.OffenseMode.Mummu = set_combine(sets.OffenseMode.TP, {
		head = "Mummu Bonnet +2",
		body = "Mummu Jacket +2",
		hands = "Mummu Wrists +2",
		legs = "Mummu Kecks +2",
		feet = "Mummu Gamash. +2",
		left_ring = "Mummu Ring",
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode.TP, { --~ Acc+418 Haste+30 STP+54 DT-50 TA+5 STR+116 DEX+186 DA+7
		goals = { head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = { name = "Adhemar Jacket +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, neck = { name = "Asn. Gorget +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", right_ear = "Skulk. Earring +1" },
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
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--Dual Wield need only 6 if not getting haste samba
	sets.DualWield = {
		--waist="Reiki Yotai",
		--left_ear="Eabani Earring",
	}

	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		feet = "Skulk. Poulaines +3",
		waist = "Chaac Belt",
		head = "White Rarab Cap +1",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+10 DT-49 HP+625 Haste+31 HP%+10
		goals = { ammo = "Sapience Orb", head = { name = "Herculean Helm", augments = { "\"Mag.Atk.Bns.\"+21", "\"Fast Cast\"+6" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, feet = { name = "Herculean Boots", augments = { "\"Fast Cast\"+6" } }, neck = "Voltsurge Torque", left_ear = "Etiolation Earring", right_ear = "Tuisto Earring", left_ring = "Prolix Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 5 }, --~ DT-10 Haste+10 HP+100
		body = { name = "Taeon Tabard", priority = 2 }, --~ FC+4 HP+59 Haste+4
		hands = { name = "Nyame Gauntlets", priority = 4 }, --~ DT-7 HP+91 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ DT-7 HP+68 Haste+3
		neck = { name = "Null Loop", priority = 1 }, --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = { name = "Alabaster Earring", priority = 6 }, --~ DT-5 HP+100 Haste+5
		left_ring = "Naji's Loop", --~ FC+1
		right_ring = { name = "Moonlight Ring", priority = 7 }, --~ DT-5 HP+110
		back = "Solemnity Cape", --~ DT-4
	}  -- 51 -- Need cape for another 10%

	sets.Enmity = {
		ammo = "Sapience Orb",  -- 2
		left_ear = "Cryptic Earring",  -- 4
		right_ear = "Friomisi Earring",  --2
		left_ring = "Petrov Ring",  -- 4
	}

	-- Used for Raises and Cure spells
	sets.Precast.QuickMagic = set_combine(sets.Precast.FastCast, {})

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
	sets.Midcast.Enhancing = {}
	-- High MACC for landing spells
	sets.Midcast.Enfeebling = {}
	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = { waist = "Siegel Sash" }

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	sets.JA = {}

	sets.JA["Perfect Dodge"] = {
		hands = { name = "Plun. Armlets +3", augments = { 'Enhances "Perfect Dodge" effect' } },
	}

	sets.JA["Steal"] = {}
	sets.JA["Flee"] = {}
	sets.JA["Hide"] = {}
	sets.JA["Sneak Attack"] = {}
	sets.JA["Mug"] = {}
	sets.JA["Trick Attack"] = {}
	sets.JA["Accomplice"] = {}
	sets.JA["Feint"] = {}
	sets.JA["Despoil"] = {}
	sets.JA["Collaborator"] = {}
	sets.JA["Conspirator"] = {}
	sets.JA["Bully"] = {}
	sets.JA["Larceny"] = {}

	-- Dancer JA Section

	sets.Flourish = set_combine(sets.Idle.DT, {})

	sets.Jig = set_combine(sets.Idle.DT, {})

	sets.Step = set_combine(sets.OffenseMode.DT, { --~ Acc+426 Haste+26 STP+67 DT-51 DEX+198 STR+89 DA+7 PDL+20
		goals = { body = "Adamantite Armor", neck = { name = "Asn. Gorget +2", augments = { "Path: A" } }, right_ear = "Skulk. Earring +1" },
		ammo = "Falcon Eye", --~ Acc+13 DEX+3
		head = "Malignance Chapeau", --~ Acc+50 Haste+6 STP+8 DEX+40 DT-6 STR+11
		body = { name = "Malignance Tabard", priority = 3 }, --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = { name = "Malignance Gloves", priority = 2 }, --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = { name = "Moonlight Ring", priority = 4 }, --~ Acc+8 STP+5 DT-5 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.Samba = set_combine(sets.Idle.DT, {})

	-------------------------------------------------------------------------------
	-- Waltz Potency gear caps at 50%, while Waltz received potency caps at 30%. --
	-------------------------------------------------------------------------------
	sets.Waltz = set_combine(sets.OffenseMode.DT, { --~ CHR+160 VIT+202 Waltz+10 DT-52 HP+674 PDT-9 MDT-2
		goals = { ammo = "Yamarang", hands = "Slither Gloves +1", legs = "Dashing Subligar", left_ear = "Tuisto Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = "Null Masque", --~ CHR+28 VIT+50 DT-10 HP+100
		body = "Gleti's Cuirass", --~ Waltz+10 CHR+26 VIT+39 HP+91 PDT-9
		hands = "Nyame Gauntlets", --~ CHR+24 VIT+44 DT-7 HP+91
		legs = "Nyame Flanchard", --~ CHR+24 VIT+30 DT-8 HP+114
		feet = "Nyame Sollerets", --~ CHR+38 VIT+24 DT-7 HP+68
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Odnowa Earring +1", --~ DT-3 VIT+3 MDT-2
		left_ring = "Moonlight Ring", --~ DT-5 HP+110
		right_ring = "Metamor. Ring +1", --~ CHR+6
		back = "Solemnity Cape", --~ DT-4
	})  -- 30% Potency

	--Custome sets for each jobsetup
	sets.Custom = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ DEX+151 WSD+30 Acc+335 STR+180 Att+264 TP Bonus+250 DA+20 TA+7
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ring = "Regal Ring" },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Nyame Helm", --~ WSD+7 DEX+25 Acc+47 Att+53 STR+26 DA+3
		body = "Olorun Harness", --~ WSD+10 DEX+38 STR+42 Acc+45 Att+35 DT-7
		hands = "Nyame Gauntlets", --~ DEX+42 WSD+3 Acc+40 Att+41 STR+17 DA+2
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ DEX+26 WSD+3 Acc+43 Att+39 STR+23 DT-7
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Domin. Earring +1", --~ DEX+10 Acc+11
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}

	sets.WS.MAB = set_combine(sets.WS, { --~ MAB+177 M.Acc+284 WSD+27 TP Bonus+250 INT+167 STR+158 DEX+120
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, waist = "Orpheus's Sash", left_ear = "Friomisi Earring", left_ring = "Karieyh Ring +1", right_ring = "Epaminondas's Ring" },
		ammo = "Seeth. Bomblet +1", --~ MAB+7
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 INT+28 STR+26 DEX+25
		body = "Nyame Mail", --~ MAB+30 WSD+9 M.Acc+40 INT+42 STR+42 DEX+24
		hands = "Nyame Gauntlets", --~ MAB+30 M.Acc+40 WSD+3 INT+28 DEX+42 STR+17
		legs = "Nyame Flanchard", --~ MAB+30 M.Acc+40 WSD+3 INT+44 STR+47
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 WSD+3 INT+25 DEX+26 STR+23
		neck = "Sanctity Necklace", --~ MAB+10 M.Acc+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Moonshade Earring", --~ TP Bonus+250
		right_ear = "Hermetic Earring", --~ MAB+3 M.Acc+7
		left_ring = "Beithir Ring", --~ WSD+2 DEX+3 STR+3
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	})

	--WS Sets
	sets.WS["Wasp Sting"] = {}
	sets.WS["Viper Bite"] = {}
	sets.WS["Shadowstich"] = {}
	sets.WS["Gust Slash"] = {}
	sets.WS["Cyclone"] = {}
	sets.WS["Energy Steal"] = {}
	sets.WS["Energy Drain"] = {}
	sets.WS["Dancing Edge"] = {}
	sets.WS["Shark Bite"] = {}
	sets.WS["Evisceration"] = {}
	sets.WS["Aeolian Edge"] = set_combine(sets.WS.MAB, { --~ MAB+177 WSD+27 M.Acc+264 INT+177 TP Bonus+250 DEX+130
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, feet = "Skulk. Poulaines +3", waist = "Orpheus's Sash", left_ear = "Friomisi Earring", left_ring = "Karieyh Ring +1", right_ring = "Epaminondas's Ring" },
		ammo = "Seeth. Bomblet +1", --~ MAB+7
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 INT+28 DEX+25
		body = "Nyame Mail", --~ MAB+30 WSD+9 INT+42 M.Acc+40 DEX+24
		hands = "Nyame Gauntlets", --~ MAB+30 DEX+42 M.Acc+40 INT+28 WSD+3
		legs = "Nyame Flanchard", --~ MAB+30 INT+44 M.Acc+40 WSD+3
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 DEX+26 INT+25 WSD+3
		neck = "Sibyl Scarf", --~ MAB+10 INT+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Moonshade Earring", --~ TP Bonus+250
		right_ear = "Hermetic Earring", --~ MAB+3 M.Acc+7
		left_ring = "Beithir Ring", --~ WSD+2 DEX+3
		right_ring = "Lehko's Ring", --~ DEX+10
		back = "Null Shawl", --~ M.Acc+50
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

--Function is called when a self command is issued
function self_command_custom(command)
	if state.WeaponMode.value == 'Fishing' then
		disable('ammo')
	else
		enable('ammo')
	end
end

function check_buff_JA()
	buff = 'None'
	--local ja_recasts = windower.ffxi.get_ability_recasts()
	return buff
end

function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

-- This function is called when the job file is unloaded
function user_file_unload()
	-- Unlock ammo so it isn't stuck after changing jobs while fishing
	enable('ammo')
end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
