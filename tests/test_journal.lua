-- Missions and quests, from the parts of the quest log the game sends when you change zones.
start_addon()
local json = require('lib/json')
local function part(kind, fields) -- fields: [place in the packet] = {number, size}
    local out = {}
    for i = 1, 40 do out[i] = '\0' end
    fields[0x24] = {kind, 2}
    for at, f in pairs(fields) do
        local text = type(f) == 'string' and f or bytes(f[1], f[2])
        for i = 1, #text do out[at + i] = text:sub(i, i) end
    end
    fire('incoming chunk', 0x056, table.concat(out), '', false, false)
end
local function bits(...) -- 32 bytes with these numbers on
    local set, out = {}, ''
    for _, n in ipairs({...}) do set[math.floor(n / 8)] = (set[math.floor(n / 8)] or 0) + 2 ^ (n % 8) end
    for i = 0, 31 do out = out .. string.char(set[i] or 0) end
    return out
end
local function ask(has) return select(2, browse('POST', '/journal', has or '')) end
local function area(kind, key) for _, a in ipairs(json.decode(ask())[kind]) do if a.key == key then return a end end end
local function state(kind, key, name)
    for _, x in ipairs(area(kind, key).list) do if x[1] == name then return x[2] end end
end
local CURRENT = {} -- what is in the part with the missions you are on
local function current(more)
    for at, f in pairs(more) do CURRENT[at] = f end
    local copy = {}
    for at, f in pairs(CURRENT) do copy[at] = f end
    part(0xFFFF, copy)
    play(3)
end

test('it says to change zones first', function()
    ap('quests')
    check(said("I don't know your quests yet"), 'no hint')
    same(json.decode(ask()).known, false, 'known')
end)

test('quests: done, doing and to do', function()
    part(0x0090, {[4] = bits(0, 76)})
    part(0x0050, {[4] = bits(0, 1)}) -- a finished one stays in this list
    part(0x00A8, {[4] = bits(33)})
    part(0x00F8, {[4] = bits(39)})
    part(0x00D0, {[4] = bits(0, 6):sub(1, 8), [0x0C] = bits(1):sub(1, 8), [0x1C] = bits(0, 4):sub(1, 8)})
    part(0xFFFE, {[4] = {0, 4}})
    current({[4] = {0, 4}, [8] = {10, 4}, [0x0C] = {6, 4}})
    same(state('quests', 'sandoria', "A Sentry's Peril"), 'done', 'a finished one')
    same(state('quests', 'sandoria', 'Waters of the Cheval'), 'now', 'one you are doing')
    same(state('quests', 'sandoria', 'Rosel the Armorer'), 'todo', 'another')
    same(state('quests', 'sandoria', 'The Rivalry/The Competition'), 'done', 'the other way to do it')
    same(state('quests', 'sandoria', 'The Competition'), nil, 'that other way')
    same(area('quests', 'sandoria').done, 2, 'done')
    same(state('quests', 'other', 'Full Fields'), 'done', 'a Mog Garden quest, which is with Adoulin in the log')
end)

test('quests nobody can finish do not count, unless you did', function()
    local jeuno = area('quests', 'jeuno')
    local gone, left = 0, 0
    for _, x in ipairs(jeuno.list) do
        check(x[1] ~= 'JNQuest', 'a placeholder is listed')
        if x[2] == 'gone' then gone = gone + 1 else left = left + 1 end
    end
    same(gone, 7, 'gone') same(jeuno.total, left, 'the total') same(jeuno.done, 1, 'done')
end)

test('missions with a bit for each', function()
    same(state('missions', 'sandoria', 'Smash the Orcish Scouts'), 'done', 'the first')
    same(state('missions', 'sandoria', 'Journey Abroad'), 'done', 'when you went to one of the two')
    same(state('missions', 'sandoria', 'Infiltrate Davoi'), 'now', 'the one you are on')
    same(state('missions', 'bastok', 'A Geological Survey'), 'done', 'from another nation')
    same(state('missions', 'bastok', 'The Four Musketeers'), 'todo', 'your number is not about another nation')
    same(state('missions', 'zilart', "Welcome t'Norg"), 'done', 'Zilart')
    same(state('missions', 'zilart', "Kazham's Chieftainess"), 'now', 'Zilart now')
end)

test('missions where the game only says which one you are on', function()
    current({[0x10] = {325, 4}, [0x18] = {3 + 14 * 16, 1}, [0x19] = {0, 1}, [0x1C] = {113, 4}, [0x20] = {334, 4}})
    same(state('missions', 'cop', 'The Call of the Wyrmking'), 'done', 'before it')
    same(state('missions', 'cop', 'The Road Forks'), 'now', 'the one')
    same(state('missions', 'cop', 'Darkness Named'), 'todo', 'after it')
    same(state('missions', 'cop', 'Emerald Waters'), nil, 'a step inside it')
    same(area('missions', 'acp').done, 3, 'Crystalline Prophecy')
    same(area('missions', 'mkd').done, 15, "Moogle Kupo d'Etat, which is over")
    same(area('missions', 'asa').done, 0, 'Shantotto Ascension')
    same(state('missions', 'adoulin', 'The Geomagnetron'), 'now', 'a number a bit past it')
    local rov = area('missions', 'rov')
    same(rov.done, rov.total, "Rhapsodies, which is over")
end)

test('the three paths of Promathia', function()
    current({[0x10] = {530, 4}, [0x14] = {9 * 256 + 2 * 4096, 4}})
    same(state('missions', 'cop', 'Past Sins'), 'done', 'the first path')
    same(state('missions', 'cop', 'The Pursuit of Paradise'), 'now', 'the second')
    same(state('missions', 'cop', 'Where Messengers Gather'), 'now', 'the third')
    current({[0x10] = {850, 4}})
    local cop = area('missions', 'cop')
    same(cop.done, cop.total, 'all of it')
    same(state('missions', 'zilart', 'The Last Verse'), 'done', 'the end it shares with Zilart')
end)

test('The Voracious Resurgence: between two, and all done', function()
    part(0xFFFE, {[4] = {2147483648 + 118, 4}}) play(3)
    same(state('missions', 'tvr', "The Gloom Phantom's Approach"), 'done', 'the last one you did')
    same(state('missions', 'tvr', 'The Brygid Cup'), 'todo', 'the next one, which you did not start')
    part(0xFFFE, {[4] = {999, 4}}) play(3)
    local tvr = area('missions', 'tvr')
    same(tvr.done, tvr.total, 'all of it')
end)

test('the page only gets the list again when something changed', function()
    local rev = json.decode(ask()).rev
    same(ask(rev), '{"same":true}', 'nothing new')
    part(0x0090, {[4] = bits(0, 2, 76)}) play(3)
    check(json.decode(ask(rev)).quests, 'no news after a quest')
    same(state('quests', 'sandoria', 'Rosel the Armorer'), 'done', 'the new one')
end)

test('//ap missions and //ap quests', function()
    ap('missions')
    check(said('Chains of Promathia: %d+ of %d+ done'), 'no storylines')
    clear()
    ap("quests san d'oria")
    check(said("San d'Oria: 3 of %d+ done") and said('Doing now: Waters of the Cheval') and said('To do: The Pickpocket'), 'not the area')
    check(not said('Rosel'), 'a finished one is listed')
    clear()
    ap('mission promathia')
    check(said('Chains of Promathia'), 'not by a part of its name')
    clear()
    ap('quests nowhere')
    check(said('There is no area like nowhere'), 'no answer')
end)

test('it is kept for each character', function()
    check(read_file(windower.addon_path .. 'data/quest_log.json'):find('Tester 4', 1, true), 'not saved')
    game.player.name = 'Second'
    same(json.decode(ask()).known, false, 'the second one is known')
    game.player.name = 'Tester'
    same(json.decode(ask()).known, true, 'the first one is not')
end)

test('a damaged file is kept and you are told, instead of being wiped', function()
    local path = windower.addon_path .. 'data/quest_log.json'
    local damaged = '{"Somebody 4": {"0050": "AB"}, "Tester 4": {"00'
    local f = io.open(path, 'wb')
    f:write(damaged)
    f:close()
    part(0x0050, {[4] = bits(1, 2, 9)}) -- something new, so it saves, a moment later
    play(3)
    same(read_file(path .. '.damaged'), damaged, 'the damaged one')
    check(said('quest_log.json could not be read'), 'nothing in chat')
    check(json.decode(read_file(path))['Tester 4'], 'the new one is not saved')
    same(read_file(path .. '.new'), nil, 'left over')
end)

test('a save that was cut off just before the end is still found', function()
    local files = require('lib/files')
    local path = windower.addon_path .. 'data/cut_off.json'
    local f = io.open(path .. '.new', 'wb')
    f:write('{"a": 1}')
    f:close()
    same(files.read_json(path).a, 1, 'what was in it')
    files.write(path, '{"a": 2}')
    same(files.read_json(path).a, 2, 'after the next save')
    os.remove(path)
end)
