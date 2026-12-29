-- What each fish goes for on the auction house and how fast it sells, for the Fish market page. Shop prices (displays/shopprices) reads FFXIAH for it.
local json = require('lib/json')
local trend = require('lib/trend')
local market = {}

local function shop()
    local d = require('lib/displays').find('shopprices')
    return d and d.on and d.env and d.env.look_up_prices and d.env or nil
end

local function for_sale(catches, items)
    local ids = {}
    for _, name in ipairs(catches.fish) do
        local id = catches.ids[name]
        local flags = id and items[id] and items[id].flags
        if flags and not flags['No Auction'] and not flags['No PC Trade'] then ids[#ids + 1] = id end
    end
    return ids
end

-- what is 'read' to start, 'stop' to stop, or anything else to only look. Returns what the page shows.
function market.state(what, catches, items)
    local tool = shop()
    if not tool then return {problem = 'The prices are not there yet. Try again in a moment.'} end
    if not tool.price_server() then return {problem = "FFXIAH doesn't have your server."} end
    local ids = for_sale(catches, items)
    if what == 'read' then tool.look_up_prices(ids, 'fish') elseif what == 'stop' then tool.look_up_prices({}, 'fish') end
    local list = json.list({})
    for _, id in ipairs(ids) do
        local size = items[id].stack or 1
        local one, full = trend.show(tool.price_info(id), size > 1 and tool.price_info(id, true) or nil, true)
        list[#list + 1] = {id = id, name = catches.by_id[id], stack = size, one = one, full = full}
    end
    return {server = tool.price_server(), left = tool.prices_left('fish'), resting = tool.prices_resting(), fish = list}
end

-- You switched it off: what it still wanted to read is forgotten.
function market.stop()
    local tool = shop()
    if tool then tool.look_up_prices({}, 'fish') end
end

return market
