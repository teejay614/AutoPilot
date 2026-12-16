-- Starter profile for Warrior with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Berserk", on = true, buff = 56, tp = 1000},
        {name = "Aggressor", on = true, buff = 58, tp = 1000},
        {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        {name = "Blood Rage", on = true, buff = 460, tp = 1000, blocked_by = {68}},
        {name = "Retaliation", on = true, buff = 405},
        {name = "Restraint", on = true, buff = 435},
        {name = "Warrior's Charge", on = true, buff = 340, timing = "before_ws"},
        {name = "Tomahawk", on = false, enemy = true, tp = 1000},
        {name = "Mighty Strikes", on = false, buff = 44, tp = 1000},
        {name = "Brazen Rush", on = false, buff = 490, tp = 1000},
        {name = "Provoke", on = false, enemy = true},
        {name = "Defender", on = false, buff = 57},
    },
    support = {
        ["SAM"] = {
            {name = "Hasso", on = true, buff = 353, blocked_by = {354}},
            {name = "Meditate", on = true, max_tp = 2000, when = "always", fuel = true},
            {name = "Sekkanoki", on = true, buff = 408, timing = "before_ws", chain_only = true},
        },
        ["DRG"] = {{name = "Jump", on = true, enemy = true, max_tp = 1000}, {name = "High Jump", on = true, enemy = true, max_tp = 1000}},
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
        ["DRK"] = {{name = "Last Resort", on = true, buff = 64, tp = 1000}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Great Axe"] = {"Upheaval", "Ukko's Fury", "Disaster", "King's Justice", "Full Break", "Steel Cyclone", "Raging Rush"},
            ["Great Sword"] = {"Resolution", "Fimbulvetr", "Ground Strike", "Spinning Slash"},
            ["Sword"] = {"Savage Blade", "Vorpal Blade"},
            ["Axe"] = {"Decimation", "Ruinator", "Mistral Axe", "Calamity", "Rampage"},
            ["Polearm"] = {"Impulse Drive", "Stardiver", "Wheeling Thrust", "Penta Thrust"},
            ["Club"] = {"Judgment", "Black Halo", "True Strike"},
            ["Dagger"] = {"Evisceration"},
            ["Scythe"] = {"Guillotine", "Spiral Hell", "Vorpal Scythe"},
            ["Staff"] = {"Shattersoul", "Retribution", "Full Swing"},
        },
        prefer_by_mode = {["Ukonvasara"] = {"Ukko's Fury", "Upheaval", "King's Justice", "Full Break"}},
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
