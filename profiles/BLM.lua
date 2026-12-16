-- Starter profile for Black Mage with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Dark Arts", on = true, buff = 359, when = "always", blocked_by = {358, 401, 402}},
        {name = "Elemental Seal", on = false, buff = 79},
        {name = "Mana Wall", on = false, buff = 437},
        {name = "Manawell", on = false, buff = 229},
        {name = "Cascade", on = false, buff = 598},
        {name = "Enmity Douse", on = false, enemy = true},
        {name = "Manafont", on = false, buff = 47},
        {name = "Subtle Sorcery", on = false, buff = 493},
    },
    support = {},
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Staff"] = {"Vidohunir", "Shattersoul", "Retribution", "Full Swing"},
            ["Club"] = {"Judgment", "True Strike"},
            ["Scythe"] = {"Spiral Hell", "Vorpal Scythe"},
            ["Dagger"] = {"Evisceration"},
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
                {name = "Haste", on = true, me = true},
                {name = "Klimaform", on = true},
                {name = "Stoneskin", on = true},
                {name = "Blink", on = true},
                {name = "Aquaveil", on = true},
            },
        },
        helpers = {on = false, list = {"Sublimation"}},
        debuffs = {on = false, mpp = 40, hpp = 25, list = {}},
        burst = {
            on = false,
            count = 2,
            mpp = 20,
            list = {
                {name = "Thunder", on = true},
                {name = "Blizzard", on = true},
                {name = "Fire", on = true},
                {name = "Aero", on = true},
                {name = "Water", on = true},
                {name = "Stone", on = true},
                {name = "Comet", on = true},
            },
        },
    },
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Echo Drops", on = true, cures = {"Silence"}},
            {item = "Tropical Crepe", on = true, food = true},
        },
    },
}
