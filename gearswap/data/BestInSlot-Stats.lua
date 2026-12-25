--[[
BestInSlot-Stats: a few lines in the gear box, under your modes, about what you have on right now.
  DT         damage taken from your gear, physical and magic: blue past the 50% cap, green at it, yellow from 25%, red below.
             With all, also the DT, PDT and MDT it is made of
  Haste      from equipment, coloured the same way against its 25% cap. Spells others cast on you and your own abilities
             are yellow until their cap, green at it. With Dual Wield: worn and needed
  Hit        how often you hit the monster you fight. 95% is the most there is, 99% with a one-handed weapon
  Debuffs    on Red Mage, Black Mage, Scholar and White Mage: how each of your last four debuffs did on this monster, landed / cast
With //gs c stats all, also:
  Accuracy, Attack, Defence: as the game counts them, with your food and buffs. Asked from the game, as /checkparam does,
             once your gear and buffs stay the same for a few seconds. Grey while it waits
  M.Acc      magic accuracy from gear and how many spells landed. On those four jobs: of your sets.Midcast.Enfeebling
  M.Attack, M.Defence, Melee, Recovery: more from your gear, each line only when you wear some of it
//gs c stats   show or hide these lines
//gs c stats all   all of them, or only DT, Haste and Hit again
]]

local GS = gearswap
local res = GS.res
local D = BIS.D
local STATS = {lines = {}}
BIS.stats = STATS

local SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'left_ear', 'right_ear', 'body', 'hands', 'left_ring', 'right_ring', 'back', 'waist', 'legs', 'feet'}
local GREEN, YELLOW, GREY, RED, BLUE = '120,230,140', '255,200,90', '150,150,150', '240,110,110', '130,190,255'
local TWO_HANDED = {[1] = true, [4] = true, [6] = true, [7] = true, [8] = true, [10] = true, [12] = true} -- by weapon skill: hand-to-hand, great sword...
local LANDED = {[236] = true, [237] = true, [268] = true, [271] = true}
local RESISTED = {[85] = true, [284] = true, [653] = true, [655] = true}
local CHECKPARAM = {[712] = 'main', [713] = 'sub', [714] = 'ranged', [715] = 'defence'}

local function paint(rgb, text) return '\\cs(' .. rgb .. ')' .. text .. '\\cr' end
local function round(n) return math.floor(n * 10 + 0.5) / 10 end
-- "53%": blue past the cap, where the rest does nothing, green at it, yellow from half of it, red below
local function level(value, cap)
    local colour = value > cap + 0.05 and BLUE or value >= cap - 0.05 and GREEN or value >= cap / 2 and YELLOW or RED
    return paint(colour, ('%g%%'):format(round(value)))
end

------------------------------------------------------------------ what you wear

local read = {} -- the stats of each piece, by item and augments, so a piece is only read once
local function worn_stats()
    local equipment, total, pieces = windower.ffxi.get_items('equipment'), {}, {}
    if type(equipment) ~= 'table' then return total, '' end
    for _, slot in ipairs(SLOTS) do
        local at, bag = equipment[slot], equipment[slot .. '_bag']
        local item = at and at > 0 and windower.ffxi.get_items(bag, at)
        if type(item) == 'table' and item.id and item.id > 0 and res.items[item.id] then
            local key = item.id .. ':' .. tostring(item.extdata)
            read[key] = read[key] or BIS.read_copy(item, bag, at).stats
            for stat, value in pairs(read[key]) do total[stat] = (total[stat] or 0) + value end
            pieces[#pieces + 1] = key
        end
    end
    total.has_range = (equipment.range or 0) > 0
    total.main_id = equipment.main and equipment.main > 0 and (windower.ffxi.get_items(equipment.main_bag, equipment.main) or {}).id
    return total, table.concat(pieces, ',')
end

local function buffs_key()
    local me = windower.ffxi.get_player()
    local ids = {}
    for _, id in ipairs(me and me.buffs or {}) do if id ~= 255 then ids[#ids + 1] = id end end
    table.sort(ids)
    return table.concat(ids, ',')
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
    if not kind then return end
    local me = windower.ffxi.get_player()
    if not me or data:unpack('I', 0x05) ~= me.id then return end
    if kind == 'main' then STATS.param = {} end -- the first line of a new answer
    STATS.param[kind] = {data:unpack('I', 0x0D), data:unpack('I', 0x11)}
    STATS.checked = now_key
    if os.clock() - asked_at < 5 then return true end
end)

------------------------------------------------------------------ hits and spells, on the monster you fight

local spells = {landed = 0, total = 0, mob = nil, by_spell = {}, order = {}} -- by_spell[name] = {landed, total}, in the order first cast
local CASTERS = {RDM = true, BLM = true, SCH = true, WHM = true} -- jobs that live by their debuffs: magic accuracy in the short box
windower.raw_register_event('action', function(act)
    local me = windower.ffxi.get_player()
    if not act or not me or act.actor_id ~= me.id or act.category ~= 4 then return end
    for _, target in pairs(act.targets or {}) do
        for _, action in pairs(target.actions or {}) do
            local landed, resisted = LANDED[action.message], RESISTED[action.message]
            if landed or resisted then
                if spells.mob ~= target.id then spells.landed, spells.total, spells.mob, spells.by_spell, spells.order = 0, 0, target.id, {}, {} end
                spells.total = spells.total + 1
                if landed then spells.landed = spells.landed + 1 end
                local spell = res.spells[act.param]
                local name = spell and spell.en or '?'
                local one = spells.by_spell[name]
                if not one then
                    one = {0, 0}
                    spells.by_spell[name] = one
                    spells.order[#spells.order + 1] = name
                end
                one[2] = one[2] + 1
                if landed then one[1] = one[1] + 1 end
            end
        end
    end
end)
windower.raw_register_event('zone change', function() spells.landed, spells.total, spells.mob, spells.by_spell, spells.order = 0, 0, nil, {}, {} end)

------------------------------------------------------------------ the lines

local function label(text) return paint(GREY, ('%-10s'):format(text)) end

-- "STP 30  DA 10": the stats you wear some of, in this order. Nothing when you wear none of them.
local function some(total, list)
    local out = {}
    for _, x in ipairs(list) do
        local value = total[x[1]] or 0
        if value ~= 0 then out[#out + 1] = paint(GREY, x[2] .. ' ') .. ('%g'):format(round(value)) end
    end
    return #out > 0 and table.concat(out, '  ') or nil
end

local function dt_line(total, all)
    local dt, pdt, mdt = total.dt or 0, total.pdt or 0, total.mdt or 0
    local shell = buffactive['Shell'] and paint(GREY, '  +Shell') or ''
    local parts = all and some(total, {{'dt', 'DT'}, {'pdt', 'PDT'}, {'mdt', 'MDT'}})
    return label('DT') .. 'physical ' .. level(dt + pdt, 50) .. '  magic ' .. level(dt + mdt, 50) .. shell
        .. (parts and paint(GREY, '   from ') .. parts or '')
end

local function two_handed(total)
    local main = total.main_id and res.items[total.main_id]
    return main and TWO_HANDED[main.skill] or false
end

local function haste_line(total)
    local line = label('Haste') .. 'equipment ' .. level(total.haste or 0, D.haste.gear_cap)
    -- what others cast on you and your own abilities: yellow until the cap, as they depend on your party
    local spells, abilities = BIS.magic_haste(), BIS.ja_haste(two_handed(total))
    local function bonus(value, cap) return paint(value >= cap - 0.05 and GREEN or YELLOW, ('%g%%'):format(round(value))) end
    line = line .. '  spells ' .. (spells > 0 and bonus(spells, D.haste.magic_cap) or paint(GREY, 'none'))
    if abilities > 0 then line = line .. '  abilities ' .. bonus(abilities, D.haste.ja_cap) end
    if BIS.dual then
        local need = BIS.dual_wield_needed()
        line = line .. '\n' .. label('Dual W.') .. 'worn ' .. (need > 0 and level(total.dw or 0, need) or ('%g%%'):format(total.dw or 0))
            .. paint(GREY, '  needed ') .. ('%d%%'):format(need)
    end
    return line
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

local function hit_line(total)
    local swings = BIS.swings
    if not swings or swings.total < 1 then return nil end
    local cap = two_handed(total) and 95 or 99
    local rate = swings.hit / swings.total * 100
    local colour = swings.total < 10 and GREY or rate >= cap - 4 and GREEN or rate >= 85 and YELLOW or RED
    return label('Hit') .. paint(colour, ('%d%%'):format(rate)) .. paint(GREY, (' of %d swings, cap %d%%'):format(swings.total, cap))
end

-- Green when it nearly always lands, red when it hardly does
local function landed(hits, tries)
    local rate = hits / tries
    return paint(rate >= .9 and GREEN or rate >= .7 and YELLOW or RED, ('%d/%d'):format(hits, tries))
end

-- For a caster: the magic accuracy of the set you cast debuffs in, and how each debuff did on this monster
local function caster_lines(all)
    local set = sets and sets.Midcast and sets.Midcast.Enfeebling
    local out = {}
    if all and type(set) == 'table' and BIS.set_stats then
        out[1] = label('M.Acc') .. ('+%d'):format((BIS.set_stats(set).macc or 0)) .. paint(GREY, ' in your debuff set')
    end
    if #spells.order > 0 then
        local parts = {}
        for i = math.max(1, #spells.order - 3), #spells.order do -- the last four spells
            local name = spells.order[i]
            parts[#parts + 1] = paint(GREY, name .. ' ') .. landed(spells.by_spell[name][1], spells.by_spell[name][2])
        end
        out[#out + 1] = label('Debuffs') .. table.concat(parts, '  ')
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
local MELEE = {{'stp', 'STP'}, {'da', 'DA'}, {'ta', 'TA'}, {'qa', 'QA'}, {'crit', 'Crit'}, {'wsd', 'WSD'}, {'pdl', 'PDL'}}
local RECOVERY = {{'regen', 'Regen'}, {'refresh', 'Refresh'}, {'regain', 'Regain'}}

-- Once a second: reads your gear, asks /checkparam when it is time, and says whether the lines changed.
-- all: every line, not only DT, haste and hit rate.
function BIS.stats_tick(now, all)
    local total, gear = worn_stats()
    local key = gear .. '|' .. buffs_key()
    if key ~= now_key then now_key, steady_since = key, now end
    if all and STATS.checked ~= now_key and now - steady_since >= 3 and now - last_ask >= 10 and ready_to_ask() then
        last_ask, asked_at = now, os.clock()
        ask_checkparam()
    end
    local out = {dt_line(total, all), haste_line(total)}
    if all then for _, line in ipairs(param_lines(total)) do out[#out + 1] = line end end
    local caster = CASTERS[player.main_job]
    local more = {hit_line(total)}
    if all then
        more = {more[1], not caster and macc_line(total) or nil, gear_line('M.Attack', total, MAGIC), gear_line('M.Defence', total, MAGIC_DEFENCE),
            gear_line('Melee', total, MELEE), gear_line('Recovery', total, RECOVERY)}
    end
    for i = 1, 6 do if more[i] then out[#out + 1] = more[i] end end
    if caster then for _, line in ipairs(caster_lines(all)) do out[#out + 1] = line end end
    local before = table.concat(STATS.lines, '\n')
    STATS.lines = out
    return table.concat(out, '\n') ~= before
end

function BIS.stat_lines() return STATS.lines end
