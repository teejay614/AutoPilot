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

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1}

-- Use "gs c food" to use the specified food item
Food = "Sublime Sushi"

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them
state.OffenseMode:options('DT', 'TP', 'SB', 'Farm', 'CRIT') -- ACC effects WS and TP modes
state.OffenseMode:set('DT')

state.WeaponMode:options('Karambit', 'Voluspa', 'Tauret', 'Unlocked')
state.WeaponMode:set('Voluspa')

-- Initialize Player
jobsetup(LockStylePallet, MacroBook, MacroSet)

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	sets.Weapons = {}
	sets.Weapons['Terpsichore'] = {}
	sets.Weapons['Twashtar'] = {}

	-- Wishlist: not in your gear yet (Aeneas), so 'Aeneas' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Aeneas'] = {
		main = "Aeneas",
		sub = "Gleti's Knife",
	}

	sets.Weapons['Karambit'] = { main = "Karambit" }

	sets.Weapons['Unlocked'] = {}

	sets.Weapons['Tauret'] = {
		main = "Tauret",
		sub = "Gleti's Knife",
	}

	sets.Weapons['Voluspa'] = {
		main = "Voluspa knife",
		sub = "Gleti's Knife",
	}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = {}

	sets.Idle.DT = { --~ PDT-66 MDT-51 M.Eva+606 Refresh+1 Regain+10 DEF+818 MDB+49 Regen+6 HP+529 Eva+500
		goals = { waist = "Flume Belt +1", right_ear = "Infused Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = "Sacro Mantle" },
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
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4 DEF+17
	}

	sets.Idle.TP = { --~ PDT-66 MDT-51 M.Eva+606 Refresh+1 Regain+10 DEF+818 MDB+49 Regen+6 HP+529 Eva+500
		goals = { waist = "Flume Belt +1", right_ear = "Infused Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = "Sacro Mantle" },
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
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4 DEF+17
	}

	sets.Idle.SB = sets.Idle.DT

	sets.Idle.Farm = {
		ammo = "Staunch Tathlum +1",
		head = "Nyame Helm",
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = "Nyame Gauntlets",
		legs = "Nyame Flanchard",
		feet = "Nyame Sollerets",
		neck = { name = "Unmoving Collar +1", augments = { 'Path: A' } },
		waist = "Silver Mog. Belt",
		left_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		right_ear = "Tuisto Earring",
		left_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		right_ring = "Moonlight Ring",
		back = "Moonlight Cape",
	}

	sets.Idle.CRIT = { --~ PDT-66 MDT-51 M.Eva+606 Refresh+1 Regain+10 DEF+818 MDB+49 Regen+6 HP+529 Eva+500
		goals = { waist = "Flume Belt +1", right_ear = "Infused Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = "Sacro Mantle" },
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
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4 DEF+17
	}

	sets.Movement = { right_ring = "Shneddick Ring" }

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

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode = {}

	sets.OffenseMode.DT = { --~ Acc+358 Haste+54 DT-50 STP+72 M.Eva+701 DA+20 STR+130 HP+564
		goals = { ammo = "Yamarang", waist = "Reiki Yotai", right_ear = "Telos Earring", back = "Sacro Mantle" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Malignance Tabard", --~ Acc+50 DT-9 Haste+4 STP+11 M.Eva+139 DEX+49
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 DT-5 STP+12 M.Eva+112 DEX+56
		legs = "Malignance Tights", --~ Acc+50 Haste+9 DT-7 STP+10 M.Eva+150 STR+28
		feet = "Malignance Boots", --~ Acc+50 Haste+3 DT-4 M.Eva+150 STP+9 DEX+40
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	}

	--Base TP set to build off
	sets.OffenseMode.TP = { --~ Acc+304 Haste+44 STP+64 DA+20 TA+7 DT-50 STR+140 DEX+178
		goals = { head = { name = "Adhemar Bonnet +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, body = { name = "Adhemar Jacket +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, hands = { name = "Adhemar Wrist. +1", augments = { "DEX+12", "AGI+12", "Accuracy+20" } }, legs = { name = "Samnuha Tights", augments = { "STR+8", "DEX+9", "\"Dbl.Atk.\"+3", "\"Triple Atk.\"+2" } }, right_ear = "Telos Earring", right_ring = "Epona's Ring", back = "Sacro Mantle" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = "Malignance Tabard", --~ Acc+50 Haste+4 STP+11 DT-9 DEX+49 STR+19
		hands = "Malignance Gloves", --~ Acc+50 Haste+4 STP+12 DEX+56 STR+25 DT-5
		legs = "Malignance Tights", --~ Acc+50 Haste+9 STP+10 STR+28 DT-7 PDL+5
		feet = "Malignance Boots", --~ Acc+50 Haste+3 STP+9 DEX+40 DT-4 STR+6
		neck = "Anu Torque", --~ STP+7 Att+20
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Alabaster Earring", --~ Haste+5 DT-5
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Gere Ring", --~ TA+5 STR+10 Att+16
		right_ring = "Murky Ring", --~ Acc+4 DT-10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	-- Subtle Blow Cap at 50 and II at 25 for a Total of 75.
	-- DNC Subtle Blow = 20/50 w/ Traits. Need +30 in Gear for SBI Cap.
	-- Subtle Blow I: 50/50 | Subtle Blow II:05/25 | DT:50/50 | ACC: High
	sets.OffenseMode.SB = { --~ Acc+304 Haste+48 STP+67 SB+16 DA+17 DT-50 STR+115 SB II+5
		goals = { ammo = "Yamarang", waist = "Reiki Yotai", right_ear = "Telos Earring", left_ring = "Chirich Ring +1", right_ring = "Chirich Ring +1", back = "Sacro Mantle" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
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
	}

	sets.OffenseMode.Farm = {
		ammo = "Staunch Tathlum +1",
		head = "Nyame Helm",
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = "Nyame Gauntlets",
		legs = "Nyame Flanchard",
		feet = "Nyame Sollerets",
		neck = { name = "Unmoving Collar +1", augments = { 'Path: A' } },
		waist = "Silver Mog. Belt",
		left_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		right_ear = "Tuisto Earring",
		left_ring = { name = "Gelatinous Ring +1", augments = { 'Path: A' } },
		right_ring = "Moonlight Ring",
		back = "Moonlight Cape",
	}

	sets.OffenseMode.CRIT = { --~ Acc+295 Haste+46 Crit+21 STP+48 DA+20 DEX+188 STR+160 DT-48
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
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

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = {}
	--Dual Wield
	sets.OffenseMode.DW = {}

	sets.TreasureHunter = {
		head = { name = "Herculean Helm", augments = { '"Subtle Blow"+1', 'STR+3', '"Treasure Hunter"+2', 'Mag. Acc.+10 "Mag.Atk.Bns."+10' } },
		legs = { name = "Herculean Trousers", augments = { 'Enmity-2', 'Pet: Haste+3', '"Treasure Hunter"+1', 'Accuracy+9 Attack+9' } },
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	sets.Precast = {}

	sets.Precast.FastCast = {
		ammo = "Sapience Orb",
		head = { name = "Herculean Helm", augments = { '"Subtle Blow"+1', 'STR+3', '"Treasure Hunter"+2', 'Mag. Acc.+10 "Mag.Atk.Bns."+10' } },
		hands = { name = "Leyline Gloves", augments = { 'Accuracy+15', 'Mag. Acc.+15', '"Mag.Atk.Bns."+15', '"Fast Cast"+3' } },
		neck = "Baetyl Pendant",
		waist = "Hachirin-no-Obi",
		left_ear = "Etiolation Earring",
		right_ear = "Enchntr. Earring +1",
		right_ring = "Rahab Ring",
	}

	sets.Enmity = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	sets.Midcast = {}
	sets.Midcast.SIRD = {}
	sets.Midcast.Cure = {}
	sets.Midcast.Enhancing = {}
	sets.Midcast.Enfeebling = {}
	sets.Midcast["Stoneskin"] = {}

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	-------------------------------------------------------------------------------
	---------------------------------  JA Sets  -----------------------------------
	-- When you combine with idle during JA's you'll get ~2 sec of high defense ---
	-------------------- if not overwritten by specified gear ---------------------
	-------------------------------------------------------------------------------
	sets.JA = {}

	sets.JA["Trance"] = {}
	sets.JA["Contradance"] = {}
	sets.JA["Saber Dance"] = {}
	sets.JA["Fan Dance"] = {}
	sets.JA["No Foot Rise"] = {}
	sets.JA["Presto"] = {}
	sets.JA["Grand Pas"] = {}
	-------------------------------------------------------------------------------
	-- Flourishes provide buffs to the Dancer and debuffs to the target monster. --
	-------------------------------------------------------------------------------
	sets.Flourish = set_combine(sets.Idle.DT, { head = "Nyame Helm" })
	-- Flourishes I : Monster Control
	sets.Flourish["Animated Flourish"] = set_combine(sets.Flourish, sets.Enmity)  -- Volatile Enmity spike like Provoke
	sets.Flourish["Desperate Flourish"] = {}  -- Gravity effect
	sets.Flourish["Violent Flourish"] = {}  -- Stun effect
	-- Flourishes II : Skillchain Enhancers
	sets.Flourish["Reverse Flourish"] = {}  -- Returns TP in exchange for Finishing Moves
	sets.Flourish["Building Flourish"] = { head = "Nyame Helm" }  -- Increases the strength of the next Weapon Skill
	sets.Flourish["Wild Flourish"] = {}  -- Readies target for Skillchain
	-- Flourishes III : Weapon Skill Buffs
	sets.Flourish["Climactic Flourish"] = {}  -- Forces Critical Hit(s) on the next attack(s)
	sets.Flourish["Striking Flourish"] = { head = "Nyame Helm" }  -- Forces a Double Attack on the next swing
	sets.Flourish["Ternary Flourish"] = {}  -- Forces a Triple Attack on the next swing

	-------------------------------------------------------------------------------
	-- Waltz Potency gear caps at 50%, while Waltz received potency caps at 30%. --
	-------------------------------------------------------------------------------
	sets.Waltz = { --~ CHR+160 VIT+202 Waltz+10 DT-52 HP+674 PDT-9 MDT-2
		goals = { ammo = "Yamarang", head = { name = "Horos Tiara +1", augments = { "Enhances \"Trance\" effect" } }, body = "Maxixi Casaque", hands = { name = "Horos Bangles +1", augments = { "Enhances \"Fan Dance\" effect" } }, legs = "Dashing Subligar", feet = "Maxixi Toe Shoes", left_ear = "Enchntr. Earring +1", left_ring = "Metamorph Ring", right_ring = "Carb. Ring +1", back = "Moonlight Cape" },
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
	}

	sets.Waltz["Curing Waltz"] = sets.Waltz
	sets.Waltz["Curing Waltz II"] = sets.Waltz
	sets.Waltz["Curing Waltz III"] = sets.Waltz
	sets.Waltz["Curing Waltz IV"] = sets.Waltz
	sets.Waltz["Curing Waltz V"] = sets.Waltz
	sets.Waltz["Divine Waltz"] = sets.Waltz
	sets.Waltz["Divine Waltz II"] = sets.Waltz
	sets.Waltz["Healing Waltz"] = sets.Waltz
	-------------------------------------------------------------------------------
	---------- Samba duration can be increased using various equipment. -----------
	-------------------------------------------------------------------------------
	sets.Samba = set_combine(sets.Idle.DT, { head = "Maxixi Tiara" })  --  Missing Ambu Cape for +15

	sets.Samba["Haste Samba"] = {}
	sets.Samba["Aspir Samba"] = {}
	sets.Samba["Aspir Samba II"] = {}
	sets.Samba["Drain Samba"] = {}
	sets.Samba["Drain Samba II"] = {}
	sets.Samba["Drain Samba III"] = {}
	-------------------------------------------------------------------------------
	----------- Jigs duration can be increased using various equipment. -----------
	-------------------------------------------------------------------------------
	sets.Jig = set_combine(sets.Idle.DT, { feet = "Maxixi Toe Shoes" })  -- Horos Tights +3 and Maxixi Toe Shoes +3

	sets.Jig["Spectral Jig"] = sets.Jig
	sets.Jig["Chocobo Jig"] = sets.Jig
	sets.Jig["Chocobo Jig II"] = sets.Jig

	-------------------------------------------------------------------------------
	----- Step Accuracy depends on your melee hit rate (including your normal -----
	---- Accuracy equipment). All Steps tested have shown an innate 10 Accuracy ---
	-- bonus, which can be further enhanced through various pieces of equipment, --
	----------------------------- merits, and Presto. -----------------------------
	-------------------------------------------------------------------------------
	sets.Step = {
		ammo = "Yamarang",
		head = "Malignance Chapeau",
		body = "Malignance Tabard",
		hands = "Malignance Gloves",
		legs = "Malignance Tights",
		feet = "Malignance Boots",
		neck = "Etoile Gorget +1",
		waist = "Reiki Yotai",
		left_ear = "Odr Earring",
		right_ear = "Telos Earring",
		left_ring = "Chirich Ring +1",
		right_ring = "Chirich Ring +1",
		back = "Sacro Mantle",
	}

	sets.JA["Quickstep"] = sets.Step
	sets.JA["Box Step"] = sets.Step
	sets.JA["Stutter Step"] = sets.Step
	sets.JA["Feather Step"] = set_combine(sets.Idle.DT, {})

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ WSD+30 DEX+141 Acc+331 STR+180 Att+264 TP Bonus+250 DA+20 PDL+7
		goals = { right_ring = "Epona's Ring", back = "Sacro Mantle" },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Nyame Helm", --~ WSD+7 DEX+25 Acc+47 Att+53 STR+26 DA+3
		body = "Olorun Harness", --~ WSD+10 DEX+38 STR+42 Acc+45 Att+35 DT-7
		hands = "Nyame Gauntlets", --~ DEX+42 WSD+3 Acc+40 Att+41 STR+17 DA+2
		legs = "Nyame Flanchard", --~ STR+47 WSD+3 Acc+40 Att+39 DA+2 DT-8
		feet = "Nyame Sollerets", --~ DEX+26 WSD+3 Acc+43 Att+39 STR+23 DT-7
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Maculele Earring", --~ PDL+7 Acc+7
		left_ring = "Gere Ring", --~ TA+5 Att+16 STR+10
		right_ring = "Ilabrat Ring", --~ DEX+10 Att+25
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}
	--WS Sets
	-- Dagger WS
	sets.WS["Wasp Sting"] = {}
	sets.WS["Viper Bite"] = {}
	sets.WS["Shadowstich"] = {}
	sets.WS["Gust Slash"] = {}
	sets.WS["Cyclone"] = {}
	sets.WS["Energy Steal"] = {}
	sets.WS["Energy Drain"] = {}
	sets.WS["Dancing Edge"] = {}
	sets.WS["Shark Bite"] = {}

	sets.WS["Evisceration"] = {
		ammo = "Ginsen",
		head = { name = "Blistering Sallet +1", augments = { 'Path: A' } },
		body = "Gleti's Cuirass",
		hands = "Gleti's Gauntlets",
		legs = "Gleti's Breeches",
		feet = "Gleti's Boots",
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = "Sherida Earring",
		right_ear = "Odr Earring",
		left_ring = "Regal Ring",
		right_ring = "Epona's Ring",
	}

	sets.WS["Aeolian Edge"] = {
		ammo = "Yamarang",
		head = "Nyame Helm",
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = "Nyame Gauntlets",
		legs = "Nyame Flanchard",
		feet = "Nyame Sollerets",
		neck = "Baetyl Pendant",
		waist = "Fotia Belt",
		left_ear = { name = "Moonshade Earring", augments = { 'Attack+4', 'TP Bonus +250' } },
		right_ear = "Friomisi Earring",
		left_ring = "Regal Ring",
		right_ring = "Ilabrat Ring",
		back = "Sacro Mantle",
	}

	sets.WS["Rudra's Storm"] = {}

	-- Hand to Hand WS
	sets.WS["Combo"] = {}
	sets.WS["Shoulder Tackle"] = {}
	sets.WS["Backhand Blow"] = {}
	sets.WS["Asuran Fists"] = {}  -- Only if Karambit Weapon Equipt
	sets.WS["Dragon Kick"] = {}  -- Only if Hepatizon Baghnakhs NQ/+1 Weapon Equipt
	sets.WS["One Inch Punch"] = {}  -- Must Sub MNK
	sets.WS["Raging Fists"] = {}  -- Must Sub MNK
	sets.WS["Tornado Kick"] = {}  -- Must Sub MNK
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

	return Weapon_Check(equipSet)
end

-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}

	return Weapon_Check(equipSet)
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = {}

	return Weapon_Check(equipSet)
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name, gain)
	equipSet = {}

	return Weapon_Check(equipSet)
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return Weapon_Check(equipSet)
end

--Function is called when the player changes states
function status_change_custom(new, old)
	equipSet = {}

	return Weapon_Check(equipSet)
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

	if player.sub_job == 'SAM' and player.sub_job_level > 8 then
		if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 then
			buff = "Hasso"
		elseif not buffactive['Meditate'] and ja_recasts[134] == 0 then
			buff = "Meditate"
		end
	end

	if player.sub_job == 'WAR' and player.sub_job_level > 8 then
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

function Weapon_Check(equipSet)
	equipSet = set_combine(equipSet, sets.Weapons[state.JobMode.value])

	return equipSet
end

--Function is called when a lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
