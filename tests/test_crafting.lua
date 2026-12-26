-- The Crafting page: how many you can make from your bags, and what runs out first.
start_addon()
local json = require('lib/json')
local ore, crystal, cluster = 'Copper Ore', 'Fire Crystal', 'Fire Cluster' -- a Copper Ingot takes a crystal and 4 ore
local function look(text) return json.decode(select(2, browse('POST', '/crafting', text or ''))) end
local function put(bag, at, name, count, status) game.items[bag][at] = {id = id_of('items', name), count = count, status = status or 0, slot = at, bazaar = 0} end
local function ingot(state)
    for _, r in ipairs(state.rows) do if r.name == 'Copper Ingot' and #r.parts == 2 and r.parts[2].name == ore and not r.key then return r end end
end

test('with empty bags there is nothing to make, but you can look a recipe up', function()
    same(#look().rows, 0, 'recipes')
    local r = ingot(look('copper ing'))
    check(r, 'no recipe for the ingot')
    same(r.times[3], 0, 'times')
    check(r.parts[1].name == crystal, 'the crystal is not first')
end)

test('it counts how many you can make, and says what runs out first', function()
    put('inventory', 1, crystal, 5)
    put('inventory', 2, ore, 12)
    put('inventory', 3, ore, 5)
    local r = ingot(look())
    check(r, 'the ingot is not listed')
    same(r.times[1], math.floor(17 / r.parts[2].need), 'times')
    same(r.first, ore, 'what runs out')
    same(r.parts[2].have[1], 17, 'ore from two places in your bag')
end)

test('your satchel counts apart, and so does your Mog House', function()
    put('satchel', 1, ore, 12)
    put('safe', 1, ore, 12)
    put('safe', 2, crystal, 12)
    local r = ingot(look())
    same(r.times[1], math.floor(17 / r.parts[2].need), 'carried')
    same(r.times[2], math.min(5, math.floor(29 / r.parts[2].need)), 'with your satchel')
    same(r.times[3], math.min(17, math.floor(41 / r.parts[2].need)), 'with your Mog House')
end)

test('what is in your bazaar does not count, and a cluster is mentioned when crystals run out', function()
    put('inventory', 1, crystal, 5, 25)
    put('inventory', 4, cluster, 2)
    local r = ingot(look())
    same(r.times[1], 0, 'times') same(r.first, crystal, 'what runs out') same(r.clusters, 2, 'clusters')
    put('inventory', 1, crystal, 5)
end)

test('it knows if your skill is enough', function()
    game.player.skills.goldsmithing, game.player.skills.smithing = 0, 0
    same(ingot(look()).able, false, 'without skill')
    game.player.skills.goldsmithing, game.player.skills.smithing = 110, 110
    same(ingot(look()).able, true, 'with skill')
end)

test('a search that finds much is cut short, and says how much more there is', function()
    local s = look('a')
    same(#s.rows, 60, 'lines') check(s.more > 100, 'more')
    same(#look('no such thing at all').rows, 0, 'nothing found')
end)

test('findAll keeps what it saved while the game has not filled in your bags yet', function()
    local file = windower.addon_path .. 'data/findall/Tester.lua'
    command('find ore')
    play(1)
    local saved = read_file(file)
    check(saved and saved:find('"' .. id_of('items', ore) .. '"'), 'your bags are not saved')
    local real = windower.ffxi.get_items
    windower.ffxi.get_items = function(bag, slot)
        local t = real(bag, slot)
        if not bag then for _, b in pairs(t) do if type(b) == 'table' then for i, x in ipairs(b) do if type(x) == 'table' then b[i] = {id = 0, count = 0, status = 0, slot = i} end end end end end
        return t
    end
    clear()
    command('find ore')
    play(1)
    windower.ffxi.get_items = real
    same(read_file(file), saved, 'what is saved')
    check(said('Tester/inventory'), 'it does not show what you had')
end)

------------------------------------------------------------------ crafting by itself

local taken = {}
windower.ffxi.get_item = function(bag, slot, count) -- out of the satchel, into your inventory
    taken[#taken + 1] = {bag, slot, count}
    local x = game.items.satchel[slot]
    game.items.inventory[8] = {id = x.id, count = count, status = 0, slot = 8, bazaar = 0}
    game.items.satchel[slot] = {id = 0, count = 0, status = 0, slot = slot}
end
local function asked_for() for i = #packets_sent, 1, -1 do if packets_sent[i].id == 0x096 then return packets_sent[i].data end end end
local function synths() local n = 0 for _, p in ipairs(packets_sent) do if p.id == 0x096 then n = n + 1 end end return n end
local function result(what, quality) -- what the game answers when a synthesis is over
    local data = '\0\0\0\0' .. string.char(what, quality or 0, 1) .. ('\0'):rep(40)
    fire('incoming chunk', 0x06F, data, data, false, false)
end
local function bags(crystals, ores)
    for _, bag in ipairs({'inventory', 'satchel', 'safe'}) do for i = 1, 80 do game.items[bag][i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end end
    put('inventory', 3, crystal, crystals)
    put('inventory', 7, ore, ores)
    taken = {}
    clear()
end
local need = ingot(look('copper ing')).parts[2].need
local function start(n) return browse('POST', '/craft', ingot(look('copper ing')).at .. ' ' .. n) end

test('it crafts as often as you asked, with a pause, and says how it went', function()
    bags(5, need * 5)
    same(start(2), 200, 'the page')
    check(ordered('^gs disable all$'), 'GearSwap may take your crafting gear off')
    play(3)
    same(synths(), 1, 'the first')
    local data = asked_for()
    local function number(at) return data:byte(at) + data:byte(at + 1) * 256 end
    same(number(7), id_of('items', crystal), 'crystal') same(data:byte(9), 3, 'where the crystal is') same(data:byte(10), need, 'how many ingredients')
    same(number(11), id_of('items', ore), 'the first ingredient') same(data:byte(27), 7, 'where it is')
    play(12)
    same(synths(), 1, 'it did not wait for the result')
    result(0, 1)
    play(5)
    same(synths(), 1, 'it did not leave time between two')
    play(6)
    same(synths(), 2, 'the second')
    play(16)
    result(1)
    play(12)
    check(said('that was the number you wanted.*1 made, 1 high quality, 1 broke'), 'it does not say how it went')
    check(ordered('^gs enable all$'), 'your gear stays locked')
    same(synths(), 2, 'one too many')
end)

test('it takes more out of your satchel, and stops when there is none', function()
    bags(5, 0)
    game.items.inventory[7] = {id = 0, count = 0, status = 0, slot = 7}
    put('satchel', 4, ore, need)
    same(start(3), 200, 'the page')
    play(3)
    same(#taken, 1, 'taken out') same(taken[1][1], 5, 'the satchel') same(taken[1][2], 4, 'its place')
    same(synths(), 1, 'the first')
    game.items.inventory[8] = {id = 0, count = 0, status = 0, slot = 8}
    result(0)
    play(30)
    check(said('no Copper Ore left.*1 made'), 'it does not say what ran out')
end)

test('it stops when you move, when your bag is full, and when the game refuses', function()
    bags(5, need * 5)
    ap('craft copper ingot 3')
    game.mobs[ME].x = 3
    play(1)
    game.mobs[ME].x = 0
    check(said('you moved'), 'moving')
    same(synths(), 0, 'crafted anyway')
    bags(5, need * 5)
    for i = 1, 80 do if game.items.inventory[i].id == 0 then put('inventory', i, 'Bronze Cap', 1) end end
    ap('craft copper ingot 3')
    play(3)
    check(said('inventory is full'), 'a full bag') same(synths(), 0, 'crafted with a full bag')
    bags(5, need * 5)
    start(3)
    play(3)
    result(6)
    play(1)
    check(said('skill is too low'), 'the refusal')
    bags(5, need * 5)
    start(3)
    play(50)
    check(said('did not answer'), 'no answer') same(synths(), 1, 'it tried again without an answer')
end)

test('the command makes the best of what you have, and stops', function()
    bags(2, need * 5)
    ap('craft copper ingot 50')
    check(said('Crafting Copper Ingot, 2 times'), 'more than you have crystals for')
    play(1)
    ap('craft stop')
    play(1)
    check(said('you stopped it'), 'stopping')
    ap('craft no such thing 3')
    check(said('No recipe called no such thing'), 'a name it does not know')
    bags(0, 0)
    ap('craft copper ingot')
    check(said('You need more'), 'nothing to make it from')
end)

test('not while Auto is on, and not without the key item', function()
    bags(5, need * 5)
    ap('on')
    play(0.5)
    same(start(1), 400, 'with Auto on')
    ap('off')
    play(0.5)
    game.key_items = {}
    local with_key
    for i, r in ipairs(require('lib/craftmarket').recipes()) do if r.key_item > 0 then with_key = i break end end
    local code, why = browse('POST', '/craft', with_key .. ' 1')
    same(code, 400, 'without the key item') check(why:find('key item'), why)
    same(browse('POST', '/craft', 'nonsense'), 400, 'nonsense')
end)
