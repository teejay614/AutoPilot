-- Starter profile for Geomancer with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Blaze of Glory", on = false, buff = 569},
        {name = "Life Cycle", on = false},
        {name = "Ecliptic Attrition", on = false},
        {name = "Lasting Emanation", on = false},
        {name = "Dematerialize", on = false, buff = 518},
        {name = "Collimated Fervor", on = false, buff = 517},
        {name = "Radial Arcana", on = false},
        {name = "Full Circle", on = false},
        {name = "Bolster", on = false, buff = 513},
    },
    support = {},
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Club"] = {"Judgment", "Black Halo", "Hexa Strike", "Realmrazer", "Exudation", "True Strike"},
            ["Staff"] = {"Shattersoul", "Retribution", "Full Swing"},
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
                {name = "Reraise", on = true},
                {name = "Haste", on = true, me = true},
                {name = "Refresh", on = true, me = true},
                {name = "Protect", on = true, me = true},
                {name = "Shell", on = true, me = true},
                {name = "Stoneskin", on = true},
                {name = "Blink", on = true},
                {name = "Aquaveil", on = true},
            },
        },
        helpers = {
            on = false,
            list = {"Accession", "Addendum: White", "Afflatus Solace", "Divine Caress", "Divine Seal", "Light Arts", "Sublimation"},
        },
        debuffs = {on = false, mpp = 40, hpp = 25, list = {{name = "Dia", on = true}, {name = "Slow", on = true}, {name = "Paralyze", on = true}}},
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
        geo = {on = false, indi = "Fury", geo = "Frailty"},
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
