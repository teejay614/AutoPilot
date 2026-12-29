-- What there is to earn with each craft, for the Craft market page: what the things you can make go for, and what goes into them. Shop prices (displays/shopprices) reads FFXIAH for it.
local json = require('lib/json')
local trend = require('lib/trend')
local market = {}

market.CRAFTS = {'woodworking', 'smithing', 'goldsmithing', 'clothcraft', 'leathercraft', 'bonecraft', 'alchemy', 'cooking'}
local LETTER = {w = 1, s = 2, g = 3, c = 4, l = 5, b = 6, a = 7, k = 8}
local BAND, BANDS = 20, 6 -- levels in one part of a craft. The last part is everything over 100
local recipes -- all of them, once somebody looks
local reading -- which part of which craft the shop tool was last asked to read

local function band_of(level) return math.max(1, math.min(BANDS, math.ceil(level / BAND))) end

local function pair(text)
    local id, count = text:match('^(%d+)x(%d+)$')
    return {tonumber(id), tonumber(count)}
end
local function all()
    if recipes then return recipes end
    recipes = {}
    for skill, key_item, crystal, parts, made, better in require('lib/recipes'):gmatch('([^;\n]+);(%d+);(%d+);([^;]*);(%d+x%d+);(%d+x%d+)') do
        local r = {levels = json.list({}), key_item = tonumber(key_item), parts = json.list({{tonumber(crystal), 1}}), made = pair(made), better = pair(better), level = 0}
        for letter, level in skill:gmatch('(%l)(%d+)') do
            level = tonumber(level)
            r.levels[#r.levels + 1] = {LETTER[letter], level}
            if level > r.level then r.craft, r.level = LETTER[letter], level end -- it belongs to the craft that needs the most
        end
        for part in parts:gmatch('%S+') do r.parts[#r.parts + 1] = pair(part) end
        r.at = #recipes + 1
        recipes[r.at] = r
    end
    return recipes
end
market.recipes = all -- for lib/crafting.lua too

-- The craft that makes a thing, or nil.
local makers
function market.maker(id)
    if not makers then
        makers = {}
        for _, r in ipairs(all()) do
            for _, made in ipairs({r.made[1], r.better[1]}) do makers[made] = makers[made] or market.CRAFTS[r.craft] end
        end
    end
    return makers[id]
end

local function sells(item) return item and item.flags and not item.flags['No Auction'] and not item.flags['No PC Trade'] end

local function shop() -- what reads the prices, once it is there
    local d = require('lib/displays').find('shopprices')
    return d and d.on and d.env and d.env.look_up_prices and d.env or nil
end

-- body is '', or a craft and a part of it, like 'smithing 3', with 'read' or 'stop' behind it to do that. Without a craft it is the one you are best at.
-- Returns what the page shows.
function market.state(body, player, key_items, res)
    local tool = shop()
    if not tool then return {problem = 'The prices are not there yet. Try again in a moment.'} end
    local server = tool.price_server()
    if not server then return {problem = "FFXIAH doesn't have your server."} end
    local name, band, what = body:match('^(%l+) (%d) ?(%l*)$')
    local skills, craft, best = json.list({}), nil, 1
    for i, c in ipairs(market.CRAFTS) do
        skills[i] = player and player.skills and player.skills[c] or 0
        if skills[i] > skills[best] then best = i end
        if c == name then craft = i end
    end
    craft = craft or best
    band = tonumber(band) or band_of(skills[craft])
    local has = {}
    for _, id in ipairs(key_items or {}) do has[id] = true end

    local list, ids, items, asked = json.list({}), {}, {}, {}
    local function add(id) -- the order is the order they are read in
        if asked[id] then return end
        asked[id] = true
        if sells(res.items[id]) then ids[#ids + 1] = id end
    end
    for _, r in ipairs(all()) do
        if r.craft == craft and band_of(r.level) == band and res.items[r.made[1]] and (sells(res.items[r.made[1]]) or sells(res.items[r.better[1]])) then
            local key = res.key_items[r.key_item]
            list[#list + 1] = {levels = r.levels, parts = r.parts, made = r.made, better = r.better, key = r.key_item > 0 and (key and key.en or 'a key item') or nil, has_key = has[r.key_item]}
            add(r.made[1])
            add(r.better[1])
        end
    end
    local results = #ids
    for _, r in ipairs(list) do for _, p in ipairs(r.parts) do add(p[1]) end end
    if what == 'read' then
        reading = {craft = craft, band = band}
        tool.look_up_prices(ids, 'craft')
    elseif what == 'stop' then
        tool.look_up_prices({}, 'craft')
        reading = nil
    end

    local made = {}
    for i = 1, results do made[ids[i]] = true end
    for id in pairs(asked) do
        local item = res.items[id]
        if item then
            local size = item.stack or 1
            local one, full = trend.show(tool.price_info(id), size > 1 and tool.price_info(id, true) or nil, made[id])
            items[tostring(id)] = {name = item.en, stack = size, one = one, full = full, npc = tool.shop_asks(id)}
        end
    end
    local left = tool.prices_left('craft')
    return {server = server, craft = craft, band = band, skills = skills, recipes = list, items = items, left = left, resting = tool.prices_resting(), reading = left > 0 and reading or nil}
end

-- You switched it off: what it still wanted to read is forgotten.
function market.stop()
    local tool = shop()
    if tool then tool.look_up_prices({}, 'craft') end
    reading = nil
end

return market
