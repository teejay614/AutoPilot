-- The play diary: what you did, one line for each thing, for the Diary page. Kept in data/diary/NAME_DATE.tsv, a file for each day.
-- A line is: time, kind, zone, what happened, a number (damage or yalms) and what you got or lost, like "+3 Copper Ore;-120 gil".
-- Many small things make one line: a whole fight, a walk, all the arrows you shot. What people say is never in it.
local res = require('resources')
local purse = require('lib/purse')
local diary = {MOST = 3000000} -- bytes of one day the page gets, the newest

local STEP = 0.5     -- seconds between two looks at where you are
local SAVE = 10      -- seconds between two writes to the file
local STILL = 4      -- seconds you stand still before a walk is over
local WARP = 15      -- yalms in one look that nobody can walk
local SHORT = 10     -- yalms that are not worth a line yet
local LEFT = 30      -- seconds without a hit before a fight counts as left
local BODY = 10      -- seconds in which a dead enemy is not a new one
local QUIET = 1      -- seconds without news about your bags before they are counted
local SETTLE = 10    -- the same, after you log in or zone, when the game sends all of them again
local CAUSE = 12     -- seconds in which what comes or goes belongs to what you just did
local MANY = 20      -- items that change at once when the game is still sending your bags
local BAGS = {'inventory', 'safe', 'safe2', 'storage', 'locker', 'satchel', 'sack', 'case', 'wardrobe', 'wardrobe2', 'wardrobe3', 'wardrobe4', 'wardrobe5',
    'wardrobe6', 'wardrobe7', 'wardrobe8'}

local function set(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
local DAMAGE = set(1, 2, 67, 77, 110, 157, 185, 187, 197, 227, 252, 264, 265, 274, 281, 317, 352, 353, 379, 522, 576, 577, 736, 747, 748, 749, 800, 802, 803)
local HEALS = set(7, 24, 102, 103, 238, 263, 306, 318)
local MISS = set(15, 30, 31, 32, 63, 158, 188, 324, 354)
local MORE = set(163, 229) -- extra damage of a hit
local CHAINS = {[302] = 'Cosmic Elucidation', [732] = 'Universal Enlightenment', [767] = 'Radiance', [768] = 'Umbra'}
for i, name in ipairs({'Light', 'Darkness', 'Gravitation', 'Fragmentation', 'Distortion', 'Fusion', 'Compression', 'Liquefaction', 'Induration', 'Reverberation',
    'Transfixion', 'Scission', 'Detonation', 'Impaction'}) do CHAINS[287 + i] = name end
-- What the game tells you got after a fight, and which of its two numbers it is
local POINTS = {[8] = {'experience points', 1}, [105] = {'experience points', 2}, [253] = {'experience points', 1}, [371] = {'limit points', 1}, [372] = {'limit points', 1},
    [718] = {'capacity points', 1}, [735] = {'capacity points', 2}, [809] = {'exemplar points', 1}, [810] = {'exemplar points', 1}, [692] = {'sparks', 1}, [694] = {'sparks', 1},
    [707] = {'sparks', 1}, [741] = {'Unity accolades', 1}}
local ACTIONS = {[3] = 'weapon_skills', [4] = 'spells', [5] = 'items', [6] = 'job_abilities', [14] = 'job_abilities', [15] = 'job_abilities'}

local owner, day, zone, job, status, auto -- whose diary, and what was last written about them
local lines, saved = {}, 0
local place, walk = nil, {yalms = 0, time = 0} -- where you stood at the last look
local fights, dead = {}, {}                    -- by the number of the enemy
local points, points_at = {}, nil
local base, changed, count_at                  -- how many you had of everything, whether that may have changed, and when to count again
local cause, killed_at                         -- what you did that moves items or gil: {got, gave, where, kind, at}
local drain = {}                               -- used up a bit at a time: [name] = {n, at}
local looked, talked, logged_in = 0, {}, false

local function clean(text) return (tostring(text):gsub('[%c\127]', ' '):gsub('[\128-\255]', '?')) end
local function commas(n)
    local text, k = tostring(math.floor(n)), nil
    repeat text, k = text:gsub('^(-?%d+)(%d%d%d)', '%1,%2') until k == 0
    return text
end
local function path(name, date) return windower.addon_path .. 'data/diary/' .. name .. '_' .. date .. '.tsv' end
local function long(seconds) return seconds < 60 and ('%d s'):format(seconds) or ('%d min %d s'):format(math.floor(seconds / 60), seconds % 60) end
local function plural(n, one) return ('%s %s%s'):format(commas(n), one, n == 1 and '' or 's') end

-- Writes what is new to the file.
function diary.save()
    purse.save()
    if not owner or #lines == 0 then return end
    windower.create_dir(windower.addon_path .. 'data/diary')
    local f = io.open(path(owner, day), 'ab')
    if not f then return end
    f:write(table.concat(lines))
    f:close()
    lines = {}
end

local function note(kind, text, number, gets)
    if not owner then return end
    local date = os.time()
    local today = os.date('%Y-%m-%d', date)
    if today ~= day then diary.save() day = today end
    lines[#lines + 1] = ('%s\t%s\t%s\t%s\t%s\t%s\n'):format(os.date('%H:%M:%S', date), kind, clean(zone or ''), clean(text), number and math.floor(number + .5) or '', clean(gets or ''))
end

------------------------------------------------------------------ fights

local function finish(id, how)
    local f = fights[id]
    if not f then return end
    fights[id] = nil
    local you = {}
    if f.damage > 0 then you[#you + 1] = commas(f.damage) .. ' damage' end
    if f.hits + f.misses > 0 then you[#you + 1] = ('%d of %d hits'):format(f.hits, f.hits + f.misses) end
    if f.rounds > 0 then you[#you + 1] = ('double attack %d of %d'):format(f.doubles, f.rounds) end
    if f.skills > 0 then you[#you + 1] = plural(f.skills, 'weaponskill') end
    if f.pet > 0 then you[#you + 1] = commas(f.pet) .. ' damage by your pet' end
    local w, over = how ~= 'left' and require('lib/overkill').died(id), '' -- your weaponskill did more than it had left
    if w and w.wasted >= 1 then over = ('. It had about %s HP left before %s, %s wasted'):format(commas(w.left + .5), w.name, commas(w.wasted + .5)) end
    note(how == 'left' and 'fight' or 'kill', ('%s %s%s%s%s'):format(how == 'you' and 'Defeated' or how == 'left' and 'Fought' or 'Defeated with help:', f.name,
        ' in ' .. long(f.last - f.start), #you > 0 and '. You: ' .. table.concat(you, ', ') or '',
        (f.taken > 0 and ('. It did %s damage to you'):format(commas(f.taken)) or '') .. over), f.damage + f.pet)
end

local function fight(mob, now)
    if dead[mob.id] and now - dead[mob.id] < BODY then return end
    local f = fights[mob.id]
    if not f then
        f = {name = mob.name, start = now, damage = 0, hits = 0, misses = 0, rounds = 0, doubles = 0, skills = 0, pet = 0, taken = 0}
        fights[mob.id] = f
    end
    f.last = now
    return f
end

-- What one target got: damage, HP back, hits, misses, and the skillchain with its damage
local function outcome(target)
    local o = {damage = 0, healed = 0, hits = 0, misses = 0}
    for _, a in ipairs(target.actions or {}) do
        if DAMAGE[a.message] then o.damage, o.hits = o.damage + (a.param or 0), o.hits + 1
        elseif HEALS[a.message] then o.healed = o.healed + (a.param or 0)
        elseif MISS[a.message] then o.misses = o.misses + 1 end
        if MORE[a.add_effect_message] then o.damage = o.damage + (a.add_effect_param or 0)
        elseif CHAINS[a.add_effect_message] then o.chain, o.chained = CHAINS[a.add_effect_message], a.add_effect_param or 0 end
    end
    return o
end
diary.outcome = outcome -- for lib/overkill.lua

-- How many attacks these swings are, each hand counted apart, and how many of them swung twice. Kicks and Daken's throws are not counted.
-- An attack that starts with a miss is left out, as Zanshin swings again after a miss and looks the same.
local function doubled(actions)
    local rounds, doubles = 0, 0
    for hand = 0, 1 do
        local n, missed = 0, false
        for _, a in ipairs(actions or {}) do
            if a.animation == hand then
                n = n + 1
                if n == 1 then missed = a.message == 15 end
            end
        end
        if n > 0 and not missed then rounds, doubles = rounds + 1, doubles + (n == 2 and 1 or 0) end
    end
    return rounds, doubles
end

-- Jumps, Weapon Bash and the like come in as weaponskills do, and their numbers are those of weaponskills too: Jump is Gale Axe.
-- The game's message tells which it was. If none does, as when shadows took it all, it is a weaponskill only if you can use that one now.
local function is_ability(act)
    for _, t in ipairs(act.targets) do
        for _, a in ipairs(t.actions or {}) do
            local text = res.action_messages[a.message]
            if text and text.en:find('${ability}', 1, true) then return true end
            if text and text.en:find('${weapon_skill}', 1, true) then return false end
        end
    end
    for _, id in ipairs((windower.ffxi.get_abilities() or {}).weapon_skills or {}) do if id == act.param then return false end end
    return res.job_abilities[act.param] ~= nil
end
diary.is_ability = is_ability -- for lib/overkill.lua

-- Something somebody did in battle. me and pet are from the game, pet may be nil.
function diary.action(act, now, me, pet)
    local mine, pets = act.actor_id == me.id, pet and act.actor_id == pet.id
    local first, total, others = nil, {damage = 0, healed = 0, misses = 0}, 0
    for _, t in ipairs(act.targets or {}) do
        if mine or pets then
            local mob = windower.ffxi.get_mob_by_id(t.id)
            local o = outcome(t)
            if mob and mob.spawn_type == 16 and (o.hits + o.misses > 0 or act.category == 4 or act.category == 3) then
                local f = fight(mob, now)
                if f and pets then f.pet = f.pet + o.damage
                elseif f then
                    f.damage = f.damage + o.damage + (o.chained or 0)
                    if act.category == 1 or act.category == 2 then f.hits, f.misses = f.hits + o.hits, f.misses + o.misses end
                    if act.category == 1 then
                        local rounds, doubles = doubled(t.actions)
                        f.rounds, f.doubles = f.rounds + rounds, f.doubles + doubles
                    end
                end
            end
            if first then others = others + 1 end
            first = first or {id = t.id, name = t.id == me.id and 'yourself' or mob and mob.name or '?'}
            total.damage, total.healed, total.misses = total.damage + o.damage, total.healed + o.healed, total.misses + o.misses
            total.chain, total.chained = total.chain or o.chain, total.chained or o.chained
        elseif t.id == me.id then
            local mob = windower.ffxi.get_mob_by_id(act.actor_id)
            if mob and mob.spawn_type == 16 and (act.category == 1 or act.category == 2 or act.category == 3 or act.category == 4 or act.category == 11) then
                local o, f = outcome(t), fight(mob, now)
                if f then f.taken = f.taken + o.damage end
                local move = act.category == 11 and res.monster_abilities[act.param] or act.category == 4 and res.spells[act.param]
                if move then note('hurt', ('%s used %s on you%s'):format(mob.name, move.en, o.damage > 0 and ': ' .. commas(o.damage) .. ' damage' or ''), o.damage) end
            end
        end
    end
    local list = mine and first and ACTIONS[act.category]
    if list == 'weapon_skills' and is_ability(act) then list = 'job_abilities' end
    local skill = list == 'weapon_skills'
    local what = list and res[list][act.param]
    if not what then return end
    if skill and fights[first.id] then fights[first.id].skills = fights[first.id].skills + 1 end
    local hpp = skill and require('lib/overkill').hpp(first.id)
    note(act.category == 4 and 'spell' or skill and 'weaponskill' or 'ability', ('%s %s%s%s%s%s'):format(act.category == 4 and 'Cast' or 'Used', what.en,
        first.name == 'yourself' and act.category ~= 4 and others == 0 and '' or ' on ' .. first.name .. (hpp and (' at %d%% HP'):format(hpp) or ''), others > 0 and (' and %d more'):format(others) or '',
        total.damage > 0 and ': ' .. commas(total.damage) .. ' damage' or total.healed > 0 and ': ' .. commas(total.healed) .. ' HP back' or total.misses > 0 and ': missed' or '',
        total.chain and ('. Skillchain %s: %s damage'):format(total.chain, commas(total.chained)) or ''), total.damage + (total.chained or 0))
end

------------------------------------------------------------------ what you got, lost, bought and sold

local function count()
    local bags = windower.ffxi.get_items()
    if not bags then return end
    local n, any = {gil = bags.gil or 0}, false
    for _, name in ipairs(BAGS) do
        for _, item in ipairs(bags[name] or {}) do
            if type(item) == 'table' and (item.id or 0) > 0 then n[item.id], any = (n[item.id] or 0) + (item.count or 0), true end
        end
    end
    return any and n or nil -- nothing at all: the game hasn't sent your bags yet
end

local function flush_drain(now)
    local names = {}
    for name, d in pairs(drain) do if not now or now - d.at >= LEFT then names[#names + 1] = name end end
    table.sort(names)
    for _, name in ipairs(names) do
        note('item', ('Used up %s %s'):format(commas(drain[name].n), name), nil, ('-%d %s'):format(drain[name].n, name))
        drain[name] = nil
    end
end

-- Compares your bags with the last time, and writes down what is different.
local function compare(now)
    local new = count()
    if not new then return end
    local old = base
    base = new
    purse.saw(owner, os.date('%Y-%m-%d'), new.gil, old and new.gil - old.gil or 0)
    if not old then return end
    local ids, gained, lost, gets, n = {}, {}, {}, {}, 0
    for id in pairs(new) do ids[id] = true end
    for id in pairs(old) do ids[id] = true end
    local order = {}
    for id in pairs(ids) do
        if id ~= 'gil' and (new[id] or 0) ~= (old[id] or 0) then order[#order + 1] = id end
    end
    if #order > MANY then return end -- the game is still sending them
    table.sort(order)
    local why = cause and now - cause.at < CAUSE and cause or nil
    for _, id in ipairs(order) do
        n = (new[id] or 0) - (old[id] or 0)
        local name = res.items[id] and res.items[id].en or 'item ' .. id
        if n > 0 then
            gained[#gained + 1], gets[#gets + 1] = commas(n) .. ' ' .. name, ('+%d %s'):format(n, name)
        elseif why and why.gave then
            lost[#lost + 1], gets[#gets + 1] = commas(-n) .. ' ' .. name, ('%d %s'):format(n, name)
        else -- arrows, bait, food: one line when you stop
            local d = drain[name] or {n = 0}
            d.n, d.at, drain[name] = d.n - n, now, d
        end
    end
    local gil = new.gil - old.gil
    if gil ~= 0 then gets[#gets + 1] = ('%+d gil'):format(gil) end
    if #gets == 0 then return end
    local enemy = not why and killed_at and now - killed_at < CAUSE
    local parts = {}
    if #gained > 0 then parts[1] = (why and why.got or 'Got') .. ' ' .. table.concat(gained, ', ') end
    if #lost > 0 then parts[#parts + 1] = why.gave .. ' ' .. table.concat(lost, ', ') end
    if gil ~= 0 then parts[#parts + 1] = (gil > 0 and '+' or '') .. commas(gil) .. ' gil' end
    note(why and why.kind or 'item', table.concat(parts, '. ') .. (why and why.where or enemy and ' (from an enemy)' or ''), nil, table.concat(gets, ';'))
end

local function doing(now, got, gave, where, kind) cause = {got = got, gave = gave, where = where or '', kind = kind or 'trade', at = now} end

local function number(data, at, size)
    local n = 0
    for i = at + size - 1, at, -1 do n = n * 256 + (data:byte(i) or 0) end
    return n
end
local function name_of(id)
    local mob = windower.ffxi.get_mob_by_id(id)
    return mob and mob.name
end

-- What your game asks the server for: it says why items and gil come and go next.
function diary.outgoing(id, data, now)
    if id == 0x083 or id == 0x0AA then doing(now, 'Bought', 'Gave', ' (shop)')
    elseif id == 0x085 or id == 0x0AC then doing(now, 'Got', 'Sold', ' (shop)')
    elseif id == 0x04E then doing(now, 'Bought or got back', 'Put up', ' (auction house)')
    elseif id == 0x106 then doing(now, 'Bought', 'Gave', ' (bazaar)')
    elseif id == 0x04D then doing(now, 'Took out', 'Put in', ' (delivery box)')
    elseif id == 0x028 then doing(now, 'Got', 'Threw away', '', 'item')
    elseif id == 0x096 then doing(now, 'Crafting gave', 'Crafting took', '', 'craft')
    elseif id == 0x036 or id == 0x05B then
        local name = name_of(number(data, 5, 4))
        doing(now, 'Got', 'Gave', name and ' (' .. name .. ')')
    elseif id == 0x01A then
        local what, who = number(data, 11, 2), number(data, 5, 4)
        if what == 0 then
            local name = name_of(who)
            if name and not (talked.id == who and now - talked.at < 60) then note('talk', 'Talked to ' .. name) end
            talked = {id = who, at = now}
        elseif what == 0x11 then note('travel', 'Dug with your chocobo') doing(now, 'Dug up', nil, '', 'item')
        elseif what == 0x1A then note('travel', 'Got on a mount') end
    end
end

function diary.incoming(id, data, now, me)
    if id == 0x01D or id == 0x01E or id == 0x01F or id == 0x020 then
        changed, count_at = true, math.max(count_at or 0, now + QUIET)
    elseif id == 0x022 and number(data, 9, 4) == 9 then doing(now, 'Got', 'Gave', ' (trade with a player)')
    elseif id == 0x0D3 and data:byte(22) == 1 and number(data, 5, 4) == me.id then doing(now, 'Got', nil, ' (treasure)', 'item')
    elseif id == 0x06F then
        local result, quality = data:byte(5), data:byte(6) or 0
        doing(now, 'Crafting gave', 'Crafting took', '', 'craft')
        if result == 1 then note('craft', 'The synthesis broke')
        elseif result == 0 and quality > 0 and quality < 128 then note('craft', 'High quality!') end
    elseif id == 0x02D then
        local p = number(data, 5, 4) == me.id and POINTS[number(data, 25, 2) % 32768]
        if not p then return end
        points[p[1]] = (points[p[1]] or 0) + number(data, p[2] == 1 and 17 or 21, 4)
        points_at = now
    elseif id == 0x029 then
        local actor, target, message, param, param2 = number(data, 5, 4), number(data, 9, 4), number(data, 25, 2) % 32768, number(data, 13, 4), number(data, 17, 4)
        if message == 6 or message == 20 or message == 97 then
            if target == me.id then
                local by = message == 97 and name_of(actor)
                note('down', by and 'You were defeated by ' .. by or 'You were defeated')
            elseif fights[target] then
                finish(target, actor == me.id and 'you' or 'help')
                dead[target], killed_at = now, now
            end
        elseif target == me.id and (message == 38 or message == 53) then
            local skill = res.skills[param] and res.skills[param].en or 'A'
            note('points', message == 38 and ('%s skill +%.1f'):format(skill, param2 / 10) or ('%s skill is now %d'):format(skill, param2))
        elseif actor == me.id and message == 9 then note('points', 'You are level ' .. param .. ' now')
        elseif actor == me.id and (message == 50 or message == 368) then note('points', 'Earned a merit point, ' .. param .. ' in all')
        elseif actor == me.id and message == 719 then note('points', 'Earned a job point, ' .. param .. ' in all') end
    end
end

------------------------------------------------------------------ where you go

local function stroll(now, spot, riding)
    if place then
        local yalms = math.sqrt((spot.x - place.x) ^ 2 + (spot.y - place.y) ^ 2)
        if yalms > 0.2 and yalms < WARP then
            walk.yalms, walk.time, walk.last, walk.riding = walk.yalms + yalms, walk.time + (now - place.at), now, riding
        end
    end
    place = {x = spot.x, y = spot.y, at = now}
end
local function arrive()
    if walk.yalms >= SHORT then
        note('travel', ('%s %s yalms in %s'):format(walk.riding and 'Rode' or 'Walked', commas(walk.yalms), long(walk.time)), walk.yalms)
        walk = {yalms = 0, time = 0}
    end
end

local function tell_points()
    local names, text, gets = {}, {}, {}
    for name in pairs(points) do names[#names + 1] = name end
    table.sort(names)
    for i, name in ipairs(names) do text[i], gets[i] = commas(points[name]) .. ' ' .. name, ('+%d %s'):format(points[name], name) end
    points, points_at = {}, nil
    if #text > 0 then note('points', 'Got ' .. table.concat(text, ', '), nil, table.concat(gets, ';')) end
end

-- Auto needed more than one try to attack something. why: the game's reason, if it gave one.
function diary.late(name, tries, seconds, why)
    note('session', ('Attacked %s at try %d, %d s after the first: %s'):format(name, tries, math.floor(seconds + .5), why or "the game didn't say why"))
end

-- A trust didn't come out. why: the game's reason.
function diary.no_trust(name, why) note('session', ("Couldn't call %s: %s"):format(name, why)) end

-- One of your auctions sold or came back. The gil is not counted here: that is when you take it out of the delivery box.
function diary.auction(text) note('trade', text) end

-- Writes down everything that is still going on.
local function wrap_up()
    for id in pairs(fights) do finish(id, 'left') end
    if points_at then tell_points() end
    arrive()
    flush_drain()
end

-- The end of a diary: you log out, or the addon stops.
function diary.stop(why)
    if not owner then return end
    wrap_up()
    if why then note('session', why) end
    diary.save()
    owner, day, zone, job, status, auto, place, base, changed, cause, killed_at, dead = nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, {}
    walk = {yalms = 0, time = 0}
end

local STATUS = {[33] = 'Sat down to rest', [47] = 'Sat down', [5] = 'Rode a chocobo'}
local function is_fishing(s) return s and (s >= 56 and s <= 62 or s >= 38 and s <= 43 or s >= 50 and s <= 53) end

-- Call this often. me: you, mob: where you are, where: the zone, is_on: whether Auto is on.
function diary.look(now, me, mob, where, is_on)
    if now - looked < STEP and now >= looked then return end
    looked = now
    if not me or not mob or not where or where == '' then return end
    if me.name ~= owner then
        diary.stop()
        owner, day, zone, job, status, auto = me.name, os.date('%Y-%m-%d'), where, nil, me.status, false
        note('session', logged_in and 'Logged in' or 'Diary started')
        changed, count_at, logged_in = true, now + (logged_in and SETTLE * 2 or QUIET), false
    end
    if where ~= zone then
        wrap_up()
        local from = zone
        zone, place = where, nil
        note('travel', 'Went to ' .. where .. ' from ' .. from)
        changed, count_at = true, now + SETTLE
    end
    local jobs = me.main_job .. (me.sub_job and '/' .. me.sub_job or '')
    if jobs ~= job then
        note('session', (job and 'Changed to ' or 'Playing ') .. jobs)
        job = jobs
    end
    if is_on ~= auto then
        auto = is_on
        note('session', 'Auto ' .. (is_on and 'on' or 'off'))
    end
    if me.status ~= status then
        if (status == 2 or status == 3) and me.status ~= 2 and me.status ~= 3 then note('down', 'Back on your feet') end
        if STATUS[me.status] then note('travel', STATUS[me.status]) end
        status = me.status
    end
    if is_fishing(me.status) then doing(now, 'Caught', nil, '', 'fish') end
    stroll(now, mob, me.status == 5 or me.status == 85)
    if walk.last and now - walk.last >= STILL then arrive() end
    for id, f in pairs(fights) do if now - f.last >= LEFT then finish(id, 'left') end end
    for id, at in pairs(dead) do if now - at >= BODY then dead[id] = nil end end
    if points_at and now - points_at >= 3 then tell_points() end
    if changed and now >= count_at then
        changed = false
        compare(now)
    end
    flush_drain(now)
    if now - saved >= SAVE or now < saved then
        saved = now
        diary.save()
    end
end

------------------------------------------------------------------ for the page

local sizes = {} -- of the days that are over, so they are looked up only once
local function size(name, date)
    if sizes[name .. date] then return sizes[name .. date] end
    local f = io.open(path(name, date), 'rb')
    local n = f and f:seek('end') or 0
    if f then f:close() end
    if date ~= os.date('%Y-%m-%d') then sizes[name .. date] = n end
    return n
end

-- The days there are of someone, the newest first
local function days(name)
    local out, folder = {}, windower.addon_path .. 'data/diary/'
    for _, file in ipairs(windower.dir_exists(folder) and windower.get_dir(folder) or {}) do
        local who, date = file:match('^(%a+)_(%d%d%d%d%-%d%d%-%d%d)%.tsv$')
        if who == name then out[#out + 1] = date end
    end
    table.sort(out, function(a, b) return a > b end)
    return out
end

-- Throws away one day of someone's diary, or 'all' of it. Returns how many days that were.
function diary.clear(name, what)
    local n = 0
    if name == owner and (what == 'all' or what == day) then lines = {} end
    for _, date in ipairs(days(name)) do
        if what == 'all' or what == date then
            if os.remove(path(name, date)) then n = n + 1 end
            sizes[name .. date] = nil
        end
    end
    return n
end

-- ask: 'DATE<tab>bytes', of the day it shows and how much of it the page has, or nothing for today.
-- The first line of the answer: name, day, where this starts, where it ends, on or off, and the days there are with their size. Then the lines.
function diary.read(name, ask, is_on)
    if name == owner then diary.save() end
    local date, from = ask:match('^(%d%d%d%d%-%d%d%-%d%d)\t(%d+)$')
    date, from = date or os.date('%Y-%m-%d'), tonumber(from)
    local f = io.open(path(name, date), 'rb')
    local last, start, text = 0, 0, ''
    if f then
        last = f:seek('end')
        local anew = not from or from > last
        start = anew and math.max(0, last - diary.MOST) or from
        f:seek('set', start)
        text = f:read('*a') or ''
        f:close()
        if anew and start > 0 then -- it begins in the middle of a line
            local n = text:find('\n', 1, true) or #text
            text, start = text:sub(n + 1), start + n
        end
    end
    local list = days(name)
    for i, d in ipairs(list) do list[i] = d .. ':' .. size(name, d) end
    return ('%s\t%s\t%d\t%d\t%s\t%s\n%s'):format(name, date, start, last, is_on and 'on' or 'off', table.concat(list, ','), text)
end

-- What the page asks: 'on', 'off', 'clear all', 'clear DATE', or what read() takes. Returns the answer, or nil and a problem.
function diary.page(body, me)
    if not me then return nil, 'Log in to a character first' end
    if body == 'on' or body == 'off' then
        require('lib/everyjob').set('diary', body == 'on')
    elseif body:find('^clear ') then
        local what = body:match('^clear (all)$') or body:match('^clear (%d%d%d%d%-%d%d%-%d%d)$')
        if not what then return nil, 'Clear a day or all' end
        purse.clear(me.name, what)
        if diary.clear(me.name, what) == 0 then return nil, 'There is nothing to clear' end
    end
    return diary.read(me.name, body, require('lib/everyjob').on('diary'))
end

-- Starts listening to the game. Its switch is in lib/everyjob.lua. is_on: a function that says whether Auto is on.
function diary.listen(is_on)
    local wrong = {}
    local function on(event, fn)
        windower.register_event(event, function(...)
            if not require('lib/everyjob').on('diary') then return diary.stop('Diary off') end
            local ok, problem = pcall(fn, ...) -- a diary must never stop anything, but a mistake in it goes on the Logs page, once
            if not ok and not wrong[problem] then
                wrong[problem] = true
                require('lib/logbook').write(1, 'diary', 'Mistake in the diary: ' .. tostring(problem))
            end
        end)
    end
    on('prerender', function()
        local now = os.clock()
        if now - looked < STEP and now >= looked then return end
        local info = windower.ffxi.get_info()
        local there = info and info.logged_in and res.zones[info.zone]
        diary.look(now, windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('me'), there and there.en, is_on())
    end)
    on('action', function(act)
        local me = owner and windower.ffxi.get_player()
        if me then diary.action(act, os.clock(), me, windower.ffxi.get_mob_by_target('pet')) end
    end)
    on('incoming chunk', function(id, data, _, injected)
        local me = owner and not injected and windower.ffxi.get_player()
        if me then diary.incoming(id, data, os.clock(), me) end
    end)
    on('outgoing chunk', function(id, data) if owner then diary.outgoing(id, data, os.clock()) end end)
    on('login', function() logged_in = true end)
    on('logout', function() diary.stop('Logged out') end)
    on('unload', function() diary.stop() end)
end

return diary
