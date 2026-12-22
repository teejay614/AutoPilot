-- Starter profile for Dark Knight with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Last Resort", on = true, buff = 64, tp = 1000},
        {name = "Scarlet Delirium", on = true, buff = 479},
        {name = "Diabolic Eye", on = false, buff = 346},
        {name = "Souleater", on = false, buff = 63, tp = 1000},
        {name = "Consume Mana", on = false, buff = 599, timing = "before_ws"},
        {name = "Arcane Circle", on = false, buff = 75},
        {name = "Arcane Crest", on = false, buff = 464, enemy = true},
        {name = "Weapon Bash", on = false, enemy = true},
        {name = "Dark Seal", on = false, buff = 345},
        {name = "Nether Void", on = false, buff = 439},
        {name = "Blood Weapon", on = false, buff = 51},
        {name = "Soul Enslavement", on = false, buff = 497},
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
        ["DRG"] = {{name = "Jump", on = true, enemy = true, max_tp = 1000}, {name = "High Jump", on = true, enemy = true, max_tp = 1000}},
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Great Sword"] = {"Torcleaver", "Fimbulvetr", "Resolution", "Scourge", "Ground Strike", "Spinning Slash"},
            ["Scythe"] = {"Cross Reaper", "Origin", "Insurgency", "Quietus", "Catastrophe", "Entropy", "Guillotine", "Spiral Hell"},
            ["Axe"] = {"Decimation", "Ruinator", "Mistral Axe", "Calamity", "Rampage"},
            ["Great Axe"] = {"Upheaval", "Full Break", "Steel Cyclone", "Raging Rush"},
            ["Sword"] = {"Savage Blade", "Vorpal Blade"},
            ["Club"] = {"Judgment"},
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
        cures = {on = false, hpp = 75, danger = 40},
        removal = {on = false},
        raise = {on = false},
        buffs = {
            on = false,
            mpp = 30,
            list = {
                {name = "Endark", on = true, fight = true},
                {name = "Drain II", on = true},
                {name = "Absorb-STR", on = true},
                {name = "Absorb-ACC", on = true},
                {name = "Dread Spikes", on = true, fight = true},
            },
        },
        helpers = {on = false, list = {}},
        debuffs = {on = false, mpp = 40, hpp = 25, list = {}},
        burst = {on = false, count = 2, mpp = 20, list = {}},
    },
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Grape Daifuku", on = true, food = true},
        },
    },
}
