-- Starter profile for Red Mage with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Composure", on = true, buff = 419, when = "always"},
        {name = "Saboteur", on = false, buff = 454},
        {name = "Convert", on = false},
        {name = "Spontaneity", on = false, buff = 230},
        {name = "Chainspell", on = false, buff = 48},
        {name = "Stymie", on = false, buff = 494},
    },
    support = {
        ["WAR"] = {
            {name = "Berserk", on = true, buff = 56, tp = 1000},
            {name = "Aggressor", on = true, buff = 58, tp = 1000},
            {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        },
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Sword"] = {
                "Savage Blade", "Chant du Cygne", "Death Blossom", "Knights of Round", "Imperator", "Seraph Blade",
                "Requiescat", "Vorpal Blade",
            },
            ["Dagger"] = {"Evisceration", "Mercy Stroke", "Exenterator"},
            ["Club"] = {"Black Halo", "Judgment", "True Strike"},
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
        cures = {on = false, hpp = 75, danger = 40},
        removal = {on = false},
        raise = {on = false},
        buffs = {
            on = false,
            mpp = 30,
            list = {
                {name = "Haste", on = true, me = true, everyone = true},
                {name = "Refresh", on = true, me = true},
                {name = "Phalanx", on = true},
                {name = "Temper", on = true, fight = true},
                {name = "Boost-STR", on = true, fight = true},
                {name = "Enblizzard", on = true, fight = true},
                {name = "Protect", on = true, me = true},
                {name = "Shell", on = true, me = true},
                {name = "Stoneskin", on = true},
                {name = "Aquaveil", on = true},
                {name = "Blink", on = true},
            },
        },
        helpers = {
            on = false,
            list = {"Accession", "Addendum: White", "Afflatus Solace", "Divine Caress", "Divine Seal", "Light Arts", "Sublimation"},
        },
        debuffs = {
            on = false,
            mpp = 40,
            hpp = 25,
            list = {
                {name = "Dia", on = true},
                {name = "Frazzle", on = true},
                {name = "Distract", on = true},
                {name = "Slow", on = true},
                {name = "Paralyze", on = true},
                {name = "Blind", on = true},
                {name = "Addle", on = true},
            },
        },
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
