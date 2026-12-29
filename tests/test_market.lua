-- The Fish market page: what fish go for, read from FFXIAH by the shop prices tool.
start_addon()
local json = require('lib/json')
local function market(what) return json.decode(select(2, browse('POST', '/fishmarket', what or ''))) end
local function find(state, name) for _, f in ipairs(state.fish) do if f.name == name then return f end end end
local carp = id_of('items', 'Moat Carp')

game.server = 28
ffxiah = function(path)
    local price = path:find('/item/' .. carp .. '/') and (path:find('stack=1') and 2400 or 100)
    if not price then return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [];</script>' end
    return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [{"price":' .. price .. '}];</script><span class=\'sales-rate\'>' .. (price == 100 and '1.5' or '4') .. '</span>'
end

test('only looking asks FFXIAH nothing', function()
    local m = market()
    check(#m.fish > 100, 'only ' .. #m.fish .. ' fish')
    same(m.server, 'Bismarck', 'server')
    same(find(m, 'Any Fish'), nil, 'Any Fish is not a fish')
    same(find(m, 'Moat Carp').one, nil, 'a price')
    play(5)
    same(#asked, 0, 'pages')
end)

test('it can stop, and reads every fish, also the stacks when shops leave them out', function()
    command('shop stacks')
    local left = market('read').left
    check(left > 100, 'only ' .. left .. ' pages')
    play(10)
    check(market().left < left, 'it reads nothing')
    same(market('stop').left, 0, 'left after stopping')
    play(5)
    local before = #asked
    play(10)
    same(#asked, before, 'pages after stopping')
    market('read')
    for _ = 1, 60 do if market().left > 0 then play(30) end end
    local m = market()
    same(m.left, 0, 'left at the end')
    local f = find(m, 'Moat Carp')
    same(f.one.price, 100, 'one') same(f.one.rate, 1.5, 'sold a day')
    same(f.full.price, 2400, 'a stack') same(f.full.rate, 4, 'stacks a day')
    command('shop stacks')
    same(market('read').left, 0, 'it reads fresh prices again')
end)

test('it says why it cannot', function()
    ap('show shopprices off')
    play(1)
    same(market('stop').problem, nil, 'the page without the box at shops')
    ap('show shopprices on')
    play(1)
    game.server = 1000
    check(market('read').problem:find('server'), 'a private server')
    game.server = 28
end)
