-- Starter profile for Ninja with any support job. Made by tools/starters.py. What you don't have is skipped.
-- AutoPilot doesn't do ninjutsu, except shadows and buffs.
-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.
return {
    abilities = {
        {name = "Innin", on = false, buff = 421, blocked_by = {420}},
        {name = "Yonin", on = false, buff = 420, blocked_by = {421}},
        {name = "Futae", on = false, buff = 441},
        {name = "Issekigan", on = false, buff = 484},
        {name = "Sange", on = false, buff = 352},
        {name = "Mikage", on = false, buff = 502},
    },
    support = {
        ["WAR"] = {
            {name = "Berserk", on = true, buff = 56, tp = 1000},
            {name = "Aggressor", on = true, buff = 58, tp = 1000},
            {name = "Warcry", on = true, buff = 68, tp = 1000, blocked_by = {460}},
        },
        ["DRG"] = {{name = "Jump", on = true, enemy = true, max_tp = 1000}, {name = "High Jump", on = true, enemy = true, max_tp = 1000}},
        ["DNC"] = {{name = "Haste Samba", on = true, buff = 370, tp = 350, blocked_by = {411}}},
        ["DRK"] = {{name = "Last Resort", on = true, buff = 64, tp = 1000}},
    },
    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ["Katana"] = {"Blade: Ten", "Blade: Shun", "Blade: Hi", "Blade: Metsu", "Blade: Kamu", "Zesho Meppo", "Blade: Ku", "Blade: Jin"},
            ["Sword"] = {"Savage Blade"},
            ["Dagger"] = {"Evisceration"},
            ["Great Katana"] = {"Tachi: Kasha", "Tachi: Gekko", "Tachi: Jinpu"},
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
    magic = {buffs = {on = false, mpp = 30, list = {{name = "Utsusemi", on = true, fight = true}}}},
    medicine = {
        on = false,
        rules = {
            {item = "Holy Water", on = true, cures = {"Doom"}},
            {item = "Remedy", on = true, cures = {"Paralysis"}},
            {item = "Grape Daifuku", on = true, food = true},
        },
    },
}
