-- Draws the wide fight window of lib/fightbox.lua. Each column is a text of its own with a box around it, so they stay straight:
-- the game moves what comes after a change of colour by a bit, so in one big text every line ended up somewhere else.
-- Behind them is one text with the first line, as big as all of it. That is the one you drag, and the others go with it.
-- The equipment display can sit at its right end, and then goes back to its own place when the strip is gone.
-- With fight_apart on, each column is a box you drag on its own. Where they are is in settings.strip_places, like 'you=272,729;foe=480,729'.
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
local joined = {}         -- where each column was in the strip, by its key: {x, y}
local places, read = {}, nil -- where each is on its own, and the text in the settings that came from
local put = {}            -- where it put each of them last
local moved = false      -- you are dragging one

-- One that is somewhere else than it was put, you dragged. An older texts library of Windower doesn't say so itself.
local function see_moved()
    for key, at in pairs(put) do
        local x, y = columns[key]:pos()
        if x ~= at[1] or y ~= at[2] then
            local up = at[3] or 0 -- how far it had grown upwards
            places[key], put[key], moved = {x, y + up}, {x, y, up}, true
        end
    end
end

function strip.setup(g)
    given = g
    back, around = g.texts.new('', g.settings.strip_box, g.settings), frames.new(g.prim, 'wide')
    g.texts.register_event(back, 'drag', function() strip.place() end)
    windower.register_event('mouse', function(kind)
        if kind ~= 2 then return end -- you let go
        see_moved()
        if moved then moved = false strip.keep() end
    end)
end

-- Writes down where the boxes are.
function strip.keep()
    local list = {}
    for key, p in pairs(places) do list[#list + 1] = ('%s=%d,%d'):format(key, p[1], p[2]) end
    table.sort(list)
    read = table.concat(list, ';')
    given.settings.strip_places = read
    given.save()
end

-- Reads them again when the settings changed, like for another character. One that is off this screen comes back on it.
local function look_up()
    local text = given.settings.strip_places or ''
    if text == read then return end
    local screen = windower.get_windower_settings()
    places, read = {}, text
    for key, x, y in text:gmatch('(%l+)=(-?%d+),(-?%d+)') do
        places[key] = {math.max(0, math.min(screen.ui_x_res - 60, tonumber(x))), math.max(0, math.min(screen.ui_y_res - 30, tonumber(y)))}
    end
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

-- A place for a box that has none yet: the nearest to the first line where nothing else is. list: where the others are, {x, y, wide, high}
local function free(list, x, y, wide, high)
    local screen, best, near = windower.get_windower_settings(), nil, nil
    local side, above = 2 * frames.BESIDE + BESIDE, frames.STEP
    for top = 30, screen.ui_y_res - high - 30, 15 do
        for left = 10, screen.ui_x_res - wide - 10, 15 do
            local far = math.abs(left - x) + math.abs(top - y)
            if not near or far < near then
                local clear = true
                for _, r in ipairs(list) do
                    if left < r[1] + r[3] + side and r[1] < left + wide + side and top < r[2] + r[4] + above and r[2] < top + high + above then clear = false break end
                end
                if clear then best, near = {left, top}, far end
            end
        end
    end
    return best
end

-- How far down the lines between the sections of a column go, or nil. line = how high one is
local function cuts(c, line)
    if not c.cuts then return end
    local list = {}
    for i, n in ipairs(c.cuts) do list[i] = n * line end
    return list
end

-- How far up a box goes when it has more lines than usual. On the lower half of the screen it grows upwards, to stay off your chat.
local function grown(c, y, line)
    local more = c.lines - ((c.top or given.settings.fight_same) and LINES or LINES - 1)
    return more > 0 and y > windower.get_windower_settings().ui_y_res / 2 and math.floor(more * line + 0.5) or 0
end

-- Each column where you dragged it, and the first line where the strip was. A new one starts at its place in the strip.
local function place_apart()
    see_moved()
    look_up()
    local x, y = back:pos()
    local size, look, list, new = given.settings.strip_box.text.size, given.settings.strip_box.bg, {}, false
    for key, p in pairs(joined) do if not places[key] then places[key], new = p, true end end -- also those with nothing in them, which are away
    local letters = #shown.first:gsub('\\cs%b()', ''):gsub('\\cr', '')
    local wide, high = frames.measure(back, size, letters, 1)
    local at, homeless = 0, nil
    for i, c in ipairs(shown.columns) do
        if not places[c.key] and not joined[c.key] then homeless = homeless or {} homeless[i] = c end
        if not places[c.key] then
            places[c.key] = joined[c.key] or {math.floor(x + at * wide + 0.5), c.top and y or y + frames.STEP + math.floor(high)}
            new = true
        end
        at = at + c.letters + GAP
        local p, lines = places[c.key], c.lines
        local one, line = frames.measure(columns[c.key], size, c.letters, lines)
        local up = grown(c, p[2], line)
        columns[c.key]:pos(p[1], p[2] - up)
        put[c.key] = {p[1], p[2] - up, up}
        list[i] = {p[1], p[2] - up, c.letters * one, lines * line, cuts = cuts(c, line)}
        if i == 1 then high = line end -- seven lines say better how high one is
    end
    list[#list + 1] = {x, y, letters * wide, high}
    for i, c in pairs(homeless or {}) do -- once, for a box that the strip never had, like your points
        local others = {}
        for n, r in ipairs(list) do if n ~= i then others[#others + 1] = r end end
        for key, p in pairs(places) do -- and those that are away for now, like the skillchain
            local here = false
            for _, o in ipairs(shown.columns) do here = here or o.key == key end
            if not here then others[#others + 1] = {p[1], p[2], 30 * wide, LINES * high} end
        end
        local p = free(others, x, y, list[i][3], math.max(list[i][4], 5 * high)) or places[c.key]
        places[c.key], put[c.key], list[i][1], list[i][2] = p, {p[1], p[2]}, p[1], p[2]
        columns[c.key]:pos(p[1], p[2])
    end
    around:draw(list, look)
    if new and not moved then strip.keep() end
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
    if given.settings.fight_apart then return place_apart() end
    local across = strip.letters(shown.columns)
    local wide, high = frames.measure(back, size, across, LINES)
    put = {}
    local at, list, first = 0, {}, across -- first: how far the box of the first line goes, up to your gear
    for i, c in ipairs(shown.columns) do
        local left = math.floor(x + at * wide + 0.5)
        joined[c.key] = {left, c.top and y or math.floor(y + high + frames.STEP + 0.5)}
        columns[c.key]:pos(left, c.top and y or y + frames.STEP)
        if c.top then first = at - GAP end
        list[i] = {left, c.top and y or y + high + frames.STEP, c.letters * wide, c.top and LINES * high + frames.STEP or (LINES - 1) * high, cuts = cuts(c, high)}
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

local function column(key)
    local box = given.settings.strip_box
    if not columns[key] then
        columns[key] = given.texts.new('', {text = {font = box.text.font, size = box.text.size}, bg = {visible = false}, flags = {draggable = false}})
        given.texts.register_event(columns[key], 'drag', function() strip.place() end)
    end
    return columns[key]
end

-- The text of a column on its own, without the line that the first one goes beside. A dot nobody sees makes it as wide as its box, to measure and to drag.
local function alone(c)
    local text = c.top and c.text or c.text:gsub('^[^\n]*\n', '')
    local last = #text:match('[^\n]*$'):gsub('\\cs%b()', ''):gsub('\\cr', '')
    return last < c.letters and text .. (' '):rep(c.letters - last - 1) .. '\\cs(0,0,0).\\cr' or text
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

-- what = {first, columns = {{key, text, letters}}, equipment = true to have that in it}, from fightbox.strip()
function strip.show(what)
    local across = strip.letters(what.columns)
    local apart = given.settings.fight_apart == true
    if what.columns[1] and not apart then fit(across, what.equipment) raise() end
    shown = what
    local lines = 0
    for _, c in ipairs(apart and {} or what.columns) do lines = math.max(lines, select(2, c.text:gsub('\n', '')) ) end
    back:bg_visible(false) back:pad(0) -- the boxes have their own
    -- a dot nobody sees, so it is always as wide and as high, to measure and to drag
    back:text(what.first .. (lines > 0 and ('\n '):rep(lines - 1) .. '\n' .. (' '):rep(math.ceil(across) - 1) .. '\\cs(0,0,0).\\cr' or ''))
    local there = {}
    for _, c in ipairs(what.columns) do
        local t = column(c.key)
        t:text(apart and alone(c) or c.text)
        t:draggable(apart)
        there[c.key] = true
    end
    if apart or not what.equipment then undock() end -- it has a place of its own too
    strip.place()
    back:show()
    for key, t in pairs(columns) do if there[key] then t:show() else t:hide() end end
end

------------------------------------------------------------------ arranging them, and back

-- Where everything is now, as one text. supplies = the box of what you are low on, which goes along.
function strip.spots(supplies)
    see_moved()
    if moved then moved = false strip.keep() end
    local x, y = back:pos()
    local a, b = supplies:pos()
    return ('first=%d,%d;supplies=%d,%d;%s'):format(x, y, a, b, given.settings.strip_places or '')
end

-- text = as from strip.spots, maybe from a bigger screen
local function put_there(text, supplies)
    local list, screen = {}, windower.get_windower_settings()
    for key, x, y in text:gmatch('(%l+)=(-?%d+),(-?%d+)') do
        x, y = math.max(0, math.min(screen.ui_x_res - 60, tonumber(x))), math.max(0, math.min(screen.ui_y_res - 30, tonumber(y)))
        if key == 'first' then back:pos(x, y)
        elseif key == 'supplies' then supplies:pos(x, y)
        else list[#list + 1] = ('%s=%d,%d'):format(key, x, y) end
    end
    table.sort(list)
    given.settings.strip_places = table.concat(list, ';')
    places, put, read, moved = {}, {}, nil, false
end

-- Puts each box where text says. Where they were is kept for strip.restore, also when you dragged some since the last time.
function strip.take(text, supplies)
    local s, now = given.settings, strip.spots(supplies)
    if now ~= s.strip_tidy or s.strip_before == '' then
        s.strip_before = ('%s,%s|%s'):format(s.fight_shape, s.fight_apart and 'on' or 'off', now)
    end
    put_there(text, supplies)
    s.fight_shape, s.fight_apart = 'wide', true
    s.strip_tidy = strip.spots(supplies)
end

-- How wide a letter and how high a line is, from a box that is there. Without one, a good guess.
local function measured()
    local s = given.settings
    local c = s.fight_apart and shown and shown.columns[1]
    local text = c and columns[c.key] or {extents = function() return 0, 0 end}
    return frames.measure(text, s.strip_box.text.size, c and c.letters or 1, c and c.lines or 1)
end

-- Puts each box where lib/arrange.lua says.
function strip.arrange(supplies, letters)
    local wide, high = measured()
    local list, s = {}, given.settings
    for key, p in pairs(require('lib/arrange').places(windower.get_windower_settings(), wide, high, letters, s.fight_same)) do list[#list + 1] = ('%s=%d,%d'):format(key, p[1], p[2]) end
    strip.take(table.concat(list, ';'), supplies)
end

-- Where each box is and how big, for the picture on the page: {{key, x, y, wide, high, here = it is on the screen now}, ...}
function strip.where(supplies, letters)
    local wide, high = measured()
    local tall, list, now = require('lib/arrange').tall(given.settings.fight_same), {}, {}
    for _, c in ipairs(shown and shown.columns or {}) do now[c.key] = c end
    for key, x, y in strip.spots(supplies):gmatch('(%l+)=(-?%d+),(-?%d+)') do
        local across, lines = now[key] and now[key].letters or letters[key], now[key] and math.min(now[key].lines, tall[key] or 0) or tall[key] -- as it is before it grows
        if key == 'first' then across = shown and #shown.first:gsub('\\cs%b()', ''):gsub('\\cr', '') or 24 end
        if key == 'supplies' and given.settings.fight_low then across = nil end -- that is on a card then
        if across and lines then
            list[#list + 1] = {key = key, x = tonumber(x), y = tonumber(y), wide = math.floor(across * wide + 0.5), high = math.floor(lines * high + 0.5), here = now[key] ~= nil or key == 'first' or key == 'supplies'}
        end
    end
    return list
end

-- Moves one box. Returns whether there is one like that.
function strip.move(key, x, y, supplies)
    local list, found = {}, false
    for name, was in strip.spots(supplies):gmatch('(%l+)=([-%d]+,[-%d]+)') do
        if name == key then found = true end
        list[#list + 1] = name .. '=' .. (name == key and ('%d,%d'):format(x, y) or was)
    end
    if found then put_there(table.concat(list, ';'), supplies) end
    return found
end

-- Everything back where it was before that. Returns whether there was something to go back to.
function strip.restore(supplies)
    local s = given.settings
    local shape, apart, text = (s.strip_before or ''):match('^(%l+),(%l+)|(.*)$')
    if not shape then return false end
    put_there(text, supplies)
    s.fight_shape, s.fight_apart, s.strip_before, s.strip_tidy = shape, apart == 'on', '', ''
    return true
end

function strip.hide()
    undock()
    shown = nil
    if back then back:hide() around:hide() end
    for _, t in pairs(columns) do t:hide() end
end

-- What it shows now, or nil: see strip.show.
function strip.now() return shown end
function strip.boxes() return around.list end

return strip
