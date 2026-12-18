-- What the browser page can change about each display and tool: the same choices as their own commands, with words a person can read.
-- Each one says how to look it up and how to change it, so a new line here is all a new choice needs. The page draws them by itself.
local json = require('lib/json')
local options = {}

local function config() return require('lib/displays').libs.config end
local function saved(d) return d.env.settings or d.settings[1] end
local function store(d) config().save(saved(d)) end
local function send(d, ...) require('lib/displays').command(d.addon, ...) end -- its own command, as if you typed it

-- Follows a path like 'display.text.size' in its settings. Returns the table it is in, and the last word.
local function at(d, path)
    local t = saved(d)
    for word in path:gmatch('([^.]+)%.') do t = t[word] end
    return t, path:match('[^.]+$')
end
local function read(path) return function(d) local t, k = at(d, path) return t[k] end end
-- Changes it in the settings and saves. after(d, e, value) is for what has to be told.
local function write(path, after)
    return function(d, v)
        local t, k = at(d, path)
        t[k] = v
        store(d)
        if after then after(d, d.env, v) end
    end
end
local function switch(id, label, get, set, note) return {id = id, label = label, kind = 'switch', get = get, set = set, note = note} end
-- A switch that its own command turns over. It is only sent when that changes something.
local function toggle(id, label, get, command, note) return switch(id, label, get, function(d) send(d, command) end, note) end
local function number(id, label, low, high, get, set, note) return {id = id, label = label, kind = 'number', low = low, high = high, get = get, set = set, note = note} end
-- How solid something is: 0 to 255 for the addon, 0 to 100 for you.
local function percent(id, label, low, get, set)
    return number(id, label, low, 100, function(d) return math.floor(get(d) / 255 * 100 + 0.5) end, function(d, v) set(d, math.floor(v / 100 * 255 + 0.5)) end)
end
local function global(name) return function(d) return d.env[name] == true end end
local function refresh(d) config().reload(saved(d)) end -- its boxes listen to this

local function chain_part(id, label) -- SkillChains keeps these apart for each job, and some only make sense on a few
    return {id = id, label = label, kind = 'switch',
        there = function(d) local e = d.env return e.info.job and e.default.Show[id][e.info.job] end,
        get = function(d) local e = d.env return e.settings.Show[id][e.info.job] == true end,
        set = function(d) send(d, id) end}
end
local function score(id, label) return switch(id, label, read(id), function(d, v) send(d, 'set', id, tostring(v)) end) end
local function battle(id, label, note) -- Battlemod's own commands forget these when it starts again
    return switch(id, label, global(id), function(d, v)
        d.env[id] = v
        for _, s in ipairs(d.settings) do
            if rawget(s, 'simplify') ~= nil then
                s[id] = v
                config().save(s)
                return
            end
        end
    end, note)
end
local function roll(id, label) -- these are 1 and 0
    return switch(id, label, function(d) return saved(d)[id] == 1 end, function(d, v)
        saved(d)[id] = v and 1 or 0
        config().save(saved(d), 'all')
    end)
end
local function server() return windower.ffxi.get_info().server end

local OF = {
    gear = {
        number('size', 'Size of an icon', 16, 64, read('size'), function(d, v) send(d, 'size', tostring(v)) end),
        percent('icon', 'Icons, % solid', 10, read('icon.alpha'), function(d, v) send(d, 'alpha', tostring(v)) end),
        percent('bg', 'Background, % solid', 0, read('bg.alpha'), function(d, v) send(d, 'bg', tostring(v)) end),
        toggle('ammo', 'How much ammo is left', read('show_ammo_count'), 'ammo'),
        toggle('left', 'Ammo number on the left', read('left_justify'), 'justify'),
        toggle('encumbrance', "Mark slots you can't use", read('show_encumbrance'), 'encumbrance'),
        toggle('zone', 'Hide while zoning', read('hide_on_zone'), 'hideonzone'),
        toggle('cutscene', 'Hide in cutscenes', read('hide_on_cutscene'), 'hideoncutscene'),
    },
    skillchains = {
        chain_part('weapon', 'Weaponskills that close the chain'), chain_part('spell', 'Spells that close it'), chain_part('pet', 'Pet moves that close it'),
        chain_part('burst', 'Elements to burst'), chain_part('props', 'Properties of the chain'), chain_part('step', 'Which step it is'), chain_part('timer', 'Time left'),
        switch('color', 'Colors', read('color'), write('color')),
        switch('aeonic', "Count on other people's Aeonic weapons", read('aeonic'), write('aeonic')),
        number('size', 'Size of the text', 8, 30, read('display.text.size'), write('display.text.size', function(_, e, v) e.skill_props:size(v) end)),
        {id = 'move', label = 'Move the box', act = function(d) send(d, 'move') return 'Drag the box in the game, then press this again.' end},
    },
    scoreboard = {
        number('numplayers', 'Players on the list', 1, 18, read('numplayers'), function(d, v) send(d, 'set', 'numplayers', tostring(v)) end),
        number('size', 'Size of the text', 6, 24, read('display.text.size'), write('display.text.size', refresh)),
        percent('bg', 'Background, % solid', 0, read('display.bg.alpha'), write('display.bg.alpha', refresh)),
        toggle('visible', 'Show the box', read('visible'), 'visible'),
        score('combinepets', 'Add pets together'), score('creditpetdamagetoowner', "Count a pet's damage for its owner"),
        score('showallidps', 'Damage per second of the alliance'), score('showfellow', 'Adventuring fellow'),
        score('resetfilters', 'Forget the filters at a reset'), score('oneperline', 'One player on each line of a report'), score('compactsc', 'Short skillchain damage'),
        {id = 'reset', label = 'Start again at zero', act = function(d) send(d, 'reset') return 'The scoreboard starts again.' end},
        {id = 'report', label = 'Tell the party', sure = "Say everyone's damage in party chat?", act = function(d) send(d, 'report', 'p') return 'Said in party chat.' end},
    },
    distance = {
        {id = 'mode', label = 'Color it for', kind = 'choice', note = 'Until you log out', choices = {{'Default', 'Nothing'}, {'Gun', 'Gun'}, {'Bow', 'Bow'}, {'Xbow', 'Crossbow'}, {'Magic', 'Magic'}, {'Ninjutsu', 'Ninjutsu'}},
            get = function(d) return d.env.option end, set = function(d, v) send(d, v:lower()) end},
        toggle('abilities', 'Abilities in range', global('showabilities'), 'ja', 'Until you log out'),
        toggle('height', 'Height difference', global('showheight'), 'height', 'Until you log out'),
        toggle('precise', 'All the decimals', global('precise'), 'maxdecimal', 'Until you log out'),
        number('size', 'Size of the text', 8, 40, read('main.text.size'), write('main.text.size', function(_, e, v) e.distance:size(v) end)),
        number('petsize', 'Size of the distance to your pet', 8, 40, read('pettxt.text.size'), write('pettxt.text.size', function(_, e, v) e.petdistance:size(v) end)),
    },
    tparty = {toggle('tp', "Your party's TP", read('ShowPartyTP'), 'tp'), toggle('hp', "Your target's HP%", read('ShowTargetHPPercent'), 'hp')},
    pettp = {
        switch('autocolor', 'Colors', read('autocolor'), write('autocolor')),
        number('size', 'Size of the text', 6, 30, read('text.size'), write('text.size', function(_, e, v) e.pettp:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('bg.alpha'), write('bg.alpha', function(_, e, v) e.pettp:bg_alpha(v) end)),
    },
    battlemod = {
        battle('simplify', 'Shorter lines'), battle('condensedamage', 'One line for each round of hits'), battle('sumdamage', 'Add the hits up', 'Off lists each hit'),
        battle('swingnumber', 'Number of hits'), battle('condensecrits', 'Critical hits together with normal ones'), battle('condensetargets', 'One line for several targets'),
        battle('targetnumber', 'Number of targets'), battle('condensetargetname', 'Shorter target names'), battle('commamode', 'Only commas between names'), battle('oxford', 'A comma before "and"'),
        battle('cancelmulti', 'Hide repeated lines'), battle('showownernames', 'Owner of a pet'), battle('crafting', 'Crafting results right away'),
        battle('showblocks', 'Shield blocks'), battle('showguards', 'Guarded hits'), battle('showcritws', 'Critical hits of weaponskills'), battle('showrollinfo', 'Lucky and unlucky rolls'),
        {id = 'reload', label = 'Read its color and filter files again', act = function(d) send(d, 'reload') return 'Read again.' end},
    },
    omen = {
        number('size', 'Size of the text', 6, 30, read('font_size'), write('font_size', function(_, e, v) e.image:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('bg_alpha'), write('bg_alpha', function(_, e, v) e.image:bg_alpha(v) end)),
        {id = 'flip', label = 'Hide or show the box', act = function(d) send(d) return 'Done.' end},
    },
    autora = {
        toggle('halt', 'Stop at 1000 TP', read('HaltOnTp'), 'haltontp'),
        number('delay', 'Seconds between shots', 0, 10, read('Delay'), write('Delay'), 'Raise it if shots are skipped'),
        {id = 'start', label = 'Start shooting', act = function(d) send(d, 'start') return 'Shooting while you are engaged.' end},
        {id = 'stop', label = 'Stop', act = function(d) send(d, 'stop') return 'Stopped.' end},
    },
    rolltracker = {
        toggle('autostop', 'Stop the first Double-Up on a lucky roll', read('autostopper'), 'autostop'),
        roll('fold', 'Stop the first Fold without a bust'),
        toggle('luckyinfo', 'Say the lucky and unlucky numbers', read('luckyinfo'), 'luckyinfo'),
        roll('bust', 'Say the chance to bust'), roll('effected', 'Say how many got it'),
    },
    findall = {switch('keyitems', 'Key items too', read('KeyItemDisplay'), write('KeyItemDisplay'))},
    whereisdi = {
        switch('show', 'A box with where it is', function(d) return saved(d).show == true end, function(d, v)
            send(d, v and 'show' or 'hide')
            saved(d).show = v
            store(d)
        end),
        toggle('send', 'Tell the site what you see', read('send'), 'send', 'Your server and a scrambled name, to help other players'),
        {id = 'now', label = 'Where is it now?', act = function(d) return (d.env.api.get_di_location(server())) end},
        {id = 'mireu', label = 'When was Mireu beaten?', act = function(d) return (d.env.api.get_mireu(server())) end},
    },
}

local function there(d, o) return not o.there or o.there(d) end
local function find(key, id)
    local d = OF[key] and require('lib/displays').find(key)
    if not d then return nil, 'There is no such tool' end
    if not d.on or not d.env then return nil, d.name .. ' is off' end
    for _, o in ipairs(OF[key]) do if o.id == id and there(d, o) then return d, o end end
    return nil, d.name .. ' has no such choice'
end

local function callouts(settings)
    local known, on = require('lib/callout').known(settings)
    local choices = {}
    for i, name in ipairs(known) do choices[i] = {name, name:sub(1, 1):upper() .. name:sub(2)} end
    return {key = 'callout', name = 'Ailments in party chat', actions = json.list({}),
        options = {{id = 'list', label = 'Say these', kind = 'several', choices = choices, value = json.list(on)}}}
end

-- Everything that is on and has choices, for the page.
function options.state(settings)
    local out = {}
    for _, d in ipairs(require('lib/displays').LIST) do
        if OF[d.key] and d.on and d.env then
            local t = {key = d.key, name = d.name, options = json.list({}), actions = json.list({})}
            for _, o in ipairs(OF[d.key]) do
                if there(d, o) then
                    if o.act then t.actions[#t.actions + 1] = {id = o.id, label = o.label, sure = o.sure}
                    else t.options[#t.options + 1] = {id = o.id, label = o.label, note = o.note, kind = o.kind, low = o.low, high = o.high, choices = o.choices, value = o.get(d)} end
                end
            end
            out[#out + 1] = t
        end
    end
    if settings.callout then out[#out + 1] = callouts(settings) end
    return json.list(out)
end

-- change: {key, id, value}. Returns why it didn't work, or nil.
function options.change(change, settings, save)
    local v = change.value
    if change.key == 'callout' then
        if not settings.callout then return 'That is off' end
        return require('lib/callout').choose(v, settings, save)
    end
    local d, o = find(change.key, change.id)
    if not d then return o end
    if o.act then return 'That is a button' end
    if o.kind == 'switch' and type(v) ~= 'boolean' then return 'That is on or off' end
    if o.kind == 'number' and (type(v) ~= 'number' or not (v >= o.low and v <= o.high)) then return ('%s goes from %d to %d'):format(o.label, o.low, o.high) end
    if o.kind == 'choice' then
        local ok = false
        for _, c in ipairs(o.choices) do ok = ok or c[1] == v end
        if not ok then return 'No such choice' end
    end
    if o.get(d) ~= v then o.set(d, v) end
end

-- A button. Returns what to say, or nil and why it didn't work.
function options.press(change)
    local d, o = find(change.key, change.id)
    if not d then return nil, o end
    if not o.act then return nil, 'That is not a button' end
    return tostring(o.act(d))
end

return options
