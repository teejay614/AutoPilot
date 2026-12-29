-- What your gear gives you: BIS.worn() and the per-tick line, in gearswap/data/BestInSlot-Stats.lua.
start_addon()
local gearswap = require('lib/gearswap')
local SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'left_ear', 'right_ear', 'body', 'hands', 'left_ring', 'right_ring', 'back', 'waist', 'legs', 'feet'}

local function dress(pieces) -- {head = 'Null Masque'}: this and nothing else
    local at = 40
    for _, slot in ipairs(SLOTS) do
        game.items.equipment[slot], game.items.equipment[slot .. '_bag'] = 0, 0
        if pieces[slot] then
            at = at + 1
            carry(at, pieces[slot])
            game.items.equipment[slot] = at
        end
    end
end
local function play_as(main, sub, pieces, buffs) -- a job in this gear, with GearSwap started again
    ap('gearswap off')
    play(1)
    become(main, sub)
    dress(pieces)
    game.player.buffs = buffs or {}
    ap('gearswap on')
    play(4)
end
local function worn() return gearswap.bis().worn() end
local function rows(stat, kind) -- those of one kind
    local out = {}
    for _, r in ipairs(worn().rows[stat] or {}) do if r[3] == kind then out[#out + 1] = r end end
    return out
end

test('worn: each piece is named with what it gives', function()
    play_as('WAR', 'SAM', {head = 'Null Masque', neck = 'Bathy Choker +1'})
    same(worn().total.regen, 6, 'Regen')
    same(worn().total.refresh, 1, 'Refresh')
    same(#rows('regen', 'gear'), 2, 'pieces with Regen')
    same(rows('refresh', 'gear')[1][1], 'Null Masque', 'the piece with Refresh')
end)

test("worn: what only citizens of a nation get counts when it is yours, and isn't listed when it isn't", function()
    local pieces = {{"Elite Royal Collar", 'regen', 3}, {'Rep. Plat. Medal', 'regain', 2}, {'Sibyl Scarf', 'refresh', 1}}
    for nation = 0, 2 do -- San d'Oria, Bastok, Windurst
        game.player.nation = nation
        for i, x in ipairs(pieces) do
            play_as('WAR', 'SAM', {neck = x[1]})
            local r, who = rows(x[2], 'gear')[1], x[1] .. ', nation ' .. nation
            same(r and r[2], nation == i - 1 and x[3] or nil, who)
            same(#worn().sometimes, 0, 'what is not counted of ' .. who)
        end
    end
    play_as('WAR', 'SAM', {neck = "Elite Royal Collar"})
    same(worn().total.dt, 5, 'the rest of the collar counts for everybody')
    game.player.nation = 0
end)

test('worn: a nation in the middle of the text does not cut what comes before it', function()
    game.player.nation = 1
    play_as('DRG', 'SAM', {main = 'Rsv.Cpt. Lance'})
    same(worn().total.def, nil, 'DEF for San d\'Oria')
    local s = worn().sometimes
    same(s[1] and s[1][2], 'Enhances Resist Silence effect.', 'what is not counted')
    game.player.nation = 0
end)

test('worn: the Adoulin armour of 2026 has its set bonus, by how many pieces you wear', function()
    play_as('WHM', 'BLM', {head = 'Egbesu Beret', body = 'Egbesu Frock'})
    same(rows('refresh', 'set')[1][2], 2, 'Refresh of two Egbesu pieces')
    dress({head = 'Egbesu Beret', body = 'Egbesu Frock', hands = 'Egbesu Mitts', legs = 'Egbesu Slops', feet = 'Egbesu Clogs'})
    same(rows('refresh', 'set')[1][2], 5, 'Refresh of five Egbesu pieces')
    play_as('MNK', 'WAR', {head = 'Olorun Mask', body = 'Olorun Harness'})
    same(rows('regen', 'set')[1][2], 4, 'Regen of two Olorun pieces')
    dress({head = 'Olorun Mask', body = 'Olorun Harness', hands = 'Olorun Gloves', legs = 'Olorun Brais', feet = 'Olorun Boots'})
    same(rows('regen', 'set')[1][2], 10, 'Regen of five Olorun pieces')
end)

test('worn: a set bonus counts from two pieces on', function()
    play_as('RNG', 'WAR', {head = 'Meghanada Visor +2'})
    same(#rows('regen', 'set'), 0, 'set bonus with one piece')
    dress({head = 'Meghanada Visor +2', body = 'Meg. Cuirie +2'})
    local r = rows('regen', 'set')
    same(#r, 1, 'set bonuses')
    same(r[1][1], 'Meghanada set', 'its name')
    same(r[1][2], 3, 'Regen from two pieces')
end)

test('worn: Auto Regen and Auto Refresh count, also from the support job, and only the best of two', function()
    play_as('WAR', 'RUN', {})
    same(#rows('regen', 'trait'), 1, 'traits of WAR/RUN')
    same(rows('regen', 'trait')[1][1], 'Auto Regen', 'its name')
    same(worn().total.regen, 1, 'WAR/RUN')
    play_as('WHM', 'RUN', {})
    same(#rows('regen', 'trait'), 1, 'traits of WHM/RUN')
    same(worn().total.regen, 2, 'WHM/RUN')
    play_as('SMN', 'PLD', {})
    same(worn().total.refresh, 2, 'SMN/PLD')
end)

test('worn: without a support job the main job still counts', function()
    play_as('WHM', 'RUN', {})
    local p = game.player
    local job, id, level = p.sub_job, p.sub_job_id, p.sub_job_level
    p.sub_job, p.sub_job_id, p.sub_job_level = nil, nil, nil
    fire('job change')
    play(3)
    local got = worn().total.regen
    p.sub_job, p.sub_job_id, p.sub_job_level = job, id, level
    same(got, 2, 'WHM alone')
end)

test('worn: the same earring twice counts twice', function()
    play_as('WAR', 'SAM', {left_ear = 'Telos Earring', right_ear = 'Telos Earring'})
    local r = rows('stp', 'gear')
    same(#r, 2, 'rows')
    same(worn().total.stp, r[1][2] * 2, 'Store TP')
end)

test('worn: nothing breaks while the game has no gear to tell, and it is back after', function()
    play_as('WAR', 'SAM', {head = 'Null Masque'})
    local before = game.items.equipment
    game.items.equipment = nil
    local ok, empty = pcall(worn)
    play(2)
    game.items.equipment = before
    play(2)
    check(ok, 'reading no gear: ' .. tostring(empty))
    same(empty.total.regen, nil, 'Regen from no gear')
    same(worn().total.regen, 3, 'Regen once it is back')
end)

test('worn: what only works sometimes is named and not counted', function()
    local id
    for i, d in pairs(require('resources').item_descriptions) do
        if type(d) == 'table' and d.en == 'MP+30\nLatent effect: Adds "Refresh" effect' then id = i end
    end
    local name = require('resources').items[check(id, 'no such item')].en
    play_as('WAR', 'SAM', {neck = name})
    same(worn().total.refresh, nil, 'Refresh')
    local s = worn().sometimes
    same(#s, 1, 'pieces')
    same(s[1][1], name, 'its name')
    check(s[1][2]:find('Latent effect: Adds Refresh effect', 1, true), 'its text: ' .. s[1][2])
end)

------------------------------------------------------------------ the line in the box

local FRIEND = 0x100009
local function line() -- the per-tick line, without its colours
    play(2)
    for _, b in pairs(boxes) do
        local text = b.text and b.text:gsub('\\c[sr]%b()', ''):gsub('\\cr', '') or ''
        if text:find('DT        ', 1, true) then return text:match('Per tick[^\n]*'), text end
    end
end
local function buffs(list, gone) -- the buffs you have now, and the one that just ended
    game.player.buffs = list
    if gone then fire('lose buff', gone) end
    play(1)
end

test('per tick: what your gear gives, in the short list', function()
    play_as('WAR', 'SAM', {head = 'Null Masque'})
    same(line(), 'Per tick  HP +3  MP +1  TP +2', 'the line')
end)

test('per tick: a Refresh spell counts once you saw it land, a weaker one changes nothing, and it goes when the buff does', function()
    play_as('RDM', 'BLM', {head = 'Null Masque'})
    end_cast(FRIEND, 'Refresh II', ME, 230, 43)
    buffs({43})
    same(line(), 'Per tick  HP +3  MP +7  TP +2', 'with Refresh II')
    same(rows('refresh', 'buff')[1][1], 'Refresh II', 'where it is from')
    end_cast(FRIEND, 'Refresh', ME, 75)
    same(line(), 'Per tick  HP +3  MP +7  TP +2', 'after a Refresh with no effect')
    buffs({}, 43)
    same(line(), 'Per tick  HP +3  MP +1  TP +2', 'after it ended')
    play(20)
    buffs({43})
    same(line(), 'Per tick  HP +3  MP +1  TP +2   more from Refresh', 'with one it did not see')
end)

test('per tick: Refresh on somebody else is not yours', function()
    play_as('RDM', 'BLM', {}, {43})
    end_cast(ME, 'Refresh III', FRIEND, 230, 43)
    same(line(), 'Per tick  HP +0  MP +0  TP +0   more from Refresh', 'the line')
end)

test('per tick: a buff whose strength nobody can know is named', function()
    play_as('WAR', 'SAM', {}, {42, 196})
    same(line(), 'Per tick  HP +0  MP +0  TP +0   more from Regen, Ballad', 'the line')
end)

test("per tick: Monarch's Drink gives TP, and a drink does not replace a Refresh spell", function()
    play_as('RDM', 'BLM', {})
    act(ME, 5, id_of('items', "Monarch's Drink"), ME, {message = 375, param = 170})
    buffs({170})
    same(line(), 'Per tick  HP +0  MP +0  TP +30', "with Monarch's Drink")
    end_cast(FRIEND, 'Refresh', ME, 230, 43)
    buffs({43}, 170)
    act(ME, 5, id_of('items', 'Yagudo Drink'), ME, {message = 375, param = 43})
    same(line(), 'Per tick  HP +0  MP +3  TP +0', 'Refresh, then a Yagudo Drink')
end)

test('per tick: no MP on a job without any', function()
    play_as('WAR', 'SAM', {head = 'Null Masque'})
    local v = game.player.vitals
    local most = v.max_mp
    v.max_mp = 0
    local got = line()
    v.max_mp = most
    same(got, 'Per tick  HP +3  TP +2', 'the line')
end)

test('damage taken: Shell is only told with all stats, in words that say what it does', function()
    local function damage() return select(2, line()):match('DT  [^\n]*') end
    play_as('WAR', 'SAM', {neck = 'Loricate Torque +1'}, {41})
    same(damage(), 'DT        PDT 6%  MDT 6%', 'the short list')
    command('gs c stats all')
    local on = damage()
    command('gs c stats all')
    play_as('WAR', 'SAM', {neck = 'Loricate Torque +1'})
    command('gs c stats all')
    local off = damage()
    command('gs c stats all')
    same(on, 'DT        PDT 6%  MDT 6%   from DT 6   Shell on: magic hurts less', 'all, with Shell')
    same(off, 'DT        PDT 6%  MDT 6%   from DT 6', 'all, without Shell')
end)

test('crit and double: what your gear adds is only told with all stats, once, in the Melee line', function()
    play_as('WAR', 'SAM', {left_ear = 'Brutal Earring', neck = 'Nefarious Collar'})
    local short = select(2, line())
    command('gs c stats all')
    local all = select(2, line())
    command('gs c stats all')
    check(short:find('Double', 1, true) and not short:find('DA ', 1, true) and not short:find('Gear %d'), 'the short list: ' .. short)
    check(all:find('Melee     [^\n]*DA 5  Crit 3'), 'the Melee line: ' .. all)
    check(not all:find('Gear %d'), 'it is said twice: ' .. all)
end)

test('per tick: with all stats it stands in for Recovery, and it hides with the rest', function()
    play_as('WAR', 'SAM', {head = 'Null Masque'})
    command('gs c stats all')
    local tick, text = line()
    command('gs c stats all')
    same(tick, 'Per tick  HP +3  MP +1  TP +2', 'the line')
    check(not text:find('Recovery', 1, true), 'Recovery is still there: ' .. text)
    command('gs c stats')
    play(2)
    local seen
    for _, b in pairs(boxes) do seen = seen or b.text and b.text:find('Per tick', 1, true) end
    command('gs c stats')
    check(not seen, 'it shows while the stats are hidden')
end)

test('per tick: a piece that gives Regen or Refresh without saying how much is named', function()
    play_as('RDM', 'BLM', {left_ring = 'Sheltered Ring', neck = 'Wiglen Gorget', head = 'Null Masque'})
    same(line(), 'Per tick  HP +3  MP +1  TP +2   more from Wiglen Gorget, Sheltered Ring', 'the line')
    local id
    for i, d in pairs(require('resources').item_descriptions) do
        if type(d) == 'table' and d.en == 'MP+30\nLatent effect: Adds "Refresh" effect' then id = i end
    end
    play_as('RDM', 'BLM', {neck = require('resources').items[id].en})
    same(line(), 'Per tick  HP +0  MP +0  TP +0', 'one that only works sometimes')
end)

test('per tick: a Refresh spell is still known after you zone, but not once it is really gone', function()
    play_as('RDM', 'BLM', {})
    end_cast(FRIEND, 'Refresh II', ME, 230, 43)
    buffs({43})
    same(line(), 'Per tick  HP +0  MP +6  TP +0', 'before')
    buffs({}) -- the game tells no buffs for a moment while you zone
    play(4)
    buffs({43})
    same(line(), 'Per tick  HP +0  MP +6  TP +0', 'after zoning')
    buffs({})
    play(20)
    buffs({43})
    same(line(), 'Per tick  HP +0  MP +0  TP +0   more from Refresh', 'another one, much later')
end)

------------------------------------------------------------------ the Gear page

local json = require('lib/json')
local function page() -- what the page gets, and its stats by key
    local status, text = browse('GET', '/worn')
    same(status, 200, 'status')
    local answer, by = json.decode(text), {}
    for _, s in ipairs(answer.stats or {}) do by[s.key] = s end
    return answer, by
end

test('page: a tick stat has its pieces and no cap', function()
    play_as('WAR', 'SAM', {head = 'Null Masque'})
    local _, by = page()
    local r = check(by.refresh, 'no Refresh')
    same(r.total, 1, 'total') same(r.unit, 'tick', 'unit') same(r.group, 'Per tick', 'group')
    same(r.cap, nil, 'cap') same(r.state, 'none', 'state')
    same(#r.rows, 1, 'rows') same(r.rows[1].name, 'Null Masque', 'the piece')
    check(not by.th, 'a stat nothing gives is listed')
end)

test('page: damage taken adds the plain kind to both, and says when it is past the cap', function()
    play_as('WAR', 'SAM', {head = 'Nyame Helm', left_ring = 'Defending Ring'})
    local _, by = page()
    same(by.pdt.total, 17, 'physical') same(by.mdt.total, 17, 'magic')
    same(by.pdt.cap, 50, 'cap') same(by.pdt.state, 'under', 'state') same(by.pdt.sign, '-', 'sign')
    same(by.dt, nil, 'plain damage taken on its own')
    same(#by.pdt.rows, 2, 'rows')
end)

test('page: haste past the cap', function()
    play_as('WAR', 'SAM', {head = 'Null Masque', body = 'Null Masque', hands = 'Null Masque'}) -- 10% each: the pretend game doesn't mind
    local _, by = page()
    same(by.haste.total, 30, 'total') same(by.haste.cap, 25, 'cap') same(by.haste.state, 'over', 'state')
end)

test("page: what your job has without gear is a row of its own: a Red Mage's Fast Cast", function()
    play_as('RDM', 'BLM', {left_ear = 'Loquac. Earring'})
    local _, by = page()
    same(by.fc.total, 40, 'total') same(by.fc.cap, 80, 'cap')
    same(#by.fc.rows, 2, 'rows')
    same(by.fc.rows[2].name, 'Your job', 'where the rest is from') same(by.fc.rows[2].value, 38, 'how much')
end)

test('page: a Refresh spell can be more, a drink not, and the unknown buffs are named', function()
    play_as('RDM', 'BLM', {})
    end_cast(FRIEND, 'Refresh', ME, 230, 43)
    buffs({43, 42})
    local answer, by = page()
    same(by.refresh.rows[1].least, true, 'or more')
    same(answer.named[1], 'Regen', 'named')
    play_as('RDM', 'BLM', {})
    act(ME, 5, id_of('items', 'Yagudo Drink'), ME, {message = 375, param = 43})
    buffs({43})
    _, by = page()
    same(by.refresh.rows[1].least, nil, 'or more, on a drink')
end)

test('page: every stat that can be read has a name', function()
    play_as('WAR', 'SAM', {})
    local names = require('lib/worn').names()
    for word, stat in pairs(gearswap.bis().D.alias) do
        if stat then
            stat = stat:gsub('^%-', '')
            check(names[stat], word .. ' has no name on the page')
        end
    end
end)

test('page: it says what to do without GearSwap, or with a job file that does not read gear', function()
    same(require('lib/worn').state(nil, 'on').problem, "This job file doesn't read your gear. Add include('BestInSlot') as its last line.", 'another job file')
    ap('gearswap off')
    play(1)
    same(page().problem, 'Your gear is only read while GearSwap is on. Switch it on under Changing my gear in Config.', 'GearSwap off')
    ap('gearswap on')
    play(4)
    local _, text = browse('GET', '/state')
    check(text:find('features[^\n]*\tworn'), 'the page is not told about it')
end)

-- What the page says a piece has but doesn't count
local function uncounted(name)
    play_as('WAR', 'SAM', {body = name})
    for _, x in ipairs((page()).sometimes) do if x.name == name then return x.text end end
    return nil
end
test('page: a piece with both keeps what it always does and what only works sometimes, in whole words', function()
    same(uncounted('Unicorn Harness'), 'Adds Regen effect. Latent effect: VIT+6', 'both')
end)

test('page: what only works sometimes keeps the words that say when', function()
    local when = {}
    for i, d in pairs(require('resources').item_descriptions) do
        local item = require('resources').items[i]
        if type(d) == 'table' and item and item.slots then
            for _, words in ipairs({'While', 'Vs%.', 'On %a+sday', 'Dusk to dawn', '%a+ weather'}) do
                if not when[words] and d.en:find(words .. '[^\n:]*:[^:]*$') then when[words] = i end
            end
        end
    end
    play_as('WAR', 'SAM', {})
    for words, id in pairs(when) do
        local text = gearswap.bis().not_counted(id)
        check(text and text:find(words), words .. ' is lost: ' .. tostring(text) .. ' of ' .. id)
    end
    check(next(when), 'found no such gear')
end)

test('page: of two pieces that make you run faster only the best one is listed, as only that one works', function()
    local quick = {}
    play_as('WAR', 'SAM', {feet = "Hermes' Sandals", left_ring = 'Shneddick Ring'})
    local _, by = page()
    local s = check(by.move, 'no speed')
    same(#s.rows, 1, 'rows') same(s.rows[1].value, s.total, 'the row is the total')
end)

test('page: a number that is counted is not listed as not counted', function()
    same(uncounted('Erilaz Galea +3'):match('^[^:]*'):find('duration'), nil, 'Erilaz Galea +3: ' .. uncounted('Erilaz Galea +3'))
    play_as('WAR', 'SAM', {})
    local bis, R, bad, looked = gearswap.bis(), require('resources'), {}, 0
    for id, d in pairs(R.item_descriptions) do
        local item = R.items[id]
        local text = type(d) == 'table' and item and item.slots and bis.not_counted(id)
        if text and not text:find(':') then -- a piece where all of the text always works
            looked = looked + 1
            for name in text:lower():gmatch('([^%d]-)%s*[%+%-]?%d+') do
                name = name:gsub('^[^%a]+', '')
                while name ~= '' do
                    local stat = bis.D.alias[name] -- false: a name that is known, and left out on purpose
                    if stat then bad[#bad + 1] = item.en .. ': ' .. text end
                    if stat ~= nil then break end
                    name = name:match('^%S+%s+(.+)$') or ''
                end
            end
        end
    end
    check(looked > 100, 'looked at too few: ' .. looked)
    same(#bad, 0, 'listed and counted, like ' .. tostring(bad[1]))
end)

test("page: a set bonus AutoPilot doesn't know is listed, one it counts is not", function()
    check((uncounted("Ogier's Surcoat") or ''):find('Set: Adds Refresh effect', 1, true), "Ogier's: " .. tostring(uncounted("Ogier's Surcoat")))
    check(not (uncounted('Flamma Korazin +2') or ''):find('Set:', 1, true), 'Flamma: ' .. tostring(uncounted('Flamma Korazin +2')))
end)

test('worn: HP +10% is ten percent, not 10 HP', function()
    play_as('WAR', 'SAM', {waist = 'Plat. Mog. Belt', left_ring = 'Moonlight Ring'})
    local total = worn().total
    same(total.hppct, 10, 'HP in percent')
    same(total.hp, 110, 'HP from the ring alone')
end)
