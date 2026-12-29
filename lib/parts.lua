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
        run chase back side face fight range pull camp enemy enemies react reactions route routes follow pact bp skillup skill]])},
    {key = 'gear', name = 'Changing my gear', commands = set('gear weapon gs gearswap fit best needs need needlist')},
    {key = 'boxes', name = 'Boxes on screen', are = true, displays = {'foe', 'moves', 'party', 'geo', 'countdown', 'plan',
        'gear', 'skillchains', 'scoreboard', 'distance', 'tparty', 'pettp', 'battlemod'}, commands = {}},
    {key = 'fishing', name = 'Fishing', commands = set('fish fishing')},
    {key = 'crafting', name = 'Crafting', commands = set('craft')},
    {key = 'prices', name = 'Prices', are = true, displays = {'shopprices'}, commands = set('watch')},
    {key = 'bags', name = 'Bags and treasure', are = true, displays = {'sellnpc', 'treasury', 'findall', 'dupefind', 'pouches', 'spellcheck'}, commands = {}},
    {key = 'world', name = 'World', displays = {'omen', 'limbus', 'whereisdi', 'hunt'}, commands = set('missions mission quests quest assault assaults besieged')},
    {key = 'party', name = 'Party and chat', displays = {'autojoin', 'instals', 'rolltracker'}, commands = set('callout')},
}
parts.PICKS = {fishing = {'fishing'}, farming = {'fighting', 'gear', 'boxes', 'bags'}, prices = {'prices'}} -- //ap use just ...

local by_key, by_display = {}, {}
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
local function off()
    local file, t = given.file and given.file() or {}, {}
    if type(file.parts_off) == 'string' then
        for word in file.parts_off:gmatch('%l+') do if by_key[word] then t[word] = true end end
    end
    return t
end

function parts.on(key) return not off()[key] end
function parts.any()
    local t = off()
    for _, p in ipairs(parts.LIST) do if not t[p.key] then return true end end
    return false
end
function parts.asks() return parts.on('fishing') or parts.on('crafting') or parts.on('prices') end -- may read prices on FFXIAH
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

------------------------------------------------------------------ commands of a part that is off

local function is(p) return p.name .. (p.are and ' are' or ' is') end

-- What to say when that part is off, or nil when it is on.
function parts.refuse(key)
    if key == 'fighting' and not parts.chosen() then return 'Choose what you use first: //ap ui, or //ap use everything' end
    if by_key[key] and not parts.on(key) then return ('%s off. Type //ap use %s on'):format(is(by_key[key]), key) end
end

local PLACES = set('foe moves party geo countdown plan move') -- //ap overlay foe is a box. //ap overlay small is the main one, which is always there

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
    for _, p in ipairs(parts.LIST) do if p.commands[cmd] then return parts.refuse(p.key) end end -- before the displays: //ap gear is the gear mode
    if require('lib/magiccommands').commands[cmd] or require('lib/defaults').HEALS[cmd] or require('lib/roles').COMMANDS[cmd] then return parts.refuse('fighting') end
    local d = cmd ~= '' and find(cmd)
    return d and parts.refuse(by_display[d.key]) or nil
end

-- What the page may ask of each part. An order for a part that is off is refused, from a page that is still open on it.
local ORDERS = {
    fighting = {'auto', 'camp', 'route'}, gear = {'fit', 'needs'}, fishing = {'fish', 'fishing', 'fishmarket'}, crafting = {'craft', 'crafting', 'craftmarket'}, prices = {'watch'},
    bags = {'sell', 'sell-find', 'treasure', 'treasure-find', 'ask', 'use'}, world = {'journal', 'besieged'}, party = {'join'},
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
    for key, paths in pairs(ORDERS) do for _, path in ipairs(paths) do only(path, function() return key end) end end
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

-- text: 'fishing on', 'fishing off', 'just fishing' or 'everything'. Returns what to say, or nil and why not.
function parts.change(text)
    local wanted, on = {}, {}
    if text == 'everything' then
        for _, p in ipairs(parts.LIST) do wanted[p.key] = true end
        switch(wanted)
        return 'Everything is on.'
    end
    local pick = text:match('^just (%l+)$')
    if pick then
        if not parts.PICKS[pick] then return nil, 'Use just fishing, just farming or just prices' end
        for _, key in ipairs(parts.PICKS[pick]) do wanted[key] = true end
        for _, p in ipairs(parts.LIST) do if wanted[p.key] then on[#on + 1] = p end end
        switch(wanted)
        return ('Just %s: %s on, the other %d are off.'):format(pick, names(on), #parts.LIST - #on)
    end
    local key, state = text:match('^(%l+) (%l+)$')
    if not by_key[key] or state ~= 'on' and state ~= 'off' then return nil, 'Use one of: ' .. parts.words() .. ', then on or off' end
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
        return say('Like //ap use fishing off, //ap use just fishing or //ap use everything')
    end
    if #words == 1 and by_key[words[1]] then words[2] = 'on' end
    local said, why = parts.change(table.concat(words, ' '))
    say(said or why)
end

return parts
