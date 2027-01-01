-- The boxes around the parts of the fight window: a dark sheet with a thin edge behind each, for lib/strip.lua and lib/smallbox.lua.
-- The game draws these behind every text. Nothing here knows what is in them: draw() gets where each one goes.
local frames = {}
frames.__index = frames

frames.BESIDE, frames.ABOVE = 6, 3 -- from the text to the edge: left and right, and above and below
frames.APART = 4                   -- from one box to the one below it
frames.STEP = 2 * frames.ABOVE + frames.APART -- how much lower that makes the text in the next one
local EDGE = {alpha = 210, red = 105, green = 130, blue = 145}
local LINE, LETTER = 1.55, 0.755   -- how high a line and how wide a letter of Consolas is, for each point of its size

-- prim = windower.prim, name = a word of its own for the names of what it draws
function frames.new(prim, name) return setmetatable({prim = prim, name = 'AutoPilot_frame_' .. name, made = {}, list = {}}, frames) end

-- How wide a letter and how high a line is on your screen, from a text that is there. Until the game can say, a good guess.
function frames.measure(text, points, letters, lines)
    local wide, high = text:extents()
    local function real(found, guess) return found > guess * 0.7 and found < guess * 1.4 and found or guess end
    return real((wide or 0) / letters, points * LETTER), real((high or 0) / lines, points * LINE)
end

-- One sheet of colour. The game is only told what changed, as this is done ten times a second.
local function sheet(self, i, x, y, wide, high, c)
    local name, now = self.name .. '_' .. i, table.concat({x, y, wide, high, c.alpha, c.red, c.green, c.blue}, ' ')
    local was = self.made[i]
    if not was then
        self.prim.create(name)
        self.prim.set_fit_to_texture(name, false)
        was = {}
        self.made[i] = was
    end
    if was.now ~= now then
        self.prim.set_position(name, x, y)
        self.prim.set_size(name, wide, high)
        self.prim.set_color(name, c.alpha, c.red, c.green, c.blue)
        was.now = now
    end
    if not was.there then self.prim.set_visibility(name, true) was.there = true end
end

local function away(self, from)
    for i = from, #self.made do
        if self.made[i].there then self.prim.set_visibility(self.name .. '_' .. i, false) self.made[i].there = false end
    end
end

-- list = where the text of each part is: {x, y, wide, high, cuts = how far down a line goes across it, between its sections}. back = the colour behind them, {alpha, red, green, blue}
function frames:draw(list, back)
    self.list = {}
    for i, r in ipairs(list) do
        local x, y = math.floor(r[1] - frames.BESIDE + 0.5), math.floor(r[2] - frames.ABOVE + 0.5)
        local wide, high = math.floor(r[1] + r[3] + frames.BESIDE + 0.5) - x, math.floor(r[2] + r[4] + frames.ABOVE + 0.5) - y
        local n = (i - 1) * 5
        sheet(self, n + 1, x, y, wide, high, back)
        sheet(self, n + 2, x, y, wide, 1, EDGE)
        sheet(self, n + 3, x, y + high - 1, wide, 1, EDGE)
        sheet(self, n + 4, x, y + 1, 1, high - 2, EDGE)
        sheet(self, n + 5, x + wide - 1, y + 1, 1, high - 2, EDGE)
        self.list[i] = {x = x, y = y, wide = wide, high = high, cuts = {}}
    end
    local n = #list * 5
    for i, r in ipairs(list) do
        local box = self.list[i]
        for k, down in ipairs(r.cuts or {}) do
            n = n + 1
            box.cuts[k] = math.floor(r[2] + down + 0.5)
            sheet(self, n, box.x + 1, box.cuts[k], box.wide - 2, 1, EDGE)
        end
    end
    away(self, n + 1)
end

function frames:hide()
    self.list = {}
    away(self, 1)
end

return frames
