-- Remembers which status effects your party has. The game lists them for players, but says nothing about trusts or the alliance,
-- so for those we note every "gains the effect of" and "wears off" that goes by.
local auras = require('lib/auras')
local status = {}

local listed, heard = {}, {} -- by character id: what the game lists, and what we heard, {[buff id] = when to stop believing it}

-- Buff 2 and friends, from the numbers in the game's battle messages.
local function set(list) local t = {} for _, v in ipairs(list) do t[v] = true end return t end
local GAINS = set({82, 127, 141, 186, 194, 203, 205, 230, 236, 237, 242, 243, 266, 267, 268, 269, 270, 271, 272, 277, 278, 279, 280, 319, 320,
    375, 412, 645, 754, 755, 804})
local LOSES = set({64, 83, 123, 159, 204, 206, 321, 322, 341, 342, 343, 344, 350, 378, 531, 647, 805, 806})
local EXTRA = set({160, 164}) -- "Additional effect: poison"
status.REMOVED, status.NO_EFFECT = set({83, 341, 342, 343, 344, 647}), 75
local FORGET = 120 -- seconds
function status.gains(message) return GAINS[message] end -- for lib/track.lua
function status.loses(message) return LOSES[message] end
function status.extra(message) return EXTRA[message] end

-- A hit wakes someone up, and the game doesn't say so: melee, weapon skills, abilities, ranged attacks and spells that do damage.
local WAKES = set({1, 2, 67, 110, 185, 252, 264, 352, 353, 576, 577})
status.SLEEP = {2, 19, 193}
function status.woke(message, damage) return WAKES[message] and (damage or 0) > 0 or false end

-- Spells that only say how much damage they did, but leave an effect: Dia and Bio.
local DAMAGE, LINGERS = set({2, 252, 264, 265}), {[134] = 135, [135] = 134}
function status.lingers(id, message, buff, till)
    if not DAMAGE[message] or not LINGERS[buff] then return end
    status.heard(id, buff, till)
    heard[id][LINGERS[buff]] = nil -- only one of them at a time
end

function status.clear() listed, heard = {}, {} auras.clear() end
function status.forget(id) heard[id] = nil end
function status.heard(id, buff, till)
    heard[id] = heard[id] or {}
    heard[id][buff] = till
end

-- Whether the game lists what this one has on
function status.lists(id) return listed[id] ~= nil end

-- {[buff id] = true}
function status.of(id, now)
    if listed[id] then return listed[id] end
    local out = {}
    for buff, till in pairs(heard[id] or {}) do if now < till then out[buff] = true end end
    return out
end

local function number(data, at, bytes)
    local n = 0
    for i = bytes - 1, 0, -1 do n = n * 256 + (data:byte(at + i) or 0) end
    return n
end
-- Packet 0x076: up to five party members, 48 bytes each. A buff's number is one byte plus two bits from the mask before it.
function status.packet(data, now, me)
    listed = {}
    for i = 0, 4 do
        local at = i * 48 + 5
        local id = number(data, at, 4)
        if id ~= 0 then
            local buffs = {}
            for n = 0, 31 do
                local high = math.floor((data:byte(at + 8 + math.floor(n / 4)) or 0) / 4 ^ (n % 4)) % 4
                local buff = (data:byte(at + 16 + n) or 255) + 256 * high
                if buff ~= 255 and buff ~= 0 then buffs[buff] = true end
            end
            listed[id] = buffs
            auras.note(id, buffs, now)
        end
    end
    auras.only(listed, me)
end

-- Jobs in your party, for leaving a buff to a job that does it better (lib/magic.lua).
-- Players: from packet 0x0DD, the game's update about one party member. Trusts aren't in it, so the ones we know go by name.
local jobs, both = {}, {} -- main job, and {main, support}
local TRUSTS = {Trion = 'PLD', Curilla = 'PLD', Rahal = 'PLD', Valaineral = 'PLD', ArkEV = 'PLD', ['Ark Angel EV'] = 'PLD', ['Koru-Moru'] = 'RDM'}
function status.member(data, names) -- names: res.jobs
    local id, job = number(data, 5, 4), data:byte(0x23)
    if id ~= 0 and job and names[job] then
        jobs[id] = names[job].ens
        local sub = names[data:byte(0x25)]
        both[id] = job ~= 0 and {jobs[id], sub and sub.ens} or nil -- 0: they are anonymous
    end
end
-- Whether they have one of these jobs, {WHM = true}, as main or support job. nil when we don't know their jobs.
function status.has_job(id, wanted)
    local b = both[id]
    if b then return wanted[b[1]] or b[2] and wanted[b[2]] or false end
end
-- Level and master level, from packet 0x0DD about somebody in your party, or 0x0DF about you. Level Sync can lower them.
-- Returns id, main job, level and master level, or nothing when they are anonymous or the game left it out.
function status.read_levels(id, data)
    local from = id == 0x0DD and 0x23 or 0x21
    local job, level, master = data:byte(from), data:byte(from + 1), data:byte(from + 4)
    if not master or job == 0 or level == 0 then return end
    return number(data, 5, 4), job, level, master
end
local levels = {} -- by id: {level, master level}, as the game said it last
function status.levels(id, data)
    local who, _, level, master = status.read_levels(id, data)
    if who then levels[who] = {level, master} elseif #data >= 8 then levels[number(data, 5, 4)] = nil end
end
function status.level(id) if levels[id] then return levels[id][1], levels[id][2] end end
function status.job(id, name) return jobs[id] or TRUSTS[name] end

-- One line of a battle message. lasts: how long that spell's effect lasts, if we know.
function status.message(id, message, buff, now, lasts)
    if GAINS[message] then
        status.heard(id, buff, now + (lasts or FORGET))
        auras.told(id, buff, now)
    elseif LOSES[message] and heard[id] then heard[id][buff] = nil end
end

function status.action(a, now, lasts)
    for _, t in ipairs(a.targets) do
        for _, hit in ipairs(t.actions or {}) do
            if status.woke(hit.message, hit.param) and heard[t.id] then for _, b in ipairs(status.SLEEP) do heard[t.id][b] = nil end end
            status.message(t.id, hit.message, hit.param, now, lasts)
            if hit.has_add_effect and EXTRA[hit.add_effect_message] then
                status.heard(t.id, hit.add_effect_param, now + FORGET)
                auras.told(t.id, hit.add_effect_param, now)
            end
        end
    end
end

return status
