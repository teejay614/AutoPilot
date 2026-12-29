--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "9"
MacroBook = "9"
MacroSet = "1"
Random_Lockstyle = false

-- Use "gs c food" to use the specified food item
Food = "Tropical Crepe"

--Modes for specific to bard
state.WeaponMode:options('Aeolian Edge', 'Shining Strike', 'Shining Blade', 'Savage Blade', 'Evisceration', 'Rudra\'s Storm', 'Staff')
state.WeaponMode:set('Savage Blade')

--Default to DT Mode
state.OffenseMode:set('TP')

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP', 'ACC', 'DT', 'PDL', 'SB', 'MEVA', 'CRIT') -- ACC effects WS and TP modes

--Command to Lock Style and Set the correct macros
jobsetup(LockStylePallet, MacroBook, MacroSet)

function get_sets()
	-- ============================================================================
	-- AMMO AND INSTRUMENTS
	-- ============================================================================

	-- Instruments to use
	Instrument = {}
	Instrument.Count = { name = "Daurdabla" }
	Instrument.Potency = { name = "Gjallarhorn" }
	Instrument.Enfeebling = { name = "Gjallarhorn" }
	Instrument.Pianissimo = { name = "Gjallarhorn" }

	-- Note all song types that can be Pianissimo'd can be defined
	Instrument.Pianissimo.Ballad = { name = "Miracle Cheer" }  -- Possible swap to Miracle Cheer
	Instrument.AOE_Sleep = { name = "Daurdabla" }

	Instrument.Idle = { name = "Linos", augments = { 'Mag. Evasion+15', '"Waltz" potency +4%', 'HP+20' } }
	Instrument.TP = { name = "Linos", augments = { 'Accuracy+20', '"Store TP"+4', 'Quadruple Attack +3' } }
	Instrument.Mordant = { name = "Linos", augments = { 'Accuracy+15 Attack+15', 'Weapon skill damage +3%', 'CHR+8' } }
	Instrument.QuickMagic = { name = "Linos", augments = { 'Mag. Evasion+15', 'Occ. quickens spellcasting +4%', 'HP+20' } }
	Instrument.FastCast = { name = "Linos", augments = { 'Mag. Evasion+15', '"Fast Cast"+6', 'HP+20' } }
	Instrument.WS = { name = "Linos", augments = { 'Accuracy+15 Attack+15', 'Weapon skill damage +3%', 'STR+8' } }
	Instrument.MAB = { name = "Linos", augments = { 'Mag.Atk.Bns."+15', 'Weapon skill damage +3%', 'INT+8' } }

	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	--Set the weapon options.  This is set below in job customization section
	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Carnwenhan, Crepuscular Knife), so 'Mordant Rime' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Mordant Rime'] = {
		main = { name = "Carnwenhan", augments = { 'Path: A' } },
		sub = "Crepuscular Knife",
	}

	sets.Weapons['Aeolian Edge'] = {
		main = "Tauret",
		sub = "Gleti's Knife",
		goals = { main = { name = "Carnwenhan", augments = { 'Path: A' } } },
	}

	sets.Weapons['Shining Strike'] = {
		main = "Daybreak",
		sub = "Gleti's Knife",
	}

	sets.Weapons['Shining Blade'] = {
		main = "Naegling",
		sub = "Daybreak",
	}

	sets.Weapons['Savage Blade'] = {
		main = "Naegling",
		sub = "Gleti's Knife",
		goals = { sub = { name = "Fusetto +2", augments = { 'TP Bonus +1000' } } },
	}

	sets.Weapons['Staff'] = {
		main = "Xoanon",
		sub = "Alber Strap",
	}

	sets.Weapons['Evisceration'] = {
		main = 'Tauret',
		sub = "Gleti's Knife",
	}

	sets.Weapons['Rudra\'s Storm'] = {
		main = { name = "Carnwenhan", augments = { 'Path: A' } },
		sub = "Gleti's Knife",
	}

	sets.Weapons.Songs = {
		main = { name = "Carnwenhan", augments = { 'Path: A' } },
		sub = { name = "Kali", augments = { 'Mag. Acc.+15', 'String instrument skill +10', 'Wind instrument skill +10' } },
	}

	sets.Weapons.Shield = { sub = "Genmei Shield" }

	sets.Weapons.Sleep = { range = "Loughnashade" }

	sets.Weapons.Songs.Precast = {}
	sets.Weapons.Songs.Midcast = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set
	sets.Idle = { --~ DT-51 M.Eva+739 Refresh+1 Regain+4 DEF+770 MDB+35 Regen+6 HP+764 Eva+581
		range = Instrument.Idle,
		goals = { head = "Fili Calot +3", body = "Adamantite Armor", legs = "Fili Rhingrave +3", feet = "Fili Cothurnes +3", waist = "Carrier's Sash", right_ear = "Sanare Earring", right_ring = "Shadow Ring" },
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = "Moonlight Ring", --~ DT-5 HP+110
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.Resting = set_combine(sets.Idle, {})

	-- These are used based off your OffenseMode
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.MEVA = set_combine(sets.Idle, { --~ PDT-50 MDT-56 M.Eva+736 Refresh+1 Regain+2 DEF+678 MDB+43 Regen+9 HP+525 Eva+469
		goals = { head = "Fili Calot +3", body = "Adamantite Armor", legs = "Fili Rhingrave +3", feet = "Fili Cothurnes +3", waist = "Carrier's Sash", right_ear = "Sanare Earring", right_ring = "Shadow Ring" },
		head = "Null Masque", --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = "Bunzi's Robe", --~ M.Eva+139 DT-10 MDB+11 DEF+159 Eva+74 HP+72
		hands = "Bunzi's Gloves", --~ M.Eva+112 DT-8 MDB+7 DEF+119 Eva+52 HP+50
		legs = "Inyanga Shalwar +2", --~ M.Eva+147 MDB+9 MDT-6 DEF+110 HP+55 Eva+24
		feet = "Nyame Sollerets", --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Inyanga Ring", --~ M.Eva+12 MDT-2 DEF+6
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = {
		feet = "Fili Cothurnes +3",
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

	--The following sets augment the base TP set
	--Only 9 is needed with haste samba and /DNC.  /NIN needs 11 without samba and none with samba
	sets.DualWield = {
		waist = "Reiki Yotai",
		--left_ear="Eabani Earring",
	}

	sets.OffenseMode = {}

	--Base TP set to build off
	sets.OffenseMode.TP = { --~ Acc+328 Haste+43 DA+36 STP+26 STR+165 DT-52 Att+191 DEX+117
		range = Instrument.TP,
		goals = { body = "Ashera Harness", legs = "Volte Tights", neck = { name = "Bard's Charm +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", left_ear = "Telos Earring", right_ear = "Balder Earring +1", right_ring = "Chirich Ring +1" },
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Nyame Mail", priority = 7 }, --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = { name = "Bunzi's Gloves", priority = 1 }, --~ Acc+41 Haste+3 DA+8 DT-8 Att+41 DEX+29
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = { name = "Null Loop", priority = 2 }, --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 5 }, --~ Acc+8 STP+5 DT-5 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode.TP, { --~ Acc+328 Haste+43 DT-52 DA+36 M.Eva+701 STP+26 STR+165 HP+628
		goals = { body = "Ashera Harness", legs = "Fili Rhingrave +3", neck = { name = "Bard's Charm +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", left_ear = "Telos Earring", right_ear = "Balder Earring +1" },
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = { name = "Nyame Mail", priority = 7 }, --~ Acc+40 DT-9 Haste+3 M.Eva+139 DA+5 STR+42
		hands = { name = "Bunzi's Gloves", priority = 1 }, --~ Acc+41 DT-8 Haste+3 DA+8 M.Eva+112 Att+41
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ Acc+40 Haste+5 DT-8 M.Eva+150 STR+47 HP+114
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = { name = "Null Loop", priority = 2 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		right_ear = "Brutal Earring", --~ DA+5 STP+1
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode.TP, { --~ Acc+376 Haste+35 STP+22 DT-50 STR+144 DA+10 DEX+160 REGAIN+2
		goals = { body = "Ashera Harness", legs = "Volte Tights", neck = { name = "Bard's Charm +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", left_ear = "Telos Earring", right_ear = "Balder Earring +1", right_ring = "Chirich Ring +1" },
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Egbesu Frock", priority = 3 }, --~ Acc+45 Haste+3 STR+30 DT-7 DEX+33
		hands = "Aya. Manopolas +2", --~ Acc+43 Haste+4 DEX+53 STR+16 DT-3
		legs = { name = "Nyame Flanchard", priority = 5 }, --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is PDL and Enaged
	sets.OffenseMode.PDL = set_combine(sets.OffenseMode.TP, { --~ Acc+328 Haste+43 DA+36 STP+26 DT-52 STR+165 DEX+117 TA+2
		goals = { body = "Ashera Harness", legs = "Volte Tights", neck = { name = "Bard's Charm +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", left_ear = "Telos Earring", right_ear = "Balder Earring +1", left_ring = "Sroda Ring", right_ring = "Chirich Ring +1" },
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Nyame Mail", priority = 7 }, --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 DEX+24
		hands = { name = "Bunzi's Gloves", priority = 1 }, --~ Acc+41 Haste+3 DA+8 DT-8 DEX+29 STR+10
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ Acc+40 Haste+5 STR+47 DT-8 DA+2
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ Acc+43 Haste+3 DT-7 STR+23 DA+1 DEX+26
		neck = { name = "Null Loop", priority = 2 }, --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 5 }, --~ Acc+8 STP+5 DT-5
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is PDL and Enaged
	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.DT, { --~ Acc+325 Haste+39 M.Eva+724 DT-50 DA+37 MDB+35 STP+26 STR+141
		goals = { body = "Ashera Harness", legs = "Fili Rhingrave +3", neck = { name = "Bard's Charm +2", augments = { "Path: A" } }, waist = "Carrier's Sash", left_ear = "Telos Earring", right_ear = "Balder Earring +1" },
		head = { name = "Nyame Helm", priority = 5 }, --~ Acc+47 M.Eva+123 Haste+6 DT-7 DA+3 MDB+5
		body = { name = "Nyame Mail", priority = 7 }, --~ Acc+40 M.Eva+139 DT-9 Haste+3 MDB+8 DA+5
		hands = { name = "Bunzi's Gloves", priority = 1 }, --~ Acc+41 M.Eva+112 DT-8 Haste+3 DA+8 MDB+7
		legs = { name = "Bunzi's Pants", priority = 3 }, --~ Acc+41 M.Eva+150 Haste+5 DT-9 MDB+10 STR+25
		feet = { name = "Nyame Sollerets", priority = 4 }, --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = { name = "Null Loop", priority = 2 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 6 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is SB and Enaged (Augments the TP base set)
	sets.OffenseMode.SB = set_combine(sets.OffenseMode, {
		left_ring = { name = "Chirich Ring +1", bag = "wardrobe1", priority = 1 },
		right_ring = { name = "Chirich Ring +1", bag = "wardrobe2", priority = 2 },
	})

	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, {
		body = "Adamantite Armor",
		right_ring = "Moonlight Ring",
	})

	sets.TreasureHunter = {
		body = "Volte Jupon",
		legs = "Volte Hose",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+34 DT-38 HP+501 Haste+25
		range = Instrument.QuickMagic,
		goals = { hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = "Volte Brais", feet = "Fili Cothurnes +3", neck = "Voltsurge Torque", waist = "Witful Belt", left_ear = "Etiolation Earring", right_ear = "Tuisto Earring", right_ring = "Weather. Ring" },
		head = { name = "Bunzi's Hat", priority = 1 }, --~ FC+10 DT-7 Haste+6 HP+50
		body = { name = "Inyanga Jubbah +2", priority = 4 }, --~ FC+14 HP+85 Haste+2
		hands = { name = "Nyame Gauntlets", priority = 5 }, --~ DT-7 HP+91 Haste+3
		legs = "Limbo Trousers", --~ FC+3 Haste+6 HP+47
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ DT-7 HP+68 Haste+3
		neck = { name = "Null Loop", priority = 2 }, --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = { name = "Alabaster Earring", priority = 6 }, --~ DT-5 HP+100 Haste+5
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}  -- 81 FC and 10 Quick Magic

	-- Used for Songs (now easy to max Fast Cast so not needed)
	sets.Precast.Songs = {}
	-- Used for "-Cure casting time"
	sets.Precast.Cure = {}
	-- Used for "-Enhancing casting time"
	sets.Precast.Enhancing = {}
	-- Used for "Utsusemi casting time"
	sets.Precast.Utsusemi = {}
	-- Used for "Blue Magic casting time"
	sets.Precast.Blue_Magic = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	-- Default song duration / strength
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	-- Reduce Durations for Dummy songs (Ballad is lowest duration)
	sets.Midcast.DummySongs = set_combine(sets.Idle, {})

	-- Cure Set
	sets.Midcast.Cure = {
		range = { name = "Linos", augments = { 'Mag. Evasion+15', '"Fast Cast"+6', 'HP+20' } },
		head = { name = "Kaykaus Mitra +1", augments = { 'MP+80', '"Cure" spellcasting time -7%', 'Enmity-6' } },
		body = { name = "Kaykaus Bliaut +1", augments = { 'MP+80', '"Cure" potency +6%', '"Conserve MP"+7' } },
		hands = { name = "Kaykaus Cuffs +1", augments = { 'MP+80', '"Cure" spellcasting time -7%', 'Enmity-6' } },
		legs = { name = "Kaykaus Tights +1", augments = { 'MP+80', '"Cure" spellcasting time -7%', 'Enmity-6' } },
		feet = { name = "Kaykaus Boots +1", augments = { 'MP+80', '"Cure" spellcasting time -7%', 'Enmity-6' } },
		neck = "Loricate Torque +1",
		waist = "Plat. Mog. Belt",
		left_ear = "Odnowa Earring +1",
		right_ear = "Alabaster Earring",
		left_ring = "Murky Ring",
		right_ring = "Defending Ring",
		back = { name = "Intarabus's Cape", augments = { 'CHR+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10', 'Phys. dmg. taken-10%' } },
	}  -- 50% Cure Potency / 15% Cure Potency II

	sets.Midcast.Regen = {}
	sets.Midcast.Refresh = {}

	-- Base set for duration
	sets.Midcast.Enhancing = { --~ Enh. skill+25 DT-50 FC+14 Conserve MP+8 Haste+19 MDT-8
		sub = "Ammurapi Shield",
		range = { name = "Linos", augments = { 'Mag. Evasion+15', '"Fast Cast"+6', 'HP+20' } },
		goals = { body = { name = "Telchine Chas.", augments = { "Enh. Mag. eff. dur. +10" } }, neck = "Incanter's Torque", waist = "Embla Sash" },
		head = "Umuthi Hat", --~ Enh. skill+13 Haste+6
		body = "Inyanga Jubbah +2", --~ FC+14 MDT-8 Haste+2
		hands = "Bunzi's Gloves", --~ DT-8 Haste+3
		legs = "Bunzi's Pants", --~ DT-9 Haste+5
		feet = "Nyame Sollerets", --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Calamitous Earring", --~ Conserve MP+4
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Perimede Cape", --~ Enh. skill+7
	}

	--Used for elemental Bar Magic Spells
	sets.Midcast.Enhancing.Elemental = {}
	sets.Midcast.Enhancing.Status = {}
	sets.Midcast.Enhancing.Skill = {}
	sets.Midcast.Enhancing.Gain = {}

	-- Curaga Set (different rules than cure)
	sets.Midcast.Curaga = sets.Midcast.Cure

	-- Cursna Set
	sets.Midcast.Cursna = set_combine(sets.Midcast.Cure, {
		range = { name = "Linos", augments = { 'Mag. Evasion+15', '"Fast Cast"+6', 'HP+20' } },
		head = { name = "Kaykaus Mitra +1", augments = { 'MP+80', '"Cure" spellcasting time -7%', 'Enmity-6' } },
		body = "Adamantite Armor",
		hands = "Inyan. Dastanas +2",
		legs = { name = "Kaykaus Tights +1", augments = { 'MP+80', '"Cure" spellcasting time -7%', 'Enmity-6' } },
		feet = "Gende. Galosh. +1",
		neck = "Loricate Torque +1",
		waist = "Witful Belt",
		left_ear = "Odnowa Earring +1",
		right_ear = "Alabaster Earring",
		left_ring = "Menelaus's Ring",
		right_ring = "Haoma's Ring",
		back = { name = "Intarabus's Cape", augments = { 'CHR+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'Mag. Acc.+10', '"Fast Cast"+10', 'Phys. dmg. taken-10%' } },
	})

	sets.Midcast.Divine = {}
	sets.Midcast.Phalanx = {}

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = { --~ M.Acc+376 MND+213 INT+190 Enf. duration+10 DT-55
		sub = "Ammurapi Shield",
		range = Instrument.Potency,
		goals = { head = "Brioso Roundlet +4", body = "Brioso Just. +4", hands = "Brioso Cuffs +4", legs = "Fili Rhingrave +3", feet = "Brioso Slippers +4", neck = "Mnbw. Whistle +1", left_ring = "Stikini Ring +1", right_ring = "Stikini Ring +1" },
		head = "Null Masque", --~ M.Acc+50 MND+50 INT+28 DT-10
		body = "Egbesu Frock", --~ M.Acc+45 MND+45 INT+45 DT-7
		hands = "Bunzi's Gloves", --~ M.Acc+41 MND+47 INT+34 DT-8
		legs = "Bunzi's Pants", --~ M.Acc+41 MND+38 INT+51 DT-9
		feet = "Bunzi's Sabots", --~ M.Acc+41 MND+33 INT+32 DT-6
		neck = "Null Loop", --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Digni. Earring", --~ M.Acc+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	}

	sets.Midcast.Enfeebling.MACC = {}
	sets.Midcast.Enfeebling.Potency = {}
	sets.Midcast.Enfeebling.Duration = {}

	-- Bard Specific Sets

	-- Max duration
	sets.Midcast.Lullaby = set_combine(sets.Midcast.Enfeebling, {
		range = Instrument.Honor,
		body = "Fili Hongreline +3",
		legs = "Inyanga Shalwar +2",
	})

	sets.Midcast.Finale = {}
	sets.Midcast.Requiem = {}
	sets.Midcast.Elegy = {}
	sets.Midcast.Prelude = {}
	sets.Midcast.Madrigal = { head = "Fili Calot +3" }
	sets.Midcast.Minuet = { body = "Fili Hongreline +3" }
	sets.Midcast.March = { hands = "Fili Manchettes +3" }
	sets.Midcast.Ballad = { legs = "Fili Rhingrave +3" }
	sets.Midcast.Scherzo = { feet = "Fili Cothurnes +3" }
	sets.Midcast.Mazurka = {}
	sets.Midcast.Paeon = { head = "Brioso Roundlet +4" }
	sets.Midcast.Threnody = { body = "Mou. Manteel +1" }
	sets.Midcast.Minne = { legs = "Mou. Seraweels +1" }
	sets.Midcast.Mambo = {}
	sets.Midcast.Carol = { hands = "Mousai Gages +1" }
	sets.Midcast.Etude = { head = "Mousai Turban +1" }
	sets.Midcast.Dirge = {}
	sets.Midcast.Sirvente = {}
	sets.Midcast.Aria = {}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = { waist = "Siegel Sash" }

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-- Job Abilities
	sets.JA = {}

	sets.JA["Nightingale"] = {
		feet = { name = "Bihu Slippers +4", augments = { 'Enhances "Nightingale" effect' } },
	}

	sets.JA["Troubadour"] = {
		body = { name = "Bihu Just. +4", augments = { 'Enhances "Troubadour" effect' } },
	}

	sets.JA["Soul Voice"] = {
		legs = { name = "Bihu Cannions +4", augments = { 'Enhances "Soul Voice" effect' } },
	}

	sets.JA["Tenuto"] = {}
	sets.JA["Marcato"] = {}
	sets.JA["Clarion"] = {}
	sets.JA["Pianissimo"] = {}

	-- Dancer JA Section

	sets.Flourish = set_combine(sets.Idle.DT, {})
	sets.Jig = set_combine(sets.Idle.DT, {})
	sets.Step = set_combine(sets.Idle.DT, { --~ Acc+376 Haste+35 STP+22 DT-50 STR+144 DA+10 DEX+160 REGAIN+2
		goals = { head = "Fili Calot +3", body = "Adamantite Armor", legs = "Fili Rhingrave +3", feet = "Fili Cothurnes +3", waist = "Carrier's Sash", right_ear = "Sanare Earring", right_ring = "Shadow Ring" },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Egbesu Frock", --~ Acc+45 Haste+3 STR+30 DT-7 DEX+33
		hands = "Aya. Manopolas +2", --~ Acc+43 Haste+4 DEX+53 STR+16 DT-3
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})
	sets.Samba = set_combine(sets.Idle.DT, {})

	sets.Waltz = set_combine(sets.Idle.DT, { --~ CHR+179 VIT+198 DT-51 HP+744
		range = Instrument.Idle,
		goals = { head = "Fili Calot +3", body = "Adamantite Armor", legs = "Dashing Subligar", feet = "Fili Cothurnes +3", waist = "Carrier's Sash", right_ear = "Sanare Earring", right_ring = "Shadow Ring" },
		head = "Null Masque", --~ CHR+28 VIT+50 DT-10 HP+100
		body = "Nyame Mail", --~ CHR+35 VIT+42 DT-9 HP+136
		hands = "Nyame Gauntlets", --~ CHR+24 VIT+44 DT-7 HP+91
		legs = "Nyame Flanchard", --~ CHR+24 VIT+30 DT-8 HP+114
		feet = "Nyame Sollerets", --~ CHR+38 VIT+24 DT-7 HP+68
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Regal Earring", --~ CHR+10
		left_ring = "Moonlight Ring", --~ DT-5 HP+110
		right_ring = "Metamor. Ring +1", --~ CHR+6
		back = "Twilight Cape", --~ HP+25
	})  -- 24% Potency

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ DEX+147 WSD+25 Acc+325 Att+261 STR+170 TP Bonus+250 DA+24 DT-43
		range = Instrument.WS,
		goals = { body = "Bihu Just. +4", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ WSD+7 DEX+25 Acc+47 Att+53 STR+26 DA+3
		body = "Nyame Mail", --~ WSD+9 DEX+24 STR+42 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ DEX+42 WSD+3 Acc+40 Att+41 STR+17 DA+2
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ DEX+26 WSD+3 Acc+43 Att+39 STR+23 DT-7
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Domin. Earring +1", --~ DEX+10 Acc+11
		left_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		right_ring = "Lehko's Ring", --~ DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	-- Equipment to augment the Melee WS for Physical Damage Limit (Capped Attack)
	sets.WS.PDL = set_combine(sets.WS, { --~ WSD+25 Acc+328 STR+170 TP Bonus+250 DA+27 DT-48 TA+4
		goals = { left_ring = "Sroda Ring", right_ring = "Sroda Ring" },
		head = "Nyame Helm", --~ WSD+7 Acc+47 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 STR+17 DA+2 DT-7
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 DA+2 DT-8
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Cessance Earring", --~ DA+3 Acc+6
		left_ring = "Moonlight Ring", --~ Acc+8 DT-5
		right_ring = "Hetairoi Ring", --~ TA+2
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	--The following sets augment the WS base set
	sets.WS.WSD = set_combine(sets.WS, { goals = sets.WS.goals })

	sets.WS.MAB = set_combine(sets.WS, {
		range = Instrument.MAB,
		body = "Nyame Mail",
		neck = "Sibyl Scarf",
		waist = "Orpheus's Sash",
		left_ring = "Metamor. Ring +1",
		back = { name = "Intarabus's Cape", augments = { 'INT+20', 'Mag. Acc+20 /Mag. Dmg.+20', 'INT+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+371 DEX+157 WSD+23 STR+142 TP Bonus+250 Att+165
		goals = { body = "Bihu Just. +4", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Egbesu Frock", --~ Acc+45 DEX+33 WSD+10 STR+30
		hands = "Aya. Manopolas +2", --~ Acc+43 DEX+53 STR+16
		legs = "Nyame Flanchard", --~ Acc+40 WSD+3 STR+47 Att+39
		feet = "Nyame Sollerets", --~ Acc+43 DEX+26 WSD+3 STR+23 Att+39
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		left_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		right_ring = "Moonlight Ring", --~ Acc+8 Att+8
		back = "Null Shawl", --~ Acc+50
	})

	sets.WS.MEVA = set_combine(sets.WS, { --~ M.Eva+754 Acc+357 DT-51 WSD+25 Att+259 STR+158 TP Bonus+250 DA+19
		goals = { body = "Bihu Just. +4", waist = "Carrier's Sash", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ M.Eva+123 WSD+7 Acc+47 Att+53 DT-7 STR+26
		body = "Nyame Mail", --~ M.Eva+139 WSD+9 STR+42 Att+53 DT-9 Acc+40
		hands = "Nyame Gauntlets", --~ M.Eva+112 Acc+40 DT-7 Att+41 WSD+3 STR+17
		legs = "Nyame Flanchard", --~ M.Eva+150 STR+47 Acc+40 DT-8 Att+39 WSD+3
		feet = "Nyame Sollerets", --~ M.Eva+150 Acc+43 DT-7 Att+39 WSD+3 STR+23
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30 M.Eva+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Odnowa Earring +1", --~ DT-3 Acc+5 STR+3
		left_ring = "Moonlight Ring", --~ DT-5 Acc+8 Att+8
		right_ring = "Ilabrat Ring", --~ Att+25
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7
	})

	sets.WS.CRIT = set_combine(sets.WS, { --~ Acc+325 STR+170 DEX+147 Att+261 WSD+25 DA+24 Crit+10 TP Bonus+250
		goals = { body = "Bihu Just. +4", neck = "Fotia Gorget", waist = "Fotia Belt" },
		head = "Nyame Helm", --~ Acc+47 Att+53 STR+26 DEX+25 WSD+7 DA+3
		body = "Nyame Mail", --~ Acc+40 STR+42 WSD+9 Att+53 DEX+24 DA+5
		hands = "Nyame Gauntlets", --~ Acc+40 DEX+42 Att+41 STR+17 WSD+3 DA+2
		legs = "Nyame Flanchard", --~ Acc+40 STR+47 Att+39 WSD+3 DA+2 DT-8
		feet = "Nyame Sollerets", --~ Acc+43 DEX+26 STR+23 Att+39 WSD+3 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Ilabrat Ring", --~ Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS.SB = {
		left_ring = { name = "Chirich Ring +1", bag = "wardrobe1", priority = 1 },
		right_ring = { name = "Chirich Ring +1", bag = "wardrobe2", priority = 2 },
	}

	sets.WS["Savage Blade"] = set_combine(sets.WS.WSD, { --~ STR+180 TP Bonus+250 MND+171 WSD+25 Acc+272 Att+299 DA+24 DEX+127
		goals = { body = "Bihu Just. +4", left_ring = "Sroda Ring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ WSD+7 STR+26 MND+26 Acc+47 Att+53 DEX+25
		body = "Nyame Mail", --~ WSD+9 STR+42 MND+37 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ MND+40 WSD+3 STR+17 Acc+40 Att+41 DEX+42
		legs = "Nyame Flanchard", --~ STR+47 MND+32 WSD+3 Acc+40 Att+39 DA+2
		feet = "Nyame Sollerets", --~ STR+23 MND+26 WSD+3 Acc+43 Att+39 DEX+26
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Regal Earring", --~ MND+10
		left_ring = "Ilabrat Ring", --~ Att+25 DEX+10
		right_ring = "Moonlight Ring", --~ Acc+8 Att+8 DT-5
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS["Mordant Rime"] = set_combine(sets.WS, { --~ CHR+161 WSD+25 Acc+321 DEX+137 Att+261 STR+170 DA+24 DT-43
		range = Instrument.Mordant,
		goals = { body = "Bihu Just. +4", neck = { name = "Bard's Charm +2", augments = { "Path: A" } }, waist = "Grunfeld Rope", left_ear = "Ishvara Earring", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ WSD+7 CHR+24 Acc+47 Att+53 DEX+25 STR+26
		body = "Nyame Mail", --~ WSD+9 CHR+35 Att+53 DEX+24 Acc+40 STR+42
		hands = "Nyame Gauntlets", --~ CHR+24 DEX+42 WSD+3 Acc+40 Att+41 STR+17
		legs = "Nyame Flanchard", --~ CHR+24 WSD+3 Acc+40 Att+39 STR+47 DA+2
		feet = "Nyame Sollerets", --~ CHR+38 DEX+26 WSD+3 Acc+43 Att+39 STR+23
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 TA+2 STR+15 Att+10
		left_ear = "Regal Earring", --~ CHR+10
		right_ear = "Domin. Earring +1", --~ DEX+10 Acc+11
		left_ring = "Ilabrat Ring", --~ Att+25 DEX+10
		right_ring = "Metamor. Ring +1", --~ CHR+6
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	sets.WS["Eviceration"] = sets.WS.CRIT

	sets.WS["Aeolian Edge"] = set_combine(sets.WS.MAB, { --~ MAB+174 WSD+27 M.Acc+262 INT+190 TP Bonus+250 DEX+146 M.Dmg+10
		goals = { waist = "Orpheus's Sash", right_ring = "Epaminondas's Ring" },
		head = "Nyame Helm", --~ MAB+30 WSD+7 M.Acc+40 INT+28 DEX+25
		body = "Egbesu Frock", --~ MAB+30 WSD+10 INT+45 M.Acc+45 DEX+33 M.Dmg+10
		hands = "Nyame Gauntlets", --~ MAB+30 DEX+42 M.Acc+40 INT+28 WSD+3
		legs = "Nyame Flanchard", --~ MAB+30 INT+44 M.Acc+40 WSD+3
		feet = "Nyame Sollerets", --~ MAB+30 M.Acc+40 DEX+26 INT+25 WSD+3
		neck = "Sibyl Scarf", --~ MAB+10 INT+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Moonshade Earring", --~ TP Bonus+250
		right_ear = "Regal Earring", --~ MAB+7 INT+10
		left_ring = "Lehko's Ring", --~ DEX+10
		right_ring = "Ilabrat Ring", --~ DEX+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.WS["Burning Blade"] = sets.WS.MAB
	sets.WS["Shining Blade"] = set_combine(sets.WS.MAB, { right_ring = "Weather. Ring" })
	sets.WS["Shining Strike"] = set_combine(sets.WS.MAB, { right_ring = "Weather. Ring" })

	sets.WS["Shell Crusher"] = set_combine(sets.WS.WSD, { right_ring = "Sroda Ring" })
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

-- Function is called when the job lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
