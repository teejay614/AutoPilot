-- The settings that are the same for every job: what a job or character has today stays, until you change one. Then it counts everywhere.
local every, parts = require('lib/everyjob'), require('lib/parts')
local json, me, v = require('lib/json'), game.mobs[ME], game.player.vitals
local KEYS = {'zoneoff', 'stayon', 'newest', 'offhides', 'menus', 'lowhp', 'mainbox', 'diary', 'heallog', 'partylog', 'chatlog', 'debufflog', 'records'}

------------------------------------------------------------------ without a game

local file, settings, profile, saves, stopped, sent_out
local function fresh(text)
    file, saves, stopped, sent_out = {every_job = text or '', every_low = ''}, 0, {}, nil
    settings = {overlay = 'small', diary = true, heal_log = false, debuff_log = true}
    profile = {zone_off = false, low_hp = {on = true, hpp = 40, restore = 70, mode = 'Hybrid'}}
    every.setup({file = function() return file end, settings = settings, profile = function() return profile end, save = function() saves = saves + 1 end, send = function(t) sent_out = t end,
        stop = {lowhp = function() stopped.lowhp = true end, diary = function() stopped.diary = true end}})
end

test('nothing changed yet: each job and character keeps its own', function()
    fresh()
    same(every.on('zoneoff'), false, 'zone') same(every.on('lowhp'), true, 'low HP') same(every.on('mainbox'), true, 'main box')
    same(every.on('diary'), true, 'diary') same(every.on('heallog'), false, 'healing log') same(every.on('debufflog'), true, 'debuff log') same(every.on('records'), true, 'records')
    same(every.box(), 'small', 'the main box') same(every.low_hp().hpp, 40, 'below') same(every.low_hp().mode, 'Hybrid', 'mode')
    profile = {zone_off = true, low_hp = {on = false, hpp = 50, restore = 80, mode = 'DT'}}
    settings.heal_log, settings.overlay = true, 'off'
    same(every.on('zoneoff'), true, 'zone on another job') same(every.on('lowhp'), false, 'low HP on another job')
    same(every.on('heallog'), true, 'another character') same(every.on('mainbox'), false, 'its box') same(every.box(), 'off', 'its box')
    profile = nil
    same(every.on('zoneoff'), true, 'no profile yet') same(every.on('lowhp'), false, 'no profile yet')
    same(saves, 0, 'saved by looking')
end)

test('changing one counts for every job, and the others and the profile stay', function()
    fresh()
    local was = json.encode(profile)
    every.set('zoneoff', true)
    profile = {zone_off = false, low_hp = {on = false, hpp = 50, restore = 80, mode = 'DT'}}
    same(every.on('zoneoff'), true, 'zone on another job') same(every.on('lowhp'), false, 'low HP is still of the job')
    fresh()
    every.set('zoneoff', true) every.set('lowhp', false)
    same(json.encode(profile), was, 'the profile')
    same(stopped.lowhp, true, 'what low HP was doing stops')
    check(saves > 0, 'not saved')
end)

test('low HP gear: a number you change takes the others along from this job', function()
    fresh()
    same(every.low('at', '55'), true, 'worked')
    profile = {low_hp = {on = false, hpp = 1, restore = 2, mode = 'X'}}
    local l = every.low_hp()
    same(l.on, true, 'on') same(l.hpp, 55, 'below') same(l.restore, 70, 'until') same(l.mode, 'Hybrid', 'mode')
    for field, bad in pairs({at = '0', till = '101', mode = ' ; '}) do same(every.low(field, bad), false, field .. ' ' .. bad) end
    same(every.low('at', 'x'), false, 'not a number')
    same(every.low_hp().hpp, 55, 'after bad ones')
end)

test('the main box: off and on again keeps what it shows', function()
    fresh()
    every.set('mainbox', false)
    same(every.box(), 'off', 'off') same(settings.overlay, 'small', 'what it shows')
    every.set('mainbox', true)
    same(every.box(), 'small', 'on again')
    settings.overlay = 'off' -- another character, that had it hidden
    same(every.box(), 'full', 'there')
end)

test('all of them at once, as they are now', function()
    fresh()
    every.all()
    profile, settings.diary, settings.heal_log, settings.overlay = {zone_off = true, low_hp = {on = false}}, false, true, 'off'
    same(every.on('zoneoff'), false, 'zone') same(every.on('lowhp'), true, 'low HP') same(every.on('diary'), true, 'diary') same(every.on('heallog'), false, 'healing log') same(every.on('mainbox'), true, 'main box')
    for _, r in ipairs(every.rows()) do same(r[3], true, r[1] .. ' counts for every job') end
end)

test('a gear mode that looks like a number stays as it is, also in the file', function()
    fresh()
    same(every.low('mode', '007'), true, 'worked')
    same(every.low_hp().mode, '007', 'mode')
    same(tonumber(file.every_low), nil, 'Windower would read this one as a number')
    file.every_low = 'nonsense'
    same(every.low_hp().hpp, 50, 'a damaged one')
end)

test('another game window takes it over, and does not write it away', function()
    fresh()
    every.low('at', '65') every.set('diary', false)
    local text = sent_out
    fresh()
    same(every.hear(text), true, 'heard')
    same(every.on('diary'), false, 'diary') same(every.low_hp().hpp, 65, 'below') same(stopped.diary, true, 'what it was doing stops')
    same(saves, 0, 'the first one saved it already') same(sent_out, nil, 'and it is not sent round again')
    same(every.hear('autopilot follow Buddy'), false, 'something else') same(every.on('diary'), false, 'after something else')
end)

test('a damaged choice counts as none', function()
    fresh('zoneoff=perhaps,what=on,=,lowhp')
    same(every.on('zoneoff'), false, 'zone') same(every.on('lowhp'), true, 'low HP')
    file.every_job = nil
    same(every.on('zoneoff'), false, 'nothing there')
end)

------------------------------------------------------------------ in the game

start_addon()
local function state() return select(2, browse('GET', '/state')) end
local function mine() return json.decode(select(2, browse('GET', '/profile'))) end
local function shows(key, on, all) return state():find(('\nevery\t%s\t%d\t%d\n'):format(key, on and 1 or 0, all and 1 or 0)) ~= nil end

test('each has a line for the page, and the same names as //ap use', function()
    for _, key in ipairs(KEYS) do check(state():find('\nevery\t' .. key .. '\t'), key .. ' is not told') end
    for name, key in pairs({['diary'] = 'diary', ['low hp gear'] = 'lowhp', ['main box'] = 'mainbox', ['enemy records'] = 'records', ['healing log'] = 'heallog', ['party log'] = 'partylog',
        ['debuff log'] = 'debufflog', ['turn auto off when i zone'] = 'zoneoff'}) do
        local was = every.on(key)
        clear() ap('use ' .. name .. ' ' .. (was and 'off' or 'on'))
        same(every.on(key), not was, name)
        check(said('every job') or said('all your characters'), name .. ' does not say it counts everywhere')
        ap('use ' .. name .. ' ' .. (was and 'on' or 'off'))
        same(every.on(key), was, name .. ' back')
    end
end)

test('//ap zone counts on another job too, and the switch in the profile stays', function()
    become('WAR', 'SAM')
    local was = mine().zone_off
    ap('zone off')
    play(1)
    check(shows('zoneoff', false, true), 'the page does not hear it')
    same(mine().zone_off, was, 'in the profile')
    become('WHM', 'SCH')
    ap('on')
    fire('zone change', 1, 2)
    same(said('Auto OFF'), nil, 'on another job')
    ap('zone on')
    clear()
    fire('zone change', 1, 2)
    check(said('Auto OFF'), 'it stays on')
end)

test('low HP gear on every job, and off gives your gear back', function()
    become('WAR', 'SAM')
    ap('off')
    fire('addon command', 'gs', 'Normal,,Normal|DT,')
    same(browse('POST', '/every', 'lowhp on'), 200, 'on') same(browse('POST', '/every', 'lowhp at 60'), 200, 'below')
    same(browse('POST', '/every', 'lowhp at 0'), 400, 'a bad number') same(browse('POST', '/every', 'nothing on'), 400, 'a bad name')
    check(state():find('\neverylow\t60\t80\tDT\n'), 'the page does not hear the numbers')
    ap('on')
    play(1)
    health(nil, 55)
    play(2)
    check(ordered('offensemode DT'), 'it does not change to DT')
    fire('addon command', 'gs', 'DT,,Normal|DT,') -- GearSwap tells it has
    clear()
    ap('lowhp off')
    check(ordered('offensemode Normal'), 'it keeps the safer gear on')
    health(nil, 100)
    ap('off')
end)

test('low HP gear off leaves a gear mode you chose yourself since', function()
    ap('lowhp on') ap('on')
    play(1)
    health(nil, 30)
    play(2)
    fire('addon command', 'gs', 'Acc,,Normal|DT|Acc,')
    clear()
    ap('lowhp off')
    same(ordered('offensemode'), nil, 'a gear mode')
    health(nil, 100)
    ap('off')
    fire('addon command', 'gs', 'Normal,,Normal|DT,')
end)

test('the game tells your other windows, and listens to them', function()
    ap('use diary off')
    check((ipc[#ipc] or ''):find('^autopilot every .*diary=off'), 'it told nobody')
    fire('ipc message', (ipc[#ipc]:gsub('diary=off', 'diary=on')))
    play(1)
    check(shows('diary', true, true), 'it did not listen')
end)

test('the main box goes, and comes back as it was', function()
    ap('use fighting on')
    ap('overlay small') play(1)
    local function box() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('AutoPilot') then return true end end return false end
    same(box(), true, 'there to begin with')
    ap('use main box off') play(1)
    same(box(), false, 'off') check(state():find('\noverlay\toff\t'), 'the page')
    ap('overlay full') play(1)
    same(box(), true, 'choosing what it shows brings it back')
    ap('overlay off') play(1)
    same(box(), false, '//ap overlay off')
    ap('use main box on') play(1)
    check(state():find('\noverlay\tfull\t'), 'it forgot what it showed')
end)

test('what the main box shows is ticked one by one', function()
    local mainbox = require('lib/mainbox')
    local s = {overlay = 'timers', box_shows = ''}
    same(mainbox.text(s), 'list,names,chain,timers', 'as it was before there were ticks')
    s.overlay = 'small' same(mainbox.text(s), 'none', 'small')
    mainbox.turn(s, 'chain', true) same(mainbox.text(s), 'chain', 'one tick')
    mainbox.turn(s, 'chain', false) s.overlay = 'full' same(mainbox.text(s), 'none', 'nothing ticked is not the same as never chosen')
    mainbox.preset(s, 'full') same(mainbox.text(s), 'list,names,chain', 'full')
end)

test('the page and //ap overlay change the same ticks', function()
    local function page() return state():match('\noverlay\t%l+' .. ('\t%d'):rep(7) .. '\t([%l,]+)') end
    ap('overlay full') play(1)
    same(page(), 'list,names,chain', 'full')
    same(browse('POST', '/overlay', 'list off'), 200, 'the page') play(1)
    same(page(), 'names,chain', 'without the list')
    ap('overlay timers on') play(1)
    same(page(), 'names,chain,timers', 'timers on is only that tick')
    ap('overlay timers') play(1)
    same(page(), 'list,names,chain,timers', 'timers by itself sets them all')
    ap('use main box off') ap('overlay names off') play(1)
    check(state():find('\noverlay\toff\t'), 'a tick brought the box back')
    ap('overlay full') play(1)
end)

test('//ap overlay on brings the main box back as it was, or as full', function()
    local function page() return state():match('\noverlay\t(%l+)') .. ' ' .. state():match('\noverlay\t%l+' .. ('\t%d'):rep(7) .. '\t([%l,]+)') end
    ap('overlay small') ap('overlay chain on') ap('overlay off') play(1)
    same(page():match('%l+'), 'off', 'off')
    clear() ap('overlay on') play(1)
    same(page(), 'small chain', 'as it was') check(not said('Unknown'), 'it is not known')
    ap('overlay on') play(1) same(page(), 'small chain', 'a second time')
    ap('overlay timers') ap('overlay off') ap('overlay on') play(1)
    same(page(), 'timers list,names,chain,timers', 'timers')
    local s = {overlay = 'off', box_shows = ''} -- saved like that by an old version, so what it showed is not known
    same(require('lib/mainbox').text(s), 'list,names,chain', 'not known')
    same(browse('POST', '/overlay', 'off'), 200, 'the page') same(browse('POST', '/overlay', 'on'), 200, 'the page') play(1)
    same(page(), 'timers list,names,chain,timers', 'from the page')
    ap('overlay full') play(1)
end)

test('the Diary page and Config have the same switch', function()
    same(browse('POST', '/diary', 'off'), 200, 'off')
    check(shows('diary', false, true), 'Config does not hear it')
    same(browse('POST', '/every', 'diary on'), 200, 'on')
    local _, text = browse('POST', '/diary', '')
    check(text:find('\ton\t'), 'the Diary page does not hear it')
end)

test('enemy records off: nothing is learned or used, and your own choices still count', function()
    local lasts, overkill = require('lib/lasts'), require('lib/overkill')
    local function look(now, hpp) return {now = now, engaged = true, player = {name = 'Records'}, target = {id = 9, name = 'Test Crab', hpp = hpp}, enemies = {}, party = {ids = {}}} end
    local function kill(from)
        for i = 0, 4 do lasts.look(look(from + i, 100 - i * 20)) overkill.look(look(from + i, 100 - i * 20)) end
        lasts.died(9, 1) overkill.died(9)
    end
    local ability, foe = {lasts = 60}, {id = 8, name = 'Test Crab', hpp = 100}
    ap('use enemy records on')
    kill(1000)
    same(lasts.saved(ability, look(1010, 100), foe), 'Test Crab dies fast', 'learned')
    ap('use enemy records off')
    same(lasts.state().rows[1].seconds ~= nil, true, 'the list still knows its time')
    same(lasts.saved(ability, look(1010, 100), foe), nil, 'used while off')
    kill(1020)
    same(lasts.state().rows[1].fights, 1, 'fights it knows')
    lasts.choose('Test Crab', 'save')
    same(lasts.saved(ability, look(1030, 100), foe), 'you save it on Test Crab', 'your own choice')
    lasts.choose('Test Crab', 'auto')
    ap('use enemy records on')
    same(lasts.saved(ability, look(1040, 100), foe), 'Test Crab dies fast', 'what it knew is kept')
end)
