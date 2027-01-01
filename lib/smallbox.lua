-- The small fight window, and the skillchain that comes up beside it only while there is one.
-- The small one answers what you look up all the time: do I keep up, who has a debuff, and what does the enemy do. It is always as wide and as high.
-- lines() and chain() write them, from the same table as the other shapes: see fightbox.look(). show() puts them on the screen.
local fightbox = require('lib/fightbox')
local frames = require('lib/frames')
local w = fightbox.words
local small = {}

local LETTERS = 50   -- across
local LABEL = 8      -- DAMAGE, PARTY and ENEMY
local MOVES = 3      -- moves of your enemy
local LINKS = 2      -- weaponskills in the pop-up
local KEEPS = 0.7    -- of the most damage anyone does: with less than that you fall behind

local given          -- texts, prim = what draws the boxes, settings = all of them
local box, pop
local rest           -- your party and the enemy, each a text of its own below the box, as each has a box around it
local around, pop_around
local showing        -- what is in them now: {parts = {text, ...}, pop}
local last           -- the skillchain it showed last: {c = it, at = when}
local now_showing    -- what both say now, for the tests: {text, pop}

function small.setup(g)
    given = g
    box, pop = g.texts.new('', g.settings.small_box, g.settings), g.texts.new('', g.settings.chain_box, g.settings)
    around, pop_around, rest = frames.new(g.prim, 'small'), frames.new(g.prim, 'chain'), {}
    local font = g.settings.small_box.text
    for i = 1, 2 do rest[i] = g.texts.new('', {text = {font = font.font, size = font.size}, bg = {visible = false}, flags = {draggable = false}}) end
    for _, t in ipairs({box, pop}) do g.texts.register_event(t, 'drag', function() small.place() end) end
end

-- Where they start for somebody new: on top of the chat, and right of the fight in the middle of your screen.
function small.start(screen)
    return {x = math.max(4, math.floor(screen.ui_x_res * 0.172)), y = math.max(4, screen.ui_y_res - 310)}
end
function small.start_chain(screen)
    return {x = math.floor(screen.ui_x_res * 0.62), y = math.floor(screen.ui_y_res * 0.555)}
end

local function label(text) return {w.left(text, LABEL), 'head'} end
local PLACES = {'st', 'nd', 'rd'}
local function place(n) return n .. (n % 100 - n % 10 ~= 10 and PLACES[n % 10] or 'th') end
local function number(n) return n >= 1e5 and ('%.0fk'):format(n / 1e3) or w.commas(math.floor(n + 0.5)) end

-- m = {a_second, place, of, top}, from scorebox.mine()
local function damage(m)
    if not m then return {label('DAMAGE'), {'-', 'dim'}} end
    local leads, line = m.place == 1, {label('DAMAGE')}
    line[2] = {number(m.a_second) .. ' a second', m.a_second >= KEEPS * m.top and 'good' or 'gold'}
    if m.place and m.of > 1 then line[3] = {('  %s of %d'):format(place(m.place), m.of)} end
    if leads then line[4] = m.of > 1 and {'  you lead', 'dim'} or nil
    elseif m.top > 0 then line[#line + 1] = {'  top ' .. number(m.top), 'dim'} end
    return line
end

-- Everyone with a debuff on one line, who can't act first.
local function party(list)
    local line, people = {label('PARTY')}, {}
    for danger = 1, 2 do
        for _, m in ipairs(list or {}) do
            local bad = false
            for _, e in ipairs(m.effects) do bad = bad or e.danger and true end
            if bad == (danger == 1) then people[#people + 1] = m end
        end
    end
    if not people[1] then line[2] = {'fine', 'dim'} return line end
    for i, m in ipairs(people) do
        local one = {{(i > 1 and '  ' or '') .. w.cut(m.name, 8) .. ' '}}
        local effects = {}
        for _, bad in ipairs({true, false}) do for _, e in ipairs(m.effects) do if (e.danger and true or false) == bad then effects[#effects + 1] = e end end end
        for _, p in ipairs(w.ills(effects, 13)) do one[#one + 1] = p end
        local keep = i < #people and #'  +9 more' or 0 -- room to say how many more there are
        if w.width(line) + w.width(one) + keep > LETTERS then
            line[#line + 1] = {('  +%d more'):format(#people - i + 1), 'dim'}
            break
        end
        for _, p in ipairs(one) do line[#line + 1] = p end
    end
    return line
end

-- What it is starting now, in pink, and then the last ones. Those that hit you are bright.
local function moves(d)
    local L = {}
    if d.doing then L[1] = {{w.left(d.doing.name, 20), 'act'}, {w.right(d.doing.on, 10), 'act'}, {w.right('now', 6), 'act'}} end
    for _, m in ipairs(d.moves) do
        if #L < MOVES then
            local hit = d.hpp ~= nil and m.kind == 'hurt'
            L[#L + 1] = {{w.left(m.name, 20), hit and 'white' or 'dim'}, {w.right(m.result, 10), hit and 'bad' or 'dim'}, {w.right(w.ago(d.now - m.at), 6), 'dim'}}
        end
    end
    if not L[1] then L[1] = {{'-', 'dim'}} end
    for i = 1, MOVES do
        L[i] = L[i] or {{''}}
        table.insert(L[i], 1, label(i == 1 and 'ENEMY' or ''))
    end
    return L
end

-- The small one as a list of texts: your damage, your party and the enemy. top = what the first line says while Auto is off: see fightbox.text()
function small.parts(top, d)
    if not top.on then return {fightbox.text(top, d)} end
    local L = {damage(d.mine), party(d.party)}
    for _, line in ipairs(moves(d)) do L[#L + 1] = line end
    local across = w.width(L[#L])
    for i, line in ipairs(L) do L[i] = w.paint(line) end
    L[#L] = L[#L] .. (' '):rep(LETTERS - across) .. '\\cs(0,0,0).\\cr' -- a dot nobody sees, so it is always as wide
    return {L[1], L[2], table.concat(L, '\n', 3)}
end

-- The skillchain as one text. over: it is done, and only stays so you can read it.
function small.chain(c, over)
    local state = over and {'over', 'dim'} or c.burst and {('BURST %.1f'):format(c.burst), 'good'}
        or c.wait and {('WAIT %.1f'):format(c.wait), 'gold'} or {('GO   %.1f'):format(c.go), 'good'}
    local L = {{{('SKILLCHAIN step %s  '):format(c.step or ''), 'head'}, state}, {over and {w.cut(c.name, 32)} or fightbox.made(c, 32)}}
    if c.burst then L[3] = {{w.cut(c.elements, 32), over and 'dim' or 'info'}} end
    for i = 1, math.min(LINKS, #(c.links or {})) do
        local link = c.links[i]
        L[#L + 1] = {{i == 1 and 'Next  ' or '      ', 'dim'}, {w.left(link.name, 16) .. ' ', over and 'dim' or link.next and 'good' or 'white'}, {link.result, over and 'dim' or fightbox.big(link.result) or 'gold'}}
    end
    if c.links and not c.links[1] then L[3] = {{'nothing of yours goes on', 'dim'}} end
    for i, line in ipairs(L) do L[i] = w.paint(line) end
    return table.concat(L, '\n')
end

local EXAMPLE = {name = 'Fusion', step = 1, go = 6.5, links = {{name = "King's Justice", result = 'Light', next = true}, {name = "Ukko's Fury", result = 'Light'}}}

-- seconds the pop-up stays after the skillchain is over
function small.stays() return math.max(0, math.min(60, tonumber(given.settings.chain_stays) or 5)) end

local function plain(text) return (text:gsub('\\cs%b()', ''):gsub('\\cr', '')) end
local function lines(text) return select(2, text:gsub('\n', '')) + 1 end
local function letters(text)
    local most = 1
    for line in (plain(text) .. '\n'):gmatch('(.-)\n') do most = math.max(most, #line) end
    return most
end

-- Puts your party and the enemy below the first one, and a box around each.
function small.place()
    if not showing then return end
    local s, x, y = given.settings, box:pos()
    local all = 0
    for _, text in ipairs(showing.parts) do all = all + lines(text) end
    local across = showing.parts[2] and LETTERS + 1 or letters(showing.parts[1])
    local wide, high = frames.measure(box, s.small_box.text.size, across, all)
    local list = {}
    for i, text in ipairs(showing.parts) do
        if i > 1 then rest[i - 1]:pos(x, math.floor(y + 0.5)) end
        list[i] = {x, y, across * wide, lines(text) * high}
        y = y + lines(text) * high + frames.STEP
    end
    around:draw(list, s.small_box.bg)
    if not showing.pop then return pop_around:hide() end
    local px, py = pop:pos()
    local across_pop, high_pop = letters(showing.pop), lines(showing.pop)
    local bigger = s.chain_box.text.size / s.small_box.text.size -- measured from the other one, as this text was only just put there
    pop_around:draw({{px, py, across_pop * wide * bigger, high_pop * high * bigger}}, s.chain_box.bg)
end

-- example: you are placing the boxes, so the pop-up has to be there to drag
function small.show(top, d, now, example)
    local parts, popup = small.parts(top, d), nil
    if not top.on then last = nil
    elseif d.chain then
        last = {c = d.chain, at = now}
        popup = small.chain(d.chain)
    elseif last and now - last.at < small.stays() then popup = small.chain(last.c, true)
    else last = nil end
    if example and not popup then popup = small.chain(EXAMPLE) end
    now_showing = {text = table.concat(parts, '\n'), pop = popup}
    showing = {parts = parts, pop = popup}
    for _, t in ipairs({box, pop}) do t:bg_visible(false) t:pad(0) end -- the boxes have their own
    -- the first one is as wide and as high as all three, with a dot nobody sees, to measure and to drag
    local below = 0
    for i = 2, #parts do below = below + lines(parts[i]) end
    box:text(parts[1] .. (below > 0 and ('\n '):rep(below - 1) .. '\n' .. (' '):rep(LETTERS) .. '\\cs(0,0,0).\\cr' or ''))
    for i, t in ipairs(rest) do if parts[i + 1] then t:text(parts[i + 1]) t:show() else t:hide() end end
    if popup then pop:text(popup) end
    small.place()
    box:show()
    if popup then pop:show() else pop:hide() end
end

function small.hide()
    last, now_showing, showing = nil, nil, nil
    if not box then return end
    for _, t in ipairs({box, pop, rest[1], rest[2], around, pop_around}) do t:hide() end
end

-- What it shows now, or nil: {text, pop}
function small.now() return now_showing end
function small.boxes() return around.list, pop_around.list end

return small
