-- What the things in an NPC's shop go for on the auction house, from FFXIAH, in a box while the shop is open. Runs inside AutoPilot, see lib/displays.lua.
-- It reads one page at a time, a bit of it each frame, so the game never waits for the site. What it read is kept for a day.
-- luau's error only writes in chat here, so problems are given back instead.
config = require('config')
texts = require('texts')
local res = require('resources')

_addon.name = 'Shop prices'
_addon.author = 'AutoPilot'
_addon.commands = {'shop', 'shopprices'}

local HOST = 'www.ffxiah.com'
local PATIENCE = 15  -- seconds for one page
local GAP = 0.5      -- seconds between pages, to be kind to the site
local REST = 300     -- seconds to leave the site alone when it doesn't answer
local MOST = 32      -- lines in the box
-- FFXIAH's own number for each server. The game has other ones, so they are matched by name.
local SITES = {Bahamut = 1, Shiva = 2, Phoenix = 5, Carbuncle = 6, Fenrir = 7, Sylph = 8, Valefor = 9, Leviathan = 11, Odin = 12, Quetzalcoatl = 16, Siren = 17, Ragnarok = 20, Cerberus = 23, Bismarck = 25, Lakshmi = 27, Asura = 28}
local FILE = autopilot.data .. 'shop_prices.tsv'

settings = config.load({
    stacks = true, -- the price of a stack too
    hours = 24,    -- how long a price is good for
    box = {pos = {x = 560, y = 160}, text = {font = 'Consolas', size = 10}, bg = {alpha = 190}, padding = 6, flags = {draggable = true}},
})
box = texts.new('', settings.box, settings)

local shop            -- {rows, start, seen, gone, guild, last}: the shop you are at, or were at last
local open = false    -- you are in it now
local pinned = false  -- shown with //shop, also when you are not in it
local hidden = false  -- hidden with //shop, until the next shop
local prices = {}     -- ['server id stack'] = {median, rate, time}
local slugs = {}      -- the name FFXIAH has for an item in its addresses, by id
local queue, job, line = {}, nil, nil -- what to read, what it is reading, and the connection
local next_page, rest_till, failures = 0, 0, 0
local dirty, checked = false, 0

------------------------------------------------------------------ prices we know

local function server() -- its name, or nil on a private one
    local s = res.servers[windower.ffxi.get_info().server]
    return s and SITES[s.en] and s.en
end
local function key(id, stack) return (server() or '') .. ' ' .. id .. ' ' .. (stack and 1 or 0) end
local function price(id, stack) return prices[key(id, stack)] end
local function old(p) return os.time() - p.time > settings.hours * 3600 end

local function load_prices()
    local f = io.open(FILE, 'r')
    if not f then return end
    for l in f:lines() do
        local k, median, rate, time = l:match('^(%a+ %d+ [01])\t(%d+)\t([%d.]+)\t(%d+)')
        local p = k and {median = tonumber(median), rate = tonumber(rate) or 0, time = tonumber(time)}
        if p and not old(p) then prices[k] = p end
    end
    f:close()
end

local function save_prices()
    if not dirty then return end
    local f = io.open(FILE, 'w')
    if not f then return end
    for k, p in pairs(prices) do
        if not old(p) then f:write(('%s\t%d\t%.4f\t%d\n'):format(k, p.median, p.rate, p.time)) end
    end
    f:close()
    dirty = false
end

------------------------------------------------------------------ the site

local function hang_up()
    if line then pcall(line.close, line) end
    line = nil
end

-- Runs in a coroutine, and stops for a frame each time there is nothing to do yet. Returns the whole answer, or nil and why not.
local function get(path, site)
    local socket, ssl = require('socket'), require('ssl')
    local till = os.clock() + PATIENCE
    local function wait()
        if os.clock() > till then return false end
        coroutine.yield()
        return true
    end
    local function busy(why) return why == 'timeout' or why == 'wantread' or why == 'wantwrite' end

    line = socket.tcp()
    line:settimeout(0)
    local ok, why = line:connect(HOST, 443)
    if not ok then
        if why ~= 'timeout' then return nil, why end
        repeat
            if not wait() then return nil, 'timeout' end
            local _, ready = socket.select(nil, {line}, 0)
        until ready and ready[1]
    end
    local safe
    safe, why = ssl.wrap(line, {mode = 'client', protocol = 'any', options = {'all', 'no_sslv2', 'no_sslv3', 'no_tlsv1'}, verify = 'none'})
    if not safe then return nil, why end
    line = safe
    line:sni(HOST)
    line:settimeout(0)
    while true do
        ok, why = line:dohandshake()
        if ok then break end
        if not busy(why) then return nil, why end
        if not wait() then return nil, 'timeout' end
    end

    -- HTTP/1.0, so the answer comes in one piece and ends when the site hangs up. The cookie picks the server.
    local ask = ('GET %s HTTP/1.0\r\nHost: %s\r\nUser-Agent: Mozilla/5.0 (compatible; Windower addon)\r\nAccept: text/html\r\nCookie: sid=%d\r\nConnection: close\r\n\r\n'):format(path, HOST, site)
    local from = 1
    while from <= #ask do
        local last, problem, partly = line:send(ask, from)
        if not last and not busy(problem) then return nil, problem end
        from = (last or partly or from - 1) + 1
        if not last and not wait() then return nil, 'timeout' end
    end

    local parts = {}
    while true do
        local all, problem, part = line:receive(16384)
        parts[#parts + 1] = all or part
        if problem == 'closed' then break end
        if problem and not busy(problem) then return nil, problem end
        if not wait() then return nil, 'timeout' end
    end
    hang_up()
    return table.concat(parts)
end

-- Reads the price of one item. Returns {median, rate, time}, or nil, why not, and true if the site wants to be left alone.
local function look_up(id, stack, site)
    local name = slugs[id] or res.items[id].en:lower():gsub("'", ''):gsub('[^%w]+', '-'):gsub('^%-', ''):gsub('%-$', '')
    for _ = 1, 2 do -- the site sends you on if it calls the item something else
        local page, why = get(('/item/%d/%s%s'):format(id, name, stack and '?stack=1' or ''), site)
        if not page then return nil, why end
        local status = page:match('^HTTP/%d%.%d (%d+)')
        if status == '200' then
            if not page:find('Item.sales', 1, true) then return nil, 'a page without prices' end
            slugs[id] = name
            return {median = tonumber(page:match('<td>Median</td>%s*<td><span class=number%-format>(%d+)')) or 0, rate = tonumber(page:match("sales%-rate'>([%d.]+)<")) or 0, time = os.time()}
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
local function a_day(p) return p.median == 0 and '' or p.rate >= 10 and ('%d'):format(p.rate) or p.rate >= 0.05 and ('%.1f'):format(p.rate) or '<0.1' end
local function in_color(text, r, g, b) return ('\\cs(%d,%d,%d)%s\\cr'):format(r, g, b, text) end

-- The two columns of one price: what it goes for, and how many are sold in a day.
local function columns(row, stack)
    local p = price(row.id, stack)
    if stack and row.stack < 2 then return '', '' end
    if not p then return (row.failed or os.clock() < rest_till) and '?' or '...', '' end
    return p.median == 0 and 'no sales' or short(p.median), a_day(p)
end

local function row_text(row)
    local name = #row.name > 24 and row.name:sub(1, 23) .. '.' or row.name
    local text = ('%-24s %10s'):format(name, short(row.price))
    if not row.sells then return in_color(text .. '   not on the auction house', 150, 150, 150) end
    local one, one_day = columns(row)
    text = text .. (' %11s %5s'):format(one, one_day)
    if settings.stacks then text = text .. (' %11s %5s'):format(columns(row, true)) end
    local best, least = 0, math.huge -- for one of them
    local function count(p, n)
        if not p or p.median == 0 then return end
        best, least = math.max(best, p.median / n), math.min(least, p.median / n)
    end
    count(price(row.id), 1)
    if settings.stacks and row.stack > 1 then count(price(row.id, true), row.stack) end
    if best > row.price then return in_color(text, 130, 255, 130) end
    if least < row.price then return in_color(text, 255, 220, 110) end
    return text
end

function draw()
    if not shop or hidden or not (open or pinned) or #shop.rows == 0 then return box:hide() end
    local lines = {('%-24s %10s %11s %5s'):format('FFXIAH, ' .. (server() or ''), 'Shop', 'AH, one', '/day') .. (settings.stacks and (' %11s %5s'):format('AH, stack', '/day') or '')}
    for i, row in ipairs(shop.rows) do
        if i > MOST then lines[#lines + 1] = ('and %d more'):format(#shop.rows - MOST) break end
        lines[#lines + 1] = row_text(row)
    end
    if os.clock() < rest_till then lines[#lines + 1] = in_color("FFXIAH doesn't answer. It tries again later.", 255, 150, 130)
    else lines[#lines + 1] = in_color('sells for more', 130, 255, 130) .. '  ' .. in_color('cheaper on the auction house', 255, 220, 110) end
    box:text(table.concat(lines, '\n'))
    box:show()
end

------------------------------------------------------------------ the shop

-- Every price once first, then the stacks.
local function fill_queue()
    queue = {}
    for _, stack in ipairs({false, true}) do
        for _, row in ipairs(shop.rows) do
            local p = price(row.id, stack)
            if row.sells and not row.failed and (not stack or settings.stacks and row.stack > 1) and (not p or old(p)) then queue[#queue + 1] = {row = row, stack = stack} end
        end
    end
end

local function add(id, cost)
    local item = res.items[id]
    if not item or id == 0 then return end
    for _, row in ipairs(shop.rows) do if row.id == id then row.price = cost return end end
    shop.rows[#shop.rows + 1] = {id = id, name = item.en, price = cost, stack = item.stack or 1, sells = not (item.flags and (item.flags['No Auction'] or item.flags['No PC Trade']))}
end

local function show_shop()
    open, hidden, pinned = true, false, false
    shop.last, shop.seen, shop.gone = os.clock(), false, nil
    local me = windower.ffxi.get_mob_by_target('me')
    shop.x, shop.y = me and me.x, me and me.y
    fill_queue()
    draw()
end

local function leave()
    if not open then return end
    open, queue = false, {}
    save_prices()
    draw()
end

local function u16(s, at) local a, b = s:byte(at, at + 1) return a + b * 256 end
local function u32(s, at) return u16(s, at) + u16(s, at + 2) * 65536 end

windower.register_event('incoming chunk', function(id, data)
    if id ~= 0x03C and id ~= 0x083 or not server() then return end
    if id == 0x03C then -- a shop. A long list comes in parts, which say where they start
        if #data < 20 then return end
        if not (open and shop and not shop.guild and u16(data, 5) > 0) then shop = {rows = {}} end
        for at = 9, #data - 11, 12 do add(u16(data, at + 4), u32(data, at)) end
    else -- a guild. These come in parts too, right after each other
        if not (open and shop and shop.guild and os.clock() - shop.last < 3) then shop = {rows = {}, guild = true} end
        for at = 5, math.min(#data - 7, 237), 8 do add(u16(data, at), u32(data, at + 4)) end
    end
    show_shop()
end)

-- The game doesn't say when a shop closes, so this looks if a menu is still open.
local function still_there(now)
    if windower.ffxi.get_info().menu_open then
        shop.seen, shop.gone = true, nil
    else
        shop.gone = shop.gone or now
        if now - shop.gone > (shop.seen and 0.7 or 10) then return false end
    end
    local me = windower.ffxi.get_mob_by_target('me')
    return not (me and shop.x) or (me.x - shop.x) ^ 2 + (me.y - shop.y) ^ 2 < 100
end

local function finished(done, p, leave_alone)
    local row = done.row
    next_page = os.clock() + GAP
    if p then
        failures, dirty = 0, true
        prices[done.key] = p
    else
        row.failed, failures = true, failures + 1
        if leave_alone or failures >= 3 then rest_till, failures, queue = os.clock() + REST, 0, {} end
    end
    if #queue == 0 then save_prices() end
    draw()
end

windower.register_event('prerender', function()
    local now = os.clock()
    if open and now - checked > 0.2 then
        checked = now
        if not still_there(now) then leave() end
    end
    if job then
        local ok, p, _, leave_alone = coroutine.resume(job.run)
        if ok and coroutine.status(job.run) ~= 'dead' then return end
        local done = job
        job = nil
        hang_up()
        finished(done, ok and p or nil, leave_alone)
    elseif queue[1] and now >= next_page and now >= rest_till then
        local want, site = table.remove(queue, 1), SITES[server() or '']
        if not site then return end
        job = {row = want.row, stack = want.stack, key = key(want.row.id, want.stack), run = coroutine.create(function() return look_up(want.row.id, want.stack, site) end)}
    end
end)

windower.register_event('zone change', 'logout', function()
    leave()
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
    if what == 'stacks' then
        settings.stacks = not settings.stacks
        config.save(settings)
        if open then fill_queue() end
        draw()
        say('the price of a stack is ' .. (settings.stacks and 'ON' or 'OFF'))
    elseif what == 'help' then
        say('opens by itself at an NPC\'s shop. //shop hides it, or shows the last shop again. //shop again reads new prices. //shop stacks turns the price of a stack on or off')
    elseif not shop or #shop.rows == 0 then say('open the shop of an NPC first')
    elseif what == 'again' then
        for _, row in ipairs(shop.rows) do
            row.failed = false
            prices[key(row.id, false)], prices[key(row.id, true)] = nil, nil
        end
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
