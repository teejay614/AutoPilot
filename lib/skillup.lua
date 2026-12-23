-- Summoning Magic skill-ups with one command: calls each avatar and spirit you know in turn, releases it at once, and rests when MP runs low.
-- Every call is a chance at a skill-up. No enemy is needed, but avatars can't be called in towns.
-- It runs when you ask for it, whether Auto is on or off. Auto waits while it runs.
local res = require('resources')
local skillup = {}

local RELEASE, WARD = 172, 174 -- their recasts
local RESTING = 33
local TRIES = 3         -- calls of one summon that never come out before it is left out
local LEFT_OUT = {Alexander = true, Odin = true, Atomos = true} -- these need Astral Flow or take all your MP

local summons = {} -- cheapest first
for _, sp in pairs(res.spells) do
    if type(sp) == 'table' and sp.type == 'SummonerPact' and sp.en and not LEFT_OUT[sp.en] then summons[#summons + 1] = sp end
end
table.sort(summons, function(a, b) if (a.mp_cost or 0) ~= (b.mp_cost or 0) then return (a.mp_cost or 0) < (b.mp_cost or 0) end return a.id < b.id end)

-- Wards that go on you, cheapest first. Pacts are a chance at a skill-up too
local ASTRAL = {["Altana's Favor"] = true, ['Searing Light'] = true, ['Howling Moon'] = true, ['Ruinous Omen'] = true, ['Clarsach Call'] = true}
local function plain(text) return (text:lower():gsub('[^%w]', '')) end
local wards = {} -- by avatar
for _, one in ipairs(require('lib/pact').all) do
    if not one.rage and not one.enemy and not ASTRAL[one.name] then
        local key = plain(one.avatar)
        wards[key] = wards[key] or {}
        table.insert(wards[key], one)
    end
end
for _, list in pairs(wards) do table.sort(list, function(a, b) if a.mp ~= b.mp then return a.mp < b.mp end return a.id < b.id end) end

local job -- {stop_at, wards, first, next = 1, casts, pacts, wait_till, failed = {name = tries}, waiting = name, warding = pact, no_ward = {name = misses}}
function skillup.busy() return job ~= nil end

local function skill(player) return player and player.skills and player.skills.summoning_magic end

local function report()
    if not job then return end
    local player = windower.ffxi.get_player()
    local now = skill(player)
    local done = ('%d calls'):format(job.casts) .. (job.pacts > 0 and (', %d wards'):format(job.pacts) or '')
    if now and job.first then return ('%s. Summoning Magic %d -> %d'):format(done, job.first, now) end
    return done
end

local function over(text)
    local summary = report()
    job = nil
    return nil, nil, text and (summary and text .. '. ' .. summary or text) or summary
end

-- //ap skillup ... Returns what to say, or nil.
function skillup.command(args, now, town)
    local first = (args[2] or ''):lower()
    if first == 'stop' or first == 'off' then
        if not job then return 'Not skilling up' end
        local _, _, text = over('Skill-ups stopped')
        return text
    end
    local stop_at, use_wards = nil, true
    for i = 2, #args do
        local word = args[i]:lower()
        if tonumber(word) then stop_at = tonumber(word)
        elseif word == 'nowards' or word == 'noward' then use_wards = false
        elseif word ~= 'on' and word ~= 'summon' and word ~= 'summoning' and word ~= 'wards' and word ~= 'ward' then
            return 'Like //ap skillup, or //ap skillup 400 to stop at 400. //ap skillup nowards leaves out Ward pacts. //ap skillup stop ends it'
        end
    end
    local player = windower.ffxi.get_player()
    if not player then return 'Log in first' end
    if player.main_job ~= 'SMN' and player.sub_job ~= 'SMN' then return 'Summoning Magic skill-ups need Summoner as your main or support job' end
    if town then return "Avatars can't be called in towns. Head out to a field first" end
    local known, any = windower.ffxi.get_spells() or {}, false
    for _, sp in ipairs(summons) do if known[sp.id] then any = true end end
    if not any then return "You don't know any avatars or spirits yet" end
    local at = skill(player)
    if stop_at and at and at >= stop_at then return ('Summoning Magic is %d already'):format(at) end
    job = {stop_at = stop_at, wards = use_wards, first = at, next = 1, casts = 0, pacts = 0, wait_till = 0, failed = {}, no_ward = {}}
    return ('Skilling up Summoning Magic%s%s. //ap skillup stop ends it'):format(stop_at and ' to ' .. stop_at or '', use_wards and ', with Ward pacts' or '')
end

-- The game's word that a summon or a ward went off.
function skillup.seen(a, me)
    if job and job.warding and a.actor_id == me and a.category == 6 and a.param == job.warding.id then
        job.pacts, job.warding = job.pacts + 1, nil
    end
    if job and job.waiting and a.actor_id == me and a.category == 4 then
        local sp = res.spells[a.param]
        if sp and sp.en == job.waiting then
            job.failed[job.waiting], job.waiting = nil, nil
            job.casts = job.casts + 1
            job.wait_till = math.min(job.wait_till, os.clock() + 1)
        end
    end
end

local function input(what, name, target) windower.chat.input(('%s "%s" %s'):format(what, name, target)) end

-- One step of it. free = AutoPilot isn't in the middle of something else.
-- Returns what it is doing while Auto has to wait, whether you have to stand still for it, and something to tell you.
function skillup.step(now, free)
    if not job then return end
    local j = job
    local player = windower.ffxi.get_player()
    if not player then return over() end
    local text = 'Summoning skill-ups'
    if player.status ~= 0 and player.status ~= 1 and player.status ~= RESTING then return over('Skill-ups stopped: you are busy or knocked out') end
    local at = skill(player)
    if j.stop_at and at and at >= j.stop_at then return over(('Summoning Magic reached %d'):format(at)) end
    if not j.begun then -- once Auto is done with what it was doing. After that Auto waits for this
        if not free then return text end
        j.begun = true
    end
    if now < j.wait_till then return text, j.casting end
    j.casting = nil
    local mp, max_mp = player.vitals.mp or 0, player.vitals.max_mp or 0

    if player.status == RESTING then -- up again once MP is full
        if mp >= max_mp then
            windower.chat.input('/heal off')
            j.wait_till = now + 2
        end
        return text
    end
    if j.waiting then -- the last call never came out
        j.failed[j.waiting] = (j.failed[j.waiting] or 0) + 1
        j.waiting = nil
    end
    local pet = windower.ffxi.get_mob_by_target('pet')
    local recasts = windower.ffxi.get_ability_recasts() or {}
    if j.warding then -- the last ward: its timer starts when it goes off
        if (recasts[WARD] or 0) > 0 then j.pacts = j.pacts + 1
        else j.no_ward[j.warding.name] = (j.no_ward[j.warding.name] or 0) + 1 end -- too soon, or too low a level for it
        j.warding = nil
    end
    if pet and (pet.hpp or 0) > 0 and j.wards and (recasts[WARD] or 0) == 0 then -- a ward on you first, if it has one
        for _, one in ipairs(wards[plain(pet.name)] or {}) do
            if (j.no_ward[one.name] or 0) < TRIES and one.mp <= mp then
                j.warding, j.wait_till = one, now + 3
                input('/pet', one.name, '<me>')
                return text
            end
        end
    end
    if pet and (pet.hpp or 0) > 0 then -- send it away. Keeping it out costs MP
        if (recasts[RELEASE] or 0) == 0 then
            input('/pet', 'Release', '<me>')
            j.wait_till = now + 1.5
        end
        return text
    end

    local known, recasts = windower.ffxi.get_spells() or {}, windower.ffxi.get_spell_recasts() or {}
    local cheapest, usable
    for i = 0, #summons - 1 do -- the next one in turn that can go now
        local k = (j.next - 1 + i) % #summons + 1
        local sp = summons[k]
        if known[sp.id] and (j.failed[sp.en] or 0) < TRIES then
            usable = true
            cheapest = math.min(cheapest or math.huge, sp.mp_cost or 0)
            if (sp.mp_cost or 0) <= mp and (recasts[sp.recast_id] or 0) == 0 then
                j.next = k % #summons + 1
                j.waiting, j.casting = sp.en, true
                j.wait_till = now + (sp.cast_time or 7) + 2
                input('/ma', sp.en, '<me>')
                return text, true
            end
        end
    end
    if not usable then return over("Skill-ups stopped: no summon would come out. Avatars can't be called in towns") end
    if mp < cheapest then -- rest until MP is full
        windower.chat.input('/heal on')
        j.wait_till = now + 2
    end
    return text -- or a timer has to run out first
end

return skillup
