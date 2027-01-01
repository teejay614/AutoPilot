-- The hunt helper: respawn times, placeholders, keys and what you still miss from the Adoulin NMs.
local real_time, real_info = os.time, windower.ffxi.get_info
local minute = 600 -- of the day in Vana'diel
os.time = function(t) return t and real_time(t) or 1798000000 + math.floor(game.clock) end
windower.ffxi.get_info = function()
    local info = real_info()
    info.time = minute
    return info
end

local hunt = require('lib/hunt')
local RALA, FORET, DHO, ADOULIN = 258, 262, 272, 256
local by_name, res = {}, require('resources')
for _, nm in ipairs(hunt.LIST) do by_name[nm.name] = nm end
local SLIME, SLUG, WORM = by_name['Stoneskin Slime'], by_name['Resilient Slug'], by_name['Runic Worm']
local DULLAHAN, CRAKLAW = by_name['Duskblade Dullahan'], by_name['Ironshell Craklaw']
local NOW = 1798000000
local function have(...)
    local t = {}
    for _, id in ipairs({...}) do t[id] = true end
    return t
end
local function ctx(more)
    local c = {zone = RALA, area = 'Rala Waterways', state = hunt.state(), have = {}, near = {}, date = NOW, elsewhere = true, respawn = true, name = function(id) return res.items[id].en end}
    for k, v in pairs(more or {}) do c[k] = v end
    return c
end
local function favourites(s)
    local n = 0
    for _ in pairs(s.fav) do n = n + 1 end
    return n
end
local function text(c)
    local lines = hunt.box(c)
    if not lines then return end
    local t = {}
    for i, l in ipairs(lines) do t[i] = l[1] end
    return table.concat(t, '\n')
end
local function all_yours()
    local t = {}
    for _, nm in ipairs(hunt.LIST) do
        for _, id in ipairs(nm.pieces) do t[id] = true end
        t[nm.stone] = true
    end
    return t
end

-- What the Zone page gets for one NM
local function row(nm, c)
    for _, r in ipairs(hunt.here(c)) do if r.name == nm.name then return r end end
end

test('the Zone page: the NMs of your zone, in the words of the box', function()
    local c = ctx({near = {[SLUG.id - 1] = '12 yalms N'}, have = have(24317)})
    c.state.died[tostring(SLIME.id)] = NOW - 650
    same(#hunt.here(c), 2, 'NMs in Rala')
    for _, nm in ipairs({SLIME, SLUG}) do
        local words, colour = hunt.status(nm, c)
        local r = row(nm, c)
        same(r.words, words, 'the words of ' .. nm.name)
        same(r.colour, colour, 'the colour of ' .. nm.name)
        same(table.concat(r.missing, ', '), table.concat(hunt.missing(nm, c), ', '), 'what you miss from ' .. nm.name)
    end
    same(row(SLIME, c).at, 'D-8/D-9', 'the place')
    same(row(SLIME, c).placeholder, nil, 'no placeholder')
    same(row(SLUG, c).placeholder, 'New Moon Bats', 'the placeholder')
end)

test('the Zone page: one you are done with keeps its timer, and nothing is missing until your bags are read', function()
    local c = ctx({have = all_yours()})
    c.state.died[tostring(SLIME.id)] = NOW - 60
    same(#row(SLIME, c).missing, 0, 'missing')
    check(row(SLIME, c).words:find('back in about'), 'the timer')
    c.have = nil
    same(row(SLIME, c).missing, nil, 'before your bags are read')
    check(row(SLIME, c).words:find('back in about'), 'the timer before that')
end)

test('the Zone page: without the hunt helper only the names and places, and nothing elsewhere', function()
    local list = hunt.places(RALA)
    same(#list, 2, 'NMs')
    same(list[1].at, 'D-8/D-9', 'the place')
    same(list[1].words, nil, 'no timer')
    same(#hunt.places(230), 0, 'elsewhere')
end)

------------------------------------------------------------------ the list

test('the list has 24 NMs, all 40 pieces and 13 Celestites, by the names the game has', function()
    same(#hunt.LIST, 24, 'NMs')
    local pieces, stones, n, s = {}, {}, 0, 0
    for _, nm in ipairs(hunt.LIST) do
        same(res.zones[nm.zone].en, nm.area, 'the area of ' .. nm.name)
        same(math.floor((nm.id - 0x1000000) / 4096), nm.zone, 'the area in the id of ' .. nm.name)
        for _, id in ipairs(nm.pieces) do if not pieces[id] then pieces[id], n = true, n + 1 end end
        check(res.items[nm.stone].en:find('^Celestite'), 'the Celestite of ' .. nm.name)
        if not stones[nm.stone] then stones[nm.stone], s = true, s + 1 end
    end
    for id = 24308, 24347 do check(pieces[id], 'nobody has ' .. id) end
    same(n, 40, 'pieces')
    same(s, 13, 'Celestites')
end)

------------------------------------------------------------------ how long

local function after(nm, seconds, id) -- what it says so long after a death
    local c = ctx({zone = nm.zone})
    hunt.died(c.state, id or nm.id, NOW - seconds)
    return (hunt.status(nm, c))
end

test('a timed NM: what it says after it dies', function()
    same(hunt.status(SLIME, ctx()), 'time not known', 'never seen')
    same(after(SLIME, 0), 'back in about 17:00', 'right away')
    same(after(SLIME, 650), 'back in about 6:10', 'later')
    same(after(SLIME, 1019), 'back in about 0:01', 'the last second')
    same(after(SLIME, 1020), 'any time now', 'after 17 minutes')
    same(after(SLIME, 1199), 'any time now', 'just before 20')
    same(after(SLIME, 1200), 'should be up', 'after 20')
    same(after(SLIME, 3 * 3600), 'time not known', 'after 3 hours')
end)

test('an NM with a placeholder: only the right one counts', function()
    same(hunt.status(SLUG, ctx()), 'kill the placeholder', 'never seen')
    same(after(SLUG, 100, SLUG.id - 1), 'placeholder back in 1:20', 'the placeholder died')
    same(after(SLUG, 180, SLUG.id - 1), 'kill the placeholder', 'after 3 minutes')
    same(hunt.died(hunt.state(), SLUG.id - 2, NOW), false, 'other New Moon Bats')
    same(hunt.died(hunt.state(), SLIME.id - 1, NOW), false, 'the one before a timed NM')
    same(after(SLUG, 720), 'can come again in 18:00', 'a December NM died')
    same(after(SLUG, 1800), 'kill the placeholder', 'after 30 minutes')
    same(after(DULLAHAN, 1800), 'can come again in 15:00', 'Dullahan takes 45')
    same(after(CRAKLAW, 60), 'kill the placeholder', 'an August NM has no wait')
end)

test('right after you kill an August NM the box shows a running ToD and when players say it can pop again', function()
    local SNAPWEED = by_name['Ravenous Snapweed']
    local c = ctx({zone = SNAPWEED.zone, area = SNAPWEED.area, drops = 'none'})
    local function line(seconds)
        c.date = NOW + seconds
        return text(c):match('Ravenous Snapweed[^\n]*\n[^\n]*\n[^\n]*')
    end
    hunt.died(c.state, SNAPWEED.id, NOW, true)
    local under = '\n      Placeholder: Snapweed 0A6  Respawn: 3 minutes\n      Players say it can pop again 20 to 60 minutes after its ToD'
    same(line(5), 'Ravenous Snapweed    J-10  ToD: 0:05 ago' .. under, 'at once')
    same(line(51), 'Ravenous Snapweed    J-10  ToD: 0:51 ago' .. under, 'in the first minute')
    same(line(3599), 'Ravenous Snapweed    J-10  ToD: 59:59 ago' .. under, 'in the first hour')
    same(line(3600), 'Ravenous Snapweed    J-10  ToD: 1:00:00 ago' .. under, 'after an hour')
    same(line(3932), 'Ravenous Snapweed    J-10  ToD: 1:05:32 ago' .. under, 'it keeps running')
    hunt.died(c.state, SNAPWEED.id - 1, NOW + 4000)
    check(line(4100):find('ToD: 1:08:20 ago\n      Placeholder: Snapweed 0A6  Respawn: 3 minutes  back in 1:20\n', 1, true), line(4100))
end)

test('an August NM you killed stays in the box after you leave its zone, with its ToD, for 3 hours', function()
    local SNAPWEED = by_name['Ravenous Snapweed']
    local c = ctx({zone = SNAPWEED.zone, area = SNAPWEED.area, drops = 'none'})
    local function go(zone, area, seconds)
        c.zone, c.area, c.date = zone, area, NOW + seconds
        return text(c) or ''
    end
    local function away(seconds) return go(230, "Southern San d'Oria", seconds) end
    same(away(0), '', 'not killed yet')
    hunt.died(c.state, SNAPWEED.id - 1, NOW - 60)
    same(away(0), '', 'only its placeholder died')
    hunt.died(c.state, SNAPWEED.id, NOW, true)
    local row = 'Elsewhere\n Ravenous Snapweed  Yorcia Weald  ToD: '
    check(away(51):find(row .. '0:51 ago\n', 1, true), 'also while its placeholder counts down: ' .. away(51))
    check(away(1800):find(row .. '30:00 ago\n', 1, true), away(1800))
    for _, l in ipairs(hunt.box(c)) do if l[1]:find('Ravenous') then same(l[2], 'wait', 'the colour') end end
    c.state.seen[SNAPWEED.key] = NOW + 1700
    for _, l in ipairs(hunt.box(c)) do if l[1]:find('Ravenous') then check(l[1]:find('should be up') and l[2] == 'due', 'you saw it again: ' .. l[1]) end end
    c.state.seen = {}
    check(go(SNAPWEED.zone, SNAPWEED.area, 2400):find('J-10  ToD: 40:00 ago', 1, true), 'back in its zone')
    check(not text(c):find('Elsewhere'), 'only once there')
    check(away(3 * 3600 - 1):find(row .. '2:59:59 ago', 1, true), 'nearly 3 hours')
    same(away(3 * 3600), '', 'after 3 hours')
    c.timers = false
    same(away(51), '', 'the kill timers are off')
    c.timers = nil
    c.have = all_yours()
    same(away(51), '', 'you have everything from it')
end)

test('what is near you goes first, but not a body', function()
    local c = ctx({near = {[SLUG.id - 1] = '12 yalms N'}})
    same(hunt.status(SLUG, c), 'placeholder here, 12 yalms N', 'the placeholder')
    c.near[SLUG.id] = '23 yalms NE'
    local words, colour = hunt.status(SLUG, c)
    same(words .. ' ' .. colour, 'here, 23 yalms NE near', 'the NM')
    hunt.died(c.state, SLUG.id, NOW - 5)
    c.near[SLUG.id - 1] = nil
    same(hunt.status(SLUG, c), 'can come again in 29:55', 'its body')
end)

test('one you saw and walked away from should still be up', function()
    local c = ctx({near = {[SLIME.id] = '23 yalms NE'}})
    hunt.died(c.state, SLIME.id, NOW - 1100)
    hunt.look(c)
    c.near, c.date = {}, NOW + 60
    same(hunt.status(SLIME, c), 'should be up', 'a minute later')
    c.state.seen, c.date = c.state.seen, NOW + 4 * 3600
    same(hunt.status(SLIME, c), 'time not known', 'hours later')
end)

------------------------------------------------------------------ the box

test('the box shows what you miss here, timers elsewhere, and your keys', function()
    local c = ctx({near = {[SLIME.id] = '23 yalms NE'}, have = have(24317, 1065)})
    hunt.died(c.state, SLUG.id - 1, NOW - 100)
    hunt.died(c.state, WORM.id, NOW - 650)
    c.state.sold['1066'] = NOW + 860
    same(text(c), table.concat({
        'Hunt: Rala Waterways',
        ' 1. Stoneskin Slime  D-8/D-9  here, 23 yalms NE',
        '      Respawn: 17 to 20 minutes',
        '      Nero Leggings',
        '      Caligo Boots',
        '      Celestite (Conceal)',
        ' 2. Resilient Slug   L-6/L-7  ToD: Unknown',
        '      Placeholder: New Moon Bats 056  Respawn: 3 minutes  back in 1:20',
        '      Can pop again 30 minutes after its ToD',
        'Elsewhere',
        ' Runic Worm  Dho Gates  back in about 6:10',
        'Keys',
        '      Orvail Box Key',
        '      Orvail Chest Key  sold again in 14:20'}, '\n'), 'the box')
    c.elsewhere = false
    check(not text(c):find('Elsewhere'), 'elsewhere is off')
end)

test('without how long each one takes, the box keeps countdowns, ToD, placeholders and drops', function()
    local c = ctx({respawn = false, near = {[SLIME.id] = '23 yalms NE'}, have = have(24317, 1065)})
    hunt.died(c.state, SLUG.id - 1, NOW - 100)
    hunt.died(c.state, WORM.id, NOW - 650)
    local all = text(c)
    check(not all:find('Respawn:') and not all:find('pop again'), all)
    check(all:find('here, 23 yalms NE\n      Nero Leggings\n', 1, true), 'its drops: ' .. all)
    check(all:find('ToD: Unknown\n      Placeholder: New Moon Bats 056  back in 1:20\n', 1, true), 'its placeholder: ' .. all)
    check(all:find('Runic Worm  Dho Gates  back in about 6:10', 1, true), 'its countdown: ' .. all)
end)

test('a favourite with nothing left for you stays in it, and says so', function()
    local mine = all_yours()
    local c = ctx({have = mine, drops = 'none'})
    check(text(c):find('Stoneskin Slime') and text(c):find('\n      you have all its drops\n'), text(c))
    hunt.died(c.state, SLIME.id, NOW - 19)
    check(text(c):find('^Hunt: Rala Waterways\nTreasure Chest  2:41 left\n 1. Stoneskin'), 'the chest: ' .. tostring(text(c)))
    c.date = NOW + 161
    check(not text(c):find('Treasure Chest'), 'the chest is gone')
    local f = ctx({zone = FORET, area = 'Foret de Hennetiel', have = mine})
    hunt.died(f.state, CRAKLAW.id, NOW)
    check(text(f):find('Treasure Box  3:00 left'), 'an August NM leaves a box')
end)

test('outside the hunting areas it only shows while a timer runs, and where the keys are sold', function()
    local c = ctx({zone = 230, area = "Southern San d'Oria"})
    same(text(c), nil, 'in a town')
    hunt.died(c.state, SLIME.id, NOW - 1799)
    check(text(c):find('Elsewhere\n Stoneskin Slime  Rala Waterways  should be up'), tostring(text(c)))
    c.date = NOW + 1
    same(text(c), nil, 'after 30 minutes')
    hunt.died(c.state, SLUG.id, NOW - 2399)
    c.date = NOW
    check(text(c):find('Resilient Slug'), 'with a placeholder, 10 minutes longer than its wait')
    c.date = NOW + 1
    same(text(c), nil, 'after that')
    same(text(ctx({zone = ADOULIN, area = 'Western Adoulin'})), 'Hunt: Western Adoulin\nKeys\n      Orvail Box Key\n      Orvail Chest Key', 'where the keys are sold')
    same(text(ctx({zone = ADOULIN, area = 'Western Adoulin', have = all_yours()})), nil, 'when you miss nothing')
end)

------------------------------------------------------------------ keys and Celestites

test('a key you buy is sold again after midnight in Vana\'diel', function()
    local c = ctx({zone = ADOULIN, have = have(1066)})
    check(hunt.bags(c, {}, 1200), 'not noted')
    same(c.state.sold['1066'], NOW + 576, 'four hours in Vana\'diel')
    c.have = {}
    check(text(c):find('Orvail Chest Key  sold again in 9:36$'), text(c))
    c.date = NOW + 576
    check(text(c):find('Orvail Chest Key$'), text(c))
    local d = ctx({zone = ADOULIN, have = have(1065, 1066)})
    same(hunt.bags(d, nil, 1200), false, 'the first look at your bags')
    d.zone = RALA
    same(hunt.bags(d, {}, 1200), false, 'a key from somewhere else')
end)

test('a Celestite still counts after you trade it, and you can say so yourself', function()
    local c = ctx({have = have(30746)})
    check(hunt.bags(c, nil, 0), 'not noted')
    c.have = {}
    same(table.concat(hunt.missing(SLIME, c), ', '), 'Nero Leggings, Caligo Boots', 'after the trade')
    local changed, words = hunt.mark(c, 'Inhibit', true)
    same(changed, true, 'got inhibit')
    check(words:find('Celestite %(Inhibit%)'), words)
    same(#hunt.missing(SLUG, c), 2, 'missing after got')
    hunt.mark(c, 'celestite (inhibit)', false)
    same(#hunt.missing(SLUG, c), 3, 'missing after miss')
    changed, words = hunt.mark(c, 'slate', true)
    check(not changed and words:find('Which one') and words:find('Slate Mitts'), words)
    changed, words = hunt.mark(c, 'excalibur', true)
    check(not changed and words:find('excalibur'), words)
    c.have = have(24327)
    changed, words = hunt.mark(c, 'caligo boots', false)
    check(not changed and words:find('in your bags'), words)
end)

test('a state from a damaged or strange file is clean', function()
    for _, raw in ipairs({{}, 'text', 5, {died = 5, sold = 'x', had = {1, 2}}, {died = {x = 'y', ['5'] = {}}}}) do
        local s = hunt.state(raw)
        same(type(s.died) .. type(s.sold) .. type(s.had) .. type(s.seen), 'tabletabletabletable', 'parts')
        same(next(s.died), nil, 'deaths')
        check(text(ctx({state = s})), 'no box')
    end
end)

------------------------------------------------------------------ chat

test('chat: here once, back once, and the last minute of a chest', function()
    local c, told = ctx({near = {[SLIME.id] = '23 yalms NE'}}), {}
    same(table.concat(hunt.news(c, told), '|'), 'Stoneskin Slime is here, 23 yalms NE.', 'here')
    for i = 1, 5 do -- it walks in and out of sight
        c.date = NOW + i * 20
        c.near = i % 2 == 0 and {[SLIME.id] = '40 yalms N'} or {}
        same(#hunt.news(c, told), 0, 'said again')
    end
    local died = c.date + 1
    hunt.died(c.state, SLIME.id, died)
    c.near = {[SLIME.id] = '3 yalms N'} -- its body
    c.date = died + 2
    same(#hunt.news(c, told), 0, 'its body')
    c.near, c.date = {}, died + 119
    same(#hunt.news(c, told), 0, 'too early for the chest')
    c.date = died + 121
    same(table.concat(hunt.news(c, told), '|'), 'the Treasure Chest goes away in 1 minute.', 'the chest')
    same(#hunt.news(c, told), 0, 'the chest again')
    c.zone, c.date = 230, died + 1020
    same(table.concat(hunt.news(c, told), '|'), 'Stoneskin Slime can be back any time now, in Rala Waterways (D-8/D-9).', 'back')
    same(#hunt.news(c, told), 0, 'back again')
    c.zone, c.near, c.date = RALA, {[SLIME.id] = '9 yalms S'}, died + 1100
    same(#hunt.news(c, told), 1, 'the next one is here')
end)

test('chat: nothing about old kills, a chest you used a key on, or an NM you are done with', function()
    local c = ctx()
    hunt.died(c.state, SLIME.id, NOW - 86400)
    same(#hunt.news(c, {}), 0, 'a kill from yesterday')
    c = ctx()
    hunt.died(c.state, SLIME.id, NOW - 130)
    same(#hunt.news(c, {used = NOW - 100}), 0, 'after your key')
    c = ctx({have = all_yours(), near = {[SLIME.id] = '9 yalms S'}})
    same(#hunt.news(c, {}), 0, 'an NM you are done with')
end)

test('the list: the area with the most to get first, with advice', function()
    local lines = hunt.list(ctx())
    same(lines[1], 'You miss 40 pieces and 13 Celestites.', 'the first line')
    local all = table.concat(lines, '\n')
    check(all:find('Holy Water', 1, true) and all:find('Reraise', 1, true) and all:find("stones you can't target", 1, true), 'the advice')
    check(all:find('placeholder New Moon Bats 056', 1, true), all)
    local c = ctx({have = all_yours()})
    c.have[24313], c.have[24335], c.have[24343] = nil, nil, nil
    lines = hunt.list(c)
    same(lines[1], 'You miss 3 pieces and 0 Celestites.', 'three left')
    check(lines[2]:find('^Dho Gates: Runic Worm'), lines[2])
    same(#lines, 4, 'lines')
    same(table.concat(hunt.list(ctx({have = all_yours()})), '|'), 'You have everything these NMs give.', 'nothing left')
end)

------------------------------------------------------------------ in the pretend game

------------------------------------------------------------------ choosing what to hunt

test('only your favourites are in the box, and without a choice all the Adoulin ones are', function()
    local c = ctx({zone = FORET, area = 'Foret de Hennetiel'})
    check(text(c):find('Ironshell Craklaw') and text(c):find('Spellward Orobon'), 'no choice: ' .. text(c))
    check(hunt.choose(c.state, FORET, 'Spellward Orobon', false), 'the choice')
    check(text(c):find('Ironshell Craklaw') and not text(c):find('Spellward Orobon'), 'one left out: ' .. text(c))
    hunt.choose(c.state, FORET, 'Spellward Orobon', true)
    check(text(c):find('Spellward Orobon'), 'put back')
end)

test('none chosen shows none there, and other areas keep their own choice', function()
    local c = ctx()
    check(hunt.choose(c.state, RALA, nil, false), 'none')
    same(text(c), nil, 'the box')
    c.zone, c.area = DHO, 'Dho Gates'
    check(text(c):find('Runic Worm') and text(c):find('Bruiser Crab'), 'another area')
    c.zone, c.area = RALA, 'Rala Waterways'
    hunt.choose(c.state, RALA, nil, true)
    check(text(c):find('Stoneskin Slime') and text(c):find('Resilient Slug'), 'all again')
    check(c.state.fav[tostring(SLIME.id)] and c.state.fav[tostring(SLUG.id)], 'both are favourites')
end)

test('one you left out says nothing: no timer elsewhere, no chest and no lines in chat', function()
    local c = ctx({near = {[SLIME.id] = '23 yalms NE'}})
    hunt.choose(c.state, RALA, 'Stoneskin Slime', false)
    same(#hunt.news(c, {}), 0, 'near you')
    c.near = {}
    hunt.died(c.state, SLIME.id, NOW - 130)
    same(#hunt.news(c, {}), 0, 'the chest in chat')
    check(not text(c):find('Treasure Chest'), 'the chest in the box')
    c.zone = 230
    same(text(c), nil, 'elsewhere')
    hunt.died(c.state, SLIME.id, NOW - 1100)
    same(#hunt.news(c, {}), 0, 'back again')
    hunt.choose(c.state, RALA, 'Stoneskin Slime', true)
    check(text(c):find('any time now'), 'its timer went on: ' .. tostring(text(c)))
end)

test('where the keys are sold the box goes by your choice too', function()
    local c = ctx({zone = ADOULIN, area = 'Western Adoulin'})
    for zone in pairs(hunt.AREAS) do hunt.choose(c.state, zone, nil, false) end
    same(text(c), nil, 'you hunt nothing')
    hunt.choose(c.state, DHO, 'Runic Worm', true)
    check(text(c), 'you hunt one')
end)

test('choosing something that is not there changes nothing', function()
    local s = hunt.state()
    same(hunt.choose(s, RALA, 'Runic Worm', false), false, 'an NM of another area')
    same(hunt.choose(s, 230, nil, false), false, 'an area without them')
    same(hunt.choose(s, 'x', nil, false), false, 'no area')
    same(favourites(s), 24, 'nothing')
end)

test('a damaged choice in the file is left out, and the good ones stay', function()
    for _, raw in ipairs({{skip = 'x'}, {skip = {'a', 'b'}}, {skip = {[tostring(SLIME.id)] = 'yes'}}, {skip = {x = true}}, {skip = {['12'] = true}}}) do
        local c = ctx({state = hunt.state(raw)})
        same(favourites(c.state), 24, 'left out')
        check(text(c):find('Stoneskin Slime'), 'all are there')
    end
    local c = ctx({state = hunt.state({skip = {[tostring(SLIME.id)] = true, [tostring(SLUG.id)] = 5}})})
    check(not text(c):find('Stoneskin Slime') and text(c):find('Resilient Slug'), text(c))
end)

test('//hunt lists only what you hunt', function()
    local c = ctx()
    hunt.choose(c.state, RALA, 'Resilient Slug', false)
    local all = table.concat(hunt.list(c), '|')
    check(not all:find('Resilient Slug') and all:find('Stoneskin Slime'), 'the list')
    check(all:find('1 of the 24 Adoulin NMs is not in your favourites'), 'it says so: ' .. all)
    for zone in pairs(hunt.AREAS) do hunt.choose(c.state, zone, nil, false) end
    same(table.concat(hunt.list(c), '|'), 'You have no favourites. The Hunts page has every NM, or type //hunt add <name>', 'none')
    c = ctx({have = all_yours()})
    hunt.choose(c.state, RALA, 'Resilient Slug', false)
    check(hunt.list(c)[1]:find('You have everything'), 'nothing left')
end)

test('//hunt add and //hunt skip find an NM by part of its name', function()
    local c = ctx()
    local changed, words = hunt.pick(c, 'slime', false)
    check(changed and words:find('Stoneskin Slime') and words:find('Rala Waterways'), words)
    changed, words = hunt.pick(c, 'spellward', false)
    check(not changed and words:find('Spellward Orobon') and words:find('Spellward Ameretat'), words)
    changed, words = hunt.pick(c, 'chocobo', false)
    check(not changed and words:find('chocobo'), words)
    check(hunt.pick(c, ' STONESKIN SLIME ', true), 'put back')
    same(favourites(c.state), 24, 'nothing left out')
end)

test('the Hunts page: every area, with what is known about each NM', function()
    local c = ctx({have = have(24317)})
    hunt.choose(c.state, RALA, 'Resilient Slug', false)
    c.state.died[tostring(SLUG.id)] = NOW - 600
    local areas = hunt.areas(c)
    same(#areas, 13, 'areas')
    local rala = areas[1]
    same(rala.zone, RALA, 'the zone')
    same(rala.name, 'Rala Waterways', 'its name')
    local slime, slug = rala.nms[1], rala.nms[2]
    same(slime.on, true, 'hunted')
    same(slug.on, false, 'left out')
    same(slime.at, 'D-8/D-9', 'where')
    same(slime.back, 'about 17 to 20 minutes after it dies', 'how a timed one comes back')
    check(slug.back:find('New Moon Bats') and slug.back:find('056') and slug.back:find('30 minutes'), slug.back)
    same(slug.words, 'can come again in 20:00', 'the timer, also when left out')
    same(slug.killed, NOW - 600, 'when it died')
    same(slime.chest, 'Treasure Chest', 'what it leaves')
    same(#slime.gives, 3, 'what it gives')
    same(slime.gives[1].name, res.items[24317].en, 'the name')
    same(slime.gives[1].have, true, 'yours')
    same(slime.gives[2].have, false, 'not yours')
    c.have = nil
    same(hunt.areas(c)[1].nms[1].gives[1].have, nil, 'not known until your bags are read')
end)

------------------------------------------------------------------ when you killed them

local function kills_of(s, nm) return s.kills[tostring(nm.id)] end

test('your own kills are counted with their times, the newest first, and one you only saw is not', function()
    local s = hunt.state()
    same(hunt.died(s, SLIME.id, NOW - 7200, true), true, 'yours')
    hunt.died(s, SLIME.id, NOW - 3600, false)
    same(kills_of(s, SLIME).count, 1, "somebody else's is not yours")
    same(s.died[tostring(SLIME.id)], NOW - 3600, 'but the timer goes by it')
    hunt.died(s, SLIME.id, NOW, true)
    hunt.died(s, SLIME.id, NOW + 2, true) -- the game can say one death twice
    same(kills_of(s, SLIME).count, 2, 'count')
    same(table.concat(kills_of(s, SLIME).times, ','), NOW .. ',' .. NOW - 7200, 'times')
    hunt.died(s, SLUG.id - 1, NOW, true)
    same(kills_of(s, SLUG), nil, 'a placeholder is not the NM')
end)

test('it counts on, but keeps only the last ten times', function()
    local s = hunt.state()
    for i = 1, 14 do hunt.died(s, SLIME.id, NOW + i * 1200, true) end
    same(kills_of(s, SLIME).count, 14, 'count')
    same(#kills_of(s, SLIME).times, 10, 'times')
    same(kills_of(s, SLIME).times[1], NOW + 14 * 1200, 'the newest')
end)

test('the kills are read back, an older file still works, and damaged ones are left out', function()
    local id = tostring(SLIME.id)
    local s = hunt.state({died = {[id] = NOW}, kills = {[id] = {count = 5, times = {NOW, NOW - 9}}}})
    same(kills_of(s, SLIME).count, 5, 'count')
    same(#kills_of(s, SLIME).times, 2, 'times')
    s = hunt.state({died = {[id] = NOW}, had = {['30726'] = true}, sold = {}})
    same(next(s.kills), nil, 'an older file')
    same(s.died[id], NOW, 'its death')
    for _, raw in ipairs({'x', {[id] = 5}, {[id] = {}}, {[id] = {count = 3}}, {[id] = {count = 'x', times = 'y'}}, {[id] = {count = 2, times = {'a', {}}}}, {['12'] = {count = 1, times = {NOW}}}}) do
        same(next(hunt.state({kills = raw}).kills), nil, 'damaged')
    end
    s = hunt.state({kills = {[id] = {count = 'x', times = {NOW, 'a', NOW - 9}}}})
    same(kills_of(s, SLIME).count, 2, 'the times that are good are counted')
end)

test('the Hunts page: when it died, your kills and when it can be back', function()
    local c = ctx()
    local function get(nm)
        for _, a in ipairs(hunt.areas(c)) do for _, m in ipairs(a.nms) do if m.name == nm.name then return m end end end
    end
    same(get(SLIME).count, 0, 'none yet')
    same(#get(SLIME).kills, 0, 'no times')
    same(get(SLIME).from, nil, 'nothing to count from')
    hunt.died(c.state, SLIME.id, NOW - 600, true)
    hunt.died(c.state, SLUG.id, NOW - 600, true)
    hunt.died(c.state, CRAKLAW.id, NOW - 600, true)
    same(get(SLIME).count, 1, 'count')
    same(get(SLIME).kills[1], NOW - 600, 'when')
    same(get(SLIME).from, NOW + 420, 'the first moment')
    same(get(SLIME).till, NOW + 600, 'the last moment')
    same(get(SLUG).from, NOW + 1200, 'after its wait')
    same(get(SLUG).till, nil, 'then it is up to the placeholder')
    same(get(CRAKLAW).from, nil, 'no known time')
    check(get(CRAKLAW).back:find('Nobody knows how soon'), 'it says so: ' .. get(CRAKLAW).back)
    check(get(CRAKLAW).back:find('Players say after 20 to 60 minutes', 1, true), 'and what players say: ' .. get(CRAKLAW).back)
    c.date = NOW + 4 * 3600
    same(get(SLIME).from, nil, 'hours later there is no countdown')
    same(get(SLIME).killed, NOW - 600, 'but still when it died')
    same(get(SLUG).from, nil, 'nor for this one')
end)

test('//hunt kills: your tally and when it was', function()
    local c = ctx()
    same(#hunt.kills(c), 1, 'none')
    hunt.died(c.state, SLIME.id, NOW - 7300, true)
    hunt.died(c.state, WORM.id, NOW - 86400 * 2 - 60, true)
    hunt.died(c.state, SLUG.id, NOW - 65, false)
    local all = table.concat(hunt.kills(c), '|')
    check(all:find('Stoneskin Slime: 1 kill, the last .* %(2 h ago%)'), all)
    check(all:find('Runic Worm: 1 kill, the last .* %(2 days ago%)'), all)
    check(all:find('Resilient Slug: no kills. AutoPilot saw it die .* %(1 min ago%)'), all)
    check(all:find('Resilient Slug.*Stoneskin Slime.*Runic Worm'), 'the latest first: ' .. all)
    hunt.choose(c.state, RALA, 'Stoneskin Slime', false)
    check(not table.concat(hunt.kills(c), '|'):find('Slime'), 'only what you hunt')
end)

------------------------------------------------------------------ the NMs of every zone

local nmlist = require('lib/nmlist')
local DUNES, TOMB = 103, 190
local DUNES_AT, TOMB_AT = 0x1000000 + DUNES * 4096, 0x1000000 + TOMB * 4096
local EVERY = table.concat({'@103|Valkurm Dunes|Zulkheim|Original areas',
    'Valkurm Emperor|holder|14E|E/F-8/9||Damselfly|14A|||Empress Hairpin',
    'Golden Bat|holder|1CC|B-8|60-60|Giant Bat|1CA|||Night Cape',
    'Doman|quest|1D0|B-7||||Yomi Okuri||',
    'Beach Boss|item|1D1||||||Honey||', -- one field too many is no problem
    'Old Slime|own|1D2|||||||',
    '@190|King Ranperre\'s Tomb|Ronfaure|Original areas',
    'Vrtra|own|010|H-9|4320-7200|||||',
    'Gwyllgi|own|011|G-8|60-120|||in fog||',
    'Crypt Trio|own|012 013 014|G-9|60-60|||||',
    'Old Slime|own||||||||',
    '@258|Rala Waterways|The Adoulin Islands|Seekers of Adoulin',
    'Stoneskin Slime|own|025|D-8/D-9|17-20||||o|', ''}, '\n')

local function dunes(more)
    local c = ctx({zone = DUNES, area = 'Valkurm Dunes'})
    for k, v in pairs(more or {}) do c[k] = v end
    return c
end

test('the real list: every zone with NMs, by the names the game has, and nothing twice', function()
    nmlist.read()
    local n, zones, kinds, ours = 0, 0, {own = true, holder = true, item = true, quest = true, other = true}, 0
    for _, zone in ipairs(nmlist.zones()) do
        local seen, ids = {}, {}
        zones = zones + 1
        for _, nm in ipairs(nmlist.zone(zone)) do
            n = n + 1
            same(nm.area, res.zones[zone].en, 'the zone of ' .. nm.name)
            check(not seen[nm.name], nm.key .. ' is there twice')
            check(nm.kind == nil or kinds[nm.kind], nm.key .. ' has a strange kind')
            check(not nm.from or nm.from > 0 and nm.till >= nm.from, nm.key .. ' has a strange time')
            seen[nm.name] = true
            for _, id in ipairs(nm.ids) do
                check(not ids[id], nm.key .. ' shares its number')
                ids[id] = true
            end
            if nm.ours then ours = ours + 1 end
        end
    end
    check(n > 2000 and zones > 150, n .. ' NMs in ' .. zones .. ' zones')
    same(ours, 24, 'the ones the hunt helper had')
    for _, nm in ipairs(hunt.LIST) do
        local found = nmlist.by_id(nm.id)
        same(found and found.name, nm.name, 'the number of ' .. nm.name)
        check(found.ours, nm.name .. ' is not marked')
    end
    local emperor = nmlist.get('103/Valkurm Emperor')
    same(emperor.kind, 'holder', 'how it appears')
    same(emperor.placeholder, 'Damselfly', 'its placeholder')
    same(emperor.from, 15 * 60, 'its wait') same(emperor.about, true, 'only what players saw')
    local bat = nmlist.get('103/Golden Bat')
    same(bat.from, 5 * 60, 'the wait of Golden Bat') same(bat.about, false, 'the wiki says it plainly')
    nmlist.read(EVERY)
end)

test('without a choice your favourites are the Adoulin NMs, less the ones you had left out', function()
    same(favourites(hunt.state()), 24, 'somebody new')
    same(favourites(hunt.state({died = {}, had = {}})), 24, 'an older file without a choice')
    local s = hunt.state({skip = {[tostring(SLIME.id)] = true}, died = {[tostring(SLIME.id)] = NOW}})
    same(favourites(s), 23, 'one was left out')
    same(s.fav[tostring(SLIME.id)], nil, 'that one')
    same(s.died[tostring(SLIME.id)], NOW, 'its timer stays')
    same(favourites(hunt.state({fav = {}, skip = {}})), 0, 'you took them all out')
    s = hunt.state({fav = {[tostring(SLUG.id)] = true, ['103/Golden Bat'] = true, x = true, ['12'] = true, ['103/Doman'] = 'yes'}})
    same(favourites(s), 2, 'only good ones are read back')
    check(s.fav[tostring(SLUG.id)] and s.fav['103/Golden Bat'], 'those')
end)

test('nothing but your favourites reaches the box, the chat or //hunt', function()
    local c, told = dunes({near = {[DUNES_AT + 0x14E] = '12 yalms N'}}), {}
    same(text(c), nil, 'no favourite here')
    same(#hunt.news(c, told), 0, 'chat')
    check(not table.concat(hunt.list(c), '|'):find('Valkurm'), 'the list')
    check(hunt.choose(c.state, DUNES, 'Valkurm Emperor', true), 'add')
    same(text(c), 'Hunt: Valkurm Dunes\n 1. Valkurm Emperor  E/F-8/9  here, 12 yalms N\n      Placeholder: Damselfly 14A\n      Empress Hairpin', 'the box')
    same(hunt.news(c, told)[1], 'Valkurm Emperor is here, 12 yalms N.', 'chat')
    check(table.concat(hunt.list(c), '|'):find('Valkurm Dunes: Valkurm Emperor %(E/F%-8/9%): from its placeholder, Damselfly 14A'), table.concat(hunt.list(c), '|'))
    hunt.choose(c.state, DUNES, 'Valkurm Emperor', false)
    same(text(c), nil, 'taken out')
    same(hunt.choose(c.state, DUNES, 'Vrtra', true), false, 'not in that zone')
    same(hunt.choose(c.state, DUNES, 'Constructor', true), false, 'no such NM')
end)

test('the words for each kind, and no time where none is known', function()
    local c = dunes()
    local function words(zone, name) return (hunt.status(nmlist.get(zone .. '/' .. name), c)) end
    same(words(DUNES, 'Valkurm Emperor'), 'kill the placeholder', 'a placeholder')
    c.near = {[DUNES_AT + 0x14A] = '8 yalms E'}
    same(words(DUNES, 'Valkurm Emperor'), 'placeholder here, 8 yalms E', 'near you')
    c.near = {}
    same(words(DUNES, 'Doman'), 'for a quest or mission', 'a quest')
    same(words(DUNES, 'Beach Boss'), 'you make it appear', 'an item')
    same(words(DUNES, 'Old Slime'), 'time not known', 'nobody knows')
    hunt.died(c.state, DUNES_AT + 0x1D2, NOW - 125, true)
    same(words(DUNES, 'Old Slime'), 'died 2 min ago', 'it died, and nobody knows when it is back')
    hunt.died(c.state, DUNES_AT + 0x1CC, NOW - 600, true)
    same(words(DUNES, 'Golden Bat'), 'can come again in 50:00', 'its wait')
    hunt.died(c.state, TOMB_AT + 0x10, NOW - 3600, true)
    same(words(TOMB, 'Vrtra'), 'back in about 71 h 00 min', 'days')
    c.date = NOW + 100 * 3600
    same(words(TOMB, 'Vrtra'), 'any time now', 'in its window')
    c.date = NOW + 119.5 * 3600
    same(words(TOMB, 'Vrtra'), 'should be up', 'after it')
    c.date = NOW + 200 * 3600
    same(words(TOMB, 'Vrtra'), 'time not known', 'long after')
    c.date = NOW
    hunt.died(c.state, TOMB_AT + 0x13, NOW - 60, true)
    same(words(TOMB, 'Crypt Trio'), 'died 1 min ago', 'one of three says nothing about the others')
end)

test('its timer is under Elsewhere from an hour before it can be back', function()
    local c = dunes({zone = 230, area = "Southern San d'Oria"})
    hunt.choose(c.state, TOMB, 'Vrtra', true)
    hunt.died(c.state, TOMB_AT + 0x10, NOW, true)
    same(text(c), nil, 'three days before')
    c.date = NOW + 71.5 * 3600
    same(text(c), "Hunt: Southern San d'Oria\nElsewhere\n Vrtra  King Ranperre's Tomb  back in about 30:00", 'nearly')
    c.date = NOW + 72 * 3600 + 5
    same(hunt.news(c, {})[1], "Vrtra can be back any time now, in King Ranperre's Tomb (H-9).", 'chat')
    c.date = NOW + 125 * 3600
    same(text(c), nil, 'long after')
end)

-- The lines of the box under one NM: {text, colour}
local function under(name, c)
    local out, on = {}, false
    for _, l in ipairs(hunt.box(c) or {}) do
        if not l[1]:find('^   ') then on = l[1]:find(name, 1, true) ~= nil
        elseif on then out[#out + 1] = l end
    end
    return out
end
local function said_under(name, c)
    local t = {}
    for i, l in ipairs(under(name, c)) do t[i] = l[1]:sub(7) end
    return table.concat(t, '|')
end

test('every drop has a line of its own: green if it is yours, or grey', function()
    nmlist.read('@103|Valkurm Dunes||\nHoarder|own|001|B-2|60-60|||||Night Cape, Bat Wing, Empress Hairpin\n')
    local c = dunes({names = hunt.names({'Night Cape +2', 'Bat Wing', 'Empress Hairpins'})})
    hunt.choose(c.state, DUNES, 'Hoarder', true)
    local lines = under('Hoarder', c)
    same(#lines, 4, 'how it comes back, and three drops')
    same(lines[2][1] .. ' ' .. lines[2][2], '      Night Cape have', 'an upgraded one counts')
    same(lines[3][1] .. ' ' .. lines[3][2], '      Bat Wing have', 'other items too')
    same(lines[4][1] .. ' ' .. lines[4][2], '      Empress Hairpin miss', 'another name does not count')
    c.names = hunt.names({'Bat Wing'})
    nmlist.read('@103|Valkurm Dunes||\nHoarder|own|001|B-2|60-60|||||Bat Wing +1\n')
    c.state.mine = nil
    same(under('Hoarder', c)[2][2], 'miss', 'the plain one is not the better one')
    nmlist.read(EVERY)
end)

test('a Celestite you traded and an upgraded piece count as yours', function()
    local c = ctx({names = hunt.names({'Caligo Boots +1'}), drops = 'all'})
    c.state.had['30746'] = true
    same(said_under('Stoneskin', c), 'Respawn: 17 to 20 minutes|Nero Leggings|Caligo Boots|Celestite (Conceal)', 'the slime')
    local l = under('Stoneskin', c)
    same(l[2][2] .. ' ' .. l[3][2] .. ' ' .. l[4][2], 'miss have have', 'only the colour says which are yours')
    same(table.concat(hunt.missing(SLIME, c), ', '), 'Nero Leggings', 'what you still miss')
end)

test('drops only for the NM you are close to, for all, or for none', function()
    local c = ctx()
    check(not said_under('Stoneskin', c):find('Caligo') and said_under('Resilient', c):find('Rayless'), 'nowhere near: only the one that can come first')
    c.square = 'D-8'
    check(said_under('Stoneskin', c):find('Caligo') and not said_under('Resilient', c):find('Rayless'), 'the one whose square you are in')
    c.square, c.near = nil, {[SLUG.id] = '9 yalms S'}
    check(not said_under('Stoneskin', c):find('Caligo') and said_under('Resilient', c):find('Rayless'), 'the one near you')
    c.drops = 'all'
    check(said_under('Stoneskin', c):find('Caligo') and said_under('Resilient', c):find('Rayless'), 'all')
    c.drops = 'none'
    check(not text(c):find('Caligo') and not text(c):find('Rayless'), 'none')
    check(text(c):find('Respawn: 17'), 'how it comes back stays')
end)

test('the nearest one shows its drops, not one that is only yellow for its placeholder', function()
    local c = ctx({zone = 268, area = 'Sih Gates', square = 'G-7', drops = 'close'})
    check(said_under('Bruteforce Lyngbakr', c):find('Slate Mitts') and not said_under('Belligerent Acuex', c):find('Celestite'), 'near Lyngbakr: ' .. text(c))
    c = ctx({zone = 268, area = 'Sih Gates', square = 'I-8', drops = 'close'})
    check(said_under('Bruteforce Lyngbakr', c):find('Slate Mitts'), 'in its second place: ' .. text(c))
    c = ctx({zone = 268, area = 'Sih Gates', square = 'I-12', drops = 'close'})
    check(said_under('Belligerent Acuex', c):find('Celestite') and not said_under('Bruteforce Lyngbakr', c):find('Slate Mitts'), 'near Acuex: ' .. text(c))
end)

test('a long list of drops is cut short, and says so', function()
    local rows = {'@103|Valkurm Dunes||'}
    for i = 1, 6 do
        local drops = {}
        for j = 1, 20 do drops[j] = ('Thing %d%02d'):format(i, j) end
        rows[#rows + 1] = ('Hoarder %d|own|%03X|||||||%s'):format(i, i, table.concat(drops, ', '))
    end
    nmlist.read(table.concat(rows, '\n') .. '\n')
    local c = dunes({drops = 'all', names = hunt.names({'Thing 101', 'Thing 120', 'Thing 601'})})
    hunt.choose(c.state, DUNES, nil, true)
    local lines = under('Hoarder 1', c)
    same(#lines, 14, 'how, 12 drops and the rest')
    same(lines[14][1], '      and 8 more, 1 of them yours', 'the rest')
    same(said_under('Hoarder 6', c):match('|(.*)'), '20 drops, 1 of them yours', 'no room left')
    check(#hunt.box(c) <= 60, #hunt.box(c) .. ' lines')
    nmlist.read(EVERY)
end)

test('the place is green when you are in its square', function()
    local c = ctx({square = 'D-8', drops = 'none'})
    local function marked(name) -- the words of its line that are green
        for _, l in ipairs(hunt.box(c)) do
            if l[1]:find(name, 1, true) and l.mark then return l[1]:sub(l.mark[1], l.mark[2]) end
        end
    end
    same(marked('Stoneskin'), 'D-8/D-9', 'its first square')
    same(marked('Resilient'), nil, 'not the other one')
    c.square = 'D-9'
    same(marked('Stoneskin'), 'D-8/D-9', 'its second square')
    c.square = 'D-10'
    same(marked('Stoneskin'), nil, 'next to it')
    c = ctx({zone = 273, area = 'Woh Gates', square = 'H-7', drops = 'none'})
    same(marked('Evanescent'), 'map 2, H-7', 'it names the map it means')
    c = dunes({drops = 'none'})
    hunt.choose(c.state, DUNES, 'Valkurm Emperor', true)
    for _, at in ipairs({'E-8', 'E-9', 'F-8', 'F-9'}) do
        c.square = at
        same(marked('Emperor'), 'E/F-8/9', at)
    end
    c.square = 'G-8'
    same(marked('Emperor'), nil, 'G-8')
end)

test('one you have everything from lists its drops in green, also when you are not close to it', function()
    local c = ctx({have = all_yours(), square = 'L-6'})
    local l = under('Stoneskin', c)
    same(said_under('Stoneskin', c), 'Respawn: 17 to 20 minutes|Nero Leggings|Caligo Boots|Celestite (Conceal)', 'the names')
    same(l[2][2] .. ' ' .. l[3][2] .. ' ' .. l[4][2], 'have have have', 'all green')
end)

test('the first line of an NM is about itself, and its placeholder has its own', function()
    local c = ctx({drops = 'none'})
    hunt.died(c.state, SLUG.id, NOW - 3000)
    hunt.died(c.state, SLIME.id, NOW - 5 * 3600) check(text(c):find('D-8/D-9  ToD: 5:00:00 ago', 1, true), text(c))
    hunt.died(c.state, SLIME.id, NOW - 86399) check(text(c):find('ToD: 23:59:59 ago', 1, true), text(c))
    hunt.died(c.state, SLIME.id, NOW - 86400) check(text(c):find('ToD: 1 day ago', 1, true), text(c))
    hunt.died(c.state, SLIME.id, NOW - 5 * 3600)
    check(text(c):find('Resilient Slug   L-6/L-7  ToD: 50:00 ago', 1, true), text(c))
    c.near = {[SLUG.id - 1] = '9 yalms S'}
    local l = under('Resilient', c)[1]
    check(l[1]:find('here, 9 yalms S$') and l[2] == 'near', l[1])
    c.near, c.timers = {}, false
    check(not text(c):find('ToD:', 1, true), 'no ToD with the kill timers off')
end)

test('the box says how each NM comes back, before any kill was seen', function()
    nmlist.read(table.concat({'@103|Valkurm Dunes||', 'Day Dragon|own|001||1260-1440|||||', 'Fog Bat|own|002|||||in fog||', 'Twins|own|003 004||60-90|||||',
        'Sharer|own|005||480-720||||s|', 'Lottery|holder|006||60-60|Orc|00A 00B 00C 00D|||', 'Lost Lottery|holder|007||||||', 'Rough Lottery|holder|011||18-18|Orc|00A||a|', 'Trader|item|008|||||Beehive Chip||',
        'Odd Trader|item|009|||||||', 'Quester|quest|00E|||||Yomi Okuri||', 'Boss|other|00F|||||battlefield||', 'Riddle||010|||||||', ''}, '\n'))
    local c = dunes({drops = 'none'})
    hunt.choose(c.state, DUNES, nil, true)
    local function how(name)
        for _, nm in ipairs(nmlist.zone(DUNES)) do if nm.name == name then return table.concat(hunt.how(nm), '|') end end
    end
    same(how('Day Dragon'), 'Respawn: 21 to 24 hours', 'hours')
    same(how('Fog Bat'), "pops on its own in fog, how soon isn't known", 'the weather, and no time')
    same(how('Twins'), 'Respawn: 60 to 90 minutes, there are 2', 'two of them')
    same(how('Sharer'), 'Respawn: 8 to 12 hours, shared with another NM', 'a shared timer')
    same(how('Lottery'), 'Placeholder: Orc 00A 00B 00C and more|Can pop again 60 minutes after its ToD', 'numbers')
    same(how('Lost Lottery'), 'Placeholder: Unknown', 'nothing known')
    same(how('Rough Lottery'), 'Placeholder: Orc 00A|Players say it can pop again about 18 minutes after its ToD', 'what players say')
    same(how('Trader'), 'it takes Beehive Chip', 'an item')
    same(how('Odd Trader'), "what it takes isn't known", 'nobody wrote which')
    same(how('Quester'), 'quest or mission: Yomi Okuri', 'a quest')
    same(how('Boss'), 'battlefield', 'another way')
    same(how('Riddle'), "how it appears isn't known", 'nothing at all')
    same(table.concat(hunt.how(CRAKLAW), '|'), 'Placeholder: Hoary Craklaw 039  Respawn: 3 minutes|Players say it can pop again 20 to 60 minutes after its ToD', 'an August one')
    c.zone, c.area = 230, "Southern San d'Oria"
    c.state.died[DUNES .. '/Rough Lottery'], c.state.died[DUNES .. '/Lottery'] = NOW - 90, NOW - 90
    for _, nm in ipairs(nmlist.zone(DUNES)) do
        if nm.name == 'Lottery' then same(hunt.status(nm, c), 'can come again in 58:30', 'a sure wait counts down') end
        if nm.name == 'Rough Lottery' then same(hunt.status(nm, c), 'kill the placeholder', 'a rough one does not') end
    end
    c.state.died[DUNES .. '/Rough Lottery'], c.state.died[DUNES .. '/Lottery'] = nil, nil
    c.state.died[DUNES .. '/Lost Lottery'] = NOW - 90
    check((text(c) or ''):find('Lost Lottery  Valkurm Dunes  ToD: 1:30 ago', 1, true), 'in another zone: ' .. tostring(text(c)))
    nmlist.read(EVERY)
end)

test('kills go by number and name, so ordinary enemies and namesakes never count', function()
    local s = hunt.state()
    same(hunt.died(s, DUNES_AT + 0x14E, NOW, true, 'Damselfly'), false, 'the game has another name for that number')
    same(hunt.died(s, DUNES_AT + 0x100, NOW, true, 'Valkurm Emperor'), false, 'another number')
    same(hunt.died(s, DUNES_AT + 0x14A, NOW, true, 'Damselfly'), false, 'a placeholder needs no note')
    same(next(s.died), nil, 'nothing noted')
    same(hunt.died(s, DUNES_AT + 0x1D2, NOW, true, 'Old Slime'), true, 'the real one')
    same(s.kills['103/Old Slime'].count, 1, 'counted')
    same(s.kills['190/Old Slime'], nil, 'not for its namesake')
    hunt.died(s, TOMB_AT + 0x12, NOW, true)
    hunt.died(s, TOMB_AT + 0x12, NOW + 1, true)
    hunt.died(s, TOMB_AT + 0x13, NOW + 2, true)
    same(s.kills['190/Crypt Trio'].count, 2, 'two of three, one said twice')
    same(hunt.is(DUNES_AT + 0x1D2), true, 'is an NM')
    same(hunt.is(DUNES_AT + 0x14A), false, 'is a placeholder')
    s = hunt.state({kills = s.kills, died = s.died, fav = s.fav})
    same(s.kills['190/Crypt Trio'].count, 2, 'read back')
    same(s.died['103/Old Slime'], NOW, 'its death too')
end)

test('a zone full of favourites does not fill your screen', function()
    local rows = {'@103|Valkurm Dunes||'}
    for i = 1, 40 do rows[#rows + 1] = ('Beast %02d|own|%03X|||||||'):format(i, i) end
    nmlist.read(table.concat(rows, '\n') .. '\n')
    local c = dunes({near = {[DUNES_AT + 40] = '9 yalms S'}})
    hunt.choose(c.state, DUNES, nil, true)
    local lines = hunt.box(c)
    same(#lines, 22, 'lines')
    check(lines[2][1]:find('Beast 40'), 'what is near you comes first: ' .. lines[2][1])
    same(lines[22][1], ' and 30 more', 'the rest')
    nmlist.read(EVERY)
end)

-- The names in the box in their order, for a zone with these NMs: the lines of the list. at(square, seconds, near) moves you there.
local function hunting(...)
    nmlist.read('@103|Valkurm Dunes||\n' .. table.concat({...}, '\n') .. '\n')
    local c = dunes({drops = 'none'})
    hunt.choose(c.state, 258, nil, false)
    hunt.choose(c.state, DUNES, nil, true)
    local function order()
        local names = {}
        for _, l in ipairs(hunt.box(c)) do
            local i, name = l[1]:match('^ (%d+)%. (%a+)')
            if i then
                names[#names + 1] = name
                same(tonumber(i), #names, 'the number of ' .. name)
            end
        end
        return table.concat(names, ' ')
    end
    return c, function(square, seconds, near)
        c.square, c.date, c.near = square, NOW + seconds, near or {}
        order() -- it looks every second: once when you get there, and once a while later
        c.date = c.date + 10
        return order()
    end, order
end
local WEST, MIDDLE, EAST = 'West|own|001|map 2, C-7|60-60|||||', 'Middle|own|002|G/H-6, H-8|60-60|||||', 'East|own|003|M-8/M-9|60-60|||||'

test('the nearest NM is first, and the order follows you around the map', function()
    local _, at = hunting('Lost|own|004||60-60|||||', EAST, WEST, MIDDLE)
    same(at('B-7', 0), 'West Middle East Lost', 'in the west')
    same(at('N-8', 100), 'East Middle West Lost', 'in the east')
    same(at('H-9', 200), 'Middle East West Lost', 'next to the nearest of its squares, and as far from the others: the order of the list')
    same(at('H-15', 300), 'Middle East West Lost', 'far south')
    same(at(nil, 400), 'Lost East West Middle', 'no square known: the order of the list')
    nmlist.read(EVERY)
end)

test('what the game sees near you goes before a nearer square, and an NM before a placeholder', function()
    local _, at = hunting(WEST, MIDDLE, EAST, 'Rare|holder|005|N-9|60-60|Crab|006|||')
    same(at('C-7', 0, {[DUNES_AT + 3] = '40 yalms E', [DUNES_AT + 6] = '5 yalms E'}), 'East Rare West Middle', 'both near')
    nmlist.read(EVERY)
end)

test('on the border of two squares the lines stay where they are', function()
    local c, at, order = hunting('Left|own|001|F-8|60-60|||||', 'Right|own|002|I-8|60-60|||||')
    same(at('G-8', 0), 'Left Right', 'at first')
    for i = 1, 30 do
        c.square, c.date = i % 4 == 0 and 'G-8' or 'H-8', NOW + 100 + i
        same(order(), 'Left Right', 'second ' .. i)
    end
    for i, square in ipairs({'H-8', 'H-9', 'H-10', 'H-9', 'H-10', 'I-10'}) do c.square, c.date = square, NOW + 200 + i order() end
    same(order(), 'Right Left', 'you ride on, a new square every second')
    c.square, c.zone = 'G-8', 190
    hunt.box(c)
    c.zone = DUNES
    same(order(), 'Left Right', 'at once after a change of zone')
    nmlist.read(EVERY)
end)

test('more favourites than fit: the nearest ten, and it still says which others are due', function()
    local rows = {}
    for i = 1, 14 do rows[i] = ('Beast|own|%03X|%s-8|60-60|||||'):format(i, string.char(64 + i)):gsub('Beast', 'Beast' .. string.char(64 + i)) end
    rows[15] = 'Rare|holder|020|P-8|60-60|Crab|021|||'
    local c, at = hunting(unpack(rows))
    check(at('A-8', 0):find('^BeastA BeastB .* BeastJ$'), 'the nearest ten')
    local lines = hunt.box(c)
    same(lines[#lines][1], ' and 5 more, 1 of them due', 'a placeholder nobody killed is only counted')
    c.state.died['103/BeastM'] = c.date - 3700
    lines = hunt.box(c)
    same(lines[#lines - 1][1], ' and 5 more, 2 of them due', 'how many')
    same(lines[#lines][1], '      BeastM M-8', 'which one, and where')
    same(lines[#lines][2], 'due', 'its colour')
    for _, x in ipairs({'K', 'L', 'N'}) do c.state.seen['103/Beast' .. x] = c.date - 60 end
    lines = hunt.box(c)
    same(lines[#lines][1], '      and 1 more that died or were seen', 'not a line for every one')
    c.square, c.state.place = nil, nil
    check(text(c):find(' 1. BeastK', 1, true), 'no square known: the due ones first')
    nmlist.read(EVERY)
end)

test('close to none, the drops are of the nearest one that is due, or else the nearest', function()
    local c, at = hunting('West|own|001|C-7|60-60|||||Fang', 'Middle|own|002|H-8|60-60|||||Claw', 'East|own|003|M-8|60-60|||||Tail')
    c.drops = 'close'
    at('N-8', 0)
    check(text(c):find('Tail') and not text(c):find('Claw') and not text(c):find('Fang'), 'the nearest: ' .. text(c))
    c.state.died['103/West'], c.state.died['103/Middle'] = c.date - 3700, c.date - 3700
    check(text(c):find('Claw') and not text(c):find('Tail') and not text(c):find('Fang'), 'the nearest due one: ' .. text(c))
    nmlist.read(EVERY)
end)

test('//hunt add finds an NM anywhere, and //hunt skip looks at your favourites', function()
    local c = dunes()
    local ok, words = hunt.pick(c, 'emperor', true)
    check(ok and words:find('Valkurm Emperor in Valkurm Dunes is now a favourite'), words)
    ok, words = hunt.pick(c, 'old slime', true)
    check(ok and words:find('Valkurm Dunes'), 'the one where you are: ' .. words)
    c.zone = 230
    hunt.choose(c.state, DUNES, 'Old Slime', false)
    ok, words = hunt.pick(c, 'old slime', true)
    check(not ok and words:find('Old Slime %(Valkurm Dunes%)') and words:find("Old Slime %(King Ranperre's Tomb%)"), 'it asks which: ' .. words)
    hunt.choose(c.state, TOMB, 'Old Slime', true)
    ok, words = hunt.pick(c, 'old', false)
    check(ok and words:find("King Ranperre's Tomb is no longer a favourite"), words)
    hunt.choose(c.state, RALA, 'Stoneskin Slime', false)
    ok, words = hunt.pick(c, 'slime', true)
    check(ok and words:find('Stoneskin Slime'), 'one of the Adoulin ones you had left out: ' .. words)
end)

test('//hunt skip takes out the one where you are when two favourites share a name', function()
    local c = dunes({zone = TOMB})
    hunt.choose(c.state, DUNES, 'Old Slime', true)
    hunt.choose(c.state, TOMB, 'Old Slime', true)
    c.zone = 230
    local ok, words = hunt.pick(c, 'old slime', false)
    check(not ok and words:find('Which one'), 'somewhere else it asks: ' .. words)
    c.zone = TOMB
    ok, words = hunt.pick(c, 'old', false)
    check(ok and words:find("King Ranperre's Tomb is no longer"), words)
    same(c.state.fav['103/Old Slime'], true, 'the other one stays')
end)

test('no countdown where another one can come: a shared timer, or several with a placeholder', function()
    nmlist.read('@103|Valkurm Dunes||\nEba|own|001||480-720||||s|\nTwo Kings|holder|002 003||60-60|Orc|004|||\nLone King|holder|005||60-60|Orc|006|||\n')
    local c = dunes()
    hunt.choose(c.state, DUNES, nil, true)
    for _, n in ipairs({1, 2, 5}) do hunt.died(c.state, DUNES_AT + n, NOW - 600, true) end
    local function words(name) return (hunt.status(nmlist.get('103/' .. name), c)) end
    same(words('Eba'), 'died 10 min ago', 'it shares its timer')
    same(words('Two Kings'), 'kill the placeholder', 'there are two')
    same(words('Lone King'), 'can come again in 50:00', 'only one')
    c.date = NOW + 9 * 3600
    same(#hunt.news(c, {}), 0, 'nothing in chat about when')
    nmlist.read(EVERY)
end)

test('the Hunts page gets your favourites, and news only of the ones that need it', function()
    local c = dunes()
    same(#hunt.others(c), 0, 'nothing yet')
    hunt.choose(c.state, DUNES, 'Golden Bat', true)
    hunt.died(c.state, DUNES_AT + 0x1CC, NOW - 600, true)
    hunt.died(c.state, DUNES_AT + 0x1D2, NOW - 60, false)
    local rows = hunt.others(c)
    same(#rows, 2, 'a favourite, and one that died')
    same(rows[1].key, '103/Golden Bat', 'the key')
    same(rows[1].words, 'can come again in 50:00', 'the timer')
    same(rows[1].from, NOW + 3000, 'when')
    same(rows[1].till, nil, 'then it is up to the placeholder')
    same(rows[1].count, 1, 'your kill')
    same(rows[2].count, 0, 'not yours')
    local keys = hunt.favourites(c.state)
    same(#keys, 25, 'favourites')
    same(keys[25], '103/Golden Bat', 'the new one')
    check(hunt.choose(c.state, nil, nil, false), 'all out')
    same(#hunt.favourites(c.state), 0, 'none left')
    same(hunt.choose(c.state, nil, nil, true), false, 'all in is too much')
end)

nmlist.read()
start_addon()
local displays, json = require('lib/displays'), require('lib/json')
local FILE = windower.addon_path .. 'data/Tester_hunt.json'
local function box() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('Hunt: ', 1, true) then return (b.text:gsub('\\cs%b()', ''):gsub('\\cr', '')) end end end
local function go(zone)
    fire('incoming chunk', 0x00B, ('\0'):rep(40), '', false, false)
    game.zone = zone
    fire('zone change', zone, 0)
    fire('incoming chunk', 0x01D, ('\0'):rep(40), '', false, false)
    play(12)
end
local function die(id, message)
    local data = bytes(0, 4) .. bytes(ME, 4) .. bytes(id, 4) .. bytes(0, 12) .. bytes(message or 6, 2) .. bytes(0, 2)
    fire('incoming chunk', 0x029, data, data, false, false)
end
-- Whether these words are green in the box
local function green(words)
    for _, b in pairs(boxes) do
        if b.shown and b.text and b.text:find('Hunt: ', 1, true) then
            for colour, said in b.text:gmatch('\\cs%((.-)%)(.-)\\cr') do
                if said:match('^%s*(.-)%s*$') == words then return colour == '110,205,110' or colour == '130,255,130' end
            end
        end
    end
    return false
end
local function put(at, id) game.items.inventory[at] = {id = id or 0, count = id and 1 or 0, status = 0, slot = at, bazaar = 0} end
local function changed()
    fire('incoming chunk', 0x020, ('\0'):rep(40), '', false, false)
    play(3)
end

test('it starts on, and stays hidden outside a hunt', function()
    same(displays.find('hunt').on, true, 'on')
    same(box(), nil, 'the box')
end)

test('an NM near you, its death and its chest', function()
    go(RALA)
    check(box():find('Stoneskin Slime  D%-8/D%-9  ToD: Unknown'), box())
    local nm = add_mob({id = SLIME.id, name = 'Stoneskin Slime', x = 10, y = 0})
    clear()
    play(2)
    check(box():find('here, 10 yalms E'), box())
    check(said('Hunt: Stoneskin Slime is here, 10 yalms E%.'), 'not said')
    die(SLIME.id, 20) -- somebody else's
    play(2)
    check(box():find('Treasure Chest  2:5%d left'), box())
    check(box():find('back in about 16:5%d'), box())
    game.mobs[nm.id] = nil
    clear()
    play(130)
    check(said('the Treasure Chest goes away in 1 minute'), 'the chest is not said')
end)

test('the box asks the game which square you are in', function()
    local old, map = windower.ffxi.get_position, windower.ffxi.get_map_data
    windower.ffxi.get_position, windower.ffxi.get_map_data = function() return '(D-9)' end, function() return 0, 100, 100 end
    game.mobs[SLIME.id] = nil
    play(2)
    check(green('D-8/D-9'), 'the place is green')
    windower.ffxi.get_position = function() return '(?-?)' end
    play(2)
    check(box() and not green('D-8/D-9'), 'where the game does not know')
    windower.ffxi.get_position = function() error('no map') end
    play(2)
    check(box() and not green('D-8/D-9'), 'an error there does no harm')
    windower.ffxi.get_position, windower.ffxi.get_map_data = old, map
end)

test('something else with that number is not the NM', function()
    add_mob({id = SLUG.id, name = 'Something', x = 10, y = 0})
    add_mob({id = SLUG.id - 1, name = 'New Moon Bats', x = 0, y = 12})
    play(2)
    check(box():find('Placeholder: New Moon Bats 056  here, 12 yalms N', 1, true), box())
    game.mobs[SLUG.id], game.mobs[SLUG.id - 1] = nil, nil
end)

test('the timer goes on in another area and after a restart', function()
    go(230)
    check(box():find('Elsewhere\n Stoneskin Slime  Rala Waterways  back in about'), tostring(box()))
    ap('show hunt off')
    play(1)
    same(box(), nil, 'switched off')
    ap('show hunt on')
    play(2)
    check(box():find('back in about'), 'after a restart: ' .. tostring(box()))
    same(json.decode(read_file(FILE)).died[tostring(SLIME.id)] ~= nil, true, 'saved')
end)

test('bags that are empty while you change area cost you nothing', function()
    put(5, 24327)
    put(6, 1066)
    changed()
    fire('incoming chunk', 0x00B, ('\0'):rep(40), '', false, false)
    local real = game.items.inventory
    game.items.inventory = {{id = 4096, count = 1, status = 0, slot = 1}, max = 80, count = 1, enabled = true} -- the keys aren't there yet
    game.zone = ADOULIN
    fire('zone change', ADOULIN, 0)
    fire('incoming chunk', 0x020, ('\0'):rep(40), '', false, false)
    play(4)
    game.items.inventory = real
    fire('incoming chunk', 0x01D, ('\0'):rep(40), '', false, false)
    play(12)
    check(green('Orvail Chest Key') and not green('Orvail Box Key'), box())
    same(json.decode(read_file(FILE)).sold['1066'], nil, 'it looks newly bought')
end)

test('buying a key and using it', function()
    put(7, 1065)
    changed()
    check(green('Orvail Box Key'), box())
    put(7)
    changed()
    check(not green('Orvail Box Key') and box():find('Orvail Box Key  sold again in 33:%d%d'), box()) -- at 10:00 there
end)

test('the commands', function()
    clear()
    command('hunt')
    play(0.5)
    check(said('Hunt: You miss 39 pieces and 13 Celestites'), 'the list')
    command('hunt got regen')
    play(0.5)
    check(said('Celestite %(Regen%)'), 'got')
    clear()
    command('hunt')
    play(0.5)
    check(said('12 Celestites'), 'after got')
    command('hunt miss regen')
    command('hunt got')
    command('hunt nonsense')
    command('hunt help')
    play(0.5)
    check(said('//hunt got <name>') and said('no //hunt nonsense'), 'help')
    command('hunt box')
    play(2)
    same(box(), nil, 'the box is off')
    command('hunt box')
    command('hunt tell')
    play(1)
    clear()
    go(RALA)
    add_mob({id = SLIME.id, name = 'Stoneskin Slime', x = 10, y = 0})
    play(2)
    check(box() and not said('is here'), 'said with the lines off')
end)

test('the choices on the page work', function()
    local d = displays.find('hunt')
    same(d.env.settings.drops, 'close', 'drops')
    same(browse('POST', '/tool', json.encode({key = 'hunt', id = 'drops', value = 'all'})), 200, 'drops on the page')
    same(d.env.settings.drops, 'all', 'all drops')
    clear()
    command('hunt drops none')
    play(0.5)
    check(d.env.settings.drops == 'none' and said('drops'), '//hunt drops')
    command('hunt drops some')
    play(0.5)
    same(d.env.settings.drops, 'none', 'no such choice')
    command('hunt drops close')
    play(0.5)
    same(d.env.settings.drops, 'close', 'back')
    same(d.env.settings.show, true, 'show')
    local status = browse('POST', '/tool', json.encode({key = 'hunt', id = 'elsewhere', value = false}))
    same(status, 200, 'the answer')
    same(d.env.settings.elsewhere, false, 'elsewhere')
end)

test('another character has its own file, and a damaged file starts empty', function()
    local f = io.open(windower.addon_path .. 'data/Other_hunt.json', 'w')
    f:write('{"died": {')
    f:close()
    game.player.name = 'Other'
    play(3)
    check(said('Other_hunt.json could not be read'), 'the damaged file')
    die(SLUG.id)
    play(2)
    local other, first = json.decode(read_file(windower.addon_path .. 'data/Other_hunt.json')), json.decode(read_file(FILE))
    check(other.died[tostring(SLUG.id)] and not other.died[tostring(SLIME.id)], 'the file of the other')
    check(first.died[tostring(SLIME.id)] and not first.died[tostring(SLUG.id)], 'the file of the first')
    game.player.name = 'Tester'
end)

test('the Zone page asks for the NMs around you', function()
    local function ask()
        local status, body = browse('GET', '/nms')
        same(status, 200, 'the answer')
        return json.decode(body)
    end
    local function find(a, name) for _, r in ipairs(a.rows) do if r.name == name then return r end end end
    game.mobs[SLIME.id] = nil
    go(RALA)
    local nm = add_mob({id = SLIME.id, name = 'Stoneskin Slime', x = 20, y = 0, distance = 400})
    play(2)
    local a = ask()
    same(a.zone, 'Rala Waterways', 'the zone')
    same(a.hunt, true, 'the hunt helper is on')
    same(find(a, 'Stoneskin Slime').words, 'here, 20 yalms E', 'near you')
    check(#find(a, 'Stoneskin Slime').missing > 0, 'what you miss')
    same(a.near['Stoneskin Slime'], 20, 'near you, for any enemy')

    ap('show hunt off')
    play(1)
    a = ask()
    same(a.hunt, false, 'switched off')
    same(a.hunting, true, 'but there could be timers here')
    same(find(a, 'Stoneskin Slime').words, nil, 'no timer')
    same(find(a, 'Stoneskin Slime').at, 'D-8/D-9', 'still its place')
    same(a.near['Stoneskin Slime'], 20, 'still near you')

    nm.hpp = 0
    same(ask().near['Stoneskin Slime'], nil, 'a dead one is not near you')
    game.mobs[nm.id] = nil
    ap('show hunt on')
    go(230)
    a = ask()
    same(#a.rows, 0, 'no NMs of the hunt helper in town')
    same(a.hunting, false, 'and no timers to switch on')
end)

test('the Hunts page chooses, and it is still so after a restart', function()
    local function ask()
        local status, body = browse('GET', '/hunts')
        same(status, 200, 'the answer')
        return json.decode(body)
    end
    local function choose(t) return browse('POST', '/hunts', type(t) == 'string' and t or json.encode(t)) end
    go(RALA)
    local a = ask()
    same(a.on, true, 'on')
    same(a.here, RALA, 'where you are')
    same(#a.areas, 13, 'areas')
    local status, body = choose({zone = RALA, name = 'Resilient Slug', on = false})
    same(status, 200, body)
    same(json.decode(body).areas[1].nms[2].on, false, 'the new state')
    check(box():find('Stoneskin Slime') and not box():find('Resilient Slug'), box())
    same(choose({zone = RALA, name = 'Fafnir', on = false}), 400, 'an NM that is not there')
    same(choose({zone = RALA, name = 5, on = false}), 400, 'a wrong name')
    same(choose({zone = RALA}), 400, 'no choice')
    same(choose('['), 400, 'not JSON')
    ap('show hunt off')
    play(1)
    same(ask().on, false, 'off')
    same(choose({zone = RALA, on = false}), 400, 'a choice while it is off')
    ap('show hunt on')
    play(2)
    check(box():find('Stoneskin Slime') and not box():find('Resilient Slug'), 'after a restart: ' .. tostring(box()))
    check(choose({zone = RALA, on = false}) == 200, 'none')
    play(2)
    check(not tostring((box())):find('Slime'), 'none there: ' .. tostring((box())))
    choose({zone = RALA, on = true})
    play(2)
    check(box():find('Resilient Slug'), 'all again')
end)

test('the same with //hunt', function()
    clear()
    command('hunt skip slime')
    play(2)
    check(said('Stoneskin Slime') and not box():find('Stoneskin Slime'), box())
    command('hunt none')
    play(2)
    check(not tostring((box())):find('Slug'), 'none')
    command('hunt all')
    play(2)
    check(box():find('Stoneskin Slime') and box():find('Resilient Slug'), 'all')
    clear()
    command('hunt skip')
    command('hunt help')
    play(1)
    check(said('//hunt skip slime') and said('//hunt none'), 'help')
    go(230)
    clear()
    command('hunt none')
    play(1)
    check(said('there are no known NMs here'), 'in town')
end)

test('it tells your kill and your party\'s from somebody else\'s, and keeps them after a restart', function()
    local function worm()
        for _, a in ipairs(json.decode(select(2, browse('GET', '/hunts'))).areas) do for _, m in ipairs(a.nms) do if m.name == 'Runic Worm' then return m end end end
    end
    local function kill(claim, actor)
        play(120)
        local m = add_mob({id = WORM.id, name = 'Runic Worm', x = 10, y = 0, claim_id = claim})
        play(2)
        m.hpp = 0
        local data = bytes(0, 4) .. bytes(actor, 4) .. bytes(WORM.id, 4) .. bytes(0, 12) .. bytes(6, 2) .. bytes(0, 2)
        fire('incoming chunk', 0x029, data, data, false, false)
        play(1)
        game.mobs[m.id] = nil
    end
    go(DHO)
    kill(987654, 987654)
    same(worm().count, 0, "somebody else's")
    check(worm().killed, 'but it was seen')
    kill(ME, 987654)
    same(worm().count, 1, 'you had claimed it')
    kill(0, ME)
    same(worm().count, 2, 'you gave the last hit')
    go(230)
    ap('show hunt off')
    play(1)
    ap('show hunt on')
    play(3)
    same(worm().count, 2, 'after a restart')
    same(#worm().kills, 2, 'the times')
    clear()
    command('hunt kills')
    play(1)
    check(said('Runic Worm: 2 kills'), 'the command')
end)

test('any NM on the page can be a favourite, and it stays one after a restart', function()
    local EMPEROR = nmlist.get('103/Valkurm Emperor')
    local function choose(t) return browse('POST', '/hunts', json.encode(t)) end
    local status, list = browse('GET', '/nmlist')
    same(status, 200, 'the list')
    check(list:find('@103|Valkurm Dunes|', 1, true), 'has the zones')
    go(103)
    add_mob({id = EMPEROR.ids[1], name = 'Valkurm Emperor', x = 10, y = 0})
    command('hunt tell') -- off since the test of the commands
    clear()
    play(2)
    same(box(), nil, 'not a favourite')
    check(not said('Valkurm Emperor'), 'chat says nothing')
    local body
    status, body = choose({zone = 103, name = 'Valkurm Emperor', on = true})
    same(status, 200, body)
    check(table.concat(json.decode(body).fav, ','):find('103/Valkurm Emperor', 1, true), 'on the page')
    play(2)
    check(tostring((box())):find('Valkurm Emperor .* here, 10 yalms E'), tostring((box())))
    check(said('Valkurm Emperor is here'), 'in chat')
    ap('show hunt off')
    play(1)
    ap('show hunt on')
    play(3)
    check(tostring((box())):find('Valkurm Emperor'), 'after a restart')
    game.mobs[EMPEROR.ids[1]].name = 'Damselfly'
    die(EMPEROR.ids[1])
    play(1)
    same(json.decode(read_file(FILE)).died['103/Valkurm Emperor'], nil, 'another name under that number')
    game.mobs[EMPEROR.ids[1]].name = 'Valkurm Emperor'
    die(EMPEROR.ids[1])
    play(1)
    check(json.decode(read_file(FILE)).died['103/Valkurm Emperor'], 'the real one')
    local a = json.decode(select(2, browse('GET', '/nms')))
    same(a.hunting, true, 'the Zone page offers the choice there')
    same(choose({on = true}), 400, 'every NM of the game')
    same(choose({zone = 103, name = 'Valkurm Emperor', on = false}), 200, 'out again')
end)

test('kill timers off: no countdown, no kills and no chest, but what is near you still shows', function()
    local c = ctx()
    hunt.died(c.state, SLIME.id, NOW - 60, true)
    hunt.died(c.state, SLUG.id - 1, NOW - 60, true)
    c.state.seen[SLIME.key] = NOW - 30
    c.timers = false
    same(hunt.status(SLIME, c), 'not near you', 'a timed one')
    same(hunt.status(SLUG, c), 'kill the placeholder', 'one with a placeholder')
    for _, l in ipairs(hunt.box(c)) do check(not l[1]:find('left', 1, true) and not l[1]:find('back in ', 1, true), l[1]) end
    same(#hunt.news(c, {}), 0, 'nothing in chat')
    local row = hunt.areas(c)[1].nms[1]
    same(row.killed, nil, 'when it died') same(row.count, 0, 'your kills') same(#row.kills, 0, 'their times') same(row.from, nil, 'when it is back')
    c.near[SLIME.id] = '10 yalms E'
    same(hunt.status(SLIME, c), 'here, 10 yalms E', 'near you')
    hunt.look(c)
    c.near[SLIME.id], c.timers = nil, nil
    check(hunt.status(SLIME, c):find('^back in about'), 'what it knew is kept, and what you saw meanwhile is not used: ' .. hunt.status(SLIME, c))
end)

test('Kill timers has its own switch, and Hunts goes on without it', function()
    local parts = require('lib/parts')
    local function saved() return json.decode(read_file(FILE)) end
    local function state() return json.decode(select(2, browse('GET', '/hunts'))) end
    go(230)
    ap('use everything')
    command('hunt all') -- nothing here, it only has to be harmless
    browse('POST', '/hunts', json.encode({zone = RALA, on = true}))
    go(RALA)
    game.mobs[SLIME.id] = nil
    die(SLIME.id)
    play(2)
    local before = saved().died[tostring(SLIME.id)]
    check(before and box():find('back in about'), tostring(box()))
    local kills = json.encode(saved().kills)

    clear()
    ap('use kill timers off')
    check(said('Kill timers are off'), 'the switch')
    same(parts.uses('killtimers'), false, 'off') same(parts.uses('hunts'), true, 'Hunts stays on')
    play(2)
    check(box():find('Stoneskin Slime') and not box():find('back in about') and not box():find('left'), tostring(box()))
    play(100)
    add_mob({id = SLIME.id, name = 'Stoneskin Slime', x = 10, y = 0, claim_id = ME})
    play(2)
    check(box():find('here, 10 yalms E'), 'near you')
    game.mobs[SLIME.id] = nil
    die(SLIME.id)
    play(2)
    same(saved().died[tostring(SLIME.id)], before, 'nothing new is written') same(json.encode(saved().kills), kills, 'your kills are kept')
    clear()
    command('hunt kills')
    play(1)
    check(said('Kill timers are off. Type //ap use kill timers on'), 'the command')
    same(state().areas[1].nms[1].killed, nil, 'the Hunts page')
    check(browse('POST', '/hunts', json.encode({zone = RALA, name = 'Resilient Slug', on = false})) == 200, 'favourites can be changed')
    browse('POST', '/hunts', json.encode({zone = RALA, name = 'Resilient Slug', on = true}))

    ap('use kill timers on')
    play(1)
    same(state().areas[1].nms[1].killed, before, 'back as it was')
    ap('use hunts off')
    same(parts.uses('killtimers'), false, 'they need Hunts')
    clear()
    ap('use kill timers on')
    check(said('Hunts are off'), 'and it says so')
    ap('use hunts on')
    same(parts.uses('killtimers'), true, 'on again')
end)

------------------------------------------------------------------ Slack

local LINK, SLACK_FILE = 'https://hooks.slack.com/services/T0AB/B0CD/efGH12', windower.addon_path .. 'data/slack.txt'
local function posted(pattern)
    for _, p in ipairs(slacked) do
        local text = json.decode(p.body).text
        if text:find(pattern) then return text end
    end
end
local function forget_posts() for i = #slacked, 1, -1 do slacked[i] = nil end end

test('what goes to Slack about one NM: it is up, you fight it, you killed it, it can be back', function()
    local c, told = ctx({ours = {}}), {}
    local function news(after)
        c.date = NOW + after
        local _, posts = hunt.news(c, told)
        local t = {}
        for i, p in ipairs(posts) do t[i] = (p.ping and '! ' or '') .. p.text end
        return table.concat(t, '|')
    end
    hunt.died(c.state, SLIME.id, NOW - 9000, true)
    same(news(0), '', 'an old death')
    c.near[SLIME.id] = '23 yalms NE'
    same(news(1), '! Stoneskin Slime is up near you, 23 yalms NE, in Rala Waterways (D-8/D-9).', 'up')
    same(news(2), '', 'up again')
    c.ours[SLIME.id] = true
    same(news(3), 'You are fighting Stoneskin Slime, in Rala Waterways (D-8/D-9).', 'the fight')
    c.ours[SLIME.id] = false
    same(news(4), '', 'the claim is lost')
    c.ours[SLIME.id] = true
    same(news(5), '', 'the claim is back')
    hunt.died(c.state, SLIME.id, NOW + 60, true)
    same(news(60), 'You killed Stoneskin Slime, in Rala Waterways (D-8/D-9).', 'the kill')
    hunt.died(c.state, SLIME.id, NOW + 61, true)
    same(news(61), '', 'the kill again')
    c.near[SLIME.id], c.ours[SLIME.id] = nil, nil
    same(news(61 + 17 * 60), '! Stoneskin Slime can be back any time now, in Rala Waterways (D-8/D-9).', 'back')
    c.near[SLIME.id], c.ours[SLIME.id] = '5 yalms N', true
    check(news(1200):find('^! .-up near you.-|You are fighting'), 'the next one')
    hunt.died(c.state, SLIME.id, NOW + 1300, false)
    check(news(1300):find('^Somebody else killed Stoneskin Slime'), 'not yours')
end)

test('nothing goes to Slack about an NM that is no favourite', function()
    local c, told = ctx({ours = {[SLIME.id] = true}, near = {[SLIME.id] = '5 yalms N'}}), {}
    hunt.choose(c.state, nil, nil, false)
    same(#select(2, hunt.news(c, told)), 0, 'near')
    hunt.died(c.state, SLIME.id, NOW + 60, true)
    c.date = NOW + 61
    same(#select(2, hunt.news(c, told)), 0, 'dead')
end)

test('//hunt slack: the link, a test, and an NM that comes up', function()
    ap('use everything')
    game.mobs[SLIME.id] = nil
    go(RALA)
    browse('POST', '/hunts', json.encode({zone = RALA, on = true}))
    forget_posts() clear()
    command('hunt slack https://example.com/services/T0/B0/x')
    play(1)
    check(said('not a Slack link'), 'another site')
    command('hunt slack test')
    play(1)
    check(said('there is no link yet') and #slacked == 0, 'without a link')
    command('hunt slack ' .. LINK)
    play(3)
    same(read_file(SLACK_FILE), LINK, 'the file')
    check(said('Slack has it') and posted('AutoPilot can post here'), 'the test')
    same(slacked[1].path, '/services/T0AB/B0CD/efGH12', 'where it goes')
    check(not said('efGH12'), 'the link is in chat')

    forget_posts()
    play(310) -- it was near you in an earlier test
    add_mob({id = SLIME.id, name = 'Stoneskin Slime', x = 10, y = 0, claim_id = 0})
    play(4)
    check(posted('^<!channel> Stoneskin Slime is up near you, 10 yalms E'), 'up')
    game.mobs[SLIME.id].claim_id = ME
    play(4)
    check(posted('^You are fighting Stoneskin Slime'), 'the fight')
    die(SLIME.id)
    play(4)
    check(posted('^You killed Stoneskin Slime'), 'the kill')
    same(#slacked, 3, 'how many')
    game.mobs[SLIME.id] = nil
end)

test('Slack that does not answer is tried again, and a link it does not know is said once', function()
    forget_posts() clear()
    slack_says = '500 Oops'
    command('hunt slack test')
    play(30)
    same(#slacked, 2, 'tried again')
    slack_says = '200 OK'
    play(30)
    check(#slacked == 3 and said('Slack has it'), 'the third time')
    slack_says = '404 Not Found'
    command('hunt slack test')
    play(60)
    check(#slacked == 4 and said('does not take your link'), 'a wrong link')
    slack_says = '200 OK'
    command('hunt slack off')
    play(1)
    same(read_file(SLACK_FILE), nil, 'the link is gone')
    command('hunt slack test')
    play(5)
    same(#slacked, 4, 'nothing more is sent')
end)
