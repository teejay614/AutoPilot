--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "1"
MacroBook = "20"
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Tropical Crepe"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP', 'ACC', 'DT', 'PDL', 'SB', 'MEVA') -- ACC effects WS and TP modes

--Set default mode (TP,ACC,DT)
state.OffenseMode:set('DT')

--Weapons options
state.WeaponMode:options('Idris', 'Black Halo', 'Unlocked', 'Staff', 'Shield')
state.WeaponMode:set('Unlocked')

--Command to Lock Style and Set the correct macros
jobsetup(LockStylePallet, MacroBook, MacroSet)

-- Goal 2200 HP/1400 MP

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Idris'] = {
		main = "Idris",
		sub = "Ammurapi Shield",
	}

	sets.Weapons['Black Halo'] = {
		main = "Maxentius",
		sub = "Ammurapi Shield",
		goals = { sub = "Genmei Shield" },
	}

	sets.Weapons['Unlocked'] = {
		--main="Daybreak",
		--sub="Genmei Shield",
	}

	sets.Weapons['Staff'] = {
		main = "Malignance Pole",
		sub = "Enki Strap",
	}

	-- Wishlist: not in your gear yet (Lorg Mor), so 'Sleep' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons.Sleep = { main = "Lorg Mor" }

	--Shield used when not dual wield.
	sets.Weapons.Shield = {
		sub = "Ammurapi Shield",
	}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT,Refresh,Regen and movement gear
	sets.Idle = { --~ DT-50 M.Eva+741 Refresh+4 Regain+4 DEF+708 MDB+46 Regen+6 HP+524 Eva+523
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		goals = { head = "Azimuth Hood +3", body = "Azimuth Coat +3", hands = "Azimuth Gloves +3", feet = "Azimuth Gaiters +3", waist = "Carrier's Sash", left_ear = "Sanare Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Pet: \"Regen\"+10", "Pet: \"Regen\"+5" } } },
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Azimuth Coat +2", --~ Refresh+3 M.Eva+131 MDB+10 DEF+148 Eva+78 HP+70
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Azimuth Gaiters +2", --~ DT-10 M.Eva+158 MDB+9 Eva+100 DEF+88 HP+49
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Lugalbanda Earring", --~ MDB+5 M.Eva+10 DEF+3
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}  -- 50 PDT / 52 MDT (including shield)

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+750 DT-50 MDB+46 Refresh+4 DEF+718 Regen+9 Eva+537 HP+579
		goals = { head = "Azimuth Hood +3", body = "Azimuth Coat +3", hands = "Azimuth Gloves +3", feet = "Azimuth Gaiters +3", waist = "Carrier's Sash", left_ear = "Sanare Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Pet: \"Regen\"+10", "Pet: \"Regen\"+5" } } },
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Azimuth Coat +2", --~ M.Eva+131 Refresh+3 MDB+10 DEF+148 Eva+78 HP+70
		hands = "Nyame Gauntlets", --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = "Nyame Flanchard", --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = "Azimuth Gaiters +2", --~ M.Eva+158 DT-10 MDB+9 Eva+100 DEF+88 HP+49
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Lugalbanda Earring", --~ MDB+5 M.Eva+10 DEF+3
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})
	sets.Idle.Resting = set_combine(sets.Idle, {})

	-- Sets for Idle when player has a pet
	sets.Idle.Pet = set_combine(sets.Idle, {
		--2278/1482
		head = "Azimuth Hood +3",  -- 11/11
		body = "Adamantite Armor",
		hands = "Geo. Mitaines +4",
		feet = { name = "Bagua Sandals +4", augments = { 'Enhances "Radial Arcana" effect' } },
		neck = { name = "Bagua Charm +2", augments = { 'Path: A' } },
		left_ring = "Defending Ring",
	})  -- 54 PDT / 45 MDT (with shield)

	--Used to swap into movement gear when the player is moving and not engaged
	sets.Movement = {
		feet = "Geo. Sandals +4",
		--left_ring = "Defending Ring",
		left_ring = "Murky Ring",
		right_ring = "Shneddick Ring",
	}

	-- Set to be used if you get
	sets.Cursna_Received = {
		neck = "Nicander's Necklace",
		waist = "Gishdubar Sash",
		left_ring = { name = "Eshmun's Ring", bag = "wardrobe1", priority = 2 },
		right_ring = { name = "Eshmun's Ring", bag = "wardrobe2", priority = 1 },
	}

	-- Will be used to keep max HP of Luopan when casting spells but switches when below 70% to the Idle.Pet set.
	sets.Luopan = { head = { name = "Bagua Galero +4", augments = { 'Enhances "Primeval Zeal" effect' } } }

	-- ============================================================================
	-- TP (ENGAGED)
	-- ============================================================================

	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		hands = { name = "Merlinic Dastanas", augments = { 'Accuracy+20', '"Conserve MP"+4', '"Treasure Hunter"+2', 'Accuracy+18 Attack+18', 'Mag. Acc.+16 "Mag.Atk.Bns."+16' } },
		waist = "Chaac Belt",
	}

	sets.OffenseMode = { --~ Acc+328 Haste+30 DA+27 STP+26 STR+152 DT-50 Att+185 DEX+123
		goals = { head = "Azimuth Hood +3", feet = "Azimuth Gaiters +3", waist = "Carrier's Sash", right_ear = "Telos Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Pet: \"Regen\"+10", "Pet: \"Regen\"+5" } } },
		head = "Nyame Helm", --~ Acc+47 Haste+6 DA+3 STR+26 Att+53 DT-7
		body = "Nyame Mail", --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = "Azimuth Gloves +2", --~ Acc+52 Haste+3 DT-11 DEX+35 STR+11
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Plat. Mog. Belt", --~ DT-3
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Petrov Ring", --~ STP+5 DA+1 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, {})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+398 Haste+34 STP+22 DT-50 STR+118 DA+8 DEX+142 REGAIN+2
		goals = { head = "Azimuth Hood +3", feet = "Azimuth Gaiters +3", waist = "Carrier's Sash", right_ear = "Telos Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Pet: \"Regen\"+10", "Pet: \"Regen\"+5" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Egbesu Frock", --~ Acc+45 Haste+3 STR+30 DT-7 DEX+33
		hands = "Azimuth Gloves +2", --~ Acc+52 Haste+3 DT-11 DEX+35 STR+11
		legs = "Azimuth Tights +2", --~ Acc+53 Haste+5 STR+26
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode, {})

	--Swap in when dual wielding
	sets.DualWield = { left_ear = "Eabani Earring" }

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	-- Precast Sets
	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+45 DT-12 HP+268 Haste+19
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		goals = { head = { name = "Merlinic Hood", augments = { "\"Mag.Atk.Bns.\"+22", "\"Fast Cast\"+7", "STR+6" } }, body = "Zendik Robe", legs = "Geomancy Pants +4", feet = { name = "Merlinic Crackows", augments = { "Mag. Acc.+12", "\"Fast Cast\"+7", "INT+9", "\"Mag.Atk.Bns.\"+8" } }, neck = "Voltsurge Torque", waist = "Witful Belt", left_ear = "Etiolation Earring", left_ring = "Lebeche Ring", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "HP+20", "\"Fast Cast\"+10" } } },
		head = "Volte Beret", --~ FC+6 Haste+6 HP+27
		body = "Agwu's Robe", --~ FC+8 HP+61 Haste+3
		hands = "Agwu's Gages", --~ FC+6 HP+38 Haste+3
		legs = "Geomancy Pants", --~ FC+10 HP+55 Haste+4
		feet = "Agwu's Pigaches", --~ FC+4 Haste+3 HP+27
		neck = "Null Loop", --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Malignance Earring", --~ FC+4
		right_ear = "Loquac. Earring", --~ FC+2
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}  -- 80% Fast Cast with 9% Quick Magic

	sets.Precast.Cure = {}
	sets.Precast.Enhancing = {}
	sets.Precast.Elemental = {}
	sets.Precast.Utsusemi = {}
	sets.Precast.Blue_Magic = {}
	sets.Precast.Songs = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {}

	-- Cure Set
	sets.Midcast.Cure = { --~ Cure+18 MND+197 DT-51 VIT+173 Haste+39 Cure II+1 Conserve MP+9 FC+5
		main = "Daybreak",
		sub = "Genmei Shield",
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		goals = { head = { name = "Vanya Hood", augments = { "Healing magic skill +20", "\"Cure\" spellcasting time -7%", "Magic dmg. taken -3" } }, body = { name = "Vanya Robe", augments = { "Healing magic skill +20", "\"Cure\" spellcasting time -7%", "Magic dmg. taken -3" } }, hands = "Azimuth Gloves +3", legs = { name = "Vanya Slops", augments = { "Healing magic skill +20", "\"Cure\" spellcasting time -7%", "Magic dmg. taken -3" } }, feet = "Azimuth Gaiters +3", right_ear = "Etiolation Earring", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "\"Cure\" potency +10%", "Phys. dmg. taken-10%" } } },
		head = "Null Masque", --~ MND+50 VIT+50 DT-10 Haste+10
		body = "Nyame Mail", --~ MND+37 VIT+42 DT-9 Haste+3
		hands = "Telchine Gloves", --~ Cure+10 MND+33 VIT+23 Haste+3
		legs = "Nyame Flanchard", --~ MND+32 DT-8 VIT+30 Haste+5
		feet = "Azimuth Gaiters +2", --~ MND+27 DT-10 VIT+18 Haste+3
		neck = "Elite Royal Collar", --~ DT-5 VIT+10
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = "Malignance Earring", --~ MND+8 FC+4
		right_ear = "Alabaster Earring", --~ DT-5 Haste+5
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Lehko's Ring", --~ Haste+10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	}

	-- CuragaSet
	sets.Midcast.Curaga = set_combine(sets.Midcast.Cure, { goals = sets.Midcast.Cure.goals })

	-- Enhancing Skill
	sets.Midcast.Enhancing = { --~ Enh. skill+40 DT-52 FC+10 Haste+24 Conserve MP+4
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		goals = { body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, waist = "Embla Sash", right_ear = "Etiolation Earring", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Pet: \"Regen\"+10", "Pet: \"Regen\"+5" } } },
		head = "Befouled Crown", --~ Enh. skill+16 Haste+6
		body = "Telchine Chas.", --~ Enh. skill+12 Haste+3
		hands = "Azimuth Gloves +2", --~ DT-11 Haste+3
		legs = "Geomancy Pants", --~ FC+10 Haste+4
		feet = "Azimuth Gaiters +2", --~ DT-10 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Alabaster Earring", --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	}

	--'Barfire','Barblizzard','Baraero','Barstone','Barthunder','Barwater','Barfira','Barblizzara','Baraera','Barstonra','Barthundra','Barwatera'
	sets.Midcast.Enhancing.Elemental = {}

	--'Barsleepra','Barpoisonra','Barparalyzra','Barblindra','Barvira','Barpetra','Baramnesra','Barsilencera','Barsleep','Barpoison','Barparalyze','Barblind','Barvirus','Barpetrify','Baramnesia','Barsilence'
	sets.Midcast.Enhancing.Status = {}

	--'Temper','Temper II','Enaero','Enstone','Enthunder','Enwater','Enfire','Enblizzard','Boost-STR','Boost-DEX','Boost-VIT','Boost-AGI','Boost-INT','Boost-MND','Boost-CHR'
	sets.Midcast.Enhancing.Skill = {}

	sets.Midcast.Enhancing.Others = {}

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = { --~ M.Acc+420 MND+198 INT+191 Enf. skill+23 Enf. duration+10 DT-50
		main = { name = "Idris", augments = { 'Path: A' } },
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		goals = { head = "Geo. Galero +4", body = "Geomancy Tunic +4", hands = "Azimuth Gloves +3", legs = "Geomancy Pants +4", feet = "Geo. Sandals +4", neck = { name = "Bagua Charm +2", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Nantosuelta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Phys. dmg. taken-10%" } } },
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Azimuth Coat +2", --~ M.Acc+54 MND+38 INT+45
		hands = "Azimuth Gloves +2", --~ M.Acc+52 Enf. skill+23 MND+42 INT+31 DT-11
		legs = "Azimuth Tights +2", --~ M.Acc+53 MND+33 INT+50
		feet = "Azimuth Gaiters +2", --~ M.Acc+50 MND+27 INT+29 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MND+8 INT+8
		right_ear = "Azimuth Earring +1", --~ M.Acc+12 DT-4
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- Free Nuke
	sets.Midcast.Nuke = { --~ M.Acc+426 MAB+261 INT+197 Elemental skill+23 M.Dmg+110 DT-51
		main = { name = "Idris", augments = { 'Path: A' } },
		goals = { head = "Ea Hat +1", body = "Ea Houppe. +1", hands = "Azimuth Gloves +3", legs = "Azimuth Tights +3", feet = "Azimuth Gaiters +3", neck = "Mizu. Kubikazari", waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, left_ring = "Freke Ring", back = { name = "Nantosuelta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Phys. dmg. taken-10%" } } },
		ammo = { name = "Ghastly Tathlum +1", augments = { 'Path: A' } },
		head = "Azimuth Hood +2", --~ M.Acc+51 MAB+46 INT+34 M.Dmg+21 DT-11
		body = "Azimuth Coat +2", --~ MAB+54 M.Acc+54 INT+45 Elemental skill+23 M.Dmg+24
		hands = "Azimuth Gloves +2", --~ M.Acc+52 MAB+47 INT+31 M.Dmg+22 DT-11
		legs = "Azimuth Tights +2", --~ MAB+53 M.Acc+53 INT+50 M.Dmg+23
		feet = "Azimuth Gaiters +2", --~ M.Acc+50 MAB+45 INT+29 M.Dmg+20 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Azimuth Earring +1", --~ M.Acc+12 MAB+8 DT-4
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ M.Acc+10
		back = "Null Shawl", --~ M.Acc+50
	}

	-- Used for Burst Mode
	sets.Midcast.Burst = set_combine(sets.Midcast.Nuke, { --~ M.Acc+422 MAB+264 INT+197 MB+12 Elemental skill+23 M.Dmg+110 MB II+4 DT-51
		goals = { head = "Ea Hat +1", body = "Ea Houppe. +1", hands = "Azimuth Gloves +3", legs = "Azimuth Tights +3", feet = "Azimuth Gaiters +3", neck = "Mizu. Kubikazari", waist = { name = "Acuity Belt +1", augments = { "Path: A" } }, left_ring = "Freke Ring", back = { name = "Nantosuelta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Phys. dmg. taken-10%" } } },
		head = "Azimuth Hood +2", --~ M.Acc+51 MAB+46 INT+34 M.Dmg+21 DT-11
		body = "Azimuth Coat +2", --~ MAB+54 M.Acc+54 INT+45 Elemental skill+23 MB II+4 M.Dmg+24
		hands = "Azimuth Gloves +2", --~ M.Acc+52 MAB+47 INT+31 M.Dmg+22 DT-11
		legs = "Azimuth Tights +2", --~ MAB+53 M.Acc+53 INT+50 MB+10 M.Dmg+23
		feet = "Azimuth Gaiters +2", --~ M.Acc+50 MAB+45 INT+29 M.Dmg+20 DT-10
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 MAB+8 INT+8
		right_ear = "Azimuth Earring +1", --~ M.Acc+12 MAB+8 DT-4
		left_ring = "Murky Ring", --~ M.Acc+4 DT-10
		right_ring = "Jhakri Ring", --~ M.Acc+6 MB+2 MAB+3
		back = "Null Shawl", --~ M.Acc+50
	})

	-- Cursna Set
	sets.Midcast.Cursna = set_combine(sets.Midcast.Cure, {
		left_ring = "Menelaus's Ring",
		right_ring = "Haoma's Ring",
	})

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		waist = "Siegel Sash",
		left_ring = { name = "Stikini Ring +1", bag = "wardrobe1" },
		right_ring = { name = "Stikini Ring +1", bag = "wardrobe3" },
	})

	-- Aquaveil Set
	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, {
		head = { name = "Amalric Coif +1", augments = { 'MP+80', 'Mag. Acc.+20', '"Mag.Atk.Bns."+20' } },
		hands = "Regal Cuffs",
	})

	-- Stun Set
	sets.Midcast["Stun"] = set_combine(sets.Midcast.Nuke, {})

	sets.Midcast["Diaga"] = set_combine(sets.Midcast.Enfeebling, sets.TreasureHunter)

	sets.Midcast["Dispelga"] = set_combine(sets.Midcast.Enfeebling.MACC, sets.TreasureHunter, {
		main = "Daybreak",
	})

	sets.Midcast.Refresh = {}
	sets.Midcast.Aspir = {}
	sets.Midcast.Drain = {}
	sets.Midcast.Regen = {}
	sets.Midcast.Dark = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+392 INT+195 Drain+30 Dark skill+35 DT-50
		goals = { head = "Geo. Galero +4", body = "Geomancy Tunic +4", hands = "Azimuth Gloves +3", legs = "Geomancy Pants +4", feet = "Geo. Sandals +4", neck = { name = "Bagua Charm +2", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Nantosuelta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Phys. dmg. taken-10%" } } },
		head = "Azimuth Hood +2", --~ M.Acc+51 INT+34 DT-11
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Azimuth Gloves +2", --~ M.Acc+52 INT+31 DT-11
		legs = "Azimuth Tights +2", --~ M.Acc+53 Dark skill+25 INT+50
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Azimuth Earring +1", --~ M.Acc+12 DT-4
		left_ring = "Evanescence Ring", --~ Drain+10 Dark skill+10
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})
	sets.Midcast.Dark.MACC = set_combine(sets.Midcast.Enfeebling.MACC, {})
	sets.Midcast.Dark.Absorb = set_combine(sets.Midcast.Enfeebling, { --~ M.Acc+397 INT+195 Drain+20 made for Absorb Dark skill+25 DT-50
		goals = { head = "Geo. Galero +4", body = "Geomancy Tunic +4", hands = "Azimuth Gloves +3", legs = "Geomancy Pants +4", feet = "Geo. Sandals +4", neck = { name = "Bagua Charm +2", augments = { "Path: A" } }, left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1", back = { name = "Nantosuelta's Cape", augments = { "INT+20", "Mag. Acc+20 /Mag. Dmg.+20", "INT+10", "\"Mag.Atk.Bns.\"+10", "Phys. dmg. taken-10%" } } },
		head = "Azimuth Hood +2", --~ M.Acc+51 INT+34 DT-11
		body = "Nyame Mail", --~ M.Acc+40 INT+42 DT-9
		hands = "Azimuth Gloves +2", --~ M.Acc+52 INT+31 DT-11
		legs = "Azimuth Tights +2", --~ M.Acc+53 Dark skill+25 INT+50
		feet = "Agwu's Pigaches", --~ Drain+20 M.Acc+40 INT+30
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Malignance Earring", --~ M.Acc+10 INT+8
		right_ear = "Azimuth Earring +1", --~ M.Acc+12 DT-4
		left_ring = "Kishar Ring", --~ made for Absorb M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.Geomancy = {}

	-- Indi Duration
	sets.Geomancy.Indi = {
		main = { name = "Idris", augments = { 'Path: A' } },
		sub = "Genmei Shield",
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		head = { name = "Bagua Galero +4", augments = { 'Enhances "Primeval Zeal" effect' } },
		body = "Azimuth Coat +3",
		hands = "Geo. Mitaines +4",
		legs = { name = "Bagua Pants +4", augments = { 'Enhances "Mending Halation" effect' } },  -- 21
		feet = "Azimuth Gaiters +3",  -- 30
		neck = { name = "Bagua Charm +2", augments = { 'Path: A' } },
		waist = "Luminary Sash",
		left_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		right_ear = "Etiolation Earring",
		left_ring = "Defending Ring",
		right_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		back = { name = "Lifestream Cape", augments = { 'Geomancy Skill +8', 'Indi. eff. dur. +20', 'Pet: Damage taken -3%' } },
	}

	sets.Geomancy.Indi.Entrust = set_combine(sets.Geomancy.Indi, {
		main = { name = "Gada", augments = { 'Indi. eff. dur. +11', 'Mag. Acc.+2', '"Mag.Atk.Bns."+13' } },
	})

	-- Geo Potency
	sets.Geomancy.Geo = set_combine(sets.Geomancy.Indi, {
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },  -- 8/8
		feet = "Azimuth Gaiters +3",  -- 11/11
	})

	sets.Pet_Midcast = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA["Collimated Fervor"] = {}
	sets.JA["Convert"] = {}
	sets.JA["Bolster"] = { body = { name = "Bagua Tunic +4", augments = { 'Enhances "Bolster" effect' } } }

	sets.JA["Full Circle"] = {
		head = "Azimuth Hood +3",  -- 3
		hands = { name = "Bagua Mitaines +4", augments = { 'Enhances "Curative Recantation" effect' } },
	}

	sets.JA["Lasting Emanation"] = {}
	sets.JA["Ecliptic Attrition"] = {}

	sets.JA["Life Cycle"] = {
		body = "Geomancy Tunic +4",
		back = { name = "Nantosuelta's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'Mag. Evasion+10', 'Pet: "Regen"+10', 'Pet: "Regen"+5' } },
	}

	sets.JA["Blaze of Glory"] = {}
	sets.JA["Dematerialzie"] = {}
	sets.JA["Theurgic Focus"] = {}
	sets.JA["Concentric Pulse"] = {}

	sets.JA["Mending Halation"] = {
		legs = { name = "Bagua Pants +4", augments = { 'Enhances "Mending Halation" effect' } },
	}

	sets.JA["Radial Arcana"] = {
		feet = { name = "Bagua Sandals +4", augments = { 'Enhances "Radial Arcana" effect' } },
	}

	sets.JA["Widened Compass"] = {}
	sets.JA["Entrust"] = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	-- Base WS set
	sets.WS = { --~ WSD+25 Acc+363 Att+239 STR+155 TP Bonus+250 DA+22 DT-43
		range = { name = "Dunna", augments = { 'MP+20', 'Mag. Acc.+10', '"Fast Cast"+3' } },
		goals = { waist = "Carrier's Sash", right_ear = "Telos Earring", left_ring = "Epaminondas's Ring", right_ring = "Cornelia's Ring", back = { name = "Nantosuelta's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Pet: \"Regen\"+10", "Pet: \"Regen\"+5" } } },
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 Att+41 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 Att+39 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Begrudging Ring", --~ Acc+7 Att+7
		right_ring = "Jhakri Ring", --~ Acc+6 Att+6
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
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	local equipSet = {}
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	local equipSet = {}
	-- Maintain the High HP of the Luopan
	if Geomancy_List:contains(spell.english) then
		equipSet = set_combine(equipSet, sets.Luopan)
	else
		equipSet = set_combine(equipSet, Luopan())
	end
	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name, gain)
	local equipSet = {}
	-- Maintain the High HP of the Luopan when you use Blaze of Glory
	if name == "Blaze of Glory" and not gain then
		equipSet = set_combine(equipSet, sets.Luopan)
	end
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	local equipSet = {}
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new, old)
	local equipSet = {}
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

function pet_change_custom(pet, gain)
	local equipSet = {}
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

function pet_midcast_custom(spell)
	local equipSet = {}
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

function pet_aftercast_custom(spell)
	local equipSet = {}
	equipSet = set_combine(equipSet, Luopan())
	return equipSet
end

--Function is called when a self command is issued
function self_command_custom(command)

end

function check_buff_JA()
	local buff = 'None'
	--local ja_recasts = windower.ffxi.get_ability_recasts()
	return buff
end

function check_buff_SP()
	local buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

function Luopan() --  This maintains the extra 600hp during midcast of spells when Luopan is deployed
	local equipSet = {}
	local head_item = player.equipment.head
	local relic_equiped = false
	if head_item and head_item:contains("Bagua") then relic_equiped = true end
	-- Swap the right head
	if pet.isvalid and relic_equiped then
		if pet.hpp > 68 then equipSet = sets.Luopan end
		log('Regen [' .. pet.hpp .. ']% HP')
	end
	return equipSet
end

function Cycle_Timer()
	if player.status == "Idle" then
		Luopan()
	end
end

-- Function is called when the job lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
