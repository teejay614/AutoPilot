-- Starter profile for Rune Fencer with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do picking runes for the enemy, so set them yourself.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Swordplay", on = true, buff = 532},
        {name = "Battuta", on = true, buff = 570},
        {name = "Vallation", on = false, buff = 531},
        {name = "Valiance", on = false, buff = 535},
        {name = "Pflug", on = false, buff = 533},
        {name = "Liement", on = false, buff = 537},
        {name = "Embolden", on = false, buff = 534},
        {name = "Vivacious Pulse", on = false},
        {name = "Gambit", on = false, buff = 536, enemy = true},
        {name = "Rayke", on = false, buff = 571, enemy = true},
        {name = "One for All", on = false, buff = 152},
        {name = "Elemental Sforzo", on = false, buff = 522},
        {name = "Odyllic Subterfuge", on = false, buff = 509, enemy = true},
    },
    support = {
        ["WAR"] = {{name = "Provoke", on = true, enemy = true}},
        ["SAM"] = {
            {name = "Hasso", on = true, buff = 353, blocked_by = {354}},
            {name = "Meditate", on = true, max_tp = 2000, when = "always", fuel = true},
            {name = "Sekkanoki", on = true, buff = 408, timing = "before_ws", chain_only = true},
        },
        ["DRK"] = {{name = "Last Resort", on = true, buff = 64, tp = 1000}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Great Sword"] = {"Dimidiation", "Resolution", "Fimbulvetr", "Ground Strike", "Spinning Slash"},
            ["Sword"] = {"Savage Blade", "Requiescat", "Vorpal Blade"},
            ["Great Axe"] = {"Upheaval", "Full Break", "Steel Cyclone", "Raging Rush"},
            ["Axe"] = {"Decimation", "Ruinator"},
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
                {name = "Crusade", on = true},
                {name = "Phalanx", on = true},
                {name = "Temper", on = true, fight = true},
                {name = "Refresh", on = true, me = true},
                {name = "Regen", on = true, me = true, fight = true},
                {name = "Protect", on = true, me = true},
                {name = "Shell", on = true, me = true},
                {name = "Stoneskin", on = true},
                {name = "Aquaveil", on = true},
                {name = "Shock Spikes", on = true},
            },
        },
        helpers = {
            on = false,
            list = {"Accession", "Addendum: White", "Afflatus Solace", "Divine Caress", "Divine Seal", "Light Arts", "Sublimation"},
        },
        debuffs = {on = false, mpp = 40, hpp = 25, list = {}},
        burst = {on = false, count = 2, mpp = 20, list = {}},
        runes = {on = false, list = {"Tenebrae", "Tenebrae", "Tenebrae"}},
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
