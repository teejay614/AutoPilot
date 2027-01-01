-- Where the boxes of the fight window go when you ask it to arrange them, like in FFXIV: what you watch in a fight in a row above the chat,
-- under your character, and what you look at now and then in a column at the left edge. Only numbers: lib/strip.lua puts them there.
local frames = require('lib/frames')
local arrange = {}

local TOP = 118       -- below your buffs, which the game has at the top left
local CHAT = 288      -- from the bottom of the screen to above the chat, with one line to spare: see strip.start
local LEFT = 10       -- of the column
local RIGHT = 140     -- what the game's party list takes at the right
local LOW = 5         -- lines in the box of what you are low on

-- Lines in each box, for one that is not there now.
arrange.TALL = {first = 1, you = 7, foe = 7, debuffs = 7, chain = 8, gear = 8, points = 5, damage = 7, taken = 7, supplies = LOW, party = 7, buffs = 8}

-- The same, for when every card is as high.
function arrange.tall(same)
    if not same then return arrange.TALL end
    local out = {}
    for key, n in pairs(arrange.TALL) do out[key] = (key == 'first' or key == 'supplies') and n or 8 end
    return out
end

-- screen = {ui_x_res, ui_y_res}. wide, high = a letter and a line. letters = {[key] = how many across}.
-- Returns {[key] = {x, y}}, with first for the line that says Auto is on and supplies for what you are low on.
function arrange.places(screen, wide, high, letters, same)
    local out, TALL = {}, arrange.tall(same)
    local function across(key) return letters[key] * wide + 2 * frames.BESIDE end
    local function at(key, x, y) out[key] = {math.floor(x + frames.BESIDE + 0.5), math.floor(y + frames.ABOVE + 0.5)} end

    local row, gap, total = {'you', 'chain', 'foe', 'debuffs', 'party'}, 10, -10
    for _, key in ipairs(row) do total = total + across(key) + gap end
    local x = math.max(4, math.min((screen.ui_x_res - total) / 2, screen.ui_x_res - RIGHT - total))
    local y = math.max(4, screen.ui_y_res - CHAT - high)
    at('first', x, y)
    for _, key in ipairs(row) do
        at(key, x, y + high + frames.STEP)
        x = x + across(key) + gap
    end

    -- On a low screen the column goes on beside itself. Your points start the last one, as that box comes and goes.
    local left, top, widest, bottom = LEFT, TOP, 0, y - gap
    local function beside() left, top, widest = left + widest + gap, TOP, 0 end
    for _, c in ipairs({'gear', 'damage', 'taken', 'supplies'}) do
        local tall = TALL[c] * high + frames.STEP
        if top + tall > bottom and top > TOP then beside() end
        at(c, left, top)
        widest, top = math.max(widest, across(c)), top + tall
    end
    beside()
    at('points', left, top)
    at('buffs', left, top + TALL.points * high + frames.STEP)
    return out
end

return arrange
