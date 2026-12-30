-- The gear log, data/damage/NAME_gear.tsv: what was asked for, and whether it went on.
start_addon()
local log = require('lib/gearlog')
local FILE = log.path('Tester')
local PLACE = {head = 4, body = 5}
local function put(at, name) game.items.wardrobe[at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
put(1, 'Brass Cap') put(2, 'Bronze Cap') put(4, 'Bronze Harness')
local function packet(way, id, data) fire(way .. ' chunk', id, data, data, way == 'outgoing', false) end
local function ask(slot, at) packet('outgoing', 0x050, '\80\4\0\0' .. string.char(at, PLACE[slot], 8, 0)) end
local function is_on(slot, at)
    packet('incoming', 0x050, '\80\4\0\0' .. string.char(at, PLACE[slot], 8, 0))
    game.items.equipment[slot], game.items.equipment[slot .. '_bag'] = at, 8
end
local function lines()
    local out, head = {}, nil
    for line in (read_file(FILE) or ''):gmatch('([^\n]*)\n') do
        local t = {}
        for x in (line .. '\t'):gmatch('([^\t]*)\t') do t[#t + 1] = x end
        if not head then head = t else
            local row = {}
            for i, name in ipairs(head) do row[name] = t[i] end
            out[#out + 1] = row
        end
    end
    return out
end
local function empty() play(5) os.remove(FILE) end

test('gear that goes on is one line, with what was asked for', function()
    empty()
    ask('head', 1) ask('body', 4)
    play(0.2)
    is_on('head', 1) is_on('body', 4)
    play(2)
    local l = lines()
    same(#l, 1, 'lines') same(l[1].asked, 'head Brass Cap; body Bronze Harness', 'asked') same(l[1]['not on'], '', 'not on')
    same(l[1].job, 'COR99/NIN49', 'job') same(l[1].doing, 'Idle', 'doing')
    check(tonumber(l[1].seconds) > 0, 'no time')
end)

test('gear the game does not put on is named, with what stays on', function()
    empty()
    ask('head', 2)
    play(1)
    same(#lines(), 0, 'lines while it can still come')
    play(4)
    local l = lines()
    same(#l, 1, 'lines') same(l[1]['not on'], 'head Bronze Cap (still Brass Cap)', 'not on')
end)

test('gear that was swapped again before it was on is late, not refused', function()
    empty()
    ask('head', 2)
    play(0.2)
    ask('head', 1)
    is_on('head', 1)
    play(5)
    local l = lines()
    same(#l, 2, 'lines') same(l[1]['too late'], 'head Bronze Cap', 'too late') same(l[1]['not on'], '', 'not on') same(l[2]['not on'], '', 'the second')
end)

test('it knows the slots a fighting set has nothing for', function()
    local all = {'head', 'hands', 'legs', 'feet', 'neck', 'waist', 'ear1', 'right_ear', 'lring', 'ring2', 'back'}
    local base = {DT = {body = 'Nyame Mail'}}
    for _, slot in ipairs(all) do base[slot] = 'x' end
    same(#log.gaps({OffenseMode = base}, 'DT'), 0, 'a full set')
    same(table.concat(log.gaps({OffenseMode = base}, 'TP'), ','), 'body', 'a mode without a body')
    same(#log.gaps(nil, 'DT'), 0, 'without GearSwap')
end)

test('it has the switch of the damage log', function()
    empty()
    ap('damagelog off')
    ask('head', 2)
    play(5)
    same(#lines(), 0, 'lines')
    ap('damagelog on')
    if #errors > 0 then error(errors[1]) end
end)
