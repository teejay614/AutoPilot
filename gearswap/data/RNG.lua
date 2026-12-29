--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "14"
MacroBook = "13"  -- Sub Job macro pallets can be defined in the sub_job_change_custom function below
MacroSet = "1"

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

-- Threshold for Ammunition Warning
Ammo_Warning_Limit = 99

-- Add CRIT the base modes to allow AM3 Critical Builds
state.OffenseMode:options('TP','ACC','DT','PDL','CRIT','SB','True Shot')
state.OffenseMode:set('TP')

--Modes for specific to Ranger
state.WeaponMode:options("Mpaca's Bow", 'Naegling', 'Tauret', 'Dolichenus')
state.WeaponMode:set("Mpaca's Bow")

--Enable JobMode for UI.
UI_Name = 'TP Mode'

--Melee or Ranged Mode
state.JobMode:options('Standard','Melee','Ranged','Subtle Blow')
state.JobMode:set('Standard')

-- Initialize Player
jobsetup (LockStylePallet,MacroBook,MacroSet)

-- Goal is 2000 HP

function get_sets()
	-- ============================================================================
	-- AMMO AND INSTRUMENTS
	-- ============================================================================

	--Set the ammo type for each WeaponMode (above): Bullet, Arrow, Bolt
	--This allows for generic gear sets such as ammo=Ammo.RA for Midcast.RA as an example.
	Ranged_Weapons = {
		{ WeaponMode = "Naegling", Type = "Bolt" },
		{ WeaponMode = "Dolichenus", Type = "Bolt" },
		{ WeaponMode = "Fomalhaut", Type = "Bullet" },
		{ WeaponMode = "Annihilator", Type = "Bullet" },
		{ WeaponMode = "Fail-Not", Type = "Arrow" },
		{ WeaponMode = "Yoichinoyumi", Type = "Arrow" },
		{ WeaponMode = "Gastraphetes", Type = "Bolt" },
		{ WeaponMode = "Tauret", Type = "Bolt" },
		{ WeaponMode = "Mpaca's Bow", Type = "Arrow" },
	}

	-- Ammo Selection - will choose based off equiped weapon and the OffenseMode
	Ammo.Bullet.TP = "Chrono Bullet"  -- TP Ammo
	Ammo.Bullet.ACC = "Eradicating Bullet"  -- Accuracy Ammo
	Ammo.Bullet.CRIT = "Eradicating Bullet"  -- Critical Hit Mode Ammo
	Ammo.Bullet.WS = "Chrono Bullet"  -- Default WS Ammo
	Ammo.Bullet.WSD = "Chrono Bullet"  -- Weaponskill Damage
	Ammo.Bullet.MAB = "Chrono Bullet"  -- Magic Attack Bonus
	Ammo.Bullet.MACC = "Chrono Bullet"  -- Magic Accuracy
	Ammo.Bullet.MAG_WS = "Chrono Bullet"  -- Magic Weaponskills
	Ammo.Bullet.PHY_WS = "Chrono Bullet"  -- Physical Weaponskills

	Ammo.Arrow.TP = "Chrono Arrow"  -- TP Ammo
	Ammo.Arrow.ACC = "Chrono Arrow"  -- Accuracy Ammo
	Ammo.Arrow.CRIT = "Chrono Arrow"  -- Critical Hit Mode Ammo
	Ammo.Arrow.WS = "Chrono Arrow"  -- Default WS Ammo
	Ammo.Arrow.WSD = "Chrono Arrow"  -- Weaponskill Damage
	Ammo.Arrow.MAB = "Chrono Arrow"  -- Magic Attack Bonus
	Ammo.Arrow.MACC = "Chrono Arrow"  -- Magic Accuracy
	Ammo.Arrow.MAG_WS = "Chrono Arrow"  -- Magic Weaponskills
	Ammo.Arrow.PHY_WS = "Chrono Arrow"  -- Physical Weaponskills

	Ammo.Bolt.TP = "Quelling Bolt"  -- TP Ammo
	Ammo.Bolt.ACC = "Quelling Bolt"  -- Accuracy Ammo
	Ammo.Bolt.CRIT = "Quelling Bolt"  -- Critical Hit Mode Ammo
	Ammo.Bolt.WS = "Quelling Bolt"  -- Default WS Ammo
	Ammo.Bolt.WSD = "Quelling Bolt"  -- Weaponskill Damage
	Ammo.Bolt.MAB = "Quelling Bolt"  -- Magical Weaponskills
	Ammo.Bolt.MACC = "Quelling Bolt"  -- Magic Accuracy
	Ammo.Bolt.MAG_WS = "Quelling Bolt"  -- Magic Weaponskills
	Ammo.Bolt.PHY_WS = "Quelling Bolt"  -- Physical Weaponskills

	--Modes to select correct ammo based off weapon type
	Ammo.TP = Ammo[state.RAMode.value].TP
	Ammo.ACC = Ammo[state.RAMode.value].ACC
	Ammo.CRIT = Ammo[state.RAMode.value].CRIT
	Ammo.WS = Ammo[state.RAMode.value].WS
	Ammo.WSD = Ammo[state.RAMode.value].WSD
	Ammo.MAB = Ammo[state.RAMode.value].MAB
	Ammo.MACC = Ammo[state.RAMode.value].MACC
	Ammo.MAG_WS = Ammo[state.RAMode.value].MAG_WS
	Ammo.PHY_WS = Ammo[state.RAMode.value].PHY_WS

	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Naegling'] = {
		main = "Naegling",
		sub = { name = "Gleti's Knife", augments = { 'Path: A' } },
		range = "Gleti's Crossbow",
		goals = { range = { name = "Anarchy +2", augments = { 'Delay:+60', 'TP Bonus +1000' } } },
	}

	sets.Weapons["Mpaca's Bow"] = {
		main = "Gleti's Knife",
		sub = "Ternion Dagger +1",
		range = "Mpaca's Bow",
	}

	-- Wishlist: not in your gear yet (Perun +1, Kustawi +1, Fomalhaut), so 'Fomalhaut' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Fomalhaut'] = {
		main = { name = "Perun +1", augments = { 'Path: A' } },
		sub = { name = "Kustawi +1", augments = { 'Path: A' } },
		range = { name = "Fomalhaut", augments = { 'Path: A' } },
	}

	-- Wishlist: not in your gear yet (Kustawi +1, Annihilator), so 'Annihilator' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Annihilator'] = {
		main = { name = "Gleti's Knife", augments = { 'Path: A' } },
		sub = { name = "Kustawi +1", augments = { 'Path: A' } },
		range = { name = "Annihilator", augments = { 'Path: A' } },
	}

	-- Wishlist: not in your gear yet (Perun +1, Gastraphetes), so 'Gastraphetes' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Gastraphetes'] = {
		main = { name = "Perun +1", augments = { 'Path: A' } },
		sub = { name = "Gleti's Knife", augments = { 'Path: A' } },
		range = { name = "Gastraphetes", augments = { 'Path: A' } },
	}

	-- Wishlist: not in your gear yet (Perun +1, Kustawi +1, Fail-Not), so 'Fail-Not' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Fail-Not'] = {
		main = { name = "Perun +1", augments = { 'Path: A' } },
		sub = { name = "Kustawi +1", augments = { 'Path: A' } },
		range = { name = "Fail-Not", augments = { 'Path: A' } },
	}

	sets.Weapons['Tauret'] = {
		main = "Tauret",
		sub = "Ternion Dagger +1",
		range = "Gleti's Crossbow",
		goals = { range = { name = "Anarchy +2", augments = { 'Delay:+60', 'TP Bonus +1000' } } },
	}

	-- Wishlist: not in your gear yet (Perun +1, Kustawi +1, Yoichinoyumi), so 'Yoichinoyumi' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Yoichinoyumi'] = {
		main = { name = "Perun +1", augments = { 'Path: A' } },
		sub = { name = "Kustawi +1", augments = { 'Path: A' } },
		range = "Yoichinoyumi",
	}

	sets.Weapons['Dolichenus'] = {
		main = "Dolichenus",
		sub = "Gleti's Knife",
		range = "Gleti's Crossbow",
		goals = { sub = "Crepuscular Knife", range = { name = "Anarchy +2", augments = { 'Delay:+60', 'TP Bonus +1000' } } },
	}

	sets.Weapons.Melee = {
		main = "Gleti's Knife",
		sub = "Ternion Dagger +1",
	}

	sets.Weapons.Ranged = {
		main = { name = "Perun +1", augments = { 'Path: A' } },
		sub = { name = "Kustawi +1", augments = { 'Path: A' } },
	}

	sets.Weapons['Subtle Blow'] = {
		main = { name = "Ternion Dagger +1", augments = { 'Path: A' } },  -- SB 9
		sub = { name = "Gleti's Knife", augments = { 'Path: A' } },  -- Used for SB II
	}

	sets.Weapons.Shield = { sub = "Nusku Shield" }

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT,Refresh,Regen with NO movement gear
	sets.Idle = { --~ PDT-56 MDT-50 M.Eva+731 Refresh+1 Regain+4 DEF+800 MDB+35 Regen+6 HP+619 Eva+566
		goals = { waist = "Carrier's Sash", right_ear = "Sanare Earring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = "Nyame Mail", --~ DT-9 M.Eva+139 DEF+189 MDB+8 Eva+102 HP+136
		hands = "Nyame Gauntlets", --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = "Nyame Flanchard", --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = "Nyame Sollerets", --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = "Alabaster Earring", --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	-- 'TP','ACC','DT','PDL','CRIT'
	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.PDL = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.CRIT = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { sub = { name = "Gleti's Knife", augments = { 'Path: A' } }, goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})
	sets.Idle['True Shot'] = set_combine(sets.Idle, {})

	sets.Movement = { legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } } }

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

	--Base TP set to build off when melee'n
	sets.OffenseMode = { --~ Acc+304 Haste+54 STP+72 DA+17 DT-50 STR+126 DEX+188 PDL+17
		goals = { head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = { name = "Adhemar Jacket +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		ammo = Ammo.TP,
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Iskur Gorget", --~ STP+8
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--Set focuses on maximum TP gain
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	--This set is used when OffenseMode is set to DT and enaged
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+54 DT-50 STP+72 M.Eva+701 DA+17 STR+126 DEX+188
		goals = { hands = "Amini Glove. +3", legs = "Amini Bragues +3" },
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Iskur Gorget", --~ STP+8 HP+30
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Murky Ring", --~ DT-10 Acc+4
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is set to PDL and enaged
	sets.OffenseMode.PDL = set_combine(sets.OffenseMode, { --~ Acc+304 Haste+54 STP+72 DA+17 DT-50 PDL+17 STR+126 DEX+188
		goals = { body = "Amini Caban +3", neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 PDL+6 DT-9 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 PDL+4 STR+25
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 PDL+5 STR+28 DT-7
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 PDL+2 DT-4
		neck = "Iskur Gorget", --~ STP+8
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+411 Haste+40 STP+59 DT-50 STR+113 DEX+193 DA+7 PDL+26
		goals = { head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = { name = "Adhemar Jacket +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Samnuha Tights", augments = { "STR+10", "DEX+10", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+3" } }, neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Amini Earring +2", --~ Acc+16 PDL+9 Crit+6 STR+7
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is CRIT and Engaged
	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode.DT, { --~ Acc+308 Haste+46 Crit+23 STP+45 DA+18 DEX+185 DT-52 STR+155
		goals = { hands = "Amini Glove. +3", legs = "Amini Bragues +3", neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 DEX+28 STR+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DEX+49 DT-9 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Mummu Kecks +2", --~ Acc+45 Haste+6 Crit+7 STR+33 DT-5 DEX+11
		feet = "Nyame Sollerets", --~ Acc+43 Haste+3 DEX+26 STR+23 DT-7 DA+1
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Sherida Earring", --~ DA+5 STP+5 DEX+5 STR+5
		right_ear = "Amini Earring +2", --~ Acc+16 Crit+6 PDL+9 STR+7
		left_ring = "Lehko's Ring", --~ Haste+10 Crit+10 STP+10 DEX+10
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode.SB = set_combine(sets.OffenseMode.DT, { --~ Acc+306 Haste+34 SB+30 STP+48 DA+14 DT-51 STR+121 SB II+5
		goals = { hands = "Amini Glove. +3", legs = "Amini Bragues +3", neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Mummu Gamash. +2", --~ Acc+42 Haste+4 SB+9 DEX+37 Crit+5 STR+16
		neck = "Bathy Choker +1", --~ SB+11
		waist = "Sarissapho. Belt", --~ Haste+3 SB+5 TA+2 DA+2
		left_ear = "Sherida Earring", --~ SB II+5 DA+5 STP+5 STR+5 DEX+5
		right_ear = "Digni. Earring", --~ Acc+10 SB+5 STP+3
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.OffenseMode['True Shot'] = set_combine(sets.OffenseMode.DT, {})

	--The following sets augment the OffenseMode set above for Dual Wielding
	sets.DualWield = {
		back = { name = "Belenus's Cape", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'Accuracy+10', '"Dual Wield"+10', 'Damage taken-5%' } },
	}

	sets.TreasureHunter = {
		body = "Volte Jupon",
		feet = "Volte Boots",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = { ammo = Ammo.TP }

	-- 70 snapshot is Cap
	-- Velocity Shot is seperate term - JA of Ranger
	-- Rapid shot is like quick magic
	-- Snapshot is like Fast Cast

	-- True Shot Ranges (Increases RA and WS and)
	-- Distances listed below are effected by Monster Size
	-- Gun ~6.5 yalms
	-- Short Bow ~8.6 yalms
	-- Crossbow ~10.7 yalms
	-- Long Bow ~ 11.8 yalms

	-- Flurry is 15% Snapshot
	-- Flurry II 30% Snapshot

	-- Rapid Shot is a Job Trait of Ranger - 30%

	--No flurry - 60 Snapshot needed (Assuming 10% from Merits)
	-- Snapshot / Rapidshot
	sets.Precast.RA = set_combine(sets.Precast, { --~ Snapshot+39 Rapid Shot+5 DT-27
		goals = { body = "Amini Caban +3", hands = { name = "Carmine Fin. Ga. +1", augments = { "Rng.Atk.+20", "\"Mag.Atk.Bns.\"+12", "\"Store TP\"+6" } }, legs = "Orion Braccae +3", feet = { name = "Adhe. Gamashes +1", augments = { "HP+65", "\"Store TP\"+7", "\"Snapshot\"+10" } }, neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, right_ear = "Tuisto Earring", back = { name = "Belenus's Cape", augments = { "HP+60", "HP+20", "\"Snapshot\"+10" } } },
		left_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' }, priority = 2 },
		head = { name = "Nzame Visor", priority = 2 }, --~ Snapshot+7 DT-3
		body = { name = "Nzame Jerkin", priority = 4 }, --~ Snapshot+9 DT-6
		hands = { name = "Ikenga's Gloves", priority = 1 }, --~ Snapshot+7
		legs = { name = "Ikenga's Trousers", priority = 3 }, --~ Snapshot+8
		feet = "Ikenga's Clogs", --~ Snapshot+5
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Yemaya Belt", --~ Rapid Shot+5
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5
		right_ear = "Odnowa Earring +1", --~ DT-3
		right_ring = "Crepuscular Ring", --~ Snapshot+3
		back = "Solemnity Cape", --~ DT-4
	})  --60 Snapshot / 29 Rapidshot / 11% Velocity Shot

	-- Flurry - 45 Snapshot Needed
	sets.Precast.RA.Flurry = set_combine(sets.Precast.RA, {
		head = "Orion Beret +3",
		legs = { name = "Adhemar Kecks +1", augments = { 'AGI+12', '"Rapid Shot"+13', 'Enmity-6' } },  -- 10/13
	})  --45 Snapshot / 60 Rapidshot / 11% Velocity Shot

	-- Flurry II - 30 Snapshot Needed
	sets.Precast.RA.Flurry_II = set_combine(sets.Precast.RA.Flurry, {
		feet = { name = "Pursuer's Gaiters", augments = { 'Rng.Acc.+10', '"Rapid Shot"+10', '"Recycle"+15' } },
	})  --35 Snapshot / 70 Rapidshot / 11% Velocity Shot

	-- Fast Cast for magic such as Utsusemi
	sets.Precast.FastCast = { --~ FC+10 DT-51 HP+515 Haste+31 HP%+10
		goals = { head = { name = "Carmine Mask +1", augments = { "Accuracy+20", "Mag. Acc.+12", "\"Fast Cast\"+4" } }, hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, feet = { name = "Carmine Greaves +1", augments = { "HP+80", "MP+80", "Phys. dmg. taken -4" } }, neck = "Voltsurge Torque", waist = "Siegel Sash", right_ear = "Etiolation Earring", right_ring = "Weather. Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "\"Store TP\"+10", "Damage taken-5%" } } },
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
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4
	}  -- 77 FC for Utsusemi (80 is cap)

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	-- Ranged Attack Gear (Normal Midshot)
	sets.Midcast.RA = set_combine(sets.Midcast, { --~ R.Acc+394 STP+72 AGI+190 Crit+10 PDL+20 DT-51
		goals = { head = { name = "Arcadian Beret +3", augments = { "Enhances \"Recycle\" effect" } }, body = "Amini Caban +3", hands = "Amini Glove. +3", legs = "Amini Bragues +3", waist = { name = "Tellen Belt", augments = { "Path: A" } }, left_ear = "Telos Earring", left_ring = "Chirich Ring +1", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = Ammo.RA,
		head = "Malignance Chapeau", --~ R.Acc+50 AGI+33 STP+8 PDL+3 DT-6
		body = "Malignance Tabard", --~ R.Acc+50 AGI+42 STP+11 PDL+6 DT-9
		hands = "Malignance Gloves", --~ R.Acc+50 STP+12 AGI+24 PDL+4 DT-5
		legs = "Malignance Tights", --~ R.Acc+50 AGI+42 STP+10 PDL+5 DT-7
		feet = "Malignance Boots", --~ R.Acc+50 AGI+49 STP+9 PDL+2 DT-4
		neck = "Null Loop", --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Alabaster Earring", --~ DT-5
		right_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ STP+10 Crit+10
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})  -- With Recycle Merits 101 Recycle for TP bonus and Ammo Save

	-- Ranged Attack Gear (High Accuracy Midshot)
	sets.Midcast.RA.ACC = set_combine(sets.Midcast.RA, { --~ R.Acc+404 AGI+190 STP+68 PDL+20 DT-51
		goals = { head = { name = "Arcadian Beret +3", augments = { "Enhances \"Recycle\" effect" } }, body = "Amini Caban +3", hands = "Amini Glove. +3", legs = "Amini Bragues +3", waist = { name = "Tellen Belt", augments = { "Path: A" } }, left_ear = "Telos Earring", left_ring = "Chirich Ring +1", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = Ammo.ACC,
		head = "Malignance Chapeau", --~ R.Acc+50 AGI+33 STP+8 PDL+3 DT-6
		body = "Malignance Tabard", --~ R.Acc+50 AGI+42 STP+11 PDL+6 DT-9
		hands = "Malignance Gloves", --~ R.Acc+50 AGI+24 STP+12 PDL+4 DT-5
		legs = "Malignance Tights", --~ R.Acc+50 AGI+42 STP+10 PDL+5 DT-7
		feet = "Malignance Boots", --~ R.Acc+50 AGI+49 STP+9 PDL+2 DT-4
		neck = "Null Loop", --~ R.Acc+50 DT-5
		waist = "Null Belt", --~ R.Acc+30
		left_ear = "Crep. Earring", --~ R.Acc+10 STP+5
		right_ear = "Alabaster Earring", --~ DT-5
		left_ring = "Murky Ring", --~ R.Acc+4 DT-10
		right_ring = "Crepuscular Ring", --~ R.Acc+10 STP+6
		back = "Null Shawl", --~ R.Acc+50 STP+7
	})

	-- Ranged Attack Gear (Physical Damage Limit)
	sets.Midcast.RA.PDL = set_combine(sets.Midcast.RA, {
		head = { name = "Ikenga's Hat", augments = { 'Path: A' } },
		body = { name = "Ikenga's Vest", augments = { 'Path: A' } },
		hands = { name = "Ikenga's Gloves", augments = { 'Path: A' } },
		legs = { name = "Ikenga's Trousers", augments = { 'Path: A' } },
		feet = { name = "Ikenga's Clogs", augments = { 'Path: A' } },
		left_ring = "Sroda Ring",
	})

	-- Ranged Attack Gear (Critical Build)
	sets.Midcast.RA.CRIT = set_combine(sets.Midcast.RA, {
		head = { name = "Ikenga's Hat", augments = { 'Path: A' } },
		hands = { name = "Ikenga's Gloves", augments = { 'Path: A' } },
		legs = "Amini Bragues +3",
		feet = { name = "Ikenga's Clogs", augments = { 'Path: A' } },  -- 10
		neck = { name = "Scout's Gorget +2", augments = { 'Path: A' } },
		waist = "K. Kachina Belt +1",
		left_ear = "Odr Earring",
		right_ear = "Sherida Earring",  -- 5 II
		left_ring = "Lehko's Ring",
		right_ring = { name = "Chirich Ring +1", bag = "wardrobe2" },  -- 10
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Crit.hit rate+10', 'Damage taken-5%' } },
	})

	-- Ranged Attack Gear (Critical Build)
	sets.Midcast.RA.SB = set_combine(sets.Midcast.RA, {
		head = { name = "Ikenga's Hat", augments = { 'Path: A' } },  -- 5 II
		hands = { name = "Ikenga's Gloves", augments = { 'Path: A' } },  -- 15
		-- 10 II from gleti's Knife
		neck = "Bathy Choker +1",
		waist = { name = "Tellen Belt", augments = { 'Path: A' } },  -- 5
		left_ear = "Odr Earring",
		right_ear = "Sherida Earring",  -- 5 II
		left_ring = { name = "Chirich Ring +1", bag = "wardrobe1" },  -- 10
		right_ring = { name = "Chirich Ring +1", bag = "wardrobe2" },  -- 10
	})

	sets.Midcast.RA['True Shot'] = set_combine(sets.Midcast.RA, {
		body = "Nisroch Jerkin",  -- 10
		legs = "Amini Bragues +3",  -- 8
		feet = { name = "Ikenga's Clogs", augments = { 'Path: A' } },  -- 10
		waist = { name = "Tellen Belt", augments = { 'Path: A' } },  -- 5
	})

	-- Ranged Attack Gear (Double Shot Midshot)
	sets.Midcast.RA.DoubleShot = {
		body = { name = "Arc. Jerkin +3", augments = { 'Enhances "Snapshot" effect' } },
		hands = "Oshosi Gloves +1",
		legs = "Osh. Trousers +1",
		feet = "Osh. Leggings +1",
	}

	-- Ranged Attack Gear (Barrage active)
	sets.Midcast.RA.Barrage = { hands = "Orion Bracers +3" }

	-- Relic Aftermath
	sets.Midcast.RA.AM = {}
	--sets.Midcast.RA.AM['Annihilator'] = {}

	-- Empy/Mythic Aftermath
	sets.Midcast.RA.AM3 = {}
	--sets.Midcast.RA.AM3['Gastraphetes'] = { }
	sets.Midcast.RA.AM2 = {}
	--sets.Midcast.RA.AM2['Gastraphetes'] = { }
	sets.Midcast.RA.AM1 = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	--sets.Midcast.RA.AM1['Gastraphetes'] = { }

	-- Job Abilities
	sets.JA = {}

	sets.JA["Eagle Eye Shot"] = {
		legs = { name = "Arc. Braccae +3", augments = { 'Enhances "Eagle Eye Shot" effect' } },
	}

	sets.JA["Scavenge"] = {}
	sets.JA["Shadowbind"] = { hands = "Orion Bracers +3" }

	sets.JA["Camouflage"] = {
		body = { name = "Arc. Jerkin +3", augments = { 'Enhances "Snapshot" effect' } },
	}

	sets.JA["Sharpshot"] = { legs = "Orion Braccae +3" }
	sets.JA["Barrage"] = {}  -- Midcast.RA.Barrage set
	sets.JA["Unlimited Shot"] = {}
	sets.JA["Velocity Shot"] = {}
	sets.JA["Double Shot"] = {}  -- Midcast.RA.Double Shot set

	sets.JA["Bounty Shot"] = {
		ammo = Ammo.RA,
		hands = "Amini Glove. +3",
	}  -- Upgrade to TH4

	sets.JA["Decoy Shot"] = {}
	sets.JA["Overkill"] = {}
	sets.JA["Hover Shot"] = {}

	-- Dancer JA Section

	sets.Flourish = set_combine(sets.Idle.DT, {})

	sets.Jig = set_combine(sets.Idle.DT, {})

	sets.Step = set_combine(sets.OffenseMode.DT, { --~ Acc+411 Haste+40 STP+59 DT-50 STR+113 DEX+193 DA+7 PDL+26
		goals = { hands = "Amini Glove. +3", legs = "Amini Bragues +3", neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Amini Earring +2", --~ Acc+16 PDL+9 Crit+6 STR+7
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	sets.Samba = set_combine(sets.Idle.DT, {})

	sets.Waltz = set_combine(sets.OffenseMode.DT, { --~ CHR+169 VIT+201 DT-53 HP+679 MDT-2
		goals = { hands = "Slither Gloves +1", legs = "Dashing Subligar", neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Belenus's Cape", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", "\"Dual Wield\"+10", "Damage taken-5%" } } },
		ammo = "Yamarang",
		head = "Null Masque", --~ CHR+28 VIT+50 DT-10 HP+100
		body = "Nyame Mail", --~ CHR+35 VIT+42 DT-9 HP+136
		hands = "Nyame Gauntlets", --~ CHR+24 VIT+44 DT-7 HP+91
		legs = "Nyame Flanchard", --~ CHR+24 VIT+30 DT-8 HP+114
		feet = "Nyame Sollerets", --~ CHR+38 VIT+24 DT-7 HP+68
		neck = "Unmoving Collar +1", --~ CHR+9 VIT+9
		waist = "Chaac Belt", --~ CHR+5
		left_ear = "Alabaster Earring", --~ DT-5 HP+100
		right_ear = "Odnowa Earring +1", --~ DT-3 VIT+3 MDT-2
		left_ring = "Metamor. Ring +1", --~ CHR+6
		right_ring = "Eihwaz Ring", --~ HP+70
		back = "Solemnity Cape", --~ DT-4
	})  -- 30% Potency

	sets.PhantomRoll = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	-- Base Weapon Skill set
	sets.WS = { --~ AGI+168 WSD+27 Acc+330 STR+180 Att+261 TP Bonus+250 DA+24 PDL+9
		goals = { neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, waist = "Fotia Belt", left_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		ammo = Ammo.WS,
		head = "Nyame Helm", --~ WSD+7 AGI+23 Acc+47 Att+53 STR+26 DA+3
		body = "Nyame Mail", --~ WSD+9 AGI+33 STR+42 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ WSD+3 Acc+40 AGI+12 Att+41 STR+17 DA+2
		legs = "Nyame Flanchard", --~ AGI+34 STR+47 WSD+3 Acc+40 Att+39 DA+2
		feet = "Nyame Sollerets", --~ AGI+46 WSD+3 Acc+43 Att+39 STR+23 DT-7
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Amini Earring +2", --~ PDL+9 AGI+7 Acc+16 STR+7
		left_ring = "Ilabrat Ring", --~ AGI+10 Att+25
		right_ring = "Beithir Ring", --~ WSD+2 AGI+3 STR+3
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	-- Subtle Blow set used in OffenseMode.SB
	sets.WS.SB = set_combine(sets.WS, {})

	-- Physical Damage Limit set used in OffenseMode.PDL
	sets.WS.PDL = set_combine(sets.WS, { --~ PDL+18 Acc+350 WSD+21 STR+169 TP Bonus+250 DA+21 DT-40 TA+4
		goals = { neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, waist = "Fotia Belt", left_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ WSD+7 Acc+47 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Acc+40 DA+5 DT-9
		hands = "Malignance Gloves", --~ PDL+4 Acc+50 STR+25 DT-5
		legs = "Malignance Tights", --~ PDL+5 Acc+50 STR+28 DT-7
		feet = "Nyame Sollerets", --~ WSD+3 Acc+43 STR+23 DT-7 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Amini Earring +2", --~ PDL+9 Acc+16 STR+7
		left_ring = "Beithir Ring", --~ WSD+2 STR+3
		right_ring = "Hetairoi Ring", --~ TA+2
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	-- Accuracy set used in OffenseMode.ACC
	sets.WS.ACC = set_combine(sets.WS, { --~ Acc+401 DEX+216 STR+125 WSD+7 Att+78
		goals = { neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, waist = "Fotia Belt", left_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 DEX+25 WSD+7 Att+53 STR+26
		body = "Mummu Jacket +2", --~ Acc+46 DEX+48 STR+28
		hands = "Malignance Gloves", --~ Acc+50 DEX+56 STR+25
		legs = "Mummu Kecks +2", --~ Acc+45 DEX+11 STR+33
		feet = "Malignance Boots", --~ Acc+50 DEX+40 STR+6
		neck = "Null Loop", --~ Acc+50
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Amini Earring +2", --~ Acc+16 STR+7
		left_ring = "Mummu Ring", --~ Acc+6
		right_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		back = "Null Shawl", --~ Acc+50
	})

	-- Critical Hit set used in OffenseMode.SB
	sets.WS.CRIT = set_combine(sets.WS, { --~ Acc+349 Crit+46 DEX+216 STR+141 DA+21 TP Bonus+250 PDL+9 Att+63
		goals = { neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, waist = "Fotia Belt", left_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 Att+53 STR+26 DEX+25 WSD+7 DA+3
		body = "Mummu Jacket +2", --~ Acc+46 Crit+9 DEX+48 STR+28
		hands = "Mummu Wrists +2", --~ Acc+43 DEX+53 Crit+6 DA+6 STR+16
		legs = "Mummu Kecks +2", --~ Acc+45 Crit+7 STR+33 DEX+11 DT-5
		feet = "Mummu Gamash. +2", --~ Acc+42 DEX+37 Crit+5 STR+16
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ DA+5 STR+15 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Amini Earring +2", --~ Crit+6 PDL+9 Acc+16 STR+7
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Mummu Ring", --~ Crit+3 Acc+6
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	-- Weapon Skill Damage (Melee)
	sets.WS.WSD = set_combine(sets.WS, { goals = sets.WS.goals })

	-- Magic Attack Bonus
	sets.WS.MAB = set_combine(sets.WS, {
		ammo = Ammo.MAB,
		waist = "Eschan Stone",  -- Orpheus/Obi Swap
		left_ear = "Friomisi Earring",
		right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		right_ring = "Dingir Ring",
	})

	-- Ranged Weapon Skills
	sets.WS.RA = set_combine(sets.WS, {
		ammo = Ammo.WSD,
		head = "Orion Beret +3",
		body = "Amini Caban +3",
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Arc. Braccae +3", augments = { 'Enhances "Eagle Eye Shot" effect' } },
		feet = "Amini Bottillons +3",
		neck = { name = "Scout's Gorget +2", augments = { 'Path: A' } },
		waist = "Fotia Belt",
		left_ear = "Ishvara Earring",
		right_ear = "Telos Earring",
		left_ring = "Dingir Ring",
		right_ring = "Epaminondas's Ring",
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	sets.WS.RA.PDL = set_combine(sets.WS.RA, {
		head = { name = "Ikenga's Hat", augments = { 'Path: A' } },
		body = "Amini Caban +3",
		hands = { name = "Ikenga's Gloves", augments = { 'Path: A' } },
		legs = { name = "Ikenga's Trousers", augments = { 'Path: A' } },
		feet = { name = "Ikenga's Clogs", augments = { 'Path: A' } },
		neck = { name = "Scout's Gorget +2", augments = { 'Path: A' } },
		waist = "Fotia Belt",
		left_ear = "Ishvara Earring",
		right_ear = "Telos Earring",
		left_ring = "Sroda Ring",
		right_ring = "Dingir Ring",
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	sets.WS.RA.ACC = set_combine(sets.WS.RA, {
		ammo = Ammo.ACC,  -- Smart_Ammo() will select from your XXXX.RA type
	})

	sets.WS.RA.CRIT = set_combine(sets.WS.RA, {
		ammo = Ammo.CRIT,  -- Smart_Ammo() will select from your XXXX.RA type
	})

	sets.WS.RA.SB = set_combine(sets.WS.RA, {
		head = { name = "Ikenga's Hat", augments = { 'Path: A' } },  -- 5 II
		hands = { name = "Ikenga's Gloves", augments = { 'Path: A' } },  -- 15
		-- 10 II from gleti's Knife
		neck = "Bathy Choker +1",
		right_ear = "Sherida Earring",  -- 5 II
		left_ring = { name = "Chirich Ring +1", bag = "wardrobe1" },  -- 10
		right_ring = { name = "Chirich Ring +1", bag = "wardrobe2" },  -- 10
	})

	-- Below swaps gear based off Aftermath

	-- Relic Aftermath
	sets.WS.RA.AM = {}
	sets.WS.RA.AM['Annihilator'] = {}

	-- Empy/Mythic Aftermath
	sets.WS.RA.AM3 = {}
	sets.WS.RA.AM3['Gastraphetes'] = {}
	sets.WS.RA.AM2 = {}
	sets.WS.RA.AM2['Gastraphetes'] = {}
	sets.WS.RA.AM1 = {}
	sets.WS.RA.AM1['Gastraphetes'] = {}

	-- Gun Weaponskills
	sets.WS["Hot Shot"] = set_combine(sets.WS.MAB, {})
	sets.WS["Split Shot"] = set_combine(sets.WS.RA, {})
	sets.WS["Sniper Shot"] = set_combine(sets.WS.RA, {})
	sets.WS["Blast Shot"] = set_combine(sets.WS.RA, {})
	sets.WS["Heavy Shot"] = set_combine(sets.WS.RA, {})
	sets.WS["Detonator"] = set_combine(sets.WS.RA, {})
	sets.WS["Numbing Shot"] = set_combine(sets.WS.RA, {})

	sets.WS["Wildfire"] = set_combine(sets.WS.MAB, { --~ MAB+170 AGI+168 M.Acc+290 WSD+27
		goals = { left_ear = "Friomisi Earring", right_ring = "Dingir Ring" },
		head = "Nyame Helm", --~ MAB+30 WSD+7 AGI+23 M.Acc+40
		body = "Nyame Mail", --~ MAB+30 WSD+9 AGI+33 M.Acc+40
		hands = "Nyame Gauntlets", --~ MAB+30 M.Acc+40 WSD+3 AGI+12
		legs = "Nyame Flanchard", --~ MAB+30 AGI+34 M.Acc+40 WSD+3
		feet = "Nyame Sollerets", --~ MAB+30 AGI+46 M.Acc+40 WSD+3
		neck = "Sanctity Necklace", --~ MAB+10 M.Acc+10
		waist = "Eschan Stone", --~ MAB+7 M.Acc+7
		left_ear = "Hermetic Earring", --~ MAB+3 M.Acc+7
		right_ear = "Amini Earring +2", --~ M.Acc+16 AGI+7
		left_ring = "Beithir Ring", --~ WSD+2 AGI+3
		right_ring = "Ilabrat Ring", --~ AGI+10
		back = "Null Shawl", --~ M.Acc+50
	})

	sets.WS["Last Stand"] = set_combine(sets.WS.RA, {})

	sets.WS["Coronach"] = set_combine(sets.WS.RA, {
		head = "Orion Beret +3",
		body = "Nzame Jerkin",  -- WSD+10% AGI+43, was Ikenga's Vest
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Arc. Braccae +3", augments = { 'Enhances "Eagle Eye Shot" effect' } },
		feet = "Amini Bottillons +3",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = "Ishvara Earring",
		right_ear = "Telos Earring",
		left_ring = "Regal Ring",
		right_ring = "Epaminondas's Ring",
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	sets.WS["Slug Shot"] = set_combine(sets.WS.RA, {
		head = "Orion Beret +3",
		body = "Nzame Jerkin",  -- WSD+10% AGI+43, was Ikenga's Vest
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Arc. Braccae +3", augments = { 'Enhances "Eagle Eye Shot" effect' } },
		feet = "Amini Bottillons +3",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = "Ishvara Earring",
		right_ear = "Telos Earring",
		left_ring = "Regal Ring",
		right_ring = "Epaminondas's Ring",
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	})

	-- Archery Weaponskills
	sets.WS["Flaming Arrow"] = set_combine(sets.WS.MAB, {})
	sets.WS["Piercing Arrow"] = set_combine(sets.WS.RA, {})
	sets.WS["Dulling Arrow"] = set_combine(sets.WS.RA, {})
	sets.WS["Sidewinder"] = set_combine(sets.WS.RA, {})
	sets.WS["Blast Arrow"] = set_combine(sets.WS.RA, {})
	sets.WS["Arching Arrow"] = set_combine(sets.WS.RA, {})
	sets.WS["Refulgent Arrow"] = set_combine(sets.WS.RA, {})
	sets.WS["Jishnu's Radiance"] = set_combine(sets.WS.RA, {})
	sets.WS["Apex Arrow"] = set_combine(sets.WS.RA, {})

	sets.WS["Namas Arrow"] = {
		head = "Orion Beret +3",
		body = "Amini Caban +3",
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = "Amini Bottillons +2",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = "Ishvara Earring",
		right_ear = "Telos Earring",
		left_ring = "Regal Ring",
		right_ring = "Epaminondas's Ring",
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	-- Sword Weaponskills
	sets.WS["Fast Blade"] = set_combine(sets.WS.WSD, {})
	sets.WS["Burning Blade"] = set_combine(sets.WS.MAB, {})
	sets.WS["Flat Blade"] = set_combine(sets.WS.WSD, {})
	sets.WS["Shining Blade"] = set_combine(sets.WS.WSD, {})
	sets.WS["Circle Blade"] = set_combine(sets.WS.WSD, {})
	sets.WS["Spirits Within"] = set_combine(sets.WS.WSD, {})
	sets.WS["Savage Blade"] = set_combine(sets.WS.WSD, { --~ STR+190 TP Bonus+250 WSD+27 MND+161 Acc+280 Att+291 DA+24 PDL+9
		goals = { neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ WSD+7 STR+26 MND+26 Acc+47 Att+53 DEX+25
		body = "Nyame Mail", --~ WSD+9 STR+42 MND+37 Att+53 Acc+40 DA+5
		hands = "Nyame Gauntlets", --~ MND+40 WSD+3 STR+17 Acc+40 Att+41 DEX+42
		legs = "Nyame Flanchard", --~ STR+47 MND+32 WSD+3 Acc+40 Att+39 DA+2
		feet = "Nyame Sollerets", --~ STR+23 MND+26 WSD+3 Acc+43 Att+39 DEX+26
		neck = "Rep. Plat. Medal", --~ STR+10 Att+30
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Amini Earring +2", --~ PDL+9 STR+7 Acc+16
		left_ring = "Beithir Ring", --~ WSD+2 STR+3 DEX+3
		right_ring = "Ilabrat Ring", --~ Att+25 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7
	})

	-- Dagger Weaponskills
	sets.WS["Wasp Sting"] = set_combine(sets.WS.WSD, {})
	sets.WS["Viper Bite"] = set_combine(sets.WS.WSD, {})
	sets.WS["Shadowstitch"] = set_combine(sets.WS.WSD, {})
	sets.WS["Gust Slash"] = set_combine(sets.WS.WSD, {})
	sets.WS["Cyclone"] = set_combine(sets.WS.WSD, {})
	sets.WS["Energy Steal"] = set_combine(sets.WS.WSD, {})
	sets.WS["Energy Drain"] = set_combine(sets.WS.WSD, {})
	sets.WS["Evisceration"] = set_combine(sets.WS.WSD, { --~ Acc+379 DEX+216 Crit+46 DA+16 STR+126 TP Bonus+250 PDL+9 Att+53
		goals = { neck = { name = "Scout's Gorget +2", augments = { "Path: A" } }, left_ear = "Ishvara Earring", left_ring = "Regal Ring", right_ring = "Epaminondas's Ring", back = { name = "Belenus's Cape", augments = { "AGI+20", "Rng.Acc.+20 Rng.Atk.+20", "AGI+10", "Weapon skill damage +10%", "Damage taken-5%" } } },
		head = "Nyame Helm", --~ Acc+47 DEX+25 Att+53 WSD+7 DA+3 STR+26
		body = "Mummu Jacket +2", --~ DEX+48 Acc+46 Crit+9 STR+28
		hands = "Mummu Wrists +2", --~ DEX+53 Acc+43 Crit+6 DA+6 STR+16
		legs = "Mummu Kecks +2", --~ Acc+45 Crit+7 DEX+11 STR+33 DT-5
		feet = "Mummu Gamash. +2", --~ Acc+42 DEX+37 Crit+5 STR+16
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Amini Earring +2", --~ Crit+6 PDL+9 Acc+16 STR+7
		left_ring = "Lehko's Ring", --~ Crit+10 DEX+10
		right_ring = "Mummu Ring", --~ Crit+3 Acc+6
		back = "Null Shawl", --~ Acc+50 DA+7
	})
	sets.WS['Aeolian Edge'] = set_combine(sets.WS.MAB, {})

	-- Crossbow Weaponskills
	sets.WS["Trueflight"] = set_combine(sets.WS.MAB, {
		neck = { name = "Scout's Gorget +2", augments = { 'Path: A' } },
		waist = "Eschan Stone",
		left_ear = "Friomisi Earring",
		right_ear = { name = "Moonshade Earring", augments = { 'Accuracy+4', 'TP Bonus +250' } },
		left_ring = "Dingir Ring",
		right_ring = "Weather. Ring",
		back = { name = "Belenus's Cape", augments = { 'AGI+20', 'Rng.Acc.+20 Rng.Atk.+20', 'AGI+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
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
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = {}
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	equipSet = {}
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}
	equipSet = Job_Mode_Check(equipSet)
	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}
	equipSet = Job_Mode_Check(equipSet)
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
	Smart_Ammo()
end

function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()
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

function Smart_Ammo()
	for i = 1, #Ranged_Weapons do
		if state.WeaponMode.value == Ranged_Weapons[i].WeaponMode then
			if state.RAMode.value ~= Ranged_Weapons[i].Type then
				state.RAMode:set(Ranged_Weapons[i].Type)
				windower.add_to_chat(8,'Ammo Mode is ['..state.RAMode.value..']')
				get_sets()
				equip({ammo=Ammo.RA})
			end
			return
		end
	end
end

function Job_Mode_Check(equipSet)
	if state.JobMode.value == 'Melee' then
		equipSet = set_combine(equipSet, sets.Weapons.Melee)
	elseif state.JobMode.value == 'Ranged' then
		equipSet = set_combine(equipSet, sets.Weapons.Ranged)
	elseif state.JobMode.value == 'Subtle Blow' then
		equipSet = set_combine(equipSet, sets.Weapons['Subtle Blow'])
	end
	if DualWield == false then
		if TwoHand == false then
			equipSet = set_combine(equipSet, sets.Weapons.Shield)
		end
	end
	return equipSet
end

-- Function is called whn lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
