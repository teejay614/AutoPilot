-- Your own auctions: what you have up, and what sold or came back. The game only says so at an auction counter, when it shows your
-- sales. In between this reads the pages of those items on FFXIAH, through Shop prices (displays/shopprices), and looks for a sale of yours.
-- Each character has its own, in data/NAME_auctions.json. It never puts up or takes back anything.
local json = require('lib/json')
local files = require('lib/files')
local res = require('resources')
local auctions = {KEEP = 50} -- how many that are over it remembers

local SLOTS = 7
local BLINK = 60          -- seconds a slot may look empty while the game is still sending your sales
local OLD = 90 * 86400    -- an auction can't be older than this, so another time in it is no time
local EVERY = 1800        -- seconds between two looks at the page of one item
local PATIENCE = 60       -- seconds to wait for a page
local ON, SOLD, BACK = 0x03, 0x0A, 0x0B -- what the game calls them. It has others for while it is still asking

local mine, owner         -- what is known about the auctions of this character, and who that is
local looks = {}          -- [page] = when it asked for that one
local maybe = {}          -- [page] = a sale that could be yours, if FFXIAH doesn't say who sold it: {time, price}
local waiting             -- {key, at}: the page it asked for
local stepped, rest_till = 0, 0

local function path(name) return windower.addon_path .. 'data/' .. name .. '_auctions.json' end
local function number(data, at, size) -- at counts from 0, as Windower's own list of packets does
    local n = 0
    for i = at + size, at + 1, -1 do n = n * 256 + (data:byte(i) or 0) end
    return n
end
local function commas(n)
    local s, more = ('%d'):format(n), 1
    while more > 0 do s, more = s:gsub('^(%d+)(%d%d%d)', '%1,%2') end
    return s
end

-- One auction from the file, or nil if it is damaged.
local function good(x)
    if type(x) ~= 'table' or not res.items[x.id] then return end
    for _, key in ipairs({'count', 'price', 'at'}) do if type(x[key]) ~= 'number' then return end end
    return x
end
local function load(name)
    if name == owner then return mine end
    local saved = files.read_json(path(name))
    owner, mine = name, {slots = {}, over = {}, loose = {}, checked = tonumber(saved.checked)}
    looks, maybe, waiting = {}, {}, nil
    for _, x in ipairs(type(saved.loose) == 'table' and saved.loose or {}) do if good(x) then table.insert(mine.loose, x) end end
    for _, x in ipairs(type(saved.slots) == 'table' and saved.slots or {}) do
        if good(x) and type(x.slot) == 'number' then mine.slots[x.slot] = x end
    end
    for _, x in ipairs(type(saved.over) == 'table' and saved.over or {}) do if good(x) and type(x.found) == 'number' then table.insert(mine.over, x) end end
    return mine
end
local function save()
    local slots, over = json.list({}), json.list({})
    for i = 0, SLOTS - 1 do slots[#slots + 1] = mine.slots[i] end
    for i, x in ipairs(mine.over) do over[i] = x end
    files.write(path(owner), json.encode({checked = mine.checked, slots = slots, over = over, loose = json.list(mine.loose)}))
end

-- "12 Buffalo Leather"
local function named(x) return commas(x.count) .. ' ' .. res.items[x.id].en end

local function alike(a, b) return a.id == b.id and a.count == b.count and a.price == b.price end
-- Whether FFXIAH told about this sale before the counter did. With two of the same up, it can't know which of them it was.
local function told_already(all, x)
    if x.site then return true end
    for _, other in pairs(all.slots) do
        if other ~= x and other.site and not other.state and alike(other, x) then other.site = nil return true end
    end
    for i, other in ipairs(all.loose) do if alike(other, x) then table.remove(all.loose, i) return true end end
    return false
end
local function remember(all, x)
    table.insert(all.over, 1, x)
    all.over[auctions.KEEP + 1] = nil
end

-- What the auction house sends. now is the time of day in seconds, tell(text) writes in chat, note(text) in the diary.
function auctions.incoming(data, name, now, tell, note)
    local kind = data:byte(5)
    if kind ~= 0x0A and kind ~= 0x0B and kind ~= 0x0D or #data < 0x30 then return end
    local slot, status, id = number(data, 0x05, 1), number(data, 0x14, 1), number(data, 0x28, 2)
    if slot >= SLOTS then return end
    local all = load(name)
    local old = all.slots[slot]
    if status == 0 then -- nothing there. It can look so for a moment, so it only goes when something else takes its place
        if old and not old.empty then old.empty = now save() end
        return
    end
    if status ~= ON and status ~= SOLD and status ~= BACK or not res.items[id] then return end
    local count = number(data, 0x2A, 1)
    if count == 0 then count = res.items[id].stack or 1 end -- 0 is a whole stack
    local new = {slot = slot, id = id, count = count, price = number(data, 0x2C, 4)}
    local same = old and old.id == id and old.count == count and old.price == new.price and not (old.empty and now - old.empty > BLINK)
    if same and old.state and status == ON then same = false end -- that one was over: you put up another
    if same then
        new.at, new.state, new.site = old.at, old.state, old.site
        if new.site and status == ON then -- still up after all, so it was another one like it
            new.site = nil
            table.insert(all.loose, 1, {id = id, count = count, price = new.price, at = new.at})
            all.loose[SLOTS + 1] = nil
        end
    else
        local time = number(data, 0x38, 4)
        new.at = status == ON and time > now - OLD and time <= now and time or now
    end
    all.slots[slot] = new
    local over = status == SOLD and 'sold' or status == BACK and 'back' or nil
    if over and not new.state then
        new.state = over
        if over == 'back' or not told_already(all, new) then
            remember(all, {id = id, count = count, price = new.price, at = new.at, found = now, how = over})
            local text = over == 'sold' and ('Sold on the auction house: %s, up for %s gil'):format(named(new), commas(new.price))
                or ('Not sold on the auction house: %s, up for %s gil'):format(named(new), commas(new.price))
            tell(text)
            note(text)
        end
    end
    if not same or old.empty or new.state ~= old.state or new.site ~= old.site or now - (all.checked or 0) >= BLINK then
        all.checked = now
        save()
    end
end

-- What you have up now, in the order of the slots.
local function up(all)
    local list = {}
    for i = 0, SLOTS - 1 do
        local x = all.slots[i]
        if x and not x.empty and not x.state and not x.site then list[#list + 1] = x end
    end
    return list
end

------------------------------------------------------------------ in between, from FFXIAH

local function ago(seconds)
    local m = math.max(0, math.floor(seconds / 60))
    return m < 1 and 'just now' or m < 60 and m .. ' min ago' or m < 1440 and math.floor(m / 60) .. ' h ago' or math.floor(m / 1440) .. ' days ago'
end
local function page_of(x) return x.id .. (x.count > 1 and ' stack' or '') end

-- Looks for your sales on a page: {time, price, who sold it}, the oldest first. time is the time of day in seconds.
local function read(all, key, sales, time, tell, note)
    local news = false
    maybe[key] = nil
    for _, sale in ipairs(sales or {}) do
        local when, paid, who = sale[1], sale[2], sale[3]
        local best, known
        for _, x in ipairs(up(all)) do -- the cheapest goes first, and of those the oldest
            if page_of(x) == key and x.at <= when and x.price <= paid
                and (not best or x.price < best.price or x.price == best.price and x.at < best.at) then best = x end
        end
        for _, x in ipairs(all.over) do if page_of(x) == key and x.sale == when and x.paid == paid then known = true end end
        if best and not known then
            if not who then maybe[key] = {time = when, price = paid}
            elseif who:lower() == owner:lower() then
                best.site, news = true, true
                remember(all, {id = best.id, count = best.count, price = best.price, at = best.at, found = time, how = 'sold', sale = when, paid = paid})
                local text = ('Sold on the auction house: %s for %s gil, %s'):format(named(best), commas(paid), ago(time - when))
                tell(text)
                note(text)
            end
        end
    end
    if news then save() end
end

local function look(name, now, tell, note)
    if waiting then
        if now - waiting.at < PATIENCE then return end
        waiting = nil
    end
    local d = require('lib/displays').find('shopprices')
    local tool = d and d.on and d.env and d.env.read_page and d.env -- it reads the pages, also when its own box is switched off
    if not tool or tool.prices_resting() or not tool.price_server() then return end
    local all, next_one = load(name), nil
    for _, x in ipairs(up(all)) do
        local at = looks[page_of(x)]
        if (not at or now - at >= EVERY) and (not next_one or (at or -math.huge) < (looks[page_of(next_one)] or -math.huge)) then next_one = x end
    end
    if not next_one then return end
    local asked = {key = page_of(next_one), at = now}
    waiting, looks[asked.key] = asked, now
    tool.read_page(next_one.id, next_one.count > 1, function(page)
        if waiting ~= asked then return end -- too late, or another character
        waiting = nil
        if page then
            local ok, why = pcall(read, all, asked.key, page.sales, os.time(), tell, note)
            if not ok then tell('My auctions: something went wrong: ' .. tostring(why)) end
        end
    end)
end

-- Call this often. name: your character. A mistake in here must never stop AutoPilot itself.
function auctions.step(now, name, tell, note)
    if now - stepped < 2 and now >= stepped or now < rest_till then return end
    stepped = now
    local ok, why = pcall(look, name, now, tell, note)
    if ok then return end
    rest_till = now + 300
    tell('My auctions: something went wrong, so it waits 5 minutes: ' .. tostring(why))
end

------------------------------------------------------------------ the page and the command

-- For the My auctions page. name: your character.
function auctions.state(name)
    local all = load(name)
    local list, over = json.list({}), json.list({})
    local function row(x, more)
        more.id, more.name, more.count, more.price, more.at = x.id, res.items[x.id].en, x.count, x.price, x.at
        more.full = x.count > 1
        return more
    end
    for i, x in ipairs(up(all)) do list[i] = row(x, {maybe = maybe[page_of(x)]}) end
    for i, x in ipairs(all.over) do over[i] = row(x, {how = x.how, found = x.sale or x.found, paid = x.paid}) end
    return {checked = all.checked, slots = SLOTS, up = list, over = over}
end

-- //ap auctions
function auctions.command(name, say)
    local all = load(name)
    local list = up(all)
    if not all.checked then return say('Open Sales Status at an auction counter once, so AutoPilot knows what you have up') end
    say(#list == 0 and 'You have nothing up on the auction house' or ('%d up on the auction house, when you last looked at a counter:'):format(#list))
    for _, x in ipairs(list) do say(('  %s for %s gil'):format(named(x), commas(x.price))) end
end

return auctions
