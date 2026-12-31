-- The Currencies page: what the game's two currency menus say, kept for each day, and your gil.
start_addon()
local json = require('lib/json')
local currencies = require('lib/currencies')
local I, II = 0x113, 0x118
local SIZES = {['signed int'] = 4, ['unsigned short'] = 2, ['unsigned char'] = 1, char = 1}

-- One of the two answers of the game, with these amounts and 0 for the rest.
local function menu(id, have)
    local data = {'\0\0\0\0'}
    for _, f in ipairs(require('packets').raw_fields.incoming[id]) do
        local size = SIZES[f.ctype] or tonumber(f.ctype:match('^data%[(%w+)%]$'))
        data[#data + 1] = bytes((have[f.label] or 0) % 256 ^ size, size)
    end
    return table.concat(data)
end
local function comes(id, have) local data = menu(id, have) fire('incoming chunk', id, data, data, false, false) end
local function state() return json.decode(select(2, browse('POST', '/currencies', ''))) end
local function row(name) for _, r in ipairs(state().rows) do if r.name == name then return r end end end
local function last(name) local days = row(name).days return table.concat(days[#days], ' ') end
local function asks() local n = {[0x10F] = 0, [0x115] = 0} for _, p in ipairs(packets_sent) do if n[p.id] and not p.incoming then n[p.id] = n[p.id] + 1 end end return n[0x10F] .. ' ' .. n[0x115] end
local function healthy() same(#errors, 0, 'errors: ' .. tostring(errors[1])) end
local today = os.date('%Y-%m-%d')

test('it asks like the menu does: both once you are in, and then not all the time', function()
    game.zone = game.zone == 230 and 231 or 230 -- just in
    play(1) clear()
    play(10)
    same(asks(), '0 0', 'just logged in')
    play(10)
    same(asks(), '1 1', 'once it settled')
    for _, p in ipairs(packets_sent) do
        if p.id == 0x10F then same(p.data, string.char(0x0F, 3, 0, 0), 'the first') elseif p.id == 0x115 then same(p.data, string.char(0x15, 3, 0, 0), 'the second') end
    end
    play(300)
    same(asks(), '1 1', 'five minutes later')
    play(320)
    same(asks(), '2 2', 'ten minutes later')
    healthy()
end)

test('before the game has said anything there is nothing to show', function()
    same(state().at, nil, 'at')
    same(row('Gallimaufry'), nil, 'gallimaufry')
end)

test('what you had already was not earned today', function()
    comes(I, {['Sparks of Eminence'] = 99999, ['Beastman Seals'] = 40, ['Fellow Points'] = -5})
    same(state().at, nil, 'only one of the two came')
    comes(II, {Gallimaufry = 100000, ['Apollyon Units'] = 7})
    check(math.abs(state().at - os.time()) < 5, 'when') same(state().since, today, 'since')
    same(last('Gallimaufry'), today .. ' 100000 0 0', 'gallimaufry')
    same(last('Sparks of Eminence'), today .. ' 99999 0 0', 'sparks')
    same(last('Beastman Seals'), today .. ' 40 0 0', 'a small number')
    same(last('Fellow Points'), today .. ' -5 0 0', 'below zero')
    same(last('Apollyon Units'), today .. ' 7 0 0', 'the last in the menu')
    same(row('Gallimaufry').group, 'Endgame', 'group') same(row('Beastman Seals').group, 'Seals and crests', 'group')
    for _, r in ipairs(state().rows) do check(not r.name:find('^_'), r.name .. ' is not a currency') end
    healthy()
end)

test('earned and spent are kept apart, and a new day gets its own line', function()
    comes(II, {Gallimaufry = 130000}) comes(II, {Gallimaufry = 110000}) comes(II, {Gallimaufry = 110000})
    same(last('Gallimaufry'), today .. ' 110000 30000 20000', 'today')
    local noon = os.time({year = 2999, month = 1, day = 2, hour = 12})
    currencies.incoming(II, menu(II, {Gallimaufry = 110000}), 'Tester', noon)
    same(#row('Gallimaufry').days, 1, 'a day without any takes no room')
    currencies.incoming(II, menu(II, {Gallimaufry = 115000}), 'Tester', noon)
    same(#row('Gallimaufry').days, 2, 'days') same(last('Gallimaufry'), '2999-01-02 115000 5000 0', 'the next day')
end)

test('it is in a file of this character, which does not grow for ever', function()
    local f = assert(io.open(windower.addon_path .. 'data/Tester_currencies.json', 'rb'), 'no file')
    local saved = json.decode(f:read('*a')) f:close()
    same(table.concat(saved.days.Gallimaufry[2], ' '), '2999-01-02 115000 5000 0', 'in the file')
    for i = 1, currencies.KEEP + 20 do
        currencies.incoming(II, menu(II, {Gallimaufry = i}), 'Other', os.time({year = 2030, month = 1, day = i, hour = 12}))
    end
    local other = currencies.state('Other')
    for _, r in ipairs(other.rows) do if r.name == 'Gallimaufry' then same(#r.days, currencies.KEEP, 'days kept') same(r.days[#r.days][2], currencies.KEEP + 20, 'the newest') end end
    same(last('Gallimaufry'), '2999-01-02 115000 5000 0', 'Tester still has their own')
end)

test('gil is there too, also with the diary off, and what changed in between is not lost', function()
    browse('POST', '/diary', 'off')
    game.items.gil = 5000
    game.zone = game.zone == 230 and 231 or 230
    play(100)
    check(last('Gil'):find(today .. ' 5000 ', 1, true), 'the first look')
    require('lib/purse').clear('Tester', 'all')
    game.items.gil = 7000
    play(620)
    same(last('Gil'), today .. ' 7000 2000 0', 'later')
    require('lib/purse').saw('Tester', '2999-01-01', 6000, 0) -- another day, and nobody saw the 1,000 go
    same(last('Gil'), '2999-01-01 6000 0 1000', 'spent somewhere else')
    browse('POST', '/diary', 'on')
    healthy()
end)

test('nothing is asked in a cutscene or with it switched off', function()
    game.player.status = 4
    clear() play(700)
    same(asks(), '0 0', 'in a cutscene')
    game.player.status = 0
    ap('use currencies off')
    clear() play(700)
    same(asks(), '0 0', 'off')
    comes(II, {Gallimaufry = 1})
    same(browse('POST', '/currencies', ''), 400, 'the page')
    ap('use currencies on')
    check(last('Gallimaufry') ~= today .. ' 1 0 0', 'it read along while off')
    healthy()
end)
