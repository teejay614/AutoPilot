-- Every //ap command, with good and bad words after it: none may break, and what it changes has to stick.
start_addon()
become('WAR', 'SAM')
play(1)
local json = require('lib/json')
local source = read_file(windower.addon_path .. 'AutoPilot.lua')
local commands = {}
for name in source:gmatch("cmd == '(%a+)'") do commands[name] = true end
local help = require('lib/help')
for _, h in ipairs(help) do if h[1]:find('^%a+$') then commands[h[1]] = true end end -- what the help tells about
local function profile() return json.decode(select(2, browse('GET', '/profile'))) end

test('every command takes anything without breaking', function()
    local n = 0
    for name in pairs(commands) do
        n = n + 1
        for _, words in ipairs({'', ' on', ' off', ' list', ' 5', ' -1', ' 99999', ' nonsense', ' add nonsense', ' remove nonsense', ' hp', ' hp 50', ' hp 0', ' mp 20', ' who', ' who Buddy', ' first x', ' group',
            ' group 3', ' high', ' low slow', ' > ', ' a > b', ' fight on', ' tp', ' tp 1500', ' tp 1500 nonsense', ' clear', ' add', ' danger 30', ' use', ' never', ' (', ' %', ' [a'}) do
            ap(name .. words)
            if #errors > 0 then error('//ap ' .. name .. words .. '\n' .. errors[1]) end
        end
    end
    check(n > 40, 'only found ' .. n .. ' commands')
    play(2)
end)

test('what that leaves behind is still a profile', function()
    local before = select(2, browse('GET', '/profile'))
    same(browse('POST', '/profile', before), 200, 'saving it again')
    ap('reload')
    play(1)
    same(profile().job, 'WAR', 'job')
    ap('off')
end)

test('help knows every command in its list', function()
    ap('help')
    check(#chat > 20, 'hardly any help')
    local n = 0
    for i, h in ipairs(help) do
        local name = h[1]:match('^%a+')
        check(i == 1 or help[i - 1][1] < h[1], h[1] .. ' is not in its place from A to Z')
        for _, how in ipairs(h[3] or {}) do same(type(how), 'string', 'a line about ' .. h[1]) end
        n = n + 1
        clear()
        ap('help ' .. name)
        check(#chat > 0 and not said('Unknown'), 'no help about ' .. name)
        local known = false
        for _, words in ipairs({'', ' on', ' list', ' small'}) do
            clear()
            ap(name .. words)
            known = known or not said('Unknown command')
        end
        check(known, 'help tells about ' .. name .. ', which is not a command')
    end
    check(n > 30, 'only found ' .. n .. ' in the help')
end)

test('something it does not know gets an answer', function()
    ap('blabla')
    check(said('Unknown command'), 'no answer')
end)

-- Each switch, a wrong word after it, and a part of what it says then.
local SWITCHES = {
    {'ws', '1500', 'ws tp 1500'}, {'ws', 'tp1500', 'ws tp 1500'}, {'ws', 'upheaval', 'ws first upheaval'}, {'ws', 'tp', 'ws tp 1500'},
    {'sc finish', 'foo', 'sc finish on or off'}, {'sc breaks', 'foo', 'sc breaks on or off'}, {'run', 'foo', 'run on, off, close'}, {'face', 'foo', 'face on or off'},
    {'camp back', 'foo', 'camp back on or off'}, {'react ws', 'foo', 'react ws on or off'}, {'trust', 'foo', 'trust on, off, add'},
    {'lowhp', '40', 'lowhp on or off'}, {'zone', '5', 'zone on or off'}, {'yourturn', 'x', 'yourturn on or off'}, {'log', 'x', 'log on or off'},
    {'heallog', 'x', 'heallog on or off'}, {'partylog', 'x', 'partylog on or off'}, {'chatlog', 'x', 'chatlog on or off'},
    {'overlay foe', 'foo', 'overlay foe on or off'}, {'overlay chain', 'foo', 'overlay chain on or off'}, {'overlay move', 'foo', 'overlay move on or off'},
    {'overlay history', 'foo', 'overlay history on, off or a number'}, {'overlay fight', 'foo', 'overlay fight on, off, small, wide or tall'},
    {'cure group', 'foo', 'cure group on, off'}, {'cure top', 'foo', 'cure top on, off'}, {'cure who trusts', 'foo', 'cure who trusts on or off'},
    {'waltz group', 'foo', 'waltz group on, off'}, {'cura misery', 'foo', 'cura misery on or off'}, {'status waltz', 'foo', 'status waltz on or off'},
    {'buff leave', 'foo', 'buff leave on or off'}, {'buff ask', 'foo', 'buff ask on or off'}, {'buff follow', 'foo', 'buff follow on or off'},
    {'buff accession keep', 'foo', 'buff accession keep on or off'}, {'buff accession gather', 'foo', 'buff accession gather on or off'},
    {'burst debuffs', 'foo', 'burst debuffs on or off'}, {'raise fight', 'foo', 'raise fight on or off'}, {'raise who alliance', 'foo', 'raise who alliance on or off'},
    {'helper misery', 'foo', 'helper misery on or off'}, {'song nitro', 'foo', 'song nitro on or off'}, {'song fight', 'foo', 'song fight on or off'},
    {'roll snake', 'foo', 'roll snake on or off'}, {'geo blaze', 'foo', 'geo blaze on'}, {'rune fight', 'foo', 'rune fight on or off'},
}

test('a wrong word after a switch changes nothing and says how to type it, and no word still flips it', function()
    local function now() -- everything these switches change
        local text = select(2, browse('GET', '/state'))
        local out = {select(2, browse('GET', '/profile')), text:match('\noverlay\t[^\n]*')}
        for line in text:gmatch('\nevery\t[^\n]*') do out[#out + 1] = line end
        out[#out + 1] = tostring(require('lib/everyjob').on('partylog')) .. tostring(require('lib/everyjob').on('chatlog'))
        out[#out + 1] = tostring(require('lib/parts').uses('yourturn'))
        return table.concat(out, '\n')
    end
    for _, x in ipairs(SWITCHES) do
        local switch, word, hint = unpack(x)
        ap(switch .. ' on') play(0.2)
        local on = now()
        clear()
        ap(switch .. ' ' .. word) play(0.2)
        check(now() == on, '//ap ' .. switch .. ' ' .. word .. ' changed something')
        check(said('Use //ap ') and said(hint), '//ap ' .. switch .. ' ' .. word .. ' does not say how to type it')
        ap(switch) play(0.2)
        local off = now()
        check(off ~= on, '//ap ' .. switch .. ' does not flip it')
        ap(switch .. ' on') play(0.2)
        check(now() == on, '//ap ' .. switch .. ' on does not put it on')
        ap(switch .. ' OFF') play(0.2)
        check(now() == off, '//ap ' .. switch .. ' OFF does not put it off')
    end
    same(browse('POST', '/overlay', 'foe foo'), 400, 'the page')
end)

test('on, off and toggle still do what they say', function()
    local function says(word, text) clear() ap(word) check(said(text), '//ap ' .. word) end
    ap('off')
    says('on', 'Auto ON') says('toggle', 'Auto OFF') says('toggle', 'Auto ON') says('off', 'Auto OFF')
end)

test('songs, rolls, geomancy and runes are set the way you type them', function()
    ap('default all')
    ap('roll chaos > samurai')
    ap('roll on')
    ap('geo indi fury')
    ap('rune ignis ignis lux')
    ap('song add victory march')
    local m = profile().magic
    same(m.rolls.on, true, 'rolls')
    check(m.rolls.list[1]:find('Chaos') and m.rolls.list[2]:find('Samurai'), 'the rolls are ' .. table.concat(m.rolls.list, ', '))
    check(m.geo.indi:find('Fury'), 'Indi is ' .. m.geo.indi)
    same(#m.runes.list, 3, 'runes')
    same(m.songs.list[#m.songs.list], 'Victory March', 'the last song')
end)

test('the order and what is held back are saved', function()
    ap('order weaponskills medicine')
    ap('hold clear')
    ap('hold curse healing')
    local p = profile()
    same(p.priority.order[1], 'weaponskills', 'first')
    same(p.priority.order[2], 'medicine', 'second')
    local held
    for _, h in ipairs(p.priority.hold) do if h.when == 'Curse' then held = table.concat(h.stop, ',') end end
    check(held and held:find('healing'), 'held back with Curse: ' .. tostring(held))
end)

test('//ap export writes a file that //ap import can read', function()
    ap('ws tp 1800')
    ap('export')
    local text = check(read_file(windower.addon_path .. 'exports/WAR_SAM.json'), 'no file')
    ap('ws tp 1000')
    local f = io.open(windower.addon_path .. 'profiles/WAR_SAM.json', 'wb')
    f:write(text)
    f:close()
    ap('import')
    same(profile().ws.tp, 1800, 'TP')
end)

test('remembered choices that got damaged are kept and you are told', function()
    os.remove(windower.addon_path .. 'profiles/WAR_SAM.json')
    local path = windower.addon_path .. 'data/Tester_WAR_SAM.lua'
    local f = io.open(path, 'wb')
    f:write('return {ws_on = tr')
    f:close()
    f = io.open(path, 'ab') f:write('ue, abilities = {') f:close()
    ap('reload')
    check(said('Tester_WAR_SAM.lua could not be read'), 'nothing in chat')
    check(read_file(path .. '.damaged'), 'it is not kept')
    ap('ws tp 1700')
    ap('reload')
    same(profile().ws.tp, 1700, 'TP after saving again')
end)

test('a broken profile file is reported, and the built-in one is used', function()
    local f = io.open(windower.addon_path .. 'profiles/WAR_SAM.json', 'wb')
    f:write('{"app": "AutoPilot", ')
    f:close()
    ap('reload')
    check(said('Problem in profile'), 'nothing about it in chat')
    same(profile().job, 'WAR', 'job')
end)

test('a profile written by hand with a part missing is reported, and the next one is used', function()
    os.remove(windower.addon_path .. 'profiles/WAR_SAM.json')
    local path = windower.addon_path .. 'profiles/WAR_SAM.lua'
    local function try(text, problem)
        clear()
        local f = io.open(path, 'wb')
        f:write(text)
        f:close()
        ap('reload')
        play(1)
        check(said('Problem in profile WAR_SAM: ' .. problem), 'nothing about it in chat')
        check(said('Profile WAR loaded'), 'the profile of the job is not used')
    end
    try('return {abilities = {}}', '"ws" is missing')
    try('return {abilities = {}, ws = 1000}', '"ws" should be a list')
    try("return {abilities = {{on = true}}, ws = {on = true, tp = 1000, prefer = {}, prefer_by_mode = {}, avoid = {}}, chain = {mode = 'auto', start_tp = 2000}, "
        .. "low_hp = {on = false, hpp = 50, restore = 80, mode = 'DT'}}", 'ability 1 has no name')
    try('return 5', 'it has no profile in it')
    os.remove(path)
end)

test('no built-in profile has a part missing', function()
    local profiles = require('lib/profile')
    for _, f in ipairs(py.files) do
        if f:match('^profiles/.*%.lua$') then same(profiles.missing(dofile(windower.addon_path .. f)), nil, f) end
    end
end)
