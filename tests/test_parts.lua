-- The parts of AutoPilot, lib/parts.lua: what belongs to which, the ready-made picks, and that a part that is off does nothing.
local parts = require('lib/parts')
local displays = require('lib/displays')
local KEYS = {'fighting', 'gear', 'boxes', 'fishing', 'crafting', 'prices', 'bags', 'world', 'party'}
local BOXES = {'foe', 'moves', 'party', 'geo', 'countdown', 'plan'} -- AutoPilot's own

------------------------------------------------------------------ the list and the rules, without a game

local file, settings, saves, stopped, started
local function fresh(off)
    file, settings, saves, stopped, started = {parts_off = off}, {show = {gear = true, shopprices = true, omen = false}}, 0, {}, {}
    parts.setup({file = function() return file end, settings = settings, save = function() saves = saves + 1 end,
        stop = {fishing = function() stopped[#stopped + 1] = 'fishing' end, boxes = function() stopped[#stopped + 1] = 'boxes' end},
        started = function(key) started[#started + 1] = key end})
end
local function on() -- the parts that are on, like 'gear boxes'
    local out = {}
    for _, key in ipairs(KEYS) do if parts.on(key) then out[#out + 1] = key end end
    return table.concat(out, ' ')
end
local ALL = table.concat(KEYS, ' ')

test('the nine parts are there, in the order of the page', function()
    for i, p in ipairs(parts.LIST) do same(p.key, KEYS[i], 'part ' .. i) check(p.name and #p.name > 3, p.key .. ' has no name') end
    same(#parts.LIST, #KEYS, 'parts')
end)

test('every box, display and tool is in just one part', function()
    local where = {}
    for _, p in ipairs(parts.LIST) do
        for _, key in ipairs(p.displays or {}) do
            same(where[key], nil, key .. ', which is in two parts')
            where[key] = p.key
            same(parts.of(key), p.key, 'the part of ' .. key)
        end
    end
    for _, key in ipairs(displays.KEYS) do check(where[key], key .. ' is in no part') where[key] = nil end
    for _, key in ipairs(BOXES) do same(where[key], 'boxes', key) where[key] = nil end
    same(next(where), nil, 'something in a part that does not exist')
    same(parts.of('nonsense'), nil, 'something else')
end)

test('without a saved choice, everything is on', function()
    for _, off in ipairs({'none', '', 'nonsense', 'FISH ing,,;', 12, true, {}}) do
        if off == 'none' then off = nil end
        fresh(off)
        same(on(), ALL, 'with ' .. tostring(off))
    end
    fresh()
    same(on(), ALL, 'with nothing')
    fresh('nonsense,fishing, prices')
    same(on(), 'fighting gear boxes crafting bags world party', 'the words it knows still count')
end)

test('the ready-made picks', function()
    for _, x in ipairs({
        {'just fishing', 'fishing', 'Just fishing: Fishing is on, the other 8 are off.'},
        {'just farming', 'fighting gear boxes bags', 'Just farming: Fighting, Changing my gear, Boxes on screen and Bags and treasure are on, the other 5 are off.'},
        {'just prices', 'prices', 'Just prices: Prices are on, the other 8 are off.'},
        {'everything', ALL, 'Everything is on.'}}) do
        fresh('world')
        same(parts.change(x[1]), x[3], 'what it says')
        same(on(), x[2], x[1])
        same(saves, 1, 'times it saved')
    end
end)

test('one part on and off', function()
    fresh()
    same(parts.change('fishing off'), 'Fishing is off.', 'off')
    same(on(), 'fighting gear boxes crafting prices bags world party', 'the rest')
    same(table.concat(stopped, ' '), 'fishing', 'what it stopped')
    same(parts.change('fishing off'), 'Fishing is off.', 'off again')
    same(#stopped, 1, 'times it stopped')
    same(parts.change('fishing on'), 'Fishing is on.', 'on')
    same(table.concat(started, ' '), 'fishing', 'what it started')
    same(on(), ALL, 'all')
    same(parts.change('boxes off'), 'Boxes on screen are off.', 'more than one')
    for _, bad in ipairs({'', 'fish off', 'fishing maybe', 'just', 'just dancing', 'fishing', 'fishing on on', 'FISHING OFF'}) do
        local said, why = parts.change(bad)
        same(said, nil, '"' .. bad .. '"')
        check(why, 'it does not say why "' .. bad .. '" is wrong')
    end
end)

test('two switches: the part and its own', function()
    fresh()
    same(parts.runs('gear'), true, 'on and on')
    same(parts.runs('omen'), false, 'its own is off')
    parts.change('boxes off')
    same(parts.runs('gear'), false, 'its part is off')
    same(settings.show.gear, true, 'its own switch')
    parts.change('boxes on')
    same(parts.runs('gear'), true, 'on again')
end)

test('prices are read while Fishing, Crafting or Prices is on', function()
    fresh()
    for _, key in ipairs({'fishing', 'crafting', 'prices'}) do
        parts.change('just fishing')
        parts.change('fishing off')
        same(parts.asks(), false, 'with those three off')
        parts.change(key .. ' on')
        same(parts.asks(), true, 'with ' .. key)
        same(parts.runs('shopprices'), key == 'prices', 'the box at a shop, with ' .. key)
        same(parts.loaded('shopprices'), true, 'the helper, with ' .. key)
    end
    settings.show.shopprices = false
    same(parts.loaded('shopprices'), true, 'the helper with its box off')
    same(parts.runs('shopprices'), false, 'its box')
    parts.change('just fishing')
    parts.change('fishing off')
    same(parts.any(), false, 'any')
    same(parts.loaded('shopprices'), false, 'the helper with everything off')
end)

test('a command of a part that is off says so', function()
    fresh(ALL:gsub(' ', ','))
    local function says(line, key, name)
        local w = {}
        for x in line:gmatch('%S+') do w[#w + 1] = x end
        local said = parts.blocked(w)
        if not key then return same(said, nil, '//ap ' .. line) end
        same(said, ('%s off. Type //ap use %s on'):format(name, key), '//ap ' .. line)
    end
    for _, x in ipairs({'on', 'off', 'toggle', 'ws 1500', 'sc add', 'cure hp 50', 'waltz on', 'songs', 'song x', 'follow Someone', 'bp Shock Strike', 'skillup', 'route list', 'ara on', 'show autora on'}) do
        says(x, 'fighting', 'Fighting is')
    end
    for _, x in ipairs({'gear Acc', 'weapon', 'gs warp', 'gs', 'gearswap on', 'fit', 'best WAR'}) do says(x, 'gear', 'Changing my gear is') end
    for _, x in ipairs({'ev', 'skillchains on', 'show gear on', 'show all off', 'overlay foe on', 'overlay move', 'sb reset'}) do says(x, 'boxes', 'Boxes on screen are') end
    for _, x in ipairs({'fish', 'fishing on'}) do says(x, 'fishing', 'Fishing is') end
    says('craft stop', 'crafting', 'Crafting is')
    for _, x in ipairs({'watch', 'shop', 'show shopprices on'}) do says(x, 'prices', 'Prices are') end
    for _, x in ipairs({'sellnpc', 'tr list', 'find x', 'df'}) do says(x, 'bags', 'Bags and treasure are') end
    for _, x in ipairs({'missions', 'quest x', 'assaults', 'besieged on', 'omen', 'di', 'hunt', 'limbus'}) do says(x, 'world', 'World is') end
    for _, x in ipairs({'callout on', 'aj', 'rt', 'show instals on'}) do says(x, 'party', 'Party and chat is') end
    for _, x in ipairs({'gs Normal,Auto', 'gsmodes offense a b', 'gsmore a=b=c=d', 'overlay full', 'overlay off', 'show', 'show list', 'tools', 'help fish', 'ui', 'use fishing on', 'zone', 'lowhp', 'profile', 'export', 'nonsense', ''}) do says(x) end
    fresh()
    for _, x in ipairs({'on', 'gear Acc', 'ev', 'fish', 'craft', 'shop', 'omen', 'aj'}) do says(x) end
end)

test('every command is in a part, or always there', function()
    local ALWAYS = {}
    for w in ('diary export heallog help import log logs lowhp overlay profile profiles reload show tool tools ui use zone gsmodes gsmore'):gmatch('%a+') do ALWAYS[w] = true end
    local names, source = {}, read_file(windower.addon_path .. 'AutoPilot.lua')
    for name in source:gmatch('\n    early%.(%a+) =') do names[name] = true end
    for name in source:gmatch('\n    commands%.(%a+) =') do names[name] = true end
    for name in pairs(require('lib/magiccommands').commands) do names[name] = true end
    for name in pairs(require('lib/defaults').HEALS) do names[name] = true end
    for name in pairs(require('lib/roles').COMMANDS) do names[name] = true end
    for _, d in ipairs(displays.LIST) do for name in pairs(d.commands) do names[name] = true end end
    fresh(ALL:gsub(' ', ','))
    local n = 0
    for name in pairs(names) do
        n = n + 1
        check((parts.blocked({name}) ~= nil) ~= (ALWAYS[name] == true), '//ap ' .. name .. ' is in no part, or is in one and always there too')
    end
    check(n > 80, 'only found ' .. n .. ' commands')
end)
