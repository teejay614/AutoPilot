-- White Mage with any support job. What your jobs can't cast is skipped. Edit freely, then type //ap reload in game.
-- Cures, status removal, buffs and medicine are filled in but switched off: turn them on with //ap ui (Healing, Buffs and Medicine pages),
-- or //ap cure on, //ap status on, //ap buff on, //ap raise on, //ap debuff on, //ap burst on, //ap helper on and //ap med on.
return {
    abilities = {},

    ws = {
        on = true,
        tp = 1000,
        prefer = {
            ['Club']  = {"Black Halo", "Hexa Strike", "Realmrazer"},
            ['Staff'] = {"Shattersoul"},
        },
        prefer_by_mode = {
            ['Seraph Strike'] = {"Seraph Strike"},
        },
        avoid = {"Earth Crusher", "Cataclysm"}, -- area weaponskills can pull extra enemies
    },

    chain = {mode = 'auto', start_tp = 2000},
    low_hp = {on = false, hpp = 50, restore = 80, mode = 'DT'},

    magic = {
        -- Cure people below hpp. Below danger they come before Curaga and get Divine Seal.
        cures = {on = false, hpp = 75, danger = 40, group = true, group_hpp = 80, group_count = 3},
        who = {me = true, players = true, trusts = true, alliance = true},
        removal = {on = false}, -- in the usual order, Doom first. See tools/spells.py
        buffs = {on = false, mpp = 30, list = { -- the first one missing is cast first
            {name = 'Reraise', on = true},
            {name = 'Haste', on = true, me = true},
            {name = 'Shell', on = true, me = true},
            {name = 'Regen', on = true, me = true, fight = true, accession = true},
            {name = 'Blink', on = true, accession = true},
            {name = 'Klimaform', on = true},
            {name = 'Aquaveil', on = true, accession = true},
            {name = 'Stoneskin', on = true, accession = true},
            {name = 'Auspice', on = true, fight = true},
            {name = 'Boost-STR', on = true, fight = true},
            {name = 'Ice Spikes', on = true},
            {name = 'Barfira', on = true},
            {name = 'Barsleepra', on = true},
            {name = 'Aurorastorm', on = true, me = true, accession = true},
        }},
        helpers = {on = false, list = {'Accession', 'Addendum: White', 'Afflatus Solace', 'Devotion', 'Divine Caress', 'Light Arts', 'Martyr', 'Sublimation'}},
        burst = {on = false, count = 3, mpp = 20, debuffs = false, list = {{name = 'Holy', on = true}, {name = 'Banish', on = true}}},
        debuffs = {on = false, mpp = 40, hpp = 25, list = {{name = 'Dia', on = true}, {name = 'Slow', on = true}, {name = 'Paralyze', on = true}, {name = 'Addle', on = true}}},
        raise = {on = false, mpp = 30, list = {'Arise', 'Raise III'}}, -- the strongest one that is ready
    },

    medicine = {on = false, rules = {
        {item = 'Holy Water', on = true, cures = {'Doom'}},
        {item = 'Echo Drops', on = true, cures = {'Silence'}},
        {item = 'Pear Crepe', on = true, food = true},
    }},

    priority = {order = {'cures', 'abilities', 'removal', 'burst', 'buffs', 'raise', 'medicine', 'trusts', 'weaponskills', 'debuffs'}},
}
