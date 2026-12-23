-- Blood pacts with one command: calls the avatar, sends it at your target and orders the pact, leaving out what is done already.
-- It runs when you ask for it, whether Auto is on or off. Auto waits until it is over.
local res = require('resources')
local pact = {assault = true}

-- The pacts of each avatar, by their numbers in the game.
local AVATARS = {
    {'Carbuncle', 512, 520}, {'Cait Sith', 521, 527}, {'Fenrir', 528, 539}, {'Ifrit', 544, 554}, {'Titan', 560, 570}, {'Leviathan', 576, 586},
    {'Garuda', 592, 602}, {'Shiva', 608, 618}, {'Ramuh', 624, 634}, {'Diabolos', 656, 667}, {'Siren', 960, 970}, {'Carbuncle', 773, 773}, {'Cait Sith', 780, 780},
}
local ASTRAL = {} -- only during Astral Flow
for _, n in ipairs({'Searing Light', "Altana's Favor", 'Howling Moon', 'Inferno', 'Earthen Fury', 'Tidal Wave', 'Aerial Blast', 'Diamond Dust', 'Judgment Bolt', 'Ruinous Omen', 'Clarsach Call'}) do ASTRAL[n] = true end
local ASTRAL_FLOW, APOGEE, CONDUIT = 55, 583, 504
local RAGE, WARD, RELEASE, ASSAULT = 173, 174, 172, 170 -- their recasts
local SOON = 10       -- wait for the pact timer when it is this close
local GIVE_UP = 40    -- seconds for all of it
local TRIES = 3

local function plain(text) return (text:lower():gsub('[^%w]', '')) end
local spells, all, by_avatar, avatars = {}, {}, {}, {}
for _, sp in pairs(res.spells) do if type(sp) == 'table' and sp.type == 'SummonerPact' then spells[sp.en] = sp end end
for _, a in ipairs(AVATARS) do
    if not by_avatar[a[1]] then by_avatar[a[1]], avatars[#avatars + 1] = {}, a[1] end
    for id = a[2], a[3] do
        local ja = res.job_abilities[id]
        if ja and (ja.type == 'BloodPactRage' or ja.type == 'BloodPactWard') and ja.en ~= 'Cacodemonia' then
            local on = ja.targets -- Windower's resources give a set, the raw files a number
            local one = {id = id, name = ja.en, avatar = a[1], rage = ja.type == 'BloodPactRage', mp = ja.mp_cost or 0}
            if type(on) == 'table' then one.enemy, one.party = on.Enemy == true, on.Party == true
            else one.enemy, one.party = math.floor((tonumber(on) or 0) / 32) % 2 == 1, math.floor((tonumber(on) or 0) / 4) % 2 == 1 end
            all[#all + 1] = one
            table.insert(by_avatar[a[1]], one)
        end
    end
end

local both = {} -- avatars and pacts. An avatar has no id
for _, a in ipairs(avatars) do both[#both + 1] = {name = a, avatar = a} end
for _, x in ipairs(all) do both[#both + 1] = x end

-- The one called this, or that starts with it. Returns it, or nil and the names it could be.
local function find(list, text, name_of)
    local word, some = plain(text), {}
    if word == '' then return nil, some end
    for _, x in ipairs(list) do
        local n = plain(name_of(x))
        if n == word then return x end
        if n:sub(1, #word) == word then some[#some + 1] = x end
    end
    if #some == 1 then return some[1] end
    for i, x in ipairs(some) do some[i] = name_of(x) end
    return nil, some
end

local job -- what is going on: {avatar, pact, enemy = id, target, at, begun, tries = {}, wait_till}
function pact.busy() return job ~= nil end
function pact.stop() job = nil end

local function listed(avatar)
    local rage, ward = {}, {}
    for _, x in ipairs(by_avatar[avatar]) do table.insert(x.rage and rage or ward, x.name) end
    return ('%s. Rage: %s. Ward: %s'):format(avatar, table.concat(rage, ', '), table.concat(ward, ', '))
end

local function begin(avatar, one, now) -- one = the pact, or nil to only call the avatar
    local player = windower.ffxi.get_player()
    if not player then return 'Log in first' end
    if player.main_job ~= 'SMN' and player.sub_job ~= 'SMN' then return 'Blood pacts need Summoner as your main or support job' end
    if player.status ~= 0 and player.status ~= 1 then return "You can't call an avatar right now" end
    local known = windower.ffxi.get_spells() or {}
    if not spells[avatar] or not known[spells[avatar].id] then return "You don't have " .. avatar .. ' yet' end
    local new = {avatar = avatar, pact = one, at = now, tries = {}, wait_till = 0}
    if one then
        local buffs = {}
        for _, b in ipairs(player.buffs) do buffs[b] = true end
        if ASTRAL[one.name] and not buffs[ASTRAL_FLOW] then return one.name .. ' needs Astral Flow' end
        if (player.vitals.mp or 0) < one.mp then return ('%s needs %d MP'):format(one.name, one.mp) end
        local left = (windower.ffxi.get_ability_recasts() or {})[one.rage and RAGE or WARD] or 0
        if left > SOON and not buffs[APOGEE] and not buffs[CONDUIT] then return ('%s is ready in %d seconds'):format(one.rage and 'Blood Pact: Rage' or 'Blood Pact: Ward', math.ceil(left)) end
        local t = windower.ffxi.get_mob_by_target('t')
        new.target = '<me>'
        if one.enemy then
            if not t or t.spawn_type ~= 16 or not t.valid_target or t.hpp == 0 then return 'Target an enemy for ' .. one.name .. ' first' end
            new.enemy, new.target = t.id, tostring(t.id) -- by its number, so you can look at something else meanwhile
        elseif one.party and t and t.in_party then new.target = tostring(t.id) end
    end
    job = new
end

-- //ap pact ... Returns what to say, or nil.
function pact.command(args, settings, save, now)
    local first, text = (args[2] or ''):lower(), table.concat(args, ' ', 2)
    if first == '' then return 'Like //ap pact volt strike, or //ap pact ramuh to only call it. //ap pact list ramuh shows what it can do' end
    if first == 'stop' or first == 'off' then
        pact.stop()
        return 'Blood pact stopped'
    elseif first == 'assault' then
        local state = (args[3] or ''):lower()
        if state == 'on' or state == 'off' then settings.pact_assault = state == 'on' else settings.pact_assault = not settings.pact_assault end
        save()
        return settings.pact_assault and 'Your avatar also attacks the target' or 'Your avatar only does the pact'
    elseif first == 'list' then
        local a = args[3] and find(avatars, table.concat(args, ' ', 3), function(x) return x end)
        return a and listed(a) or 'Add an avatar, like //ap pact list ramuh: ' .. table.concat(avatars, ', ')
    end
    pact.assault = settings.pact_assault ~= false
    local one, some = find(both, text, function(x) return x.name end)
    if one then return begin(one.avatar, one.id and one, now) end
    if #some > 0 then return 'Which one: ' .. table.concat(some, ', ') .. '?' end
    return 'No blood pact called ' .. text .. '. //ap pact list shows the avatars'
end

-- The game's word that the pact went off: you used it, or the avatar started it.
function pact.seen(a, me)
    if job and job.ordered and job.pact and a.actor_id == me and a.category == 6 and a.param == job.pact.id then job.done = true end
end

local function input(what, name, target) windower.chat.input(('%s "%s" %s'):format(what, name, target)) end

-- One step of it. free = AutoPilot isn't in the middle of something else.
-- Returns what it is doing while Auto has to wait, whether you have to stand still for it, and something to tell you.
function pact.step(now, free)
    if not job then return end
    local j = job
    if not j.begun then
        if not free then
            if now - j.at > GIVE_UP then job = nil end
            return
        end
        j.begun = true
    end
    local text = j.pact and j.pact.name or 'Calling ' .. j.avatar
    local function over(problem) job = nil return nil, nil, problem end
    local player, recasts = windower.ffxi.get_player(), windower.ffxi.get_ability_recasts() or {}
    if j.done or not player then return over() end
    if player.status ~= 0 and player.status ~= 1 then return over(text .. ' stopped: you are busy or knocked out') end
    if now - j.at > GIVE_UP then return over(text .. ' took too long') end
    if j.enemy then
        local m = windower.ffxi.get_mob_by_id(j.enemy)
        if not m or not m.valid_target or m.hpp == 0 then return over(text .. ' stopped: your target is gone') end
    end
    local timer = j.pact and (j.pact.rage and RAGE or WARD)
    if j.ordered and j.recast == 0 and (recasts[timer] or 0) > 0 then return over() end -- its timer started, so it went off
    local pet = windower.ffxi.get_mob_by_target('pet')
    if pet and (pet.hpp or 0) == 0 then pet = nil end
    local out = pet and pet.name or ''
    if now < j.wait_till and out == j.out then return text, j.casting end -- an avatar that comes or goes ends the wait
    j.casting, j.out = nil, out

    local function again(what, wait) -- counts how often it tried this. false = enough
        j.tries[what] = (j.tries[what] or 0) + 1
        j.wait_till = now + wait
        return j.tries[what] <= TRIES
    end
    if pet and plain(pet.name) ~= plain(j.avatar) then
        if (recasts[RELEASE] or 0) > 0 then return text end
        if not again('release', 2) then return over("Couldn't release " .. pet.name) end
        input('/pet', 'Release', '<me>')
        return text
    elseif not pet then
        if j.ordered then return over(j.avatar .. ' is gone') end
        local sp = spells[j.avatar]
        if ((windower.ffxi.get_spell_recasts() or {})[sp.recast_id] or 0) > 0 then return text end
        if not again('call', sp.cast_time + 3) then return over("Couldn't call " .. j.avatar) end
        input('/ma', j.avatar, '<me>')
        j.casting = true
        return text, true
    end
    if not j.pact then return over() end
    if j.tries.call and not j.settled then -- it only just appeared
        j.settled, j.wait_till = true, now + 1
        return text
    end
    if j.enemy and pact.assault and not j.sent and pet.status ~= 1 and (recasts[ASSAULT] or 0) == 0 then
        j.sent, j.wait_till = true, now + 1.5
        input('/pet', 'Assault', j.target)
        return text
    end
    local buffs = {}
    for _, b in ipairs(player.buffs) do buffs[b] = true end
    if (recasts[timer] or 0) > 0 and not buffs[APOGEE] and not buffs[CONDUIT] then return text end
    if not again('pact', 2.5) then return over(text .. " didn't go off: too far away, not enough MP, or " .. j.avatar .. " can't do it yet") end
    j.ordered, j.recast = true, recasts[timer] or 0
    input('/pet', j.pact.name, j.target)
    return text
end

pact.all = all -- every pact, for lib/skillup.lua
return pact
