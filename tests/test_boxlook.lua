-- The scoreboard looks like AutoPilot's own boxes: for somebody new, for who had it already, and not over what you chose.
start_addon()
local displays = require('lib/displays')
ap('show points off') -- or the scoreboard is in that box: see test_points.lua
local path = windower.addon_path .. 'data/scoreboard.xml'

local function off() ap('show scoreboard off') play(1) end
local function on() ap('show scoreboard on') play(3) return displays.find('scoreboard').env.settings end
local function had(font, solid, more) -- the settings file from before, with a place of its own for Tester
    off()
    local f = assert(io.open(path, 'wb'))
    f:write(([[<?xml version="1.1" ?>
<settings>
    <global>
        <display>
            <bg><alpha>%d</alpha></bg>
            <padding>0</padding>
            <pos><x>500</x><y>100</y></pos>
            <text><font>%s</font><size>10</size></text>
        </display>
    </global>
    <tester><display><pos><x>197</x><y>831</y></pos></display></tester>
    %s
</settings>
]]):format(solid, font, more or ''))
    f:close()
end
local function looks(font, size, solid, padding) -- what is on the screen
    for _, b in pairs(boxes) do
        if b.text and b.text:find('Name +DPS +Pct +Total') then
            same(b.font, font, 'font')
            same(b.size, size, 'size')
            same(b.solid, solid, 'background')
            same(b.padding, padding, 'padding')
            return b
        end
    end
    error('there is no scoreboard')
end
local function log_in_as(name)
    game.player.name = name
    fire('login', name)
    play(3)
end

test('somebody new gets the look of the main box', function()
    check(not windower.file_exists(path), 'there is a file already')
    on()
    looks('Consolas', 10, 150, 4)
end)

test('the old look that was saved is changed, and it stays where it was', function()
    had('Courier New', 200)
    local s = on()
    looks('Consolas', 10, 150, 4)
    same(s.display.pos.x, 197, 'x')
    same(s.display.pos.y, 831, 'y')
end)

test('only once: what you choose after that stays', function()
    local s = displays.find('scoreboard').env.settings
    s.display.text.font, s.display.bg.alpha, s.display.text.size = 'Courier New', 200, 14
    require('config').save(s)
    off()
    on()
    looks('Courier New', 14, 200, 4)
end)

test('a font and a background you chose yourself stay', function()
    had('Lucida Console', 90)
    local s = on()
    looks('Lucida Console', 10, 90, 4)
    same(s.display.pos.x, 197, 'x')
end)

test('another character that logs in gets it too, and keeps their own place and font', function()
    had('Courier New', 200, [[<othername><display><pos><x>40</x><y>50</y></pos></display></othername>
    <thirdname><display><text><font>Fixedsys</font></text></display></thirdname>]])
    local s = on()
    looks('Consolas', 10, 150, 4)
    log_in_as('Othername')
    looks('Consolas', 10, 150, 4)
    same(s.display.pos.x, 40, 'the place of the other one')
    log_in_as('Thirdname')
    looks('Fixedsys', 10, 150, 4)
    log_in_as('Tester')
    looks('Consolas', 10, 150, 4)
    same(s.display.pos.x, 197, 'your place')
end)

test('the size and background on the page still work', function()
    local json = require('lib/json')
    local function pick(id, value) same(browse('POST', '/tool', json.encode({key = 'scoreboard', id = id, value = value})), 200, id) end
    pick('size', 16)
    pick('bg', 40)
    looks('Consolas', 16, 102, 4)
    off()
    on()
    looks('Consolas', 16, 102, 4)
end)

-- Skillchains has the same font already, but its text was bigger, on a solid background without a border.
local chains = windower.addon_path .. 'data/skillchains.xml'
local function chainbox_looks(size, solid, padding)
    local s = displays.find('skillchains').env.settings.display
    for _, b in pairs(boxes) do
        if b.text and b.text:find('No skillchain open') then
            same(b.font, 'Consolas', 'font')
            same(b.size, size, 'size')
            same(b.solid, solid, 'background')
            same(b.padding, padding, 'padding')
            return s
        end
    end
    error('there is no skillchain box')
end
local function had_chains(size, solid) -- the file of somebody who had it before
    ap('show skillchains off') play(1)
    local f = assert(io.open(chains, 'wb'))
    f:write(([[<?xml version="1.1" ?>
<settings>
    <global><display>
        <bg><alpha>%d</alpha><visible>true</visible></bg><padding>0</padding><pos><x>0</x><y>0</y></pos>
        <text><font>Consolas</font><size>%d</size></text>
    </display></global>
    <tester><display><pos><x>78</x><y>629</y></pos></display></tester>
</settings>
]]):format(solid, size))
    f:close()
    ap('show skillchains on') play(3)
end

test('the skillchain box looks the same too, for somebody new', function()
    ap('show skillchains on') play(3)
    chainbox_looks(10, 150, 4)
end)

test('the skillchain box you had is changed, and stays where it was', function()
    had_chains(12, 255)
    local s = chainbox_looks(10, 150, 4)
    same(s.pos.x, 78, 'x')
    same(s.pos.y, 629, 'y')
end)

test('a size and background you chose yourself stay on the skillchain box', function()
    had_chains(16, 90)
    chainbox_looks(16, 90, 4)
end)

test('the background of the skillchain box can be picked on the page', function()
    same(browse('POST', '/tool', require('lib/json').encode({key = 'skillchains', id = 'bg', value = 100})), 200, 'bg')
    chainbox_looks(16, 255, 4)
end)
