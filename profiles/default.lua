-- Used for any job without its own profile: weaponskills and chains only.
-- Copy WAR_SAM.lua to JOB_SUB.lua (for example RDM_NIN.lua) to add abilities for a job.
return {
    abilities = {},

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
    chase = false,             -- run to the target while engaged
}
