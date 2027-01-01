-- The parts of AutoPilot you can switch on and off, on the Config page and with //ap use. A part that is off does nothing.
-- Everything that acts asks here. Something runs when its part is on and its own switch is on, and this never changes that own switch.
-- setup() gives what it needs from AutoPilot.lua: file() is what is in data/switches.xml, for all your characters. This never talks to the game itself.
local parts = {}

local function set(text)
    local t = {}
    for word in text:gmatch('%S+') do t[word] = true end
    return t
end

-- In the order of the page. are = more than one thing, for "are off". commands are its //ap commands, and those of its displays are added below.
parts.LIST = {
    {key = 'fighting', name = 'Fighting', displays = {'autora'}, commands = set([[on off toggle combat ja ws area lasts spam sc chain trust trusts med medicine food order hold
        run chase back side face fight range pull camp enemy enemies react reactions route routes follow pact bp skillup skill damagelog yourturn]])},
    {key = 'gear', name = 'Changing my gear', commands = set('gear weapon gs gearswap fit best needs need needlist')},
    {key = 'boxes', name = 'Boxes on screen', are = true, displays = {'foe', 'moves', 'party', 'geo', 'countdown', 'supplies', 'plan',
        'gear', 'skillchains', 'scoreboard', 'distance', 'tparty', 'pettp', 'points', 'battlemod'}, commands = {}},
    {key = 'fishing', name = 'Fishing', commands = set('fish fishing')},
    {key = 'crafting', name = 'Crafting', commands = set('craft')},
    {key = 'prices', name = 'Prices', are = true, displays = {'shopprices'}, commands = set('watch auctions')},
    {key = 'bags', name = 'Bags and treasure', are = true, displays = {'sellnpc', 'treasury', 'findall', 'dupefind', 'pouches', 'spellcheck'}, commands = {}},
    {key = 'world', name = 'World', displays = {'omen', 'limbus', 'whereisdi', 'hunt'}, commands = set('missions mission quests quest assault assaults gaol besieged sortie')},
    {key = 'party', name = 'Party and chat', displays = {'autojoin', 'instals', 'rolltracker'}, commands = set('callout invite')},
}
parts.PICKS = {fishing = {'fishing'}, farming = {'fighting', 'gear', 'boxes', 'bags'}, prices = {'prices'}} -- //ap use just ...

-- What is inside the parts, each with one switch, in the order of the page. docs/index.html has the same list, with a line about each.
-- show = its key in settings.show, if it is a box, display or tool. where = who else keeps its switch. The others are in features_off.
-- are = more than one thing. commands = its //ap commands. needs = another one it can't work without.
-- A new feature: a line here, one on the page, and parts.uses(key) where it works, or a line in COPY if a profile has its switch for each job.
parts.FEATURES = {
    {key = 'yourturn', name = 'Your turn', part = 'fighting', where = 'your_turn'}, -- each character has its own
    {key = 'weaponskills', name = 'Weaponskills', part = 'fighting', are = true, commands = set('ws spam')},
    {key = 'areaws', name = 'Area weaponskills', part = 'fighting', are = true, commands = set('area')},
    {key = 'skillchains', name = 'Skillchains', part = 'fighting', are = true, commands = set('sc chain')},
    {key = 'abilities', name = 'Abilities', part = 'fighting', are = true, commands = set('ja')},
    {key = 'react', name = 'Reactions', part = 'fighting', are = true, commands = set('react reactions')},
    {key = 'combat', name = 'Starting fights and moving', part = 'fighting', commands = set('combat run chase back side face fight range enemy enemies')},
    {key = 'pulling', name = 'Pulling', part = 'fighting', needs = 'combat', commands = set('pull')},
    {key = 'camp', name = 'Camp', part = 'fighting', needs = 'combat', commands = set('camp')},
    {key = 'routes', name = 'Routes', part = 'fighting', are = true, needs = 'combat', commands = set('route routes')},
    {key = 'following', name = 'Following', part = 'fighting', commands = set('follow')},
    {key = 'autora', name = 'AutoRA', part = 'fighting', show = 'autora'},
    {key = 'damagelog', name = 'Damage log', part = 'fighting', where = 'damage_log'}, -- each character has its own
    {key = 'healing', name = 'Healing', part = 'fighting', commands = set('cure cures heal status removal raise helper helpers cura waltz blue')},
    {key = 'buffs', name = 'Buffs', part = 'fighting', are = true, commands = set('buff buffs')},
    {key = 'bursts', name = 'Magic bursts', part = 'fighting', are = true, commands = set('burst bursts mb')},
    {key = 'debuffs', name = 'Debuffs', part = 'fighting', are = true, commands = set('debuff debuffs dispel')},
    {key = 'songs', name = 'Songs', part = 'fighting', are = true, commands = set('song songs sing')},
    {key = 'rolls', name = 'Rolls', part = 'fighting', are = true, commands = set('roll rolls')},
    {key = 'geo', name = 'Geomancy', part = 'fighting', commands = set('geo geomancy')},
    {key = 'runes', name = 'Runes', part = 'fighting', are = true, commands = set('rune runes')},
    {key = 'pacts', name = 'Blood pacts', part = 'fighting', are = true, commands = set('pact bp')},
    {key = 'skillups', name = 'Summoning skill-ups', part = 'fighting', are = true, commands = set('skillup skill')},
    {key = 'trusts', name = 'Trusts', part = 'fighting', are = true, commands = set('trust trusts')},
    {key = 'medicine', name = 'Medicine', part = 'fighting', commands = set('med medicine')},
    {key = 'food', name = 'Food', part = 'fighting', commands = set('food')},
    {key = 'gearswap', name = 'GearSwap', part = 'gear', where = 'gearswap'},
    {key = 'worn', name = 'What you are wearing', part = 'gear'},
    {key = 'bestsets', name = 'Best sets', part = 'gear', are = true, commands = set('fit best')},
    {key = 'needs', name = 'Need list', part = 'gear', commands = set('needs need needlist')},
    {key = 'foe', name = 'Debuffs on your target', part = 'boxes', are = true, show = 'foe'},
    {key = 'moves', name = 'Enemy moves', part = 'boxes', are = true, show = 'moves'},
    {key = 'partydebuffs', name = 'Debuffs on your party', part = 'boxes', are = true, show = 'party'},
    {key = 'geobox', name = 'Geomancy box', part = 'boxes', show = 'geo'},
    {key = 'countdown', name = 'Timers', part = 'boxes', are = true, show = 'countdown'},
    {key = 'supplies', name = 'Supplies', part = 'boxes', are = true, show = 'supplies'},
    {key = 'plan', name = 'Priority list', part = 'boxes', show = 'plan'},
    {key = 'equipment', name = 'Equipment', part = 'boxes', show = 'gear'},
    {key = 'chainbox', name = 'Skillchain box', part = 'boxes', show = 'skillchains'},
    {key = 'scoreboard', name = 'Scoreboard', part = 'boxes', show = 'scoreboard'},
    {key = 'distance', name = 'Distance', part = 'boxes', show = 'distance'},
    {key = 'tparty', name = 'Party TP', part = 'boxes', show = 'tparty'},
    {key = 'pettp', name = 'Pet', part = 'boxes', show = 'pettp'},
    {key = 'points', name = 'Points an hour', part = 'boxes', are = true, show = 'points'},
    {key = 'battlemod', name = 'Battlemod', part = 'boxes', show = 'battlemod'},
    {key = 'autofish', name = 'Fishing for you', part = 'fishing'},
    {key = 'fishlog', name = 'Fishing log', part = 'fishing'},
    {key = 'fishmarket', name = 'Fish market', part = 'fishing'},
    {key = 'contest', name = 'Fish Ranking reminder', part = 'fishing', where = 'contest'},
    {key = 'autocraft', name = 'Crafting for you', part = 'crafting', commands = set('craft')},
    {key = 'craftmarket', name = 'Craft market', part = 'crafting'},
    {key = 'shopprices', name = 'Shop prices', part = 'prices', are = true, show = 'shopprices'},
    {key = 'trends', name = 'Market trends', part = 'prices', are = true},
    {key = 'watch', name = 'Watch list', part = 'prices', where = 'watch', commands = set('watch')},
    {key = 'auctions', name = 'My auctions', part = 'prices', are = true, commands = set('auctions')},
    {key = 'sellnpc', name = 'SellNPC', part = 'bags', show = 'sellnpc'},
    {key = 'treasury', name = 'Treasury', part = 'bags', show = 'treasury'},
    {key = 'findall', name = 'findAll', part = 'bags', show = 'findall'},
    {key = 'dupefind', name = 'dupefind', part = 'bags', show = 'dupefind'},
    {key = 'pouches', name = 'Pouches', part = 'bags', show = 'pouches'},
    {key = 'spellcheck', name = 'SpellCheck', part = 'bags', show = 'spellcheck'},
    {key = 'currencies', name = 'Currencies', part = 'bags', are = true},
    {key = 'hunts', name = 'Hunts', part = 'world', are = true, show = 'hunt'},
    {key = 'killtimers', name = 'Kill timers', part = 'world', are = true, needs = 'hunts'}, -- see displays/hunt/hunt.lua
    {key = 'omen', name = 'Omen', part = 'world', show = 'omen'},
    {key = 'limbus', name = 'Limbus', part = 'world', show = 'limbus'},
    {key = 'assaults', name = 'Assaults', part = 'world', are = true, commands = set('assault assaults')},
    {key = 'gaol', name = 'Sheol Gaol', part = 'world', commands = set('gaol')},
    {key = 'besieged', name = 'Besieged', part = 'world', commands = set('besieged')},
    {key = 'sortie', name = 'Sortie, burst first', part = 'world', where = 'sortie'}, -- each character has its own
    {key = 'whereisdi', name = 'Domain Invasion', part = 'world', show = 'whereisdi'},
    {key = 'journal', name = 'Missions and quests', part = 'world', are = true, commands = set('missions mission quests quest')},
    {key = 'clock', name = "Vana'diel clock", part = 'world'},
    {key = 'zone', name = 'Zone page', part = 'world'},
    {key = 'autojoin', name = 'Party invites', part = 'party', are = true, show = 'autojoin'},
    {key = 'inviting', name = 'Invite by tell', part = 'party', commands = set('invite')},
    {key = 'instals', name = 'instaLS', part = 'party', show = 'instals'},
    {key = 'rolltracker', name = 'RollTracker', part = 'party', show = 'rolltracker'},
    {key = 'callout', name = 'Ailments in party chat', part = 'party', are = true, where = 'callout'},
}

local by_key, by_display = {}, {}
local feature, feature_of = {}, {} -- by its key, and by the key of its display
for _, f in ipairs(parts.FEATURES) do
    feature[f.key] = f
    if f.show then feature_of[f.show] = f end
end
for _, p in ipairs(parts.LIST) do
    by_key[p.key] = p
    for _, d in ipairs(p.displays or {}) do by_display[d] = p.key end
end

local given = {}
function parts.setup(with) given = with end

------------------------------------------------------------------ somebody new

local known = true
-- there: whether this PC had settings of AutoPilot before it started. Somebody new has everything off until they choose.
function parts.look(there)
    known = there == true
    return known
end
function parts.at_first() -- what is off to begin with, for data/switches.xml
    local out = {}
    if not known then for i, p in ipairs(parts.LIST) do out[i] = p.key end end
    return table.concat(out, ',')
end
function parts.chosen() return not (given.file and given.file().parts_chosen == false) end

------------------------------------------------------------------ what is on

-- What is off, {[key] = true}. Only words it knows count, so a missing or damaged choice leaves everything on.
local parts_text, parts_away -- it is asked for many times a second, so it is only read again when it changed
local function off() -- only to look at
    local text = given.file and given.file().parts_off
    if type(text) ~= 'string' then text = '' end
    if text ~= parts_text then
        parts_text, parts_away = text, {}
        for word in text:gmatch('%l+') do if by_key[word] then parts_away[word] = true end end
    end
    return parts_away
end

function parts.on(key) return not off()[key] end
function parts.any()
    local t = off()
    for _, p in ipairs(parts.LIST) do if not t[p.key] then return true end end
    return false
end

-- The switches of features that are kept somewhere else. Each gives whether it is on.
local ELSEWHERE = {
    your_turn = function() return (given.settings and given.settings.your_turn) ~= false end,
    damage_log = function() return (given.settings and given.settings.damage_log) ~= false end,
    gearswap = function() return (given.settings and given.settings.gearswap) ~= false end,
    callout = function() return (given.settings and given.settings.callout) == true end,
    sortie = function() return (given.settings and given.settings.sortie) == true end,
    watch = function() return require('lib/watch').on() end,
    contest = function() return not require('lib/contest').silent() end,
}
local last_text, last_off -- it is asked for many times a second, so it is only read again when it changed
local function words_off() -- the features in features_off, {[key] = true}. Only to look at
    local text = given.file and given.file().features_off
    if type(text) ~= 'string' then text = '' end
    if text ~= last_text then
        last_text, last_off = text, {}
        for word in text:gmatch('%l+') do if feature[word] then last_off[word] = true end end
    end
    return last_off
end
-- Whether a feature is switched on itself, whatever its part is.
function parts.own(key)
    local f = feature[key]
    if f.show then return (given.settings and given.settings.show[f.show]) == true end
    if f.where then return ELSEWHERE[f.where]() end
    return not words_off()[key]
end
-- Whether a feature does its work: its part is on, and so is its own switch, and that of the one it needs.
function parts.uses(key)
    local f = feature[key]
    return parts.on(f.part) and parts.own(key) and (not f.needs or parts.own(f.needs))
end

-- What to change in a profile when a feature is off. Each job has a switch of its own for these, and that one is never touched.
-- Where in the profile, and what to put there.
-- A function gets what is there now, and gives what to put there.
local HEALS_ONLY = {['Afflatus Solace'] = true, Devotion = true, ['Divine Caress'] = true, ['Divine Seal'] = true, Martyr = true}
local function not_healing(list) -- Light Arts, Accession and the others help your buffs too
    local out = {}
    for _, name in ipairs(list or {}) do if not HEALS_ONLY[name] then out[#out + 1] = name end end
    return out
end
local COPY = {
    weaponskills = {{'ws', 'on', false}, {'react', 'ws', false}},
    areaws = {{'area', 'on', false}},
    skillchains = {{'chain', 'mode', 'off'}},
    abilities = {{'abilities', {}}}, -- only your list: rolls, runes and waltzes are abilities too
    react = {{'react', 'on', false}},
    combat = {{'move', 'engage', 'off'}, {'move', 'run', false}, {'move', 'face', false}, {'move', 'side', 'any'},
        {'priority', 'combat', true}}, -- off, that one stops following too
    pulling = {{'move', 'pull', 'on', false}},
    camp = {{'move', 'camp', false}, {'move', 'camp_back', false}},
    healing = {{'magic', 'cures', 'on', false}, {'magic', 'raise', 'on', false}, {'magic', 'removal', 'on', false}, {'magic', 'cura', 'on', false},
        {'magic', 'waltz', 'on', false}, {'magic', 'blue', 'on', false}, {'magic', 'helpers', 'list', not_healing}},
    buffs = {{'magic', 'buffs', 'on', false}},
    bursts = {{'magic', 'burst', 'on', false}},
    debuffs = {{'magic', 'debuffs', 'on', false}, {'magic', 'dispel', 'on', false}, {'magic', 'burst', 'debuffs', false}},
    songs = {{'magic', 'songs', 'on', false}},
    rolls = {{'magic', 'rolls', 'on', false}},
    geo = {{'magic', 'geo', 'on', false}},
    runes = {{'magic', 'runes', 'on', false}},
    trusts = {{'trusts', 'on', false}, {'trusts', 'from', 'own'}}, -- nor the ones of a preset
    medicine = {{'medicine', 'on', false}},
    food = {{'medicine', 'food', false}},
}
-- The profile for whatever decides or acts: yours, or a copy in which the features that are off are switched off.
-- Only what changes is copied. It is made each time, as a command can change your profile at any moment. Never save this one.
function parts.profile(p)
    if not p then return p end
    local out, ours = p, {}
    local function own(t) -- a copy of that table, once
        if ours[t] then return t end
        local c = {}
        for k, v in pairs(t) do c[k] = v end
        ours[c] = true
        return c
    end
    for _, f in ipairs(parts.FEATURES) do
        if COPY[f.key] and not parts.uses(f.key) then
            out = own(out)
            out.away = out.away or {}
            out.away[f.key] = true -- for the boxes, which list what is on
            for _, change in ipairs(COPY[f.key]) do
                local t, n = out, #change
                for i = 1, n - 2 do
                    if type(t[change[i]]) ~= 'table' then t = nil break end
                    t[change[i]] = own(t[change[i]])
                    t = t[change[i]]
                end
                local key, value = change[n - 1], change[n]
                if t and type(value) == 'function' then value = value(t[key]) end
                if t then t[key] = value end
            end
        end
    end
    local away = out.away
    if away and away.healing and away.buffs and away.bursts and away.debuffs and out.magic and out.magic.helpers then -- nothing left for them to help
        out.magic.helpers.on = false
    end
    return out
end
-- May read prices on FFXIAH
function parts.asks()
    for _, key in ipairs({'fishmarket', 'craftmarket', 'shopprices', 'trends', 'watch', 'auctions'}) do if parts.uses(key) then return true end end
    return false
end
function parts.of(display) return by_display[display] end

-- A box, display or tool: whether it does its work.
function parts.runs(display)
    local part = by_display[display]
    return (given.settings and given.settings.show[display] or false) and (not part or parts.on(part))
end
-- Whether it has to be there at all. Shop prices also keeps the prices for the market, Diary and Gear pages.
function parts.loaded(display)
    if display == 'shopprices' then return parts.any() end
    return parts.runs(display)
end

function parts.state()
    local out = {}
    for i, p in ipairs(parts.LIST) do out[i] = {p.key, parts.on(p.key)} end
    return out
end

function parts.features() -- the features with their own switches, for the page
    local out = {}
    for i, f in ipairs(parts.FEATURES) do out[i] = {f.key, parts.own(f.key)} end
    return out
end

------------------------------------------------------------------ commands of a part that is off

local function is(p) return p.name .. (p.are and ' are' or ' is') end

-- The same for a display or tool, by its key in settings.show.
function parts.refuse_display(display) return feature_of[display] and parts.refuse(feature_of[display].key) end

-- What to say when that part or feature is off, or nil when it is on.
function parts.refuse(key)
    local f = feature[key]
    if f then
        local away = parts.refuse(f.part)
        if away then return away end
        if parts.own(key) then return f.needs and parts.refuse(f.needs) or nil end
        return ('%s off. Type //ap use %s on'):format(is(f), f.name:lower())
    end
    if key == 'fighting' and not parts.chosen() then return 'Choose what you use first: //ap ui, or //ap use everything' end
    if by_key[key] and not parts.on(key) then return ('%s off. Type //ap use %s on'):format(is(by_key[key]), key) end
end

local PLACES = set('foe moves party geo countdown supplies plan move') -- //ap overlay foe is a box. //ap overlay small is the main one, which is always there

-- A command of a feature that is off by itself. The ones that switch it on have to work, and those of the displays say it in AutoPilot.lua.
local function feature_away(cmd, a2)
    if cmd == 'fish' or cmd == 'fishing' then
        if a2 == 'contest' or a2 == 'skill' then return end
        return parts.refuse(a2 == 'log' and 'fishlog' or 'autofish')
    end
    if cmd == 'watch' and (a2 == 'on' or a2 == 'off') then return end
    for _, f in ipairs(parts.FEATURES) do if f.commands and f.commands[cmd] then return parts.refuse(f.key) end end
end

-- args: the words after //ap. Returns what to say instead when its part is off, or nil.
function parts.blocked(args)
    local cmd, a2 = (args[1] or ''):lower():gsub('^[-/]+', ''), (args[2] or ''):lower()
    if cmd == 'gs' and table.concat(args, ' ', 2):find(',', 1, true) then return end -- GearSwap tells its modes this way
    if cmd == 'overlay' then return PLACES[a2] and parts.refuse('boxes') or nil end
    local find = require('lib/displays').find
    if cmd == 'show' then
        local d = a2 ~= '' and find(a2)
        return parts.refuse(d and by_display[d.key] or a2 == 'all' and 'boxes' or '')
    end
    for _, p in ipairs(parts.LIST) do if p.commands[cmd] then return parts.refuse(p.key) or feature_away(cmd, a2) end end -- before the displays: //ap gear is the gear mode
    if require('lib/magiccommands').commands[cmd] or require('lib/defaults').HEALS[cmd] or require('lib/roles').COMMANDS[cmd] then return parts.refuse('fighting') or feature_away(cmd, a2) end
    local d = cmd ~= '' and find(cmd)
    return d and parts.refuse(by_display[d.key]) or nil
end

-- What the page may ask of each part or feature. An order for one that is off is refused, from a page that is still open on it.
local ORDERS = {
    fighting = {'auto'}, camp = {'camp'}, routes = {'route'}, trusts = {'trusts'}, bestsets = {'fit'}, needs = {'needs'}, autofish = {'fish'}, fishing = {'fishing'}, fishlog = {'fishlog'}, fishmarket = {'fishmarket'},
    autocraft = {'craft', 'crafting'}, craftmarket = {'craftmarket'}, watch = {'watch'}, auctions = {'auctions'}, currencies = {'currencies'},
    bags = {'sell', 'sell-find', 'treasure', 'treasure-find', 'ask', 'use'}, journal = {'journal'}, besieged = {'besieged'}, party = {'join'},
}
local SWITCHES = {gearswap = 'gear', callout = 'party'} -- on the page these are switched like a display

function parts.guard(routes)
    local function only(path, part_of)
        local answer = routes['POST /' .. path]
        routes['POST /' .. path] = function(body)
            local no = parts.refuse(part_of(body))
            if no then return 400, 'txt', no end
            return answer(body)
        end
    end
    for key, paths in pairs(ORDERS) do for _, path in ipairs(paths) do
        only(path, function(body) return path == 'watch' and (body == 'on' or body == 'off') and 'prices' or key end) -- the switch on that page
    end end
    only('overlay', function(body) return PLACES[body:match('^%l+')] and 'boxes' end)
    only('show', function(body)
        local key = body:match('^%l+') or ''
        return SWITCHES[key] or by_display[key]
    end)
end

------------------------------------------------------------------ switching

local function names(list) -- Fishing, Crafting and World are
    local out, last = {}, list[#list]
    for i = 1, #list - 1 do out[i] = list[i].name end
    if #list == 1 then return is(last) end
    return table.concat(out, ', ') .. ' and ' .. last.name .. ' are'
end

-- wanted: {[key] = true}. Saves it, then stops and starts what changed.
local function switch(wanted)
    local was, list = off(), {}
    for _, p in ipairs(parts.LIST) do if not wanted[p.key] then list[#list + 1] = p.key end end
    given.file().parts_off, given.file().parts_chosen = table.concat(list, ','), true
    given.save()
    for _, p in ipairs(parts.LIST) do
        if not wanted[p.key] and not was[p.key] and given.stop[p.key] then given.stop[p.key]() end
        if wanted[p.key] and was[p.key] then given.started(p.key) end
    end
end

-- A key or a name as somebody types it, without its marks: "vana'diel clock" and "vanadiel clock" are the same.
local function plain(text) return (text:lower():gsub("[^%w ]", '')) end
-- The feature with that key or name, or the display with that command. Or nil.
local function find_feature(text)
    text = plain(text)
    if feature[text] then return feature[text] end
    for _, f in ipairs(parts.FEATURES) do if plain(f.name) == text then return f end end
    local d = require('lib/displays').find(text)
    return d and feature_of[d.key]
end

-- Changes the switch of a feature, wherever it is kept. Its part stays as it is.
local function put(f, on)
    local own = f.show and 'show' or f.where
    if own == 'watch' then require('lib/watch').switch(on)
    elseif own == 'contest' then require('lib/contest').quiet(not on)
    elseif own and given.turn then given.turn[own](on, f.show) -- AutoPilot.lua has more to do for these
    elseif own then
        if f.show then given.settings.show[f.show] = on else given.settings[f.where] = on end
        given.save()
    else
        local away, list = words_off(), {}
        for _, x in ipairs(parts.FEATURES) do
            local is_off = away[x.key]
            if x == f then is_off = not on end
            if is_off then list[#list + 1] = x.key end
        end
        given.file().features_off = table.concat(list, ',')
        given.save()
    end
end

local function change_feature(f, on)
    local worked = {}
    for _, x in ipairs(parts.FEATURES) do if (x == f or x.needs == f.key) and parts.uses(x.key) then worked[#worked + 1] = x.key end end
    put(f, on)
    for _, key in ipairs(not on and worked or {}) do if given.stop[key] then given.stop[key]() end end
    if on and not parts.on(f.part) then
        local p = by_key[f.part]
        return ('%s on, but %s off. Type //ap use %s on'):format(is(f), is(p), p.key)
    end
    if on and f.needs and not parts.own(f.needs) then return ('%s on, but %s'):format(is(f), parts.refuse(f.needs)) end
    return ('%s %s.'):format(is(f), on and 'on' or 'off')
end

-- Once, for the version that gave each feature its own switch: Shop prices off also stopped these two, so they start off then.
-- Say it here when a feature gets a switch and used to stop with another one.
function parts.upgrade()
    local file = given.file()
    if file.took_features then return end
    file.took_features = true
    if known and given.settings.show.shopprices == false then
        put(feature.trends, false)
        put(feature.watch, false)
    end
    given.save()
end

-- text: 'fishing on', 'watch list off', 'just fishing' or 'everything'. Returns what to say, or nil and why not.
function parts.change(text)
    local wanted, on = {}, {}
    if text == 'everything' then
        for _, p in ipairs(parts.LIST) do wanted[p.key] = true end
        switch(wanted)
        local n = 0
        for _, f in ipairs(parts.FEATURES) do if not parts.own(f.key) then n = n + 1 end end
        if n == 0 then return 'Everything is on.' end
        return ('Every part is on. %d %s off: //ap use says which.'):format(n, n == 1 and 'feature inside stays' or 'features inside stay')
    end
    local pick = text:match('^just (%l+)$')
    if pick then
        if not parts.PICKS[pick] then return nil, 'Use just fishing, just farming or just prices' end
        for _, key in ipairs(parts.PICKS[pick]) do wanted[key] = true end
        for _, p in ipairs(parts.LIST) do if wanted[p.key] then on[#on + 1] = p end end
        switch(wanted)
        return ('Just %s: %s on, the other %d are off.'):format(pick, names(on), #parts.LIST - #on)
    end
    local key, state = text:match("^(%l[%l' -]*) (%l+)$")
    local f = key and not by_key[key] and find_feature(key)
    if f and (state == 'on' or state == 'off') then return change_feature(f, state == 'on') end
    if key and not by_key[key] and (state == 'on' or state == 'off') then
        local said = require('lib/everyjob').change(key, state == 'on')
        if said then return said end
    end
    if not by_key[key] or state ~= 'on' and state ~= 'off' then return nil, 'Use one of: ' .. parts.words() .. ', or a feature like omen, then on or off' end
    for _, p in ipairs(parts.LIST) do wanted[p.key] = parts.on(p.key) end
    wanted[key] = state == 'on'
    switch(wanted)
    return ('%s %s.'):format(is(by_key[key]), state)
end

function parts.words()
    local out = {}
    for i, p in ipairs(parts.LIST) do out[i] = p.key end
    return table.concat(out, ', ')
end

-- //ap use ...
function parts.command(args, say)
    local words = {}
    for i = 2, #args do words[#words + 1] = args[i]:lower() end
    if #words == 0 then
        local on, away = {}, {}
        for _, p in ipairs(parts.LIST) do
            local list = parts.on(p.key) and on or away
            list[#list + 1] = p.name .. ' (' .. p.key .. ')'
        end
        say('On: ' .. (#on > 0 and table.concat(on, ', ') or 'nothing'))
        say('Off: ' .. (#away > 0 and table.concat(away, ', ') or 'nothing'))
        local inside = {}
        for _, f in ipairs(parts.FEATURES) do if parts.on(f.part) and not parts.own(f.key) then inside[#inside + 1] = f.name end end
        if #inside > 0 then say('Switched off inside: ' .. table.concat(inside, ', ')) end
        return say('Like //ap use fishing off, //ap use watch list off, //ap use just fishing or //ap use everything')
    end
    if words[#words] ~= 'on' and words[#words] ~= 'off' and words[1] ~= 'just' and (by_key[words[1]] and #words == 1 or find_feature(table.concat(words, ' '))
        or require('lib/everyjob').find(table.concat(words, ' '))) then
        words[#words + 1] = 'on'
    end
    local said, why = parts.change(table.concat(words, ' '))
    say(said or why)
end

return parts
