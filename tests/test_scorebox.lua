-- What the scoreboard's box says: the top 5 in four columns, and the other lines only if you want them.
start_addon()
local displays = require('lib/displays')
local json = require('lib/json')
local path = windower.addon_path .. 'data/scoreboard.xml'
local mob = add_mob({id = 5000, name = 'Test Crab'})
become('WAR', 'SAM')
ap('show points off') -- or it is in that box: see test_points.lua

local function off() ap('show scoreboard off') play(1) end
local function on() ap('show scoreboard on') play(3) return displays.find('scoreboard').env end
local function pick(id, value) same(browse('POST', '/tool', json.encode({key = 'scoreboard', id = id, value = value})), 200, id) play(1) end
local function lines() -- of the box on the screen
    for _, b in pairs(boxes) do
        if b.text and b.text:find('Name +DPS') then
            local t = {}
            for line in b.text:gmatch('[^\n]+') do t[#t + 1] = line end
            return t
        end
    end
    error('there is no scoreboard')
end
local function deal(env) -- seven names, the last one the least
    for i, name in ipairs({'Tester', 'Skillchain (Tes)', 'Monberaux', 'Joachim', 'Buddy', 'Sixth', 'Seventh'}) do
        env.dps_db:add_damage('Test Crab', name, i == 1 and 2054449 or 8000 - i * 1000)
    end
    env.dps_clock.clock = 618
    play(1)
end
local function had(text) -- the settings file from before
    off()
    local f = assert(io.open(path, 'wb'))
    f:write('<?xml version="1.1" ?>\n<settings>\n' .. text .. '\n</settings>\n')
    f:close()
end

test('nothing yet: only the heading', function()
    on()
    same(#lines(), 2, 'lines')
    check(lines()[1]:find('^Name'), 'the heading is not first')
    same(lines()[2], 'Waiting for results...', 'below it')
end)

test('the top 5, in columns, and no other lines', function()
    deal(displays.find('scoreboard').env)
    local t = lines()
    same(#t, 6, 'lines')
    same(t[1], 'Name                   DPS     Pct     Total', 'heading')
    same(t[2], 'Tester             3324.35   99.0%   2054449', 'you')
    same(t[3], 'Skillchain (Tes)      9.71    0.3%      6000', 'a skillchain')
    check(t[6]:find('^Buddy '), 'the fifth')
    for i = 2, 6 do same(#t[i], #t[1], 'the width of line ' .. i) end
end)

test('a filter says which enemies count, and is gone after it', function()
    pick('filter', {"Ix'zdei-x", 'Test'})
    same(lines()[1], "Mobs: Ix'zdei-x, Test", 'the filter')
    check(lines()[2]:find('^Name'), 'the heading')
    pick('filter', json.list({}))
    check(lines()[1]:find('^Name'), 'the line is still there')
end)

test('the other lines come back from the page, and stay', function()
    pick('showstatus', true) pick('showmobs', true) pick('showallidps', true) pick('numplayers', 7)
    local function all()
        local t = lines()
        check(t[1]:find('^DPS: Paused %(10m18s%)'), 'its clock: ' .. t[1])
        same(t[2], 'Mobs: All', 'enemies')
        check(t[10]:find('^Seventh'), 'seven names')
        check(t[11]:find('^Alli DPS: %d'), 'the alliance')
    end
    all()
    off()
    deal(on())
    all()
end)

test('old settings get the simple box once', function()
    had('<global><numplayers>8</numplayers><showallidps>true</showallidps><took_look>false</took_look></global><tester><took_look>true</took_look></tester>')
    deal(on())
    same(#lines(), 6, 'lines')
    pick('numplayers', 8) pick('showallidps', true)
    off()
    deal(on())
    same(#lines(), 9, 'what you chose after that')
end)

test('a number of names you chose yourself stays', function()
    had('<global><numplayers>3</numplayers><showallidps>true</showallidps></global>')
    deal(on())
    same(#lines(), 4, 'lines')
end)

test('its commands still work', function()
    local function says(line, what) -- in chat, or as a command
        local from, before = #sent, #chat
        command(line)
        play(1)
        for i = from + 1, #sent do if tostring(sent[i]):find(what) then return end end
        for i = before + 1, #chat do if tostring(chat[i]):find(what) then return end end
        error(line .. ' did not say ' .. what)
    end
    says('sb report p', 'input /p Damage: Tester 2054449')
    says('sb filter show', 'Scoreboard filters: None')
    command('sb filter add Goblin') play(1)
    same(lines()[1], 'Mobs: Goblin', 'a filter')
    command('sb filter clear') play(1)
    command('sb set numplayers 2') play(1)
    same(#lines(), 3, 'two names')
    command('sb visible') play(1)
    command('sb visible') play(1)
    command('sb reset') play(1)
    same(lines()[2], 'Waiting for results...', 'after a reset')
end)
