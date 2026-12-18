-- Says in party chat when you get an ailment that stops you, so someone can help. Off until you switch it on.
-- The game lets you chat while you are asleep, petrified, stunned or charmed, so the message still goes out.
local callout = {}

callout.DEFAULT = 'sleep,petrification,terror,charm,doom,silence,amnesia'
callout.WAIT = 30 -- seconds before the same ailment is called out again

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

local last = {} -- by ailment: when it was last said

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

-- Anyone but you and your trusts: they can't read it.
local function someone_to_tell()
    local party = windower.ffxi.get_party() or {}
    for i = 1, 5 do
        local m = party['p' .. i]
        if m and m.mob and not m.mob.is_npc then return true end
    end
    return false
end

-- Call this when you gain a status effect. Returns what it said, or nil.
function callout.gain(id, settings, res, now)
    if not settings.callout then return end
    local buff = res.buffs[id]
    local name = buff and buff.en and buff.en:lower()
    if not name or not list(settings)[name] then return end
    if last[name] and now - last[name] < callout.WAIT then return end
    if not someone_to_tell() then return end
    last[name] = now
    local text = SAY[name] or (buff.en .. '!')
    windower.chat.input('/p ' .. text)
    return text
end

-- For the page: every ailment it has words for and any you added, and the ones that are on.
function callout.known(settings)
    local on, all = list(settings), {}
    for name in pairs(SAY) do all[name] = true end
    for name in pairs(on) do all[name] = true end
    return names(all), names(on)
end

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
        local known = false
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
