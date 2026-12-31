-- What the things in an NPC's shop go for on the auction house, from FFXIAH, in a box while the shop is open: the one you pick, to buy or to sell, and whether it is worth more there. Runs inside AutoPilot, see lib/displays.lua.
-- It reads one page at a time, a bit of it each frame, so the game never waits for the site. What it read is kept, and read again when it is a day old.
-- luau's error only writes in chat here, so problems are given back instead.
config = require('config')
texts = require('texts')
local res = require('resources')
local https = require('lib/https')
local json = require('lib/json')

_addon.name = 'Shop prices'
_addon.author = 'AutoPilot'
_addon.commands = {'shop', 'shopprices'}

local HOST = 'www.ffxiah.com'
local GAP = 0.5      -- seconds between pages, to be kind to the site
local KEEP = 14 * 86400 -- an old price is still there this long, to show while it reads the new one
local REST = 300     -- seconds to leave the site alone when it doesn't answer
local RECENT = 10    -- sales that count for a price
local HISTORY = 20   -- sales that are kept with a price, to show where it is going
-- FFXIAH's own number for each server. The game has other ones, so they are matched by name.
local SITES = {Bahamut = 1, Shiva = 2, Phoenix = 5, Carbuncle = 6, Fenrir = 7, Sylph = 8, Valefor = 9, Leviathan = 11, Odin = 12, Quetzalcoatl = 16, Siren = 17, Ragnarok = 20, Cerberus = 23, Bismarck = 25, Lakshmi = 27, Asura = 28}
local FILE = autopilot.data .. 'shop_prices.tsv'

settings = config.load({
    stacks = true, -- the price of a stack too
    hours = 24,    -- how long a price is good for
    bag = true,    -- your own items too, when you pick one to sell
    box = {pos = {x = 560, y = 160}, text = {font = 'Consolas', size = 10}, bg = {alpha = 190}, padding = 6, flags = {draggable = true}},
})
box = texts.new('', settings.box, settings)

local shop            -- {rows, start, seen, gone, guild, last}: the shop you are at, or were at last
local open = false    -- you are in it now
local pinned = false  -- shown with //shop, also when you are not in it
local hidden = false  -- hidden with //shop, until the next shop
local prices = {}     -- ['server id stack'] = {median, rate, time, sales}. sales are {when, price}, the oldest first
local asks = {}       -- the least a shop asked for one lately, by id: {price, time}
local bag, bag_was = {}, ''  -- the things you carry that an NPC takes: {id, name, count, stack, sells}
local picked          -- the one you last picked: {id, mine}. mine is true when it is yours to sell
local npc = {}        -- what an NPC pays for one, by id. The game only says it when you pick the item
local failed = {}     -- the ids it could not read in this shop
local slugs = {}      -- the name FFXIAH has for an item in its addresses, by id
local extra = {gear = {}, fish = {}, craft = {}, runs = {}} -- what //ap export gear, the Fish market, Craft market and Diary pages want the price of
local pages = {}        -- the watch list's own pages, read before the rest and never from memory: {id, stack, done}
local queue, job, held = {}, nil, {} -- what to read, what it is reading, and the connection
local next_page, rest_till, failures = 0, 0, 0
local dirty, checked = false, 0
local parts = autopilot.parts -- it is also there for other pages that show prices: the box needs Prices, and asking needs a part that uses them
local new_sales = {}  -- lines for the price history that are not written yet, by server

------------------------------------------------------------------ prices we know

local function server() -- its name, or nil on a private one
    local s = res.servers[windower.ffxi.get_info().server]
    return s and SITES[s.en] and s.en
end
local function key(id, stack) return (server() or '') .. ' ' .. id .. ' ' .. (stack and 1 or 0) end
local function price(id, stack) return prices[key(id, stack)] end
local function old(p) return p.redo or os.time() - p.time > settings.hours * 3600 end
local function ancient(p) return os.time() - p.time > KEEP end

local function load_prices()
    local f = io.open(FILE, 'r')
    if not f then return end
    for l in f:lines() do
        local k, median, rate, time, sales = l:match('^(%a+ %d+ [01])\t(%d+)\t([%d.]+)\t(%d+)\t?(.*)')
        local p = k and {median = tonumber(median), rate = tonumber(rate) or 0, time = tonumber(time), redo = sales:sub(1, 5) ~= 'sales', sales = {}} -- earlier versions kept no sales, so those are read again
        for when, gil in (sales or ''):gmatch('(%d+):(%d+)') do p.sales[#p.sales + 1] = {tonumber(when), tonumber(gil)} end
        if p and not ancient(p) then prices[k] = p end
        local id, pays = l:match('^npc\t(%d+)\t(%d+)')
        if id then npc[tonumber(id)] = tonumber(pays) end
        local sold, cost, seen = l:match('^shop\t(%d+)\t(%d+)\t(%d+)')
        if sold then asks[tonumber(sold)] = {price = tonumber(cost), time = tonumber(seen)} end
    end
    f:close()
end

-- Every sale it sees is kept for good, in a file for each server and year: the item, 1 for a stack, when, and the price. No names.
-- FFXIAH only has the last 25. After KEEP days without reading an item, a few of its sales can be in there twice.
local function save_history()
    for s, lines in pairs(new_sales) do
        local f = io.open(('%sprice_history_%s_%s.tsv'):format(autopilot.data, s, os.date('%Y')), 'a')
        if f then
            f:write(table.concat(lines, '\n'), '\n')
            f:close()
            new_sales[s] = nil
        end
    end
end
local function remember_sales(where, sales, before) -- where is the key of the price
    local s_name, id, stack = where:match('^(%a+) (%d+) ([01])$')
    local last = before and before.sales and before.sales[#before.sales]
    if not s_name then return end
    local lines = new_sales[s_name] or {}
    for _, s in ipairs(sales) do
        if not last or s[1] > last[1] then lines[#lines + 1] = ('%s\t%s\t%d\t%d'):format(id, stack, s[1], s[2]) end
    end
    if #lines > 0 then new_sales[s_name] = lines end
end

local function save_prices()
    save_history()
    if not dirty then return end
    local f = io.open(FILE, 'w')
    if not f then return end
    for k, p in pairs(prices) do
        if not ancient(p) then
            local sales = {p.redo and 'old' or 'sales'}
            for _, s in ipairs(p.sales or {}) do sales[#sales + 1] = ('%d:%d'):format(s[1], s[2]) end
            f:write(('%s\t%d\t%.4f\t%d\t%s\n'):format(k, p.median, p.rate, p.time, table.concat(sales, ' ')))
        end
    end
    for id, a in pairs(asks) do f:write(('shop\t%d\t%d\t%d\n'):format(id, a.price, a.time)) end
    for id, pays in pairs(npc) do f:write(('npc\t%d\t%d\n'):format(id, pays)) end
    f:close()
    dirty = false
end

------------------------------------------------------------------ the site

local function hang_up() https.hang_up(held) end

-- The cookie picks the server.
local function get(path, site) return https.get(held, HOST, path, ('Accept: text/html\r\nCookie: sid=%d\r\n'):format(site)) end

-- The middle price of the last sales. FFXIAH's own median looks back much further, so it is late when a price changes.
local function recent(page)
    local list = {}
    for n in (page:match('Item%.sales = (%b[])') or ''):gmatch('"price":"?(%d+)') do -- the newest is first
        list[#list + 1] = tonumber(n)
        if #list == RECENT then break end
    end
    if #list == 0 then return 0 end
    table.sort(list)
    return math.floor((list[math.ceil(#list / 2)] + list[math.floor(#list / 2) + 1]) / 2)
end

-- The last sales with their time and who sold it, if it says so, the oldest first. The names are never written to a file.
local function history(page)
    local list = {}
    for sale in (page:match('Item%.sales = (%b[])') or ''):gmatch('%b{}') do
        local when, gil = sale:match('"saleon":"?(%d+)'), sale:match('"price":"?(%d+)')
        if when and gil then table.insert(list, 1, {tonumber(when), tonumber(gil), sale:match('"seller_name":"([^"]+)"')}) end
    end
    return list
end

-- The bazaars it is in: {who as a link, price, count, zone, last seen}
local function bazaars(page) return json.decode(page:match('Item%.bazaar = (%b[])') or '[]') or {} end

-- Reads the price of one item. Returns {median, rate, time, sales, stock, bazaar}, or nil, why not, and true if the site wants to be left alone.
local function look_up(id, stack, site)
    local name = slugs[id] or res.items[id].en:lower():gsub("'", ''):gsub('[^%w]+', '-'):gsub('^%-', ''):gsub('%-$', '')
    for _ = 1, 2 do -- the site sends you on if it calls the item something else
        local page, why = get(('/item/%d/%s%s'):format(id, name, stack and '?stack=1' or ''), site)
        if not page then return nil, why end
        local status = page:match('^HTTP/%d%.%d (%d+)')
        if status == '200' then
            if not page:find('Item.sales', 1, true) then return nil, 'a page without prices' end
            slugs[id] = name
            return {median = recent(page), rate = tonumber(page:match("sales%-rate'>([%d.]+)<")) or 0, time = os.time(), sales = history(page),
                stock = tonumber(page:match('<span class=.?stock.?>(%d+)<')), bazaar = bazaars(page)}
        elseif status == '301' or status == '302' then
            name = page:match('\r\n[Ll]ocation: [^\r\n]-/item/' .. id .. '/([%w%-_%%.]+)')
            if not name then return {median = 0, rate = 0, time = os.time()} end -- it doesn't know this item
        else return nil, 'answer ' .. tostring(status), status == '403' or status == '429' or status == '503' end
    end
    return nil, 'sent around in circles'
end

------------------------------------------------------------------ the box

local function commas(n)
    local s = ('%d'):format(n)
    while true do
        local more
        s, more = s:gsub('^(%d+)(%d%d%d)', '%1,%2')
        if more == 0 then return s end
    end
end
local function short(n) return n >= 1e9 and ('%.1fb'):format(n / 1e9) or n >= 1e7 and ('%.1fm'):format(n / 1e6) or commas(n) end
local function in_color(text, r, g, b) return ('\\cs(%d,%d,%d)%s\\cr'):format(r, g, b, text) end

-- How fast it sells, in FFXIAH's own words: at least this many in a day.
local SPEEDS = {{8, 'Very Fast', 90, 220, 90}, {4, 'Fast', 90, 220, 90}, {1, 'Average', 210, 210, 60}, {1 / 7, 'Slow', 254, 173, 63}, {1 / 30, 'Very Slow', 240, 100, 90}, {0, 'Dead Slow', 160, 160, 160}}
local function speed(p)
    if not p or p.median == 0 then return (' '):rep(10) end
    for _, s in ipairs(SPEEDS) do if p.rate >= s[1] then return in_color((' %-9s'):format(s[2]), s[3], s[4], s[5]) end end
end

local function amount(id, stack)
    local p = price(id, stack)
    if not p then return (failed[id] or os.clock() < rest_till) and '?' or '...' end
    return p.median == 0 and 'no sales' or short(p.median)
end
local function wants_stack(row) return (settings.stacks or row.full) and row.stack > 1 and (not row.count or row.count >= row.stack) end

-- The most and the least that one of them goes for, or nil if nobody buys it or we don't know yet.
local function worth(row)
    local most, least
    local function count(p, n)
        if not p or p.median == 0 then return end
        most, least = math.max(most or 0, p.median / n), math.min(least or math.huge, p.median / n)
    end
    if not row.sells then return end
    count(price(row.id), 1)
    if wants_stack(row) then count(price(row.id, true), row.stack) end
    return most, least
end

local GREEN, YELLOW, GRAY, WHITE = {130, 255, 130}, {255, 220, 110}, {150, 150, 150}, {255, 255, 255}
local function paint(text, c) return in_color(text, c[1], c[2], c[3]) end

-- How your item is best sold on the auction house: the price, whether that is for a stack, and what we know about it.
local function best_way(row)
    local one, full = price(row.id), wants_stack(row) and price(row.id, true)
    if full and full.median > 0 and full.median / row.stack > (one and one.median or 0) then return full.median, true, full end
    if one and one.median > 0 then return one.median, false, one end
end

-- The thing the box is about: the one you last picked in the game, or else what in this shop sells for the most more on the auction house.
-- Returns the row, whether it is yours, and whether you picked it. The game says nothing while the cursor only moves over a list.
local function shown()
    if picked then
        for _, row in ipairs(picked.mine and bag or shop.rows) do if row.id == picked.id then return row, picked.mine, true end end
    end
    local best, gain
    for _, row in ipairs(shop.rows) do
        local most = worth(row)
        if most and most > row.price and most - row.price > (gain or 0) then best, gain = row, most - row.price end
    end
    return best, false, false
end

-- Whether it is worth more on the auction house, in plain words, in green or amber like the prices.
local function verdict(row, mine, gil)
    if not row.sells then return paint(mine and 'Not on the auction house: sell it to this NPC.' or 'Not on the auction house.', GRAY) end
    local most, least = worth(row)
    if not most then
        local p = price(row.id)
        if p and p.median == 0 then return paint(mine and 'Nobody buys it on the auction house: sell it to this NPC.' or 'It never sold on the auction house.', GRAY) end
        return paint((failed[row.id] or os.clock() < rest_till) and 'FFXIAH has no price for it now.' or 'Reading its price on FFXIAH...', GRAY), WHITE
    end
    if not gil then return paint('Pick it in the game to see what this NPC pays.', GRAY), WHITE end
    if mine then
        if most > gil then
            local best, stack = best_way(row)
            return paint('Sells for more on the auction house' .. (best and ': ' .. short(best) .. (stack and ' a stack' or '') or '') .. '.', GREEN), GREEN
        end
        return paint('Cheaper on the auction house: sell it to this NPC.', YELLOW), YELLOW
    end
    if most > gil then return paint('Sells for more on the auction house than this shop asks.', GREEN), GREEN end
    if least < gil then return paint('Cheaper on the auction house than in this shop.', YELLOW), YELLOW end
    return paint('About the same on the auction house.', WHITE), WHITE
end

-- One box, for the item you picked: what this NPC asks or pays, its single and stack price on FFXIAH and how fast they sell, and which pays more.
function draw()
    if not shop or hidden or not (open or pinned) or not parts.runs('shopprices') then return box:hide() end
    local lines = {paint('FFXIAH, ' .. (server() or ''), WHITE)}
    local row, mine, chosen = shown()
    if row then
        local gil = mine and npc[row.id] or not mine and row.price or nil
        local said, color = verdict(row, mine, gil)
        color = color or GRAY
        if not chosen then lines[#lines + 1] = paint('The best deal here, until you pick one:', GRAY) end
        lines[#lines + 1] = paint((mine and row.count > 1 and '%s x%d' or '%s'):format(row.name, row.count), WHITE)
        lines[#lines + 1] = paint(('%-14s %11s'):format(mine and 'This NPC pays' or 'This shop asks', gil and short(gil) or '-'), WHITE)
        if row.sells then
            lines[#lines + 1] = paint(('%-14s %11s'):format('AH, one', amount(row.id)), color) .. speed(price(row.id))
            if settings.stacks and wants_stack(row) then lines[#lines + 1] = paint(('%-14s %11s'):format('AH, stack of ' .. row.stack, amount(row.id, true)), color) .. speed(price(row.id, true)) end
        end
        lines[#lines + 1] = said
    end
    if os.clock() < rest_till then lines[#lines + 1] = in_color("FFXIAH doesn't answer. It tries again later.", 255, 150, 130)
    elseif not chosen then lines[#lines + 1] = paint('Pick an item in the game to see it here.', GRAY) end
    box:text(table.concat(lines, '\n'))
    box:show()
end

------------------------------------------------------------------ the shop

local function on_auction(item) return not (item.flags and (item.flags['No Auction'] or item.flags['No PC Trade'])) end

-- What you could sell here. Returns true if that changed.
local function read_bag()
    local all, by_id, now = windower.ffxi.get_items(0) or {}, {}, {}
    local list = {}
    for i = 1, 80 do
        local x = all[i]
        local item = type(x) == 'table' and x.id > 0 and x.status == 0 and res.items[x.id] -- not what you wear or have in your bazaar
        if item and not (item.flags and item.flags['No NPC Sale']) then
            local row = by_id[x.id]
            if not row then
                row = {id = x.id, name = item.en, count = 0, stack = item.stack or 1, sells = on_auction(item)}
                by_id[x.id], list[#list + 1] = row, row
            end
            row.count = row.count + x.count
        end
    end
    for i, row in ipairs(list) do now[i] = row.id .. 'x' .. row.count end
    now = table.concat(now, ' ')
    if now == bag_was then return false end
    bag, bag_was = list, now
    return true
end

-- What you picked goes first, then the shop, then your items. Of each, every price for one before the stacks.
local function fill_queue()
    queue = {}
    if not parts.asks() then return end
    local asked = {}
    local function want(rows, only)
        for _, stack in ipairs({false, true}) do
            for _, row in ipairs(rows) do
                local k = key(row.id, stack)
                local p = prices[k]
                if row.sells and not failed[row.id] and not asked[k] and (not only or row.id == only) and (not stack or wants_stack(row)) and (not p or old(p)) and not (job and job.key == k) then
                    asked[k], queue[#queue + 1] = true, {row = row, stack = stack}
                end
            end
        end
    end
    local mine = open and settings.bag and not shop.guild and bag or {}
    if picked then want(picked.mine and mine or shop and shop.rows or {}, picked.id) end
    if shop then want(shop.rows) end
    want(mine)
    want(extra.gear)
    want(extra.fish)
    want(extra.craft)
    want(extra.runs)
end

-- For lib/gearfit.lua ('gear'), lib/fishmarket.lua ('fish'), lib/craftmarket.lua ('craft') and lib/runprices.lua ('runs'), which can be there without a shop. Returns how many pages it has to read.
function look_up_prices(ids, who)
    who = who or 'gear'
    if not server() then return 0 end
    extra[who] = {}
    for _, id in ipairs(ids) do
        extra[who][#extra[who] + 1], failed[id] = {id = id, stack = who ~= 'gear' and res.items[id].stack or 1, full = true, sells = true}, nil
    end
    fill_queue()
    return prices_left(who)
end
function read_page(id, stack, done) pages[#pages + 1] = {id = id, stack = stack, done = done} end -- for lib/watch.lua. Calls done(price), or done() if that failed
function prices_resting() return os.clock() < rest_till end -- the site doesn't answer
function prices_left(who)
    if prices_resting() or not parts.asks() then return 0 end
    local n = 0
    for _, row in ipairs(extra[who or 'gear']) do
        for _, stack in ipairs({false, true}) do
            local p = price(row.id, stack)
            if not failed[row.id] and (not stack or wants_stack(row)) and (not p or old(p)) then n = n + 1 end
        end
    end
    return n
end
function price_info(id, stack) return price(id, stack) end
function price_server() return server() end
function may_ask() return parts.asks() end -- for lib/runprices.lua: false when no part that reads prices is on
function each_price(f) -- calls f(id, stack, price) for every price it has on your server
    local mine = server()
    for k, p in pairs(prices) do
        local s, id, stack = k:match('^(%a+) (%d+) ([01])$')
        if s == mine and not ancient(p) then f(tonumber(id), stack == '1', p) end
    end
end
function sales_of(id, f) -- calls f(stack, when, price) for every sale of it that was kept on your server
    save_history()
    for year = 2026, tonumber(os.date('%Y')) do
        local file = server() and io.open(('%sprice_history_%s_%d.tsv'):format(autopilot.data, server(), year), 'r')
        if file then
            local text = '\n' .. file:read('*a')
            file:close()
            for stack, when, gil in text:gmatch('\n' .. id .. '\t([01])\t(%d+)\t(%d+)') do f(stack == '1', tonumber(when), tonumber(gil)) end
        end
    end
end
function shop_asks(id) return asks[id] and asks[id].price end -- what a shop you were at asks for one, or nil
function known_price(id)
    local p = price(id)
    return p and p.median > 0 and p.median or nil
end

local function add(id, cost, slot)
    local item = res.items[id]
    if not item or id == 0 then return end
    local a = asks[id]
    if cost > 0 and (not a or cost <= a.price or os.time() - a.time > KEEP) then asks[id], dirty = {price = cost, time = os.time()}, true end
    for _, row in ipairs(shop.rows) do if row.id == id then row.price, row.slot = cost, slot return end end
    shop.rows[#shop.rows + 1] = {id = id, name = item.en, price = cost, stack = item.stack or 1, sells = on_auction(item), slot = slot}
end

local function u16(s, at) local a, b = s:byte(at, at + 1) return a + b * 256 end
local function u32(s, at) return u16(s, at) + u16(s, at + 2) * 65536 end

-- Without the box: only what the shop asks, which counts on the Craft market page.
local function note_asks(id, data)
    if not server() or id ~= 0x03C and id ~= 0x083 then return end
    shop, open = {rows = {}}, false
    if id == 0x03C then for at = 9, #data - 11, 12 do add(u16(data, at + 4), u32(data, at), u16(data, at + 6)) end
    else for at = 5, math.min(#data - 7, 237), 8 do add(u16(data, at), u32(data, at + 4)) end end
    shop = nil
end

local function show_shop()
    open, hidden, pinned, picked, failed = true, false, false, nil, {}
    read_bag()
    shop.last, shop.seen, shop.gone = os.clock(), false, nil
    local me = windower.ffxi.get_mob_by_target('me')
    shop.x, shop.y = me and me.x, me and me.y
    fill_queue()
    draw()
end

local function leave()
    if not open then return end
    open, shop.left = false, os.clock() -- it goes on reading what is still in the queue, for the next time
    save_prices()
    draw()
end


-- The NPC says what it pays for one of what you picked.
local function appraised(data)
    if #data < 16 or data:byte(10) ~= 0 or u32(data, 13) > 1 then return end -- that one is about a sale
    local x = windower.ffxi.get_items(0, data:byte(9))
    if not x or x.id == 0 then return end
    if settings.bag and not shop.guild then picked = {id = x.id, mine = true} end
    if npc[x.id] ~= u32(data, 5) then npc[x.id], dirty = u32(data, 5), true end
    fill_queue()
    draw()
end

windower.register_event('incoming chunk', function(id, data)
    if not parts.runs('shopprices') then return note_asks(id, data) end
    if id == 0x03D and server() then
        if not open then -- you are selling, so there is a shop
            shop = {rows = {}}
            show_shop()
        end
        return appraised(data)
    elseif id == 0x03E and server() and not open then -- Buy or Sell: the list comes before or after it
        shop = {rows = {}}
        return show_shop()
    end
    if id ~= 0x03C and id ~= 0x083 or not server() then return end
    if id == 0x03C then -- a shop. A long list comes in parts, which say where they start
        if #data < 20 then return end
        if not (open and shop and not shop.guild and u16(data, 5) > 0) then shop = {rows = {}} end
        for at = 9, #data - 11, 12 do add(u16(data, at + 4), u32(data, at), u16(data, at + 6)) end
    else -- a guild. These come in parts too, right after each other
        if not (open and shop and shop.guild and os.clock() - shop.last < 3) then shop = {rows = {}, guild = true} end
        for at = 5, math.min(#data - 7, 237), 8 do add(u16(data, at), u32(data, at + 4)) end
    end
    show_shop()
end)

-- You buy one: that is the one you picked in the shop. A shop names it by its place in the list, a guild by the item.
windower.register_event('outgoing chunk', function(id, data)
    if not (open and shop) or id ~= 0x083 and id ~= 0x0AA or #data < 8 then return end
    for _, row in ipairs(shop.rows) do
        if id == 0x083 and row.slot == data:byte(11) or id == 0x0AA and row.id == u16(data, 5) then
            picked = {id = row.id, mine = false}
            fill_queue()
            return draw()
        end
    end
end)

local function near(yalms) -- you are still where you opened it
    local me = windower.ffxi.get_mob_by_target('me')
    return not (me and shop.x) or (me.x - shop.x) ^ 2 + (me.y - shop.y) ^ 2 < yalms ^ 2
end

-- The game doesn't say when a shop closes, so this looks if a menu is still open.
local function still_there(now)
    if windower.ffxi.get_info().menu_open then
        shop.seen, shop.gone = true, nil
    else
        shop.gone = shop.gone or now
        if now - shop.gone > (shop.seen and 0.7 or 60) then return false end -- Buy or Sell may not count as a menu
    end
    return near(shop.seen and 10 or 2)
end

-- Going back from a list to Buy or Sell can look like leaving. So when a menu opens again soon, and you didn't walk away, you are still there.
local function came_back(now)
    if not (shop and shop.left and now - shop.left < 30 and windower.ffxi.get_info().menu_open and near(2)) then return end
    open, shop.seen, shop.gone = true, true, nil
    read_bag()
    fill_queue()
    draw()
end

local function finished(done, p, leave_alone)
    next_page = os.clock() + GAP
    if p then
        failures, dirty = 0, true
        if p.sales then
            remember_sales(done.key, p.sales, prices[done.key])
            while #p.sales > HISTORY do table.remove(p.sales, 1) end
        end
        prices[done.key] = p
    elseif done.done then -- the watch list has its own waits, so only a no from the site counts for the rest
        if leave_alone then rest_till, queue = os.clock() + REST, {} end
    else
        failed[done.id], failures = true, failures + 1
        if leave_alone or failures >= 3 then rest_till, failures, queue = os.clock() + REST, 0, {} end
    end
    if done.done then done.done(p) end
    if #queue == 0 then save_prices() end
    draw()
end

windower.register_event('prerender', function()
    local now = os.clock()
    if shop and not parts.runs('shopprices') then -- its box was switched off
        shop, open, pinned, picked = nil, false, false, nil
        fill_queue()
        draw()
    end
    if queue[1] and not parts.asks() then queue = {} end
    if shop and now - checked > 0.2 then
        checked = now
        if not open then came_back(now)
        elseif not still_there(now) then leave()
        elseif settings.bag and read_bag() then -- you sold or bought something
            fill_queue()
            draw()
        end
    end
    if job then
        local ok, p, _, leave_alone = coroutine.resume(job.run)
        if ok and coroutine.status(job.run) ~= 'dead' then return end
        local done = job
        job = nil
        hang_up()
        finished(done, ok and p or nil, leave_alone)
    elseif pages[1] and now >= next_page and now >= rest_till then
        local want, site = table.remove(pages, 1), SITES[server() or '']
        if not site then return want.done() end
        job = {id = want.id, key = key(want.id, want.stack), done = want.done, run = coroutine.create(function() return look_up(want.id, want.stack, site) end)}
    elseif queue[1] and now >= next_page and now >= rest_till then
        local want, site = table.remove(queue, 1), SITES[server() or '']
        if not site then return end
        job = {id = want.row.id, key = key(want.row.id, want.stack), run = coroutine.create(function() return look_up(want.row.id, want.stack, site) end)}
    end
end)

windower.register_event('zone change', 'logout', function()
    leave()
    if shop then shop.left = nil end
    pinned = false
    draw()
end)

windower.register_event('unload', function()
    hang_up()
    save_prices()
end)

local function say(text) windower.add_to_chat(207, 'Shop prices: ' .. text) end

windower.register_event('addon command', function(what)
    what = what and what:lower()
    if what == 'bag' then
        settings.bag = not settings.bag
        config.save(settings)
        if not settings.bag and picked and picked.mine then picked = nil end
        if open then fill_queue() end
        draw()
        say('your own items are ' .. (settings.bag and 'ON' or 'OFF'))
    elseif what == 'stacks' then
        settings.stacks = not settings.stacks
        config.save(settings)
        if open then fill_queue() end
        draw()
        say('the price of a stack is ' .. (settings.stacks and 'ON' or 'OFF'))
    elseif what == 'help' then
        say('opens by itself at an NPC\'s shop. //shop hides it, or shows the last shop again. //shop again reads new prices. //shop stacks turns the price of a stack on or off, and //shop bag your own items when you pick one to sell')
    elseif not shop or #shop.rows == 0 then say('open the shop of an NPC first')
    elseif what == 'again' then
        for _, rows in ipairs({shop.rows, open and bag or {}}) do
            for _, row in ipairs(rows) do prices[key(row.id, false)], prices[key(row.id, true)] = nil, nil end
        end
        failed = {}
        rest_till, hidden = 0, false
        pinned = not open
        fill_queue()
        draw()
    elseif what then say('there is no //shop ' .. what .. '. Try //shop help')
    elseif open then
        hidden = not hidden
        draw()
    else
        pinned, hidden = not pinned, false
        draw()
    end
end)

load_prices()
