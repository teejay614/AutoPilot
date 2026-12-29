--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "19"
MacroSet = "1"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Use "gs c food" to use the specified food item
Food = "Tropical Crepe"

--Set default mode (TP,ACC,DT)
state.OffenseMode:options('TP','ACC','DT','PDT','MEVA')
state.OffenseMode:set('DT')

--Command to Lock Style and Set the correct macros
jobsetup (LockStylePallet,MacroBook,MacroSet)

--Weapon Modes
state.WeaponMode:options('Mpaca', 'Unlocked', 'Locked')
state.WeaponMode:set('Unlocked')

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	--Set the weapon options.  This is set below in job customization section
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Musa), so 'Musa' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Musa'] = {
		main = { name = "Musa", augments = { 'Path: C' } },
		sub = "Enki Strap",
	}

	sets.Weapons['Mpaca'] = {
		main = { name = "Mpaca's Staff", augments = { 'Path: A' } },
		sub = "Enki Strap",
	}

	sets.Weapons['Unlocked'] = {
		main = "Mpaca's Staff",
		sub = "Enki Strap",
		goals = { main = { name = "Musa", augments = { 'Path: C' } } },
	}

	sets.Weapons.Shield = {
		main = "Daybreak",
		sub = "Genmei Shield",
	}

	sets.Weapons.Sleep = { main = "Opashoro" }

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard idle set
	sets.Idle = { --~ DT-50 M.Eva+735 Refresh+6 Regain+4 DEF+748 MDB+41 Regen+6 HP+534 Eva+547
		main = { name = "Mpaca's Staff", augments = { 'Path: A' } },
		sub = "Enki Strap",
		-- What this set was made of and you may get later: worn once you own it and it is better
		goals = { head = "Arbatel Bonnet +3", body = "Arbatel Gown +3", legs = "Arbatel Pants +3", feet = { name = "Chironic Slippers", augments = { 'CHR+4', 'Attack+21', '"Refresh"+2', 'Mag. Acc.+19 "Mag.Atk.Bns."+19' } }, waist = "Carrier's Sash", right_ear = "Etiolation Earring", left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" }, right_ring = { name = "Stikini Ring +1", bag = "wardrobe2" }, back = { name = "Lugh's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'Mag. Evasion+10', '"Fast Cast"+10', 'Damage taken-5%' } } },
		ammo = "Staunch Tathlum +1", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 M.Eva+100 Refresh+1 Regain+2 DEF+138 MDB+8
		body = { name = "Agwu's Robe", priority = 1 }, --~ M.Eva+123 Refresh+3 DEF+154 MDB+9 HP+61 Eva+83
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 M.Eva+112 DEF+142 MDB+4 HP+91 Eva+80
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 M.Eva+150 DEF+122 MDB+5 HP+68 Eva+119
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ M.Eva+30 MDB+3 Regen+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 DEF+10 HP+100
		right_ear = "Lugalbanda Earring", --~ M.Eva+10 DEF+3 MDB+5
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	-- 'TP','PDL','ACC','DT','PDT','MEVA'
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})

	sets.Idle.MEVA = set_combine(sets.Idle, {
		neck = "Warder's Charm +1",
		waist = "Carrier's Sash",
	})

	-- Set is only applied when sublimation is charging
	sets.Idle.Sublimation = set_combine(sets.Idle, {
		head = "Acad. Mortar. +3",  -- +4 Submlimation when active
		waist = "Embla Sash",  -- +3 Submlimation when active
		neck = "Loricate Torque +1",
		back = "Solemnity Cape",
		right_ring = "Defending Ring",
	})

	-- Set to swap into when player is moving
	sets.Movement = { right_ring = "Shneddick Ring", feet = "Herald's Gaiters" }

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

	-- Sets are used for when player is engaged
	sets.OffenseMode = { --~ Acc+319 Haste+34 DA+25 STP+26 STR+163 DT-52 Att+173 DEX+133
		goals = { head = "Arbatel Bonnet +3", body = "Arbatel Gown +3", legs = "Arbatel Pants +3", waist = "Grunfeld Rope", right_ear = "Telos Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 PDL+3 STR+3
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Nyame Mail", --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Petrov Ring", --~ STP+5 DA+1 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+378 Haste+34 STP+22 DT-54 STR+145 DA+11 DEX+149 REGAIN+2
		goals = { head = "Arbatel Bonnet +3", body = "Arbatel Gown +3", legs = "Arbatel Pants +3", waist = "Grunfeld Rope", right_ear = "Telos Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
		ammo = "Oshasha's Treatise", --~ Acc+5 Att+5
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Egbesu Frock", --~ Acc+45 Haste+3 STR+30 DT-7 DEX+33
		hands = "Nyame Gauntlets", --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, {})

	-- Set to use when Dual Wielding
	sets.DualWield = {}

	-- Set used to tag treasure hunger
	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		head = "Volte Cap",
		legs = "Volte Hose",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	-- Set to use when casting spells (sent with Mid-Cast packet - only concern is HP/MP and Fastcast)
	sets.Precast = {}

	sets.Precast.FastCast = {
		-- 10 FC from Musa staff
		main = { name = "Musa", augments = { 'Path: C' } },
		sub = "Clerisy Strap +1",
		ammo = "Impatiens",  -- Quick Magic
		head = { name = "Peda. M.Board +3", augments = { 'Enh. "Altruism" and "Focalization"' } },  -- 13% Grimoire, 6% Haste
		body = "Pinga Tunic +1",  -- 15% FC, Haste
		hands = "Acad. Bracers +3",  -- 9% FC, 3% Haste
		legs = "Pinga Pants +1",  -- 13% FC, 5% Haste
		feet = "Acad. Loafers +3",  -- 12% Grimoire, 3% Haste
		neck = "Voltsurge Torque",  -- 4% FC
		waist = "Witful Belt",  -- 3% FC and 3 Quick Magic
		left_ear = "Malignance Earring",  -- 4% FC
		right_ear = "Etiolation Earring",  -- 1% FC
		left_ring = "Weather. Ring",  -- 5% FC 3 Quick Magic
		right_ring = "Lebeche Ring",  -- 2 Quick Magic
		back = { name = "Lugh's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'Mag. Evasion+10', '"Fast Cast"+10', 'Damage taken-5%' } },  -- 10% FC
	}  -- 80 Fastcast, and 25% Grimoire all in one

	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, {})

	sets.Precast.Cure = set_combine(sets.Precast.FastCast, {})

	sets.Precast.Healing = set_combine(sets.Precast.FastCast, {})

	-- Swaps for Grimoire Fast Cast (Should be over 80% FC)
	sets.Precast.Grimoire = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	-- ===================================================================================================================
	--		sets.midcast
	-- ===================================================================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, {})

	-- Cure Set
	sets.Midcast.Cure = { --~ Cure+33 MND+211 DT-51 VIT+154 Haste+29 Cure II+1 Conserve MP+9 FC+5
		main = { name = "Musa", augments = { 'Path: C' } },
		sub = "Enki Strap",
		goals = { ammo = "Hasty Pinion +1", head = "Arbatel Bonnet +3", body = { name = "Kaykaus Bliaut +1", augments = { "MP+80", "\"Cure\" potency +6%", "\"Conserve MP\"+7" } }, hands = { name = "Kaykaus Cuffs +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, legs = { name = "Kaykaus Tights +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, feet = { name = "Kaykaus Boots +1", augments = { "MP+80", "\"Cure\" spellcasting time -7%", "Enmity-6" } }, neck = "Nodens Gorget", right_ear = "Mendi. Earring", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3 VIT+3
		head = "Null Masque", --~ MND+50 VIT+50 DT-10 Haste+10
		body = "Egbesu Frock", --~ MND+45 DT-7 VIT+22 Haste+3
		hands = "Telchine Gloves", --~ Cure+10 MND+33 VIT+23 Haste+3
		legs = "Acad. Pants +3", --~ Cure+15 MND+39 VIT+22 Haste+5
		feet = "Nyame Sollerets", --~ MND+26 DT-7 VIT+24 Haste+3
		neck = "Elite Royal Collar", --~ DT-5 VIT+10
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = "Alabaster Earring", --~ DT-5 Haste+5
		right_ear = "Malignance Earring", --~ MND+8 FC+4
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	}

	-- Cursna Gear
	sets.Midcast.Cursna = set_combine(sets.Midcast.Cure, {
		body = { name = "Peda. Gown +3", augments = { 'Enhances "Enlightenment" effect' } },
		legs = "Acad. Pants +3",
		feet = "Gende. Galosh. +1",
		neck = "Debilis Medallion",
		left_ring = "Menelaus's Ring",
		right_ring = "Haoma's Ring",
	})

	-- Enhancing Skill
	sets.Midcast.Enhancing = { --~ Enh. skill+40 DT-52 FC+9 Haste+25 Conserve MP+8
		main = { name = "Musa", augments = { 'Path: C' } },
		sub = "Enki Strap",
		goals = { ammo = "Psilomene", body = { name = "Peda. Gown +3", augments = { "Enhances \"Enlightenment\" effect" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = { name = "Telchine Chas.", priority = 1 }, --~ Enh. skill+12 Haste+3
		hands = "Acad. Bracers +3", --~ FC+9 Conserve MP+8 Haste+3
		legs = { name = "Nyame Flanchard", priority = 4 }, --~ DT-8 Haste+5
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = { name = "Alabaster Earring", priority = 3 }, --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	}

	-- Spells that require SKILL
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+40 DT-52 FC+9 Haste+25 Conserve MP+8
		goals = { ammo = "Psilomene", body = { name = "Peda. Gown +3", augments = { "Enhances \"Enlightenment\" effect" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = { name = "Telchine Chas.", priority = 1 }, --~ Enh. skill+12 Haste+3
		hands = "Acad. Bracers +3", --~ FC+9 Conserve MP+8 Haste+3
		legs = { name = "Nyame Flanchard", priority = 4 }, --~ DT-8 Haste+5
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = { name = "Alabaster Earring", priority = 3 }, --~ DT-5 Haste+5
		right_ear = "Andoaa Earring", --~ Enh. skill+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	})

	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {})

	--Used for elemental Bar Magic Spells
	sets.Midcast.Enhancing.Elemental = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast.Phalanx = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+40 DT-52 FC+9 Haste+25 Conserve MP+8
		goals = { ammo = "Psilomene", body = { name = "Peda. Gown +3", augments = { "Enhances \"Enlightenment\" effect" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = { name = "Telchine Chas.", priority = 1 }, --~ Enh. skill+12 Haste+3
		hands = "Acad. Bracers +3", --~ FC+9 Conserve MP+8 Haste+3
		legs = { name = "Nyame Flanchard", priority = 4 }, --~ DT-8 Haste+5
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = { name = "Alabaster Earring", priority = 3 }, --~ DT-5 Haste+5
		right_ear = "Andoaa Earring", --~ Enh. skill+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	})

	sets.Midcast.Regen = set_combine(sets.Midcast.Enhancing, { --~ DT-50 FC+28 Conserve MP+21 Haste+24
		goals = { ammo = "Psilomene", head = "Arbatel Bonnet +3", body = { name = "Telchine Chas.", augments = { "\"Regen\"+2", "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Embla Sash", left_ear = "Mimir Earring", right_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Bookworm's Cape", augments = { "INT+1", "MND+2", "Helix eff. dur. +10", "\"Regen\" potency+10" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 Haste+10
		body = { name = "Agwu's Robe", priority = 2 }, --~ FC+8 Haste+3
		hands = "Acad. Bracers +3", --~ FC+9 Conserve MP+8 Haste+3
		legs = { name = "Agwu's Slops", priority = 1 }, --~ FC+7 Haste+5
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Calamitous Earring", --~ Conserve MP+4
		right_ear = "Malignance Earring", --~ FC+4
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})

	sets.Midcast.Refresh = set_combine(sets.Midcast.Enhancing, {})

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = { --~ M.Acc+417 MND+216 INT+188 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, legs = "Arbatel Pants +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 MND+45 INT+45 DT-7
		hands = "Acad. Bracers +3", --~ M.Acc+48 MND+43 INT+29
		legs = "Acad. Pants +3", --~ M.Acc+49 MND+39 INT+44
		feet = "Acad. Loafers +3", --~ M.Acc+46 MND+29 INT+32
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ MND+10 INT+10
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Defending Ring", --~ DT-10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.Midcast.Enfeebling.MACC = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+417 MND+216 INT+188 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, legs = "Arbatel Pants +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 MND+45 DT-7
		hands = "Acad. Bracers +3", --~ M.Acc+48 MND+43 INT+29
		legs = "Acad. Pants +3", --~ M.Acc+49 INT+44 MND+39
		feet = "Acad. Loafers +3", --~ M.Acc+46 INT+32 MND+29
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Regal Earring", --~ INT+10 MND+10
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Enfeebling.Potency = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+417 MND+216 INT+188 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, legs = "Arbatel Pants +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ MND+50 M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ MND+45 M.Acc+45 INT+45 DT-7
		hands = "Acad. Bracers +3", --~ MND+43 M.Acc+48 INT+29
		legs = "Acad. Pants +3", --~ MND+39 M.Acc+49 INT+44
		feet = "Acad. Loafers +3", --~ M.Acc+46 MND+29 INT+32
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Alabaster Earring", --~ DT-5
		right_ear = "Regal Earring", --~ MND+10 INT+10
		left_ring = "Defending Ring", --~ DT-10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+369 INT+183 Drain+30 Dark skill+10 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, legs = "Arbatel Pants +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.MACC = set_combine(sets.Midcast.Enfeebling.MACC, { --~ M.Acc+369 INT+183 Drain+30 Dark skill+10 DT-50
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, legs = "Arbatel Pants +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 INT+45 DT-7
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.Absorb = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+345 INT+172 Drain+30 made for Absorb Dark skill+10 DT-50 MDT-2
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, legs = "Arbatel Pants +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Obstin. Sash", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Null Masque", --~ M.Acc+50 INT+28 DT-10
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Nyame Gauntlets", --~ M.Acc+40 INT+28 DT-7
		legs = "Nyame Flanchard", --~ M.Acc+40 INT+44 DT-8
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Alabaster Earring", --~ DT-5
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2
		left_ring = "Kishar Ring", --~ made for Absorb M.Acc+5
		right_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Midcast["Dispelga"] = set_combine(sets.Midcast.Enfeebling, {
		main = "Daybreak",
		sub = "Ammurapi Shield",
	})

	-- Used for Vagary (6k+ nuke no kill)
	sets.Midcast.Vagary = {
		main = "Chatoyant Staff",
		ammo = "Hasty Pinion +1",
		head = { name = "Vanya Hood", augments = { 'MP+50', '"Fast Cast"+10', 'Haste+2%' } },
		body = "Zendik Robe",
		hands = "Gende. Gages +1",
		legs = "Pinga Pants +1",
		feet = { name = "Merlinic Crackows", augments = { '"Mag.Atk.Bns."+29', '"Fast Cast"+6', 'DEX+7', 'Mag. Acc.+14' } },
		neck = { name = "Unmoving Collar +1", augments = { 'Path: A' } },
		waist = "Embla Sash",
		left_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		right_ear = "Etiolation Earring",
		left_ring = "Weather. Ring",
		right_ring = "Kishar Ring",
		back = { name = "Lugh's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'Mag. Evasion+10', '"Fast Cast"+10', 'Damage taken-5%' } },
	}

	sets.Midcast.Nuke = { --~ M.Acc+376 MAB+160 INT+202 M.Dmg+30 DT-50
		main = { name = "Bunzi's Rod", augments = { 'Path: A' } },
		sub = "Ammurapi Shield",
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = { name = "Peda. M.Board +3", augments = { "Enh. \"Altruism\" and \"Focalization\"" } }, body = "Arbatel Gown +3", feet = "Arbatel Loafers +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, right_ring = "Freke Ring", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Acad. Mortar. +3", --~ M.Acc+52 INT+37 MAB+20
		body = "Egbesu Frock", --~ M.Acc+45 MAB+30 INT+45 M.Dmg+10 DT-7
		hands = "Agwu's Gages", --~ M.Acc+40 MAB+35 INT+33 M.Dmg+20
		legs = "Nyame Flanchard", --~ M.Acc+40 MAB+30 INT+44 DT-8
		feet = "Nyame Sollerets", --~ M.Acc+40 MAB+30 INT+25 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Regal Earring", --~ MAB+7 INT+10
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.Midcast.Nuke.Earth = set_combine(sets.Midcast.Nuke, { neck = "Quanpur Necklace" })

	sets.Midcast.Burst = set_combine(sets.Midcast.Nuke, { --~ M.Acc+350 MAB+175 INT+185 MB+34 M.Dmg+47 DT-51
		goals = { ammo = { name = "Ghastly Tathlum +1", augments = { "Path: A" } }, head = { name = "Peda. M.Board +3", augments = { "Enh. \"Altruism\" and \"Focalization\"" } }, body = "Arbatel Gown +3", feet = "Arbatel Loafers +3", neck = { name = "Argute Stole +2", augments = { "Path: A" } }, waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, right_ring = "Freke Ring", back = { name = "Lugh's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Nyame Helm", --~ M.Acc+40 MAB+30 INT+28 MB+5 DT-7
		body = "Nyame Mail", --~ M.Acc+40 MAB+30 INT+42 MB+7 DT-9
		hands = "Agwu's Gages", --~ M.Acc+40 MAB+35 INT+33 MB+8 M.Dmg+20
		legs = "Agwu's Slops", --~ M.Acc+40 MAB+35 INT+49 MB+9 M.Dmg+20
		feet = "Nyame Sollerets", --~ M.Acc+40 MAB+30 INT+25 MB+5 DT-7
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = { name = "Arbatel Earring", augments = { "Mag. Acc.+6" }, bag = "wardrobe4" }, --~ MAB+7 M.Acc+6 M.Dmg+7
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Helix = set_combine(sets.Midcast.Nuke, {
		ammo = { name = "Ghastly Tathlum +1", augments = { 'Path: A' } },
		head = { name = "Agwu's Cap", augments = { 'Path: A' } },
		body = { name = "Agwu's Robe", augments = { 'Path: A' } },
		hands = { name = "Agwu's Gages", augments = { 'Path: A' } },
		legs = { name = "Agwu's Slops", augments = { 'Path: A' } },
		feet = "Arbatel Loafers +3",
		neck = { name = "Argute Stole +2", augments = { 'Path: A' } },
		waist = { name = "Acuity Belt +1", augments = { 'Path: A' } },
		left_ear = "Regal Earring",
		right_ear = "Malignance Earring",
		left_ring = { name = "Metamor. Ring +1", augments = { 'Path: A' } },
		right_ring = "Freke Ring",
		back = { name = "Lugh's Cape", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'INT+10', '"Mag.Atk.Bns."+10', 'Damage taken-5%' } },
	})

	sets.Helix.Dark = set_combine(sets.Helix, {
		head = "Pixie Hairpin +1",
		left_ring = "Archon Ring",
	})

	sets.Helix.Light = set_combine(sets.Helix, {
		main = "Daybreak",
		left_ring = "Weather. Ring",
	})

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		ammo = "Hasty Pinion +1",
		head = "Arbatel Bonnet +3",
		body = "Arbatel Gown +3",
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = "Arbatel Pants +3",
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = "Nodens Gorget",
		waist = "Siegel Sash",
		left_ear = "Earthcry Earring",
		left_ring = "Defending Ring",
		right_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
	})

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, { head = "Amalric Coif +1" })

	sets.Midcast["Klimaform"] = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast["Impact"] = set_combine(sets.Midcast.Enfeebling, { body = "Crepuscular Cloak" })

	sets.Midcast["Embrava"] = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast["Stun"] = set_combine(sets.Midcast.Enfeebling.MACC, {})

	sets.Perpetuance = { hands = "Arbatel Bracers +3" }
	sets.Immanence = { hands = "Arbatel Bracers +3" }
	sets.Ebullience = { head = "Arbatel Bonnet +3" }
	sets.Rapture = { head = "Arbatel Bonnet +3" }
	sets.Penury = { legs = "Arbatel Pants +3" }  -- not swapped due to duration
	sets.Parsimony = { legs = "Arbatel Pants +3" }
	sets.Klimaform = { feet = "Arbatel Loafers +3" }
	sets.Storms = { feet = "Pedagogy Loafers +3" }

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA["Light Arts"] = {}
	sets.JA["Penury"] = {}
	sets.JA["Celerity"] = {}
	sets.JA["Rapture"] = {}
	sets.JA["Accession"] = {}
	sets.JA["Perpetuance"] = {}
	sets.JA["Addendum: White"] = {}

	sets.JA["Dark Arts"] = {}
	sets.JA["Parsimony"] = {}
	sets.JA["Alacrity"] = {}
	sets.JA["Ebullience"] = {}
	sets.JA["Manifestation"] = {}
	sets.JA["Focalization"] = {}
	sets.JA["Immanence"] = {}
	sets.JA["Addendum: White"] = {}

	sets.JA["Sublimation"] = {}

	sets.JA["Tabula Rasa"] = {
		legs = { name = "Peda. Pants +3", augments = { 'Enhances "Tabula Rasa" effect' } },
	}

	sets.JA["Modus Veritas"] = {}
	sets.JA["Libra"] = {}
	sets.JA["Caper Emissarius"] = {}

	sets.JA["Convert"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	sets.WS = { --~ MND+177 WSD+28 Acc+356 Att+238 STR+155 TP Bonus+250 DA+19 DT-43
		goals = { right_ear = "Telos Earring", left_ring = "Cornelia's Ring", right_ring = "Epaminondas's Ring", back = { name = "Lugh's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Fast Cast\"+10", "Damage taken-5%" } } },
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
		left_ring = "Metamor. Ring +1", --~ MND+6
		right_ring = "Begrudging Ring", --~ Acc+7 Att+7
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
	local equipSet = {}
	if spell.type == "WhiteMagic" and (buffactive["Light Arts"] or buffactive["Addendum: White"]) then
		log("Grimoire Set (White)")
		equipSet = set_combine(equipSet, sets.Precast.Grimoire)
	elseif spell.type == "BlackMagic" and (buffactive["Dark Arts"] or buffactive["Addendum: Black"]) then
		log("Grimoire Set (Dark)")
		equipSet = set_combine(equipSet, sets.Precast.Grimoire)
	end
	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	local equipSet = {}

	if buffactive["Immanence"] then
		log("Immanence Set")
		equipSet = set_combine(equipSet, sets.Immanence)
	end

	if buffactive["Ebullience"] then
		log("Ebullience Set")
		equipSet = set_combine(equipSet, sets.Ebullience)
	end

	if buffactive["Rapture"] then
		log("Rapture Set")
		equipSet = set_combine(equipSet, sets.Rapture)
	end

	-- Skipping Penury due to lack of duration gear (Embrava)
	--[[
	if buffactive["Penury"] then
		log("Penury Set")
		equipSet = sets.Penury
	end
	]]--

	if buffactive["Parsimony"] then
		log("Parsimony Set")
		equipSet = set_combine(equipSet, sets.Parsimony)
	end

	if buffactive["Perpetuance"] then
		log("Perpetuance Set")
		equipSet = set_combine(equipSet, sets.Perpetuance)
	end

	return equipSet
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

	return equipSet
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

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
