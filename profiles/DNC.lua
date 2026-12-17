-- Starter profile for Dancer with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do flourishes, except Reverse Flourish.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}},
        {name = "Saber Dance", on = false, buff = 410, blocked_by = {411}},
        {name = "Fan Dance", on = false, buff = 411, blocked_by = {410}},
        {name = "Box Step", on = false, buff = 391, enemy = true},
        {name = "Quickstep", on = false, buff = 386, enemy = true},
        {name = "Feather Step", on = false, buff = 448, enemy = true},
        {name = "Presto", on = false, buff = 442},
        {name = "No Foot Rise", on = false},
        {name = "Reverse Flourish", on = false},
        {name = "Trance", on = false, buff = 376},
        {name = "Grand Pas", on = false, buff = 507},
    },
    support = {
        ["WAR"] = {
            {name = "Berserk", on = true, buff = 56, tp = 1000},
            {name = "Aggressor", on = true, buff = 58, tp = 1000},
            {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        },
        ["SAM"] = {
            {name = "Hasso", on = true, buff = 353, blocked_by = {354}},
            {name = "Meditate", on = true, max_tp = 2000, when = "always", fuel = true},
            {name = "Sekkanoki", on = true, buff = 408, timing = "before_ws", chain_only = true},
        },
        ["DRG"] = {{name = "Jump", on = true, enemy = true, max_tp = 1000}, {name = "High Jump", on = true, enemy = true, max_tp = 1000}},
        ["DRK"] = {{name = "Last Resort", on = true, buff = 64, tp = 1000}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Dagger"] = {
                "Rudra's Storm", "Pyrrhic Kleos", "Ruthless Stroke", "Evisceration", "Mercy Stroke", "Exenterator",
                "Shark Bite", "Dancing Edge",
            },
            ["Hand-to-Hand"] = {"Asuran Fists", "Raging Fists"},
        },
        prefer_by_mode = {},
        avoid = {
            "Cyclone", "Aeolian Edge", "Circle Blade", "Shockwave", "Fell Cleave", "Spinning Scythe", "Sonic Thrust",
            "Spinning Attack", "Earth Crusher", "Cataclysm", "Flaming Arrow", "Piercing Arrow", "Dulling Arrow",
            "Sidewinder", "Blast Arrow", "Arching Arrow", "Empyreal Arrow", "Namas Arrow", "Refulgent Arrow",
            "Jishnu's Radiance", "Apex Arrow", "Sarv", "Hot Shot", "Split Shot", "Sniper Shot", "Slug Shot", "Blast Shot",
            "Heavy Shot", "Detonator", "Coronach", "Trueflight", "Leaden Salute", "Numbing Shot", "Wildfire", "Last Stand",
            "Terminus",
        },
    },
    chain = {mode = "auto", start_tp = 2000},
    low_hp = {on = false, hpp = 50, restore = 80, mode = "DT"},
    magic = {waltz = {on = true}},
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Grape Daifuku", on = true, food = true},
        },
    },
}
