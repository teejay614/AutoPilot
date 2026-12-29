-- Somebody new: nothing runs until they chose what they use. And the switch for the separate addons.
local json, me = require('lib/json'), game.mobs[ME]
local parts, displays = require('lib/parts'), require('lib/displays')
local replaced = require('lib/replaced')
local CHOOSE = 'Choose what you use first: //ap ui, or //ap use everything'
local function main(name) return windower.addon_path .. '../' .. name .. '/' .. name .. '.lua' end
local function put_addon(name)
    windower.create_dir(windower.addon_path .. '../' .. name)
    local f = io.open(main(name), 'wb') f:write('-- theirs') f:close()
end
local function starts(name) -- Windower loads it when the game starts
    put_addon(name)
    local f = io.open(windower.windower_path .. 'scripts/init.txt', 'ab') f:write('\nlua load ' .. name .. '\n') f:close()
end
local function state() return select(2, browse('GET', '/state')) end
local function saved() return read_file(windower.addon_path .. 'data/switches.xml') end
local function count_on() local n = 0 for _, p in ipairs(parts.LIST) do if parts.on(p.key) then n = n + 1 end end return n end

test('somebody new: nothing is on, and it says where to choose', function()
    starts('Silmaril') starts('DistancePlus')
    start_addon(true)
    same(count_on(), 0, 'parts that are on')
    check(said('Ready%. Type //ap ui to choose what you want to use'), 'the line in chat')
    same(ordered('lua unload Silmaril'), nil, 'it closes Silmaril')
    same(ordered('lua unload [Dd]istance[Pp]lus'), nil, 'it closes DistancePlus')
    same(ordered('lua unload [Gg]ear[Ss]wap'), nil, 'it closes GearSwap')
    same(ordered('sm stop'), nil, 'it stops Silmaril')
    for _, d in ipairs(displays.LIST) do same(d.on or false, false, d.key) end
    for _, b in pairs(boxes) do check(not (b.shown and b.text and #b.text > 0), 'a box is there: ' .. tostring(b.text)) end
    check(state():find('\nchosen\t0'), 'the page does not know')
    check(saved():find('<parts_chosen>false'), 'it is not saved')
end)

test('Auto before you chose says to choose first', function()
    clear()
    ap('on')
    check(said((CHOOSE:gsub('%p', '%%%0'))), 'the command')
    local code, why = browse('POST', '/auto', 'on')
    same(code, 400, 'the page') same(why, CHOOSE, 'why')
    clear()
    ap('fish on')
    check(said('Fishing is off%. Type //ap use fishing on'), 'another part has its own answer')
end)

test('it is still so after logging in again', function()
    fire('logout') fire('login', 'Tester')
    play(8)
    same(count_on(), 0, 'parts that are on')
end)

test('the first choice counts, and closes only what it does the work of', function()
    clear()
    ap('use boxes on')
    play(3)
    check(ordered('lua unload [Dd]istance[Pp]lus'), 'DistancePlus is not closed')
    same(ordered('lua unload Silmaril'), nil, 'Silmaril is closed')
    check(state():find('\nchosen\t1'), 'the page does not know')
    check(saved():find('<parts_chosen>true'), 'it is not saved')
    clear()
    ap('on')
    check(said('Fighting is off%. Type //ap use fighting on'), 'now Fighting is just off')
end)

test('the switch for separate addons: off never looks for them, on looks again', function()
    ap('use boxes off')
    same(browse('POST', '/replace', 'nonsense'), 400, 'something else')
    same(browse('POST', '/replace', 'off'), 200, 'off')
    check(state():find('\nreplace\t0'), 'the page does not see it')
    check(saved():find('<replace_addons>off'), 'it is not saved for all your characters')
    clear()
    ap('use fighting on')
    play(8)
    same(ordered('lua unload Silmaril'), nil, 'Silmaril is closed')
    ap('use boxes on')
    play(3)
    check(ordered('lua unload [Dd]istance[Pp]lus'), 'a display that starts leaves two of the same')
    fire('logout') fire('login', 'Tester')
    play(3)
    check(state():find('\nreplace\t0'), 'on again after logging in')
    same(browse('POST', '/replace', 'on'), 200, 'on')
    play(3)
    check(ordered('lua unload Silmaril'), 'Silmaril is not closed')
    check(state():find('\nreplace\t1'), 'the page does not see that it is on')
end)

------------------------------------------------------------------ the rules without a game

test('who is new, and what a character had', function()
    same(parts.look(false), false, 'nothing was there: not chosen')
    local everything = {}
    for i, p in ipairs(parts.LIST) do everything[i] = p.key end
    same(parts.at_first(), table.concat(everything, ','), 'all off for somebody new')
    same(parts.look(true), true, 'one of the files was there: chosen')
    same(parts.at_first(), '', 'all on for everybody else')

    local file, settings = {replace_addons = ''}, {replace_addons = false}
    same(replaced.keep(file, settings, false), false, 'before you log in it waits')
    same(file.replace_addons, '', 'not known yet')
    same(replaced.keep(file, settings, true), true, 'has to be saved')
    same(file.replace_addons, 'off', 'starts as what this character has')
    settings.replace_addons = true -- another character
    same(replaced.keep(file, settings, true), false, 'already known')
    same(settings.replace_addons, false, 'the same for all your characters')
end)
