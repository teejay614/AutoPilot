--[[
BestInSlot: include('BestInSlot') as the last line of a job file.

The sets in your job file stay as the goal. When the job loads, this:
  1. reads everything you own, with augments and ranks, from Windower
  2. fills each piece you do not own with the best piece you do own for that kind of set, counting set bonuses
  3. in TP mode, changes gear with your haste buffs and with how often you are actually hitting
  4. knows which pieces you miss: see the need list, //ap needs

Commands:
  //gs c needs           the need list: what to go for on this job. //gs c wishlist does the same
  //gs c needs full      write the whole list to a file
  //gs c gearstatus      show haste, Dual Wield needed, hit rate and the TP gear in use
  //gs c autogear        turn the automatic TP gear on or off
  //gs c stats           show or hide your DT, haste, accuracy and hit rate in the gear box (see BestInSlot-Stats.lua)
After moving gear between bags: //gs reload
]]

local D = include('BestInSlot-Data')
local GS = gearswap
local res, extdata = GS.res, GS.extdata
local SLOTS = {[0] = 'main', 'sub', 'range', 'ammo', 'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist',
    'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
local SLOT_ID = {}
for id, name in pairs(SLOTS) do SLOT_ID[name] = id end
local ARMOR = {'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist', 'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
local CASTERS = S {'WHM', 'BLM', 'RDM', 'PLD', 'BRD', 'BLU', 'SCH', 'GEO', 'RUN', 'SMN'}

BIS = {auto = true, tier = 'TP', dw_need = 0, ready = false, D = D}

-- lib/gearfit.lua runs the job files of all your jobs apart from the game, for //ap fit and //ap export gear. Then this is
-- {cache = {}}: what is the same for every job, so it is only worked out once. Nothing is worn or shown then.
local report = BIS_REPORT
local cache = report and report.cache or {}
local breathe = function() end -- lets the game go on, while the need list is made. See BIS.build

-- Like coroutine.schedule, but not after you change jobs.
local function later(fn, seconds) coroutine.schedule(function() if not BIS.stopped then fn() end end, seconds) end

local function say(msg) windower.add_to_chat(207, 'Gear: ' .. msg) end

------------------------------------------------------------------------------------------------------------
-- Reading items
------------------------------------------------------------------------------------------------------------

-- Adds the stats found in a piece of item text to out. prefix is 'pet_' for the part about a pet.
local unknown -- collects the names of numbers that are not in D.alias, while a piece is read for the report
local function read_stats(text, out, prefix)
    for name, sign, number, percent in text:gmatch('([^%d]-)%s*([%+%-]?)(%d+)(%%?)') do
        name = name:lower():gsub('^[^%a]+', ''):gsub('[%s:]+$', '')
        local value = tonumber(number)
        if sign == '-' then value = -value end
        local stat
        local whole = name
        while name ~= '' do
            stat = D.alias[name]
            if stat ~= nil then break end
            name = name:match('^%S+%s+(.+)$') or ''
        end
        if stat == nil and unknown and whole ~= '' then table.insert(unknown, whole) end
        if stat then
            if stat:sub(1, 1) == '-' then stat = stat:sub(2); value = -value end
            if percent == '%' and (stat == 'hp' or stat == 'mp') then stat = stat .. 'pct' end -- "HP+10%" is not 10 HP
            stat = prefix .. stat
            out[stat] = (out[stat] or 0) + value
        end
    end
end

local PET = {Pet = true, Avatar = true, Automaton = true, Wyvern = true, Luopan = true}
local skipped -- collects the parts that only count now and then, like "Latent effect: ...", while a piece is read for them. always = the rest of its text
-- Where a label of more than one word starts, like "Latent effect:" or "On Firesdays:". Only for showing it: the numbers don't need it.
local LEADS = {'Citizens? of ', 'Latent', 'In areas', 'While ', 'Vs%. ', 'On %a+days?%s*$', 'Dusk to ', '%a+ weather%s*$', 'In %a+%s*$'}
local function label_start(label)
    local first
    for _, lead in ipairs(LEADS) do
        local at = label:find('%f[%a]' .. lead)
        if at and (not first or at < first) then first = at end
    end
    return first
end

-- "Citizen of Bastok: ..." counts only for citizens of that nation. True if that is you, false if not, nil if the text is about something else or it can't tell yet.
local NATIONS = {["San d'Oria"] = 0, Bastok = 1, Windurst = 2}
local home -- your nation's number, once the game has said it
local function citizen(label)
    local nation = NATIONS[label:match("%f[%a]Citizens? of ([%a' ]+)%s*$") or '']
    if not nation then return end
    home = home or (windower.ffxi.get_player() or {}).nation
    if home then return home == nation end
end

local function read_text(text, out)
    text = text:gsub('[\r\n]+', ' '):gsub('"', ''):gsub('％', '%%'):gsub('DEF:', 'DEF '):gsub('DMG:', 'DMG '):gsub('Delay:', 'Delay ')
    -- "Unity Ranking: Attack+10～15": count the low end, which everybody gets
    text = text:gsub('Unity Ranking:', ''):gsub('～%d+', '')
    local prefix, live, at, from = '', true, 1, 1 -- from: where the part we are in starts, with its label
    while true do
        local s, e, label = text:find('([%a][%a%(%)]*[^:%d]-):', at)
        if not s then break end
        -- the label is the last word or bracketed words before the colon
        local word = label:match('(%a+)%s*$') or label:match('(%a+)%s*%b()%s*$') or ''
        local cut = e - #word
        if live then read_stats(text:sub(at, cut - 1), out, prefix) end
        if skipped then
            local whole = label_start(label)
            local starts = whole and s + whole - 1 or cut
            if not live then table.insert(skipped, text:sub(from, starts - 1)) elseif prefix == '' then skipped.always = skipped.always .. text:sub(from, starts - 1) end
            from = starts
        end
        if word == 'ear' or word == 'hand' then   -- "Right ear:" and "Main hand:" stats count when worn there
            live, prefix = true, ''
            if label:find('Right ear%s*$') then out.right_only = 1 end
        elseif citizen(label) then
            live, prefix = true, ''
        else
            live, prefix = PET[word] == true, 'pet_'
        end
        at = e + 1
    end
    if live then read_stats(text:sub(at), out, prefix) elseif skipped then table.insert(skipped, text:sub(from)) end
    if live and skipped and prefix == '' then skipped.always = skipped.always .. text:sub(from) end
    return out
end

cache.text, cache.effects = cache.text or {}, cache.effects or {}
local text_cache = cache.text
local function item_text_stats(id)
    if not text_cache[id] then
        local entry = res.item_descriptions[id]
        local out = read_text(entry and entry.en or '', {})
        for stat, value in pairs(D.hidden[res.items[id].en:lower()] or {}) do out[stat] = (out[stat] or 0) + value end
        text_cache[id] = out
    end
    return text_cache[id]
end

local function rank_stats(id, rank, path)
    local info = D.ranks[res.items[id].en:lower()]
    if not info or not rank or rank <= 0 or (info.path and path and info.path ~= path) then return {} end
    if info.text then info.stats, info.text = read_text(info.text, {}), nil end
    rank = math.min(rank, info.max)
    if info.exact then return info.exact(rank) end
    local out = {}
    for stat, value in pairs(info.stats) do out[stat] = value * rank / info.max end
    return out
end

local function total_stats(id, augments, rank, path)
    local out = {}
    for stat, value in pairs(item_text_stats(id)) do out[stat] = value end
    for _, aug in ipairs(augments or {}) do
        aug = tostring(aug)
        if aug ~= 'none' and not aug:find('^System') and not aug:find('^Path') then read_text(aug, out) end
    end
    for stat, value in pairs(rank_stats(id, rank, path)) do out[stat] = (out[stat] or 0) + value end
    return out
end

local by_name, families = cache.by_name or {}, cache.families or {}
local function base_name(id) return (res.items[id].enl:lower():gsub('%s*%+%d+$', '')) end
local function plus(id) return tonumber(res.items[id].enl:match('%+(%d+)$')) or 0 end
local function index_items()
    if cache.by_name then return end
    cache.by_name, cache.families = by_name, families
    local n = 0
    for id, item in pairs(res.items) do
        n = n + 1
        if n % 500 == 0 then breathe() end
        if type(item) == 'table' and item.slots and item.jobs and item.enl then
            by_name[item.enl:lower()] = by_name[item.enl:lower()] or id
            by_name[item.en:lower()] = id
            if (item.level or 0) >= 99 then
                local base = base_name(id)
                families[base] = families[base] or {}
                table.insert(families[base], id)
            end
        end
    end
end

-- Which set bonus an item belongs to
local function set_family(id)
    local entry = res.item_descriptions[id]
    local text = entry and entry.en:gsub('[\r\n]+', ' ') or ''
    local set_text = text:match('Set:%s*(.+)$')
    if not set_text then return nil end
    local first = res.items[id].enl:lower():match('^(%S+)')
    if D.set_bonus[first] then return (not D.plus_one[first] or res.items[id].enl:find('+1', 1, true)) and first or nil end
    if first == 'boii' then return 'boii' end
    if set_text:find('Acc') and set_text:find('Ranged Acc') then return 'artifact' end
end

------------------------------------------------------------------------------------------------------------
-- What you own
------------------------------------------------------------------------------------------------------------
local owned, by_slot, elsewhere = {}, {}, {}   -- owned[id] = list of copies you can equip; elsewhere[id] = where it is
local put_away = {}                            -- by slot: copies in bags you can't equip from. Only for the report

-- One item in a bag, with everything we can read about it. at is its place in that bag.
local function read_copy(item, bag, at)
    breathe()
    local ok, decoded = pcall(extdata.decode, item)
    decoded = item.known or ok and decoded or {} -- known: from an export, see tools/best_sets.py
    local copy = {id = item.id, name = res.items[item.id].en, bag = bag, at = at, augments = decoded.augments, rank = decoded.rank, path = decoded.path, unsure = item.known and item.known.unsure}
    copy.stats = total_stats(item.id, copy.augments, copy.rank, copy.path)
    copy.family = set_family(item.id)
    return copy
end
BIS.read_copy = read_copy

-- The Blood Pact delay a Summoner has from job points: 5 seconds at 100 spent and 5 more at 1200
function BIS.summoner_gifts()
    local smn = player.main_job == 'SMN' and player.job_points and player.job_points.smn
    local spent = smn and smn.jp_spent or 0
    return (spent >= 100 and 5 or 0) + (spent >= 1200 and 5 or 0)
end

-- How much of a stat your job and merits give without gear, which counts towards its cap:
-- Fast Cast, Snapshot and Subtle Blow traits, a Thief's Treasure Hunter, and your spell interruption merits, 2% each
function BIS.without_gear(stat)
    if stat == 'th' then
        local function at(level)
            local n = 0
            for _, from in ipairs(D.th_trait.levels) do if level >= from then n = n + 1 end end
            return n
        end
        if player.main_job == 'THF' then return at(player.main_job_level or 99) end
        if player.sub_job == 'THF' then return math.min(D.th_trait.sub_most, at(player.sub_job_level or 49)) end
        return 0
    end
    if stat == 'sird' then return ((player.merits or {}).spell_interruption_rate or 0) * 2 end
    if stat == 'bpd2' then return BIS.summoner_gifts() end -- all of it stops at 30: 15 from the first kind, and these come off the second
    return (D.trait[player.main_job] or {})[stat] or 0
end

-- The HP ('regen') or MP ('refresh') your job traits give each tick. Main and support job don't add up: the best one counts.
function BIS.trait_tick(stat)
    local best = 0
    for _, job in ipairs({{player.main_job, player.main_job_level}, {player.sub_job or 'NONE', player.sub_job_level}}) do
        for _, step in ipairs((D.tick_traits[stat] or {})[job[1]] or {}) do
            if (job[2] or 0) >= step[1] then best = math.max(best, step[2]) end
        end
    end
    return best
end

-- The cap of a stat on your job: Treasure Hunter is 8 on Thief
function BIS.cap_for(stat, cap)
    if stat == 'th' then return D.th_cap[player.main_job] or D.th_cap.other end
    return cap
end

local function read_gear()
    local equippable = {}
    for _, bag in pairs(GS.equippable_item_bags) do equippable[bag.id] = true end
    local all, count = windower.ffxi.get_items(), 0
    if not all then return 0 end
    for bag_id, bag in pairs(res.bags) do
        local key = bag.en:lower():gsub(' ', '')
        for at, item in pairs(type(all[key]) == 'table' and all[key] or {}) do
            local r = type(item) == 'table' and item.id and item.id > 0 and res.items[item.id]
            if r and r.slots and r.jobs then
                if not equippable[bag_id] then
                    elsewhere[item.id] = elsewhere[item.id] or bag.en
                    if report and GS.check_wearable(item.id) then
                        local copy = read_copy(item, key, at)
                        copy.away = item.known and item.known.where or bag.en
                        for slot in pairs(SLOTS) do
                            if r.slots[slot] then put_away[slot] = put_away[slot] or {}; table.insert(put_away[slot], copy) end
                        end
                    end
                elseif GS.check_wearable(item.id) then
                    count = count + 1
                    local copy = read_copy(item, key, at)
                    owned[item.id] = owned[item.id] or {}
                    table.insert(owned[item.id], copy)
                    for slot in pairs(SLOTS) do
                        if r.slots[slot] then
                            by_slot[slot] = by_slot[slot] or {}
                            table.insert(by_slot[slot], copy)
                        end
                    end
                end
            end
        end
    end
    local ok, slips = pcall(function() return GS.require('slips').get_player_items() end)
    for slip_id, ids in pairs(ok and slips or {}) do -- not in the pcall: breathe() can't stop there
        for _, id in ipairs(ids) do
            elsewhere[id] = elsewhere[id] or res.items[slip_id].en
            local r = res.items[id]
            if report and r and r.slots and GS.check_wearable(id) then
                local copy = read_copy({id = id}, 'slip', id)
                copy.away = res.items[slip_id].en
                for slot in pairs(SLOTS) do
                    if r.slots[slot] then put_away[slot] = put_away[slot] or {}; table.insert(put_away[slot], copy) end
                end
            end
        end
    end
    return count
end

-- The pieces to aim for, with their top augments: by slot. From BestInSlot-Gear.lua, so without the internet.
-- job_only: what tools/bis.py found to be in a best set of this job. Without it all pieces with a choice of augments.
local function made_up(id, augments, rank, path)
    local copy = read_copy({id = id, known = {augments = augments, rank = rank, path = path}}, 'goal', 0)
    copy.goal = true
    return copy
end
local function goal_pieces(job_only)
    local out, swaps, chosen = {}, {}, {}
    for _, mine in ipairs({elsewhere, owned}) do for id in pairs(mine) do
        local reward = D.one_of[res.items[id].en]
        if reward then chosen[reward] = res.items[id].en end
    end end
    local function add(copy)
        -- you took another ring for this reward: this one is a swap. A better version of the same ring is not
        local have = job_only and chosen[D.one_of[copy.name] or '']
        local out = out
        if have and have:gsub(' %+1$', '') ~= copy.name:gsub(' %+1$', '') then out, copy.swap = swaps, have end
        for slot in pairs(SLOTS) do
            if res.items[copy.id].slots[slot] then out[slot] = out[slot] or {}; table.insert(out[slot], copy) end
        end
    end
    local cape = D.cape_first + player.main_job_id - 1
    if GS.check_wearable(cape) then
        for _, base in ipairs(D.cape.base) do
            for _, sap in ipairs(D.cape.sap) do
                for _, resin in ipairs(D.cape.resin) do add(made_up(cape, {base[1] .. '+30', D.cape.dust[base[2]], sap, resin})) end
            end
        end
    end
    local ids = job_only and D.gear.jobs[player.main_job] or {}
    if not job_only then for name in pairs(D.gear.augments) do table.insert(ids, by_name[name]) end end
    for _, id in ipairs(ids) do
        if res.items[id] and id ~= cape and GS.check_wearable(id) then
            local info = D.ranks[res.items[id].en:lower()]
            for _, text in ipairs(D.gear.augments[res.items[id].en:lower()] or {''}) do add(made_up(id, {text ~= '' and text or nil}, info and info.max or 0, info and info.path)) end
        end
    end
    return out, swaps
end

-- Your best owned version of the same piece (+4 before +3 ...), or nil
local function owned_version(id)
    local best
    for _, other in ipairs(families[base_name(id)] or {id}) do
        if owned[other] and (not best or plus(other) > plus(best)) then best = other end
    end
    if not best and owned[id] then best = id end
    return best
end

-- The version worth aiming for. Only job armor goes past +2, and that is the gear this moves up to +4.
local function top_version(id)
    local best = id
    for _, other in ipairs(families[base_name(id)] or {}) do
        if plus(other) > plus(best) then best = other end
    end
    return plus(best) >= 3 and best or id
end

------------------------------------------------------------------------------------------------------------
-- Scoring a whole set, with caps and set bonuses
------------------------------------------------------------------------------------------------------------
local bonuses = {} -- each is asked for again and again while sets are made
-- What n pieces of a set family give on top: {stat = value}. Boii has none here: its bonus is a chance, see score_set
function BIS.set_bonus(family, n)
    local key = family .. math.min(n, 5)
    if not bonuses[key] then
        local out = {}
        for stat, step in pairs(n >= 2 and (family == 'artifact' and D.artifact_bonus or D.set_bonus[family]) or {}) do
            out[stat] = type(step) == 'table' and step[math.min(n - 1, 4)] or type(step) == 'number' and step * math.min(n - 1, 4) or nil
        end
        bonuses[key] = out
    end
    return bonuses[key]
end

-- Which stats of a piece count for a kind of set: {[sc] = {[copy] = {stat, ...}}}. Most pieces have only a few of them, and sets are scored by the thousand.
-- So sc.w and the stats of a piece must not get new names once they have been scored: make another sc with D.mix, as ws_scenario and kind_for do.
local counting = setmetatable({}, {__mode = 'k'})
local function stats_that_count(copy, sc)
    local out = {}
    for stat in pairs(sc.w) do if copy.stats[stat] then out[#out + 1] = stat end end
    counting[sc][copy] = out
    return out
end

local function score_set(worn, sc)
    local total, families_worn = {}, {}
    local known = counting[sc]
    if not known then
        known = setmetatable({}, {__mode = 'k'})
        counting[sc] = known
    end
    for _, copy in pairs(worn) do
        local stats, names = copy.stats, known[copy] or stats_that_count(copy, sc)
        for i = 1, #names do
            local stat = names[i]
            total[stat] = D.highest[stat] and math.max(total[stat] or 0, stats[stat]) or (total[stat] or 0) + stats[stat]
        end
        if copy.family then families_worn[copy.family] = (families_worn[copy.family] or 0) + 1 end
    end
    for family, n in pairs(families_worn) do
        if n >= 2 then
            if family == 'boii' then
                total.da = (total.da or 0) + math.min(n, 5) / 3
            else
                for stat, value in pairs(BIS.set_bonus(family, n)) do total[stat] = (total[stat] or 0) + value end
            end
        end
    end
    -- "Damage taken" and "physical damage taken" share one cap of 50%, and so do "damage taken" and "magic damage taken"
    local left = sc.w.dt and math.max(0, 50 - (total.dt or 0)) or nil
    local score = 0
    for stat, value in pairs(total) do
        local w = sc.w[stat]
        if w and stat == 'acc' and sc.hit then
            -- below, together with DEX
        elseif w then
            local most = sc.cap[stat]
            if left and (stat == 'pdt' or stat == 'mdt') then most = math.min(most or left, left) elseif stat == 'dt' then most = math.min(most or 50, 50) end
            score = score + w * (most and math.min(value, most) or value)
        end
    end
    if sc.hit then score = score + sc.w.acc * math.min((total.acc or 0) + .75 * (total.dex or 0), sc.hit) end
    return score, total
end

local PAIRS = {left_ear = 'right_ear', right_ear = 'left_ear', left_ring = 'right_ring', right_ring = 'left_ring'}

local function usable_filler(copy, slot)
    if slot ~= 'ammo' then return true end
    -- never load arrows, bullets, throwing weapons, bait or pet food as "stat" ammo
    local r = res.items[copy.id]
    return not r.ammo_type and (r.damage or 0) == 0
end

-- one-handed weapon, two-handed weapon, shield, grip
local TWO_HANDED = {[1] = true, [4] = true, [6] = true, [7] = true, [8] = true, [10] = true, [12] = true}
local function weapon_kind(r)
    if r.shield_size then return 'shield' end
    if (r.skill or 0) == 0 then return 'grip' end
    return TWO_HANDED[r.skill] and 'two' or 'one'
end

-- Picks the best owned piece for each open slot. worn holds the pieces that stay.
local function solve(worn, open, sc, hands)
    local candidates = {}
    for _, slot in ipairs(open) do
        candidates[slot] = {}
        for _, copy in ipairs(by_slot[SLOT_ID[slot]] or {}) do
            local worth = copy.family ~= nil
            for stat in pairs(sc.w) do if copy.stats[stat] then worth = true end end
            if sc.need and not copy.stats[sc.need] and not (D.set_bonus[copy.family] or {})[sc.need] then worth = false end
            if copy.stats.right_only and slot == 'left_ear' then worth = false end
            if hands and hands[slot] and weapon_kind(res.items[copy.id]) ~= hands[slot] then worth = false end
            if worth and usable_filler(copy, slot) then table.insert(candidates[slot], copy) end
        end
    end
    for _ = 1, 3 do
        local changed = false
        for _, slot in ipairs(open) do
            breathe()
            local best, best_score = worn[slot], score_set(worn, sc)
            local before = worn[slot]
            for _, copy in ipairs(candidates[slot]) do
                if copy ~= worn[PAIRS[slot]] then
                    worn[slot] = copy
                    local s = score_set(worn, sc)
                    if s > best_score + 1e-6 then best, best_score = copy, s end
                end
            end
            worn[slot] = best
            if best ~= before then changed = true end
        end
        if not changed then break end
    end
    return worn
end

-- What to put in a gear set for this copy. Two copies of one item need their bags or augments named.
local function as_entry(copy, priority)
    local several = #owned[copy.id] > 1
    local augments = {}
    for _, aug in ipairs(copy.augments or {}) do
        if aug ~= 'none' and not tostring(aug):find('^System') then table.insert(augments, aug) end
    end
    if not several and not priority then return copy.name end
    return {name = copy.name, priority = priority, augments = several and #augments > 0 and augments or nil, bag = several and copy.bag or nil}
end

------------------------------------------------------------------------------------------------------------
-- What kind of set is this? path is like {'midcast', 'cure'}
------------------------------------------------------------------------------------------------------------
local SC = D.scenarios
local WS_STAT = {THF = 'dex', DNC = 'dex', BRD = 'dex', NIN = 'dex', WHM = 'mnd', RNG = 'agi', COR = 'agi', SMN = 'int', BLM = 'int', SCH = 'mnd'}
local SONGS = {'minuet', 'march', 'madrigal', 'ballad', 'lullaby', 'elegy', 'threnody', 'requiem', 'paeon', 'minne', 'mambo', 'etude',
    'carol', 'scherzo', 'aria', 'prelude', 'mazurka', 'hymnus', 'dirge', 'sirvente', 'finale', 'dummysongs', 'songs'}

local ws_cache = {}
local function ws_scenario(name, mode)
    local key = name .. '/' .. tostring(mode)
    if ws_cache[key] then return ws_cache[key] end
    local info, sc = D.ws[name], nil
    if not info then return nil end
    local kind, w = info[2], {}
    local base = kind == 'magic' and SC.ws_magic or kind == 'ranged' and SC.ws_ranged or kind == 'crit' and SC.ws_crit or SC.ws
    for _, stat in ipairs({'str', 'dex', 'vit', 'agi', 'int', 'mnd', 'chr'}) do
        w[stat] = (info[3][stat] or 0) * .9
    end
    if kind ~= 'magic' and kind ~= 'ranged' then w.str = w.str + .12; w.dex = w.dex + .08 end
    if kind == 'multi' then w.wsd, w.da, w.ta, w.qa, w.att, w.acc = .7, 1.3, 2.5, 3.8, .25, .5 end -- every hit is as strong as the first, so more hits it is
    if kind == 'hybrid' then w.mab, w.mdmg, w.macc = .6, .3, .3 end
    for stat, value in pairs(info.w or {}) do w[stat] = value end
    if info.notp then w.tpb = 0 end
    sc = D.mix(base, {w = w})
    if mode == 'PDL' then sc.w.pdl, sc.w.att = 4, 0 elseif mode == 'ACC' then sc.w.acc, sc.w.dex = 1, sc.w.dex + .5 end
    ws_cache[key] = sc
    return sc
end

local function generic_ws()
    local stat = WS_STAT[player.main_job]
    if not stat then return SC.ws end
    ws_cache[stat] = ws_cache[stat] or D.mix(SC.ws, {w = {[stat] = .6}})
    return ws_cache[stat]
end

-- The weapon skills of archery and marksmanship, by name
local shots
local function shot_with_a_gun_or_bow(name)
    if not shots then
        shots = {}
        for _, ws in pairs(res.weapon_skills) do if type(ws) == 'table' and (ws.skill == 25 or ws.skill == 26) then shots[ws.en] = true end end
    end
    return shots[name]
end

local function classify(path)
    local top, second, last = path[1]:lower(), path[2] and path[2]:lower() or '', path[#path]:lower()
    local all = table.concat(path, '.'):lower()
    local function has(...)
        for _, word in ipairs({...}) do if all:find(word, 1, true) then return true end end
    end
    if top == 'weapons' then return 'weapon' end
    if top == 'treasurehunter' then return SC.th end
    if top == 'movement' then return SC.move end
    if top == 'cursna_received' then return SC.cursnarecv end
    if top == 'dualwield' or top == 'jugs' or top == 'phantomroll' or top == 'fold' then return nil end
    if top == 'ws' then
        if second == '' then return generic_ws() end
        if D.ws[path[2]] then return ws_scenario(path[2], path[3]) end
        if has('meva') then return SC.ws_meva end
        if second == 'ra' or last == 'ra' then return SC.ws_ranged end
        if second == 'acc' then return SC.ws_acc elseif second == 'crit' then return SC.ws_crit elseif second == 'pdl' then return SC.ws_pdl
        elseif second == 'mab' then return SC.ws_magic elseif second == 'sb' then return SC.tp_sb end
        if Elemental_WS and Elemental_WS:contains(path[2]) then return SC.ws_magic end
        if shot_with_a_gun_or_bow(path[2]) then return SC.ws_ranged end
        return generic_ws()
    end
    if has('enmity', 'provoke', 'flash', 'animated flourish') then return SC.enmity end
    if top == 'ja' then return nil end
    if has('sird') then return SC.sird end
    if top == 'subtle_blow' then return SC.tp_sb end
    if top == 'offensemode' or top == 'impetus' or top == 'foot_work' then
        if last == 'acc' then return SC.tp_acc elseif last == 'dt' or last == 'pdt' or last == 'aoe' then return SC.tp_dt
        elseif last == 'meva' then return SC.tp_meva elseif last == 'pdl' then return SC.tp_capped elseif last == 'atk' then return SC.tp_atk
        elseif last == 'crit' then return SC.tp_crit elseif last == 'sb' then return SC.tp_sb end
        return SC.tp
    end
    if top == 'pet_midcast' or top == 'luopan' or top == 'ready' or all == 'idle.pet' or has('midcast.bp') then return SC.pet end
    if top == 'idle' or top == 'meva' or top == 'max_hp' then return has('meva') and SC.idle_meva or SC.idle end
    if top == 'waltz' then return SC.waltz end
    if top == 'step' or top == 'flourish' or top == 'samba' or top == 'jig' then return top == 'step' and SC.tp_acc or SC.macc end
    if top == 'quickdraw' then return last == 'stp' and SC.ra or last == 'acc' and SC.macc or SC.quickdraw end
    if top == 'geomancy' then return SC.geo end
    if top == 'helix' then return SC.nuke end
    if top == 'precast' then
        if second == '' then return SC.idle end
        if second == 'bp' then return SC.bp_delay end
        return second == 'ra' and SC.snap or SC.fc
    end
    if top == 'midcast' then
        if second == '' then return SC.idle end
        if second == 'ra' then return last == 'acc' and SC.ra_acc or SC.ra end
        if has('cursna') then return SC.cursna end
        if has('burst') then return SC.burst end
        if has('bluemagic.skill') then return SC.blue end
        if has('cure', 'cura', 'healing') then return SC.cure end
        if has('summon') then return SC.summon end
        for _, song in ipairs(SONGS) do if second == song then return SC.song end end
        if has('drain', 'aspir') then return SC.drain end
        if second == 'dark' and last == 'enhancing' then return SC.dark_self end
        if second == 'stun' then return SC.stun end
        if second == 'enfeebling' then return last == 'macc' and SC.enf_macc or last == 'potency' and SC.enf_pot or last == 'duration' and SC.enf_dur or SC.enf end
        if second == 'regen' then return SC.regen end
        if second == 'enhancing' and (last == 'skill' or last == 'elemental' or last == 'status') or has('temper', 'phalanx') then return SC.enh_skill end
        if has('bluemagic.acc', 'enfeeb', 'stun', 'dispelga', 'diaga', 'divine', 'cruel joke', 'feather tickle', 'entomb', 'reaving') then return SC.enf end
        if has('nuke', 'mab', 'impact', 'bluemagic', 'vagary') then return SC.nuke end
        if has('dark', 'drain', 'aspir') then return SC.dark end
        if has('utsusemi') then return SC.idle end
        return SC.enh
    end
    if S {'storms', 'embolden', 'perpetuance', 'enspell'}:contains(top) then return SC.enh end
    if top == 'saboteur' then return SC.enf end
    return nil
end

------------------------------------------------------------------------------------------------------------
-- What a set names and you don't have
------------------------------------------------------------------------------------------------------------
-- storage_wish: it is in a bag you can't wear from. BIS.no_weapon: weapons, shields and instruments, which are not scored. For //ap fit and //ap needs
local storage_wish = {}
BIS.no_weapon = {}

local function note_missing(id, slot)
    if owned[id] then return end
    if elsewhere[id] then storage_wish[id] = elsewhere[id]
    elseif slot == 'main' or slot == 'sub' or slot == 'range' then BIS.no_weapon[id] = true end
end

------------------------------------------------------------------------------------------------------------
-- Filling a job file's sets
------------------------------------------------------------------------------------------------------------
local function entry_parts(entry)
    if type(entry) == 'string' then return entry, nil, nil end
    if type(entry) == 'table' and type(entry.name) == 'string' then return entry.name, entry.augments, entry.priority end
end

local function is_gear(key, value)
    if type(key) ~= 'string' then return true end
    return GS.slot_map[key] ~= nil and (value == empty or type(value) ~= 'table' or type(value.name) == 'string')
end

local function matching_copy(id, augments, used)
    local any
    for _, copy in ipairs(owned[id] or {}) do
        if not used[copy] then
            if not augments then return copy, true end
            local real = {}
            for _, aug in ipairs(augments) do if not aug:find('^Path') then table.insert(real, aug) end end
            if #real == 0 then return copy, true end
            local ok, same = pcall(extdata.compare_augments, real, copy.augments)
            if ok and same then return copy, true end
            any = any or copy
        end
    end
    return any, false
end

local function goal_copy(id, augments)
    local info = D.ranks[res.items[id].en:lower()]
    return {id = id, family = set_family(id), stats = total_stats(id, augments, info and info.max, info and info.path)}
end

-- The best weapon you own of the same type
local function similar_weapon(id, slot, used)
    local want, best = res.items[id], nil
    for _, copy in ipairs(by_slot[SLOT_ID[slot]] or {}) do
        local r = res.items[copy.id]
        if not used[copy] and (r.skill or 0) == (want.skill or 0) and (r.skill or 0) ~= 0 and (r.damage or 0) > 1 then
            local value = (r.item_level or 0) * 1000 + r.damage
            if not best or value > best.value then best = {copy = copy, value = value} end
        end
    end
    return best and best.copy
end

-- Sets worn while casting may use any weapon with the right stats; sets for fighting keep the weapon type.
local function casting(path)
    local top = path[1]:lower()
    return top ~= 'weapons' and top ~= 'ws' and top ~= 'offensemode' and top ~= 'ja'
end

-- How far a set is with what has to be capped: physical and magic damage taken, haste
local function goals_of(total, sc)
    local dt, upto = total.dt or 0, D.goal.dt
    return sc.safe and math.min(upto, dt + (total.pdt or 0)) or 0, sc.safe and math.min(upto, dt + (total.mdt or 0)) or 0,
        sc.cap.haste and math.min(D.goal.haste, total.haste or 0) or 0
end

-- The ring AutoGear keeps on while you don't fight, over what the idle set has there. Not while you rest or fish. Returns its slot and the ring.
local function idle_ring(path)
    if path[1] ~= 'Idle' or path[2] == 'Resting' or path[2] == 'Fishing' or not Idle_Ring then return end
    local slot = Idle_Ring_Slot or 'right_ring'
    for _, copy in ipairs(by_slot[SLOT_ID[slot]] or {}) do if copy.name == Idle_Ring then return slot, copy end end
end

local function fill_set(set, path)
    local sc = classify(path)
    local weapon_set = sc == 'weapon'
    if weapon_set then sc = nil end
    local worn, used, open, goals, hands = {}, {}, {}, {}, {}
    local keys = {}
    for key, value in pairs(set) do
        if type(key) == 'string' and is_gear(key, value) then table.insert(keys, key) end
    end
    table.sort(keys, function(a, b)
        local na, nb = entry_parts(set[a]), entry_parts(set[b])
        local oa, ob = na and owned[by_name[na:lower()]] ~= nil or false, nb and owned[by_name[nb:lower()]] ~= nil or false
        if oa ~= ob then return oa end
        return a < b
    end)
    for _, key in ipairs(keys) do
        local entry, slot = set[key], SLOTS[GS.slot_map[key]]
        local name, augments, priority = entry_parts(entry)
        local id = name and by_name[name:lower()]
        if entry == empty or not name or name == '' then
            -- left alone
        elseif not id then
            BIS.unknown[name] = table.concat(path, '.')
        else
            local have = owned_version(id)
            -- An older version may be far behind other gear you own, so let the scoring decide. Ability sets want
            -- that exact piece, so there any version will do.
            if have and sc and plus(have) < plus(id) then have = nil end
            local copy = matching_copy(have or id, (have == id or not have) and augments or nil, used)
            local r = res.items[id]
            if copy then
                used[copy] = true
                worn[slot] = copy
                set[key] = as_entry(copy, priority)
                local top = top_version(id)
                if not owned[top] and res.items[top].en ~= copy.name and r.jobs[player.main_job_id] then goals[slot] = goal_copy(top) end
            elseif r.jobs[player.main_job_id] then
                set[key] = nil
                local ranged_ammo = slot == 'ammo' and ((r.damage or 0) > 0 or r.ammo_type)
                goals[slot] = goal_copy(top_version(id), augments)
                if sc and casting(path) and (slot == 'main' or slot == 'sub') then
                    table.insert(open, slot)
                    hands[slot] = weapon_kind(r)
                elseif slot == 'sub' and (r.damage or 0) <= 1 then
                    -- a shield or grip in a weapon set
                    solve(worn, {'sub'}, r.shield_size and SC.idle or SC.tp, {sub = weapon_kind(r)})
                    if worn.sub then set[key] = as_entry(worn.sub, priority) end
                elseif slot == 'main' or slot == 'sub' or slot == 'range' then
                    local other = (r.damage or 0) > 1 and similar_weapon(id, slot, used)
                    if other then
                        used[other] = true
                        worn[slot] = other
                        set[key] = as_entry(other, priority)
                    end
                elseif ranged_ammo then
                    set[key] = entry   -- leave real ammunition exactly as written
                elseif sc then
                    table.insert(open, slot)
                end
            else
                set[key] = nil
            end
        end
    end
    -- Fast Cast has no drawback in an empty slot, so look for more of it there too
    if sc == SC.fc and path[#path] == 'FastCast' then
        for _, slot in ipairs(ARMOR) do
            if not worn[slot] and not goals[slot] then table.insert(open, slot) end
        end
    end
    -- The other slots have to do without the ring of the set that the idle ring takes the place of
    local kept, ring = idle_ring(path)
    local function in_ring(fn, slot)
        if not kept or slot == kept then return fn() end
        local own = worn[kept]
        worn[kept] = ring
        local a, b, c, d = fn()
        worn[kept] = own
        return a, b, c, d
    end
    if sc and #open > 0 then
        local rest, last = {}, {}
        for _, slot in ipairs(open) do table.insert(slot == kept and last or rest, slot) end
        in_ring(function() solve(worn, rest, sc, hands) end)
        solve(worn, last, sc, hands)
        for _, slot in ipairs(open) do
            if worn[slot] then set[slot] = as_entry(worn[slot]) end
        end
    end
    -- goals: gear the set is waiting for, next to the best you had when it was made (tools/job_files.py). You wear it once you own it,
    -- if the set gets better by it and doesn't lose damage taken or haste
    for key, entry in pairs(type(set.goals) == 'table' and set.goals or {}) do
        local slot = SLOTS[GS.slot_map[key]]
        local name, augments = entry_parts(entry)
        local id = name and by_name[name:lower()]
        if slot and id and res.items[id].jobs[player.main_job_id] then
            local have = owned_version(id)
            if have and plus(have) >= plus(id) then
                local copy = matching_copy(have, have == id and augments or nil, used)
                if copy and sc then
                    local before = worn[slot]
                    local function rate()
                        local score, total = score_set(worn, sc)
                        return score, goals_of(total, sc)
                    end
                    local score, pdt, mdt, haste = in_ring(rate, slot)
                    worn[slot] = copy
                    local better, a, b, c = in_ring(rate, slot)
                    if better > score and a >= pdt and b >= mdt and c >= haste then
                        used[copy] = true
                        local at = slot
                        for _, other in ipairs(keys) do if SLOTS[GS.slot_map[other]] == slot then at = other end end
                        set[at] = as_entry(copy, set[at] and select(3, entry_parts(set[at])))
                    else worn[slot] = before end
                end
            else goals[slot] = goals[slot] or goal_copy(top_version(id), augments) end
        end
    end
    for slot, goal in pairs(goals) do note_missing(goal.id, slot) end
end

local function walk(set, path, seen)
    if seen[set] then return end
    seen[set] = true
    if #path > 0 then breathe() fill_set(set, path) end
    local children = {}
    for key, value in pairs(set) do
        if not is_gear(key, value) and type(value) == 'table' and key ~= 'naked' and key ~= 'goals' then table.insert(children, key) end
    end
    table.sort(children)
    for _, key in ipairs(children) do
        path[#path + 1] = key
        walk(set[key], path, seen)
        path[#path] = nil
    end
end

local function gear_in(set)
    local out = {}
    for key, value in pairs(set or {}) do
        if type(key) == 'string' and is_gear(key, value) then out[SLOTS[GS.slot_map[key]]] = value end
    end
    return out
end
local function is_blank(set) return type(set) == 'table' and next(gear_in(set)) == nil end

-- The owned pieces named by a set
local function copies_of(set)
    local worn, used = {}, {}
    for slot, entry in pairs(gear_in(set)) do
        local name, augments = entry_parts(entry)
        local id = name and by_name[name:lower()]
        local copy = id and matching_copy(id, augments, used)
        if copy then used[copy] = true; worn[slot] = copy end
    end
    return worn
end

-- What the pieces of a set add up to, by their names and augments, whether you own them or not. For the gear box.
function BIS.set_stats(set)
    index_items()
    local total = {}
    for _, entry in pairs(gear_in(set)) do
        local name, augments = entry_parts(entry)
        local id = name and by_name[name:lower()]
        if id then
            for stat, value in pairs(total_stats(id, type(augments) == 'table' and augments or nil)) do total[stat] = (total[stat] or 0) + value end
        end
    end
    return total
end

local function write_back(set, worn, slots)
    for _, slot in ipairs(slots) do
        if worn[slot] then set[slot] = as_entry(worn[slot]) end
    end
end

-- Adding ammo would take off an instrument, animator, handbell or gun, and that resets TP
local function uses_range()
    for _, group in ipairs({sets.OffenseMode, sets.Idle, sets.WS}) do
        if type(group) == 'table' and gear_in(group).range then return true end
    end
    for mode, weapon in pairs(sets.Weapons or {}) do
        if mode ~= 'Fishing' and type(weapon) == 'table' and gear_in(weapon).range then return true end
    end
    return player.main_job == 'RNG' or player.main_job == 'COR'
end

-- Builds complete sets where the job file has none
local function build_missing_sets()
    local function build(parent, key, sc, slots)
        if type(parent) == 'table' and is_blank(parent[key]) then
            write_back(parent[key], solve({}, slots, sc), slots)
        end
    end
    -- the include stops with an error on a nuke when this set is missing
    if type(sets.Midcast) == 'table' and sets.Midcast.Nuke == nil then
        sets.Midcast.Nuke = {}
        build(sets.Midcast, 'Nuke', SC.nuke, ARMOR)
    end
    if CASTERS:contains(player.main_job) then
        build(sets.Midcast, 'Cure', SC.cure, ARMOR)
        build(sets.Midcast, 'Enhancing', SC.enh, ARMOR)
        build(sets.Midcast, 'Enfeebling', SC.enf, ARMOR)
        build(sets.Midcast, 'Nuke', SC.nuke, ARMOR)
        build(sets.Midcast, 'Burst', SC.burst, ARMOR)
    end
    build(sets.Precast, 'FastCast', SC.fc, ARMOR)
    if is_blank(sets.OffenseMode) then
        sets.OffenseMode.TP, sets.OffenseMode.DT = sets.OffenseMode.TP or {}, sets.OffenseMode.DT or {}
        build(sets.OffenseMode, 'TP', SC.tp, ARMOR)
        build(sets.OffenseMode, 'DT', SC.tp_dt, ARMOR)
    end
    build(sets, 'WS', generic_ws(), ARMOR)
    if type(sets.WS) == 'table' then
        -- a few accuracy pieces over whichever weapon skill set is in use
        build(sets.WS, 'ACC', SC.ws_acc, {'neck', 'waist', 'right_ear', 'right_ring'})
        -- a set for each weapon skill the file leaves blank or never mentions, for weapon types this job swaps to
        local types = {}
        for _, weapon in pairs(sets.Weapons or {}) do
            if type(weapon) == 'table' then
                for _, slot in ipairs({'main', 'range'}) do
                    local name = entry_parts(gear_in(weapon)[slot])
                    local id = name and by_name[name:lower()]
                    if id then types[res.items[id].skill or 0] = true end
                end
            end
        end
        for name, info in pairs(D.ws) do
            if types[info[1]] and (sets.WS[name] == nil or is_blank(sets.WS[name])) then
                sets.WS[name] = sets.WS[name] or {}
                local slots = {'ammo', unpack(ARMOR)}
                if info[1] >= 25 or uses_range() then slots = ARMOR end
                write_back(sets.WS[name], solve({}, slots, ws_scenario(name)), slots)
            end
        end
    end
end

------------------------------------------------------------------------------------------------------------
-- Haste, Dual Wield and hit rate
------------------------------------------------------------------------------------------------------------
local tiers, last_key = {}, nil
local heard = {haste = nil, marches = {}}
local swings, blocked = {hit = 0, total = 0, crit = 0, mob = nil}, {} -- crit: of the hits
BIS.swings = swings -- for the hit and crit rate in the gear box
local rounds = {total = 0, double = 0, triple = 0} -- your attacks, each hand counted apart, and how many swung twice, or three times or more
BIS.rounds = rounds -- for the double attack rate in the gear box. Not per monster, as it is the same on all of them

local function dual_wield_trait()
    local function trait(job, level, main)
        if not job or not level then return 0 end
        local spent = main and player.job_points and player.job_points[job:lower()] and player.job_points[job:lower()].jp_spent or 0
        local steps = {
            NIN = {{10, 10}, {25, 15}, {45, 25}, {65, 30}, {85, 35}},
            DNC = {{20, 10}, {40, 15}, {60, 25}, {80, 30}},
            THF = {{83, 10}, {90, 15}, {98, 25}},
            BLU = {{80, 10}, {89, 15}, {99, 25}},
        }
        local value = 0
        for _, step in ipairs(steps[job] or {}) do if level >= step[1] then value = step[2] end end
        if main and spent >= 550 and (job == 'THF' or job == 'DNC') then value = value + 5 end
        return value
    end
    return math.max(trait(player.main_job, player.main_job_level, true), trait(player.sub_job, player.sub_job_level, false))
end

-- What you hold in this weapon mode.
local function weapon_setup()
    index_items()
    local function kind(entry)
        local name = entry and entry_parts(entry)
        local id = name and by_name[name:lower()]
        return id and weapon_kind(res.items[id]) or nil
    end
    local weapons = sets.Weapons and sets.Weapons[state.WeaponMode.value]
    weapons = type(weapons) == 'table' and gear_in(weapons) or {}
    local two_hand = kind(weapons.main) == 'two'
    local second = not weapons.sub or kind(weapons.sub) == 'one'
    return two_hand, dual_wield_trait() > 0 and not two_hand and second
end

function BIS.magic_haste()
    local total = 0
    if buffactive[33] then total = total + (heard.haste or 15) end
    if buffactive[580] then total = total + D.haste.geo end
    if buffactive[228] then total = total + D.haste.embrava end
    if buffactive[604] then total = total + D.haste.mighty_guard end
    local count = tonumber(buffactive[214]) or (buffactive[214] and 1) or 0
    for _, value in pairs(heard.marches) do
        if count > 0 then total = total + value; count = count - 1 end
    end
    total = total + count * D.haste.unknown_march
    return math.min(total, D.haste.magic_cap)
end

-- two_hand: whether the weapon you hold now is two-handed. Without it, the weapon of your weapon mode counts.
function BIS.ja_haste(two_hand)
    local total = 0
    if buffactive[370] then total = total + (player.main_job == 'DNC' and D.haste.samba_dnc or D.haste.samba) end
    if two_hand == nil then two_hand = weapon_setup() end
    if two_hand and buffactive[353] then total = total + D.haste.hasso end
    if two_hand and buffactive[64] then total = total + D.haste.last_resort end
    return math.min(total, D.haste.ja_cap)
end

-- Dual Wield wanted from gear so that total delay reduction just reaches 80%
function BIS.dual_wield_needed()
    local left = 1 - (D.haste.gear_cap + BIS.magic_haste() + BIS.ja_haste()) / 100
    return math.max(0, math.ceil((1 - .2 / left) * 100 - dual_wield_trait() - .001))
end

-- The cheapest owned Dual Wield pieces that cover the need
local function dual_wield_set(need, base)
    local out, worn, total = {}, copies_of(base), 0
    for _, copy in pairs(worn) do total = total + (copy.stats.dw or 0) end
    while total < need do
        local best
        local now = score_set(worn, SC.tp)
        for _, slot in ipairs(ARMOR) do
            if not out[slot] then
                local before = worn[slot]
                for _, copy in ipairs(by_slot[SLOT_ID[slot]] or {}) do
                    local dw = copy.stats.dw
                    if dw and dw > (before and before.stats.dw or 0) and copy ~= worn[PAIRS[slot]] then
                        dw = dw - (before and before.stats.dw or 0)
                        worn[slot] = copy
                        local cost = (now - score_set(worn, SC.tp)) / math.min(dw, need - total)
                        -- past about 3 points of other stats per 1% Dual Wield the swap loses more than it gives
                        if cost < 3 and (not best or cost < best.cost) then best = {slot = slot, copy = copy, cost = cost, dw = dw} end
                    end
                end
                worn[slot] = before
            end
        end
        if not best then break end
        out[best.slot], worn[best.slot] = as_entry(best.copy), best.copy
        total = total + best.dw
    end
    return out, total
end

local function build_tiers()
    local base = {}
    for slot, entry in pairs(gear_in(sets.OffenseMode)) do base[slot] = entry end
    for slot, entry in pairs(gear_in(sets.OffenseMode.TP)) do base[slot] = entry end
    tiers.TP = base
    local function tier(sc)
        local set = {}
        for slot, entry in pairs(base) do set[slot] = entry end
        write_back(set, solve(copies_of(base), ARMOR, sc), ARMOR)
        return set
    end
    if type(sets.OffenseMode.ATK) == 'table' and next(gear_in(sets.OffenseMode.ATK)) then
        tiers.ATK = {}
        for slot, entry in pairs(base) do tiers.ATK[slot] = entry end
        for slot, entry in pairs(gear_in(sets.OffenseMode.ATK)) do tiers.ATK[slot] = entry end
    else tiers.ATK = tier(SC.tp_atk) end
    if BIS.own_acc_set then
        tiers.ACC = {}
        for slot, entry in pairs(base) do tiers.ACC[slot] = entry end
        for slot, entry in pairs(gear_in(sets.OffenseMode.ACC)) do tiers.ACC[slot] = entry end
    else
        tiers.ACC = tier(SC.tp_acc)
        sets.OffenseMode.ACC = sets.OffenseMode.ACC or {}
        for slot, entry in pairs(tiers.ACC) do sets.OffenseMode.ACC[slot] = entry end
    end
    BIS.tiers = tiers
end

local function replace_gear(set, gear)
    for key in pairs(gear_in(set)) do set[key] = nil end
    for _, key in ipairs({'ear1', 'ear2', 'ring1', 'ring2', 'lear', 'rear', 'learring', 'rearring', 'lring', 'rring', 'ranged'}) do set[key] = nil end
    for slot, entry in pairs(gear) do set[slot] = entry end
end

local function update_gear()
    if not is_Busy then
        windower.send_command('gs c update auto')
    else
        later(function() windower.send_command('gs c update auto') end, 2)
    end
end

-- Puts the right TP and Dual Wield gear in place; the job file then layers aftermath, Treasure Hunter etc. on top.
function BIS.refresh()
    if not BIS.ready then return end
    local tier = BIS.auto and state.OffenseMode.value == 'TP' and BIS.tier or 'TP'
    local _, dual = weapon_setup()
    local need = dual and (BIS.auto and BIS.dual_wield_needed() or 99) or 0
    local key = tier .. need .. tostring(dual)
    if key == last_key then return end
    last_key, BIS.dw_need = key, need
    sets.OffenseMode.TP = sets.OffenseMode.TP or {}
    replace_gear(sets.OffenseMode.TP, tiers[tier])
    -- AutoGear wears sets.DualWield whenever you have the trait, even with a two-handed weapon
    sets.DualWield = sets.DualWield or {}
    local pieces = {}
    BIS.dual, BIS.dw_worn = dual, 0
    if dual then pieces, BIS.dw_worn = dual_wield_set(need, tiers[tier]) end
    replace_gear(sets.DualWield, pieces)
    update_gear()
end

local function set_tier(tier, why)
    if tier == BIS.tier then return end
    BIS.tier = tier
    swings.hit, swings.total, swings.crit = 0, 0, 0
    local names = {ATK = 'attack', TP = 'balanced', ACC = 'accuracy'}
    if state.OffenseMode.value == 'TP' and BIS.auto then say(why .. ' - using ' .. names[tier] .. ' TP gear') end
    BIS.refresh()
end

-- Hit rate caps at 95% (99% for a one-handed main hand), so a steady 92%+ means accuracy to spare.
function BIS.count_swings(hit, total, mob, crit)
    if mob ~= swings.mob then swings.hit, swings.total, swings.crit, swings.mob = 0, 0, 0, mob end
    swings.hit, swings.total, swings.crit = swings.hit + hit, swings.total + total, swings.crit + (crit or 0)
    if not BIS.auto or state.OffenseMode.value ~= 'TP' then return end
    local rate = swings.hit / swings.total
    local percent = ('Hitting %d%%'):format(rate * 100)
    -- a few unlucky misses are normal, so a small sample has to look really bad
    if ((swings.total >= 15 and rate < .6) or (swings.total >= 30 and rate < .82)) and BIS.tier ~= 'ACC' then
        blocked[mob .. BIS.tier] = os.clock() + 600    -- do not retry this gear on this monster for 10 minutes
        set_tier(BIS.tier == 'ATK' and 'TP' or 'ACC', percent)
    elseif swings.total >= 30 then
        if rate >= .92 and BIS.tier ~= 'ATK' then
            local up = BIS.tier == 'ACC' and 'TP' or 'ATK'
            if (blocked[mob .. up] or 0) < os.clock() then set_tier(up, percent) end
        end
        if swings.total >= 60 then swings.hit, swings.total, swings.crit = swings.hit / 2, swings.total / 2, swings.crit / 2 end
    end
end

-- Counts the swings of one attack for each hand: two is a double attack, more a triple or better. Kicks and Daken's throws are not counted.
-- An attack that starts with a miss is left out, as Zanshin swings again after a miss and looks the same.
function BIS.count_rounds(actions)
    for hand = 0, 1 do
        local n, missed = 0, false
        for _, action in ipairs(actions) do
            if action.animation == hand then
                n = n + 1
                if n == 1 then missed = action.message == 15 end
            end
        end
        if n > 0 and not missed then
            rounds.total = rounds.total + 1
            if n == 2 then rounds.double = rounds.double + 1 elseif n > 2 then rounds.triple = rounds.triple + 1 end
        end
    end
    if rounds.total >= 200 then rounds.total, rounds.double, rounds.triple = rounds.total / 2, rounds.double / 2, rounds.triple / 2 end -- so a change of gear shows
end

-- What you heard give you HP, MP or TP each tick: {refresh = {name, amount, at = when the buff was last there}}
local giving = {}
local function has_buff(id)
    for _, buff in pairs((windower.ffxi.get_player() or {}).buffs or {}) do if buff == id then return true end end
    return false
end
BIS.has_buff = has_buff

-- Remembers a spell that landed on you, or a drink you took. A drink does nothing while you have the buff from something else.
local function hear_tick(act)
    local spell = act.category == 4 and D.tick_spells[act.param]
    local gives = spell and {refresh = spell} or act.category == 5 and D.tick_items[act.param]
    if not gives then return end
    for _, target in pairs(act.targets or {}) do
        local hit = target.actions and target.actions[1]
        if target.id == player.id and not (hit and hit.message == 75) then -- 75: no effect, so what you have is stronger
            for stat, amount in pairs(gives) do
                if spell or not has_buff(D.tick_buffs[stat][1]) then
                    giving[stat] = {res[spell and 'spells' or 'items'][act.param].en, amount, at = os.clock(), least = spell and true or nil}
                end
            end
        end
    end
end

-- What gives you this stat each tick as a buff: its name, its amount, and whether it can be more, by the caster's gear. When the buff is on but nobody saw what gave it: its name alone.
function BIS.buff_tick(stat)
    local buff, from = D.tick_buffs[stat], giving[stat]
    if not has_buff(buff[1]) then
        if from and os.clock() - from.at > 15 then giving[stat] = nil end -- it ended, or never came. Not at once: while you zone the game tells no buffs
        return
    end
    if not from then return buff[2] end
    from.at = os.clock()
    return from[1], from[2], from.least
end

local HIT, MISS = {[1] = true, [67] = true, [352] = true, [353] = true, [576] = true, [577] = true}, {[15] = true, [63] = true, [354] = true}
local CRIT = {[67] = true, [353] = true}
function BIS.on_action(act)
    if not act or not player then return end
    hear_tick(act)
    if act.actor_id == player.id and (act.category == 1 or act.category == 2) then
        for _, target in pairs(act.targets or {}) do
            local hit, total, crit = 0, 0, 0
            if act.category == 1 then BIS.count_rounds(target.actions or {}) end
            for _, action in pairs(target.actions or {}) do
                if HIT[action.message] then hit, total = hit + 1, total + 1 elseif MISS[action.message] then total = total + 1 end
                if CRIT[action.message] then crit = crit + 1 end
            end
            if total > 0 then
                local mob = windower.ffxi.get_mob_by_id(target.id)
                BIS.count_swings(hit, total, mob and mob.name or '?', crit)
            end
        end
    elseif act.category == 4 then
        local haste, march = D.haste.spells[act.param], D.haste.marches[act.param]
        if haste or march then
            for _, target in pairs(act.targets or {}) do
                if target.id == player.id then
                    if haste then heard.haste = haste else heard.marches[act.param] = march end
                    later(BIS.refresh, .5)
                end
            end
        end
    end
end

------------------------------------------------------------------------------------------------------------
-- Hooking into the job file
------------------------------------------------------------------------------------------------------------
-- pause: with it, it works in many small steps and has to run in a coroutine
function BIS.build(pause)
    breathe = pause or breathe
    BIS.unknown = {}
    if report and not BIS.raw then -- the sets as the file has them, before anything is filled in
        BIS.raw = {}
        local function keep(set, path, seen)
            if seen[set] then return end
            local gear = {}
            for key, value in pairs(set) do
                if type(key) == 'string' and is_gear(key, value) then gear[SLOTS[GS.slot_map[key]]] = value end
            end
            BIS.raw[table.concat(path, '\0')] = gear
            seen[set] = true
            for key, value in pairs(set) do
                if type(key) == 'string' and not is_gear(key, value) and type(value) == 'table' and key ~= 'goals' then
                    path[#path + 1] = key
                    keep(value, path, seen)
                    path[#path] = nil
                end
            end
            seen[set] = nil
        end
        keep(sets, {}, {})
    end
    local count = read_gear()
    -- Right after logging in the bags can still be empty. Filling sets then would strip them.
    if count < 20 then
        owned, by_slot, elsewhere = {}, {}, {}
        return false
    end
    index_items()
    if report and report.next then -- tools/bis.py: every cape and every choice of augments
        for slot, list in pairs(goal_pieces()) do
            by_slot[slot] = by_slot[slot] or {}
            for _, copy in ipairs(list) do table.insert(by_slot[slot], copy); owned[copy.id] = owned[copy.id] or {copy} end
        end
    end
    -- Relic, mythic and empyrean weapons have several stages with one name: use the one you own
    for id in pairs(owned) do
        by_name[res.items[id].enl:lower()], by_name[res.items[id].en:lower()] = id, id
    end
    -- Does the job file have a real accuracy set, or just a copy of the TP one?
    BIS.own_acc_set = false
    local base, tp = gear_in(sets.OffenseMode), gear_in(sets.OffenseMode.TP)
    for slot, entry in pairs(gear_in(sets.OffenseMode.ACC)) do
        if entry_parts(entry) ~= entry_parts(tp[slot] or base[slot]) then BIS.own_acc_set = true end
    end
    walk(sets, {}, {})
    -- something to run in, whichever slot it is
    if type(sets.Movement) == 'table' then
        local runs = false
        for _, copy in pairs(copies_of(sets.Movement)) do if copy.stats.move then runs = true end end
        if not runs then write_back(sets.Movement, solve({}, {'right_ring', 'feet', 'legs'}, SC.move), {'right_ring', 'feet', 'legs'}) end
    end
    build_missing_sets()
    build_tiers()
    BIS.ready = true
    return true
end

------------------------------------------------------------------------------------------------------------
-- Where does your gear fit? For //ap fit, after BIS.build()
------------------------------------------------------------------------------------------------------------

-- What a piece does that the numbers leave out: a phrase without a number, and the numbers we have no name for.
local VAGUE = {'Enhances', 'Augments', 'Occ', 'Latent', 'Adds', 'Increases', 'Converts', 'Depending', 'TP not depleted', 'Same elemental'}
local function effects(id)
    if cache.effects[id] then return cache.effects[id] end
    local entry, out = res.item_descriptions[id], {}
    local text = entry and entry.en:gsub('[\r\n]+', ' ') or ''
    local whole = text
    text = text:gsub('Unity Ranking:.*$', '')
    if set_family(id) then text = text:gsub('Set:.*$', '') end
    if not D.hidden[res.items[id].en:lower()] then
        local first
        for _, word in ipairs(VAGUE) do
            local at = text:find(word, 1, true)
            if at and (not first or at < first) then first = at end
        end
        out.vague = first and text:sub(first, first + 59):gsub('"', ''):gsub('[\128-\255]+', '-'):gsub('%s+$', '') or nil
    end
    unknown = {}
    read_text(whole, {})
    local names = {}
    for _, name in ipairs(unknown) do
        local dull = false
        for _, word in ipairs(D.dull) do if name:find(word, 1, true) then dull = true end end
        if not dull and name:find('%a%a%a') then table.insert(names, name) end
    end
    unknown = nil
    out.names = names[1] and table.concat(names, ', ', 1, math.min(#names, 3)) or nil
    cache.effects[id] = out
    return out
end
BIS.effects = effects

-- The pieces you really wear in a set, with the sets it goes on top of (see AutoGear.lua).
local function worn_in(path)
    local gear, at = {}, sets
    local function add(set) for slot, entry in pairs(gear_in(set)) do gear[slot] = entry end end
    if path[1] == 'Midcast' then add(sets.Idle) end
    for i, name in ipairs(path) do
        at = at[name]
        add(at)
        if i == 1 and name == 'Precast' and path[2] and path[2] ~= 'RA' then add(at.FastCast) end
    end
    local worn, slot, ring = copies_of(gear), idle_ring(path)
    if slot then worn[slot] = ring end
    return worn, gear_in(at)
end

-- pause() is called often, so this can be spread over many frames. Returns
-- swaps: pieces that score higher than what a set has, best first; pieces: for each thing you could wear, by its bag and place,
-- in how many sets it is, the most it adds to another one, and where it comes closest to what is worn; sets: how many sets were scored.
function BIS.fit(pause)
    local swaps, by_swap, pieces, scored, done = {}, {}, {}, 0, {}
    local function piece(copy)
        local key = copy.bag .. ' ' .. copy.at
        pieces[key] = pieces[key] or {id = copy.id, sets = 0}
        return pieces[key]
    end
    local function judge(path, sc, worn, own)
        local label = table.concat(path, '.')
        local now = score_set(worn, sc)
        local whole = math.max(now, sc.ref or 60)
        local fighting = path[1] == 'OffenseMode' or path[1] == 'WS'
        local overlay = sc.need == 'th' or sc.need == 'move' -- only its own pieces go on, over anything else
        local kept = idle_ring(path)
        for _, slot in ipairs({'ammo', unpack(ARMOR)}) do
            local before, best, best_gain = worn[slot], nil, 0
            worn[slot] = nil
            local without = score_set(worn, sc)
            local part = now - without -- what this piece brings
            worn[slot] = before
            if before and slot ~= kept and (not overlay or own[slot]) and usable_filler(before, slot) then
                for _, list in ipairs({by_slot[SLOT_ID[slot]] or {}, put_away[SLOT_ID[slot]] or {}}) do
                    for _, copy in ipairs(list) do
                        if copy ~= before and copy ~= worn[PAIRS[slot]] and usable_filler(copy, slot) and not (copy.stats.right_only and slot == 'left_ear') then
                            worn[slot] = copy
                            local score = score_set(worn, sc)
                            local gain = (score - now) / whole * 100
                            local p = piece(copy)
                            p.gain = math.max(p.gain or gain, gain)
                            local share = part > 1 and (score - without) / part * 100 or 0 -- how much of that this one brings
                            if share > (p.share or 0) then p.share, p.set, p.now = share, label, before.name end
                            if gain > best_gain then best, best_gain = copy, gain end
                        end
                    end
                end
                worn[slot] = before
                if best and best_gain >= D.fit_least then
                    local key = slot .. ' ' .. before.bag .. before.at .. ' ' .. best.bag .. best.at
                    local swap = by_swap[key]
                    if not swap then
                        local lost = effects(before.id)
                        swap = {slot = slot, use = best.name, use_id = best.id, now = before.name, now_id = before.id, gain = 0, sets = {}, away = best.away,
                            check = lost.vague or not fighting and lost.names or nil}
                        by_swap[key] = swap
                        table.insert(swaps, swap)
                    end
                    swap.gain = math.max(swap.gain, best_gain)
                    table.insert(swap.sets, label)
                end
                pause()
            end
        end
    end
    local function visit(set, path, seen)
        if seen[set] then return end
        seen[set] = true
        if path[1] and next(gear_in(set)) then
            local sc = classify(path)
            local worn, own = worn_in(path)
            for _, copy in pairs(copies_of(set)) do piece(copy).sets = piece(copy).sets + 1 end
            if type(sc) == 'table' then
                -- many sets are the same gear under another name
                local key = {tostring(sc)}
                for slot = 0, 15 do
                    local copy = worn[SLOTS[slot]]
                    table.insert(key, copy and copy.bag .. copy.at or '-')
                end
                key = table.concat(key, ' ')
                if not done[key] then
                    done[key] = true
                    scored = scored + 1
                    judge(path, sc, worn, own)
                end
            end
        end
        local children = {}
        for key, value in pairs(set) do
            if not is_gear(key, value) and type(value) == 'table' and key ~= 'naked' and key ~= 'goals' then table.insert(children, key) end
        end
        table.sort(children)
        for _, key in ipairs(children) do
            path[#path + 1] = key
            visit(set[key], path, seen)
            path[#path] = nil
        end
    end
    visit(sets, {}, {})
    table.sort(swaps, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.use .. a.now < b.use .. b.now end)
    local fetch = {}
    for id, where in pairs(storage_wish) do table.insert(fetch, {name = res.items[id].en, where = where}) end
    table.sort(fetch, function(a, b) return a.name < b.name end)
    return {least = D.fit_least, swaps = swaps, pieces = pieces, sets = scored, fetch = fetch}
end

------------------------------------------------------------------------------------------------------------
-- The best set for each kind of action, from nothing. For //ap best, after BIS.build()
------------------------------------------------------------------------------------------------------------

-- Some gear is only for one spell, like: Enhances "Stoneskin" effect. How much of that a piece has for this spell, 0 to 1.
local function made_for(copy, spell)
    local entry = res.item_descriptions[copy.id]
    local text = ((entry and entry.en or '') .. ' ' .. table.concat(copy.augments or {}, ' ')):gsub('[\r\n]+', ' '):lower()
    local name = spell:lower():gsub('%p', '%%%0')
    if text:find('enhances "' .. name .. '" effect') or text:find('augments "' .. name .. '"') then return 1 end
    local n = text:match('"' .. name .. '" potency ?%+(%d+)') or text:match('"' .. name .. '" effect duration ?%+(%d+)') or spell == 'Absorb' and text:match('"absorb" ?%+(%d+)')
        or (spell == 'Phalanx' or spell == 'Stoneskin' or spell == 'Aquaveil') and (text:match('"?' .. name .. '"? ?%+(%d+)') or text:match('"?' .. name .. '"? received ?%+(%d+)'))
    return n and math.min(1, n / 3) or 0
end

-- What gear does for these is a number with a name in D.alias
local NUMBERED = {Cure = true, Curaga = true, Cura = true, Regen = true, Cursna = true}
-- Sets with a few pieces that go on over whichever set you are in, so there is no whole set to make for them
local OVER = {Impetus = true, Foot_Work = true, Subtle_Blow = true, Saboteur = true, Embolden = true, Storms = true, Perpetuance = true, Enspell = true, Luopan = true,
    Samba = true, Jig = true, Diffusion = true, Helix = true}
local function is_spell(name)
    if not cache.spells then
        cache.spells = {Absorb = true, Refresh = true, Regen = true, Phalanx = true}
        for _, spell in pairs(res.spells) do if type(spell) == 'table' and spell.en then cache.spells[spell.en] = true end end
    end
    return cache.spells[name]
end

local function cannot_combine(copy) -- a body that takes the head slot too, and the like
    local entry = res.item_descriptions[copy.id]
    return entry and entry.en:lower():gsub('[\r\n]+', ' '):find('cannot equip') ~= nil
end

-- Nobody owns this many good pieces for one slot, but tools/bis.py has all gear there is. Then only the best of each kind are tried:
-- the best by themselves, and those with the most of what has a cap or a goal.
local function fewer(list, sc)
    local most = report and report.next and D.most_choices or math.floor(D.most_choices / 2) -- in the game it has to be quick
    if #list <= most then return list end
    local keep, out = {}, {}
    local function best_by(value, n)
        local sorted = {}
        for i, copy in ipairs(list) do sorted[i] = {copy = copy, at = i, value = value(copy.stats)} end
        table.sort(sorted, function(a, b) if a.value ~= b.value then return a.value > b.value end return a.at < b.at end)
        for i = 1, math.min(n, #sorted) do if sorted[i].value > 0 then keep[sorted[i].copy] = true end end
    end
    local function plain(stats, without)
        local sum = 0
        for stat, w in pairs(sc.w) do if stat ~= without then sum = sum + w * (stats[stat] or 0) end end
        return sum
    end
    best_by(plain, math.floor(most / 2))
    for stat in pairs(sc.cap) do best_by(function(stats) return plain(stats, stat) end, 2) end
    if sc.hit then best_by(function(stats) return plain(stats, 'acc') end, 3) end
    if sc.safe then
        best_by(function(stats) return (stats.dt or 0) * 100 + (stats.pdt or 0) * 50 + (stats.mdt or 0) * 50 + plain(stats) / 100 end, 3)
        best_by(function(stats) return (stats.dt or 0) * 10 + plain(stats) end, 3)
    end
    if sc.cap.haste then best_by(function(stats) return (stats.haste or 0) * 100 + plain(stats) end, 2) end
    for _, copy in ipairs(list) do if keep[copy] then table.insert(out, copy) end end
    return out
end

-- What can be worn in each slot. Without pieces that another one beats in everything this set wants.
local function choices_for(slots, sc)
    local out = {}
    for _, slot in ipairs(slots) do
        local all, keep = {}, {}
        for _, copy in ipairs(by_slot[SLOT_ID[slot]] or {}) do
            local worth = copy.family ~= nil
            for stat, w in pairs(sc.w) do if w > 0 and (copy.stats[stat] or 0) > 0 then worth = true end end
            if sc.only and not copy.stats[sc.only] then worth = false end
            if worth and usable_filler(copy, slot) and not (copy.stats.right_only and slot == 'left_ear') and not cannot_combine(copy) then table.insert(all, copy) end
        end
        if #all > 60 and not (report and report.next) then all = fewer(all, sc) end -- all the capes you could make
        for i, a in ipairs(all) do
            local beaten = 0
            for j, b in ipairs(all) do
                if i ~= j and (not a.family or a.family == b.family) and (a.stats.right_only or not b.stats.right_only) then
                    local worse, same = true, true
                    for stat, w in pairs(sc.w) do
                        local x, y = w * (a.stats[stat] or 0), w * (b.stats[stat] or 0)
                        if x > y then worse = false break elseif x < y then same = false end
                    end
                    if worse and (not same or j < i) then beaten = beaten + 1 end
                end
            end
            if beaten < (PAIRS[slot] and 2 or 1) then table.insert(keep, a) end
        end
        out[slot] = fewer(keep, sc)
    end
    return out
end

-- Tries every piece in every slot until nothing helps, from a few places to start, and then every two pieces together.
-- push: how hard it goes for the caps. fixed: pieces that have to stay. from: a set to start with
local function best_set(slots, sc, pause, push, fixed, from)
    local plain_score = score_set
    local function score_set(worn, sc)
        local score, total = plain_score(worn, sc)
        local a, b = worn.left_ring, worn.right_ring
        if a and b and D.one_of[a.name] and D.one_of[a.name] == D.one_of[b.name] then score = score - 1e6 end
        if push then
            local pdt, mdt, haste = goals_of(total, sc)
            score = score + push * (1.5 * (pdt + mdt) + 2 * haste)
        end
        return score, total
    end
    local choices = choices_for(slots, sc)
    for slot, copy in pairs(fixed or {}) do if choices[slot] then choices[slot] = {copy} end end
    local function climb(worn)
        for _ = 1, 8 do
            local changed = false
            for _, slot in ipairs(slots) do
                local best, best_score = worn[slot], score_set(worn, sc)
                local before = best
                for _, copy in ipairs(choices[slot]) do
                    if copy ~= worn[PAIRS[slot]] then
                        worn[slot] = copy
                        local score = score_set(worn, sc)
                        if score > best_score + 1e-6 then best, best_score = copy, score end
                    end
                end
                worn[slot] = best
                changed = changed or best ~= before
                pause()
            end
            if not changed then break end
        end
        return worn, (score_set(worn, sc))
    end
    local best, best_score = climb({})
    if from then
        local start = {}
        for slot, copy in pairs(from) do start[slot] = copy end
        local worn, score = climb(start)
        if score > best_score + 1e-6 then best, best_score = worn, score end
    end
    local groups = {}
    for _, slot in ipairs(slots) do
        for _, copy in ipairs(choices[slot]) do
            if copy.family then
                local group = groups[copy.family] or {}
                groups[copy.family] = group
                if copy ~= group[PAIRS[slot]] then group[slot] = group[slot] or copy end
            end
        end
    end
    for _, group in pairs(groups) do
        local first, second = next(group)
        if first and next(group, first) then
            local worn, score = climb(group)
            if score > best_score + 1e-6 then best, best_score = worn, score end
        end
    end
    for i, one in ipairs(slots) do
        for j = i + 1, #slots do
            local two = slots[j]
            local a, b = best[one], best[two]
            for _, x in ipairs(choices[one]) do
                for _, y in ipairs(choices[two]) do
                    if x ~= y and (x ~= best[PAIRS[one]] or PAIRS[one] == two) and (y ~= best[PAIRS[two]] or PAIRS[two] == one) then
                        best[one], best[two] = x, y
                        local score = score_set(best, sc)
                        if score > best_score + 1e-6 then a, b, best_score = x, y, score end
                    end
                end
                pause()
            end
            best[one], best[two] = a, b
            pause()
        end
    end
    return best, (plain_score(best, sc))
end

-- The best set that has the caps. It pushes harder and harder, so it gives up as little as it can for them.
local function capped_set(slots, sc, pause, fixed)
    local free, free_score = best_set(slots, sc, pause, nil, fixed)
    if not sc.safe and not sc.cap.haste then return free, free_score, free_score end
    local best, best_reach, best_score, last = nil, -1, nil, free
    local want = (sc.safe and 2 * D.goal.dt * 1.5 or 0) + (sc.cap.haste and 2 * D.goal.haste or 0)
    for _, push in ipairs({0, 1, 3, 8, 25, 80}) do
        local worn, score = last, nil
        if push > 0 then worn = best_set(slots, sc, pause, push, fixed, last) end
        local _, total = score_set(worn, sc)
        score = (score_set(worn, sc))
        local pdt, mdt, haste = goals_of(total, sc)
        local reach = 1.5 * (pdt + mdt) + 2 * haste
        if reach > best_reach + .01 or reach > best_reach - .01 and score > best_score then best, best_reach, best_score = worn, reach, score end
        last = worn
        if reach >= want - .01 then
            -- capped. Going a bit harder can still find a better way there
            local other = best_set(slots, sc, pause, push * 2 + 1, fixed, worn)
            local other_score, other_total = score_set(other, sc)
            local a, b, c = goals_of(other_total, sc)
            if 1.5 * (a + b) + 2 * c >= want - .01 and other_score > best_score then best, best_score = other, other_score end
            break
        end
    end
    return best, best_score, free_score
end

-- The stats of a piece or a set that matter here, the most important first.
local function stats_text(stats, sc, most)
    local list, out = {}, {}
    for stat, w in pairs(sc.w) do
        local value = stats[stat]
        if value and math.abs(value) >= .5 and w > 0 then table.insert(list, {stat = stat, value = value, worth = math.abs(w * value)}) end
    end
    table.sort(list, function(a, b) if a.worth ~= b.worth then return a.worth > b.worth end return a.stat < b.stat end)
    for i = 1, math.min(#list, most) do
        local x = list[i]
        local spell = x.stat:match('^for (.+)')
        local label = D.short[x.stat] or x.stat:upper():gsub('^PET_', 'Pet ') .. '+'
        local value = math.floor(x.value + .5)
        if value < 0 then label = label:gsub('[%+%-]$', label:sub(-1) == '-' and '+' or '-') end
        table.insert(out, spell and 'made for ' .. spell or label .. math.abs(value))
    end
    return table.concat(out, ' ')
end

-- For tools/bis.py: the pieces that come closest to those in the set, by slot
local function runners_up(worn, slots, sc, worth, n)
    local out = {}
    for _, slot in ipairs(slots) do
        local mine, list = worn[slot], {}
        for _, copy in ipairs(choices_for({slot}, sc)[slot]) do
            if copy ~= mine and copy ~= worn[PAIRS[slot]] then
                worn[slot] = copy
                table.insert(list, {id = copy.id, worth = worth(worn)})
            end
        end
        worn[slot] = mine
        table.sort(list, function(a, b) if a.worth ~= b.worth then return a.worth > b.worth end return a.id < b.id end)
        for i = 1, math.min(n, #list) do table.insert(out, list[i].id) end
    end
    return out
end

-- For the need list: the same kinds of action, but only what to get for those that matter on this job. See BestInSlot-Need.lua
local function need_rows(rows, goals, slots, needed_augments, pause)
    local N, out, skills = include('BestInSlot-Need'), {}, {}
    for _, set in pairs(type(sets.Weapons) == 'table' and sets.Weapons or {}) do
        for slot, entry in pairs(type(set) == 'table' and gear_in(set) or {}) do
            local name = SLOT_ID[slot] <= 2 and entry_parts(entry)
            local r = name and res.items[by_name[name:lower()]]
            if r and (r.damage or 0) > 1 and (r.skill or 0) > 0 then skills[r.skill] = true end
        end
    end
    local tools = {score_set = score_set, goals_of = goals_of, pairs = PAIRS, slot_id = SLOT_ID, one_of = D.one_of, choices_for = choices_for,
        rare = function(id) return res.items[id].flags['Rare'] end,
        fits = function(copy, slot) return usable_filler(copy, slot) and not (copy.stats.right_only and slot == 'left_ear') and not cannot_combine(copy) end,
        -- an Ambuscade cape is another cape with another sap on it
        key = function(copy) return copy.id == D.cape_first + player.main_job_id - 1 and copy.id .. ' ' .. tostring((copy.augments or {})[3]) or tostring(copy.id) end}
    local function own_effect(id) -- what a piece does that has no number, but not what only its set does
        local what = effects(id).vague
        local text = what and res.item_descriptions[id].en:gsub('[\r\n]+', ' '):gsub('"', '') or ''
        local set, at = text:find('Set:', 1, true), what and text:find(what:sub(1, 12), 1, true)
        return not (set and at and at > set) and what or nil
    end
    function tools.describe(copy, key, slot, now, other, sc, gain, with) -- other: what the other hand or ear has
        local id, more = copy.id, {}
        for stat in pairs(sc.w) do more[stat] = (copy.stats[stat] or 0) - (now and now.stats[stat] or 0) end
        for stat, n in pairs(more) do if n * sc.w[stat] <= 0 then more[stat] = nil end end
        local info = D.ranks[res.items[id].en:lower()]
        local x = {id = id, key = key, slot = slot, name = copy.name, now = now and now.name or nil, gain = gain, with = with, stats = stats_text(more, sc, 4), max = info and info.max or nil,
            from = D.one_of[copy.name] or D.gear.from[id], one = D.one_of[copy.name] and true or nil, augments = needed_augments(copy, sc),
            look = now and base_name(now.id) ~= base_name(id) and own_effect(now.id) or nil}
        if not copy.goal then
            x.kind, x.away, x.max, x.from, x.one, x.augments = 'away', copy.away, nil, nil, nil, nil
            return x
        end
        local mine = owned[id] and owned[id][1]
        for _, other in ipairs(not mine and put_away[SLOT_ID[slot]] or {}) do if other.id == id then mine = other end end
        if mine then
            x.away, x.rank = mine.away, mine.rank
            x.kind = info and (mine.rank or 0) < info.max and 'rank' or (x.augments or #(mine.augments or {}) > 0) and 'augments' or mine.away and 'away' or 'second'
            if x.kind == 'second' and not (other and other.id == id) then return end -- you can wear it now, so there is nothing to get
        else
            local best
            for _, other in ipairs(families[base_name(id)] or {}) do
                if (owned[other] or elsewhere[other]) and plus(other) < plus(id) and (not best or plus(other) > plus(best)) then best = other end
            end
            x.kind, x.have = best and 'upgrade' or 'get', best and res.items[best].en or nil
        end
        return x
    end
    -- Better pieces of your own in a bag you can't equip from are looked at too: those only have to be moved
    local all = {}
    for _, from in ipairs({goals, put_away}) do
        for slot, list in pairs(from) do
            all[slot] = all[slot] or {}
            for _, copy in ipairs(list) do table.insert(all[slot], copy) end
        end
    end
    local todo, any = {}, false
    for _, row in ipairs(rows) do
        local ws = row.group == 'WS' and row.sets[1].path[2]
        local info = ws and D.ws[ws]
        local section, unit, counts, rare = N.wants(player.main_job, row.sc.label, info and ws, info and info[1], skills)
        if section then
            table.insert(todo, {row = row, section = section, unit = unit, counts = counts, rare = rare})
            any = any or info and not rare
        end
    end
    for _, job in ipairs(todo) do
        local row, sc = job.row, job.row.sc
        if not (job.rare and any) then
            local solving = D.mix(sc, {})
            local worn = capped_set(slots, solving, pause, row.fixed)
            if next(worn) then
                table.insert(out, {label = row.label, section = job.section, importance = (sc.importance or 1) * job.counts,
                    get = N.look(tools, all, worn, slots, sc, job.unit, row.kept, pause)})
            end
        end
        pause()
    end
    return out, N.jobs[player.main_job]
end

-- pause() is called often, so this can be spread over many frames. Returns a list with, for each kind of action:
-- label, sets (which sets of the job file it is for, and how many % higher it scores than each), gear, total, and fetch: better pieces that are put away.
function BIS.best(pause)
    local rows, by_kind = {}, {}
    local special = {}
    local ranged = uses_range()
    local slots = ranged and ARMOR or {'ammo', unpack(ARMOR)}
    local function kind_for(path, sc)
        local spell = path[1] == 'Midcast' and path[2]
        if spell == 'Dark' and path[3] == 'Absorb' then spell = 'Absorb' end
        if spell and not NUMBERED[spell] and is_spell(spell) then
            local any = false
            for _, copies in pairs(by_slot) do
                for _, copy in ipairs(copies) do
                    local much = made_for(copy, spell)
                    if much > 0 then copy.stats['for ' .. spell], any = much, true end
                end
            end
            if any then
                special[spell] = special[spell] or D.mix(sc, {label = sc.label .. ': ' .. spell, w = {['for ' .. spell] = 40}})
                return special[spell]
            end
        end
        local less = {} -- what is left to the cap after what your job and merits give without gear
        for stat, cap in pairs(sc.cap) do
            local most = sc.w[stat] and BIS.cap_for(stat, cap) - BIS.without_gear(stat)
            if most and most ~= cap then less[stat] = math.max(0, most) end
        end
        if not next(less) then return sc end
        special[tostring(sc)] = special[tostring(sc)] or D.mix(sc, {cap = less})
        return special[tostring(sc)]
    end
    -- Pieces of your own that do something for the spell which has no number, like Enhances "Afflatus Solace" effect. Those stay,
    -- and so does a piece whose augments tools/best_sets.py doesn't know (unsure).
    local function pinned(path)
        local out, key = {}, {}
        local raw = BIS.raw and BIS.raw[table.concat(path, '\0')]
        if raw then
            for slot, copy in pairs(copies_of(raw)) do
                local why = SLOT_ID[slot] > 3 and effects(copy.id).vague
                if path[1] == 'Midcast' and why and (why:find('^Enhances') or why:find('^Augments')) or copy.unsure then out[slot] = copy; table.insert(key, slot .. copy.bag .. copy.at) end
            end
        end
        local slot, ring = idle_ring(path)
        if slot then out[slot] = ring; table.insert(key, 'idle ring') end
        table.sort(key)
        return next(out) and out, table.concat(key, ' ')
    end
    local function add(path, sc, worn, missing)
        sc = kind_for(path, sc)
        local fixed, pins = pinned(path)
        local key = tostring(sc) .. pins
        local row = by_kind[key]
        if not row then
            row = {sc = sc, label = sc.label, group = path[1], sets = {}, fixed = fixed, kept = idle_ring(path)}
            by_kind[key] = row
            table.insert(rows, row)
        end
        table.insert(row.sets, {path = {unpack(path)}, worn = worn, missing = missing})
        if path[1] == 'WS' and path[2] and D.ws[path[2]] then row.label = path[2] .. (path[3] and ' ' .. path[3] or '') end
    end
    local function visit(set, path, seen)
        if seen[set] then return end
        seen[set] = true
        pause()
        local sc = path[1] and classify(path)
        -- sets with only sets in them, like sets.Precast, are not worn by themselves
        -- sets for a job you are not on, like Blue Magic in a file for Red Mage with Blue Mage as support job, would only be noise
        if OVER[path[1]] or path[1] == 'Precast' and not path[2] or path[2] == 'BlueMagic' and player.main_job ~= 'BLU' or path[1] == 'Geomancy' and player.main_job ~= 'GEO' then sc = nil end
        if type(sc) == 'table' and next(gear_in(set)) then add(path, sc, (worn_in(path))) end
        local children = {}
        for key, value in pairs(set) do
            if type(key) == 'string' and not is_gear(key, value) and type(value) == 'table' and key ~= 'naked' and key ~= 'goals' and key ~= 'Naked' then table.insert(children, key) end
        end
        table.sort(children)
        for _, key in ipairs(children) do
            path[#path + 1] = key
            visit(set[key], path, seen)
            path[#path] = nil
        end
    end
    visit(sets, {}, {})
    local function always(list)
        for _, want in ipairs(list) do
            local at, path = sets, {}
            for name in want[1]:gmatch('[^.]+') do path[#path + 1], at = name, type(at) == 'table' and at[name] or nil end
            if type(at) ~= 'table' or is_blank(at) then add(path, SC[want[2]], nil, true) end
        end
    end
    always(D.always.all)
    if sets.OffenseMode then always(D.always.fight) end
    if CASTERS:contains(player.main_job) then always(D.always.cast) end
    if player.main_job == 'RNG' or player.main_job == 'COR' then always(D.always.shoot) end
    if player.main_job == 'SMN' then always(D.always.pact) end
    pause()

    local goals, swaps
    if not report.next then goals, swaps = goal_pieces(true) end
    pause()
    if goals and not next(goals) then goals = nil end
    -- Only the augments that do something for the set: any stat will do on a cape for Fast Cast
    local function needed_augments(copy, sc)
        local out = {}
        for _, aug in ipairs(copy.augments or {}) do
            local kept = false
            for stat in pairs(read_text(aug, {})) do if (sc.w[stat] or 0) > 0 then kept = true end end
            if kept then table.insert(out, aug) end
        end
        return #out > 0 and out or nil
    end
    -- What to get for a set, the best first, and how close it is to the best there is
    local function aim(result, worn, open, sc, solving, worth, fixed)
        local have, get = worth(worn), nil
        local function in_reach(copy, slot) return usable_filler(copy, slot) and not (copy.stats.right_only and slot == 'left_ear') and not cannot_combine(copy) end
        local function look_in(list)
            get = {}
            for _, slot in ipairs(open) do
                local mine, best, most = worn[slot], nil, D.fit_least
                local other = worn[PAIRS[slot]]
                for _, copy in ipairs(list[SLOT_ID[slot]] or {}) do
                    if in_reach(copy, slot) and not (other and (other.id == copy.id or D.one_of[copy.name] and D.one_of[other.name] == D.one_of[copy.name])) then
                        worn[slot] = copy
                        local gain = (worth(worn) - have) / math.max(have, 1) * 100
                        if gain > most then best, most = copy, gain end
                    end
                end
                worn[slot] = mine
                pause()
                if best then table.insert(get, {slot = slot, id = best.id, name = best.name, augments = needed_augments(best, sc), gain = most, now = mine and mine.name or nil,
                    own = (owned[best.id] or elsewhere[best.id]) ~= nil or nil, away = not owned[best.id] and elsewhere[best.id] or nil, swap = best.swap, from = D.one_of[best.name] or D.gear.from[best.id], stats = stats_text(best.stats, sc, 5)}) end
            end
            table.sort(get, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.slot < b.slot end)
            local out, listed = {}, {} -- a ring that fits on either hand is one ring to get
            for _, x in ipairs(get) do if not listed[x.id] then listed[x.id] = true; table.insert(out, x) end end
            return out
        end
        result.get, result.swap = look_in(goals), look_in(swaps)
        pause()
        if not report.ideal then return end
        local mine = by_slot
        by_slot = {}
        for _, from in ipairs({mine, goals}) do
            for slot, list in pairs(from) do
                by_slot[slot] = by_slot[slot] or {}
                for _, copy in ipairs(list) do table.insert(by_slot[slot], copy) end
            end
        end
        local top = capped_set(slots, solving, pause, fixed)
        by_slot = mine
        result.ideal = {gear = {}, percent = math.min(100, have / math.max(worth(top), 1) * 100)}
        for _, slot in ipairs(open) do
            local copy = top[slot]
            if copy then table.insert(result.ideal.gear, {slot = slot, id = copy.id, name = copy.name, have = not copy.goal or nil, own = (owned[copy.id] or elsewhere[copy.id]) ~= nil or nil, from = D.gear.from[copy.id],
                augments = copy.goal and needed_augments(copy, sc) or nil, stats = stats_text(copy.stats, sc, 5)}) end
        end
    end

    -- Running gear goes on over your idle set, and only the fastest piece counts. So it is one piece, in the slot where idle loses least
    local idle, idle_sc
    local function run_in(cap)
        if not idle then idle_sc = SC.idle idle = capped_set(slots, D.mix(idle_sc, {}), pause) end
        local best, best_speed, best_score
        for _, slot in ipairs(slots) do
            for _, copy in ipairs(by_slot[SLOT_ID[slot]] or {}) do
                local speed = math.min(copy.stats.move or 0, cap)
                if speed > 0 and speed >= (best_speed or 0) and usable_filler(copy, slot) and not cannot_combine(copy) and idle[PAIRS[slot]] ~= copy then
                    local was = idle[slot]
                    idle[slot] = copy
                    local score = score_set(idle, idle_sc)
                    idle[slot] = was
                    if not best or speed > best_speed or score > best_score then best, best_speed, best_score = {[slot] = copy}, speed, score end
                end
            end
        end
        return best
    end

    if report.need then return need_rows(rows, goals or {}, slots, needed_augments, pause) end
    local out = {}
    for _, row in ipairs(rows) do
        local sc = row.sc
        local overlay = sc.need == 'th' or sc.need == 'move' or sc.need == 'cursnarecv' -- goes on over another set, so only its own pieces
        local solving = D.mix(sc, {})
        solving.only = overlay and sc.need or nil
        local worn, score, free_score = capped_set(slots, solving, pause, row.fixed)
        if row.group == 'Idle' and row.label == SC.idle.label and not idle then
            idle, idle_sc = {}, sc
            for slot, copy in pairs(worn) do idle[slot] = copy end
        end
        if sc.need == 'move' then
            worn = run_in(sc.cap.move) or worn
            score = score_set(worn, sc)
        end
        local _, total = score_set(worn, sc)
        local pdt, mdt, haste = goals_of(total, sc)
        -- How good a set is with the caps in it, to compare yours with one of gear you don't have
        local function worth(gear)
            local score, total = score_set(gear, sc)
            local a, b, c = goals_of(total, sc)
            return score + 3 * ((sc.safe and 1.5 * (a + b) or 0) + (sc.w.haste and sc.cap.haste and 2 * c or 0))
        end
        if next(worn) then
            local result = {pdt = sc.safe and pdt or nil, mdt = sc.safe and mdt or nil, hit = sc.hit and math.floor((total.acc or 0) + .75 * (total.dex or 0)) or nil, hit_goal = sc.hit,
                cost = sc.safe and free_score > 0 and (free_score - score) / free_score * 100 or nil, score = score, importance = (sc.importance or 1) * (sc.caster and not CASTERS:contains(player.main_job) and .15 or 1), label = row.label, group = row.group, sets = {}, gear = {}, fetch = {}, look = {}, total = stats_text(total, sc, 8), haste = sc.w.haste and sc.cap.haste and (total.haste or 0) or nil}
            for _, s in ipairs(row.sets) do
                local was = s.worn and score_set(s.worn, sc) or nil
                local gain = was and not overlay and (score - was) / math.max(was, score, 1) * 100 or nil
                local was_pdt, was_mdt
                if s.worn and sc.safe then
                    local _, t = score_set(s.worn, sc)
                    was_pdt, was_mdt = goals_of(t, sc)
                end
                local raw = BIS.raw and BIS.raw[table.concat(s.path, '\0')]
                table.insert(result.sets, {was_pdt = was_pdt, was_mdt = was_mdt, raw = raw, name = table.concat(s.path, '.'), path = s.path, gain = gain and math.max(0, gain) or nil, missing = s.missing})
            end
            local now = row.sets[1].worn or {}
            local open, under = slots, nil
            if row.kept then -- the idle ring goes on by itself. The set still needs one there, for when you rest, cast or don't carry it
                open = {}
                for _, slot in ipairs(slots) do if slot ~= row.kept then table.insert(open, slot) end end
                local rest = {}
                for slot, copy in pairs(worn) do if slot ~= row.kept then rest[slot] = copy end end
                under = capped_set(slots, solving, pause, rest)[row.kept]
                if under and under ~= worn[row.kept] then
                    local entry = as_entry(under)
                    table.insert(result.gear, {slot = row.kept, id = under.id, name = under.name, augments = type(entry) == 'table' and entry.augments or nil,
                        bag = type(entry) == 'table' and entry.bag or nil, hp = under.stats.hp, stats = stats_text(under.stats, sc, 5)})
                end
            end
            for _, slot in ipairs(open) do
                local copy, before = worn[slot], now[slot]
                if copy then
                    local entry = as_entry(copy)
                    local change = before and before ~= copy and before ~= worn[PAIRS[slot]]
                    table.insert(result.gear, {slot = slot, id = copy.id, name = copy.name, augments = type(entry) == 'table' and entry.augments or nil, bag = type(entry) == 'table' and entry.bag or nil, hp = copy.stats.hp, stats = stats_text(copy.stats, sc, 6), now = change and before.name or nil})
                    local why = change and effects(before.id).vague
                    if why then table.insert(result.look, {slot = slot, name = before.name, why = why}) end
                end
                local best, best_gain
                for _, other in ipairs(put_away[SLOT_ID[slot]] or {}) do
                    if usable_filler(other, slot) and not (other.stats.right_only and slot == 'left_ear') and not cannot_combine(other) and (not solving.only or other.stats[solving.only]) then
                        worn[slot] = other
                        local gain = (score_set(worn, sc) - score) / math.max(score, 1) * 100
                        local _, with = score_set(worn, sc)
                        local a, b, c = goals_of(with, sc)
                        if gain >= D.fit_least and gain > (best_gain or 0) and a >= pdt and b >= mdt and c >= haste then best, best_gain = other, gain end
                    end
                end
                worn[slot] = copy
                if best then table.insert(result.fetch, {slot = slot, id = best.id, name = best.name, where = best.away, gain = best_gain, now = copy and copy.name or nil, stats = stats_text(best.stats, sc, 5)}) end
            end
            if sc.need == 'move' then
                local told = {}
                for _, s in ipairs(row.sets) do
                    local most, fastest = 0, nil
                    for _, slot in ipairs(slots) do
                        local copy = (s.worn or {})[slot]
                        if copy and (copy.stats.move or 0) > 0 and (copy.stats.move > most or copy.stats.move == most and worn[slot] == copy) then most, fastest = copy.stats.move, slot end
                    end
                    for _, slot in ipairs(slots) do
                        local copy = (s.worn or {})[slot]
                        if copy and slot ~= fastest and (copy.stats.move or 0) > 0 and not told[copy] then
                            told[copy] = true
                            table.insert(result.look, {slot = slot, name = copy.name, why = 'movement speed that does nothing next to ' .. s.worn[fastest].name .. ', as only the fastest piece counts'})
                        end
                    end
                end
            end
            result.next = report.next and runners_up(worn, open, sc, worth, report.next) or nil
            if goals and not overlay then aim(result, worn, open, sc, solving, worth, row.fixed) end
            table.insert(out, result)
        end
        pause()
    end
    return out
end

-- How much gear you can put on. Quick: nothing about it is read.
local function count_gear()
    local all, count = windower.ffxi.get_items() or {}, 0
    for _, bag in pairs(GS.equippable_item_bags) do
        local list = all[bag.en:lower():gsub(' ', '')]
        for _, item in pairs(type(list) == 'table' and list or {}) do
            local r = type(item) == 'table' and item.id and item.id > 0 and res.items[item.id]
            if r and r.slots and r.jobs and GS.check_wearable(item.id) then count = count + 1 end
        end
    end
    return count
end

local job_get_sets = get_sets
local before -- what was in sets before the job file filled them
local function copy_sets(from, seen)
    seen = seen or {}
    if type(from) ~= 'table' or from == empty then return from end
    if seen[from] then return seen[from] end
    local out = setmetatable({}, getmetatable(from))
    seen[from] = out
    for key, value in pairs(from) do out[key] = copy_sets(value, seen) end
    return out
end

-- The sets as the job file has them again, with nothing taken out.
local function write_sets_again()
    for key in pairs(sets) do sets[key] = nil end
    for key, value in pairs(copy_sets(before)) do sets[key] = value end
    if job_get_sets then job_get_sets() end
    owned, by_slot, elsewhere, last_key = {}, {}, {}, nil
end

local start
-- After you log in, the game sends your wardrobes one after the other. Gear in one that was still on its way was taken out of your sets,
-- and then those slots never changed. So look again for a while, and fill the sets once more when there is more gear than before.
local LOOK_EVERY, LOOKS = 5, 36 -- three minutes
local function look_again(had, left)
    if left == 0 then return end
    later(function()
        local ok, now = pcall(count_gear)
        if not ok or now <= had then return look_again(had, left - 1) end
        BIS.ready = false
        write_sets_again()
        start(12, left - 1)
    end, LOOK_EVERY)
end

function start(tries, looks)
    local ok, done = pcall(BIS.build)
    if not ok then return say('Could not check your gear, so your job file is used as written. ' .. tostring(done)) end
    if not done then
        if tries > 0 then later(function() start(tries - 1, looks) end, 5) end
        return
    end
    later(BIS.refresh, 2.5)
    look_again(count_gear(), looks)
end

-- The text without the numbers read_stats counts, and their names
local function without_counted(text)
    return (text:gsub('([^%d]-)(%s*[%+%-]?%d+%%?)', function(name)
        for at in name:gmatch('()%S+') do
            local stat = D.alias[(name:sub(at):lower():gsub('^[^%a]+', ''):gsub('[%s:]+$', ''))]
            if stat then return name:sub(1, at - 1) end
            if stat == false then return end
        end
    end):gsub('%s+', ' '):gsub('%s+$', ''))
end

-- What a piece has that is not in its numbers, as the game words it: what only works sometimes, or a phrase without a number. Nil if there is none.
local not_counted = {}
function BIS.not_counted(id)
    if not_counted[id] == nil then
        local entry = res.item_descriptions[id]
        skipped = {always = ''}
        read_text(entry and entry.en or '', {})
        local out, always = {}, skipped.always
        local at = not D.hidden[res.items[id].en:lower()] and 1 -- the numbers of those are known, and counted
        while at do -- each phrase that always works but has no number, up to its "effect"
            local first
            for _, word in ipairs(VAGUE) do
                local s = always:find('%f[%a]' .. word, at)
                if s and (not first or s < first) then first = s end
            end
            if not first then break end
            local _, last = always:find(' effect%f[%A]', first)
            out[#out + 1] = without_counted(always:sub(first, last or -1)) .. '.'
            at = last and last + 1
        end
        local family = set_family(id)
        local set_counts = family and family ~= 'boii' -- see BIS.set_bonus
        for _, part in ipairs(skipped) do
            if not (set_counts and part:find('^Set:')) and not part:find('^Enchantment:') and not part:find('^Dispense:')
                and citizen(part:match('^[^:]*')) ~= false then out[#out + 1] = (part:gsub('%s+$', '')) end
        end
        skipped = nil
        not_counted[id] = out[1] and table.concat(out, ' ') or false
    end
    return not_counted[id] or nil
end

-- Whether a piece always gives Regen, Refresh or Regain but its text doesn't say how much: 'Adds "Refresh" effect'. stats: what was read from it.
local TICK_WORDS = {Regen = 'regen', Refresh = 'refresh', Regain = 'regain'}
function BIS.hides_tick(id, stats)
    local entry = res.item_descriptions[id]
    skipped = {always = ''}
    read_text(entry and entry.en or '', {})
    local always = skipped.always
    skipped = nil
    for what in always:gmatch('Adds (.-) effect') do
        for word, stat in pairs(TICK_WORDS) do if what:find(word, 1, true) and not stats[stat] then return true end end
    end
    return false
end

function get_sets()
    before = not report and copy_sets(sets) or nil
    if job_get_sets then job_get_sets() end
    if report then return end
    start(12, LOOKS)
end

local job_buff_change = buff_change_custom
function buff_change_custom(name, gain)
    if not gain then
        if not buffactive[33] then heard.haste = nil end
        if not buffactive[214] then heard.marches = {} end
    end
    BIS.refresh()
    return job_buff_change and job_buff_change(name, gain) or {}
end

-- When you keep missing, weapon skills get the accuracy pieces too
local job_precast = precast_custom
function precast_custom(spell)
    local set = job_precast and job_precast(spell) or {}
    if BIS.ready and BIS.auto and BIS.tier == 'ACC' and state.OffenseMode.value == 'TP' and spell.type == 'WeaponSkill'
        and not Elemental_WS:contains(spell.english) and spell.skill ~= 'Archery' and spell.skill ~= 'Marksmanship' then
        set = set_combine(sets.WS.ACC or {}, set)
    end
    return set
end

local job_display = display_box_update
function display_box_update()
    job_display()
    BIS.refresh()
end

-- Layered sets can ask for one ring or earring on both sides. Only one would go on, so use your next best.
local game_equip = equip
function equip(...)
    for i = 1, select('#', ...) do
        if type(select(i, ...)) ~= 'table' then return game_equip(...) end
    end
    if not BIS.ready then return game_equip(...) end
    local set = set_combine(...)
    for _, pair in ipairs({{'left_ear', 'right_ear'}, {'left_ring', 'right_ring'}}) do
        local name, other = set[pair[1]] and entry_parts(set[pair[1]]), set[pair[2]] and entry_parts(set[pair[2]])
        if name and other and name:lower() == other:lower() and by_name[name:lower()] then
            if #(owned[by_name[name:lower()]] or {}) < 2 then
                local spare = gear_in(player.status == 'Engaged' and sets.OffenseMode.TP or sets.Idle or {})
                for _, slot in ipairs({pair[2], pair[1]}) do
                    local entry = spare[slot]
                    if entry and entry_parts(entry):lower() ~= name:lower() then
                        -- keep each spare on its own side: some earrings only work on the right
                        set[slot] = entry
                        break
                    end
                end
            end
        end
    end
    return game_equip(set)
end

local job_command = self_command_custom
function self_command_custom(command)
    if command == 'needs' or command == 'wishlist' then windower.send_command('ap needs')
    elseif command == 'needs full' or command == 'wishlist full' then windower.send_command('ap needs full')
    elseif command == 'autogear' then
        BIS.auto = not BIS.auto
        BIS.refresh()
        say('Automatic TP gear is ' .. (BIS.auto and 'on' or 'off'))
    elseif command == 'gearstatus' then
        local names = {ATK = 'attack', TP = 'balanced', ACC = 'accuracy'}
        say(('Magic haste %d%%, ability haste %d%%'):format(BIS.magic_haste(), BIS.ja_haste()))
        if BIS.dual then say(('Dual Wield: %d%% needed from gear, %d%% worn'):format(BIS.dual_wield_needed(), BIS.dw_worn or 0)) end
        say(('Last %d swings: %d%% hit. TP gear: %s%s'):format(swings.total, swings.total > 0 and swings.hit / swings.total * 100 or 0, names[BIS.tier],
            state.OffenseMode.value ~= 'TP' and ' (waiting: F12 to TP mode)' or ''))
    end
    if job_command then return job_command(command) end
end

windower.raw_register_event('action', function(act) BIS.on_action(act) end)
windower.raw_register_event('zone change', function() blocked = {}; swings.hit, swings.total, swings.crit, swings.mob = 0, 0, 0, nil end)
if not report then include('BestInSlot-Stats') end
