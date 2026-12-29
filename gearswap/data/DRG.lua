--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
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
Organizer = false

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assign equipsets for them
state.OffenseMode:options('DT','TP','PDL','MEVA','ACC','SB','CRIT') -- ACC effects WS and TP modes
state.OffenseMode:set('DT')

--Modes for specific to Dragoon
state.WeaponMode:options('Savage Blade', 'Shining One', 'Unlocked')
state.WeaponMode:set('Shining One')

-- Initialize Player
jobsetup(LockStylePallet,MacroBook,MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Trishula), so 'Trishula' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Trishula'] = {
		main = "Trishula",
		sub = "Utu Grip",
	}

	sets.Weapons['Shining One'] = {
		main = "Shining One",
		sub = "Utu Grip",
	}

	sets.Weapons['Savage Blade'] = { main = "Naegling" }

	-- This stops GS from chaning weapons (Abyssea Proc etc)
	sets.Weapons['Unlocked'] = {}

	sets.Weapons.Shield = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set
	sets.Idle = { --~ PDT-66 MDT-51 M.Eva+606 Refresh+1 Regain+10 DEF+818 MDB+49 Regen+6 HP+529 Eva+500
		goals = { waist = "Carrier's Sash" },
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Gleti's Cuirass", --~ PDT-9 M.Eva+102 Regain+3 DEF+184 MDB+15 HP+91
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Gleti's Breeches", --~ PDT-8 M.Eva+112 Regain+3 DEF+165 MDB+14 HP+79
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 MDB+5 HP+68 Eva+119
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 DEF+10 HP+100
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4 DEF+17
	}

	sets.Idle.Pet = set_combine(sets.Idle, {
		body = "Nyame Mail",
		legs = "Nyame Flanchard",
		head = "Peltast's Mezail +3",
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
	})

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ DT-59 M.Eva+739 Refresh+1 Regain+2 DEF+790 MDB+35 Regen+9 HP+689 Eva+586
		goals = { waist = "Carrier's Sash" },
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
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Purity Ring", --~ MDT-4 M.Eva+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Movement = { legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } } }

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

	sets.OffenseMode = { --~ Acc+316 Haste+30 STP+43 DA+34 STR+183 DT-51 Crit+30 Att+244
		goals = { hands = "Flam. Manopolas +2", feet = "Flam. Gambieras +2" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Hjarrandi Helm", --~ Acc+41 DA+6 STP+7 STR+32 DT-10 Att+45
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 Att+53
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Gleti's Breeches", --~ Acc+41 Haste+5 REGAIN+3 STR+49 Crit+7 PDL+8
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--Base TP set to build off
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+320 Haste+35 DT-51 STP+47 DA+29 M.Eva+546 STR+183 HP+840
		goals = { hands = "Pel. Vambraces +3", feet = "Pelt. Schyn. +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Hjarrandi Helm", --~ Acc+41 DT-10 DA+6 STP+7 STR+32 M.Eva+53
		body = "Hjarrandi Breast.", --~ Acc+47 DT-12 STP+10 HP+228 Crit+13 M.Eva+69
		hands = "Nyame Gauntlets", --~ Acc+40 DT-7 Haste+3 M.Eva+112 DEX+42 HP+91
		legs = "Gleti's Breeches", --~ Acc+41 Haste+5 PDT-8 M.Eva+112 REGAIN+3 STR+49
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode, { --~ Acc+316 Haste+30 STP+43 DA+34 DT-51 STR+183 Crit+30 DEX+128
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 STR+4
		head = "Hjarrandi Helm", --~ Acc+41 DA+6 STP+7 DT-10 STR+32 DEX+21
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 DT-12 STR+38 DEX+24
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Gleti's Breeches", --~ Acc+41 Haste+5 REGAIN+3 PDL+8 STR+49 Crit+7
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 DT-7 STR+23 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, { --~ Acc+319 Haste+35 Crit+40 STP+34 DA+18 STR+188 DT-48 REGAIN+7
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Hjarrandi Helm", --~ Acc+41 DA+6 STP+7 STR+32 DT-10 DEX+21
		body = "Hjarrandi Breast.", --~ Acc+47 Crit+13 STP+10 STR+38 DT-12 DEX+24
		hands = "Gleti's Gauntlets", --~ Acc+41 Haste+3 Crit+6 DEX+42 REGAIN+2 PDL+7
		legs = "Gleti's Breeches", --~ Acc+41 Haste+5 Crit+7 REGAIN+3 STR+49 PDL+8
		feet = "Gleti's Boots", --~ Acc+41 Haste+3 Crit+4 REGAIN+2 DEX+29 STR+28
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5
		left_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	-- With 29 Auspice 70 Subtle Blow
	sets.OffenseMode.SB = set_combine(sets.OffenseMode, { --~ Acc+323 Haste+30 STP+39 DA+27 SB II+10 STR+190 DT-52 QA+3
		goals = { body = "Dagon Breast.", hands = "Flam. Manopolas +2", feet = "Flam. Gambieras +2" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Hjarrandi Helm", --~ Acc+41 DA+6 STP+7 STR+32 DT-10 Att+45
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 Att+53
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Sherida Earring", --~ SB II+5 DA+5 STP+5 STR+5 DEX+5
		right_ear = "Pel. Earring +1", --~ Acc+12 SB+6 PDL+8 Crit+4
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ SB II+5 QA+3 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+391 Haste+31 STP+32 DT-54 STR+153 DA+11 Crit+27 DEX+140
		goals = { hands = "Flam. Manopolas +2", feet = "Flam. Gambieras +2" },
		ammo = "Hesperiidae", --~ Acc+10
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Hjarrandi Breast.", --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 DEX+24
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Pel. Earring +1", --~ Acc+12 PDL+8 Crit+4 SB+6
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Moonlight Ring", --~ Acc+8 STP+5 DT-5 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, { --~ Acc+318 Haste+44 M.Eva+724 DT-53 DA+32 STP+30 MDB+29 STR+179
		goals = { head = "Peltast's Mezail +3", hands = "Pel. Vambraces +3", legs = "Pelt. Cuissots +3", feet = "Pelt. Schyn. +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Nyame Helm", --~ Acc+47 M.Eva+123 Haste+6 DT-7 DA+3 MDB+5
		body = "Nyame Mail", --~ Acc+40 M.Eva+139 DT-9 Haste+3 MDB+8 DA+5
		hands = "Nyame Gauntlets", --~ Acc+40 M.Eva+112 Haste+3 DT-7 MDB+4 DEX+42
		legs = "Nyame Flanchard", --~ Acc+40 M.Eva+150 Haste+5 DT-8 MDB+7 STR+47
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.DualWield = {}

	-- Used to Tag TH on a mob (TH4 is max in gear non-THF)
	sets.TreasureHunter = { waist = "Chaac Belt" }

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells (Fast Cast)
	sets.Precast.FastCast = { --~ FC+10 DT-49 HP+625 Haste+31 HP%+10
		goals = { ammo = "Sapience Orb", head = { name = "Carmine Mask +1", augments = { "Accuracy+20", "Mag. Acc.+12", "\"Fast Cast\"+4" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = { name = "Carmine Cuisses +1", augments = { "HP+80", "STR+12", "INT+12" } }, feet = { name = "Carmine Greaves +1", augments = { "HP+80", "MP+80", "Phys. dmg. taken -4" } }, neck = "Voltsurge Torque", left_ear = "Etiolation Earring", right_ear = "Tuisto Earring", left_ring = "Weather. Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Haste+10 HP+100
		body = "Taeon Tabard", --~ FC+4 HP+59 Haste+4
		hands = "Nyame Gauntlets", --~ DT-7 HP+91 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = "Nyame Sollerets", --~ DT-7 HP+68 Haste+3
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 Haste+5
		left_ring = "Naji's Loop", --~ FC+1
		right_ring = "Moonlight Ring", --~ DT-5 HP+110
		back = "Solemnity Cape", --~ DT-4
	}

	sets.Enmity = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Midcast.Enhancing = set_combine(sets.Idle, { --~ DT-51 Enh. skill+5 Haste+36 Conserve MP+11 FC+7
		goals = { waist = "Carrier's Sash" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ DT-10 Haste+10
		body = "Taeon Tabard", --~ FC+4 Haste+4
		hands = "Nyame Gauntlets", --~ DT-7 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6
		feet = "Nyame Sollerets", --~ DT-7 Haste+3
		neck = "Deviant Necklace", --~ Conserve MP+2
		waist = "Cornelia's Belt", --~ Haste+10
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Calamitous Earring", --~ Conserve MP+4
		left_ring = "Defending Ring", --~ DT-10
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})
	sets.Midcast.Enfeebling = set_combine(sets.Idle, { --~ M.Acc+392 MND+187 INT+142 DT-54
		goals = { waist = "Carrier's Sash" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 MND+37 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = "Nero Leggings", --~ M.Acc+50 MND+25 DT-5
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Pel. Earring +1", --~ M.Acc+12
		left_ring = "Crepuscular Ring", --~ M.Acc+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Wyvern Ability Gear Sets Below
	sets.Pet_Midcast = {}

	sets.Pet_Midcast['Steady Wing'] = {}

	sets.Pet_Midcast['Smiting Breath'] = {
		--head={ name="Ptero. Armet +3", augments={'Enhances "Deep Breathing" effect',}},
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
	}

	sets.Pet_Midcast['Restoring Breath'] = {
		--head={ name="Ptero. Armet +3", augments={'Enhances "Deep Breathing" effect',}},
		--legs="Vishap Brais +3",
		--feet={ name="Ptero. Greaves +3", augments={'Enhances "Empathy" effect',}},
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
	}

	sets.Pet_Midcast.Breath = {
		--head={ name="Ptero. Armet +3", augments={'Enhances "Deep Breathing" effect',}},
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
	}

	sets.Pet_Midcast['Flame Breath'] = sets.Pet_Midcast.Breath
	sets.Pet_Midcast['Frost Breath'] = sets.Pet_Midcast.Breath
	sets.Pet_Midcast['Sand Breath'] = sets.Pet_Midcast.Breath
	sets.Pet_Midcast['Gust Breath'] = sets.Pet_Midcast.Breath
	sets.Pet_Midcast['Hydro Breath'] = sets.Pet_Midcast.Breath
	sets.Pet_Midcast['Lightning Breath'] = sets.Pet_Midcast.Breath

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	--Job Abilities
	sets.JA = {}
	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Precast.Enmity
	sets.JA["Third Eye"] = {}
	sets.JA["Meditate"] = {}
	sets.JA["Warding Circle"] = {}
	sets.JA["Hasso"] = {}
	sets.JA["Seigan"] = {}

	sets.JA['Call Wyvern'] = {
		body = { name = "Ptero. Mail +3", augments = { 'Enhances "Spirit Surge" effect' } },
	}

	sets.JA['Spirit Surge'] = {
		body = { name = "Ptero. Mail +3", augments = { 'Enhances "Spirit Surge" effect' } },
		--legs="Vishap Brais +3",
		--feet={ name="Ptero. Greaves +3", augments={'Enhances "Empathy" effect',}},
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
	}

	sets.JA['Ancient Circle'] = {}  --legs="Vishap Brais +3"

	sets.JA['Spirit Link'] = {
		--head="Vishap Armet +3",
		hands = "Pel. Vambraces +3",
		--feet={ name="Ptero. Greaves +3", augments={'Enhances "Empathy" effect',}},
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
	}

	sets.Jump = {
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Hjarrandi Helm",
		body = "Hjarrandi Breast.",
		hands = "Flam. Manopolas +2",
		legs = { name = "Gleti's Breeches", augments = { 'Path: A' } },
		feet = "Flam. Gambieras +2",
		neck = { name = "Vim Torque +1", augments = { 'Path: A' } },
		waist = "Reiki Yotai",
		left_ear = "Sherida Earring",
		right_ear = "Telos Earring",
		left_ring = "Crepuscular Ring",
		right_ring = "Moonlight Ring",
		back = { name = "Brigantia's Mantle", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'Accuracy+10', '"Dbl.Atk."+10', 'Damage taken-5%' } },
	}

	sets.JA['Jump'] = set_combine(sets.Jump, {})

	sets.JA['High Jump'] = set_combine(sets.Jump, {})

	sets.JA['Spirit Jump'] = set_combine(sets.Jump, {
		legs = "Pelt. Cuissots +3",
		feet = "Pelt. Schyn. +3",
	})

	sets.JA['Soul Jump'] = set_combine(sets.Jump, { legs = "Pelt. Cuissots +3" })

	sets.JA['Super Jump'] = set_combine(sets.Jump, {})

	sets.JA['Angon'] = {
		ammo = "Angon",
		hands = { name = "Ptero. Fin. G. +3", augments = { 'Enhances "Angon" effect' } },
	}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--WS Sets
	sets.WS = { --~ WSD+38 Acc+325 STR+189 Att+266 TP Bonus+250 DA+23 PDL+8 QA+3
		goals = { head = "Peltast's Mezail +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, left_ring = "Sroda Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 Att+41 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Sulev. Leggings +2", --~ WSD+7 Acc+42 Att+46 STR+29 DT-4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Pel. Earring +1", --~ PDL+8 Acc+12
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+367 DEX+132 WSD+37 STR+172 TP Bonus+250 Att+245
		goals = { head = "Peltast's Mezail +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, left_ring = "Sroda Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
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

	sets.WS.PDL = set_combine(sets.WS, { --~ PDL+38 Acc+320 STR+198 WSD+15 TP Bonus+250 DA+12 QA+3 TA+2
		goals = { head = "Peltast's Mezail +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, left_ring = "Sroda Ring" },
		ammo = "Knobkierrie", --~ WSD+6
		head = "Gleti's Mask", --~ PDL+6 STR+33 Acc+41
		body = "Gleti's Cuirass", --~ PDL+9 STR+39 Acc+41
		hands = "Gleti's Gauntlets", --~ PDL+7 Acc+41 STR+20
		legs = "Gleti's Breeches", --~ PDL+8 STR+49 Acc+41
		feet = "Sulev. Leggings +2", --~ WSD+7 Acc+42 STR+29 DT-4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Pel. Earring +1", --~ PDL+8 Acc+12
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.WSD = set_combine(sets.WS, {
		hands = { name = "Ptero. Fin. G. +3", augments = { 'Enhances "Angon" effect' } },
		right_ear = "Thrud Earring",
	})

	sets.WS.CRIT = { --~ Acc+325 Crit+49 STR+193 DEX+143 PDL+34 Att+250 TP Bonus+250 DA+12
		goals = { neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, waist = "Fotia Belt" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Gleti's Mask", --~ Acc+41 Crit+5 STR+33 DEX+28 PDL+6 Att+41
		body = "Hjarrandi Breast.", --~ Crit+13 Acc+47 STR+38 Att+53 DEX+24 DT-12
		hands = "Gleti's Gauntlets", --~ Acc+41 Crit+6 DEX+42 PDL+7 Att+41 STR+20
		legs = "Gleti's Breeches", --~ Acc+41 Crit+7 STR+49 PDL+8 Att+41
		feet = "Gleti's Boots", --~ Acc+41 Crit+4 DEX+29 STR+28 Att+41 PDL+5
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Pel. Earring +1", --~ PDL+8 Crit+4 Acc+12
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 DEX+10 STR+10
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	-- Impulse Drive
	sets.WS['Impulse Drive'] = set_combine(sets.WS.CRIT, { --~ STR+212 WSD+42 Acc+268 Att+291 TP Bonus+250 DEX+125 PDL+8 DA+19
		goals = { head = "Peltast's Mezail +3", hands = { name = "Ptero. Fin. G. +3", augments = { "Enhances \"Angon\" effect" } }, neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, left_ring = "Sroda Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ STR+26 WSD+7 Acc+47 Att+53 DEX+25 DA+3
		body = "Ruwa Breastplate", --~ STR+43 WSD+10 Acc+45 Att+35 DEX+26 DT-9
		hands = "Nyame Gauntlets", --~ WSD+7 STR+17 Att+52 Acc+40 DEX+42 DA+3
		legs = "Gleti's Breeches", --~ STR+49 PDL+8 Acc+41 Att+41
		feet = "Sulev. Leggings +2", --~ STR+29 WSD+7 Acc+42 Att+46 DEX+19 DT-4
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ STR+10 WSD+3
		left_ring = "Niqmaddu Ring", --~ STR+10 QA+3 DEX+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Impulse Drive']['PDL'] = set_combine(sets.WS.CRIT, {
		ammo = "Knobkierrie",
		head = "Peltast's Mezail +3",
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		waist = { name = "Sailfi Belt +1", augments = { 'Path: A' } },
		left_ring = "Sroda Ring",
	})

	-- Savage Blade
	sets.WS['Savage Blade'] = set_combine(sets.WS.WSD, { --~ WSD+41 STR+209 TP Bonus+250 MND+153 Acc+263 Att+296 DA+23 DEX+123
		goals = { head = "Peltast's Mezail +3", hands = { name = "Ptero. Fin. G. +3", augments = { "Enhances \"Angon\" effect" } }, neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, left_ring = "Sroda Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 STR+26 MND+26 Acc+47 Att+53 DEX+25
		body = "Nyame Mail", --~ WSD+9 STR+42 MND+37 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ MND+40 WSD+3 STR+17 Acc+40 Att+41 DEX+42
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

	sets.WS['Savage Blade']['PDL'] = set_combine(sets.WS.WSD, {
		body = "Pelt. Plackart +3",
		right_ear = "Pel. Earring +1",
		right_ring = "Epaminondas's Ring",
	})

	-- Geirskogul
	sets.WS['Geirskogul'] = set_combine(sets.WS, {
		neck = "Fotia Gorget",
		left_ear = "Sherida Earring",
		left_ring = "Regal Ring",
	})

	sets.WS['Geirskogul']['PDL'] = set_combine(sets.WS, {
		body = { name = "Gleti's Cuirass", augments = { 'Path: A' } },
		waist = "Fotia Belt",
		left_ear = "Pel. Earring +1",
		left_ring = "Epaminondas's Ring",
	})

	-- Drakesbane
	sets.WS['Drakesbane'] = set_combine(sets.WS, { --~ Acc+325 STR+193 Crit+49 PDL+34 Att+250 TP Bonus+250 DA+12 DEX+143
		goals = { legs = "Pelt. Cuissots +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } } },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Gleti's Mask", --~ Acc+41 STR+33 Crit+5 PDL+6 Att+41 DEX+28
		body = "Hjarrandi Breast.", --~ Crit+13 Acc+47 STR+38 Att+53 DEX+24 DT-12
		hands = "Gleti's Gauntlets", --~ Acc+41 Crit+6 STR+20 PDL+7 Att+41 DEX+42
		legs = "Gleti's Breeches", --~ STR+49 Acc+41 Crit+7 PDL+8 Att+41
		feet = "Gleti's Boots", --~ Acc+41 STR+28 Crit+4 Att+41 PDL+5 DEX+29
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Pel. Earring +1", --~ PDL+8 Crit+4 Acc+12
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Drakesbane']['PDL'] = set_combine(sets.WS, {
		ammo = "Crepuscular Pebble",
		head = { name = "Gleti's Mask", augments = { 'Path: A' } },
		body = { name = "Gleti's Cuirass", augments = { 'Path: A' } },
		hands = { name = "Gleti's Gauntlets", augments = { 'Path: A' } },
		legs = "Pelt. Cuissots +3",
		feet = { name = "Gleti's Boots", augments = { 'Path: A' } },
		left_ear = "Thrud Earring",
		left_ring = "Lehko's Ring",
	})

	-- Camlann's Torment
	sets.WS["Camlann's Torment"] = set_combine(sets.WS, { --~ STR+212 WSD+39 VIT+200 Acc+276 Att+279 PDL+16 DEX+125 DA+17
		goals = { head = "Peltast's Mezail +3", neck = { name = "Dgn. Collar +2", augments = { "Path: A" } }, waist = "Fotia Belt", left_ring = "Sroda Ring" },
		ammo = "Knobkierrie", --~ WSD+6 Att+23
		head = "Nyame Helm", --~ WSD+7 STR+26 VIT+24 Acc+47 Att+53 DEX+25
		body = "Ruwa Breastplate", --~ WSD+10 STR+43 VIT+43 Acc+45 Att+35 DEX+26
		hands = "Nyame Gauntlets", --~ VIT+44 STR+17 WSD+3 Acc+40 Att+41 DEX+42
		legs = "Gleti's Breeches", --~ STR+49 VIT+37 PDL+8 Acc+41 Att+41
		feet = "Sulev. Leggings +2", --~ WSD+7 STR+29 VIT+29 Acc+42 Att+46 DEX+19
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Thrud Earring", --~ WSD+3 STR+10 VIT+10
		right_ear = "Pel. Earring +1", --~ PDL+8 Acc+12
		left_ring = "Niqmaddu Ring", --~ STR+10 VIT+10 QA+3 DEX+10
		right_ring = "Beithir Ring", --~ WSD+2 STR+3 VIT+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS["Camlann's Torment"]['PDL'] = set_combine(sets.WS, {
		body = { name = "Gleti's Cuirass", augments = { 'Path: A' } },
		legs = { name = "Gleti's Breeches", augments = { 'Path: A' } },
		left_ear = "Thrud Earring",
	})

	-- Stardiver
	sets.WS['Stardiver'] = set_combine(sets.WS, { --~ STR+213 Acc+329 Att+206 TP Bonus+250 PDL+23 DA+20 TA+7 QA+3
		goals = { head = "Peltast's Mezail +3", hands = "Pel. Vambraces +3", neck = "Fotia Gorget", waist = "Fotia Belt" },
		ammo = "Coiste Bodhar", --~ DA+3 Att+15 STR+4
		head = "Flam. Zucchetto +2", --~ STR+36 Acc+44 TA+5 DEX+32
		body = "Nyame Mail", --~ STR+42 Acc+40 Att+53 DA+5 WSD+9 DEX+24
		hands = "Gleti's Gauntlets", --~ Acc+41 STR+20 Att+41 PDL+7 DEX+42
		legs = "Gleti's Breeches", --~ STR+49 Acc+41 Att+41 PDL+8
		feet = "Sulev. Leggings +2", --~ STR+29 Acc+42 Att+46 WSD+7 DEX+19 DT-4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Pel. Earring +1", --~ PDL+8 Acc+12
		left_ring = "Niqmaddu Ring", --~ QA+3 STR+10 DEX+10
		right_ring = "Flamma Ring", --~ Acc+6
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS['Stardiver']['PDL'] = set_combine(sets.WS.CRIT, {
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = { name = "Dgn. Collar +2", augments = { 'Path: A' } },
		left_ring = "Sroda Ring",
	})

	sets.WS['Sonic Thrust'] = sets.WS.CRIT
	sets.WS['Raiden Thrust'] = sets.WS.WSD
	sets.WS['Thunder Thrust'] = sets.WS.WSD
	sets.WS['Leg Sweep'] = sets.WS.WSD
	sets.WS['Diarmuid'] = sets.WS.WSD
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
