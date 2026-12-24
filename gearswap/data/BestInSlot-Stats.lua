--[[
BestInSlot-Stats: a few lines in the gear box, under your modes, about what you have on right now.
  DT      damage taken from your gear, physical and magic. Green at the 50% cap
  Haste   from gear, magic and abilities, each green at its cap. With Dual Wield: worn and needed
  Acc     accuracy and attack as the game counts them, with your food and buffs.
          Asked from the game, as /checkparam does, once your gear and buffs stay the same for a few seconds. Grey while it waits
  Hit     how often you hit the monster you fight. 95% is the most there is, 99% with a one-handed weapon
  M.Acc   magic accuracy from gear, and how many of your spells on the monster landed
//gs c stats   show or hide these lines
]]

local GS = gearswap
local res = GS.res
local D = BIS.D
local STATS = {lines = {}}
BIS.stats = STATS

local SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'left_ear', 'right_ear', 'body', 'hands', 'left_ring', 'right_ring', 'back', 'waist', 'legs', 'feet'}
local GREEN, YELLOW, GREY, RED = '120,230,140', '255,200,90', '150,150,150', '240,110,110'
local TWO_HANDED = {[1] = true, [4] = true, [6] = true, [7] = true, [8] = true, [10] = true, [12] = true} -- by weapon skill: hand-to-hand, great sword...
local LANDED = {[236] = true, [237] = true, [268] = true, [271] = true}
local RESISTED = {[85] = true, [284] = true, [653] = true, [655] = true}
local CHECKPARAM = {[712] = 'main', [713] = 'sub', [714] = 'ranged', [715] = 'defence'}

local function paint(rgb, text) return '\\cs(' .. rgb .. ')' .. text .. '\\cr' end
local function round(n) return math.floor(n * 10 + 0.5) / 10 end
local function of(value, cap) -- "22/25", green once it is at the cap
    return paint(value >= cap - 0.05 and GREEN or YELLOW, ('%g/%g'):format(round(value), cap))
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

local spells = {landed = 0, total = 0, mob = nil}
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

local function dt_line(total)
    local dt = total.dt or 0
    local shell = buffactive['Shell'] and paint(GREY, ' +Shell') or ''
    return paint(GREY, 'DT       ') .. 'phys ' .. of(dt + (total.pdt or 0), 50) .. '  mag ' .. of(dt + (total.mdt or 0), 50) .. shell
end

local function haste_line(total)
    local line = paint(GREY, 'Haste    ') .. 'gear ' .. of(total.haste or 0, D.haste.gear_cap) .. '  magic ' .. of(BIS.magic_haste(), D.haste.magic_cap)
        .. '  JA ' .. of(BIS.ja_haste(), D.haste.ja_cap)
    if BIS.dual then line = line .. '\n' .. paint(GREY, 'Dual W.  ') .. 'worn ' .. of(total.dw or 0, BIS.dual_wield_needed()) .. paint(GREY, ' needed') end
    return line
end

local function acc_line(total)
    local p = STATS.param
    if not p.main then return paint(GREY, 'Acc      waiting for /checkparam') end
    local fresh = STATS.checked == now_key
    local function pair(x) return ('%d / %d'):format(x[1], x[2]) end
    local text = 'acc/att ' .. pair(p.main)
    if p.sub then text = text .. '  off ' .. pair(p.sub) end
    if p.ranged and total.has_range then text = text .. '  rng ' .. pair(p.ranged) end
    return paint(GREY, 'Acc      ') .. paint(fresh and '255,255,255' or GREY, text)
end

local function hit_line(total)
    local swings = BIS.swings
    if not swings or swings.total < 1 then return nil end
    local main = total.main_id and res.items[total.main_id]
    local cap = main and TWO_HANDED[main.skill] and 95 or 99
    local rate = swings.hit / swings.total * 100
    local colour = swings.total < 10 and GREY or rate >= cap - 4 and GREEN or rate >= 85 and YELLOW or RED
    return paint(GREY, 'Hit      ') .. paint(colour, ('%d%%'):format(rate)) .. paint(GREY, (' of %d swings, cap %d%%'):format(swings.total, cap))
end

local function macc_line(total)
    if spells.total < 1 and (total.macc or 0) <= 0 then return nil end
    local line = paint(GREY, 'M.Acc    ') .. ('+%d gear'):format(total.macc or 0)
    if spells.total > 0 then
        local rate = spells.landed / spells.total
        line = line .. '  landed ' .. paint(rate >= .9 and GREEN or rate >= .7 and YELLOW or RED, ('%d/%d'):format(spells.landed, spells.total))
    end
    return line
end

-- Once a second: reads your gear, asks /checkparam when it is time, and says whether the lines changed.
function BIS.stats_tick(now)
    local total, gear = worn_stats()
    local key = gear .. '|' .. buffs_key()
    if key ~= now_key then now_key, steady_since = key, now end
    if STATS.checked ~= now_key and now - steady_since >= 3 and now - last_ask >= 10 and ready_to_ask() then
        last_ask, asked_at = now, os.clock()
        ask_checkparam()
    end
    local lines = {dt_line(total), haste_line(total), acc_line(total), hit_line(total), macc_line(total)}
    local out = {}
    for i = 1, 5 do if lines[i] then out[#out + 1] = lines[i] end end
    local before = table.concat(STATS.lines, '\n')
    STATS.lines = out
    return table.concat(out, '\n') ~= before
end

function BIS.stat_lines() return STATS.lines end
