-- Starter profile for Monk with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Impetus", on = true, buff = 461},
        {name = "Footwork", on = true, buff = 406, blocked_by = {461}},
        {name = "Focus", on = true, buff = 59},
        {name = "Dodge", on = false, buff = 60},
        {name = "Mantra", on = false, buff = 88},
        {name = "Boost", on = false, timing = "before_ws"},
        {name = "Formless Strikes", on = false, buff = 341},
        {name = "Perfect Counter", on = false, buff = 436},
        {name = "Counterstance", on = false, buff = 61},
        {name = "Hundred Fists", on = false, buff = 46},
        {name = "Inner Strength", on = false, buff = 491},
    },
    support = {
        ["WAR"] = {
            {name = "Berserk", on = true, buff = 56, tp = 1000},
            {name = "Aggressor", on = true, buff = 58, tp = 1000},
            {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        },
        ["DRG"] = {{name = "Jump", on = true, enemy = true, max_tp = 1000}, {name = "High Jump", on = true, enemy = true, max_tp = 1000}},
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Hand-to-Hand"] = {
                "Victory Smite", "Howling Fist", "Raging Fists", "Final Heaven", "Ascetic's Fury", "Maru Kala",
                "Shijin Spiral", "Tornado Kick", "Asuran Fists", "Dragon Kick",
            },
            ["Staff"] = {"Shell Crusher", "Shattersoul", "Retribution", "Full Swing"},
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
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Grape Daifuku", on = true, food = true},
        },
    },
}
