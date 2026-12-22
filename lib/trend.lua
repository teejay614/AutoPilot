-- Where prices are going: worked out from the last sales that Shop prices (displays/shopprices) read from FFXIAH.
local json = require('lib/json')
local trend = {}

local NEW, OLD = 3, 4            -- a jump or a dip: the newest sales against the ones before, and how many of those it needs
local FRESH = 3 * 86400          -- it only just happened if the last sale is no older than this
local LEAST, SLOW = 1000, 1 / 2  -- gil, and sales a day. Below that one odd sale looks like a jump
local MOVED = 10                 -- percent
local MOST = 8                   -- in each list

local function middle(sales, from, to)
    local list = {}
    for i = from, to do list[#list + 1] = sales[i][2] end
    table.sort(list)
    return (list[math.ceil(#list / 2)] + list[math.floor(#list / 2) + 1]) / 2
end
local function percent(new, old) return old > 0 and math.floor(100 * (new - old) / old + 0.5) or nil end

-- p is a price of the shop tool. Returns {change, jump} in percent: the newer half of its sales against the older half, and the last three against all before.
function trend.of(p)
    if p.trend then return p.trend end
    local sales, t = p.sales or {}, {}
    local n = #sales
    if n >= NEW + OLD then
        local half = math.floor(n / 2)
        t.change = percent(middle(sales, half + 1, n), middle(sales, 1, half))
        t.jump = percent(middle(sales, n - NEW + 1, n), middle(sales, 1, n - NEW))
    end
    p.trend = t
    return t
end

-- The prices of the last sales, to draw, and when the first of them was.
local function line(p)
    local list = json.list({})
    for i, s in ipairs(p.sales or {}) do list[i] = s[2] end
    return list, p.sales and p.sales[1] and p.sales[1][1]
end

-- What a page shows of the price of one, and of a stack. draw: also the last sales, of the one that most gil is spent on.
function trend.show(one, full, draw)
    local function show(p, main)
        if not p then return end
        local sales, since
        if draw and main then sales, since = line(p) end
        return {price = p.median, rate = p.rate, time = p.time, change = trend.of(p).change, sales = sales, since = since}
    end
    local stacks = full and full.median > 0 and (not one or one.median == 0 or full.rate * full.median > one.rate * one.median)
    return show(one, not stacks), show(full, stacks)
end

-- The Market trends page. made_by(id) says whose market a thing is on, or nothing.
function trend.state(items, made_by)
    local d = require('lib/displays').find('shopprices')
    local tool = d and d.on and d.env and d.env.each_price and d.env
    if not tool then return {problem = 'Switch on Shop prices under Settings first. It reads the prices.'} end
    if not tool.price_server() then return {problem = "FFXIAH doesn't have your server."} end
    local all, now, count = {}, os.time(), 0
    tool.each_price(function(id, stack, p)
        count = count + 1
        if p.median < LEAST or p.rate < SLOW or not items[id] then return end
        local t = trend.of(p)
        all[#all + 1] = {id = id, stack = stack, p = p, jump = t.jump or 0, change = t.change or 0, fresh = p.sales and #p.sales > 0 and now - p.sales[#p.sales][1] < FRESH, gil = p.rate * p.median}
    end)
    local function best(value, wanted)
        local list, out, had = {}, json.list({}), {}
        for _, x in ipairs(all) do if wanted(x) then list[#list + 1] = x end end
        table.sort(list, function(a, b)
            if value(a) ~= value(b) then return value(a) > value(b) end
            return a.id < b.id or a.id == b.id and not a.stack and b.stack
        end)
        for _, x in ipairs(list) do
            if #out == MOST then break end
            if not had[x.id] then -- one or a stack, not both
                had[x.id] = true
                local sales, since = line(x.p)
                out[#out + 1] = {id = x.id, name = items[x.id].en, stack = x.stack and items[x.id].stack or 1, price = x.p.median, rate = x.p.rate, change = x.change, jump = x.jump, sales = sales, since = since, from = made_by(x.id)}
            end
        end
        return out
    end
    return {server = tool.price_server(), count = count,
        jumped = best(function(x) return x.jump end, function(x) return x.fresh and x.jump >= MOVED end),
        dipped = best(function(x) return -x.jump end, function(x) return x.fresh and x.jump <= -MOVED end),
        rising = best(function(x) return x.change end, function(x) return x.change >= MOVED end),
        falling = best(function(x) return -x.change end, function(x) return x.change <= -MOVED end),
        busiest = best(function(x) return x.gil end, function() return true end)}
end

return trend
