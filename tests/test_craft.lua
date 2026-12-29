-- The Craft market and Market trends pages, and the sales they keep.
start_addon()
local json = require('lib/json')
local function market(what) return json.decode(select(2, browse('POST', '/craftmarket', what or ''))) end
local function trends() return json.decode(select(2, browse('GET', '/trends'))) end
local ingot, ore, crystal = id_of('items', 'Copper Ingot'), id_of('items', 'Copper Ore'), id_of('items', 'Fire Crystal')
local function recipe(state, id, key) for _, r in ipairs(state.recipes) do if r.made[1] == id and (r.key ~= nil) == (key or false) then return r end end end
local function named(list, id) for _, x in ipairs(list) do if x.id == id then return x end end end

-- 20 sales, the newest first: 15 at `old` and then 5 at `new`.
local function page(old, new, rate)
    local sales = {}
    for i = 1, 20 do sales[i] = ('{"saleon":%d,"seller":1,"price":%d,"buyer_name":"Somebody"}'):format(os.time() - i * 3600, i <= 5 and new or old) end
    return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [' .. table.concat(sales, ',') .. "];</script><span class='sales-rate'>" .. rate .. '</span>'
end
game.server = 28
game.player.skills.smithing, game.player.skills.goldsmithing = 5, 12
ffxiah = function(path)
    if path:find('/item/' .. ingot .. '/') then return path:find('stack=1') and page(2000, 3000, '4') or page(300, 300, '2') end
    if path:find('/item/' .. ore .. '/') then return page(100, 100, '9') end
    return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [];</script>'
end

test('it starts with your best craft at your level, and only looking asks FFXIAH nothing', function()
    local m = market()
    same(m.server, 'Bismarck', 'server') same(m.craft, 3, 'craft') same(m.band, 1, 'levels') same(m.skills[2], 5, 'smithing')
    check(#m.recipes > 20, 'only ' .. #m.recipes .. ' recipes')
    for _, r in ipairs(m.recipes) do for _, l in ipairs(r.levels) do check(l[2] <= 20, 'a level too high') end end
    play(5)
    same(#asked, 0, 'pages')
    check(#market('cooking 5').recipes > 20, 'cooking')
end)

test('every craft has recipes on every part, with things the game knows', function()
    for _, craft in ipairs({'woodworking', 'smithing', 'goldsmithing', 'clothcraft', 'leathercraft', 'bonecraft', 'alchemy', 'cooking'}) do
        for band = 1, 6 do
            local m = market(craft .. ' ' .. band)
            check(#m.recipes > 5, craft .. ' ' .. band)
            for _, r in ipairs(m.recipes) do check(m.items[tostring(r.made[1])] and #r.parts > 1, craft .. ' has a recipe without parts') end
        end
    end
end)

test('it reads what you make and what goes in, and can stop', function()
    local m = market('goldsmithing 1 read')
    check(m.left > 50, 'only ' .. m.left .. ' pages')
    same(m.reading.craft, 3, 'reading')
    same(market('cooking 1').reading.craft, 3, 'it says what it is reading, also on another craft')
    same(market('goldsmithing 1 stop').left, 0, 'left after stopping')
    market('goldsmithing 1 read')
    for _ = 1, 60 do if market().left > 0 then play(30) end end
    m = market()
    same(m.left, 0, 'left at the end') same(m.reading, nil, 'reading at the end')
    local r = recipe(m, ingot)
    check(r, 'no recipe for the ingot')
    same(m.items[tostring(ingot)].full.price, 2500, 'a stack')
    same(m.items[tostring(ore)].one.price, 100, 'ore')
    same(#m.items[tostring(ingot)].full.sales, 20, 'sales to draw')
    same(m.items[tostring(ore)].one.sales, nil, 'sales of an ingredient')
end)

test('trends has what jumped', function()
    local t = trends()
    check(t.count > 50, 'only ' .. t.count .. ' prices')
    local x = named(t.jumped, ingot)
    check(x, 'the ingot did not jump')
    same(x.jump, 50, 'jump') same(x.stack, 12, 'stack') same(x.from, 'goldsmithing', 'its market')
    same(named(t.dipped, ingot), nil, 'dipped')
    same(named(t.jumped, ore), nil, 'something cheap')
end)

test('every sale is kept once, without names', function()
    local text = read_file(windower.addon_path .. 'data/price_history_Bismarck_' .. os.date('%Y') .. '.tsv')
    local _, n = text:gsub('%f[^\n%z]' .. ingot .. '\t1\t%d+\t%d+', '')
    same(n, 20, 'sales of the stack')
    check(not text:find('Somebody'), 'a name')
    check(read_file(windower.addon_path .. 'data/shop_prices.tsv'):find('Bismarck ' .. ingot .. ' 1\t2500\t4%.0000\t%d+\tsales %d+:2000'), 'the sales are not saved with the price')
end)

test('the long graph has every sale once, and one price a day when there are many', function()
    local function past(id) return json.decode(select(2, browse('POST', '/pricehistory', tostring(id)))) end
    local h = past(ingot)
    same(h.server, 'Bismarck', 'server') same(h.stack, 12, 'stack') same(#h.full, 20, 'stacks') same(#h.one, 20, 'single ones')
    same(h.full[1][2], 2000, 'the oldest') same(h.full[20][2], 3000, 'the newest') same(h.full_daily, false, 'daily')
    local f = io.open(windower.addon_path .. 'data/price_history_Bismarck_' .. os.date('%Y') .. '.tsv', 'a')
    f:write(('%d\t1\t%d\t3000\n'):format(ingot, h.full[20][1])) -- the same sale again
    for day = 10, 40 do for i = 1, 3 do f:write(('%d\t1\t%d\t%d\n'):format(ingot, (math.floor(os.time() / 86400) - day) * 86400 + i, i * 100)) end end
    f:close()
    h = past(ingot)
    same(h.full_daily, true, 'daily now') same(h.full[1][2], 200, 'the middle of a day') same(h.full[1][3], 3, 'sales that day')
    same(#h.one, 20, 'single ones are left alone')
    same(#past(id_of('items', 'Kraken Club')).one, 0, 'something never read')
    check(past('x').problem, 'no item')
end)

test('what a shop asks counts for an ingredient', function()
    local function number(n, size) local t = {} for i = 1, size do t[i] = string.char(n % 256) n = math.floor(n / 256) end return table.concat(t) end
    local data = ('\0'):rep(8) .. number(11, 4) .. number(ore, 2) .. ('\0'):rep(6)
    fire('incoming chunk', 0x03C, data, data, false)
    play(1)
    same(market('goldsmithing 1').items[tostring(ore)].npc, 11, 'the shop')
end)

test('all of it is still there after loading again, and nothing is kept twice', function()
    ap('use just prices') ap('use prices off') -- it keeps the prices for other pages, so it only goes with every part
    play(1)
    ap('use everything')
    play(1)
    local m = market('goldsmithing 1')
    same(m.items[tostring(ore)].npc, 11, 'the shop')
    same(#m.items[tostring(ingot)].full.sales, 20, 'sales')
    same(market('goldsmithing 1 read').left, 0, 'pages to read again')
end)

test('a key item you have is known', function()
    local function lumber() for _, r in ipairs(market('woodworking 1').recipes) do if r.key then return r end end end
    check(lumber() and not lumber().has_key, 'you have none')
    game.key_items = {}
    for id = 1984, 2030 do game.key_items[#game.key_items + 1] = id end
    check(lumber().has_key, 'you have it now')
end)

test('it says why it cannot', function()
    ap('show shopprices off')
    play(1)
    same(market().problem, nil, 'the page without the box at shops')
    same(trends().problem, nil, 'the trends without it')
    ap('use market trends off')
    check(trends().problem:find('Market trends are off'), 'the trends are off')
    ap('use market trends on')
end)
