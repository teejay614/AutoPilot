-- The box with the auction house price of what you pick at an NPC's shop.
start_addon()
local displays = require('lib/displays')

local function number(n, size)
    local t = {}
    for i = 1, size do t[i] = string.char(n % 256) n = math.floor(n / 256) end
    return table.concat(t)
end
local function shop(list, from) -- {{name, price}, ...}
    local t = {('\0'):rep(4), number(from or 0, 2), '\0\0'}
    for i, x in ipairs(list) do t[#t + 1] = number(x[2], 4) .. number(id_of('items', x[1]), 2) .. number((from or 0) + i - 1, 2) .. ('\0'):rep(4) end
    fire('incoming chunk', 0x03C, table.concat(t), table.concat(t), false)
end
local function enter(...) game.menu_open = true shop(...) end
local function leave() game.menu_open = false play(2) end
local function box() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^\\cs%(%d+,%d+,%d+%)FFXIAH, ') then return b.text end end end
local function line_of(text) return (box() or ''):match('[^\n]*' .. text .. '[^\n]*') end
local function buy(slot) -- you buy the one in this place of the shop's list
    local data = ('\0'):rep(4) .. number(1, 4) .. '\0\0' .. string.char(slot) .. ('\0'):rep(5)
    fire('outgoing chunk', 0x083, data, data, false, false)
end
local function guild_buy(name)
    local data = ('\0'):rep(4) .. number(id_of('items', name), 2) .. '\0\1'
    fire('outgoing chunk', 0x0AA, data, data, false, false)
end
local function appraise(slot, gil, kind) -- the NPC says what it pays for the one in this place of your bag
    local data = ('\0'):rep(4) .. number(gil, 4) .. string.char(slot, kind or 0) .. '\0\0' .. number(1, 4)
    fire('incoming chunk', 0x03D, data, data, false)
end
local function boxes_shown() local n = 0 for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('FFXIAH', 1, true) then n = n + 1 end end return n end
local GREEN, AMBER = 'cs%(130,255,130%)', 'cs%(255,220,110%)'

-- A page like FFXIAH's: without sales if it was never sold. The last ten are around `price`, with an odd one. Its own median and the sales before that are far off.
local function page(price, rate)
    local sales = {}
    for i = 1, price and 14 or 0 do sales[i] = ('{"saleon":%d,"seller":1,"price":%d,"seller_name":"A"}'):format(1800000000 - i, i == 3 and 9999999 or i > 10 and 1 or price) end
    return 'HTTP/1.1 200 OK\r\nContent-Type: text/html\r\n\r\n<script>Item.sales = [' .. table.concat(sales, ',') .. '];</script>' .. (price and
        ("<span class='sales-rate'>%s</span><td>Median</td>\n            <td><span class=number-format>%d</span></td>"):format(rate, 888888) or '')
end
local ore, fire_crystal = id_of('items', 'Copper Ore'), id_of('items', 'Fire Crystal')

game.server = 28 -- Bismarck here, and Asura on FFXIAH
ffxiah = function(path)
    if path:find('^/item/' .. ore .. '/copper%-ore$') then return page(50, '0.4') end
    if path:find('^/item/' .. ore .. '/copper%-ore%?stack=1$') then return page(12000, '31.5') end
    if path:find('^/item/' .. fire_crystal .. '/fire%-crystal') then return 'HTTP/1.1 302 Found\r\nLocation: /item/' .. fire_crystal .. '/crystal-of-fire' .. (path:match('%?.*') or '') .. '\r\n\r\n' end
    if path:find('/crystal%-of%-fire') then return page(90, '0.01') end
    return page()
end

test('it starts on, and asks nothing before there is a shop', function()
    same(displays.find('shopprices').on, true, 'on')
    play(5)
    same(#asked, 0, 'pages')
    same(box(), nil, 'the box')
end)

test('a shop shows one box at once, with the best deal once the prices come in', function()
    enter({{'Copper Ore', 11}, {'Fire Crystal', 150}})
    play(0.2)
    check(box() and box():find('Pick an item in the game'), 'before the prices: ' .. tostring(box()))
    play(20)
    same(boxes_shown(), 1, 'boxes')
    check(box():find('best deal') and line_of('Copper Ore'), 'the best deal is not there: ' .. box())
    check(line_of('This shop asks'):find(' 11'), 'what the shop asks: ' .. box())
    check(line_of('AH, one'):find(' 50') and line_of('AH, one'):find('Slow'), 'one: ' .. box())
    check(line_of('AH, stack'):find('12,000') and line_of('AH, stack'):find('Very Fast'), 'a stack: ' .. box())
    check(line_of('Sells for more on the auction house'):find(GREEN), 'it sells for more, but does not say so in green: ' .. box())
end)

test('buying one shows that one, and says plainly which is cheaper', function()
    buy(1)
    play(0.5)
    check(line_of('Fire Crystal') and not line_of('Copper Ore') and not box():find('best deal'), 'the one you bought is not shown: ' .. box())
    check(line_of('This shop asks'):find(' 150') and line_of('AH, one'):find(' 90') and line_of('AH, one'):find('Dead Slow'), 'its prices, from the site that calls it something else: ' .. box())
    check(line_of('Cheaper on the auction house'):find(AMBER), 'it is cheaper there, but not in amber: ' .. box())
    check(not box():find('Pick an item'), 'it still asks you to pick one')
end)

test('it asks for your server by name, and says nothing about you', function()
    for _, a in ipairs(asked) do
        same(a.site, 25, 'the number FFXIAH has for Bismarck')
        check(not a.text:find('Tester'), 'your name is in it')
    end
    check(box():find('Bismarck'), 'the box does not name the server')
end)

test('it goes away with the shop, and the next time the prices are there without asking', function()
    leave()
    same(box(), nil, 'the box after leaving')
    check(read_file(windower.addon_path .. 'data/shop_prices.tsv'):find('Bismarck ' .. ore .. ' 1\t12000'), 'the prices are not saved')
    ap('show shopprices off')
    play(1)
    ap('show shopprices on')
    play(1)
    local before = #asked
    enter({{'Copper Ore', 11}, {'Fire Crystal', 150}})
    play(3)
    same(#asked, before, 'pages')
    check(box():find('12,000'), 'the price is not there: ' .. tostring(box()))
end)

test('a long list in two parts is one list', function()
    shop({{'Copper Ore', 11}}, 0)
    shop({{'Fire Crystal', 150}}, 1)
    play(0.3)
    buy(1)
    play(0.3)
    check(line_of('Fire Crystal'), 'the second part is missing: ' .. box())
    buy(0)
    play(0.3)
    check(line_of('Copper Ore'), 'the first part is missing: ' .. box())
    shop({{'Fire Crystal', 150}}, 0)
    play(0.3)
    check(not box():find('Copper Ore'), 'what the last shop had: ' .. box())
    leave()
end)

test('//shop hides it, and shows the last shop again when you are out of it', function()
    enter({{'Copper Ore', 11}})
    play(0.5)
    check(command('shop'), '//shop was not taken')
    play(0.5)
    same(box(), nil, 'after hiding')
    leave()
    command('shop')
    play(0.5)
    check(line_of('Copper Ore'), 'the last shop does not come back')
    local before = #asked
    command('shop again')
    play(5)
    same(#asked, before + 2, 'pages it read again')
    command('shop stacks')
    play(0.5)
    check(not box():find('stack'), 'the stacks are still there')
    command('shop stacks')
    command('shop')
    play(0.5)
    same(box(), nil, 'after hiding it again')
end)

test('a guild works too, and things you cannot sell are not asked for', function()
    local before = #asked
    local data = ('\0'):rep(4) .. number(ore, 2) .. '\5\20' .. number(9, 4) .. number(id_of('items', 'Kraken Club'), 2) .. '\1\1' .. number(5, 4)
    local closed
    for id, i in pairs(require('resources').items) do if type(i) == 'table' and i.flags and i.flags['No Auction'] and id < 65536 and id > 0 then closed = i break end end
    data = data .. number(closed.id, 2) .. '\1\1' .. number(7, 4)
    data = data .. ('\0'):rep(0xF8 - #data)
    game.menu_open = true
    fire('incoming chunk', 0x083, data, data, false)
    play(6)
    check(line_of('Copper Ore'), 'copper ore is not the best deal: ' .. tostring(box()))
    guild_buy('Kraken Club')
    play(0.3)
    check(line_of('Kraken Club') and box():find('never sold'), 'never sold: ' .. box())
    guild_buy(closed.en)
    play(0.3)
    check(box():find(closed.en, 1, true) and box():find('Not on the auction house'), 'it does not say what you cannot sell: ' .. box())
    for i = before + 1, #asked do check(not asked[i].path:find('/item/' .. closed.id .. '/'), 'it asked for ' .. closed.en) end
    leave()
end)

test('picking one of your own items shows it, and says if the NPC or the auction house pays more', function()
    carry(1, 'Copper Ore', 12) carry(2, 'Fire Crystal', 3) carry(3, 'Bronze Cap', 1, 5) -- you wear that one
    enter({{'Kraken Club', 5}})
    play(15)
    appraise(2, 200)
    play(0.5)
    same(boxes_shown(), 1, 'boxes')
    check(line_of('Fire Crystal x3') and line_of('This NPC pays'):find(' 200'), 'what the NPC pays: ' .. box())
    check(line_of('Cheaper on the auction house: sell it to this NPC'):find(AMBER), 'the NPC pays more, but it does not say so in amber: ' .. box())
    appraise(1, 3)
    play(0.5)
    check(line_of('Copper Ore x12') and not line_of('Fire Crystal'), 'the one you picked is not shown: ' .. box())
    check(line_of('AH, stack'):find('12,000') and line_of('AH, stack'):find('Very Fast') and line_of('AH, one'):find(' 50'), 'its prices: ' .. box())
    check(line_of('Sells for more on the auction house: 12,000 a stack'):find(GREEN), 'the auction house pays more, but it does not say so in green: ' .. box())
    appraise(1, 36, 1) -- the sale itself
    play(0.5)
    check(not box():find(' 36%D'), 'it took the sale for a price')
    appraise(3, 9)
    play(0.5)
    check(not box():find('Bronze Cap'), 'what you wear: ' .. box())
end)

test('//shop bag leaves your own items out, and what the NPC pays is kept', function()
    appraise(1, 3)
    play(0.5)
    command('shop bag')
    play(0.5)
    check(not box():find('Copper Ore x12'), 'your item after //shop bag: ' .. box())
    appraise(1, 3)
    play(0.5)
    check(not box():find('Copper Ore x12'), 'picking it again: ' .. box())
    command('shop bag')
    appraise(1, 3)
    play(0.5)
    check(line_of('Copper Ore x12'), 'it does not come back')
    leave()
    same(box(), nil, 'after leaving')
    check(read_file(windower.addon_path .. 'data/shop_prices.tsv'):find('npc\t' .. ore .. '\t3%s'), 'what the NPC pays is not saved')
    for i = 1, 3 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
end)

test('an old price, or one from the first version, is shown while it reads the new one', function()
    local file = windower.addon_path .. 'data/shop_prices.tsv'
    ap('use just prices') ap('use prices off') -- it keeps the prices for other pages, so it only goes with every part
    play(1)
    local f = io.open(file, 'w') f:write(('npc\t%d\t3\n'):format(ore)) f:write(('Bismarck %d 0\t77\t2.0000\t%d\n'):format(ore, os.time() - 60)) f:close()
    ap('use everything')
    play(1)
    enter({{'Copper Ore', 11}})
    check(line_of('AH, one'):find(' 77%D'), 'the old price is not there: ' .. tostring(box()))
    play(10)
    check(line_of('AH, one'):find(' 50%D'), 'the new price is not there: ' .. tostring(box()))
    leave()
end)

test('it finishes the list after you leave', function()
    local before = #asked
    enter({{'Bronze Mace', 11}, {'Bronze Rod', 11}, {'Bronze Spear', 11}})
    play(0.3)
    leave()
    play(15)
    same(#asked, before + 3, 'pages')
end)

test('Buy or Sell is enough, also when you go back to it', function()
    carry(1, 'Copper Ore', 12)
    game.menu_open = false
    fire('incoming chunk', 0x03E, ('\4'):rep(8), ('\4'):rep(8), false)
    play(15)
    check(box() and box():find('Pick an item in the game'), 'the box is not there before there is a list: ' .. tostring(box()))
    appraise(1, 4)
    play(0.5)
    check(line_of('Copper Ore x12') and line_of('This NPC pays'):find(' 4'), 'what this NPC pays: ' .. tostring(box()))
    game.menu_open = true
    play(1)
    game.menu_open = false
    play(2)
    same(box(), nil, 'after the menu closed')
    game.menu_open = true
    play(1)
    check(line_of('Copper Ore x12'), 'it does not come back with the menu')
    game.menu_open = false
    play(40)
    game.menu_open = true
    play(1)
    same(box(), nil, 'another menu, much later')
    game.items.inventory[1] = {id = 0, count = 0, status = 0, slot = 1, bazaar = 0}
    leave()
end)
test('when the site says no, it is left alone for a while', function()
    ffxiah = function() return 'HTTP/1.1 429 Too Many Requests\r\n\r\n' end
    local before = #asked
    enter({{'Bronze Sword', 100}, {'Bronze Dagger', 100}, {'Bronze Axe', 100}})
    play(10)
    same(#asked, before + 1, 'pages')
    check(box():find("doesn't answer"), 'it does not say so')
    leave()
end)

test('a site that never answers is given up, and the game goes on', function()
    play(301)
    ffxiah = function() end
    enter({{'Bronze Sword', 100}, {'Bronze Dagger', 100}, {'Bronze Axe', 100}, {'Bronze Knife', 100}})
    play(70)
    check(box():find("doesn't answer"), 'it does not give up')
    leave()
end)

test('turned off, it does nothing', function()
    ap('show shopprices off')
    play(1)
    local before = #asked
    enter({{'Bronze Sword', 100}})
    play(3)
    same(box(), nil, 'the box')
    same(#asked, before, 'pages')
    same(command('shop'), false, '//shop')
    leave()
end)
