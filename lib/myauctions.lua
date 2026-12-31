-- Your own auctions: what you have up, and what sold or came back. The game only says so at an auction counter, when it shows your
-- sales, so that is when this finds out. Each character has its own, in data/NAME_auctions.json. It never puts up or takes back anything.
local json = require('lib/json')
local files = require('lib/files')
local res = require('resources')
local auctions = {KEEP = 50} -- how many that are over it remembers

local SLOTS = 7
local BLINK = 60          -- seconds a slot may look empty while the game is still sending your sales
local OLD = 90 * 86400    -- an auction can't be older than this, so another time in it is no time
local ON, SOLD, BACK = 0x03, 0x0A, 0x0B -- what the game calls them. It has others for while it is still asking

local mine, owner         -- what is known about the auctions of this character, and who that is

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
    owner, mine = name, {slots = {}, over = {}, checked = tonumber(saved.checked)}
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
    files.write(path(owner), json.encode({checked = mine.checked, slots = slots, over = over}))
end

-- "12 Buffalo Leather"
local function named(x) return commas(x.count) .. ' ' .. res.items[x.id].en end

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
        new.at, new.state = old.at, old.state
    else
        local time = number(data, 0x38, 4)
        new.at = status == ON and time > now - OLD and time <= now and time or now
    end
    all.slots[slot] = new
    local over = status == SOLD and 'sold' or status == BACK and 'back' or nil
    if over and not new.state then
        new.state = over
        table.insert(all.over, 1, {id = id, count = count, price = new.price, at = new.at, found = now, how = over})
        all.over[auctions.KEEP + 1] = nil
        local text = over == 'sold' and ('Sold on the auction house: %s, up for %s gil'):format(named(new), commas(new.price))
            or ('Not sold on the auction house: %s, up for %s gil'):format(named(new), commas(new.price))
        tell(text)
        note(text)
    end
    if not same or old.empty or new.state ~= old.state or now - (all.checked or 0) >= BLINK then
        all.checked = now
        save()
    end
end

-- What you have up now, in the order of the slots.
local function up(all)
    local list = {}
    for i = 0, SLOTS - 1 do
        local x = all.slots[i]
        if x and not x.empty and not x.state then list[#list + 1] = x end
    end
    return list
end

-- For the My auctions page. name: your character.
function auctions.state(name)
    local all = load(name)
    local list, over = json.list({}), json.list({})
    local function row(x, more)
        more.id, more.name, more.count, more.price, more.at = x.id, res.items[x.id].en, x.count, x.price, x.at
        more.full = x.count > 1
        return more
    end
    for i, x in ipairs(up(all)) do list[i] = row(x, {}) end
    for i, x in ipairs(all.over) do over[i] = row(x, {how = x.how, found = x.found}) end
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
