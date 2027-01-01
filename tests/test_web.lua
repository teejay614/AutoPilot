-- The browser page: every address it uses, what it may change, and who may not.
start_addon()
become('WAR', 'SAM')
play(2)
local json = require('lib/json')
local function ask(method, path, body)
    local code, text = browse(method, path, body)
    if code ~= 200 then error(('%s %s answered %s: %s'):format(method, path, tostring(code), tostring(text)), 2) end
    return text
end

test('the page and its files are there', function()
    check(ask('GET', '/'):find('<html'), 'no page')
    check(#ask('GET', '/data.js') > 1000, 'no data.js')
    check(#ask('GET', '/examples.js') > 100, 'no examples.js')
    check(ask('GET', '/commands.js'):find('const COMMANDS = ', 1, true), 'no commands.js')
    check(ask('GET', '/history.js'):find('const HISTORY = ', 1, true), 'no history.js')
end)

test('the page knows which version of the addon runs', function()
    check(ask('GET', '/state'):find('version\t' .. _addon.version, 1, true), 'no version')
end)

test('every address the page uses exists', function()
    local page, n = read_file(windower.addon_path .. 'docs/index.html'), 0
    for path in page:gmatch("fetch%('([%l-]+)'") do
        n = n + 1
        if path ~= 'items' then ask('GET', '/' .. path) end
    end
    for path in page:gmatch("post%('([%l-]+)'") do
        n = n + 1
        check(browse('POST', '/' .. path, 'nonsense') ~= 404, 'the page uses ' .. path .. ', which the addon does not know')
    end
    check(n >= 12, 'only found ' .. n .. ' addresses in the page')
end)

test('other websites get nothing', function()
    same(browse('GET', '/state', '', {Origin = 'https://example.com'}), 403, 'from another website')
    same(browse('GET', '/state', '', {Host = 'example.com'}), 403, 'under another name')
    same(browse('POST', '/auto', 'on', {Origin = 'https://example.com'}), 403, 'a button from another website')
    same(browse('POST', '/auto', 'on', {Origin = false}), 403, 'a button from nowhere')
    same(said('Auto ON'), nil, 'in chat')
    same(browse('GET', '/../AutoPilot.lua'), 404, 'a file outside docs')
    same(browse('POST', '/profile', ('x'):rep(200000)), 413, 'far too much')
end)

test('Auto, boxes and tools have working switches', function()
    ask('POST', '/auto', 'on')
    check(said('Auto ON'), 'Auto is not on')
    ask('POST', '/auto', 'off')
    ask('POST', '/overlay', 'small')
    same(browse('POST', '/overlay', 'huge'), 400, 'a box that is not there')
    ask('POST', '/show', 'dupefind on')
    play(1)
    same(require('lib/displays').find('dupefind').on, true, 'dupefind')
    same(browse('POST', '/show', 'nothing on'), 400, 'a tool that is not there')
end)

test('a profile goes out, changes and comes back', function()
    local p = json.decode(ask('GET', '/profile'))
    same(p.job, 'WAR', 'job')
    p.ws.tp = 1234
    ask('POST', '/profile', json.encode(p))
    same(json.decode(ask('GET', '/profile')).ws.tp, 1234, 'TP')
    check(not ask('GET', '/profile'):find('Tester'), 'your name is in your profile')
end)

test("a bad profile changes nothing, and can't bring code or unknown names", function()
    local before = ask('GET', '/profile')
    same(browse('POST', '/profile', 'os.exit()'), 400, 'code')
    same(browse('POST', '/profile', '{"app": "Other"}'), 400, "another program's file")
    local p = json.decode(before)
    p.job = 'WHM'
    same(browse('POST', '/profile', json.encode(p)), 400, 'for another job')
    same(json.decode(ask('GET', '/profile')).ws.tp, 1234, 'TP')
    p.job = 'WAR'
    p.abilities[1].name = 'x"; os.exit()'
    p.ws.tp = 1e9
    check(ask('POST', '/profile', json.encode(p)):find('not in this game'), 'it does not say what it skipped')
    same(json.decode(ask('GET', '/profile')).ws.tp, 3000, 'TP')
end)

test('a profile that goes out and comes back keeps every setting', function()
    local function flat(v, at, out)
        if type(v) == 'table' then for k, x in pairs(v) do flat(x, at .. '.' .. tostring(k), out) end else out[at] = tostring(v) end
        return out
    end
    for _, jobs in ipairs({{'WAR', 'SAM'}, {'WHM', 'SCH'}, {'BRD', 'DNC'}, {'COR', 'NIN'}, {'GEO', 'RDM'}, {'RUN', 'BLU'}}) do
        become(jobs[1], jobs[2])
        play(1)
        local before = ask('GET', '/profile')
        ask('POST', '/profile', before)
        local a, b = flat(json.decode(before), '', {}), flat(json.decode(ask('GET', '/profile')), '', {})
        for k, x in pairs(a) do same(b[k], x, jobs[1] .. k) end
        for k, x in pairs(b) do same(a[k], x, jobs[1] .. k) end
    end
    become('WAR', 'SAM')
    play(1)
end)

test('Selling: the list, your bag, searching, and changing it', function()
    carry(1, 'Bat Wing', 12)
    carry(2, 'Fire Crystal', 4)
    carry(3, 'Bat Fang', 3, 5) -- in your bazaar
    local s = json.decode(ask('GET', '/lists')).sell
    same(s.on and s.auto, true, 'selling')
    same(#s.list, 2, 'on the list')
    same(s.list[1].name, 'Bat Fang', 'first on the list')
    same(#s.bag, 2, 'in your bag')
    same(s.bag[1].count, 12, 'bat wings')
    local crystal = id_of('items', 'Fire Crystal')
    ask('POST', '/sell', json.encode({add = crystal}))
    same(#json.decode(ask('GET', '/lists')).sell.list, 3, 'after adding one')
    check(read_file(windower.addon_path .. 'data/sellnpc/Tester.json'):find('Fire Crystal'), 'it was not saved')
    ask('POST', '/sell', json.encode({remove = crystal, auto = false}))
    s = json.decode(ask('GET', '/lists')).sell
    same(#s.list, 2, 'after removing it')
    same(s.auto, false, 'selling')
    same(json.decode(ask('POST', '/sell-find', 'fire cry'))[1].name, 'Fire Crystal', 'found first')
    same(#json.decode(ask('POST', '/sell-find', '')), 0, 'found without a word')
end)

test('Selling: no to what shops do not take, and to nonsense', function()
    for id, item in pairs(require('resources').items) do
        if type(item) == 'table' and item.flags and item.flags['No NPC Sale'] then
            same(browse('POST', '/sell', json.encode({add = id})), 400, item.en)
            break
        end
    end
    same(browse('POST', '/sell', json.encode({add = 999999})), 400, 'an item that is not there')
    same(browse('POST', '/sell', 'x'), 400, 'nonsense')
    same(#json.decode(ask('GET', '/lists')).sell.list, 2, 'on the list')
end)

test('Party invites: lists, names and modes', function()
    local j = json.decode(ask('GET', '/lists')).join
    same(j.mode, 'whitelist', 'mode')
    same(j.whitelist[1], 'Goodfriend', 'who may invite you')
    ask('POST', '/join', json.encode({list = 'blacklist', add = 'badGUY'}))
    ask('POST', '/join', json.encode({mode = 'blacklist', decline = true}))
    j = json.decode(ask('GET', '/lists')).join
    same(j.blacklist[1], 'Badguy', 'the name')
    same(j.mode, 'blacklist', 'mode')
    same(j.decline, true, 'declining')
    ask('POST', '/join', json.encode({list = 'blacklist', remove = 'Badguy'}))
    same(#json.decode(ask('GET', '/lists')).join.blacklist, 0, 'after removing')
    same(browse('POST', '/join', json.encode({list = 'whitelist', add = 'x y'})), 400, 'not a name')
    same(browse('POST', '/join', json.encode({list = 'friends', add = 'Goodguy'})), 400, 'not a list')
    same(browse('POST', '/join', json.encode({mode = 'all'})), 400, 'not a mode')
end)

local function treasury() return json.decode(ask('GET', '/lists')).treasure end
local function names(list)
    local t = {}
    for i, x in ipairs(list) do t[i] = x.name end
    return table.concat(t, ', ')
end

test('Treasure: the lists, moving between them, groups and switches', function()
    local t = treasury()
    same(t.on, true, 'Treasury')
    same(names(t.pass), 'Bat Wing', 'on the pass list')
    local wing = id_of('items', 'Bat Wing')
    ask('POST', '/treasure', json.encode({list = 'lot', add = wing}))
    t = treasury()
    same(names(t.lot), 'Bat Wing', 'on the lot list')
    same(#t.pass, 0, 'left on the pass list')
    check(read_file(windower.addon_path .. 'data/treasury.xml'):find('<Lot>Bat Wing</Lot>'), 'it was not saved')
    ask('POST', '/treasure', json.encode({list = 'pass', group = 'crystals'}))
    same(#treasury().pass, 8, 'crystals')
    ask('POST', '/treasure', json.encode({list = 'pass', remove = 'Fire Crystal'}))
    same(#treasury().pass, 7, 'after taking one off')
    ask('POST', '/treasure', json.encode({list = 'pass', clear = true}))
    ask('POST', '/treasure', json.encode({list = 'lot', clear = true, stack = false, delay = 5}))
    t = treasury()
    same(#t.pass + #t.lot + #t.drop, 0, 'after emptying them')
    same(t.stack, false, 'stacking')
    same(t.delay, 5, 'delay')
    same(json.decode(ask('POST', '/treasure-find', 'bat win'))[1].name, 'Bat Wing', 'found')
end)

test('Treasure: the pool, and no to nonsense', function()
    local done = {}
    for _, what in ipairs({'lot_item', 'pass_item'}) do windower.ffxi[what] = function(slot) done[#done + 1] = what .. ' ' .. slot end end
    game.items.treasure[4] = {item_id = id_of('items', 'Potion'), timestamp = 9}
    game.items.treasure[2] = {item_id = id_of('items', 'Bat Wing'), timestamp = 5}
    game.party.p0.lots = {[2] = 300}
    local pool = treasury().pool
    same(names(pool), 'Bat Wing, Potion', 'oldest first')
    same(pool[1].state .. pool[1].lot .. pool[2].state, 'lot300open', 'what you chose')
    ask('POST', '/treasure', json.encode({pool = 'lot', slot = 4, id = id_of('items', 'Potion')}))
    same(table.concat(done, ', '), 'lot_item 4', 'lotted')
    same(browse('POST', '/treasure', json.encode({pool = 'pass', slot = 4, id = id_of('items', 'Bat Wing')})), 400, 'something else in that place')
    done = {}
    ask('POST', '/treasure', json.encode({pool = 'lotall'}))
    same(table.concat(done, ', '), 'lot_item 4', 'lotting on all')
    for _, bad in ipairs({'x', '{"list": "keep", "add": 4112}', '{"list": "lot", "add": 999999}', '{"list": "lot", "group": "all"}', '{"delay": 99}', '{"pool": "eat"}'}) do
        same(browse('POST', '/treasure', bad), 400, bad)
    end
    game.items.treasure, game.party.p0.lots = {}, nil
end)

test('every choice of every display and tool can be changed from the page, and changed back', function()
    local displays = require('lib/displays')
    for _, key in ipairs(displays.KEYS) do ap('show ' .. key .. ' on') end
    ap('callout on')
    play(3)
    local function all()
        local t = {}
        for _, tool in ipairs(json.decode(ask('GET', '/tools'))) do for _, o in ipairs(tool.options) do t[tool.key .. ' ' .. o.id] = {tool.key, o} end end
        return t
    end
    local function text(v) return type(v) == 'table' and table.concat(v, ',') or tostring(v) end
    local before, n = all(), 0
    for what, x in pairs(before) do
        local key, o, new = x[1], x[2], nil
        if o.kind == 'switch' then new = not o.value
        elseif o.kind == 'number' then new = o.value + 1 <= o.high and o.value + 1 or o.value - 1
        elseif o.kind == 'choice' then new = o.choices[2][1]
        elseif o.kind == 'color' then new = '#102030'
        elseif o.kind == 'text' then new = 'Joachim'
        elseif o.kind == 'several' then new = json.list({o.choices[2][1]})
        else new = json.list({o.id == 'accounts' and 'Anna, Bob' or o.id == 'players' and 'Anna' or (what == 'inviting first' or key == 'trustorder') and 'Joachim' or what == 'callout stun' and 'Big Scissors' or 'Potion'}) end
        n = n + 1
        ask('POST', '/tool', json.encode({key = key, id = o.id, value = new}))
        if not o.once then same(text(all()[what][2].value), text(new), what) end
        ask('POST', '/tool', json.encode({key = key, id = o.id, value = type(o.value) == 'table' and json.list(o.value) or o.value}))
        same(text(all()[what][2].value), text(o.value), what .. ', changed back')
        same(browse('POST', '/tool', json.encode({key = key, id = o.id, value = 'nonsense!'})), 400, what .. ', nonsense')
    end
    check(n > 130, 'only ' .. n .. ' choices')
    same(browse('POST', '/tool', '{"key": "gear", "id": "nothing", "value": true}'), 400, 'a choice that is not there')
    same(browse('POST', '/tool', '{"key": "nothing", "id": "size", "value": 20}'), 400, 'a tool that is not there')
end)

test('a choice is saved: Battlemod has it after it starts again', function()
    ask('POST', '/tool', '{"key": "battlemod", "id": "oxford", "value": false}')
    ap('show battlemod off')
    play(1)
    ap('show battlemod on')
    play(2)
    for _, t in ipairs(json.decode(ask('GET', '/tools'))) do
        for _, o in ipairs(t.key == 'battlemod' and t.options or {}) do if o.id == 'oxford' then same(o.value, false, 'oxford') end end
    end
end)

local function choice(key, id)
    for _, tool in ipairs(json.decode(ask('GET', '/tools'))) do
        for _, o in ipairs(tool.key == key and tool.options or {}) do if o.id == id then return o end end
    end
end
local function pick(key, id, value) return browse('POST', '/tool', json.encode({key = key, id = id, value = value})) end

test('Battlemod: what it leaves out and its colors reach it, and are still there after it starts again', function()
    local e = require('lib/displays').find('battlemod').env
    same(pick('battlemod', 'hide_party', {'misses', 'healing'}), 200, 'leaving out')
    same(pick('battlemod', 'hide_enemies_rest', {'casting'}), 200, 'leaving out')
    same(pick('battlemod', 'color_mydmg', 204), 200, 'color')
    same(e.filter.party.misses, true, 'misses of the party')
    same(e.filter.me.misses, false, 'your misses')
    same(e.filter.enemies.others.casting, true, 'what enemies cast on others')
    same(e.filter.enemies.me.casting, false, 'what they cast on you')
    same(e.color_arr.mydmg, e.colconv(204, 'mydmg'), 'the color it uses')
    ap('show battlemod off')
    play(1)
    ap('show battlemod on')
    play(2)
    same(table.concat(choice('battlemod', 'hide_party').value, ','), 'healing,misses', 'left out after a restart')
    same(choice('battlemod', 'color_mydmg').value, 204, 'the color after a restart')
end)

test('Battlemod: a hit it leaves out takes its added effect with it, and yours stays', function()
    local crab = add_mob({id = 5000, name = 'Test Crab'})
    add_mob({id = 7001, name = 'Passerby', spawn_type = 1, is_npc = false})
    local lines = {'all', 'melee', 'ranged', 'damage', 'healing', 'misses', 'items', 'uses', 'readies', 'casting'}
    same(pick('battlemod', 'hide_others', lines), 200, 'leaving out')
    local hit = {message = 1, param = 500, has_add_effect = true, add_effect_message = 163, add_effect_param = 1080}
    clear()
    act(7001, 1, 0, crab.id, hit)
    check(not said('1080'), 'the added effect of somebody else') check(not said('Passerby'), 'their hit')
    act(7001, 1, 0, crab.id, nil, {hit, hit})
    check(not said('1080') and not said('2160'), 'the added effects of two hits')
    act(ME, 1, 0, crab.id, hit)
    check(said('1080'), 'yours is gone too')
    same(pick('battlemod', 'hide_others', {}), 200, 'and back')
    act(7001, 1, 0, crab.id, hit)
    check(said('Passerby'), 'it is not back')
end)

test('dupefind: a usual item taken off its list stays off', function()
    same(pick('dupefind', 'across', {'echo drops'}), 200, 'a shorter list')
    ap('show dupefind off')
    play(1)
    ap('show dupefind on')
    play(1)
    same(table.concat(choice('dupefind', 'across').value, ','), 'echo drops', 'after a restart')
    same(pick('dupefind', 'items', {'No Such Thing'}), 400, 'an item that is not there')
    pick('dupefind', 'items', {'fire crystal'})
    check(require('lib/displays').find('dupefind').env.ignore_ids:contains(id_of('items', 'Fire Crystal')), 'it still lists it')
    pick('dupefind', 'items', json.list({}))
end)

test('findAll: the box counts what you name and keeps what you wrote yourself', function()
    local s = require('lib/displays').find('findall').settings[1]
    s.Track = 'Mine: ${safe:Potion}'
    same(pick('findall', 'track', {'Potion'}), 200, 'an item')
    same(pick('findall', 'free', true), 200, 'free room')
    same(s.Track, 'Mine: ${safe:Potion} | Free: ${inventory:$freespace} | Potion: ${all:Potion}', 'its text')
    pick('findall', 'track', json.list({}))
    pick('findall', 'free', false)
    same(s.Track, 'Mine: ${safe:Potion}', 'after taking them off')
    s.Track = ''
end)

test('SellNPC: once, and a group', function()
    same(pick('sellnpc', 'queue', {'Bat Wing'}), 200, 'once')
    same(choice('sellnpc', 'queue').value[1], 'Bat Wing', 'in line')
    same(pick('sellnpc', 'group', 'mine'), 200, 'a group')
    same(#choice('sellnpc', 'queue').value, 2, 'with the bone chip')
    same(pick('sellnpc', 'group', 'everything'), 400, 'no such group')
    pick('sellnpc', 'queue', json.list({}))
end)

test('scoreboard: only some enemies, also with a - in their name', function()
    same(pick('scoreboard', 'filter', {'Yagudo', "Ix'zdei-x"}), 200, 'names')
    local db = require('lib/displays').find('scoreboard').env.dps_db
    check(db:_filter_contains_mob('Yagudo Avatar') and db:_filter_contains_mob("Ix'zdei-x"), 'it does not count them')
    check(not db:_filter_contains_mob('Goblin'), 'it counts a goblin')
    same(choice('scoreboard', 'filter').value[2], "Ix'zdei-x", 'shown as you typed it')
    pick('scoreboard', 'filter', json.list({}))
end)

test('following from the page', function()
    same(pick('follow', 'who', 'joachim'), 200, 'a name')
    same(choice('follow', 'who').value, 'Joachim', 'who')
    same(pick('follow', 'who', 'Tester'), 400, 'yourself')
    same(pick('follow', 'gap', 25), 400, 'too far')
    same(pick('follow', 'who', ''), 200, 'nobody')
    same(choice('follow', 'who').value, '', 'who')
end)

test('keys: they are set, changed and given back, and no two are the same', function()
    clear()
    same(pick('keys', 'auto_key', '^f7'), 200, 'a key')
    check(ordered('bind ^f7 ap toggle'), 'the key is not set')
    same(pick('keys', 'ui_key', '^f7'), 400, 'the same key')
    same(pick('keys', 'ui_key', 'a'), 400, 'a letter')
    clear()
    same(pick('keys', 'auto_key', ''), 200, 'no key')
    check(ordered('unbind ^f7'), 'the key is not given back')
end)

test('the Gear page has the modes the job file tells, and asks for them', function()
    same(choice('modes', 'gear'), nil, 'before it told any')
    ap('gsmodes offense TP,ACC,DT')
    ap('gsmodes weapon Naegling,Savage Blade')
    ap('gsmore th=TH=None=None,Tag,Full Time|jobmode=Shots=OFF=OFF,ON')
    ap('gs ACC,Naegling')
    same(choice('modes', 'gear').value, 'ACC', 'gear')
    same(#choice('modes', 'th').choices, 3, 'Treasure Hunter')
    clear()
    same(pick('modes', 'th', 'Full Time'), 200, 'a mode')
    check(ordered('gs c th Full Time'), 'it does not ask for it')
    same(pick('modes', 'gear', 'PDL'), 400, 'a mode that is not there')
    ask('POST', '/tool-press', '{"key": "modes", "id": "hold"}')
    check(ordered('gs c hold'), 'the button does nothing')
end)

test('the same item on two characters', function()
    carry(1, 'Potion', 3)
    local a = json.decode(ask('POST', '/ask', '{"what": "dupes", "everyone": true, "all": true}'))
    local where = ''
    for _, x in ipairs(a.rows) do if x.name == 'Potion' then for _, p in ipairs(x.places) do where = where .. p.bag .. ' ' .. p.count .. ';' end end end
    same(where, 'Other, safe 5;Tester, inventory 3;', 'Potion')
end)

test('the buttons of the tools work', function()
    check(ask('POST', '/tool-press', '{"key": "whereisdi", "id": "now"}'):find(di_at, 1, true), 'it does not say where DI is')
    local there = di_at
    di_at = nil
    local status, text = browse('POST', '/tool-press', '{"key": "whereisdi", "id": "now"}')
    same(status, nil, 'the page waits while the site is quiet')
    play(15)
    di_at = there
    ask('POST', '/tool-press', '{"key": "scoreboard", "id": "reset"}')
    clear()
    ask('POST', '/tool-press', '{"key": "autora", "id": "start"}')
    check(ordered('/shoot'), 'it does not shoot')
    ask('POST', '/tool-press', '{"key": "autora", "id": "stop"}')
    same(pick('autora', 'range', 'best'), 200, 'where AutoRA shoots from')
    same(choice('autora', 'range').value, 'best', 'where AutoRA shoots from')
    same(pick('autora', 'range', 'any'), 200, 'where AutoRA shoots from')
    same(browse('POST', '/tool-press', '{"key": "autora", "id": "halt"}'), 400, 'a switch is not a button')
end)

test('Find items: where, twice, missing spells', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
    carry(1, 'Potion', 3)
    carry(2, 'Fire Crystal', 4)
    game.items.safe[2] = {id = id_of('items', 'Fire Crystal'), count = 5, status = 0, slot = 2}
    local a = json.decode(ask('POST', '/ask', '{"what": "find", "text": "potion"}'))
    same(a.rows[1].who .. a.rows[1].bag .. a.rows[1].count, 'Testerinventory3', 'yours first')
    same(a.rows[2].who .. a.rows[2].count, 'Other5', 'your other character')
    same(a.total, 8, 'in all')
    a = json.decode(ask('POST', '/ask', '{"what": "dupes"}'))
    same(#a.rows, 1, 'in two bags')
    same(a.rows[1].name, 'Fire Crystal', 'in two bags')
    local had = #json.decode(ask('POST', '/ask', '{"what": "spells", "text": "nin"}')).rows
    knows({'Utsusemi: Ichi'})
    same(#json.decode(ask('POST', '/ask', '{"what": "spells", "text": "nin"}')).rows, had - 1, 'missing spells after learning one')
    same(browse('POST', '/ask', '{"what": "spells", "text": "war"}'), 400, 'no such magic')
end)

test('Find items: use all of something, and stop', function()
    local function using() return json.decode(ask('POST', '/ask', '{"what": "usable"}')) end
    same(#using().rows, 2, 'what you can use')
    clear()
    ask('POST', '/use', json.encode({item = id_of('items', 'Potion')}))
    check(did('/item "potion"'), 'it does not use it')
    same(browse('POST', '/use', json.encode({item = id_of('items', 'Fire Crystal')})), 400, 'a second one at once')
    ask('POST', '/use', '{"stop": true}')
    clear()
    play(10)
    same(did('/item'), nil, 'after stopping')
    same(using().using, nil, 'still using')
    same(browse('POST', '/use', json.encode({item = id_of('items', 'Bat Wing')})), 400, 'something you cannot use')
end)

test('Find items: what could go on a storage slip or to an NPC, and furniture apart', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
    local slips, res = require('slips'), require('resources')
    local slip, other = slips.storages[4], slips.storages[5]
    local stored, loose, away = slips.items[slip][1], slips.items[slip][2], slips.items[other][1]
    game.items.sack[71] = {id = slip, count = 1, status = 0, slot = 71, bazaar = 0, extdata = string.char(1) .. ('\0'):rep(23)} -- the first one is on it
    for i, id in ipairs({stored, loose, away}) do game.items.inventory[i] = {id = id, count = 1, status = 0, slot = i, bazaar = 0} end
    carry(4, "Beastmen's Seal", 12)
    carry(5, "Rem's Tale Ch.3", 2)
    carry(6, 'Potion', 3)
    carry(7, 'Pluton', 40)
    carry(8, 'Phase Displacer', 2)
    game.items.safe[3] = {id = id_of('items', 'Oak Bed'), count = 1, status = 0, slot = 3}
    game.items.safe[4] = {id = id_of('items', 'Oak Bed'), count = 1, status = 0, slot = 4}
    local a = json.decode(ask('POST', '/ask', '{"what": "storage"}'))
    local npc, on = {}, {}
    for _, x in ipairs(a.npcs) do npc[x.name] = x end
    for _, x in ipairs(a.slips) do on[x.name] = x end
    same(npc["Beastmen's Seal"] and npc["Beastmen's Seal"].npc, 'Shami', 'seals')
    same(npc["Beastmen's Seal"].count, 12, 'how many seals')
    same(npc["Rem's Tale Ch.3"] and npc["Rem's Tale Ch.3"].npc, 'Monisette', 'a chapter')
    same(npc.Potion, nil, 'nobody holds potions')
    local none = {}
    for _, x in ipairs(a.nobody) do none[x.name] = x end
    same(none.Pluton and none.Pluton.count, 40, 'plutons, which nobody stores')
    same(none.Pluton.mine, false, 'plutons can go to another character')
    same(none['Phase Displacer'] and none['Phase Displacer'].mine, true, 'an exclusive one')
    same(none.Potion, nil, 'what is not on that list')
    local function slip_of(id) return on[res.items[id].en] end
    same(slip_of(loose) and slip_of(loose).have, true, 'on a slip you have')
    same(slip_of(loose).stored, false, 'not on it yet')
    same(slip_of(stored) and slip_of(stored).stored, true, 'a spare of what is on the slip')
    same(slip_of(away) and slip_of(away).have, false, 'a slip you do not have')
    same(slip_of(away).slip, res.slips:with('item_id', other).en, 'which slip')
    same(a.npcs[1].who, 'Tester', 'only you, unless you ask for all')
    local dupes = json.decode(ask('POST', '/ask', '{"what": "dupes", "all": true}'))
    for _, x in ipairs(dupes.rows) do check(x.name ~= 'Oak Bed', 'furniture among what is in two bags') end
    local beds = json.decode(ask('POST', '/ask', '{"what": "furniture"}'))
    same(#beds.rows, 1, 'furniture you have twice')
    same(beds.rows[1].name, 'Oak Bed', 'furniture you have twice')
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
    game.items.sack[71] = nil
    for i = 3, 4 do game.items.safe[i] = {id = 0, count = 0, status = 0, slot = i} end
end)

test('both pages know when their tool is off', function()
    ap('show treasury off')
    ap('show findall off')
    play(1)
    same(treasury().on, false, 'treasure')
    same(browse('POST', '/treasure', '{"always": true}'), 400, 'changing it')
    same(browse('POST', '/ask', '{"what": "find", "text": "potion"}'), 400, 'finding')
    ap('show sellnpc off')
    ap('show autojoin off')
    play(1)
    local all = json.decode(ask('GET', '/lists'))
    same(all.sell.on, false, 'selling')
    same(all.join.on, false, 'invites')
    same(browse('POST', '/sell', '{"auto": true}'), 400, 'changing it')
    same(browse('POST', '/join', '{"decline": true}'), 400, 'changing the other')
end)

test('the numbers of items for the Zone page', function()
    local found = ask('POST', '/items', 'Fire Crystal\nNo Such Thing')
    check(found:find(tostring(id_of('items', 'Fire Crystal'))), 'it found ' .. found)
    check(not found:find('No Such Thing'), 'it found ' .. found)
end)

test('JSON: what goes in comes out, and bad text is refused', function()
    local t = json.decode(json.encode({a = 'x"\\\n\t', b = {1, 2.5, -3}, c = true, d = json.list({})}))
    same(t.a, 'x"\\\n\t', 'text')
    same(t.b[2], 2.5, 'a number')
    same(json.encode(json.list({})), '[]', 'an empty list')
    for _, bad in ipairs({'', '{', '[1,', '{"a" 1}', '"x', 'nul', '[1] 2', '{a: 1}'}) do same(json.decode(bad), nil, bad) end
end)
