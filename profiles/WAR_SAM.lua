-- Warrior / Samurai. Edit freely, then type //ap reload in game.
--
-- Abilities are checked from the top down; the first one that is ready gets used.
--   on        starting on/off state (the app and //ap ja change it, and that is remembered)
--   buff      buff id it gives, so it is not used while already up
--   tp        only use at or above this TP        max_tp  only use below this TP
--   when      'always' = also outside combat (never in town). Leave out = only while engaged
--   timing    'before_ws' = right before a weaponskill
--   chain_only = only when another chain step follows and you have 2000+ TP
--   fuel      = in 3+ step chain modes, hold it until the chain has started
--   enemy     = used on your target               blocked_by  skip while one of these buffs is up
return {
    abilities = {
        {name = 'Hasso',             on = true,  buff = 353, blocked_by = {354}}, -- 354 = Seigan
        {name = 'Meditate',          on = true,  max_tp = 2000, when = 'always', fuel = true},

        {name = 'Berserk',           on = true,  buff = 56,  tp = 1000},
        {name = 'Aggressor',         on = true,  buff = 58,  tp = 1000},
        {name = 'Warcry',            on = true,  buff = 68,  tp = 1000, blocked_by = {460}}, -- not over Blood Rage
        {name = 'Blood Rage',        on = true,  buff = 460, tp = 1000, blocked_by = {68}},  -- not over Warcry
        {name = 'Retaliation',       on = true,  buff = 405},
        {name = 'Restraint',         on = true,  buff = 435},
        {name = 'Tomahawk',          on = false, tp = 1000, enemy = true}, -- needs Throwing Tomahawks

        {name = "Warrior's Charge",  on = true,  buff = 340, timing = 'before_ws'},
        {name = 'Sekkanoki',         on = true,  buff = 408, timing = 'before_ws', chain_only = true},

        {name = 'Mighty Strikes',    on = false, buff = 44,  tp = 1000},
        {name = 'Brazen Rush',       on = false, buff = 490, tp = 1000},
        {name = 'Provoke',           on = false, enemy = true},
    },

    ws = {
        on = true,
        tp = 1000,             -- weaponskill at this TP
        -- Favourites per weapon type, best first. Chains may also use others that are not in `avoid`.
        prefer = {
            ['Great Axe'] = {"Upheaval", "Ukko's Fury", "King's Justice", "Full Break", "Steel Cyclone"},
            ['Polearm']   = {"Impulse Drive", "Stardiver"},
            ['Sword']     = {"Savage Blade"},
            ['Axe']       = {"Decimation", "Ruinator", "Cloudsplitter"},
            ['Dagger']    = {"Aeolian Edge", "Evisceration"},
        },
        -- GearSwap weapon modes that should change the favourites.
        prefer_by_mode = {
            ['Ukonvasara'] = {"Ukko's Fury", "Upheaval", "King's Justice", "Full Break"},
        },
        -- Area weaponskills: never picked on their own, because they can pull extra enemies.
        avoid = {"Fell Cleave", "Circle Blade", "Cyclone", "Sonic Thrust"},
    },

    chain = {
        mode = 'auto',         -- 'off', 'auto' (close any chain you can) or 2 to 6 steps
        start_tp = 2000,       -- 3+ step chains open at this TP, so Sekkanoki covers step 2
    },

    -- Optional: swap GearSwap to a safer mode when hurt, and back again after.
    low_hp = {on = false, hpp = 50, restore = 80, mode = 'DT'},

    -- Where to stand. Distances are yalms from the enemy's edge. engage: 'off', 'target' or 'party' (see the README).
    move = {run = false, far = 2.5, near = 0, side = 'any', face = false, engage = 'off'},
    -- Trusts and medicine are easiest to set up with //ap ui.
    trusts = {on = false, list = {}},
    medicine = {on = false, rules = {}},
}
