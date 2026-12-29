
--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "15"
MacroBook = "2"
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Set to true to run organizer on job changes
Organizer = true

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assign equipsets for them
state.OffenseMode:options('DT','TP','PDL','ACC','SB') -- ACC effects WS and TP modes
state.OffenseMode:set('DT')

--Weapon Modes
state.WeaponMode:options('Scythe','Great Sword','Sword','Club','Axe')
state.WeaponMode:set('Scythe')

-- Initialize Player
jobsetup(LockStylePallet,MacroBook,MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	sets.Weapons = {}

	sets.Weapons['Scythe'] = {
		main = "Drepanum",
		sub = "Utu Grip",
		goals = { main = "Anguta" },
	}

	sets.Weapons['Great Sword'] = {
		main = "Agwu's Claymore",
		sub = "Utu Grip",
	}

	sets.Weapons['Sword'] = {
		main = "Naegling",
		sub = { name = "Ternion Dagger +1", augments = { 'Path: A' } },
	}

	sets.Weapons['Club'] = {
		main = { name = "Loxotic Mace +1", augments = { 'Path: A' } },
		sub = "Blurred Shield +1",
	}

	sets.Weapons['Axe'] = {
		main = "Dolichenus",
		sub = { name = "Ternion Dagger +1", augments = { 'Path: A' } },
	}

	sets.Weapons.Shield = { sub = "Blurred Shield +1" }

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	sets.Idle = { --~ PDT-58 MDT-50 M.Eva+739 Refresh+1 Regain+4 DEF+787 MDB+43 Regen+6 HP+664 Eva+470
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		left_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Sakpata's Plate", --~ DT-10 M.Eva+139 MDB+10 DEF+194 HP+136 Eva+74
		hands = "Sakpata's Gauntlets", --~ DT-8 M.Eva+112 DEF+146 MDB+6 HP+91 Eva+52
		legs = "Sakpata's Cuisses", --~ DT-9 M.Eva+150 MDB+9 DEF+174 HP+114 Eva+58
		feet = "Sakpata's Leggings", --~ DT-6 M.Eva+150 MDB+7 DEF+125 Eva+91 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		right_ring = "Moonlight Ring", --~ DT-5 HP+110
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+748 DT-51 MDB+43 DEF+797 Regen+9 HP+709 Eva+484 Refresh+1
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Sakpata's Plate", --~ M.Eva+139 DT-10 MDB+10 DEF+194 HP+136 Eva+74
		hands = "Sakpata's Gauntlets", --~ M.Eva+112 DT-8 MDB+6 DEF+146 HP+91 Eva+52
		legs = "Sakpata's Cuisses", --~ M.Eva+150 DT-9 MDB+9 DEF+174 HP+114 Eva+58
		feet = "Sakpata's Leggings", --~ M.Eva+150 DT-6 MDB+7 DEF+125 Eva+91 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	sets.Movement = { legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } } }

	-- Set to be used if you get
	sets.Cursna_Received = {
		neck = "Nicander's Necklace",
		waist = "Gishdubar Sash",
		left_ring = { name = "Eshmun's Ring", bag = "wardrobe1", priority = 2 },
		right_ring = { name = "Eshmun's Ring", bag = "wardrobe2", priority = 1 },
	}

	-- Max HP for Dread Spikes
	sets.Max_HP = {
		ammo = "Staunch Tathlum +1",
		head = "Ratri Sallet +1",
		body = "Ratri Plate +1",
		hands = "Rat. Gadlings +1",
		legs = "Ratri Cuisses +1",
		feet = "Rat. Sollerets +1",
		neck = { name = "Unmoving Collar +1", augments = { 'Path: A' } },
		waist = "Plat. Mog. Belt",
		left_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		right_ear = "Tuisto Earring",
		left_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		right_ring = "Moonlight Ring",
		back = { name = "Ankou's Mantle", augments = { 'HP+60', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10', 'Damage taken-5%' } },
	}

	-- ============================================================================
	-- TP (ENGAGED)
	-- ============================================================================

	-- This caps with Auspice from WHM
	sets.Subtle_Blow = {
		body = "Dagon Breast.",
		hands = "Sakpata's Gauntlets",
		feet = "Sakpata's Leggings",
		right_ring = "Niqmaddu Ring",
	}

	sets.OffenseMode = { --~ Acc+321 Haste+29 DA+46 STP+42 STR+201 DT-50 QA+3 Att+257
		goals = { feet = "Flam. Gambieras +2", left_ear = "Telos Earring", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Hjarrandi Helm", --~ Acc+41 DA+6 STP+7 STR+32 DT-10 Att+45
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 Att+53
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 DA+6 STR+24 DT-8 PDL+6
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = "Sakpata's Leggings", --~ Acc+43 Haste+2 DA+4 STR+29 Att+46 DT-6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--Base TP set to build off
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	sets.OffenseMode.DT = set_combine(sets.OffenseMode, {
		head = "Hjarrandi Helm",
		body = "Hjarrandi Breast.",
		feet = { name = "Sakpata's Leggings", augments = { 'Path: A' } },
		neck = "Null Loop",
		left_ring = "Lehko's Ring",
	})

	--Same TP set but WSD can be altered also
	sets.OffenseMode.PDL = set_combine(sets.OffenseMode, { --~ Acc+321 Haste+29 DA+46 STP+42 STR+201 DT-50 PDL+17 QA+3
		goals = { feet = "Flam. Gambieras +2", left_ear = "Telos Earring", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 STR+4
		head = "Hjarrandi Helm", --~ Acc+41 DA+6 STP+7 DT-10 STR+32 DEX+21
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 DT-12 STR+38 DEX+24
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 DA+6 PDL+6 DT-8 STR+24
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 PDL+7 STR+49 DT-9
		feet = "Sakpata's Leggings", --~ Acc+43 Haste+2 DA+4 PDL+4 STR+29 DT-6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+388 Haste+31 STP+33 DA+21 STR+172 DT-51 QA+3 Crit+23
		goals = { feet = "Flam. Gambieras +2", left_ear = "Telos Earring", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Seeth. Bomblet +1", --~ Acc+13 Att+13
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 DEX+24
		hands = "Sakpata's Gauntlets", --~ Acc+42 Haste+4 DA+6 STR+24 DT-8 PDL+6
		legs = "Sakpata's Cuisses", --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, { --~ Acc+321 Haste+29 DT-50 DA+46 STP+42 M.Eva+584 STR+201 HP+665
		goals = { feet = "Flam. Gambieras +2", left_ear = "Telos Earring", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Hjarrandi Helm", --~ Acc+41 DT-10 DA+6 STP+7 STR+32 M.Eva+53
		body = "Hjarrandi Breast.", --~ Acc+47 DT-12 STP+10 HP+228 Crit+13 M.Eva+69
		hands = "Sakpata's Gauntlets", --~ Acc+42 DT-8 Haste+4 DA+6 M.Eva+112 STR+24
		legs = "Sakpata's Cuisses", --~ Acc+42 DT-9 Haste+4 M.Eva+150 DA+7 STR+49
		feet = "Sakpata's Leggings", --~ Acc+43 DT-6 Haste+2 M.Eva+150 DA+4 STR+29
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, { --~ Acc+325 M.Eva+724 Haste+35 DT-50 DA+53 MDB+39 STP+30 STR+196
		goals = { feet = "Flam. Gambieras +2", left_ear = "Telos Earring", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Sakpata's Helm", --~ Acc+42 M.Eva+123 Haste+4 DT-7 DA+5 MDB+7
		body = "Sakpata's Plate", --~ Acc+42 M.Eva+139 DT-10 Haste+2 DA+8 MDB+10
		hands = "Sakpata's Gauntlets", --~ Acc+42 M.Eva+112 Haste+4 DT-8 DA+6 MDB+6
		legs = "Sakpata's Cuisses", --~ Acc+42 M.Eva+150 Haste+4 DT-9 DA+7 MDB+9
		feet = "Sakpata's Leggings", --~ Acc+43 M.Eva+150 DT-6 Haste+2 MDB+7 DA+4
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.OffenseMode.SB = set_combine(sets.OffenseMode, {
		head = "Hjarrandi Helm",
		body = "Hjarrandi Breast.",
		feet = { name = "Sakpata's Leggings", augments = { 'Path: A' } },
		neck = "Null Loop",
		right_ear = "Tuisto Earring",
		left_ring = "Lehko's Ring",
	})

	sets.DualWield = {}

	-- Used to Tag TH on a mob (TH4 is max in gear non-THF)
	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		legs = "Volte Hose",
		feet = "Volte Boots",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells (Fast Cast)
	sets.Precast.FastCast = { --~ FC+22 DT-49 HP+585 Haste+17
		goals = { ammo = "Sapience Orb", head = { name = "Carmine Mask +1", augments = { "Accuracy+20", "Mag. Acc.+12", "\"Fast Cast\"+4" } }, body = "Sacro Breastplate", hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = { name = "Odyssean Cuisses", augments = { "Mag. Acc.+23", "\"Fast Cast\"+6" } }, feet = { name = "Odyssean Greaves", augments = { "Mag. Acc.+16", "\"Fast Cast\"+6", "CHR+10" } }, neck = "Voltsurge Torque", right_ear = "Etiolation Earring", left_ring = "Weather. Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Sakpata's Helm", --~ FC+8 DT-7 HP+91 Haste+4
		body = "Hjarrandi Breast.", --~ DT-12 HP+228
		hands = "Sakpata's Gauntlets", --~ DT-8 HP+91 Haste+4
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = "Nyame Sollerets", --~ DT-7 HP+68 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Malignance Earring", --~ FC+4
		right_ear = "Loquac. Earring", --~ FC+2
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}

	sets.Enmity = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Midcast.SIRD = set_combine(sets.Midcast, { --~ SIRD-34 DT-69 HP+711 HP%+10
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Staunch Tathlum +1", --~ SIRD-11 DT-3
		head = "Ruwa Armet", --~ SIRD-10 DT-6 HP+65
		body = "Hjarrandi Breast.", --~ DT-12 HP+228
		hands = "Sakpata's Gauntlets", --~ DT-8 HP+91
		legs = "Sakpata's Cuisses", --~ DT-9 HP+114
		feet = "Nyame Sollerets", --~ DT-7 HP+68
		neck = "Loricate Torque +1", --~ SIRD-5 DT-6
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Eabani Earring", --~ HP+45
		left_ring = "Evanescence Ring", --~ SIRD-5
		right_ring = "Murky Ring", --~ SIRD-3 DT-10
	})
	sets.Midcast.Enhancing = set_combine(sets.Midcast, { --~ Enh. skill+21 DT-50 Haste+39 FC+7 Conserve MP+5
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = "Ruwa Breastplate", --~ DT-9 Haste+4
		hands = "Sakpata's Gauntlets", --~ DT-8 Haste+4
		legs = "Limbo Trousers", --~ FC+3 Haste+6
		feet = "Nero Leggings", --~ DT-5 Haste+4
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Cornelia's Belt", --~ Haste+10
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Alabaster Earring", --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Kishar Ring", --~ FC+4
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})

	sets.Midcast.Enfeebling = set_combine(sets.Midcast, { --~ M.Acc+385 MND+195 INT+150 Enf. duration+10 DT-54
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 MND+37 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = "Nero Leggings", --~ M.Acc+50 MND+25 DT-5
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MND+8 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.MACC = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+375 MND+196 INT+175 Enf. duration+10 DT-56
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 MND+37 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 MND+32 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8 MND+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Potency = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+361 MND+196 INT+175 Enf. duration+10 DT-49 PDT-7 MDT-1
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ MND+50 M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ MND+37 M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ MND+40 M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ MND+32 M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ MND+8 M.Acc+10 INT+8
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2
		left_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1
		right_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Duration = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+375 MND+196 INT+175 Enf. duration+10 DT-56
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 MND+37 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MND+8 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Drain = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+337 INT+175 Drain+15 Dark skill+20 DT-51
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 INT+25 DT-7
		neck = "Erra Pendant", --~ Drain+5 Dark skill+10 M.Acc+17
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Aspir = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+337 INT+175 Drain+15 Dark skill+20 DT-51
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 INT+25 DT-7
		neck = "Erra Pendant", --~ Drain+5 Dark skill+10 M.Acc+17
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Dark = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+370 INT+175 Drain+10 Dark skill+10 DT-56
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.MACC = set_combine(sets.Midcast.Enfeebling.MACC, { --~ M.Acc+370 INT+175 Drain+10 Dark skill+10 DT-56
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.Absorb = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+361 INT+175 made for Absorb Drain+10 Dark skill+10 DT-51
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Kishar Ring", --~ made for Absorb M.Acc+5
		right_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.Enhancing = set_combine(sets.Midcast.Enhancing, { --~ HP+870 Dark skill+20 HP%+10 DT-62
		goals = { waist = "Carrier's Sash", right_ear = "Etiolation Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Hjarrandi Helm", --~ HP+114 DT-10
		body = "Hjarrandi Breast.", --~ HP+228 DT-12
		hands = "Sakpata's Gauntlets", --~ HP+91 DT-8
		legs = "Sakpata's Cuisses", --~ HP+114 DT-9
		feet = "Nyame Sollerets", --~ HP+68 DT-7
		neck = "Erra Pendant", --~ Dark skill+10
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Alabaster Earring", --~ HP+100 DT-5
		right_ear = "Eabani Earring", --~ HP+45
		left_ring = "Evanescence Ring", --~ Dark skill+10
		right_ring = "Moonlight Ring", --~ HP+110 DT-5
	})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	--Job Abilities
	sets.JA = {}
	sets.JA["Provoke"] = sets.Precast.Enmity
	sets.JA["Blood Weapon"] = {}
	sets.JA["Souleater"] = {}
	sets.JA["Arcane Circle"] = {}
	sets.JA["Weapon Bash"] = {}
	sets.JA["Nether Void"] = {}
	sets.JA["Arcane Crest"] = {}
	sets.JA["Scarlet Delirium"] = {}
	sets.JA["Soul Enslavement"] = {}
	sets.JA["Consume Mana"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--WS Sets
	sets.WS = { --~ WSD+38 Acc+322 Att+297 STR+190 TP Bonus+250 PDL+14 DA+30 QA+3
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+7 Att+52 Acc+40 STR+17 DA+3 DT-7
		legs = "Sakpata's Cuisses", --~ STR+49 Acc+42 PDL+7 Att+44 DA+7 DT-9
		feet = "Sulev. Leggings +2", --~ WSD+7 Acc+42 Att+46 STR+29 DT-4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Heathen's Earring", --~ PDL+7 Att+15 Acc+7
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+380 DEX+132 WSD+31 STR+172 TP Bonus+250 Att+235
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring" },
		ammo = "Seeth. Bomblet +1", --~ Acc+13 Att+13
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Ruwa Breastplate", --~ Acc+45 DEX+26 WSD+10 STR+43 Att+35
		hands = "Nyame Gauntlets", --~ Acc+40 DEX+42 WSD+3 Att+41 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 WSD+3 STR+47 Att+39
		feet = "Sulev. Leggings +2", --~ Acc+42 DEX+19 WSD+7 STR+29 Att+46
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Niqmaddu Ring", --~ DEX+10 STR+10
		right_ring = "Moonlight Ring", --~ Acc+8 Att+8
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.PDL = set_combine(sets.WS, { --~ PDL+28 WSD+22 Acc+326 STR+198 TP Bonus+250 DA+36 QA+3 DT-43
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring" },
		ammo = "Knobkierrie", --~ WSD+6
		head = "Nyame Helm", --~ WSD+7 Acc+47 STR+26 DA+3 DT-7
		body = "Sakpata's Plate", --~ PDL+8 STR+42 Acc+42 DA+8 DT-10
		hands = "Sakpata's Gauntlets", --~ PDL+6 Acc+42 STR+24 DA+6 DT-8
		legs = "Sakpata's Cuisses", --~ PDL+7 STR+49 Acc+42 DA+7 DT-9
		feet = "Sulev. Leggings +2", --~ WSD+7 Acc+42 STR+29 DT-4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Heathen's Earring", --~ PDL+7 Acc+7
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.WSD = set_combine(sets.WS, { goals = sets.WS.goals })

	sets.WS.CRIT = set_combine(sets.WS, { --~ Acc+332 STR+191 Crit+25 Att+265 DEX+124 DA+32 PDL+24 TP Bonus+250
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring" },
		ammo = "Yetshila +1", --~ Crit dmg+6 Crit+2
		head = "Nyame Helm", --~ Acc+47 Att+53 STR+26 DEX+25 WSD+7 DA+3
		body = "Hjarrandi Breast.", --~ Crit+13 Acc+47 STR+38 Att+53 DEX+24 DT-12
		hands = "Sakpata's Gauntlets", --~ Acc+42 DEX+35 PDL+6 STR+24 Att+44 DA+6
		legs = "Sakpata's Cuisses", --~ Acc+42 STR+49 PDL+7 DA+7 Att+44 DT-9
		feet = "Sakpata's Leggings", --~ Acc+43 STR+29 Att+46 DEX+20 PDL+4 DA+4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Heathen's Earring", --~ PDL+7 Acc+7 Att+15
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.Multi_Hit = set_combine(sets.WS, {})

	sets.WS.SB = sets.Subtle_Blow

	sets.WS['Catastrophe'] = set_combine(sets.WS, {
		neck = { name = "Abyssal Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = "Thrud Earring",
	})

	sets.WS['Origin'] = set_combine(sets.WS, {
		neck = { name = "Abyssal Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		right_ear = "Thrud Earring",
	})

	sets.WS['Entropy'] = set_combine(sets.WS, { --~ Acc+333 INT+141 Att+290 DA+34 TP Bonus+250 PDL+20 STR+188 WSD+25
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = { name = "Schere Earring", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ Att+23 WSD+6
		head = "Nyame Helm", --~ Acc+47 INT+28 Att+53 WSD+7 DA+3 STR+26
		body = "Nyame Mail", --~ INT+42 Acc+40 Att+53 DA+5 WSD+9 STR+42
		hands = "Sakpata's Gauntlets", --~ Acc+42 Att+44 INT+14 DA+6 PDL+6 STR+24
		legs = "Sakpata's Cuisses", --~ INT+32 Acc+42 Att+44 DA+7 PDL+7 STR+49
		feet = "Nyame Sollerets", --~ Acc+43 INT+25 Att+39 STR+23 DEX+26 WSD+3
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 TA+2 Att+10 STR+15
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Heathen's Earring", --~ PDL+7 Att+15 Acc+7
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		right_ring = "Moonlight Ring", --~ Acc+8 Att+8 DT-5
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Quietus'] = set_combine(sets.WS, {
		neck = { name = "Abyssal Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
	})

	sets.WS['Cross Reaper'] = set_combine(sets.WS, { --~ STR+209 WSD+44 MND+153 Acc+263 Att+307 TP Bonus+250 DA+25 DEX+123
		goals = { neck = { name = "Abyssal Beads +2", augments = { "Path: A" } }, left_ring = "Regal Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 STR+26 MND+26 Acc+47 Att+53 DEX+25
		body = "Nyame Mail", --~ STR+42 WSD+9 MND+37 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ MND+40 WSD+7 STR+17 Att+52 Acc+40 DEX+42
		legs = "Nyame Flanchard", --~ STR+47 MND+32 WSD+3 Acc+40 Att+39 DA+2
		feet = "Sulev. Leggings +2", --~ WSD+7 STR+29 MND+18 Acc+42 Att+46 DEX+19
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 STR+10
		left_ring = "Niqmaddu Ring", --~ STR+10 QA+3 DEX+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Insurgency'] = set_combine(sets.WS, {
		neck = { name = "Abyssal Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		right_ear = "Thrud Earring",
		left_ring = "Regal Ring",
	})

	sets.WS['Torcleaver'] = set_combine(sets.WS, { --~ VIT+202 WSD+42 Acc+320 Att+264 TP Bonus+250 STR+202 DA+26 DEX+125
		goals = { neck = { name = "Abyssal Beads +2", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 VIT+24 Acc+47 Att+53 STR+26 DEX+25
		body = "Ruwa Breastplate", --~ VIT+43 WSD+10 Acc+45 Att+35 STR+43 DEX+26
		hands = "Nyame Gauntlets", --~ VIT+49 WSD+7 Att+52 Acc+40 DEX+42 STR+17
		legs = "Sakpata's Cuisses", --~ VIT+34 Acc+42 PDL+7 Att+44 STR+49 DA+7
		feet = "Sulev. Leggings +2", --~ WSD+7 VIT+29 Acc+42 Att+46 STR+29 DEX+19
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 TA+2 STR+15 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 VIT+10 STR+10
		left_ring = "Niqmaddu Ring", --~ VIT+10 QA+3 STR+10 DEX+10
		right_ring = "Beithir Ring", --~ WSD+2 VIT+3 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Fimbulvetr'] = set_combine(sets.WS, {
		neck = { name = "Abyssal Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		right_ear = "Thrud Earring",
		left_ring = "Regal Ring",
	})

	sets.WS['Scourge'] = set_combine(sets.WS, {
		neck = { name = "Abyssal Beads +2", augments = { 'Path: A' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ear = "Thrud Earring",
		left_ring = "Regal Ring",
	})

	sets.WS['Resolution'] = set_combine(sets.WS, { --~ STR+206 Acc+330 TP Bonus+250 Att+270 DA+45 PDL+37 QA+3 DEX+110
		goals = { neck = { name = "Abyssal Beads +2", augments = { "Path: A" } }, waist = "Fotia Belt", right_ear = { name = "Schere Earring", augments = { "Path: A" } }, left_ring = "Sroda Ring" },
		ammo = "Coiste Bodhar", --~ DA+3 Att+15 STR+4
		head = "Sakpata's Helm", --~ STR+33 Acc+42 Att+44 DA+5 PDL+5 DEX+20
		body = "Sakpata's Plate", --~ STR+42 Acc+42 Att+44 DA+8 PDL+8 DEX+25
		hands = "Sakpata's Gauntlets", --~ STR+24 Acc+42 Att+44 DA+6 PDL+6 DEX+35
		legs = "Sakpata's Cuisses", --~ STR+49 Acc+42 Att+44 DA+7 PDL+7 DT-9
		feet = "Sakpata's Leggings", --~ STR+29 Acc+43 Att+46 DA+4 PDL+4 DEX+20
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Heathen's Earring", --~ PDL+7 Att+15 Acc+7
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		right_ring = "Moonlight Ring", --~ Acc+8 Att+8 DT-5
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Judgment'] = set_combine(sets.WS, { --~ WSD+44 STR+209 MND+153 Acc+263 Att+307 TP Bonus+250 DA+25 DEX+123
		goals = { neck = { name = "Abyssal Beads +2", augments = { "Path: A" } }, left_ring = "Epaminondas's Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 STR+26 MND+26 Acc+47 Att+53 DEX+25
		body = "Nyame Mail", --~ WSD+9 STR+42 MND+37 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ WSD+7 MND+40 STR+17 Att+52 Acc+40 DEX+42
		legs = "Nyame Flanchard", --~ STR+47 MND+32 WSD+3 Acc+40 Att+39 DA+2
		feet = "Sulev. Leggings +2", --~ WSD+7 STR+29 Acc+42 MND+18 Att+46 DEX+19
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 STR+10
		left_ring = "Niqmaddu Ring", --~ STR+10 QA+3 DEX+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3 DEX+3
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

	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}
	if spell.name == "Dread Spikes" then
		equipSet = set_combine( sets.Max_HP, { main="Crepuscular Scythe" })
	end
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

end

--Function used to automate Job Ability use
function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()

	if player.sub_job == 'SAM' and player.sub_job_level == 49 then
		if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 then
			buff = "Hasso"
		elseif not buffactive['Meditate'] and ja_recasts[134] == 0 then
			buff = "Meditate"
		end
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

function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

--Function is called when a lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
