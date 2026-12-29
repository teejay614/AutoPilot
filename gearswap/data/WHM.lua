--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "11"
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Miso Ramen"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP', 'ACC', 'DT', 'PDT', 'MEVA')
state.OffenseMode:set('DT')

-- Set to true to run organizer on job changes
Organizer = false

--Weapons options
state.WeaponMode:options('Seraph Strike', 'Black Halo', 'Fishing', 'Unlocked')
state.WeaponMode:set('Unlocked')

--Command to Lock Style and Set the correct macros
jobsetup(LockStylePallet, MacroBook, MacroSet)

-- Balance 2100 HP / 1500 MP

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Seraph Strike'] = { main = "Daybreak" }

	sets.Weapons['Black Halo'] = {
		main = "Maxentius",
		sub = "C. Palug Hammer",
	}

	-- Wishlist: not in your gear yet (Asclepius), so 'Asclepius' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Asclepius'] = { main = "Asclepius" }

	sets.Weapons['Shield'] = { sub = "Genmei Shield" }

	sets.Weapons['Sleep'] = { main = "Lorg Mor" }

	sets.Weapons['Light Bonus'] = {
		main = "Chatoyant Staff",
		sub = "Enki Strap",
		waist = "Hachirin-no-Obi",
		right_ear = { name = "Tuisto Earring", priority = 2 },
		left_ring = "Murky Ring",
		right_ring = { name = "Gelatinous Ring +1", priority = 1 },
	}

	sets.Weapons['Unlocked'] = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT,Refresh,Regen and movement gear
	sets.Idle = { --~ DT-55 M.Eva+777 Refresh+6 Regain+4 DEF+813 MDB+40 Regen+10 HP+592 Eva+552
		main = "Daybreak",
		sub = "Archduke's Shield",
		-- What this set was made of and you may get later: worn once you own it and it is better
		goals = { feet = { name = "Chironic Slippers", augments = { 'CHR+4', 'Attack+21', '"Refresh"+2', 'Mag. Acc.+19 "Mag.Atk.Bns."+19' } }, waist = "Carrier's Sash", right_ear = "Etiolation Earring", left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" }, right_ring = { name = "Stikini Ring +1", bag = "wardrobe2" } },
		ammo = "Staunch Tathlum +1", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 M.Eva+100 Refresh+1 Regain+2 DEF+138 MDB+8
		body = { name = "Ebers Bliaut +2", priority = 6 }, --~ M.Eva+120 Refresh+3 DEF+145 MDB+10 Regen+4 HP+117
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 M.Eva+112 DEF+142 MDB+4 HP+91 Eva+80
		legs = { name = "Ebers Pant. +3", priority = 2 }, --~ DT-13 M.Eva+157 DEF+136 MDB+10 HP+71 Eva+77
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 M.Eva+150 DEF+122 MDB+5 HP+68 Eva+119
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ M.Eva+30 MDB+3 Regen+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 DEF+10 HP+100
		right_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	-- 'TP','PDL','ACC','DT','PDT','MEVA'
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.DT = set_combine(sets.Idle, {
		goals = { body = "Adamantite Armor", right_ear = "Hearty Earring" },
		main = { name = "Asclepius", augments = { 'Path: C' } },
	})

	sets.Idle.PDT = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle.DT, {
		neck = "Warder's Charm +1",
		waist = "Carrier's Sash",
	})

	-- Set is only applied when sublimation is charging
	sets.Idle.Sublimation = set_combine(sets.Idle, {
		waist = "Embla Sash",  -- +3 Submlimation when active
	})

	-- Set to swap out when MP is low
	sets.Idle.Refresh = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Idle.Resting = set_combine(sets.Idle, {})
	sets.Idle.Fishing = { range = "Lu Shang's F. Rod" }
	sets.Weapons.Fishing = sets.Idle.Fishing

	-- Movement Gear
	sets.Movement = {
		feet = "Herald's Gaiters",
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

	sets.OffenseMode = { --~ Acc+320 Haste+34 DA+32 STP+30 STR+156 DT-50 Att+173 DEX+120
		goals = { ammo = "Hasty Pinion +1", waist = "Grunfeld Rope", right_ear = "Telos Earring", right_ring = "Chirich Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Nyame Mail", --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = "Bunzi's Gloves", --~ Acc+41 Haste+3 DA+8 DT-8 Att+41 DEX+29
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Yemaya Belt", --~ STP+4
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Petrov Ring", --~ STP+5 DA+1 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+317 Haste+30 DT-50 M.Eva+739 DA+34 STP+26 STR+151 HP+579
		goals = { ammo = "Hasty Pinion +1", waist = "Grunfeld Rope", right_ear = "Telos Earring", right_ring = "Chirich Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Nyame Helm", --~ Acc+47 Haste+6 DT-7 M.Eva+123 DA+3 STR+26
		body = "Nyame Mail", --~ Acc+40 DT-9 Haste+3 M.Eva+139 DA+5 STR+42
		hands = "Bunzi's Gloves", --~ Acc+41 DT-8 Haste+3 DA+8 M.Eva+112 Att+41
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 DT-8 M.Eva+150 STR+47 HP+114
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 M.Eva+15 HP+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Ilabrat Ring", --~ STP+5 HP+60 Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+420 Haste+34 STP+27 DT-51 STR+116 DA+7 DEX+144 REGAIN+2
		goals = { ammo = "Hasty Pinion +1", waist = "Grunfeld Rope", right_ear = "Telos Earring", right_ring = "Chirich Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Ebers Bliaut +2", --~ Acc+54 Haste+3 STR+25 DEX+30
		hands = "Ebers Mitts +2", --~ Acc+52 Haste+3 DT-10 DEX+35 STR+11
		legs = "Ebers Pant. +3", --~ Acc+63 Haste+5 DT-13 STR+34
		feet = "Ebers Duckbills +2", --~ Acc+50 Haste+3 DT-10 STR+15 DEX+21
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Ilabrat Ring", --~ STP+5 Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, { --~ Acc+317 Haste+30 DT-50 M.Eva+739 DA+34 STP+26 STR+151 HP+579
		goals = { ammo = "Hasty Pinion +1", waist = "Grunfeld Rope", right_ear = "Telos Earring", right_ring = "Chirich Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Nyame Helm", --~ Acc+47 Haste+6 DT-7 M.Eva+123 DA+3 STR+26
		body = "Nyame Mail", --~ Acc+40 DT-9 Haste+3 M.Eva+139 DA+5 STR+42
		hands = "Bunzi's Gloves", --~ Acc+41 DT-8 Haste+3 DA+8 M.Eva+112 Att+41
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 DT-8 M.Eva+150 STR+47 HP+114
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 M.Eva+15 HP+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Ilabrat Ring", --~ STP+5 HP+60 Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, { --~ Acc+370 M.Eva+761 Haste+30 DT-52 DA+32 MDB+38 STP+26 STR+138
		goals = { ammo = "Hasty Pinion +1", waist = "Grunfeld Rope", right_ear = "Telos Earring", right_ring = "Chirich Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Nyame Helm", --~ Acc+47 M.Eva+123 Haste+6 DT-7 DA+3 MDB+5
		body = "Nyame Mail", --~ Acc+40 M.Eva+139 DT-9 Haste+3 MDB+8 DA+5
		hands = "Bunzi's Gloves", --~ Acc+41 M.Eva+112 DT-8 Haste+3 DA+8 MDB+7
		legs = "Ebers Pant. +3", --~ Acc+63 M.Eva+157 DT-13 Haste+5 MDB+10 STR+34
		feet = "Nyame Sollerets", --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Null Belt", --~ Acc+30 M.Eva+30 MDB+3
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Ilabrat Ring", --~ STP+5 HP+60 Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	-- Note that the Mote library will unlock these gear spots when used.
	sets.TreasureHunter = {}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.Precast
	-- ===================================================================================================================

	sets.Precast = {}

	-- Used for Magic Spells (Cap 80%)
	sets.Precast.FastCast = {
		main = "Asclepius",
		ammo = "Impatiens",  -- Quick Cast 2%
		head = "Ebers Cap +2",  -- FC 13%
		body = "Pinga Tunic +1",  -- FC 15%
		hands = { name = "Gende. Gages +1", augments = { 'Phys. dmg. taken -3%', 'Magic dmg. taken -2%', '"Cure" spellcasting time -5%' } },  -- FC 7%
		legs = "Pinga Pants +1",  -- FC 13%
		feet = "Volte Gaiters",  -- FC 6%
		neck = { name = "Clr. Torque +2", augments = { 'Path: A' } },
		waist = { name = "Plat. Mog. Belt", priority = 4 },
		left_ear = { name = "Alabaster Earring", priority = 3 },
		right_ear = { name = "Etiolation Earring", priority = 2 },  -- FC 1%
		left_ring = "Lehko's Ring",
		right_ring = "Weather. Ring",  -- FC 5%
		back = { name = "Alaunus's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'HP+20', '"Fast Cast"+10', 'Damage taken-5%' }, priority = 1 },  -- FC 10%
	}  -- 80% FC 25% Haste 3k+ HP

	-- Used for Cure cast
	-- 3k HP, 80% Cast Speed, 25% gear haste
	sets.Precast.Cure = set_combine(sets.Precast.FastCast, {})

	-- Used for Enhancing cast
	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, {})

	sets.Precast.Healing = set_combine(sets.Precast.FastCast, {})

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.Midcast
	-- ===================================================================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, sets.Idle.DT, {})

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {}

	-- Cure Set
	sets.Midcast.Cure = { --~ Cure+45 MND+194 Cure II+4 DT-51 Healing skill+50 VIT+141 Haste+25 FC+10
		main = { name = "Asclepius", augments = { 'Path: C' }, priority = 4 },
		sub = "Ammurapi Shield",
		goals = { neck = { name = "Clr. Torque +2", augments = { "Path: A" } }, right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Lebeche Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = { name = "Ebers Cap +2", priority = 1 }, --~ Cure+19 MND+29 FC+10 VIT+24 Haste+6
		body = { name = "Ebers Bliaut +2", priority = 5 }, --~ MND+43 Healing skill+29 VIT+30 Haste+3
		hands = "Theophany Mitts +3", --~ Cure II+4 MND+48 Healing skill+21 VIT+35 Haste+3
		legs = { name = "Ebers Pant. +3", priority = 3 }, --~ MND+45 DT-13 VIT+26 Haste+5
		feet = { name = "Piety Duckbills +3", priority = 2 }, --~ Cure+14 MND+29 VIT+20 Haste+3
		neck = "Cleric's Torque", --~ Cure+5
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 Haste+5
		right_ear = "Odnowa Earring +1", --~ DT-3 VIT+3 MDT-2
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	}

	-- For AoE cure
	sets.Midcast.Curaga = set_combine(sets.Midcast.Cure, { --~ Cure+56 MND+204 Cure II+5 DT-50 VIT+141 Healing skill+31 Haste+25 FC+11
		goals = { neck = { name = "Clr. Torque +2", augments = { "Path: A" } }, right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Lebeche Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = { name = "Ebers Cap +2", priority = 1 }, --~ Cure+19 MND+29 FC+10 VIT+24 Haste+6
		body = { name = "Bunzi's Robe", priority = 4 }, --~ Cure+15 MND+43 DT-10 VIT+23 Haste+3
		hands = "Theophany Mitts +3", --~ Cure II+4 MND+48 Healing skill+21 VIT+35 Haste+3
		legs = { name = "Ebers Pant. +3", priority = 3 }, --~ MND+45 DT-13 VIT+26 Haste+5
		feet = { name = "Piety Duckbills +3", priority = 2 }, --~ Cure+14 MND+29 VIT+20 Haste+3
		neck = "Elite Royal Collar", --~ DT-5 VIT+10
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 Haste+5
		right_ear = "Ebers Earring", --~ Healing skill+10
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	})

	-- For Cura
	sets.Midcast.Cura = set_combine(sets.Midcast.Cure, { --~ Cure+56 MND+204 Cure II+5 DT-50 VIT+141 Healing skill+31 Haste+25 FC+11
		main = { name = "Asclepius", augments = { 'Path: C' }, priority = 4 },
		goals = { neck = { name = "Clr. Torque +2", augments = { "Path: A" } }, right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Lebeche Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = { name = "Ebers Cap +2", priority = 1 }, --~ Cure+19 MND+29 FC+10 VIT+24 Haste+6
		body = { name = "Bunzi's Robe", priority = 4 }, --~ Cure+15 MND+43 DT-10 VIT+23 Haste+3
		hands = "Theophany Mitts +3", --~ Cure II+4 MND+48 Healing skill+21 VIT+35 Haste+3
		legs = { name = "Ebers Pant. +3", priority = 3 }, --~ MND+45 DT-13 VIT+26 Haste+5
		feet = { name = "Piety Duckbills +3", priority = 2 }, --~ Cure+14 MND+29 VIT+20 Haste+3
		neck = "Elite Royal Collar", --~ DT-5 VIT+10
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 Haste+5
		right_ear = "Ebers Earring", --~ Healing skill+10
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	})

	-- Enhancing Skill

	-- Used for base duration
	sets.Midcast.Enhancing = { --~ Enh. skill+75 Enh. duration+10 DT-54 Haste+25 Conserve MP+4
		main = { name = "Asclepius", augments = { 'Path: C' }, priority = 5 },
		sub = "Ammurapi Shield",
		goals = { body = { name = "Telchine Chas.", augments = { "\"Regen\"+2", "Enh. Mag. eff. dur. +10" } }, waist = "Embla Sash" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = { name = "Bunzi's Robe", priority = 2 }, --~ DT-10 Haste+3
		hands = { name = "Ebers Mitts +2", priority = 1 }, --~ DT-10 Haste+3
		legs = { name = "Piety Pantaln. +3", priority = 4 }, --~ Enh. skill+26 Haste+5
		feet = { name = "Theo. Duckbills +3", priority = 3 }, --~ Enh. duration+10 Enh. skill+21 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	}

	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {})

	-- Caps at 500 for bar spells
	--'Barsleepra','Barpoisonra','Barparalyzra','Barblindra','Barvira','Barpetra','Baramnesra','Barsilencera','Barsleep','Barpoison','Barparalyze','Barblind','Barvirus','Barpetrify','Baramnesia','Barsilence'
	sets.Midcast.Enhancing.Status = set_combine(sets.Midcast.Enhancing, {
		ammo = "Staunch Tathlum +1",
		head = "Ebers Cap +2",
		body = "Ebers Bliaut +2",
		hands = "Ebers Mitts +2",
		legs = "Piety Pantaln. +3",
		feet = "Ebers Duckbills +2",
		left_ear = "Alabaster Earring",
		right_ear = "Ebers Earring +1",
		left_ring = "Murky Ring",
	})

	--'Barfire','Barblizzard','Baraero','Barstone','Barthunder','Barwater','Barfira','Barblizzara','Baraera','Barstonra','Barthundra','Barwatera'
	sets.Midcast.Enhancing.Elemental = set_combine(sets.Midcast.Enhancing.Status, { main = "Beneficus" })

	-- This caps at 500 for Gain spells
	--'Temper','Temper II','Enaero','Enstone','Enthunder','Enwater','Enfire','Enblizzard','Boost-STR','Boost-DEX','Boost-VIT','Boost-AGI','Boost-INT','Boost-MND','Boost-CHR'
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+84 DT-54 FC+14 Haste+24 Conserve MP+4 MDT-8
		goals = { body = { name = "Telchine Chas.", augments = { "\"Regen\"+2", "Enh. Mag. eff. dur. +10" } }, waist = "Embla Sash" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = { name = "Inyanga Jubbah +2", priority = 3 }, --~ FC+14 MDT-8 Haste+2
		hands = { name = "Ebers Mitts +2", priority = 1 }, --~ DT-10 Haste+3
		legs = { name = "Piety Pantaln. +3", priority = 4 }, --~ Enh. skill+26 Haste+5
		feet = { name = "Ebers Duckbills +2", priority = 2 }, --~ Enh. skill+30 DT-10 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	})

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = { --~ M.Acc+388 MND+210 Enf. skill+55 INT+180 DT-50
		main = { name = "Asclepius", augments = { 'Path: C' } },
		sub = "Ammurapi Shield",
		goals = { ammo = "Pemphredo Tathlum", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Theo. Bliaut +3", --~ M.Acc+50 Enf. skill+21 MND+39 INT+39
		hands = "Ebers Mitts +2", --~ M.Acc+52 MND+45 INT+29 DT-10
		legs = "Chironic Hose", --~ M.Acc+20 MND+29 Enf. skill+13 INT+42
		feet = "Theo. Duckbills +3", --~ M.Acc+46 Enf. skill+21 MND+34 INT+32
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ MND+10 INT+10
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Defending Ring", --~ DT-10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- Skill Based ('Dispel','Aspir','Aspir II','Aspir III','Drain','Drain II','Drain III','Frazzle','Frazzle II','Stun','Poison','Poison II','Poisonga')
	sets.Midcast.Enfeebling.MACC = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+388 MND+210 INT+180 Enf. skill+55 DT-50
		goals = { ammo = "Pemphredo Tathlum", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Theo. Bliaut +3", --~ M.Acc+50 Enf. skill+21 INT+39 MND+39
		hands = "Ebers Mitts +2", --~ M.Acc+52 MND+45 INT+29 DT-10
		legs = "Chironic Hose", --~ M.Acc+20 INT+42 Enf. skill+13 MND+29
		feet = "Theo. Duckbills +3", --~ M.Acc+46 Enf. skill+21 MND+34 INT+32
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ INT+10 MND+10
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Defending Ring", --~ DT-10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Potency Basted ('Paralyze','Paralyze II','Slow','Slow II','Addle','Addle II','Distract','Distract II','Distract III','Frazzle III','Blind','Blind II')
	sets.Midcast.Enfeebling.Potency = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+388 MND+210 Enf. skill+55 INT+180 DT-50
		goals = { ammo = "Pemphredo Tathlum", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ MND+50 M.Acc+50 INT+28 DT-10
		body = "Theo. Bliaut +3", --~ MND+39 M.Acc+50 Enf. skill+21 INT+39
		hands = "Ebers Mitts +2", --~ MND+45 M.Acc+52 INT+29 DT-10
		legs = "Chironic Hose", --~ MND+29 Enf. skill+13 INT+42 M.Acc+20
		feet = "Theo. Duckbills +3", --~ MND+34 M.Acc+46 Enf. skill+21 INT+32
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Alabaster Earring", --~ DT-5
		right_ear = "Regal Earring", --~ MND+10 INT+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Duration Based ('Sleep','Sleep II','Sleepga','Sleepga II','Diaga','Dia','Dia II','Dia III','Bio','Bio II','Bio III','Silence','Gravity','Gravity II','Inundation','Break','Breakaga', 'Bind', 'Bind II')
	sets.Midcast.Enfeebling.Duration = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+382 MND+205 INT+175 Enf. skill+34 Enf. duration+10 DT-50
		goals = { ammo = "Pemphredo Tathlum", hands = "Regal Cuffs", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Theo. Bliaut +3", --~ M.Acc+50 Enf. skill+21 MND+39 INT+39
		hands = "Ebers Mitts +2", --~ M.Acc+52 MND+45 INT+29 DT-10
		legs = "Chironic Hose", --~ M.Acc+20 MND+29 Enf. skill+13 INT+42
		feet = "Ebers Duckbills +2", --~ M.Acc+50 MND+29 INT+27 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ MND+10 INT+10
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Phalanx = set_combine(sets.Midcast.Enhancing.Skill, { goals = sets.Midcast.Enhancing.Skill.goals })
	sets.Midcast.Dark = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+377 INT+179 Drain+10 Dark skill+10 DT-52
		goals = { ammo = "Pemphredo Tathlum", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Ebers Mitts +2", --~ M.Acc+52 INT+29 DT-10
		legs = "Chironic Hose", --~ INT+42 M.Acc+20
		feet = "Ebers Duckbills +2", --~ M.Acc+50 INT+27 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.MACC = set_combine(sets.Midcast.Enfeebling.MACC, { --~ M.Acc+377 INT+179 Drain+10 Dark skill+10 DT-52
		goals = { ammo = "Pemphredo Tathlum", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Ebers Mitts +2", --~ M.Acc+52 INT+29 DT-10
		legs = "Chironic Hose", --~ INT+42 M.Acc+20
		feet = "Ebers Duckbills +2", --~ M.Acc+50 INT+27 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.Absorb = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+364 INT+182 made for Absorb Drain+10 Dark skill+10 DT-50
		goals = { ammo = "Pemphredo Tathlum", waist = "Obstin. Sash", right_ear = { name = "Ebers Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "Damage taken-5%" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Bunzi's Robe", --~ M.Acc+41 INT+48 DT-10
		hands = "Ebers Mitts +2", --~ M.Acc+52 INT+29 DT-10
		legs = "Chironic Hose", --~ INT+42 M.Acc+20
		feet = "Ebers Duckbills +2", --~ M.Acc+50 INT+27 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Kishar Ring", --~ made for Absorb M.Acc+5
		right_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast["Cursna"] = {
		main = "Yagrush",
		sub = "Ammurapi Shield",
		ammo = "Staunch Tathlum +1",
		head = { name = "Vanya Hood", augments = { 'MP+50', '"Fast Cast"+10', 'Haste+2%' } },
		body = "Ebers Bliaut +2",
		hands = { name = "Fanatic Gloves", augments = { 'MP+50', 'Healing magic skill +8', '"Conserve MP"+5', '"Fast Cast"+5' } },
		legs = "Th. Pant. +3",
		feet = { name = "Gende. Galosh. +1", augments = { 'Phys. dmg. taken -3%', '"Cure" spellcasting time -5%' } },
		neck = "Debilis Medallion",
		waist = "Plat. Mog. Belt",
		left_ear = "Alabaster Earring",
		right_ear = { name = "Ebers Earring +1", augments = { 'System: 1 ID: 1676 Val: 0', 'Accuracy+14', 'Mag. Acc.+14', 'Damage taken-5%' } },
		left_ring = "Haoma's Ring",
		right_ring = "Menelaus's Ring",
		back = { name = "Alaunus's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'HP+20', '"Fast Cast"+10', 'Damage taken-5%' } },
	}

	sets.Midcast["Erase"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		neck = { name = "Clr. Torque +2", augments = { 'Path: A' } },
	})

	sets.Midcast["Esuna"] = set_combine(sets.Midcast, { main = "Asclepius" })

	sets.Midcast["Silena"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		hands = "Ebers Mitts +2",
	})

	sets.Midcast["Poisona"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		hands = "Ebers Mitts +2",
	})

	sets.Midcast["Paralyna"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		hands = "Ebers Mitts +2",
	})

	sets.Midcast["Stona"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		hands = "Ebers Mitts +2",
	})

	sets.Midcast["Blindna"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		hands = "Ebers Mitts +2",
	})

	sets.Midcast["Viruna"] = set_combine(sets.Midcast, {
		main = "Yagrush",
		hands = "Ebers Mitts +2",
	})

	sets.Midcast["Auspice"] = set_combine(sets.Midcast.Enhancing, { feet = "Ebers Duckbills +2" })

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, {
		main = "Vadose Rod",
		sub = "Ammurapi Shield",
		ammo = "Impatiens",
		head = { name = "Chironic Hat", augments = { 'STR+4', 'Mag. Acc.+13', '"Fast Cast"+1', 'Mag. Acc.+18 "Mag.Atk.Bns."+18' } },
		body = "Adamantite Armor",
		hands = "Regal Cuffs",
		legs = "Shedir Seraweels",
		feet = "Theo. Duckbills +3",
		neck = "Loricate Torque +1",
		waist = "Plat. Mog. Belt",
		left_ear = "Alabaster Earring",
		right_ear = { name = "Ebers Earring +1", augments = { 'System: 1 ID: 1676 Val: 0', 'Accuracy+14', 'Mag. Acc.+14', 'Damage taken-5%' } },
		left_ring = "Murky Ring",
		right_ring = "Defending Ring",
		back = { name = "Alaunus's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'HP+20', '"Fast Cast"+10', 'Damage taken-5%' } },
	})

	-- Regen Set
	sets.Midcast.Regen = { --~ Regen potency+66 Enh. duration+10 DT-52 Enh. skill+47 FC+14 Haste+23 MDT-5
		main = "Bolelabunga",
		sub = "Ammurapi Shield",
		goals = { waist = "Embla Sash", right_ear = "Etiolation Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Inyanga Tiara +2", --~ Regen potency+14 MDT-5 Haste+4
		body = "Piety Bliaut +3", --~ Regen potency+52 Haste+3
		hands = "Ebers Mitts +2", --~ DT-10 Haste+3
		legs = "Piety Pantaln. +3", --~ Enh. skill+26 Haste+5
		feet = "Theo. Duckbills +3", --~ Enh. duration+10 Enh. skill+21 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Alabaster Earring", --~ DT-5 Haste+5
		right_ear = "Malignance Earring", --~ FC+4
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Alaunus's Cape", --~ FC+10 DT-5
	}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = {
		main = { name = "Asclepius", augments = { 'Path: C' } },
		sub = "Genmei Shield",
		ammo = "Staunch Tathlum +1",
		head = "Null Masque",
		body = "Adamantite Armor",
		hands = "Ebers Mitts +2",
		legs = "Shedir Seraweels",
		feet = "Ebers Duckbills +2",
		neck = "Nodens Gorget",
		waist = "Siegel Sash",
		left_ear = "Alabaster Earring",
		right_ear = "Earthcry Earring",
		left_ring = "Stikini Ring +1",
		right_ring = "Stikini Ring +1",
		back = { name = "Alaunus's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'HP+20', '"Fast Cast"+10', 'Damage taken-5%' } },
	}

	sets.Midcast.Refresh = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA["Benediction"] = { body = "Piety Bliaut +3" }
	sets.JA["Divine Seal"] = {}
	sets.JA["Convert"] = {}
	sets.JA["Devotion"] = { head = "Piety Cap +3" }
	sets.JA["Martyr"] = { hands = "Piety Mitts +2" }
	sets.JA["Afflatus Solace"] = {}
	sets.JA["Afflatus Misery"] = {}
	sets.JA["Sacrosanctity"] = {}
	sets.JA["Asylum"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.aftercast
	-- ===================================================================================================================

	sets.WS = { --~ MND+177 WSD+28 Acc+349 Att+256 STR+155 TP Bonus+250 DA+19 DT-43
		goals = { neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = "Ishvara Earring", right_ring = "Epaminondas's Ring" },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Nyame Helm", --~ WSD+7 MND+26 Acc+47 Att+53 STR+26 DA+3
		body = "Nyame Mail", --~ WSD+9 MND+37 STR+42 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ MND+40 WSD+3 Acc+40 Att+41 STR+17 DA+2
		legs = "Nyame Flanchard", --~ MND+32 STR+47 WSD+3 Acc+40 Att+39 DA+2
		feet = "Nyame Sollerets", --~ MND+26 WSD+3 Acc+43 Att+39 STR+23 DT-7
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Regal Earring", --~ MND+10
		left_ring = "Ilabrat Ring", --~ Att+25
		right_ring = "Metamor. Ring +1", --~ MND+6
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}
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
	local equipSet = {}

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
	if not buffactive['Afflatus Solace'] and not buffactive['Afflatus Misery'] then
		add_to_chat(8, 'You are not in a stance')
	end
	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name, gain)
	local equipSet = {}

	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	local equipSet = {}

	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new, old)
	local equipSet = {}

	return equipSet
end

function pet_change_custom(pet, gain)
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
	if state.WeaponMode.value == 'Fishing' then
		disable('ammo')
	else
		enable('ammo')
	end
end

--Function used to automate Job Ability use - Checked first
function check_buff_JA()
	local buff = 'None'
	return buff
end

--Function used to automate Spell use
function check_buff_SP()
	local buff = 'None'
	return buff
end

-- Function is called when the job lua is unloaded
function user_file_unload()
	-- Unlock ammo so it isn't stuck after changing jobs while fishing
	enable('ammo')
end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
