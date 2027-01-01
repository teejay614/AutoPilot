-- The last things you did, in the main box: lib/history.lua, and its tick in lib/mainbox.lua.
local history, mainbox = require('lib/history'), require('lib/mainbox')
start_addon()
local mob
local function begin(main, sub)
    become(main, sub)
    fire('zone change', 291, 291)
    game.party.p1, game.mobs[BUDDY] = nil, nil
    add_friend('p1', BUDDY, 'Buddy')
    mob = add_mob({id = 5000, name = 'Test Crab'})
    history.clear()
    ap('on') play(1) clear()
end
-- What it says, without the times
local function lines(count)
    local out = {}
    for i, r in ipairs(history.lines(count or 15)) do
        check(r.time:find('^%d%d:%d%d:%d%d$'), 'the time: ' .. r.time)
        out[i] = r.name .. (r.result ~= '' and '  ' .. r.result or '')
    end
    return out
end
local function all(count) return table.concat(lines(count), ' | ') end
local function main_box()
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('AutoPilot ', 1, true) then return (b.text:gsub('\\cs%b()', ''):gsub('\\cr', '')) end end
    return ''
end
local function ja(name, target, message, param) act(ME, 6, id_of('job_abilities', name), target, {message = message or 100, param = param or 0}) end

test('what you did is listed from old to new, with what came of it', function()
    begin('WAR', 'DNC')
    ja('Berserk', ME)
    ja('Provoke', mob.id)
    act(ME, 1, 0, mob.id, {message = 1, param = 300}) -- a swing
    act(ME, 2, 0, mob.id, {message = 352, param = 300}) -- a shot
    end_ws(ME, 'Savage Blade', mob.id, {param = 12345})
    act(ME, 3, id_of('job_abilities', 'Jump'), mob.id, {message = 110, param = 500}) -- comes in like a weaponskill
    begin_cast(ME, 'Cure IV', BUDDY)
    end_cast(ME, 'Cure IV', BUDDY, 7, 812)
    end_cast(ME, 'Haste', BUDDY, 230, 33)
    act(ME, 5, id_of('items', 'Hi-Potion'), ME, {message = 24, param = 100})
    end_ws(BUDDY, 'Upheaval', mob.id) -- not yours
    same(all(), 'Berserk | Provoke  Test Crab | Savage Blade  12,345 | Jump  500 | Cure IV  Buddy 812 HP | Haste  Buddy | Hi-Potion  100 HP')
    same(all(3), 'Cure IV  Buddy 812 HP | Haste  Buddy | Hi-Potion  100 HP', 'the newest 3')
end)

test('what AutoPilot does is in it, once it really happened', function()
    begin('WAR', 'SAM')
    wear('main', 'Bravura')
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    fight(mob)
    play(3) clear()
    game.player.vitals.tp = 1000
    check(wait_for('^/ws', 5), 'no weaponskill')
    same(all(), '', 'it was only sent')
    local name = did('^/ws'):match('"(.-)"')
    end_ws(ME, name, mob.id, {param = 2000})
    same(all(), name .. '  2,000')
end)

test('several enemies or friends make one line', function()
    begin('WAR', 'WHM')
    local function many(category, param, message, ...)
        local targets = {}
        for i, n in ipairs({...}) do targets[i] = {id = 5000 + i, actions = {{message = type(n) == 'table' and n[1] or message, param = type(n) == 'table' and 0 or n}}} end
        fire('action', {actor_id = ME, category = category, param = param, targets = targets})
    end
    many(3, id_of('weapon_skills', 'Circle Blade'), 185, 1000, 2000, 3000)
    many(4, id_of('spells', 'Sleepga'), 236, {85}, 2, 2) -- one of them resisted
    same(all(), 'Circle Blade  6,000 on 3 | Sleepga  on 2')
end)

test('a try that fails again and again is one line, and one that never went off is none', function()
    begin('RDM', 'COR')
    end_cast(ME, 'Slow II', mob.id, 85) end_cast(ME, 'Slow II', mob.id, 85) end_cast(ME, 'Slow II', mob.id, 85)
    end_cast(ME, 'Paralyze II', mob.id, 75)
    end_ws(ME, 'Savage Blade', mob.id, {message = 188, param = 0})
    act(ME, 8, 28787, mob.id, {message = 0, param = id_of('spells', 'Slow II')}) -- interrupted
    ja('Berserk', ME, 29) -- paralysed
    end_cast(ME, 'Slow II', mob.id, 236, 13) end_cast(ME, 'Slow II', mob.id, 236, 13)
    ja("Samurai Roll", ME, 420, 7) ja('Samurai Roll', ME, 426, 12)
    same(all(), 'Slow II  resisted x3 | Paralyze II  no effect | Savage Blade  missed | Slow II  Test Crab | Slow II  Test Crab | Samurai Roll  7 | Samurai Roll  bust')
end)

test('it keeps no more than the most you can choose, and lines fit the box', function()
    begin('WAR', 'DNC')
    for i = 1, 40 do end_ws(ME, 'Savage Blade', mob.id, {param = i}) end
    local L = lines(100)
    same(#L, history.MOST, 'kept') same(L[1], 'Savage Blade  26', 'the oldest') same(L[#L], 'Savage Blade  40', 'the newest')
    mob.name = 'A Crab With A Very Long Name'
    act(ME, 5, id_of('items', 'Starlight Picture Frame'), mob.id, {message = 28, param = 0})
    for _, r in ipairs(history.lines(15)) do check(#r.time + 1 + #r.name + 2 + #r.result <= 44, 'too wide: ' .. r.name .. r.result) end
end)

test('another character starts with none', function()
    begin('WAR', 'DNC')
    ja('Berserk', ME)
    fire('logout')
    same(all(), '')
end)

test('the tick, the number of lines, and full, small and timers', function()
    local s = {overlay = 'full', box_shows = '', box_history = 5}
    for _, name in ipairs({'full', 'small', 'timers'}) do
        mainbox.preset(s, name)
        check(not mainbox.shows(s).history, 'on with ' .. name)
    end
    same(mainbox.lines(s), 5, 'to begin with')
    same(mainbox.lines(s, '99'), 15, 'most') same(mainbox.lines(s, '1'), 3, 'least') same(mainbox.lines(s), 3, 'kept')
    s.box_history = 'oops' same(mainbox.lines(s), 5, 'a mistake in the file')

    begin('WAR', 'DNC')
    ap('overlay full') play(1)
    for i = 1, 8 do end_ws(ME, 'Savage Blade', mob.id, {param = i}) end
    play(1)
    check(not main_box():find('Savage Blade  %d'), 'it shows before you tick it')
    ap('overlay history on') play(1)
    local shown = {}
    for n in main_box():gmatch('%d%d:%d%d:%d%d Savage Blade  (%d)') do shown[#shown + 1] = n end
    same(table.concat(shown), '45678', 'the box')
    local function page() return select(2, browse('GET', '/state')):match('\noverlay\t%l+' .. ('\t%d'):rep(7) .. '\t([%l,]+\t%d+)') end
    same(page(), 'list,names,chain,history\t5', 'the page')
    same(browse('POST', '/overlay', 'history 3'), 200, 'from the page') play(1)
    same(page(), 'list,names,chain,history\t3', 'fewer')
    ap('overlay history off') play(1)
    check(not main_box():find('Savage Blade  %d'), 'still there')
    ap('overlay history 8') play(1)
    check(said('Recent actions in the main box ON, 8 lines'), 'not said')
    same(page(), 'list,names,chain,history\t8', 'a number ticks it')
    ap('overlay full') play(1)
    check(not main_box():find('Savage Blade  %d'), 'full has it')
end)
