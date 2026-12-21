-- Fish Ranking, the contest of Chenon in Selbina. Which fish it is isn't known ahead of time, but the game gets it with the
-- answer when you talk to Chenon, so this remembers it. One contest for each server, in data/fish_contest.json.
local json = require('lib/json')
local contest = {SELBINA = 248}
local ACCEPTING, PRESENTING = 2, 4
local HOW = {[0] = 'size', 'weight', 'size and weight together'}

local asked -- what Chenon said first, until the time left comes too

local function path() return windower.addon_path .. 'data/fish_contest.json' end
local function server() return tostring(windower.ffxi.get_info().server) end

local function all()
    if not contest.known then
        local f = io.open(path(), 'rb')
        contest.known = f and json.decode(f:read('*a')) or {}
        if f then f:close() end
    end
    return contest.known
end

local function write()
    local f = io.open(path(), 'wb')
    if not f then return end
    f:write(json.encode(all()))
    f:close()
end

local function save(c)
    all()[server()] = c
    write()
end

-- The eight numbers that come with what an NPC says.
local function numbers(data, at)
    local n = {}
    for i = 0, 7 do
        local a, b, c, d = data:byte(at + i * 4, at + i * 4 + 3)
        if not d then return end
        n[i] = a + b * 256 + c * 65536 + d * 16777216
    end
    return n
end

local function read(n, items)
    if n and (n[0] == ACCEPTING or n[0] == PRESENTING) and items[n[1]] and HOW[n[2]] and n[3] <= 1 then
        return {status = n[0], id = n[1], name = items[n[1]].en, by = n[2], smallest = n[3] == 1}
    end
end

-- Like "Moat Carp, the greatest weight wins".
function contest.line(c)
    c = c or all()[server()]
    if not c then return "Talk to Chenon in Selbina (H-9) first. Then I know this contest's fish" end
    local text = ('Fish Ranking: %s, the %s %s wins'):format(c.name, c.smallest and 'smallest' or 'greatest', HOW[c.by])
    if not c.ends then return text end
    if c.ends < os.time() then return text .. '. That part ended ' .. os.date('%b %d', c.ends) .. ', so ask Chenon again' end
    return ('%s. %s until %s'):format(text, c.status == ACCEPTING and 'Fish are taken' or 'Results are up', os.date('%b %d %H:%M', c.ends))
end

-- Whether a new fish must be up by now. It comes 14 days and 35 minutes after the last entry, or 65 minutes after the results.
local function over(c)
    if not c.ends then return os.time() > c.read + 14 * 86400 end
    return os.time() > c.ends + (c.status == ACCEPTING and 1211700 or 3900)
end

function contest.quiet(on)
    all().quiet = on
    write()
end

-- Returns a line for chat when it is time to ask Chenon: each time you come to Selbina, and once anywhere else if you asked before.
local looked, here, told = 0, false, {}
function contest.remind(now)
    if now - looked < 5 then return end
    looked = now
    local there = windower.ffxi.get_info().zone == contest.SELBINA
    if not there then here = false end
    local known = all()
    local c = known[server()]
    if known.quiet or c and not over(c) then return end
    if there and not here then
        here = true
        return 'Talk to Chenon here (H-9) to see which fish the Fish Ranking contest takes now. //ap fish contest off stops these reminders'
    end
    local key = c and server() .. ':' .. c.read
    if key and not there and not told[key] then
        told[key] = true
        return 'A new Fish Ranking contest should be on. Talk to Chenon in Selbina (H-9) to see the fish. //ap fish contest off stops these reminders'
    end
end

-- Returns a line for chat when it learned something.
function contest.incoming(id, data, items)
    if id == 0x034 then -- an NPC starts talking
        asked = nil
        local who = windower.ffxi.get_mob_by_id(data:byte(5) + data:byte(6) * 256 + data:byte(7) * 65536 + data:byte(8) * 16777216)
        if windower.ffxi.get_info().zone ~= contest.SELBINA or not who or who.name ~= 'Chenon' then return end
        local c = read(numbers(data, 9), items)
        if not c then return end
        local old = all()[server()]
        c.read = os.time()
        if old and old.id == c.id and old.status == c.status and old.ends and old.ends > c.read then c.ends = old.ends end
        save(c)
        asked = c
    elseif id == 0x05C and asked then -- more of it: the days, hours and minutes left are the last three
        local n = numbers(data, 5)
        local c = read(n, items)
        if not c or c.id ~= asked.id or n[5] > 28 or n[6] > 23 or n[7] > 59 or n[5] + n[6] + n[7] == 0 then return end
        c.read = os.time()
        c.ends = c.read + n[5] * 86400 + n[6] * 3600 + n[7] * 60
        asked = nil
        save(c)
        return contest.line(c)
    elseif id == 0x00B then asked = nil end
end

-- Your fish of that kind: size and weight are in the first four bytes of what a fish carries. Fish that were entered before are marked.
local function yours(c, bags)
    local out = json.list({})
    for _, bag in pairs(bags) do
        for _, item in ipairs(windower.ffxi.get_items(bag.id) or {}) do
            local x = type(item) == 'table' and item.id == c.id and item.extdata
            if x and #x >= 5 then
                local size, weight = x:byte(1) + x:byte(2) * 256, x:byte(3) + x:byte(4) * 256
                if size > 0 and weight > 0 then out[#out + 1] = {bag = bag.en, size = size, weight = weight, used = x:byte(5) % 2 == 1} end
            end
        end
    end
    return out
end

-- What the page shows.
function contest.state(bags)
    local c = all()[server()]
    if not c then return {} end
    return {contest = c, fish = yours(c, bags)}
end

return contest
