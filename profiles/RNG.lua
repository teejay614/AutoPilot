-- Starter profile for Ranger with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do shooting.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Velocity Shot", on = true, buff = 371},
        {name = "Double Shot", on = true, buff = 433},
        {name = "Hover Shot", on = false},
        {name = "Sharpshot", on = false, buff = 72},
        {name = "Barrage", on = false, buff = 73},
        {name = "Decoy Shot", on = false, buff = 482},
        {name = "Bounty Shot", on = false, enemy = true},
        {name = "Camouflage", on = false},
        {name = "Overkill", on = false, buff = 500},
        {name = "Eagle Eye Shot", on = false, enemy = true},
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
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Dagger"] = {
                "Last Stand", "Jishnu's Radiance", "Trueflight", "Wildfire", "Coronach", "Namas Arrow", "Detonator",
                "Empyreal Arrow", "Evisceration",
            },
            ["Axe"] = {
                "Last Stand", "Jishnu's Radiance", "Trueflight", "Wildfire", "Coronach", "Namas Arrow", "Detonator",
                "Empyreal Arrow", "Decimation",
            },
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
