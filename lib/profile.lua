-- Turns a shared profile file into a safe profile, and a profile back into a file.
-- Anything the game doesn't know is dropped, so a stranger's file can only pick real abilities and weaponskills.
local json = require('lib/json')
local items = require('lib/items')
local spells = require('lib/spells')
local defaults = require('lib/defaults')
local area = require('lib/area')
local profile = {MAX_TRUSTS = 5, MAX_PULLS = 6, MAX_ENEMIES = 50, MAX_RULES = 50, MAX_NAMES = 10}

local TIMING = {before_ws = true}
local MODES = {off = true, auto = true, custom = true, ['2'] = true, ['3'] = true, ['4'] = true, ['5'] = true, ['6'] = true}

local function number(v, low, high, default)
    if type(v) ~= 'number' or v ~= v then return default end
    return math.max(low, math.min(high, math.floor(v + 0.5)))
end

local function each(t) return ipairs(type(t) == 'table' and t or {}) end

local SIDES = {any = true, opposite = true, front = true, behind = true, left = true, right = true}
local ENGAGE = {off = true, target = true, party = true, assist = true, list = true, any = true}
local function yalms(v, low, high, default) -- keeps one decimal
    if type(v) ~= 'number' or v ~= v then return default end
    return math.max(low, math.min(high, math.floor(v * 10 + 0.5) / 10))
end
-- The enemies to attack or leave alone, by name or by ID. They are only ever compared with what the game says.
local function mob_text(v)
    if type(v) == 'number' and v == math.floor(v) and v > 0 and v < 2^32 then v = ('%d'):format(v) end
    v = type(v) == 'string' and v:match('^%s*(.-)%s*$') or ''
    return #v <= 40 and v:match("^[%w_ '.,!&#:()-]+$") or nil
end
local function enemies(raw)
    local out, seen = json.list({}), {}
    for _, e in each(raw) do
        local mob = type(e) == 'table' and mob_text(e.mob)
        if #out < profile.MAX_ENEMIES and mob and not seen[mob:lower()] then
            seen[mob:lower()] = true
            out[#out + 1] = {mob = mob, name = mob:match('^%d+$') and mob_text(e.name) or nil, never = e.never == true or nil}
        end
    end
    return out
end
local function optional(v, low, high) if type(v) == 'number' then return number(v, low, high) end end

-- What goes first, and what to hold back while something is wrong.
profile.GROUPS = defaults.ORDER
profile.STOPS = {'weaponskills', 'abilities', 'healing', 'buffs', 'attack', 'fights', 'moving'}
-- Orders from before these existed get them here: right after one of these, or before the first of those.
local NEWER = {{'raise', after = 'removal'}, {'burst', before = {weaponskills = true, buffs = true}}, {'debuffs', after = 'weaponskills'}, {'debuffs_high', before = {debuffs = true}}, {'debuffs_low', after = 'debuffs'}, {'food', after = 'medicine'},
    {'curaga', before = {cures = true}}, {'buffs_high', before = {buffs = true}}, {'buffs_low', after = 'buffs'}, {'topup', after = 'removal'},
    {'cura', before = {curaga = true}}, {'waltz', after = 'cures'}, {'blue', after = 'waltz'}, {'removal_high', before = {removal = true}}, {'removal_low', after = 'removal'},
    {'rolls', before = {abilities = true}}, {'songs', before = {abilities = true}}, {'geo', before = {abilities = true}}, {'runes', before = {abilities = true}}, {'dispel', after = 'abilities'}}
function profile.priority(raw)
    raw = type(raw) == 'table' and raw or {}
    local wanted, order = {}, {}
    local named = {}
    for _, g in each(raw.order) do
        wanted[#wanted + 1] = g
        if type(g) == 'string' then named[g] = true end
    end
    local old = #wanted > 0 -- orders from before version 0.5 have no magic in them: healing goes first
    for _, g in ipairs(wanted) do if g == 'cures' or g == 'removal' or g == 'buffs' then old = false end end
    if old then
        table.insert(wanted, 1, 'cures')
        table.insert(wanted, 2, 'removal')
    end
    for _, g in ipairs(profile.GROUPS) do wanted[#wanted + 1] = g end -- anything left out goes last, as combat did before it was in the list
    for _, g in ipairs(wanted) do
        local known, used = false, false
        for _, k in ipairs(profile.GROUPS) do if k == g then known = true end end
        for _, k in ipairs(order) do if k == g then used = true end end
        if known and not used then order[#order + 1] = g end
    end
    for _, new in ipairs(#wanted > #profile.GROUPS and NEWER or {}) do -- no order at all: the one everything starts with
        if not named[new[1]] then
            local at
            for i, g in ipairs(order) do if g == new[1] then at = i end end
            table.remove(order, at)
            at = nil
            for i, g in ipairs(order) do
                if not at and g == new.after then at = i + 1 elseif not at and new.before and new.before[g] then at = i end
            end
            table.insert(order, at, new[1])
        end
    end
    local hold, seen = json.list({}), {}
    for _, h in each(type(raw.hold) == 'table' and raw.hold or {{when = 'Doom', stop = {'weaponskills'}}}) do
        if type(h) == 'table' and type(h.when) == 'string' and (h.when == 'HP' or items.status[h.when]) and not seen[h.when] then
            seen[h.when] = true
            local asked, stop = {}, json.list({})
            for _, x in each(h.stop) do if type(x) == 'string' then asked[x] = true end end
            for _, x in ipairs(profile.STOPS) do if asked[x] then stop[#stop + 1] = x end end
            hold[#hold + 1] = {when = h.when, hpp = h.when == 'HP' and number(h.hpp, 1, 99, 30) or nil, stop = stop}
        end
    end
    -- The others have their own switch: profile.magic.cures.on and so on.
    return {order = order, hold = hold, abilities = raw.abilities ~= false, combat = raw.combat ~= false}
end

-- A player's or trust's name, to choose who gets a buff.
local function who_text(v)
    v = type(v) == 'string' and v:match('^%s*(.-)%s*$') or ''
    return #v <= 20 and v:match("^%a[%w_' -]*$") or nil
end

-- Settings for each of the six bursts on one skillchain. See attack.burst.
local BURST_MODES = {list = true, any = true, first = true, only = true, chain = true}
local BURST_TYPES = {nuke = true, helix = true, drain = true, any = true, debuff = true}
local ELEMENTS = {Fire = true, Ice = true, Wind = true, Earth = true, Thunder = true, Water = true, Light = true, Dark = true}
local BURST_BY = { -- skillchain = its elements, the usual one first
    Light = {'Thunder', 'Fire', 'Wind', 'Light'}, Darkness = {'Ice', 'Earth', 'Water', 'Dark'}, Fusion = {'Fire', 'Light'},
    Fragmentation = {'Thunder', 'Wind'}, Gravitation = {'Earth', 'Dark'}, Distortion = {'Ice', 'Water'},
}
local function burst_each(raw)
    local out = json.list({})
    for i = 1, 6 do
        local x = type(raw) == 'table' and type(raw[i]) == 'table' and raw[i] or {}
        local low = number(x.low, 0, 100, 0)
        out[i] = {mode = BURST_MODES[x.mode] and x.mode or 'list', element = ELEMENTS[x.element] and x.element or 'Thunder', type = BURST_TYPES[x.type] and x.type or 'nuke',
            tier = number(x.tier, 0, 6, 0), up = x.up == true, down = x.down == true, mpp = optional(x.mpp, 0, 99),
            within = yalms(x.within, 1, 10, 10), delay = yalms(x.delay, 0, 8, 0), low = low, high = math.max(low, number(x.high, 0, 100, 100)),
            seal = x.seal == true, ebullience = x.ebullience == true}
    end
    return out
end
local function burst_by(raw)
    local out = {}
    for made, elements in pairs(BURST_BY) do
        out[made] = elements[1]
        for _, e in ipairs(elements) do if type(raw) == 'table' and raw[made] == e then out[made] = e end end
    end
    return out
end

-- Healing and buffs. Everything is off until you switch it on.
-- Puts one part back to how it starts. What is switched on, and the people you picked, stay as they are.
profile.RESETS = {'cures', 'cura', 'waltz', 'blue', 'removal', 'buffs', 'debuffs', 'songs', 'rolls', 'geo', 'order'}
function profile.reset(p, what)
    local m = p.magic
    local x = m[what]
    if what == 'cures' then m.cures = {on = x.on, group = x.group, top = x.top, first = x.first}
    elseif defaults.HEALS[what] then m[what] = {on = x.on, group = x.group}
    -- What you picked to sing, roll or cast stays too, only how it is done goes back.
    elseif what == 'songs' then m.songs = {on = x.on, fight = x.fight, list = x.list, dummies = x.dummies, solo = x.solo, count = x.count, base = x.base}
    elseif what == 'rolls' then m.rolls = {on = x.on, fight = x.fight, list = x.list, who = x.who, shot = x.shot}
    elseif what == 'geo' then m.geo = {on = x.on, fight = x.fight, engaged = x.engaged, indi = x.indi, geo = x.geo, geo_to = x.geo_to, entrust = x.entrust, entrust_to = x.entrust_to}
    elseif what == 'removal' then
        local on, list = {}, {}
        for _, r in ipairs(x.list) do on[r.name] = r.on end
        for _, r in ipairs(spells.removals) do list[#list + 1] = {name = r.name, on = on[r.name]} end
        m.removal = {on = x.on, list = list}
    elseif what == 'buffs' or what == 'debuffs' then
        local list = {}
        for rank = 1, defaults.rank('', what) do
            for _, b in ipairs(x.list) do if defaults.rank(b.name, what) == rank then list[#list + 1], b.level = b, nil end end
        end
        m[what] = {on = x.on, mpp = x.mpp, hpp = x.hpp, list = list}
    elseif what == 'order' then p.priority.order = nil end
    p.magic, p.priority = profile.magic(m), profile.priority(p.priority)
end

function profile.magic(raw, dropped)
    local function part(t, key) return type(t) == 'table' and type(t[key]) == 'table' and t[key] or {} end
    local c, w, r, b, h, up = part(raw, 'cures'), part(raw, 'who'), part(raw, 'removal'), part(raw, 'buffs'), part(raw, 'helpers'), part(raw, 'raise')
    local mb, d = part(raw, 'burst'), part(raw, 'debuffs')
    local function people(list)
        local names, used = json.list({}), {}
        for _, n in each(list) do
            n = who_text(n)
            if n and not used[n:lower()] and #names < profile.MAX_NAMES then
                used[n:lower()] = true
                names[#names + 1] = n
            end
        end
        return names
    end
    local LEVELS = {high = true, normal = true, low = true}
    local function level(x, kind) return type(x.level) == 'string' and LEVELS[x.level] and x.level or defaults.level(x.name, kind) end
    local hpp = number(c.hpp, 1, 99, 75)
    local skip = json.list({}) -- cures you don't want it to use
    for _, kind in ipairs({spells.cures, spells.curagas}) do
        local names = {}
        for n in pairs(kind) do names[#names + 1] = n end
        table.sort(names)
        for _, n in ipairs(names) do for _, x in each(c.skip) do if x == n then skip[#skip + 1] = n break end end end
    end
    local out = {
        -- over: how many % more than what is missing a cure may heal. first: people cured earlier than the others.
        cures = {on = c.on == true, hpp = hpp, danger = math.min(hpp, number(c.danger, 1, 99, 40)), over = number(c.over, 0, 200, 30),
            group = c.group ~= false, group_hpp = number(c.group_hpp, 1, 99, 80), group_count = number(c.group_count, 2, 6, 3), group_over = number(c.group_over, 0, 200, 30),
            ally_hpp = number(c.ally_hpp, 1, 99, hpp), first = people(c.first), first_hpp = number(c.first_hpp, 1, 99, 85), skip = skip,
            top = c.top == true, top_hpp = number(c.top_hpp, 1, 99, 92), top_mpp = number(c.top_mpp, 0, 99, 50)},
        who = {me = w.me ~= false, players = w.players ~= false, trusts = w.trusts ~= false, alliance = w.alliance ~= false},
        removal = {on = r.on == true, high = r.high ~= false, normal = r.normal ~= false, low = r.low ~= false, waltz = r.waltz ~= false, list = json.list({})}, -- waltz: Healing Waltz when no spell does it
        buffs = {on = b.on == true, high = b.high ~= false, normal = b.normal ~= false, low = b.low ~= false, mpp = number(b.mpp, 0, 99, 30), leave = b.leave ~= false, follow = b.follow ~= false, gather = number(b.gather, 1, 6, 3), list = json.list({}),
            accession = json.list({}), accession_keep = b.accession_keep == true,
            accession_gather = b.accession_gather == true, -- say in party chat to come close first: see wait_for_party in lib/magic.lua
            ask = b.ask == true}, -- ask in party chat for the buffs you go without: see lib/asking.lua
        helpers = {on = h.on == true, list = json.list({}), misery = h.misery == true, martyr = number(h.martyr, 1, 99, 30), devotion = number(h.devotion, 1, 99, 30), devotion_to = people(h.devotion_to)},
        raise = {on = up.on == true, mpp = number(up.mpp, 0, 99, 30), fight = up.fight ~= false, players = up.players ~= false, alliance = up.alliance ~= false, list = json.list({})},
    }
    for name, kind in pairs(defaults.HEALS) do -- waltzes, blue magic cures and Cura
        local x, left = part(raw, name), json.list({})
        for _, list in ipairs({kind.single or {}, kind.area}) do
            local names = {}
            for n in pairs(list) do names[#names + 1] = n end
            table.sort(names)
            for _, n in ipairs(names) do for _, y in each(x.skip) do if y == n then left[#left + 1] = n break end end end
        end
        local h = {on = x.on == true, group_hpp = number(x.group_hpp, 1, 99, kind.group_hpp), group_count = number(x.group_count, 2, 6, 3), group_over = number(x.group_over, 0, 200, kind.group_over), skip = left}
        if kind.single then
            h.hpp, h.over, h.group = number(x.hpp, 1, 99, kind.hpp), number(x.over, 0, 200, kind.over), x.group == true
            h.danger = math.min(h.hpp, number(x.danger, 1, 99, 40))
        else h.misery = x.misery ~= false end
        out[name] = h
    end
    out.burst = {on = mb.on == true, count = number(mb.count, 1, 6, 2), mpp = number(mb.mpp, 0, 99, 20), debuffs = mb.debuffs == true, list = json.list({}), each = burst_each(mb.each), by = burst_by(mb.by)}
    out.debuffs = {on = d.on == true, high = d.high ~= false, normal = d.normal ~= false, low = d.low ~= false, mpp = number(d.mpp, 0, 99, 40), hpp = number(d.hpp, 0, 99, 25), list = json.list({})}
    -- Songs, rolls, geomancy and runes: see lib/roles.lua.
    local so, ro, g, ru, di = part(raw, 'songs'), part(raw, 'rolls'), part(raw, 'geo'), part(raw, 'runes'), part(raw, 'dispel')
    local function choose(list, all, most, twice) -- only names the game has
        local names, used = json.list({}), {}
        for _, n in each(list) do
            if type(n) == 'string' and all[n] ~= nil and (twice or not used[n]) and #names < most then names[#names + 1], used[n] = n, true end
        end
        return names
    end
    local function one(v, all) return type(v) == 'string' and all[v] ~= nil and v or '' end
    local SHOTS = {Fire = true, Ice = true, Wind = true, Earth = true, Thunder = true, Water = true, Light = true, Dark = true}
    out.songs = {on = so.on == true, fight = so.fight == true, list = choose(so.list, spells.songs, 5), count = number(so.count, 1, 5, 2), base = number(so.base, 1, 4, 2), dummies = choose(so.dummies, spells.songs, 3),
        renew = number(so.renew, 10, 300, 65), others = so.others ~= false, nitro = so.nitro ~= false, marcato = so.marcato ~= false, clarion = so.clarion ~= false, solo = json.list({})}
    for _, x in each(so.solo) do
        local who = type(x) == 'table' and who_text(x.who)
        if who and #out.songs.solo < 10 and one(x.name, spells.songs) ~= '' then out.songs.solo[#out.songs.solo + 1] = {name = x.name, who = who} end
    end
    out.rolls = {on = ro.on == true, fight = ro.fight == true, list = choose(ro.list, spells.rolls, 2), upto = number(ro.upto, 1, 10, 5), snake = ro.snake ~= false, fold = ro.fold ~= false, crooked = ro.crooked ~= false, who = people(ro.who), shot = one(ro.shot, SHOTS)}
    out.geo = {on = g.on == true, fight = g.fight == true, engaged = g.engaged == true, indi = one(g.indi, spells.geo), geo = one(g.geo, spells.geo), geo_to = who_text(g.geo_to) or '', entrust = one(g.entrust, spells.geo), entrust_to = who_text(g.entrust_to) or '', hpp = number(g.hpp, 0, 99, 10),
        circle = g.circle ~= false, circle_at = number(g.circle_at, 2, 20, 6), blaze = g.blaze ~= false, dematerialize = g.dematerialize ~= false, ecliptic = g.ecliptic ~= false,
        cycle = g.cycle ~= false, cycle_at = number(g.cycle_at, 1, 99, 40), arcana = g.arcana ~= false, arcana_at = number(g.arcana_at, 1, 99, 10)}
    out.runes = {on = ru.on == true, fight = ru.fight ~= false, list = choose(ru.list, spells.runes, 3, true)}
    out.dispel = {on = di.on == true, mpp = number(di.mpp, 0, 99, 20)}
    local function fill(list, raw_list, all, more) -- your order first, then the ones you left out, switched off
        local def, used = {}, {}
        for _, x in ipairs(all) do def[x.name] = x end
        local function add(x)
            used[x.name] = true
            list[#list + 1] = {name = x.name, on = x.on == true}
            if more then more(list[#list], x, def[x.name]) end
        end
        for _, x in each(raw_list) do if type(x) == 'table' and def[x.name] and not used[x.name] then add(x) end end
        for _, x in ipairs(all) do if not used[x.name] then add({name = x.name}) end end
    end
    fill(out.debuffs.list, d.list, spells.debuffs, function(entry, x) entry.level = level(x, 'debuffs') end)
    fill(out.burst.list, mb.list, spells.nukes, function(entry, x, def)
        entry.skip = json.list({})
        for _, n in ipairs(def.spells) do
            for _, y in each(x.skip) do if y == n then entry.skip[#entry.skip + 1] = n break end end
        end
    end)
    local picked = type(up.list) ~= 'table' and spells.raises or up.list
    for _, n in ipairs(spells.raises) do
        for _, x in each(picked) do if x == n then out.raise.list[#out.raise.list + 1] = n break end end
    end
    local known, seen = {}, {}
    for _, x in ipairs(spells.removals) do known[x.name] = true end
    for _, x in each(r.list) do
        if type(x) == 'table' and known[x.name] and not seen[x.name] then
            seen[x.name] = true
            out.removal.list[#out.removal.list + 1] = {name = x.name, on = x.on ~= false, level = level(x, 'removal')}
        end
    end
    for _, x in ipairs(spells.removals) do -- anything left out goes last
        if not seen[x.name] then out.removal.list[#out.removal.list + 1] = {name = x.name, on = true, level = level(x, 'removal')} end
    end
    seen = {}
    for _, x in each(b.list) do
        local def = type(x) == 'table' and type(x.name) == 'string' and spells.buffs[x.name]
        if def and not seen[x.name] then
            seen[x.name] = true
            local entry = {name = x.name, on = x.on == true, fight = x.fight == true or nil, rest = x.rest == true and x.fight ~= true or nil, level = level(x, 'buffs'),
                accession = def.accession and x.accession == true or nil}
            if def.to == 'one' then
                entry.me, entry.everyone, entry.names = x.me ~= false, x.everyone == true, people(x.names)
            end
            out.buffs.list[#out.buffs.list + 1] = entry
        elseif not def and dropped then
            dropped[#dropped + 1] = tostring(type(x) == 'table' and x.name or x)
        end
    end
    -- Which buffs get Accession first: the ones you ticked it for, in your order. New ones go last.
    local ticked = {}
    for _, x in ipairs(out.buffs.list) do if x.accession then ticked[x.name] = true end end
    local function rank(name) if ticked[name] then ticked[name] = nil out.buffs.accession[#out.buffs.accession + 1] = name end end
    for _, n in each(b.accession) do if type(n) == 'string' then rank(n) end end
    for _, x in ipairs(out.buffs.list) do rank(x.name) end
    local asked, names = {}, {}
    for _, n in each(h.list) do if type(n) == 'string' then asked[n] = true end end
    for n in pairs(spells.helpers) do if asked[n] then names[#names + 1] = n end end
    table.sort(names)
    for _, n in ipairs(names) do out.helpers.list[#out.helpers.list + 1] = n end
    return out
end

-- What to do when an enemy starts a move. The names are only ever compared with what the game says.
local ACTS = {stun = true, turn = true, either = true}
function profile.react(raw)
    raw = type(raw) == 'table' and raw or {}
    local rules, seen = json.list({}), {}
    for _, r in each(raw.rules) do
        local move = type(r) == 'table' and mob_text(r.move)
        local enemy
        if move and r.enemy ~= nil and r.enemy ~= '' then enemy = mob_text(r.enemy) or false end -- a name we can't read: leave the rule out, not for every enemy
        local key = move and (move .. '|' .. (enemy or '')):lower()
        if key and enemy ~= false and not seen[key] and #rules < profile.MAX_RULES then
            seen[key] = true
            rules[#rules + 1] = {move = move, enemy = enemy, act = ACTS[r.act] and r.act or 'stun', on = r.on ~= false}
        end
    end
    return {on = raw.on == true, ws = raw.ws == true, rules = rules}
end

-- The name of a gear mode or weapon mode, or '' for none. It is only ever compared with those GearSwap has.
function profile.mode_name(v)
    v = type(v) == 'string' and v:match('^%s*(.-)%s*$') or ''
    return #v <= 40 and not v:find('[%c;",]') and v or ''
end

-- Trusts, medicine, movement and magic, for any profile: missing parts get safe defaults.
-- Pulling: what to use on an enemy to bring it to you, first that is ready. names.pulls = every ability and spell that can go on an enemy.
local function pull(raw, names, dropped)
    raw = type(raw) == 'table' and raw or {}
    local out, seen = {on = raw.on == true, with = json.list({})}, {}
    for _, n in each(raw.with) do
        if #out.with >= profile.MAX_PULLS then break end
        if type(n) == 'string' and (names.pulls or {})[n] then
            if not seen[n] then out.with[#out.with + 1] = n end
            seen[n] = true
        else dropped[#dropped + 1] = tostring(n) end
    end
    return out
end

function profile.extras(raw, names, dropped)
    dropped = dropped or {}
    local function part(key) return type(raw[key]) == 'table' and raw[key] or {} end
    local t, m, v = part('trusts'), part('medicine'), part('move')

    local trusts, seen = {on = t.on == true, list = json.list({}),
        from = (t.from == 'preset' or t.from == 'own') and t.from or nil}, {} -- from: which list this job uses, see lib/trustpresets.lua
    for _, n in each(t.list) do
        if #trusts.list >= profile.MAX_TRUSTS then break end
        if type(n) == 'string' and names.trusts[n] then
            if not seen[n] then trusts.list[#trusts.list + 1] = n end
            seen[n] = true
        else
            dropped[#dropped + 1] = tostring(n)
        end
    end

    local medicine = {on = m.on == true, food = m.on == true, rules = json.list({})} -- older profiles: one switch for both
    if type(m.food) == 'boolean' then medicine.food = m.food end
    seen = {}
    for i, r in each(m.rules) do
        if i > 40 then break end
        if type(r) == 'table' and type(r.item) == 'string' and names.items[r.item] then
            if not seen[r.item] then
                -- Only what this item can do: Echo Drops for Silence, potions for HP, food for having no food.
                local can, wanted, cures, below = items.options[r.item] or {}, {}, {}, {}
                for _, c in each(r.cures) do if type(c) == 'string' then wanted[c] = true end end
                for _, c in ipairs(can.cures or {}) do
                    if wanted[c] or #can.cures == 1 then cures[#cures + 1] = c end
                end
                for _, k in ipairs(can.below or {}) do below[k] = optional(r[k], 1, k == 'tp' and 3000 or 99) end
                medicine.rules[#medicine.rules + 1] = {item = r.item, on = r.on == true, cures = #cures > 0 and cures or nil,
                    hpp = below.hpp, mpp = below.mpp, tp = below.tp, pet = below.pet, food = not items.options[r.item] or nil, fight = r.fight == true or nil}
            end
            seen[r.item] = true
        else
            dropped[#dropped + 1] = tostring(type(r) == 'table' and r.item or r)
        end
    end

    local modes = type(raw.gear_modes) == 'table' and raw.gear_modes or {} -- see lib/gearmodes.lua
    local run = raw.chase == true -- what older profiles called it
    if type(v.run) == 'boolean' then run = v.run end
    local far = yalms(v.far, 1, 18, 2.5)
    local near = math.min(far - 1, yalms(v.near, 0, 17, 0))
    local close = far == 2.5 and near == 0 -- older profiles: on, unless you had set your own distance
    if type(v.close) == 'boolean' then close = v.close end
    local move = {run = run, close = close, far = far, near = near, face = v.face == true,
        side = SIDES[v.side] and v.side or 'any', engage = ENGAGE[v.engage] and v.engage or 'off',
        range = yalms(v.range, 1, 30, 20), wait = yalms(v.wait, 0, 10, 0), -- wait: seconds between targeting and attacking. 0: attack straight away
        assist = type(v.assist) == 'string' and #v.assist <= 15 and v.assist:match('^%a+$') or '',
        camp = v.camp == true, camp_range = yalms(v.camp_range, 5, 50, 25), camp_back = v.camp_back ~= false,
        enemies = enemies(v.enemies), pull = pull(v.pull, names, dropped)}
    return {trusts = trusts, medicine = medicine, move = move, magic = profile.magic(raw.magic, dropped), priority = profile.priority(raw.priority), react = profile.react(raw.react),
        area = area.settings(raw.area), gear_modes = {gear = profile.mode_name(modes.gear), weapon = profile.mode_name(modes.weapon)}}
end

-- The commands a profile runs when it goes on, without //ap: see lib/startlist.lua. The page has the same rules, in startLines.
profile.MAX_START = 20
function profile.commands(raw)
    local out = json.list({})
    for _, line in each(raw) do
        if #out >= profile.MAX_START then break end
        if type(line) == 'string' then
            line = line:gsub('[^\32-\126]', ' '):gsub('[;"]', ' '):gsub('%s+', ' '):gsub('^ ', ''):gsub('^/+', '')
            line = line:gsub('^[Cc][Oo][Nn][Ss][Oo][Ll][Ee] ', ''):gsub('^[Aa][Pp] ', ''):gsub('^[Aa][Uu][Tt][Oo][Pp][Ii][Ll][Oo][Tt] ', '')
            line = line:sub(1, 100):gsub(' $', '')
            if line:find('%w') then out[#out + 1] = line end
        end
    end
    return out
end

-- What a profile file somebody wrote by hand must have. Returns nil if it is all there, or what is wrong.
local NEEDED = {{'abilities', 'table'}, {'ws', 'table'}, {'ws.tp', 'number'}, {'ws.prefer', 'table'}, {'ws.prefer_by_mode', 'table'}, {'ws.avoid', 'table'},
    {'chain', 'table'}, {'chain.start_tp', 'number'}, {'low_hp', 'table'}, {'low_hp.hpp', 'number'}, {'low_hp.restore', 'number'}, {'low_hp.mode', 'string'}}
function profile.missing(p)
    for _, need in ipairs(NEEDED) do
        local x = p
        for key in need[1]:gmatch('[^.]+') do x = x[key] end -- its parent was checked just before
        if x == nil then return ('"%s" is missing'):format(need[1]) end
        if type(x) ~= need[2] then return ('"%s" should be a %s'):format(need[1], need[2] == 'table' and 'list in { }' or need[2] == 'string' and 'text' or need[2]) end
    end
    local lists = {p.abilities}
    for _, list in pairs(type(p.support) == 'table' and p.support or {}) do lists[#lists + 1] = list end
    for _, list in ipairs(lists) do
        for i, a in each(list) do
            if type(a) ~= 'table' or type(a.name) ~= 'string' then return ('ability %d has no name'):format(i) end
        end
    end
end

-- names: the abilities, weaponskills, skills, trusts and items a profile may mention, each {[name] = true}
-- Returns a full profile and a list of names that were dropped, or nil and a message.
function profile.clean(raw, names)
    if type(raw) ~= 'table' or raw.app ~= 'AutoPilot' then return nil, 'This is not an AutoPilot profile' end
    local dropped = {}
    local p = {job = tostring(raw.job or ''):match('^%u%u%u$'), sub = tostring(raw.sub or ''):match('^%u%u%u$'), abilities = {}}

    local seen = {}
    for i, a in each(raw.abilities) do
        if i > 100 then break end
        if type(a) == 'table' and names.abilities[a.name] and not seen[a.name] then
            seen[a.name] = true
            local blocked = {}
            for _, id in each(a.blocked_by) do blocked[#blocked + 1] = number(id, 0, 2000) end
            p.abilities[#p.abilities + 1] = {name = a.name, on = a.on == true, buff = number(a.buff, 0, 2000),
                tp = number(a.tp, 0, 3000), max_tp = number(a.max_tp, 0, 3001), below = number(a.below, 1, 99), enemy_hpp = number(a.enemy_hpp, 1, 99),
                lasts = number(a.lasts, 1, 600), -- seconds, see lib/lasts.lua
                when = (a.when == 'always' or a.when == 'calm') and a.when or nil, -- calm: only out of combat. Nothing: in combat
                timing = TIMING[a.timing] and a.timing or nil, chain_only = a.chain_only == true or nil, fuel = a.fuel == true or nil,
                hate = a.hate == true or nil, -- only while the enemy is hitting somebody else in your party
                enemy = a.enemy == true or nil, blocked_by = #blocked > 0 and blocked or nil}
            if type(a.behind) == 'boolean' then p.abilities[#p.abilities].behind = a.behind end
        elseif type(a) == 'table' then
            dropped[#dropped + 1] = tostring(a.name)
        end
    end

    local function ws_list(t, max)
        local out = {}
        for _, n in each(t) do
            if #out >= max then break end
            if names.weaponskills[n] then out[#out + 1] = n else dropped[#dropped + 1] = tostring(n) end
        end
        return json.list(out)
    end
    local function by_key(t, max, allowed)
        local out = {}
        for k, v in pairs(type(t) == 'table' and t or {}) do
            if type(k) == 'string' and (not allowed or allowed[k]) then out[k] = ws_list(v, max) end
        end
        return out
    end

    local ws = type(raw.ws) == 'table' and raw.ws or {}
    p.ws = {on = ws.on ~= false, tp = number(ws.tp, 1000, 3000, 1000), prefer = by_key(ws.prefer, 30, names.skills),
        prefer_by_mode = by_key(ws.prefer_by_mode, 30), avoid = ws_list(ws.avoid, 100), tp_by = {}}
    for k, v in pairs(type(ws.tp_by) == 'table' and ws.tp_by or {}) do
        if names.weaponskills[k] then p.ws.tp_by[k] = number(v, 1000, 3000) end
    end
    local c = type(raw.chain) == 'table' and raw.chain or {}
    p.chain = {mode = MODES[tostring(c.mode)] and tostring(c.mode) or 'auto', start_tp = number(c.start_tp, 1000, 3000, 2000),
        custom = by_key(c.custom, 12, names.skills), aeonic = {}, off = {}, spam = {}}
    if c.finish == false then p.chain.finish = false end -- on unless you switched it off: see lib/finish.lua
    if c.breaks == false then p.chain.breaks = false end -- the same: see lib/breaks.lua
    for k, v in pairs(type(c.off) == 'table' and c.off or {}) do
        if names.skills[k] and v == true then p.chain.off[k] = true end
    end
    for k, v in pairs(type(c.spam) == 'table' and c.spam or {}) do
        if names.skills[k] and names.weaponskills[v] then p.chain.spam[k] = v end
    end
    -- Only for the web page: which weapon types to preview with an aeonic weapon.
    for k, v in pairs(type(c.aeonic) == 'table' and c.aeonic or {}) do
        if names.skills[k] and type(v) == 'boolean' then p.chain.aeonic[k] = v end
    end
    local l = type(raw.low_hp) == 'table' and raw.low_hp or {}
    p.low_hp = {on = l.on == true, hpp = number(l.hpp, 1, 99, 50), restore = number(l.restore, 2, 100, 80),
        mode = tostring(l.mode or 'DT'):match('^[%w _-]+$') or 'DT'}
    for k, v in pairs(profile.extras(raw, names, dropped)) do p[k] = v end
    if raw.magic == nil then p.magic = nil end -- so the built-in choices for this job can be used
    p.zone_off = raw.zone_off ~= false
    p.start = profile.commands(raw.start)
    return p, dropped
end

-- The text of a profile file. Never includes the character's name.
function profile.encode(p, job, sub)
    return json.encode({app = 'AutoPilot', version = 1, job = job, sub = sub, abilities = json.list(p.abilities),
        ws = p.ws, chain = p.chain, low_hp = p.low_hp, trusts = p.trusts, medicine = p.medicine, move = p.move, magic = p.magic, priority = p.priority, react = p.react, area = p.area,
        gear_modes = p.gear_modes, start = profile.commands(p.start),
        zone_off = p.zone_off ~= false}) .. '\n'
end

return profile
