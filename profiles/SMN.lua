-- Starter profile for Summoner with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do avatars and blood pacts by itself, only with //ap pact.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Avatar's Favor", on = false},
        {name = "Elemental Siphon", on = false},
        {name = "Apogee", on = false, buff = 583},
        {name = "Mana Cede", on = false},
        {name = "Astral Flow", on = false, buff = 55},
        {name = "Astral Conduit", on = false, buff = 504},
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
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {["Staff"] = {"Garland of Bliss", "Oshala", "Retribution", "Shattersoul", "Full Swing"}, ["Club"] = {"Judgment", "True Strike"}},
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
        debuffs = {on = false, mpp = 40, hpp = 25, list = {}},
        burst = {on = false, count = 2, mpp = 20, list = {}},
    },
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Echo Drops", on = true, cures = {"Silence"}},
            {item = "Grape Daifuku", on = true, food = true},
        },
    },
}
