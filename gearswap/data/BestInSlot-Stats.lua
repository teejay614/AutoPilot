--[[
BestInSlot-Stats: a few lines in the gear box, under your modes, about what you have on right now.
  Damage     damage taken from your gear, PDT and MDT, each with DT in it: white under the 50% cap, blue at it, orange past it.
             With all, also the DT, PDT and MDT it is made of, and that Shell cuts magic damage further while you have it on
  Haste      from Equip (cap 25%), Spell others cast on you (cap 43.75%) and your own JA (cap 25%),
             each coloured like Damage. JA only when you have some. With Dual Wield: worn and needed
  Per tick   the HP, MP and TP you get every 3 seconds, from gear, set bonuses, Auto Regen and Auto Refresh, and the Refresh spells
             and drinks it saw you get. After "more from" the gear and buffs that give more, but not how much. No MP on jobs without any
  Hit        how often you hit the monster you fight: blue near the most there is (95%, 99% with a one-handed weapon), white below.
             A grey - before your first swing. Then Acc and Att, your accuracy and attack as the game counts them,
             asked as /checkparam does once your gear stays the same for a few seconds. Not again for a new buff alone,
             so they count your buffs as they were then. Grey while it waits
  Crit       how many of your hits on this monster were critical hits, then the critical hit rate your Gear adds.
             A grey - before your first hit
  Double     how many of your attacks were double attacks, on any monster, then the Double Attack your Gear adds.
             Triple too, once you had one. Grey for the first 20. Not on mages until they hit something
With //gs c stats all, also:
  Accuracy, Attack, Defence: as the game counts them, also for your off hand and ranged weapon. Grey while it waits
  M.Acc      magic accuracy from gear and how many spells landed. On RDM, BLM, SCH and WHM: of your sets.Midcast.Enfeebling
  M.Attack, M.Defence, Melee, Ranged, Casting, Other: more from your gear, each line only when you wear some of it.
             Stats with a cap are coloured like DT: Fast Cast 80%, Snapshot 70%, Subtle Blow 50% (75% with SB II),
             Cure Potency 50%, Cure II 30%, Magic Burst 40%, Crit damage 100%, Treasure Hunter 8 on Thief and 4 on other jobs,
             counting the 3 a Thief has (2 as a sub job), SIRD 102% with your merits,
             Blood Pact delay 15 seconds and Blood Pact delay II 15 more (30 for both)
//gs c stats   show or hide these lines
//gs c stats all   all of them, or only Damage, Haste, Per tick, Hit, Crit and Double again
]]

local GS = gearswap
local res = GS.res
local D = BIS.D
local STATS = {lines = {}}
BIS.stats = STATS

local SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'left_ear', 'right_ear', 'body', 'hands', 'left_ring', 'right_ring', 'back', 'waist', 'legs', 'feet'}
local GREY = '150,150,150'
local WHITE, BLUE, ORANGE = '255,255,255', '130,190,255', '255,160,60' -- as the game shows skills: white under the cap, blue at it
local TWO_HANDED = {[1] = true, [4] = true, [6] = true, [7] = true, [8] = true, [10] = true, [12] = true} -- by weapon skill: hand-to-hand, great sword...
local LANDED = {[236] = true, [237] = true, [268] = true, [271] = true}
local RESISTED = {[85] = true, [284] = true, [653] = true, [655] = true}
local CHECKPARAM = {[712] = 'main', [713] = 'sub', [714] = 'ranged', [715] = 'defence'}
local AROUND = {[731] = true, [733] = true} -- your name and "Average item level", which come with that answer

local function paint(rgb, text) return '\\cs(' .. rgb .. ')' .. text .. '\\cr' end
local function round(n) return math.floor(n * 10 + 0.5) / 10 end
-- "53%": white under the cap, blue at it, as the game shows your skills, and orange past it, where the rest does nothing.
-- unit: what goes after the number, % when not given
local function level(value, cap, unit)
    local colour = value > cap + 0.05 and ORANGE or value >= cap - 0.05 and BLUE or WHITE
    return paint(colour, ('%g'):format(round(value)) .. (unit or '%'))
end

------------------------------------------------------------------ what you wear

local read = {} -- each piece as BIS.read_copy gives it, by item and augments, so a piece is only read once
local TRAITS = {regen = 'Auto Regen', refresh = 'Auto Refresh'}

-- What you have on now, and where each amount comes from:
-- total = {stat = number}, rows = {stat = {{name, amount, 'gear', 'set', 'trait' or 'buff', true if it can be more}}}, sometimes = {{name, what it has that is not counted}},
-- named = the pieces and buffs that give HP, MP or TP each tick, but nobody can tell how much
function BIS.worn()
    local equipment, w, pieces, families = windower.ffxi.get_items('equipment'), {total = {}, rows = {}, sometimes = {}, named = {}, key = ''}, {}, {}
    if type(equipment) ~= 'table' then return w end -- while you zone
    local total = w.total
    local function add(stat, name, value, kind, least)
        if value == 0 or stat == 'right_only' then return end
        w.rows[stat] = w.rows[stat] or {}
        if D.highest[stat] and total[stat] then -- only the best one works, so only that one is listed
            if value > total[stat] then w.rows[stat] = {{name, value, kind, least}} end
        else
            table.insert(w.rows[stat], {name, value, kind, least})
        end
        total[stat] = D.highest[stat] and math.max(total[stat] or 0, value) or (total[stat] or 0) + value
    end
    for _, slot in ipairs(SLOTS) do
        local at, bag = equipment[slot], equipment[slot .. '_bag']
        local item = at and at > 0 and windower.ffxi.get_items(bag, at)
        if type(item) == 'table' and item.id and item.id > 0 and res.items[item.id] then
            local key = item.id .. ':' .. tostring(item.extdata)
            if not read[key] then
                read[key] = BIS.read_copy(item, bag, at)
                read[key].hides_tick = BIS.hides_tick(item.id, read[key].stats)
            end
            local copy = read[key]
            if copy.hides_tick then table.insert(w.named, copy.name) end
            for stat, value in pairs(copy.stats) do add(stat, copy.name, value, 'gear') end
            if copy.family then families[copy.family] = (families[copy.family] or 0) + 1 end
            local more = BIS.not_counted(item.id)
            if more then table.insert(w.sometimes, {copy.name, more}) end
            pieces[#pieces + 1] = key
        end
    end
    for family, n in pairs(families) do
        for stat, value in pairs(BIS.set_bonus(family, n)) do add(stat, family:gsub('^%l', string.upper) .. ' set', value, 'set') end
    end
    for stat, name in pairs(TRAITS) do add(stat, name, BIS.trait_tick(stat), 'trait') end
    for _, buff in ipairs(D.tick_named) do if BIS.has_buff(buff[1]) then table.insert(w.named, buff[2]) end end
    for _, stat in ipairs({'refresh', 'regain'}) do
        local name, amount, least = BIS.buff_tick(stat)
        if amount then add(stat, name, amount, 'buff', least) elseif name then table.insert(w.named, name) end
    end
    total.has_range = (equipment.range or 0) > 0
    total.main_id = equipment.main and equipment.main > 0 and (windower.ffxi.get_items(equipment.main_bag, equipment.main) or {}).id
    w.key = table.concat(pieces, ',')
    return w
end

------------------------------------------------------------------ /checkparam

-- Asks the game the way /checkparam <me> does, but as a packet: typing it could get in the way of what AutoPilot types.
local function little(n, size)
    local out = ''
    for _ = 1, size do out, n = out .. string.char(n % 256), math.floor(n / 256) end
    return out
end
local function ask_checkparam()
    local me = windower.ffxi.get_player()
    if not me or not me.id or not me.index then return end
    windower.packets.inject_outgoing(0x0DD, string.char(0xDD, 4, 0, 0) .. little(me.id, 4) .. little(me.index, 2) .. little(0, 2) .. string.char(2, 0, 0, 0))
end

local now_key, steady_since, asked_at, last_ask = nil, 0, -99, -99
STATS.param, STATS.checked = {}, nil

local function ready_to_ask()
    local me = windower.ffxi.get_player()
    local info = windower.ffxi.get_info()
    return me and info and info.logged_in and not info.menu_open and (me.status == 0 or me.status == 1) and not is_Busy
end

-- The game's answer to /checkparam. Hidden from your chat when this asked for it.
windower.raw_register_event('incoming chunk', function(id, data)
    if id ~= 0x029 then return end
    local message = data:unpack('H', 0x19) % 32768
    local kind = CHECKPARAM[message]
    if not kind and not AROUND[message] then return end
    local me = windower.ffxi.get_player()
    if AROUND[message] then -- nothing to remember, only to keep out of chat when it is about you
        if me and os.clock() - asked_at < 5 and (data:unpack('I', 0x05) == me.id or data:unpack('I', 0x09) == me.id) then return true end
        return
    end
    if not me or data:unpack('I', 0x05) ~= me.id then return end
    if kind == 'main' then STATS.param = {} end -- the first line of a new answer
    STATS.param[kind] = {data:unpack('I', 0x0D), data:unpack('I', 0x11)}
    STATS.checked = now_key
    if os.clock() - asked_at < 5 then return true end
end)

------------------------------------------------------------------ hits and spells, on the monster you fight

local spells = {landed = 0, total = 0, mob = nil}
local CASTERS = {RDM = true, BLM = true, SCH = true, WHM = true} -- jobs that live by their debuffs: the magic accuracy of their debuff set
windower.raw_register_event('action', function(act)
    local me = windower.ffxi.get_player()
    if not act or not me or act.actor_id ~= me.id or act.category ~= 4 then return end
    for _, target in pairs(act.targets or {}) do
        for _, action in pairs(target.actions or {}) do
            local landed, resisted = LANDED[action.message], RESISTED[action.message]
            if landed or resisted then
                if spells.mob ~= target.id then spells.landed, spells.total, spells.mob = 0, 0, target.id end
                spells.total = spells.total + 1
                if landed then spells.landed = spells.landed + 1 end
            end
        end
    end
end)
windower.raw_register_event('zone change', function() spells.landed, spells.total, spells.mob = 0, 0, nil end)

------------------------------------------------------------------ the lines

local function label(text) return paint(GREY, ('%-10s'):format(text)) end

-- The cap of a stat for your job, and how much your job has without gear. Nothing when it has no cap.
local function cap_of(stat, total)
    local trait = BIS.without_gear(stat)
    if stat == 'th' then return BIS.cap_for('th'), trait end
    if stat == 'sb2' then -- Subtle Blow II stops at 50%, and at 75% with Subtle Blow
        local first = math.min((total.sb or 0) + BIS.without_gear('sb'), D.caps.sb)
        return math.min(D.caps.sb2, D.caps.sb_both - first), 0
    end
    if stat == 'bpd2' then -- Blood Pact delay II stops at 15 seconds, and at 30 with the first kind and job points
        return math.min(D.caps.bpd2, D.caps.bpd_both - math.min(total.bpd or 0, D.caps.bpd) - BIS.summoner_gifts()), 0
    end
    return D.caps[stat], trait
end

-- The same for the Gear page, with the caps the lines below have of their own: haste, and damage taken with plain DT in it
function BIS.stat_cap(stat, total)
    if stat == 'haste' then return D.haste.gear_cap, 0 end
    if stat == 'pdt' or stat == 'mdt' then return 50, 0 end
    return cap_of(stat, total)
end

-- "STP 30  DA 10": the stats you wear some of, in this order. Nothing when you wear none of them.
-- A stat with a cap is coloured like DT, counting what your job has without gear, so FC on a Red Mage starts at 38.
local function some(total, list)
    local out = {}
    for _, x in ipairs(list) do
        local value = total[x[1]] or 0
        local cap, trait = cap_of(x[1], total)
        if value ~= 0 then
            out[#out + 1] = paint(GREY, x[2] .. ' ') .. (cap and level(value + trait, cap, '') or ('%g'):format(round(value)))
        end
    end
    return #out > 0 and table.concat(out, '  ') or nil
end

-- Shell has no number: the game tells that you have it, not how strong it is. So it is only named, and only with all
local function dt_line(total, all)
    local dt, pdt, mdt = total.dt or 0, total.pdt or 0, total.mdt or 0
    local shell = all and buffactive['Shell'] and paint(GREY, '   Shell on: magic hurts less') or ''
    local parts = all and some(total, {{'dt', 'DT'}, {'pdt', 'PDT'}, {'mdt', 'MDT'}})
    return label('DT') .. 'PDT ' .. level(dt + pdt, 50) .. '  MDT ' .. level(dt + mdt, 50)
        .. (parts and paint(GREY, '   from ') .. parts or '') .. shell
end

local function two_handed(total)
    local main = total.main_id and res.items[total.main_id]
    return main and TWO_HANDED[main.skill] or false
end

local function haste_line(total)
    local gear, spells, abilities = total.haste or 0, BIS.magic_haste(), BIS.ja_haste(two_handed(total))
    local line = label('Haste') .. paint(GREY, 'Equip ') .. level(gear, D.haste.gear_cap)
    local function bonus(value, cap) return value <= 0 and paint(GREY, '0%') or level(value, cap) end
    line = line .. paint(GREY, '  Spell ') .. bonus(spells, D.haste.magic_cap)
    if abilities > 0 then line = line .. paint(GREY, '  JA ') .. bonus(abilities, D.haste.ja_cap) end
    if BIS.dual then
        local need = BIS.dual_wield_needed()
        line = line .. '\n' .. label('Dual W.') .. 'worn ' .. (need > 0 and level(total.dw or 0, need) or ('%g%%'):format(total.dw or 0))
            .. paint(GREY, '  needed ') .. ('%d%%'):format(need)
    end
    return line
end

-- "Per tick  HP +10  MP +4  TP +0   more from Regen": what you get every 3 seconds, and the gear and buffs that give more, but not how much
local function tick_line(w)
    local out = {}
    for _, x in ipairs({{'regen', 'HP'}, {'refresh', 'MP'}, {'regain', 'TP'}}) do
        local value = w.total[x[1]] or 0
        if x[1] ~= 'refresh' or ((windower.ffxi.get_player() or {}).vitals or {}).max_mp ~= 0 then
            out[#out + 1] = paint(GREY, x[2] .. ' ') .. paint(value == 0 and GREY or WHITE, ('%+g'):format(round(value)))
        end
    end
    return label('Per tick') .. table.concat(out, '  ') .. (#w.named > 0 and paint(GREY, '   more from ' .. table.concat(w.named, ', ')) or '')
end

-- Accuracy, attack, defence and evasion, as /checkparam tells them
local function param_lines(total)
    local p = STATS.param
    if not p.main then return {label('Accuracy') .. paint(GREY, 'waiting for /checkparam')} end
    local colour = STATS.checked == now_key and '255,255,255' or GREY
    local function number(n, wide) return paint(colour, wide and ('%-6d'):format(n) or tostring(n)) end
    local function row(name, i)
        local text = label(name) .. number(p.main[i], true)
        if p.sub and p.sub[i] > 0 then text = text .. paint(GREY, '  off-hand ') .. number(p.sub[i]) end
        if p.ranged and p.ranged[i] > 0 and total.has_range then text = text .. paint(GREY, '  ranged ') .. number(p.ranged[i]) end
        return text
    end
    local out = {row('Accuracy', 1), row('Attack', 2)}
    if p.defence then out[3] = label('Defence') .. number(p.defence[2], true) .. paint(GREY, '  evasion ') .. number(p.defence[1]) end
    return out
end

-- The number a line is about, padded so what follows it lines up under the line above. No padding when nothing follows
local function first(colour, text, rest)
    if not rest then return paint(colour, text) end
    return paint(colour, ('%-6s'):format(text)) .. rest
end

-- "Hit  95%  Acc 1203  Att 1456": how often you hit, then your accuracy and attack as /checkparam last told them,
-- grey when your gear changed since. Left off until the game has told them once
local function hit_line(total)
    local swings, p = BIS.swings, STATS.param
    local colour = STATS.checked == now_key and WHITE or GREY
    local acc = p.main and paint(GREY, 'Acc ') .. paint(colour, ('%-6d'):format(p.main[1])) .. paint(GREY, 'Att ') .. paint(colour, tostring(p.main[2]))
    if not swings or swings.total < 1 then return label('Hit') .. first(GREY, '-', acc) end
    local cap = two_handed(total) and 95 or 99
    local rate = swings.hit / swings.total * 100
    local colour = swings.total < 10 and GREY or rate >= cap - 4 and BLUE or WHITE -- near the cap counts: a few misses are luck
    return label('Hit') .. first(colour, ('%d%%'):format(rate), acc)
end

-- "Crit  22%  Gear 6%": how many of your hits on this monster were critical, then the critical hit rate your gear adds.
-- No cap, so no colour: grey for the first few hits, and a grey - before the first.
local function crit_line(total)
    local swings = BIS.swings
    local gear = paint(GREY, 'Gear ') .. ('%g%%'):format(round(total.crit or 0))
    if not (swings and (swings.hit or 0) >= 1 and swings.crit) then return label('Crit') .. first(GREY, '-', gear) end
    return label('Crit') .. first(swings.hit < 10 and GREY or WHITE, ('%d%%'):format(swings.crit / swings.hit * 100), gear)
end

-- "Double  62%  Gear 66%": how many of your attacks swung twice, then the Double Attack your gear adds. Grey while there are too few to say.
local function double_line(total)
    local rounds = BIS.rounds
    local gear = paint(GREY, 'Gear ') .. ('%g%%'):format(round(total.da or 0))
    if not rounds or rounds.total < 1 then return label('Double') .. first(GREY, '-', gear) end
    local colour = rounds.total < 20 and GREY or WHITE
    if rounds.triple > 0 then gear = gear .. paint(GREY, '  Triple ') .. paint(colour, ('%d%%'):format(rounds.triple / rounds.total * 100)) end
    return label('Double') .. first(colour, ('%d%%'):format(rounds.double / rounds.total * 100), gear)
end

-- Blue when it nearly always lands, white when it does not
local function landed(hits, tries)
    local rate = hits / tries
    return paint(rate >= .9 and BLUE or WHITE, ('%d/%d'):format(hits, tries))
end

-- For a caster: the magic accuracy of the set you cast debuffs in
local function caster_lines(all)
    local set = sets and sets.Midcast and sets.Midcast.Enfeebling
    local out = {}
    if all and type(set) == 'table' and BIS.set_stats then
        out[1] = label('M.Acc') .. ('+%d'):format((BIS.set_stats(set).macc or 0)) .. paint(GREY, ' in your debuff set')
    end
    return out
end

local function macc_line(total)
    if spells.total < 1 and (total.macc or 0) <= 0 then return nil end
    local line = label('M.Acc') .. ('+%d'):format(total.macc or 0)
    if spells.total > 0 then
        line = line .. paint(GREY, '  landed ') .. landed(spells.landed, spells.total)
    end
    return line
end

-- A row of gear stats, or nothing when you wear none of them
local function gear_line(name, total, list)
    local text = some(total, list)
    return text and label(name) .. text or nil
end

local MAGIC = {{'mab', 'bonus'}, {'mdmg', 'damage'}, {'mbd', 'burst'}, {'mbd2', 'burst II'}}
local MAGIC_DEFENCE = {{'meva', 'evasion'}, {'mdb', 'bonus'}}
local MELEE = {{'stp', 'STP'}, {'da', 'DA'}, {'ta', 'TA'}, {'qa', 'QA'}, {'crit', 'Crit'}, {'critdmg', 'Crit dmg'}, {'wsd', 'WSD'}, {'pdl', 'PDL'},
    {'sb', 'SB'}, {'sb2', 'SB II'}}
local CASTING = {{'fc', 'FC'}, {'cure', 'Cure'}, {'cure2', 'Cure II'}, {'cmp', 'Conserve MP'}, {'sird', 'SIRD'}, {'bpd', 'BP delay'}, {'bpd2', 'BP delay II'}}
local RANGED = {{'snap', 'Snapshot'}, {'rapid', 'Rapid Shot'}}
local OTHER = {{'th', 'TH'}, {'move', 'Speed'}}

-- Once a second: reads your gear, asks /checkparam when it is time, and says whether the lines changed.
-- all: every line, not only DT, haste, per tick, hit, crit and double attack.
function BIS.stats_tick(now, all)
    local w = BIS.worn()
    local total, key = w.total, w.key -- only your gear: buffs come and go all fight, and asking each time is too often
    if key ~= now_key then now_key, steady_since = key, now end
    if STATS.checked ~= now_key and now - steady_since >= 3 and now - last_ask >= 10 and ready_to_ask() then
        last_ask, asked_at = now, os.clock()
        ask_checkparam()
    end
    local out = {dt_line(total, all), haste_line(total), tick_line(w)}
    if all then for _, line in ipairs(param_lines(total)) do out[#out + 1] = line end end
    local caster = CASTERS[player.main_job]
    local double = (not caster or BIS.rounds and BIS.rounds.total > 0) and double_line(total) or nil
    local more, count = {hit_line(total), crit_line(total), double}, 3
    if all then
        more = {more[1], more[2], double, not caster and macc_line(total) or nil, gear_line('M.Attack', total, MAGIC), gear_line('M.Defence', total, MAGIC_DEFENCE),
            gear_line('Melee', total, MELEE), gear_line('Ranged', total, RANGED), gear_line('Casting', total, CASTING),
            gear_line('Other', total, OTHER)}
        count = 10
    end
    for i = 1, count do if more[i] then out[#out + 1] = more[i] end end
    if caster then for _, line in ipairs(caster_lines(all)) do out[#out + 1] = line end end
    local before = table.concat(STATS.lines, '\n')
    STATS.lines = out
    return table.concat(out, '\n') ~= before
end

function BIS.stat_lines() return STATS.lines end

-- The Treasure Hunter you have on now: your gear, and what a Thief has without any
function BIS.treasure_hunter()
    return math.min((BIS.worn().total.th or 0) + BIS.without_gear('th'), BIS.cap_for('th'))
end
