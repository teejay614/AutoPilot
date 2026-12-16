-- Starter profile for Samurai with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Hasso", on = true, buff = 353, blocked_by = {354}},
        {name = "Meditate", on = true, max_tp = 2000, when = "always", fuel = true},
        {name = "Sekkanoki", on = true, buff = 408, timing = "before_ws", chain_only = true},
        {name = "Hagakure", on = true, buff = 483, timing = "before_ws"},
        {name = "Seigan", on = false, buff = 354, blocked_by = {353}},
        {name = "Third Eye", on = false, buff = 67},
        {name = "Sengikori", on = false, buff = 440},
        {name = "Konzen-ittai", on = false, enemy = true},
        {name = "Hamanoha", on = false, buff = 465, enemy = true},
        {name = "Warding Circle", on = false, buff = 117},
        {name = "Shikikoyo", on = false},
        {name = "Blade Bash", on = false, enemy = true},
        {name = "Meikyo Shisui", on = false, buff = 54},
        {name = "Yaegasumi", on = false, buff = 501},
    },
    support = {
        ["WAR"] = {
            {name = "Berserk", on = true, buff = 56, tp = 1000},
            {name = "Aggressor", on = true, buff = 58, tp = 1000},
            {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        },
        ["DRG"] = {{name = "Jump", on = true, enemy = true, max_tp = 1000}, {name = "High Jump", on = true, enemy = true, max_tp = 1000}},
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
        ["DRK"] = {{name = "Last Resort", on = true, buff = 64, tp = 1000}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Great Katana"] = {
                "Tachi: Fudo", "Tachi: Shoha", "Tachi: Mumei", "Tachi: Kasha", "Tachi: Gekko", "Tachi: Rana",
                "Tachi: Yukikaze", "Tachi: Jinpu",
            },
            ["Polearm"] = {"Impulse Drive", "Stardiver", "Wheeling Thrust", "Penta Thrust"},
            ["Sword"] = {"Savage Blade"},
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
