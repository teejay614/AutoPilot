-- Starter profile for Puppetmaster with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do picking maneuvers for your automaton.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Fire Maneuver", on = true, buff = 300, blocked_by = {299}},
        {name = "Wind Maneuver", on = true, buff = 302, blocked_by = {299}},
        {name = "Light Maneuver", on = true, buff = 306, blocked_by = {299}},
        {name = "Activate", on = false},
        {name = "Deploy", on = false, enemy = true},
        {name = "Deus Ex Automata", on = false},
        {name = "Cooldown", on = false},
        {name = "Repair", on = false},
        {name = "Maintenance", on = false},
        {name = "Role Reversal", on = false},
        {name = "Ventriloquy", on = false, enemy = true},
        {name = "Tactical Switch", on = false},
        {name = "Overdrive", on = false, buff = 166},
        {name = "Heady Artifice", on = false},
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
        prefer = {["Hand-to-Hand"] = {"Victory Smite", "Stringing Pummel", "Shijin Spiral", "Howling Fist", "Raging Fists", "Asuran Fists"}},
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
