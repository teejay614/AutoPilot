--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "4"
MacroBook = "10"
MacroSet = "1"

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP', 'ACC', 'DT', 'SB', 'PDL') -- ACC effects WS and TP modes

--Set default mode (TP,ACC,DT,PDL) etc
state.OffenseMode:set('DT')

--Weapons specific to Samurai
state.WeaponMode:options('Dojikiri', 'Shining One')
state.WeaponMode:set('Dojikiri')

jobsetup(LockStylePallet, MacroBook, MacroSet)

function get_sets()
	-- ============================================================================
	-- AMMO AND INSTRUMENTS
	-- ============================================================================

	--Default arrow to use
	Ammo.RA = "Yoichi's Arrow"

	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup

	sets.Weapons['Dojikiri'] = {
		main = { name = "Dojikiri Yasutsuna", augments = { 'Path: A' } },
		sub = "Utu Grip",
	}

	-- Wishlist: not in your gear yet (Masamune), so 'Masamune' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Masamune'] = {
		main = { name = "Masamune", augments = { 'Path: A' } },
		sub = "Utu Grip",
	}

	-- Wishlist: not in your gear yet (Yoichinoyumi), so 'Yoichinoyumi' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Yoichinoyumi'] = {
		main = { name = "Dojikiri Yasutsuna", augments = { 'Path: A' } },
		sub = "Utu Grip",
		range = "Yoichinoyumi",
		ammo = "Yoichi's Arrow",
	}

	-- Wishlist: not in your gear yet (Soboro Sukehiro), so 'Soboro' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Soboro'] = {
		main = "Soboro Sukehiro",
		sub = "Utu Grip",
	}

	sets.Weapons['Shining One'] = {
		main = "Shining One",
		sub = "Utu Grip",
	}

	sets.Weapons.Shield = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT, Refresh and Regen gear
	sets.Idle = { --~ DT-59 M.Eva+739 Refresh+1 Regain+4 DEF+780 MDB+35 Regen+6 HP+654 Eva+581
		goals = { body = "Adamantite Armor", left_ear = "Sanare Earring", right_ring = "Shadow Ring" },
		ammo = "Staunch Tathlum +1",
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

	-- 'TP','PDL','ACC','DT','PDT','MEVA'
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ DT-56 M.Eva+739 Refresh+1 Regain+2 DEF+790 MDB+35 Regen+9 HP+689 Eva+586
		goals = { body = "Adamantite Armor", waist = "Carrier's Sash", left_ear = "Sanare Earring", right_ring = "Shadow Ring" },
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
		feet = "Danzo Sune-Ate",
		left_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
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
		head = "Ken. Jinpachi +1",  -- 8
		body = "Dagon Breast.",  -- SB II 10
		hands = "Ken. Tekko +1",  -- 8
		legs = "Mpaca's Hose",  -- SB II 5
		feet = "Ken. Sune-Ate +1",  -- 8
		--neck="Bathy Choker +1", -- 11 Not needed if using Pukatrice Eggs
		waist = "Sarissapho. Belt",  -- 5
		right_ear = { name = "Schere Earring", augments = { 'Path: A' } },  -- 3
		left_ring = "Niqmaddu Ring",  -- SB II 5
		left_ring = "Chirich Ring +1",  -- 10
	}

	sets.OffenseMode = { --~ Acc+327 Haste+42 STP+32 DA+21 STR+187 TA+7 DT-51 Att+183
		goals = { head = "Kasuga Kabuto +2", body = "Kasuga Domaru +3", legs = "Kasuga Haidate +2", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, waist = "Ioskeha Belt +1", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ring = "Chirich Ring +1" },
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Flam. Zucchetto +2", --~ Acc+44 Haste+4 TA+5 STP+6 STR+36 DEX+32
		body = "Nyame Mail", --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Kasuga Earring +2", --~ Acc+16 STP+9 STR+7 DEX+7
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--Base TP set to build off
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+298 Haste+43 DT-51 M.Eva+701 STP+37 DA+26 STR+179 HP+509
		goals = { head = "Kasuga Kabuto +2", body = "Kasuga Domaru +3", legs = "Kasuga Haidate +2", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, waist = "Ioskeha Belt +1", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Nyame Mail", --~ Acc+40 DT-9 Haste+3 M.Eva+139 DA+5 STR+42
		hands = "Nyame Gauntlets", --~ Acc+40 DT-7 Haste+3 M.Eva+112 DEX+42 HP+91
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 DT-8 M.Eva+150 STR+47 HP+114
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Vim Torque +1", --~ Acc+15 STP+10
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Kasuga Earring +2", --~ Acc+16 STP+9 STR+7 DEX+7
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+381 Haste+34 STP+34 STR+158 DT-51 DA+11 DEX+149 REGAIN+2
		goals = { head = "Kasuga Kabuto +2", body = "Kasuga Domaru +3", legs = "Kasuga Haidate +2", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, waist = "Ioskeha Belt +1", left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Wakido Domaru +2", --~ Acc+47 Haste+3 STP+8 STR+36 DEX+26 DT-4
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Kasuga Earring +2", --~ Acc+16 STP+9 STR+7 DEX+7
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	-- 75 total cap - Max 50 in each category
	sets.OffenseMode.SB = set_combine(sets.OffenseMode, sets.Subtle_Blow, { --~ Acc+293 Haste+27 SB+21 DA+18 STP+19 STR+174 DT-51 SB II+5
		goals = { head = "Ken. Jinpachi +1", body = "Dagon Breast.", hands = "Ken. Tekko +1", feet = "Ken. Sune-Ate +1", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, left_ear = { name = "Schere Earring", augments = { "Path: A" } }, right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Nyame Mail", --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = "Digni. Earring", --~ Acc+10 SB+5 STP+3
		right_ear = "Kasuga Earring +2", --~ Acc+16 STP+9 STR+7 DEX+7
		left_ring = "Niqmaddu Ring", --~ SB II+5 QA+3 STR+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.Seigan = {
		head = "Kasuga Kabuto +2",
		body = "Kasuga Domaru +3",
	}

	sets.ThirdEye = {
		--legs={ name="Sakonji Haidate +3", augments={'Enhances "Shikikoyo" effect',}},
	}

	-- Used to Tag TH on a mob (TH4 is max in gear non-THF)
	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		body = "Volte Jupon",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- 70 snapshot is Cap
	-- Rapid shot is like quick magic
	-- Snapshot is like Fast Cast

	-- True Shot Ranges (Increases RA and WS)
	-- Distances listed below are effected by Monster Size
	-- Gun ~6.5 yalms
	-- Short Bow ~8.6 yalms
	-- Crossbow ~10.7 yalms
	-- Long Bow ~ 11.8 yalms

	-- Flurry is 15% Snapshot
	-- Flurry II 30% Snapshot

	-- Snapshot / Rapidshot
	sets.Precast.RA = set_combine(sets.Precast, { --~ Snapshot+3 DT-52 Rapid Shot+5
		goals = { head = { name = "Acro Helm", augments = { "\"Rapid Shot\"+5", "\"Snapshot\"+5" } }, body = { name = "Acro Surcoat", augments = { "\"Rapid Shot\"+5", "\"Snapshot\"+5" } }, hands = { name = "Acro Gauntlets", augments = { "\"Rapid Shot\"+5", "\"Snapshot\"+5" } }, feet = { name = "Acro Leggings", augments = { "\"Rapid Shot\"+5", "\"Snapshot\"+5" } }, legs = { name = "Acro Breeches", augments = { "\"Rapid Shot\"+5", "\"Snapshot\"+5" } }, left_ear = "Tuisto Earring", back = { name = "Smertrios's Mantle", augments = { "HP+60", "Rng.Acc.+20 Rng.Atk.+20", "\"Snapshot\"+10", "Damage taken-5%" } } },
		ammo = Ammo.RA,
		right_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		right_ear = "Odnowa Earring +1",
		back = "Solemnity Cape",
		head = "Null Masque", --~ DT-10
		body = "Ruwa Breastplate", --~ DT-9
		hands = "Nyame Gauntlets", --~ DT-7
		legs = "Nyame Flanchard", --~ DT-8
		feet = "Nyame Sollerets", --~ DT-7
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Yemaya Belt", --~ Rapid Shot+5
		left_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Crepuscular Ring", --~ Snapshot+3
	})

	-- Only the bullet needs to be set for ACC sets (so that it will match the sets.Midcast.RA.ACC)
	sets.Precast.RA.ACC = set_combine(sets.Precast.RA, { ammo = Ammo.ACC })

	-- Flurry - 55 Snapshot Needed
	sets.Precast.RA.Flurry = set_combine(sets.Precast.RA, {})

	-- Flurry II - 40 Snapshot Needed
	sets.Precast.RA.Flurry_II = set_combine(sets.Precast.RA.Flurry, {})

	-- Used for Magic Spells (Fast Cast)
	sets.Precast.FastCast = set_combine(sets.Idle.DT, { --~ FC+6 DT-51 HP+636 Haste+31 HP%+10
		goals = { body = "Adamantite Armor", hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, neck = "Voltsurge Torque", waist = "Tempus Fugit", left_ear = "Etiolation Earring", left_ring = "Prolix Ring", right_ring = "Shadow Ring" },
		ammo = "Sapience Orb",
		head = "Null Masque", --~ DT-10 Haste+10 HP+100
		body = "Reiki Osode", --~ HP+180 Haste+4
		hands = "Nyame Gauntlets", --~ DT-7 HP+91 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = "Nyame Sollerets", --~ DT-7 HP+68 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 Haste+5
		left_ring = "Naji's Loop", --~ FC+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4
	})

	sets.Precast.Enmity = set_combine(sets.Idle.DT, {
		ammo = "Sapience Orb",  -- 2
		neck = "Warder's Charm +1",  -- 1-8
		waist = "Kasiri Belt",  -- 3
		left_ear = "Cryptic Earring",  -- 4
		right_ear = "Friomisi Earring",  --2
		left_ring = "Petrov Ring",  -- 4
		right_ring = "Eihwaz Ring",  -- 5
	})

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle.DT, { goals = sets.Idle.DT.goals })

	-- Ranged Attack Gear (Normal Midshot)
	sets.Midcast.RA = set_combine(sets.Midcast, { --~ R.Acc+361 AGI+148 R.Att+233 STP+26 Crit+10 DT-53
		goals = { head = { name = "Sakonji Kabuto +3", augments = { "Enhances \"Ikishoten\" effect" } }, body = "Kasuga Domaru +3", hands = "Volte Mittens", legs = "Wakido Haidate +3", feet = "Volte Spats", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, left_ear = "Telos Earring", back = { name = "Smertrios's Mantle", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "Rng.Acc.+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = Ammo.RA,
		head = "Nyame Helm", --~ R.Acc+47 AGI+23 R.Att+53 DT-7
		body = "Nyame Mail", --~ R.Acc+40 AGI+33 R.Att+53 DT-9
		hands = "Nyame Gauntlets", --~ R.Acc+40 R.Att+41 AGI+12 DT-7
		legs = "Nyame Flanchard", --~ R.Acc+40 AGI+34 R.Att+39 DT-8
		feet = "Nyame Sollerets", --~ R.Acc+43 AGI+46 R.Att+39 DT-7
		neck = "Null Loop", --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Enervating Earring", --~ R.Acc+7 STP+4 R.Att+7
		right_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ STP+10 Crit+10
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	-- Ranged Attack Gear (High Accuracy Midshot)
	sets.Midcast.RA.ACC = set_combine(sets.Midcast.RA, { --~ R.Acc+371 AGI+148 R.Att+233 STP+22 DT-53
		goals = { head = { name = "Sakonji Kabuto +3", augments = { "Enhances \"Ikishoten\" effect" } }, body = "Kasuga Domaru +3", hands = "Volte Mittens", legs = "Wakido Haidate +3", feet = "Volte Spats", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, left_ear = "Telos Earring", back = { name = "Smertrios's Mantle", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "Rng.Acc.+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = Ammo.ACC,
		head = "Nyame Helm", --~ R.Acc+47 AGI+23 R.Att+53 DT-7
		body = "Nyame Mail", --~ R.Acc+40 AGI+33 R.Att+53 DT-9
		hands = "Nyame Gauntlets", --~ R.Acc+40 AGI+12 R.Att+41 DT-7
		legs = "Nyame Flanchard", --~ R.Acc+40 AGI+34 R.Att+39 DT-8
		feet = "Nyame Sollerets", --~ R.Acc+43 AGI+46 R.Att+39 DT-7
		neck = "Null Loop", --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		right_ear = "Enervating Earring", --~ R.Acc+7 STP+4 R.Att+7
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ R.Acc+10 STP+6
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	-- Ranged Attack Gear (Physical Damage Limit)
	sets.Midcast.RA.PDL = set_combine(sets.Midcast.RA, {})

	-- Ranged Attack Gear (Critical Build)
	sets.Midcast.RA.CRIT = set_combine(sets.Midcast.RA, {})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	--Job Abilities
	sets.JA = {}
	sets.JA["Meikyo Shisui"] = {}
	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Precast.Enmity
	sets.JA["Third Eye"] = {}

	sets.JA["Meditate"] = {
		head = "Wakido Kabuto +3",
		hands = { name = "Sakonji Kote +3", augments = { 'Enhances "Blade Bash" effect' } },
		back = { name = "Smertrios's Mantle", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'Accuracy+10', '"Store TP"+10', 'Damage taken-5%' } },
	}

	sets.JA["Warding Circle"] = { head = "Wakido Kabuto +3" }
	sets.JA["Shikikoyo"] = {}
	sets.JA["Hasso"] = {}
	sets.JA["Seigan"] = {}
	sets.JA["Sengikori"] = {}
	sets.JA["Hamanoha"] = {}
	sets.JA["Hagakure"] = {}
	sets.JA["Konzen-ittai"] = {}
	sets.JA["Yaegasumi"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default Weapon Skill set base
	sets.WS = {
		ammo = "Knobkierrie",
		head = "Mpaca's Cap",
		body = "Nyame Mail",
		hands = "Kasuga Kote +2",
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "Sam. Nodowa +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ear = "Thrud Earring",
		left_ring = "Epaminondas's Ring",
		right_ring = "Niqmaddu Ring",
		back = { name = "Smertrios's Mantle", augments = { 'STR+20', 'Accuracy+20 Attack+20', 'STR+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+402 DEX+146 WSD+25 STR+164 Att+171
		goals = { hands = "Kasuga Kote +2", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring", back = { name = "Smertrios's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Ruwa Breastplate", --~ Acc+45 DEX+26 WSD+10 STR+43 Att+35
		hands = "Wakido Kote +2", --~ Acc+38 DEX+35 STR+19
		legs = "Wakido Haidate +2", --~ Acc+39 WSD+5 STR+39 Att+30
		feet = "Wakido Sune. +2", --~ Acc+46 DEX+23 STR+20 Att+28
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Kasuga Earring +2", --~ Acc+16 DEX+7 WSD+3 STR+7
		left_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		right_ring = "Niqmaddu Ring", --~ DEX+10 STR+10
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.SB = sets.Subtle_Blow

	sets.WS.MAB = set_combine(sets.WS, {
		neck = "Fotia Gorget",
		waist = "Orpheus's Sash",
		waist = "Orpheus's Sash",
		left_ear = "Friomisi Earring",
		left_ear = "Friomisi Earring",
		-- back={ name="Smertrios's Mantle", augments={'STR+20','Mag. Acc+20 Mag. Dmg.+20','Mag. Acc.+10','"Mag.Atk.Bns."+10','Damage taken-5%',}},
	})

	sets.WS.CRIT = set_combine(sets.WS, { --~ Acc+320 Crit+35 STR+201 DEX+170 TA+19 Att+210 TP Bonus+450 DA+12
		goals = { hands = "Kasuga Kote +2", neck = { name = "Sam. Nodowa +2", augments = { "Path: A" } }, right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring", back = { name = "Smertrios's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Mpaca's Cap", --~ Acc+40 TP Bonus+200 STR+33 DEX+30 Crit+4 TA+3
		body = "Mpaca's Doublet", --~ Acc+40 Crit+7 STR+39 DEX+37 TA+4 Att+40
		hands = "Mpaca's Gloves", --~ Acc+40 DEX+44 Crit+5 TA+3 Att+40 STR+20
		legs = "Mpaca's Hose", --~ Acc+40 STR+49 Crit+6 TA+4 Att+40
		feet = "Mpaca's Boots", --~ Acc+40 DEX+32 STR+28 Crit+3 TA+3 Att+40
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Kasuga Earring +2", --~ Acc+16 WSD+3 DEX+7 STR+7
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	--WS Sets
	sets.WS["Tachi: Enpi"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Hobaku"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Jinpu"] = set_combine(sets.WS.MAB, {})
	sets.WS["Tachi: Goten"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Kagero"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Koki"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Yukikaze"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Gekko"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Kasha"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Rana"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Ageha"] = set_combine(sets.WS, {})
	sets.WS["Tachi: Fudo"] = set_combine(sets.WS, {})

	sets.WS["Tachi: Shoha"] = set_combine(sets.WS, {
		legs = "Mpaca's Hose",
		feet = "Kas. Sune-Ate +2",
		left_ring = "Sroda Ring",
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
	equipSet = choose_Seigan()
	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name, gain)
	equipSet = {}
	equipSet = choose_Seigan()
	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}
	equipSet = choose_Seigan()
	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new, old)
	equipSet = {}
	equipSet = choose_Seigan()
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

--Function used to automate Job Ability use
function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()
	if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 then
		buff = "Hasso"
	end
	if player.sub_job == 'WAR' and player.sub_job_level == 49 then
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

--Function used to automate Spell use
function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

--Custom Function
function choose_Seigan()
	equipSet = {}
	if player.status == "Engaged" then
		if buffactive.Seigan then
			--Equip the Seigan custom set when active
			equipSet = sets.Seigan
			if buffactive["Third Eye"] then
				--Equip the Third Eye custom set when active
				equipSet = set_combine(equipSet, sets.ThirdEye)
			end
		end
	end
	return equipSet
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
