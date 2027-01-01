-- Skillchains: which weaponskills link, and the plans made with them.
local chain = require('lib/chain')
local UPHEAVAL = {name = 'Upheaval', props = {'Fusion', 'Compression'}}
local UKKOS = {name = "Ukko's Fury", props = {'Light', 'Fragmentation'}}
local FULL_BREAK = {name = 'Full Break', props = {'Distortion'}}
local STEEL = {name = 'Steel Cyclone', props = {'Distortion', 'Detonation'}}
local ALL = {UPHEAVAL, UKKOS, FULL_BREAK, STEEL}

test('links make what the game makes', function()
    for _, x in ipairs({
        {'Transfixion', 'Scission', 'Distortion', 2}, {'Liquefaction', 'Impaction', 'Fusion', 2}, {'Detonation', 'Compression', 'Gravitation', 2},
        {'Induration', 'Reverberation', 'Fragmentation', 2}, {'Fusion', 'Fragmentation', 'Light', 3}, {'Fragmentation', 'Fusion', 'Light', 3},
        {'Gravitation', 'Distortion', 'Darkness', 3}, {'Distortion', 'Gravitation', 'Darkness', 3}, {'Light', 'Light', 'Light', 4},
        {'Darkness', 'Darkness', 'Darkness', 4}, {'Impaction', 'Liquefaction', 'Liquefaction', 1}}) do
        local made, level = chain.link({x[1]}, {x[2]})
        same(made, x[3], x[1] .. ' then ' .. x[2])
        same(level, x[4], x[1] .. ' then ' .. x[2] .. ', level')
    end
    same(chain.link({'Light'}, {'Darkness'}), nil, 'Light then Darkness')
    same(chain.link({'Fusion'}, {'Fusion'}), nil, 'Fusion twice')
end)

test('the first property of the first weaponskill counts most', function()
    same(chain.link({'Fusion', 'Compression'}, {'Detonation', 'Fragmentation'}), 'Light', 'result')
end)

test('a link the game refused is left out', function()
    same(chain.link({'Light'}, {'Light'}, {['Light>Light'] = true}), nil, 'the refused one')
    same(chain.link({'Light'}, {'Light'}, {['Light>Light'] = true}, 2), 'Light', 'the same onto a finished skillchain')
end)

test('aeonic aftermath turns Double Light into Radiance', function()
    same(chain.link({'Light'}, {'Light'}, nil, 2, true), 'Radiance', 'result')
    same(chain.title('Light', 4), 'Double Light', 'title')
end)

test('an aeonic weapon gives its weaponskill the extra property without aftermath too', function()
    local CHANGO = {name = 'Upheaval', props = UPHEAVAL.props, aeonic = 'Light'}
    same(#chain.plan(2, {UPHEAVAL}), 1, 'steps with another axe')
    local path = chain.plan(2, {CHANGO})
    same(#path, 2, 'steps') same(path[2].result, 'Light', 'two in a row')
    same(chain.link_ws({'Light'}, CHANGO, 2, {}), 'Light', 'after Light, without aftermath')
    same(chain.link_ws({'Light'}, CHANGO, 2, {aeonic_from = 3}), 'Light', 'after Light, with level 1 too early')
    same(chain.link_ws({'Light'}, CHANGO, 3, {aeonic_from = 3}), 'Radiance', 'with level 1 at step 3')
    same(chain.link_ws({'Fusion', 'Compression', 'Light'}, CHANGO, 1, {aeonic_from = 1}), 'Radiance', 'two in a row with level 3')
    same(CHANGO.props[3], nil, 'the weaponskill itself changed')
end)

test('the window gets shorter with every step', function()
    for step = 1, 5 do same(chain.window(step) - chain.window(step + 1), 1, 'step ' .. step) end
end)

test('a plan has the length you asked for, and every step in it links', function()
    local by_name = {}
    for _, ws in ipairs(ALL) do by_name[ws.name] = ws end
    for steps = 2, 3 do
        local path = chain.plan(steps, ALL)
        same(#path, steps, 'steps')
        local active = by_name[path[1].name].props
        for i = 2, #path do
            same(chain.link(active, by_name[path[i].name].props), path[i].result, 'step ' .. i .. ' of ' .. steps)
            active = {path[i].result}
        end
    end
end)

test('it ends with the strongest skillchain it can', function()
    local path = chain.plan(2, ALL)
    check(path[2].level >= 3, 'a plan of two ends with ' .. path[2].result)
    path = chain.continue({'Fusion'}, 1, 1, ALL)
    same(path[1].name, "Ukko's Fury", 'after Fusion')
end)

test('nothing follows a Double Light', function() same(#chain.continue({'Light'}, 2, 3, {UKKOS}), 1, 'steps') end)

test('a plan without any link is just the opener, and without weaponskills nothing', function()
    same(#chain.plan(3, {FULL_BREAK}), 1, 'steps')
    same(#chain.plan(3, {}), 0, 'steps without weaponskills')
end)

test('your own order starts over where it does not link', function()
    local path = chain.walk({UPHEAVAL, UKKOS, FULL_BREAK})
    same(path[1].result, nil, 'the opener')
    same(path[2].result, 'Light', 'the second')
    same(path[3].result, nil, 'the third')
end)
