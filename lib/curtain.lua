-- Takes every box off your screen while a window of the game is open, so you can read and click it, and puts them back after it.
-- It only decides at the very last step whether a box shows. Everything behind it goes on: Auto, what the boxes count, and what they say.
-- over() and prim() wrap what makes the boxes. What a box wants itself is remembered, so one that was hidden stays hidden.
-- Windower only says that some menu is open, not which. And in a fight it says so nearly all the time, with no menu there, so then nothing hides.
-- For a fight there is //ap overlay peek: you say it yourself, with a macro. That is a reason of its own, apart from the menu.
local curtain = {}

local BACK = 0.8  -- seconds after the window closes that the boxes come back: between two menus it is closed for a moment
local STILL = 2   -- seconds after a fight that it may still say a menu is open when there is none
local LOOK = 0.05 -- how often it looks

local FIGHTING, TALKING = 1, 4 -- what you are doing, as the game numbers it

local closed = false -- your boxes are away now, for a game window
local peeking = false -- and for you, as you asked with //ap overlay peek
local pressed = false -- you asked, and it still has to look at it
local made = {}      -- every box there is, by itself or its name: {lib, box, wanted, owner, away(), stays}

-- Returns a function that says whether a game window is in the way: way(what you are doing, whether Windower says a menu is open, now)
function curtain.rule()
    local fought, left, lasting = false, 0, false -- left = when the fight ended. lasting = it has said so ever since
    local open, seen = false, 0
    return function(status, menu, now)
        if status == FIGHTING then
            fought, open = true, false
            return false
        end
        if fought then fought, left, lasting = false, now, true end
        if not menu or status == TALKING or now - left >= STILL then lasting = false end
        if status == TALKING or menu and not lasting then open, seen = true, now
        elseif now - seen >= BACK then open = false end
        return open
    end
end

-- Returns a function that says whether you are peeking: way(what you are doing, whether you are placing the boxes, whether you pressed it just now)
-- It is over when you press again, when a fight ends, or when you place them. Not when a fight starts.
function curtain.peeks()
    local fought, away = false, false
    return function(status, placing, press)
        if press then away = not away end
        if placing or fought and status ~= FIGHTING then away = false end
        fought = status == FIGHTING
        return away
    end
end

local function put(b) b.lib.visible(b.box, b.wanted and not (b.away and b.away()) and not peeking and (b.stays or not closed)) end

-- Shows or hides each box again, after a reason to hide them came or went.
function curtain.refresh()
    for _, b in pairs(made) do pcall(put, b) end -- one may be gone already
end

-- The texts or images library, with boxes that go away and come back without knowing it. g, if given:
-- away() = another reason to hide them, stays = true for boxes that a game window doesn't hide, but peeking does, owner = for curtain.drop()
function curtain.over(lib, g)
    g = g or {}
    local mine = setmetatable({}, {__index = lib})
    local function want(box, v)
        local b = made[box]
        if not b then return lib.visible(box, v) end
        b.wanted = v
        put(b)
    end
    function mine.show(box) want(box, true) end
    function mine.hide(box) want(box, false) end
    function mine.visible(box, v) -- asked like this it is what the box wants. box:visible() is whether you see it, for the mouse
        if v ~= nil then return want(box, v and true or false) end
        if made[box] then return made[box].wanted end
        return lib.visible(box)
    end
    function mine.destroy(box, ...)
        made[box] = nil
        return lib.destroy(box, ...)
    end
    function mine.new(...)
        local box = lib.new(...)
        made[box] = {lib = lib, box = box, wanted = lib.visible(box), owner = g.owner, away = g.away, stays = g.stays}
        for _, name in ipairs({'show', 'hide', 'destroy'}) do rawset(box, name, mine[name]) end
        rawset(box, 'visible', function(_, v)
            if v == nil then return lib.visible(box) end
            mine.visible(box, v)
        end)
        return box
    end
    return mine
end

-- The same for windower.prim, which draws the sheets behind the fight window.
function curtain.prim(prim)
    local lib = {visible = prim.set_visibility}
    return setmetatable({set_visibility = function(name, v)
        made[name] = made[name] or {lib = lib, box = name}
        made[name].wanted = v
        put(made[name])
    end}, {__index = prim})
end

-- Forgets the boxes of one that stopped, as they are gone.
function curtain.drop(owner)
    for box, b in pairs(made) do if b.owner == owner then made[box] = nil end end
end

function curtain.closed() return closed end

-- For //ap overlay peek: takes every box away, or puts them back. It happens the next time it looks.
function curtain.press() pressed = not pressed end

-- g: placing() = true while you are placing them, so nothing may hide. off() = true while a game window hides nothing, as you switched that off.
-- Call it before anything else is asked to draw, so they are right from the first time on.
function curtain.setup(g)
    local in_the_way, peeks, look_at = curtain.rule(), curtain.peeks(), 0
    windower.register_event('logout', function() peeks, pressed = curtain.peeks(), false end) -- the next character starts with boxes
    windower.register_event('prerender', function()
        local now = os.clock()
        if now < look_at and look_at - now <= LOOK then return end
        look_at = now + LOOK
        local p = windower.ffxi.get_player()
        local hides = in_the_way(p and p.status, p ~= nil and windower.ffxi.get_info().menu_open, now) and not g.placing() and not g.off()
        local peek = peeks(p and p.status, g.placing(), pressed)
        pressed = false
        if hides ~= closed or peek ~= peeking then
            closed, peeking = hides, peek
            curtain.refresh()
        end
    end)
end

return curtain
