-- The watch list: things you want to buy. Every so often it reads their pages on FFXIAH, through Shop prices (displays/shopprices),
-- and says in chat when one is back on the auction house, sold at your price, or is in somebody's bazaar at it. It never buys anything.
-- Your list is in data/watch.json, one for each server. What it saw, and who sells it, is only kept until you reload.
local json = require('lib/json')
local files = require('lib/files')
local res = require('resources')
local watch = {MOST = 20, EVERY = {15, 30, 60, 120}} -- things on the list, and the minutes between two looks you can pick from

local USUAL = 30         -- minutes between two looks at first
local DAY = 86400
local TROUBLE = 300      -- seconds to leave it alone after a mistake in here
local PATIENCE = 60      -- seconds to wait for a page
local LINES = 3          -- bazaars it says in chat for one thing at a time
local CHOICES = 10

local seen = {}          -- [server][key of a thing] = what the last look found, see note_page
local waiting            -- {key, at}: the page it asked for
local checked, rest_till = 0, 0
local is_off             -- whether you switched it off, as last read or saved. nil until then
local names              -- [name in lower case] = id, for everything another player can sell you

------------------------------------------------------------------ your list

local function path() return windower.addon_path .. 'data/watch.json' end
local function read_all() -- every time, as your other characters use it too
    local all = files.read_json(path())
    local servers = {}
    for name, list in pairs(type(all.servers) == 'table' and all.servers or {}) do
        if type(name) == 'string' and type(list) == 'table' then
            local good = {}
            for _, x in ipairs(list) do -- a damaged one is left out
                if type(x) == 'table' and type(x.id) == 'number' and res.items[x.id] then
                    good[#good + 1] = {id = x.id, full = x.full == true or nil, most = type(x.most) == 'number' and x.most > 0 and x.most or nil}
                end
            end
            servers[name] = good
        end
    end
    all.servers = servers
    is_off = all.off == true
    return all
end
local function save(all)
    for name, list in pairs(all.servers) do all.servers[name] = json.list(list) end
    is_off = all.off == true
    files.write(path(), json.encode(all))
end
local function minutes(all)
    for _, n in ipairs(watch.EVERY) do if n == all.every then return n end end
    return USUAL
end
local function key_of(x) return x.id .. (x.full and ' stack' or '') end

-- The tool that reads FFXIAH and the name of your server, or nil and why not.
local function shop()
    local d = require('lib/displays').find('shopprices')
    local tool = d and d.on and d.env and d.env.read_page and d.env -- it reads the prices, also when its own box is switched off
    if not require('lib/parts').on('prices') then return nil, 'Prices are off. Type //ap use prices on' end
    if not tool then return nil, 'The prices are not there yet. Try again in a moment.' end
    if not windower.ffxi.get_player() then return nil, 'Log in to a character first.' end
    local server = tool.price_server()
    if not server then return nil, "FFXIAH doesn't have your server." end
    return tool, server
end

local function has(item, flag) return item.flags and item.flags[flag] end
local function on_auction(item) return not has(item, 'No Auction') end
local function index()
    if names then return names end
    names = {}
    for id, item in pairs(res.items) do
        if type(item) == 'table' and item.en and item.flags and not has(item, 'No PC Trade') then
            for _, name in ipairs({item.en:lower(), (item.enl or item.en):lower()}) do names[name] = math.min(names[name] or id, id) end
        end
    end
    return names
end

-- The number of an item, or nil and the names that have this text in them.
local function find(text)
    text = text:lower():gsub('^%s+', ''):gsub('%s+$', '')
    if index()[text] then return index()[text] end
    local list, had = {}, {}
    for name, id in pairs(#text > 1 and index() or {}) do
        if not had[id] and name:find(text, 1, true) then
            had[id] = true
            list[#list + 1] = res.items[id].en
        end
    end
    table.sort(list, function(a, b) -- those that start with it first, then the shortest
        local x, y = a:lower():find(text, 1, true) == 1, b:lower():find(text, 1, true) == 1
        if x ~= y then return x end
        if #a ~= #b then return #a < #b end
        return a < b
    end)
    for i = #list, CHOICES + 1, -1 do list[i] = nil end
    return nil, list
end

-- Puts something on the list of this server, or changes its price. Returns the item, or nil, why not, and names to choose from.
local function add(server, text, full, most)
    local id, choices = find(text)
    if not id then
        if #choices == 0 then return nil, ('Nobody can sell you "%s". Check the name'):format(text) end
        return nil, 'Which one? ' .. table.concat(choices, ', '), choices
    end
    local item = res.items[id]
    if full and (item.stack or 1) < 2 then return nil, item.en .. " doesn't come in stacks" end
    local all = read_all()
    local list = all.servers[server] or {}
    local new = {id = id, full = full or nil, most = most}
    local at = #list + 1
    for i, x in ipairs(list) do if key_of(x) == key_of(new) then at = i end end
    if at > watch.MOST then return nil, ('There are %d things on your list. Remove one first'):format(watch.MOST) end
    list[at], all.servers[server] = new, list
    save(all)
    if seen[server] then seen[server][key_of(new)] = nil end -- look right away, with the new price
    return item
end

local function remove(server, wanted) -- wanted(x) says which
    local all, gone = read_all(), nil
    local list = all.servers[server] or {}
    for i = #list, 1, -1 do
        if wanted(list[i]) then
            gone = table.remove(list, i)
            if seen[server] then seen[server][key_of(gone)] = nil end
        end
    end
    if gone then save(all) end
    return gone
end

local function set(name, value)
    local all = read_all()
    all[name] = value
    save(all)
end

-- Its own switch, for lib/parts.lua. This is asked all the time, so it doesn't read the file for it.
function watch.on()
    if is_off == nil then read_all() end
    return not is_off
end
-- Call this while it is off: now and then it looks whether you switched it on in another game window.
function watch.again(now)
    if now - checked < 30 and now >= checked then return end
    checked = now
    read_all()
end
function watch.switch(on) set('off', not on or nil) end

------------------------------------------------------------------ looking

local function commas(n)
    local s, more = ('%d'):format(n), 1
    while more > 0 do s, more = s:gsub('^(%d+)(%d%d%d)', '%1,%2') end
    return s
end
local function ago(time)
    local m = math.max(0, math.floor((os.time() - time) / 60))
    return m < 1 and 'just now' or m < 60 and m .. ' min ago' or m < 1440 and math.floor(m / 60) .. ' h ago' or math.floor(m / 1440) .. ' days ago'
end

-- The bazaars on a page, on your server and not your own, the cheapest first: {who, price of one, count, zone, seen}. No zone or time if the site doesn't know.
local function offers(rows, server)
    local list, me = {}, windower.ffxi.get_player()
    for _, r in ipairs(rows or {}) do
        r = type(r) == 'table' and r or {}
        local where, who = tostring(r[1]):match('^(%a+)%.<a [^>]*>(%a+)<')
        local price, count, zone, time = tonumber(r[2]), tonumber(r[3]), r[4], tonumber(r[5])
        if where == server and price and not (me and who == me.name) then
            list[#list + 1] = {who = who, price = price, count = count or 1, zone = type(zone) == 'string' and zone ~= 'unknown' and zone ~= '' and zone or nil, seen = time and time > 0 and time or nil}
        end
    end
    table.sort(list, function(a, b)
        if a.price ~= b.price then return a.price < b.price end
        return a.who < b.who
    end)
    return list
end

-- What a page says about x, next to what was there at the last look. Says what is new in chat.
local function note_page(server, x, page, now, say)
    local item, all = res.items[x.id], seen[server]
    local old, last = all[key_of(x)], page.sales and page.sales[#page.sales]
    local new = {at = now, read = os.time(), stock = page.stock, offers = offers(page.bazaar, server), told = {}}
    if last then new.last = {time = last[1], price = last[2]} end
    all[key_of(x)] = new
    local before = old and old.read and old -- a look that worked
    local name = item.en .. (x.full and ' (stack)' or '')
    local function tell(text) say(('Watch list: %s: %s'):format(name, text)) end

    for _, sale in ipairs(x.most and page.sales or {}) do -- the newest is the last one
        if sale[2] <= x.most and os.time() - sale[1] < DAY then new.cheap = {time = sale[1], price = sale[2]} end
    end
    if new.cheap and not (before and before.cheap) then
        tell(('sold for %s on the auction house %s. %s for sale'):format(commas(new.cheap.price), ago(new.cheap.time), new.stock or 'Maybe some'))
    elseif before and before.stock == 0 and (new.stock or 0) > 0 then
        tell(('%d on the auction house again%s'):format(new.stock, last and '. The last one sold for ' .. commas(last[2]) or ''))
    end

    local size, lines = x.full and item.stack or 1, 0
    for _, o in ipairs(new.offers) do
        local fresh = o.seen and os.time() - o.seen < DAY
        if fresh and (not x.most or o.price * size <= x.most) then
            local id = o.who .. ' ' .. o.price
            local again = new.told[id] or before and before.told[id]
            new.told[id] = true
            if not again and (x.most or before) then
                lines = lines + 1
                if lines <= LINES then
                    tell(('%s has %d for %s each%s, seen %s'):format(o.who, o.count, commas(o.price), o.zone and ' in ' .. o.zone or '', ago(o.seen)))
                end
            end
        end
    end
    if lines > LINES then tell(('and %d more bazaars. They are on the Watch list page'):format(lines - LINES)) end
end

-- A mistake in here must never stop AutoPilot itself.
local function safely(now, say, fn, ...)
    local ok, why = pcall(fn, ...)
    if ok then return end
    rest_till = now + TROUBLE
    say('Watch list: something went wrong, so it waits 5 minutes: ' .. tostring(why))
end

local function look(now, say)
    if waiting then
        if now - waiting.at < PATIENCE then return end
        waiting = nil
    end
    local tool, server = shop()
    if not tool or tool.prices_resting() then return end
    local all = read_all()
    if all.off then return end
    seen[server] = seen[server] or {}
    local mine, wait, next_one, oldest = seen[server], minutes(all) * 60, nil, nil
    for _, x in ipairs(all.servers[server] or {}) do
        local at = mine[key_of(x)] and mine[key_of(x)].at or -math.huge
        if now - at >= wait and res.items[x.id] and (not oldest or at < oldest) then next_one, oldest = x, at end
    end
    if not next_one then return end
    local asked = {key = key_of(next_one), at = now}
    waiting = asked
    tool.read_page(next_one.id, next_one.full or false, function(page)
        if waiting ~= asked then return end -- too late
        waiting = nil
        if not windower.ffxi.get_player() or tool.prices_resting() then return end -- it looks again later
        safely(now, say, function()
            for _, x in ipairs(read_all().servers[server] or {}) do -- still on the list, with the price it has now
                if key_of(x) == asked.key then
                    if page then return note_page(server, x, page, asked.at, say) end
                    local old = mine[asked.key] or {offers = {}, told = {}}
                    old.at, old.failed = asked.at, true
                    mine[asked.key] = old
                end
            end
        end)
    end)
end

-- Call this often. say(text) writes in chat.
function watch.step(now, say)
    if now - checked < 2 and now >= checked or now < rest_till then return end
    checked = now
    safely(now, say, look, now, say)
end

local function look_now(server) for _, x in pairs(seen[server] or {}) do x.at = -math.huge end end

------------------------------------------------------------------ the page and the commands

function watch.state()
    local tool, server = shop()
    if not tool then return {problem = server} end
    local all, items = read_all(), json.list({})
    for _, x in ipairs(all.servers[server] or {}) do
        local item, s = res.items[x.id], (seen[server] or {})[key_of(x)] or {}
        if item then
            local size, list = x.full and item.stack or 1, json.list({})
            for i, o in ipairs(s.offers or {}) do
                list[i] = {who = o.who, price = o.price, count = o.count, zone = o.zone, seen = o.seen, good = x.most ~= nil and o.price * size <= x.most}
            end
            items[#items + 1] = {key = key_of(x), id = x.id, name = item.en, full = x.full == true, stack = item.stack or 1, most = x.most, auction = on_auction(item),
                read = s.read, failed = s.failed, stock = s.stock, last = s.last, cheap = s.cheap, offers = list}
        end
    end
    return {server = server, on = not all.off, every = minutes(all), choices = json.list(watch.EVERY), most = watch.MOST, resting = tool.prices_resting(), items = items}
end

-- body: nothing to only look, 'on', 'off', 'now', 'every<tab>minutes', 'remove<tab>key' or 'add<tab>name<tab>stack or nothing<tab>price or nothing'.
-- Returns what the page shows, or nil and why it didn't work.
function watch.page(body)
    local tool, server = shop()
    if not tool then return watch.state() end
    local what, rest = body:match('^(%a*)\t?(.*)$')
    if what == 'on' or what == 'off' then watch.switch(what == 'on')
    elseif what == 'now' then look_now(server)
    elseif what == 'every' then
        local n
        for _, m in ipairs(watch.EVERY) do if m == tonumber(rest) then n = m end end
        if not n then return nil, 'Pick one of the times' end
        set('every', n)
    elseif what == 'remove' then remove(server, function(x) return key_of(x) == rest end)
    elseif what == 'add' then
        local name, full, most = rest:match('^([^\t]*)\t?([^\t]*)\t?(%d*)$')
        if not name then return nil, 'That is not a price' end
        most = tonumber(most)
        local item, why, choices = add(server, name, full == 'stack', most and most > 0 and most or nil)
        if choices then return {choose = json.list(choices)} end
        if not item then return nil, why end
    end
    return watch.state()
end

-- 350000, 350,000, 350k or 1.5m
local function gil(text)
    local n, unit = text:lower():gsub(',', ''):match('^(%d+%.?%d*)([km]?)$')
    n = tonumber(n)
    return n and math.floor(n * (unit == 'k' and 1e3 or unit == 'm' and 1e6 or 1) + 0.5) or nil
end

local HOW = 'Use //ap watch, watch add <item> <price>, watch add stack <item> <price>, watch remove <item>, watch now, on or off'
-- //ap watch. args: the words after //ap.
function watch.command(args, say)
    local tool, server = shop()
    if not tool then return say(server) end
    local what, words = args[2] and args[2]:lower(), {}
    for i = 3, #args do words[#words + 1] = args[i] end
    if not what then
        local s = watch.state()
        if #s.items == 0 then return say('Your watch list is empty. Like this: //ap watch add shard of mercy 350k') end
        say(('Watch list %s, every %d minutes:'):format(s.on and 'ON' or 'OFF', s.every))
        for _, x in ipairs(s.items) do
            local best = x.offers[1]
            say(('  %s%s%s%s%s'):format(x.name, x.full and ' (stack)' or '', x.most and ', up to ' .. commas(x.most) or '', x.stock and (', %d on the auction house'):format(x.stock) or '',
                best and (', in a bazaar from %s'):format(commas(best.price)) or ''))
        end
    elseif what == 'on' or what == 'off' then
        watch.page(what)
        say('Watch list ' .. what:upper())
    elseif what == 'now' then
        if read_all().off then return say('The watch list is off. Type //ap watch on first') end
        if tool.prices_resting() then return say("FFXIAH doesn't answer. It tries again in a few minutes") end
        watch.page('now')
        say('Looking now. You get a line in chat for what is new')
    elseif (what == 'add' or what == 'remove') and #words > 0 then
        local full = words[1]:lower() == 'stack' and #words > 1
        if full then table.remove(words, 1) end
        local text = table.concat(words, ' ')
        local most
        if what == 'add' and #words > 1 and not index()[text:lower()] then
            most = gil(words[#words])
            if most then text = table.concat(words, ' ', 1, #words - 1) end
            if most == 0 then most = nil end -- any price
        end
        if what == 'remove' then
            local id = find(text)
            local gone = remove(server, function(x) return x.id == id and (not full or x.full) end)
            return say(gone and res.items[id].en .. ' is off your watch list' or ('"%s" is not on your watch list'):format(text))
        end
        local item, why = add(server, text, full, most)
        if not item then return say(why) end
        say(('Watching %s%s%s'):format(item.en, full and ' (stack)' or '', most and ' for up to ' .. commas(most) .. ' gil' or ''))
    else say(HOW) end
end

return watch
