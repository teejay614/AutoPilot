-- Songs, rolls, geomancy, runes and taking buffs off the enemy. It only decides. AutoPilot.lua reads the game and acts.
-- roles.look adds what these need to the snapshot: s.count[buff] = how many of it are on you, s.lasts[buff] = seconds left on each of them,
-- s.pet = your luopan or automaton, and the recasts of the abilities they use.
local magic = require('lib/magic')
local families = require('lib/families')
local spells = require('lib/spells')
local lasts = require('lib/lasts')
local unpack = unpack or table.unpack
local roles = {sung = {}, solo = {}, used = {}, was = {}}
magic.roles = roles

local NEAR = 10 -- yalms a song reaches around you
local NITRO = {'Nightingale', 'Troubadour'}
local NIGHTINGALE, TROUBADOUR, MARCATO, SOUL_VOICE, CLARION, PIANISSIMO = 347, 348, 231, 52, 499, 409
local DOUBLE_UP, BUST, SNAKE_EYE, CROOKED = 308, 309, 357, 601
local COLURE, ENTRUST, BLAZE, DEMATERIALIZE, BOLSTER = 612, 584, 569, 518, 513
local ROLL_REACH = 8
local BOLTERS = "Bolter's Roll"
local SOON = 6 -- seconds of recast that geomancy holds your buffs and debuffs for
local USES = {'Nightingale', 'Troubadour', 'Marcato', 'Clarion Call', 'Pianissimo', 'Double-Up', 'Snake Eye', 'Fold', 'Crooked Cards', 'Full Circle', 'Entrust', 'Blaze of Glory', 'Dematerialize',
    'Life Cycle', 'Ecliptic Attrition', 'Radial Arcana', 'Bolster'}
roles.SHOTS = {'Fire', 'Ice', 'Wind', 'Earth', 'Thunder', 'Water', 'Light', 'Dark'}
for name in pairs(spells.rolls) do USES[#USES + 1] = name end
for name in pairs(spells.runes) do USES[#USES + 1] = name end
for _, e in ipairs(roles.SHOTS) do USES[#USES + 1] = e .. ' Shot' end
local SONG_BUFFS = {}
for _, b in pairs(spells.songs) do SONG_BUFFS[b] = true end
local DISPELS = {}
for _, n in ipairs(spells.dispels) do DISPELS[n] = true end

-- What enemies put on themselves that Dispel can take off.
local TAKES_OFF = {}
for _, b in ipairs({33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 68, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 116, 173, 190, 191, 227, 228, 265, 277, 278, 279, 280, 281, 282, 288, 289, 290, 432}) do TAKES_OFF[b] = true end

local function ready(s, key) return magic.ready(s, key) end
-- Can this ability be used now?
local function can(s, name) return not s.no_ja and s.have[name] and (s.recast[name] or 0) <= 0 and ready(s, name) end
-- Just used, and the game hasn't shown its buff yet. Casting now would go without it.
local function coming(s, name, buff) return not s.buffs[buff] and s.now - (roles.used[name] or -10) < 3 end
local function ja(name, text, more)
    local a = {kind = 'ja', name = name}
    for k, v in pairs(more or {}) do a[k] = v end
    return a, text or 'Using ' .. name
end
local function cast(name, target, who, key, why, more)
    local a = {kind = 'spell', name = name, target = target, who = who, key = key, why = why, role = true}
    for k, v in pairs(more or {}) do a[k] = v end
    return a
end
local function named(s, name)
    for _, m in ipairs(s.members) do if m.name:lower() == name:lower() then return m end end
end
local function me(s) return named(s, s.player.name) or s.members[1] end

------------------------------------------------------------------ reading the game

-- Packet 0x063, kind 9: your own buffs and when each one ends, in sixtieths of a second since a fixed moment. The counter starts over every 828 days.
local EPOCH, AROUND = 1009810800, 2 ^ 32 / 60
local ends = {} -- {buff, the time of day it ends}
function roles.timers(data, clock)
    if data:byte(5) ~= 9 or #data < 0xC8 then return end
    local function number(at, size)
        local n = 0
        for i = at + size - 1, at, -1 do n = n * 256 + data:byte(i) end
        return n
    end
    ends = {}
    for i = 0, 31 do
        local buff, time = number(0x09 + i * 2, 2), number(0x49 + i * 4, 4)
        if buff ~= 0 and buff ~= 255 then
            local left = (time / 60 - (clock - EPOCH)) % AROUND
            if left > AROUND / 2 then left = left - AROUND end
            if left > -30 and left < 36000 then ends[#ends + 1] = {buff = buff, at = clock + left} end
        end
    end
end

function roles.look(s, player, recasts, abilities, pet, clock)
    s.count, s.lasts = {}, {}
    for _, b in ipairs(player.buffs) do s.count[b] = (s.count[b] or 0) + 1 end
    for _, e in ipairs(ends) do
        if s.count[e.buff] then
            s.lasts[e.buff] = s.lasts[e.buff] or {}
            table.insert(s.lasts[e.buff], e.at - clock)
        end
    end
    for _, name in ipairs(USES) do
        local a = abilities[name]
        if a then
            local left = recasts[a.recast_id] or 0
            if left > 0 and roles.was[name] == 0 then roles.used[name] = s.now end
            s.recast[name], roles.was[name] = left, left
        end
    end
    s.pet = pet and pet.hpp and pet.hpp > 0 and {id = pet.id, name = pet.name, hpp = pet.hpp, x = pet.x, y = pet.y, far = math.sqrt(pet.distance or 0), status = pet.status} or nil
    if s.buffs[TROUBADOUR] then roles.nitro = roles.nitro or s.now else roles.nitro = nil end
    if s.buffs[BOLSTER] then roles.bolster = roles.bolster or s.now else roles.bolster = nil end
    if not s.pet then roles.luopan = nil end
    roles.bolters = s.buffs[spells.rolls[BOLTERS].status] ~= nil and s.buffs[spells.rolls[BOLTERS].status] ~= false
    if not roles.bolters then roles.over = nil end
    if not s.buffs[COLURE] then roles.indi = nil end
    -- Between two rolls the game takes a moment to show that you can double up.
    if roles.rolled and not s.buffs[DOUBLE_UP] and s.now - roles.rolled.at > 2 then roles.rolled = nil end
    -- How long your songs last, seen a moment after one lands.
    local last = roles.last
    if last and not last.seen and s.now - last.at > 3 then
        last.seen = true
        for _, left in ipairs(s.lasts[spells.songs[last.name]] or {}) do
            local whole = left + s.now - last.at
            if whole > 60 then roles.length = math.max(last.seen == true and 0 or last.seen, whole) / (last.nitro and 2 or 1) last.seen = whole end
        end
    end
end
function roles.clear() roles.sung, roles.solo, roles.last, roles.rolled, roles.indi, roles.luopan, roles.room, roles.no_dummy = {}, {}, nil, nil, nil, nil, nil, nil end

-- A spell of ours went off.
function roles.landed(action, name, now, backoff, nothing)
    if action.song then
        local nitro = roles.nitro ~= nil
        if action.solo then roles.solo[action.solo] = now + (roles.length or 120) * (nitro and 2 or 1) - 10
        else roles.sung[name], roles.last = now, {name = name, at = now, nitro = nitro, dummy = action.dummy, before = action.before} end
        backoff[action.key] = now + 3
    elseif action.indi then
        roles.indi = name
        backoff[action.key] = now + 5
    elseif action.entrust then backoff[action.key] = now + 30
    elseif action.luopan then
        roles.luopan = {name = name, on = action.on, at = now}
        backoff[action.key] = now + 5
    elseif action.dispel then backoff[action.key] = now + (nothing and 20 or 2) end
end

-- A spell you cast yourself. A luopan you put out by hand counts too, and stays even if it is not the one you picked.
function roles.by_hand(sp, on, now)
    if sp and sp.en:match('^Geo%-') then roles.luopan = {name = sp.en, on = on, at = now, hand = true} end
end

-- A roll of ours, or a double-up. The game gives the total, and 12 for a bust.
function roles.rolling(id, total, now)
    for name, r in pairs(spells.rolls) do if r.id == id then roles.rolled = {name = name, total = total, at = now} end end
    return roles.rolled
end

------------------------------------------------------------------ songs

local function song(name, m, why, more)
    more.song = true
    return cast(name, m.target, more.solo and m.name or 'your party', 'song:' .. (more.solo or name), why, more)
end

-- How many songs can be on at once, and which ones you want, in your order.
local function wanted_songs(s, c)
    local most = c.count + (s.buffs[CLARION] and 1 or 0)
    if roles.room and s.now < roles.room.till then most = math.min(most, roles.room.n) end
    local out = {}
    for _, name in ipairs(c.list) do if #out < most and s.spells[name] then out[#out + 1] = name end end
    return out, most
end

-- The ones that are missing or nearly over.
local function due_songs(s, c, want)
    local due, by = {}, {}
    for _, name in ipairs(want) do
        local b = spells.songs[name]
        by[b] = by[b] or {}
        table.insert(by[b], name)
    end
    local missing = {}
    for b, names in pairs(by) do
        local on, fading = s.count[b] or 0, 0
        for _, left in ipairs(s.lasts[b] or {}) do if left < c.renew then fading = fading + 1 end end
        local gone = math.max(0, #names - math.max(0, on - fading))
        local oldest = {}
        for i, n in ipairs(names) do oldest[i] = n end
        table.sort(oldest, function(x, y) local i, j = roles.sung[x] or 0, roles.sung[y] or 0 if i ~= j then return i < j end return x < y end)
        for i, n in ipairs(oldest) do
            local at = roles.sung[n]
            if i <= gone or not at or roles.nitro and at < roles.nitro then missing[n] = true end
        end
        if c.others and not next(missing) then -- someone who came too late
            for _, m in ipairs(s.members) do
                if not m.me and not m.trust and not m.ally and m.hpp > 0 and magic.apart(m, me(s)) <= NEAR and not m.status[b] and s.now - (roles.sung[names[1]] or 0) > 60 then missing[names[1]] = true end
            end
        end
    end
    for _, name in ipairs(want) do if missing[name] then due[#due + 1] = name end end
    return due
end

function roles.sing(s, p)
    local c = p.magic.songs
    if not c.on or c.fight and not s.fighting then return end
    if not magic.best(s, c.list) and not c.solo[1] then return end
    local self = me(s)
    if not self then return end
    local why = magic.stopped(s)
    local want = wanted_songs(s, c)
    -- A song of ours pushed another one off: fewer fit than you asked for.
    local last, all, recent = roles.last, 0, 0
    for b in pairs(SONG_BUFFS) do all = all + (s.count[b] or 0) end
    if last and not last.dummy and not last.checked and s.now - last.at > 2 then
        last.checked = true
        for _, n in ipairs(want) do if roles.sung[n] and s.now - roles.sung[n] < 90 then recent = recent + 1 end end
        if recent > all and all > 0 then
            roles.room = {n = all, till = s.now + 1800}
            return nil, ('Only %d songs fit, so it leaves out the last ones for a while'):format(all)
        end
    elseif last and last.dummy and not last.checked and s.now - last.at > 2 then
        last.checked = true
        if all <= last.before then roles.no_dummy = s.now + 1800 end -- it made no extra room: wrong instrument
    end

    local due = due_songs(s, c, want)
    if s.buffs[PIANISSIMO] or not due[1] then
        for _, x in ipairs(c.solo) do
            local key, m = x.name .. '|' .. x.who:lower(), named(s, x.who)
            if m and not m.me and m.hpp > 0 and m.far <= magic.REACH and s.spells[x.name] and s.now > (roles.solo[key] or 0) and ready(s, 'song:' .. key) then
                if why then return nil, "Can't sing, " .. why end
                if magic.usable(s, x.name) then
                    if not s.buffs[PIANISSIMO] then
                        if can(s, 'Pianissimo') then return ja('Pianissimo', 'Using Pianissimo before ' .. x.name) end
                    else return song(x.name, m, 'song', {solo = key}) end
                end
            end
        end
    end
    if not due[1] then return end
    if why then return nil, "Can't sing, " .. why end
    local together, wait = magic.gathered(s, p, 'songs', NEAR)
    if not together then return nil, wait .. ' to sing' end
    if c.nitro and (coming(s, NITRO[1], NIGHTINGALE) or coming(s, NITRO[2], TROUBADOUR)) or c.clarion and coming(s, 'Clarion Call', CLARION) or c.marcato and coming(s, 'Marcato', MARCATO) and not s.buffs[SOUL_VOICE] then return end
    if c.nitro and #due > 1 and not s.moving then
        if c.clarion and #c.list > #want and not s.buffs[CLARION] and can(s, 'Clarion Call') then return ja('Clarion Call') end
        -- Both together or not at all, because they share the moment.
        if not s.buffs[TROUBADOUR] and can(s, NITRO[2]) and (s.buffs[NIGHTINGALE] or can(s, NITRO[1])) then
            return ja(s.buffs[NIGHTINGALE] and NITRO[2] or NITRO[1])
        end
    end
    -- More songs than your instrument holds: short ones sung with the other instrument open the extra places, and the real ones take them over.
    if all >= c.base and all < #want and c.dummies[1] and s.now > (roles.no_dummy or 0) then
        for _, name in ipairs(c.dummies) do
            if not s.buffs[spells.songs[name]] and magic.usable(s, name) and ready(s, 'song:' .. name) then return song(name, self, 'to make room', {dummy = true, before = all}) end
        end
    end
    for _, name in ipairs(due) do
        if magic.usable(s, name) and ready(s, 'song:' .. name) then
            if c.marcato and name == want[1] and not s.buffs[SOUL_VOICE] and not s.buffs[MARCATO] and not s.moving and can(s, 'Marcato') then return ja('Marcato', 'Using Marcato before ' .. name) end
            return song(name, self, 'song', {})
        end
    end
end

------------------------------------------------------------------ rolls

-- Do you have this roll? Some versions of the game list don't name each one.
local function has_roll(s, name)
    if s.have[name] then return true end
    if not s.have['Phantom Roll'] then return false end
    for n in pairs(spells.rolls) do if s.have[n] then return false end end
    return true
end

function roles.roll(s, p)
    local c = p.magic.rolls
    if not c.on or s.no_ja or c.fight and not s.fighting or s.buffs[magic.INVISIBLE] and not s.fighting then return end
    local main = s.player.main_job == 'COR'
    if not main and s.player.sub_job ~= 'COR' then return end
    local now = roles.rolled
    if now and s.buffs[DOUBLE_UP] and s.have['Double-Up'] then
        local r, total = spells.rolls[now.name], now.total
        if total < 11 and total ~= r.lucky then
            local text = ('%s is at %d'):format(now.name, total)
            if s.buffs[SNAKE_EYE] then
                if can(s, 'Double-Up') then return ja('Double-Up', text .. ', doubling up') end
                return nil, text .. ', waiting to double up'
            end
            -- Snake Eye makes the next one a 1.
            if c.snake and (total == 10 or total + 1 == r.lucky or total == r.unlucky) and can(s, 'Snake Eye') then return ja('Snake Eye', text .. ', using Snake Eye') end
            if total <= c.upto or total == r.unlucky and total <= 7 then
                if can(s, 'Double-Up') then return ja('Double-Up', text .. ', doubling up') end
                return nil, text .. ', waiting to double up'
            end
        end
    end
    if s.buffs[BUST] and c.fold and can(s, 'Fold') then return ja('Fold', 'Using Fold after a bust') end
    local most, on = main and 2 or 1, s.count[BUST] or 0
    for i = 1, math.min(most, #c.list) do if s.buffs[spells.rolls[c.list[i]].status] then on = on + 1 end end
    if on >= most then return end
    -- Bolter's Roll is for getting around, so nothing takes its place until you engage, or stand still in a fight.
    if roles.bolters and not roles.over and not s.drawn and not (s.fighting and not s.moving) then
        local listed = false
        for i = 1, math.min(most, #c.list) do listed = listed or c.list[i] == BOLTERS end
        if not listed then return nil, "Keeping Bolter's Roll until you engage, or type //ap roll now" end
    end
    for i = 1, math.min(most, #c.list) do
        local name = c.list[i]
        if not s.buffs[spells.rolls[name].status] and has_roll(s, name) and ready(s, name) then
            for _, n in ipairs(c.who) do
                local m = named(s, n)
                if m and (m.hpp == 0 or magic.apart(m, me(s)) > ROLL_REACH) then return nil, ('Rolling once %s is close to you'):format(n) end
            end
            if (s.recast[name] or 0) > 0 then return end
            local together, wait = magic.gathered(s, p, 'rolls', ROLL_REACH)
            if not together then return nil, wait .. ' to roll' end
            if c.crooked and i == 1 and coming(s, 'Crooked Cards', CROOKED) then return end
            if c.crooked and i == 1 and not s.buffs[CROOKED] and can(s, 'Crooked Cards') then return ja('Crooked Cards', 'Using Crooked Cards before ' .. name) end
            return ja(name)
        end
    end
end

-- Quick Draw, with the element you picked.
function roles.shoot(s, p)
    local c = p.magic.rolls
    if not c.on or c.shot == '' or not s.engaged or not s.target or s.distance > 18 then return end
    local name = c.shot .. ' Shot'
    if can(s, name) then return ja(name, 'Using ' .. name, {enemy = true}) end
end

------------------------------------------------------------------ geomancy

-- Who a Geo spell for your party goes on: the one you picked, or you.
local function geo_spot(s, g) return g.geo_to ~= '' and named(s, g.geo_to) or g.geo_to == '' and me(s) or nil end

-- The third thing it returns is true when the next step is only moments away, so a buff or debuff doesn't slip in between.
function roles.geomancy(s, p, held)
    local g = p.magic.geo
    if not g.on or s.player.main_job ~= 'GEO' and s.player.sub_job ~= 'GEO' or g.fight and not s.fighting or g.engaged and not s.engaged then return end
    local self, foe, why = me(s), s.foe, magic.stopped(s)
    if not self then return end
    local waiting
    local function try(name, target, who, key, text, more)
        if not ready(s, key) then return end
        if why then waiting = waiting or "Can't cast " .. name .. ', ' .. why return end
        if not magic.usable(s, name) then waiting = waiting or s.spells[name] and s.mp < s.spells[name].cost and 'No MP for ' .. name or nil return end
        return cast(name, target, who, key, text, more)
    end

    local function soon(name, key) -- only its recast is in the way, and not for long
        local sp = s.spells[name]
        return sp and not why and ready(s, key) and sp.recast > 0 and sp.recast <= SOON and s.mp >= sp.cost
    end

    -- Bolster goes first: it makes the Indi you have up stronger, but not a luopan that is already out.
    if s.fighting then
        if coming(s, 'Bolster', BOLSTER) then return nil, nil, true end
        for _, a in ipairs(p.abilities) do
            if a.name == 'Bolster' and a.on and not s.buffs[BOLSTER] and not roles.saved(a, s) and can(s, 'Bolster') then return ja('Bolster', 'Using Bolster for your geomancy') end
        end
    end

    -- Your luopan
    local geo = g.geo ~= '' and 'Geo-' .. g.geo or nil
    if geo and not s.spells[geo] then geo = nil end
    local against, out = geo and spells.geo[g.geo], roles.luopan
    local spot = geo and (against and foe or not against and geo_spot(s, g)) or nil
    if s.pet and geo then
        if can(s, 'Full Circle') and g.circle and s.fighting and spot and (not out or s.now - out.at > 5) then
            -- Too far from where it helps, or it is a different one than you picked.
            local gap = spot.x and magic.apart(s.pet, spot) - (against and spot.body or 0) or 0
            if gap > g.circle_at or out and out.name ~= geo and not out.hand then return ja('Full Circle', gap > g.circle_at and 'Your luopan is too far away, using Full Circle' or 'Changing your luopan, using Full Circle') end
        end
        -- Put out before Bolster, so without it. Only if the new one can go out right away, and has a while left to use it.
        if g.circle and s.fighting and spot and out and out.name == geo and roles.bolster and out.at < roles.bolster and s.now - roles.bolster < 120 and can(s, 'Full Circle')
            and not s.moving and not why and magic.usable(s, geo) and (against and foe.far or spot.far) <= magic.REACH
            and (against and not held.attack and foe.hpp >= g.hpp or not against and not held.buffs) then
            return ja('Full Circle', 'Placing your luopan again for Bolster, using Full Circle')
        end
        if g.arcana and s.mpp < g.arcana_at and can(s, 'Radial Arcana') then return ja('Radial Arcana', 'Using Radial Arcana for MP') end
        if s.fighting then
            if g.dematerialize and out and s.now - out.at < 30 and not s.buffs[DEMATERIALIZE] and can(s, 'Dematerialize') then return ja('Dematerialize') end
            if g.cycle and s.pet.hpp < g.cycle_at and s.hpp > 60 and can(s, 'Life Cycle') then return ja('Life Cycle', 'Giving your luopan HP with Life Cycle') end
            if g.ecliptic and not s.buffs[BOLSTER] and s.pet.hpp >= 75 and out and not out.ecliptic and can(s, 'Ecliptic Attrition') then
                out.ecliptic = true
                return ja('Ecliptic Attrition')
            end
        end
    end

    -- Yours first, then the luopan, then Entrust.
    local indi = g.indi ~= '' and 'Indi-' .. g.indi or nil
    local left = s.lasts[COLURE] and math.max(unpack(s.lasts[COLURE]))
    if indi and s.spells[indi] and not s.buffs[ENTRUST] and not held.buffs and (not s.buffs[COLURE] or roles.indi and roles.indi ~= indi or left and left < 15) then
        local a = try(indi, '<me>', 'you', 'geo:indi', 'geomancy', {indi = true})
        if a then return a end
        if soon(indi, 'geo:indi') then return nil, waiting, true end
    end
    if geo and not s.pet and s.fighting and spot and not (against and held.attack) and not (not against and held.buffs) then
        local far = against and foe.far or spot.far
        if far <= magic.REACH and (not against or foe.hpp >= g.hpp and ready(s, '#enemy')) then
            local a = try(geo, spot.target, against and foe.name or spot.me and 'you' or spot.name, 'geo:luopan', 'luopan', {luopan = true, on = spot.id, enemy = against or nil})
            if a and g.blaze and coming(s, 'Blaze of Glory', BLAZE) then return nil, nil, true end
            if a and g.blaze and not s.moving and not s.buffs[BLAZE] and can(s, 'Blaze of Glory') then return ja('Blaze of Glory', 'Using Blaze of Glory before ' .. geo) end
            if a then return a end
            if soon(geo, 'geo:luopan') then return nil, waiting, true end
        end
    end
    local other = g.entrust ~= '' and 'Indi-' .. g.entrust or nil
    if other and s.spells[other] and g.entrust_to ~= '' and not held.buffs then
        local m = named(s, g.entrust_to)
        if m and not m.me and m.hpp > 0 and m.far <= magic.REACH and ready(s, 'geo:entrust') and not why then
            if coming(s, 'Entrust', ENTRUST) or (s.buffs[ENTRUST] or s.fighting and can(s, 'Entrust')) and soon(other, 'geo:entrust') then return nil, waiting, true end
            if not magic.usable(s, other) then return nil, waiting end
            if s.buffs[ENTRUST] then return try(other, m.target, m.name, 'geo:entrust', 'Entrust', {entrust = true}) end
            if s.fighting and not s.moving and can(s, 'Entrust') then return ja('Entrust', ('Using Entrust for %s on %s'):format(other, m.name)) end
        end
    end
    return nil, waiting
end

------------------------------------------------------------------ runes

-- How many runes you can hold.
local function most_runes(s)
    local level = s.player.main_job == 'RUN' and s.player.main_job_level or s.player.sub_job == 'RUN' and s.player.sub_job_level or 0
    return level >= 65 and 3 or level >= 35 and 2 or level >= 5 and 1 or 0
end
function roles.rune_count(s)
    local n = 0
    for _, b in pairs(spells.runes) do n = n + (s.count[b] or 0) end
    return n
end
function roles.runes(s, p)
    local c = p.magic.runes
    if not c.on or s.no_ja or c.fight and not s.fighting then return end
    local need = {}
    for i = 1, math.min(most_runes(s), #c.list) do
        local name = c.list[i]
        need[name] = (need[name] or 0) + 1
        if (s.count[spells.runes[name]] or 0) < need[name] then
            if can(s, name) then return ja(name, 'Harboring ' .. name) end
            return
        end
    end
end

------------------------------------------------------------------ taking buffs off the enemy

function roles.dispel(s, p)
    local d, f = p.magic.dispel, s.foe
    if not d.on or not f or f.far > magic.REACH or not ready(s, '#enemy') then return end
    local found
    for b in pairs(f.status) do if TAKES_OFF[b] then found = b end end
    if not found or not ready(s, 'dispel:' .. f.id) then return end
    for _, name in ipairs(spells.dispels) do
        if magic.usable(s, name) then
            local why = magic.stopped(s)
            if why then return nil, "Can't dispel, " .. why end
            if s.spells[name].cost > 0 and s.mpp < d.mpp then return nil, 'Saving MP, no Dispel' end
            return cast(name, f.target, f.name, 'dispel:' .. f.id, 'it has a buff', {dispel = true, enemy = true})
        end
    end
    if not s.no_ja and can(s, 'Dark Shot') and f.target == '<t>' then return ja('Dark Shot', 'Taking a buff off ' .. f.name .. ' with Dark Shot', {enemy = true}) end
end
function roles.takes_off(buff) return TAKES_OFF[buff] end

------------------------------------------------------------------ job abilities that need more than a recast

local RUNES_FIRST = {Vallation = true, Valiance = true, Pflug = true, Liement = true, ['Vivacious Pulse'] = true, Gambit = true, Rayke = true, Swipe = true, Lunge = true}
local MOVES = {381, 382, 383, 384, 385}
local function finishing(s)
    if s.buffs[588] then return 6 end
    for i, b in ipairs(MOVES) do if s.buffs[b] then return i end end
    return 0
end
roles.ANYTIME = {Convert = true, Activate = true, ['Deus Ex Automata'] = true, Repair = true, ['Vivacious Pulse'] = true} -- these also matter between fights
roles.IN_FIGHTS = {Bolster = true} -- in any fight of your party, also when you stand back
roles.BELOW = {Convert = {'mpp', 20}, ['Vivacious Pulse'] = {'hpp', 60}, Repair = {'hpp', 50}} -- what they wait for, and the usual %
local PART_OF = {Nightingale = {'songs', 'nitro'}, Troubadour = {'songs', 'nitro'}, Marcato = {'songs', 'marcato'}, ['Clarion Call'] = {'songs', 'clarion'}, ['Snake Eye'] = {'rolls', 'snake'}, Fold = {'rolls', 'fold'}, ['Crooked Cards'] = {'rolls', 'crooked'},
    ['Full Circle'] = {'geo', 'circle'}, ['Blaze of Glory'] = {'geo', 'blaze'}, Dematerialize = {'geo', 'dematerialize'}, ['Ecliptic Attrition'] = {'geo', 'ecliptic'}, ['Life Cycle'] = {'geo', 'cycle'}, ['Radial Arcana'] = {'geo', 'arcana'}}
-- Your own limits for an ability, so a long recast isn't spent on an enemy that is nearly dead, or dies fast anyway. Returns why it is saved, or nothing.
function roles.saved(a, s)
    local foe = (a.enemy_hpp or a.lasts) and (s.engaged and s.target or s.foe or s.target)
    if a.enemy_hpp and foe and foe.hpp and foe.hpp < a.enemy_hpp then return ('enemy below %d%% HP'):format(a.enemy_hpp) end
    return lasts.saved(a, s, foe)
end

-- Returns what it is waiting for, or nothing when it can go.
function roles.waits(a, s, p)
    local name, below = a.name, roles.BELOW[a.name]
    local by = p and PART_OF[name]
    if by and p.magic[by[1]].on and p.magic[by[1]][by[2]] then return 'used with your ' .. ({songs = 'songs', rolls = 'rolls', geo = 'geomancy'})[by[1]] end
    if name == 'Bolster' and p and p.magic.geo.on and p.magic.geo.engaged and not s.engaged then return 'when you engage' end
    local at = below and (a.below or below[2])
    if RUNES_FIRST[name] and roles.rune_count(s) == 0 then return 'needs a rune' end
    if name == 'Vallation' and s.buffs[535] or name == 'Valiance' and s.buffs[531] then return 'not needed' end
    if name == 'Convert' then return s.mpp >= at and ('below %d%% MP'):format(at) or s.hpp < 50 and 'HP too low' or nil end
    if name == 'Vivacious Pulse' then return s.hpp >= at and ('below %d%% HP'):format(at) or nil end
    if name == 'Reverse Flourish' then return finishing(s) < 3 and 'at 3 finishing moves' or s.tp >= 2000 and 'enough TP' or nil end
    if name == 'Building Flourish' then return finishing(s) < 1 and 'needs a finishing move' or nil end
    if name == 'Activate' or name == 'Deus Ex Automata' then return s.pet and 'already out' or nil end
    if name == 'Deploy' then return not s.pet and 'no automaton' or s.pet.status == 1 and 'already fighting' or nil end
    if name == 'Repair' then return not s.pet and 'no automaton' or s.pet.hpp >= at and ('below %d%% pet HP'):format(at) or nil end
    return families.waits(name, s)
end

------------------------------------------------------------------ commands

roles.COMMANDS = {song = 'songs', songs = 'songs', sing = 'songs', roll = 'rolls', rolls = 'rolls', geo = 'geo', geomancy = 'geo', rune = 'runes', runes = 'runes', dispel = 'dispel'}
local function names(list, ending)
    local out = {}
    for n in pairs(list) do out[#out + 1] = n .. (ending or '') end
    table.sort(out)
    return out
end
local function same(x) return x end
local function toggle(list, name) -- adds it, or takes it out if it was there
    for i, n in ipairs(list) do if n:lower() == name:lower() then table.remove(list, i) return false end end
    list[#list + 1] = name
    return true
end

-- What //ap song, roll, geo, rune and dispel do. Returns something to say, or nil and what is wrong. The caller checks the values.
function roles.command(kind, args, m, on_off, pick)
    local c, word, rest = m[kind], args[2] and args[2]:lower(), table.concat(args, ' ', 3)
    local n = tonumber(args[3])
    local function wrong() return nil, 'Type //ap help ' .. (({songs = 'song', rolls = 'roll', runes = 'rune'})[kind] or kind) end
    local function switch(key) -- returns what is wrong, like the rest
        local now = on_off(args[3] and args[3]:lower(), c[key])
        if now == nil then
            return nil, ('Use //ap %s %s on%s'):format(({songs = 'song', rolls = 'roll', runes = 'rune'})[kind] or kind, key, c[key .. '_at'] and ', off or a number' or ' or off')
        end
        c[key] = now
    end
    if word == 'list' then return end
    if not word or word == 'on' or word == 'off' then c.on = on_off(word, c.on) return end
    if word == 'fight' and c.fight ~= nil then return switch('fight') end
    local first, second = table.concat(args, ' ', 2):match('^(.-)%s*>%s*(.+)$')

    if kind == 'songs' then
        local function find(text)
            text = text:lower()
            if text == '' then return end
            local found = pick(names(spells.songs), text, same)
            for _, x in ipairs(names(spells.songs)) do -- "march" or "minuet v" is enough. The last one is the strongest
                if not found and (x:lower():sub(-#text - 1) == ' ' .. text) then found = x end
            end
            for _, x in ipairs(names(spells.songs)) do if not found and x:lower():find(text, 1, true) then found = x end end
            return found
        end
        if word == 'nitro' or word == 'marcato' or word == 'clarion' or word == 'others' then return switch(word) end
        if word == 'count' or word == 'renew' or word == 'base' then
            if not n then return wrong() end
            c[word] = n
            return
        end
        if word == 'solo' then
            local song = first and find(first:match('^%S+%s+(.+)$') or '')
            if not song then return nil, 'Use it like //ap song solo ballad > Joachim, with the first words of the song' end
            for i, x in ipairs(c.solo) do if x.name == song and x.who:lower() == second:lower() then table.remove(c.solo, i) return end end
            c.solo[#c.solo + 1] = {name = song, who = second}
            return
        end
        local song = (word == 'add' or word == 'remove' or word == 'dummy') and find(rest)
        if not song then return wrong() end
        if word == 'dummy' then toggle(c.dummies, song) return end
        local had
        for i, x in ipairs(c.list) do if x == song then had = i end end
        if word == 'remove' and had then table.remove(c.list, had) elseif word == 'add' and not had then
            if #c.list >= 5 then return nil, 'Five songs is the most. Remove one first' end
            c.list[#c.list + 1] = song
        end
    elseif kind == 'rolls' then
        local function find(text) return pick(names(spells.rolls), text, same) end
        if word == 'now' then
            if not c.on then return nil, 'Rolls are off. Turn them on with //ap roll on' end
            if not roles.bolters then return "Bolter's Roll isn't up, so nothing is holding your rolls" end
            roles.over = true
            return "Rolling now, over Bolter's Roll"
        end
        if word == 'snake' or word == 'fold' or word == 'crooked' then return switch(word)
        elseif word == 'upto' and n then c.upto = n
        elseif word == 'near' and args[3] then toggle(c.who, args[3])
        elseif word == 'shot' then
            local e = args[3] and pick(roles.SHOTS, args[3], same)
            if not e and rest:lower() ~= 'off' then return nil, 'Use an element, like //ap roll shot light, or off' end
            c.shot = e or ''
        else
            local a, b = find(first or table.concat(args, ' ', 2)), second and find(second)
            if not a or second and not b then return nil, 'No such roll. Use it like //ap roll chaos > samurai' end
            c.list = {a, b}
        end
    elseif kind == 'geo' then
        if word == 'indi' or word == 'luopan' or word == 'entrust' then
            local text, who = rest, nil
            if first then text, who = first:match('^%S+%s+(.+)$') or '', second end
            text = text:lower():gsub('^indi%-', ''):gsub('^geo%-', '')
            local spell = text ~= 'off' and text ~= '' and pick(names(spells.geo), text, same)
            if not spell and text ~= 'off' then return nil, 'No such spell. Use it like //ap geo ' .. word .. ' fury' end
            c[word == 'luopan' and 'geo' or word] = spell or ''
            if word == 'luopan' then c.geo_to = who or '' elseif word == 'entrust' and who then c.entrust_to = who end
            if word == 'entrust' and spell and c.entrust_to == '' then return 'Now say who gets it: //ap geo entrust ' .. spell .. ' > name' end
        elseif word == 'circle' or word == 'blaze' or word == 'dematerialize' or word == 'ecliptic' or word == 'cycle' or word == 'arcana' or word == 'engaged' then
            if n and c[word .. '_at'] then c[word], c[word .. '_at'] = true, n else return switch(word) end
        else return wrong() end
    elseif kind == 'runes' then
        local list = {}
        for i = 2, #args do
            local r = pick(names(spells.runes), args[i], same)
            if not r then return nil, 'Use rune names: ' .. table.concat(names(spells.runes), ', ') end
            list[#list + 1] = r
        end
        c.list = list
    elseif word == 'mp' and n then c.mpp = n
    else return wrong() end
end

-- What is set, in a line or two.
function roles.about(m, kind)
    local c = m[kind]
    local function list(t, none) return #t > 0 and table.concat(t, ', ') or none or 'none picked' end
    local function flags(keys) local t = {} for _, k in ipairs(keys) do t[#t + 1] = k .. (c[k] and ' on' or ' off') end return table.concat(t, ', ') end
    local on = c.on and 'ON' or 'OFF'
    if kind == 'songs' then
        local solo = {}
        for i, x in ipairs(c.solo) do solo[i] = x.name .. ' on ' .. x.who end
        return {('Songs %s: %s. Up to %d at once, again %d seconds before they end'):format(on, list(c.list), c.count, c.renew), ('To make room: %s. For one person: %s. %s'):format(list(c.dummies, 'none'), list(solo, 'none'), flags({'nitro', 'marcato', 'clarion', 'others', 'fight'}))}
    elseif kind == 'rolls' then
        return {('Rolls %s: %s. Doubling up to %d. Quick Draw: %s'):format(on, list(c.list), c.upto, c.shot ~= '' and c.shot or 'off'), ('Waits for: %s. %s'):format(list(c.who, 'nobody'), flags({'snake', 'fold', 'crooked', 'fight'}))}
    elseif kind == 'geo' then
        return {('Geomancy %s: %s, %s, Entrust %s'):format(on, c.indi ~= '' and 'Indi-' .. c.indi or 'no Indi', c.geo ~= '' and 'Geo-' .. c.geo .. (c.geo_to ~= '' and ' on ' .. c.geo_to or '') or 'no Geo', c.entrust ~= '' and c.entrust_to ~= '' and 'Indi-' .. c.entrust .. ' on ' .. c.entrust_to or 'off'),
            flags({'circle', 'blaze', 'dematerialize', 'ecliptic', 'cycle', 'arcana', 'fight', 'engaged'})}
    elseif kind == 'runes' then return {('Runes %s: %s%s'):format(on, list(c.list), c.fight and ', only in fights' or '')} end
    return {('Dispel %s: above %d%% MP'):format(on, c.mpp)}
end

-- Which of these your jobs have, for the page and the list in the game.
function roles.active(p, job, sub)
    local m = p.magic
    local function is(x) return job == x or sub == x end
    return {songs = m.songs.on and is('BRD') and (#m.songs.list > 0 or #m.songs.solo > 0), rolls = m.rolls.on and is('COR') and (#m.rolls.list > 0 or m.rolls.shot ~= ''),
        geo = m.geo.on and is('GEO') and (m.geo.indi ~= '' or m.geo.geo ~= '' or m.geo.entrust ~= ''), runes = m.runes.on and is('RUN') and #m.runes.list > 0, dispel = m.dispel.on}
end

return roles
