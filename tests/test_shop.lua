-- The box with auction house prices at an NPC's shop.
start_addon()
local displays = require('lib/displays')

local function number(n, size)
    local t = {}
    for i = 1, size do t[i] = string.char(n % 256) n = math.floor(n / 256) end
    return table.concat(t)
end
local function shop(list, from) -- {{name, price}, ...}
    local t = {('\0'):rep(4), number(from or 0, 2), '\0\0'}
    for i, x in ipairs(list) do t[#t + 1] = number(x[2], 4) .. number(id_of('items', x[1]), 2) .. number(i - 1, 2) .. ('\0'):rep(4) end
    fire('incoming chunk', 0x03C, table.concat(t), table.concat(t), false)
end
local function enter(...) game.menu_open = true shop(...) end
local function leave() game.menu_open = false play(2) end
local function box() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^FFXIAH') then return b.text end end end
local function line_of(name) return (box() or ''):match('[^\n]*' .. name .. '[^\n]*') end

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

test('a shop shows its things at once, and their prices as they come in', function()
    enter({{'Copper Ore', 11}, {'Fire Crystal', 150}})
    play(0.2)
    check(line_of('Copper Ore'):find('11') and line_of('Copper Ore'):find('%.%.%.'), 'before the prices: ' .. tostring(box()))
    play(20)
    local l = line_of('Copper Ore')
    check(l:find('50') and l:find('50.* Slow') and l:find('12,000.*Very Fast'), 'copper ore: ' .. l)
    check(l:find('cs%(130,255,130%)'), 'it sells for more, but is not green: ' .. l)
    l = line_of('Fire Crystal')
    check(l:find('90') and l:find('Dead Slow'), 'fire crystal, which the site calls something else: ' .. l)
    check(l:find('cs%(255,220,110%)'), 'it is cheaper there, but not yellow: ' .. l)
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
    check(line_of('Copper Ore'):find('12,000'), 'the price is not there')
end)

test('a long list in two parts is one list', function()
    shop({{'Copper Ore', 11}}, 0)
    shop({{'Fire Crystal', 150}}, 1)
    play(0.3)
    check(line_of('Copper Ore') and line_of('Fire Crystal'), 'a part is missing')
    shop({{'Fire Crystal', 150}}, 0)
    play(0.3)
    same(line_of('Copper Ore'), nil, 'what the last shop had')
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
    check(line_of('Copper Ore'), 'copper ore is missing')
    check(line_of('Kraken Club'):find('no sales'), 'never sold: ' .. tostring(line_of('Kraken Club')))
    check(box():find('not on the auction house'), 'it does not say what you cannot sell')
    for i = before + 1, #asked do check(not asked[i].path:find('/item/' .. closed.id .. '/'), 'it asked for ' .. closed.en) end
    leave()
end)

local function bag() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^Your items') then return b.text end end end
local function mine(name) return (bag() or ''):match('[^\n]*' .. name .. '[^\n]*') end
local function appraise(slot, gil, kind)
    local data = ('\0'):rep(4) .. number(gil, 4) .. string.char(slot, kind or 0) .. '\0\0' .. number(1, 4)
    fire('incoming chunk', 0x03D, data, data, false)
end

test('your own items have a box too, and say what the NPC pays once you pick one', function()
    carry(1, 'Copper Ore', 12) carry(2, 'Fire Crystal', 3) carry(3, 'Bronze Cap', 1, 5) -- you wear that one
    enter({{'Kraken Club', 5}})
    play(15)
    check(mine('Copper Ore x12'):find('12,000'), 'the price of your full stack: ' .. tostring(bag()))
    check(mine('Fire Crystal x3') and not mine('Bronze Cap'), 'the wrong items: ' .. bag())
    check(bag():find('Copper Ore.*Fire Crystal'), 'what is worth most is not first')
    appraise(2, 200)
    play(0.5)
    local l = mine('>Fire Crystal')
    check(l and l:find('200') and l:find('cs%(255,220,110%)'), 'the NPC pays more, but it does not say so: ' .. bag())
    check(bag():find('Fire Crystal.*Copper Ore'), 'what you picked is not on top')
    appraise(1, 3)
    play(0.5)
    same(mine('Fire Crystal'), nil, 'the NPC pays more for it, so it has no place in the list')
    check(mine('Copper Ore'):find('12,000 a stack') and mine('Copper Ore'):find('Very Fast'), 'the best way to sell it: ' .. mine('Copper Ore'))
    check(mine('>Copper Ore'):find('cs%(130,255,130%)'), 'the auction house pays more, but it is not green')
    appraise(1, 36, 1) -- the sale itself
    play(0.5)
    check(not mine('Copper Ore'):find(' 36%D'), 'it took the sale for a price')
end)

test('what you sold is gone from the box, and //shop bag hides it', function()
    game.items.inventory[2] = {id = 0, count = 0, status = 0, slot = 2, bazaar = 0}
    play(1)
    same(mine('Fire Crystal'), nil, 'the sold one')
    command('shop bag')
    play(0.5)
    same(bag(), nil, 'after //shop bag')
    check(box(), 'the other box is gone too')
    command('shop bag')
    play(0.5)
    check(bag(), 'it does not come back')
    leave()
    same(bag(), nil, 'after leaving')
    check(read_file(windower.addon_path .. 'data/shop_prices.tsv'):find('npc\t' .. ore .. '\t3%s'), 'what the NPC pays is not saved')
    game.items.inventory[1] = {id = 0, count = 0, status = 0, slot = 1, bazaar = 0}
end)

test('only the ten that make the most gil are there, and nothing that does not sell', function()
    local was, names = ffxiah, {'Copper Ore', 'Tin Ore', 'Iron Ore', 'Silver Ore', 'Zinc Ore', 'Bronze Sword', 'Bronze Dagger', 'Bronze Axe', 'Bronze Knife', 'Bronze Mace', 'Bronze Rod', 'Bronze Spear'}
    ffxiah = function(path)
        for i, name in ipairs(names) do
            if path:find('^/item/' .. id_of('items', name) .. '/') then return i < 12 and page(i * 1000, '2') or page() end
        end
        return page()
    end
    for i, name in ipairs(names) do carry(i, name, 1) end
    enter({{'Kraken Club', 5}})
    command('shop again')
    play(120)
    local text = bag() or ''
    for i in ipairs(names) do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
    ffxiah = was
    leave()
    check(not text:find('Still reading'), 'it is not done: ' .. text)
    local _, lines = text:gsub('Average', '')
    same(lines, 10, 'items in the box')
    check(not text:find('Bronze Spear'), 'one that never sold: ' .. text)
    check(not text:find('Copper Ore'), 'the eleventh: ' .. text)
    check(text:find('Bronze Rod.*Bronze Mace.*Tin Ore'), 'the best is not first: ' .. text)
end)

test('an old price, or one from the first version, is shown while it reads the new one', function()
    local file = windower.addon_path .. 'data/shop_prices.tsv'
    ap('show shopprices off')
    play(1)
    local f = io.open(file, 'w') f:write(('npc\t%d\t3\n'):format(ore)) f:write(('Bismarck %d 0\t77\t2.0000\t%d\n'):format(ore, os.time() - 60)) f:close()
    ap('show shopprices on')
    play(1)
    enter({{'Copper Ore', 11}})
    check(line_of('Copper Ore'):find(' 77%D'), 'the old price is not there: ' .. tostring(box()))
    play(10)
    check(line_of('Copper Ore'):find(' 50%D'), 'the new price is not there')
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
    check(mine('Copper Ore x12'), 'your items are not there before there is a list')
    check(mine('Copper Ore x12'):find('~3'), 'it does not say that price is from an earlier NPC: ' .. bag())
    appraise(1, 4)
    play(0.5)
    check(mine('Copper Ore x12'):find(' 4') and not mine('Copper Ore x12'):find('~'), 'it does not take over what this one pays: ' .. bag())
    game.menu_open = true
    play(1)
    game.menu_open = false
    play(2)
    same(bag(), nil, 'after the menu closed')
    game.menu_open = true
    play(1)
    check(mine('Copper Ore x12'), 'it does not come back with the menu')
    game.menu_open = false
    play(40)
    game.menu_open = true
    play(1)
    same(bag(), nil, 'another menu, much later')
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
