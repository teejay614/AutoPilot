--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

-- Use "gs c food" to use the specified food item
Food = "Miso Ramen"

BlueNuke = S { 'Spectral Floe', 'Entomb', 'Magic Hammer', 'Tenebral Crush' }
BlueHealing = S { 'Magic Fruit' }
BlueSkill = S { 'Occultation', 'Erratic Flutter', 'Nat. Meditation', 'Cocoon', 'Barrier Tusk', 'Metallic Body', 'Mighty Guard' }
BlueTank = S { 'Jettatura', 'Geist Wall', 'Blank Gaze', 'Sheep Song', 'Sandspin', 'Healing Breeze' }

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them
state.OffenseMode:options('TP', 'ACC', 'DT', 'PDT', 'MEVA') -- ACC effects WS and TP modes

-- Function used to change pallets based off sub job and modes
function Macro_Sub_Job()
	local macro = 1
	if player.sub_job == "BLU" then
		state.OffenseMode:set('DT')
		--Set you macro pallet for when you are /BLU
		macro = 1
		send_command('wait 2;aset set tanking')
	else
		state.OffenseMode:set('TP')
		--Set you macro pallet for when you are NOT /BLU
		macro = 1
	end
	return macro
end

Buff_Delay = 5 -- Used this to slow down auto buffing
Tank_Delay = 5 -- delays between tanking actions (only used when auto-buffing enabled and target locked on)

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "12"
MacroBook = "12"
MacroSet = Macro_Sub_Job()

--Modes for specific to Paladin.  These are defined below in "Weapons".
state.WeaponMode:options('Epeolatry', 'Naegling', 'Club', 'Great Axe', 'Axe', 'Great Sword')
state.WeaponMode:set('Epeolatry')

--Enable JobMode for UI.
UI_Name = 'Runes'
UI_Name2 = 'Auto Tank'

--Modes for specific to RUN
state.JobMode:options('None', 'Fire', 'Ice', 'Wind', 'Earth', 'Lightning', 'Water', 'Light', 'Dark') -- Modes used to use Rune Enhancement
state.JobMode:set('None')

Runes = {
	Fire = { Name = "Ignis", Description = "[ICE RESISTANCE] and deals [FIRE DAMAGE]" },
	Ice = { Name = "Gelus", Description = "[WIND RESISTANCE] and deals [ICE DAMAGE]" },
	Wind = { Name = "Flabra", Description = "[EARTH RESISTANCE] and deals [WIND DAMAGE]" },
	Earth = { Name = "Tellus", Description = "[LIGHTNING RESISTANCE] and deals [EARTH DAMAGE]" },
	Lightning = { Name = "Sulpor", Description = "[WATER RESISTANCE] and deals [LIGHTNING DAMAGE]" },
	Water = { Name = "Unda", Description = "[FIRE RESISTANCE] and deals [WATER DAMAGE]" },
	Light = { Name = "Lux", Description = "[DARK RESISTANCE] and deals [LIGHT DAMAGE]" },
	Dark = { Name = "Tenebrae", Description = "[LIGHT RESISTANCE] and deals [DARKNESS DAMAGE]" },
	None = { Name = 'None', Description = "None" }
}

jobsetup(LockStylePallet, MacroBook, MacroSet)

-- HP balancing: 3000 HP
-- MP balancing: 950 MP

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	sets.Weapons = {}

	sets.Weapons['Epeolatry'] = {
		main = "Epeolatry",
		sub = "Utu Grip",
	}

	sets.Weapons['Great Sword'] = {
		main = "Agwu's Claymore",
		sub = "Utu Grip",
	}

	sets.Weapons['Naegling'] = {
		main = "Naegling",
		sub = "Dolichenus",
	}

	sets.Weapons['Axe'] = {
		main = "Dolichenus",
		sub = "Naegling",
	}

	sets.Weapons['Great Axe'] = {
		main = "Kaja Chopper",
		sub = "Utu Grip",
		goals = { main = "Lycurgos" },
	}

	sets.Weapons['Club'] = { main = { name = "Loxotic Mace +1", augments = { 'Path: A' } } }

	sets.Weapons.Shield = {}
	sets.Weapons.Sleep = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set
	sets.Idle = { --~ DT-50 M.Eva+723 Refresh+4 Regain+4 DEF+745 MDB+36 Regen+6 HP+579 Eva+562
		goals = { ammo = "Homiliary", body = "Erilaz Surcoat +3", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", neck = { name = "Futhark Torque +2", augments = { "Path: A" } }, right_ear = "Sanare Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Agwu's Robe", priority = 1 }, --~ Refresh+3 M.Eva+123 MDB+9 DEF+154 Eva+83 HP+61
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = { name = "Nyame Flanchard", priority = 7 }, --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = { name = "Moonlight Ring", priority = 6 }, --~ DT-5 HP+110
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}  -- 75 PDT / 58 MDT		3571 HP/ 1149 MP

	sets.Idle.PDT = set_combine(sets.Idle, { --~ PDT-53 MDT-55 M.Eva+715 Refresh+4 Regain+4 DEF+775 MDB+36 Regen+6 HP+534 Eva+547
		goals = { ammo = "Homiliary", body = "Erilaz Surcoat +3", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", waist = "Flume Belt +1", left_ear = "Tuisto Earring", right_ear = "Sanare Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Agwu's Robe", priority = 1 }, --~ Refresh+3 M.Eva+123 MDB+9 DEF+154 Eva+83 HP+61
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2 DEF+30
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Gelatinous Ring +1", --~ PDT-7 MDT+1 HP+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+732 DT-50 Refresh+4 MDB+36 DEF+755 Regen+9 Eva+576 HP+634
		goals = { head = "Erilaz Galea +3", body = "Runeist Coat +3", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", right_ear = "Sanare Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = { name = "Agwu's Robe", priority = 1 }, --~ M.Eva+123 Refresh+3 MDB+9 DEF+154 Eva+83 HP+61
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100 DEF+10
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	sets.Idle.DT = set_combine(sets.Idle, { goals = sets.Idle.goals })

	-- Set is used for midcast during MEVA OffenseMode
	sets.MEVA = { --~ M.Eva+732 DT-50 Refresh+4 MDB+36 DEF+755 Regen+9 Eva+576 HP+634
		goals = { body = "Runeist Coat +3", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = { name = "Agwu's Robe", priority = 1 }, --~ M.Eva+123 Refresh+3 MDB+9 DEF+154 Eva+83 HP+61
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ M.Eva+112 DT-7 MDB+4 DEF+142 Eva+80 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ M.Eva+150 DT-8 MDB+7 DEF+169 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ M.Eva+150 DT-7 MDB+5 DEF+122 Eva+119 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100 DEF+10
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.TP = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.ACC = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.SB = set_combine(sets.Idle, { goals = sets.Idle.goals })
	sets.Idle.Resting = set_combine(sets.Idle, {})

	-- This gear will be equiped when the player is moving and not engaged
	sets.Movement = {
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' }, priority = 1 },
		left_ring = { name = "Moonlight Ring", bag = "wardrobe1" },
		right_ring = { name = "Moonlight Ring", bag = "wardrobe2" },
	}  -- 73 PDT / 33 MDT		3028 HP / 963 MP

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

	sets.OffenseMode = { --~ Acc+321 Haste+43 DA+34 STP+31 STR+181 DT-51 Att+206 DEX+135
		goals = { head = "Erilaz Galea +3", body = "Ashera Harness", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", neck = { name = "Futhark Torque +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", right_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Ogma's Cape", augments = { "HP+60", "Accuracy+20 Attack+20", "Accuracy+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Nyame Mail", priority = 7 }, --~ Acc+40 Haste+3 DA+5 STR+42 DT-9 Att+53
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ Acc+40 Haste+3 DEX+42 DT-7 DA+2 STR+17
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 Att+39
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ Acc+8 STP+5 DT-5 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	}

	--DPS set for tanking
	sets.OffenseMode.TP = {
		head = "Erilaz Galea +3",
		head = { name = "Adhemar Bonnet +1", augments = { 'DEX+12', 'AGI+12', 'Accuracy+20' } },
		hands = { name = "Adhemar Wrist. +1", augments = { 'DEX+12', 'AGI+12', 'Accuracy+20' } },
		legs = { name = "Samnuha Tights", augments = { 'STR+10', 'DEX+10', '"Dbl.Atk."+3', '"Triple Atk."+3' } },
	}  -- No fucks given

	-- Gear to swap in for ACC when TP
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+389 Haste+37 STP+22 STR+156 DT-50 DA+10 DEX+168 REGAIN+2
		goals = { head = "Erilaz Galea +3", body = "Ashera Harness", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", neck = { name = "Futhark Torque +2", augments = { "Path: A" } }, waist = "Windbuffet Belt +1", right_ear = "Telos Earring", right_ring = "Epona's Ring", back = { name = "Ogma's Cape", augments = { "HP+60", "Accuracy+20 Attack+20", "Accuracy+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = "Falcon Eye", --~ Acc+13 DEX+3
		head = { name = "Null Masque", priority = 3 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Olorun Harness", priority = 5 }, --~ Acc+45 Haste+5 STR+42 DT-7 DEX+38 Att+35
		hands = "Aya. Manopolas +2", --~ Acc+43 Haste+4 DEX+53 STR+16 DT-3
		legs = { name = "Nyame Flanchard", priority = 4 }, --~ Acc+40 Haste+5 STR+47 DT-8 DA+2 Att+39
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Murky Ring", --~ Acc+4 DT-10
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--Physical Damage Taken set for tanking
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, { --~ Acc+321 Haste+43 DT-51 M.Eva+701 DA+34 STP+31 STR+181 HP+669
		goals = { body = "Adamantite Armor", hands = "Turms Mittens +1", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", right_ear = "Telos Earring", right_ring = "Epona's Ring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = "Null Masque", --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = "Nyame Mail", --~ Acc+40 DT-9 Haste+3 M.Eva+139 DA+5 STR+42
		hands = "Nyame Gauntlets", --~ Acc+40 DT-7 Haste+3 M.Eva+112 DEX+42 HP+91
		legs = "Nyame Flanchard", --~ Acc+40 Haste+5 DT-8 M.Eva+150 STR+47 HP+114
		feet = "Nyame Sollerets", --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = "Null Loop", --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Moonlight Ring", --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})  -- Maintains Capped PDT with some DPS mixed in

	--Magic Evasion set for tanking
	sets.OffenseMode.MEVA = set_combine(sets.Idle.MEVA, { --~ Acc+318 Haste+44 M.Eva+724 DT-53 DA+32 STP+30 MDB+29 STR+179
		goals = { head = "Erilaz Galea +3", body = "Runeist Coat +3", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", right_ear = "Sanare Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Nyame Helm", priority = 3 }, --~ Acc+47 M.Eva+123 Haste+6 DT-7 DA+3 MDB+5
		body = { name = "Nyame Mail", priority = 8 }, --~ Acc+40 M.Eva+139 DT-9 Haste+3 MDB+8 DA+5
		hands = { name = "Nyame Gauntlets", priority = 4 }, --~ Acc+40 M.Eva+112 Haste+3 DT-7 MDB+4 DEX+42
		legs = { name = "Nyame Flanchard", priority = 7 }, --~ Acc+40 M.Eva+150 Haste+5 DT-8 MDB+7 STR+47
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ Acc+43 M.Eva+150 Haste+3 DT-7 MDB+5 STR+23
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ Haste+5 DT-5 HP+100
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 6 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})  -- Focus on Magic Evasion with some DPS mixed in

	-- Standard Tanking TP set
	sets.OffenseMode.DT = set_combine(sets.Idle.DT, { --~ Acc+321 Haste+43 DT-51 M.Eva+701 DA+34 STP+31 STR+181 HP+669
		goals = { body = "Ashera Harness", right_ear = "Telos Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Accuracy+20 Attack+20", "Accuracy+10", "\"Store TP\"+10", "Damage taken-5%" } } },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 DT-10 M.Eva+100 REGAIN+2 STR+28
		body = { name = "Nyame Mail", priority = 7 }, --~ Acc+40 DT-9 Haste+3 M.Eva+139 DA+5 STR+42
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ Acc+40 DT-7 Haste+3 M.Eva+112 DEX+42 HP+91
		legs = { name = "Nyame Flanchard", priority = 6 }, --~ Acc+40 Haste+5 DT-8 M.Eva+150 STR+47 HP+114
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ Acc+43 DT-7 Haste+3 M.Eva+150 STR+23 DA+1
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Sherida Earring", --~ DA+5 STP+5 STR+5 DEX+5
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		right_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	sets.TreasureHunter = {
		ammo = "Per. Lucky Egg",
		body = "Volte Jupon",
		waist = "Chaac Belt",
	}

	-- ============================================================================
	-- PRECAST
	-- ============================================================================

	-- Set used for hate generation on Job abilities
	sets.Enmity = { --~ Enmity+43 DT-52 HP+463 PDT-15
		goals = { ammo = "Sapience Orb", head = "Erilaz Galea +3", body = "Erilaz Surcoat +3", hands = "Erilaz Gauntlets +3", legs = "Eri. Leg Guards +3", feet = "Erilaz Greaves +3", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 HP+100
		body = { name = "Emet Harness", priority = 2 }, --~ Enmity+9 HP+61 PDT-5
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 HP+91
		legs = { name = "Erilaz Leg Guards", priority = 1 }, --~ Enmity+10 HP+53 PDT-6
		feet = "Erilaz Greaves", --~ Enmity+5 PDT-4 HP+8
		neck = "Moonlight Necklace", --~ Enmity+15
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Cryptic Earring", --~ Enmity+4 HP+40
		right_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4
	}  -- 99 Enmity 2884 HP / 840 MP

	sets.Precast = {}

	-- Used for Magic Spells

	sets.Precast.FastCast = { --~ FC+42 DT-20 HP+373 Haste+26 HP%+10
		goals = { ammo = "Sapience Orb", head = "Rune. Bandeau +3", body = "Erilaz Surcoat +3", hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = { name = "Futhark Trousers +3", augments = { "Enhances \"Inspire\" effect" } }, feet = { name = "Carmine Greaves +1", augments = { "HP+80", "MP+80", "Phys. dmg. taken -4" } }, neck = "Voltsurge Torque", left_ear = "Tuisto Earring", right_ear = "Etiolation Earring", back = { name = "Ogma's cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "HP+20", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Runeist Bandeau", --~ FC+10 Haste+7 HP+47
		body = { name = "Agwu's Robe", priority = 3 }, --~ FC+8 HP+61 Haste+3
		hands = "Agwu's Gages", --~ FC+6 HP+38 Haste+3
		legs = { name = "Agwu's Slops", priority = 1 }, --~ FC+7 Haste+5 HP+50
		feet = "Agwu's Pigaches", --~ FC+4 Haste+3 HP+27
		neck = { name = "Null Loop", priority = 2 }, --~ DT-5 HP+50
		waist = "Plat. Mog. Belt", --~ HP%+10 DT-3
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 Haste+5
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}  --65 FC

	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, { goals = sets.Precast.FastCast.goals })  -- 80+ FC

	sets.Precast.BlueMagic = set_combine(sets.Precast.FastCast, {})

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.SIRD = set_combine(sets.Idle.DT, { --~ SIRD-54 DT-53 HP+592 PDT-4
		goals = { head = "Erilaz Galea +3", body = "Erilaz Surcoat +3", hands = "Regal Gauntlets", legs = { name = "Carmine Cuisses +1", augments = { "HP+80", "STR+12", "INT+12" } }, feet = "Erilaz Greaves +3", left_ear = "Tuisto Earring", right_ear = "Sanare Earring", back = { name = "Ogma's cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "HP+20", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Staunch Tathlum +1", --~ SIRD-11 DT-3
		head = "Agwu's Cap", --~ SIRD-10 HP+38
		body = { name = "Nyame Mail", priority = 5 }, --~ DT-9 HP+136
		hands = { name = "Nyame Gauntlets", priority = 2 }, --~ DT-7 HP+91
		legs = { name = "Nyame Flanchard", priority = 4 }, --~ DT-8 HP+114
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 HP+68
		neck = "Moonlight Necklace", --~ SIRD-15
		waist = "Audumbla Sash", --~ SIRD-10 PDT-4
		left_ear = { name = "Alabaster Earring", priority = 3 }, --~ DT-5 HP+100
		right_ear = "Eabani Earring", --~ HP+45
		left_ring = "Evanescence Ring", --~ SIRD-5
		right_ring = "Murky Ring", --~ SIRD-3 DT-10
		back = "Solemnity Cape", --~ DT-4
	})  -- 104 With Merits

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, sets.Enmity, sets.SIRD, { --~ DT-52 M.Eva+723 Refresh+4 DEF+755 MDB+36 Regen+9 Eva+567 HP+734
		goals = { head = "Erilaz Galea +3", body = "Erilaz Surcoat +3", hands = "Regal Gauntlets", legs = { name = "Carmine Cuisses +1", augments = { "HP+80", "STR+12", "INT+12" } }, feet = "Erilaz Greaves +3", left_ear = "Tuisto Earring", right_ear = "Sanare Earring", back = { name = "Ogma's cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "HP+20", "\"Fast Cast\"+10", "Spell interruption rate down-10%" } } },
		ammo = "Falcon Eye", --~ HP+10
		head = { name = "Null Masque", priority = 4 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Agwu's Robe", priority = 1 }, --~ Refresh+3 M.Eva+123 MDB+9 DEF+154 Eva+83 HP+61
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ DT-7 M.Eva+112 DEF+142 Eva+80 MDB+4 HP+91
		legs = { name = "Nyame Flanchard", priority = 7 }, --~ DT-8 M.Eva+150 DEF+169 MDB+7 HP+114 Eva+85
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 M.Eva+150 DEF+122 Eva+119 MDB+5 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = "Murky Ring", --~ DT-10 DEF+10
		right_ring = { name = "Moonlight Ring", priority = 6 }, --~ DT-5 HP+110
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	-- Enhancing Skill
	sets.Midcast.Enhancing = { --~ Enh. duration+20 Enh. skill+20 DT-52 Haste+30 Conserve MP+9 PDT-2
		goals = { head = "Erilaz Galea +3", body = "Runeist Coat +3", hands = "Regal Gauntlets", legs = { name = "Futhark Trousers +3", augments = { "Enhances \"Inspire\" effect" } }, feet = "Erilaz Greaves +3", waist = "Carrier's Sash", left_ear = "Tuisto Earring", right_ear = "Mimir Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Erilaz Galea", priority = 3 }, --~ Enh. duration+10 Haste+7
		body = { name = "Olorun Harness", priority = 5 }, --~ DT-7 Haste+5
		hands = "Runeist Mitons", --~ Enh. skill+15 Haste+4 PDT-2
		legs = { name = "Futhark Trousers", priority = 1 }, --~ Enh. duration+10 Haste+6
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	}

	-- Elemental
	sets.Midcast.Enhancing.Elemental = set_combine(sets.Midcast.Enhancing, {})

	-- Enhancing Duration on OTHERS
	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {})

	-- Status
	sets.Midcast.Enhancing.Status = set_combine(sets.Midcast.Enhancing, {})

	-- Skill
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+20 Enh. duration+20 DT-52 Haste+30 Conserve MP+9 PDT-2
		goals = { head = "Erilaz Galea +3", body = "Runeist Coat +3", hands = "Regal Gauntlets", legs = { name = "Futhark Trousers +3", augments = { "Enhances \"Inspire\" effect" } }, feet = "Erilaz Greaves +3", waist = "Carrier's Sash", left_ear = "Tuisto Earring", right_ear = "Mimir Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Erilaz Galea", priority = 3 }, --~ Enh. duration+10 Haste+7
		body = { name = "Olorun Harness", priority = 5 }, --~ DT-7 Haste+5
		hands = "Runeist Mitons", --~ Enh. skill+15 Haste+4 PDT-2
		legs = { name = "Futhark Trousers", priority = 1 }, --~ Enh. duration+10 Haste+6
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 Haste+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})

	-- Regen Sets
	sets.Midcast.Regen = set_combine(sets.Midcast.Enhancing, { --~ Enh. duration+20 DT-48 Haste+28 Conserve MP+9 FC+8 Enh. skill+15 MDT-2 PDT-2
		goals = { head = "Erilaz Galea +3", body = "Runeist Coat +3", hands = "Regal Gauntlets", legs = { name = "Futhark Trousers +3", augments = { "Enhances \"Inspire\" effect" } }, feet = "Erilaz Greaves +3", waist = "Carrier's Sash", left_ear = "Tuisto Earring", right_ear = "Mimir Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Erilaz Galea", priority = 4 }, --~ Enh. duration+10 Haste+7
		body = { name = "Agwu's Robe", priority = 1 }, --~ FC+8 Haste+3
		hands = "Runeist Mitons", --~ Enh. skill+15 Haste+4 PDT-2
		legs = { name = "Futhark Trousers", priority = 2 }, --~ Enh. duration+10 Haste+6
		feet = { name = "Nyame Sollerets", priority = 3 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = { name = "Alabaster Earring", priority = 5 }, --~ DT-5 Haste+5
		right_ear = "Odnowa Earring +1", --~ DT-3 MDT-2
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})

	sets.Midcast.Refresh = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast.Cure = {}

	-- Blue Magic
	sets.Midcast.BlueMagic = {}
	sets.Midcast.BlueMagic.Skill = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Nuke = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Healing = set_combine(sets.Midcast.Cure, {})
	sets.Midcast.BlueMagic.ACC = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Enmity = set_combine(sets.Enmity, {})

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = {}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, { waist = "Siegel Sash" })

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, sets.SIRD, { body = "Runeist Coat +3" })

	sets.Midcast["Phalanx"] = set_combine(sets.Midcast.Enhancing, { --~ Enh. skill+20 made for Phalanx Enh. duration+10 DT-52 Haste+30 Conserve MP+9 PDT-5
		goals = { head = { name = "Fu. Bandeau +3", augments = { "Enhances \"Battuta\" effect" } }, body = "Runeist Coat +3", hands = "Regal Gauntlets", legs = { name = "Futhark Trousers +3", augments = { "Enhances \"Inspire\" effect" } }, feet = "Erilaz Greaves +3", waist = "Carrier's Sash", left_ear = "Tuisto Earring", right_ear = "Etiolation Earring", back = { name = "Ogma's Cape", augments = { "HP+60", "Eva.+20 /Mag. Eva.+20", "Mag. Evasion+10", "Enmity+10", "Damage taken-5%" } } },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = "Futhark Bandeau", --~ made for Phalanx Haste+7 PDT-3
		body = { name = "Olorun Harness", priority = 4 }, --~ DT-7 Haste+5
		hands = "Runeist Mitons", --~ Enh. skill+15 Haste+4 PDT-2
		legs = { name = "Futhark Trousers", priority = 1 }, --~ Enh. duration+10 Haste+6
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = { name = "Alabaster Earring", priority = 3 }, --~ DT-5 Haste+5
		right_ear = "Andoaa Earring", --~ Enh. skill+5
		left_ring = "Murky Ring", --~ DT-10
		right_ring = "Defending Ring", --~ DT-10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})

	sets.Midcast["Flash"] = set_combine(sets.Enmity, { goals = sets.Enmity.goals })

	sets.Midcast["Foil"] = set_combine(sets.Enmity, {
		body = "Runeist Coat +3",
		hands = "Erilaz Gauntlets +3",
		neck = { name = "Warder's Charm +1", augments = { 'Path: A' } },
		waist = "Carrier's Sash",
		left_ear = "Tuisto Earring",
		right_ear = { name = "Etiolation Earring", priority = 1 },
		left_ring = { name = "Moonlight Ring", bag = "wardrobe1", priority = 4 },
		right_ring = { name = "Moonlight Ring", bag = "wardrobe2", priority = 5 },
	})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	sets.Embolden = {
		back = { name = "Evasionist's Cape", augments = { 'Enmity+1', '"Embolden"+15', '"Dbl.Atk."+1' } },
	}

	-- JOB ABILITIES --
	sets.JA = {}
	sets.JA["Elemental Sforzo"] = set_combine(sets.Enmity, { body = "Futhark Coat +3" })
	sets.JA["Gambit"] = set_combine(sets.Enmity, { hands = "Runeist Mitons +3" })
	sets.JA["Rayke"] = set_combine(sets.Enmity, { feet = "Futhark Boots +3" })
	sets.JA["Liement"] = set_combine(sets.Enmity, { body = "Futhark Coat +3" })
	sets.JA["One For All"] = sets.Idle

	sets.JA["Valiance"] = set_combine(sets.Enmity, {
		body = "Runeist Coat +3",
		legs = "Futhark Trousers +3",
		back = { name = "Ogma's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'Mag. Evasion+10', 'Enmity+10', 'Damage taken-5%' } },  -- 5/5
	})

	sets.JA["Vallation"] = set_combine(sets.Enmity, {
		body = "Runeist Coat +3",
		legs = "Futhark Trousers +3",
		back = { name = "Ogma's Cape", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'Mag. Evasion+10', 'Enmity+10', 'Damage taken-5%' } },  -- 5/5
	})

	sets.JA["Pflug"] = set_combine(sets.Enmity, { feet = "Runeist Bottes +3" })
	sets.JA["Battuta"] = set_combine(sets.Enmity, { head = "Futhark Bandeau +3" })
	sets.JA["Vivacious Pulse"] = set_combine(sets.Precast.Divine, { head = "Erilaz Galea +3" })
	sets.JA["Embolden"] = set_combine(sets.Enmity, sets.Embolden)
	sets.JA["Swordplay"] = set_combine(sets.Enmity, { hands = "Futhark Mitons +3" })
	sets.JA["Provoke"] = sets.Enmity

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = {
		ammo = "Knobkierrie",
		head = { name = "Nyame Helm", augments = { 'Path: B' } },
		body = { name = "Nyame Mail", augments = { 'Path: B' } },
		hands = { name = "Nyame Gauntlets", augments = { 'Path: B' } },
		legs = { name = "Nyame Flanchard", augments = { 'Path: B' } },
		feet = { name = "Nyame Sollerets", augments = { 'Path: B' } },
		neck = "Fotia Gorget",
		waist = "Fotia Belt",
		left_ear = "Sherida Earring",
		right_ear = "Odr Earring",
		left_ring = "Niqmaddu Ring",
		right_ring = "Epaminondas's Ring",
		back = { name = "Ogma's Cape", augments = { 'DEX+20', 'Accuracy+20 Attack+20', 'DEX+10', 'Weapon skill damage +10%', 'Damage taken-5%' } },
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}
	sets.WS.WSD = {}
	sets.WS.CRIT = {}

	--Great Sword WS
	sets.WS["Hard Slash"] = {}
	sets.WS["Frostbite"] = {}
	sets.WS["Freezebite"] = {}
	sets.WS["Shockwave"] = {}
	sets.WS["Crescent Moon"] = {}
	sets.WS["Sickle Moon"] = {}
	sets.WS["Spinning Slash"] = {}
	sets.WS["Herculean Slash"] = {}
	sets.WS["Resolution"] = {}
	sets.WS["Dimidiation"] = {}
end

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-------------------------------------------------------------------------------------------------------------------
-- DO NOT EDIT BELOW THIS LINE UNLESS YOU NEED TO MAKE JOB SPECIFIC RULES
-------------------------------------------------------------------------------------------------------------------

buff_time = os.clock()
tank_time = os.clock()

JA_Delay = os.clock()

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
	equipSet = set_combine(equipSet, Embolden_Check(spell))

	if state.OffenseMode.value == 'MEVA' then
		equipSet = set_combine(equipSet, sets.MEVA)
	end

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

--Function used to automate Job Ability use - Checked first
function check_buff_JA()
	buff = 'None'
	if os.clock() - buff_time > Buff_Delay then
		local ja_recasts = windower.ffxi.get_ability_recasts()
		local delay = os.clock() - JA_Delay

		if player.sub_job == 'SAM' then
			if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 then
				buff = "Hasso"
			end
		end

		if player.sub_job == 'WAR' then
			if not buffactive['Berserk'] and ja_recasts[1] == 0 then
				buff = "Berserk"
			elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
				buff = "Aggressor"
			elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
				buff = "Warcry"
			end
		end

		if buffactive[Runes[state.JobMode.value].Name] == 3 and windower.ffxi.get_player().target_locked then
			if not buffactive['Valiance'] and not buffactive['Vallation'] and not buffactive['Liement'] and ja_recasts[23] == 0 and delay > 3 then
				buff = "Vallation" -- Next Single Target DT and FC
			end
			if not buffactive['Valiance'] and not buffactive['Vallation'] and not buffactive['Liement'] and ja_recasts[113] == 0 then
				buff = "Valiance" -- AoE DT and FC
				JA_Delay = os.clock() -- Need to give Valiance a chance to register before Vallation is used
			end
		end

		--Rune sets
		if Runes[state.JobMode.value].Name ~= "None" then
			if ja_recasts[92] == 0 and buffactive[Runes[state.JobMode.value].Name] ~= 3 then
				buff = Runes[state.JobMode.value].Name
				info(Runes[state.JobMode.value].Description)
			end
		end

		if buff ~= 'None' then
			buff_time = os.clock()
		end
	end
	return buff
end

--Function used to automate Spell use
function check_buff_SP()
	buff = 'None'
	if os.clock() - buff_time > Buff_Delay then
		local sp_recasts = windower.ffxi.get_spell_recasts()

		if not buffactive['Enmity Boost'] and sp_recasts[476] == 0 and player.mp > 100 then
			buff = "Crusade"
		elseif not buffactive['Phalanx'] and sp_recasts[106] == 0 and player.mp > 100 then
			buff = "Phalanx"
		elseif not buffactive['Aquaveil'] and sp_recasts[55] == 0 and player.mp > 100 then
			buff = "Aquaveil"
		elseif not buffactive['Multi Strikes'] and sp_recasts[493] == 0 and player.mp > 36 then
			buff = "Temper"
		elseif not buffactive['Ice Spikes'] and sp_recasts[250] == 0 and player.mp > 16 then
			buff = "Ice Spikes"
		end

		if player.sub_job == "BLU" and player.sub_job_level > 8 then
			if not buffactive['Defense Boost'] and sp_recasts[547] == 0 and player.mp > 10 then
				buff = "Cocoon"
			end
		end

		if buff ~= 'None' then
			buff_time = os.clock()
		else
			buff = check_tank()
		end
	end
	return buff
end

function check_tank()
	buff = 'None'
	if os.clock() - tank_time > Tank_Delay then
		log('tank check')
		if (player.status == "Engaged" or windower.ffxi.get_player().target_locked) and state.JobMode2.value == "ON" then
			local sp_recasts = windower.ffxi.get_spell_recasts()
			if sp_recasts[112] == 0 and player.mp > 25 then
				buff = "Flash"
			end
			if sp_recasts[840] == 0 and player.mp > 48 then
				buff = "Foil"
			end
		end
	end

	if buff ~= 'None' then
		tank_time = os.clock()
	end
	return buff
end

-- Swaps back when embolden buff is active to extend duration
function Embolden_Check(spell)
	equipSet = {}
	if spell.target.id == player.id then
		if buffactive['Embolden'] then
			equipSet = sets.Embolden
			info('Embolden Set')
		end
	end
	return equipSet
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
