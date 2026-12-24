-- AutoPilot. Copyright 2026 teejay614. Free software under the GNU General Public License, version 3 or later: see LICENSE.
-- The fishing is a changed version of fisher by Seth VanHeulen: see lib/fisher.lua.

_addon.name = 'AutoPilot'
_addon.author = 'teejay614'
_addon.version = '0.13'
_addon.commands = {'autopilot', 'ap'}

local config = require('config')
require('lib/logbook') -- first, so it sees everything the others say and send
local texts = require('texts')
local res = require('resources')
local packets = require('packets')
local chain = require('lib/chain')
local brain = require('lib/brain')
local support = require('lib/support')
local items = require('lib/items')
local magic = require('lib/magic')
local attack = require('lib/attack')
local spells = require('lib/spells')
local status = require('lib/status')
local view = require('lib/view')
local profiles = require('lib/profile')
local json = require('lib/json')
local web = require('lib/web')
local track = require('lib/track')
local react = require('lib/react')
local displays = require('lib/displays')
local gearswap = require('lib/gearswap')
local lists = require('lib/lists')
local replaced = require('lib/replaced')
local fishing = require('lib/fishing')
local auction = require('lib/auction')
local fisher = require('lib/fisher')
local follow = require('lib/follow')

local settings = config.load({
    web_port = 2630,  -- the browser page; each extra game window uses the next number
    overlay = 'full', -- full, small, timers or off
    one_list = false, -- the main box shows what is on since 0.9, so the box that only did that was switched off once
    gear_shown = false, -- the equipment display starts on since 0.9, so it was switched on once
    gearswap = true, -- run the GearSwap in gearswap/ instead of the separate addon
    callout = false, -- say in party chat when you get an ailment: see lib/callout.lua
    callout_list = require('lib/callout').DEFAULT,
    gearswap_first = false, -- it starts on since 0.10, so it was switched on once
    stop_silmaril = true, -- tell Silmaril to stop acting when AutoPilot starts
    replace_addons = true, -- turn off the addons AutoPilot does the work of: see lib/replaced.lua
    took_displays = false, -- the displays you had as addons were switched on here, once
    took_battlemod = false, -- and battlemod, which came later
    took_tools = false, -- and the tools, which came after that
    took_treasury = false, -- and Treasury, the last one
    box = {pos = {x = 20, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    -- The smaller boxes: debuffs on your target, what enemies are about to do, debuffs on your party, what is on in its order, your geomancy, and your timers.
    auto_key = '', ui_key = '', -- keys that start and stop Auto, and open the editor: see lib/keys.lua
    pact_assault = true, -- //ap pact also sends your avatar at the enemy: see lib/pact.lua
    follow_gap = 2, -- yalms from the player you follow to stop at
    debuff_log = true, -- write how long debuffs last to data/debuffs.tsv
    heal_log = true, -- write down your cures, -nas and raises, and party deaths, to data/heals.tsv: see lib/heallog.lua
    original = '', -- the displays and tools you use Windower's own version of, like battlemod,omen
    show = {foe = true, moves = true, party = true, plan = false, geo = true, countdown = true, -- these boxes, then the displays in lib/displays.lua
        gear = true, skillchains = false, scoreboard = false, distance = true, tparty = true, pettp = true, battlemod = false,
        omen = false, autojoin = false, autora = false, rolltracker = false, instals = false, sellnpc = false, dupefind = false, findall = true, pouches = false, spellcheck = false, treasury = false, whereisdi = true, shopprices = true, limbus = true},
    foe_box = {pos = {x = 320, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    moves_box = {pos = {x = 500, y = 160}, text = {font = 'Consolas', size = 14}, bg = {alpha = 170}, padding = 6, flags = {draggable = true, bold = true}},
    plan_box = {pos = {x = 320, y = 480}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    geo_box = {pos = {x = 320, y = 400}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    countdown_box = {pos = {x = 620, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    party_box = {pos = {x = 20, y = 480}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
})
-- Which boxes, displays and tools are on is the same for all your characters, so it has a file of its own.
-- So is the built-in GearSwap. Windower keeps settings.xml per character and puts that character's back at each login.
local switches = {new = not windower.file_exists(windower.addon_path .. 'data/switches.xml')} -- then it starts with what you have now
switches.file = config.load('data/switches.xml', {show = table.copy(settings.show), gearswap = settings.gearswap, gearswap_chosen = false, callout = settings.callout, callout_list = settings.callout_list, original = settings.original})
function switches.use()
    for key, on in pairs(switches.file.show) do settings.show[key] = on end
    settings.gearswap, settings.original = switches.file.gearswap, switches.file.original or ''
    settings.callout, settings.callout_list = switches.file.callout, switches.file.callout_list
end
switches.use()
windower.register_event('login', switches.use) -- after Windower put this character's settings back

-- An ailment that stops you goes in party chat, if you switched that on
windower.register_event('gain buff', function(id) require('lib/callout').gain(id, settings, res, os.clock()) end)

-- Saves settings.xml for this character, and the switches for all of them.
function switches.save()
    for key, on in pairs(settings.show) do switches.file.show[key] = on end
    switches.file.gearswap, switches.file.original = settings.gearswap, settings.original
    switches.file.callout, switches.file.callout_list = settings.callout, settings.callout_list
    config.save(switches.file, 'all')
    config.save(settings)
end

local box = texts.new('', settings.box, settings)
local boxes = {foe = texts.new('', settings.foe_box, settings), moves = texts.new('', settings.moves_box, settings), party = texts.new('', settings.party_box, settings), plan = texts.new('', settings.plan_box, settings), geo = texts.new('', settings.geo_box, settings), countdown = texts.new('', settings.countdown_box, settings)}
local placing = false -- showing examples in all of them, so you can drag them
local friends = {}    -- character ids of you, your party and your alliance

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
local last_tick, last_draw = 0, 0
local aimed = {at = 0}             -- the enemy you have targeted, and since when
local fighting, left               -- the enemy you are on, and one you chose to leave
local leaving                      -- an enemy it stopped fighting because it can't get there
local camp, camp_check             -- where you set up camp, and whether to see if it is still close
local homeward                     -- what lib/support.lua remembers while it walks back there
local unreachable = {}             -- places it couldn't get to, {x, y, from = where you were, till, times}
local drift = {}                   -- how far the enemy was a moment ago, to see it moving away
local ws_try, ws_gap               -- the last weaponskill, until we know it went off, and how close this enemy needs you
local trust_fails = 0              -- trusts refused in a row
local hold_until = 0               -- stand still for an item or a trust
local casting                      -- the spell being cast: {name, key, at, started = the game accepted it}
local refused_casts = 0            -- spells refused in a row
local powers = {}                  -- HP your own cures restore, learned as you cast them
local speed, immune = {}, {}       -- how fast you cast with each magic skill, and which enemies can't get which debuffs
local turned                       -- the enemy you were turned away from, until you face it again: {id, at, ours, lock}
local hunter = {}                  -- Treasure Hunter on each enemy, by its number
local rod                          -- the fishing going on, see lib/fisher.lua
local moving = {}                  -- what lib/support.lua remembers about where it is going
-- Pulling. moves[name] = {kind, yalms}. pulled = the enemy you pulled, until you fight it: {id, at}.
-- to = what lib/support.lua remembers while it gets in range to pull: {id, yalms}. One table, as Lua allows only so many names here.
local pulling = {moves = {}, RANGED = 'Ranged attack'}

local function say(text) windower.add_to_chat(207, '[AutoPilot] ' .. text) end

local function note(text)
    log_id = log_id + 1
    log[#log + 1] = {id = log_id, time = os.date('%H:%M:%S'), text = text}
    if #log > 12 then table.remove(log, 1) end
end

-- If you have your own GearSwap job files, the built-in GearSwap (which can't read them) stays off and your GearSwap addon keeps them.
-- Once for each character you log in with, and never after you chose with //ap gearswap on or off.
gearswap.own = {looked = {}} -- on the gearswap table: the main chunk has no room for more locals
setmetatable(gearswap.own, {__call = function(self, tell)
    local p = windower.ffxi.get_player()
    if not p or self.looked[p.name] then return end
    self.looked[p.name] = true
    local files = gearswap.own_files(p.name)
    if not files[1] then return end
    self.found = true
    if switches.file.gearswap_chosen or not settings.gearswap then return end
    settings.gearswap = false
    switches.save()
    gearswap.give_back(replaced.startup())
    tell('Found your own GearSwap files for ' .. p.name .. ': ' .. table.concat(files, ', ') .. '. Your GearSwap addon keeps changing your gear with them. //ap gearswap on to use the one built into AutoPilot instead')
end})

local function set(list)
    local t = {}
    for _, v in ipairs(list) do t[v] = true end
    return t
end

local BLOCKED = {[0] = 'knocked out', [2] = 'asleep', [7] = 'petrified', [10] = 'stunned', [14] = 'charmed',
    [16] = 'amnesia', [17] = 'charmed', [19] = 'asleep', [28] = 'terrorized', [261] = 'impaired'}
local ITEMS_STILL_WORK = {[16] = true, [261] = true} -- these only stop abilities
local MAGIC_STILL_WORKS = {[16] = true, [261] = true}
local MUDDLE = 473 -- stops items
local SILENCED = {[6] = true, [29] = true}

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
local known = {abilities = {}, weaponskills = {}, skills = {}, trusts = {}, items = {}, pulls = {}} -- what a profile file may mention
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

local trust_by_name = {}
for _, sp in pairs(res.spells) do
    if type(sp) == 'table' and sp.type == 'Trust' then
        trust_by_name[sp.en], known.trusts[sp.en] = sp, true
    end
end
local spell_by_name = {}
for _, sp in pairs(res.spells) do
    if type(sp) == 'table' and (sp.type == 'WhiteMagic' or sp.type == 'BlackMagic' or sp.type == 'BardSong' or sp.type == 'Ninjutsu' or sp.type == 'Geomancy' or sp.en == 'Cocoon' or sp.en == 'Metallic Body' or sp.en == 'Blank Gaze' or magic.heal.normal(sp.en)) and not spell_by_name[sp.en] then spell_by_name[sp.en] = sp end
end
local CASTS = {} -- every spell lib/magic.lua may ask for
do
    local function add(name) if spell_by_name[name] then CASTS[name] = spell_by_name[name] end end
    for name in pairs(spells.cures) do add(name) end
    for name in pairs(spells.curagas) do add(name) end
    for _, kind in ipairs({'cura', 'blue'}) do for _, name in ipairs(magic.heal.names(kind)) do add(name) end end
    for _, r in ipairs(spells.removals) do add(r.spell) end
    for _, name in ipairs(spells.raises) do add(name) end
    add(react.SPELL)
    for name in pairs(spells.songs) do add(name) end
    for name in pairs(spells.geo) do add('Indi-' .. name) add('Geo-' .. name) end
    for _, name in ipairs(spells.dispels) do add(name) end
    for name in pairs(spells.elements) do add(name) end -- debuffs and magic bursts
    for _, b in pairs(spells.buffs) do
        for _, name in ipairs(b.spells) do add(name) end
        for _, name in ipairs(b.area or {}) do add(name) end
    end
end
for name in pairs(items.medicines) do known.items[name] = true end
-- What can pull an enemy: a ranged attack, and every ability and spell that goes on an enemy. yalms: how far it reaches.
do
local REACH_OF = {[2] = 3.4, [3] = 4.5, [4] = 5.8, [5] = 6.9, [6] = 7.8, [7] = 8.4, [8] = 10.4, [9] = 12.4, [10] = 14.5, [11] = 16, [12] = 20}
pulling.moves[pulling.RANGED], known.pulls[pulling.RANGED] = {kind = 'ra', yalms = 24}, true
local function on_enemy(x) -- Windower's resources give the targets as a set, the raw files as a number
    if type(x) ~= 'table' or not x.en then return false end
    local t = x.targets
    if type(t) == 'table' then return t.Enemy == true or t.enemy == true end
    return math.floor((tonumber(t) or 0) / 32) % 2 == 1
end
for _, ja in pairs(res.job_abilities) do
    if on_enemy(ja) and not pulling.moves[ja.en] and ja.type ~= 'WeaponSkill' then
        pulling.moves[ja.en], known.pulls[ja.en] = {kind = 'ja', yalms = REACH_OF[ja.range] or 16, ja = ja}, true
    end
end
for _, sp in pairs(res.spells) do
    if on_enemy(sp) and not pulling.moves[sp.en] and sp.type ~= 'Trust' then
        pulling.moves[sp.en], known.pulls[sp.en] = {kind = 'spell', yalms = REACH_OF[sp.range] or 20, sp = sp}, true
    end
end
end
for _, name in ipairs(items.foods) do known.items[name] = true end
-- Party names are compared without spaces or capitals.
local function plain(name) return (name:lower():gsub('[^%w]', '')) end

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
    f:write(('    ws_on = %s, ws_tp = %d, mode = %q, start_tp = %d, low_hp = %s,\n'):format(
        tostring(profile.ws.on), profile.ws.tp, profile.chain.mode, profile.chain.start_tp, tostring(profile.low_hp.on)))
    f:write(('    extras = %q,\n'):format(json.encode({trusts = profile.trusts, medicine = profile.medicine, move = profile.move, magic = profile.magic, priority = profile.priority, react = profile.react})))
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
                -- A starter profile has the abilities of each support job apart. Add the ones for yours.
                for _, a in ipairs(type(result.support) == 'table' and result.support[p.sub_job] or {}) do
                    result.abilities[#result.abilities + 1] = a
                end
                break
            end
            say('Problem in profile ' .. name .. ': ' .. tostring(result))
        end
    end
    if not profile then return end
    if not profile.magic then -- saved before there was magic: start from the built-in choices, which are switched off
        for _, name in ipairs({p.main_job .. '_' .. (p.sub_job or 'NONE'), p.main_job}) do
            local path = windower.addon_path .. 'profiles/' .. name .. '.lua'
            local chunk = not profile.magic and windower.file_exists(path) and loadfile(path)
            local ok, built_in = false, nil
            if chunk then ok, built_in = pcall(chunk) end
            if ok and type(built_in) == 'table' then profile.magic = built_in.magic end
        end
    end
    profile.chain.mode = tostring(profile.chain.mode)
    profile.chain.custom = profile.chain.custom or {}
    profile.ws.tp_by = profile.ws.tp_by or {}
    profile.chain.off, profile.chain.spam = profile.chain.off or {}, profile.chain.spam or {}
    for k, v in pairs(profiles.extras(profile, known)) do profile[k] = v end
    local f = windower.file_exists(state_file()) and loadfile(state_file())
    local ok, s = false, nil
    if f then ok, s = pcall(f) end
    if ok and type(s) == 'table' then
        saved.abilities, saved.skills, saved.first, saved.custom = s.abilities or {}, s.skills or {}, s.first, s.custom or {}
        for skill, names in pairs(saved.custom) do profile.chain.custom[skill] = names end
        if s.ws_on ~= nil then profile.ws.on = s.ws_on end
        if s.chase ~= nil then profile.move.run = s.chase end -- from before version 0.3
        local extras = s.extras and json.decode(s.extras)
        if type(extras) == 'table' then
            extras.magic = extras.magic or profile.magic
            extras.react = extras.react or profile.react
            for k, v in pairs(profiles.extras(extras, known)) do profile[k] = v end
        end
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

------------------------------------------------------------------ fishing

-- Your fish and bait go with the character, not with a job, so they have a file of their own.
local catches = fishing.catalog(require('lib/fishdata'), res.items) -- everything that bites
local fish_picks, fish_owner, fish_day -- your choices, whose they are, and today's catch
local fish_rev = 0                     -- goes up whenever your choices change

local function read_file(path)
    local f = io.open(path, 'rb')
    if not f then return end
    local text = f:read('*a')
    f:close()
    return text
end

-- Returns your choices, or nil and why not.
local function fish_choices()
    local p = windower.ffxi.get_player()
    if not p then return nil, 'Log in first' end
    if fish_owner ~= p.name then
        local mine = read_file(windower.addon_path .. 'data/' .. p.name .. '_fishing.json')
        local theirs = not mine and read_file(windower.addon_path .. '../fisher/data/' .. p.name .. '.xml')
        if theirs then fish_picks, fish_day = fishing.from_fisher(theirs, catches)
        else
            local raw = mine and json.decode(mine)
            fish_picks, fish_day = fishing.clean(raw, catches), fishing.tally(raw)
        end
        fish_owner, fish_rev = p.name, fish_rev + 1
        fishing.log.owner = p.name
    end
    return fish_picks
end

local function save_fish()
    local f = io.open(windower.addon_path .. 'data/' .. fish_owner .. '_fishing.json', 'wb')
    if not f then return say('Could not save your fishing choices') end
    f:write(json.encode({fish = fish_picks.fish, bait = fish_picks.bait, limit = fish_picks.limit, day = fish_day.day, caught = fish_day.caught}))
    f:close()
end

local function pick_fish(raw)
    fish_picks, fish_rev = fishing.clean(raw, catches), fish_rev + 1
    save_fish()
    fisher.pick(rod, fishing.picks(fish_picks, catches)) -- also counts if it is fishing already
end

rod = fisher.new(function(what, why, colour)
    if what == 'chat' then
        windower.add_to_chat(colour or 207, '[AutoPilot] ' .. why)
        if why:match('^Started') and fish_day then say(fishing.fatigue_line(fish_day)) end
    elseif what == 'caught' then
        if not fish_choices() then return end
        fish_day = fishing.tally(fish_day)
        fish_day.caught = fish_day.caught + 1
        save_fish()
        say(fishing.fatigue_line(fish_day))
    elseif what == 'ended' then
        if fish_choices() then fishing.keep(why, catches, res) end -- one more line in the log
    else
        windower.send_command('gs enable range ammo')
        note('Fishing stopped: ' .. why)
        say('Fishing stopped: ' .. why)
        if #fishing.ups > 0 then say(fishing.skill_line(windower.ffxi.get_player()) .. ' this session. //ap fish skill lists them') end
    end
end)

rod.names = catches.by_id

-- Returns nil, or why it can't start.
local function start_fishing()
    local choices, problem = fish_choices()
    problem = problem or fisher.start(rod, fishing.picks(choices, catches), os.clock(), windower.ffxi.get_player().status)
    if problem then return problem end
    note('Fishing')
    windower.send_command('gs disable range ammo') -- first, or GearSwap takes your rod off again
    windower.send_command('gs c autobuff OFF')     -- fishing ends as soon as anything else acts for you
    replaced.unload('fisher') -- the separate addon, if you still have it loaded. Not 'fisher stop': AutoPilot answers that now
    if settings.stop_silmaril then windower.send_command('sm stop') end
end

-- Writes down what happens while you fish, to find out what goes wrong.
local function trace_fishing()
    if rod.trace then
        rod.trace:close()
        rod.trace = nil
        return say('Stopped writing down your fishing. It is in AutoPilot/data/fishing_trace.txt')
    end
    rod.trace = io.open(windower.addon_path .. 'data/fishing_trace.txt', 'ab')
    say(rod.trace and 'Writing down your fishing. Type this again to stop' or "Couldn't write to AutoPilot/data")
end

------------------------------------------------------------------ reading the game

-- Your main weapon, its skill, and the skill of your ranged weapon if it has weaponskills (Archery or Marksmanship).
local function main_weapon()
    local e = windower.ffxi.get_items('equipment')
    local function skill(bag, at)
        local slot = at and at ~= 0 and windower.ffxi.get_items(bag, at)
        local item = slot and res.items[slot.id]
        return item, item and item.skill and res.skills[item.skill] and res.skills[item.skill].en or ''
    end
    local _, ranged = skill(e and e.range_bag, e and e.range)
    if ranged ~= 'Archery' and ranged ~= 'Marksmanship' then ranged = nil end
    if not e or not e.main or e.main == 0 then return 'Unarmed', 'Hand-to-Hand', ranged end
    local item, main = skill(e.main_bag, e.main)
    if not item then return '?', '', ranged end
    return item.en, main, ranged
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
-- Your main weapon's list can hold ranged ones too. A list of their own, from before, comes after it.
local function weaponskills(ids, weapon, skill, ranged)
    local favourites = {}
    if saved.first then favourites[1] = saved.first end
    for _, n in ipairs(profile.ws.prefer_by_mode[gear.weapon] or profile.ws.prefer[skill] or {}) do favourites[#favourites + 1] = n end
    for _, n in ipairs(ranged and profile.ws.prefer[ranged] or {}) do favourites[#favourites + 1] = n end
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

local bag, bag_at = {}, 0 -- what medicine you carry, checked once a second
local function count_items(now)
    if now - bag_at < 1 and now >= bag_at then return bag end
    bag, bag_at = {}, now
    for _, n in ipairs({0, 3}) do -- inventory and temporary items
        local slots = windower.ffxi.get_items(n)
        for _, slot in ipairs(type(slots) == 'table' and slots or {}) do
            local item = type(slot) == 'table' and slot.id and slot.id > 0 and slot.status == 0 and res.items[slot.id]
            if item and known.items[item.en] then bag[item.en] = (bag[item.en] or 0) + slot.count end
        end
    end
    return bag
end

-- Can these jobs cast it, at this level? SCH needs Addendum: White or Tabula Rasa for some of them.
local function can_cast(sp, player, known_spells, buffs)
    if not known_spells[sp.id] then return false end
    local main, sub = sp.levels[player.main_job_id], sp.levels[player.sub_job_id]
    if main and main >= 100 then -- bought with job points
        local jp = player.job_points and player.job_points[res.jobs[player.main_job_id].ens:lower()]
        main = jp and (jp.jp_spent or 0) >= main and 0 or nil
    end
    if main and main > player.main_job_level then main = nil end
    if sub and sub > (player.sub_job_level or 0) then sub = nil end
    if sp.type == 'BlueMagic' then -- learned isn't enough, it has to be set
        local data = main and windower.ffxi.get_mjob_data() or sub and windower.ffxi.get_sjob_data() or {}
        for _, id in pairs(data.spells or {}) do if id == sp.id then return true end end
        return false
    end
    local addendum = math.floor((sp.requirements or 0) / 4) % 2 == 1 and not buffs[sp.type == 'BlackMagic' and 402 or 401] and not buffs[377]
    if addendum and main and player.main_job == 'SCH' then main = nil end
    if addendum and sub and player.sub_job == 'SCH' then sub = nil end
    return main ~= nil or sub ~= nil
end

-- The spells of CASTS you can cast. That rarely changes, so it is only worked out again when your jobs, levels or Addendum do,
-- and once a second for the rest: a spell you learn, job points, and the blue magic you set.
function magic.can_cast_now(player, known_spells, buffs, now)
    local key = table.concat({player.main_job_id, player.main_job_level, player.sub_job_id or 0, player.sub_job_level or 0,
        buffs[401] and 1 or 0, buffs[402] and 1 or 0, buffs[377] and 1 or 0}, ' ')
    local last = magic.castable_now
    if last and last.key == key and now >= last.at and now - last.at < 1 then return last.list end
    local list = {}
    for name, sp in pairs(CASTS) do if can_cast(sp, player, known_spells, buffs) then list[name] = sp end end
    magic.castable_now = {key = key, at = now, list = list}
    return list
end

-- Every spell you could cast right now, with what it costs and how long until it is ready.
local function read_spells(player, known_spells, recasts, buffs, now)
    local out = {}
    local light, dark = buffs[358] or buffs[401], buffs[359] or buffs[402] -- arts make their own magic cheaper, and the other kind dearer
    local white, black = light and 0.9 or dark and 1.2 or 1, dark and 0.9 or light and 1.2 or 1
    for name, sp in pairs(magic.can_cast_now(player, known_spells, buffs, now)) do
        out[name] = {cost = math.ceil(sp.mp_cost * (sp.type == 'WhiteMagic' and white or sp.type == 'BlackMagic' and black or 1)), recast = (recasts[sp.recast_id] or 0) / 60, time = sp.cast_time, skill = sp.skill}
    end
    return out
end

-- Scholar stratagems you have left. The timer counts until all of them are back.
local function read_charges(player, recasts)
    local level = player.main_job == 'SCH' and player.main_job_level or player.sub_job == 'SCH' and player.sub_job_level or 0
    if level < 10 then return 0 end
    local most = math.min(5, math.floor((level - 10) / 20) + 1)
    return most - math.ceil((recasts[231] or 0) / (240 / most) - 0.01)
end

-- The moves enemies are in the middle of, and how you could target each one.
local function read_acting(s, now)
    local out = {}
    if not profile.react.on then return out end
    local ours = {}
    for id in pairs(s.party.ids) do ours[id] = true end
    for _, m in pairs(windower.ffxi.get_party() or {}) do if type(m) == 'table' and m.mob then ours[m.mob.id] = true end end
    local t, bt = windower.ffxi.get_mob_by_target('t'), windower.ffxi.get_mob_by_target('bt')
    for _, x in ipairs(track.moves(now)) do
        local m = not x.state and windower.ffxi.get_mob_by_id(x.id)
        if m and m.valid_target and m.hpp > 0 then
            out[#out + 1] = {id = x.id, who = x.who, name = x.name, lands = x.lands, seen = x, ours = ours[m.claim_id] or false, far = math.sqrt(m.distance or 0), x = m.x, y = m.y,
                target = t and t.id == x.id and '<t>' or bt and bt.id == x.id and '<bt>' or nil}
        end
    end
    return out
end

-- The enemy to cast on: your target if your side is fighting it, or else the one your party is fighting.
local function read_foe(s, now)
    local want = profile.magic
    if not (want.buffs.on or want.debuffs.on or want.burst.on or want.geo.on or want.dispel.on) then return end
    local party, ours = windower.ffxi.get_party() or {}, {}
    for id in pairs(s.party.ids) do ours[id] = true end
    for _, m in pairs(party) do if type(m) == 'table' and m.mob then ours[m.mob.id] = true end end
    local function alive(m) return m and m.spawn_type == 16 and m.valid_target and m.hpp > 0 end
    local m, target = s.target, '<t>'
    if not alive(m) or not (ours[m.claim_id] or s.engaged and m.claim_id == 0) then m, target = windower.ffxi.get_mob_by_target('bt'), '<bt>' end
    if not alive(m) or target == '<bt>' and not ours[m.claim_id] then return end
    return {id = m.id, name = m.name, target = target, far = math.sqrt(m.distance), x = m.x, y = m.y, body = m.model_size or 0, hpp = m.hpp, status = status.of(m.id, now), chain = chains[m.id]}
end

-- You and your party, for healing: who is here, how hurt they are and what is on them.
local function read_members(player, me, buffs, now)
    local party, zone, out = windower.ffxi.get_party() or {}, windower.ffxi.get_info().zone, {}
    local places = {'p0', 'p1', 'p2', 'p3', 'p4', 'p5'}
    if profile.magic.who.alliance or profile.magic.raise.on and profile.magic.raise.alliance then
        for i = 10, 25 do if i < 16 or i > 19 then places[#places + 1] = 'a' .. i end end
    end
    for _, place in ipairs(places) do
        local m, i = party[place], place == 'p0' and 0 or 1
        local mob = i == 0 and me or m and m.mob
        -- Trusts are always in your area, and the game can flag them as charmed like a pet. Only a charmed player is left alone.
        local trust = i > 0 and place:sub(1, 1) == 'p' and mob and mob.is_npc == true
        if m and mob and m.name and m.name ~= '' and (trust or not m.zone or m.zone == zone) and (i == 0 or mob.valid_target ~= false) and (trust or not mob.charmed) then
            local hp, hpp = m.hp or 0, m.hpp or 0
            if i == 0 then hp, hpp = player.vitals.hp or hp, player.vitals.hpp end
            if hp == 0 then hp = hpp * 20 end -- the game didn't say, so take 2000 as their full HP
            local most = i == 0 and player.vitals.max_hp or hpp > 0 and hp * 100 / hpp or 0
            if hpp == 0 then status.forget(mob.id) else backoff['raise:' .. mob.id], fails['raise:' .. mob.id] = nil, nil end -- back on their feet
            out[#out + 1] = {target = i == 0 and '<me>' or '<' .. place .. '>', id = mob.id, name = m.name, me = i == 0, job = i == 0 and player.main_job or status.job(mob.id, m.name), trust = i > 0 and mob.is_npc == true,
                ally = place:sub(1, 1) == 'a', -- in your alliance, but not in your own party
                dead = hpp == 0 and (mob.hpp or 0) == 0, mpp = m.mpp or 0,
                hpp = hpp, missing = math.max(0, most - hp), status = i == 0 and buffs or status.of(mob.id, now),
                x = mob.x, y = mob.y, far = i == 0 and 0 or math.sqrt(mob.distance or 1e6)}
        end
    end
    return out
end

local function read_party(player)
    local party = windower.ffxi.get_party() or {}
    local out = {slots = {}, leader_id = party.party1_leader, count = 0, names = {}, ids = {[player.id] = true}, out = {}, others = {}}
    for i = 0, 5 do
        local m = party['p' .. i]
        if m and m.name and m.name ~= '' then
            out.count = out.count + 1
            local b = m.mob or {}
            out.slots[#out.slots + 1] = {i, m.name, 'zone ' .. tostring(m.zone), 'id ' .. tostring(b.id), 'npc ' .. tostring(b.is_npc), 'valid ' .. tostring(b.valid_target), 'charmed ' .. tostring(b.charmed)}
            if i > 0 then out.names[plain(m.name)] = true end
            if m.mob and m.mob.id then out.ids[m.mob.id] = true end
            if i > 0 and m.mob and m.mob.id == party.party1_leader then out.led_by = m.name end
            if i > 0 and not (m.mob and m.mob.is_npc) then out.others[#out.others + 1] = m.name end
        end
    end
    local pet = windower.ffxi.get_mob_by_target('pet')
    if pet then out.ids[pet.id] = true end
    out.alliance = (party.party2_count or 0) + (party.party3_count or 0) > 0
    -- With no other players you always lead. The game can still name the leader of a party you left.
    out.leader = #out.others == 0 or not party.party1_leader or party.party1_leader == 0 or party.party1_leader == player.id
    return out
end

local WS_REACH = 2.7 -- yalms
local enemies, threats, looked_at = {}, {}, 0 -- living enemies around you, and those fighting you or your party, nearest first
local function look_around(now, me, party)
    if now - looked_at < 0.5 and now >= looked_at then return end
    enemies, threats, looked_at = {}, {}, now
    for _, m in pairs(windower.ffxi.get_mob_array()) do
        if m.spawn_type == 16 and m.valid_target and m.hpp > 0 and m.distance < 2500 and math.abs((m.z or 0) - (me.z or 0)) < 10 then
            enemies[#enemies + 1] = m
        end
    end
    table.sort(enemies, function(a, b) return a.distance < b.distance end)
    for _, m in ipairs(enemies) do
        if m.status == 1 and party.ids[m.claim_id] then threats[#threats + 1] = m end
    end
end

-- Trusts that are out, by the name of the spell. Some share a name (Lion and Lion II), so prefer the one in your list.
local function trusts_out(party, spells)
    local found, listed = {}, set(profile.trusts.list)
    for name, sp in pairs(trust_by_name) do
        local key = plain(sp.party_name)
        if party.names[key] and spells[sp.id] then
            local old = found[key]
            if not old or listed[name] or (not listed[old] and sp.id > trust_by_name[old].id) then found[key] = name end
        end
    end
    local out = {}
    for _, name in pairs(found) do out[#out + 1] = name end
    table.sort(out)
    return out
end

local still = {x = 0, y = 0, at = 0}
local function snapshot(now)
    local player = windower.ffxi.get_player()
    local info = windower.ffxi.get_info()
    local me = player and windower.ffxi.get_mob_by_target('me')
    local abilities = windower.ffxi.get_abilities()
    local recasts = windower.ffxi.get_ability_recasts()
    if not player or not me or not info.logged_in or not abilities or not recasts then return end
    local s = {now = now, on = on, tp = player.vitals.tp, hpp = player.vitals.hpp, have = {}, recast = {}, buffs = {}, backoff = backoff, running = running, path = moving}
    s.player, s.me = player, me
    s.engaged, s.drawn = player.status == 1, player.status == 1
    s.mpp, s.mp = player.vitals.mpp or 100, player.vitals.mp or 0
    local stores
    for _, b in ipairs(player.buffs) do
        if b == 187 then stores = true end
        s.buffs[b] = true
        if BLOCKED[b] then
            s.blocked = BLOCKED[b]
            if not ITEMS_STILL_WORK[b] then s.no_items = true end
            if not MAGIC_STILL_WORKS[b] then s.no_magic = 'you are ' .. BLOCKED[b] end
        elseif SILENCED[b] then s.no_magic = s.no_magic or 'you are silenced'
        end
    end
    magic.storing = stores and (magic.storing or now) or nil -- since when Sublimation has been storing MP
    s.stored = magic.storing and now - magic.storing or 0
    if s.buffs[MUDDLE] then s.no_items = true end
    local zone = res.zones[info.zone]
    local away
    if player.status == 2 or player.status == 3 then away = 'knocked out'
    elseif fisher.busy(rod) then away = 'fishing' -- everything else waits
    elseif player.status ~= 0 and player.status ~= 1 then away = 'busy or resting'
    elseif info.mog_house then away = 'in your Mog House'
    elseif zone and TOWNS[zone.en] then s.town = true end -- buffs and food still go up before you head out, but no fighting
    if away then s.blocked, s.no_items, s.no_magic = away, true, 'you are ' .. away end
    if math.abs(me.x - still.x) + math.abs(me.y - still.y) > 0.05 then still.x, still.y, still.at = me.x, me.y, now end
    s.moving = now - still.at < 0.4
    if now < busy_until then s.busy = busy_text or 'Busy' end

    for _, list in ipairs({abilities.job_abilities, abilities.pet_commands or {}}) do -- the game keeps pet commands apart
        for _, id in ipairs(list) do
            local ja = res.job_abilities[id]
            if ja then s.have[ja.en] = true end
        end
    end
    for _, a in ipairs(profile.abilities) do
        local ja = ja_by_name[a.name]
        s.recast[a.name] = ja and recasts[ja.recast_id] or 0
    end
    for name in pairs(spells.helpers) do s.recast[name] = (recasts[ja_by_name[name].recast_id] or 0) end
    for _, name in ipairs(react.BASHES) do s.recast[name] = (recasts[ja_by_name[name].recast_id] or 0) end
    for name in pairs(attack.BOOSTS) do s.recast[name] = (recasts[ja_by_name[name].recast_id] or 0) end
    s.items = #profile.medicine.rules > 0 and count_items(now) or {}
    s.party, s.trusts = read_party(player), {}
    look_around(now, me, s.party)
    if camp_check and camp and math.sqrt((camp.x - me.x) ^ 2 + (camp.y - me.y) ^ 2) > profile.move.camp_range then camp = nil end
    camp_check = false
    if on and profile.move.camp and not camp then
        camp = {x = me.x, y = me.y}
        note('Camp set where you are')
    end
    for i = #unreachable, 1, -1 do -- try again later, or once you have gone somewhere else
        local u = unreachable[i]
        if (u.from.x - me.x) ^ 2 + (u.from.y - me.y) ^ 2 > 30 ^ 2 then table.remove(unreachable, i) end
    end
    s.unreachable = {}
    for _, u in ipairs(unreachable) do if now < u.till then s.unreachable[#s.unreachable + 1] = u end end
    s.camp = profile.move.camp and profile.move.engage ~= 'off' and profile.move.engage ~= 'target' and camp or nil
    s.enemies, s.threats = enemies, s.engaged and {} or threats
    s.fighting = s.drawn or #threats > 0
    if profile.move.engage == 'assist' and profile.move.assist ~= '' then
        local friend = windower.ffxi.get_mob_by_name((profile.move.assist:lower():gsub('^%l', string.upper)))
        local enemy = friend and friend.status == 1 and (friend.target_index or 0) > 0 and windower.ffxi.get_mob_by_index(friend.target_index)
        s.assist = enemy and enemy.id
    end
    local spells_known, cast = windower.ffxi.get_spells() or {}, windower.ffxi.get_spell_recasts() or {}
    s.spells, s.charges, s.powers = read_spells(player, spells_known, cast, s.buffs, now), read_charges(player, recasts), powers
    local pet = windower.ffxi.get_mob_by_target('pet')
    s.pet_hpp = pet and (pet.hpp or 0) > 0 and pet.hpp or nil
    magic.roles.look(s, player, recasts, ja_by_name, pet, os.time())
    s.members, s.waltzes = read_members(player, me, s.buffs, now), magic.heal.waltzes(s, recasts, ja_by_name)
    for _, name in ipairs(profile.trusts.list) do
        local sp = trust_by_name[name]
        s.trusts[name] = {party_name = plain(sp.party_name), known = spells_known[sp.id], recast = (cast[sp.recast_id] or 0) / 60}
    end
    s.trusts_out = trusts_out(s.party, spells_known)
    s.weapon, s.weapon_skill, s.ranged_skill = main_weapon()
    s.aeonic_from = aeonic_from(player, s.weapon)
    s.ws, s.all_ws = weaponskills(abilities.weapon_skills, s.weapon, s.weapon_skill, s.ranged_skill)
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
    if not t then aimed = {at = 0} end
    if t and t.spawn_type == 16 and t.valid_target and t.hpp > 0 then
        s.target = t
        if aimed.id ~= t.id then aimed = {id = t.id, at = now} end
        s.target_at = aimed.at
        s.distance = math.sqrt(t.distance)
        s.body = (t.model_size or 0) + (me.model_size or 0)
        s.reach = 3 + s.body
        s.in_range = s.distance <= s.reach
        -- Weaponskills reach about 3 yalms from edge to edge. Leave some room, and more when it is moving away from you.
        local gap = s.distance - s.body
        if drift.id ~= t.id then drift, ws_gap = {id = t.id, gap = gap, at = now, speed = 0}, nil
        elseif now - drift.at >= 0.2 then
            drift.speed = (gap - drift.gap) / (now - drift.at)
            drift.gap, drift.at = gap, now
        end
        s.ws_range = gap + math.max(0, drift.speed) * 0.5 <= (ws_gap or WS_REACH)
        s.leaving = not s.ws_range and gap <= (ws_gap or WS_REACH)
        s.chain = chains[t.id]
    else
        s.engaged = false
    end
    -- If you stop fighting something that is still alive, don't attack it again by yourself.
    if s.engaged then
        fighting, left = t.id, nil
        if leaving ~= t.id then leaving = nil end
    elseif fighting then
        left = player.status == 0 and s.target and t.id == fighting and t.id ~= leaving and t.id or nil
        fighting = nil
    elseif left and (s.target or profile.move.engage ~= 'list' and profile.move.engage ~= 'any') then
        if not s.target or t.id ~= left then left = nil end
    elseif left then -- when it picks enemies by itself, clearing your target is not a reason to start again
        local m = windower.ffxi.get_mob_by_id(left)
        if not m or not m.valid_target or m.hpp == 0 then left = nil end
    end
    s.left = left
    s.foe, s.speed, s.immune, s.acting = read_foe(s, now), speed, immune, read_acting(s, now)
    if pulling.pulled then
        local m = windower.ffxi.get_mob_by_id(pulling.pulled.id)
        if s.engaged or not m or not m.valid_target or m.hpp == 0 or now - pulling.pulled.at > 60 then pulling.pulled = nil end
    end
    s.pulled, s.bringing = pulling.pulled, pulling.pulled and homeward ~= nil and s.camp ~= nil
    s.pull_moves = {}
    if profile.move.pull.on then
        local gear = windower.ffxi.get_items('equipment') or {}
        for _, name in ipairs(profile.move.pull.with) do
            local x = pulling.moves[name]
            local m = {kind = x.kind, yalms = x.yalms}
            if x.kind == 'ra' then
                m.known = (gear.range or 0) ~= 0 or (gear.ammo or 0) ~= 0
                m.ready = m.known and not s.blocked
            elseif x.kind == 'ja' then
                m.known = s.have[name]
                m.ready = m.known and not s.blocked and (recasts[x.ja.recast_id] or 0) <= 0
            else
                m.known = can_cast(x.sp, player, spells_known, s.buffs)
                m.ready = m.known and not s.no_magic and (cast[x.sp.recast_id] or 0) <= 0 and s.mp >= (x.sp.mp_cost or 0)
            end
            s.pull_moves[name] = m
        end
    end
    return s
end

------------------------------------------------------------------ acting

local function stop_running()
    if running then
        windower.ffxi.run(false)
        running = false
    end
end

local START_TIME = 2 -- seconds for the game to accept a spell, lag and gear swaps included
local RAISE_WAIT = 120 -- seconds before raising the same person again
local AFTER_CAST = 2.6 -- seconds after a spell before the game takes the next one

-- Wait before trying the same spell on the same person again, longer each time.
local function rest(key, now, first, most)
    fails[key] = (fails[key] or 0) + 1
    backoff[key] = now + math.min(most, first * fails[key])
end

-- A spell that never started was refused: out of sight, too far, or not allowed here.
local function check_cast(now)
    if not casting then return end
    if not casting.started and now - casting.at > START_TIME then
        local cure = casting.action.cures
        if cure then rest(casting.key, now, 1, 6) else rest(casting.key, now, 3, 60) end -- somebody else who is hurt goes first
        refused_casts = refused_casts + 1
        if casting.action.enemy then backoff['#enemy'] = now + math.min(30, 2 * refused_casts) -- cures can go on
        elseif refused_casts > 1 then -- probably not about this person
            backoff['#magic'] = now + math.min(30, 3 * refused_casts)
            if cure and refused_casts > 3 then backoff['#cure'] = now + math.min(6, refused_casts - 2) end -- never long: people die
        end
        if fails[casting.key] == 1 then note(('The game refused %s on %s'):format(casting.name, casting.action.who)) end
        casting = nil
    elseif casting.started and now - casting.at > casting.time + START_TIME + 3 then
        rest(casting.key, now, 3, 60)
        casting = nil
    end
end

-- The game says why your spell didn't start. Nothing is wrong with the spell or the person, so go again right away.
local HELD = {[29] = 'You were paralyzed', [84] = 'You were paralyzed', [106] = 'You were intimidated'}
local function cast_held(message, now)
    if not casting or casting.started or not HELD[message] then return end
    note(('%s, %s did not go off'):format(HELD[message], casting.name))
    busy_until, busy_text, hold_until = now + 1, HELD[message], now
    casting = nil
end

-- Who a spell reaches: one person, or your party.
local function reaches(action, buffs)
    local name = action.name
    if name:match('^Curaga') or name:match('^Protectra') or name:match('^Shellra') or name:match('^Bar%a+ra$') or name:match('^Boost%-') or name == 'Auspice' then return 'your party' end
    if buffs[366] and spells.accession[name] then return 'your party' end
    return action.who
end

local RESISTED, IMMUNOBREAK, IMMUNE, NOTHING = set({85, 284}), set({653, 654}), set({655, 656}), set({75, 283})
local BURSTED = set({252, 265, 268, 269, 271, 272, 274, 275, 650})
-- A debuff or a magic burst. A resisted debuff is tried again, unless this kind of enemy can't get it at all.
local function enemy_landed(a, c, now)
    local mine, hit = c.action, a.targets[1].actions and a.targets[1].actions[1] or {}
    local who, message = mine.who, hit.message
    if mine.burst then
        mine.burst.bursts, mine.burst.burst_at = mine.slot or (mine.burst.bursts or 0) + 1, now
        note(BURSTED[message] and ('Magic burst: %s%s'):format(c.name, mine.debuff and '' or ', ' .. (hit.param or 0)) or c.name .. ' did not burst')
    end
    if mine.stops then
        if IMMUNE[message] then
            immune[who] = immune[who] or {}
            immune[who][react.SPELL] = true
            note(who .. " can't be stunned, leaving it out")
        else note(RESISTED[message] and who .. ' resisted ' .. c.name or NOTHING[message] and c.name .. ' had no effect on ' .. who or 'Stunned ' .. who .. ', stopping ' .. mine.stops) end
        return
    end
    if mine.buff then -- it takes something from the enemy for you, like Absorb-STR. Not again right away, even if no buff shows
        if RESISTED[message] then rest(c.key, now, 5, 60)
        else fails[c.key], backoff[c.key] = nil, now + 60 end
        return
    end
    if not mine.debuff then return end
    local id = a.targets[1].id
    if IMMUNE[message] then
        immune[who] = immune[who] or {}
        immune[who][mine.debuff] = true
        note(who .. ' is immune to ' .. mine.debuff .. ', leaving it out')
    elseif RESISTED[message] then rest(c.key, now, 5, 60)
    elseif IMMUNOBREAK[message] then fails[c.key], backoff[c.key] = nil, now + 1 -- it resists less now
    elseif NOTHING[message] then backoff[c.key] = now + 60 -- something as good is already on
    else
        fails[c.key], backoff[c.key] = nil, now + 2
        status.heard(id, mine.gives, now + (CASTS[c.name].duration or 60))
    end
end

-- What your spell did to each target: learn how strong your cures are, and don't repeat what didn't help.
local function spell_landed(a, now, player)
    local c, mine = casting, casting.action
    casting, refused_casts = nil, 0
    if mine.cures then fails[c.key] = nil end
    local skill = CASTS[c.name].skill
    if c.began and c.time >= (speed[skill] and 2 or 1) then -- learn how fast you really cast with it. Short ones say less
        local took = math.max(0.2, math.min(1, (now - c.began) / c.time))
        speed[skill] = speed[skill] and (speed[skill] + took) / 2 or took
    end
    if mine.role then
        local hit = a.targets[1].actions and a.targets[1].actions[1] or {}
        fails[c.key] = nil
        if mine.dispel and NOTHING[hit.message] then -- nothing on it that can be taken off
            for b in pairs(status.of(a.targets[1].id, now)) do if magic.roles.takes_off(b) then status.message(a.targets[1].id, 206, b, now) end end
        end
        return magic.roles.landed(mine, c.name, now, backoff, RESISTED[hit.message])
    end
    if mine.enemy then return enemy_landed(a, c, now) end
    local learned
    for _, t in ipairs(a.targets) do
        local hit = t.actions and t.actions[1] or {}
        local nothing = hit.message == status.NO_EFFECT
        if mine.raises then fails[c.key], backoff[c.key] = nil, now + RAISE_WAIT -- they still have to accept it
        elseif mine.cures then
            local amount, room = hit.param or 0, 0
            if mine.cures[t.id] and amount > 0 and not learned then
                learned = true
                for _, m in ipairs(read_members(player, windower.ffxi.get_mob_by_target('me') or {}, {}, now)) do if m.id == t.id then room = m.missing end end
                magic.learn(powers, magic.seen, c.name, amount / c.boost, room / c.boost, spells.cures[c.name] or spells.curagas[c.name] or magic.heal.normal(c.name))
            end
        elseif mine.buff then
            -- Give the game a moment to show it. No effect means something as good is already on.
            backoff['buff:' .. t.id .. ':' .. mine.buff] = now + (nothing and 120 or 5)
        elseif mine.removes then
            if nothing then for _, b in ipairs(mine.removes) do status.message(t.id, 206, b, now) end end
            if t.id == a.targets[1].id then
                if status.REMOVED[hit.message] then fails[c.key], backoff[c.key] = nil, now + 2
                elseif mine.quick then backoff[c.key] = now + 1 -- Doom: keep trying
                else rest(c.key, now, nothing and 10 or 4, 60) end
            end
        end
    end
end

local function act(action, s)
    if action.stops then -- it needs you to see the enemy
        stop_running()
        for _, m in ipairs(s.acting) do if m.who == action.who and m.name == action.stops then windower.ffxi.turn(-math.atan2(m.y - s.me.y, m.x - s.me.x)) break end end
    end
    if action.kind == 'ws' then
        ws_try = {name = action.name, id = s.target.id, tp = s.tp, at = s.now}
        -- A weaponskill needs you to see the enemy, so stop going around it and turn back first.
        if running or profile.move.face then
            stop_running()
            hold_until = s.now + 1
            windower.ffxi.turn(-math.atan2(s.target.y - s.me.y, s.target.x - s.me.x))
        end
        windower.chat.input('/ws "' .. action.name .. '" <t>')
        busy_until, busy_text = s.now + 3, 'Using ' .. action.name
        if action.stops then return note(action.name .. ' (to stop ' .. action.stops .. ')') end
        local n, mine = s.ctx.path[1], s.ctx.custom
        if mine then custom_pos = mine.pos end
        local step = mine and mine.pos or s.ctx.live and s.ctx.live.step + 1 or 1
        note(action.name .. ((n.result or mine) and ('  (step ' .. step .. (n.result and ', ' .. n.result or '') .. ')') or ''))
    elseif action.kind == 'trust' then
        local wait = trust_by_name[action.name].cast_time + 3
        windower.chat.input('/ma "' .. action.name .. '" <me>')
        busy_until, busy_text, hold_until = s.now + wait, 'Calling ' .. action.name, s.now + wait
        attempt = {name = action.name, at = s.now, wait = wait - 0.2, worked = function(x)
            local state = support.trust_state(action.name, x)
            return state == 'here' or state:sub(1, 8) == 'ready in'
        end}
        note('Called ' .. action.name)
    elseif action.kind == 'spell' then
        local sp = CASTS[action.name]
        windower.chat.input((sp.prefix and sp.prefix ~= '/magic' and sp.prefix or '/ma') .. ' "' .. action.name .. '" ' .. action.target)
        -- The game says when it starts casting. Until then, give it a moment.
        casting = {name = action.name, id = sp.id, key = action.key, at = s.now, action = action, reaches = reaches(action, s.buffs), boost = s.buffs[78] and sp.type ~= 'BlueMagic' and 2 or 1, time = sp.cast_time * (s.buffs[366] and 2 or 1)}
        busy_until, busy_text, hold_until = s.now + START_TIME + 0.2, ('Casting %s on %s'):format(action.name, casting.reaches), s.now + START_TIME
        note(('%s on %s (%s)'):format(action.name, casting.reaches, action.why))
    elseif action.kind == 'waltz' then
        windower.chat.input('/ja "' .. action.name .. '" ' .. action.target)
        busy_until, busy_text = s.now + 1.2, ('Using %s on %s'):format(action.name, action.who)
        magic.heal.tried, magic.heal.boost = action, s.buffs[582] and 2 or 1
        attempt = {name = action.name, key = action.key, waltz = action, at = s.now, worked = function(x)
            local w = x.waltzes[action.name]
            if not w or w.recast <= 0 then return false end
            if action.removes then backoff[action.key] = x.now + 3 end -- give the game a moment to show they are awake
            return true
        end}
        note(('%s on %s (%s)'):format(action.name, action.who, action.why))
    elseif action.kind == 'item' then
        local had = s.items[action.name]
        windower.chat.input('/item "' .. action.name .. '" <me>')
        busy_until, busy_text, hold_until = s.now + 3.5, 'Using ' .. action.name, s.now + 2.5
        attempt = {name = action.name, at = s.now, wait = 3.3, worked = function(x)
            -- Used up but didn't help: wait longer each time, so one bad rule can't empty your bag.
            -- Doom, HP and MP can fairly take several.
            return (x.items[action.name] or 0) < had and (action.again or not support.needs(action.rule, x))
        end}
        note(action.name .. ' (' .. action.why .. ')')
    elseif action.kind == 'target' then
        local m = windower.ffxi.get_mob_by_id(action.mob.id) -- the list is up to half a second old, so it may have just died, or somebody else claimed it
        if not m or not m.valid_target or m.hpp == 0 or m.claim_id ~= action.mob.claim_id and m.claim_id ~= 0 and not s.party.ids[m.claim_id] then
            looked_at = 0
            return
        end
        -- Only moves your own cursor, like pressing Tab.
        packets.inject(packets.new('incoming', 0x058, {['Player'] = s.player.id, ['Target'] = action.mob.id, ['Player Index'] = s.player.index}))
        busy_until, busy_text = s.now + 0.6, 'Targeting ' .. action.name
        attempt = {name = '#see' .. action.mob.id, at = s.now, wait = 0.5, worked = function(x) return x.target and x.target.id == action.mob.id end}
    elseif action.kind == 'approach' then
        if not pulling.to or pulling.to.id ~= action.mob.id then
            pulling.to = {id = action.mob.id, yalms = action.yalms}
            homeward = nil -- the next enemy comes before going back
            note(action.text)
        end
        pulling.to.yalms = action.yalms
    elseif action.kind == 'pull' then
        stop_running()
        pulling.to = nil
        local x = pulling.moves[action.name]
        local wait = x.kind == 'spell' and x.sp.cast_time + 1.5 or x.kind == 'ra' and 4 or 1.5
        if x.kind == 'ra' then windower.chat.input('/ra <t>')
        else windower.chat.input((x.kind == 'spell' and '/ma' or '/ja') .. ' "' .. action.name .. '" <t>') end
        busy_until, busy_text, hold_until = s.now + wait, action.text, s.now + wait
        local id = action.mob.id
        pulling.pulled = {id = id, at = s.now + wait} -- until we know, so it doesn't run in and attack
        attempt = {name = '#pull' .. id, at = s.now, wait = wait, worked = function(y)
            local m = windower.ffxi.get_mob_by_id(id)
            local ok = m and y.party.ids[m.claim_id]
            if ok and y.camp and profile.move.camp_back then homeward = {}
            elseif not ok then pulling.pulled = nil end
            return ok
        end}
        note(action.text)
    elseif action.kind == 'engage' then
        windower.chat.input('/attack <t>')
        busy_until, busy_text = s.now + 2, 'Attacking ' .. action.name
        attempt = {name = '#' .. action.mob.id, at = s.now, wait = 1.9, worked = function(x) return x.engaged end}
        note('Attacking ' .. action.name)
    else
        local how = ja_by_name[action.name] and ja_by_name[action.name].prefix == '/pet' and '/pet' or '/ja' -- pet commands and maneuvers
        windower.chat.input(how .. ' "' .. action.name .. '" ' .. (action.target or action.enemy and '<t>' or '<me>'))
        busy_until, busy_text = s.now + 1.2, 'Using ' .. action.name
        attempt = {name = action.name, at = s.now}
        if action.helper then -- it worked if its effect shows up. Stratagems share a timer, so that says nothing
            attempt.wait, busy_until = 1.7, s.now + 1.8
            attempt.worked = function(x) return x.buffs[action.buff] or action.name ~= 'Addendum: White' and action.name ~= 'Accession' and (x.recast[action.name] or 0) > 0 end
        end
        note(action.name .. (action.stops and ' (to stop ' .. action.stops .. ')' or ''))
    end
end

-- If an ability never went on recast, the game refused it. Wait longer each time before retrying.
-- Trusts, items and attacking bring their own check in attempt.worked.
local function check_attempt(s)
    if not attempt or s.now - attempt.at < (attempt.wait or 1) then return end
    local n = attempt.name
    local worked
    if attempt.worked then worked = attempt.worked(s) else worked = (s.recast[n] or 0) > 0 end
    if worked then
        fails[n] = nil
        if attempt.key then fails[attempt.key] = nil end
        if attempt.waltz then magic.heal.reached(attempt.waltz) end
        if trust_by_name[n] then trust_fails = 0 end
    elseif attempt.waltz and magic.heal.refuse(attempt.waltz, s.now, attempt.told) then -- left out until they come closer
        note(("%s can't reach %s, waiting for them to come closer"):format(n, attempt.waltz.who))
    elseif attempt.key then rest(attempt.key, s.now, 2, 10) -- a waltz: somebody else goes first
    else
        fails[n] = (fails[n] or 0) + 1
        backoff[n] = s.now + math.min(60, 5 * fails[n])
        if n:sub(1, 1) == '#' and fails[n] == 1 then backoff[n] = s.now + 0.5 end -- attacking: may just have been too soon
        if trust_by_name[n] then -- probably not allowed here, so give the others a rest too
            trust_fails = trust_fails + 1
            backoff['#trust'] = s.now + math.min(60, 5 * trust_fails)
            if trust_fails == 1 then note('Couldn\'t call ' .. n .. '. It will try again') end
        end
        s.backoff = backoff
    end
    attempt = nil
end

-- Notice when TP has stopped rising in a fight, so a chain isn't held back for TP that will never come.
local function watch_tp(s)
    local STALL_TIME = 10
    local id = s.target and s.target.id
    if tp_seen.target ~= id then tp_seen = {tp = s.tp, at = s.now, target = id} end
    if s.tp ~= tp_seen.tp or not s.on or not s.engaged or not s.in_range or s.blocked or s.town or s.busy then
        tp_seen.tp, tp_seen.at = s.tp, s.now
    end
    if tp_seen.ceiling and s.tp > tp_seen.ceiling then tp_seen.ceiling = nil end
    if not tp_seen.ceiling and s.tp >= 1000 and s.tp < 3000 and s.now - tp_seen.at > STALL_TIME then
        tp_seen.ceiling = s.tp
        if s.tp < (tp_seen.need or 0) then note('TP stays at ' .. s.tp .. ' here, so it won\'t wait for more') end
    end
    s.tp_ceiling = tp_seen.ceiling
end

-- TP that isn't spent means the game refused the weaponskill, nearly always for being too far. Get closer before the next one.
local function check_ws(s)
    if not ws_try or s.now - ws_try.at < 2.5 then return end
    local refused_it = s.engaged and s.target.id == ws_try.id and s.tp >= ws_try.tp
    if refused_it and profile.move.run and profile.move.close then
        ws_gap = math.max(1.6, (ws_gap or WS_REACH) - 0.5)
        note(ws_try.name .. " didn't go off, getting closer first")
    end
    ws_try = nil
end

local unlocked_at = 0
-- Faces away from an enemy while it uses a move, then back again. Returns true while it is in charge of where you look.
local function look_away(s)
    local away = s.ctx.away
    if not away and not turned then return end
    local function face(m, back)
        local to = -math.atan2(m.y - s.me.y, m.x - s.me.x) + (back and math.pi or 0)
        local off = (to - (s.me.heading or s.me.facing or 0) + math.pi) % (2 * math.pi) - math.pi
        if math.abs(off) > 0.2 then windower.ffxi.turn((to + math.pi) % (2 * math.pi) - math.pi) end
    end
    if away then
        if not turned or turned.id ~= away.id then turned = {id = away.id, at = 0, ours = running, lock = turned and turned.lock} end
        stop_running()
        if s.player.target_locked and not turned.lock then -- locked on, the game would turn you right back
            windower.chat.input('/lockon')
            turned.lock = true
        end
        if (turned.ours or not s.moving) and s.now - turned.at > 0.25 then -- never against your own running
            turned.at = s.now
            face(away, true)
        end
        return true
    end
    local m = windower.ffxi.get_mob_by_id(turned.id)
    if m and m.valid_target and m.hpp > 0 then
        if not s.moving then face(m) end
        if turned.lock and s.target and s.target.id == m.id and not s.player.target_locked then windower.chat.input('/lockon') end
    end
    turned = nil
end

local function move(s)
    local LEAVE_TIME = 3 -- the game refuses a new attack right after you stop one
    follow.track(s.me)
    if look_away(s) then return end
    s.hold = s.ctx.hold or s.now < hold_until
    local go, problem, gave_up = support.move(s, profile, moving)
    if s.engaged then homeward, pulling.to = {}, nil
    elseif pulling.to then
        local done
        go, problem, done = support.go_pull(s, pulling.to)
        if done then
            if problem then backoff['#pull' .. pulling.to.id] = s.now + 30 end
            pulling.to = nil
        end
    else
        local led, text = follow.step(s, settings.follow_gap or 2)
        if led or follow.following() then go, problem = led, text or problem
        elseif homeward then
            local done
            go, problem, done = support.go_home(s, profile, homeward)
            if done then homeward = nil end
        end
    end
    local mode = profile.move.engage
    if gave_up and not s.in_range and (mode == 'list' or mode == 'any') then
        windower.chat.input('/attack off')
        leaving = s.target.id
        local t, place = s.target, nil
        for _, u in ipairs(unreachable) do if (u.x - t.x) ^ 2 + (u.y - t.y) ^ 2 < 25 then place = u end end
        if not place then
            place = {times = 0}
            unreachable[#unreachable + 1] = place
        end
        place.x, place.y, place.from, place.times = t.x, t.y, {x = s.me.x, y = s.me.y}, place.times + 1
        place.till = place.times == 1 and s.now + 60 or math.huge -- one more try, then not until you go somewhere else
        busy_until, busy_text = s.now + LEAVE_TIME, 'Looking for another enemy'
        problem = problem .. (place.times == 1 and ', leaving it alone for a minute' or ', skipping it until you move away from here')
    elseif gave_up then problem = problem .. ', trying again soon' end
    if problem then note(problem) end
    if go and go.run then
        -- While locked on, the game turns your run toward the enemy, so sidesteps need the lock off.
        if go.sideways and s.player.target_locked and s.now - unlocked_at > 1 then
            windower.chat.input('/lockon')
            unlocked_at = s.now
        end
        windower.ffxi.run(go.run)
        running = true
    else
        stop_running()
        if go then windower.ffxi.turn(go.turn) end
    end
end

local function camp_here()
    local me = windower.ffxi.get_mob_by_target('me')
    if not me then return end
    camp = {x = me.x, y = me.y}
    note('Camp set where you are')
    return true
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
    on, left, homeward, camp_check, unreachable, pulling.pulled, pulling.to = value, nil, nil, true, {}, nil, nil
    casting, refused_casts = nil, 0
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

-- Your party's HP right now, by character id, for the heal log: {name, hp, hpp, most}.
function track.party_hp(player)
    local party, out = windower.ffxi.get_party() or {}, {}
    for _, m in pairs(party) do
        if type(m) == 'table' and m.mob and m.mob.id and m.name and m.name ~= '' then
            local hp, hpp = m.hp or 0, m.hpp or 0
            local most = hpp > 0 and hp * 100 / hpp or nil
            if m.mob.id == player.id then hp, hpp, most = player.vitals.hp or hp, player.vitals.hpp or hpp, player.vitals.max_hp end
            out[m.mob.id] = {name = m.name, hp = hp, hpp = hpp, most = most}
        end
    end
    local v = player.vitals
    out[player.id] = out[player.id] or {name = player.name, hp = v.hp or 0, hpp = v.hpp or 0, most = v.max_hp}
    return out
end
function track.healed(a, player, auto)
    local heallog = require('lib/heallog')
    if not settings.heal_log or a.actor_id ~= player.id or not heallog.counts(a, res) then return end
    heallog.action(a, res, track.party_hp(player), auto, player.main_job .. '/' .. (player.sub_job or ''), player.vitals.mpp)
end

-- Writes how long each debuff really lasted, to check the countdown against. One line per event, and it starts over at 2 MB.
local LOG_HEAD = 'time\tevent\tenemy\tenemy id\tdebuff\tspell\tcast by\tyours\texpected seconds\tlasted seconds\tjob\n'
function track.log(event, id, _, d, lasted)
    if not settings.debuff_log then return end
    local path = windower.addon_path .. 'data/debuffs.tsv'
    local f = io.open(path, 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > 2e6 then
        f:close()
        os.remove(path .. '.old')
        os.rename(path, path .. '.old')
        f, size = io.open(path, 'ab'), 0
        if not f then return end
    end
    if size == 0 then f:write(LOG_HEAD) end
    local m, sp = windower.ffxi.get_mob_by_id(id), d.spell and res.spells[d.spell]
    f:write(table.concat({os.date('%Y-%m-%d %H:%M:%S'), event, m and m.name or '?', id, d.name, sp and sp.en or '', d.by or '?', d.mine and 1 or 0,
        d.till and ('%.0f'):format(d.till - d.at) or '', lasted and ('%.1f'):format(lasted) or '', data and data.job or ''}, '\t'), '\n')
    f:close()
end

-- The moves your enemies have used, kept for the Reactions page. One line each: enemy, move, spell or move.
local MOVES_FILE = windower.addon_path .. 'data/moves.tsv'
function track.learned(enemy, name, spell)
    local f = io.open(MOVES_FILE, 'ab')
    if not f then return end
    f:write(enemy, '\t', name, '\t', spell and 'spell' or 'move', '\n')
    f:close()
end
do
    local f = io.open(MOVES_FILE, 'rb')
    for line in f and f:lines() or function() end do
        local enemy, name, kind = line:match('^([^\t]+)\t([^\t]+)\t(%l+)')
        if enemy then track.learn(enemy, name, kind == 'spell') end
    end
    if f then f:close() end
end
-- Is there a move or spell with this name at all? To point out typing mistakes.
local move_names
local function is_move(name)
    if not move_names then
        move_names = {}
        for _, list in ipairs({res.monster_abilities, res.spells, res.weapon_skills}) do
            for _, x in pairs(list) do if type(x) == 'table' and x.en then move_names[x.en:lower()] = true end end
        end
    end
    return move_names[name:lower()]
end

-- Who this is, for lib/track.lua. Moves are shown for your target, and for enemies your side is fighting.
local function who(id)
    local m = id and windower.ffxi.get_mob_by_id(id)
    if not m then return end
    local player, target = windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('t')
    local enemy = m.spawn_type == 16
    return {name = m.name, enemy = enemy, me = player and player.id == id, watch = enemy and (friends[m.claim_id] or target and target.id == id) and true or false}
end

-- The game only says so when Treasure Hunter goes up: 603 from a hit, 608 from an ability. What your gear starts it at stays unknown.
local function hunted(a)
    for _, t in ipairs(a.targets or {}) do
        for _, hit in ipairs(t.actions or {}) do
            if hit.message == 603 or hit.message == 608 then hunter[t.id] = hit.param end
            if hit.add_effect_message == 603 or hit.add_effect_message == 608 then hunter[t.id] = hit.add_effect_param end
        end
    end
end

windower.register_event('action', function(a)
    fisher.action(rod, a)
    hunted(a)
    local player = windower.ffxi.get_player()
    if not player or not a.targets or not a.targets[1] then return end
    require('lib/pact').seen(a, player.id)
    require('lib/skillup').seen(a, player.id)
    track.action(a, os.clock(), res, who)
    if (a.category == 7 or a.category == 8) and profile and profile.react.on and a.actor_id ~= player.id then last_tick = 0 end -- answer it right away
    local lasts = a.category == 4 and res.spells[a.param] and res.spells[a.param].duration
    if a.category == 4 or a.category == 3 or a.category == 11 or a.category == 1 or a.category == 6 or a.category == 14 or a.category == 5 then
        status.action(a, os.clock(), lasts)
        local sp = a.category == 4 and res.spells[a.param]
        for _, t in ipairs(sp and sp.status and a.targets or {}) do
            local hit = t.actions and t.actions[1]
            if hit then status.lingers(t.id, hit.message, sp.status, os.clock() + (lasts or 60)) end
        end
    end
    -- Someone else is raising them, or just did: don't waste yours.
    if a.actor_id ~= player.id and (a.category == 8 and a.param == 24931 or a.category == 4) then
        local t = a.targets[1]
        local id = a.category == 4 and a.param or t.actions and t.actions[1] and t.actions[1].param
        for _, name in ipairs(spells.raises) do
            if id == spell_by_name[name].id then
                local key = 'raise:' .. t.id
                backoff[key] = math.max(backoff[key] or 0, os.clock() + (a.category == 4 and RAISE_WAIT or 20))
            end
        end
    end
    local tried = magic.heal.tried
    track.healed(a, player, a.category == 4 and casting and a.param == casting.id or a.category ~= 4 and tried and res.job_abilities[a.param] and res.job_abilities[a.param].en == tried.name)
    if a.actor_id == player.id then
        local now = os.clock()
        if a.category == 8 and a.param == 24931 then -- started casting, by us or by you: stand still until it is done
            local hit = a.targets[1].actions and a.targets[1].actions[1]
            local sp = hit and res.spells[hit.param]
            if casting and sp and sp.id == casting.id then casting.started, casting.began = true, casting.began or now end
            local slow = 1 -- Accession doubles the casting time
            for _, b in ipairs(player.buffs) do if b == 366 then slow = 2 end end
            local done = now + (sp and sp.cast_time or 3) * slow + 1
            busy_until, hold_until = math.max(busy_until, done), math.max(hold_until, done)
            busy_text = 'Casting ' .. (sp and sp.en or 'a spell') .. (casting and casting.started and ' on ' .. casting.reaches or '')
        elseif a.category == 8 and a.param == 28787 then
            busy_until, busy_text, hold_until = now + AFTER_CAST, 'Casting was interrupted', now
            if casting then
                note(casting.name .. ' was interrupted')
                rest(casting.key, now, 1, 10)
                casting = nil
            end
        elseif a.category == 4 and casting and a.param == casting.id then
            spell_landed(a, now, player)
            busy_until, busy_text, hold_until = now + AFTER_CAST, 'Recovering from casting', now
        elseif a.category == 3 then
            busy_until, busy_text = os.clock() + 1.8, 'Recovering from weaponskill'
        elseif a.category == 6 or a.category == 14 or a.category == 15 then
            busy_until = os.clock() + 0.9
            local tried, ja = magic.heal.tried, res.job_abilities[a.param]
            local roll = a.category == 6 and ja and ja.type == 'CorsairRoll' and magic.roles.rolling(a.param, a.targets[1].actions and a.targets[1].actions[1] and a.targets[1].actions[1].param or 0, now)
            if roll then note(roll.total > 11 and roll.name .. ' went bust' or ('%s is at %d%s'):format(roll.name, roll.total, (roll.total == 11 or spells.rolls[roll.name].lucky == roll.total) and ', lucky' or '')) end
            if tried and ja and ja.en == tried.name then
                magic.heal.landed(a, tried, powers, magic.heal.boost)
                magic.heal.tried = nil
            end
        elseif a.category == 4 then
            busy_until, busy_text = math.max(busy_until, os.clock() + 2), 'Recovering from casting'
            magic.roles.by_hand(res.spells[a.param], a.targets[1] and a.targets[1].id, now)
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
    c.made, c.burst_until = made or nil, now + attack.BURST_TIME
    chains[target.id] = c
end)

------------------------------------------------------------------ overlay and page

-- Abilities and spells you could pull with on these jobs, for the page. Worked out again when your jobs change.
pulling.cache = {}
function pulling.choices(s)
    local key = s.player.main_job .. (s.player.main_job_level or 0) .. (s.player.sub_job or '') .. (s.player.sub_job_level or 0)
    if pulling.cache.key == key and #pulling.cache.list > 0 then return pulling.cache.list end
    local list, spells_known = {pulling.RANGED}, windower.ffxi.get_spells() or {}
    for name, x in pairs(pulling.moves) do
        if x.kind == 'ja' and s.have[name] or x.kind == 'spell' and spells_known[x.sp.id] and can_cast(x.sp, s.player, spells_known, s.buffs) then list[#list + 1] = name end
    end
    table.sort(list, function(a, b) return a ~= pulling.RANGED and (b == pulling.RANGED or a < b) end)
    pulling.cache = {key = key, list = list}
    return list
end

local function describe(s, text, ctx)
    local d = {on = on, name = s.player.name, job = s.player.main_job .. '/' .. (s.player.sub_job or '-'), tp = s.tp, hpp = s.hpp,
        engaged = s.engaged, target = s.target and s.target.name or '', target_hpp = s.target and s.target.hpp or 0, note = text, ctx = ctx,
        rev = rev, weapon = s.weapon, gear = gear.offense, gear_weapon = gear.weapon, gear_linked = gear.linked,
        mpp = (s.player.vitals.max_mp or 0) > 0 and s.mpp or nil,
        offense_modes = gear.offense_modes, weapon_modes = gear.weapon_modes,
        heals = magic.heal.have(s), castable = magic.castable(s), curaga = magic.best(s, {'Curaga', 'Curaga II', 'Curaga III', 'Curaga IV', 'Curaga V'}) ~= nil, members = s.members, slots = s.party.slots, leader_id = s.party.leader_id, magic_note = magic.note(s, profile),
        ws_on = profile.ws.on, ws_tp = profile.ws.tp, mode = ctx.mode or profile.chain.mode, start_tp = profile.chain.start_tp,
        custom_note = s.custom_note, weapon_skill = s.weapon_skill, ranged_skill = s.ranged_skill,
        overlay = settings.overlay, show = settings.show, displays = displays.KEYS, gearswap = settings.gearswap, callout = settings.callout, placing = placing,
        near = {}, trusts = {}, trust_note = support.trust_note(s, profile), medicine = {}, party = s.trusts_out,
        chase = profile.move.run, low_hp = profile.low_hp.on, low_hp_at = profile.low_hp.hpp, log = log, abilities = {}, have = {}, weaponskills = {}, window = ''}
    if ctx.live then
        local wait = ctx.live.open_at - s.now
        d.window = wait > 0 and ('opens in %.1fs'):format(wait) or ('closes in %.1fs'):format(math.max(0, ctx.live.close_at - s.now))
    end
    for _, a in ipairs(profile.abilities) do
        local _, state = brain.ability_state(a, s, profile, ctx)
        d.abilities[#d.abilities + 1] = {name = a.name, on = a.on, state = state, known = s.have[a.name]}
    end
    for name in pairs(s.have) do d.have[#d.have + 1] = name end
    table.sort(d.have)
    for _, name in ipairs(profile.trusts.list) do d.trusts[#d.trusts + 1] = {name = name, state = support.trust_state(name, s)} end
    local near = {}
    for _, m in ipairs(s.enemies) do near[m.name] = true end
    if s.target then near[s.target.name] = true end
    d.seen, d.no_move = track.pick(near, 40), {}
    for _, r in ipairs(profile.react.rules) do if not is_move(r.move) then d.no_move[#d.no_move + 1] = r.move end end
    d.fishing = {on = rod.on, line = fisher.line(rod), today = fish_day and fishing.tally(fish_day).caught or 0, rev = fish_rev,
        skill = fishing.skill_line(s.player), ups = fishing.ups, log = fishing.log.mark()}
    d.hunter = s.target and hunter[s.target.id] or ''
    local zone = res.zones[windower.ffxi.get_info().zone]
    d.zone = zone and zone.en or '' -- the page looks it up on BG Wiki
    d.pulls = pulling.choices(s)
    d.camp = camp and ('%.0f'):format(math.sqrt((camp.x - s.me.x) ^ 2 + (camp.y - s.me.y) ^ 2)) or ''
    for i = 1, math.min(15, #s.enemies) do
        local m = s.enemies[i]
        d.near[i] = {id = m.id, name = m.name, yalms = ('%.0f'):format(math.sqrt(m.distance))}
    end
    for _, r in ipairs(profile.medicine.rules) do
        d.medicine[#d.medicine + 1] = {name = r.item, count = s.items[r.item] or 0, state = r.on and support.needs(r, s) or ''}
    end
    for _, w in ipairs(s.all_ws) do
        d.weaponskills[#d.weaponskills + 1] = {name = w.name, on = w.on, props = table.concat(w.props, ', ')}
    end
    return d
end

-- The smaller boxes.
local function draw_boxes(s)
    local now, text = os.clock(), {}
    if placing then for k, v in pairs(view.SAMPLES) do text[k] = v end
    elseif s then
        if settings.show.foe and s.target then text.foe = view.foe({name = s.target.name, hpp = s.target.hpp, list = track.foe(s.target.id, now)}) end
        if settings.show.moves then text.moves = view.moves(track.moves(now)) end
        if settings.show.geo then text.geo = view.geo(track.colure.list(s)) end
        if settings.show.countdown then text.countdown = view.countdown(require('lib/countdown').list(s, res, windower.ffxi.get_ability_recasts(), windower.ffxi.get_spell_recasts())) end
        if settings.show.party then
            local cures, list = {}, {}
            for _, r in ipairs(spells.removals) do
                if s.spells[r.spell] then for _, b in ipairs(r.status) do cures[b] = true end end
            end
            for _, m in ipairs(s.members) do
                if not m.ally and m.hpp > 0 then list[#list + 1] = {name = m.me and 'You' or m.name, effects = track.party(m.status, cures)} end
            end
            text.party = view.party(list)
        end
    end
    if s and profile and (settings.show.plan or placing) then text.plan = view.plan(profile, on, s.ctx and s.ctx.held) end
    for name, b in pairs(boxes) do
        if text[name] then b:text(text[name]) b:show() else b:hide() end
    end
end

local FIGHTS = {target = 'attacks your target', party = 'helps your party', list = 'attacks your list', any = 'attacks anything near'}
local SIDES = {behind = 'stands behind it', front = 'stands in front', left = 'stands on its left', right = 'stands on its right'}

-- What is switched on and has something to do, in your order, with what it is up to. For the box in the game.
local function working()
    local m, v = profile.magic, profile.move
    local function any(list) for _, x in ipairs(list) do if x.on then return true end end end
    local have = magic.roles.active(profile, data.job:match('^(%u+)/(%u*)'))
    local function rules(food) for _, r in ipairs(profile.medicine.rules) do if r.on and (r.food or false) == food then return true end end end
    local on = {
        cures = m.cures.on, raise = m.raise.on, trusts = profile.trusts.on and #profile.trusts.list > 0,
        removal = view.active(profile, 'removal'), removal_high = view.active(profile, 'removal_high'), removal_low = view.active(profile, 'removal_low'),
        cura = m.cura.on and data.heals.cura[1] ~= nil, waltz = m.waltz.on and data.heals.waltz[1] ~= nil, blue = m.blue.on and data.heals.blue[1] ~= nil, burst = m.burst.on, debuffs = view.active(profile, 'debuffs'), debuffs_high = view.active(profile, 'debuffs_high'), debuffs_low = view.active(profile, 'debuffs_low'),
        curaga = m.cures.on and m.cures.group and data.curaga, songs = have.songs, rolls = have.rolls, geo = have.geo, runes = have.runes, dispel = have.dispel, topup = view.active(profile, 'topup'), buffs = view.active(profile, 'buffs'), buffs_high = view.active(profile, 'buffs_high'), buffs_low = view.active(profile, 'buffs_low'), medicine = profile.medicine.on and rules(false), food = profile.medicine.food and rules(true),
        abilities = profile.priority.abilities and (any(profile.abilities) or m.helpers.on and #m.helpers.list > 0),
        weaponskills = profile.ws.on, combat = profile.priority.combat and (v.engage ~= 'off' or v.run or v.side ~= 'any' or v.face)}
    local skill, about, ready = data.weapon_skill, {}, 0
    for _, a in ipairs(data.abilities) do if a.on and a.known then ready = ready + 1 end end
    if m.helpers.on then -- the ones that help your magic, like Light Arts, have their own list
        local listed, have = {}, {}
        for _, a in ipairs(data.abilities) do if a.on and a.known then listed[a.name] = true end end
        for _, name in ipairs(data.have) do have[name] = true end
        for _, name in ipairs(m.helpers.list) do if have[name] and not listed[name] then ready = ready + 1 end end
    end
    if ready > 0 then about.abilities = ready .. ' on' end
    for _, a in ipairs(data.abilities) do if a.on and a.known and a.state == 'get behind it' then about.abilities = a.name .. ': get behind it' end end
    if data.engaged and data.target ~= '' then about.combat = ('fighting %s, %d%%'):format(data.target, data.target_hpp)
    else about.combat = v.engage == 'assist' and 'helps ' .. (v.assist ~= '' and v.assist or 'another player') or FIGHTS[v.engage] or v.run and 'runs to your enemy' or SIDES[v.side] or 'keeps facing it' end
    if data.mode ~= 'auto' then -- closing any chain goes without saying
        about.weaponskills = 'at ' .. profile.ws.tp .. ' TP, ' .. (data.mode == 'custom' and 'your skillchain' or data.mode ~= 'off' and data.mode .. '-step skillchains'
            or profile.chain.off[skill] and profile.chain.spam[skill] and 'only ' .. profile.chain.spam[skill] or 'no skillchains')
    end
    local out, moves = {}, 0
    for _, r in ipairs(profile.react.on and profile.react.rules or {}) do if r.on then moves = moves + 1 end end
    if moves > 0 then out[1] = {'react', moves == 1 and '1 enemy move' or moves .. ' enemy moves'} end
    for _, g in ipairs(profile.priority.order) do if on[g] then
        local usual, held = view.about(profile, g, data.ctx and data.ctx.held)
        out[#out + 1] = {g, about[g] or usual, held}
    end end
    return out
end

local function draw()
    if data and not settings.one_list then -- not before you log in: these are your character's
        settings.one_list = true
        if switches.new then settings.show.plan = false end
        switches.save()
    end
    if data and not settings.gear_shown then
        settings.gear_shown = true
        if switches.new then settings.show.gear = true end
        switches.save()
    end
    if data and not settings.gearswap_first then
        settings.gearswap_first = true
        if switches.new and not gearswap.own.found then settings.gearswap = true end
        switches.save()
        if settings.gearswap then note('GearSwap is built in and on now, with the job files in AutoPilot/gearswap/data. //ap gearswap off goes back to the separate addon') end
    end
    if settings.overlay == 'off' or not data then
        box:hide()
        return
    end
    data.working = data.on and profile and not settings.show.plan and working() or {} -- the priority box has the same list
    if rod.on and fish_picks then
        local f = fish_picks.fish
        data.fishing.about = ('%s%s. %d of 200 today'):format(table.concat(f, ', ', 1, math.min(3, #f)), #f > 3 and ' and ' .. #f - 3 .. ' more' or '', data.fishing.today)
        data.fishing.bait = fisher.bait_left(rod)
    end
    box:text(view.overlay(data, settings.overlay))
    box:show()
end

local handle -- commands, defined below

windower.register_event('prerender', function()
    local now = os.clock()
    web.update(now)
    if now - last_tick < 0.1 then return end
    last_tick = now
    if not profile then load_profile() end
    local angler = windower.ffxi.get_player()
    if angler then fisher.update(rod, now, angler.status) end
    do -- a blood pact you asked for. Auto waits for it
        local pact = require('lib/pact')
        local text, still_now, problem = pact.step(now, not casting and now >= busy_until)
        if text then busy_until, busy_text = now + 0.3, text end
        if still_now then hold_until = now + 0.3 end
        if problem then note(problem) say(problem) end
    end
    do -- Summoning Magic skill-ups you asked for. Auto waits for them too
        local text, still_now, problem = require('lib/skillup').step(now, not casting and now >= busy_until)
        if text then busy_until, busy_text = now + 0.3, text end
        if still_now then hold_until = now + 0.3 end
        if problem then note(problem) say(problem) end
    end
    local s = profile and snapshot(now)
    if not s then
        data = nil
        stop_running()
        box:hide()
        draw_boxes()
        return
    end
    friends = s.party.ids
    local function tell(text) note(text) say(text) end
    gearswap.own(tell)
    local old = replaced.sync(settings, now, function() switches.save() end)
    if old then note('Turned off ' .. table.concat(old, ', ') .. ". AutoPilot does that now. Untick them in Windower's launcher, or take them out of its scripts") end
    if not web.welcomed then -- the only line in chat when it starts
        web.welcomed = true
        say('Ready. Type //ap ui to open the editor and set everything up')
    end
    local ask = fishing.contest.remind(now) -- a new Fish Ranking contest
    if ask then tell(ask) end
    displays.sync(settings, tell)
    gearswap.sync(settings.gearswap, now, tell)
    check_attempt(s)
    check_cast(now)
    check_ws(s)
    watch_tp(s)
    local action, text, ctx = brain.decide(s, profile)
    s.ctx, tp_seen.need = ctx, ctx.need
    if action then act(action, s) end
    if fisher.busy(rod) then stop_running()
    else
        move(s)
        low_hp_gear(s)
    end
    data = describe(s, text, ctx)
    if now - last_draw > 0.2 then
        last_draw = now
        draw()
        draw_boxes(s)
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

-- The overlay, from a command or the page. Returns nothing if it doesn't know what.
local OVERLAYS, BOX_NAMES = {full = true, small = true, timers = true, off = true}, {foe = 'Debuffs on your target', moves = 'Enemy moves', party = 'Debuffs on your party', plan = 'Priority order', geo = 'Geomancy', countdown = 'Timers'}
local function set_overlay(what, state, quiet)
    if what == 'move' then
        placing = on_off(state, placing)
        if not quiet then say(placing and 'Drag the boxes where you want them, then type //ap overlay move again' or 'Boxes placed') end
        return true
    elseif OVERLAYS[what] then settings.overlay = what
    elseif BOX_NAMES[what] then
        settings.show[what] = on_off(state, settings.show[what])
        if not quiet then say(BOX_NAMES[what] .. (settings.show[what] and ' ON' or ' OFF')) end
    else return end
    switches.save()
    draw()
    return true
end

-- Splits "name words on|off" into name and state word.
local function name_and_state(args, from)
    local last = args[#args]:lower()
    local state = (last == 'on' or last == 'off') and last or nil
    return table.concat(args, ' ', from, state and #args - 1 or #args), state
end

local function tp_value(text) return math.max(1000, math.min(3000, math.floor(tonumber(text)))) end

-- One line each, A to Z. The lists are what //ap help <command> adds.
local HELP = {
    {'assault', 'which assaults you finished', {'assault  how many, and what is left', 'assault <area>  all ten of one, like assault lebros'}},
    {'back', 'back away when an enemy is too close', {'back <yalms>  back away when closer than this (0 = never)'}},
    {'besieged', 'the level of each beastman army, and what it is doing', {'besieged  how it is now', 'besieged log  the last 10 changes', 'besieged [on|off]  say it in chat when something changes'}},
    {'buff', 'keep buffs up with magic', {'buff [on|off]  cast them for you', 'buff <high|normal|low> <name>  which step it belongs to, see //ap order', 'buff <high|normal|low> [on|off]  a whole step', 'buff accession <name> [on|off]  spread it to your party', 'buff <name> [on|off]  like buff haste on', 'buff leave [on|off]  leave Protect to a PLD, Haste to a RDM, Regen to a SCH', 'buff fight <name> [on|off]  only while fighting', 'buff gather <1-6>  Protectra, songs and rolls wait until this many of your party are close', 'buff first <name>  cast it before the others',
        'buff list', 'buff mp <0-99>  stop below this MP%, to save it for cures', 'buff who <name> <me|everyone|a name>  who gets it (again to undo)'}},
    {'burst', 'magic burst on skillchains', {'burst [on|off]', 'burst <1-6>  how many spells in one skillchain', 'burst <name> [on|off]  like burst holy on, or burst holy ii off for one version', 'burst debuffs [on|off]  your debuffs go first',
        'burst first <name>  try it before the others', 'burst list', 'burst mp <0-99>  stop below this MP%'}},
    {'camp', 'stay near one spot when it picks enemies', {'camp [on|off]', 'camp <5-50>  how many yalms from it to fight', 'camp back [on|off]  walk back after each fight', 'camp here  set it where you stand'}},
    {'callout', 'say in party chat when you are asleep, petrified, charmed, doomed and so on', {'callout [on|off]', 'callout list', 'callout add <effect>  like callout add paralysis', 'callout remove <effect>', 'callout reset  back to the usual list'}},
    {'chain', 'your own skillchain for this weapon', {'chain <ws> > <ws> > ...  set it', 'chain clear  remove it'}},
    {'combat', 'start fights and move you, all of it', {'combat [on|off]  your choices are kept'}},
    {'cure', 'heal yourself, your party, trusts and alliance', {'cure [on|off]', 'cure hp <1-99>  cure people below this HP%', 'cure danger <1-99>  below this they go before anything else', 'cure alliance <1-99>  cure your alliance below this HP%', 'cure top <1-99>  keep your party above this HP% with small cures. cure top mp <0-99>  only with this much MP. cure top off', 'cure first <name>  cure them before the others. cure first hp <1-99>  and earlier', 'cure over <0-200>  how many % too big a cure may be. cure group over <0-200>  the same for Curaga', 'cure use <cure> [on|off]  which cures it may use',
        'cure group [on|off]  Curaga', 'cure group <2-6>  how many must be hurt', 'cure group hp <1-99>  below this HP% they count', 'cure who <me|players|trusts|alliance> [on|off]'}},
    {'enemy', 'your list of enemies to attack or leave alone', {'enemy add [name or ID]  attack it (no name = all like your target)', 'enemy clear  empty the list',
        'enemy id  attack only the exact one you target', 'enemy list', 'enemy never [name or ID]  leave it alone', 'enemy remove <name or ID>'}},
    {'export', 'save your profile to exports/JOB_SUB.json', {'export all  all your gear from every bag and storage slip, to exports/NAME_gear.json. export gear does the same'}},
    {'face', 'turn to your enemy', {'face [on|off]'}},
    {'fight', 'start fights for you', {'fight any  attack the nearest enemy', 'fight assist <name>  attack what they fight',
        'fight list  attack only what is on your list (//ap enemy)', 'fight off', 'fight party  join your party\'s fights', 'fight target  attack your target', 'fight wait <0-10>  seconds before it attacks'}},
    {'fish', 'go fishing', {'fish [on|off]  start or stop', 'fish add <name>  a fish or other catch to keep', 'fish bait <name>  a bait to use (again to undo)', 'fish bar  keep the stamina bar full while it reels in (again to let it go down, just for show)', 'fish clear  empty both lists',
        'fish contest  the Fish Ranking fish, once Chenon in Selbina told you', 'fish contest [on|off]  reminders to ask Chenon about a new contest', 'fish limit <0-200>  stop after this many (0 = keep going)', 'fish list', 'fish log  today in numbers. The page has all of it', 'fish remove <name>', 'fish skill  your skill-ups since you logged in', 'fish trace  write down what happens, to find a problem (again to stop)'}},
    {'gear', 'change the GearSwap gear mode', {'gear <mode>'}},
    {'gearswap', 'change your gear for you, without the GearSwap addon', {'gearswap [on|off]  off goes back to the separate addon, if you have it', 'gs  your gear modes and keys', 'gs warp  also holla, dem, mea and use <item>', 'gs reload  read your job file again', 'gs sets <word>  your sets. All commands: gearswap/data/AutoGear.lua', '//gs c warp  works too, and so does everything else with //gs'}},
    {'helper', 'abilities that help your magic', {'helper [on|off]  use them', 'helper <name> [on|off]  like helper divine seal on', 'helper devotion <1-99>  give MP below this MP%',
        'helper devotion who <name>  only to them (again to undo)', 'helper list', 'helper martyr <1-99>  use it below this HP%'}},
    {'hold', 'stop doing things while you have Doom, low HP...', {'hold <effect> <what>  what: weaponskills, abilities, healing, buffs, fights or moving (again to undo)',
        'hold hp 30 <what>  the same, while your HP is below 30%', 'hold list  show what is held back'}},
    {'import', 'load profiles/JOB_SUB.json'},
    {'ja', 'turn a job ability on or off', {'ja <name> [on|off]', 'ja [on|off]  all of them, your choices are kept'}},
    {'lowhp', 'safer gear when hurt', {'lowhp [on|off]'}},
    {'debuff', 'weaken enemies with magic', {'debuff [on|off]', 'debuff <name> [on|off]  like debuff slow on', 'debuff first <name>  cast it before the others', 'debuff hp <0-99>  not on enemies below this HP%', 'debuff list', 'debuff mp <0-99>  stop below this MP%'}},
    {'best', 'the best set you can make for each kind of action', {'best  every job', 'best <job>  like best war', 'best use <job>  put them in your job file. It saves the old one first', 'best use all  for every job', 'best undo <job>  put the old file back'}},
    {'fit', 'where your gear fits best, over all your job files', {'fit  every job, also what is in no set', 'fit <job>  like fit war'}},
    {'follow', 'run after another player', {'follow <name>  or follow t for your target', 'follow off', 'follow on  the same one again', 'follow <1-20>  yalms away to stop', 'follow me [off]  your characters in other game windows follow you'}},
    {'food', 'food', {'food [on|off]  eat for you when no food is active', 'food <name> [on|off]  allow or block one', 'food add <name>', 'food list', 'food remove <name>'}},
    {'med', 'medicine', {'med [on|off]  use it for you', 'med <item> [on|off]  allow or block one', 'med add <item>', 'med list', 'med remove <item>'}},
    {'on / off', 'start or stop Auto', {'toggle  switch between them'}},
    {'missions', 'which missions you finished', {'missions  how many in each storyline', 'missions <storyline>  what is left there, like missions promathia'}},
    {'order', 'what goes first', {'order <first> <second> ...  cura, curaga, cures, waltz, blue, removal_high, removal, removal_low, topup, songs, rolls, geo, runes, dispel, raise, medicine, food, trusts, abilities, burst, weaponskills, debuffs_high, debuffs, debuffs_low, buffs_high, buffs, buffs_low, combat'}},
    {'logs', 'what happened, to look at on the Logs page', {'logs <1-4>  how much it writes down: 1 AutoPilot, 2 commands, 3 game events, 4 packets', 'logs save  write it to exports/NAME_log.txt'}},
    {'log', 'write how long debuffs really last to a file', {'log [on|off]'}},
    {'heallog', 'write down your cures, -nas, raises and party deaths to a file', {'heallog [on|off]'}},
    {'overlay', 'the in-game boxes', {'overlay countdown [on|off]  time left on your buffs and recasts', 'overlay foe [on|off]  debuffs on your target', 'overlay full', 'overlay geo [on|off]  your Indi, luopan and Entrust', 'overlay move  show all the boxes, to drag them. Again when you are done', 'overlay moves [on|off]  what enemies are about to do',
        'overlay off', 'overlay party [on|off]  debuffs on your party', 'overlay plan [on|off]  what is on, in its order', 'overlay small', 'overlay timers  adds your job abilities'}},
    {'pull', 'bring each enemy to you before the fight', {'pull [on|off]', 'pull add <name>  an ability, a spell or ranged', 'pull first <name>', 'pull remove <name>', 'pull clear', 'pull list'}},
    {'raise', 'raise people', {'raise [on|off]', 'raise <spell> [on|off]  like raise arise off', 'raise fight [on|off]  also during fights', 'raise list', 'raise mp <0-99>  stop below this MP%', 'raise who <players|alliance> [on|off]'}},
    {'range', 'how far away it may attack from', {'range <1-30>  in yalms'}},
    {'quests', 'which quests you finished', {'quests  how many in each area', 'quests <area>  what is left there, like quests bastok'}},
    {'react', 'answer enemy moves: stun them or turn away', {'react [on|off]', 'react stun <move>  like react stun mortal ray', 'react turn <move>  face away until it is over, then back', 'react either <move>  stun it, or turn away when you can\'t',
        'react remove <move>', 'react list', 'react ws [on|off]  also stun with a weaponskill'}},
    {'reload', 'read your profile file again'},
    {'run', 'run to your enemy', {'run [on|off]', 'run close  get close enough to hit', 'run <yalms>  stop at your own distance'}},
    {'sc', 'skillchains', {'sc auto|custom|2-6|off  which kind', 'sc tp <1000-3000>  TP to open chains of 3 or more steps'}},
    {'show', 'equipment, skillchain, damage, distance and TP displays, and a shorter battle log', {'show <gear|skillchains|scoreboard|distance|tparty|pettp|battlemod|all> [on|off]', 'show list', 'show <name> original|ours  use Windower\'s own version of it, or AutoPilot\'s',
        'scoreboard [on|off]  also skillchains and equipviewer', 'scoreboard reset  once it is on. Every command: scoreboard help', 'battlemod [on|off]  a shorter battle log. battlemod help lists its choices', 'distance [on|off]  how far away your target is. distance gun, bow, xbow or magic colors it by range', 'tparty [on|off]  everyone\'s TP at the party list, and your target\'s HP%. tparty tp or tparty hp for one of them', 'pettp [on|off]  your pet\'s HP, MP and TP', '//sb, //sc, //ev, //dp and //bm work too'}},
    {'side', 'where to stand', {'side any|behind|front|left|right'}},
    {'spam', 'repeat one weaponskill, no skillchains', {'spam <name>  (again to undo)', 'spam [on|off]  with the last one you picked or your top favourite'}},
    {'status', 'remove status effects with magic', {'status [on|off]', 'status <high|normal|low> <effect>  which step it belongs to, see //ap order', 'status <high|normal|low> [on|off]  a whole step', 'status <effect> [on|off]  like status paralysis off', 'status first <effect>  remove it before the others', 'status list'}},
    {'tools', 'small addons that come with AutoPilot', {'tools  which ones are on', 'show <name> [on|off]  like show autojoin on',
        'omen  your objectives in Omen. //omen hides or shows the box', 'autojoin  accept party invites. //aj lists who may invite you', 'autora  keep shooting: Ctrl+D starts, Alt+D stops, //ara haltontp, //ara range any, good or best, //ara autostart',
        'rolltracker  Corsair rolls in chat, and a warning before you double up on a lucky one. //rt help', 'instals  talk in your linkshell right after you zone', 'sellnpc  sell items when you open a shop: //sellnpc <item>, //sellnpc auto list',
        'dupefind  items you keep in more than one place, and furniture you have twice: //dupe', 'findall  where you keep something: //find <item> for you, //findall <item> for all your characters', 'pouches  use all of one item: //pouches <item>', 'spellcheck  spells you are missing: //spellcheck whm', 'treasury  lot, pass or drop items by your lists, and stack your bag: //tr lot add <item>, //tr pass add <item>, //tr help', 'whereisdi  where Domain Invasion is on your server: //di, //di mireu, //di show, //di chat to say it when it moves',
        'shopprices  what the item you pick in an NPC\'s shop goes for on the auction house, and whether the NPC or the auction house pays more. //shop hides it or shows the last one again, //shop again reads new prices, //shop bag for your own items',
        'limbus  finds the ??? and roaming NMs in Temenos and Apollyon, and says which floor. //limbus lists them, //limbus copy copies that for Discord, //limbus box'}},
    {'trust', 'your trust party', {'trust [on|off]  call them when out of combat', 'trust add <name>', 'trust clear  empty the list', 'trust list',
        'trust remove <name>', 'trust save  use the trusts you have out now'}},
    {'weapon', 'change the GearSwap weapon mode', {'weapon <mode>'}},
    {'waltz', 'heal with Curing Waltz and Divine Waltz', {'waltz [on|off]', 'waltz hp <1-99>  heal people below this HP%', 'waltz danger <1-99>  below this they go first, with the strongest', 'waltz over <0-200>  how many % too big it may be', 'waltz group [on|off]  Divine Waltz',
        'waltz group <2-6>  how many must be hurt. group hp <1-99>, group over <0-200>', 'waltz use <waltz> [on|off]  which ones it may use'}},
    {'blue', 'heal with blue magic you have set', {'blue [on|off]', 'blue hp <1-99>', 'blue danger <1-99>', 'blue over <0-200>', 'blue group [on|off]  Healing Breeze and White Wind', 'blue group <2-6>  how many must be hurt. group hp <1-99>, group over <0-200>', 'blue use <spell> [on|off]'}},
    {'cura', 'heal everyone near you with Cura', {'cura [on|off]', 'cura <2-6>  how many must be hurt', 'cura hp <1-99>  below this HP% they count', 'cura over <0-200>', 'cura misery [on|off]  only with Afflatus Misery', 'cura use <spell> [on|off]'}},
    {'default', 'go back to the settings everything starts with', {'default <cures|cura|waltz|blue|status|buffs|songs|rolls|geo|order|all>  what you have switched on stays on'}},
    {'song', 'sing for your party', {'song [on|off]', 'song add <song>  up to five, in the order you want them', 'song remove <song>', 'song count <1-5>  how many fit with your best instrument', 'song dummy <song>  a short one that makes room for a third or fourth (again to undo)',
        'song solo <song> > <name>  only for them, with Pianissimo (again to undo)', 'song nitro|marcato|clarion|others|fight [on|off]', 'song renew <10-300>  seconds before they end', 'song list'}},
    {'roll', 'Corsair rolls and Quick Draw', {'roll [on|off]', 'roll <first> > <second>  like roll chaos > samurai. Bolter\'s Roll is left alone until you engage', 'roll now  roll over Bolter\'s Roll without engaging', 'roll upto <1-10>  keep doubling up to this total', 'roll snake|fold|crooked|fight [on|off]', 'roll near <name>  wait until they are close (again to undo)', 'roll shot <element|off>  Quick Draw in fights', 'roll list'}},
    {'geo', 'Indi, Geo and Entrust', {'geo [on|off]', 'geo indi <spell|off>  like geo indi fury', 'geo luopan <spell|off> [> name]  like geo luopan frailty', 'geo entrust <spell|off> > <name>', 'geo circle|blaze|dematerialize|ecliptic|cycle|arcana|fight [on|off]', 'geo engaged [on|off]  only when you engage yourself', 'geo list'}},
    {'rune', 'keep runes up', {'rune [on|off]', 'rune <rune> [rune] [rune]  like rune ignis ignis lux', 'rune fight [on|off]  only in fights'}},
    {'dispel', 'take buffs off the enemy', {'dispel [on|off]', 'dispel mp <0-99>  stop below this MP%'}},
    {'ws', 'weaponskills', {'ws [on|off]', 'ws first <name|none>  always prefer this one', 'ws tp <1000-3000>  use them at this TP',
        'ws tp <1000-3000> <name>  TP for just one (0 = back to the general one)', 'ws use <name> [on|off]  allow or block one'}},
    {'zone', 'turn Auto off when you zone', {'zone [on|off]'}},
}
-- Lua can only take so many in one list, so the newer ones go in here, still A to Z.
for _, h in ipairs({
    {'follow', 'follow another player, also through zone lines', {'follow <name>  run after them, Auto on or off', 'follow t  the player you target', 'follow off', 'follow on  the last one again',
        'follow <1-20>  how many yalms away to stop', 'follow me  your characters in other game windows follow you. follow me off stops them'}},
    {'pact', 'blood pacts: calls the avatar, sends it at your target and does the pact', {'pact <name>  like pact volt strike. The first letters are enough', 'pact <avatar>  only call it', 'pact list <avatar>  what it can do', 'pact assault [on|off]  also let it attack the target', 'pact stop',
        'In a macro: /console ap pact volt strike'}},
    {'pull', 'bring enemies to you before attacking', {'pull [on|off]', 'pull add <ability, spell or ranged>  like pull add provoke', 'pull clear  empty the list',
        'pull first <name>  try it before the others', 'pull list', 'pull remove <name>'}},
    {'skillup', 'Summoning Magic skill-ups: calls each avatar and spirit in turn, does a ward, releases it, rests for MP', {'skillup  start, with a Ward pact on you whenever its timer is ready', 'skillup <level>  stop at that skill, like skillup 400', 'skillup nowards  only the calls', 'skillup stop', 'No enemy needed, but not in a town'}},
}) do
    local at = #HELP + 1
    for i, x in ipairs(HELP) do if x[1] > h[1] then at = i break end end
    table.insert(HELP, at, h)
end
local SAME = {bp = 'pact', skill = 'skillup', pacts = 'pact', tool = 'tools', omen = 'tools', autojoin = 'tools', aj = 'tools', autora = 'tools', ara = 'tools', rolltracker = 'tools', rt = 'tools', instals = 'tools', sellnpc = 'tools', dupefind = 'tools', dupe = 'tools', df = 'tools', findall = 'tools', find = 'tools', pouches = 'tools', spellcheck = 'tools', treasury = 'tools', tr = 'tools', whereisdi = 'tools', di = 'tools', shop = 'tools', shopprices = 'tools', limbus = 'tools', assaults = 'assault', mission = 'missions', quest = 'quests', gs = 'gearswap', skillchains = 'show', display = 'show', displays = 'show', ev = 'show', sb = 'show', scoreboard = 'show', bm = 'show', battlemod = 'show', dp = 'show', distance = 'show', distanceplus = 'show', tparty = 'show', pettp = 'show', ptp = 'show', equipviewer = 'show', bursts = 'burst', mb = 'burst', debuffs = 'debuff', cures = 'cure', heal = 'cure', waltzes = 'waltz', songs = 'song', sing = 'song', rolls = 'roll', geomancy = 'geo', runes = 'rune', defaults = 'default', buffs = 'buff', magic = 'cure', removal = 'status', helpers = 'helper', reactions = 'react', stun = 'react', medicine = 'med', trusts = 'trust', chase = 'run', fishing = 'fish', enemies = 'enemy', on = 'on / off', off = 'on / off', toggle = 'on / off'}
local GREEN = 158

local function help(word)
    local function line(text, color) windower.add_to_chat(color or 207, (text:startswith('//') and '' or '//ap ') .. text) end
    local ui = 'ui  -  OPEN THE EDITOR in your browser, unless it is open already (ui new opens one more). Nearly everything can be set there.'
    if word == 'ui' then return line(ui, GREEN) end
    if word then
        local found = false
        for _, h in ipairs(HELP) do
            local about = h[1] == (SAME[word] or word)
            if about or (h[1] .. ' ' .. h[2] .. ' ' .. table.concat(h[3] or {}, ' ')):lower():find(word, 1, true) and not SAME[word] then
                if about then found = {h} break end
                found = found or {}
                found[#found + 1] = h
            end
        end
        if not found then return say('Nothing about "' .. word .. '". Type //ap help for every command') end
        for _, h in ipairs(found) do
            line(h[1] .. '  -  ' .. h[2], #found == 1 and GREEN or nil)
            if #found == 1 then
                for _, d in ipairs(h[3] or {}) do line(d) end
            end
        end
        return
    end
    for _, h in ipairs(HELP) do line(h[1] .. '  -  ' .. h[2]) end
    say('More about one: //ap help ws')
    line(ui, GREEN) -- last, so it is right above where you type
end

local page_seen -- when the open page last asked for news, or nil once it is closed
local PAGE_GONE = 65 -- browsers let a page in the background ask only once a minute

local function fish_command(a2, args)
    if a2 == 'off' or a2 == 'stop' or not a2 and rod.on then
        if not rod.on then return say('Not fishing') end
        return fisher.stop(rod)
    end
    if a2 == 'trace' then return trace_fishing() end
    if a2 == 'bar' then
        rod.bar = not rod.bar
        return say(rod.bar and 'The stamina bar goes down while it reels in, from the next bite. Just for show: only you see it. Type this again to stop' or 'The stamina bar stays full now. Type this again to let it go down')
    end
    if a2 == 'contest' then
        local a3 = args[3] and args[3]:lower()
        if a3 ~= 'on' and a3 ~= 'off' then return say(fishing.contest.line()) end
        fishing.contest.quiet(a3 == 'off')
        return say(a3 == 'on' and 'I will tell you when to ask Chenon about a new contest' or 'No more reminders about Fish Ranking')
    end
    if a2 == 'skill' then
        local ups = fishing.ups
        for i = math.max(1, #ups - 9), #ups do say(('%s  +%.1f  %s'):format(ups[i].time, ups[i].amount / 10, ups[i].what)) end
        return say(fishing.skill_line(windower.ffxi.get_player()) .. ' this session')
    end
    local choices, problem = fish_choices()
    if not choices then return say(problem) end
    if a2 == 'log' then return say(fishing.log.today(fish_owner)) end
    if not a2 or a2 == 'on' or a2 == 'start' then
        problem = start_fishing()
        return say(problem or 'Fishing. Everything else waits until you stop')
    end
    local new, text = {fish = {}, bait = {}, limit = choices.limit}, table.concat(args, ' ', 3)
    for _, key in ipairs({'fish', 'bait'}) do for i, n in ipairs(choices[key]) do new[key][i] = n end end
    local function without(list, name)
        for i, n in ipairs(list) do if n == name then table.remove(list, i) return true end end
    end
    local function same(x) return x end
    if a2 == 'add' then
        local name = fishing.find(catches, 'fish', text)
        if not name then return say('Nothing you can catch is called ' .. text) end
        without(new.fish, name)
        if #new.fish >= fishing.MAX then return say('Your list is full') end
        new.fish[#new.fish + 1] = name
    elseif a2 == 'bait' then
        local name = fishing.find(catches, 'bait', text)
        if not name then return say('There is no bait called ' .. text) end
        if not without(new.bait, name) then new.bait[#new.bait + 1] = name end
    elseif a2 == 'remove' then
        local known = {fishing.find(catches, 'fish', text), fishing.find(catches, 'bait', text)}
        local name = text ~= '' and (pick(new.fish, text, same) or pick(new.bait, text, same)) or nil
        if not (name and (without(new.fish, name) or without(new.bait, name)) or without(new.fish, known[1]) or without(new.bait, known[2])) then return say('Not on your lists') end
    elseif a2 == 'limit' and tonumber(args[3]) then new.limit = tonumber(args[3])
    elseif a2 == 'clear' then new.fish, new.bait = {}, {}
    elseif a2 ~= 'list' then return say('Use //ap fish on, off, add, bait, remove, limit, clear, list, log, skill, bar or trace') end
    if a2 ~= 'list' then pick_fish(new) end
    local f = fish_picks
    say('Keep: ' .. (#f.fish > 0 and table.concat(f.fish, ', ') or 'nothing picked') .. '. Bait: ' .. (#f.bait > 0 and table.concat(f.bait, ', ') or 'none picked')
        .. (f.limit > 0 and '. Stop after ' .. f.limit or ''))
end

-- Returns false if there is no such display.
local function show_display(which, state)
    local one = displays.find(which)
    if not one and which ~= 'all' then return false end
    local all_on = true
    for _, d in ipairs(displays.LIST) do all_on = all_on and (d.chat or d.tool or settings.show[d.key]) end
    for _, d in ipairs(displays.LIST) do
        if not one and not d.chat and not d.tool or d == one then -- all is the ones on your screen, not the chat log or the tools
            settings.show[d.key] = on_off(state, one and settings.show[d.key] or not one and all_on)
            d.failed = false -- try again
        end
    end
    switches.save()
    if one and one.key == 'battlemod' and settings.show.battlemod and replaced.startup().modernxi then
        say("ModernXI shortens the combat log too. If you see lines twice, turn off one of them")
    end
    return true
end

local function show_command(which, state)
    if state == 'original' or state == 'ours' then
        local d = displays.find(which)
        local problem = not d and 'Use //ap show <name> original or ours' or displays.pick_original(settings, d, state == 'original')
        if problem then return say(problem) end
        switches.save()
        return say(d.name .. (state == 'ours' and ": AutoPilot's version" or ": Windower's own version") .. (settings.show[d.key] and '' or ', once you turn it on'))
    end
    if which and which ~= 'list' and which ~= 'tools' and (state and state ~= 'on' and state ~= 'off' or not show_display(which, state)) then
        return say('Use //ap show gear, skillchains, scoreboard, distance, tparty, pettp, battlemod, all or one of the tools, then on or off. //ap help tools lists those')
    end
    local shown, tools = {}, {}
    for _, d in ipairs(displays.LIST) do table.insert(d.tool and tools or shown, d.name .. (settings.show[d.key] and ' ON' or ' OFF')) end
    local one = which and displays.find(which)
    if which ~= 'tools' and not (one and one.tool) then say('Displays: ' .. table.concat(shown, ', ')) end
    if not which or which == 'list' or which == 'tools' or one and one.tool then say('Tools: ' .. table.concat(tools, ', ')) end
end

local function gearswap_command(choice)
    if choice and choice ~= 'on' and choice ~= 'off' then return say('Use //ap gearswap on or off') end
    local state = gearswap.state()
    settings.gearswap = on_off(choice, settings.gearswap and (state == 'on' or state == 'starting'))
    switches.file.gearswap_chosen = true -- then your own GearSwap files don't change it any more
    switches.save()
    gearswap.retry()
    say('Built-in GearSwap ' .. (settings.gearswap and 'ON' or 'OFF'))
end

-- //ap gs warp and //ap scoreboard reset: the same as //gs and //sb, without having to know those. Returns true if it was one of them.
local GEARSWAP_OWN = {c = true, equip = true, export = true, validate = true, l = true, load = true, enable = true, disable = true, reload = true, r = true,
    debugmode = true, demomode = true, showswaps = true, help = true} -- the rest is for the job file
local function pass_on(cmd, args)
    local word = args[2] and args[2]:lower()
    if cmd == 'gs' or cmd == 'gearswap' then
        if word == 'on' or word == 'off' or cmd == 'gearswap' and not word then gearswap_command(word)
        else windower.send_command('gs ' .. (GEARSWAP_OWN[word] and '' or 'c ') .. (word and table.concat(args, ' ', 2) or 'modes')) end
        return true
    end
    local d = cmd ~= 'gear' and cmd ~= 'sc' and displays.find(cmd) -- //ap gear is the gear mode, and //ap sc your own skillchains
    if not d then return false end
    if not word or word == 'on' or word == 'off' or word == 'original' or word == 'ours' then show_command(cmd, word)
    elseif d.outside then windower.send_command('lua c ' .. d.addon .. ' ' .. table.concat(args, ' ', 2))
    elseif not d.on then say(d.name .. ' is off. Type //ap ' .. cmd .. ' on first')
    else displays.command(d.commands[cmd] and cmd or d.addon, unpack(args, 2)) end
    return true
end

-- //ap commands. Each one is a function of (args, a2, cmd): the words typed, the second word in lower case, and the command word.
-- Those in early work before a profile is loaded. Return false from one to let the next step have the word.
-- A command that changes the profile ends with save().
local handle
do
    local early, commands = {}, {}

    early.gs = function(args, a2, cmd)
        if not table.concat(args, ' ', 2):find(',', 1, true) then return false end -- sent by GearSwap: gear mode,weapon mode. Else //ap gs, below
        local o, w = table.concat(args, ' ', 2):match('^([^,]*),([^,]*)')
        if o then gear.offense, gear.weapon, gear.linked = o, w, true end
    end
    early.gsmodes = function(args, a2, cmd)
        if not a2 then return false end
        gear[a2 == 'weapon' and 'weapon_modes' or 'offense_modes'] = table.concat(args, ' ', 3)
    end
    early.gsmore = function(args, a2, cmd)
        -- the other modes of the job file: word=name=value=choices|...
        gear.more = {}
        for one in table.concat(args, ' ', 2):gmatch('[^|]+') do
            local word, name, value, choices = one:match('^([^=]+)=([^=]*)=([^=]*)=(.*)$')
            if word then gear.more[#gear.more + 1] = {word = word, name = name, value = value, choices = choices} end
        end
    end
    early.help = function(args, a2, cmd)
        help(a2)
    end
    early.fish = function(args, a2, cmd)
        fish_command(a2, args)
    end
    early.fishing = early.fish
    early.tools = function(args, a2, cmd)
        show_command('tools')
    end
    early.tool = early.tools
    early.show = function(args, a2, cmd)
        show_command(a2, args[3] and args[3]:lower())
    end
    early.callout = function(args, a2, cmd)
        say(require('lib/callout').command(args, settings, res, switches.save))
    end
    early.pact = function(args, a2, cmd)
        local text = require('lib/pact').command(args, settings, function() switches.save() end, os.clock())
        if text then say(text) end
    end
    early.bp = early.pact
    early.skillup = function(args, a2, cmd)
        local zone = res.zones[(windower.ffxi.get_info() or {}).zone or 0]
        local text = require('lib/skillup').command(args, os.clock(), zone and TOWNS[zone.en])
        if text then say(text) end
    end
    early.skill = early.skillup
    early.follow = function(args, a2, cmd)
        say(follow.command(args, settings, function() switches.save() end))
        if not follow.following() then stop_running() end
    end

    commands.on = function(args, a2, cmd)
        set_on(on_off(cmd, on))
    end
    commands.off = commands.on
    commands.toggle = commands.on
    commands.combat = function(args, a2, cmd)
        local key = cmd == 'ja' and 'abilities' or 'combat'
        if a2 and a2 ~= 'on' and a2 ~= 'off' then return say('Use //ap combat on or off') end
        profile.priority[key] = on_off(a2, profile.priority[key])
        say((key == 'combat' and 'Starting fights and moving ' or 'Job abilities ') .. (profile.priority[key] and 'ON' or 'OFF'))
        save()
    end
    commands.ja = function(args, a2, cmd)
        if not a2 or a2 == 'on' or a2 == 'off' then return commands.combat(args, a2, cmd) end
        local name, state = name_and_state(args, 2)
        local a = pick(profile.abilities, name, function(x) return x.name end)
        if not a then return say('No ability called ' .. name .. ' in this profile') end
        a.on = on_off(state, a.on)
        saved.abilities[a.name] = a.on
        say(a.name .. (a.on and ' ON' or ' OFF'))
        save()
    end
    commands.ws = function(args, a2, cmd)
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
        save()
    end
    commands.spam = function(args, a2, cmd)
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
        save()
    end
    commands.sc = function(args, a2, cmd)
        if not a2 then
            return say('Unknown command. Type //ap help')
        end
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
        save()
    end
    commands.chain = function(args, a2, cmd)
        if not a2 then
            return say('Unknown command. Type //ap help')
        end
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
        save()
    end
    commands.ui = function(args, a2, cmd)
        if not web.port then return say('The editor page could not start. Try //lua reload AutoPilot') end
        local url = 'http://127.0.0.1:' .. web.port .. '/'
        if a2 ~= 'new' and page_seen and os.clock() - page_seen < PAGE_GONE then
            return say('Already open in your browser: ' .. url .. '  For one more: //ap ui new')
        end
        say('Editor: ' .. url)
        if windower.open_url then windower.open_url(url) end
    end
    commands.missions = function(args, a2, cmd)
        return require('lib/journal').command(cmd:gsub('s$', '') .. 's', table.concat(args, ' ', 2):lower(), say)
    end
    commands.quests = commands.missions
    commands.mission = commands.missions
    commands.quest = commands.missions
    commands.assault = function(args, a2, cmd)
        return require('lib/assault').command(a2, say)
    end
    commands.assaults = commands.assault
    commands.besieged = function(args, a2, cmd)
        return require('lib/besieged').command(a2, say)
    end
    commands.logs = function(args, a2, cmd)
        return require('lib/logbook').command(a2, say)
    end
    commands.best = function(args, a2, cmd)
        return require('lib/gearfit').best(a2, say, args[3])
    end
    commands.fit = function(args, a2, cmd)
        return require('lib/gearfit').command(a2, say)
    end
    commands.export = function(args, a2, cmd)
        if a2 == 'gear' or a2 == 'all' then
            local problem = require('lib/gearfit').export(say)
            return problem and say(problem)
        end
        local p = windower.ffxi.get_player()
        local name = p.main_job .. '_' .. (p.sub_job or 'NONE') .. '.json'
        windower.create_dir(windower.addon_path .. 'exports')
        local f = io.open(windower.addon_path .. 'exports/' .. name, 'wb')
        if not f then return say('Could not write the file') end
        f:write(export_text())
        f:close()
        return say('Saved AutoPilot/exports/' .. name)
    end
    commands.import = function(args, a2, cmd)
        local p = windower.ffxi.get_player()
        local name = p.main_job .. '_' .. (p.sub_job or 'NONE') .. '.json'
        local f = io.open(windower.addon_path .. 'profiles/' .. name, 'rb')
        if not f then return say('Put the file at AutoPilot/profiles/' .. name .. ' first') end
        local text = f:read('*a')
        f:close()
        local _, message = import_text(text)
        return say(message)
    end
    commands.gear = function(args, a2, cmd)
        if not a2 then
            return say('Unknown command. Type //ap help')
        end
        local mode = table.concat(args, ' ', 2):gsub('[;"]', '')
        windower.send_command('gs c ' .. (cmd == 'gear' and 'offensemode ' or 'weaponmode ') .. mode)
    end
    commands.weapon = commands.gear
    commands.trust = function(args, a2, cmd)
        local t, name = profile.trusts, table.concat(args, ' ', 3)
        if a2 == 'add' or a2 == 'remove' then
            local names = {}
            for n in pairs(a2 == 'add' and known.trusts or set(t.list)) do names[#names + 1] = n end
            table.sort(names) -- so "lion" finds Lion before Lion II
            name = name ~= '' and pick(names, name, function(x) return x end)
            if not name then return say(a2 == 'add' and 'No trust with that name' or 'That trust is not in your list') end
            local at
            for i, n in ipairs(t.list) do if n == name then at = i end end
            if a2 == 'remove' then table.remove(t.list, at)
            elseif not at then
                if #t.list >= profiles.MAX_TRUSTS then return say('Your list is full. Remove one first') end
                t.list[#t.list + 1] = name
            end
        elseif a2 == 'clear' then t.list = json.list({})
        elseif a2 == 'save' then
            if not data or #data.party == 0 then return say('No trusts are out right now') end
            t.list = json.list({})
            for _, n in ipairs(data.party) do t.list[#t.list + 1] = n end
        elseif a2 ~= 'list' then t.on = on_off(a2, t.on) end
        if t.on and not on and a2 ~= 'list' then say('Auto is off. Trusts are called once you turn it on') end
        say('Trusts ' .. (t.on and 'ON' or 'OFF') .. ': ' .. (#t.list > 0 and table.concat(t.list, ', ') or 'none picked yet'))
        save()
    end
    commands.trusts = commands.trust
    commands.med = function(args, a2, cmd)
        local m, food = profile.medicine, cmd == 'food'
        local word, switch = food and 'Food' or 'Medicine', food and 'food' or 'on'
        if a2 == 'add' and args[3] then
            local names = {}
            for n in pairs(known.items) do if not food or not items.medicines[n] then names[#names + 1] = n end end
            table.sort(names)
            local name = pick(names, table.concat(args, ' ', 3), function(x) return x end)
            if not name then return say(food and 'No food with that name' or 'No medicine or food with that name') end
            for _, r in ipairs(m.rules) do if r.item == name then return say(name .. ' is already in your list') end end
            local rule = {item = name, on = true, food = not items.medicines[name] or nil}
            for k, v in pairs(items.medicines[name] or {}) do rule[k] = v end
            m.rules[#m.rules + 1] = rule
            say('Added ' .. name .. '. Change when it is used with //ap ui')
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
            local name, state = name_and_state(args, a2 == 'remove' and 3 or 2)
            local r = name ~= '' and pick(m.rules, name, function(x) return x.item end)
            if not r then return say('Not in your list. Add it with //ap ' .. (food and 'food add <name>' or 'med add <item>')) end
            if a2 == 'remove' then
                for i, x in ipairs(m.rules) do if x == r then table.remove(m.rules, i) break end end
                say('Removed ' .. r.item)
            else
                r.on = on_off(state, r.on)
                say(r.item .. (r.on and ' ON' or ' OFF'))
            end
        else
            if a2 ~= 'list' then m[switch] = on_off(a2, m[switch]) end
            local names = {}
            for _, r in ipairs(m.rules) do if (r.food or false) == food then names[#names + 1] = r.item .. (r.on and '' or ' (off)') end end
            say(word .. (m[switch] and ' ON' or ' OFF') .. ': ' .. (#names > 0 and table.concat(names, ', ') or 'none picked yet'))
        end
        save()
    end
    commands.medicine = commands.med
    commands.food = commands.med
    commands.cure = function(args, a2, cmd)
        local c, who = profile.magic.cures, profile.magic.who
        local n = tonumber(args[#args])
        if (a2 == 'hp' or a2 == 'danger') and n then c[a2 == 'hp' and 'hpp' or 'danger'] = n
        elseif a2 == 'group' then
            local a3 = args[3] and args[3]:lower()
            if a3 == 'hp' and n then c.group_hpp = n elseif a3 == 'over' and n then c.group_over = n elseif n then c.group, c.group_count = true, n else c.group = on_off(a3, c.group) end
        elseif a2 == 'over' and n then c.over = n
        elseif a2 == 'alliance' and n then c.ally_hpp = n
        elseif a2 == 'top' then
            if args[3] and args[3]:lower() == 'mp' and n then c.top_mpp = n elseif n then c.top, c.top_hpp = true, n else c.top = on_off(args[3] and args[3]:lower(), c.top) end
        elseif a2 == 'first' and args[3] then
            if args[3]:lower() == 'hp' and n then c.first_hpp = n
            else
                local had
                for i, v in ipairs(c.first) do if v:lower() == args[3]:lower() then had = i end end
                if had then table.remove(c.first, had) else c.first[#c.first + 1] = args[3] end
            end
        elseif a2 == 'use' and args[3] then
            local name, state = name_and_state(args, 3)
            local all = {}
            for _, kind in ipairs({spells.cures, spells.curagas}) do for x in pairs(kind) do all[#all + 1] = x end end
            table.sort(all)
            name = pick(all, name, function(x) return x end)
            if not name then return say('Use the name of a cure, like //ap cure use cure vi off') end
            local had
            for i, v in ipairs(c.skip) do if v == name then had = i end end
            local use = on_off(state, had ~= nil)
            if use and had then table.remove(c.skip, had) elseif not use and not had then c.skip[#c.skip + 1] = name end
        elseif a2 == 'who' and args[3] then
            local key = pick({'me', 'players', 'trusts', 'alliance'}, args[3], function(x) return x end)
            if not key then return say('Use me, players, trusts or alliance') end
            who[key] = on_off(args[4] and args[4]:lower(), who[key])
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' then return say('Type //ap help cure')
        else c.on = on_off(a2, c.on) end
        profile.magic = profiles.magic(profile.magic)
        c, who = profile.magic.cures, profile.magic.who
        local names = {}
        for _, k in ipairs({'me', 'players', 'trusts', 'alliance'}) do if who[k] then names[#names + 1] = k end end
        say(('Cures %s: below %d%% HP, in danger below %d%%. Curaga %s. For: %s'):format(c.on and 'ON' or 'OFF', c.hpp, c.danger,
            c.group and ('when %d are below %d%%'):format(c.group_count, c.group_hpp) or 'OFF', #names > 0 and table.concat(names, ', ') or 'nobody'))
        say(('Top up %s. Alliance below %d%%. First, below %d%%: %s. Not using: %s'):format(c.top and ('below %d%%, while MP is over %d%%'):format(c.top_hpp, c.top_mpp) or 'OFF', c.ally_hpp, c.first_hpp, #c.first > 0 and table.concat(c.first, ', ') or 'nobody', #c.skip > 0 and table.concat(c.skip, ', ') or 'none'))
        if c.on and not on then say('Auto is off. Cures start once you turn it on') end
        save()
    end
    commands.cures = commands.cure
    commands.heal = commands.cure
    local function heal_kind(args, a2, cmd) -- cura, waltz, blue
        local K, c = magic.heal.KINDS[cmd], profile.magic[cmd]
        local n, a3 = tonumber(args[#args]), args[3] and args[3]:lower()
        if (a2 == 'hp' or a2 == 'danger' or a2 == 'over') and n and K.single then c[a2 == 'hp' and 'hpp' or a2] = n
        elseif (a2 == 'hp' or a2 == 'over' or tonumber(a2)) and n and not K.single then c[a2 == 'hp' and 'group_hpp' or a2 == 'over' and 'group_over' or 'group_count'] = n
        elseif a2 == 'group' and K.single then
            if a3 == 'hp' and n then c.group_hpp = n elseif a3 == 'over' and n then c.group_over = n elseif n then c.group, c.group_count = true, n else c.group = on_off(a3, c.group) end
        elseif a2 == 'misery' and not K.single then c.misery = on_off(a3, c.misery)
        elseif a2 == 'use' and a3 then
            local name, state = name_and_state(args, 3)
            name = pick(magic.heal.names(cmd), name, function(x) return x end)
            if not name then return say('Use one of ' .. table.concat(magic.heal.names(cmd), ', ')) end
            local had
            for i, v in ipairs(c.skip) do if v == name then had = i end end
            local use = on_off(state, had ~= nil)
            if use and had then table.remove(c.skip, had) elseif not use and not had then c.skip[#c.skip + 1] = name end
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' then return say('Type //ap help ' .. cmd)
        else c.on = on_off(a2, c.on) end
        profile.magic = profiles.magic(profile.magic)
        c = profile.magic[cmd]
        local several = ('when %d near you are below %d%%'):format(c.group_count, c.group_hpp)
        say(('%s %s: %s. Not using: %s'):format(K.title, c.on and 'ON' or 'OFF', K.single and ('below %d%% HP, in danger below %d%%. For several: %s'):format(c.hpp, c.danger, c.group and several or 'OFF')
            or several .. (c.misery and ', only with Afflatus Misery' or ''), #c.skip > 0 and table.concat(c.skip, ', ') or 'none'))
        if c.on and not on then say('Auto is off. It starts once you turn it on') end
        save()
    end
    local function role_command(args, a2, cmd) -- songs, rolls, geomancy, runes, dispel
        local text, problem = magic.roles.command(magic.roles.COMMANDS[cmd], args, profile.magic, on_off, pick)
        if problem then return say(problem) end
        profile.magic = profiles.magic(profile.magic)
        for _, line in ipairs(magic.roles.about(profile.magic, magic.roles.COMMANDS[cmd])) do say(line) end
        if text then say(text) end
        save()
    end
    commands.default = function(args, a2, cmd)
        local what = a2 and a2 ~= 'all' and pick(profiles.RESETS, ({status = 'removal', priorities = 'order', cure = 'cures', buff = 'buffs', debuff = 'debuffs'})[a2] or a2, function(x) return x end)
        if not a2 or a2 ~= 'all' and not what then return say('Use //ap default cures, cura, waltz, blue, status, buffs, debuffs, songs, rolls, geo, order or all') end
        for _, x in ipairs(what and {what} or profiles.RESETS) do profiles.reset(profile, x) end
        say((what and a2 or 'Healing, status, buffs, debuffs, songs, rolls, geomancy and order') .. ' back to default. What you have picked stays')
        save()
    end
    commands.defaults = commands.default
    commands.status = function(args, a2, cmd)
        local r = profile.magic.removal
        local step = (a2 == 'high' or a2 == 'normal' or a2 == 'low') and a2
        if step and (not args[3] or args[3]:lower() == 'on' or args[3]:lower() == 'off') then r[step] = on_off(args[3] and args[3]:lower(), r[step])
        elseif step then
            local x = pick(r.list, table.concat(args, ' ', 3), function(v) return v.name end)
            if not x then return say('No such status effect. Type //ap status list') end
            x.level, x.on = step, true
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
            local name, state = name_and_state(args, a2 == 'first' and 3 or 2)
            local x = name ~= '' and pick(r.list, name, function(v) return v.name end)
            if not x then return say('No such status effect. Type //ap status list') end
            if a2 == 'first' then
                for i, v in ipairs(r.list) do if v == x then table.remove(r.list, i) break end end
                table.insert(r.list, 1, x)
            else x.on = on_off(state, x.on) end
        elseif a2 ~= 'list' then r.on = on_off(a2, r.on) end
        local names = {}
        for _, level in ipairs(magic.LEVELS) do
            local here = {}
            for _, x in ipairs(r.list) do if x.level == level then here[#here + 1] = x.name .. (x.on and '' or ' (off)') end end
            names[#names + 1] = level:upper() .. (r[level] and ' ' or ' (off) ') .. (#here > 0 and table.concat(here, ', ') or 'nothing')
        end
        say('Removing status effects ' .. (r.on and 'ON' or 'OFF') .. ': ' .. table.concat(names, ' > '))
        save()
    end
    commands.removal = commands.status
    commands.buff = function(args, a2, cmd)
        local b = profile.magic.buffs
        local all = {}
        for n in pairs(spells.buffs) do all[#all + 1] = n end
        table.sort(all)
        local function buff(text) -- its entry, added if it is new
            local name = text ~= '' and pick(all, text, function(x) return x end)
            if not name then say('No buff with that name. See the Buffs page in //ap ui') return end
            for _, x in ipairs(b.list) do if x.name == name then return x end end
            b.list[#b.list + 1] = {name = name, on = false}
            b.list = profiles.magic(profile.magic).buffs.list
            return b.list[#b.list]
        end
        if a2 == 'mp' and tonumber(args[3]) then b.mpp = tonumber(args[3])
        elseif a2 == 'gather' and tonumber(args[3]) then
            b.gather = math.max(1, math.min(6, math.floor(tonumber(args[3]))))
            say(('Protectra, Shellra, songs and rolls wait until %d of your party are close to you, for up to %d seconds'):format(b.gather, magic.GATHER_WAIT))
        elseif a2 == 'leave' then
            b.leave = on_off(args[3] and args[3]:lower(), b.leave ~= false)
            say('Leaving buffs to a job that does them better ' .. (b.leave and 'ON' or 'OFF') .. ': Protect to a PLD, Haste and Refresh to a RDM, Regen to a SCH, for up to ' .. magic.LEAVE_FOR .. ' seconds')
        elseif a2 == 'high' or a2 == 'normal' or a2 == 'low' then
            local word = args[3] and args[3]:lower()
            if not word or word == 'on' or word == 'off' then b[a2] = on_off(word, b[a2])
            else
                local x = buff(table.concat(args, ' ', 3))
                if not x then return end
                x.level, x.on = a2, true
            end
        elseif a2 == 'fight' or a2 == 'first' or a2 == 'accession' then
            local name, state = name_and_state(args, 3)
            local x = buff(name)
            if not x then return end
            if a2 == 'fight' then x.fight = on_off(state, x.fight == true) or nil
            elseif a2 == 'accession' then
                if not spells.buffs[x.name].accession then return say('Accession doesn\'t work on ' .. x.name) end
                x.accession = on_off(state, x.accession == true) or nil
            else
                for i, v in ipairs(b.list) do if v == x then table.remove(b.list, i) break end end
                table.insert(b.list, 1, x)
            end
        elseif a2 == 'who' then
            local x = #args > 3 and buff(table.concat(args, ' ', 3, #args - 1))
            if not x then return say('Use //ap buff who haste everyone') end
            if x.me == nil then return say(x.name .. ' is always cast on yourself') end
            local who = args[#args]
            if who:lower() == 'me' or who:lower() == 'everyone' then x[who:lower()] = not x[who:lower()]
            else
                local at
                for i, n in ipairs(x.names) do if n:lower() == who:lower() then at = i end end
                if at then table.remove(x.names, at) else x.names[#x.names + 1] = who end
            end
            x.on = true
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
            local name, state = name_and_state(args, 2)
            local x = buff(name)
            if not x then return end
            x.on = on_off(state, x.on)
        elseif a2 ~= 'list' then b.on = on_off(a2, b.on) end
        profile.magic = profiles.magic(profile.magic)
        b = profile.magic.buffs
        local names = {}
        for _, x in ipairs(b.list) do
            if x.on then
                local who = {}
                if x.me then who[1] = 'you' end
                if x.everyone then who[#who + 1] = 'everyone' end
                for _, n in ipairs(x.names or {}) do who[#who + 1] = n end
                names[#names + 1] = x.name .. (x.me ~= nil and ' (' .. (#who > 0 and table.concat(who, ', ') or 'nobody') .. ')' or '') .. (x.level ~= 'normal' and ' ' .. x.level or '') .. (x.fight and ' in fights' or '') .. (x.accession and ' with Accession' or '')
            end
        end
        say(('Buffs %s, down to %d%% MP: %s'):format(b.on and 'ON' or 'OFF', b.mpp, #names > 0 and table.concat(names, ', ') or 'none picked yet'))
        save()
    end
    commands.buffs = commands.buff
    commands.burst = function(args, a2, cmd)
        local burst = cmd:sub(1, 1) ~= 'd'
        local m = profile.magic
        local x = burst and m.burst or m.debuffs
        local n, a3 = tonumber(args[3]), args[3] and args[3]:lower()
        if a2 == 'mp' and n then x.mpp = n
        elseif burst and tonumber(a2) then x.count = tonumber(a2)
        elseif burst and a2 == 'debuffs' then x.debuffs = on_off(a3, x.debuffs)
        elseif not burst and a2 == 'hp' and n then x.hpp = n
        elseif not burst and (a2 == 'high' or a2 == 'normal' or a2 == 'low') then
            if not a3 or a3 == 'on' or a3 == 'off' then x[a2] = on_off(a3, x[a2])
            else
                local entry = pick(x.list, table.concat(args, ' ', 3), function(v) return v.name end)
                if not entry then return say('No debuff with that name. Type //ap debuff list') end
                entry.level, entry.on = a2, true
            end
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
            local name, state = name_and_state(args, a2 == 'first' and 3 or 2)
            local entry = name ~= '' and pick(x.list, name, function(v) return v.name end)
            local version
            for _, g in ipairs(burst and not entry and spells.nukes or {}) do
                local found = name ~= '' and pick(g.spells, name, function(v) return v end)
                if found and not version then
                    version = found
                    for _, v in ipairs(x.list) do if v.name == g.name then entry = v end end
                end
            end
            if not entry then return say('No ' .. (burst and 'burst' or 'debuff') .. ' with that name. Type //ap ' .. (burst and 'burst' or 'debuff') .. ' list') end
            if a2 == 'first' then
                for i, v in ipairs(x.list) do if v == entry then table.remove(x.list, i) break end end
                table.insert(x.list, 1, entry)
            elseif version then
                local skip = set(entry.skip)
                skip[version] = not on_off(state, not skip[version]) or nil
                entry.skip = {}
                for v in pairs(skip) do entry.skip[#entry.skip + 1] = v end
            else entry.on = on_off(state, entry.on) end
        elseif a2 ~= 'list' then x.on = on_off(a2, x.on) end
        profile.magic = profiles.magic(m)
        x = burst and profile.magic.burst or profile.magic.debuffs
        local names, others = {}, {}
        for _, v in ipairs(x.list) do
            if v.on then names[#names + 1] = v.name .. (burst and #v.skip > 0 and ' (not ' .. table.concat(v.skip, ', ') .. ')' or '')
            else others[#others + 1] = v.name end
        end
        local picked = #names > 0 and table.concat(names, ' > ') or 'none picked yet'
        if burst then say(('Magic bursts %s, up to %d per skillchain%s, down to %d%% MP: %s'):format(x.on and 'ON' or 'OFF', x.count, x.debuffs and ', debuffs first' or '', x.mpp, picked))
            local own = {}
            for i = 1, x.count do if x.each[i].mode ~= 'list' then own[#own + 1] = i end end
            if #own > 0 then say('Burst ' .. table.concat(own, ', ') .. ' picks its own spells instead. See Magic bursts in //ap ui') end
        else
            local steps = {}
            for _, level in ipairs(magic.LEVELS) do
                local here = {}
                for _, v in ipairs(x.list) do if v.on and v.level == level then here[#here + 1] = v.name end end
                if #here > 0 then steps[#steps + 1] = level:upper() .. (x[level] and ' ' or ' (off) ') .. table.concat(here, ', ') end
            end
            if #steps > 0 then picked = table.concat(steps, ' > ') end
            say(('Debuffs %s, on enemies above %d%% HP, down to %d%% MP: %s'):format(x.on and 'ON' or 'OFF', x.hpp, x.mpp, picked))
        end
        if a2 == 'list' then say('Others: ' .. table.concat(others, ', ')) end
        save()
    end
    commands.bursts = commands.burst
    commands.mb = commands.burst
    commands.debuff = commands.burst
    commands.debuffs = commands.burst
    commands.raise = function(args, a2, cmd)
        local r = profile.magic.raise
        local n, a3 = tonumber(args[3]), args[3] and args[3]:lower()
        if a2 == 'mp' and n then r.mpp = n
        elseif a2 == 'fight' then r.fight = on_off(a3, r.fight)
        elseif a2 == 'who' then
            local key = a3 and pick({'players', 'alliance'}, a3, function(x) return x end)
            if not key then return say('Use //ap raise who players or alliance') end
            r[key] = on_off(args[4] and args[4]:lower(), r[key])
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
            local text, state = name_and_state(args, 2)
            text = ({['1'] = 'Raise', ['2'] = 'Raise II', ['3'] = 'Raise III'})[text] or text
            local name = pick(spells.raises, text, function(x) return x end) or pick(spells.raises, 'raise ' .. text, function(x) return x end)
            if not name then return say('Use ' .. table.concat(spells.raises, ', ')) end
            local now_on = set(r.list)
            now_on[name] = on_off(state, now_on[name] == true) or nil
            r.list = {}
            for _, x in ipairs(spells.raises) do if now_on[x] then r.list[#r.list + 1] = x end end
        elseif a2 ~= 'list' then r.on = on_off(a2, r.on) end
        profile.magic = profiles.magic(profile.magic)
        r = profile.magic.raise
        local who = (r.players and 'party' or '') .. (r.players and r.alliance and ' and ' or '') .. (r.alliance and 'alliance' or '')
        say(('Raising %s: %s. For: %s, %s, down to %d%% MP'):format(r.on and 'ON' or 'OFF', #r.list > 0 and table.concat(r.list, ' > ') or 'no spell picked',
            who ~= '' and who or 'nobody', r.fight and 'also in fights' or 'only after fights', r.mpp))
        save()
    end
    commands.helper = function(args, a2, cmd)
        if (a2 == 'martyr' or a2 == 'devotion') and (tonumber(args[3]) or args[3] and args[3]:lower() == 'who' and args[4]) then
            local h = profile.magic.helpers
            if tonumber(args[3]) then h[a2] = tonumber(args[3])
            else
                local at
                for i, n in ipairs(h.devotion_to) do if n:lower() == args[4]:lower() then at = i end end
                if at then table.remove(h.devotion_to, at) else h.devotion_to[#h.devotion_to + 1] = args[4] end
            end
            profile.magic = profiles.magic(profile.magic)
            h = profile.magic.helpers
            say(('Martyr below %d%% HP. Devotion below %d%% MP, for %s'):format(h.martyr, h.devotion, #h.devotion_to > 0 and table.concat(h.devotion_to, ', ') or 'anyone in your party'))
        else
            local h = profile.magic.helpers
            local names, set_now = {}, set(h.list)
            for n in pairs(spells.helpers) do names[#names + 1] = n end
            table.sort(names)
            if not a2 or a2 == 'on' or a2 == 'off' then h.on = on_off(a2, h.on)
            elseif a2 ~= 'list' then
                local text, state = name_and_state(args, 2)
                local name = pick(names, text, function(x) return x end)
                if not name then return say('Use ' .. table.concat(names, ', ')) end
                set_now[name] = on_off(state, set_now[name] == true) or nil
                h.list = json.list({})
                for _, n in ipairs(names) do if set_now[n] then h.list[#h.list + 1] = n end end
            end
            say('Helping abilities ' .. (h.on and 'ON' or 'OFF') .. ': ' .. (#h.list > 0 and table.concat(h.list, ', ') or 'none picked yet'))
        end
        save()
    end
    commands.helpers = commands.helper
    commands.order = function(args, a2, cmd)
        if a2 then
            local order, named = {}, {}
            for i = 2, #args do
                local g = pick(profiles.GROUPS, ({high = 'buffs_high', normal = 'buffs', low = 'buffs_low'})[args[i]:lower()] or args[i], function(x) return x end)
                if not g then return say('Use ' .. table.concat(profiles.GROUPS, ', ')) end
                order[#order + 1], named[g] = g, true
            end
            for _, g in ipairs(profile.priority.order) do if not named[g] then order[#order + 1] = g end end
            profile.priority = profiles.priority({order = order, hold = profile.priority.hold, abilities = profile.priority.abilities, combat = profile.priority.combat})
        end
        say('Order: ' .. table.concat(profile.priority.order, ' > ') .. '. Medicine for Doom always comes first')
        save()
    end
    commands.hold = function(args, a2, cmd)
        local hold = profile.priority.hold
        if a2 and a2 ~= 'list' then
            local what = #args > 2 and pick(profiles.STOPS, args[#args], function(x) return x end)
            local names = {}
            for n in pairs(items.status) do names[#names + 1] = n end
            table.sort(names)
            local hpp = a2 == 'hp' and tonumber(args[3])
            local when = hpp and 'HP' or pick(names, table.concat(args, ' ', 2, #args - 1), function(x) return x end)
            if not what or not when then return say('Use //ap hold doom weaponskills, or //ap hold hp 30 abilities') end
            local rule, at
            for i, h in ipairs(hold) do if h.when == when then rule, at = h, i end end
            if not rule then
                rule, at = {when = when, stop = {}}, #hold + 1
                hold[at] = rule
            end
            local same = not hpp or rule.hpp == hpp
            rule.hpp = hpp or nil
            local had
            for i, x in ipairs(rule.stop) do if x == what then had = i end end
            if had and same then table.remove(rule.stop, had) elseif not had then rule.stop[#rule.stop + 1] = what end
            if #rule.stop == 0 then table.remove(hold, at) end
            profile.priority = profiles.priority(profile.priority)
        end
        for _, h in ipairs(profile.priority.hold) do
            say('While ' .. (h.hpp and 'HP is below ' .. h.hpp .. '%' or 'you have ' .. h.when) .. ', hold ' .. table.concat(h.stop, ', '))
        end
        if #profile.priority.hold == 0 then say('Nothing is held back') end
        save()
    end
    commands.run = function(args, a2, cmd)
        local new = {}
        for k, v in pairs(profile.move) do new[k] = v end
        if cmd == 'back' then
            if not tonumber(a2) then return say('Use //ap back <yalms>, 0 for never') end
            new.near = tonumber(a2)
            if new.near > 0 then new.close = false end
        elseif cmd == 'side' then new.side = a2
        elseif cmd == 'face' then new.face = on_off(a2, new.face)
        elseif cmd == 'fight' and a2 == 'wait' then
            if not tonumber(args[3]) then return say('Use //ap fight wait <seconds>, from 0 to 10') end
            new.wait = tonumber(args[3])
        elseif cmd == 'fight' then new.engage, new.assist = a2, a2 == 'assist' and args[3] or new.assist
        elseif cmd == 'range' then
            if not tonumber(a2) then return say('Use //ap range <yalms>, from 1 to 30') end
            new.range = tonumber(a2)
        elseif a2 == 'close' then new.run, new.close = true, true
        elseif tonumber(a2) then new.run, new.close, new.far = true, false, tonumber(a2)
        else new.run = on_off(a2, new.run) end
        local v = profiles.extras({move = new}, known).move
        if cmd == 'side' and v.side ~= a2 then return say('Use //ap side any, front, behind, left or right') end
        if cmd == 'fight' and a2 ~= 'wait' and v.engage ~= a2 then return say('Use //ap fight off, target, party, assist <name>, list or any') end
        if v.engage == 'assist' and v.assist == '' then return say('Use //ap fight assist <name>') end
        profile.move = v
        if not profile.priority.combat then say('Combat is switched off. Type //ap combat on to use this') end
        say(('Run to enemy %s (%s), stand: %s, face enemy %s, attack: %s within %s yalms after %s seconds'):format(v.run and 'ON' or 'OFF',
            v.close and 'close enough to hit' or 'stop at ' .. v.far .. ' yalms' .. (v.near > 0 and ', back away under ' .. v.near or ''), v.side, v.face and 'ON' or 'OFF', v.engage == 'assist' and 'assist ' .. v.assist or v.engage, v.range, v.wait))
        save()
    end
    commands.chase = commands.run
    commands.back = commands.run
    commands.side = commands.run
    commands.face = commands.run
    commands.fight = commands.run
    commands.range = commands.run
    commands.pull = function(args, a2, cmd)
        local v, text = profile.move.pull, table.concat(args, ' ', 3)
        local function named()
            if text:lower() == 'ranged' or text:lower() == 'ra' then return pulling.RANGED end
            local hit
            for name in pairs(pulling.moves) do
                if name:lower() == text:lower() then return name end
                if not hit and name:lower():sub(1, #text) == text:lower() then hit = name end
            end
            return hit
        end
        if a2 == 'add' or a2 == 'first' then
            local name = text ~= '' and named()
            if not name then return say('No ability or spell for an enemy is called ' .. text) end
            local list = a2 == 'first' and {name} or {}
            for _, n in ipairs(v.with) do if n ~= name then list[#list + 1] = n end end
            if a2 == 'add' then list[#list + 1] = name end
            if #list > profiles.MAX_PULLS then return say('Your pull list is full. Remove one first') end
            v.with = list
            v.on = true
        elseif a2 == 'remove' then
            local n = text ~= '' and pick(v.with, text, function(x) return x end)
            if not n then return say('Not on your pull list') end
            for i, x in ipairs(v.with) do if x == n then table.remove(v.with, i) break end end
        elseif a2 == 'clear' then
            for i = #v.with, 1, -1 do v.with[i] = nil end
        elseif a2 == 'on' or a2 == 'off' or not a2 then v.on = on_off(a2, v.on)
        elseif a2 ~= 'list' then return say('Use //ap pull on, off, add, first, remove, clear or list') end
        profile.move.pull = profiles.extras({move = {pull = v}}, known).move.pull
        v = profile.move.pull
        say(('Pull %s with: %s'):format(v.on and 'ON' or 'OFF', #v.with > 0 and table.concat(v.with, ', ') or 'nothing yet, like //ap pull add provoke'))
        local e = profile.move.engage
        if v.on and e ~= 'target' and e ~= 'list' and e ~= 'any' then say('It only pulls when AutoPilot starts fights, like //ap fight any') end
        save()
    end
    commands.camp = function(args, a2, cmd)
        local v = profile.move
        if a2 == 'here' then
            if not camp_here() then return say('Not now, try again in a moment') end
            v.camp = true
        elseif a2 == 'back' then v.camp_back = on_off(args[3] and args[3]:lower(), v.camp_back)
        elseif tonumber(a2) then
            local new = {}
            for k, x in pairs(v) do new[k] = x end
            new.camp, new.camp_range = true, tonumber(a2)
            v = profiles.extras({move = new}, known).move
            profile.move = v
        elseif a2 and a2 ~= 'on' and a2 ~= 'off' then return say('Use //ap camp on, off, here, back or a number of yalms')
        else v.camp = on_off(a2, v.camp) end
        say(('Stay near camp %s (within %s yalms), walk back after each fight %s'):format(v.camp and 'ON' or 'OFF', v.camp_range, v.camp_back and 'ON' or 'OFF'))
        if v.camp and (v.engage == 'off' or v.engage == 'target') then say('It only matters when AutoPilot picks enemies, like //ap fight any') end
        save()
    end
    commands.enemy = function(args, a2, cmd)
        local list, text = profile.move.enemies, table.concat(args, ' ', 3)
        local t = windower.ffxi.get_mob_by_target('t')
        if t and t.spawn_type ~= 16 then t = nil end
        if a2 == 'add' or a2 == 'never' or a2 == 'id' then
            local mob = a2 ~= 'id' and text ~= '' and text or t and (a2 == 'id' and t.id or t.name)
            if not mob then return say('Target an enemy first, or type its name or ID') end
            local new, key = {}, tostring(mob):lower()
            for _, e in ipairs(list) do if e.mob:lower() ~= key then new[#new + 1] = e end end
            new[#new + 1] = {mob = mob, name = t and tostring(t.id) == key and t.name or nil, never = a2 == 'never'}
            local v = {}
            for k, x in pairs(profile.move) do v[k] = x end
            v.enemies = new
            v = profiles.extras({move = v}, known).move
            if #v.enemies < #new then return say(#new > profiles.MAX_ENEMIES and 'Your enemy list is full' or 'That is not a name or an ID') end
            profile.move = v
        elseif a2 == 'remove' then
            local e = text ~= '' and pick(list, text, function(x) return x.mob end)
            if not e then return say('Not on your enemy list') end
            for i, x in ipairs(list) do if x == e then table.remove(list, i) break end end
        elseif a2 == 'clear' then
            for i = #list, 1, -1 do list[i] = nil end
        elseif a2 and a2 ~= 'list' then return say('Use //ap enemy add, id, never, remove, clear or list') end
        local yes, no = {}, {}
        for _, e in ipairs(profile.move.enemies) do
            local to = e.never and no or yes
            to[#to + 1] = e.name and e.name .. ' ' .. e.mob or e.mob
        end
        say('Attack: ' .. (#yes > 0 and table.concat(yes, ', ') or 'none picked') .. (#no > 0 and '. Never: ' .. table.concat(no, ', ') or ''))
        if #yes > 0 and profile.move.engage ~= 'list' and profile.move.engage ~= 'any' then say('To attack only these, use //ap fight list') end
        save()
    end
    commands.enemies = commands.enemy
    commands.react = function(args, a2, cmd)
        local r, text = profile.react, table.concat(args, ' ', 3)
        if a2 == 'stun' or a2 == 'turn' or a2 == 'either' then
            if text == '' then return say('Which move? Like //ap react ' .. a2 .. ' mortal ray') end
            if not is_move(text) then return say('No enemy move or spell is called ' .. text) end
            local rules = {{move = text, act = a2}}
            for _, x in ipairs(r.rules) do if x.enemy or x.move:lower() ~= text:lower() then rules[#rules + 1] = x end end
            if #rules > profiles.MAX_RULES then return say('Your list is full. Remove one first') end
            profile.react = profiles.react({on = r.on, ws = r.ws, rules = rules})
        elseif a2 == 'remove' then
            local x = text ~= '' and pick(r.rules, text, function(y) return y.move end)
            if not x then return say('That move is not on your list') end
            for i, y in ipairs(r.rules) do if x == y then table.remove(r.rules, i) break end end
        elseif a2 == 'ws' then r.ws = on_off(args[3] and args[3]:lower(), r.ws)
        elseif not a2 or a2 == 'on' or a2 == 'off' then r.on = on_off(a2, r.on)
        elseif a2 ~= 'list' then return say('Use //ap react on, off, stun, turn, either, remove, ws or list') end
        local names, how = {}, {stun = 'stun ', turn = 'turn away from ', either = 'stun or turn away from '}
        for _, x in ipairs(profile.react.rules) do names[#names + 1] = how[x.act] .. x.move .. (x.enemy and ' by ' .. x.enemy or '') .. (x.on and '' or ' (off)') end
        say('Reactions ' .. (profile.react.on and 'ON' or 'OFF') .. (profile.react.ws and ', weaponskills too' or '') .. ': ' .. (#names > 0 and table.concat(names, ', ') or 'no moves picked yet'))
        save()
    end
    commands.reactions = commands.react
    commands.heallog = function(args, a2, cmd)
        settings.heal_log = on_off(a2, settings.heal_log)
        switches.save()
        return say('Heal log ' .. (settings.heal_log and 'ON, in data/heals.tsv' or 'OFF'))
    end
    commands.log = function(args, a2, cmd)
        settings.debuff_log = on_off(a2, settings.debuff_log)
        switches.save()
        return say('Debuff log ' .. (settings.debuff_log and 'ON, in data/debuffs.tsv' or 'OFF'))
    end
    commands.zone = function(args, a2, cmd)
        profile.zone_off = on_off(a2, profile.zone_off ~= false)
        say(profile.zone_off and 'Auto turns off when you zone' or 'Auto stays on when you zone')
        save()
    end
    commands.lowhp = function(args, a2, cmd)
        profile.low_hp.on = on_off(a2, profile.low_hp.on)
        say('Safer gear when hurt ' .. (profile.low_hp.on and 'ON' or 'OFF'))
        save()
    end
    commands.overlay = function(args, a2, cmd)
        if set_overlay(a2, args[3] and args[3]:lower()) then return end
        return say('Unknown command. Type //ap help')
    end
    commands.reload = function(args, a2, cmd)
        load_profile()
        return say(profile and ('Profile ' .. profile_name .. ' loaded') or 'No profile loaded')
    end

    function handle(args)
        local cmd = args[1] and args[1]:lower():gsub('^[-/]+', '') or 'help' -- so -help and --help work too
        if cmd == '' or cmd == '?' or cmd == 'h' then cmd = 'help' end
        local a2 = args[2] and args[2]:lower()
        local f = early[cmd]
        if f and f(args, a2, cmd) ~= false then return end
        if pass_on(cmd, args) then return end
        if not profile then load_profile() end
        if not profile then return say('Log in first') end
        f = commands[cmd] or magic.heal.KINDS[cmd] and heal_kind or magic.roles.COMMANDS[cmd] and role_command
        if not f then return say('Unknown command. Type //ap help') end
        return f(args, a2, cmd)
    end
end

windower.register_event('addon command', function(...) handle({...}) end)

-- Something typed with // that no addon answers to. The displays' own commands end up here, and //gs.
windower.register_event('unhandled command', function(name, ...)
    if name and name:lower() == 'fisher' then -- the separate fisher addon's commands, now that it is built in
        local args = {...}
        local what, rest = (args[1] or ''):lower(), table.concat(args, ' ', 2)
        if what == 'start' or what == 'on' then
            if tonumber(args[2]) then fish_command('limit', {'fish', 'limit', args[2]}) end
            fish_command('on', {'fish', 'on'})
        elseif what == 'stop' or what == 'off' then fish_command('off', {'fish', 'off'})
        elseif what == 'add' and rest ~= '' then -- it took fish and bait alike
            local bait = not fishing.find(catches, 'fish', rest) and fishing.find(catches, 'bait', rest)
            for _, n in ipairs(bait and fish_choices() and fish_picks.bait or {}) do -- //ap fish bait takes it off again
                if n == bait then say(bait .. ' is already on your bait list') return true end
            end
            fish_command(bait and 'bait' or 'add', {'fish', bait and 'bait' or 'add', rest})
        elseif what == 'remove' or what == 'list' or what == 'trace' then fish_command(what, {'fish', what, rest})
        elseif what == 'fatigue' then if fish_choices() then say(fishing.fatigue_line(fish_day)) end
        else say('Fishing is part of AutoPilot now: //fisher start [how many], stop, add, remove, list, fatigue, or //ap fish') end
        return true
    end
    if name and (displays.command(name, ...) or gearswap.command(name, ...)) then return true end
end)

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

local for_sale -- names and numbers of what the auction house takes, made when the page first asks
local web_routes = {
    ['GET /examples.js'] = page_file('examples.js', 'js'),
    ['GET /'] = page_file('index.html', 'html'),
    ['GET /data.js'] = page_file('data.js', 'js'),
    ['GET /state'] = function()
        page_seen = os.clock()
        return 200, 'txt', data and view.message(data) or ''
    end,
    ['POST /bye'] = function() -- the page is closing. If another is open, it asks for news within a second
        page_seen = nil
        return 200, 'txt', 'OK'
    end,
    ['GET /profile'] = function()
        if not profile then return 404, 'txt', 'Log in first' end
        return 200, 'json', export_text()
    end,
    ['POST /profile'] = function(body)
        if not profile then return 400, 'txt', 'Log in first' end
        local ok, message = import_text(body)
        return ok and 200 or 400, 'txt', message
    end,
    ['POST /camp'] = function()
        if not profile or not camp_here() then return 400, 'txt', 'Log in first' end
        return 200, 'txt', 'OK'
    end,
    ['POST /overlay'] = function(body)
        local what, state = body:match('^(%l+) ?(%l*)$')
        if not set_overlay(what, state ~= '' and state or nil, true) then return 400, 'txt', 'Unknown overlay setting' end
        return 200, 'txt', 'OK'
    end,
    ['GET /fishing'] = function()
        local choices, problem = fish_choices()
        if not choices then return 200, 'json', json.encode({problem = problem}) end
        return 200, 'json', json.encode({choices = choices, fish = catches.fish, other = catches.other, bait = catches.bait, rev = fish_rev, max = fishing.MAX, bar = rod.bar, bite = rod.numbers})
    end,
    ['POST /fishlog'] = function(body) -- "name<tab>bytes" of what the page has already, or nothing
        local choices, problem = fish_choices()
        if not choices then return 400, 'txt', problem end
        local name, from = body:match('^(%a+)\t(%d+)$')
        return 200, 'txt', fishing.log.read(fish_owner, name == fish_owner and tonumber(from) or nil)
    end,
    ['POST /fishmarket'] = function(body) -- 'read', 'stop', or nothing to only look
        return 200, 'json', json.encode(require('lib/fishmarket').state(body, catches, res.items))
    end,
    ['POST /craftmarket'] = function(body) -- a craft and a part of it, and 'read' or 'stop', or nothing to only look
        return 200, 'json', json.encode(require('lib/craftmarket').state(body, windower.ffxi.get_player(), windower.ffxi.get_key_items(), res))
    end,
    ['GET /trends'] = function()
        local maker = require('lib/craftmarket').maker
        return 200, 'json', json.encode(require('lib/trend').state(res.items, function(id) return catches.by_id[id] and 'fishing' or maker(id) end))
    end,
    ['POST /pricehistory'] = function(body) return 200, 'json', json.encode(require('lib/trend').history(tonumber(body), res.items)) end, -- body: the number of an item
    ['GET /contest'] = function() -- the Fish Ranking contest, once Chenon told you
        return 200, 'json', json.encode(fishing.contest.state(res.bags))
    end,
    ['POST /journal'] = function(body) return 200, 'json', require('lib/journal').page(body) end, -- your missions and quests. body: the answer the page has already
    ['GET /besieged'] = function() return 200, 'json', json.encode(require('lib/besieged').state()) end,
    ['POST /besieged'] = function(body) -- 'on' or 'off', for the lines in chat
        if body ~= 'on' and body ~= 'off' then return 400, 'text', 'on or off' end
        require('lib/besieged').quiet(body == 'off')
        return 200, 'json', json.encode(require('lib/besieged').state())
    end,
    ['GET /duties'] = function() -- your assaults, and what was found in Limbus
        local d = displays.find('limbus')
        local limbus = {on = d.on == true}
        if d.on then
            d.env.read_again()
            limbus.here, limbus.finds, limbus.others = d.env.here(), json.list(d.env.known()), d.env.others()
        end
        return 200, 'json', json.encode({assaults = require('lib/assault').state(), limbus = limbus})
    end,
    ['GET /bait'] = function() -- what you have with you, for the Fishing page
        local items, names = windower.ffxi.get_items(), {}
        for _, n in ipairs(catches.bait) do names[catches.ids[n]] = n end
        return 200, 'json', json.encode(json.list(items and fisher.carried(items, names) or {}))
    end,
    ['POST /fishing'] = function(body)
        local choices, problem = fish_choices()
        if not choices then return 400, 'txt', problem end
        local raw, err = json.decode(body)
        if type(raw) ~= 'table' then return 400, 'txt', err or 'Not a list' end
        pick_fish(raw)
        return 200, 'txt', 'OK'
    end,
    ['POST /items'] = function(body) -- names, one on each line. Answers with the numbers of those you can sell
        for_sale = for_sale or auction.index(res.items)
        return 200, 'json', json.encode(auction.find(for_sale, body))
    end,
    ['POST /fish'] = function(body)
        if body ~= 'on' then
            fisher.stop(rod)
            return 200, 'txt', 'OK'
        end
        local problem = start_fishing()
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['GET /lists'] = function() -- the Selling and Party invites pages
        return 200, 'json', json.encode(lists.state(displays, res.items, windower.ffxi.get_items(0)))
    end,
    ['POST /sell-find'] = function(body) return 200, 'json', json.encode(lists.search(res.items, body)) end,
    ['POST /sell'] = function(body)
        local raw, err = json.decode(body)
        local problem = type(raw) ~= 'table' and (err or 'Not a change') or lists.sell(displays, res.items, raw)
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['POST /join'] = function(body)
        local raw, err = json.decode(body)
        local problem = type(raw) ~= 'table' and (err or 'Not a change') or lists.join(displays, raw)
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['POST /treasure-find'] = function(body) return 200, 'json', json.encode(lists.search(res.items, body, true)) end,
    ['POST /treasure'] = function(body)
        local raw, err = json.decode(body)
        local problem = type(raw) ~= 'table' and (err or 'Not a change') or require('lib/treasure').change(res.items, raw)
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['GET /tools'] = function() return 200, 'json', json.encode(require('lib/options').state()) end, -- the choices of each display and tool
    ['POST /tool'] = function(body)
        local raw, err = json.decode(body)
        local problem = type(raw) ~= 'table' and (err or 'Not a change') or require('lib/options').change(raw)
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['POST /tool-press'] = function(body)
        local raw, err = json.decode(body)
        if type(raw) ~= 'table' then return 400, 'txt', err or 'Not a button' end
        local said, problem = require('lib/options').press(raw)
        if type(said) == 'function' then -- it asks a website, so the page waits and the game doesn't
            local till = os.clock() + 8
            return function()
                local text = said() or os.clock() > till and 'The site is slow to answer. Try again in a moment'
                if text then return 200, 'txt', text end
            end
        end
        return said and 200 or 400, 'txt', said or problem
    end,
    ['POST /ask'] = function(body) -- the Find items page
        local raw, err = json.decode(body)
        if type(raw) ~= 'table' then return 400, 'txt', err or 'Not a question' end
        local answer, problem = require('lib/finder').ask(raw, res)
        return answer and 200 or 400, answer and 'json' or 'txt', answer and json.encode(answer) or problem
    end,
    ['POST /use'] = function(body)
        local raw, err = json.decode(body)
        local problem = type(raw) ~= 'table' and (err or 'Not a change') or require('lib/finder').use(raw, res)
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['POST /logbook'] = function(body) -- the Logs page
        local answer, problem = require('lib/logbook').page(body)
        return answer and 200 or 400, answer and 'json' or 'txt', answer and json.encode(answer) or problem
    end,
    ['GET /fit'] = function() return 200, 'json', json.encode(require('lib/gearfit').state()) end, -- the Gear page
    ['POST /fit'] = function(body)
        local problem
        if body == 'export' then problem = require('lib/gearfit').export(say)
        elseif body:match('^use %a%a%a$') then problem = require('lib/gearfit').use(body:sub(5), say)
        elseif body:find('^undo ') then problem = require('lib/gearfit').undo(body:match('^undo (%a%a%a)$') or '', say)
        elseif body:find('^best ') then problem = require('lib/gearfit').start(body:match('^best (%a%a%a)$'), nil, nil, true)
        else problem = require('lib/gearfit').start(body ~= 'all' and body or nil) end
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['POST /show'] = function(body) -- like "gear on"
        local key, state = body:match('^(%l+) (%l+)$')
        if key == 'gearswap' and (state == 'on' or state == 'off') then
            gearswap_command(state)
            return 200, 'txt', 'OK'
        end
        if key == 'callout' and (state == 'on' or state == 'off') then
            say(require('lib/callout').command({'callout', state}, settings, res, switches.save))
            return 200, 'txt', 'OK'
        end
        if not key or state ~= 'on' and state ~= 'off' or not show_display(key, state) then return 400, 'txt', 'No such display' end
        return 200, 'txt', 'OK'
    end,
    ['POST /auto'] = function(body)
        if not profile then return 400, 'txt', 'Log in first' end
        set_on(body == 'on')
        return 200, 'txt', 'OK'
    end,
}

require('lib/options').setup({settings = settings, save = function() switches.save() end, gear = gear, run = function(...) handle({...}) end, tracing = function() return rod.trace ~= nil end})
windower.register_event('login', function() require('lib/keys').sync(settings) end)
windower.register_event('load', function()
    require('lib/keys').sync(settings)
    web.start(require('socket'), settings.web_port, web_routes)
    local last = windower.packets.last_incoming(0x076) -- what your party has on right now
    if last then status.packet(last) end
    local member = windower.packets.last_incoming(0x0DD) -- the job of whoever the game told about last
    if member then status.member(member, res.jobs) end
    if windower.ffxi.get_player() then load_profile() end
    windower.send_command('wait 1;gs c autopilot') -- ask GearSwap for its current modes
end)

-- Read from the packet itself: the battle log display hides these from the game's own event.
local function action_message(data)
    local function number(at, size)
        local n = 0
        for i = at + size - 1, at, -1 do n = n * 256 + data:byte(i) end
        return n
    end
    local target, message, param = number(0x09, 4), number(0x19, 2) % 32768, number(0x0D, 4)
    local me = windower.ffxi.get_player()
    if casting and me and number(0x05, 4) == me.id then cast_held(message, os.clock()) end
    -- Out of range, out of sight or too far away, about the one we just tried to waltz.
    if attempt and attempt.waltz and me and number(0x05, 4) == me.id and target == attempt.waltz.id and (message == 4 or message == 5 or message == 78 or message == 154 or message == 217 or message == 328) then attempt.told = true end
    if me and target == me.id then
        local up = fishing.skill_up(message, param, number(0x11, 4), rod.fight and rod.fight.what)
        if up then
            if fish_choices() then fishing.keep({kind = 'skill', what = up.what, detail = up.amount, bait = rod.cast and rod.cast.bait, hand = not rod.on}, catches, res) end
            note(('Fishing skill +%.1f'):format(up.amount / 10))
        end
    end
    status.message(target, message, param, os.clock())
    track.message(target, message, param, os.clock(), res, who)
    if settings.heal_log and me then require('lib/heallog').message(target, message, track.party_hp(me), me.main_job .. '/' .. (me.sub_job or ''), me.vitals.mpp) end
    if message == 6 or message == 20 or message == 97 then status.forget(target) hunter[target] = nil end -- it died, and its number is used again
end

windower.register_event('incoming chunk', function(id, data, _, injected)
    if id == 0x076 then status.packet(data)
    elseif id == 0x0DD then status.member(data, res.jobs)
    elseif id == 0x063 then magic.roles.timers(data, os.time())
    elseif id == 0x056 and not injected then -- your quest log
        require('lib/assault').incoming(data, say)
        require('lib/journal').incoming(data)
    elseif id == 0x05E and not injected then require('lib/besieged').incoming(data, say) -- the map of the regions
    elseif id == 0x029 and not injected then action_message(data) end
    local changed = fisher.incoming(rod, id, data)
    local news = fishing.contest.incoming(id, data, res.items) -- what Chenon says about Fish Ranking
    if news then say(news) end
    return changed
end)

windower.register_event('incoming text', function(text) fisher.heard(rod, text) end) -- why a fish got away

windower.register_event('outgoing chunk', function(id, data, _, injected)
    fisher.outgoing(rod, id, data, injected)
    if not injected then follow.outgoing(id) end
end)

-- Your characters in other game windows: one walked into a zone line, or asks to be followed.
windower.register_event('ipc message', function(msg)
    local text = follow.ipc(msg, os.clock())
    if text then say(text) end
end)

windower.register_event('job change', function()
    fisher.stop(rod, 'you changed job')
    set_on(false)
    require('lib/pact').stop()
    profile, casting, powers, magic.seen, speed = nil, nil, {}, {}, {}
    magic.roles.clear()
    gear.linked, gear.before_low, gear.more = false, nil, nil
    windower.send_command('wait 4;gs c autopilot') -- a new support job doesn't start the job file again, so ask for its modes
end)

windower.register_event('zone change', function()
    fisher.stop(rod, 'you zoned')
    require('lib/pact').stop()
    chains = {}
    busy_until, busy_text = os.clock() + 5, 'Zoning'
    backoff, fails, attempt, trust_fails, fighting, left, leaving = {}, {}, nil, 0, nil, nil, nil
    camp, homeward, unreachable, pulling.pulled, pulling.to = nil, nil, {}, nil, nil
    casting, refused_casts = nil, 0
    status.clear()
    track.clear()
    turned = nil
    hunter = {}
    follow.zoned()
    stop_running()
    if profile and profile.zone_off ~= false then set_on(false, 'you zoned') end
end)

windower.register_event('logout', function()
    fisher.stop(rod, 'you logged out')
    fishing.new_session() -- the next character has its own
    follow.stop()
    require('lib/pact').stop()
    set_on(false)
    displays.stop_all()
    profile, data, chains, hunter = nil, nil, {}, {}
    box:hide()
    placing = false
    track.clear()
    draw_boxes()
end)

windower.register_event('unload', function()
    require('lib/keys').stop()
    fisher.stop(rod)
    displays.stop_all()
    gearswap.stop()
    follow.stop()
    stop_running()
    web.stop()
end)
