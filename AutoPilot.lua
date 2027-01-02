-- AutoPilot. Copyright 2026 teejay614. Free software under the GNU General Public License, version 3 or later: see LICENSE.
-- The fishing is a changed version of fisher by Seth VanHeulen: see lib/fisher.lua.

_addon.name = 'AutoPilot'
_addon.author = 'teejay614'
_addon.version = '0.88.1'
_addon.commands = {'autopilot', 'ap'}

local config = require('config')
require('lib/logbook') -- first, so it sees everything the others say and send
require('lib/yours') -- and this, so it knows what they type from what you do
local texts = require('lib/curtain').over(require('texts')) -- its boxes go away while a game window is open
local res = require('resources')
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
local snapshot = require('lib/snapshot')
local landed = require('lib/landed')
local acting = require('lib/acting')

-- Before config.load makes those files: is this somebody new?
require('lib/parts').look(windower.file_exists(windower.addon_path .. 'data/settings.xml') or windower.file_exists(windower.addon_path .. 'data/switches.xml'))
local settings = config.load({
    web_port = 2630,  -- the browser page; each extra game window uses the next number
    overlay = 'full', -- full, small, timers or off
    box_shows = '', -- what you ticked for the main box, like list,chain. Empty goes by overlay: see lib/mainbox.lua
    box_history = 5, -- how many recent actions the main box shows, 3 to 15, once you tick them: see lib/history.lua
    fight_shape = 'wide', -- the fight window: a wide strip for on top of your chat, a tall box, or a small one. See lib/fightbox.lua
    chain_stays = 5, -- seconds the skillchain beside the small one stays after it is over, 0 to 60
    one_list = false, -- the main box shows what is on since 0.9, so the box that only did that was switched off once
    gear_shown = false, -- the equipment display starts on since 0.9, so it was switched on once
    gearswap = true, -- run the GearSwap in gearswap/ instead of the separate addon
    callout = false, -- say in party chat when you get an ailment: see lib/callout.lua
    callout_list = require('lib/callout').DEFAULT,
    auto_posts = true, -- false holds back everything it says in party chat by itself: see lib/posts.lua
    callout_stun = '', -- the enemy moves it asks for Stun on, like big scissors,mega scissors
    gearswap_first = false, -- it starts on since 0.10, so it was switched on once
    stop_silmaril = true, -- tell Silmaril to stop acting when AutoPilot starts
    replace_addons = true, -- turn off the addons AutoPilot does the work of: see lib/replaced.lua
    took_displays = false, -- the displays you had as addons were switched on here, once
    took_battlemod = false, -- and battlemod, which came later
    took_tools = false, -- and the tools, which came after that
    took_treasury = false, -- and Treasury, the last one
    area_told = false, -- it said how to stop area weaponskills, the first time it used one by itself
    box = {pos = {x = 20, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    -- The wide fight window. It starts on top of your chat, and stays where you drag it.
    fight_gear = true, fight_equipment = true, -- what GearSwap has on and your stats, and the equipment display, in the wide one
    fight_taken = true, fight_heals = true, -- who takes the most damage, and who heals the most, in the fight window
    strip_before = '', strip_tidy = '', -- where the boxes were before //ap overlay arrange, to go back, and where that put them
    fight_now = false, -- with each card on its own: what you are doing on the first line, in place of your own card
    fight_points = false, fight_buffs = false, -- with each card on its own: your points on the first line, and a card with your party's buffs
    fight_low = false, -- what you are running low on at the bottom of the Damage card, in place of its own box
    fight_same = false, -- each of them as wide and as high as the others
    fight_apart = false, strip_places = '', -- each box of the wide one on its own, to drag, and where each is
    strip_gear = false, -- it got wider for those, and moved left for that, once
    strip_boxed = false, -- it got a bit higher with a box around each part, and moved up for that, once
    small_box = {pos = require('lib/smallbox').start(windower.get_windower_settings()), text = {font = 'Consolas', size = 10}, bg = {alpha = 170}, padding = 6, flags = {draggable = true}},
    chain_box = {pos = require('lib/smallbox').start_chain(windower.get_windower_settings()), text = {font = 'Consolas', size = 10}, bg = {alpha = 170}, padding = 6, flags = {draggable = true}},
    strip_box = {pos = require('lib/strip').start(windower.get_windower_settings(), require('lib/fightbox').LETTERS, true), text = {font = 'Consolas', size = 10}, bg = {alpha = 170}, padding = 4, flags = {draggable = true}},
    -- The smaller boxes: debuffs on your target, what enemies are about to do, debuffs on your party, what is on in its order, your geomancy, and your timers.
    auto_key = '', ui_key = '', -- keys that start and stop Auto, and open the editor: see lib/keys.lua
    pact_assault = true, -- //ap pact also sends your avatar at the enemy: see lib/pact.lua
    your_turn = true, -- what you press by hand goes before what Auto would do next: see lib/yours.lua
    sortie = false, sortie_low = 30, sortie_turn = 15, -- leave Cachaemic enemies alive until somebody magic bursts on them: see lib/sortie.lua
    follow_gap = 2, -- yalms from the player you follow to stop at
    debuff_log = true, -- write how long debuffs last to data/debuffs.tsv
    heal_log = true, -- write down your cures, -nas and raises, and party deaths, to data/heals.tsv: see lib/heallog.lua
    need_list = true, -- say what gear to go for, once after you change to a job: see lib/needlist.lua
    diary = true, -- write down what you do, a file for each day in data/diary: see lib/diary.lua
    damage_log = true, -- write down the damage you do and what you wore, in data/damage: see lib/damagelog.lua
    original = '', -- the displays and tools you use Windower's own version of, like battlemod,omen
    show = {foe = true, moves = true, party = true, plan = false, geo = true, countdown = true, supplies = true, -- these boxes, then the displays in lib/displays.lua
        gear = true, skillchains = false, scoreboard = false, distance = true, tparty = true, pettp = true, points = true, battlemod = false,
        omen = false, autojoin = false, autora = false, rolltracker = false, instals = false, sellnpc = false, dupefind = false, findall = true, pouches = false, spellcheck = false, treasury = false, whereisdi = true, shopprices = true, limbus = true, hunt = true},
    gm_box = {pos = {x = 620, y = 160}, text = {font = 'Consolas', size = 13}, bg = {alpha = 230, red = 120, green = 0, blue = 0}, padding = 8,
        flags = {draggable = true}}, -- says that a GM wrote to you, see lib/gm.lua
    foe_box = {pos = {x = 320, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    moves_box = {pos = {x = 500, y = 160}, text = {font = 'Consolas', size = 14}, bg = {alpha = 170}, padding = 6, flags = {draggable = true, bold = true}},
    plan_box = {pos = {x = 320, y = 480}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    geo_box = {pos = {x = 320, y = 400}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    countdown_box = {pos = {x = 620, y = 300}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    supplies_box = {pos = {x = 620, y = 480}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
    sortie_box = {pos = {x = 500, y = 220}, text = {font = 'Consolas', size = 14}, bg = {alpha = 170}, padding = 6, flags = {draggable = true, bold = true}},
    party_box = {pos = {x = 20, y = 480}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
})
-- Which boxes, displays and tools are on is the same for all your characters, so it has a file of its own.
-- So is the built-in GearSwap. Windower keeps settings.xml per character and puts that character's back at each login.
local switches = {new = not windower.file_exists(windower.addon_path .. 'data/switches.xml'), -- then it starts with what you have now
    parts = require('lib/parts')} -- the parts of AutoPilot you switched off on the Config page. In here, as the main chunk has little room for more locals
switches.file = config.load('data/switches.xml', {show = table.copy(settings.show), gearswap = settings.gearswap, gearswap_chosen = false, callout = settings.callout, callout_list = settings.callout_list, callout_stun = settings.callout_stun, auto_posts = settings.auto_posts, original = settings.original,
    parts_off = switches.parts.at_first(), -- the parts you don't use, like fishing,crafting: see lib/parts.lua
    parts_chosen = switches.parts.at_first() == '', -- false for somebody new, until they chose what they use
    every_job = '', -- the settings you chose for every job, like zoneoff=on,diary=off: see lib/everyjob.lua
    every_low = '', -- the low HP gear, once you chose it for every job, like below=50,until=80,mode=DT
    features_off = '', -- the features inside them you don't use, for those without a switch of their own
    took_features = false, -- what used to stop with another switch was switched off by itself, once: see parts.upgrade
    replace_addons = ''}) -- on or off, for all your characters. Empty until the first one logs in: see replaced.keep
function switches.use(here)
    if replaced.keep(switches.file, settings, here ~= nil) then config.save(switches.file, 'all') end
    for key, on in pairs(switches.file.show) do settings.show[key] = on end
    settings.gearswap, settings.original, settings.auto_posts = switches.file.gearswap, switches.file.original or '', switches.file.auto_posts
    settings.callout, settings.callout_list, settings.callout_stun = switches.file.callout, switches.file.callout_list, switches.file.callout_stun
end
switches.use(windower.ffxi.get_player())
windower.register_event('login', switches.use) -- after Windower put this character's settings back

-- An ailment that stops you goes in party chat, if you switched that on
windower.register_event('gain buff', function(id) if switches.parts.uses('callout') then require('lib/callout').gain(id, settings, res, os.clock()) end end)
windower.register_event('action', function(a) -- and what the enemy does, to ask for Dispel or Stun
    if switches.parts.uses('callout') then require('lib/callout').foe(a, settings, res, os.clock(), require('lib/roles').takes_off) end
end)
windower.register_event('prerender', function() if switches.parts.uses('callout') then require('lib/callout').step(settings, os.clock()) end end)

-- Saves settings.xml for this character, and the switches for all of them.
function switches.save()
    for key, on in pairs(settings.show) do switches.file.show[key] = on end
    switches.file.gearswap, switches.file.original, switches.file.auto_posts = settings.gearswap, settings.original, settings.auto_posts
    switches.file.callout, switches.file.callout_list, switches.file.callout_stun = settings.callout, settings.callout_list, settings.callout_stun
    config.save(switches.file, 'all')
    config.save(settings)
end

local box = texts.new('', settings.box, settings)
local boxes = {foe = texts.new('', settings.foe_box, settings), moves = texts.new('', settings.moves_box, settings), party = texts.new('', settings.party_box, settings), plan = texts.new('', settings.plan_box, settings), geo = texts.new('', settings.geo_box, settings), countdown = texts.new('', settings.countdown_box, settings),
    supplies = texts.new('', settings.supplies_box, settings), sortie = texts.new('', settings.sortie_box, settings)}
-- the wide fight window has its own box, so each shape stays where you drag it
local placing = false -- showing examples in all of them, so you can drag them
local friends = {}    -- character ids of you, your party and your alliance

------------------------------------------------------------------ state

local on = false
local profile, profile_name
local saved = {abilities = {}, skills = {}, custom = {}}
-- What this file and the modules in lib/ both read and change. They all get this one table, so nobody has an old copy.
local shared = {
    chains = {},                   -- by enemy id
    busy_until = 0, busy_text = nil,
    backoff = {}, fails = {},
    refused = {},                  -- links the game didn't make, like Light>Light
    refusals = {},                 -- how often the game didn't make a link, until it is in refused. false: it has worked, so it never gets there
    custom_pos = 1,                -- next step of your own chain
    running = false,
    hold_until = 0,                -- stand still for an item or a trust
    casting = nil,                 -- the spell being cast: {name, key, at, started = the game accepted it}
    refused_casts = 0,             -- spells refused in a row
    attempt = nil,                 -- the last thing it tried, until we know whether it worked
    ran_to = nil,                  -- the last enemy it used an ability on while running there
    ws_try = nil,                  -- the last weaponskill, until we know it went off
    hunter = {},                   -- Treasure Hunter on each enemy, by its number
    last_tick = 0,                 -- when it last decided what to do. 0 to do that again right away
    fighting = nil, left = nil,    -- the enemy you are on, and one you chose to leave
    leaving = nil,                 -- an enemy it stopped fighting because it can't get there
    camp = nil, camp_check = nil,  -- where you set up camp, and whether to see if it is still close
    homeward = nil,                -- what lib/support.lua remembers while it walks back there
    unreachable = {},              -- places it couldn't get to, {x, y, id = the enemy, from = where you were, till, times}
    ws_gap = nil,                  -- how close this enemy needs you for a weaponskill
    trust_fails = 0,               -- trusts refused in a row
    trust_soon = 0,                -- and how often it was only too soon after a fight
    trust_full = 0,                -- or the game said you have the most trusts already
    powers = {},                   -- HP your own cures restore, learned as you cast them
    speed = {}, immune = {},       -- how fast you cast with each magic skill, and which enemies can't get which debuffs
    looked_at = 0,                 -- when it last looked at the enemies around you
}
require('lib/layouts').setup({supplies = boxes.supplies, letters = function() return require('lib/fightbox').across(settings.fight_same) end, settings = settings, save = function() switches.save() end,
    ready = function() return require('lib/mainbox').shows(settings).fight == true end})
require('lib/curtain').setup({placing = function() return placing end, off = function() return not require('lib/everyjob').on('menus') end})
require('lib/strip').setup({texts = texts, prim = require('lib/curtain').prim(windower.prim), settings = settings, save = function() switches.save() end})
require('lib/smallbox').setup({texts = texts, prim = require('lib/curtain').prim(windower.prim), settings = settings})
-- Shows text in the main box, or the wide or the small fight window, and hides the others. Without any all are hidden.
-- small = what goes to smallbox.show(): {top, d, now, example}
function shared.show_box(text, wide, small)
    if small then require('lib/smallbox').show(unpack(small, 1, 4)) else require('lib/smallbox').hide() end
    local strip = require('lib/strip')
    gearswap.in_strip = wide ~= nil and wide.gear or small ~= nil and small[1].on -- the small one leaves your modes out, and so does your screen then
    if wide then strip.show(wide) else strip.hide() end
    if text then box:text(text) box:show() else box:hide() end
end
local gear = {offense = '', weapon = '', offense_modes = '', weapon_modes = '', linked = false, before_low = nil}
local log, log_id = {}, 0
local rev = 0                      -- goes up whenever the profile changes
local tp_seen = {tp = 0, at = 0}  -- when TP last changed, and the most it reaches on this target
local data                         -- last snapshot for the overlay and app
local last_draw = 0
local turned                       -- the enemy you were turned away from, until you face it again: {id, at, ours, lock}
local rod                          -- the fishing going on, see lib/fisher.lua
local moving = {}                  -- what lib/support.lua remembers about where it is going
-- Pulling. moves[name] = {kind, yalms}. pulled = the enemy you pulled, until you fight it: {id, at}.
-- to = what lib/support.lua remembers while it gets in range to pull: {id, yalms}. One table, as Lua allows only so many names here.
local pulling = {moves = {}, RANGED = 'Ranged attack'}

local function say(text) windower.add_to_chat(207, '[AutoPilot] ' .. text) end
require('lib/files').setup(say)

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
    if not p or self.looked[p.name] or not switches.parts.on('gear') then return end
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
    for _, r in ipairs(spells.removals) do for _, name in ipairs(r.spells or {r.spell}) do add(name) end end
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

------------------------------------------------------------------ profiles and remembered choices

local function state_file()
    local p, setups = windower.ffxi.get_player(), require('lib/setups')
    return setups.changes(p, setups.current(p))
end

local function save()
    if not profile then return end
    rev = rev + 1
    local f = require('lib/files').draft(state_file())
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
    f:write(('    extras = %q,\n'):format(json.encode({trusts = profile.trusts, medicine = profile.medicine, move = profile.move, magic = profile.magic, priority = profile.priority, react = profile.react, area = profile.area,
        gear_modes = profile.gear_modes})))
    f:write(('    zone_off = %s,\n'):format(tostring(profile.zone_off ~= false)))
    if saved.first then f:write(('    first = %q,\n'):format(saved.first)) end
    f:write('}\n')
    if not f:close() then say('Could not save your settings') end
end

local function load_profile(quiet)
    local p = windower.ffxi.get_player()
    if not p then return end
    saved = {abilities = {}, skills = {}, custom = {}}
    shared.backoff, shared.fails, shared.attempt, shared.refused, shared.refusals, shared.custom_pos = {}, {}, nil, {}, {}, 1
    profile = nil
    local setups, names = require('lib/setups'), {p.main_job .. '_' .. (p.sub_job or 'NONE'), p.main_job, 'default'}
    setups.check(p)
    if setups.current(p) then table.insert(names, 1, setups.file(p)) end
    setups.loaded = nil
    for _, name in ipairs(names) do
        -- A profile saved by the web page (.json) wins over the built-in one (.lua).
        local path = windower.addon_path .. 'profiles/' .. name
        local f = io.open(path .. '.json', 'rb')
        if f then
            local raw, err = json.decode(f:read('*a'))
            f:close()
            local result
            if raw then result, err = profiles.clean(raw, known) end
            if result then
                profile, profile_name, setups.loaded = result, name .. ' (your edits)', name
                if #err > 0 then say('Skipped, not in this game: ' .. table.concat(err, ', ')) end
                break
            end
            say('Problem in profile ' .. name .. '.json: ' .. err)
        end
        if windower.file_exists(path .. '.lua') then
            local chunk, err = loadfile(path .. '.lua')
            local ok, result = false, err
            if chunk then ok, result = pcall(chunk) end
            local wrong = ok and (type(result) ~= 'table' and 'it has no profile in it' or profiles.missing(result))
            if wrong then ok, result = false, wrong end
            if ok then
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
    local there = windower.file_exists(state_file())
    local f = there and loadfile(state_file())
    local ok, s = false, nil
    if f then ok, s = pcall(f) end
    if there and not ok then require('lib/files').set_aside(state_file()) end
    if ok and type(s) == 'table' then
        saved.abilities, saved.skills, saved.first, saved.custom = s.abilities or {}, s.skills or {}, s.first, s.custom or {}
        for skill, names in pairs(saved.custom) do profile.chain.custom[skill] = names end
        if s.ws_on ~= nil then profile.ws.on = s.ws_on end
        if s.chase ~= nil then profile.move.run = s.chase end -- from before version 0.3
        local extras = s.extras and json.decode(s.extras)
        if type(extras) == 'table' then
            extras.magic = extras.magic or profile.magic
            extras.react, extras.area = extras.react or profile.react, extras.area or profile.area
            extras.gear_modes = extras.gear_modes or profile.gear_modes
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
    require('lib/gearmodes').loaded()
    require('lib/startlist').loaded()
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
-- `into` is which of your profiles to save it to, '' for Main. Without it, the file says so.
local function import_text(text, into)
    local raw, err = json.decode(text)
    if raw == nil then return false, err end
    local clean, dropped = profiles.clean(raw, known)
    if not clean then return false, dropped end
    local p = windower.ffxi.get_player()
    local sub = p.sub_job or 'NONE'
    if clean.job ~= p.main_job or clean.sub ~= sub then
        return false, ('This profile is for %s/%s, but you are %s/%s'):format(clean.job or '?', clean.sub or '?', p.main_job, sub)
    end
    local files, path, changes, in_use = require('lib/files'), require('lib/setups').target(p, into or raw.setup)
    if not path then return false, 'There is no profile called ' .. tostring(raw.setup) .. ' any more' end
    local old = files.read_json(path) -- keeps a copy of a damaged one
    if raw.start == nil then clean.start = profiles.commands(old.start) end -- a file or link somebody shared: your own commands stay
    if not files.write(path, profiles.encode(clean, p.main_job, sub)) then return false, 'Could not write the profile file' end
    os.remove(changes) -- the new profile already holds every choice
    local text_back = #dropped > 0 and ('Saved. Skipped, not in this game: ' .. table.concat(dropped, ', ')) or 'Saved'
    if not in_use then return true, text_back end -- you switched to another one while the page was saving
    -- The page saves as you edit, so keep what was learned about the game, and your place in a chain you didn't change.
    local learned, counts, pos, order = shared.refused, shared.refusals, shared.custom_pos, json.encode({profile.chain.mode, profile.chain.custom})
    require('lib/startlist').saving(function() require('lib/gearmodes').saving(function() load_profile(true) end) end)
    shared.refused, shared.refusals = learned, counts
    if profile and json.encode({profile.chain.mode, profile.chain.custom}) == order then shared.custom_pos = pos end
    return profile ~= nil, text_back
end

require('lib/gearmodes').setup({profile = function() return profile end, save = save, say = say, note = note, gear = gear})
require('lib/setups').setup({say = say, mode = require('lib/gearmodes').command, text = function() return export_text() end, load = function(same)
    local learned, counts = shared.refused, shared.refusals -- what was learned about the game is the same in every profile
    if same then require('lib/startlist').saving(function() load_profile(true) end) else load_profile(true) end
    shared.refused, shared.refusals = learned, counts
end})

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
        local files, path = require('lib/files'), windower.addon_path .. 'data/' .. p.name .. '_fishing.json'
        local mine = files.read(path)
        local theirs = not mine and read_file(windower.addon_path .. '../fisher/data/' .. p.name .. '.xml')
        if theirs then fish_picks, fish_day = fishing.from_fisher(theirs, catches)
        else
            local raw = mine and files.read_json(path)
            fish_picks, fish_day = fishing.clean(raw, catches), fishing.tally(raw)
        end
        fish_owner, fish_rev = p.name, fish_rev + 1
        fishing.log.owner = p.name
    end
    return fish_picks
end

local function save_fish()
    local text = json.encode({fish = fish_picks.fish, bait = fish_picks.bait, limit = fish_picks.limit, day = fish_day.day, caught = fish_day.caught})
    if not require('lib/files').write(windower.addon_path .. 'data/' .. fish_owner .. '_fishing.json', text) then say('Could not save your fishing choices') end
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
    problem = problem or require('lib/gm').why() or switches.parts.refuse('autofish') or fisher.start(rod, fishing.picks(choices, catches), os.clock(), windower.ffxi.get_player().status)
    if problem then return problem end
    note('Fishing')
    windower.send_command('gs disable range ammo') -- first, or GearSwap takes your rod off again
    windower.send_command('gs c autobuff OFF')     -- fishing ends as soon as anything else acts for you
    replaced.unload('fisher') -- the separate addon, if you still have it loaded. Not 'fisher stop': AutoPilot answers that now
    if settings.stop_silmaril and switches.parts.on('fighting') then windower.send_command('sm stop') end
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

snapshot.setup({shared = shared, note = note, gear = gear, known = known, rod = rod, moving = moving, pulling = pulling,
    ja_by_name = ja_by_name, trust_by_name = trust_by_name, casts = CASTS,
    profile = function() return switches.parts.profile(profile) end, saved = function() return saved end, on = function() return on end,
    covered = function(s)
        local inviting, uses, first = require('lib/inviting'), switches.parts.uses('inviting'), require('lib/trustpresets').priority()
        if not uses and not first then return end
        return inviting.covered(s, first), uses and switches.parts.uses('trusts') and inviting.recall() or nil
    end})

------------------------------------------------------------------ acting

require('lib/yours').setup({shared = shared, look = snapshot.for_turn, delay = snapshot.use_delay, time = snapshot.turn_time, is = snapshot.is_turn,
    settings = settings, save = function() switches.save() end,
    tell = function(text) note(text) say(text) end,
    wanted = function() -- whether what you press now may have to wait
        local p = on and settings.your_turn and not fisher.busy(rod) and windower.ffxi.get_player()
        return p and (p.status == 0 or p.status == 1)
    end})
windower.register_event('outgoing text', function(text, modified, blocked)
    if require('lib/yours').press(text, os.clock(), modified, blocked) then return '' end -- an empty line, so other addons don't act on it either
end)

require('lib/sortie').setup({on = function() return switches.parts.uses('sortie') end, settings = settings, messages = res.action_messages})

acting.setup({shared = shared, note = note, pulling = pulling, casts = CASTS, ja_by_name = ja_by_name, trust_by_name = trust_by_name,
    profile = function() return switches.parts.profile(profile) end})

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
    local profile = switches.parts.profile(profile)
    if not shared.ws_try or s.now - shared.ws_try.at < 2.5 then return end
    local refused_it = s.engaged and s.target.id == shared.ws_try.id and s.tp >= shared.ws_try.tp
    if refused_it and profile.move.run and profile.move.close then
        shared.ws_gap = math.max(1.6, (shared.ws_gap or snapshot.WS_REACH) - 0.5)
        note(shared.ws_try.name .. " didn't go off, getting closer first")
    end
    shared.ws_try = nil
end

local unlocked_at = 0
-- Faces away from an enemy while it uses a move, then back again. Returns true while it is in charge of where you look.
local function look_away(s)
    local away = s.ctx.away
    shared.back_to_it = away ~= nil and away == s.target -- for a magic burst, see lib/sortie.lua: what you press waits until you face it again
    if not away and not turned then return end
    local function face(m, back)
        local to = -math.atan2(m.y - s.me.y, m.x - s.me.x) + (back and math.pi or 0)
        local off = (to - (s.me.heading or s.me.facing or 0) + math.pi) % (2 * math.pi) - math.pi
        if math.abs(off) > 0.2 then windower.ffxi.turn((to + math.pi) % (2 * math.pi) - math.pi) end
    end
    if away then
        if not turned or turned.id ~= away.id then turned = {id = away.id, at = 0, ours = shared.running, lock = turned and turned.lock} end
        acting.stop_running()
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
    local profile = switches.parts.profile(profile)
    local LEAVE_TIME = 3 -- the game refuses a new attack right after you stop one
    local route = require('lib/route')
    follow.track(s.me)
    route.look(s, profile)
    if look_away(s) then return end
    if s.turn and s.turn.still then return acting.stop_running() end -- you are casting or using something
    s.hold = s.ctx.hold or s.now < shared.hold_until
    local go, problem, gave_up = support.move(s, profile, moving)
    if s.engaged then shared.homeward, pulling.to = {}, nil
    elseif pulling.to then
        local done
        go, problem, done = support.go_pull(s, pulling.to)
        if done then
            if problem then shared.backoff['#pull' .. pulling.to.id] = s.now + 30 end
            pulling.to = nil
        end
    else
        local led, text = follow.step(s, settings.follow_gap or 2)
        if led or follow.following() then go, problem = led, text or problem
        elseif route.on() then if not s.paused then go = route.step(s, profile) end
        elseif shared.homeward then
            local done
            go, problem, done = support.go_home(s, profile, shared.homeward)
            if done then shared.homeward = nil end
        end
    end
    local mode = profile.move.engage
    if gave_up and not s.in_range and (mode == 'list' or mode == 'any') then
        windower.chat.input('/attack off')
        shared.leaving = s.target.id
        local t, place = s.target, nil
        for _, u in ipairs(shared.unreachable) do if (u.x - t.x) ^ 2 + (u.y - t.y) ^ 2 < 25 then place = u end end
        if not place then
            place = {times = 0}
            shared.unreachable[#shared.unreachable + 1] = place
        end
        place.x, place.y, place.from, place.times = t.x, t.y, {x = s.me.x, y = s.me.y}, place.times + 1
        place.id, place.till = t.id, s.now + (place.times == 1 and 60 or 120) -- never for good: another enemy may come to that spot
        shared.busy_until, shared.busy_text = s.now + LEAVE_TIME, problem .. ', looking for another enemy'
        problem = problem .. (place.times == 1 and ', leaving it alone for a minute' or ', leaving it alone for two minutes')
    elseif gave_up then problem = problem .. ', trying again soon' end
    if problem then note(problem) end
    if go and go.run then
        -- While locked on, the game turns your run toward the enemy, so sidesteps need the lock off.
        if go.sideways and s.player.target_locked and s.now - unlocked_at > 1 then
            windower.chat.input('/lockon')
            unlocked_at = s.now
        end
        windower.ffxi.run(go.run)
        shared.running = true
    else
        acting.stop_running()
        if go then windower.ffxi.turn(go.turn) end
    end
end

local function camp_here()
    local me = windower.ffxi.get_mob_by_target('me')
    if not me then return end
    shared.camp = {x = me.x, y = me.y}
    note('Camp set where you are')
    return true
end

local function low_hp_gear(s)
    local r = require('lib/everyjob').low_hp()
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

-- by_hand: you turned it off yourself, so your boxes go away too. When you zone they stay.
local function set_on(value, why, by_hand)
    require('lib/again').forget()
    if value and require('lib/gm').say_why() then return end -- a GM wrote to you: only //ap gm ok changes that
    if value or by_hand then displays.hide(not value and require('lib/everyjob').on('offhides')) end
    if value == on then return end
    if value and not switches.parts.on('fighting') then return say(switches.parts.refuse('fighting')) end
    if not value then require('lib/yours').stop(os.clock(), 'Auto is off') end
    on, shared.left, shared.homeward, shared.camp_check, shared.unreachable, pulling.pulled, pulling.to = value, nil, nil, true, {}, nil, nil
    shared.casting, shared.refused_casts = nil, 0
    local text = (on and 'Auto ON' or 'Auto OFF') .. (why and (' (' .. why .. ')') or '')
    note(text)
    say(text)
    if on then
        windower.send_command('gs c autobuff OFF') -- GearSwap's own auto buff would compete with this
        if settings.stop_silmaril then windower.send_command('sm stop') end
    else
        acting.stop_running()
        require('lib/route').stop('Auto is off')
    end
end

require('lib/route').setup({shared = shared, tell = function(text) note(text) say(text) end, following = follow.following,
    profile = function() return switches.parts.profile(profile) end, turn_on = function() set_on(true) end, zone = function() return windower.ffxi.get_info().zone end,
    zone_name = function(id) return res.zones[id] and res.zones[id].en or 'another zone' end,
    town = function(id) return res.zones[id] ~= nil and snapshot.TOWNS[res.zones[id].en] == true end})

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
    if not require('lib/everyjob').on('heallog') or a.actor_id ~= player.id or not heallog.counts(a, res) then return end
    heallog.action(a, res, track.party_hp(player), auto, player.main_job .. '/' .. (player.sub_job or ''), player.vitals.mpp)
end

-- Writes how long each debuff really lasted, to check the countdown against. One line per event, and it starts over at 2 MB.
local LOG_HEAD = 'time\tevent\tenemy\tenemy id\tdebuff\tspell\tcast by\tyours\texpected seconds\tlasted seconds\tjob\n'
function track.log(event, id, _, d, lasted)
    if not require('lib/everyjob').on('debufflog') then return end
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
    return {name = m.name, enemy = enemy, me = player and player.id == id, ours = friends[id] or false, watch = enemy and (friends[m.claim_id] or target and target.id == id) and true or false}
end

landed.setup({shared = shared, note = note, rest = acting.rest, rod = rod, who = who, casts = CASTS, spell_by_name = spell_by_name, trust_by_name = trust_by_name,
    profile = function() return switches.parts.profile(profile) end})
windower.register_event('action', landed.action)

------------------------------------------------------------------ overlay and page

-- Abilities and spells you could pull with on these jobs, for the page. Worked out again when your jobs change.
pulling.cache = {}
function pulling.choices(s)
    local key = s.player.main_job .. (s.player.main_job_level or 0) .. (s.player.sub_job or '') .. (s.player.sub_job_level or 0)
    if pulling.cache.key == key and #pulling.cache.list > 0 then return pulling.cache.list end
    local list, spells_known = {pulling.RANGED}, windower.ffxi.get_spells() or {}
    for name, x in pairs(pulling.moves) do
        if x.kind == 'ja' and s.have[name] or x.kind == 'spell' and spells_known[x.sp.id] and snapshot.can_cast(x.sp, s.player, spells_known, s.buffs) then list[#list + 1] = name end
    end
    table.sort(list, function(a, b) return a ~= pulling.RANGED and (b == pulling.RANGED or a < b) end)
    pulling.cache = {key = key, list = list}
    return list
end

local function describe(s, text, ctx)
    local profile = switches.parts.profile(profile) -- what is really used
    local d = {version = _addon.version, parts = switches.parts.state(), uses = switches.parts.features(), chosen = switches.parts.chosen(), replace = settings.replace_addons, fights = switches.parts.on('fighting'), craft = require('lib/crafter').state(),
        on = on, name = s.player.name, job = s.player.main_job .. '/' .. (s.player.sub_job or '-'), tp = s.tp, hpp = s.hpp,
        engaged = s.engaged, target = s.target and s.target.name or '', target_hpp = s.target and s.target.hpp or 0, note = text, ctx = ctx,
        rev = rev, setup = require('lib/setups').current(s.player) or '', setups = require('lib/setups').list(s.player), weapon = s.weapon, gear = gear.offense, gear_weapon = gear.weapon, gear_linked = gear.linked,
        mpp = (s.player.vitals.max_mp or 0) > 0 and s.mpp or nil,
        offense_modes = gear.offense_modes, weapon_modes = gear.weapon_modes,
        heals = magic.heal.have(s), castable = magic.castable(s), curaga = magic.best(s, {'Curaga', 'Curaga II', 'Curaga III', 'Curaga IV', 'Curaga V'}) ~= nil, members = s.members, slots = s.party.slots, leader_id = s.party.leader_id, magic_note = magic.note(s, profile),
        ws_on = profile.ws.on, ws_tp = profile.ws.tp, mode = ctx.mode or profile.chain.mode, start_tp = profile.chain.start_tp,
        custom_note = s.custom_note, weapon_skill = s.weapon_skill, ranged_skill = s.ranged_skill,
        overlay = require('lib/everyjob').box(), box_shows = require('lib/mainbox').text(settings), box_history = require('lib/mainbox').lines(settings), fight_tall = settings.fight_shape == 'tall', fight_gear = settings.fight_gear, fight_equipment = settings.fight_equipment, fight_taken = settings.fight_taken, fight_heals = settings.fight_heals, fight_shape = settings.fight_shape, chain_stays = settings.chain_stays, fight_apart = settings.fight_apart, fight_same = settings.fight_same, fight_low = settings.fight_low, fight_points = settings.fight_points, fight_buffs = settings.fight_buffs, fight_now = settings.fight_now, arranged = settings.strip_before ~= '', every = require('lib/everyjob').rows(), every_low = require('lib/everyjob').low_hp(), show = settings.show, displays = displays.KEYS, gearswap = settings.gearswap, callout = settings.callout, placing = placing,
        near = {}, trusts = {}, trust_party = s.trust_party, trust_note = support.trust_note(s, profile), medicine = {}, party = s.trusts_out,
        chase = profile.move.run, low_hp = require('lib/everyjob').low_hp().on, low_hp_at = require('lib/everyjob').low_hp().hpp, log = log, abilities = {}, have = {}, weaponskills = {}, window = ''}
    if ctx.live then
        local wait = ctx.live.open_at - s.now
        d.window = wait > 0 and ('opens in %.1fs'):format(wait) or ('closes in %.1fs'):format(math.max(0, ctx.live.close_at - s.now))
    end
    if require('lib/mainbox').shows(settings).fight then d.fight = require('lib/fightbox').look(s, ctx, text, track.ills(s, profile.magic.removal.waltz)) end
    if d.fight and settings.fight_buffs then d.fight.buffs = require('lib/partybuffs').look(s.members, status.lists) end
    for _, a in ipairs(profile.abilities) do
        local _, state = brain.ability_state(a, s, profile, ctx)
        d.abilities[#d.abilities + 1] = {name = a.name, on = a.on, state = state, known = s.have[a.name]}
    end
    for name in pairs(s.have) do d.have[#d.have + 1] = name end
    table.sort(d.have)
    for _, name in ipairs(s.trust_party.list) do d.trusts[#d.trusts + 1] = {name = name, state = support.trust_state(name, s)} end
    local near = {}
    for _, m in ipairs(s.enemies) do near[m.name] = true end
    if s.target then near[s.target.name] = true end
    d.seen, d.no_move = track.pick(near, 300), {} -- the page shows 40, and looks for moves worth answering in all of them
    local movelog, casts = require('lib/movelog'), (s.player.vitals.max_mp or 0) > 0
    d.suggest = require('lib/suggest').pick(d.seen, profile.react.rules, 30, function(who, move) return movelog.worth(who, move, casts) end)
    d.did = movelog.words -- what a move did to you so far
    for _, r in ipairs(profile.react.rules) do if not is_move(r.move) then d.no_move[#d.no_move + 1] = r.move end end
    d.fishing = {on = rod.on, line = fisher.line(rod), today = fish_day and fishing.tally(fish_day).caught or 0, rev = fish_rev,
        skill = fishing.skill_line(s.player), ups = fishing.ups, log = fishing.log.mark()}
    d.hunter = s.target and shared.hunter[s.target.id] or ''
    local zone = res.zones[windower.ffxi.get_info().zone]
    d.zone = zone and zone.en or '' -- the page looks it up on BG Wiki
    d.pulls, d.route = pulling.choices(s), require('lib/route').brief()
    d.camp = shared.camp and ('%.0f'):format(math.sqrt((shared.camp.x - s.me.x) ^ 2 + (shared.camp.y - s.me.y) ^ 2)) or ''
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
    shared.low = nil -- for the Damage card
    if placing then for k, v in pairs(view.SAMPLES) do text[k] = v end
    elseif s and switches.parts.on('boxes') and not displays.hidden() then
        local fight = data and data.fight and require('lib/everyjob').box() ~= 'off' -- the fight window has these two
        if settings.show.foe and s.target and not fight then text.foe = view.foe({name = s.target.name, hpp = s.target.hpp, list = track.foe(s.target.id, now)}) end
        if settings.show.moves and not fight then
            local list = track.box(now)
            for _, m in ipairs(list) do m.note = not m.spell and require('lib/movenotes').line(m.who, m.name) or nil end
            text.moves = view.moves(list)
        end
        if settings.show.geo then text.geo = view.geo(track.colure.list(s)) end
        if settings.show.countdown then text.countdown = view.countdown(require('lib/countdown').list(s, res, windower.ffxi.get_ability_recasts(), windower.ffxi.get_spell_recasts())) end
        if settings.show.supplies and switches.parts.on('fighting') then shared.low = require('lib/supplies').short(s, switches.parts.profile(profile)) text.supplies = view.supplies(shared.low) end
        if settings.show.party and not shared.party_shown then text.party = view.party(track.ills(s, profile and profile.magic.removal.waltz)) end
    end
    if s and profile and (switches.parts.runs('plan') and not displays.hidden() or placing) then text.plan = view.plan(switches.parts.profile(profile), on, s.ctx and s.ctx.held) end
    if shared.low_shown then text.supplies = nil end
    if not switches.parts.uses('sortie') then text.sortie = nil
    elseif s and not placing then -- also with Auto off
        local sortie = s.ctx and s.ctx.sortie
        text.sortie = view.sortie(require('lib/sortie').line(s.target, on and sortie and sortie.why))
    end
    for name, b in pairs(boxes) do
        if text[name] then b:text(text[name]) b:show() else b:hide() end
    end
end

local FIGHTS = {target = 'attacks your target', party = 'helps your party', list = 'attacks your list', any = 'attacks anything near'}
local SIDES = {opposite = 'stands opposite your party', behind = 'stands behind it', front = 'stands in front', left = 'stands on its left', right = 'stands on its right'}

-- What is switched on and has something to do, in your order, with what it is up to. For the box in the game.
local function working()
    local profile = switches.parts.profile(profile)
    local m, v = profile.magic, profile.move
    local function any(list) for _, x in ipairs(list) do if x.on then return true end end end
    local have = magic.roles.active(profile, data.job:match('^(%u+)/(%u*)'))
    local function rules(food) for _, r in ipairs(profile.medicine.rules) do if r.on and (r.food or false) == food then return true end end end
    local on = {
        cures = m.cures.on, raise = m.raise.on, trusts = data.trust_party.on and #data.trusts > 0,
        removal = view.active(profile, 'removal'), removal_high = view.active(profile, 'removal_high'), removal_low = view.active(profile, 'removal_low'),
        cura = m.cura.on and data.heals.cura[1] ~= nil, waltz = m.waltz.on and data.heals.waltz[1] ~= nil, blue = m.blue.on and data.heals.blue[1] ~= nil, burst = m.burst.on, debuffs = view.active(profile, 'debuffs'), debuffs_high = view.active(profile, 'debuffs_high'), debuffs_low = view.active(profile, 'debuffs_low'),
        curaga = m.cures.on and m.cures.group and data.curaga, songs = have.songs, rolls = have.rolls, geo = have.geo, runes = have.runes, dispel = have.dispel, topup = view.active(profile, 'topup'), buffs = view.active(profile, 'buffs'), buffs_high = view.active(profile, 'buffs_high'), buffs_low = view.active(profile, 'buffs_low'), medicine = profile.medicine.on and rules(false), food = profile.medicine.food and rules(true),
        abilities = profile.priority.abilities and (any(profile.abilities) or m.helpers.on and #m.helpers.list > 0),
        weaponskills = profile.ws.on, combat = profile.priority.combat and (v.engage ~= 'off' or v.run or v.side ~= 'any' or v.face)}
    local skill, about, names = data.weapon_skill, {}, view.abilities(profile, data.have)
    if #names > 0 then about.abilities = #names .. ' on' end
    for _, a in ipairs(data.abilities) do
        if a.on and a.known and (a.state == 'get behind it' or a.state:find('^enemy below') or a.state:find(' dies fast$') or a.state:find('^you save it')) then about.abilities = a.name .. ': ' .. a.state end
    end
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
        out[#out + 1] = {g, about[g] or usual, held, g == 'abilities' and names or nil}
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
        if settings.gearswap and switches.parts.on('gear') then note('GearSwap is built in and on now, with the job files in AutoPilot/gearswap/data. //ap gearswap off goes back to the separate addon') end
    end
    shared.party_shown, shared.low_shown = false, false
    if require('lib/everyjob').box() == 'off' or not data or not (data.fights or placing or rod.on or data.craft.on) then -- without Fighting, only for what you asked for
        shared.show_box()
        return
    end
    data.working = data.on and profile and not switches.parts.runs('plan') and working() or {} -- the priority box has the same list
    if rod.on and fish_picks then
        local f = fish_picks.fish
        data.fishing.about = ('%s%s. %d of 200 today'):format(table.concat(f, ', ', 1, math.min(3, #f)), #f > 3 and ' and ' .. #f - 3 .. ' more' or '', data.fishing.today)
        data.fishing.bait = fisher.bait_left(rod)
    end
    local mainbox = require('lib/mainbox')
    local shows = mainbox.shows(settings)
    if data.fight and data.fights and not rod.on and not data.craft.on and not (data.route and data.route[1] == 'record') then -- those have lines of their own
        local shape = settings.fight_shape
        local fightbox, me = require('lib/fightbox'), windower.ffxi.get_player().name
        -- the cards stay with Auto off too, when you keep your boxes then
        data.up = data.on or settings.fight_apart and shape == 'wide' and not require('lib/everyjob').on('offhides')
        data.fight.scores = data.up and require('lib/scorebox').top(fightbox.DEALT, me, os.clock()) or nil
        data.fight.heals = data.up and require('lib/scorebox').healers(fightbox.HEALED, me) or nil
        data.fight.hurt = data.up and require('lib/scorebox').healers(fightbox.HURT, me, true) or nil
        data.fight.points = data.up and require('lib/points').brief(os.clock()) or nil
        if not settings.fight_taken then data.fight.hurt = false end
        if not settings.fight_heals then data.fight.heals = false end
        -- With Auto off it is one line, so the box for it is there then. Not with each card on its own: then it is a card, or stays away until Auto is on again.
        shared.party_shown = data.on or settings.fight_apart and shape == 'wide'
        if shape == 'small' then
            data.fight.mine = data.on and require('lib/scorebox').mine(me, os.clock()) or nil
            shared.show_box(nil, nil, {data, data.fight, os.clock(), placing})
        elseif shape ~= 'tall' then
            data.fight.gear = data.up and settings.fight_gear and gearswap.look() or nil
            shared.low_shown = settings.fight_low and settings.fight_apart and (data.fight.scores ~= nil or not data.up)
            data.fight.low = shared.low_shown and shared.low or nil
            data.fight.points_first, data.fight.note_first = settings.fight_points, settings.fight_now
            local what = fightbox.strip(data, data.fight, settings.fight_apart, placing, settings.fight_same)
            what.gear, what.equipment = data.fight.gear ~= nil, data.up and settings.fight_equipment
            shared.show_box(nil, what)
        else shared.show_box(fightbox.text(data, data.fight)) end
        return
    end
    data.history = shows.history and require('lib/history').lines(mainbox.lines(settings)) or nil
    shared.show_box(view.overlay(data, shows))
end

local handle -- commands, defined below

windower.register_event('prerender', require('lib/safety').guard(function()
    local now = os.clock()
    web.update(now)
    if now - shared.last_tick < 0.1 then return end
    shared.last_tick = now
    track.sweep(now) -- someone else's debuffs whose time is up
    local angler = windower.ffxi.get_player()
    local gm = require('lib/gm')
    gm.playing(angler and angler.name) -- before the profile: it may be locked since an earlier time
    if not profile then load_profile() end
    require('lib/movelog').tick(now, angler and angler.buffs, function(x) -- your party hears that your stun stopped it
        if switches.parts.uses('callout') then require('lib/callout').stopped(x, settings, now) end
    end)
    if angler and switches.parts.on('fishing') then fisher.update(rod, now, angler.status) end
    require('lib/needlist').tick(now)
    local stopped = gm.locked() -- a GM wrote to you: from here on it only shows things
    if not stopped then require('lib/yours').step(now) end -- what you pressed by hand goes before all of these
    if not stopped and not shared.turn then -- a blood pact you asked for. Auto waits for it
        local pact = require('lib/pact')
        local text, still_now, problem = pact.step(now, not shared.casting and now >= shared.busy_until)
        if text then shared.busy_until, shared.busy_text = now + 0.3, text end
        if still_now then shared.hold_until = now + 0.3 end
        if problem then note(problem) say(problem) end
    end
    if not stopped and not shared.turn then -- Summoning Magic skill-ups you asked for. Auto waits for them too
        local text, still_now, problem = require('lib/skillup').step(now, not shared.casting and now >= shared.busy_until)
        if text then shared.busy_until, shared.busy_text = now + 0.3, text end
        if still_now then shared.hold_until = now + 0.3 end
        if problem then note(problem) say(problem) end
    end
    if not stopped then -- something you asked to craft. Auto waits until it is over
        local text, line = require('lib/crafter').step(now, angler, windower.ffxi.get_mob_by_target('me'))
        if text then shared.busy_until, shared.busy_text, shared.hold_until = now + 0.3, text, now + 0.3 end
        if line then note(line) say(line) end
    end
    local s = profile and snapshot.take(now)
    if s then s.quiet = require('lib/posts').off(settings) end -- nothing in party chat by itself
    if not s then
        data = nil
        acting.stop_running()
        shared.show_box()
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
        say(switches.parts.chosen() and 'Ready. Type //ap ui to open the editor and set everything up' or 'Ready. Type //ap ui to choose what you want to use')
    end
    local ask = switches.parts.uses('contest') and fishing.contest.remind(now) -- a new Fish Ranking contest
    if ask then tell(ask) end
    local old_one = require('lib/updated').step(now, require('lib/everyjob').on('newest')) -- a new AutoPilot in the folder, and still the old one here
    if old_one then tell(old_one) end
    displays.sync(settings, tell)
    gearswap.sync(settings.gearswap and switches.parts.on('gear'), now, tell)
    if switches.parts.uses('watch') then require('lib/watch').step(now, say)
    elseif switches.parts.on('prices') then require('lib/watch').again(now) end
    if switches.parts.uses('auctions') and windower.ffxi.get_player() then
        require('lib/myauctions').step(now, windower.ffxi.get_player().name, say, require('lib/diary').auction)
    end
    if stopped then
        s.ctx, tp_seen.need = {path = {}, held = {}}, nil
        data = describe(s, gm.why(), s.ctx)
        data.gm = true
        if now - last_draw > 0.2 then
            last_draw = now
            draw()
            draw_boxes(s)
        end
        return
    end
    if switches.parts.uses('currencies') and angler then require('lib/currencies').step(now, angler, windower.ffxi.get_info().zone) end
    for _, line in ipairs(require('lib/supplies').news(s, switches.parts.profile(profile))) do tell(line) end -- low on tomahawks, ninjutsu tools or food
    acting.check_attempt(s)
    acting.check_cast(now)
    check_ws(s)
    watch_tp(s)
    if switches.parts.uses('inviting') then s.paused, s.trusts_wait = require('lib/inviting').step(s, switches.parts.profile(profile)) -- players who ask to join
    else require('lib/inviting').stop() end
    s.calling_back = require('lib/inviting').calling()
    if require('lib/everyjob').on('newest') then -- a new AutoPilot is waiting: between two fights it reloads itself
        local doing = s.fighting or s.busy or s.turn or s.paused or s.calling_back or s.route or shared.casting or pulling.pulled or pulling.to
        local free = not doing and angler and angler.status == 0 and not fisher.busy(rod) and not require('lib/crafter').busy()
        if require('lib/updated').due(now, free) then
            tell('AutoPilot was updated, so it reloads now')
            require('lib/diary').reload()
            windower.send_command('lua reload autopilot')
            return
        end
    end
    local action, text, ctx = nil, 'Fighting is off', {path = {}, held = {}}
    if switches.parts.on('fighting') then action, text, ctx = brain.decide(s, switches.parts.profile(profile)) end
    if switches.parts.on('fighting') then -- calls your party in for Accession, asks for the buffs you go without, if you switched that on
        local please = magic.call_line() or require('lib/asking').step(s, switches.parts.profile(profile))
        if please and not s.quiet then
            require('lib/saylog').mine(please, now)
            windower.chat.input('/p ' .. please)
        end
    end
    s.ctx, tp_seen.need = ctx, ctx.need
    if action then acting.act(action, s) end
    if action and action.kind == 'ws' and action.name == ctx.area and not settings.area_told then
        settings.area_told = true
        config.save(settings)
        say(('Several enemies on you: %s hits them all. //ap area off to stop that'):format(action.name))
    end
    if fisher.busy(rod) or not switches.parts.on('fighting') then acting.stop_running()
    else
        move(s)
        low_hp_gear(s)
    end
    require('lib/startlist').step(now)
    require('lib/gearmodes').step(s, on, shared.casting or fisher.busy(rod)) -- after the low HP gear, which goes first
    data = describe(s, require('lib/route').says(text, action, s), ctx)
    if now - last_draw > 0.2 then
        last_draw = now
        draw()
        draw_boxes(s)
    end
end, function(problem, new) -- something broke: never leave you running or fighting on
    acting.stop_running()
    set_on(false, 'something went wrong')
    if new then say('Something in AutoPilot broke: ' .. problem .. '. Type //lua reload autopilot, and if it comes back, report this line') end
end))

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

-- What a switch becomes: no word is the other way round. Any other word gives nil: then change nothing and say how to type it.
local function on_off(word, current)
    if word == 'on' then return true elseif word == 'off' then return false elseif word then return nil end
    return not current
end

-- The overlay, from a command or the page. Returns nothing if it doesn't know what, and false and the right words if it doesn't know the word after it.
local OVERLAYS, BOX_NAMES = {full = true, small = true, timers = true, on = true, off = true}, {foe = 'Debuffs on your target', moves = 'Enemy moves', party = 'Debuffs on your party', plan = 'Priority order', geo = 'Geomancy', countdown = 'Timers', supplies = 'Supplies'}
local function set_overlay(what, state, quiet)
    if what == 'move' then
        local now = on_off(state, placing)
        if now == nil then return false, 'on or off' end
        placing = now
        if not quiet then say(placing and 'Drag the boxes where you want them, then type //ap overlay move again' or 'Boxes placed') end
        return true
    elseif what == 'peek' then -- for a macro, so it says nothing: that would only be in the way
        if not placing then require('lib/curtain').press()
        elseif not quiet then say('Your boxes stay while you place them. Type //ap overlay move when you are done') end
        return true
    elseif what == 'arrange' then
        local strip, text = require('lib/strip'), 'Your cards are back where they were'
        if state == 'back' then
            if not strip.restore(boxes.supplies) then text = 'There is nothing to go back to: your cards were not arranged' end
        elseif not require('lib/mainbox').shows(settings).fight then text = 'That is for the fight window. Type //ap overlay fight wide first'
        else
            strip.arrange(boxes.supplies, require('lib/fightbox').across(settings.fight_same))
            text = 'Cards arranged. You can still drag each one. //ap overlay arrange back puts them where they were'
        end
        if not quiet then say(text) end
    elseif what == 'menus' then
        local every = require('lib/everyjob')
        local now = on_off(state, every.on('menus'))
        if now == nil then return false, 'on or off' end
        every.set('menus', now)
        if not quiet then say(now and 'Your boxes go away while a game window is open. Not in a fight' or 'Your boxes stay while a game window is open') end
        return true
    elseif what == 'popup' and tonumber(state) then
        settings.chain_stays = math.max(0, math.min(60, math.floor(tonumber(state))))
        if not quiet then say('The skillchain beside the small fight window stays ' .. settings.chain_stays .. ' seconds after it is over') end
    elseif OVERLAYS[what] and not (what == 'timers' and state) then -- timers on or off is only that tick
        local every = require('lib/everyjob')
        local there = every.on('mainbox')
        if what ~= 'off' and what ~= 'on' then require('lib/mainbox').preset(settings, what) end -- on: as it was before off, which keeps it
        if there ~= (what ~= 'off') then every.set('mainbox', what ~= 'off') end
    elseif require('lib/mainbox').NAMES[what] then
        local mainbox = require('lib/mainbox')
        if what == 'fight' and (state == 'wide' or state == 'tall' or state == 'small') then settings.fight_shape, state = state, 'on' end
        local part = what == 'fight' and ({gear = 'Your gear modes and stats', apart = 'Each card on its own', same = 'Cards all the same size', low = 'What you are low on, on the Damage card,', points = 'Your points beside AutoPilot ON', buffs = 'The card with the buffs of your party', now = 'What you are doing beside AutoPilot ON, in place of your card,', equipment = 'Your equipment', taken = 'Damage taken', heals = 'Heals'})[state]
        if part then -- a part of it, on or off
            local key = 'fight_' .. state
            settings[key], state = not settings[key], 'on'
            local alone = key == 'fight_same' or key == 'fight_low' or key == 'fight_points' or key == 'fight_buffs' or key == 'fight_now'
            if alone and settings[key] then settings.fight_apart = true end -- in the strip there is no room for it
            if (key == 'fight_apart' or alone) and settings[key] then settings.fight_shape = 'wide' end -- only that one has them
            if not quiet then say(part .. ' in the fight window ' .. (settings[key] and 'ON' or 'OFF')) end
        end
        local lines = what == 'history' and tonumber(state) and mainbox.lines(settings, state) -- a number is how many, and ticks it too
        local now = lines and true or on_off(state, mainbox.shows(settings)[what])
        if now == nil then return false, ({fight = 'on, off, small, wide or tall', history = 'on, off or a number'})[what] or 'on or off' end
        mainbox.turn(settings, what, now)
        if not quiet then say(mainbox.NAMES[what] .. ' in the main box ' .. (mainbox.shows(settings)[what] and 'ON' or 'OFF') .. (lines and ', ' .. lines .. ' lines' or '')) end
        if what == 'fight' and mainbox.shows(settings).fight and settings.show.skillchains then -- it has the skillchain too
            settings.show.skillchains = false
            if not quiet then say('Turned off the Skillchains box, as the fight window has it. //ap show skillchains on brings it back') end
        end
    elseif BOX_NAMES[what] then
        local now = on_off(state, settings.show[what])
        if now == nil then return false, 'on or off' end
        settings.show[what] = now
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

local HELP = require('lib/help')
local SAME = {routes = 'route', bp = 'pact', skill = 'skillup', pacts = 'pact', tool = 'tools', omen = 'tools', autojoin = 'tools', aj = 'tools', autora = 'tools', ara = 'tools', rolltracker = 'tools', rt = 'tools', instals = 'tools', sellnpc = 'tools', dupefind = 'tools', dupe = 'tools', df = 'tools', findall = 'tools', find = 'tools', pouches = 'tools', spellcheck = 'tools', treasury = 'tools', tr = 'tools', whereisdi = 'tools', di = 'tools', shop = 'tools', shopprices = 'tools', limbus = 'tools', hunt = 'tools', assaults = 'assault', mission = 'missions', quest = 'quests', need = 'needs', needlist = 'needs', profiles = 'profile', gs = 'gearswap', skillchains = 'show', display = 'show', displays = 'show', ev = 'show', sb = 'show', scoreboard = 'show', bm = 'show', battlemod = 'show', dp = 'show', distance = 'show', distanceplus = 'show', tparty = 'show', pettp = 'show', points = 'show', pw = 'show', ptp = 'show', equipviewer = 'show', bursts = 'burst', mb = 'burst', debuffs = 'debuff', cures = 'cure', heal = 'cure', waltzes = 'waltz', songs = 'song', sing = 'song', rolls = 'roll', geomancy = 'geo', runes = 'rune', defaults = 'default', buffs = 'buff', magic = 'cure', removal = 'status', helpers = 'helper', reactions = 'react', stun = 'react', medicine = 'med', trusts = 'trust', chase = 'run', fishing = 'fish', enemies = 'enemy', on = 'on / off', off = 'on / off', toggle = 'on / off'}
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
    if state ~= 'off' then displays.hide(false) end -- you want to see it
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
        return say('Use //ap show gear, skillchains, scoreboard, distance, tparty, pettp, points, battlemod, all or one of the tools, then on or off. //ap help tools lists those')
    end
    local shown, tools = {}, {}
    for _, d in ipairs(displays.LIST) do table.insert(d.tool and tools or shown, d.name .. (settings.show[d.key] and ' ON' or ' OFF')) end
    local one = which and displays.find(which)
    if which ~= 'tools' and not (one and one.tool) then say('Displays: ' .. table.concat(shown, ', ')) end
    if not which or which == 'list' or which == 'tools' or one and one.tool then say('Tools: ' .. table.concat(tools, ', ')) end
end

function switches.turn_gearswap(on)
    settings.gearswap = on
    switches.file.gearswap_chosen = true -- then your own GearSwap files don't change it any more
    switches.save()
    gearswap.retry()
end
local function gearswap_command(choice)
    if choice and choice ~= 'on' and choice ~= 'off' then return say('Use //ap gearswap on or off') end
    local state = gearswap.state()
    switches.turn_gearswap(on_off(choice, settings.gearswap and (state == 'on' or state == 'starting')))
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
    elseif not switches.parts.runs(d.key) then say(switches.parts.refuse_display(d.key) or d.name .. ' is off')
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
    early.gm = function(args, a2) -- a GM wrote to you: see lib/gm.lua
        require('lib/gm').command(a2)
    end
    early.use = function(args) -- the parts you use, as on the Config page
        switches.parts.command(args, say)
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
        say(require('lib/callout').command(args, settings, res, switches.save) .. (settings.callout and require('lib/posts').note(settings) or ''))
    end
    early.posts = function(args, a2, cmd)
        say(require('lib/posts').command(a2, settings, profile, switches.save, save))
    end
    early.invite = function(args, a2, cmd)
        return require('lib/inviting').command(args)
    end
    early.pact = function(args, a2, cmd)
        local text = require('lib/pact').command(args, settings, function() switches.save() end, os.clock())
        if text then say(text) end
    end
    early.bp = early.pact
    early.skillup = function(args, a2, cmd)
        local zone = res.zones[(windower.ffxi.get_info() or {}).zone or 0]
        local text = require('lib/skillup').command(args, os.clock(), zone and snapshot.TOWNS[zone.en])
        if text then say(text) end
    end
    early.skill = early.skillup
    early.follow = function(args, a2, cmd)
        say(follow.command(args, settings, function() switches.save() end))
        if not follow.following() then acting.stop_running() end
    end

    commands.on = function(args, a2, cmd)
        set_on(on_off(cmd ~= 'toggle' and cmd or nil, on), nil, true)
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
        local when = ({calm = 'calm', always = 'always', fight = ''})[(args[#args] or ''):lower()]
        if when and #args > 2 then name = table.concat(args, ' ', 2, #args - 1) end
        local hate = #args > 2 and args[#args]:lower() == 'hate'
        if hate then name = table.concat(args, ' ', 2, #args - 1) end
        local a = pick(profile.abilities, name, function(x) return x.name end)
        if not a then return say('No ability called ' .. name .. ' in this profile') end
        if hate then
            a.hate, a.when = true, nil
            say(a.name .. ' is only used when the enemy turns on somebody else in your party' .. (a.on and '' or ' (it is off)'))
            return save()
        end
        if when and #args > 2 then
            a.when, a.hate = when ~= '' and when or nil, nil
            say(a.name .. ' is used ' .. ({calm = 'only out of combat', always = 'in or out of combat', [''] = magic.roles.ANYTIME[a.name] and 'in or out of combat' or 'in combat'})[when] .. (a.on and '' or ', once you switch it on'))
            return save()
        end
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
            local now = on_off(a2, profile.ws.on)
            if now == nil then return say('Use //ap ws on or off, ws tp 1500, ws first upheaval or ws use upheaval off') end
            profile.ws.on = now
            say('Weaponskills ' .. (profile.ws.on and 'ON' or 'OFF'))
        end
        save()
    end
    commands.area = function(args, a2, cmd)
        if require('lib/area').command(args, profile, say) then save() end
    end
    commands.lasts = function(args)
        local t = windower.ffxi.get_mob_by_target('t')
        require('lib/lasts').command(args, t and t.spawn_type == 16 and t.name or nil, say)
    end
    commands.spam = function(args, a2, cmd)
        local _, skill = snapshot.main_weapon()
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
        elseif a2 == 'finish' then
            local finish = on_off(args[3] and args[3]:lower(), profile.chain.finish ~= false)
            if finish == nil then return say('Use //ap sc finish on or off') end
            if finish then profile.chain.finish = nil else profile.chain.finish = false end -- only kept when it is off
            say('Your strongest weaponskill for a nearly dead enemy, instead of a new chain: ' .. (finish and 'ON' or 'OFF'))
        elseif a2 == 'breaks' then
            local once = on_off(args[3] and args[3]:lower(), profile.chain.breaks ~= false)
            if once == nil then return say('Use //ap sc breaks on or off') end
            if once then profile.chain.breaks = nil else profile.chain.breaks = false end -- only kept when it is off
            say('Full Break and the other breaks only once on each enemy: ' .. (once and 'ON' or 'OFF'))
        elseif a2 == 'off' or a2 == 'auto' or a2 == 'custom' or (n and n >= 2 and n <= chain.MAX_STEPS and n % 1 == 0) then
            profile.chain.mode = a2
            local _, skill = snapshot.main_weapon()
            if a2 ~= 'off' and skill then profile.chain.off[skill] = nil end
            say('Skillchains: ' .. view.chain_label(a2))
        else
            return say('Use //ap sc off, auto, custom, finish, breaks, or 2 to 6')
        end
        save()
    end
    commands.chain = function(args, a2, cmd)
        if not a2 then
            return say('Unknown command. Type //ap help')
        end
        local _, skill = snapshot.main_weapon()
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
        profile.chain.custom[skill], saved.custom[skill], shared.custom_pos = order, order, 1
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
    commands.gaol = function(args, a2, cmd)
        return require('lib/gaol').command(a2, say)
    end
    commands.watch = function(args, a2, cmd)
        return require('lib/watch').command(args, say)
    end
    commands.auctions = function(args, a2, cmd)
        local me = windower.ffxi.get_player()
        if me then return require('lib/myauctions').command(me.name, say) end
    end
    commands.besieged = function(args, a2, cmd)
        return require('lib/besieged').command(a2, say)
    end
    commands.sortie = function(args, a2)
        return require('lib/sortie').command(a2, windower.ffxi.get_mob_by_target('t'), say, function() switches.save() end)
    end
    commands.craft = function(args, a2, cmd)
        if fisher.busy(rod) then return say('Stop fishing first') end
        if on and a2 and a2 ~= 'stop' and a2 ~= 'off' then return say('Turn Auto off first') end
        return require('lib/crafter').command(args, os.clock(), windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('me'), windower.ffxi.get_key_items(), say)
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
    commands.needs = function(args, a2, cmd)
        return require('lib/needlist').command(args)
    end
    commands.need, commands.needlist = commands.needs, commands.needs
    commands.export = function(args, a2, cmd)
        if a2 == 'gear' or a2 == 'all' then
            local problem = require('lib/gearfit').export(say)
            return problem and say(problem)
        end
        local name = require('lib/setups').file(windower.ffxi.get_player()) .. '.json'
        windower.create_dir(windower.addon_path .. 'exports')
        local f = io.open(windower.addon_path .. 'exports/' .. name, 'wb')
        if not f then return say('Could not write the file') end
        f:write((require('lib/startlist').leave_out(export_text()))) -- it may be for somebody else
        f:close()
        return say('Saved AutoPilot/exports/' .. name)
    end
    commands.import = function(args, a2, cmd)
        local now = require('lib/setups').file(windower.ffxi.get_player())
        local name = now:match('^[^@]+') .. '.json'
        local f = io.open(windower.addon_path .. 'profiles/' .. name, 'rb')
        if not f then return say('Put the file at AutoPilot/profiles/' .. name .. ' first') end
        local text = f:read('*a')
        f:close()
        local clean_text, left = require('lib/startlist').leave_out(text)
        local ok, message = import_text(clean_text, '')
        if ok and left then say('Left out the commands it starts with: ' .. left .. '. Want them? Add them under Profiles on the page') end
        return say(message .. (ok and now:find('@') and '. It is in Main. Type //ap profile main to use it' or ''))
    end
    commands.gear = function(args, a2, cmd)
        if not a2 then
            return say('Unknown command. Type //ap help')
        end
        local mode = table.concat(args, ' ', 2):gsub('[;"]', '')
        windower.send_command('gs c ' .. (cmd == 'gear' and 'offensemode ' or 'weaponmode ') .. mode)
    end
    commands.weapon = commands.gear
    require('lib/trustpresets').setup({trust_by_name = trust_by_name, say = say, save = save, pick = pick, on_off = on_off,
        profile = function() return profile end, on = function() return on end, out = function() return data and data.party or {} end})
    commands.trust = require('lib/trustpresets').command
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
    -- cure, buff, burst and the other magic ones: lib/magiccommands.lua
    local mc = require('lib/magiccommands')
    mc.setup({profile = function() return profile end, on = function() return on end, say = say, save = save, on_off = on_off, pick = pick,
        name_and_state = name_and_state, set = set}, commands) -- no loop here: its counter would be a local too, and the main chunk has room for none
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
        if cmd == 'fight' then a2 = ({aggressive = 'any', passive = 'party', selective = 'list'})[a2] or a2 end -- the names the Combat page uses
        local new = {}
        for k, v in pairs(profile.move) do new[k] = v end
        if cmd == 'back' then
            if not tonumber(a2) then return say('Use //ap back <yalms>, 0 for never') end
            new.near = tonumber(a2)
            if new.near > 0 then new.close = false end
        elseif cmd == 'side' then new.side = a2
        elseif cmd == 'face' then
            new.face = on_off(a2, new.face)
            if new.face == nil then return say('Use //ap face on or off') end
        elseif cmd == 'fight' and a2 == 'wait' then
            if not tonumber(args[3]) then return say('Use //ap fight wait <seconds>, from 0 to 10') end
            new.wait = tonumber(args[3])
        elseif cmd == 'fight' then new.engage, new.assist = a2, a2 == 'assist' and args[3] or new.assist
        elseif cmd == 'range' then
            if not tonumber(a2) then return say('Use //ap range <yalms>, from 1 to 30') end
            new.range = tonumber(a2)
        elseif a2 == 'close' then new.run, new.close = true, true
        elseif tonumber(a2) then new.run, new.close, new.far = true, false, tonumber(a2)
        else
            new.run = on_off(a2, new.run)
            if new.run == nil then return say('Use //ap run on, off, close or a number of yalms') end
        end
        local v = profiles.extras({move = new}, known).move
        if cmd == 'side' and v.side ~= a2 then return say('Use //ap side any, opposite, front, behind, left or right') end
        if cmd == 'fight' and a2 ~= 'wait' and v.engage ~= a2 then return say('Use //ap fight off, target, party, assist <name>, list or any') end
        if v.engage == 'assist' and v.assist == '' then return say('Use //ap fight assist <name>') end
        profile.move = v
        if not profile.priority.combat then say('Combat is switched off. Type //ap combat on to use this') end
        say(('Run to enemy %s (%s), stand: %s, face enemy %s, attack: %s within %s yalms after %s seconds'):format(v.run and 'ON' or 'OFF',
            v.close and 'close enough to hit' or 'stop at ' .. v.far .. ' yalms' .. (v.near > 0 and ', back away under ' .. v.near or ''), v.side, (v.face or v.run) and 'ON' or 'OFF', v.engage == 'assist' and 'assist ' .. v.assist or v.engage, v.range, v.wait))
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
        elseif a2 == 'back' then
            local now = on_off(args[3] and args[3]:lower(), v.camp_back)
            if now == nil then return say('Use //ap camp back on or off') end
            v.camp_back = now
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
        elseif a2 == 'ws' then
            local now = on_off(args[3] and args[3]:lower(), r.ws)
            if now == nil then return say('Use //ap react ws on or off') end
            r.ws = now
        elseif not a2 or a2 == 'on' or a2 == 'off' then r.on = on_off(a2, r.on)
        elseif a2 ~= 'list' then return say('Use //ap react on, off, stun, turn, either, remove, ws or list') end
        local names, how = {}, {stun = 'stun ', turn = 'turn away from ', either = 'stun or turn away from '}
        for _, x in ipairs(profile.react.rules) do names[#names + 1] = how[x.act] .. x.move .. (x.enemy and ' by ' .. x.enemy or '') .. (x.on and '' or ' (off)') end
        say('Reactions ' .. (profile.react.on and 'ON' or 'OFF') .. (profile.react.ws and ', weaponskills too' or '') .. ': ' .. (#names > 0 and table.concat(names, ', ') or 'no moves picked yet'))
        save()
    end
    commands.reactions = commands.react
    commands.heallog = function(args, a2, cmd)
        local every = require('lib/everyjob')
        local now = on_off(a2, every.on('heallog'))
        if now == nil then return say('Use //ap heallog on or off') end
        every.set('heallog', now)
        return say('Heal log ' .. (every.on('heallog') and 'ON, in data/heals.tsv' or 'OFF') .. ', for all your characters')
    end
    commands.partylog = function(args, a2, cmd)
        local log = require(cmd == 'chatlog' and 'lib/saylog' or 'lib/partylog')
        local now = on_off(a2, log.on())
        if now == nil then return say('Use //ap ' .. cmd .. ' on or off') end
        log.switch(now, say)
    end
    commands.chatlog = commands.partylog
    commands.damagelog = function(args) require('lib/damagelog').command(args, say) end
    commands.diary = function(args, a2)
        if a2 == 'on' or a2 == 'off' then require('lib/diary').page(a2, windower.ffxi.get_player() or {name = ''}) end
        return say('Diary ' .. (require('lib/everyjob').on('diary') and 'ON, see the Diary page in //ap ui' or 'OFF'))
    end
    commands.yourturn = function(args, a2)
        local now = on_off(a2, settings.your_turn)
        if now == nil then return say('Use //ap yourturn on or off') end
        require('lib/yours').switch(now, os.clock())
        return say('What you press by hand goes first ' .. (settings.your_turn and 'ON' or 'OFF'))
    end
    commands.log = function(args, a2, cmd)
        local every = require('lib/everyjob')
        local now = on_off(a2, every.on('debufflog'))
        if now == nil then return say('Use //ap log on or off') end
        every.set('debufflog', now)
        return say('Debuff log ' .. (every.on('debufflog') and 'ON, in data/debuffs.tsv' or 'OFF') .. ', for all your characters')
    end
    commands.zone = function(args, a2, cmd)
        local every = require('lib/everyjob')
        local now = on_off(a2, every.on('zoneoff'))
        if now == nil then return say('Use //ap zone on or off') end
        every.set('zoneoff', now)
        return say((every.on('zoneoff') and 'Auto turns off when you zone' or 'Auto stays on when you zone') .. ', on every job')
    end
    commands.lowhp = function(args, a2, cmd)
        local every = require('lib/everyjob')
        local now = on_off(a2, every.on('lowhp'))
        if now == nil then return say('Use //ap lowhp on or off. Below how much HP is on the Config page: //ap ui') end
        every.set('lowhp', now)
        return say('Low HP gear ' .. (every.on('lowhp') and 'ON' or 'OFF') .. ', on every job')
    end
    commands.overlay = function(args, a2, cmd)
        if a2 == 'layout' then return say(require('lib/layouts').command({unpack(args, 3)})) end
        local done, words = set_overlay(a2, args[3] and args[3]:lower())
        if done then return end
        if words then return say(('Use //ap overlay %s %s'):format(a2, words)) end
        return say('Unknown command. Type //ap help')
    end
    commands.profile = function(args) require('lib/setups').command(args) end
    commands.profiles = commands.profile
    commands.reload = function(args, a2, cmd)
        require('lib/startlist').saving(load_profile)
        return say(profile and ('Profile ' .. profile_name .. ' loaded') or 'No profile loaded')
    end

    commands.route = function(args, a2, cmd)
        local text = require('lib/route').command(args)
        if text then say(text) end
    end
    commands.routes = commands.route

    require('lib/startlist').setup({profile = function() return profile end, run = function(args) handle(args) end, say = say, gear = gear})

    function handle(args)
        local cmd = args[1] and args[1]:lower():gsub('^[-/]+', '') or 'help' -- so -help and --help work too
        if cmd == '' or cmd == '?' or cmd == 'h' then cmd = 'help' end
        local a2 = args[2] and args[2]:lower()
        if require('lib/gm').refuses(cmd, args[2], args[3]) then return end
        local away = switches.parts.blocked(args)
        if away then return say(away) end
        local f = early[cmd]
        if f and f(args, a2, cmd) ~= false then return end
        if pass_on(cmd, args) then return end
        if not profile then load_profile() end
        if not profile then return say('Log in first') end
        f = commands[cmd] or magic.heal.KINDS[cmd] and mc.heal_kind or magic.roles.COMMANDS[cmd] and mc.role_command
        if not f then return say('Unknown command. Type //ap help') end
        return f(args, a2, cmd)
    end
end

windower.register_event('addon command', function(...) require('lib/gm').asking(handle, {...}) end)

-- Something typed with // that no addon answers to. The displays' own commands end up here, and //gs.
windower.register_event('unhandled command', function(name, ...)
    if name and name:lower() == 'fisher' then -- the separate fisher addon's commands, now that it is built in
        local away = switches.parts.refuse('autofish')
        if away then
            say(away)
            return true
        end
        local args = {...}
        local what, rest = (args[1] or ''):lower(), table.concat(args, ' ', 2)
        if what == 'start' or what == 'on' then
            if require('lib/gm').refuses('fish', 'on') then return true end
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
    ['GET /commands.js'] = page_file('commands.js', 'js'),
    ['GET /history.js'] = page_file('history.js', 'js'),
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
        local name = json.encode(require('lib/setups').current(windower.ffxi.get_player()) or '')
        return 200, 'json', '{"setup": ' .. name .. ', ' .. export_text():match('^%s*{(.*)$') -- which one it is, so it is saved to the same one
    end,
    ['POST /setup'] = function(body) -- 'use', 'new', 'rename' or 'delete', and a name
        if not profile then return 400, 'txt', 'Log in first' end
        local ok, text = require('lib/setups').ask(body:match('^(%l+)\t?([^\t\n]*)$'))
        return ok and 200 or 400, 'txt', text
    end,
    ['POST /profile'] = function(body)
        if not profile then return 400, 'txt', 'Log in first' end
        local setups, raw = require('lib/setups'), json.decode(body)
        if type(raw) == 'table' and raw.setup == nil and setups.current(windower.ffxi.get_player()) then
            return 400, 'txt', 'this page is from before you had several profiles. Reload it first'
        end
        local ok, message = import_text(body)
        return ok and 200 or 400, 'txt', message
    end,
    ['POST /camp'] = function()
        if not profile or not camp_here() then return 400, 'txt', 'Log in first' end
        return 200, 'txt', 'OK'
    end,
    ['GET /trusts'] = function() -- the trust presets, for the Trusts page
        if not profile then return 400, 'txt', 'Log in first' end
        return 200, 'json', json.encode(require('lib/trustpresets').state())
    end,
    ['POST /trusts'] = function(body)
        if not profile then return 400, 'txt', 'Log in first' end
        local problem = require('lib/trustpresets').change(json.decode(body))
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['POST /movenotes'] = function(body) -- what the moves of a monster family do, which the page read on BG Wiki
        local problem = require('lib/movenotes').learn(json.decode(body))
        return problem and 400 or 200, 'txt', problem or 'OK'
    end,
    ['GET /routes'] = function() -- the routes you recorded, for the Combat page
        local me = windower.ffxi.get_player()
        if not me then return 400, 'txt', 'Log in first' end
        return 200, 'json', json.encode(require('lib/route').state(me.name))
    end,
    ['POST /route'] = function(body) -- 'record', 'start', 'stop', 'cancel', 'rename' or 'delete', the name, and the new name
        if not profile then return 400, 'txt', 'Log in first' end
        local text, worked = require('lib/route').ask(body:match('^(%l+)\t?([^\t]*)\t?([^\t]*)$'))
        return worked and 200 or 400, 'txt', text or 'OK'
    end,
    ['POST /overlay'] = function(body)
        local what, state = body:match('^(%l+) ?(%w*)$')
        if not set_overlay(what, state ~= '' and state or nil, true) then return 400, 'txt', 'Unknown overlay setting' end
        return 200, 'txt', 'OK'
    end,
    ['GET /layouts'] = function() -- the picture of your screen with the boxes, for the Config page
        if not profile then return 400, 'txt', 'Log in first' end
        return 200, 'json', json.encode(require('lib/layouts').state())
    end,
    ['POST /layouts'] = function(body) -- 'save', 'use' or 'delete' and a name, or 'move', a box, x and y
        if not profile then return 400, 'txt', 'Log in first' end
        local layouts, key, x, y = require('lib/layouts'), body:match('^move\t(%l+)\t(%d+)\t(%d+)$')
        if key then
            local problem = layouts.move(key, x, y)
            return problem and 400 or 200, 'txt', problem or 'OK'
        end
        local problem, said = layouts.ask(body:match('^(%l+)\t([^\t\n]*)$'))
        return problem and 400 or 200, 'txt', problem or said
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
    ['POST /every'] = function(body) -- the settings for every job, on the Config page
        local text, problem = require('lib/everyjob').ask(body)
        return text and 200 or 400, 'txt', text or problem
    end,
    ['POST /gil'] = function() -- your gil for each day, on the Diary page
        local me = windower.ffxi.get_player()
        if not me then return 400, 'txt', 'Log in to a character first' end
        return 200, 'json', json.encode(require('lib/purse').state(me.name))
    end,
    ['POST /diary'] = function(body) -- the Diary page
        local text, problem = require('lib/diary').page(body, windower.ffxi.get_player())
        return text and 200 or 400, 'txt', text or problem
    end,
    ['POST /runprices'] = function(body) -- what the things from your farming runs go for, for the Diary page
        for_sale = for_sale or auction.index(res.items)
        return 200, 'json', json.encode(require('lib/runprices').state(body, res.items, for_sale))
    end,
    ['GET /met'] = function() -- the enemies you met, for the Enemy list
        local zone = res.zones[windower.ffxi.get_info().zone]
        return 200, 'json', json.encode(require('lib/met').state(zone and zone.en))
    end,
    ['GET /nms'] = function() -- the NMs of your zone right now, for the Zone page
        local d, id = displays.find('hunt'), windower.ffxi.get_info().zone
        local name = res.zones[id] and res.zones[id].en or ''
        return 200, 'json', json.encode(require('lib/zonenms').state(id, name, windower.ffxi.get_mob_array(), require('lib/met').state(name).rows,
            d.on and d.env.nms_here() or nil, d.on == true))
    end,
    ['GET /hunts'] = function() return 200, 'json', json.encode(require('lib/huntpage').state(displays.find('hunt'), windower.ffxi.get_info().zone)) end,
    ['GET /nmlist'] = function() return 200, 'txt', require('lib/nms') end, -- every NM there is, for the Hunts page. It asks once
    ['POST /hunts'] = function(body) -- your favourite NMs: an area, an NM of it or nothing for all, and on or off
        local problem = require('lib/huntpage').change(displays.find('hunt'), json.decode(body))
        if problem then return 400, 'txt', problem end
        return 200, 'json', json.encode(require('lib/huntpage').state(displays.find('hunt'), windower.ffxi.get_info().zone))
    end,
    ['GET /lasts'] = function() return 200, 'json', json.encode(require('lib/lasts').state()) end, -- how long enemies last, for the Abilities page
    ['GET /overkill'] = function() return 200, 'json', json.encode(require('lib/overkill').state()) end, -- your last weaponskills, for the Weaponskills page
    ['POST /damage'] = function(body) -- the averages of the damage log: a job, or nothing for the one you are on
        local answer, problem = require('lib/damagelog').page(body, windower.ffxi.get_player())
        return answer and 200 or 400, answer and 'json' or 'txt', answer and json.encode(answer) or problem
    end,
    ['POST /lasts'] = function(body) -- 'use', 'save' or 'auto', and the enemy
        local choice, name = body:match('^(%a+)\t([^%c]+)$')
        if not choice or not require('lib/lasts').choose(name, choice) then return 400, 'txt', 'That did not work' end
        return 200, 'json', json.encode(require('lib/lasts').state())
    end,
    ['POST /mobid'] = function(body) -- a hex ID, short number or full ID, for the Enemy list
        return 200, 'json', json.encode({rows = json.list(require('lib/mobids').find(windower.ffxi_path, windower.ffxi.get_info().zone, body))})
    end,
    ['POST /crafting'] = function(body) -- part of a name, or nothing for all you have the ingredients of
        local me, keys, bags = windower.ffxi.get_player(), windower.ffxi.get_key_items(), windower.ffxi.get_items()
        local state = require('lib/crafting').state(body, me, keys, bags, res)
        state.job = require('lib/crafter').state()
        return 200, 'json', json.encode(state)
    end,
    ['POST /craft'] = function(body) -- which recipe and how many times, or 'stop'
        local me, mob = windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('me')
        local problem = body ~= 'stop' and (fisher.busy(rod) and 'Stop fishing first' or on and 'Turn Auto off first')
            or require('lib/crafter').press(body, os.clock(), me, mob, windower.ffxi.get_key_items())
        return problem and 400 or 200, 'txt', problem or 'OK'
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
    ['POST /watch'] = function(body) -- the Watch list page, see watch.page
        local state, problem = require('lib/watch').page(body)
        return state and 200 or 400, state and 'json' or 'txt', state and json.encode(state) or problem
    end,
    ['POST /auctions'] = function() -- the My auctions page
        local me = windower.ffxi.get_player()
        if not me then return 400, 'txt', 'Log in to a character first' end
        return 200, 'json', json.encode(require('lib/myauctions').state(me.name))
    end,
    ['POST /currencies'] = function() -- the Currencies page
        local me = windower.ffxi.get_player()
        if not me then return 400, 'txt', 'Log in to a character first' end
        return 200, 'json', json.encode(require('lib/currencies').state(me.name))
    end,
    ['GET /besieged'] = function() return 200, 'json', json.encode(require('lib/besieged').state()) end,
    ['POST /besieged'] = function(body) -- 'on' or 'off', for the lines in chat
        if body ~= 'on' and body ~= 'off' then return 400, 'text', 'on or off' end
        require('lib/besieged').quiet(body == 'off')
        return 200, 'json', json.encode(require('lib/besieged').state())
    end,
    ['GET /duties'] = function() -- your assaults and Sheol Gaol, and what was found in Limbus
        local d = displays.find('limbus')
        local limbus = {on = d.on == true}
        if d.on then
            d.env.read_again()
            limbus.here, limbus.finds, limbus.others = d.env.here(), json.list(d.env.known()), d.env.others()
        end
        return 200, 'json', json.encode({assaults = require('lib/assault').state(), gaol = require('lib/gaol').state(), limbus = limbus})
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
    ['GET /worn'] = function() -- what you are wearing, for the Gear page
        local gear = require('lib/gearswap')
        return 200, 'json', json.encode(require('lib/worn').state(gear.bis(), gear.state()))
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
    ['POST /needs'] = function(body) -- the need list, on the Gear page
        local ask = json.decode(body)
        local answer, problem = require('lib/needlist').page(type(ask) == 'table' and ask or {})
        return answer and 200 or 400, answer and 'json' or 'txt', answer and json.encode(answer) or problem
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
        set_on(body == 'on', nil, true)
        return 200, 'txt', 'OK'
    end,
    ['POST /parts'] = function(body) -- the Config page: like 'fishing off', 'just fishing' or 'everything'
        local text, problem = switches.parts.change(body)
        if text then say(text) end
        return text and 200 or 400, 'txt', text or problem
    end,
    ['POST /replace'] = function(body) -- whether it closes the separate addons it does the work of: on or off
        if body ~= 'on' and body ~= 'off' then return 400, 'txt', 'Use on or off' end
        switches.file.replace_addons = body
        switches.use(true)
        switches.save()
        return 200, 'txt', body == 'on' and 'It closes the separate addons it does the work of.' or 'It leaves your separate addons alone when the game starts.'
    end,
}
switches.parts.guard(web_routes)
require('lib/gm').guard(web_routes)
require('lib/needlist').setup({say = say, now = os.clock, on = function() return switches.parts.uses('needs') end, loud = function(on) -- whether it comes by itself, or changes that
    if on ~= nil then settings.need_list = on switches.save() end
    return settings.need_list
end})

-- What a part that you switch off has to stop, and what to do for one you switch on.
do
    local given_up = { -- what a feature in Fighting stops, also when Fighting itself goes off
        routes = function()
            local text, kept = require('lib/route').ask('stop') -- a route you are recording is kept
            if kept and text then say(text) end
        end,
        skillups = function()
            local skillup = require('lib/skillup')
            if skillup.busy() then say(skillup.command({'skillup', 'stop'}, os.clock())) end
        end,
        pacts = function() require('lib/pact').stop() end,
        pulling = function()
            pulling.to, pulling.pulled = nil, nil
            if shared.attempt and shared.attempt.pull then shared.attempt = nil end -- or it would go closer for another try
        end,
        following = function()
            follow.stop()
            acting.stop_running()
        end,
    }
    switches.parts.setup({file = function() return switches.file end, settings = settings, save = function() switches.save() end,
        started = function(key) replaced.again(key) end,
        turn = { -- the features that have a switch of their own here. Like what //ap show does, without the line in chat
            show = function(on, key)
                local word = on and 'on' or 'off'
                if not set_overlay(key, word, true) then show_display(key, word) end
            end,
            gearswap = switches.turn_gearswap,
            callout = function(on) settings.callout = on switches.save() end,
            damage_log = function(on) settings.damage_log = on switches.save() end,
            sortie = function(on) settings.sortie = on switches.save() end,
            your_turn = function(on) require('lib/yours').switch(on, os.clock()) end,
        },
        stop = {
            fighting = function()
                set_on(false, 'you switched Fighting off')
                for _, key in ipairs({'routes', 'skillups', 'pacts', 'following'}) do given_up[key]() end
            end,
            routes = given_up.routes, skillups = given_up.skillups, pacts = given_up.pacts, following = given_up.following,
            combat = function()
                given_up.pulling()
                shared.homeward = nil
                acting.stop_running()
            end,
            pulling = given_up.pulling,
            camp = function() shared.camp, shared.homeward = nil, nil end,
            gear = function()
                require('lib/gearfit').stop() -- a search that is going on
                gear.linked, gear.more = false, nil
            end,
            boxes = function() placing = false end,
            fishing = function()
                fisher.stop(rod, 'you switched Fishing off')
                rod.hand, rod.status = nil, nil
                require('lib/fishmarket').stop()
            end,
            crafting = function()
                require('lib/crafter').finish('you switched Crafting off')
                require('lib/craftmarket').stop()
            end,
            fishmarket = function() require('lib/fishmarket').stop() end,
            craftmarket = function() require('lib/craftmarket').stop() end,
            autofish = function() fisher.stop(rod, 'you switched Fishing for you off') end,
            autocraft = function() require('lib/crafter').finish('you switched Crafting for you off') end,
            bestsets = function() require('lib/gearfit').stop() end,
            needs = function() require('lib/needlist').stop() end,
        }})
    -- A GM wrote to you: what has to stop, and drop what still waited. They run again at //ap gm ok, so nothing starts then.
    local why = 'everything stopped'
    require('lib/gm').setup({shared = shared, say = say, note = note, box = require('texts').new('', settings.gm_box, settings), stops = {
        {'inviting', function() require('lib/inviting').clear() end}, -- also Level Sync, calling trusts and the tells that came in
        {'your turn', function() require('lib/yours').stop(os.clock()) end},
        {'Auto', function() set_on(false, why) end},
        {'camp', function() shared.camp, shared.homeward = nil, nil end},
        {'pulling', given_up.pulling}, {'routes', given_up.routes}, {'following', given_up.following},
        {'skill-ups', given_up.skillups}, {'pacts', given_up.pacts},
        {'crafting', function()
            local crafter = require('lib/crafter')
            crafter.stop(why)
            local _, line = crafter.step(os.clock()) -- how many it made
            if line then note(line) say(line) end
        end},
        {'fishing', function() fisher.stop(rod, why) end},
        {'party posts', function() require('lib/callout').clear() require('lib/asking').clear() magic.call_line() end},
        {'the commands of your profile', function() require('lib/startlist').stop() end},
        {'GearSwap', function() gearswap.let_go() end},
        {'casting', function() shared.casting, shared.attempt, shared.ws_try, turned = nil, nil, nil, nil end},
        {'running', function() acting.stop_running() end},
    }})
end
switches.parts.upgrade()
require('lib/everyjob').setup({file = function() return switches.file end, settings = settings, profile = function() return profile end, save = function() switches.save() end,
    send = function(text) windower.send_ipc_message(text) end,
    stop = {
        lowhp = function() -- your own gear again, if the safer one is on
            if gear.before_low and (gear.offense or ''):lower() == require('lib/everyjob').low_hp().mode:lower() then -- not if you chose another since
                windower.send_command('gs c offensemode ' .. gear.before_low)
            end
            gear.before_low = nil
        end,
        diary = function() require('lib/diary').stop('Diary off') end,
    }})

require('lib/options').setup({settings = settings, save = function() switches.save() end, gear = gear, run = function(...) handle({...}) end, tracing = function() return rod.trace ~= nil end})
require('lib/inviting').setup({say = say, trust_by_name = trust_by_name, send = function(text) windower.chat.input(text) end,
    inject = function(id, packet) windower.packets.inject_outgoing(id, packet) end, ipc = function(text) windower.send_ipc_message(text) end})
windower.register_event('login', function() require('lib/keys').sync(settings) end)
require('lib/diary').listen(function() return on end)
require('lib/damagelog').listen({settings = settings, save = function() switches.save() end, gear_mode = function() return gear.offense end})
require('lib/partylog').listen()
require('lib/saylog').listen()
windower.register_event('load', function()
    require('lib/updated').start(windower.addon_path, windower.get_dir, require('lib/files').read)
    require('lib/keys').sync(settings)
    web.start(require('socket'), settings.web_port, web_routes)
    local last = windower.packets.last_incoming(0x076) -- what your party has on right now
    if last then status.packet(last, os.clock(), (windower.ffxi.get_player() or {}).id) end
    local member = windower.packets.last_incoming(0x0DD) -- the job of whoever the game told about last
    if member then status.member(member, res.jobs) end
    for _, id in ipairs({0x0DD, 0x0DF}) do -- and levels: theirs, and yours
        local told = windower.packets.last_incoming(id)
        if told then
            status.levels(id, told)
            require('lib/inviting').levels(id, told)
        end
    end
    local me = windower.ffxi.get_player()
    if me then require('lib/startlist').saving(load_profile) end -- you were in the game already: what the profile starts with has run
    local again = require('lib/again')
    if me and again.start(me.name, os.time()) and not require('lib/gm').locked() then
        coroutine.schedule(function()
            local goes, camp = again.back(again.who())
            if not goes or not profile or require('lib/gm').locked() or not switches.parts.on('fighting') then return end
            set_on(true, 'as before the reload')
            if camp then shared.camp, shared.camp_check = camp, false end
        end, again.WAIT)
    end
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
    if me and number(0x05, 4) == me.id and support.PULL_REASONS[message] then require('lib/yours').refused(support.PULL_REASONS[message]) end
    if shared.casting and me and number(0x05, 4) == me.id then acting.cast_held(message, os.clock()) end
    -- Out of range, out of sight or too far away, about the one we just tried to waltz.
    if shared.attempt and shared.attempt.waltz and me and number(0x05, 4) == me.id and target == shared.attempt.waltz.id and (message == 4 or message == 5 or message == 78 or message == 154 or message == 217 or message == 328) then shared.attempt.told = true end
    if shared.attempt and shared.attempt.pull and me and number(0x05, 4) == me.id and support.PULL_REASONS[message] then shared.attempt.pull.message = message end
    if shared.attempt and shared.attempt.attack and me and number(0x05, 4) == me.id and (target == shared.attempt.attack.id or target == me.id) then
        shared.attempt.attack.why = support.PULL_REASONS[message] or shared.attempt.attack.why
    end
    if me and target == me.id then
        local up = switches.parts.on('fishing') and fishing.skill_up(message, param, number(0x11, 4), rod.fight and rod.fight.what)
        if up then
            if fish_choices() then fishing.keep({kind = 'skill', what = up.what, detail = up.amount, bait = rod.cast and rod.cast.bait, hand = not rod.on}, catches, res) end
            note(('Fishing skill +%.1f'):format(up.amount / 10))
        end
    end
    if me and (target == me.id or number(0x05, 4) == me.id) and res.action_messages[message] then
        require('lib/trustwhy').line(shared.attempt, res.action_messages[message].en)
    end
    if track.died(message) then
        require('lib/damagelog').died(target)
        require('lib/partylog').died(number(0x05, 4), target, message, os.clock())
        require('lib/lasts').died(target, os.time())
        require('lib/overkill').died(target)
        require('lib/breaks').died(target)
        require('lib/sortie').died(target)
        require('lib/bars').died(target)
        require('lib/fightbox').died(target)
    end
    status.message(target, message, param, os.clock())
    track.message(target, message, param, os.clock(), res, who)
    require('lib/area').message(target, message, param, os.clock())
    if me and require('lib/everyjob').on('heallog') then require('lib/heallog').message(target, message, track.party_hp(me), me.main_job .. '/' .. (me.sub_job or ''), me.vitals.mpp) end
    if message == 6 or message == 20 or message == 97 then -- it died, and its number is used again
        acting.died(target)
        status.forget(target)
        shared.hunter[target] = nil
        require('lib/met').died(target, os.time())
        if switches.parts.uses('gaol') then require('lib/gaol').died(target, say) end
    end
end

windower.register_event('incoming chunk', function(id, data, _, injected)
    if id == 0x076 then status.packet(data, os.clock(), (windower.ffxi.get_player() or {}).id)
    elseif id == 0x0DD then
        status.member(data, res.jobs)
        status.levels(id, data)
        require('lib/inviting').levels(id, data)
    elseif id == 0x0DF then
        status.levels(id, data)
        require('lib/inviting').levels(id, data)
    elseif id == 0x017 and not injected then -- a tell from somebody who wants to join
        if switches.parts.uses('inviting') then require('lib/inviting').chat(data) end
    elseif id == 0x050 then require('lib/yours').wears(data, os.clock())
    elseif id == 0x063 then magic.roles.timers(data, os.time())
    elseif id == 0x056 and not injected then -- your quest log
        if switches.parts.uses('assaults') then require('lib/assault').incoming(data, say) end
        if switches.parts.uses('journal') then require('lib/journal').incoming(data) end
    elseif id == 0x05E and not injected then -- the map of the regions
        if switches.parts.uses('besieged') then require('lib/besieged').incoming(data, say) end
    elseif id == 0x05C and not injected then -- the answer to a menu, like the Pilgrim Moogle's
        if switches.parts.uses('gaol') then require('lib/gaol').incoming(data, os.time(), say) end
    elseif id == 0x04C and not injected then -- the auction house
        local me = switches.parts.uses('auctions') and windower.ffxi.get_player()
        if me then require('lib/myauctions').incoming(data, me.name, os.time(), say, require('lib/diary').auction) end
    elseif (id == 0x113 or id == 0x118) and not injected then -- the two currency menus
        local me = switches.parts.uses('currencies') and windower.ffxi.get_player()
        if me then require('lib/currencies').incoming(id, data, me.name, os.time()) end
    elseif id == 0x029 and not injected then action_message(data) end
    if not injected then
        require('lib/crafter').incoming(id, data, os.clock())
        require('lib/supplies').incoming(id, data, os.clock())
    end
    local fishes = switches.parts.on('fishing')
    local changed = fishes and fisher.incoming(rod, id, data) or nil
    local news = fishing.contest.incoming(id, data, res.items) -- what Chenon says about Fish Ranking
    if news and fishes then say(news) end
    return changed
end)

windower.register_event('incoming text', function(text, _, mode)
    if switches.parts.on('fishing') then fisher.heard(rod, text) end -- why a fish got away
    require('lib/trustwhy').heard(shared.attempt, text, mode)
end)

windower.register_event('outgoing chunk', function(id, data, _, injected)
    if switches.parts.on('fishing') then fisher.outgoing(rod, id, data, injected) end
    if not injected and switches.parts.uses('following') then follow.outgoing(id) end
    if not injected and switches.parts.uses('gaol') then require('lib/gaol').outgoing(id, data) end
end)

-- Your characters in other game windows: one walked into a zone line, or asks to be followed.
windower.register_event('ipc message', function(msg)
    if require('lib/gm').refuses_ipc(msg) then return end
    if require('lib/everyjob').hear(msg) or require('lib/inviting').ipc(msg, os.clock()) then return end
    local text = switches.parts.uses('following') and follow.ipc(msg, os.clock())
    if text then say(text) end
end)

windower.register_event('job change', function()
    fisher.stop(rod, 'you changed job')
    require('lib/crafter').stop('you changed job')
    set_on(false)
    require('lib/pact').stop()
    profile, shared.casting, shared.powers, magic.seen, shared.speed = nil, nil, {}, {}, {}
    magic.roles.clear()
    gear.linked, gear.before_low, gear.more = false, nil, nil
    gear.offense_modes, gear.weapon_modes = '', '' -- those of the job file you had
    windower.send_command('wait 4;gs c autopilot') -- a new support job doesn't start the job file again, so ask for its modes
end)

windower.register_event('zone change', function()
    require('lib/yours').stop(os.clock())
    if require('lib/inviting').busy() then say('You zoned, so it stopped inviting') end
    require('lib/inviting').clear()
    fisher.stop(rod, 'you zoned')
    require('lib/crafter').stop('you zoned')
    require('lib/pact').stop()
    require('lib/aggro').clear()
    require('lib/area').clear()
    require('lib/bars').clear()
    require('lib/lasts').clear()
    require('lib/movelog').clear()
    require('lib/fightbox').clear()
    require('lib/overkill').clear()
    require('lib/breaks').clear()
    require('lib/sortie').clear()
    require('lib/gaol').left()
    shared.chains = {}
    shared.busy_until, shared.busy_text = os.clock() + 5, 'Zoning'
    shared.trust_soon, shared.trust_full = 0, 0
    shared.backoff, shared.fails, shared.attempt, shared.trust_fails, shared.fighting, shared.left, shared.leaving = {}, {}, nil, 0, nil, nil, nil
    shared.camp, shared.homeward, shared.unreachable, pulling.pulled, pulling.to = nil, nil, {}, nil, nil
    shared.casting, shared.refused_casts = nil, 0
    status.clear()
    track.clear()
    turned = nil
    shared.hunter = {}
    follow.zoned()
    require('lib/route').zoned()
    acting.stop_running()
    if profile and require('lib/everyjob').on('zoneoff') then set_on(false, 'you zoned') end
end)

windower.register_event('logout', function()
    fisher.stop(rod, 'you logged out')
    require('lib/met').save()
    require('lib/lasts').save()
    require('lib/overkill').save()
    require('lib/route').close()
    require('lib/needlist').stop()
    require('lib/needlist').forget()
    require('lib/history').clear()
    require('lib/fightbox').clear()
    fishing.new_session() -- the next character has its own
    follow.stop()
    require('lib/inviting').clear()
    require('lib/pact').stop()
    set_on(false)
    displays.hide(false)
    displays.stop_all()
    profile, data, shared.chains, shared.hunter = nil, nil, {}, {}
    gear.linked, gear.before_low, gear.offense_modes, gear.weapon_modes = false, nil, '', ''
    shared.show_box()
    placing = false
    track.clear()
    draw_boxes()
end)

windower.register_event('unload', function()
    local goes_on = on and (require('lib/everyjob').on('stayon') or require('lib/updated').reloading(os.clock()))
    local who = goes_on and require('lib/again').who()
    if who then require('lib/again').leave(who, shared.camp, os.time()) end
    require('lib/keys').stop()
    require('lib/met').save()
    require('lib/lasts').save()
    require('lib/overkill').save()
    require('lib/crafter').stop()
    fisher.stop(rod)
    displays.stop_all()
    gearswap.stop()
    follow.stop()
    require('lib/route').close()
    acting.stop_running()
    web.stop()
end)
