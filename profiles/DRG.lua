-- Starter profile for Dragoon with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Spirit Jump", on = true, enemy = true, max_tp = 1000},
        {name = "Soul Jump", on = true, enemy = true, max_tp = 1000},
        {name = "Jump", on = true, enemy = true, max_tp = 1000},
        {name = "High Jump", on = true, enemy = true, max_tp = 1000},
        {name = "Angon", on = false, enemy = true},
        {name = "Dragon Breaker", on = false, buff = 466, enemy = true},
        {name = "Super Jump", on = false, enemy = true},
        {name = "Spirit Link", on = false},
        {name = "Spirit Bond", on = false},
        {name = "Ancient Circle", on = false, buff = 118},
        {name = "Call Wyvern", on = false},
        {name = "Steady Wing", on = false},
        {name = "Spirit Surge", on = false, buff = 126},
        {name = "Fly High", on = false, buff = 503},
    },
    support = {
        ["SAM"] = {
            {name = "Hasso", on = true, buff = 353, blocked_by = {354}},
            {name = "Meditate", on = true, max_tp = 2000, when = "always", fuel = true},
            {name = "Sekkanoki", on = true, buff = 408, timing = "before_ws", chain_only = true},
        },
        ["WAR"] = {
            {name = "Berserk", on = true, buff = 56, tp = 1000},
            {name = "Aggressor", on = true, buff = 58, tp = 1000},
            {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        },
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
        ["DRK"] = {{name = "Last Resort", on = true, buff = 64, tp = 1000}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Polearm"] = {"Stardiver", "Drakesbane", "Camlann's Torment", "Diarmuid", "Impulse Drive", "Geirskogul", "Wheeling Thrust", "Penta Thrust"},
            ["Sword"] = {"Savage Blade"},
            ["Staff"] = {"Shattersoul", "Retribution", "Full Swing"},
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
