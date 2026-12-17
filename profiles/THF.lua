-- Starter profile for Thief with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Conspirator", on = true, buff = 462},
        {name = "Feint", on = true, buff = 343},
        {name = "Bully", on = true, enemy = true},
        {name = "Sneak Attack", on = true, buff = 65, timing = "before_ws", blocked_by = {87}},
        {name = "Trick Attack", on = true, buff = 87, timing = "before_ws", blocked_by = {65}},
        {name = "Assassin's Charge", on = false, buff = 342, timing = "before_ws"},
        {name = "Mug", on = false, enemy = true},
        {name = "Despoil", on = false, enemy = true},
        {name = "Steal", on = false, enemy = true},
        {name = "Accomplice", on = false},
        {name = "Collaborator", on = false},
        {name = "Perfect Dodge", on = false, buff = 49},
        {name = "Larceny", on = false, enemy = true},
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
            ["Dagger"] = {
                "Rudra's Storm", "Ruthless Stroke", "Mandalic Stab", "Shark Bite", "Evisceration", "Mercy Stroke",
                "Exenterator", "Dancing Edge",
            },
            ["Sword"] = {"Savage Blade"},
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
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Grape Daifuku", on = true, food = true},
        },
    },
}
