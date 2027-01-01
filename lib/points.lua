-- Counts the experience, limit, capacity and exemplar points you get, and how many that is an hour, for the box of displays/points.
-- The idea is from the addon PointWatch by Byrth. It is only told what the game said, and never talks to the game itself.
local points = {}

local WINDOW = 600  -- seconds the speed is taken over. After that long without any, it starts again
local SOON = 60     -- seconds before there is a speed: a single enemy would make it far too high
points.ORDER = {{'experience points', 'Exp'}, {'limit points', 'Limit'}, {'capacity points', 'Capacity'}, {'exemplar points', 'Exemplar'}}

-- What the game tells you got after a fight, and which of its two numbers it is. In a chain the other one is how long the chain is.
points.MESSAGES = {[8] = {'experience points', 1}, [105] = {'experience points', 2}, [253] = {'experience points', 1}, [371] = {'limit points', 1},
    [372] = {'limit points', 1}, [718] = {'capacity points', 1}, [735] = {'capacity points', 2}, [809] = {'exemplar points', 1}, [810] = {'exemplar points', 1},
    [692] = {'sparks', 1}, [694] = {'sparks', 1}, [707] = {'sparks', 1}, [741] = {'Unity accolades', 1}}
local COUNTED = {}
for _, o in ipairs(points.ORDER) do COUNTED[o[1]] = true end

local function number(data, at, size)
    local n = 0
    for i = at + size - 1, at, -1 do n = n * 256 + (data:byte(i) or 0) end
    return n
end

-- What a message of the game gave you, like 'limit points', 5000. Nothing if it is about something or somebody else.
-- 0x02D is the usual one. In Abyssea they come in 0x029, which has its numbers in another place.
function points.got(id, data, me)
    if id ~= 0x02D and id ~= 0x029 or number(data, 5, 4) ~= me then return end
    local p = points.MESSAGES[number(data, 25, 2) % 32768]
    if p then return p[1], number(data, (id == 0x02D and 17 or 13) + (p[2] - 1) * 4, 4) end
end

function points.new() return {kinds = {}, know = {}} end

-- n more points of a kind, like 'limit points'.
function points.add(state, kind, n, now)
    if not COUNTED[kind] or n <= 0 then return end
    local k = state.kinds[kind]
    if not k then
        k = {total = 0, first = now, start = n, gains = {}}
        state.kinds[kind] = k
    end
    if #k.gains == 0 or now - k.gains[#k.gains][1] >= WINDOW then k.since, k.gains = now, {} end
    k.gains[#k.gains + 1] = {now, n}
    k.total = k.total + n
end

-- How many an hour over the last ten minutes, or nil when it is too early to tell. The first ones only start the clock, as they took time before it.
function points.speed(state, kind, now)
    local k = state.kinds[kind]
    if not k then return end
    while k.gains[1] and now - k.gains[1][1] >= WINDOW do table.remove(k.gains, 1) end
    local time = math.min(now - k.since, WINDOW)
    if time < SOON then return end
    local sum = 0
    for _, g in ipairs(k.gains) do if g[1] > k.since then sum = sum + g[2] end end
    return sum / time * 3600
end

-- The same over all the time since the first ones, breaks too.
function points.average(state, kind, now)
    local k = state.kinds[kind]
    if k and now - k.first >= SOON then return (k.total - k.start) / (now - k.first) * 3600 end
end

-- What the game says about your level and merits: packets 0x061 and 0x063, and the message of a new merit point.
function points.learn(state, id, data, me)
    local know = state.know
    if id == 0x061 and #data >= 0x70 then
        know.level, know.exp, know.exp_need = data:byte(0x0E), number(data, 0x11, 2), number(data, 0x13, 2)
        know.master, know.ep, know.ep_need = data:byte(0x66), number(data, 0x69, 4), number(data, 0x6D, 4)
    elseif id == 0x063 and #data >= 0x0D and number(data, 5, 2) == 2 then
        know.merits, know.most_merits = data:byte(0x0B) % 128, data:byte(0x0D)
    elseif id == 0x029 and #data >= 0x1A and number(data, 5, 4) == me then
        local message = number(data, 25, 2) % 32768
        if message == 50 or message == 368 then know.merits = number(data, 13, 4) end
    end
end

------------------------------------------------------------------ in words

local function commas(n)
    local text, k = tostring(math.floor(n)), nil
    repeat text, k = text:gsub('^(-?%d+)(%d%d%d)', '%1,%2') until k == 0
    return text
end

-- 950, 45.2k or 1.25m
function points.short(n)
    if n < 1000 then return ('%d'):format(n) end
    if n < 999950 then return ('%.1fk'):format(n / 1000) end
    return ('%.2fm'):format(n / 1000000)
end

local function clock(seconds)
    local minutes = math.max(1, math.ceil(seconds / 60))
    return minutes < 60 and minutes .. 'm' or ('%dh %02dm'):format(math.floor(minutes / 60), minutes % 60)
end

-- How far it is to the next level, in time while you are getting any.
local function to_go(what, left, speed)
    if speed and speed > 0 then return what .. ' in ' .. clock(left / speed * 3600) end
    return commas(left) .. ' to ' .. what
end

local NEXT = {
    ['experience points'] = function(k, speed)
        if k.level and k.level < 99 and k.exp_need > k.exp then return to_go('level ' .. k.level + 1, k.exp_need - k.exp, speed) end
    end,
    ['limit points'] = function(k)
        return k.merits and k.merits .. (k.most_merits and '/' .. k.most_merits or '') .. ' merits'
    end,
    ['capacity points'] = function(k) return k.job_points and k.job_points .. ' job points' end,
    ['exemplar points'] = function(k, speed)
        if k.master and k.master < 50 and k.ep_need > k.ep then return to_go('ML ' .. k.master + 1, k.ep_need - k.ep, speed) end
    end,
}

-- The text of the box, with a line for each kind you got, or nil before the first one. state.know.job_points: how many you have on this job.
function points.box(state, now)
    local lines = {}
    for _, o in ipairs(points.ORDER) do
        local k = state.kinds[o[1]]
        if k then
            local speed = points.speed(state, o[1], now)
            lines[#lines + 1] = ('%-8s%9s%13s  %s'):format(o[2], speed and points.short(speed) or '...', commas(k.total), NEXT[o[1]](state.know, speed) or ''):gsub('%s+$', '')
        end
    end
    if #lines == 0 then return end
    return ('%-8s%9s%13s\n'):format('Points', 'an hour', 'total') .. table.concat(lines, '\n')
end

-- For the first line of the fight window: {{'Merits 12/30', ''}, {'Limit 61.4k/hr', ''}, {'Exemplar 88.2k/hr', 'ML 24 in 2h 10m'}}, the kinds you are
-- getting now, in the order you go through them: your merits, then exp or limit, capacity and exemplar points.
-- displays/points says where they are, in points.source. Its own box stays away for a moment after each time this is asked.
local AWAY, asked = 1.5, nil
function points.away(now) return asked ~= nil and now - asked < AWAY end
function points.brief(now)
    local state, out = points.source and points.source(), {}
    if not state then return out end
    asked = now
    for _, o in ipairs(points.ORDER) do
        local kind, name = o[1], o[2]
        local speed = points.speed(state, kind, now)
        if state.kinds[kind] and speed ~= 0 then
            local next = NEXT[kind](state.know, speed) or ''
            if kind == 'limit points' and next ~= '' then table.insert(out, 1, {'Merits ' .. next:gsub(' merits$', ''), ''}) next = '' end
            out[#out + 1] = {name .. ' ' .. (speed and points.short(speed) or '...') .. '/hr', next}
        end
    end
    return out
end

-- The same for chat, with the average since the first ones.
function points.list(state, now)
    local lines = {}
    for _, o in ipairs(points.ORDER) do
        local k = state.kinds[o[1]]
        if k then
            local speed, average = points.speed(state, o[1], now), points.average(state, o[1], now)
            lines[#lines + 1] = ('%s %s in %s'):format(commas(k.total), o[1], clock(now - k.first))
                .. (average and (', %s an hour. In the last 10 minutes: %s an hour'):format(points.short(average), points.short(speed or 0)) or '')
        end
    end
    return lines
end

return points
