
--Teejay

-- The rules that pick which set to wear, and the keys and commands (AutoGear.lua).
include('AutoGear')

-- ============================================================================
-- SETTINGS
-- ============================================================================

-- Use "gs c food" to use the specified food item
Food = "Miso Ramen"

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP','ACC','DT','PDT','MEVA','AoE') -- ACC effects WS and TP modes

--Enable JobMode for UI - Once locked-on and auto buff enabled it will do enmity actions
UI_Name = 'Auto Tank'
UI_Name2 = 'Runes'

Buff_Delay = 2 -- Used this to slow down auto buffing
Tank_Delay = 1 -- delays between tanking actions (only used when auto-buffing enabled and target locked on)

--Modes for specific to Paladin.  These are defined below in "Weapons".
state.WeaponMode:options('Naegling', 'Shining One', 'Malignance Sword', 'Great Sword')
state.WeaponMode:set('Naegling')

-- Function used to change pallets based off sub job and modes
function Macro_Sub_Job()
	local macro = 1
	if player.sub_job == "BLU" then
		state.OffenseMode:set('DT')
		macro = 1
		send_command('wait 2;aset set tanking')
	elseif player.sub_job == "RUN" then
		macro = 1
	else
		state.OffenseMode:set('DT')
		macro = 1
	end
	return macro
end

-- Blue spells used for tanking (Azureset)

--[[
    <tanking>
        <slot01>healing breeze</slot01>
        <slot02>sheep song</slot02>
        <slot03>wild carrot</slot03>
        <slot04>pollen</slot04>
        <slot05>terror touch</slot05>
        <slot06>grand slam</slot06>
        <slot07>cocoon</slot07>
        <slot08>jettatura</slot08>
        <slot09>blank gaze</slot09>
        <slot10>screwdriver</slot10>
        <slot11>geist wall</slot11>
        <slot12>sandspin</slot12>
    </tanking>
]]--

BlueNuke = S{'Spectral Floe','Entomb', 'Magic Hammer', 'Tenebral Crush'}
BlueHealing = S{'Magic Fruit', 'Healing Breeze','Pollen', 'Wild Carrot'}
BlueSkill = S{'Occultation','Erratic Flutter','Nat. Meditation','Cocoon','Barrier Tusk','Metallic Body','Mighty Guard'}
BlueTank = S{'Jettatura','Blank Gaze','Sheep Song','Geist Wall'}

-- Used when /RUN

--Modes for specific to /RUN
state.JobMode2:options('None','Fire','Ice','Wind','Earth','Lightning','Water','Light','Dark') -- Modes used to use Rune Enhancement
state.JobMode2:set('None')

Runes = {
	Fire = {Name = "Ignis", Description = "[ICE RESISTANCE] and deals [FIRE DAMAGE]"},
	Ice = {Name = "Gelus", Description = "[WIND RESISTANCE] and deals [ICE DAMAGE]"},
	Wind = {Name = "Flabra", Description = "[EARTH RESISTANCE] and deals [WIND DAMAGE]"},
	Earth = {Name = "Tellus", Description = "[LIGHTNING RESISTANCE] and deals [EARTH DAMAGE]"},
	Lightning = {Name = "Sulpor", Description = "[WATER RESISTANCE] and deals [LIGHTNING DAMAGE]"},
	Water = {Name = "Unda", Description = "[FIRE RESISTANCE] and deals [WATER DAMAGE]"},
	Light = {Name = "Lux", Description = "[DARK RESISTANCE] and deals [LIGHT DAMAGE]"},
	Dark = {Name = "Tenebrae", Description = "[LIGHT RESISTANCE] and deals [DARKNESS DAMAGE]"},
	None = {Name = 'None', Description = "None"}
}

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "13"
MacroBook = "5"
MacroSet = Macro_Sub_Job()

--Command to Lock Style and Set the correct macros
jobsetup (LockStylePallet,MacroBook,MacroSet)

--
-- HP balancing: 2800 HP
-- MP balancing: 900 MP
--

function get_sets()
	-- ============================================================================
	-- WEAPONS
	-- ============================================================================

	sets.Weapons = {}

	-- Wishlist: not in your gear yet (Burtgang), so 'Burtgang' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Burtgang'] = { main = { name = "Burtgang", augments = { 'Path: A' } } }

	sets.Weapons['Malignance Sword'] = { main = "Malignance Sword" }

	sets.Weapons['Great Sword'] = {
		main = "Agwu's Claymore",
		sub = "Utu Grip",
	}

	sets.Weapons['Naegling'] = { main = "Naegling" }

	-- Wishlist: not in your gear yet (Beryllium Mace +1), so 'Club' is out of the weapon cycle. Put it back in state.WeaponMode:options once you have it. //gs c wishlist lists it
	sets.Weapons['Club'] = { main = "Beryllium Mace +1" }

	sets.Weapons['Shining One'] = {
		main = "Shining One",
		sub = "Alber strap",
	}

	--Default Shield
	sets.Weapons.Shield = {}

	-- ============================================================================
	-- IDLE AND DEFENSE
	-- ============================================================================

	-- Standard Idle set
	sets.Idle = { --~ DT-56 M.Eva+739 Refresh+1 Regain+4 DEF+787 MDB+43 Regen+6 HP+764 Eva+470
		goals = { ammo = "Homiliary", waist = "Carrier's Sash", right_ear = "Sanare Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 Refresh+1 M.Eva+100 Regen+3 MDB+8 DEF+138
		body = { name = "Sakpata's Plate", priority = 7 }, --~ DT-10 M.Eva+139 MDB+10 DEF+194 HP+136 Eva+74
		hands = { name = "Sakpata's Gauntlets", priority = 2 }, --~ DT-8 M.Eva+112 DEF+146 MDB+6 HP+91 Eva+52
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ DT-9 M.Eva+150 MDB+9 DEF+174 HP+114 Eva+58
		feet = { name = "Sakpata's Leggings", priority = 1 }, --~ DT-6 M.Eva+150 MDB+7 DEF+125 Eva+91 HP+68
		neck = "Rep. Plat. Medal", --~ Regain+2 (citizens of Bastok)
		waist = "Null Belt", --~ Regen+3 M.Eva+30 MDB+3 Eva+30
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 DEF+10
		right_ear = "Eabani Earring", --~ HP+45 M.Eva+8 Eva+15
		left_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 HP+110
		right_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	}

	sets.Idle.TP = set_combine(sets.Idle, { sub = "Duban", goals = sets.Idle.goals })

	sets.Idle.DT = set_combine(sets.Idle, { sub = "Aegis", goals = sets.Idle.goals })

	sets.Idle.PDT = set_combine(sets.Idle, { sub = "Ochain", goals = sets.Idle.goals })

	sets.Idle.MEVA = set_combine(sets.Idle, { --~ M.Eva+758 DT-51 MDB+43 DEF+797 Regen+9 HP+709 Eva+484 Refresh+1
		sub = "Aegis",
		goals = { right_ear = "Sanare Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Null Masque", priority = 3 }, --~ DT-10 M.Eva+100 Refresh+1 MDB+8 Regen+3 DEF+138
		body = { name = "Sakpata's Plate", priority = 6 }, --~ M.Eva+139 DT-10 MDB+10 DEF+194 HP+136 Eva+74
		hands = { name = "Sakpata's Gauntlets", priority = 2 }, --~ M.Eva+112 DT-8 MDB+6 DEF+146 HP+91 Eva+52
		legs = { name = "Sakpata's Cuisses", priority = 5 }, --~ M.Eva+150 DT-9 MDB+9 DEF+174 HP+114 Eva+58
		feet = { name = "Sakpata's Leggings", priority = 1 }, --~ M.Eva+150 DT-6 MDB+7 DEF+125 Eva+91 HP+68
		neck = "Bathy Choker +1", --~ Regen+3 HP+35 DEF+10 Eva+5
		waist = "Null Belt", --~ M.Eva+30 Regen+3 MDB+3 Eva+30
		left_ear = "Eabani Earring", --~ M.Eva+8 HP+45 Eva+15
		right_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 HP+100 DEF+10
		left_ring = "Vengeful Ring", --~ M.Eva+9 HP+20 Eva+9
		right_ring = "Purity Ring", --~ MDT-4 M.Eva+10
		back = "Null Shawl", --~ M.Eva+50 Eva+50
	})

	sets.MEVA = set_combine(sets.Idle.MEVA, { sub = "Aegis", goals = sets.Idle.MEVA.goals })

	sets.Idle.AoE = set_combine(sets.Idle, { waist = "Flume Belt +1" })

	sets.Movement = {
		ammo = "Staunch Tathlum +1",
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' }, priority = 1 },
		right_ear = "Chev. Earring +1",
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

	sets.OffenseMode = set_combine(sets.Idle, { --~ Acc+321 Haste+29 DA+47 STP+47 STR+194 DT-50 Att+257 Crit+23
		goals = { body = "Dagon Breast.", left_ear = "Telos Earring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Hjarrandi Helm", priority = 4 }, --~ Acc+41 DA+6 STP+7 STR+32 DT-10 Att+45
		body = { name = "Hjarrandi Breast.", priority = 6 }, --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 Att+53
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ Acc+42 Haste+4 DA+6 STR+24 DT-8 PDL+6
		legs = { name = "Sakpata's Cuisses", priority = 5 }, --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = { name = "Sakpata's Leggings", priority = 2 }, --~ Acc+43 Haste+2 DA+4 STR+29 Att+46 DT-6
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = "Petrov Ring", --~ STP+5 DA+1 STR+3 DEX+3
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--Base TP set to build off
	sets.OffenseMode.TP = set_combine(sets.OffenseMode, { goals = sets.OffenseMode.goals })

	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { --~ Acc+388 Haste+31 STP+41 DA+21 DT-56 STR+162 Crit+23 DEX+133
		goals = { body = "Dagon Breast.", left_ear = "Telos Earring" },
		ammo = "Ginsen", --~ Acc+5 STP+3 Att+10
		head = { name = "Null Masque", priority = 4 }, --~ Acc+50 Haste+10 REGAIN+2 DT-10 STR+28 DEX+28
		body = { name = "Hjarrandi Breast.", priority = 7 }, --~ Acc+47 STP+10 Crit+13 STR+38 DT-12 DEX+24
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ Acc+42 Haste+4 DA+6 STR+24 DT-8 PDL+6
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ Acc+42 Haste+4 DA+7 STR+49 DT-9 PDL+7
		feet = { name = "Nyame Sollerets", priority = 2 }, --~ Acc+43 Haste+3 STR+23 DT-7 DA+1 DEX+26
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5
		waist = "Null Belt", --~ Acc+30
		left_ear = "Domin. Earring +1", --~ Acc+11 DEX+10
		right_ear = "Crep. Earring", --~ Acc+10 STP+5
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 5 }, --~ Acc+8 STP+5 DT-5 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { --~ Acc+324 Haste+31 DT-53 DA+54 M.Eva+654 STP+37 STR+195 HP+683
		goals = { left_ear = "Telos Earring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Hjarrandi Helm", priority = 5 }, --~ Acc+41 DT-10 DA+6 STP+7 STR+32 M.Eva+53
		body = { name = "Sakpata's Plate", priority = 7 }, --~ Acc+42 DT-10 Haste+2 DA+8 M.Eva+139 STR+42
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ Acc+42 DT-8 Haste+4 DA+6 M.Eva+112 STR+24
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ Acc+42 DT-9 Haste+4 M.Eva+150 DA+7 STR+49
		feet = { name = "Sakpata's Leggings", priority = 2 }, --~ Acc+43 DT-6 Haste+2 M.Eva+150 DA+4 STR+29
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 4 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is PDT and Enaged (Augments the TP base set)
	sets.OffenseMode.PDT = set_combine(sets.Idle.PDT, { --~ Acc+324 Haste+31 DT-53 DA+54 M.Eva+654 STP+37 STR+195 HP+683
		goals = { ammo = "Homiliary", waist = "Flume Belt +1", left_ear = "Ethereal Earring", right_ear = "Ethereal Earring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Hjarrandi Helm", priority = 5 }, --~ Acc+41 DT-10 DA+6 STP+7 STR+32 M.Eva+53
		body = { name = "Sakpata's Plate", priority = 7 }, --~ Acc+42 DT-10 Haste+2 DA+8 M.Eva+139 STR+42
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ Acc+42 DT-8 Haste+4 DA+6 M.Eva+112 STR+24
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ Acc+42 DT-9 Haste+4 M.Eva+150 DA+7 STR+49
		feet = { name = "Sakpata's Leggings", priority = 2 }, --~ Acc+43 DT-6 Haste+2 M.Eva+150 DA+4 STR+29
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 4 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 DA+7 STP+7 M.Eva+50
	})

	--This set is used when OffenseMode is MEVA and Enaged (Augments the TP base set)
	sets.OffenseMode.MEVA = set_combine(sets.Idle.MEVA, { --~ Acc+320 M.Eva+754 Haste+31 DT-50 DA+43 STP+39 MDB+42 STR+181
		goals = { left_ear = "Telos Earring", right_ear = "Chev. Earring +1" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Sakpata's Helm", priority = 2 }, --~ Acc+42 M.Eva+123 Haste+4 DT-7 DA+5 MDB+7
		body = { name = "Sakpata's Plate", priority = 7 }, --~ Acc+42 M.Eva+139 DT-10 Haste+2 DA+8 MDB+10
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ Acc+42 M.Eva+112 Haste+4 DT-8 DA+6 MDB+6
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ Acc+42 M.Eva+150 Haste+4 DT-9 DA+7 MDB+9
		feet = { name = "Sakpata's Leggings", priority = 1 }, --~ Acc+43 M.Eva+150 DT-6 Haste+2 MDB+7 DA+4
		neck = "Vim Torque +1", --~ Acc+15 STP+10
		waist = "Null Belt", --~ Acc+30 M.Eva+30 MDB+3
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ Haste+5 DT-5 HP+100
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 5 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
		back = "Null Shawl", --~ Acc+50 M.Eva+50 DA+7 STP+7
	})

	--This set is used when OffenseMode is AoE and Enaged (Augments the TP base set)
	sets.OffenseMode.AoE = set_combine(sets.Idle.AoE, { --~ Acc+324 Haste+31 DT-53 DA+54 M.Eva+654 STP+37 STR+195 HP+683
		goals = { ammo = "Homiliary", waist = "Flume Belt +1", right_ear = "Sanare Earring" },
		ammo = "Coiste Bodhar", --~ DA+3 STP+3 Att+15 STR+4
		head = { name = "Hjarrandi Helm", priority = 5 }, --~ Acc+41 DT-10 DA+6 STP+7 STR+32 M.Eva+53
		body = { name = "Sakpata's Plate", priority = 7 }, --~ Acc+42 DT-10 Haste+2 DA+8 M.Eva+139 STR+42
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ Acc+42 DT-8 Haste+4 DA+6 M.Eva+112 STR+24
		legs = { name = "Sakpata's Cuisses", priority = 6 }, --~ Acc+42 DT-9 Haste+4 M.Eva+150 DA+7 STR+49
		feet = { name = "Sakpata's Leggings", priority = 2 }, --~ Acc+43 DT-6 Haste+2 M.Eva+150 DA+4 STR+29
		neck = { name = "Null Loop", priority = 1 }, --~ Acc+50 DT-5 HP+50
		waist = "Sailfi Belt +1", --~ Haste+9 DA+5 TA+2 STR+15 Att+10
		left_ear = "Brutal Earring", --~ DA+5 STP+1
		right_ear = "Cessance Earring", --~ Acc+6 DA+3 STP+3
		left_ring = "Lehko's Ring", --~ Haste+10 STP+10 Crit+10 DEX+10
		right_ring = { name = "Moonlight Ring", priority = 4 }, --~ DT-5 Acc+8 STP+5 HP+110 Att+8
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

	sets.Enmity = { --~ Enmity+80 HP+1299 DT-49 MDT-5 PDT-5
		goals = { ammo = "Sapience Orb", head = { name = "Loess Barbuta +1", augments = { "Path: A" } }, waist = "Creed Baudrier", left_ear = "Trux Earring", left_ring = "Apeile Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Souv. Schaller +1", priority = 7 }, --~ Enmity+9 HP+280
		body = { name = "Souv. Cuirass +1", priority = 4 }, --~ Enmity+20 DT-10 HP+171
		hands = { name = "Souv. Handsch. +1", priority = 6 }, --~ Enmity+9 HP+239 MDT-5
		legs = { name = "Souv. Diechlings +1", priority = 3 }, --~ Enmity+9 HP+162 DT-4
		feet = { name = "Souveran Schuhs +1", priority = 5 }, --~ Enmity+9 HP+227 PDT-5
		neck = "Moonlight Necklace", --~ Enmity+15
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = { name = "Alabaster Earring", priority = 2 }, --~ DT-5 HP+100
		right_ear = "Cryptic Earring", --~ Enmity+4 HP+40
		left_ring = { name = "Eihwaz Ring", priority = 1 }, --~ Enmity+5 HP+70
		right_ring = "Murky Ring", --~ DT-10
		back = "Solemnity Cape", --~ DT-4
	}  -- 127 in gear with Burtang (163 with Crusade)

	sets.Precast = {}

	-- Used for Magic Spells
	sets.Precast.FastCast = { --~ FC+15 DT-49 HP+1049 Haste+30
		goals = { ammo = "Sapience Orb", head = { name = "Carmine Mask +1", augments = { "Accuracy+20", "Mag. Acc.+12", "\"Fast Cast\"+4" } }, body = "Rev. Surcoat +3", hands = { name = "Leyline Gloves", augments = { "Accuracy+15", "Mag. Acc.+15", "\"Mag.Atk.Bns.\"+15", "\"Fast Cast\"+3" } }, legs = { name = "Odyssean Cuisses", augments = { "\"Fast Cast\"+6", "Accuracy+13", "Attack+2" } }, feet = { name = "Odyssean Greaves", augments = { "Rng.Acc.+14", "MND+8", "\"Fast Cast\"+6", "Accuracy+19 Attack+19" } }, neck = "Voltsurge Torque", left_ear = "Tuisto Earring", right_ear = "Etiolation Earring", left_ring = "Weather. Ring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Sakpata's Helm", priority = 2 }, --~ FC+8 DT-7 HP+91 Haste+4
		body = { name = "Hjarrandi Breast.", priority = 6 }, --~ DT-12 HP+228
		hands = { name = "Souv. Handsch. +1", priority = 7 }, --~ HP+239 Haste+4
		legs = { name = "Sakpata's Cuisses", priority = 4 }, --~ DT-9 HP+114 Haste+4
		feet = { name = "Souveran Schuhs +1", priority = 5 }, --~ HP+227 Haste+3
		neck = { name = "Null Loop", priority = 1 }, --~ DT-5 HP+50
		waist = "Cornelia's Belt", --~ Haste+10
		left_ear = "Loquac. Earring", --~ FC+2
		right_ear = { name = "Alabaster Earring", priority = 3 }, --~ DT-5 HP+100 Haste+5
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Naji's Loop", --~ FC+1
		back = "Solemnity Cape", --~ DT-4
	}

	-- Augments the base Fast Cast set when a cure spell is used
	sets.Precast.Cure = { left_ring = "Rahab Ring" }
	-- Augments the base Fast Cast set when a cure or raise is used.
	sets.Precast.QuickMagic = {}

	-- ============================================================================
	-- MIDCAST
	-- ============================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, { goals = sets.Idle.goals })

	--This set is used in conjuction with set_combine
	sets.Midcast.SIRD = {
		ammo = "Staunch Tathlum +1",  -- 11
		head = { name = "Souv. Schaller +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },  -- 20
		legs = { name = "Founder's Hose", augments = { 'MND+8', 'Mag. Acc.+14', 'Attack+13', 'Breath dmg. taken -3%' } },  -- 30
		neck = "Moonlight Necklace",  -- 15
		waist = "Audumbla Sash",  -- 10
		back = { name = "Rudianos's Mantle", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'HP+20', '"Cure" potency +10%', 'Spell interruption rate down-10%' } },  -- 10
	}  -- 96 +10 merits = 106

	-- Cure Set (special SIRD set)
	sets.Midcast.Cure = { --~ Cure+29 MND+177 DT-51 VIT+180 Haste+39 Cure II+1 Conserve MP+11 FC+1
		goals = { legs = { name = "Founder's Hose", augments = { "MND+8", "Mag. Acc.+14", "Attack+13", "Breath dmg. taken -3%" } }, feet = { name = "Odyssean Greaves", augments = { "\"Cure\" potency +6%", "MND+9", "\"Mag.Atk.Bns.\"+11" } }, left_ear = { name = "Nourish. Earring +1", augments = { "Path: A" } }, right_ear = "Chev. Earring +1" },
		ammo = "Hydrocera", --~ MND+3
		head = { name = "Null Masque", priority = 3 }, --~ MND+50 VIT+50 DT-10 Haste+10
		body = { name = "Souv. Cuirass +1", priority = 6 }, --~ Cure+11 MND+16 DT-10 VIT+32 Haste+3
		hands = { name = "Nyame Gauntlets", priority = 2 }, --~ MND+40 VIT+44 DT-7 Haste+3
		legs = { name = "Nyame Flanchard", priority = 5 }, --~ MND+32 DT-8 VIT+30 Haste+5
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ MND+26 DT-7 VIT+24 Haste+3
		neck = "Deviant Necklace", --~ Conserve MP+2
		waist = "Luminary Sash", --~ MND+10 Conserve MP+4
		left_ear = { name = "Alabaster Earring", priority = 4 }, --~ DT-5 Haste+5
		right_ear = "Chev. Earring", --~ Cure+10
		left_ring = "Naji's Loop", --~ Cure II+1 Cure+1 FC+1
		right_ring = "Lehko's Ring", --~ Haste+10
		back = "Solemnity Cape", --~ Cure+7 DT-4 Conserve MP+5
	}  -- 91 + 10 Merits = 101 SIRD / 49 DT / 56 Cure

	-- Enhancing Skill
	sets.Midcast.Enhancing = { --~ DT-52 Enh. skill+5 Conserve MP+13 FC+12 Haste+30
		goals = { legs = { name = "Founder's Hose", augments = { "MND+8", "Mag. Acc.+14", "Attack+13", "Breath dmg. taken -3%" } }, right_ear = "Chev. Earring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Sakpata's Helm", priority = 2 }, --~ FC+8 DT-7 Haste+4
		body = { name = "Ruwa Breastplate", priority = 4 }, --~ DT-9 Haste+4
		hands = { name = "Sakpata's Gauntlets", priority = 3 }, --~ DT-8 Haste+4
		legs = { name = "Nyame Flanchard", priority = 5 }, --~ DT-8 Haste+5
		feet = { name = "Nyame Sollerets", priority = 1 }, --~ DT-7 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Calamitous Earring", --~ Conserve MP+4
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Lehko's Ring", --~ Haste+10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	}

	sets.Midcast.Divine = set_combine(sets.Idle, sets.Enmity, sets.Midcast.SIRD, { --~ M.Acc+385 MND+187 INT+142 Enf. duration+10 DT-54
		goals = { legs = { name = "Founder's Hose", augments = { "MND+8", "Mag. Acc.+14", "Attack+13", "Breath dmg. taken -3%" } }, left_ear = "Trux Earring", left_ring = "Apeile Ring +1" },
		ammo = "Hydrocera", --~ M.Acc+6 MND+3
		head = { name = "Null Masque", priority = 4 }, --~ M.Acc+50 MND+50 INT+28 DT-10
		body = { name = "Nyame Mail", priority = 6 }, --~ M.Acc+40 MND+37 INT+42 DT-9
		hands = { name = "Nyame Gauntlets", priority = 3 }, --~ M.Acc+40 MND+40 INT+28 DT-7
		legs = { name = "Nyame Flanchard", priority = 5 }, --~ M.Acc+40 MND+32 INT+44 DT-8
		feet = { name = "Nero Leggings", priority = 2 }, --~ M.Acc+50 MND+25 DT-5
		neck = { name = "Null Loop", priority = 1 }, --~ M.Acc+50 DT-5
		waist = "Null Belt", --~ M.Acc+30
		left_ear = "Crep. Earring", --~ M.Acc+10
		right_ear = "Digni. Earring", --~ M.Acc+10
		left_ring = "Kishar Ring", --~ Enf. duration+10 M.Acc+5
		right_ring = "Murky Ring", --~ M.Acc+4 DT-10
		back = "Null Shawl", --~ M.Acc+50
	})

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = {}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = { waist = "Siegel Sash" }

	sets.Midcast["Phalanx"] = set_combine(sets.Idle, sets.Midcast.SIRD, { --~ made for Phalanx Enh. skill+5 DT-45 Conserve MP+13 FC+12 Haste+28 MDT-5 PDT-5
		goals = { hands = "Regal Gauntlets", right_ear = "Sanare Earring" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Sakpata's Helm", priority = 1 }, --~ FC+8 DT-7 Haste+4
		body = { name = "Souv. Cuirass +1", priority = 3 }, --~ DT-10 Haste+3
		hands = { name = "Souv. Handsch. +1", priority = 5 }, --~ made for Phalanx MDT-5 Haste+4
		legs = { name = "Sakpata's Cuisses", priority = 2 }, --~ made for Phalanx DT-9 Haste+4
		feet = { name = "Souveran Schuhs +1", priority = 4 }, --~ made for Phalanx PDT-5 Haste+3
		neck = "Loricate Torque +1", --~ DT-6
		waist = "Luminary Sash", --~ Conserve MP+4
		left_ear = "Andoaa Earring", --~ Enh. skill+5
		right_ear = "Calamitous Earring", --~ Conserve MP+4
		left_ring = "Kishar Ring", --~ FC+4
		right_ring = "Lehko's Ring", --~ Haste+10
		back = "Solemnity Cape", --~ Conserve MP+5 DT-4
	})

	sets.Midcast["Reprisal"] = {
		-- Block rate is based off HP
		ammo = "Staunch Tathlum +1",
		head = { name = "Souv. Schaller +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },
		body = { name = "Souv. Cuirass +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },
		hands = "Regal Gauntlets",
		legs = { name = "Carmine Cuisses +1", augments = { 'HP+80', 'STR+12', 'INT+12' } },
		feet = { name = "Souveran Schuhs +1", augments = { 'HP+105', 'Enmity+9', 'Potency of "Cure" effect received +15%' } },
		neck = { name = "Unmoving Collar +1", augments = { 'Path: A' } },
		waist = "Plat. Mog. Belt",
		left_ear = "Tuisto Earring",
		right_ear = { name = "Odnowa Earring +1", augments = { 'Path: A' } },
		left_ring = "Moonlight Ring",
		right_ring = "Moonlight Ring",
		back = { name = "Rudianos's Mantle", augments = { 'HP+60', 'Eva.+20 /Mag. Eva.+20', 'HP+20', '"Cure" potency +10%', 'Spell interruption rate down-10%' } },
	}

	sets.Midcast["Flash"] = set_combine(sets.Idle, sets.Enmity, sets.Midcast.SIRD, { --~ Enmity+80 HP+1299 DT-49 MDT-5 PDT-5
		goals = { legs = { name = "Founder's Hose", augments = { "MND+8", "Mag. Acc.+14", "Attack+13", "Breath dmg. taken -3%" } }, left_ear = "Trux Earring", left_ring = "Apeile Ring +1" },
		ammo = "Crepuscular Pebble", --~ DT-3
		head = { name = "Souv. Schaller +1", priority = 7 }, --~ Enmity+9 HP+280
		body = { name = "Souv. Cuirass +1", priority = 4 }, --~ Enmity+20 DT-10 HP+171
		hands = { name = "Souv. Handsch. +1", priority = 6 }, --~ Enmity+9 HP+239 MDT-5
		legs = { name = "Souv. Diechlings +1", priority = 3 }, --~ Enmity+9 HP+162 DT-4
		feet = { name = "Souveran Schuhs +1", priority = 5 }, --~ Enmity+9 HP+227 PDT-5
		neck = "Moonlight Necklace", --~ Enmity+15
		waist = "Plat. Mog. Belt", --~ DT-3 HP+10
		left_ear = "Cryptic Earring", --~ Enmity+4 HP+40
		right_ear = { name = "Alabaster Earring", priority = 2 }, --~ DT-5 HP+100
		left_ring = "Murky Ring", --~ DT-10
		right_ring = { name = "Eihwaz Ring", priority = 1 }, --~ Enmity+5 HP+70
		back = "Solemnity Cape", --~ DT-4
	})

	-- ============================================================================
	-- JOB ABILITIES
	-- ============================================================================

	sets.Cover = { body = { name = "Cab. Surcoat +3", augments = { 'Enhances "Fealty" effect' } } }

	sets.JA = {}

	sets.JA["Invincible"] = set_combine(sets.Enmity, {
		legs = { name = "Cab. Breeches +3", augments = { 'Enhances "Invincible" effect' } },
	})

	sets.JA["Shield Bash"] = set_combine(sets.Enmity, {
		hands = { name = "Cab. Gauntlets +3", augments = { 'Enhances "Chivalry" effect' } },
	})

	sets.JA["Holy Circle"] = set_combine(sets.Enmity, {})

	sets.JA["Sentinel"] = set_combine(sets.Enmity, {
		feet = { name = "Cab. Leggings +3", augments = { 'Enhances "Guardian" effect' } },
	})

	sets.JA["Cover"] = set_combine(sets.Enmity, {})  -- Need AF head
	sets.JA["Provoke"] = set_combine(sets.Enmity, { goals = sets.Enmity.goals })

	sets.JA["Rampart"] = set_combine(sets.Enmity, {
		head = { name = "Cab. Coronet +3", augments = { 'Enhances "Iron Will" effect' } },
	})

	sets.JA["Divine Emblem"] = set_combine(sets.Enmity, {})
	sets.JA["Sepulcher"] = set_combine(sets.Enmity, {})
	sets.JA["Palisade"] = set_combine(sets.Enmity, {})
	sets.JA["Intervene"] = set_combine(sets.Enmity, {})

	sets.JA["Iron Will"] = set_combine(sets.Enmity, {
		head = { name = "Cab. Coronet +3", augments = { 'Enhances "Iron Will" effect' } },
	})

	sets.JA["Fealty"] = set_combine(sets.Enmity, {
		body = { name = "Cab. Surcoat +3", augments = { 'Enhances "Fealty" effect' } },
	})

	sets.JA["Chivalry"] = set_combine(sets.Enmity, {
		hands = { name = "Cab. Gauntlets +3", augments = { 'Enhances "Chivalry" effect' } },
	})

	sets.JA["Majesty"] = set_combine(sets.Enmity, {})
	sets.JA["Berserk"] = set_combine(sets.Enmity, {})
	sets.JA["Defender"] = set_combine(sets.Enmity, {})
	sets.JA["Aggressor"] = set_combine(sets.Enmity, {})

	--Custom sets for each jobsetup
	sets.Custom = {}

	-- ============================================================================
	-- WEAPON SKILLS
	-- ============================================================================

	--Default WS set base
	sets.WS = { --~ WSD+38 Acc+328 STR+190 Att+272 TP Bonus+250 DA+30 PDL+7 DT-46
		goals = { neck = "Fotia Gorget", left_ear = "Ishvara Earring", left_ring = "Epaminondas's Ring", right_ring = "Cornelia's Ring" },
		ammo = "Oshasha's Treatise", --~ WSD+3 Acc+5 Att+5
		head = "Nyame Helm", --~ WSD+7 Acc+47 Att+53 STR+26 DA+3 DT-7
		body = "Nyame Mail", --~ WSD+9 STR+42 Att+53 Acc+40 DA+5 DT-9
		hands = "Nyame Gauntlets", --~ WSD+7 Att+52 Acc+40 STR+17 DA+3 DT-7
		legs = "Sakpata's Cuisses", --~ STR+49 Acc+42 PDL+7 Att+44 DA+7 DT-9
		feet = "Sulev. Leggings +2", --~ WSD+7 Acc+42 Att+46 STR+29 DT-4
		neck = "Null Loop", --~ Acc+50 DT-5
		waist = "Sailfi Belt +1", --~ STR+15 DA+5 TA+2 Att+10
		left_ear = "Moonshade Earring", --~ TP Bonus+250 Acc+4
		right_ear = "Thrud Earring", --~ WSD+3 STR+10
		left_ring = "Beithir Ring", --~ WSD+2 STR+3
		right_ring = "Moonlight Ring", --~ Acc+8 Att+8 DT-5
		back = "Null Shawl", --~ Acc+50 DA+7
	}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}
	sets.WS.WSD = {}
	sets.WS.CRIT = {}

	--Sword WS
	sets.WS["Fast Blade"] = {}
	sets.WS["Burning Blade"] = {}
	sets.WS["Red Lotus Blade"] = {}
	sets.WS["Flat Blade"] = {}
	sets.WS["Shining Blade"] = {}
	sets.WS["Seraph Blade"] = {}
	sets.WS["Circle Blade"] = {}
	sets.WS["Spirits Within"] = {}
	sets.WS["Swift Blade"] = {}
	sets.WS["Vorpal Blade"] = {}
	sets.WS["Savage Blade"] = sets.WS.WSD
	sets.WS["Atonement"] = sets.Enmity
	sets.WS["Chant du Cygne"] = {}
	sets.WS["Requiescat"] = {}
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
		if buffactive['Rampart'] and (spell.type == 'WhiteMagic' or spell.type == 'BlueMagic') then
			equipSet = sets.Midcast.Rampart
		end
		if state.OffenseMode.value == 'MEVA' and not spell.name:contains('Cure') then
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
function buff_change_custom(name,gain)
	equipSet = {}

	if buffactive['Cover'] and gain then
		equipSet = sets.Cover
	end

	if name == "Rampart" and not gain then
		send_command('input /ap Rampart [OFF]')
	elseif name == "Sentinel" and not gain then
		send_command('input /p Sentinel [OFF]')
	elseif name == "Invincible" and not gain then
		send_command('input /p Invincible [OFF]')
	end

	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}
	 if buffactive['Cover'] then
		equipSet = sets.Cover
	 end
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
	if os.clock() - buff_time > Buff_Delay then
		local ja_recasts = windower.ffxi.get_ability_recasts()

		if player.sub_job == 'SAM' and player.sub_job_level > 24 then
			if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 and player.sub_job_level > 24 then
				buff = "Hasso"
			end
		end

		if player.sub_job == 'WAR' then
			if not buffactive['Berserk'] and ja_recasts[1] == 0 and player.sub_job_level > 14 then
				buff = "Berserk"
			end
			if not buffactive['Aggressor'] and ja_recasts[4] == 0 and player.sub_job_level > 44 then
				buff = "Aggressor"
			end
			if not buffactive['Warcry'] and ja_recasts[2] == 0 and player.sub_job_level > 34 then
				buff = "Warcry"
			end
		end

		if player.sub_job == 'RUN' then
			--Rune sets
			if Runes[state.JobMode2.value].Name ~= "None" and player.sub_job_level > 4 then
				if ja_recasts[92] == 0 and buffactive[Runes[state.JobMode2.value].Name] ~= 2 then
					buff = Runes[state.JobMode2.value].Name
					info(Runes[state.JobMode2.value].Description)
				end
			end
		end

		if not buffactive['Majesty'] and ja_recasts[150] == 0 and player.main_job_level > 69 then
			buff = "Majesty"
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
		if not buffactive['Enmity Boost'] and sp_recasts[476] == 0 and player.mp > 18 and player.main_job_level > 87 then
			buff = "Crusade"
		elseif not buffactive['Phalanx'] and sp_recasts[106] == 0 and player.mp > 21 and player.main_job_level > 76 then
			buff = "Phalanx"
		elseif not buffactive['Reprisal'] and sp_recasts[97] == 0 and player.mp > 25 and player.main_job_level > 60 then
			buff = "Reprisal"
		elseif not buffactive['Enlight'] and sp_recasts[274] == 0 and player.mp > 25 and player.main_job_level > 84 then
			buff = "Enlight II"
		end
		if player.sub_job == "BLU" then
			if not buffactive['Defense Boost'] and sp_recasts[547] == 0 and player.mp > 10 and player.sub_job_level > 8 then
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
		if (player.status == "Engaged" or windower.ffxi.get_player().target_locked) and state.JobMode.value == "ON" then
			local sp_recasts = windower.ffxi.get_spell_recasts()
			local ja_recasts = windower.ffxi.get_ability_recasts()
			if sp_recasts[112] == 0 and player.mp > 25 and player.main_job_level > 36 then
				buff = "Flash"
			elseif ja_recasts[46] == 0 and state.JobMode.value == "ON" and player.main_job_level > 14 then
				buff = "Shield Bash"
			elseif ja_recasts[159] == 0 and player.mp < 150 and player.tp > 2000 and state.JobMode.value == "ON" and player.main_job_level > 14 then
				buff = "Chivalry"
			elseif sp_recasts[840] == 0 and player.mp > 48 and player.sub_job == "RUN" and player.sub_job_level > 57 then
				buff = "Foil"
			end
		end
	end

	if buff ~= 'None' then
		tank_time = os.clock()
	end
	return buff
end

-- Function is called when the job lua is unloaded
function user_file_unload()

end

-- Fills gear you do not own yet, changes TP gear with haste and accuracy, shows what to get next (BestInSlot.lua)
include('BestInSlot')
