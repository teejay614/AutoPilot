
--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "3"
MacroSet = "1"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Use "gs c food" to use the specified food item
Food = "Tropical Crepe"

--Set default mode (TP,ACC,DT). Naked wears nothing but your weapon, also while you cast
state.OffenseMode:options('TP','ACC','DT','PDL','SB','CRIT','Enspell','Naked')
state.OffenseMode:set('DT')

--Command to Lock Style and Set the correct macros
jobsetup (LockStylePallet,MacroBook,MacroSet)

--Modes for TP
state.WeaponMode:options('Savage Blade', 'Evisceration', 'Aeolian Edge', 'Black Halo', 'Enspell', 'Damage 1', 'Unlocked')
state.WeaponMode:set('Savage Blade')

-- Goal 2100 hp and 1300 MP

function get_sets()
	-- ============================================================================
	-- AMMO AND INSTRUMENTS
	-- ============================================================================

	--Default arrow to use
	Ammo.RA = "Beryllium Arrow"
	Ammo.ACC = "Beryllium Arrow"

	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.Weapons
	-- ===================================================================================================================

	--Set the weapon options.  This is set below in job customization section
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Crocea Mors), so 'Seraph Blade' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Seraph Blade'] = {
		main = { name = "Crocea Mors", augments = { 'Path: C' } },
		sub = "Daybreak",
	}

	-- Wishlist: not in your gear yet (Crocea Mors), so 'Sanguine Blade' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Sanguine Blade'] = {
		main = { name = "Crocea Mors", augments = { 'Path: C' } },
		sub = { name = "Demers. Degen +1", augments = { 'Path: A' } },
	}

	-- Wishlist: not in your gear yet (Crocea Mors), so 'Chant du Cygne' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Chant du Cygne'] = {
		main = { name = "Crocea Mors", augments = { 'Path: C' } },
		sub = { name = "Demers. Degen +1", augments = { 'Path: A' } },
	}

	sets.Weapons['Savage Blade'] = {
		main = "Naegling",
		sub = { name = "Demers. Degen +1", augments = { 'Path: A' } },
	}

	sets.Weapons['Evisceration'] = {
		main = "Tauret",
		sub = "Gleti's Knife",
	}

	sets.Weapons['Aeolian Edge'] = {
		main = "Tauret",
		sub = { name = "Demers. Degen +1", augments = { 'Path: A' } },
	}

	sets.Weapons['Black Halo'] = {
		main = "Maxentius",
		sub = "Gleti's Knife",
		goals = { sub = { name = "Machaera +2", augments = { 'TP Bonus +1000' } } },
	}

	-- Wishlist: not in your gear yet (Ullr), so 'Ullr' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Ullr'] = {
		range = "Ullr",
		ammo = "Beryllium Arrow",
	}

	sets.Weapons['Enspell'] = {
		main = "Ethereal Dagger",
		sub = "Qutrub Knife",
	}

	-- Hits for almost nothing, to keep an enemy alive, as in the assault Azure Ailments
	sets.Weapons['Damage 1'] = {
		main = "Qutrub Knife",
		sub = "Ethereal Dagger",
	}

	sets.Weapons['Unlocked'] = {
		main = "Naegling",
		sub = { name = "Demers. Degen +1", augments = { 'Path: A' } },
		goals = { main = { name = "Crocea Mors", augments = { 'Path: C' } } },
	}

	--Shield used when melee and not dual wield.
	sets.Weapons.Shield = { sub = "Sacro Bulwark" }

	sets.Weapons.Sleep = { sub = "Caliburnus" }

	-- No armor at all, so weak enemies can land their ailments on you. Your weapon comes from the weapon mode
	sets.Naked = {
		range = empty, ammo = empty,
		head = empty, body = empty, hands = empty, legs = empty, feet = empty,
		neck = empty, waist = empty, back = empty,
		left_ear = empty, right_ear = empty, left_ring = empty, right_ring = empty,
	}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.Idle
	-- ===================================================================================================================

	-- Standard Idle set with -DT,Refresh,Regen and movement gear
	sets.Idle = { --~ PDT-53 MDT-55 M.Eva+692 Refresh+4 Regain+4 DEF+767 MDB+35 Regen+6 HP+564 Eva+525
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, body = "Lethargy Sayon +3", hands = "Leth. Ganth. +3", waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Staunch Tathlum +1",
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Atrophy Tabard +3", priority = 2 }, --~ Refresh+3 M.Eva+100 MDB+8 DEF+146 HP+91 Eva+61
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.TP = sets.Idle
	sets.Idle.ACC = sets.Idle
	sets.Idle.DT = sets.Idle
	sets.Idle.PDL = sets.Idle
	sets.Idle.SB = sets.Idle
	sets.Idle.MEVA = sets.Idle
	sets.Idle.CRIT = sets.Idle
	sets.Idle.Enspell = sets.Idle
	sets.Idle.Resting = sets.Idle

	-- Set is only applied when sublimation is charging
	sets.Idle.Sublimation = set_combine(sets.Idle, {
		waist = "Embla Sash",  -- +3 Submlimation when active
	})

	-- Gear to swap out for Movement
	sets.Movement = {
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } },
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

	-- ===================================================================================================================
	--		sets.OffenseMode
	-- ===================================================================================================================

	-- 'TP','ACC','DT','PDL','SB','Enspell'
	sets.OffenseMode = { --~ Acc+304 Haste+54 STP+71 DA+17 DT-50 STR+126 DEX+188 PDL+17
		goals = { right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Anu Torque", --~ STP+7 Att+20
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+54 DT-50 STP+71 M.Eva+701 DA+17 STR+126 DEX+188
		goals = { right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Anu Torque", --~ STP+7 Att+20
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Murky Ring", --~ DT-10 Acc+4
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+405 Haste+40 STP+64 DT-50 STR+106 DEX+193 DA+7 PDL+17
		goals = { right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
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
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+54 DT-50 STP+71 M.Eva+701 DA+17 STR+126 DEX+188
		goals = { right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Anu Torque", --~ STP+7 Att+20
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Murky Ring", --~ DT-10 Acc+4
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, { --~ Acc+291 Haste+49 M.Eva+724 DT-50 STP+59 DA+28 MDB+32 STR+109
		goals = { right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = "Nyame Helm", --~ Acc+47 M.Eva+123 Haste+6 DT-7 DA+3 MDB+5
		body = "Malignance Tabard", --~ Acc+50 M.Eva+139 Haste+4 DT-9 STP+11 MDB+8
		hands = "Bunzi's Gloves", --~ Acc+41 M.Eva+112 DT-8 Haste+3 DA+8 MDB+7
		legs = "Malignance Tights", --~ Acc+50 Haste+9 M.Eva+150 DT-7 STP+10 MDB+7
		feet = "Malignance Boots", --~ Acc+50 M.Eva+150 Haste+3 DT-4 STP+9 MDB+5
		neck = "Anu Torque", --~ STP+7 Att+20
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	sets.OffenseMode.SB = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+48 STP+64 SB+16 DA+14 DT-50 STR+111 SB II+5
		goals = { hands = "Volte Mittens", legs = "Volte Tights", right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = "Sherida Earring", --~ SB II+5 DA+5 STP+5 STR+5 DEX+5
		right_ear = "Alabaster Earring", --~ Haste+5 DT-5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, { --~ Acc+305 Haste+54 STP+59 Crit+10 DEX+183 DT-49 DA+12 STR+124
		goals = { head = { name = "Blistering Sallet +1", augments = { "Path: A" } }, body = "Adamantite Armor", hands = "Leth. Ganth. +3", feet = "Thereoid Greaves", waist = "Reiki Yotai", right_ear = { name = "Leth. Earring +1", augments = { "System: 1 ID: 1676 Val: 0", "Accuracy+14", "Mag. Acc.+14", "\"Dbl.Atk.\"+5" } } },
		ammo = "Yetshila +1",
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 DEX+28 STR+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DEX+49 DT-9 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Odnowa Earring +1", --~ Acc+5 DT-3 STR+3 MDT-2
		left_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	-- To go for: Lethargy Sayon +3, Viti. Tights +3, Leth. Houseaux +3, Quanpur Necklace, Orpheus's Sash, Ullr
	sets.OffenseMode.Enspell = set_combine(sets.OffenseMode, {
		range = "Kaja Bow",
		head = "Malignance Chapeau",
		body = "Malignance Tabard",
		hands = "Aya. Manopolas +2",
		legs = "Malignance Tights",
		feet = "Malignance Boots",
		neck = "Null Loop",
		waist = "Null Belt",
		left_ear = "Malignance Earring",
		right_ear = "Leth. Earring +1",
		left_ring = "Freke Ring",
		right_ring = { name = "Metamor. Ring +1", augments = { 'Path: A' } },
		back = "Null Shawl",
	})

	sets.DualWield = {
		waist = "Reiki Yotai",
		left_ear = "Eabani Earring",
	}

	sets.Enspell = {}

	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		head = "Volte Cap",
		legs = "Volte Hose",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.Precast
	-- ===================================================================================================================

	-- Used for Magic Spells
	sets.Precast = {}

	-- 42% Fast Cast is needed on RDM (Fast Cast IX - 38%)
	-- 10% is Quick Magic limit
	sets.Precast.FastCast = { --~ FC+39 DT-22 HP+389 Haste+22
		goals = { body = { name = "Viti. Tabard +3", augments = { "Enhances \"Chainspell\" effect" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = { name = "Kaykaus Tights +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, waist = "Witful Belt", left_ear = "Etiolation Earring", right_ear = "Leth. Earring +1", left_ring = "Lebeche Ring" },
		ammo = "Impatiens",
		back = "Perimede Cape",
		head = { name = "Atrophy Chapeau +3", priority = 3 }, --~ FC+16 HP+64 Haste+6
		body = { name = "Taeon Tabard", priority = 2 }, --~ FC+4 HP+59 Haste+4
		hands = { name = "Nyame Gauntlets", priority = 5 }, --~ DT-7 HP+91 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = { name = "Nyame Sollerets", priority = 4 }, --~ DT-7 HP+68 Haste+3
		neck = { name = "Null Loop", priority = 1 }, --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Malignance Earring", --~ FC+4
		right_ear = { name = "Lethargy Earring", bag = "wardrobe4" }, --~ FC+7
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
	}  -- 50%+ total Fast Cast and 11% Quick Magic

	-- Used for Enhancing Magic
	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, { goals = sets.Precast.FastCast.goals })

	-- Used for Healing Magic
	sets.Precast.Cure = set_combine(sets.Precast.FastCast, { goals = sets.Precast.FastCast.goals })

	sets.Precast.RA = set_combine(sets.Precast, {
		ammo = Ammo.RA,
		waist = "Yemaya Belt",  -- 0 / 5
		right_ring = "Crepuscular Ring",  -- 3
	})

	-- Flurry
	sets.Precast.RA.Flurry = set_combine(sets.Precast.RA, {})

	-- Flurry II
	sets.Precast.RA.Flurry_II = set_combine(sets.Precast.RA.Flurry, {})

	sets.Precast.BlueMagic = set_combine(sets.Precast.FastCast, {})

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	sets.Saboteur = { hands = "Leth. Ganth. +3" }

	-- ===================================================================================================================
	--		sets.midcast
	-- ===================================================================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	sets.Midcast.Utsusemi = set_combine(sets.Midcast, {})

	-- Ranged Attack Gear (Normal Midshot)
	sets.Midcast.RA = set_combine(sets.Midcast, { --~ R.Acc+394 STP+72 AGI+190 Crit+10 PDL+20 DT-51
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, body = "Lethargy Sayon +3", hands = "Leth. Ganth. +3", waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Malignance Chapeau", --~ R.Acc+50 AGI+33 STP+8 PDL+3 DT-6
		body = { name = "Malignance Tabard", priority = 3 }, --~ R.Acc+50 AGI+42 STP+11 PDL+6 DT-9
		hands = { name = "Malignance Gloves", priority = 2 }, --~ R.Acc+50 STP+12 AGI+24 PDL+4 DT-5
		legs = "Malignance Tights", --~ R.Acc+50 AGI+42 STP+10 PDL+5 DT-7
		feet = "Malignance Boots", --~ R.Acc+50 AGI+49 STP+9 PDL+2 DT-4
		neck = { name = "Null Loop", priority = 1 }, --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5
		right_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ STP+10 Crit+10
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	-- Ranged Attack Gear (High Accuracy Midshot)
	sets.Midcast.RA.ACC = set_combine(sets.Midcast.RA, { --~ R.Acc+404 AGI+190 STP+68 PDL+20 DT-51
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, body = "Lethargy Sayon +3", hands = "Leth. Ganth. +3", waist = "Carrier's Sash", left_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = Ammo.ACC,
		head = "Malignance Chapeau", --~ R.Acc+50 AGI+33 STP+8 PDL+3 DT-6
		body = { name = "Malignance Tabard", priority = 3 }, --~ R.Acc+50 AGI+42 STP+11 PDL+6 DT-9
		hands = { name = "Malignance Gloves", priority = 2 }, --~ R.Acc+50 AGI+24 STP+12 PDL+4 DT-5
		legs = "Malignance Tights", --~ R.Acc+50 AGI+42 STP+10 PDL+5 DT-7
		feet = "Malignance Boots", --~ R.Acc+50 AGI+49 STP+9 PDL+2 DT-4
		neck = { name = "Null Loop", priority = 1 }, --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ R.Acc+10 STP+6
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	-- Ranged Attack Gear (Physical Damage Limit)
	sets.Midcast.RA.PDL = set_combine(sets.Midcast.RA, {})

	-- Ranged Attack Gear (Critical Build)
	sets.Midcast.RA.CRIT = set_combine(sets.Midcast.RA, {})

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {}

	-- Cure Set
	sets.Midcast.Cure = { --~ Cure+45 MND+216 DT-50 VIT+140 Haste+29 Cure II+1 Healing skill+17 Conserve MP+9
		goals = { head = { name = "Kaykaus Mitra +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, body = { name = "Kaykaus Bliaut +1", augments = { "MP+80", "\"Cure\" potency +6%", "\"Conserve MP\"+7" } }, hands = { name = "Kaykaus Cuffs +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, legs = { name = "Kaykaus Tights +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, feet = { name = "Kaykaus Boots +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, waist = "Sacro Cord", left_ear = "Etiolation Earring" },
		ammo = "Staunch Tathlum +1",
		head = { name = "Null Masque", priority = 4 }, --~ MND+50 VIT+50 DT-10 Haste+10
		body = { name = "Bunzi's Robe", priority = 2 }, --~ Cure+15 MND+43 DT-10 VIT+23 Haste+3
		hands = { name = "Telchine Gloves", priority = 1 }, --~ Cure+10 MND+33 VIT+23 Haste+3
		legs = { name = "Atrophy Tights +3", priority = 3 }, --~ Cure+12 MND+39 Healing skill+17 VIT+22 Haste+5
		feet = "Bunzi's Sabots", --~ MND+33 DT-6 VIT+12 Haste+3
		neck = "Elite Royal Collar", --~ DT-5 VIT+10
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = "Malignance Earring", --~ MND+8 FC+4
		right_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 Haste+5
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	}  -- 50% Cure I, 16% Cure II

	sets.Midcast.Curaga = set_combine(sets.Midcast.Cure, { goals = sets.Midcast.Cure.goals })

	-- Regen
	sets.Midcast.Regen = { feet = { name = "Bunzi's Sabots", augments = { 'Path: A' } } }

	-- Enhancing Duration on SELF
	sets.Midcast.Enhancing = { --~ Enh. duration+77 Enh. skill+46 DT-50 FC+17 Haste+26
		sub = "Ammurapi Shield",
		goals = { body = { name = "Viti. Tabard +3", augments = { "Enhances \"Chainspell\" effect" } }, feet = "Leth. Houseaux +3", neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = "Embla Sash", left_ear = "Etiolation Earring", right_ear = "Leth. Earring +1", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Staunch Tathlum +1",
		head = { name = "Bunzi's Hat", priority = 1 }, --~ FC+10 DT-7 Haste+6
		body = { name = "Malignance Tabard", priority = 2 }, --~ DT-9 Haste+4
		hands = "Atrophy Gloves +3", --~ Enh. duration+20 Haste+3
		legs = { name = "Atrophy Tights +3", priority = 3 }, --~ Enh. skill+21 Haste+5
		feet = "Leth. Houseaux +1", --~ Enh. duration+30 Enh. skill+25 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 Haste+5
		right_ear = { name = "Lethargy Earring", bag = "wardrobe4" }, --~ Enh. duration+7 FC+7
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Sucellos's Cape", --~ Enh. duration+20
	}  -- 150% Duration

	-- Enhancing Duration on OTHERS
	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {
		head = "Leth. Chappel +3",
		body = "Lethargy Sayon +3",
		legs = "Leth. Fuseau +3",
	})

	-- Spells that require SKILL - RDM only needs 500 or more except Temper II
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+62 Enh. duration+57 DT-51 Haste+26 FC+7
		sub = "Ammurapi Shield",
		goals = { body = { name = "Viti. Tabard +3", augments = { "Enhances \"Chainspell\" effect" } }, hands = { name = "Viti. Gloves +3", augments = { "Enhancing Magic duration" } }, feet = "Leth. Houseaux +3", neck = "Incanter's Torque", waist = "Olympus Sash", right_ear = "Mimir Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = "Malignance Tabard", --~ DT-9 Haste+4
		hands = "Bunzi's Gloves", --~ DT-8 Haste+3
		legs = "Atrophy Tights +3", --~ Enh. skill+21 Haste+5
		feet = "Leth. Houseaux +1", --~ Enh. skill+25 Enh. duration+30 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Alabaster Earring", --~ DT-5 Haste+5
		right_ear = { name = "Lethargy Earring", bag = "wardrobe4" }, --~ Enh. duration+7 FC+7
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Sucellos's Cape", --~ Enh. duration+20
	})

	-- used to boost Gain Spells
	sets.Midcast.Enhancing.Gain = set_combine(sets.Midcast.Enhancing, {
		hands = { name = "Viti. Gloves +3", augments = { 'Enhancing Magic duration' } },
	})

	-- Elemental
	sets.Midcast.Enhancing.Elemental = set_combine(sets.Midcast.Enhancing, {})

	-- Status
	sets.Midcast.Enhancing.Status = set_combine(sets.Midcast.Enhancing, {})

	-- Blue Magic
	sets.Midcast.BlueMagic = {}
	sets.Midcast.BlueMagic.Skill = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Nuke = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Healing = set_combine(sets.Midcast.Cure, {})
	sets.Midcast.BlueMagic.ACC = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Enmity = set_combine(sets.Enmity, {})

	-- Enfeebling
	sets.Midcast.Enfeebling = { --~ M.Acc+365 MND+213 INT+190 Enf. skill+34 DT-50
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, hands = "Leth. Ganth. +3", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Regal Gem",
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Atrophy Tabard +3", --~ M.Acc+55 MND+43 Enf. skill+21 INT+43
		hands = "Bunzi's Gloves", --~ M.Acc+41 MND+47 INT+34 DT-8
		legs = "Chironic Hose", --~ M.Acc+20 MND+29 Enf. skill+13 INT+42
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ MND+10 INT+10
		right_ear = "Malignance Earring", --~ M.Acc+10 MND+8 INT+8
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- Skill Based ('Dispel','Aspir','Aspir II','Aspir III','Drain','Drain II','Drain III','Frazzle','Frazzle II','Stun','Poison','Poison II','Poisonga')
	sets.Midcast.Enfeebling.MACC = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+365 MND+213 INT+190 Enf. skill+34 DT-50
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, hands = "Leth. Ganth. +3", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Atrophy Tabard +3", --~ M.Acc+55 Enf. skill+21 INT+43 MND+43
		hands = "Bunzi's Gloves", --~ M.Acc+41 MND+47 INT+34 DT-8
		legs = "Chironic Hose", --~ M.Acc+20 INT+42 Enf. skill+13 MND+29
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ INT+10 MND+10
		right_ear = "Malignance Earring", --~ M.Acc+10 INT+8 MND+8
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Potency Basted ('Paralyze','Paralyze II','Slow','Slow II','Addle','Addle II','Distract','Distract II','Distract III','Frazzle III','Blind','Blind II')
	sets.Midcast.Enfeebling.Potency = set_combine(sets.Midcast.Enfeebling, { --~ MND+205 M.Acc+272 Enf. effect+24 INT+184 Enf. skill+13 DT-50
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, body = "Lethargy Sayon +3", hands = "Leth. Ganth. +3", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Regal Gem",
		head = "Null Masque", --~ MND+50 M.Acc+50 INT+28 DT-10
		body = "Lethargy Sayon +1", --~ Enf. effect+14 MND+35 M.Acc+27 INT+37
		hands = "Bunzi's Gloves", --~ MND+47 M.Acc+41 INT+34 DT-8
		legs = "Chironic Hose", --~ MND+29 Enf. skill+13 INT+42 M.Acc+20
		feet = "Nyame Sollerets", --~ M.Acc+40 MND+26 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ MND+8 M.Acc+10 INT+8
		right_ear = "Regal Earring", --~ MND+10 INT+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Sucellos's Cape", --~ Enf. effect+10
	})

	-- Duration Based ('Sleep','Sleep II','Sleepga','Sleepga II','Diaga','Dia','Dia II','Dia III','Bio','Bio II','Bio III','Silence','Gravity','Gravity II','Inundation','Break','Breakaga', 'Bind', 'Bind II')
	sets.Midcast.Enfeebling.Duration = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+390 MND+231 INT+195 Enf. duration+10 Enf. skill+21 DT-50
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, hands = "Regal Cuffs", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", right_ring = "Stikini Ring +1" },
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Atrophy Tabard +3", --~ M.Acc+55 MND+43 Enf. skill+21 INT+43
		hands = "Bunzi's Gloves", --~ M.Acc+41 MND+47 INT+34 DT-8
		legs = "Slate Slops", --~ M.Acc+50 MND+48 INT+48 DT-6
		feet = "Bunzi's Sabots", --~ M.Acc+41 MND+33 INT+32 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ MND+10 INT+10
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		neck = "Nodens Gorget",
		waist = "Siegel Sash",
		left_ear = "Earthcry Earring",
	})

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, {
		head = "Amalric Coif +1",
		hands = "Regal Cuffs",
	})

	-- Spells that require SKILL - RDM only needs +500 skill except Temper II
	sets.Midcast["Temper II"] = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+69 Enh. duration+37 DT-51 Haste+26 FC+7
		goals = { body = { name = "Viti. Tabard +3", augments = { "Enhances \"Chainspell\" effect" } }, hands = { name = "Viti. Gloves +3", augments = { "Enhancing Magic duration" } }, feet = "Leth. Houseaux +3", neck = "Incanter's Torque", waist = "Olympus Sash", left_ear = "Mimir Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		ammo = "Psilomene",
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = "Malignance Tabard", --~ DT-9 Haste+4
		hands = "Bunzi's Gloves", --~ DT-8 Haste+3
		legs = "Atrophy Tights +3", --~ Enh. skill+21 Haste+5
		feet = "Leth. Houseaux +1", --~ Enh. skill+25 Enh. duration+30 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Alabaster Earring", --~ DT-5 Haste+5
		right_ear = { name = "Lethargy Earring", bag = "wardrobe4" }, --~ Enh. duration+7 FC+7
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	})  -- Max Enhancing 672

	sets.Midcast["Diaga"] = set_combine(sets.Midcast.Enfeebling, sets.TreasureHunter)
	sets.Midcast["Dispelga"] = set_combine(sets.Midcast.Enfeebling, sets.TreasureHunter)

	sets.Midcast.Refresh = set_combine(sets.Midcast.Enhancing, {
		head = "Amalric Coif +1",
		body = "Atrophy Tabard +3",
		legs = "Leth. Fuseau +3",
	})

	sets.Midcast.Phalanx = set_combine(sets.Midcast.Enhancing.Skill, { goals = sets.Midcast.Enhancing.Skill.goals })

	sets.Midcast.Dark = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+380 INT+195 Drain+10 Dark skill+10 DT-52
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, hands = "Leth. Ganth. +3", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Bunzi's Gloves", --~ M.Acc+41 INT+34 DT-8
		legs = "Slate Slops", --~ M.Acc+50 INT+48 DT-6
		feet = "Bunzi's Sabots", --~ M.Acc+41 INT+32 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Dark.MACC = set_combine(sets.Midcast.Enfeebling.MACC, { --~ M.Acc+380 INT+195 Drain+10 Dark skill+10 DT-52
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, hands = "Leth. Ganth. +3", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Bunzi's Gloves", --~ M.Acc+41 INT+34 DT-8
		legs = "Slate Slops", --~ M.Acc+50 INT+48 DT-6
		feet = "Bunzi's Sabots", --~ M.Acc+41 INT+32 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Crep. Earring", --~ M.Acc+10
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Dark.Absorb = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+367 INT+198 made for Absorb Drain+10 Dark skill+10 DT-50
		goals = { head = { name = "Viti. Chapeau +4", augments = { "Enfeebling Magic duration", "Magic Accuracy" } }, hands = "Leth. Ganth. +3", feet = { name = "Vitiation Boots +3", augments = { "Immunobreak Chance" } }, neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, right_ear = "Snotra Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Bunzi's Robe", --~ M.Acc+41 INT+48 DT-10
		hands = "Bunzi's Gloves", --~ M.Acc+41 INT+34 DT-8
		legs = "Slate Slops", --~ M.Acc+50 INT+48 DT-6
		feet = "Bunzi's Sabots", --~ M.Acc+41 INT+32 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Kishar Ring", --~ made for Absorb M.Acc+5
		right_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast.Nuke = { --~ M.Acc+356 MAB+176 INT+219 M.Dmg+124 DT-51
		sub = "Ammurapi Shield",
		goals = { head = "Leth. Chappel +3", body = "Lethargy Sayon +3", hands = "Leth. Ganth. +3", legs = "Leth. Fuseau +3", feet = "Leth. Houseaux +3", neck = "Mizu. Kubikazari", waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, right_ring = "Freke Ring" },
		ammo = { name = "Ghastly Tathlum +1", augments = { 'Path: A' } },
		head = "Jhakri Coronal +2", --~ M.Acc+44 MAB+41 INT+36
		body = "Bunzi's Robe", --~ M.Acc+41 INT+48 MAB+30 M.Dmg+31 DT-10
		hands = "Bunzi's Gloves", --~ M.Acc+41 MAB+30 INT+34 M.Dmg+31 DT-8
		legs = "Bunzi's Pants", --~ M.Acc+41 INT+51 MAB+30 M.Dmg+31 DT-9
		feet = "Bunzi's Sabots", --~ M.Acc+41 MAB+30 INT+32 M.Dmg+31 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Regal Earring", --~ MAB+7 INT+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Ayanmo Ring", --~ M.Acc+6 DT-3
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.Midcast.Burst = set_combine(sets.Midcast.Nuke, { --~ M.Acc+381 INT+220 MAB+135 MB+43 M.Dmg+124 Elemental skill+17 DT-51
		goals = { head = "Leth. Chappel +3", body = "Lethargy Sayon +3", hands = "Leth. Ganth. +3", legs = "Leth. Fuseau +3", feet = "Leth. Houseaux +3", neck = "Mizu. Kubikazari", waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, left_ring = "Mujin Band", right_ring = "Freke Ring" },
		head = "Atrophy Chapeau +3", --~ M.Acc+54 INT+37 MB+10 Elemental skill+17
		body = "Bunzi's Robe", --~ M.Acc+41 INT+48 MAB+30 MB+10 M.Dmg+31 DT-10
		hands = "Bunzi's Gloves", --~ M.Acc+41 MAB+30 INT+34 MB+8 M.Dmg+31 DT-8
		legs = "Bunzi's Pants", --~ M.Acc+41 INT+51 MAB+30 MB+9 M.Dmg+31 DT-9
		feet = "Bunzi's Sabots", --~ M.Acc+41 MAB+30 INT+32 MB+6 M.Dmg+31 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Regal Earring", --~ MAB+7 INT+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Ayanmo Ring", --~ M.Acc+6 DT-3
		back = "Null Shawl", --~ M.Acc+50
	})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.JA
	-- ===================================================================================================================

	-- Job Abilities
	sets.JA = {}

	sets.JA["Chainspell"] = {
		body = { name = "Viti. Tabard +3", augments = { 'Enhances "Chainspell" effect' } },
	}

	sets.JA["Saboteur"] = {}
	sets.JA["Spontaneity"] = {}
	sets.JA["Stymie"] = {}
	sets.JA["Convert"] = {}
	sets.JA["Composure"] = {}

	-- Dancer JA Section
	sets.Flourish = set_combine(sets.Idle.DT, {})

	sets.Jig = set_combine(sets.Idle.DT, {})

	sets.Step = set_combine(sets.OffenseMode.DT, { --~ Acc+405 Haste+40 STP+64 DT-50 STR+106 DEX+193 DA+7 PDL+17
		goals = { right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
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
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.Samba = set_combine(sets.Idle.DT, {})

	-------------------------------------------------------------------------------
	-- Waltz Potency gear caps at 50%, while Waltz received potency caps at 30%. --
	-------------------------------------------------------------------------------
	sets.Waltz = set_combine(sets.OffenseMode.DT, { --~ CHR+185 VIT+194 DT-53 HP+623
		goals = { legs = "Dashing Subligar", right_ear = "Leth. Earring +1", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1" },
		head = "Null Masque", --~ CHR+28 VIT+50 DT-10 HP+100
		body = "Nyame Mail", --~ CHR+35 VIT+42 DT-9 HP+136
		hands = "Nyame Gauntlets", --~ CHR+24 VIT+44 DT-7 HP+91
		legs = "Nyame Flanchard", --~ CHR+24 VIT+30 DT-8 HP+114
		feet = "Atro. Boots +3", --~ CHR+44 VIT+20 HP+82
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Regal Earring", --~ CHR+10
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Metamor. Ring +1", --~ CHR+6
		back = "Solemnity Cape", --~ DT-4
	})  -- 10% Potency

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.WS
	-- ===================================================================================================================

	sets.WS = { --~ WSD+28 Acc+334 STR+179 Att+257 TP Bonus+250 DA+28 DT-36 TA+2
		goals = { feet = "Leth. Houseaux +3", neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, right_ear = "Leth. Earring +1", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		ammo = { name = "Coiste Bodhar", augments = { 'Path: A' } },
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Atrophy Gloves +3", --~ WSD+6 Acc+53 STR+21 Att+30
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 Att+39 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Sherida Earring", --~ DA+5 STR+5
		left_ring = "Ilabrat Ring", --~ Att+25
		right_ring = "Begrudging Ring", --~ Acc+7 Att+7
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+430 DEX+168 WSD+13 TP Bonus+250 STR+121 Att+108
		goals = { feet = "Leth. Houseaux +3", neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, right_ear = "Leth. Earring +1", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Malignance Tabard", --~ Acc+50 DEX+49 STR+19
		hands = "Atrophy Gloves +3", --~ Acc+53 DEX+43 WSD+6 STR+21 Att+30
		legs = "Atrophy Tights +3", --~ Acc+49 STR+35
		feet = "Atro. Boots +3", --~ Acc+56 DEX+21 STR+20
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		right_ring = "Lehko's Ring", --~ DEX+10
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.PDL = set_combine(sets.WS, { --~ WSD+25 Acc+341 STR+160 TP Bonus+250 PDL+5 DA+26 DT-45 TA+4
		goals = { feet = "Leth. Houseaux +3", neck = { name = "Dls. Torque +2", augments = { "Path: A" } }, right_ear = "Leth. Earring +1", left_ring = "Sroda Ring", right_ring = "Sroda Ring" },
		ammo = "Crepuscular Pebble",
		head = "Nyame Helm", --~ WSD+7 Acc+47 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Acc+40 DA+5 DT-9
		hands = "Atrophy Gloves +3", --~ WSD+6 Acc+53 STR+21
		legs = "Malignance Tights", --~ PDL+5 Acc+50 STR+28 DT-7
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Sherida Earring", --~ DA+5 STR+5
		left_ring = "Hetairoi Ring", --~ TA+2
		right_ring = "Murky Ring", --~ DT-10 Acc+4
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.WSD = set_combine(sets.WS, {
		ammo = "Oshasha's Treatise",
		left_ear = "Ishvara Earring",
	})

	sets.WS.MAB = set_combine(sets.WS, { --~ MAB+178 M.Acc+298 WSD+27 TP Bonus+250 INT+178 STR+143 DEX+126 M.Dmg+10
		goals = { feet = "Leth. Houseaux +3", waist = "Orpheus's Sash", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		ammo = "Oshasha's Treatise",
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 INT+28 STR+26 DEX+25
		body = "Egbesu Frock", --~ MAB+30 WSD+10 M.Acc+45 INT+45 DEX+33 STR+30
		hands = "Nyame Gauntlets", --~ MAB+30 M.Acc+40 WSD+3 INT+28 DEX+42 STR+17
		legs = "Nyame Flanchard", --~ MAB+30 M.Acc+40 WSD+3 INT+44 STR+47
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 WSD+3 INT+25 DEX+26 STR+23
		neck = "Sanctity Necklace", --~ MAB+10 M.Acc+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Moonshade Earring", --~ TP Bonus+250
		right_ear = "Malignance Earring", --~ MAB+8 M.Acc+10 INT+8
		left_ring = "Jhakri Ring", --~ MAB+3 M.Acc+6
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.WS.CRIT = set_combine(sets.WS, { --~ Acc+366 STR+171 DEX+143 Att+211 WSD+25 Crit+10 DA+22 TP Bonus+250
		goals = { head = { name = "Blistering Sallet +1", augments = { "Path: A" } }, feet = "Leth. Houseaux +3", neck = "Fotia Gorget", waist = "Fotia Belt", right_ear = "Leth. Earring +1", left_ring = "Sroda Ring" },
		ammo = "Yetshila +1",
		head = "Nyame Helm", --~ Acc+47 Att+53 STR+26 DEX+25 WSD+7 DA+3
		body = "Nyame Mail", --~ Acc+40 STR+42 WSD+9 Att+53 DEX+24 DA+5
		hands = "Atrophy Gloves +3", --~ Acc+53 DEX+43 STR+21 WSD+6 Att+30
		legs = "Nyame Flanchard", --~ Acc+40 STR+47 Att+39 WSD+3 DA+2 DT-8
		feet = "Atro. Boots +3", --~ Acc+56 DEX+21 STR+20
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Ilabrat Ring", --~ Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.RA = set_combine(sets.WS, {})

	sets.WS.SB = sets.Subtle_Blow

	sets.WS["Seraph Blade"] = set_combine(sets.WS.MAB, { --~ MAB+178 M.Acc+298 WSD+27 MND+177 TP Bonus+250 STR+143 M.Dmg+10
		goals = { feet = "Leth. Houseaux +3", waist = "Orpheus's Sash", left_ring = "Sroda Ring", right_ring = "Weather. Ring" },
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 MND+26 STR+26
		body = "Egbesu Frock", --~ MAB+30 WSD+10 MND+45 M.Acc+45 STR+30 M.Dmg+10
		hands = "Nyame Gauntlets", --~ MAB+30 MND+40 M.Acc+40 WSD+3 STR+17
		legs = "Nyame Flanchard", --~ MAB+30 STR+47 M.Acc+40 MND+32 WSD+3
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 MND+26 WSD+3 STR+23
		neck = "Sanctity Necklace", --~ MAB+10 M.Acc+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Moonshade Earring", --~ TP Bonus+250
		right_ear = "Malignance Earring", --~ MAB+8 M.Acc+10 MND+8
		left_ring = "Jhakri Ring", --~ MAB+3 M.Acc+6
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.WS["Sanguine Blade"] = set_combine(sets.WS.MAB, { --~ MAB+185 MND+193 M.Acc+289 WSD+27 STR+143 M.Dmg+10
		goals = { head = "Pixie Hairpin +1", feet = "Leth. Houseaux +3", waist = "Orpheus's Sash", left_ring = "Sroda Ring", right_ring = "Archon Ring" },
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 MND+26 STR+26
		body = "Egbesu Frock", --~ MAB+30 WSD+10 MND+45 M.Acc+45 STR+30 M.Dmg+10
		hands = "Nyame Gauntlets", --~ MAB+30 MND+40 M.Acc+40 WSD+3 STR+17
		legs = "Nyame Flanchard", --~ MAB+30 MND+32 STR+47 M.Acc+40 WSD+3
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 MND+26 WSD+3 STR+23
		neck = "Sanctity Necklace", --~ MAB+10 M.Acc+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Malignance Earring", --~ MAB+8 MND+8 M.Acc+10
		right_ear = "Regal Earring", --~ MAB+7 MND+10
		left_ring = "Jhakri Ring", --~ MAB+3 M.Acc+6
		right_ring = "Metamor. Ring +1", --~ MND+6 M.Acc+1
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.WS["Aeolian Edge"] = set_combine(sets.WS.MAB, { --~ MAB+178 M.Acc+278 WSD+27 INT+188 TP Bonus+250 DEX+136 M.Dmg+10
		goals = { feet = "Leth. Houseaux +3", waist = "Orpheus's Sash", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 INT+28 DEX+25
		body = "Egbesu Frock", --~ MAB+30 WSD+10 INT+45 M.Acc+45 DEX+33 M.Dmg+10
		hands = "Nyame Gauntlets", --~ MAB+30 DEX+42 M.Acc+40 INT+28 WSD+3
		legs = "Nyame Flanchard", --~ MAB+30 INT+44 M.Acc+40 WSD+3
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 DEX+26 INT+25 WSD+3
		neck = "Sibyl Scarf", --~ MAB+10 INT+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Moonshade Earring", --~ TP Bonus+250
		right_ear = "Malignance Earring", --~ MAB+8 M.Acc+10 INT+8
		left_ring = "Jhakri Ring", --~ MAB+3 M.Acc+6
		right_ring = "Lehko's Ring", --~ DEX+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.WS["Red Lotus Blade"] = sets.WS.MAB

	sets.WS["Chant du Cygne"] = sets.WS.CRIT

	sets.WS["Savage Blade"] = sets.WS.WSD

	sets.WS["Black Halo"] = sets.WS.WSD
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

-- In the gear mode Naked this goes over everything else. No shield either, because it would help you resist
local function naked(equipSet)
	if state.OffenseMode.value ~= 'Naked' then return equipSet end
	local bare = set_combine(sets.Naked, sets.Weapons[state.WeaponMode.value] or {})
	if not DualWield then bare.sub = empty end
	return bare
end

-- Augment basic equipment sets
function precast_custom(spell)
	local equipSet = {}

	return naked(equipSet)
end

-- Augment basic equipment sets
function midcast_custom(spell)
	local equipSet = {}
	if buffactive['Saboteur'] and spell.skill == 'Enfeebling Magic' then
		equipSet = sets.Saboteur
	end
	return naked(equipSet)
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

	return naked(equipSet)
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

--Function used to automate Job Ability use
function check_buff_JA()
	local buff = 'None'

	return buff
end

--Function used to automate Spell use
function check_buff_SP()
	local buff = 'None'

	return buff
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
