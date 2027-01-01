-- The last things you did, for the main box: weaponskills, abilities, spells and items, by AutoPilot or by hand. The oldest is first.
-- It hears what the game says happened, so what never went off is not in it. Ordinary swings and shots are left out.
-- It never calls the game: setup() gives what it needs, and lib/landed.lua tells it what happens.
local history = {LEAST = 3, MOST = 15, WIDE = 44} -- how many lines you can choose, and how many letters fit on one

local LISTS = {[3] = 'weapon_skills', [4] = 'spells', [5] = 'items', [6] = 'job_abilities', [14] = 'job_abilities', [15] = 'job_abilities'}
local NAME = 15 -- letters of who it was on

-- given: res = the game's lists, who(id) = {name}, is_ability(a) = a Jump and the like, outcome(target) = the damage and so on: see lib/diary.lua
local given
local owner, rows = nil, {} -- rows: {time, name, result, bad, times}, the newest last
function history.setup(g) given = g end
function history.clear() owner, rows = nil, {} end

local function commas(n)
    local text = tostring(math.floor(n)):reverse():gsub('(%d%d%d)', '%1,'):reverse()
    return (text:gsub('^,', ''))
end

-- What the game's message says went wrong for one target. false: it never went off.
local function wrong(hit)
    local message = given.res.action_messages[hit and hit.message]
    local text = message and message.en or ''
    if text:find('paraly[sz]ed') or text:find('interrupted') or text:find('[Uu]nable') then return false end
    return text:find('resists') and 'resisted' or text:find('[Nn]o effect') and 'no effect' or text:find('misses') and 'missed' or text:find(' fails? ') and 'failed' or nil
end

-- What came of it, in a word or two, and whether it did nothing. The first is nil if it never went off.
local function result(a, me, what, list)
    local hit = a.targets[1].actions and a.targets[1].actions[1]
    if list == 'job_abilities' and what.type == 'CorsairRoll' and hit then
        local total = hit.param or 0
        return total > 11 and 'bust' or total > 0 and tostring(total) or '', total > 11
    end
    local damage, healed, hurt, missed, reached, first, why = 0, 0, false, false, 0, nil, nil
    for _, t in ipairs(a.targets) do
        local o, bad = given.outcome(t), wrong(t.actions and t.actions[1])
        if bad == false then return end
        damage, healed, hurt, missed = damage + o.damage, healed + o.healed, hurt or o.hits > 0, missed or o.misses > 0
        if o.hits > 0 or o.healed > 0 or not bad and o.misses == 0 then reached, first = reached + 1, first or t.id
        else why = why or bad end
    end
    if reached == 0 then return why or missed and 'missed' or 'no effect', true end
    local many = reached > 1 and 'on ' .. reached
    if hurt then return commas(damage) .. (many and ' ' .. many or '') end
    local on = many or first ~= me and (given.who(first) or {}).name or ''
    return (on:sub(1, NAME) .. (healed > 0 and ' ' .. commas(healed) .. ' HP' or '')):gsub('^ ', '') .. ''
end

-- Somebody did something. me = your id, at = the time of day, from os.time(), now = the clock.
function history.seen(a, me, at, now)
    local list = a.actor_id == me and LISTS[a.category]
    if not list or not a.targets[1] then return end
    if list == 'weapon_skills' and given.is_ability(a) then list = 'job_abilities' end
    local what = given.res[list][a.param]
    if not what then return end
    local said, bad = result(a, me, what, list)
    if not said then return end
    if owner ~= me then owner, rows = me, {} end -- another character has its own
    local last, time = rows[#rows], os.date('%H:%M:%S', at)
    if bad and last and last.bad and last.name == what.en and last.result == said then -- the same try again: one line for all of them
        last.time, last.times, last.at = time, last.times + 1, now
        return
    end
    rows[#rows + 1] = {time = time, name = what.en, result = said, bad = bad or false, times = 1, at = now}
    if #rows > history.MOST then table.remove(rows, 1) end
end

-- The newest so many, the newest of them first, for the fight window: {at, name, result, bad}
function history.recent(count)
    local out = {}
    for i = #rows, math.max(1, #rows - count + 1), -1 do out[#out + 1] = rows[i] end
    return out
end

-- The newest so many, the oldest of them first: {time, name, result, bad}, short enough for the box.
function history.lines(count)
    local out = {}
    for i = math.max(1, #rows - count + 1), #rows do
        local r = rows[i]
        local said = r.result .. (r.times > 1 and ' x' .. r.times or '')
        local room = history.WIDE - #r.time - 1 - (said ~= '' and #said + 2 or 0)
        out[#out + 1] = {time = r.time, name = #r.name > room and r.name:sub(1, room - 2) .. '..' or r.name, result = said, bad = r.bad}
    end
    return out
end

return history
