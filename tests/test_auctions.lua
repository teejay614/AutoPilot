-- My auctions: what you have up, and what sold or came back, as the auction counter tells it.
start_addon()
local json = require('lib/json')
local ore, crystal = id_of('items', 'Copper Ore'), id_of('items', 'Fire Crystal')
local ON, SOLD, BACK = 0x03, 0x0A, 0x0B
local function state() return json.decode(select(2, browse('POST', '/auctions', ''))) end
local function diary() return select(2, browse('POST', '/diary', '')) end

-- What the auction house sends about one slot. count 0 is a whole stack.
local function slot(n, status, id, count, price, time, kind)
    local data = '\0\0\0\0' .. string.char(kind or 0x0D, n, 1, 0) .. ('\0'):rep(12) .. string.char(status, 0, 0, 0) .. ('\0'):rep(16)
        .. bytes(id or 0, 2) .. string.char(count or 0, 0) .. bytes(price or 0, 4) .. bytes(0, 8) .. bytes(time or 0, 4)
    fire('incoming chunk', 0x04C, data, data, false, false)
end

test('before the first counter it says what to do', function()
    ap('auctions')
    check(said('Open Sales Status'), 'not said')
    same(#state().up, 0, 'up')
    same(state().checked, nil, 'checked')
end)

test('what is up is on the page and in chat, with nothing sold', function()
    play(2)
    clear()
    slot(0, ON, ore, 1, 500, os.time() - 7200)
    slot(1, ON, crystal, 0, 20000)
    check(not said('old on the auction house'), 'it says something sold')
    local up = state().up
    same(#up, 2, 'up')
    same(up[1].name .. ' ' .. up[1].count .. ' ' .. up[1].price, 'Copper Ore 1 500', 'the first')
    check(os.time() - up[1].at >= 7200, 'when it went up')
    same(up[2].count, 12, 'a stack')
    ap('auctions')
    check(said('12 Fire Crystal for 20,000 gil'), 'in chat')
end)

test('one that sold is said once, in chat, in the diary and on the page', function()
    clear()
    slot(1, 0, 0, 0, 0, 0, 0x0A)              -- empty for a moment while the game asks
    slot(1, 0x10, crystal, 0, 20000)          -- still asking
    same(#state().over, 0, 'over while it asks')
    slot(1, SOLD, crystal, 0, 20000)
    slot(1, SOLD, crystal, 0, 20000)
    same(#state().over, 1, 'over')
    same(state().over[1].how, 'sold', 'how')
    same(#state().up, 1, 'still up')
    check(said('Sold on the auction house: 12 Fire Crystal, up for 20,000 gil'), 'in chat')
    check(diary():find('trade\t[^\t]*\tSold on the auction house: 12 Fire Crystal'), 'in the diary')
end)

test('the same thing put up again for the same price can sell again', function()
    slot(1, 0)
    slot(1, ON, crystal, 0, 20000)
    same(#state().up, 2, 'up')
    slot(1, SOLD, crystal, 0, 20000)
    same(#state().over, 2, 'over')
end)

test('one that nobody bought came back', function()
    slot(0, BACK, ore, 1, 500)
    same(state().over[1].how, 'back', 'how')
    check(said('Not sold on the auction house: 1 Copper Ore'), 'in chat')
end)

test('one you took back is gone from the list and did not sell', function()
    local n = #state().over
    slot(2, ON, ore, 1, 700)
    same(#state().up, 1, 'up')
    slot(2, 0)
    same(#state().up, 0, 'up after')
    same(#state().over, n, 'over')
end)

test('it is still there after a reload, and a damaged line is left out', function()
    local file = windower.addon_path .. 'data/' .. windower.ffxi.get_player().name .. '_auctions.json'
    local saved = json.decode(require('lib/files').read(file))
    same(#saved.over, 3, 'in the file')
    table.insert(saved.over, {id = 'x'})
    require('lib/files').write(file, json.encode(saved))
    package.loaded['lib/myauctions'] = nil
    same(#require('lib/myauctions').state(windower.ffxi.get_player().name).over, 3, 'read again')
end)

test('strange packets and purchases change nothing', function()
    local before = #state().over
    slot(9, SOLD, ore, 1, 5) slot(3, SOLD, 0, 1, 5) slot(3, SOLD, ore, 1, 5, 0, 0x0E)
    fire('incoming chunk', 0x04C, '\0\0\0\0\10', '', false, false)
    same(#state().over, before, 'over')
    if #errors > 0 then error(errors[1]) end
end)

test('off: it reads nothing', function()
    ap('use my auctions off')
    clear()
    slot(4, SOLD, ore, 1, 900)
    check(not said('Sold on'), 'it said something')
    same(browse('POST', '/auctions', ''), 400, 'the page')
    ap('use my auctions on')
end)
