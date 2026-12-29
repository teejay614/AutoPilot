-- The watch list: tells you in chat when something you want is on the auction house or in a bazaar, read from FFXIAH.
start_addon()
local json = require('lib/json')
local function post(body) return browse('POST', '/watch', body or '') end
local function state(body) return json.decode(select(2, post(body))) end
local ore, crystal = id_of('items', 'Copper Ore'), id_of('items', 'Fire Crystal')
local site = {} -- [path] = {stock, sales = {{price, minutes ago}}, the newest first, bazaar = {{who, price, count, zone, minutes ago, server}}}

game.server = 28 -- Bismarck here
ffxiah = function(path)
    local x = site[path:match('^/item/(%d+)') .. (path:find('stack=1') and ' stack' or '')] or {}
    local sales, bazaar = {}, {}
    for i, s in ipairs(x.sales or {}) do sales[i] = ('{"saleon":%d,"price":%d}'):format(os.time() - s[2] * 60, s[1]) end
    for i, b in ipairs(x.bazaar or {}) do
        local where = b[6] or 'Bismarck'
        bazaar[i] = ([=[["%s.<a href='\/player\/%s\/%s'>%s<\/a> <span class='f-r'>[<a href=\/login>PM<\/a>]<\/span>",%d,%d,"%s",%d]]=]):format(where, where, b[1], b[1], b[2], b[3], b[4],
            b[5] and os.time() - b[5] * 60 or 0)
    end
    return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [' .. table.concat(sales, ',') .. '];Item.bazaar = [' .. table.concat(bazaar, ',') .. "];</script><span class='sales-rate'>1</span>"
        .. '<td>Stock</td><td><span class=stock>' .. (x.stock or '') .. '</span></td>'
end
local function put(id, x) site[tostring(id)] = x end
local function fresh() -- nothing on the list, and nothing remembered
    for _, x in ipairs(state().items) do post('remove\t' .. x.key) end
    site = {}
    post('on')
    play(2)
    clear()
end
local function look() post('now') play(8) end
local function chat(text) return said(text) end

test('it asks nothing while the list is empty', function()
    play(20)
    same(#asked, 0, 'pages')
    same(#state().items, 0, 'items')
end)

test('a bazaar at your price is said once, with who, where and when', function()
    fresh()
    put(ore, {bazaar = {{'Dearshop', 900, 5, 'Nashmau', 4}, {'Goodshop', 450, 12, 'Rabao', 7}}})
    same(post('add\tcopper ore\t\t500'), 200, 'answer')
    play(10)
    check(chat('Copper Ore: Goodshop has 12 for 450 each in Rabao, seen 7 min ago'), 'not said')
    check(not chat('Dearshop'), 'it said one above the price')
    clear()
    look()
    check(not chat('Goodshop'), 'said twice')
    local x = state().items[1]
    same(#x.offers, 2, 'bazaars on the page')
    same(x.offers[1].who, 'Goodshop', 'the cheapest first')
end)

test('a bazaar with a lower price than before, or one that comes back, is said again', function()
    fresh()
    put(ore, {bazaar = {{'Goodshop', 450, 12, 'Rabao', 7}}})
    post('add\tCopper Ore\t\t500') play(10) clear()
    put(ore, {bazaar = {{'Goodshop', 400, 12, 'Rabao', 1}}})
    look()
    check(chat('for 400 each'), 'the lower price')
    put(ore, {}) look() clear()
    put(ore, {bazaar = {{'Goodshop', 400, 12, 'Rabao', 1}}})
    look()
    check(chat('for 400 each'), 'when it came back')
end)

test('it leaves out other servers, your own bazaar, and does not call out one not seen for a day', function()
    fresh()
    put(ore, {bazaar = {{'Farshop', 1, 1, 'Rabao', 2, 'Shiva'}, {'Tester', 2, 1, 'Rabao', 2}, {'Oldshop', 3, 1, 'Rabao', 3000}, {'Lostshop', 4, 1, 'unknown'}}})
    post('add\tCopper Ore\t\t500') play(10)
    check(not chat('shop has') and not chat('Tester has'), 'it said one of them')
    local x = state().items[1]
    same(#x.offers, 2, 'bazaars on the page')
    same(x.offers[1].who, 'Oldshop', 'the first')
    same(x.offers[2].zone, nil, 'a zone it does not know')
    same(x.offers[2].seen, nil, 'a time it does not know')
end)

test('the auction house: back in stock, and sold at your price', function()
    fresh()
    put(ore, {stock = 0, sales = {{900, 60}}})
    post('add\tCopper Ore\t\t500') play(10)
    check(not chat('Copper Ore'), 'nothing to say yet')
    put(ore, {stock = 3, sales = {{900, 60}}})
    look()
    check(chat('Copper Ore: 3 on the auction house again. The last one sold for 900'), 'back in stock')
    clear()
    put(ore, {stock = 2, sales = {{480, 5}, {900, 60}}})
    look()
    check(chat('Copper Ore: sold for 480 on the auction house 5 min ago. 2 for sale'), 'sold at your price')
    clear()
    put(ore, {stock = 1, sales = {{470, 1}, {480, 5}}})
    look()
    check(not chat('Copper Ore'), 'said again while the price is still low')
    same(state().items[1].stock, 1, 'stock on the page')
end)

test('without a price the first look is quiet, and what is new after it is said', function()
    fresh()
    put(ore, {stock = 5, sales = {{900, 60}}, bazaar = {{'Firstshop', 950, 1, 'Rabao', 3}}})
    post('add\tCopper Ore') play(10)
    check(not chat('Copper Ore: '), 'the first look')
    put(ore, {stock = 5, sales = {{900, 60}}, bazaar = {{'Firstshop', 950, 1, 'Rabao', 3}, {'Newshop', 990, 1, 'Rabao', 3}}})
    look()
    check(chat('Newshop has 1 for 990'), 'the new one')
    check(not chat('Firstshop'), 'the old one')
end)

test('a stack: its own page, and bazaars count for as many as a stack holds', function()
    fresh()
    site[crystal .. ' stack'] = {stock = 4, sales = {{5000, 5}}, bazaar = {{'Cheapshop', 100, 30, 'Rabao', 3}, {'Dearshop', 500, 30, 'Rabao', 3}}}
    post('add\tFire Crystal\tstack\t2000') play(10)
    check(asked[#asked].path:find('stack=1'), 'the page of the stack')
    check(chat('Fire Crystal %(stack%): Cheapshop has 30 for 100 each'), 'a stack for 1,200')
    check(not chat('Dearshop'), 'a stack for 6,000')
end)

test('it looks again by itself after the time you picked, and not before', function()
    fresh()
    post('add\tCopper Ore\t\t500')
    same(state('every\t15').every, 15, 'minutes')
    play(10)
    local n = #asked
    play(14 * 60 - 20)
    same(#asked, n, 'pages before it is time')
    play(120)
    same(#asked, n + 1, 'pages after it')
    same(post('every\t1'), 400, 'every minute is too often')
    post('off')
    play(20 * 60)
    same(#asked, n + 1, 'pages while it is off')
    same(state().on, false, 'on')
end)

test('names: part of one gives a choice, and what nobody can sell you is refused', function()
    fresh()
    local s = state('add\tcopper')
    check(#s.choose > 1 and #s.choose <= 10, 'choices')
    local code, text = post('add\tno such thing at all')
    same(code, 400, 'answer') check(text:find('no such thing at all', 1, true), text)
    same(#state().items, 0, 'items')
end)

test('from the game: add with a price, again to change it, the list, and remove', function()
    fresh()
    ap('watch add copper ore 1.5k')
    check(said('Copper Ore'), 'no answer')
    same(state().items[1].most, 1500, 'the price')
    ap('watch add copper ore 2m')
    same(#state().items, 1, 'items') same(state().items[1].most, 2000000, 'the new price')
    ap('watch add stack fire crystal 5,000')
    same(state().items[2].full, true, 'a stack')
    clear()
    ap('watch')
    check(said('Copper Ore') and said('Fire Crystal'), 'the list')
    ap('watch remove copper ore')
    same(#state().items, 1, 'left')
    ap('watch off') same(state().on, false, 'off')
    ap('watch on') same(state().on, true, 'on')
    clear()
    ap('watch what')
    check(said('Use //ap watch'), 'help')
end)

test('there is a most, and each server has its own list', function()
    fresh()
    require('lib/watch').MOST = 1
    post('add\tCopper Ore')
    same(post('add\tFire Crystal'), 400, 'one too many')
    require('lib/watch').MOST = 20
    game.server = 1
    local other = state()
    game.server = 28
    check(other.problem or #other.items == 0, 'the same list on another server')
    same(#state().items, 1, 'items')
end)

test('when the site says no it is left alone, and a page it can not read costs nothing', function()
    fresh()
    local answer = ffxiah
    ffxiah = function() return 'HTTP/1.1 403 Forbidden\r\n\r\n' end
    post('add\tCopper Ore\t\t500') play(10)
    local n = #asked
    post('now') play(60)
    same(#asked, n, 'pages after it said no')
    same(state().resting, true, 'resting')
    play(300)
    ffxiah = answer
    put(ore, {stock = 7})
    play(30 * 60)
    same(state().items[1].stock, 7, 'stock once it answers')
end)

test('it says why it can not', function()
    fresh()
    ap('show shopprices off') play(1)
    check(state().problem:find('Shop prices'), 'the tool is off')
    ap('show shopprices on') play(1)
    game.server = 1000
    check(state().problem:find('server'), 'a private server')
    game.server = 28
    same(#errors, 0, 'errors')
end)
