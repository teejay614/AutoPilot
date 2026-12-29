-- Your fishing choices: what there is to catch, what you picked, and how much you caught today. lib/fisher.lua does the fishing.
local json = require('lib/json')
local fishing = {MAX = 60, ANY = 'Any Fish', log = require('lib/fishlog'), contest = require('lib/contest')}

------------------------------------------------------------------ what there is to catch

local function title(name) return (name:gsub("(%a)([%w']*)", function(a, b) return a:upper() .. b end):gsub(' Of ', ' of ')) end

-- From lib/fishdata.lua, which knows most things by two names. Keeps one, spelled like the game does.
function fishing.catalog(raw, items)
    local c = {fish = {}, other = {}, bait = {}, ids = {}, by_id = {}, kind = {[fishing.ANY] = 'fish'}, names = {[fishing.ANY:lower()] = fishing.ANY}}
    local function add(to, names, kind)
        local best = {}
        for name, id in pairs(type(names) == 'table' and names or {}) do
            local game = items[id] and items[id].en
            local old = best[id]
            if game and names[game:lower()] == id then best[id] = game:lower()
            elseif not old or #name < #old or #name == #old and name < old then best[id] = name end
        end
        for id, name in pairs(best) do
            local shown = items[id] and items[id].en and items[id].en:lower() == name and items[id].en or title(name)
            if not c.kind[shown] then
                to[#to + 1] = shown
                c.kind[shown], c.by_id[id], c.ids[shown] = kind, shown, id
            end
        end
        for name, id in pairs(type(names) == 'table' and names or {}) do c.names[name] = c.by_id[id] end -- every name it goes by
        table.sort(to)
    end
    add(c.fish, raw.fish_by_name, 'fish')
    add(c.other, raw.item_by_name, 'fish')
    add(c.bait, raw.bait_by_name, 'bait')
    table.insert(c.fish, 1, fishing.ANY)
    return c
end

-- What you typed, or the start of it, by any of its names. kind is 'fish' or 'bait'.
function fishing.find(c, kind, text)
    text = text:lower()
    local best
    for name, shown in pairs(c.names) do
        if c.kind[shown] == kind and text ~= '' and name:sub(1, #text) == text then
            if name == text then return shown end
            if not best or #name < #best or #name == #best and name < best then best = name end
        end
    end
    return best and c.names[best]
end

-- Your choices, with anything unknown left out.
function fishing.clean(raw, c)
    raw = type(raw) == 'table' and raw or {}
    local function list(names, kind)
        local out, seen = json.list({}), {}
        for _, n in ipairs(type(names) == 'table' and names or {}) do
            if type(n) == 'string' and c.kind[n] == kind and not seen[n] and #out < fishing.MAX then
                seen[n] = true
                out[#out + 1] = n
            end
        end
        return out
    end
    local limit = type(raw.limit) == 'number' and raw.limit == raw.limit and raw.limit or 0
    return {fish = list(raw.fish, 'fish'), bait = list(raw.bait, 'bait'), limit = math.max(0, math.min(200, math.floor(limit)))}
end

-- The first time: start with what you had picked in the separate fisher addon. Returns your choices and today's catch.
function fishing.from_fisher(xml, c)
    local function names(key)
        local out = {}
        for id in (xml:match('<' .. key .. '>([%d,]*)</' .. key .. '>') or ''):gmatch('%d+') do out[#out + 1] = c.by_id[tonumber(id)] end
        return out
    end
    local fish = names('catch_ids')
    return fishing.clean({fish = #fish > fishing.MAX and {fishing.ANY} or fish, bait = names('bait_ids')}, c),
        fishing.tally({day = xml:match('<fatigue_start>([%d-]+)<'), caught = tonumber(xml:match('<fatigue_count>(%d+)<'))})
end

-- What lib/fisher.lua needs to know about your choices.
function fishing.picks(choices, c)
    local p = {fish = {}, bait = {}, limit = choices.limit, names = c.by_id}
    for _, n in ipairs(choices.fish) do
        if n ~= fishing.ANY then p.fish[c.ids[n]] = true
        else for _, f in ipairs(c.fish) do if c.ids[f] then p.fish[c.ids[f]] = true end end end
    end
    for _, n in ipairs(choices.bait) do p.bait[c.ids[n]] = true end
    return p
end

-- Fishing fatigue, as the fisher addon wrote it: the game lets you catch 200 a day.
function fishing.fatigue_line(t)
    local now = os.date('!*t', os.time() + 9 * 60 * 60)
    local left = 24 * 60 - (now.hour * 60 + now.min)
    return ('Fishing fatigue %d/200, resets in %dh%dm'):format(fishing.tally(t).caught, math.floor(left / 60), left % 60)
end

-- How many you caught today. The game starts a new day at midnight in Japan. t = {day, caught}, as it was saved.
function fishing.tally(t)
    local day = os.date('!%Y-%m-%d', os.time() + 9 * 60 * 60)
    if type(t) ~= 'table' or t.day ~= day or type(t.caught) ~= 'number' then return {day = day, caught = 0} end
    return {day = day, caught = t.caught}
end

-- Adds a line to the log of whoever is fishing. e comes from lib/fisher.lua, with the bait's number.
function fishing.keep(e, c, res)
    if not fishing.log.owner or not require('lib/parts').uses('fishlog') then return end
    local zone = res.zones[windower.ffxi.get_info().zone]
    e.zone, e.bait = zone and zone.en, c.by_id[e.bait]
    fishing.log.add(fishing.log.owner, e)
end

------------------------------------------------------------------ skill-ups, since you logged in

local SKILL, ROSE, REACHED = 48, 38, 53 -- fishing, and the game's messages "skill rises 0.1 points" and "skill reaches level 20"

local up, level, started -- tenths, like the game counts, what it said you reached, and your skill before the first skill-up

-- fishing.ups = {{amount = in tenths, time, what = the last bite}}
function fishing.new_session() fishing.ups, up, level, started = {}, 0, 0, nil end
fishing.new_session()

-- One battle message about you: skill and amount are its two numbers. Returns the skill-up, if it was one.
function fishing.skill_up(message, skill, amount, what)
    if skill ~= SKILL then return end
    if message == REACHED then level = amount
    elseif message == ROSE then
        local one = {amount = amount, time = os.date('%H:%M:%S'), what = what or ''}
        up = up + amount
        fishing.ups[#fishing.ups + 1] = one
        return one
    end
end

-- Like "Skill now 45, started at 44 (+0.7)". The game only tells whole levels. Windower can be a moment behind the game's message, so the higher level counts.
function fishing.skill_line(player)
    local now, n = math.max(level, player and player.skills and player.skills.fishing or 0), #fishing.ups
    if n == 0 and now > 0 then started = now end
    local text = now > 0 and 'Skill now ' .. now or 'Skill'
    if n == 0 then return text .. (now > 0 and ', ' or ': ') .. 'no skill-ups yet' end
    return ('%s%s (+%.1f)'):format(text, started and ', started at ' .. started or '', up / 10)
end

return fishing
