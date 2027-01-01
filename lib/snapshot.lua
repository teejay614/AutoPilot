-- Reading the game: snapshot.take(now) turns it into one plain table, which lib/brain.lua decides with.
-- You, your party, your target, the enemies around you, and what is ready.
-- setup() gives what it needs from AutoPilot.lua. The profile, your choices and whether Auto is on change, so those are asked for each time.
local res = require('resources')
local attack = require('lib/attack')
local fisher = require('lib/fisher')
local magic = require('lib/magic')
local react = require('lib/react')
local route = require('lib/route')
local spells = require('lib/spells')
local status = require('lib/status')
local track = require('lib/track')
local snapshot = {}

-- shared: the table AutoPilot.lua describes where it makes it.
local given, shared, note, gear, known, rod, moving, pulling, ja_by_name, trust_by_name, CASTS
function snapshot.setup(g)
    given, shared, note, gear, known, rod, moving, pulling = g, g.shared, g.note, g.gear, g.known, g.rod, g.moving, g.pulling
    ja_by_name, trust_by_name, CASTS = g.ja_by_name, g.trust_by_name, g.casts
end

local function set(list)
    local t = {}
    for _, v in ipairs(list) do t[v] = true end
    return t
end

local BLOCKED = {[0] = 'knocked out', [2] = 'asleep', [7] = 'petrified', [10] = 'stunned', [14] = 'charmed',
    [16] = 'amnesia', [17] = 'charmed', [19] = 'asleep', [28] = 'terrorized', [261] = 'impaired'}
local ITEMS_STILL_WORK = {[16] = true, [261] = true} -- these only stop abilities
local MAGIC_STILL_WORKS = {[16] = true, [261] = true}
local MUDDLE = 473 -- stops items
local SLOT_NAMES = {[0] = 'main', 'sub', 'range', 'ammo', 'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist',
    'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
local SILENCED = {[6] = true, [29] = true}

snapshot.TOWNS = set({"Ru'Lude Gardens", "Upper Jeuno", "Lower Jeuno", "Port Jeuno", "Port Windurst", "Windurst Waters",
    "Windurst Woods", "Windurst Walls", "Heavens Tower", "Port San d'Oria", "Northern San d'Oria", "Southern San d'Oria",
    "Chateau d'Oraguille", "Port Bastok", "Bastok Markets", "Bastok Mines", "Metalworks", "Aht Urhgan Whitegate",
    "The Colosseum", "Tavnazian Safehold", "Nashmau", "Selbina", "Mhaura", "Rabao", "Norg", "Kazham", "Eastern Adoulin",
    "Western Adoulin", "Celennia Memorial Library", "Mog Garden", "Leafallia"})

-- Aeonic weapons add a property to one weaponskill while their aftermath is up.
snapshot.AEONIC = {
    ['Chango'] = {"Upheaval", 'Light'}, ['Godhands'] = {"Shijin Spiral", 'Light'}, ['Lionheart'] = {"Resolution", 'Light'},
    ['Tri-edge'] = {"Ruinator", 'Darkness'}, ['Anguta'] = {"Entropy", 'Darkness'}, ['Trishula'] = {"Stardiver", 'Darkness'},
    ['Heishi Shorinken'] = {"Blade: Shun", 'Light'}, ['Dojikiri Yasutsuna'] = {"Tachi: Shoha", 'Light'},
    ['Tishtrya'] = {"Realmrazer", 'Light'}, ['Khatvanga'] = {"Shattersoul", 'Darkness'}, ['Aeneas'] = {"Exenterator", 'Light'},
    ['Sequence'] = {"Requiescat", 'Darkness'},
}

-- Party names are compared without spaces or capitals.
local function plain(name) return (name:lower():gsub('[^%w]', '')) end

-- Your main weapon, its skill, and the skill of your ranged weapon if it has weaponskills (Archery or Marksmanship).
function snapshot.main_weapon()
    local e = windower.ffxi.get_items('equipment')
    local function skill(bag, at)
        local slot = at and at ~= 0 and windower.ffxi.get_items(bag, at)
        local item = slot and res.items[slot.id]
        return item, item and item.skill and res.skills[item.skill] and res.skills[item.skill].en or ''
    end
    local _, ranged = skill(e and e.range_bag, e and e.range)
    if ranged ~= 'Archery' and ranged ~= 'Marksmanship' then ranged = nil end
    if not e or not e.main or e.main == 0 then return 'Unarmed', 'Hand-to-Hand', ranged end
    local item, main = skill(e.main_bag, e.main)
    if not item then return '?', '', ranged end
    return item.en, main, ranged
end

-- The chain step your aeonic aftermath counts from, or nil without one.
function snapshot.aeonic_from(player, weapon)
    if not snapshot.AEONIC[weapon] then return end
    for _, b in ipairs(player.buffs) do
        if b >= 270 and b <= 272 then return 273 - b end
    end
end

function snapshot.properties(r)
    local t = {}
    for _, k in ipairs({'skillchain_a', 'skillchain_b', 'skillchain_c'}) do
        if r[k] and r[k] ~= '' then t[#t + 1] = r[k] end
    end
    return t
end

-- Weaponskills you can use now, favourites first. Also returns everything for the app's list.
-- Your main weapon's list can hold ranged ones too. A list of their own, from before, comes after it.
local function weaponskills(ids, weapon, skill, ranged)
    local profile, saved = given.profile(), given.saved()
    local favourites = {}
    if saved.first then favourites[1] = saved.first end
    for _, n in ipairs(profile.ws.prefer_by_mode[gear.weapon] or profile.ws.prefer[skill] or {}) do favourites[#favourites + 1] = n end
    for _, n in ipairs(ranged and profile.ws.prefer[ranged] or {}) do favourites[#favourites + 1] = n end
    local rank, avoid = {}, set(profile.ws.avoid)
    for i, n in ipairs(favourites) do rank[n] = rank[n] or i end
    local list, all = {}, {}
    for _, id in ipairs(ids) do
        local r = res.weapon_skills[id]
        if r then
            local enabled = saved.skills[r.en]
            if enabled == nil then enabled = rank[r.en] ~= nil or not avoid[r.en] end
            local ws = {name = r.en, props = snapshot.properties(r), rank = rank[r.en] or 99, on = enabled,
                bonus = rank[r.en] and math.max(1, 10 - 2 * rank[r.en]) or -12}
            local a = snapshot.AEONIC[weapon]
            if a and a[1] == r.en then ws.aeonic = a[2] end
            all[#all + 1] = ws
            if enabled then list[#list + 1] = ws end
        end
    end
    local function order(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.name < b.name
    end
    table.sort(list, order)
    table.sort(all, order)
    return list, all
end

local bag, bag_at = {}, 0 -- what medicine you carry, checked once a second
local function count_items(now)
    if now - bag_at < 1 and now >= bag_at then return bag end
    bag, bag_at = {}, now
    for _, n in ipairs({0, 3}) do -- inventory and temporary items
        local slots = windower.ffxi.get_items(n)
        for _, slot in ipairs(type(slots) == 'table' and slots or {}) do
            local item = type(slot) == 'table' and slot.id and slot.id > 0 and slot.status == 0 and res.items[slot.id]
            if item and known.items[item.en] then bag[item.en] = (bag[item.en] or 0) + slot.count end
        end
    end
    return bag
end

-- Things by their name in small letters, made once: ids_of('items', 'warp ring') is {28540}.
local ids_by_name = {}
local function ids_of(list, name)
    if not ids_by_name[list] then
        local t = {}
        for id, x in pairs(res[list]) do
            if type(x) == 'table' and x.en then
                local n = x.en:lower()
                t[n] = t[n] or {}
                table.insert(t[n], x.id or id)
            end
        end
        ids_by_name[list] = t
    end
    return ids_by_name[list][windower.from_shift_jis(windower.convert_auto_trans(name)):lower()] or {}
end

local WEARABLE = {[0] = true, [8] = true, [10] = true, [11] = true, [12] = true, [13] = true, [14] = true, [15] = true, [16] = true}
local GAME_YEAR_ONE = 1009810800 -- when the game's own count of seconds starts
local CHARGED = {[102] = true, [195] = true, [231] = true} -- Ready, Quick Draw and stratagems: one can be ready while the timer runs
local SPELL_OF = {spell = 'spells', ja = 'job_abilities', item = 'items', wear = 'items', ws = 'weapon_skills'}

-- Seconds gear has to be on before you can use it, like 8 for a Warp Ring. Nothing for gear you don't use.
function snapshot.use_delay(name)
    for _, id in ipairs(ids_of('items', name)) do if res.items[id].slots and res.items[id].cast_delay then return res.items[id].cast_delay end end
end

-- Seconds your command takes once it has begun.
function snapshot.turn_time(turn)
    local list = SPELL_OF[turn.kind]
    local id = list and ids_of(list, turn.name)[1]
    return id and res[list][id].cast_time or turn.kind == 'ra' and 10 or 3
end

-- Is this number, from what the game reports, the spell, ability or item you pressed? Yes for a name it doesn't know.
function snapshot.is_turn(turn, id)
    local ids = SPELL_OF[turn.kind] and ids_of(SPELL_OF[turn.kind], turn.name) or {}
    for _, x in ipairs(ids) do if x == id then return true end end
    return #ids == 0
end

-- Can you use what you pressed? For lib/yours.lua: {cant = why not, blocked = asleep and the like, recast = seconds,
-- delay = seconds a ring has to be on, on_for = how long it is on, or nothing when it isn't}.
function snapshot.for_turn(turn, now)
    local player, g = windower.ffxi.get_player(), {}
    if not player then return {cant = 'you are not in the game'} end
    if player.status == 2 or player.status == 3 then g.cant = 'you are knocked out' return g end
    if player.status ~= 0 and player.status ~= 1 then g.blocked = true end
    local item, ability = turn.kind == 'item', turn.kind == 'ja' or turn.kind == 'ws'
    for _, b in ipairs(player.buffs) do
        if SILENCED[b] and turn.kind == 'spell' then g.cant = 'you are silenced'
        elseif b == MUDDLE and item then g.cant = 'you are muddled'
        elseif BLOCKED[b] and ITEMS_STILL_WORK[b] then if ability then g.cant = "you can't use abilities now" end
        elseif BLOCKED[b] then g.blocked = true end
    end
    if turn.kind == 'ws' and player.vitals.tp < 1000 then g.cant = g.cant or 'not enough TP' end
    if turn.kind == 'spell' then
        local sp = res.spells[ids_of('spells', turn.name)[1]]
        if sp then
            g.recast = ((windower.ffxi.get_spell_recasts() or {})[sp.recast_id] or 0) / 60
            if (player.vitals.mp or 0) < (sp.mp_cost or 0) / 2 then g.cant = g.cant or 'not enough MP' end -- some abilities make it cost half
        end
    elseif turn.kind == 'ja' then
        local ja = res.job_abilities[ids_of('job_abilities', turn.name)[1]]
        if ja and not CHARGED[ja.recast_id] then g.recast = (windower.ffxi.get_ability_recasts() or {})[ja.recast_id] or 0 end
    elseif item then
        local wanted = {}
        for _, id in ipairs(ids_of('items', turn.name)) do wanted[id] = true end
        if not next(wanted) then return g end -- a name it doesn't know, so the game decides
        g.delay = snapshot.use_delay(turn.name)
        local have, mine = false, nil
        for bag in pairs(g.delay and WEARABLE or {[0] = true, [3] = true}) do
            local slots = windower.ffxi.get_items(bag)
            for _, x in ipairs(type(slots) == 'table' and slots or {}) do
                if type(x) == 'table' and wanted[x.id] then have, mine = true, mine or x end
            end
        end
        if not have then g.cant = g.cant or 'you carry none' return g end
        if not g.delay then return g end
        local e = windower.ffxi.get_items('equipment') or {}
        for slot, name in pairs(SLOT_NAMES) do
            local index, bag = e[name], e[name .. '_bag']
            local x = index and index > 0 and windower.ffxi.get_items(bag, index)
            if x and wanted[x.id] then g.on_for, mine = require('lib/yours').on_for(slot, index, bag, now), x end
        end
        local data = mine.extdata
        if type(data) == 'string' and data:byte(1) == 1 and #data >= 8 then -- when a ring can be used again
            local a, b, c, d = data:byte(5, 8)
            g.recast = math.max(0, a + b * 256 + c * 65536 + d * 16777216 + GAME_YEAR_ONE - os.time())
        end
    end
    return g
end

-- Can these jobs cast it, at this level? SCH needs Addendum: White or Tabula Rasa for some of them.
function snapshot.can_cast(sp, player, known_spells, buffs)
    if not known_spells[sp.id] then return false end
    local main, sub = sp.levels[player.main_job_id], sp.levels[player.sub_job_id]
    if main and main >= 100 then -- bought with job points
        local jp = player.job_points and player.job_points[res.jobs[player.main_job_id].ens:lower()]
        main = jp and (jp.jp_spent or 0) >= main and 0 or nil
    end
    if main and main > player.main_job_level then main = nil end
    if sub and sub > (player.sub_job_level or 0) then sub = nil end
    if sp.type == 'BlueMagic' then -- learned isn't enough, it has to be set
        local data = main and windower.ffxi.get_mjob_data() or sub and windower.ffxi.get_sjob_data() or {}
        for _, id in pairs(data.spells or {}) do if id == sp.id then return true end end
        return false
    end
    local addendum = math.floor((sp.requirements or 0) / 4) % 2 == 1 and not buffs[sp.type == 'BlackMagic' and 402 or 401] and not buffs[377]
    if addendum and main and player.main_job == 'SCH' then main = nil end
    if addendum and sub and player.sub_job == 'SCH' then sub = nil end
    return main ~= nil or sub ~= nil
end

-- The spells of CASTS you can cast. That rarely changes, so it is only worked out again when your jobs, levels or Addendum do,
-- and once a second for the rest: a spell you learn, job points, and the blue magic you set.
local function can_cast_now(player, known_spells, buffs, now)
    local key = table.concat({player.main_job_id, player.main_job_level, player.sub_job_id or 0, player.sub_job_level or 0,
        buffs[401] and 1 or 0, buffs[402] and 1 or 0, buffs[377] and 1 or 0}, ' ')
    local last = magic.castable_now
    if last and last.key == key and now >= last.at and now - last.at < 1 then return last.list end
    local list = {}
    for name, sp in pairs(CASTS) do if snapshot.can_cast(sp, player, known_spells, buffs) then list[name] = sp end end
    magic.castable_now = {key = key, at = now, list = list}
    return list
end

-- Every spell you could cast right now, with what it costs and how long until it is ready.
local function read_spells(player, known_spells, recasts, buffs, now)
    local out = {}
    local light, dark = buffs[358] or buffs[401], buffs[359] or buffs[402] -- arts make their own magic cheaper, and the other kind dearer
    local white, black = light and 0.9 or dark and 1.2 or 1, dark and 0.9 or light and 1.2 or 1
    for name, sp in pairs(can_cast_now(player, known_spells, buffs, now)) do
        out[name] = {cost = math.ceil(sp.mp_cost * (sp.type == 'WhiteMagic' and white or sp.type == 'BlackMagic' and black or 1)), recast = (recasts[sp.recast_id] or 0) / 60, time = sp.cast_time, skill = sp.skill}
    end
    return out
end

-- Scholar stratagems you have left. The timer counts until all of them are back.
local function read_charges(player, recasts)
    local level = player.main_job == 'SCH' and player.main_job_level or player.sub_job == 'SCH' and player.sub_job_level or 0
    if level < 10 then return 0 end
    local most = math.min(5, math.floor((level - 10) / 20) + 1)
    return most - math.ceil((recasts[231] or 0) / (240 / most) - 0.01)
end

-- How many tomahawks and ninjutsu tools you can use, by item id, and your food by name, checked once a second. Nothing while your bags are not all there, like after zoning.
local stock, stock_at
local function count_supplies(now)
    local supplies = require('lib/supplies')
    if supplies.loading(now) then stock, stock_at = nil, nil return end
    if stock_at and now - stock_at < 1 and now >= stock_at then return stock end
    local counts, any = {}, false
    for n in pairs(WEARABLE) do
        local slots = windower.ffxi.get_items(n)
        if type(slots) == 'table' and (n == 0 or slots.enabled ~= false) then
            for _, x in ipairs(slots) do
                if type(x) == 'table' and x.id and x.id > 0 then
                    if n == 0 then any = true end
                    -- 0 is in the bag and 5 is on you. The others are in your bazaar
                    local food = n == 0 and x.status == 0 and res.items[x.id]
                    if food and known.items[food.en] then counts[food.en] = (counts[food.en] or 0) + x.count end
                    if supplies.IDS[x.id] and (n == 0 or supplies.WORN[x.id]) and (x.status == 0 or x.status == 5) then counts[x.id] = (counts[x.id] or 0) + x.count end
                end
            end
        end
    end
    stock, stock_at = any and counts or nil, now -- nothing at all in your inventory: the game didn't send it yet
    return stock
end

-- The moves enemies are in the middle of, and how you could target each one.
local function read_acting(s, now)
    local profile = given.profile()
    local out = {}
    if not profile.react.on then return out end
    local ours = {}
    for id in pairs(s.party.ids) do ours[id] = true end
    for _, m in pairs(windower.ffxi.get_party() or {}) do if type(m) == 'table' and m.mob then ours[m.mob.id] = true end end
    local t, bt = windower.ffxi.get_mob_by_target('t'), windower.ffxi.get_mob_by_target('bt')
    for _, x in ipairs(track.moves(now)) do
        local m = not x.state and windower.ffxi.get_mob_by_id(x.id)
        if m and m.valid_target and m.hpp > 0 then
            out[#out + 1] = {id = x.id, who = x.who, name = x.name, lands = x.lands, seen = x, ours = ours[m.claim_id] or false, far = math.sqrt(m.distance or 0), x = m.x, y = m.y,
                target = t and t.id == x.id and '<t>' or bt and bt.id == x.id and '<bt>' or nil}
        end
    end
    return out
end

-- The enemy to cast on: your target if your side is fighting it, or else the one your party is fighting.
local function read_foe(s, now)
    local profile = given.profile()
    local want = profile.magic
    if not (want.buffs.on or want.debuffs.on or want.burst.on or want.geo.on or want.dispel.on) then return end
    local party, ours = windower.ffxi.get_party() or {}, {}
    for id in pairs(s.party.ids) do ours[id] = true end
    for _, m in pairs(party) do if type(m) == 'table' and m.mob then ours[m.mob.id] = true end end
    local function alive(m) return m and m.spawn_type == 16 and m.valid_target and m.hpp > 0 end
    local m, target = s.target, '<t>'
    if not alive(m) or not (ours[m.claim_id] or s.engaged and m.claim_id == 0) then m, target = windower.ffxi.get_mob_by_target('bt'), '<bt>' end
    if not alive(m) or target == '<bt>' and not ours[m.claim_id] then return end
    return {id = m.id, name = m.name, target = target, far = math.sqrt(m.distance), x = m.x, y = m.y, body = m.model_size or 0, hpp = m.hpp, status = status.of(m.id, now), chain = shared.chains[m.id]}
end

-- You and your party, for healing: who is here, how hurt they are and what is on them.
-- Also returns the charmed players among them. They fight for the enemy, so they are only put to sleep.
function snapshot.read_members(player, me, buffs, now)
    local profile = given.profile()
    local party, zone, out = windower.ffxi.get_party() or {}, windower.ffxi.get_info().zone, {}
    local charmed = {}
    local places = {'p0', 'p1', 'p2', 'p3', 'p4', 'p5'}
    if profile.magic.who.alliance or profile.magic.raise.on and profile.magic.raise.alliance then
        for i = 10, 25 do if i < 16 or i > 19 then places[#places + 1] = 'a' .. i end end
    end
    for _, place in ipairs(places) do
        local m, i = party[place], place == 'p0' and 0 or 1
        local mob = i == 0 and me or m and m.mob
        -- Trusts are always in your area, and the game can flag them as charmed like a pet. Only a charmed player is left alone.
        local trust = i > 0 and place:sub(1, 1) == 'p' and mob and mob.is_npc == true
        if m and mob and m.name and m.name ~= '' and (trust or not m.zone or m.zone == zone) and (i == 0 or mob.valid_target ~= false) and (trust or i > 0 or not mob.charmed) then
            local list = mob.charmed and not trust and charmed or out
            local hp, hpp = m.hp or 0, m.hpp or 0
            if i == 0 then hp, hpp = player.vitals.hp or hp, player.vitals.hpp end
            if hp == 0 then hp = hpp * 20 end -- the game didn't say, so take 2000 as their full HP
            local most = i == 0 and player.vitals.max_hp or hpp > 0 and hp * 100 / hpp or 0
            if hpp == 0 then status.forget(mob.id) else shared.backoff['raise:' .. mob.id], shared.fails['raise:' .. mob.id] = nil, nil end -- back on their feet
            list[#list + 1] = {target = i == 0 and '<me>' or '<' .. place .. '>', id = mob.id, name = m.name, me = i == 0, job = i == 0 and player.main_job or status.job(mob.id, m.name), trust = i > 0 and mob.is_npc == true,
                ally = place:sub(1, 1) == 'a', -- in your alliance, but not in your own party
                dead = hpp == 0 and (mob.hpp or 0) == 0, mpp = m.mpp or 0,
                hpp = hpp, missing = math.max(0, most - hp), status = i == 0 and buffs or status.of(mob.id, now),
                x = mob.x, y = mob.y, far = i == 0 and 0 or math.sqrt(mob.distance or 1e6)}
        end
    end
    for _, m in ipairs(charmed) do m.asleep = magic.has(m, magic.SLEEP) or require('lib/area').sleeping(m.id, now) end
    return out, charmed
end

-- Is no other player in your party or alliance? One in another area counts too. The game shows nobody who is out of sight, so then a trust goes by its name.
local function alone()
    local trusts = {}
    for _, sp in pairs(trust_by_name) do trusts[plain(sp.party_name)] = true end
    for place, m in pairs(windower.ffxi.get_party() or {}) do
        if type(m) == 'table' and place ~= 'p0' and m.name and m.name ~= '' then
            local trust = place:sub(1, 1) == 'p' and (m.mob and m.mob.is_npc or not m.mob and trusts[plain(m.name)])
            if not trust then return false end
        end
    end
    return true
end
local alone_before -- what it was when you last weren't fighting

local function read_party(player)
    local party = windower.ffxi.get_party() or {}
    local out = {slots = {}, leader_id = party.party1_leader, count = 0, names = {}, ids = {[player.id] = true}, out = {}, others = {}}
    for i = 0, 5 do
        local m = party['p' .. i]
        if m and m.name and m.name ~= '' then
            out.count = out.count + 1
            local b = m.mob or {}
            out.slots[#out.slots + 1] = {i, m.name, 'zone ' .. tostring(m.zone), 'id ' .. tostring(b.id), 'npc ' .. tostring(b.is_npc), 'valid ' .. tostring(b.valid_target), 'charmed ' .. tostring(b.charmed)}
            if i > 0 then out.names[plain(m.name)] = true end
            if m.mob and m.mob.id then out.ids[m.mob.id] = true end
            if i > 0 and m.mob and m.mob.id == party.party1_leader then out.led_by = m.name end
            if i > 0 and not (m.mob and m.mob.is_npc) then out.others[#out.others + 1] = m.name end
        end
    end
    local pet = windower.ffxi.get_mob_by_target('pet')
    if pet then out.ids[pet.id] = true end
    out.alliance = (party.party2_count or 0) + (party.party3_count or 0) > 0
    -- With no other players you always lead. The game can still name the leader of a party you left.
    out.leader = #out.others == 0 or not party.party1_leader or party.party1_leader == 0 or party.party1_leader == player.id
    return out
end

snapshot.WS_REACH = 2.7 -- yalms
local enemies, threats = {}, {} -- living enemies around you, and those fighting you or your party, nearest first
local function look_around(now, me, party)
    if now - shared.looked_at < 0.5 and now >= shared.looked_at then return end
    enemies, threats, shared.looked_at = {}, {}, now
    local aggro = require('lib/aggro')
    for _, m in pairs(windower.ffxi.get_mob_array()) do
        if m.spawn_type == 16 and m.valid_target and m.hpp > 0 and m.distance < 2500 and math.abs((m.z or 0) - (me.z or 0)) < 10 then
            m.hitting_us = m.claim_id == 0 and aggro.on(m.id, party.ids, now) -- it came for you, but nobody has hit it yet
            enemies[#enemies + 1] = m
        end
    end
    table.sort(enemies, function(a, b) return a.distance < b.distance end)
    for _, m in ipairs(enemies) do
        if m.status == 1 and party.ids[m.claim_id] or m.hitting_us then threats[#threats + 1] = m end
    end
    local zone = res.zones[windower.ffxi.get_info().zone]
    if me.name and zone then require('lib/met').look(now, me.name, zone.en, enemies, windower.ffxi.get_mob_by_target('t'), party.ids, os.time()) end
end

-- Trusts that are out, by the name of the spell. Some share a name (Lion and Lion II), so prefer the one in your list.
local function trusts_out(party, spells, list)
    local found, listed = {}, set(list)
    for name, sp in pairs(trust_by_name) do
        local key = plain(sp.party_name)
        if party.names[key] and spells[sp.id] then
            local old = found[key]
            if not old or listed[name] or (not listed[old] and sp.id > trust_by_name[old].id) then found[key] = name end
        end
    end
    local out = {}
    for _, name in pairs(found) do out[#out + 1] = name end
    table.sort(out)
    return out
end

local still = {x = 0, y = 0, at = 0} -- where you last moved, and when
local aimed = {at = 0}               -- the enemy you have targeted, and since when
local drift = {}                     -- how far the enemy was a moment ago, to see it moving away
-- Everything there is to know right now, in one plain table. Nothing if you are not in the game yet.
function snapshot.take(now)
    local profile, on = given.profile(), given.on()
    local player = windower.ffxi.get_player()
    local info = windower.ffxi.get_info()
    local me = player and windower.ffxi.get_mob_by_target('me')
    local abilities = windower.ffxi.get_abilities()
    local recasts = windower.ffxi.get_ability_recasts()
    if not player or not me or not info.logged_in or not abilities or not recasts then return end
    local s = {now = now, on = on, tp = player.vitals.tp, hpp = player.vitals.hpp, have = {}, recast = {}, reaches = {}, buffs = {}, backoff = shared.backoff, running = shared.running and not route.walking(), path = moving}
    s.player, s.me, s.turn = player, me, require('lib/yours').view()
    s.engaged, s.drawn = player.status == 1, player.status == 1
    s.mpp, s.mp = player.vitals.mpp or 100, player.vitals.mp or 0
    local stores
    for _, b in ipairs(player.buffs) do
        if b == 187 then stores = true end
        s.buffs[b] = true
        if BLOCKED[b] then
            s.blocked = BLOCKED[b]
            if not ITEMS_STILL_WORK[b] then s.no_items = true end
            if not MAGIC_STILL_WORKS[b] then s.no_magic = 'you are ' .. BLOCKED[b] end
        elseif SILENCED[b] then s.no_magic = s.no_magic or 'you are silenced'
        end
    end
    magic.storing = stores and (magic.storing or now) or nil -- since when Sublimation has been storing MP
    s.stored = magic.storing and now - magic.storing or 0
    if s.buffs[MUDDLE] then s.no_items = true end
    local zone = res.zones[info.zone]
    local away
    if player.status == 2 or player.status == 3 then away = 'knocked out'
    elseif fisher.busy(rod) then away = 'fishing' -- everything else waits
    elseif player.status ~= 0 and player.status ~= 1 then away = 'busy or resting'
    elseif info.mog_house then away = 'in your Mog House'
    elseif zone and snapshot.TOWNS[zone.en] then s.town = true end -- buffs and food still go up before you head out, but no fighting
    if away then s.blocked, s.no_items, s.no_magic = away, true, 'you are ' .. away end
    if math.abs(me.x - still.x) + math.abs(me.y - still.y) > 0.05 then still.x, still.y, still.at = me.x, me.y, now end
    s.moving = now - still.at < 0.4
    if now < shared.busy_until then s.busy = shared.busy_text or 'Busy' end

    for _, list in ipairs({abilities.job_abilities, abilities.pet_commands or {}}) do -- the game keeps pet commands apart
        for _, id in ipairs(list) do
            local ja = res.job_abilities[id]
            if ja then s.have[ja.en] = true end
        end
    end
    for _, a in ipairs(profile.abilities) do
        local ja = ja_by_name[a.name]
        s.recast[a.name] = ja and recasts[ja.recast_id] or 0
        local x = pulling.moves[a.name] -- how far it reaches, in yalms. A blood pact goes by where your avatar is, so not those
        if x and x.kind == 'ja' and (x.ja.range or 0) > 0 and not x.ja.type:find('^BloodPact') then s.reaches[a.name] = x.yalms end
    end
    for name in pairs(spells.helpers) do s.recast[name] = (recasts[ja_by_name[name].recast_id] or 0) end
    s.recast['Afflatus Misery'] = recasts[ja_by_name['Afflatus Misery'].recast_id] or 0
    for _, name in ipairs(react.BASHES) do s.recast[name] = (recasts[ja_by_name[name].recast_id] or 0) end
    for name in pairs(attack.BOOSTS) do s.recast[name] = (recasts[ja_by_name[name].recast_id] or 0) end
    s.items = #profile.medicine.rules > 0 and count_items(now) or {}
    s.party, s.trusts = read_party(player), {}
    look_around(now, me, s.party)
    if shared.camp_check and shared.camp and math.sqrt((shared.camp.x - me.x) ^ 2 + (shared.camp.y - me.y) ^ 2) > profile.move.camp_range then shared.camp = nil end
    shared.camp_check = false
    s.route = route.seen() -- while you walk a route, that is your camp
    if on and profile.move.camp and not shared.camp and not s.route then
        shared.camp = {x = me.x, y = me.y}
        note('Camp set where you are')
    end
    for i = #shared.unreachable, 1, -1 do -- try again later, or once you have gone somewhere else
        local u = shared.unreachable[i]
        if now > u.till + 300 or (u.from.x - me.x) ^ 2 + (u.from.y - me.y) ^ 2 > 30 ^ 2 then table.remove(shared.unreachable, i) end
    end
    s.unreachable = {}
    for _, u in ipairs(shared.unreachable) do if now < u.till then s.unreachable[#s.unreachable + 1] = u end end
    s.camp = not s.route and profile.move.camp and profile.move.engage ~= 'off' and profile.move.engage ~= 'target' and shared.camp or nil
    s.enemies, s.threats = enemies, s.engaged and {} or threats
    s.fighting = s.drawn or #threats > 0
    s.alone = alone()
    if not s.fighting or alone_before == nil then alone_before = s.alone end
    s.company_changed = s.alone ~= alone_before -- a player joined or left in this fight
    if profile.move.engage == 'assist' and profile.move.assist ~= '' then
        local friend = windower.ffxi.get_mob_by_name((profile.move.assist:lower():gsub('^%l', string.upper)))
        local enemy = friend and friend.status == 1 and (friend.target_index or 0) > 0 and windower.ffxi.get_mob_by_index(friend.target_index)
        s.assist = enemy and enemy.id
    end
    local spells_known, cast = windower.ffxi.get_spells() or {}, windower.ffxi.get_spell_recasts() or {}
    s.spells, s.charges, s.powers = read_spells(player, spells_known, cast, s.buffs, now), read_charges(player, recasts), shared.powers
    local pet = windower.ffxi.get_mob_by_target('pet')
    s.pet_hpp = pet and (pet.hpp or 0) > 0 and pet.hpp or nil
    magic.roles.look(s, player, recasts, ja_by_name, pet, os.time())
    require('lib/auras').note(player.id, s.buffs, now) -- the game's list of your party leaves you out
    s.members, s.charmed = snapshot.read_members(player, me, s.buffs, now)
    s.enemy_casts = require('lib/bars').heard()
    s.waltzes = magic.heal.waltzes(s, recasts, ja_by_name)
    s.party.covered, s.party.recall = given.covered(s) -- by players who joined you, and who was out before that
    s.trust_party = require('lib/trustpresets').plan(profile.trusts, spells_known, s.party, shared.fails) -- from this job's list, or your preset
    for _, name in ipairs(s.trust_party.list) do
        local sp = trust_by_name[name]
        s.trusts[name] = {party_name = plain(sp.party_name), known = spells_known[sp.id], recast = (cast[sp.recast_id] or 0) / 60}
    end
    s.trusts_out, s.trust_fails = trusts_out(s.party, spells_known, s.trust_party.list), shared.trust_fails
    s.weapon, s.weapon_skill, s.ranged_skill = snapshot.main_weapon()
    s.aeonic_from = snapshot.aeonic_from(player, s.weapon)
    s.ws, s.all_ws = weaponskills(abilities.weapon_skills, s.weapon, s.weapon_skill, s.ranged_skill)
    s.broken, s.custom_pos, s.custom_note = shared.refused, shared.custom_pos, ''
    if profile.chain.mode == 'custom' and not profile.chain.off[s.weapon_skill] then
        local usable, steps = {}, {}
        for _, w in ipairs(s.all_ws) do usable[w.name] = w end
        for _, n in ipairs(profile.chain.custom[s.weapon_skill] or {}) do
            if usable[n] then steps[#steps + 1] = usable[n] else s.custom_note = "can't use " .. n .. ', using auto' end
        end
        if s.custom_note == '' then
            if #steps > 0 then s.custom = steps else s.custom_note = 'none saved for ' .. s.weapon_skill .. ', using auto' end
        end
    end

    local t = windower.ffxi.get_mob_by_target('t')
    if not t then aimed = {at = 0} end
    if t and t.spawn_type == 16 and t.valid_target and t.hpp > 0 then
        s.target = t
        s.lost_hate = require('lib/aggro').lost(t.id, player.id, s.party.ids, now) -- it is hitting somebody else in your party
        if aimed.id ~= t.id then aimed = {id = t.id, at = now} end
        s.target_at = aimed.at
        s.distance = math.sqrt(t.distance)
        s.body = (t.model_size or 0) + (me.model_size or 0)
        s.reach = 3 + s.body
        s.in_range = s.distance <= s.reach
        -- Weaponskills reach about 3 yalms from edge to edge. Leave some room, and more when it is moving away from you.
        local gap = s.distance - s.body
        if drift.id ~= t.id then drift, shared.ws_gap = {id = t.id, gap = gap, at = now, speed = 0}, nil
        elseif now - drift.at >= 0.2 then
            drift.speed = (gap - drift.gap) / (now - drift.at)
            drift.gap, drift.at = gap, now
        end
        s.ws_range = gap + math.max(0, drift.speed) * 0.5 <= (shared.ws_gap or snapshot.WS_REACH)
        s.leaving = not s.ws_range and gap <= (shared.ws_gap or snapshot.WS_REACH)
        s.chain = shared.chains[t.id]
    else
        s.engaged = false
    end
    -- If you stop fighting something that is still alive, don't attack it again by yourself.
    if s.engaged then
        shared.fighting, shared.left = t.id, nil
        if shared.leaving ~= t.id then shared.leaving = nil end
    elseif shared.fighting then
        shared.left = player.status == 0 and s.target and t.id == shared.fighting and t.id ~= shared.leaving and t.id or nil
        shared.fighting = nil
    elseif shared.left and (s.target or profile.move.engage ~= 'list' and profile.move.engage ~= 'any') then
        if not s.target or t.id ~= shared.left then shared.left = nil end
    elseif shared.left then -- when it picks enemies by itself, clearing your target is not a reason to start again
        local m = windower.ffxi.get_mob_by_id(shared.left)
        if not m or not m.valid_target or m.hpp == 0 then shared.left = nil end
    end
    s.left = shared.left
    local going = pulling.engaging -- an attack just sent: run in now, and stop waiting once the game says you are fighting
    if going and (s.engaged or now - going.at > 2 or s.target and s.target.id ~= going.id and now - going.at > 0.5) then
        if s.engaged and now < shared.busy_until then shared.busy_until, s.busy = now, nil end
        pulling.engaging, going = nil, nil
    end
    s.engaging = going ~= nil and s.target ~= nil and s.target.id == going.id
    s.foe, s.speed, s.immune, s.acting = read_foe(s, now), shared.speed, shared.immune, read_acting(s, now)
    if pulling.pulled then
        local m = windower.ffxi.get_mob_by_id(pulling.pulled.id)
        if s.engaged or not m or not m.valid_target or m.hpp == 0 or now - pulling.pulled.at > 60 then pulling.pulled = nil end
    end
    s.pulled, s.bringing = pulling.pulled, pulling.pulled and shared.homeward ~= nil and s.camp ~= nil
    s.pull_moves, s.pull_why = {}, pulling.why
    if profile.move.pull.on then
        local gear = windower.ffxi.get_items('equipment') or {}
        for _, name in ipairs(profile.move.pull.with) do
            local x = pulling.moves[name]
            local m = {kind = x.kind, yalms = x.yalms}
            if x.kind == 'ra' then
                m.known = (gear.range or 0) ~= 0 or (gear.ammo or 0) ~= 0
                m.ready = m.known and not s.blocked
            elseif x.kind == 'ja' then
                m.known = s.have[name]
                local able = m.known and not s.blocked
                m.recharging = able and (recasts[x.ja.recast_id] or 0) > 0
                m.ready = able and not m.recharging
            else
                m.known = snapshot.can_cast(x.sp, player, spells_known, s.buffs)
                local able = m.known and not s.no_magic and s.mp >= (x.sp.mp_cost or 0)
                m.recharging = able and (cast[x.sp.recast_id] or 0) > 0
                m.ready = able and not m.recharging
            end
            s.pull_moves[name] = m
        end
    end
    require('lib/supplies').look(s, profile, count_supplies(now))
    require('lib/lasts').look(s)
    require('lib/overkill').look(s)
    return s
end

return snapshot
