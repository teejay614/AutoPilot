_addon.name = 'AutoPilot'
_addon.author = 'teejay614'
_addon.version = '0.2'
_addon.commands = {'autopilot', 'ap'}

local socket = require('socket')
local config = require('config')
local texts = require('texts')
local res = require('resources')
local chain = require('lib/chain')
local brain = require('lib/brain')
local view = require('lib/view')
local profiles = require('lib/profile')
local json = require('lib/json')
local web = require('lib/web')

local settings = config.load({
    port = 2626,      -- status messages for the old desktop app
    web_port = 2630,  -- the browser page; each extra game window uses the next number
    overlay = 'full', -- full, small or off
    stop_silmaril = true, -- tell Silmaril to stop acting when AutoPilot starts
    box = {pos = {x = 20, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
})
local box = texts.new('', settings.box, settings)

------------------------------------------------------------------ state

local on = false
local profile, profile_name
local saved = {abilities = {}, skills = {}, custom = {}}
local chains = {}                 -- by enemy id
local busy_until, busy_text = 0, nil
local backoff, fails, attempt = {}, {}, nil
local gear = {offense = '', weapon = '', offense_modes = '', weapon_modes = '', linked = false, before_low = nil}
local log, log_id = {}, 0
local rev = 0                      -- goes up whenever the profile changes
local refused, refusals = {}, {}  -- links the game didn't make, like Light>Light
local tp_seen = {tp = 0, at = 0}  -- when TP last changed, and the most it reaches on this target
local custom_pos = 1             -- next step of your own chain
local running = false
local data                         -- last snapshot for the overlay and app
local last_tick, last_draw, last_send = 0, 0, 0

local udp = socket.udp()
udp:settimeout(0)
udp:setpeername('127.0.0.1', settings.port)

local function say(text) windower.add_to_chat(207, '[AutoPilot] ' .. text) end

local function note(text)
    log_id = log_id + 1
    log[#log + 1] = {id = log_id, time = os.date('%H:%M:%S'), text = text}
    if #log > 12 then table.remove(log, 1) end
end

local function set(list)
    local t = {}
    for _, v in ipairs(list) do t[v] = true end
    return t
end

local BLOCKED = {[0] = 'knocked out', [2] = 'asleep', [7] = 'petrified', [10] = 'stunned', [14] = 'charmed',
    [16] = 'amnesia', [17] = 'charmed', [19] = 'asleep', [28] = 'terrorized', [261] = 'impaired'}

local TOWNS = set({"Ru'Lude Gardens", "Upper Jeuno", "Lower Jeuno", "Port Jeuno", "Port Windurst", "Windurst Waters",
    "Windurst Woods", "Windurst Walls", "Heavens Tower", "Port San d'Oria", "Northern San d'Oria", "Southern San d'Oria",
    "Chateau d'Oraguille", "Port Bastok", "Bastok Markets", "Bastok Mines", "Metalworks", "Aht Urhgan Whitegate",
    "The Colosseum", "Tavnazian Safehold", "Nashmau", "Selbina", "Mhaura", "Rabao", "Norg", "Kazham", "Eastern Adoulin",
    "Western Adoulin", "Celennia Memorial Library", "Mog Garden", "Leafallia"})

-- Aeonic weapons add a property to one weaponskill while their aftermath is up.
local AEONIC = {
    ['Chango'] = {"Upheaval", 'Light'}, ['Godhands'] = {"Shijin Spiral", 'Light'}, ['Lionheart'] = {"Resolution", 'Light'},
    ['Tri-edge'] = {"Ruinator", 'Darkness'}, ['Anguta'] = {"Entropy", 'Darkness'}, ['Trishula'] = {"Stardiver", 'Darkness'},
    ['Heishi Shorinken'] = {"Blade: Shun", 'Light'}, ['Dojikiri Yasutsuna'] = {"Tachi: Shoha", 'Light'},
    ['Tishtrya'] = {"Realmrazer", 'Light'}, ['Khatvanga'] = {"Shattersoul", 'Darkness'}, ['Aeneas'] = {"Exenterator", 'Light'},
    ['Sequence'] = {"Requiescat", 'Darkness'},
}

local SC = {'Light', 'Darkness', 'Gravitation', 'Fragmentation', 'Distortion', 'Fusion', 'Compression', 'Liquefaction',
    'Induration', 'Reverberation', 'Transfixion', 'Scission', 'Detonation', 'Impaction'}
local SC_MESSAGE = {[767] = 'Radiance', [768] = 'Umbra', [769] = 'Radiance', [770] = 'Umbra'}
for i, name in ipairs(SC) do SC_MESSAGE[287 + i] = name; SC_MESSAGE[384 + i] = name end
local WS_LANDED = set({185, 187, 802})

local ja_by_name = {}
local known = {abilities = {}, weaponskills = {}, skills = {}} -- what a profile file may mention
for _, ja in pairs(res.job_abilities) do
    if type(ja) == 'table' and ja.en and not ja_by_name[ja.en] then
        ja_by_name[ja.en] = ja
        known.abilities[ja.en] = true
    end
end
for _, w in pairs(res.weapon_skills) do
    if type(w) == 'table' and w.en then known.weaponskills[w.en] = true end
end
for _, k in pairs(res.skills) do
    if type(k) == 'table' and k.en then known.skills[k.en] = true end
end

------------------------------------------------------------------ profiles and remembered choices

local function state_file()
    local p = windower.ffxi.get_player()
    return windower.addon_path .. 'data/' .. p.name .. '_' .. p.main_job .. '_' .. (p.sub_job or 'NONE') .. '.lua'
end

local function save()
    if not profile then return end
    rev = rev + 1
    local f = io.open(state_file(), 'w')
    if not f then return say('Could not save your settings') end
    f:write('-- Saved by AutoPilot. Delete this file to go back to the profile.\nreturn {\n')
    for _, key in ipairs({'abilities', 'skills'}) do
        f:write('    ' .. key .. ' = {')
        for k, v in pairs(saved[key]) do f:write(('[%q] = %s, '):format(k, tostring(v))) end
        f:write('},\n')
    end
    f:write('    tp_by = {')
    for name, tp in pairs(profile.ws.tp_by) do f:write(('[%q] = %d, '):format(name, tp)) end
    f:write('},\n    no_chain = {')
    for skill in pairs(profile.chain.off) do f:write(('[%q] = true, '):format(skill)) end
    f:write('},\n    spam = {')
    for skill, name in pairs(profile.chain.spam) do f:write(('[%q] = %q, '):format(skill, name)) end
    f:write('},\n    custom = {')
    for skill, names in pairs(saved.custom) do
        f:write(('[%q] = {'):format(skill))
        for _, n in ipairs(names) do f:write(('%q, '):format(n)) end
        f:write('}, ')
    end
    f:write('},\n')
    f:write(('    ws_on = %s, ws_tp = %d, mode = %q, start_tp = %d, chase = %s, low_hp = %s,\n'):format(
        tostring(profile.ws.on), profile.ws.tp, profile.chain.mode, profile.chain.start_tp, tostring(profile.chase), tostring(profile.low_hp.on)))
    f:write(('    zone_off = %s,\n'):format(tostring(profile.zone_off ~= false)))
    if saved.first then f:write(('    first = %q,\n'):format(saved.first)) end
    f:write('}\n')
    f:close()
end

local function load_profile(quiet)
    local p = windower.ffxi.get_player()
    if not p then return end
    saved = {abilities = {}, skills = {}, custom = {}}
    backoff, fails, attempt, refused, refusals, custom_pos = {}, {}, nil, {}, {}, 1
    profile = nil
    for _, name in ipairs({p.main_job .. '_' .. (p.sub_job or 'NONE'), p.main_job, 'default'}) do
        -- A profile saved by the web page (.json) wins over the built-in one (.lua).
        local path = windower.addon_path .. 'profiles/' .. name
        local f = io.open(path .. '.json', 'rb')
        if f then
            local raw, err = json.decode(f:read('*a'))
            f:close()
            local result
            if raw then result, err = profiles.clean(raw, known) end
            if result then
                profile, profile_name = result, name .. ' (your edits)'
                if #err > 0 then say('Skipped, not in this game: ' .. table.concat(err, ', ')) end
                break
            end
            say('Problem in profile ' .. name .. '.json: ' .. err)
        end
        if windower.file_exists(path .. '.lua') then
            local chunk, err = loadfile(path .. '.lua')
            local ok, result = false, err
            if chunk then ok, result = pcall(chunk) end
            if ok and type(result) == 'table' then
                profile, profile_name = result, name
                break
            end
            say('Problem in profile ' .. name .. ': ' .. tostring(result))
        end
    end
    if not profile then return end
    profile.chain.mode = tostring(profile.chain.mode)
    profile.chain.custom = profile.chain.custom or {}
    profile.ws.tp_by = profile.ws.tp_by or {}
    profile.chain.off, profile.chain.spam = profile.chain.off or {}, profile.chain.spam or {}
    local f = windower.file_exists(state_file()) and loadfile(state_file())
    local ok, s = false, nil
    if f then ok, s = pcall(f) end
    if ok and type(s) == 'table' then
        saved.abilities, saved.skills, saved.first, saved.custom = s.abilities or {}, s.skills or {}, s.first, s.custom or {}
        for skill, names in pairs(saved.custom) do profile.chain.custom[skill] = names end
        if s.ws_on ~= nil then profile.ws.on = s.ws_on end
        if s.chase ~= nil then profile.chase = s.chase end
        if s.zone_off ~= nil then profile.zone_off = s.zone_off end
        if s.low_hp ~= nil then profile.low_hp.on = s.low_hp end
        profile.ws.tp = s.ws_tp or profile.ws.tp
        profile.ws.tp_by = s.tp_by or profile.ws.tp_by
        profile.chain.mode = s.mode or profile.chain.mode
        profile.chain.off = s.no_chain or profile.chain.off
        profile.chain.spam = s.spam or profile.chain.spam
        profile.chain.start_tp = s.start_tp or profile.chain.start_tp
        for _, a in ipairs(profile.abilities) do
            if saved.abilities[a.name] ~= nil then a.on = saved.abilities[a.name] end
        end
    end
    rev = rev + 1
    if not quiet then note('Loaded profile ' .. profile_name) end
end

local function skill_of(ws_name)
    for _, w in pairs(res.weapon_skills) do
        if type(w) == 'table' and w.en == ws_name then return res.skills[w.skill] and res.skills[w.skill].en end
    end
end

-- The profile with your remembered choices folded in, as a file anyone can load.
local function export_text()
    local p = windower.ffxi.get_player()
    local copy = json.decode(profiles.encode(profile, p.main_job, p.sub_job or 'NONE')) -- a copy we can change
    local avoid = {}
    for _, n in ipairs(profile.ws.avoid) do
        if saved.skills[n] ~= true then avoid[#avoid + 1] = n end
    end
    local listed = set(avoid)
    for n, allowed in pairs(saved.skills) do
        if not allowed and not listed[n] then avoid[#avoid + 1] = n end
    end
    copy.ws.avoid = json.list(avoid)
    local skill = saved.first and skill_of(saved.first)
    if skill then
        local order = {saved.first}
        for _, n in ipairs(copy.ws.prefer[skill] or {}) do
            if n ~= saved.first then order[#order + 1] = n end
        end
        copy.ws.prefer[skill] = order
    end
    return profiles.encode(copy, p.main_job, p.sub_job or 'NONE')
end

-- Save an edited profile for the current job and use it. Returns true, or false and a message.
local function import_text(text)
    local raw, err = json.decode(text)
    if raw == nil then return false, err end
    local clean, dropped = profiles.clean(raw, known)
    if not clean then return false, dropped end
    local p = windower.ffxi.get_player()
    local sub = p.sub_job or 'NONE'
    if clean.job ~= p.main_job or clean.sub ~= sub then
        return false, ('This profile is for %s/%s, but you are %s/%s'):format(clean.job or '?', clean.sub or '?', p.main_job, sub)
    end
    local f = io.open(windower.addon_path .. 'profiles/' .. p.main_job .. '_' .. sub .. '.json', 'wb')
    if not f then return false, 'Could not write the profile file' end
    f:write(profiles.encode(clean, p.main_job, sub))
    f:close()
    os.remove(state_file()) -- the new profile already holds every choice
    -- The page saves as you edit, so keep what was learned about the game, and your place in a chain you didn't change.
    local learned, counts, pos, order = refused, refusals, custom_pos, json.encode({profile.chain.mode, profile.chain.custom})
    load_profile(true)
    refused, refusals = learned, counts
    if profile and json.encode({profile.chain.mode, profile.chain.custom}) == order then custom_pos = pos end
    return profile ~= nil, #dropped > 0 and ('Saved. Skipped, not in this game: ' .. table.concat(dropped, ', ')) or 'Saved'
end

------------------------------------------------------------------ reading the game

local function main_weapon()
    local e = windower.ffxi.get_items('equipment')
    if not e or not e.main or e.main == 0 then return 'Unarmed', 'Hand-to-Hand' end
    local slot = windower.ffxi.get_items(e.main_bag, e.main)
    local item = slot and res.items[slot.id]
    if not item then return '?', '' end
    return item.en, item.skill and res.skills[item.skill] and res.skills[item.skill].en or ''
end

-- The chain step your aeonic aftermath counts from, or nil without one.
local function aeonic_from(player, weapon)
    if not AEONIC[weapon] then return end
    for _, b in ipairs(player.buffs) do
        if b >= 270 and b <= 272 then return 273 - b end
    end
end

local function properties(r)
    local t = {}
    for _, k in ipairs({'skillchain_a', 'skillchain_b', 'skillchain_c'}) do
        if r[k] and r[k] ~= '' then t[#t + 1] = r[k] end
    end
    return t
end

-- Weaponskills you can use now, favourites first. Also returns everything for the app's list.
local function weaponskills(ids, weapon, skill)
    local favourites = {}
    if saved.first then favourites[1] = saved.first end
    for _, n in ipairs(profile.ws.prefer_by_mode[gear.weapon] or profile.ws.prefer[skill] or {}) do favourites[#favourites + 1] = n end
    local rank, avoid = {}, set(profile.ws.avoid)
    for i, n in ipairs(favourites) do rank[n] = rank[n] or i end
    local list, all = {}, {}
    for _, id in ipairs(ids) do
        local r = res.weapon_skills[id]
        if r then
            local enabled = saved.skills[r.en]
            if enabled == nil then enabled = rank[r.en] ~= nil or not avoid[r.en] end
            local ws = {name = r.en, props = properties(r), rank = rank[r.en] or 99, on = enabled,
                bonus = rank[r.en] and math.max(1, 10 - 2 * rank[r.en]) or -12}
            local a = AEONIC[weapon]
            if a and a[1] == r.en then ws.aeonic = a[2] end
            all[#all + 1] = ws
            if enabled then list[#list + 1] = ws end
        end
    end
    local function order(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.name < b.name
    end
    table.sort(list, order)
    table.sort(all, order)
    return list, all
end

local function snapshot(now)
    local player = windower.ffxi.get_player()
    local info = windower.ffxi.get_info()
    local me = player and windower.ffxi.get_mob_by_target('me')
    local abilities = windower.ffxi.get_abilities()
    local recasts = windower.ffxi.get_ability_recasts()
    if not player or not me or not info.logged_in or not abilities or not recasts then return end
    local s = {now = now, on = on, tp = player.vitals.tp, hpp = player.vitals.hpp, have = {}, recast = {}, buffs = {}, backoff = backoff}
    s.player, s.me = player, me
    s.engaged = player.status == 1
    for _, b in ipairs(player.buffs) do
        s.buffs[b] = true
        if BLOCKED[b] then s.blocked = BLOCKED[b] end
    end
    local zone = res.zones[info.zone]
    if player.status == 2 or player.status == 3 then s.blocked = 'knocked out'
    elseif player.status ~= 0 and player.status ~= 1 then s.blocked = 'busy or resting'
    elseif info.mog_house or (zone and TOWNS[zone.en]) then s.blocked = 'in town' end
    if now < busy_until then s.busy = busy_text or 'Busy' end

    for _, id in ipairs(abilities.job_abilities) do
        local ja = res.job_abilities[id]
        if ja then s.have[ja.en] = true end
    end
    for _, a in ipairs(profile.abilities) do
        local ja = ja_by_name[a.name]
        s.recast[a.name] = ja and recasts[ja.recast_id] or 0
    end
    s.weapon, s.weapon_skill = main_weapon()
    s.aeonic_from = aeonic_from(player, s.weapon)
    s.ws, s.all_ws = weaponskills(abilities.weapon_skills, s.weapon, s.weapon_skill)
    s.broken, s.custom_pos, s.custom_note = refused, custom_pos, ''
    if profile.chain.mode == 'custom' and not profile.chain.off[s.weapon_skill] then
        local usable, steps = {}, {}
        for _, w in ipairs(s.all_ws) do usable[w.name] = w end
        for _, n in ipairs(profile.chain.custom[s.weapon_skill] or {}) do
            if usable[n] then steps[#steps + 1] = usable[n] else s.custom_note = "can't use " .. n .. ', using auto' end
        end
        if s.custom_note == '' then
            if #steps > 0 then s.custom = steps else s.custom_note = 'none saved for ' .. s.weapon_skill .. ', using auto' end
        end
    end

    local t = windower.ffxi.get_mob_by_target('t')
    if t and t.spawn_type == 16 and t.valid_target and t.hpp > 0 then
        s.target = t
        s.distance = math.sqrt(t.distance)
        s.reach = 3 + (t.model_size or 0) + (me.model_size or 0)
        s.in_range = s.distance <= s.reach
        s.chain = chains[t.id]
    else
        s.engaged = false
    end
    return s
end

------------------------------------------------------------------ acting

local function act(action, s)
    if action.kind == 'ws' then
        windower.chat.input('/ws "' .. action.name .. '" <t>')
        busy_until, busy_text = s.now + 3, 'Using ' .. action.name
        local n, mine = s.ctx.path[1], s.ctx.custom
        if mine then custom_pos = mine.pos end
        local step = mine and mine.pos or s.ctx.live and s.ctx.live.step + 1 or 1
        note(action.name .. ((n.result or mine) and ('  (step ' .. step .. (n.result and ', ' .. n.result or '') .. ')') or ''))
    else
        windower.chat.input('/ja "' .. action.name .. '" ' .. (action.enemy and '<t>' or '<me>'))
        busy_until, busy_text = s.now + 1.2, 'Using ' .. action.name
        attempt = {name = action.name, at = s.now}
        note(action.name)
    end
end

-- If an ability never went on recast, the game refused it. Wait longer each time before retrying.
local function check_attempt(s)
    if not attempt or s.now - attempt.at < 1 then return end
    local n = attempt.name
    if (s.recast[n] or 0) > 0 then
        fails[n] = nil
    else
        fails[n] = (fails[n] or 0) + 1
        backoff[n] = s.now + math.min(60, 5 * fails[n])
    end
    attempt = nil
end

-- Notice when TP has stopped rising in a fight, so a chain isn't held back for TP that will never come.
local STALL_TIME = 10
local function watch_tp(s)
    local id = s.target and s.target.id
    if tp_seen.target ~= id then tp_seen = {tp = s.tp, at = s.now, target = id} end
    if s.tp ~= tp_seen.tp or not s.on or not s.engaged or not s.in_range or s.blocked or s.busy then
        tp_seen.tp, tp_seen.at = s.tp, s.now
    end
    if tp_seen.ceiling and s.tp > tp_seen.ceiling then tp_seen.ceiling = nil end
    if not tp_seen.ceiling and s.tp >= 1000 and s.tp < 3000 and s.now - tp_seen.at > STALL_TIME then
        tp_seen.ceiling = s.tp
        if s.tp < (tp_seen.need or 0) then note('TP stays at ' .. s.tp .. ' here, so it won\'t wait for more') end
    end
    s.tp_ceiling = tp_seen.ceiling
end

local function stop_running()
    if running then
        windower.ffxi.run(false)
        running = false
    end
end

local function chase(s)
    if on and profile.chase and s.engaged and not s.blocked and s.distance > s.reach - 0.5 and s.distance < 20 then
        windower.ffxi.run(-math.atan2(s.target.y - s.me.y, s.target.x - s.me.x))
        running = true
    else
        stop_running()
    end
end

local function low_hp_gear(s)
    local r = profile.low_hp
    if not on or not r.on or not gear.linked then return end
    if not gear.before_low and s.hpp > 0 and s.hpp < r.hpp and gear.offense ~= r.mode then
        gear.before_low = gear.offense
        windower.send_command('gs c offensemode ' .. r.mode)
        note('HP low, gear to ' .. r.mode)
    elseif gear.before_low and s.hpp >= r.restore then
        windower.send_command('gs c offensemode ' .. gear.before_low)
        note('HP recovered, gear to ' .. gear.before_low)
        gear.before_low = nil
    end
end

local function set_on(value, why)
    if value == on then return end
    on = value
    local text = (on and 'Auto ON' or 'Auto OFF') .. (why and (' (' .. why .. ')') or '')
    note(text)
    say(text)
    if on then
        windower.send_command('gs c autobuff OFF') -- GearSwap's own auto buff would compete with this
        if settings.stop_silmaril then windower.send_command('sm stop') end
    else
        stop_running()
    end
end

------------------------------------------------------------------ skillchain tracking

windower.register_event('action', function(a)
    local player = windower.ffxi.get_player()
    if not player or not a.targets or not a.targets[1] then return end
    if a.actor_id == player.id then
        if a.category == 3 then
            busy_until, busy_text = os.clock() + 1.8, 'Recovering from weaponskill'
        elseif a.category == 6 or a.category == 14 or a.category == 15 then
            busy_until = os.clock() + 0.9
        end
    end
    if a.category ~= 3 and a.category ~= 4 and a.category ~= 11 and a.category ~= 13 then return end

    local target = a.targets[1]
    local hit = target.actions and target.actions[1]
    local mob = windower.ffxi.get_mob_by_id(target.id)
    if not hit or not mob or mob.spawn_type ~= 16 then return end

    local skill
    if WS_LANDED[hit.message] and (a.category == 3 or a.category == 11) then
        if a.param <= 256 then skill = res.weapon_skills[a.param] else skill = res.monster_abilities[a.param] end
    end
    local made = hit.has_add_effect and SC_MESSAGE[hit.add_effect_message]
    local props = skill and properties(skill) or {}
    local actor = windower.ffxi.get_mob_by_id(a.actor_id)
    local entry = {name = skill and skill.en or 'Magic or ability', who = actor and actor.name or '?', result = made or nil}
    local old, now = chains[target.id], os.clock()
    if old and now > old.close_at + 2 then old = nil end

    local mine = a.actor_id == player.id and a.category == 3 and skill
    if mine and profile then
        -- Move along your own chain when the weaponskill it was waiting for lands.
        local weapon, weapon_skill = main_weapon()
        local a = AEONIC[weapon]
        local used = {props = props, aeonic = a and a[1] == skill.en and a[2] or nil}
        local order = profile.chain.custom[weapon_skill] or {}
        if order[custom_pos] == skill.en then custom_pos = custom_pos % #order + 1
        else custom_pos = order[1] == skill.en and #order > 1 and 2 or 1 end
        -- Learn which links this game doesn't make, instead of trying them forever.
        if old and not old.closed and now > old.open_at + 0.3 and now < old.close_at - 0.5 then
            local expected, level, pair = chain.link_ws(old.props, used, old.step,
                {broken = refused, aeonic_from = aeonic_from(player, weapon)})
            if expected and made then
                refusals[pair] = nil
            elseif expected and not made then
                refusals[pair] = (refusals[pair] or 0) + 1
                note(('No %s from %s (%s, game message %s)'):format(chain.title(expected, level), skill.en, pair, tostring(hit.has_add_effect and hit.add_effect_message or 'none')))
                if refusals[pair] >= 2 then
                    refused[pair] = true
                    note(pair .. ' never links here, so it will pick something else')
                end
            end
        end
    end

    local c
    if made then
        local step = (old and old.step or 1) + 1
        local predicted, level
        if old then predicted, level = chain.link(old.props, props) end
        local double = predicted == made and level == 4 -- nothing can follow a level 4
        c = {props = {made}, step = step, closed = double or hit.add_effect_message >= 767 or step >= chain.MAX_STEPS,
            history = old and old.history or {{name = '?', who = '?'}}}
        note(('Skillchain: %s, step %d by %s'):format(chain.title(made, double and 4), step, entry.who))
    elseif #props > 0 then
        local weapon = main_weapon()
        local a = AEONIC[weapon]
        if mine and a and a[1] == skill.en and aeonic_from(player, weapon) == 1 then props[#props + 1] = a[2] end
        c = {props = props, step = 1, history = {}}
    else
        return
    end
    c.history[#c.history + 1] = entry
    c.open_at = now + chain.OPEN_DELAY
    c.close_at = c.open_at + chain.window(c.step)
    chains[target.id] = c
end)

------------------------------------------------------------------ overlay and desktop app

local function describe(s, text, ctx)
    local d = {on = on, name = s.player.name, job = s.player.main_job .. '/' .. (s.player.sub_job or '-'), tp = s.tp, hpp = s.hpp,
        engaged = s.engaged, target = s.target and s.target.name or '', target_hpp = s.target and s.target.hpp or 0, note = text, ctx = ctx,
        rev = rev, weapon = s.weapon, gear = gear.offense, gear_weapon = gear.weapon, gear_linked = gear.linked,
        offense_modes = gear.offense_modes, weapon_modes = gear.weapon_modes,
        ws_on = profile.ws.on, ws_tp = profile.ws.tp, mode = ctx.mode or profile.chain.mode, start_tp = profile.chain.start_tp,
        custom_note = s.custom_note, weapon_skill = s.weapon_skill,
        chase = profile.chase, low_hp = profile.low_hp.on, low_hp_at = profile.low_hp.hpp, log = log, abilities = {}, weaponskills = {}, window = ''}
    if ctx.live then
        local wait = ctx.live.open_at - s.now
        d.window = wait > 0 and ('opens in %.1fs'):format(wait) or ('closes in %.1fs'):format(math.max(0, ctx.live.close_at - s.now))
    end
    for _, a in ipairs(profile.abilities) do
        local _, state = brain.ability_state(a, s, profile, ctx)
        d.abilities[#d.abilities + 1] = {name = a.name, on = a.on, state = state, known = s.have[a.name]}
    end
    for _, w in ipairs(s.all_ws) do
        d.weaponskills[#d.weaponskills + 1] = {name = w.name, on = w.on, props = table.concat(w.props, ', ')}
    end
    return d
end

local function draw()
    if settings.overlay == 'off' or not data then
        box:hide()
        return
    end
    box:text(view.overlay(data, settings.overlay == 'full'))
    box:show()
end

local handle -- commands, defined below

local function receive()
    for _ = 1, 10 do
        local msg = udp:receive()
        if not msg then return end
        local line = msg:match('^cmd\t([^\r\n]+)')
        if line then
            local args = {}
            for w in line:gmatch('%S+') do args[#args + 1] = w end
            handle(args)
        end
    end
end

windower.register_event('prerender', function()
    local now = os.clock()
    web.update(now)
    if now - last_tick < 0.1 then return end
    last_tick = now
    receive()
    if not profile then load_profile() end
    local s = profile and snapshot(now)
    if not s then
        data = nil
        stop_running()
        box:hide()
        return
    end
    check_attempt(s)
    watch_tp(s)
    local action, text, ctx = brain.decide(s, profile)
    s.ctx, tp_seen.need = ctx, ctx.need
    if action then act(action, s) end
    chase(s)
    low_hp_gear(s)
    data = describe(s, text, ctx)
    if now - last_draw > 0.2 then
        last_draw = now
        draw()
    end
    if now - last_send > 0.25 then
        last_send = now
        udp:send(view.message(data))
    end
end)

------------------------------------------------------------------ commands

local function pick(list, text, name_of)
    text = text:lower()
    local partial
    for _, v in ipairs(list) do
        local n = name_of(v):lower()
        if n == text then return v end
        if not partial and n:sub(1, #text) == text then partial = v end
    end
    return partial
end

local function on_off(word, current)
    if word == 'on' then return true elseif word == 'off' then return false end
    return not current
end

-- Splits "name words on|off" into name and state word.
local function name_and_state(args, from)
    local last = args[#args]:lower()
    local state = (last == 'on' or last == 'off') and last or nil
    return table.concat(args, ' ', from, state and #args - 1 or #args), state
end

local function tp_value(text) return math.max(1000, math.min(3000, math.floor(tonumber(text)))) end

local HELP = {
    'on / off / toggle           start or stop auto mode',
    'ja <name> [on|off]          turn an ability on or off',
    'ws [on|off]                 weaponskills on or off',
    'ws first <name|none>        always prefer this weaponskill',
    'ws use <name> [on|off]      allow or block one weaponskill',
    'ws tp <1000-3000>           weaponskills at this TP',
    'ws tp <1000-3000> <name>    a TP for one weaponskill (0 = back to the general one)',
    'sc off|auto|custom|2-6      skillchain mode',
    'spam <name>                 repeat one weaponskill with this weapon, no skillchains (again to undo)',
    'spam [on|off]               the same, with the last one you picked or your top favourite',
    'sc tp <1000-3000>           TP to open 3+ step chains at',
    'chain <ws> > <ws> > ...     your own chain for this weapon (chain clear removes it)',
    'ui                          open the editor in your browser',
    'export / import             write exports/JOB_SUB.json / load profiles/JOB_SUB.json',
    'gear <mode> / weapon <mode> change the GearSwap mode',
    'lowhp / chase [on|off]      safer gear when hurt / run to target',
    'zone [on|off]               turn Auto off when you zone',
    'overlay full|small|off      in-game display',
    'reload                      read the profile file again',
}

function handle(args)
    local cmd = args[1] and args[1]:lower() or 'help'
    local a2 = args[2] and args[2]:lower()
    if cmd == 'gs' then -- sent by GearSwap: gear mode,weapon mode
        local o, w = table.concat(args, ' ', 2):match('^([^,]*),([^,]*)')
        if o then gear.offense, gear.weapon, gear.linked = o, w, true end
        return
    elseif cmd == 'gsmodes' and a2 then
        gear[a2 == 'weapon' and 'weapon_modes' or 'offense_modes'] = table.concat(args, ' ', 3)
        return
    elseif cmd == 'help' then
        for _, l in ipairs(HELP) do windower.add_to_chat(207, '//ap ' .. l) end
        return
    end
    if not profile then load_profile() end
    if not profile then return say('Log in first') end

    if cmd == 'on' or cmd == 'off' or cmd == 'toggle' then
        set_on(on_off(cmd, on))
        return
    elseif cmd == 'ja' and a2 then
        local name, state = name_and_state(args, 2)
        local a = pick(profile.abilities, name, function(x) return x.name end)
        if not a then return say('No ability called ' .. name .. ' in this profile') end
        a.on = on_off(state, a.on)
        saved.abilities[a.name] = a.on
        say(a.name .. (a.on and ' ON' or ' OFF'))
    elseif cmd == 'ws' then
        if a2 == 'tp' and tonumber(args[3]) then
            if args[4] then
                local all = {}
                for _, id in ipairs(windower.ffxi.get_abilities().weapon_skills) do all[#all + 1] = res.weapon_skills[id] end
                local name = table.concat(args, ' ', 4)
                local w = pick(all, name, function(x) return x.en end)
                if not w then return say('You can\'t use ' .. name .. ' right now') end
                profile.ws.tp_by[w.en] = tonumber(args[3]) > 0 and tp_value(args[3]) or nil
                say(w.en .. ' at ' .. (profile.ws.tp_by[w.en] or profile.ws.tp .. ' (general)') .. ' TP')
            else
                profile.ws.tp = tp_value(args[3])
                say('Weaponskills at ' .. profile.ws.tp .. ' TP')
            end
        elseif (a2 == 'first' or a2 == 'use') and args[3] then
            local name, state = name_and_state(args, 3)
            if a2 == 'first' and name:lower() == 'none' then
                saved.first = nil
                say('Back to the profile order')
            else
                local all = {}
                for _, id in ipairs(windower.ffxi.get_abilities().weapon_skills) do all[#all + 1] = res.weapon_skills[id] end
                local w = pick(all, name, function(x) return x.en end)
                if not w then return say('You can\'t use ' .. name .. ' right now') end
                if a2 == 'first' then
                    saved.first = w.en
                    saved.skills[w.en] = true
                    say('Preferring ' .. w.en)
                else
                    local current = true
                    for _, d in ipairs(data and data.weaponskills or {}) do
                        if d.name == w.en then current = d.on end
                    end
                    saved.skills[w.en] = on_off(state, current)
                    say(w.en .. (saved.skills[w.en] and ' allowed' or ' blocked'))
                end
            end
        else
            profile.ws.on = on_off(a2, profile.ws.on)
            say('Weaponskills ' .. (profile.ws.on and 'ON' or 'OFF'))
        end
    elseif cmd == 'spam' then
        local _, skill = main_weapon()
        if not skill then return say('Equip a weapon first') end
        local off, spam = profile.chain.off, profile.chain.spam
        if a2 and a2 ~= 'on' and a2 ~= 'off' then
            local all = {}
            for _, id in ipairs(windower.ffxi.get_abilities().weapon_skills) do all[#all + 1] = res.weapon_skills[id] end
            local name = table.concat(args, ' ', 2)
            local w = pick(all, name, function(x) return x.en end)
            if not w then return say('You can\'t use ' .. name .. ' right now') end
            off[skill] = not (off[skill] and spam[skill] == w.en) or nil -- the same one again goes back to skillchains
            spam[skill] = w.en
        else
            off[skill] = on_off(a2, off[skill] == true) or nil
        end
        say(skill .. (off[skill] and (': using only ' .. (spam[skill] or 'your top favourite') .. ', no skillchains') or ': skillchains are back on'))
    elseif cmd == 'sc' and a2 then
        local n = tonumber(a2)
        if a2 == 'tp' and tonumber(args[3]) then
            profile.chain.start_tp = tp_value(args[3])
            say('Long chains open at ' .. profile.chain.start_tp .. ' TP')
        elseif a2 == 'off' or a2 == 'auto' or a2 == 'custom' or (n and n >= 2 and n <= chain.MAX_STEPS and n % 1 == 0) then
            profile.chain.mode = a2
            local _, skill = main_weapon()
            if a2 ~= 'off' and skill then profile.chain.off[skill] = nil end
            say('Skillchains: ' .. view.chain_label(a2))
        else
            return say('Use //ap sc off, auto, custom, or 2 to 6')
        end
    elseif cmd == 'chain' and a2 then
        local _, skill = main_weapon()
        local order = {}
        if a2 ~= 'clear' then
            local all = {}
            for _, id in ipairs(windower.ffxi.get_abilities().weapon_skills) do all[#all + 1] = res.weapon_skills[id] end
            for part in table.concat(args, ' ', 2):gmatch('[^>,]+') do
                local name = part:match('^%s*(.-)%s*$')
                local w = name ~= '' and pick(all, name, function(x) return x.en end)
                if not w then return say('You can\'t use "' .. name .. '" right now') end
                if #order < 12 then order[#order + 1] = w.en end
            end
        end
        profile.chain.custom[skill], saved.custom[skill], custom_pos = order, order, 1
        if #order > 0 then profile.chain.off[skill] = nil end
        profile.chain.mode = #order > 0 and 'custom' or 'auto'
        say(#order > 0 and ('Your ' .. skill .. ' chain: ' .. table.concat(order, ' > ')) or 'Your chain is cleared, back to auto')
    elseif cmd == 'ui' then
        if not web.port then return say('The editor page could not start. Try //lua reload AutoPilot') end
        local url = 'http://127.0.0.1:' .. web.port .. '/'
        say('Editor: ' .. url)
        if windower.open_url then windower.open_url(url) end
        return
    elseif cmd == 'export' then
        local p = windower.ffxi.get_player()
        local name = p.main_job .. '_' .. (p.sub_job or 'NONE') .. '.json'
        windower.create_dir(windower.addon_path .. 'exports')
        local f = io.open(windower.addon_path .. 'exports/' .. name, 'wb')
        if not f then return say('Could not write the file') end
        f:write(export_text())
        f:close()
        return say('Saved AutoPilot/exports/' .. name)
    elseif cmd == 'import' then
        local p = windower.ffxi.get_player()
        local name = p.main_job .. '_' .. (p.sub_job or 'NONE') .. '.json'
        local f = io.open(windower.addon_path .. 'profiles/' .. name, 'rb')
        if not f then return say('Put the file at AutoPilot/profiles/' .. name .. ' first') end
        local text = f:read('*a')
        f:close()
        local _, message = import_text(text)
        return say(message)
    elseif (cmd == 'gear' or cmd == 'weapon') and a2 then
        local mode = table.concat(args, ' ', 2):gsub('[;"]', '')
        windower.send_command('gs c ' .. (cmd == 'gear' and 'offensemode ' or 'weaponmode ') .. mode)
        return
    elseif cmd == 'chase' then
        profile.chase = on_off(a2, profile.chase)
        say('Chase ' .. (profile.chase and 'ON' or 'OFF'))
    elseif cmd == 'zone' then
        profile.zone_off = on_off(a2, profile.zone_off ~= false)
        say(profile.zone_off and 'Auto turns off when you zone' or 'Auto stays on when you zone')
    elseif cmd == 'lowhp' then
        profile.low_hp.on = on_off(a2, profile.low_hp.on)
        say('Safer gear when hurt ' .. (profile.low_hp.on and 'ON' or 'OFF'))
    elseif cmd == 'overlay' and (a2 == 'full' or a2 == 'small' or a2 == 'off') then
        settings.overlay = a2
        config.save(settings)
        draw()
        return
    elseif cmd == 'reload' then
        load_profile()
        return say(profile and ('Profile ' .. profile_name .. ' loaded') or 'No profile loaded')
    else
        return say('Unknown command. Type //ap help')
    end
    save()
end

windower.register_event('addon command', function(...) handle({...}) end)

------------------------------------------------------------------ the browser page

local function page_file(name, kind)
    return function()
        local f = io.open(windower.addon_path .. 'docs/' .. name, 'rb')
        if not f then return 404, 'txt', 'Missing file docs/' .. name end
        local text = f:read('*a')
        f:close()
        return 200, kind, text
    end
end

local web_routes = {
    ['GET /examples.js'] = page_file('examples.js', 'js'),
    ['GET /'] = page_file('index.html', 'html'),
    ['GET /data.js'] = page_file('data.js', 'js'),
    ['GET /state'] = function() return 200, 'txt', data and view.message(data) or '' end,
    ['GET /profile'] = function()
        if not profile then return 404, 'txt', 'Log in first' end
        return 200, 'json', export_text()
    end,
    ['POST /profile'] = function(body)
        if not profile then return 400, 'txt', 'Log in first' end
        local ok, message = import_text(body)
        return ok and 200 or 400, 'txt', message
    end,
    ['POST /auto'] = function(body)
        if not profile then return 400, 'txt', 'Log in first' end
        set_on(body == 'on')
        return 200, 'txt', 'OK'
    end,
}

windower.register_event('load', function()
    web.start(socket, settings.web_port, web_routes)
    if windower.ffxi.get_player() then load_profile() end
    windower.send_command('wait 1;gs c autopilot') -- ask GearSwap for its current modes
end)

windower.register_event('job change', function()
    set_on(false)
    profile = nil
    gear.linked, gear.before_low = false, nil
end)

windower.register_event('zone change', function()
    chains = {}
    busy_until, busy_text = os.clock() + 5, 'Zoning'
    stop_running()
    if profile and profile.zone_off ~= false then set_on(false, 'you zoned') end
end)

windower.register_event('logout', function()
    set_on(false)
    profile, data, chains = nil, nil, {}
    box:hide()
end)

windower.register_event('unload', function()
    stop_running()
    web.stop()
    udp:close()
end)
