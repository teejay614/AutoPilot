-- Starter profile for Blue Mage with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do blue magic, except cures.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Chain Affinity", on = false, buff = 164},
        {name = "Burst Affinity", on = false, buff = 165},
        {name = "Efflux", on = false, buff = 457},
        {name = "Diffusion", on = false, buff = 356},
        {name = "Convergence", on = false, buff = 355},
        {name = "Unbridled Learning", on = false, buff = 485},
        {name = "Azure Lore", on = false, buff = 163},
        {name = "Unbridled Wisdom", on = false, buff = 505},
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
            ["Sword"] = {"Expiacion", "Savage Blade", "Chant du Cygne", "Imperator", "Requiescat", "Vorpal Blade"},
            ["Club"] = {"Black Halo", "Judgment", "Realmrazer", "Hexa Strike", "True Strike"},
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
