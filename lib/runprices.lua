-- What the things from a farming run go for on the auction house, for the runs on the Diary page. Shop prices (displays/shopprices) reads FFXIAH for it.
local json = require('lib/json')
local prices = {}

local function shop()
    local d = require('lib/displays').find('shopprices')
    return d and d.on and d.env and d.env.look_up_prices and d.env or nil
end

-- The middle price of one, or its share of a stack when it only sells in stacks, and when that was read. Nothing if there is no price.
local function of_one(tool, id, stack)
    local one, full = tool.price_info(id), stack > 1 and tool.price_info(id, true) or nil
    if one and one.median > 0 then return one.median, one.time end
    if full and full.median > 0 then return math.floor(full.median / stack), full.time end
end

-- body: 'read' to start, 'stop' to stop or nothing to only look, and then the name of an item on each line.
-- for_sale: the names the auction house takes, from auction.index. Returns what the page shows.
function prices.state(body, items, for_sale)
    local tool = shop()
    if not tool then return {problem = 'Switch on Prices in Config to see what your items sell for.'} end
    if not tool.price_server() then return {problem = "FFXIAH doesn't have your server, so there are no prices."} end
    local what, names = body:match('^(%a*)\n?(.*)$')
    local known, ids = {}, {}
    for name in (names or ''):gmatch('[^\r\n]+') do
        local id = for_sale[name:lower()]
        if id and not known[name] then
            ids[#ids + 1] = id
            local price, time = of_one(tool, id, items[id].stack or 1)
            known[name] = {id = id, price = price, time = time}
        elseif not id then known[name] = {never = true} end -- the auction house doesn't take it
    end
    if what == 'read' then tool.look_up_prices(ids, 'runs') elseif what == 'stop' then tool.look_up_prices({}, 'runs') end
    return {server = tool.price_server(), left = tool.prices_left('runs'), resting = tool.prices_resting(), asks = tool.may_ask(), items = known}
end

return prices
