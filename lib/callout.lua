-- Says in party chat when you get an ailment that stops you, so someone can help. Off until you switch it on.
-- It first gives them a few seconds, and says nothing when it is gone by then. Only doom, Dispel and Stun are said right away.
-- Two on the list are not ailments: 'erase' is anything on you that Erase takes off, and 'dispel' a buff on the enemy you fight.
-- A third, 'thanks', thanks the player whose Erase took something off you.
-- It also asks for Stun when that enemy starts a move you picked. Those are on a list of their own.
-- The game lets you chat while you are asleep, petrified, stunned or charmed, so the message still goes out.
local status = require('lib/status')
local word = require('lib/asking').word
local callout = {}

callout.DEFAULT = 'sleep,petrification,terror,charm,doom,silence,amnesia'
callout.WAIT = 30 -- seconds before the same ailment is called out again
callout.PATIENCE = 5 -- seconds your party gets to help before it asks

local ERASE_SPELL, GONE = 143, {[83] = true, [341] = true, [342] = true, [570] = true} -- what the game says when it took something off
local MOMENT = 2 -- seconds before it says thank you, as nobody types that at once
local NEARLY_DEAD = 15 -- % HP: below this a Dispel comes too late to matter
local function set(...) local t = {} for _, n in ipairs({...}) do t[n] = true end return t end
local CAN = {dispel = set('RDM', 'BRD', 'SCH', 'COR', 'BLU'), erase = set('WHM', 'SCH', 'DNC'),
    stun = set('BLM', 'DRK', 'BLU', 'PLD', 'DNC')} -- as main or support job
local ERASE = {} -- by buff: Erase takes it off
for _, x in ipairs(require('lib/spells').removals) do
    if x.spell == 'Erase' then for _, b in ipairs(x.status) do ERASE[b] = true end end
end

-- The game's own auto-translate words, so everyone reads them in their language: see lib/asking.lua. What Dispel takes off the enemy and Erase takes off you, by buff.
local PLEASE, DISPEL, STUN = word(4618), word(7023), word(7003)
local WORD = {[33] = 6917, [34] = 7006, [35] = 7005, [36] = 6920, [37] = 6954, [38] = 6952, [39] = 6924, [40] = 6913, [41] = 7014, [42] = 6967, [43] = 6966, [68] = 7967,
    [94] = 6987, [95] = 6985, [96] = 7020, [97] = 7001, [98] = 6991, [99] = 6981, [116] = 7025, [173] = 7037, [228] = 7104, [265] = 7081,
    [45] = 7941, [56] = 7966, [57] = 7948, [58] = 7938, [59] = 7944, [60] = 7991, [61] = 7940, [64] = 7939, [227] = 8198, [581] = 7081,
    [80] = 7095, [81] = 7096, [82] = 7097, [83] = 7098, [84] = 7099, [85] = 7100, [86] = 7101, -- STR Boost is {Boost-STR}
    [88] = 8215, [89] = 8201, [90] = 8221, [91] = 8219, [92] = 8220, [93] = 8218, [190] = 8217, [191] = 8207, -- Defense Boost is {Defense Bonus}
    [11] = 6957, [12] = 2150, [13] = 6918, [21] = 7072, [128] = 7004, [129] = 7002, [130] = 7010, [131] = 6997, [132] = 7021, [133] = 6959,
    [134] = 6936, [135] = 6950, [156] = 7028, [192] = 7174, [194] = 7170, [565] = 6918, [567] = 2150}
local STUNS = {Stun = 7003, ['Shield Bash'] = 7943, ['Weapon Bash'] = 7990, ['Violent Flourish'] = 8096, ['Shoulder Tackle'] = 8450, ['Flat Blade'] = 8456,
    Brainshaker = 8458, ['Leg Sweep'] = 8482, ['Smash Axe'] = 8496, ['Tachi: Hobaku'] = 8506} -- what you can stun with
local BEGIN, MOST, LONGEST = 24931, 30, 400 -- what the game says when a move starts. How many moves you can pick, and letters for all of them

-- A status effect in those words, or its own name when there are none. STR Down is {Strength} {Down}, DEX Down has only {Down}.
local DOWN, LESS = word(3592), {STR = word(2194), Attack = word(2062), ['Magic Atk.'] = word(2083) .. ' ' .. word(2062)}
local function effect(buff)
    if WORD[buff.id] then return word(WORD[buff.id]) end
    local what = buff.en:match('^(.+) Down$')
    return what and (LESS[what] or what) .. ' ' .. DOWN or buff.en
end
-- A move or spell in those words when the game has them, like {Metallic Body}, or its own name. Looks through them once, when it is first needed.
local FIRST = 6912 -- spells, abilities and moves start here. A number that ends on a 0 byte would cut the message off
local moves
local function move_word(res, name)
    if not moves then
        moves = {}
        for id, x in pairs(res.auto_translates or {}) do
            if type(id) == 'number' and id >= FIRST and id % 256 ~= 0 and x.en then moves[x.en:lower()] = id end
        end
    end
    local id = moves[name:lower()]
    return id and word(id) or name
end
-- Like {Stona} {please}: {Petrified}. spell and why: the number of such a word, or plain text for why.
local function please(spell, why) return ('%s %s: %s'):format(word(spell), PLEASE, type(why) == 'number' and word(why) or why) end

local SAY = { -- what goes after /p. Any other effect on your list is said by its name
    sleep = please(6951, 2142), -- a Cure wakes you
    petrification = please(6955, 2149),
    terror = 'One moment ' .. PLEASE .. ': Terror', -- nothing takes this off, or amnesia
    charm = please(7012, 2146), -- a charmed player is put to sleep, so they don't attack you
    doom = please(7013, 'Doomed!'),
    silence = please(6939, 2152),
    amnesia = ('One moment %s: Amnesia, no %s'):format(PLEASE, word(2080)), -- {Weapon Skill}
    paralysis = please(6949, 2144),
    stun = ('One moment %s: %s'):format(PLEASE, STUN),
    bind = ('One moment %s: %s'):format(PLEASE, word(6957)),
    curse = please(7013, 2140),
    plague = please(6914, 'Plague'),
    disease = please(6914, 2141),
    blindness = please(6977, 2143),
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

-- Switched off, held back with everything else (see lib/posts.lua), or a GM wrote to you
local function silent(settings) return not settings.callout or settings.auto_posts == false or require('lib/gm').locked() end

-- The moves you picked, in small letters.
local function stuns(settings)
    local t = {}
    for name in (settings.callout_stun or ''):gmatch('[^,]+') do t[name] = true end
    return t
end

-- The name of an enemy move or spell as the game writes it, or nil.
local function move_called(res, name)
    name = name:lower()
    for _, list in ipairs({res.monster_abilities, res.weapon_skills, res.spells}) do
        for _, m in pairs(list) do if m.en and m.en:lower() == name and not name:find(',') then return m.en end end
    end
end

-- Keeps these as the moves to ask for Stun on. Returns what is wrong, or nil.
local function keep_stuns(t, settings, save)
    local list = names(t)
    local text = table.concat(list, ',')
    if #list > MOST or #text > LONGEST then return ('That is too many. At most %d moves'):format(MOST) end
    settings.callout_stun = text
    save()
end

-- Say it once the time is up. text(now) looks whether it is still needed.
local function ask(key, now, wait, text)
    if last[key] and now - last[key] < callout.WAIT then return end
    waiting[key] = {at = waiting[key] and waiting[key].at or now + wait, text = text}
end

-- Call this when you gain a status effect.
function callout.gain(id, settings, res, now)
    if silent(settings) then return end
    local buff, on = res.buffs[id], list(settings)
    local name = buff and buff.en and buff.en:lower()
    if not name then return end
    if on[name] then
        local doomed = name == 'doom' -- it kills you, so there is no time to wait
        ask(name, now, doomed and 0 or callout.PATIENCE, function()
            return (doomed or on_you(id)) and someone_to_tell() and (SAY[name] or (buff.en .. '!'))
        end)
    elseif on.erase and ERASE[id] then
        ask('erase', now, callout.PATIENCE, function() return on_you(id) and someone_to_tell(CAN.erase) and please(7024, effect(buff)) end)
    end
end

-- Somebody's Erase took something off you: thanks them, once in a while. Not your trusts, or yourself.
local function thanks(a, settings, now)
    if a.category ~= 4 or a.param ~= ERASE_SPELL or not list(settings).thanks then return end
    local me, party = windower.ffxi.get_player(), windower.ffxi.get_party() or {}
    local helped = false
    for _, t in ipairs(a.targets or {}) do
        for _, hit in ipairs(me and t.id == me.id and t.actions or {}) do helped = helped or GONE[hit.message] end
    end
    if not helped then return end
    for i = 1, 5 do
        local m = party['p' .. i]
        if m and m.mob and m.mob.id == a.actor_id and not m.mob.is_npc then
            ask('thanks:' .. m.name, now, MOMENT, function() return word(268) .. ' ' .. m.name end) -- {Thank you.}
        end
    end
end

-- The enemy you fight, when it did this and isn't nearly dead.
local function fighting(a)
    local me, foe = windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('t')
    return me and me.status == 1 and foe and foe.id == a.actor_id and (foe.hpp or 0) >= NEARLY_DEAD and foe or nil
end

-- It starts a move: asks for Stun right away when it is one you picked, as there are only a few seconds.
local function starts(a, settings, res, now)
    if a.param ~= BEGIN or (settings.callout_stun or '') == '' then return end
    local hit = a.targets and a.targets[1] and a.targets[1].actions and a.targets[1].actions[1]
    if not hit or hit.message == 0 then return end
    local move = a.category == 8 and res.spells[hit.param] or a.category == 7 and (res.monster_abilities[hit.param] or res.weapon_skills[hit.param])
    if not move or not move.en or not stuns(settings)[move.en:lower()] then return end
    local foe = fighting(a)
    if not foe then return end
    ask('stun:' .. move.en, now, 0, function() return someone_to_tell(CAN.stun) and ('%s %s %s: %s'):format(STUN, PLEASE, foe.name, move_word(res, move.en)) end)
end

-- An enemy's move was stopped. x: from lib/movelog.lua, by = what you stunned it with. Says so when it is a move you picked, so nobody else has to.
function callout.stopped(x, settings, now)
    if silent(settings) or not x.by or not stuns(settings)[x.move:lower()] then return end
    ask('stunned:' .. x.move, now, 0, function()
        return someone_to_tell() and ('Used %s on %s: %s %s'):format(STUNS[x.by] and word(STUNS[x.by]) or x.by, x.enemy, STUN, x.move)
    end)
end

-- Call this for each action in battle. takes_off(buff): whether Dispel can take that buff off.
function callout.foe(a, settings, res, now, takes_off)
    if silent(settings) then return end
    thanks(a, settings, now)
    if a.category == 7 or a.category == 8 then return starts(a, settings, res, now) end
    if a.category ~= 11 and a.category ~= 4 or not list(settings).dispel then return end
    local foe = fighting(a)
    if not foe then return end
    for _, t in ipairs(a.targets or {}) do
        local hit = t.id == foe.id and t.actions and t.actions[1]
        local id = hit and status.gains(hit.message) and hit.param
        if id and takes_off(id) and res.buffs[id] then
            ask(foe.name .. ':' .. id, now, 0, function(at)
                if not (fighting(a) and status.of(foe.id, at)[id] and someone_to_tell(CAN.dispel)) then return end
                local it = a.category == 4 and res.spells[a.param] or a.category == 11 and (res.monster_abilities[a.param] or res.weapon_skills[a.param])
                local used, got = it and it.en and ' used ' .. move_word(res, it.en) or '', res.buffs[id]
                if it and it.en == got.en then return ('%s %s %s%s'):format(DISPEL, PLEASE, foe.name, used) end -- a spell called like its buff
                return ('%s %s %s%s: %s'):format(DISPEL, PLEASE, foe.name, used, effect(got))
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
            local text = not silent(settings) and w.text(now)
            if text then
                last[key] = now
                require('lib/saylog').mine(text, now)
                windower.chat.input('/p ' .. text)
            end
        end
    end
end

-- For the page: every ailment it has words for and any you added, and the ones that are on.
function callout.known(settings)
    local on, all = list(settings), {dispel = true, erase = true, thanks = true}
    for name in pairs(SAY) do all[name] = true end
    for name in pairs(on) do all[name] = true end
    return names(all), names(on)
end

callout.LABEL = {dispel = 'Ask for Dispel when the enemy has a buff', erase = 'Ask for Erase', thanks = 'Thank whoever Erases you'} -- on the page

-- Puts the usual ones, Dispel, Erase and the thanks on the list, with what you added yourself: for //ap posts on.
function callout.all(settings)
    local t = list(settings)
    for name in (callout.DEFAULT .. ',dispel,erase,thanks'):gmatch('[^,]+') do t[name] = true end
    settings.callout_list = table.concat(names(t), ',')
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

-- The moves it asks for Stun on, for the page. res: the game's lists, for how they are written.
function callout.stuns(settings, res)
    local out = names(stuns(settings))
    for i, name in ipairs(out) do out[i] = move_called(res, name) or name end
    return out
end

-- Puts just these moves on that list. Returns why it didn't work, or nil.
function callout.choose_stuns(wanted, settings, res, save)
    if type(wanted) ~= 'table' then return 'That is not a list' end
    local t, had = {}, stuns(settings)
    for _, name in ipairs(wanted) do
        if type(name) ~= 'string' then return 'That is not a list' end
        if not had[name:lower()] and not move_called(res, name) then return 'No enemy move called ' .. name end
        t[name:lower()] = true
    end
    return keep_stuns(t, settings, save)
end

-- //ap callout stun add|remove <move>, or list
local function stun_command(args, settings, res, save)
    local what, name = args[3] and args[3]:lower() or 'list', table.concat(args, ' ', 4)
    local t = stuns(settings)
    if (what == 'add' or what == 'remove') and name ~= '' then
        local move = move_called(res, name)
        if what == 'add' and not move then return 'No enemy move called ' .. name end
        if what == 'remove' and not t[name:lower()] then return name .. ' is not on the list' end
        t[name:lower()] = what == 'add' or nil
        local problem = keep_stuns(t, settings, save)
        if problem then return problem end
    elseif what ~= 'list' then return 'Use //ap callout stun add <move>, remove <move> or list' end
    local now = table.concat(callout.stuns(settings, res), ', ')
    return 'Asks for Stun on: ' .. (now ~= '' and now or 'nothing yet') .. (settings.callout and '' or '  (switched off: //ap callout on)')
end

-- //ap callout ... Returns what to say back.
function callout.command(args, settings, res, save)
    local word, rest = args[2] and args[2]:lower(), table.concat(args, ' ', 3):lower()
    local t = list(settings)
    if word == nil or word == 'on' or word == 'off' then
        if word then settings.callout = word == 'on' else settings.callout = not settings.callout end
        save()
        return 'Ailments in party chat ' .. (settings.callout and 'ON' or 'OFF') .. ': ' .. table.concat(names(t), ', ')
    elseif word == 'stun' then
        return stun_command(args, settings, res, save)
    elseif word == 'list' then
        return 'Ailments said in party chat: ' .. table.concat(names(t), ', ') .. (settings.callout and '' or '  (switched off: //ap callout on)')
    elseif (word == 'add' or word == 'remove') and rest ~= '' then
        local known = CAN[rest] ~= nil or rest == 'thanks'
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
    return 'Use //ap callout on, off, list, add <effect>, remove <effect>, stun add <move> or reset'
end

-- Drops what it was about to say.
function callout.clear() waiting = {} end

return callout
