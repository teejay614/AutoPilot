-- Starter profile for Paladin with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Majesty", on = true, buff = 621},
        {name = "Sentinel", on = false, buff = 62},
        {name = "Rampart", on = false, buff = 93},
        {name = "Palisade", on = false, buff = 478},
        {name = "Divine Emblem", on = false, buff = 438},
        {name = "Chivalry", on = false},
        {name = "Shield Bash", on = false, enemy = true},
        {name = "Fealty", on = false, buff = 344},
        {name = "Holy Circle", on = false, buff = 74},
        {name = "Sepulcher", on = false, buff = 463, enemy = true},
        {name = "Invincible", on = false, buff = 50},
        {name = "Intervene", on = false, buff = 496, enemy = true},
    },
    support = {["WAR"] = {{name = "Provoke", on = true, enemy = true}}},
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Sword"] = {"Savage Blade", "Knights of Round", "Atonement", "Chant du Cygne", "Requiescat", "Swift Blade", "Vorpal Blade"},
            ["Great Sword"] = {"Torcleaver", "Resolution", "Fimbulvetr", "Ground Strike", "Spinning Slash"},
            ["Club"] = {"Black Halo", "Judgment", "Realmrazer"},
            ["Polearm"] = {"Impulse Drive", "Stardiver"},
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
    magic = {
        cures = {on = false, hpp = 60, danger = 40},
        removal = {on = false},
        raise = {on = false},
        buffs = {
            on = false,
            mpp = 30,
            list = {
                {name = "Crusade", on = true},
                {name = "Phalanx", on = true},
                {name = "Protect", on = true, me = true},
                {name = "Shell", on = true, me = true},
                {name = "Reraise", on = true},
            },
        },
        helpers = {
            on = false,
            list = {"Accession", "Addendum: White", "Afflatus Solace", "Divine Caress", "Divine Seal", "Light Arts", "Sublimation"},
        },
        debuffs = {on = false, mpp = 40, hpp = 25, list = {}},
        burst = {on = false, count = 2, mpp = 20, list = {}},
    },
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Echo Drops", on = true, cures = {"Silence"}},
            {item = "Miso Ramen", on = true, food = true},
        },
    },
}
