-- Your boxes go away while a game window is open, and come back after it. The times are as they were seen in the game:
-- in a fight Windower says a menu is open nearly all the time, and for a moment after it, with no menu there.
local curtain, every, displays = require('lib/curtain'), require('lib/everyjob'), require('lib/displays')

------------------------------------------------------------------ the rule alone

-- steps = {{seconds, what you are doing, menu_open}, ...}. Returns when the boxes went and came back, like '3.0 away, 5.8 back'.
local function follow(steps)
    local way, now, was, out = curtain.rule(), 1000, false, {}
    for _, s in ipairs(steps) do
        for _ = 1, math.floor(s[1] / 0.05 + 0.5) do
            local away = way(s[2], s[3], now)
            if away ~= was then was, out[#out + 1] = away, ('%.1f %s'):format(now - 1000, away and 'away' or 'back') end
            now = now + 0.05
        end
    end
    return table.concat(out, ', ')
end

test('several fights in a row, as Windower tells them: nothing goes away', function()
    same(follow({{3, 0, false}, {0.05, 1, false}, {30, 1, true}, {1.3, 0, true}, {8, 0, false}, {0.05, 1, false}, {25, 1, true}, {0.05, 0, true}, {8, 0, false},
        {3.8, 1, false}, {18, 1, true}, {0.05, 0, true}, {10, 0, false}, {2.2, 1, false}, {20, 1, true}, {1.2, 0, true}, {7, 0, false}}), '', 'with a break between them')
    same(follow({{20, 1, true}, {1.3, 0, true}, {20, 1, true}, {1.9, 0, true}, {20, 1, true}, {0.1, 0, true}, {20, 1, true}}), '', 'straight from one to the next')
end)

test('a menu you open outside a fight', function()
    same(follow({{20, 1, true}, {1, 0, true}, {4, 0, false}, {3, 0, true}, {3, 0, false}}), '25.0 away, 28.8 back', 'a while after one')
    same(follow({{20, 1, true}, {0.5, 0, true}, {0.5, 0, false}, {3, 0, true}, {3, 0, false}}), '21.0 away, 24.8 back', 'soon after one, once it was closed')
end)

test('a menu you open straight from a fight', function()
    same(follow({{20, 1, true}, {9, 0, true}, {3, 0, false}}), '22.0 away, 29.8 back', 'it never said it was closed')
    same(follow({{20, 1, true}, {9, 2, true}, {3, 0, false}}), '22.0 away, 29.8 back', 'when you fell')
end)

test('between two menus it is closed for a moment', function()
    same(follow({{1, 0, false}, {2, 0, true}, {0.5, 0, false}, {2, 0, true}, {2, 0, false}}), '1.0 away, 6.3 back', 'from one to the next')
end)

test('talking to an NPC counts too', function()
    same(follow({{1, 0, false}, {5, 4, false}, {2, 0, false}}), '1.0 away, 6.8 back', 'without a menu')
    same(follow({{5, 1, true}, {1, 4, true}, {2, 0, true}, {2, 0, false}}), '5.0 away, 8.8 back', 'right after a fight')
end)

test('a fight that starts while a menu is open brings them back at once', function()
    same(follow({{1, 0, false}, {2, 0, true}, {9, 1, true}, {1, 0, true}, {2, 0, false}}), '1.0 away, 3.0 back', 'and they stay')
end)

test('logging out, and a menu that was open before it started', function()
    same(follow({{2, 0, true}, {3, nil, false}}), '0.0 away, 2.8 back', 'both')
end)

test('the peek button alone: again or the end of a fight is over, the start of one is not', function()
    local function press(steps) -- steps = {{what you are doing, pressed, placing}, ...}. Returns a letter for each: a = away, b = back
        local way, out = curtain.peeks(), ''
        for _, s in ipairs(steps) do out = out .. (way(s[1], s[3] or false, s[2] or false) and 'a' or 'b') end
        return out
    end
    same(press({{1}, {1, true}, {1}, {1, true}, {1}}), 'baabb', 'twice in a fight')
    same(press({{1}, {1, true}, {1}, {0}, {0}, {1}}), 'baabbb', 'forgotten in a fight')
    same(press({{0}, {0, true}, {0}, {1}, {1}, {0}, {0}}), 'baaaabb', 'pressed before a fight')
    same(press({{0, true}, {4}, {0}, {nil}, {0}, {0, true}}), 'aaaaab', 'no fight at all')
    same(press({{1, true}, {2}}), 'ab', 'when you fell')
    same(press({{0, true}, {0, false, true}, {0}}), 'abb', 'placing ends it')
end)

------------------------------------------------------------------ in the game. It starts with a menu open, as after a reload

local seen = {} -- what came on the screen while it started
local show_text, show_sheet = windower.text.set_visibility, windower.prim.set_visibility
windower.text.set_visibility = function(name, on) if on then seen[#seen + 1] = name end return show_text(name, on) end
windower.prim.set_visibility = function(name, on) if on then seen[#seen + 1] = name end return show_sheet(name, on) end
game.menu_open = true
start_addon()
windower.text.set_visibility, windower.prim.set_visibility = show_text, show_sheet

local function on_screen() -- how many boxes and sheets, and what they say
    local n, says = 0, {}
    for _, b in pairs(boxes) do if b.shown then n = n + 1 says[#says + 1] = b.text or '' end end
    for _, shown in pairs(sheets) do if shown then n = n + 1 end end
    return n, table.concat(says, '\n')
end
local function away(why) local n, says = on_screen() same(n, 0, 'on the screen ' .. why .. ' (' .. says .. ')') end
local function there(why) local n = on_screen() check(n > 3, 'only ' .. n .. ' on the screen ' .. why) return n end
local function menu(open) game.menu_open = open play(open and 0.3 or 1.2) end
local function clicked(x, y) for _, a in ipairs(fire('mouse', 1, x, y, 0, false)) do if a then fire('mouse', 2, x, y, 0, false) return 'a box' end end return 'the game' end

test('a reload with a menu open: not one box comes up until you close it', function()
    same(#seen, 0, 'boxes that came up') away('with the menu still open')
    menu(false) there('after you closed it')
end)

become('WAR', 'SAM')
wear('main', 'Bravura')
local mob = add_mob({id = 5000, name = 'Test Crab'})
ap('show all on') ap('overlay fight wide') ap('on') play(3)

test('all boxes go with a menu, and the same ones come back', function()
    local before = there('at first')
    menu(true) away('with a menu')
    for _ = 1, 20 do play(0.11) away('while it stays open') end
    game.menu_open = false play(0.5) away('just after it')
    menu(true) away('with the next menu')
    menu(false) same(there('after it'), before, 'as many as before')
    game.player.status = 4 play(0.3) away('with an NPC')
    game.player.status = 0 play(1.2) same(there('after the NPC'), before, 'as many as before the NPC')
end)

test('fights in a row, with menu_open as it really is, and not one box blinks', function()
    local function steady(seconds, what)
        local till = game.clock + seconds
        while game.clock < till do play(0.11) check(curtain.closed() == false, 'they went away ' .. what) there(what) end
    end
    for _, late in ipairs({0.02, 1.3, 0.02, 1.9}) do
        fight(mob) steady(0.2, 'as it starts') game.menu_open = true steady(4, 'in the fight')
        stop_fighting() steady(late, 'as it ends') game.menu_open = false steady(2.5, 'after it')
    end
    fight(mob) game.menu_open = true steady(3, 'in the last fight')
    stop_fighting() steady(1.7, 'just after the last fight') play(0.6) away('with a menu opened straight from the fight')
    fight(mob) play(0.2) there('as the next fight starts')
    stop_fighting() menu(false)
end)

test('with each card on its own, and in the small shape', function()
    for _, shape in ipairs({'fight apart', 'fight small', 'fight tall', 'fight wide'}) do
        ap('overlay ' .. shape) play(1)
        local before = there(shape)
        menu(true) away(shape) menu(false) same(there(shape), before, shape .. ' after it')
    end
end)

test('placing the boxes shows everything', function()
    menu(true) away('with a menu')
    ap('overlay move') play(0.3) local n = there('while placing')
    play(5) same(there('a while later'), n, 'as many') ap('overlay move') play(0.3) away('after placing, with the menu still open')
    menu(false)
end)

test('Auto off and a menu are two reasons: both have to be over', function()
    local function count() local n = 0 for _, key in ipairs({'gear', 'distance', 'tparty', 'points'}) do for _, b in ipairs(displays.find(key).boxes) do if b[2]:visible() then n = n + 1 end end end return n end
    local before = count() check(before > 1, 'only ' .. before)
    menu(true) ap('off') menu(false) same(count(), 0, 'displays with Auto off, after the menu')
    menu(true) ap('on') play(0.5) away('with Auto on again and a menu') menu(false) same(count(), before, 'displays after both')
end)

test('a box you hid stays hidden, one you ask for waits, and a tool goes too', function()
    menu(true) ap('show points off') ap('show omen on') play(0.5) away('with two changed')
    menu(false) check(not displays.find('points').on, 'points came back')
    local omen = displays.find('omen') check(omen.boxes[1], 'omen has no box')
    omen.boxes[1][2]:show() check(omen.boxes[1][2]:visible(), 'omen does not show')
    menu(true) check(not omen.boxes[1][2]:visible(), 'omen stays in front')
    command('omen') play(0.3) -- hides it, as you had it on
    menu(false) check(not omen.boxes[1][2]:visible(), 'omen came back after you hid it')
    ap('show points on') ap('show omen off') play(0.5)
end)

test('a box made while they are away comes up after it', function()
    menu(true)
    local lib = curtain.over(require('texts'))
    local made, hidden = lib.new('New here', {}), lib.new('Not wanted', {})
    made:show() hidden:show() hidden:hide() play(0.3)
    same(made:visible(), false, 'while it is open')
    menu(false) same(made:visible(), true, 'after it') same(hidden:visible(), false, 'the one that was hidden')
    made:destroy() hidden:destroy() menu(true) menu(false) -- and a box that is gone is no trouble
end)

test('a click on a hidden box is for the game', function()
    local gear = displays.find('gear').settings[1]
    ap('overlay fight off') play(1) -- or the equipment sits in the strip, where you can't drag it
    same(clicked(10, 10), 'a box', 'a click on a box') same(clicked(gear.pos.x + 5, gear.pos.y + 5), 'a box', 'on the equipment')
    menu(true)
    same(clicked(10, 10), 'the game', 'a click with a menu') same(clicked(gear.pos.x + 5, gear.pos.y + 5), 'the game', 'on the equipment')
    menu(false) ap('overlay fight wide') play(1)
end)

test("GearSwap's box goes along, and what stopped is forgotten", function()
    local function theirs() local n = 0 for name, b in pairs(boxes) do if name:find('^GearSwap') and b.shown then n = n + 1 end end return n end
    ap('overlay fight off') play(2) same(theirs(), 1, 'its boxes')
    menu(true) same(theirs(), 0, 'with a menu') menu(false) same(theirs(), 1, 'after it')
    ap('gearswap off') play(1) menu(true) menu(false) same(theirs(), 0, 'once it is off')
    ap('gearswap on') play(5) same(theirs(), 1, 'on again') ap('overlay fight wide') play(1)
end)

test('Auto goes on while they are away', function()
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    ap('ws Upheaval on') ap('ws 1000')
    menu(true) away('with a menu')
    game.abilities = ids_of('job_abilities', {'Berserk'}) ap('ja Berserk on')
    clear() fight(mob) game.player.vitals.tp = 3000
    check(wait_for('Upheaval', 10), 'it does not fight')
    game.player.vitals.tp = 0 stop_fighting() play(3) away('with the menu still open')
    local note = select(2, browse('GET', '/state')) check(note and note:find('Upheaval'), 'the page does not say so') away('after all that')
    menu(false)
end)

test('the box that says a GM wrote stays, and so does Shop prices', function()
    local function says(what) return select(2, on_screen()):find(what) end
    ap('gm test') menu(true) check(says('GM'), 'the red box is gone') same((on_screen()), 1, 'boxes on the screen')
    ap('gm ok') menu(false)
    local shop = displays.find('shopprices').boxes[1][2]
    shop:text('This shop asks') shop:show() game.menu_open = true fire('prerender') same(shop:visible(), true, 'the box for the shop')
    shop:hide() menu(false)
end)

local function peek() ap('overlay peek') play(0.3) end

test('peek: all boxes go in a fight, without a word, and come back when you press again', function()
    fight(mob) game.menu_open = true play(1)
    local before = there('in the fight')
    clear() peek() away('after one press') play(5) away('a while later') same(said('boxes'), nil, 'a line in chat')
    peek() same(there('after the next press'), before, 'as many')
    stop_fighting() menu(false)
end)

test('peek: forgotten, they come back when the fight ends', function()
    fight(mob) play(1) peek() away('in the fight')
    stop_fighting() play(0.3) there('after the fight')
    fight(mob) play(1) there('in the next fight') stop_fighting() play(1)
end)

test('peek: pressed outside a fight, the start of one does not bring them back', function()
    peek() away('outside a fight') play(20) away('a while later')
    fight(mob) play(3) away('in the fight') stop_fighting() play(0.3) there('after it')
    peek() away('pressed again') peek() there('and once more, with no fight')
end)

test('peek: Shop prices goes too, and the box that says a GM wrote stays', function()
    local shop = displays.find('shopprices').boxes[1][2]
    shop:text('This shop asks') shop:show() peek() same(shop:visible(), false, 'the box for the shop')
    ap('gm test') play(0.3) local n, says = on_screen() same(n, 1, 'boxes on the screen') check(says:find('GM'), 'the red box is not there')
    ap('gm ok') play(0.3) peek() same(shop:visible(), true, 'the box for the shop after it')
    shop:hide() play(0.3)
end)

test('peek: placing the boxes shows everything and ends it', function()
    peek() away('at first') ap('overlay move') play(0.3) there('while placing')
    clear() peek() there('pressed while placing') check(said('stay while you place them'), 'it does not say why')
    ap('overlay move') play(0.3) there('after placing')
end)

test('peek: it works with the menu switch off, and the menu is a reason of its own', function()
    menu(true) peek() away('with both') peek() away('with only the menu') menu(false) there('after the menu')
    menu(true) peek() menu(false) away('with only the peek') peek() there('after both')
    fight(mob) game.menu_open = true play(1) peek() stop_fighting() play(3) away('with a menu still open after the fight') menu(false) there('after that menu')
    ap('overlay menus off') menu(true) there('with the switch off') peek() away('after a press') peek() there('after the next')
    ap('overlay menus on') menu(false)
end)

test('peek: what you hid, and what Auto off hides, stays hidden after it', function()
    local function count() local n = 0 for _, key in ipairs({'gear', 'distance', 'tparty'}) do for _, b in ipairs(displays.find(key).boxes) do if b[2]:visible() then n = n + 1 end end end return n end
    local before = count() check(before > 0, 'no displays at first')
    peek() ap('show points off') ap('off') peek()
    check(not displays.find('points').on, 'points came back') same(count(), 0, 'displays with Auto off')
    ap('show points on') ap('on') play(0.5) same(count(), before, 'displays with Auto on')
end)

test('the switch: on by itself, and off with a command, the page or //ap use', function()
    same(every.on('menus'), true, 'on for everybody')
    clear() ap('overlay menus off') check(said('stay while a game window is open'), 'it does not say so')
    same(every.on('menus'), false, 'after the command') menu(true) there('with it off')
    ap('overlay menus on') play(0.3) away('with it on again')
    same(browse('POST', '/every', 'menus off'), 200, 'the page') play(0.3) there('after the page')
    ap('use menus on') play(0.3) away('after //ap use')
    clear() ap('overlay menus maybe') check(said('on or off'), 'a wrong word') same(every.on('menus'), true, 'after a wrong word')
    menu(false) there('at the end')
end)

test('peek: the next character starts with boxes', function()
    peek() away('before logging out')
    fire('logout') play(1) fire('login', 'Tester') play(8) ap('on') play(1)
    there('after logging in again')
end)
