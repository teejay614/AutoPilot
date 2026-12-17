-- Starter profile for White Mage with any support job. Made by tools/starters.py. What you don't have is skipped.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {},
    support = {},
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Club"] = {"Black Halo", "Hexa Strike", "Realmrazer", "Judgment", "True Strike"},
            ["Staff"] = {"Shattersoul", "Retribution", "Full Swing"},
        },
        prefer_by_mode = {["Seraph Strike"] = {"Seraph Strike"}},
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
        cures = {on = false, hpp = 75, danger = 40, group = true, group_hpp = 80, group_count = 3},
        who = {me = true, players = true, trusts = true, alliance = true},
        removal = {on = false},
        raise = {on = false, mpp = 30, list = {"Arise", "Raise III"}},
        buffs = {
            on = false,
            mpp = 30,
            list = {
                {name = "Reraise", on = true},
                {name = "Haste", on = true, me = true},
                {name = "Protect", on = true, me = true},
                {name = "Shell", on = true, me = true},
                {name = "Regen", on = true, me = true, fight = true, accession = true},
                {name = "Blink", on = true, accession = true},
                {name = "Klimaform", on = true},
                {name = "Aquaveil", on = true, accession = true},
                {name = "Stoneskin", on = true, accession = true},
                {name = "Auspice", on = true, fight = true},
                {name = "Boost-STR", on = true, fight = true},
                {name = "Ice Spikes", on = true},
                {name = "Barfira", on = true},
                {name = "Barsleepra", on = true},
                {name = "Aurorastorm", on = true, me = true, accession = true},
            },
        },
        helpers = {
            on = false,
            list = {
                "Accession", "Addendum: White", "Afflatus Solace", "Devotion", "Divine Caress", "Divine Seal", "Light Arts",
                "Martyr", "Sublimation",
            },
        },
        debuffs = {
            on = false,
            mpp = 40,
            hpp = 25,
            list = {{name = "Dia", on = true}, {name = "Slow", on = true}, {name = "Paralyze", on = true}, {name = "Addle", on = true}},
        },
        burst = {on = false, count = 3, mpp = 20, list = {{name = "Holy", on = true}, {name = "Banish", on = true}}},
    },
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Echo Drops", on = true, cures = {"Silence"}},
            {item = "Pear Crepe", on = true, food = true},
        },
    },
    priority = {order = {"cures", "abilities", "removal", "burst", "buffs", "raise", "medicine", "trusts", "weaponskills", "debuffs"}},
}
