-- Idle sets in //ap fit and //ap best: Regain, and the Shneddick Ring that is on whenever you don't fight.
-- These are apart from test_fit.lua as each looks through a whole job, and that file takes long enough.
start_addon()
local fit = require('lib/gearfit')

local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
local function wait_till_done(seconds)
    local till = game.clock + (seconds or 400)
    while fit.state().busy and game.clock < till do play(0.5) end
    same(fit.state().busy, nil, 'still busy')
end

-- The WAR file's own weaponskill gear, with a plain piece on the hands. 20 pieces or more, or it waits for your bags.
for i, name in ipairs({'Chango', 'Utu Grip', 'Knobkierrie', 'Nyame Helm', 'Nyame Mail', 'Nyame Gauntlets', 'Nyame Flanchard', 'Nyame Sollerets', "Sakpata's Helm", "Sakpata's Plate",
    "Sakpata's Gauntlets", "Sakpata's Cuisses", "Sakpata's Leggings", 'War. Beads +2', 'Sailfi Belt +1', 'Moonshade Earring', 'Thrud Earring', 'Niqmaddu Ring', 'Regal Ring', 'Null Shawl',
    'Loricate Torque +1', 'Defending Ring'}) do put('wardrobe', i, name) end
put('wardrobe2', 1, 'Boii Mufflers +3')
put('wardrobe2', 2, 'Bronze Cap')
put('safe', 1, 'Boii Calligae +3')

test('Regain counts in an idle set at the damage taken cap: the medal for a citizen of Bastok, and the choker for others', function()
    for at, name in ipairs({'Rep. Plat. Medal', 'Bathy Choker +1', 'Murky Ring'}) do put('wardrobe3', at, name) end
    local function idle_neck(nation)
        game.player.nation = nation
        ap('best war')
        wait_till_done()
        for _, r in ipairs(fit.state().best.jobs[1].rows) do
            if r.label == 'Idle' then for _, g in ipairs(r.gear) do if g.slot == 'neck' then return g.name end end end
        end
    end
    local bastok, sandoria = idle_neck(1), idle_neck(0)
    game.items.wardrobe3 = {}
    same(bastok, 'Rep. Plat. Medal', 'a citizen of Bastok')
    same(sandoria, 'Bathy Choker +1', "a citizen of San d'Oria")
end)

test('an idle set reaches the damage taken cap with the Shneddick Ring on, as that is what you stand in', function()
    for at, name in ipairs({'Shneddick Ring', 'Murky Ring', 'Alabaster Earring'}) do put('wardrobe3', at, name) end -- and the Defending Ring from above
    local function best()
        local report
        check(not fit.start('WAR', function(r) report = r end, error, true))
        wait_till_done()
        local out = {}
        for _, r in ipairs(report.jobs[1].rows) do
            for _, s in ipairs(r.sets) do
                if s.name == 'Idle' or s.name == 'Idle.Resting' then
                    out[s.name] = {pdt = r.pdt, was = s.was_pdt, row = r}
                    for _, g in ipairs(r.gear) do out[s.name][g.slot] = g.name end
                end
            end
        end
        return out
    end
    put('safe2', 62, 'Stikini Ring +1')
    local with = best()
    game.items.safe2[62] = nil
    put('wardrobe3', 1, 'Bronze Cap')
    local without = best()
    game.items.wardrobe3 = {}
    local own = with.Idle.right_ring -- goes on when you rest or cast
    check(own and own ~= 'Shneddick Ring' and own ~= with.Idle.left_ring, 'the ring under it: ' .. tostring(own))
    for _, what in ipairs({'fetch', 'get'}) do
        for _, x in ipairs(with.Idle.row[what] or {}) do check(x.slot ~= 'right_ring', x.name .. ' would never be on: ' .. what) end
    end
    for _, x in ipairs(with.Idle.row.ideal and with.Idle.row.ideal.gear or {}) do check(x.slot ~= 'right_ring', x.name .. ' in the best there is') end
    same(with.Idle.pdt, 50, 'damage taken with the ring on')
    check(with['Idle.Resting'].right_ring, 'no second ring while you rest')
    check(without.Idle.right_ring, 'no second ring without the Shneddick Ring')
end)

test('a piece an idle set waits for does not go on when the cap is lost by it with the Shneddick Ring on', function()
    local bag = game.items.wardrobe4
    game.items.wardrobe4 = {}
    for at, name in ipairs({'Shneddick Ring', 'Murky Ring', 'Defending Ring', 'Alabaster Earring', 'Odnowa Earring +1', 'Crepuscular Pebble', 'Null Masque', "Gleti's Cuirass",
        'Nyame Gauntlets', "Gleti's Breeches", 'Nyame Sollerets', 'Null Belt', 'Solemnity Cape', 'Loricate Torque +1', 'Stikini Ring +1'}) do put('wardrobe4', at, name) end
    game.player.jobs.BLU = 99
    local report
    check(not fit.start('BLU', function(r) report = r end, error, true))
    wait_till_done()
    game.items.wardrobe4 = bag
    local found
    for _, r in ipairs(report.jobs[1].rows) do
        for _, s in ipairs(r.sets) do if s.name == 'Idle' then found = true check(s.was_mdt >= 50, 'magic damage taken is only -' .. tostring(s.was_mdt) .. '%') end end
    end
    check(found, 'no Idle set')
end)
