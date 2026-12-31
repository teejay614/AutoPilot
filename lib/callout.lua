-- Says in party chat when you get an ailment that stops you, so someone can help. Off until you switch it on.
-- It first gives them a few seconds, and says nothing when it is gone by then.
-- Two on the list are not ailments: 'erase' is anything on you that Erase takes off, and 'dispel' a buff on the enemy you fight.
-- The game lets you chat while you are asleep, petrified, stunned or charmed, so the message still goes out.
local status = require('lib/status')
local callout = {}

callout.DEFAULT = 'sleep,petrification,terror,charm,doom,silence,amnesia'
callout.WAIT = 30 -- seconds before the same ailment is called out again
callout.PATIENCE = 5 -- seconds your party gets to help before it asks

local AT_ONCE = {doom = true, charm = true} -- there is no time to wait with these
local NEARLY_DEAD = 15 -- % HP: below this a Dispel comes too late to matter
local function set(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
local CAN = {dispel = set('RDM', 'BRD', 'SCH', 'COR', 'BLU'), erase = set('WHM', 'SCH', 'DNC')} -- as main or support job
local ERASE = {} -- by buff: Erase takes it off
for _, x in ipairs(require('lib/spells').removals) do
    if x.spell == 'Erase' then for _, b in ipairs(x.status) do ERASE[b] = true end end
end

local SAY = { -- what goes after /p. Any other effect on your list is said by its name
    sleep = 'Asleep! Please wake me',
    petrification = 'Petrified! I need Stona',
    terror = "Terrorized, I can't act",
    charm = 'Charmed! Careful, I may attack you',
    doom = 'Doomed! I need Cursna or Holy Water',
    silence = 'Silenced, I need Silena or Echo Drops',
    amnesia = 'Amnesia: no abilities or weaponskills',
    paralysis = 'Paralyzed, I need Paralyna',
    stun = 'Stunned',
    bind = "Bound, I can't move",
    curse = 'Cursed, I need Cursna',
    plague = 'Plagued, I need Viruna',
    disease = 'Diseased, I need Viruna',
    blindness = 'Blinded, I need Blindna',
}

local last = {} -- by ailment, or enemy and buff: when it was last said
local waiting = {} -- by the same: {at = when to ask, text = function(now): what to say, or nil when it is no longer needed}

local function list(settings)
    local t = {}
    for name in (settings.callout_list or ''):gmatch('[^,]+') do t[name] = true end
    return t
end

local function names(t)
    local out = {}
    for name in pairs(t) do out[#out + 1] = name end
    table.sort(out)
    return out
end

-- Anyone but you and your trusts: they can't read it. jobs: only those with one of these. Somebody whose jobs we don't know counts.
local function someone_to_tell(jobs)
    local party = windower.ffxi.get_party() or {}
    for i = 1, 5 do
        local m = party['p' .. i]
        if m and m.mob and not m.mob.is_npc and (not jobs or status.has_job(m.mob.id, jobs) ~= false) then return true end
    end
    return false
end

local function on_you(id)
    for _, b in ipairs((windower.ffxi.get_player() or {}).buffs or {}) do if b == id then return true end end
    return false
end

-- Say it once the time is up. text(now) looks whether it is still needed.
local function ask(key, now, wait, text)
    if last[key] and now - last[key] < callout.WAIT then return end
    waiting[key] = {at = waiting[key] and waiting[key].at or now + wait, text = text}
end

-- Call this when you gain a status effect.
function callout.gain(id, settings, res, now)
    if not settings.callout then return end
    local buff, on = res.buffs[id], list(settings)
    local name = buff and buff.en and buff.en:lower()
    if not name then return end
    if on[name] then
        ask(name, now, AT_ONCE[name] and 0 or callout.PATIENCE, function()
            return (AT_ONCE[name] or on_you(id)) and someone_to_tell() and (SAY[name] or (buff.en .. '!'))
        end)
    elseif on.erase and ERASE[id] then
        ask('erase', now, callout.PATIENCE, function() return on_you(id) and someone_to_tell(CAN.erase) and 'I need Erase: ' .. buff.en end)
    end
end

-- Call this for each action in battle. takes_off(buff): whether Dispel can take that buff off.
function callout.foe(a, settings, res, now, takes_off)
    if not settings.callout or a.category ~= 11 and a.category ~= 4 or not list(settings).dispel then return end
    local function fighting() -- the enemy, while you are on it
        local me, foe = windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('t')
        return me and me.status == 1 and foe and foe.id == a.actor_id and (foe.hpp or 0) >= NEARLY_DEAD and foe or nil
    end
    local foe = fighting()
    if not foe then return end
    local move = (a.category == 4 and res.spells or res.monster_abilities)[a.param]
    for _, t in ipairs(a.targets or {}) do
        local hit = t.id == foe.id and t.actions and t.actions[1]
        local id = hit and status.gains(hit.message) and hit.param
        if id and takes_off(id) and res.buffs[id] then
            ask(foe.id .. ':' .. id, now, callout.PATIENCE, function(at)
                return fighting() and status.of(foe.id, at)[id] and someone_to_tell(CAN.dispel)
                    and ('%s used %s: %s. Dispel, please'):format(foe.name, move and move.en or 'a move', res.buffs[id].en)
            end)
        end
    end
end

-- Says what has waited long enough. Runs every frame, so it is done at once when nothing waits.
function callout.step(settings, now)
    if not next(waiting) then return end
    for key, w in pairs(waiting) do
        if now >= w.at then
            waiting[key] = nil
            local text = settings.callout and w.text(now)
            if text then
                last[key] = now
                windower.chat.input('/p ' .. text)
            end
        end
    end
end

-- For the page: every ailment it has words for and any you added, and the ones that are on.
function callout.known(settings)
    local on, all = list(settings), {dispel = true, erase = true}
    for name in pairs(SAY) do all[name] = true end
    for name in pairs(on) do all[name] = true end
    return names(all), names(on)
end

callout.LABEL = {dispel = 'Ask for Dispel when the enemy has a buff', erase = 'Ask for Erase'} -- on the page

-- Puts just these on the list. Returns why it didn't work, or nil.
function callout.choose(wanted, settings, save)
    if type(wanted) ~= 'table' then return 'That is not a list' end
    local can, t = {}, {}
    for _, name in ipairs((callout.known(settings))) do can[name] = true end
    for _, name in ipairs(wanted) do
        if not can[name] then return 'No such ailment' end
        t[name] = true
    end
    settings.callout_list = table.concat(names(t), ',')
    save()
end

-- //ap callout ... Returns what to say back.
function callout.command(args, settings, res, save)
    local word, rest = args[2] and args[2]:lower(), table.concat(args, ' ', 3):lower()
    local t = list(settings)
    if word == nil or word == 'on' or word == 'off' then
        if word then settings.callout = word == 'on' else settings.callout = not settings.callout end
        save()
        return 'Ailments in party chat ' .. (settings.callout and 'ON' or 'OFF') .. ': ' .. table.concat(names(t), ', ')
    elseif word == 'list' then
        return 'Ailments said in party chat: ' .. table.concat(names(t), ', ') .. (settings.callout and '' or '  (switched off: //ap callout on)')
    elseif (word == 'add' or word == 'remove') and rest ~= '' then
        local known = CAN[rest] ~= nil
        for _, b in pairs(res.buffs) do if b.en and b.en:lower() == rest then known = true break end end
        if not known then return 'No status effect called ' .. rest end
        t[rest] = word == 'add' or nil
        settings.callout_list = table.concat(names(t), ',')
        save()
        return (word == 'add' and 'Added ' or 'Removed ') .. rest .. '. Said in party chat: ' .. table.concat(names(t), ', ')
    elseif word == 'reset' then
        settings.callout_list = callout.DEFAULT
        save()
        return 'Back to: ' .. table.concat(names(list(settings)), ', ')
    end
    return 'Use //ap callout on, off, list, add <effect>, remove <effect> or reset'
end

return callout
