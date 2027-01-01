-- The damage you do to enemies, written down so gear sets can be compared later: data/damage/NAME_DATE.tsv, a file for each character and day.
-- What you wore is in data/damage/NAME_outfits.tsv (lib/outfits.lua), and the averages for the page are in lib/damagesums.lua.
-- All days of a character together stay under 60 MB: then the oldest day is thrown away. A long day of fighting is about 1 MB.
-- Lines are kept a few seconds, to see whether the enemy died, and then written. A crash loses about 7 seconds at most, a reload nothing.
-- It never has names of players or chat. The columns, with nothing in one that is not known:
--   time       when it landed, or when a line of swings starts
--   zone, job  job like WAR99/SAM59
--   enemy, level   the level only after /check or a wide scan
--   kind       melee, ranged, weaponskill, ability, spell, burst (a magic burst), skillchain (one you closed) or counter (also spikes and Retaliation),
--              and for your pet: pet melee, pet ranged, pet move, pet burst, pet skillchain
--   what       the weaponskill, spell, ability or skillchain
--   uses       how many of them are in this line. For melee and ranged that is attack rounds and shots: up to 5 seconds on one enemy make one line,
--              and a new one starts when your outfit, a buff or something on the enemy changes
--   hits, misses, crits, resists   misses has parries, dodges and shadows too. Only whole resists count: the game doesn't tell the partial ones.
--              With 0 in all of them it was absorbed or had no effect, and the averages leave it out
--   damage     what the game said, also when the enemy had less HP left. A swing has the extra damage of its additional effect in it, like Enfire
--   tp         your TP when you used the weaponskill
--   enemies, place   how many enemies this use reached, and which of them this line is. place 1 is the one you aimed at, so count only those to count uses
--   hp         the enemy's HP% just before
--   killed     1 if this killed it
--   over       how much of the damage was more than the enemy had left, about. Only when it killed, and empty if its HP is not known
--   outfit     what you wore, by its id in the outfits file. For weaponskills and abilities at the moment you used them, for the rest when it landed
--   set        the GearSwap set that is most like it. "(2 other)" means two pieces were different
--   buffs      what is on you that changes damage, with the food and the number of each roll if AutoPilot saw it
--   on enemy   the effects AutoPilot knows of on the enemy
--   pet        the name of your pet, if it was your pet
--   enemy id   the game's own number of the enemy, as several can have the same name
local res = require('resources')
local overkill = require('lib/overkill')
local outfits = require('lib/outfits')
local gearlog = require('lib/gearlog')
local status = require('lib/status')
local sums = require('lib/damagesums')
local log = {MOST = 60e6} -- bytes
log.COLUMNS = {'time', 'zone', 'job', 'enemy', 'level', 'kind', 'what', 'uses', 'hits', 'misses', 'crits', 'resists', 'damage', 'tp',
    'enemies', 'place', 'hp', 'killed', 'over', 'outfit', 'set', 'buffs', 'on enemy', 'pet', 'enemy id'}
log.HEAD = table.concat(log.COLUMNS, '\t') .. '\n'

local STRETCH = 5   -- seconds of swings in one line
local HOLD = 1.5    -- seconds a line waits after its last hit, for the news that the enemy died
local TICK = 0.5    -- seconds between two looks at what can be written
local SENT = 5      -- seconds in which a weaponskill or ability you sent should land
local KEEP = 5000   -- lines to keep when the file can't be written

local function set(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
local CRITS = set(67, 353)
local RESISTS = set(85, 284, 653, 654, 655, 656)
local BACK = {[33] = 'Counter', [44] = 'Spikes', [536] = 'Retaliation'} -- what an enemy gets for hitting you
local SPELLS = {[36] = true} -- Elemental Magic always hurts. Of other spells it learns which do

-- The buffs that change your damage, by number. All with "Roll" in their name count too.
local MATTERS = {}
for a, b in ([[1 5 13 33 44-48 51 54-59 61 63-65 68 72-73 79-87 90-91 94-99 119-126 136-142 146-147 156 163-165 175 178-185 190 198-200 213-215
    227-228 251 265 270-275 277-282 288 299-307 309 340-346 351-355 359 365 368-371 375 405-408 410 421-433 435 440-441 443 447 456 460-461
    467-468 472 479-480 483 487 489-491 500-505 507 511-513 519 522-530 542-549 551 553 555 557 559 561 563 569 580-581 583 587 589-596 599
    601-604 612 615 627-628]]):gmatch('(%d+)%-?(%d*)') do
    for id = tonumber(a), tonumber(b) or tonumber(a) do MATTERS[id] = true end
end
for id, b in pairs(res.buffs) do if type(b) == 'table' and b.en and b.en:find('Roll$') then MATTERS[id] = true end end

local FOODS = {}
for _, name in ipairs(require('lib/items').foods) do FOODS[name] = true end

local given                          -- settings and save from AutoPilot.lua
local lines, open = {}, {}           -- what is not written yet, the oldest first, and by what they are, the lines of swings that can still grow
local last = {}                      -- last[enemy id] = {left = its HP before it, blows = {{line, damage}...}}, if yours was the last hit on it
local sent = {}                      -- the last weaponskill or ability you sent: {[what] = {at, gear, tp}}
local hurts = {}                     -- spells and abilities that did damage before
local levels = {}                    -- by the enemy's place in the zone
local food, rolls = nil, {}          -- the last thing you ate, and the number of each roll on you
local pet_id
local looked, checked, wrong, was_on = 0, nil, {}, false

local function clean(text) return (tostring(text):gsub('[%c\127]', ' '):gsub('[\128-\255]', '?')) end
local function number(data, at, size)
    local n = 0
    for i = at + size - 1, at, -1 do n = n * 256 + (data:byte(i) or 0) end
    return n
end

function log.folder() return windower.addon_path .. 'data/damage/' end
function log.path(name, date) return log.folder() .. name .. '_' .. date .. '.tsv' end
function log.on() return given ~= nil and given.settings.damage_log == true and require('lib/parts').on('fighting') end

-- The days there are of someone, the oldest first, and how many bytes each has.
function log.days(name)
    local out = {}
    for _, file in ipairs(windower.dir_exists(log.folder()) and windower.get_dir(log.folder()) or {}) do
        local who, date = file:match('^(%a+)_(%d%d%d%d%-%d%d%-%d%d)%.tsv$')
        if who == name then
            local f = io.open(log.folder() .. file, 'rb')
            out[#out + 1] = {date = date, size = f and f:seek('end') or 0}
            if f then f:close() end
        end
    end
    table.sort(out, function(a, b) return a.date < b.date end)
    return out
end

------------------------------------------------------------------ writing

-- The first line of a day: make room, as all days together have a limit.
local function make_room(name, today)
    local days, size = log.days(name), 0
    for _, d in ipairs(days) do size = size + d.size end
    for _, d in ipairs(days) do
        if size <= log.MOST or d.date == today then return end
        if os.remove(log.path(name, d.date)) then size = size - d.size end
    end
end

local function text_of(line)
    local t = {}
    for i, c in ipairs(log.COLUMNS) do t[i] = clean(line[c] or '') end
    return table.concat(t, '\t') .. '\n'
end

-- Writes these lines, all of one character and day. Returns whether that worked.
local function write(name, date, list)
    windower.create_dir(windower.addon_path .. 'data/damage')
    if checked ~= name .. date then
        make_room(name, date)
        checked = name .. date
    end
    local f = io.open(log.path(name, date), 'ab')
    if not f then return false end
    local fresh = f:seek('end') == 0
    if fresh then f:write(log.HEAD) end
    local ok = f:write(table.concat(list))
    f:close()
    sums.news(name, date, fresh)
    return ok and true or false
end

-- Writes what is ready, or everything there is. One that is not ready holds up the ones after it, so the file stays in order.
function log.save(now, all)
    if #lines == 0 then return end
    local later, groups, order = {}, {}, {}
    for _, l in ipairs(lines) do
        if #later == 0 and (all or now >= l.ready or now < l.at) then
            if l.key and open[l.key] == l then open[l.key] = nil end
            local key = l.owner .. '\t' .. l.time:sub(1, 10)
            if not groups[key] then groups[key], order[#order + 1] = {}, key end
            table.insert(groups[key], l)
        else later[#later + 1] = l end
    end
    for _, key in ipairs(order) do
        local name, date = key:match('^(.-)\t(.*)$')
        local texts = {}
        for i, l in ipairs(groups[key]) do texts[i] = text_of(l) end
        if not write(name, date, texts) then for i, l in ipairs(groups[key]) do if #later < KEEP then table.insert(later, i, l) end end end
    end
    lines = later
end

------------------------------------------------------------------ what is on you and on the enemy

local function list_of(count)
    local out = {}
    for name, n in pairs(count) do out[#out + 1] = n > 1 and name .. ' x' .. n or name end
    table.sort(out)
    return table.concat(out, ', ')
end

local function buffs_of(player)
    local count, eaten, on = {}, false, {}
    for _, id in ipairs(player.buffs or {}) do
        local name = MATTERS[id] and res.buffs[id] and res.buffs[id].en
        if name then
            on[name] = true
            if id == 251 then eaten, name = true, food and 'Food: ' .. food or name
            elseif rolls[name] then name = name .. ' ' .. rolls[name] end
            count[name] = (count[name] or 0) + 1
        end
    end
    if not eaten then food = nil end
    for name in pairs(rolls) do if not on[name] then rolls[name] = nil end end
    return list_of(count)
end

local function effects_on(id, now)
    local count = {}
    for buff in pairs(status.of(id, now)) do if res.buffs[buff] then count[res.buffs[buff].en] = 1 end end
    return list_of(count)
end

------------------------------------------------------------------ what happens

-- Everything about this moment that each line of it has.
local function moment(player, now, gear, what, first)
    local zone = res.zones[(windower.ffxi.get_info() or {}).zone or 0]
    local id = outfits.id(player.name, gear)
    return {now = now, owner = player.name, time = os.date('%Y-%m-%d %H:%M:%S'), zone = zone and zone.en or '', outfit = id,
        job = player.main_job .. (player.main_job_level or '') .. (player.sub_job and '/' .. player.sub_job .. (player.sub_job_level or '') or ''),
        set = outfits.set_name(id, what, first, require('lib/gearswap').sets()), buffs = buffs_of(player)}
end

-- An enemy that can be hurt, or nil.
local function enemy(id)
    local mob = windower.ffxi.get_mob_by_id(id)
    return mob and mob.spawn_type == 16 and mob.name and (mob.hpp or 0) > 0 and mob or nil
end

local function line(m, mob, kind, what, numbers)
    local l = {at = m.now, ready = m.now + HOLD, owner = m.owner, time = m.time, zone = m.zone, job = m.job, enemy = mob.name, level = levels[mob.index],
        kind = kind, what = what, uses = 1, hits = 0, misses = 0, crits = 0, resists = 0, damage = 0, enemies = 1, place = 1,
        hp = overkill.hpp(mob.id) or mob.hpp, outfit = m.outfit, set = m.set, buffs = m.buffs, ['on enemy'] = effects_on(mob.id, m.now), pet = m.pet, ['enemy id'] = mob.id}
    for k, v in pairs(numbers or {}) do l[k] = v end
    return l
end
local function keep(l)
    lines[#lines + 1] = l
    if #lines > KEEP then table.remove(lines, 1) end
    return l
end

-- One more round of swings or shots: it goes in the line that is open for the same thing, or starts one.
local function add_round(m, mob, kind, what, o)
    local l = line(m, mob, kind, what, o)
    l.ready = l.at + STRETCH
    l.key = table.concat({kind, what, mob.id, m.outfit, m.buffs, l['on enemy'], m.job}, '\t')
    local old = open[l.key]
    if not old or m.now - old.at > STRETCH or m.now < old.at then
        open[l.key] = keep(l)
        return l
    end
    for _, c in ipairs({'uses', 'hits', 'misses', 'crits', 'resists', 'damage'}) do old[c] = old[c] + l[c] end
    old.ready = math.max(old.ready, m.now + HOLD)
    return old
end

-- What one target got, with the critical hits and resists that lib/diary.lua doesn't count.
local function outcome(t)
    local o = require('lib/diary').outcome(t)
    local out = {damage = o.damage, hits = o.hits, misses = o.misses, crits = 0, resists = 0}
    for _, hit in ipairs(t.actions or {}) do
        if CRITS[hit.message] then out.crits = out.crits + 1 end
        if RESISTS[hit.message] then out.resists = out.resists + 1 end
    end
    return out, o.chain, o.chained or 0
end

local bursts = {} -- bursts[message] = whether it says Magic Burst
local function is_burst(t)
    for _, hit in ipairs(t.actions or {}) do
        local id = hit.message or 0
        if bursts[id] == nil then bursts[id] = res.action_messages[id] ~= nil and res.action_messages[id].en:find('Magic Burst', 1, true) ~= nil end
        if bursts[id] then return true end
    end
    return false
end

-- Someone hit it: your blow is the last one only until somebody else's.
local function blow(id, list)
    if not list then last[id] = nil return end
    last[id] = {left = overkill.left(id), blows = list}
end

-- One use of something on one or more enemies. gear: what you wore for it. first: the kind of set it uses. numbers: what else is known.
local function used(a, m, kind, chain_kind, what, numbers)
    local place = 0
    for _, t in ipairs(a.targets) do
        local mob = enemy(t.id)
        if mob then
            local o, chain, chained = outcome(t)
            place = place + 1
            for k, v in pairs(numbers or {}) do o[k] = v end
            o.place, o.enemies = place, 0
            local name = is_burst(t) and (kind == 'spell' and 'burst' or kind == 'pet move' and 'pet burst') or kind
            m.lines[place] = keep(line(m, mob, name, what, o))
            local blows = {{m.lines[place], o.damage}}
            if chain then blows[2] = {keep(line(m, mob, chain_kind, chain, {hits = 1, damage = chained})), chained} end
            if o.damage + chained > 0 then blow(mob.id, blows) end
        end
    end
    for _, l in ipairs(m.lines) do l.enemies = place end
end

-- Whether this did damage or could have: a debuff that is resisted is not for this log.
local function does_damage(a, name, always)
    local tried = false
    for _, t in ipairs(a.targets) do
        local o, _, chained = outcome(t)
        if o.damage + chained > 0 and enemy(t.id) then hurts[name] = true return true end
        tried = tried or o.misses + o.resists > 0
    end
    return tried and (always or hurts[name] or false)
end

local function sent_gear(kind, id, now)
    local s = sent[kind .. id]
    sent[kind .. id] = nil
    if s and now - s.at < SENT and now >= s.at then return s.gear, s.tp end
    return outfits.now()
end

-- Something you did. The categories of the game: 1 swings, 2 shots, 3 a weaponskill or a Jump, 4 a spell, 5 an item, and 6, 14 and 15 abilities.
local function mine(a, player, now)
    local c = a.category
    if c == 1 or c == 2 then
        local t = a.targets[1]
        local mob, o = enemy(t.id), nil
        if not mob then return end
        local chain, chained
        o, chain, chained = outcome(t)
        if o.hits + o.misses == 0 then return end
        local m = moment(player, now, outfits.now(), '', c == 1 and 'OffenseMode' or 'Midcast.RA')
        local l = add_round(m, mob, c == 1 and 'melee' or 'ranged', '', o)
        local blows = {{l, o.damage}}
        if chain then blows[2] = {keep(line(m, mob, 'skillchain', chain, {hits = 1, damage = chained})), chained} end
        if o.damage + chained > 0 then blow(mob.id, blows) end
    elseif c == 3 and not require('lib/diary').is_ability(a) then
        local ws = res.weapon_skills[a.param]
        if not ws then return end
        local gear, tp = sent_gear('ws', a.param, now)
        local m = moment(player, now, gear, ws.en, 'WS')
        m.lines = {}
        used(a, m, 'weaponskill', 'skillchain', ws.en, {tp = tp})
    elseif c == 3 or c == 6 or c == 14 or c == 15 then
        local ja = res.job_abilities[a.param]
        if not ja or not does_damage(a, ja.en, ja.en:find('Jump', 1, true) or ja.type == 'CorsairShot') then return end
        local m = moment(player, now, (sent_gear('ja', a.param, now)), ja.en, 'JA')
        m.lines = {}
        used(a, m, 'ability', 'skillchain', ja.en)
    elseif c == 4 then
        local sp = res.spells[a.param]
        if not sp or not does_damage(a, sp.en, SPELLS[sp.skill] and not sp.status) then return end
        local m = moment(player, now, outfits.now(), sp.en, 'Midcast')
        m.lines = {}
        used(a, m, 'spell', 'skillchain', sp.en)
    elseif c == 5 then
        local item = res.items[a.param]
        if item and FOODS[item.en] then food = item.en end
    end
end

local function pets(a, player, pet, now)
    local c = a.category
    if c ~= 1 and c ~= 2 and c ~= 3 and c ~= 4 and c ~= 11 and c ~= 13 then return end
    local t = a.targets[1]
    if c == 1 or c == 2 then
        local mob, o = enemy(t.id), outcome(t)
        if not mob or o.hits + o.misses == 0 then return end
        local m = moment(player, now, outfits.now(), '', 'Idle.Pet')
        m.pet = pet.name
        local l = add_round(m, mob, c == 1 and 'pet melee' or 'pet ranged', '', o)
        if o.damage > 0 then blow(mob.id, {{l, o.damage}}) end
        return
    end
    local x = c == 13 and res.job_abilities[a.param] or c == 4 and res.spells[a.param] or c == 11 and res.monster_abilities[a.param]
        or c == 3 and (a.param > 255 and res.monster_abilities[a.param] or res.weapon_skills[a.param])
    if not x or not does_damage(a, x.en) then return end
    local m = moment(player, now, outfits.now(), x.en, c == 13 and 'Midcast' or 'Pet_Midcast')
    m.lines, m.pet = {}, pet.name
    used(a, m, 'pet move', 'pet skillchain', x.en)
end

-- An enemy hit you, and got something back.
local function hit_back(a, player, now)
    local mob, m
    for _, t in ipairs(a.targets) do
        for _, hit in ipairs(t.id == player.id and t.actions or {}) do
            if hit.has_spike_effect and BACK[hit.spike_effect_message] and (hit.spike_effect_param or 0) > 0 then
                mob = mob or enemy(a.actor_id)
                if not mob then return end
                m = m or moment(player, now, outfits.now(), '', 'OffenseMode')
                local l = add_round(m, mob, 'counter', BACK[hit.spike_effect_message], {hits = 1, damage = hit.spike_effect_param})
                blow(mob.id, {{l, hit.spike_effect_param}})
            end
        end
    end
end

local function action(a, player, now)
    if a.category == 6 then -- a Corsair's roll that reached you. Only its number is kept
        local ja = res.job_abilities[a.param]
        for _, t in ipairs(ja and ja.type == 'CorsairRoll' and a.targets or {}) do
            if t.id == player.id and t.actions and t.actions[1] then rolls[ja.en] = t.actions[1].param end
        end
    end
    if a.actor_id == player.id then return mine(a, player, now) end
    if pet_id and a.actor_id == pet_id then
        local pet = windower.ffxi.get_mob_by_target('pet')
        if pet and pet.id == pet_id then return pets(a, player, pet, now) end
    end
    hit_back(a, player, now)
    if next(last) then
        for _, t in ipairs(a.targets) do
            if last[t.id] then
                local o = require('lib/diary').outcome(t)
                if o.damage + (o.chained or 0) > 0 then blow(t.id) end
            end
        end
    end
end

-- A mistake in here must never stop anything else. It goes on the Logs page, once.
local function guard(fn, ...)
    local ok, problem = pcall(fn, ...)
    if ok or wrong[problem] then return end
    wrong[problem] = true
    require('lib/logbook').write(1, 'damage', 'Mistake in the damage log: ' .. tostring(problem))
end

-- Every action in battle, by anyone. Before lib/overkill.lua hears it, as the HP the enemy had left is from before this hit.
function log.seen(a, player, now)
    if log.on() then guard(action, a, player, now) end
end

-- It died: the line of the last hit says so, if that was yours.
function log.died(id)
    local mob = windower.ffxi.get_mob_by_id(id)
    if mob and mob.index then levels[mob.index] = nil end -- the next one there can have another
    local x = last[id]
    last[id] = nil
    if not x then return end
    local left = x.left
    for i, b in ipairs(x.blows) do
        local l, damage = b[1], b[2]
        if left and left <= 0 then l.over = (l.over or 0) + damage -- a skillchain on one that was dead already
        elseif not left then if i == #x.blows then l.killed = 1 end
        else
            if damage >= left or i == #x.blows then l.killed, l.over = 1, math.floor(math.max(0, damage - left) + 0.5) end
            left = left - damage
        end
    end
end

------------------------------------------------------------------ listening

-- What it knew is old: you logged out, or it was off and missed what happened.
local function forget()
    open, last, sent, food, rolls, levels = {}, {}, {}, nil, {}, {}
    outfits.forget()
    gearlog.forget()
end

local NEWS = set(0x050, 0x01D, 0x01E, 0x01F, 0x020, 0x0F4, 0x029, 0x00A) -- the packets it reads
function log.incoming(id, data, now)
    local place, where = outfits.incoming(id, data, now)
    if place then gearlog.on(place, where, now) end
    if id == 0x0F4 then levels[number(data, 5, 2)] = data:byte(7) -- a wide scan
    elseif id == 0x029 then -- what /check says
        local message, level = number(data, 25, 2) % 32768, number(data, 13, 4)
        if message >= 170 and message <= 178 and level > 0 and level < 256 then levels[number(data, 23, 2)] = level end
    elseif id == 0x00A then levels, last, sent = {}, {}, {} end -- another zone, with other enemies
end

function log.outgoing(id, data, now)
    local player = windower.ffxi.get_player()
    outfits.outgoing(id, data, now, player and function(place, where) gearlog.asked(place, where, now, player) end)
    if id ~= 0x01A then return end
    local category, what = number(data, 11, 2), number(data, 13, 2)
    if category ~= 7 and category ~= 9 then return end
    if player then sent[(category == 7 and 'ws' or 'ja') .. what] = {at = now, gear = outfits.asked(now), tp = player.vitals.tp} end
end

function log.look(now)
    if now - looked < TICK and now >= looked then return end
    looked = now
    local on = log.on()
    log.save(now, not on)
    if was_on and not on then forget() end
    was_on = on
    if not on then return end
    local player = windower.ffxi.get_player()
    if not player then return end
    outfits.look(now)
    gearlog.look(player.name, now, require('lib/gearswap').sets(), given.gear_mode and given.gear_mode() or '')
    pet_id = (windower.ffxi.get_mob_by_target('pet') or {}).id
    sums.look(player.name, now)
end

-- You log out, or the addon stops.
function log.stop()
    log.save(0, true)
    sums.save()
    checked = nil
    forget()
end

-- given: settings, and save() for them.
function log.listen(g)
    given = g
    local function on(event, fn) windower.register_event(event, function(...) guard(fn, ...) end) end
    on('prerender', function() log.look(os.clock()) end)
    on('incoming chunk', function(id, data, _, injected) if NEWS[id] and not injected and log.on() then log.incoming(id, data, os.clock()) end end)
    on('outgoing chunk', function(id, data) if (id == 0x050 or id == 0x051 or id == 0x01A) and log.on() then log.outgoing(id, data, os.clock()) end end)
    on('logout', log.stop)
    on('unload', log.stop)
end

------------------------------------------------------------------ for you

-- //ap damagelog ... say(text) writes in chat.
function log.command(args, say)
    local word, player = (args[2] or ''):lower(), windower.ffxi.get_player()
    if word == 'on' or word == 'off' then
        given.settings.damage_log = word == 'on'
        given.save()
        return say('Damage log ' .. (word == 'on' and 'ON, in data/damage' or 'OFF. What is there stays'))
    end
    if not player then return say('Log in first') end
    log.save(os.clock(), true)
    sums.catch_up(player.name)
    if word ~= '' then return sums.tell(player.name, player.main_job, table.concat(args, ' ', 2), say) end
    local days, size = log.days(player.name), 0
    for _, d in ipairs(days) do size = size + d.size end
    say(('Damage log %s: %d %s, %.1f MB in data/damage'):format(log.on() and 'ON' or 'OFF', #days, #days == 1 and 'day' or 'days', size / 1e6))
    sums.tell(player.name, player.main_job, nil, say)
end

-- For the page: the averages of one job, or of the one you are on.
function log.page(body, player)
    if not player then return nil, 'Log in to a character first' end
    if body ~= '' and not body:match('^%u%u%u$') then return nil, 'Ask for a job, like WAR' end
    local out = sums.state(player.name, body ~= '' and body or player.main_job)
    out.on = log.on()
    return out
end

return log
