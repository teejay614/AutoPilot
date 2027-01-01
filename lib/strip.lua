-- Draws the wide fight window of lib/fightbox.lua. Each column is a text of its own with a box around it, so they stay straight:
-- the game moves what comes after a change of colour by a bit, so in one big text every line ended up somewhere else.
-- Behind them is one text with the first line, as big as all of it. That is the one you drag, and the others go with it.
-- The equipment display can sit at its right end, and then goes back to its own place when the strip is gone.
local frames = require('lib/frames')
local strip = {}

local LETTER = 7.55 / 10 -- how wide a letter of Consolas is, for each point of its size
local EDGE = 140         -- what the game's party list takes at the right of the screen
local GAP = 2.5          -- letters between two columns. The edges of both are in it
local LINES = 8          -- of a column
local BESIDE = 10        -- between the strip and the equipment

local given              -- texts, prim = what draws the boxes, settings = all of them, save()
local back, columns, around = nil, {}, nil
local shown              -- what it shows now: {first, columns}, for the tests
local docked = false

function strip.setup(g)
    given = g
    back, around = g.texts.new('', g.settings.strip_box, g.settings), frames.new(g.prim, 'wide')
    g.texts.register_event(back, 'drag', function() strip.place() end)
end

-- How many letters it is across, with the gaps.
function strip.letters(list)
    local n = (#list - 1) * GAP
    for _, c in ipairs(list) do n = n + c.letters end
    return n
end

-- Where it starts for somebody new: on top of the chat, as far right as it fits. letters: how many it is across. gear: the equipment is in it
function strip.start(screen, letters, gear)
    local wide = letters * LETTER * 10 + (gear and BESIDE + 128 or 0)
    return {x = math.max(4, math.floor(screen.ui_x_res - EDGE - wide)), y = math.max(4, screen.ui_y_res - 288)}
end

local function equipment()
    local d = require('lib/displays').find('gear')
    return d.on and d.env.dock and d.env or nil
end

-- Puts the columns, the boxes around them and the equipment where the text behind them is.
function strip.place()
    if not shown then return end
    local x, y = back:pos()
    local size, look = given.settings.strip_box.text.size, given.settings.strip_box.bg
    if not shown.columns[1] then -- Auto is off, so there is only the first line
        local letters = #shown.first:gsub('\\cs%b()', ''):gsub('\\cr', '')
        local wide, high = frames.measure(back, size, letters, 1)
        around:draw({{x, y, letters * wide, high}}, look)
        return
    end
    local across = strip.letters(shown.columns)
    local wide, high = frames.measure(back, size, across, LINES)
    local at, list, first = 0, {}, across -- first: how far the box of the first line goes, up to your gear
    for i, c in ipairs(shown.columns) do
        local left = math.floor(x + at * wide + 0.5)
        columns[i]:pos(left, c.top and y or y + frames.STEP)
        if c.top then first = at - GAP end
        list[i] = {left, c.top and y or y + high + frames.STEP, c.letters * wide, c.top and LINES * high + frames.STEP or (LINES - 1) * high}
        at = at + c.letters + GAP
    end
    list[#list + 1] = {x, y, first * wide, high}
    around:draw(list, look)
    local gear = shown.equipment and equipment()
    if gear then gear.dock(math.floor(x + across * wide + BESIDE), y) end
    docked = gear ~= nil
end

local function undock()
    local gear = docked and equipment()
    if gear then gear.dock() end
    docked = false
end

local function column(i)
    local box = given.settings.strip_box
    if not columns[i] then
        columns[i] = given.texts.new('', {text = {font = box.text.font, size = box.text.size}, bg = {visible = false}, flags = {draggable = false}})
    end
    return columns[i]
end

-- It got wider when your gear came into it, so once, one that would now go over the party list moves left.
local function fit(across, gear)
    local s = given.settings
    if s.strip_gear then return end
    s.strip_gear = true
    local most = strip.start(windower.get_windower_settings(), across, gear).x
    if s.strip_box.pos.x > most then back:pos_x(most) end
    given.save()
end

-- With a box around each column it is a bit higher, so once it goes up by that much, to stay off your chat.
local function raise()
    local s = given.settings
    if s.strip_boxed then return end
    s.strip_boxed = true
    back:pos_y(math.max(4, s.strip_box.pos.y - frames.STEP))
    given.save()
end

-- what = {first, columns = {{text, letters}}, equipment = true to have that in it}, from fightbox.strip()
function strip.show(what)
    local across = strip.letters(what.columns)
    if what.columns[1] then fit(across, what.equipment) raise() end
    shown = what
    local lines = 0
    for _, c in ipairs(what.columns) do lines = math.max(lines, select(2, c.text:gsub('\n', '')) ) end
    back:bg_visible(false) back:pad(0) -- the boxes have their own
    -- a dot nobody sees, so it is always as wide and as high, to measure and to drag
    back:text(what.first .. (lines > 0 and ('\n '):rep(lines - 1) .. '\n' .. (' '):rep(math.ceil(across) - 1) .. '\\cs(0,0,0).\\cr' or ''))
    for i, c in ipairs(what.columns) do column(i):text(c.text) end
    if not what.equipment then undock() end
    strip.place()
    back:show()
    for i, t in ipairs(columns) do if what.columns[i] then t:show() else t:hide() end end
end

function strip.hide()
    undock()
    shown = nil
    if back then back:hide() around:hide() end
    for _, t in ipairs(columns) do t:hide() end
end

-- What it shows now, or nil: see strip.show.
function strip.now() return shown end
function strip.boxes() return around.list end

return strip
