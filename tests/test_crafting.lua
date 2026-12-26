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
