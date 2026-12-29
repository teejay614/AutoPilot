-- Met before, under the Enemy list: the enemies you targeted, claimed and killed.
start_addon()
local json = require('lib/json')
local file = windower.addon_path .. 'data/Tester_enemies.json'
local function rows() return json.decode(select(2, browse('GET', '/met'))).rows end
local function row(name) for _, r in ipairs(rows()) do if r.name == name then return r end end end
local function dies(mob) -- the message that you defeated it
    mob.hpp = 0
    local data = '\0\0\0\0' .. bytes(ME, 4) .. bytes(mob.id, 4) .. ('\0'):rep(12) .. bytes(6, 2) .. '\0\0'
    fire('incoming chunk', 0x029, data, data, false, false)
end

test('an enemy that is only near is not listed', function()
    add_mob({id = 17000001, name = 'Perfidious Crab'})
    play(2)
    same(#rows(), 0, 'enemies')
end)

test('one you target is listed once, however long you look at it', function()
    game.target = 17000001
    play(5)
    local r = row('Perfidious Crab')
    check(r, 'it is not listed')
    same(r.targeted, 1, 'targeted') same(r.claimed, 0, 'claimed') same(r.id, 17000001, 'the last one')
    same(r.zone, require('resources').zones[291].en, 'zone')
end)

test('a claim and a kill count, and the body is not a new enemy', function()
    local crab = game.mobs[17000001]
    fight(crab)
    play(2)
    same(row('Perfidious Crab').claimed, 1, 'claimed')
    dies(crab)
    crab.hpp = 1 -- the game may still show some HP for a moment
    play(2)
    local r = row('Perfidious Crab')
    same(r.killed, 1, 'killed') same(r.claimed, 1, 'claimed') same(r.targeted, 1, 'targeted')
    game.mobs[crab.id] = nil
    stop_fighting()
    local nms = json.decode(select(2, browse('GET', '/nms')))
    check(math.abs(nms.killed['Perfidious Crab'] - os.time()) < 60, 'when you last killed it, for the Zone page')
    same(r.killed_at, nms.killed['Perfidious Crab'], 'the same time')
end)

test("somebody else's kill does not count", function()
    local other = add_mob({id = 17000002, name = 'Sullen Crab', claim_id = 0x200001})
    play(2)
    dies(other)
    play(1)
    same(row('Sullen Crab'), nil, 'listed')
    game.mobs[other.id] = nil
end)

test('it is saved, with the ones in this zone first', function()
    game.zone = 100
    add_mob({id = 17000003, name = 'Tunnel Worm'})
    game.target = 17000003
    play(40)
    same(rows()[1].name, 'Tunnel Worm', 'first')
    game.target, game.zone = nil, 291
    play(1)
    same(rows()[1].name, 'Perfidious Crab', 'first back in the other zone')
    local saved = read_file(file)
    check(saved and saved:find('Perfidious Crab') and saved:find('Tunnel Worm'), 'it is not saved')
end)

test('a broken file does not stop anything', function()
    local met = require('lib/met')
    local f = io.open(windower.addon_path .. 'data/Broken_enemies.json', 'wb')
    f:write('[{"name": 5}, oops')
    f:close()
    met.look(0, 'Broken', 'Here', {}, nil, {}, 0)
    same(#met.state('Here').rows, 0, 'enemies')
    met.look(0, 'Tester', 'Here', {}, nil, {}, 0)
    same(#met.state('Here').rows, 2, 'yours again')
end)
