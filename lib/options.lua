-- What the browser page can change about each display and tool: the same choices as their own commands, with words a person can read.
-- Each one says how to look it up and how to change it, so a new line here is all a new choice needs. The page draws them by itself.
local json = require('lib/json')
local options = {}
local unpack = unpack or table.unpack
local ctx = {} -- from AutoPilot: settings, save(), gear (what GearSwap told it), run(...) for an //ap command, tracing()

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
local function battle_file(d, word) -- the last one it read with this in it: it reads them again for //bm reload
    for i = #d.settings, 1, -1 do if rawget(d.settings[i], word) ~= nil then return d.settings[i] end end
end
local function battle(id, label, note) -- Battlemod's own commands forget these when it starts again
    return switch(id, label, global(id), function(d, v)
        d.env[id] = v
        local s = battle_file(d, 'simplify')
        if not s then return end
        s[id] = v
        config().save(s)
    end, note)
end
local function group(name, list) -- folded away together on the page
    for _, o in ipairs(list) do o.group = name end
    return list
end
local function all(...)
    local t = {}
    for _, list in ipairs({...}) do for _, o in ipairs(list) do t[#t + 1] = o end end
    return t
end
-- The color of a text or a background: red, green and blue in the settings, #rrggbb for the page.
local function color(id, label, path, after)
    return {id = id, label = label, kind = 'color', get = function(d)
        local t, k = at(d, path)
        local function n(c) return math.max(0, math.min(255, math.floor(tonumber(t[k][c]) or 255))) end
        return ('#%02x%02x%02x'):format(n('red'), n('green'), n('blue'))
    end, set = function(d, v)
        local t, k = at(d, path)
        local c = {}
        for hex in v:gmatch('%x%x') do c[#c + 1] = tonumber(hex, 16) end
        t[k].red, t[k].green, t[k].blue = c[1], c[2], c[3]
        store(d)
        after(d, c[1], c[2], c[3])
    end}
end
local function list(id, label, get, set, note, hint, check) return {id = id, label = label, kind = 'list', get = function(d) return json.list(get(d)) end, set = set, note = note, hint = hint, check = check} end

-- Which lines Battlemod leaves out, by who does something. Its file has a place for each of these.
local LINES = {{'melee', 'Melee hits'}, {'ranged', 'Ranged hits'}, {'damage', 'All damage'}, {'healing', 'Healing'}, {'misses', 'Misses'}, {'items', 'Using an item'},
    {'uses', 'What an item did'}, {'readies', 'Readies a move'}, {'casting', 'Starts casting'}, {'all', 'Everything'}}
local PET_LINES = {}
for _, l in ipairs(LINES) do if l[1] ~= 'items' and l[1] ~= 'uses' then PET_LINES[#PET_LINES + 1] = l end end
local function hidden(id, label, who, lines, targets) -- targets: for enemies it depends on who they do it to
    local function places(d)
        local f = d.env.filter[who]
        if not targets then return {f} end
        local t = {}
        for i, name in ipairs(targets) do t[i] = f[name] end
        return t
    end
    return {id = 'hide_' .. id, label = label, kind = 'several', choices = lines, group = 'Lines to leave out',
        there = function(d) return type(d.env.filter) == 'table' and type(d.env.filter[who]) == 'table' end,
        get = function(d)
            local f, on = places(d)[1], {}
            for _, l in ipairs(lines) do if f[l[1]] == true then on[#on + 1] = l[1] end end
            return json.list(on)
        end,
        set = function(d, v)
            local on = {}
            for _, x in ipairs(v) do on[x] = true end
            for _, f in ipairs(places(d)) do for _, l in ipairs(lines) do f[l[1]] = on[l[1]] == true end end
            config().save(d.env.filter)
        end}
end
local function chat_color(id, label)
    return {id = 'color_' .. id, label = label, kind = 'number', low = 0, high = 508, whole = true, group = 'Colors in chat',
        there = function(d) return battle_file(d, 'mydmg') ~= nil end,
        get = function(d) return tonumber(battle_file(d, 'mydmg')[id]) or 0 end,
        set = function(d, v)
            local s = battle_file(d, 'mydmg')
            s[id] = v
            config().save(s)
            d.env.color_arr[id] = d.env.colconv(v, id)
        end}
end
local function chat_colors()
    local t = {}
    for _, c in ipairs({{'mydmg', 'Your damage'}, {'partydmg', "Your party's damage"}, {'allydmg', "Your alliance's damage"}, {'otherdmg', "Other people's damage"}, {'mobdmg', "Enemies' damage"},
        {'wscol', 'Weaponskills'}, {'abilcol', 'Abilities'}, {'spellcol', 'Spells'}, {'mobwscol', "Enemies' moves"}, {'mobspellcol', "Enemies' spells"}, {'statuscol', 'Status effects'}, {'enfeebcol', 'Debuffs'}, {'itemcol', 'Items'},
        {'mob', 'Names of enemies'}, {'other', 'Names of other people'}, {'p0', 'Your name'}}) do t[#t + 1] = chat_color(c[1], c[2]) end
    for i = 1, 5 do t[#t + 1] = chat_color('p' .. i, ('Party member %d'):format(i + 1)) end
    for i = 0, 5 do t[#t + 1] = chat_color('a1' .. i, ('Second party, %d'):format(i + 1)) end
    for i = 0, 5 do t[#t + 1] = chat_color('a2' .. i, ('Third party, %d'):format(i + 1)) end
    t[#t + 1] = {id = 'colortest', label = 'Show every color and its number in chat', group = 'Colors in chat', act = function(d) send(d, 'colortest') return 'They are in your chat log. Type the number of the one you like.' end}
    return t
end

-- findAll's box counts things while you play. Its text is made of parts like "Potion: ${all:Potion}". Parts you wrote yourself are kept.
local FREE = 'Free: ${inventory:$freespace}'
local function tracked(d)
    local names, free, own = {}, false, {}
    for part in (saved(d).Track or ''):gmatch('[^|]+') do
        part = part:match('^%s*(.-)%s*$')
        local name = part:match('^.-: %${all:([^}$]+)}$')
        if name then names[#names + 1] = name elseif part == FREE then free = true elseif part ~= '' then own[#own + 1] = part end
    end
    return names, free, own
end
local function track(d, names, free, own)
    local parts = {}
    for _, p in ipairs(own) do parts[#parts + 1] = p end
    if free then parts[#parts + 1] = FREE end
    for _, n in ipairs(names) do parts[#parts + 1] = n .. ': ${all:' .. n .. '}' end
    saved(d).Track = table.concat(parts, ' | ')
    store(d)
    refresh(d)
end

-- dupefind's lists have a number for each line, and Windower puts back lines of the usual list that are gone. So those become empty.
local USUAL = {ignore_items = 2, ignore_across = 6, ignore_players = 1, accounts = 0}
local function lines_of(name)
    return function(d)
        local at, t = {}, {}
        for k, v in pairs(saved(d)[name] or {}) do if type(v) == 'string' and v ~= '' then at[#at + 1] = {tonumber(k) or 0, v} end end
        table.sort(at, function(a, b) if a[1] ~= b[1] then return a[1] < b[1] end return a[2] < b[2] end)
        for i, x in ipairs(at) do t[i] = x[2] end
        return t
    end
end
local function set_lines(name)
    return function(d, v)
        local old, new = saved(d)[name], {}
        local most = math.max(#v, USUAL[name])
        for k in pairs(old) do most = math.max(most, tonumber(k) or 0) end
        for k in pairs(old) do old[k] = nil end
        for i = 1, most do new[i] = v[i] or '' end
        for i, x in ipairs(new) do old[name == 'accounts' and tostring(i) or i] = x end
        config().save(saved(d), 'all')
        d.env.read_ignores()
    end
end
local function an_item(d, name)
    name = name:lower()
    for _, i in pairs(require('resources').items) do if i.en:lower() == name or i.enl and i.enl:lower() == name then return end end
    return 'There is no item called ' .. name
end

-- Picking one of these does something at once, and the list goes back to its first line.
local function pick(id, label, first, choices, act, note)
    return {id = id, label = label, kind = 'choice', once = true, note = note, get = function() return '' end, set = act, choices = function(d)
        local t = {{'', first}}
        for _, c in ipairs(choices(d)) do t[#t + 1] = c end
        return t
    end}
end
local function roll(id, label) -- these are 1 and 0
    return switch(id, label, function(d) return saved(d)[id] == 1 end, function(d, v)
        saved(d)[id] = v and 1 or 0
        config().save(saved(d), 'all')
    end)
end
local function server() return windower.ffxi.get_info().server end
local function later(ask) -- a button that has to wait for a website: see options.press
    return function(d)
        local answer
        ask(d, function(text) answer = text end)
        return function() return answer end
    end
end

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
        switch('stay', 'Stay on screen without a skillchain', read('stay'), write('stay'), 'It still hides in cutscenes and while zoning'),
        chain_part('weapon', 'Weaponskills that close the chain'), chain_part('spell', 'Spells that close it'), chain_part('pet', 'Pet moves that close it'),
        chain_part('burst', 'Elements to burst'), chain_part('props', 'Properties of the chain'), chain_part('step', 'Which step it is'), chain_part('timer', 'Time left'),
        switch('color', 'Colors', read('color'), write('color')),
        switch('aeonic', "Count on other people's Aeonic weapons", read('aeonic'), write('aeonic')),
        number('size', 'Size of the text', 8, 30, read('display.text.size'), write('display.text.size', function(_, e, v) e.skill_props:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('display.bg.alpha'), write('display.bg.alpha', function(_, e, v) e.skill_props:bg_alpha(v) end)),
        color('textcolor', 'Color of the text', 'display.text', function(d, ...) d.env.skill_props:color(...) end),
        {id = 'move', label = 'Move the box', act = function(d) send(d, 'move') return 'Drag the box in the game, then press this again.' end},
    },
    scoreboard = {
        number('numplayers', 'Names on the list', 1, 18, read('numplayers'), function(d, v) send(d, 'set', 'numplayers', tostring(v)) end),
        number('size', 'Size of the text', 6, 24, read('display.text.size'), write('display.text.size', refresh)),
        percent('bg', 'Background, % solid', 0, read('display.bg.alpha'), write('display.bg.alpha', refresh)),
        color('textcolor', 'Color of the text', 'display.text', refresh), color('bgcolor', 'Color of the background', 'display.bg', refresh),
        toggle('visible', 'Show the box', read('visible'), 'visible'),
        list('filter', 'Only count damage on these enemies', function(d)
            local t = {}
            for i, p in ipairs(d.env.dps_db:get_filters()) do t[i] = p:gsub('%%(%p)', '%1') end
            return t
        end, function(d, v)
            d.env.dps_db:clear_filters()
            for _, name in ipairs(v) do d.env.dps_db:add_filter((name:gsub('%p', '%%%0'))) end
        end, 'Empty counts all of them. A part of the name is enough. Until you log out', 'Name of an enemy'),
        score('combinepets', 'Add pets together'), score('creditpetdamagetoowner', "Count a pet's damage for its owner"),
        switch('showstatus', 'Whether it is counting, and for how long', read('showstatus'), write('showstatus')),
        switch('showmobs', 'Say that all enemies count', read('showmobs'), write('showmobs'), 'With a filter on, the box always says which ones count'),
        score('showallidps', 'Damage per second of the alliance'), score('showfellow', 'Adventuring fellow'),
        score('resetfilters', 'Forget the filters at a reset'), score('oneperline', 'One player on each line of a report'), score('compactsc', 'Short skillchain damage'),
        pick('stat', 'Look something up', 'Pick a number', function()
            return {{'acc', 'Accuracy'}, {'racc', 'Ranged accuracy'}, {'wsacc', 'Weaponskill accuracy'}, {'wsavg', 'Weaponskill average'}, {'crit', 'Critical hit rate'}, {'rcrit', 'Ranged critical hit rate'},
                {'mavg', 'Melee average'}, {'mrange', 'Melee lowest and highest'}, {'critavg', 'Critical hit average'}, {'critrange', 'Critical hit lowest and highest'},
                {'ravg', 'Ranged average'}, {'rrange', 'Ranged lowest and highest'}, {'rcritavg', 'Ranged critical average'}, {'rcritrange', 'Ranged critical lowest and highest'}}
        end, function(d, v) send(d, 'stat', v) end, 'For everyone. Only you see it, in your chat log'),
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
        color('textcolor', 'Color of the text', 'text', function(d, ...) d.env.pettp:color(...) end), color('bgcolor', 'Color of the background', 'bg', function(d, ...) d.env.pettp:bg_color(...) end),
    },
    battlemod = all({
        battle('simplify', 'Shorter lines'), battle('condensedamage', 'One line for each round of hits'), battle('sumdamage', 'Add the hits up', 'Off lists each hit'),
        battle('swingnumber', 'Number of hits'), battle('condensecrits', 'Critical hits together with normal ones'), battle('condensetargets', 'One line for several targets'),
        battle('targetnumber', 'Number of targets'), battle('condensetargetname', 'Shorter target names'), battle('commamode', 'Only commas between names'), battle('oxford', 'A comma before "and"'),
        battle('cancelmulti', 'Hide repeated lines'), battle('showownernames', 'Owner of a pet'), battle('crafting', 'Crafting results right away'),
        battle('showblocks', 'Shield blocks'), battle('showguards', 'Guarded hits'), battle('showcritws', 'Critical hits of weaponskills'), battle('showrollinfo', 'Lucky and unlucky rolls'),
        {id = 'reload', label = 'Read its color and filter files again', act = function(d) send(d, 'reload') return 'Read again.' end},
    }, {
        hidden('me', 'When you do it', 'me', LINES), hidden('party', 'When your party does it', 'party', LINES), hidden('alliance', 'When your alliance does it', 'alliance', LINES), hidden('others', 'When other people do it', 'others', LINES),
        hidden('my_pet', 'When your pet does it', 'my_pet', PET_LINES), hidden('my_fellow', 'When your fellow does it', 'my_fellow', PET_LINES), hidden('other_pets', "When other people's pets do it", 'other_pets', PET_LINES),
        hidden('enemies_me', 'When enemies you fight do it to you', 'enemies', LINES, {'me'}), hidden('enemies_party', 'When they do it to your party', 'enemies', LINES, {'party'}),
        hidden('enemies_rest', 'When they do it to anyone else', 'enemies', LINES, {'alliance', 'others', 'my_pet', 'my_fellow', 'other_pets', 'enemies', 'monsters'}),
        hidden('monsters', 'When other monsters do it', 'monsters', LINES, {'me', 'party', 'alliance', 'others', 'my_pet', 'my_fellow', 'other_pets', 'enemies', 'monsters'}),
    }, chat_colors()),
    omen = {
        number('size', 'Size of the text', 6, 30, read('font_size'), write('font_size', function(_, e, v) e.image:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('bg_alpha'), write('bg_alpha', function(_, e, v) e.image:bg_alpha(v) end)),
        {id = 'flip', label = 'Hide or show the box', act = function(d) send(d) return 'Done.' end},
    },
    autora = {
        toggle('halt', 'Stop at 1000 TP', read('HaltOnTp'), 'haltontp'),
        toggle('autostart', 'Start by itself', read('AutoStart'), 'autostart', 'When you fight in range with a ranged weapon on. Alt+D stops it until the next fight'),
        {id = 'range', label = 'Shoot from', kind = 'choice', note = 'It waits until you stand there', choices = {{'any', 'Anywhere in range'}, {'good', 'Square Shot distance'}, {'best', 'True Shot distance'}},
            get = read('Range'), set = write('Range')},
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
    findall = {
        switch('keyitems', 'Key items too', read('KeyItemDisplay'), write('KeyItemDisplay')),
        switch('free', 'Count free inventory room in a box', function(d) return (select(2, tracked(d))) end, function(d, v)
            local names, _, own = tracked(d)
            track(d, names, v, own)
        end),
        list('track', 'Count these in the box', function(d) return (tracked(d)) end, function(d, v)
            local _, free, own = tracked(d)
            track(d, v, free, own)
        end, 'How many you have in all your bags, as you play. Drag the box to move it', 'Name of an item', an_item),
    },
    dupefind = {
        list('items', 'Never list these', lines_of('ignore_items'), set_lines('ignore_items'), nil, 'Name of an item', an_item),
        list('across', 'Fine to have on more than one character', lines_of('ignore_across'), set_lines('ignore_across'), 'For when you look through all your characters', 'Name of an item', an_item),
        list('players', 'Leave these characters out', lines_of('ignore_players'), set_lines('ignore_players'), nil, 'Name of a character'),
        list('accounts', 'Characters on the same account', lines_of('accounts'), set_lines('accounts'), 'They can send each other Exclusive items. One line for each account', 'Like Anna, Bob'),
    },
    sellnpc = {
        list('queue', 'Sell these once, at the next shop', function(d)
            local t, items = {}, require('resources').items
            for id in pairs(d.env.sales_que) do if items[id] then t[#t + 1] = items[id].en end end
            table.sort(t)
            return t
        end, function(d, v)
            d.env.sales_que = {}
            for _, name in ipairs(v) do d.env.check_item(name, true) end
        end, 'All of them that you carry. Sold items are gone', 'Name of an item', function(d, name) if not d.env.is_valid_item(name) then return 'A shop would not take ' .. name end end),
        pick('group', 'Add a group to that', 'Pick a group', function(d)
            local t = {}
            for name in pairs(d.env.profiles) do t[#t + 1] = {name, name:sub(1, 1):upper() .. name:sub(2)} end
            table.sort(t, function(a, b) return a[1] < b[1] end)
            return t
        end, function(d, v) send(d, v) end, 'The groups are in data/sellnpc/profiles.lua'),
    },
    treasury = {switch('verbose', 'Say more in chat about what it does', read('Verbose'), write('Verbose'))},
    shopprices = {
        switch('stacks', 'The price of a stack too', read('stacks'), function(d) send(d, 'stacks') end, 'Takes twice as long for things that stack'),
        toggle('bag', 'My own items too', read('bag'), 'bag', 'When you pick one to sell, the box says if the NPC or the auction house pays more'),
        number('hours', 'Hours to keep a price', 1, 168, read('hours'), write('hours'), 'After that it asks FFXIAH again, and shows the old one until then'),
        number('size', 'Size of the text', 6, 30, read('box.text.size'), write('box.text.size', function(d, e, v)
            e.box:size(v)
            store(d)
        end)),
        percent('bg', 'Background, % solid', 0, read('box.bg.alpha'), write('box.bg.alpha', function(d, e, v)
            e.box:bg_alpha(v)
            store(d)
        end)),
    },
    limbus = {
        switch('show', 'A box while you are in Limbus', read('show'), write('show', function(d, e) e.draw() end), 'The floor you are on, and what was found'),
        switch('tell', 'Say it in chat', read('tell'), write('tell')),
        switch('others', 'What other players found, on the page', read('others'), write('others'), 'From vana-portal.com. It is read while the Limbus page is open, and told nothing about you'),
        {id = 'copy', label = 'Copy the list for Discord', act = function(d) return d.env.copy() end},
        number('most', 'Lines in the box', 1, 20, read('most'), write('most')),
        number('hours', 'Hours to remember a find', 1, 168, read('hours'), write('hours')),
        number('size', 'Size of the text', 6, 30, read('box.text.size'), write('box.text.size', function(d, e, v) e.box:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('box.bg.alpha'), write('box.bg.alpha', function(d, e, v) e.box:bg_alpha(v) end)),
    },
    points = {
        switch('show', 'The box', read('show'), write('show', function(d, e) e.redraw() end), 'It comes with the first points you get. //pw says the same in chat'),
        switch('damage', 'The scoreboard in it too', read('damage'), write('damage', function(d, e) e.redraw() end), 'One box for both, while the scoreboard is on. Off gives the scoreboard its own box back'),
        number('size', 'Size of the text', 6, 30, read('box.text.size'), write('box.text.size', function(d, e, v) e.box:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('box.bg.alpha'), write('box.bg.alpha', function(d, e, v) e.box:bg_alpha(v) end)),
    },
    hunt = {
        switch('show', 'A box while you hunt', read('show'), write('show', function(d, e) e.redraw() end), 'Your favourites there: when each one can be back, what it drops, and your keys'),
        {id = 'drops', label = 'Drops in the box', kind = 'choice', note = 'Each on a line of its own. Green is yours, grey you miss', get = read('drops'),
            choices = {{'close', 'Only of the NM you are close to'}, {'all', 'Of all your favourites there'}, {'none', 'None'}}, set = write('drops', function(d, e) e.redraw() end)},
        switch('respawn', 'How long each one takes to come back', read('respawn'), write('respawn', function(d, e) e.redraw() end), 'A line in the box like Respawn: 17 to 20 minutes. The countdowns are there without it'),
        switch('elsewhere', 'Timers from other areas in the box', read('elsewhere'), write('elsewhere', function(d, e) e.redraw() end)),
        switch('tell', 'Say it in chat', read('tell'), write('tell'), 'When an NM is near you or can be back, and when a chest has a minute left'),
        number('size', 'Size of the text', 6, 30, read('box.text.size'), write('box.text.size', function(d, e, v) e.box:size(v) end)),
        percent('bg', 'Background, % solid', 0, read('box.bg.alpha'), write('box.bg.alpha', function(d, e, v) e.box:bg_alpha(v) end)),
    },
    whereisdi = {
        switch('show', 'A box with where it is', function(d) return saved(d).show == true end, function(d, v)
            send(d, v and 'show' or 'hide')
            saved(d).show = v
            store(d)
        end),
        toggle('chat', 'Say it in chat when it moves', read('chat'), 'chat', 'Only you see it. It asks the site once a minute'),
        toggle('send', 'Tell the site what you see', read('send'), 'send', 'Your server and a scrambled name, to help other players'),
        {id = 'now', label = 'Where is it now?', act = later(function(d, done) d.env.api.get_di_location(server(), done) end)},
        {id = 'mireu', label = 'When was Mireu beaten?', act = later(function(d, done) d.env.api.get_mireu(server(), done) end)},
    },
}

-- AutoPilot's own things that are not in the profile. The same words, but d is only there to fill its place.
local function set(name) return function(_, v) ctx.settings[name] = v ctx.save() end end
local function run(...)
    local words = {...}
    return function() ctx.run(unpack(words)) end
end
local function gs(id, label, command, said, sure) return {id = id, label = label, sure = sure, there = function() return ctx.gear.more ~= nil end, act = function() windower.send_command('gs ' .. command) return said end} end
local function split(text)
    local t = {}
    for x in (text or ''):gmatch('[^,]+') do t[#t + 1] = {x, x} end
    return t
end
local function follow_says(...) return (require('lib/follow').command({'follow', ...}, ctx.settings, ctx.save)) end
local function key(id, label)
    return {id = id, label = label, kind = 'choice', choices = function() return require('lib/keys').CHOICES end, get = function() return ctx.settings[id] or '' end, set = function(_, v)
        local other = id == 'ui_key' and 'auto_key' or 'ui_key'
        if v ~= '' and ctx.settings[other] == v then return 'The other one has that key' end
        set(id)(nil, v)
        require('lib/keys').sync(ctx.settings)
    end}
end
local OWN = {
    {key = 'follow', name = 'Following', of = function() return {
        {id = 'who', label = 'Follow this player', kind = 'text', hint = 'A name', get = function() return require('lib/follow').following() or '' end, set = function(_, v)
            if v == '' then return ctx.run('follow', 'off') end
            if not v:match('^%a+$') or #v < 3 or #v > 15 then return 'A name has 3 to 15 letters' end
            ctx.run('follow', v)
            local now = require('lib/follow').following() -- still the last one if it didn't take this name
            if not now or now:sub(1, #v):lower() ~= v:lower() then return "You can't follow " .. v end
        end},
        number('gap', 'Yalms away to stop', 1, 20, function() return ctx.settings.follow_gap end, set('follow_gap')),
        {id = 'target', label = 'Follow my target', act = function() return follow_says('t') end},
        {id = 'off', label = 'Stop following', there = function() return require('lib/follow').following() ~= nil end, act = function() ctx.run('follow', 'off') return 'Stopped following.' end},
        {id = 'me', label = 'My other characters follow me', act = function() return follow_says('me') end},
        {id = 'meoff', label = 'They stop', act = function() return follow_says('me', 'off') end},
    } end},
    {key = 'inviting', name = 'Invite by tell', of = function()
        local inviting = require('lib/inviting')
        local now = inviting.choices()
        local sync = {{'off', 'Off'}, {'joined', 'Whoever joined'}, {'lowest', 'The lowest level'}}
        for _, n in ipairs(now.allowed) do sync[#sync + 1] = {n, n} end
        if #now.sync > 3 and now.sync ~= 'joined' and now.sync ~= 'lowest' then -- a name that isn't on the list
            local there = false
            for _, x in ipairs(sync) do there = there or x[1] == now.sync end
            if not there then sync[#sync + 1] = {now.sync, now.sync} end
        end
        local function most(role, label)
            local o = number(role, label, 0, 5, function() return now.limits[role] end, function(_, v) return inviting.set_limit(role, v) end)
            o.whole = true
            return o
        end
        return {
            switch('on', 'Invite players who send me a tell', function() return now.on end, function(_, v) inviting.turn(v) end),
            {id = 'word', label = 'The word they have to say', kind = 'text', get = function() return now.word end, set = function(_, v) return inviting.set_word(v) end},
            list('allowed', 'Players who may ask', function() return now.allowed end, function(_, v) return inviting.set_allowed(v) end, nil, 'Character name'),
            {id = 'sync', label = 'Level Sync to', kind = 'choice', choices = sync, get = function() return now.sync end, set = function(_, v) return inviting.set_sync(v) end},
            most('carry', 'Most players to carry'), most('healer', 'Most healers'), most('dps', 'Most DPS'),
            list('first', 'Trusts that come first with players', function() return now.first end, function(_, v) return inviting.set_first(#v > 0 and table.concat(v, ', ') or 'none') end,
                'From the top. Of the healers only one is called, when nobody heals', 'Trust name'),
            {id = 'syncnow', label = 'Set Level Sync now', act = function() return inviting.sync_now() end},
            {id = 'stop', label = 'Stop inviting', there = inviting.busy, act = function() inviting.stop() return 'Stopped.' end},
        }
    end},
    {key = 'trustorder', name = 'Trust priorities', of = function()
        local presets = require('lib/trustpresets')
        local function names(id, label, note)
            return list(id, label, function() return presets.names(id) end, function(_, v) return presets.set_names(id, #v > 0 and table.concat(v, ', ') or 'none') end, note, 'Trust name')
        end
        return {
            names('priority', 'Who gets a place first', 'From the top. Healers stay home when a player heals, and players take the place of a trust with their job'),
            names('first', 'Called before the others', 'The sooner you call a trust, the closer it follows you'),
        }
    end},
    {key = 'modes', name = 'Gear', of = function()
        local g, t = ctx.gear, {}
        if not g.linked then return t end
        local function mode(word, label, choices, now, command)
            if #choices < 2 then return end
            t[#t + 1] = {id = word, label = label, kind = 'choice', choices = choices, get = function() return now end, set = function(_, v) windower.send_command('gs c ' .. command .. ' ' .. v) end}
        end
        mode('gear', 'Gear', split(g.offense_modes), g.offense, 'offensemode')
        mode('weapon', 'Weapon', split(g.weapon_modes), g.weapon, 'weaponmode')
        for _, m in ipairs(g.more or {}) do mode(m.word, m.name, split(m.choices), m.value, m.word) end
        local modes = require('lib/gearmodes')
        for _, kind in ipairs({'gear', 'weapon'}) do
            local choices, now = modes.choices(kind)
            if choices then
                t[#t + 1] = {id = 'profile_' .. kind, label = (kind == 'gear' and 'Gear' or 'Weapon') .. ' for this profile', kind = 'choice', choices = choices,
                    note = 'Put on when you switch to this profile', get = function() return now end, set = function(_, v) return modes.choose(kind, v) end}
            end
        end
        for _, o in ipairs({
            gs('hold', 'Keep on what I am wearing, or let go', 'c hold', 'Press it again to go back to automatic.'), gs('auto', 'Automatic again', 'c auto', 'AutoPilot picks your gear again.'),
            gs('fish', 'Fishing rod on or off', 'c fish', 'Put your bait or lure on yourself. The rod stays on until you fight.'),
            gs('warp', 'Warp', 'c warp', 'Putting on your Warp Ring.', 'Use your Warp Ring now?'), gs('holla', 'Holla', 'c holla', 'Putting on the ring.', 'Teleport to Holla now?'),
            gs('dem', 'Dem', 'c dem', 'Putting on the ring.', 'Teleport to Dem now?'), gs('mea', 'Mea', 'c mea', 'Putting on the ring.', 'Teleport to Mea now?'),
            gs('list', 'List my modes and keys in chat', 'c modes', 'They are in your chat log.'), gs('reload', 'Read my job file again', 'reload', 'Reading it again.')}) do t[#t + 1] = o end
        return t
    end},
    {key = 'keys', name = 'Keys', of = function() return {key('auto_key', 'Start and stop Auto'), key('ui_key', 'Open this page')} end},
    {key = 'versions', name = 'Whose version', of = function()
        local displays, t = require('lib/displays'), {}
        for _, d in ipairs(displays.LIST) do
            if displays.has_original(d) or displays.picked_original(ctx.settings, d.key) then
                t[#t + 1] = {id = d.key, label = d.name, kind = 'choice', choices = {{'ours', "AutoPilot's"}, {'original', "Windower's own"}},
                    get = function() return displays.picked_original(ctx.settings, d.key) and 'original' or 'ours' end,
                    set = function(_, v)
                        local problem = displays.pick_original(ctx.settings, d, v == 'original')
                        if problem then return problem end
                        ctx.save()
                    end}
            end
        end
        return t
    end},
    {key = 'trouble', name = 'Finding a problem', of = function() return {
        switch('trace', 'Write down what happens while I fish', function() return ctx.tracing() end, run('fish', 'trace'), 'In data/fishing_trace.txt'),
        {id = 'export', label = 'Save this profile to the exports folder', act = function() ctx.run('export') return 'Saved in AutoPilot/exports.' end},
    } end},
}

OWN[#OWN + 1] = {key = 'sortie', name = 'Sortie, burst first', of = function()
    if not ctx.settings.sortie then return {} end
    local function below(id, label, note)
        local o = number(id, label, 0, 99, function() return ctx.settings['sortie_' .. id] end, function(_, v) ctx.settings['sortie_' .. id] = v ctx.save() end, note)
        o.whole = true
        return o
    end
    return {below('low', 'Hold back below this HP%', 'For weaponskills whose damage it does not know yet, and for other damage'),
        below('turn', 'Turn away below this HP%', 'Your swings stop then. 0 is never')}
end}

local function there(d, o) return not o.there or o.there(d) end
local function choices_of(d, o) return type(o.choices) == 'function' and o.choices(d) or o.choices end
local function describe(key, name, d, all)
    local t = {key = key, name = name, options = json.list({}), actions = json.list({})}
    for _, o in ipairs(all) do
        if there(d, o) then
            if o.act then t.actions[#t.actions + 1] = {id = o.id, label = o.label, sure = o.sure, group = o.group}
            else t.options[#t.options + 1] = {id = o.id, label = o.label, note = o.note, kind = o.kind, low = o.low, high = o.high, choices = choices_of(d, o), hint = o.hint, group = o.group, once = o.once, value = o.get(d)} end
        end
    end
    return t
end
local OWN_PART = {follow = 'following', inviting = 'inviting', trustorder = 'trusts', modes = 'gear', sortie = 'sortie'}
local function find(key, id)
    local off = require('lib/parts').refuse(OWN_PART[key] or key == 'shopprices' and 'prices')
    if off then return nil, off end
    for _, own in ipairs(OWN) do
        if own.key == key then
            for _, o in ipairs(own.of()) do if o.id == id and there(nil, o) then return {own = true, name = own.name}, o end end
            return nil, own.name .. ' has no such choice'
        end
    end
    local d = OF[key] and require('lib/displays').find(key)
    if not d then return nil, 'There is no such tool' end
    if not d.on or not d.env or not require('lib/parts').runs(d.key) then return nil, d.name .. ' is off' end
    for _, o in ipairs(OF[key]) do if o.id == id and there(d, o) then return d, o end end
    return nil, d.name .. ' has no such choice'
end

local function callouts(settings)
    local known, on = require('lib/callout').known(settings)
    local choices = {}
    for i, name in ipairs(known) do choices[i] = {name, require('lib/callout').LABEL[name] or name:sub(1, 1):upper() .. name:sub(2)} end
    return {key = 'callout', name = 'Ailments in party chat', actions = json.list({}),
        options = {{id = 'list', label = 'Say these', kind = 'several', choices = choices, value = json.list(on)},
            {id = 'stun', label = 'Ask for Stun when the enemy starts one of these moves', kind = 'list', hint = 'Like Mega Scissors',
                value = json.list(require('lib/callout').stuns(settings, require('resources')))}}}
end

-- Everything that is on and has choices, for the page.
function options.state()
    local settings = ctx.settings
    local out = {}
    for _, d in ipairs(require('lib/displays').LIST) do
        if OF[d.key] and d.on and d.env and require('lib/parts').runs(d.key) then
            out[#out + 1] = describe(d.key, d.name, d, OF[d.key])
        end
    end
    for _, own in ipairs(OWN) do out[#out + 1] = describe(own.key, own.name, nil, own.of()) end
    if settings.callout and require('lib/parts').on('party') then out[#out + 1] = callouts(settings) end
    return json.list(out)
end

local MOST = 60
local function check_several(d, o, v)
    if type(v) ~= 'table' then return 'That is a list' end
    local n, known, had = 0, {}, {}
    for k, x in pairs(v) do
        n = n + 1
        if type(k) ~= 'number' or type(x) ~= 'string' then return 'That is a list of names' end
    end
    if n ~= #v or n > MOST then return ('At most %d'):format(MOST) end
    for _, c in ipairs(o.kind == 'several' and choices_of(d, o) or {}) do known[c[1]] = true end
    for _, x in ipairs(o.kind == 'list' and o.get(d) or {}) do had[x] = true end -- what is already there may stay
    for _, x in ipairs(v) do
        if o.kind == 'several' then
            if not known[x] then return 'No such choice' end
        elseif not had[x] then
            if #x > 60 or not x:match("^[%w][%w ',.:+/()&-]*$") then return 'Only letters and numbers, at most 60' end
            local problem = o.check and o.check(d, x)
            if problem then return problem end
        end
    end
end

-- Called once at the start.
function options.setup(with) ctx = with end

-- change: {key, id, value}. Returns why it didn't work, or nil.
function options.change(change)
    local v, settings, save = change.value, ctx.settings, ctx.save
    if change.key == 'callout' then
        if not settings.callout then return 'That is off' end
        if change.id == 'stun' then return require('lib/callout').choose_stuns(v, settings, require('resources'), save) end
        return require('lib/callout').choose(v, settings, save)
    end
    local d, o = find(change.key, change.id)
    if not d then return o end
    if o.act then return 'That is a button' end
    if o.kind == 'switch' and type(v) ~= 'boolean' then return 'That is on or off' end
    if o.kind == 'number' and (type(v) ~= 'number' or not (v >= o.low and v <= o.high)) then return ('%s goes from %d to %d'):format(o.label, o.low, o.high) end
    if o.kind == 'choice' then
        local ok = false
        for _, c in ipairs(choices_of(d, o)) do ok = ok or c[1] == v end
        if not ok then return 'No such choice' end
    end
    if o.kind == 'number' and o.whole and v % 1 ~= 0 then return o.label .. ' is a whole number' end
    if o.kind == 'color' and not (type(v) == 'string' and v:match('^#%x%x%x%x%x%x$')) then return 'That is not a color' end
    if o.kind == 'text' and not (type(v) == 'string' and #v <= 40 and v:match("^[%w '.-]*$")) then return 'Only letters and numbers' end
    if o.kind == 'several' or o.kind == 'list' then
        local problem = check_several(d, o, v)
        if problem then return problem end
    elseif o.get(d) == v then return end
    local problem = o.set(d, v)
    return type(problem) == 'string' and problem or nil
end

-- A button. Returns what to say, or nil and why it didn't work.
-- What a button said. If it has to wait for a website: a function that gives the answer, or nil as long as there is none.
function options.press(change)
    local d, o = find(change.key, change.id)
    if not d then return nil, o end
    if not o.act then return nil, 'That is not a button' end
    local said = o.act(d)
    return type(said) == 'function' and said or tostring(said)
end

-- dupefind's accounts, one text of names for each.
function options.accounts()
    local d = require('lib/displays').find('dupefind')
    return d.on and d.env and lines_of('accounts')(d) or {}
end

return options
