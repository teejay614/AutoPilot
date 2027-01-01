-- What everyone in your party and alliance does, with trusts and pets, written down so it can be looked over later: data/party.tsv.
-- It comes from the game's own packets, so it doesn't matter what you hide in chat. It starts over at 5 MB, keeping the last one as party.tsv.old.
-- It has names of other players, so it stays on this PC. Its switch is in lib/everyjob.lua, and lib/landed.lua and AutoPilot.lua tell it what happens.
-- What another log has about you is left out here, so adding them up counts nothing twice:
--   your cures, -nas, raises and your own death are in heals.tsv, the damage by you and your pet in damage/, and enemy moves on you in enemy_moves.tsv.
--   With the healing log or the damage log off, those of yours are written here.
-- The columns, with nothing in one that is not known:
--   time      when it landed, or when a line of swings starts. Such a line is written when it is full, so it can come after later ones
--   seen by   your character. With two game windows open both write here: look at the lines of one of them
--   zone
--   who       who did it. For hurt, hurt swings and died that is the enemy
--   job       their main job. The game doesn't tell it for most trusts, or for who is anonymous
--   pet of    whose pet did it
--   kind      heal, removed (a debuff taken off), raise, damage, skillchain (the one they closed), swings (also shots, counters and spikes),
--             hurt (an enemy's move or spell hit one of you), hurt swings and died
--   what      the spell, weaponskill, ability, item or skillchain
--   target    who it reached. An area one has a line for each
--   amount    HP given back or damage, as the game said it. HP drained from an enemy counts as damage. For removed: how many, if the game only said that
--   uses, hits, misses   swings on one target are added up for a minute: uses is how many rounds. misses has parries and shadows too
--   removed   the debuff that went away
--   enemy id  the game's own number of the enemy it is about, as several can have the same name. debuffs.tsv and enemy_moves.tsv have it too
--   level, master level   of who did it, at that moment: Level Sync can lower them. Empty for trusts, pets, enemies, who is anonymous,
--             and who the game has not told about yet
local res = require('resources')
local diary = require('lib/diary')
local every = require('lib/everyjob')
local files = require('lib/files')
local status = require('lib/status')
local log = {MOST = 5e6}
log.COLUMNS = {'time', 'seen by', 'zone', 'who', 'job', 'pet of', 'kind', 'what', 'target', 'amount', 'uses', 'hits', 'misses', 'removed', 'enemy id', 'level', 'master level'}
log.HEAD = table.concat(log.COLUMNS, '\t') .. '\n'

local STRETCH = 60 -- seconds of swings in one line
local SAVE = 5     -- seconds between two writes to the file
local LOOK = 1     -- seconds between two looks at who is with you
local AGAIN = 10   -- seconds in which the game can tell the same death twice
local KEEP = 5000  -- lines to keep when the file can't be written

local function set(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
local HEALED = set(7, 24, 102, 103, 122, 238, 263, 306, 318, 357, 367, 587, 651)
local REMOVED = set(83, 123, 159, 341, 342, 343, 344, 378, 647, 805, 806) -- these name the debuff
local SEVERAL = set(400, 570, 571, 607)                                  -- these say how many
local NOTHING = set(75, 156, 283)
local KILLED = set(113, 406, 646)                                        -- a move or spell that kills at once
local BACK = {[33] = 'Counter', [44] = 'Spikes', [536] = 'Retaliation'}  -- what an enemy gets for hitting someone
local IN_HEALS = set(6, 20, 97)                                          -- the deaths lib/heallog.lua writes down
local RAISES = {}
for _, name in ipairs(require('lib/spells').raises) do RAISES[name] = true end

local lines, open = {}, {}       -- what is not written yet, and the lines of swings that can still grow
local friends, looked_at = {}, nil -- friends[id] = {name, job, pet_of, me, mine = you or your pet}
local me, zone = '', ''
local dead = {}                  -- dead[id] = when
local saved, wrong = 0, {}
local titled = false            -- whether a file from an older version has got its new first line

function log.path() return windower.addon_path .. 'data/party.tsv' end
function log.on() return every.on('partylog') end

------------------------------------------------------------------ writing

local function text_of(l)
    local t = {}
    for i, c in ipairs(log.COLUMNS) do t[i] = (tostring(l[c] or ''):gsub('[%c\127]', ' ')) end
    return table.concat(t, '\t') .. '\n'
end

local function keep(l)
    lines[#lines + 1] = text_of(l)
    if #lines > KEEP then table.remove(lines, 1) end
end

local function write()
    if #lines == 0 then return end
    local path = log.path()
    if not titled then files.retitle(path, log.HEAD) end
    titled = true
    local f = io.open(path, 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > log.MOST then
        f:close()
        os.remove(path .. '.old')
        os.rename(path, path .. '.old')
        f = io.open(path, 'ab')
        if not f then return end
        size = f:seek('end')
    end
    if size == 0 then f:write(log.HEAD) end
    local ok = f:write(table.concat(lines))
    f:close()
    if ok then lines = {} end
end

-- Writes what there is. all: also the swings that could still grow.
function log.save(now, all)
    local done = {}
    for key, l in pairs(open) do
        if all or now - l.at >= STRETCH or now < l.at then done[#done + 1], open[key] = l, nil end
    end
    table.sort(done, function(a, b) return a.n < b.n end)
    for _, l in ipairs(done) do keep(l) end
    write()
end

------------------------------------------------------------------ who is with you

local function look_around(now)
    if looked_at and now - looked_at < LOOK and now >= looked_at then return end
    looked_at, friends = now, {}
    local player = windower.ffxi.get_player()
    if not player then return end
    local z = res.zones[(windower.ffxi.get_info() or {}).zone or 0]
    me, zone = player.name, z and z.en or ''
    for _, m in pairs(windower.ffxi.get_party() or {}) do
        local mob = type(m) == 'table' and m.mob
        if mob and mob.id and m.name and m.name ~= '' then
            local mine = mob.id == player.id
            local job = mine and player.main_job or status.job(mob.id, m.name)
            local level, master = status.level(mob.id)
            if mine then level = player.main_job_level end
            friends[mob.id] = {name = m.name, job = job ~= 'NON' and job or nil, level = level, master = master, me = mine, mine = mine}
            local pet = (mob.pet_index or 0) > 0 and windower.ffxi.get_mob_by_index(mob.pet_index)
            if pet and pet.id and not friends[pet.id] then friends[pet.id] = {name = pet.name, pet_of = m.name, mine = mine} end
        end
    end
end

------------------------------------------------------------------ what happens

local count = 0
local function line(who, kind, what, target, more)
    count = count + 1
    local l = {time = os.date('%Y-%m-%d %H:%M:%S'), ['seen by'] = me, zone = zone, who = who.name, job = who.job, ['pet of'] = who.pet_of, kind = kind, what = what, target = target,
        level = who.level, ['master level'] = who.master, n = count}
    for k, v in pairs(more or {}) do l[k] = v end
    return l
end

-- One more round of swings: it goes in the line that is open for the same two, or starts one. ids: both, enemy: the one of the enemy.
local function swing(who, kind, what, target, ids, o, now, enemy)
    local key = kind .. '\t' .. what .. '\t' .. ids
    local l = open[key]
    if l and (now - l.at >= STRETCH or now < l.at) then
        keep(l)
        l = nil
    end
    if not l then
        l = line(who, kind, what, target, {at = now, amount = 0, uses = 0, hits = 0, misses = 0, ['enemy id'] = enemy})
        open[key] = l
    end
    l.amount, l.uses, l.hits, l.misses = l.amount + o.damage, l.uses + 1, l.hits + o.hits, l.misses + o.misses
end

-- The name of what somebody used.
local function name_of(a)
    local c, x = a.category, nil
    if c == 4 then x = res.spells[a.param]
    elseif c == 5 then x = res.items[a.param]
    elseif c == 11 or c == 3 and a.param > 256 then x = res.monster_abilities[a.param]
    elseif c == 3 then x = not diary.is_ability(a) and res.weapon_skills[a.param] or res.job_abilities[a.param]
    else x = res.job_abilities[a.param] end
    return x and x.en or ''
end

-- HP, debuffs and raises one of you gave somebody.
local function helped(who, what, t, target)
    local healed, several, removed = nil, nil, {}
    for _, hit in ipairs(t.actions or {}) do
        local m = hit.message
        if HEALED[m] then healed = (healed or 0) + (hit.param or 0)
        elseif SEVERAL[m] then several = (several or 0) + (hit.param or 0)
        elseif REMOVED[m] then removed[#removed + 1] = res.buffs[hit.param] and res.buffs[hit.param].en or '?'
        elseif RAISES[what] and not NOTHING[m] then keep(line(who, 'raise', what, target)) end
    end
    if healed then keep(line(who, 'heal', what, target, {amount = healed})) end
    if removed[1] then keep(line(who, 'removed', what, target, {removed = table.concat(removed, ', ')})) end
    if (several or 0) > 0 then keep(line(who, 'removed', what, target, {amount = several})) end
end

local function died(who, what, target, id, now, enemy)
    if dead[id] and now - dead[id] < AGAIN and now >= dead[id] then return end
    dead[id] = now
    keep(line(who, 'died', what, target, {['enemy id'] = enemy}))
end

local SWINGS = {[1] = '', [2] = 'Ranged'}
local USED = set(3, 4, 5, 6, 11, 13, 14, 15) -- something that went off. The others only start or are interrupted

local function friend_did(a, who, now)
    local swings, what = SWINGS[a.category], nil
    local has_heals = who.me and every.on('heallog') and require('lib/heallog').counts(a, res)
    local has_damage = who.mine and require('lib/damagelog').on()
    for _, t in ipairs(a.targets) do
        local mob = windower.ffxi.get_mob_by_id(t.id)
        local friend = friends[t.id]
        local target = friend and friend.name or mob and mob.name or '?'
        local foe = not friend and mob and mob.spawn_type == 16 and t.id or nil
        local o = diary.outcome(t)
        if swings then
            if not has_damage and o.hits + o.misses > 0 then swing(who, 'swings', swings, target, a.actor_id .. ' ' .. t.id, o, now, foe) end
        else
            what = what or name_of(a)
            if not has_heals and (friend or mob and mob.spawn_type ~= 16) then helped(who, what, t, target) end
            -- A weaponskill or ability that missed is worth a line, a spell that was resisted is not
            if not has_damage and (o.damage > 0 or a.category ~= 4 and o.misses > 0) then
                keep(line(who, 'damage', what, target, {amount = o.damage, uses = 1, hits = o.hits, misses = o.misses, ['enemy id'] = foe}))
            end
        end
        if o.chain and not has_damage then keep(line(who, 'skillchain', o.chain, target, {amount = o.chained, ['enemy id'] = foe})) end
    end
end

local function enemy_did(a, now)
    local enemy, what
    for _, t in ipairs(a.targets) do
        local friend = friends[t.id]
        if friend then
            enemy = enemy or windower.ffxi.get_mob_by_id(a.actor_id)
            if not enemy or enemy.spawn_type ~= 16 then return end
            local o, swings = diary.outcome(t), SWINGS[a.category]
            if swings then
                if o.hits + o.misses > 0 then swing({name = enemy.name}, 'hurt swings', swings, friend.name, a.actor_id .. ' ' .. t.id, o, now, enemy.id) end
            else
                what = what or name_of(a)
                local has_move = friend.me and (a.category == 3 or a.category == 4 or a.category == 11) -- lib/movelog.lua has no switch
                if o.damage > 0 and not has_move then keep(line({name = enemy.name}, 'hurt', what, friend.name, {amount = o.damage, ['enemy id'] = enemy.id})) end
            end
            for _, hit in ipairs(t.actions or {}) do
                local back = hit.has_spike_effect and BACK[hit.spike_effect_message]
                if back and (hit.spike_effect_param or 0) > 0 and not (friend.mine and require('lib/damagelog').on()) then
                    swing(friend, 'swings', back, enemy.name, t.id .. ' ' .. a.actor_id, {damage = hit.spike_effect_param, hits = 1, misses = 0}, now, enemy.id)
                end
                if KILLED[hit.message] or hit.has_add_effect and hit.add_effect_message == 605 then died({name = enemy.name}, what or '', friend.name, t.id, now, enemy.id) end
            end
        end
    end
end

-- A mistake in here must never stop anything else. It goes on the Logs page, once.
local function guard(fn, ...)
    local ok, problem = pcall(fn, ...)
    if ok or wrong[problem] then return end
    wrong[problem] = true
    require('lib/logbook').write(1, 'party', 'Mistake in the party log: ' .. tostring(problem))
end

-- Every action in battle, by anyone.
function log.seen(a, now)
    if not SWINGS[a.category] and not USED[a.category] or not log.on() then return end
    guard(function()
        look_around(now)
        local who = friends[a.actor_id]
        if who then friend_did(a, who, now) else enemy_did(a, now) end
    end)
end

-- The game said that somebody died, and by whom.
function log.died(by, id, message, now)
    if not log.on() then return end
    guard(function()
        look_around(now)
        local friend = friends[id]
        if not friend or friend.me and IN_HEALS[message] and every.on('heallog') then return end
        local killer = by ~= id and windower.ffxi.get_mob_by_id(by)
        died({name = killer and killer.name or ''}, '', friend.name, id, now, killer and killer.spawn_type == 16 and killer.id or nil)
    end)
end

-- Writes now and then, and the rest when it was switched off.
function log.look(now)
    if now - saved < SAVE and now >= saved then return end
    saved = now
    log.save(now, not log.on())
end

-- You zone or log out, or the addon stops.
function log.stop()
    log.save(0, true)
    friends, looked_at, dead, titled = {}, nil, {}, false
end

function log.listen()
    windower.register_event('prerender', function() guard(log.look, os.clock()) end)
    for _, event in ipairs({'zone change', 'logout', 'unload'}) do windower.register_event(event, function() guard(log.stop) end) end
end

-- //ap partylog ... say(text) writes in chat. on: what it should be now.
function log.switch(on, say)
    every.set('partylog', on)
    say('Party log ' .. (on and 'ON, in data/party.tsv' or 'OFF. What is there stays') .. ', for all your characters')
end

return log
