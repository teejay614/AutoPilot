-- What the things from your farming runs sell for, on the Diary page. The runs themselves are in tests/runs.js.
start_addon()
local json = require('lib/json')
local function look(what, ...) return json.decode(select(2, browse('POST', '/runprices', what .. '\n' .. table.concat({...}, '\n')))) end
local shell, oil = id_of('items', 'Matamata Shell'), id_of('items', 'Slime Oil')

game.server = 28
ffxiah = function(path)
    local price = path:find('/item/' .. shell .. '/') and not path:find('stack=1') and 3000 or path:find('/item/' .. oil .. '/') and path:find('stack=1') and 12000
    if not price then return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [];</script>' end
    return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [{"price":' .. price .. '}];</script><span class=\'sales-rate\'>1</span>'
end

test('only looking asks FFXIAH nothing, and says what the auction house does not take', function()
    local p = look('', 'Matamata Shell', 'Orvail Box Key')
    same(p.items['Matamata Shell'].price, nil, 'a price')
    same(p.items['Orvail Box Key'].never, true, 'a key')
    play(5)
    same(#asked, 0, 'pages')
end)

test('the button reads the price of one, or its share of a stack', function()
    same(look('read', 'Matamata Shell', 'Slime Oil', 'Orvail Box Key').left, 4, 'pages to read')
    play(30)
    local p = look('', 'Matamata Shell', 'Slime Oil', 'Avatar Blood')
    same(p.left, 0, 'left')
    same(p.items['Matamata Shell'].price, 3000, 'one')
    same(p.items['Slime Oil'].price, 1000, 'one of a stack of 12')
    same(p.items['Avatar Blood'].price, nil, 'nobody asked for it')
    local before = #asked
    look('read', 'Matamata Shell', 'Slime Oil')
    play(10)
    same(#asked, before, 'fresh prices are not read again')
end)

test('it can stop, and says why it cannot', function()
    look('read', 'Avatar Blood', 'Garudite', 'Fenrite')
    same(look('stop').left, 0, 'left after stopping')
    ap('show shopprices off')
    play(1)
    same(look('').problem, nil, 'without the box at shops')
    ap('use just prices') ap('use prices off')
    play(1)
    check(look('read', 'Avatar Blood').problem:find('Prices in Config'), 'every part is off')
    ap('use everything')
    ap('show shopprices on')
    play(1)
    game.server = 1000
    check(look('').problem:find('server'), 'a private server')
    game.server = 28
end)
