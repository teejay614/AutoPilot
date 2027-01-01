-- The party log, data/party.tsv: what everyone in your party and alliance does.
start_addon()
local log = require('lib/partylog')
local PATH = windower.addon_path .. 'data/party.tsv'
local MAGE, WOLF, STRANGER = 0x100004, 7001, 0x100009
local buddy, mob

local function job_of(id, main, sub) -- packet 0x0DD
    local data = '\0\0\0\0' .. bytes(id, 4) .. ('\0'):rep(26) .. string.char(main, 99, sub, 49)
    fire('incoming chunk', 0x0DD, data .. ('\0'):rep(24), '', false, false)
end
local function says(actor, target, message) -- packet 0x029
    local data = '\0\0\0\0' .. bytes(actor, 4) .. bytes(target, 4) .. bytes(0, 4) .. bytes(0, 4) .. bytes(0, 4) .. bytes(message, 2) .. bytes(0, 4)
    fire('incoming chunk', 0x029, data, '', false, false)
end
local function begin()
    log.stop()
    game.party.p1, game.party.a10, game.mobs[WOLF], game.pet, game.mobs[ME].pet_index = nil, nil, nil, nil, nil
    buddy = add_friend('p1', BUDDY, 'Buddy')
    add_friend('a10', MAGE, 'Magey')
    add_mob({id = STRANGER, name = 'Stranger', spawn_type = 1, is_npc = false})
    mob = add_mob({id = 5000, name = 'Test Crab'})
    ap('heallog on') ap('damagelog on') ap('partylog on')
    job_of(MAGE, 20, 4)
    play(2)
    os.remove(PATH) os.remove(PATH .. '.old')
    clear()
end
-- The lines there are, each by the name of its columns. wait: how long the addon gets to write them.
local function lines(wait)
    play(wait or 6)
    local out, head = {}, nil
    for text in (read_file(PATH) or ''):gmatch('[^\n]+') do
        local f = {}
        for x in (text .. '\t'):gmatch('([^\t]*)\t') do f[#f + 1] = x end
        if not head then head = f
        else
            local l = {}
            for i, c in ipairs(head) do l[c] = f[i] end
            same(#f, #log.COLUMNS, 'columns')
            out[#out + 1] = l
        end
    end
    return out
end
local function is(l, wanted) for k, v in pairs(wanted) do same(l and l[k], v, k) end end

test('a cure by somebody in the alliance: who, their job, on whom and how much', function()
    begin()
    end_cast(MAGE, 'Cure IV', BUDDY, 7, 612)
    local l = lines()
    same(#l, 1, 'lines')
    is(l[1], {['seen by'] = 'Tester', zone = 'Reisenjima', who = 'Magey', job = 'SCH', ['pet of'] = '', kind = 'heal', what = 'Cure IV', target = 'Buddy', amount = '612'})
end)

test('debuffs taken off and raises, and nothing for a spell that did not help', function()
    begin()
    end_cast(MAGE, 'Paralyna', BUDDY, 83, 4)
    end_cast(MAGE, 'Erase', BUDDY, 341, 13)
    end_cast(MAGE, 'Esuna', BUDDY, 570, 3)
    end_cast(MAGE, 'Raise III', BUDDY, 42, 0)
    end_cast(MAGE, 'Silena', BUDDY, 75, 6)
    end_cast(MAGE, 'Raise', BUDDY, 75, 0)
    end_cast(MAGE, 'Haste', BUDDY, 230, 33)
    end_cast(MAGE, 'Dispel', mob.id, 341, 33)
    local l = lines()
    same(#l, 4, 'lines')
    is(l[1], {kind = 'removed', what = 'Paralyna', target = 'Buddy', removed = require('resources').buffs[4].en, amount = ''})
    is(l[2], {kind = 'removed', what = 'Erase', removed = require('resources').buffs[13].en})
    is(l[3], {kind = 'removed', what = 'Esuna', amount = '3', removed = ''})
    is(l[4], {kind = 'raise', what = 'Raise III', target = 'Buddy'})
end)

test('damage by weaponskills, spells and skillchains', function()
    begin()
    end_ws(BUDDY, 'Savage Blade', mob.id, {param = 4321, has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
    end_cast(MAGE, 'Fire IV', mob.id, 2, 1500)
    end_ws(BUDDY, 'Savage Blade', mob.id, {message = 188, param = 0})
    end_cast(MAGE, 'Slow', mob.id, 85, 13)
    local l = lines()
    same(#l, 4, 'lines')
    is(l[1], {who = 'Buddy', kind = 'damage', what = 'Savage Blade', target = 'Test Crab', amount = '4321', hits = '1'})
    is(l[2], {who = 'Buddy', kind = 'skillchain', what = 'Light', amount = '500'})
    is(l[3], {who = 'Magey', kind = 'damage', what = 'Fire IV', amount = '1500'})
    is(l[4], {kind = 'damage', what = 'Savage Blade', amount = '0', hits = '0', misses = '1'})
end)

test('swings are added up for a minute, for each person and each enemy', function()
    begin()
    for _ = 1, 10 do
        act(BUDDY, 1, 0, mob.id, nil, {{message = 1, param = 100}, {message = 15, param = 0}})
        act(mob.id, 1, 0, BUDDY, {message = 1, param = 30})
        play(1)
    end
    same(#lines(), 0, 'lines while they can still grow')
    local l = lines(60)
    same(#l, 2, 'lines')
    is(l[1], {who = 'Buddy', kind = 'swings', target = 'Test Crab', amount = '1000', uses = '10', hits = '10', misses = '10'})
    is(l[2], {who = 'Test Crab', kind = 'hurt swings', target = 'Buddy', amount = '300', uses = '10'})
    act(BUDDY, 1, 0, mob.id, {message = 1, param = 70})
    same(#lines(66), 3, 'a new line after that')
end)

test('swings that could still grow are written when you zone', function()
    begin()
    act(BUDDY, 1, 0, mob.id, {message = 1, param = 70})
    fire('zone change', 291, 291)
    is(lines(0.2)[1], {kind = 'swings', amount = '70'})
end)

test('what enemies do to you all, and a counter', function()
    begin()
    act(mob.id, 11, id_of('monster_abilities', 'Big Scissors'), BUDDY, {message = 185, param = 444})
    act(mob.id, 4, id_of('spells', 'Fire IV'), MAGE, {message = 2, param = 333})
    act(mob.id, 1, 0, BUDDY, {message = 15, has_spike_effect = true, spike_effect_message = 33, spike_effect_param = 99})
    log.save(0, true)
    local l = lines()
    same(#l, 4, 'lines')
    is(l[1], {who = 'Test Crab', job = '', kind = 'hurt', what = 'Big Scissors', target = 'Buddy', amount = '444'})
    is(l[2], {kind = 'hurt', what = 'Fire IV', target = 'Magey', amount = '333'})
    is(l[3], {kind = 'hurt swings', misses = '1', amount = '0'})
    is(l[4], {who = 'Buddy', kind = 'swings', what = 'Counter', target = 'Test Crab', amount = '99'})
end)

test('deaths, with who did it, once each', function()
    begin()
    says(mob.id, BUDDY, 6)
    says(mob.id, BUDDY, 20)
    says(BUDDY, mob.id, 6) -- an enemy
    says(mob.id, STRANGER, 6)
    local l = lines()
    same(#l, 1, 'lines')
    is(l[1], {who = 'Test Crab', kind = 'died', target = 'Buddy'})
end)

test('a pet goes with its owner', function()
    begin()
    local wolf = add_mob({id = WOLF, name = 'Wolfie'})
    buddy.mob.pet_index = wolf.index
    play(2)
    act(WOLF, 11, id_of('monster_abilities', 'Big Scissors'), mob.id, {message = 185, param = 222})
    local l = lines()
    same(#l, 1, 'lines')
    is(l[1], {who = 'Wolfie', ['pet of'] = 'Buddy', kind = 'damage', amount = '222'})
end)

test('somebody who is not with you is left out', function()
    begin()
    end_cast(STRANGER, 'Cure', BUDDY, 7, 100)
    end_ws(STRANGER, 'Savage Blade', mob.id)
    act(mob.id, 1, 0, STRANGER, {message = 1, param = 30})
    same(#lines(70), 0, 'lines')
end)

test('what the other logs have about you is not written twice', function()
    begin()
    local pet = add_mob({id = WOLF, name = 'Wolfie', spawn_type = 2})
    game.pet, game.mobs[ME].pet_index = WOLF, pet.index
    play(2)
    local function all()
        end_cast(ME, 'Cure', BUDDY, 7, 100)
        end_ws(ME, 'Savage Blade', mob.id)
        act(ME, 1, 0, mob.id, {message = 1, param = 30})
        act(WOLF, 11, id_of('monster_abilities', 'Big Scissors'), mob.id, {message = 185, param = 222})
        act(mob.id, 11, id_of('monster_abilities', 'Big Scissors'), ME, {message = 185, param = 444})
        says(mob.id, ME, 6)
    end
    all()
    same(#lines(70), 0, 'lines with the others on')
    act(mob.id, 1, 0, ME, {message = 1, param = 30}) -- no other log has these
    is(lines(70)[1], {kind = 'hurt swings', target = 'Tester', amount = '30'})
    ap('heallog off') ap('damagelog off')
    os.remove(PATH)
    all()
    local kinds = {}
    for i, l in ipairs(lines(70)) do kinds[i] = l.kind .. ' ' .. l.who end
    same(table.concat(kinds, ', '), 'heal Tester, damage Tester, damage Wolfie, died Test Crab, swings Tester', 'with the others off')
    ap('heallog on') ap('damagelog on')
end)

test('off writes what it had and then nothing', function()
    begin()
    act(BUDDY, 1, 0, mob.id, {message = 1, param = 70})
    ap('partylog off')
    check(said('Party log OFF'), 'it does not say so')
    end_cast(MAGE, 'Cure', BUDDY, 7, 100)
    same(#lines(), 1, 'lines')
    ap('partylog on')
    check(said('Party log ON'), 'it does not say so')
    end_cast(MAGE, 'Cure', BUDDY, 7, 100)
    same(#lines(), 2, 'lines once it is on again')
end)

test('a full file is put aside, and only one is kept', function()
    begin()
    local most = log.MOST
    log.MOST = 200
    for i = 1, 4 do
        end_cast(MAGE, 'Cure', BUDDY, 7, i)
        lines()
    end
    log.MOST = most
    same(read_file(PATH):sub(1, #log.HEAD), log.HEAD, 'the heading of the new one')
    same(read_file(PATH .. '.old'):sub(1, #log.HEAD), log.HEAD, 'the heading of the old one')
end)

test('the ID of the enemy is on each line about one, so two of the same name can be told apart', function()
    begin()
    add_mob({id = 5001, name = 'Test Crab'})
    act(mob.id, 1, 0, BUDDY, {message = 1, param = 30})
    act(5001, 1, 0, BUDDY, {message = 1, param = 40})
    act(BUDDY, 1, 0, 5001, {message = 1, param = 70})
    log.save(0, true)
    act(5001, 11, id_of('monster_abilities', 'Big Scissors'), BUDDY, {message = 185, param = 444})
    end_ws(BUDDY, 'Savage Blade', mob.id, {param = 4321, has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
    end_cast(MAGE, 'Cure IV', BUDDY, 7, 612)
    says(5001, BUDDY, 6)
    local l = lines()
    same(#l, 8, 'lines')
    is(l[1], {kind = 'hurt swings', amount = '30', ['enemy id'] = '5000'})
    is(l[2], {kind = 'hurt swings', amount = '40', ['enemy id'] = '5001'})
    is(l[3], {kind = 'swings', who = 'Buddy', ['enemy id'] = '5001'})
    is(l[4], {kind = 'hurt', what = 'Big Scissors', ['enemy id'] = '5001'})
    is(l[5], {kind = 'damage', what = 'Savage Blade', ['enemy id'] = '5000'})
    is(l[6], {kind = 'skillchain', ['enemy id'] = '5000'})
    is(l[7], {kind = 'heal', ['enemy id'] = ''})
    is(l[8], {kind = 'died', target = 'Buddy', ['enemy id'] = '5001'})
end)

test('the level and master level of who did it, and nothing when the game does not tell', function()
    begin()
    local function told(id, from, job, level, master)
        fire('incoming chunk', from == 0x23 and 0x0DD or 0x0DF, ('\0'):rep(4) .. bytes(id, 4) .. ('\0'):rep(from - 9) .. string.char(job, level, 4, 53, master) .. '\0', '', false, false)
    end
    told(MAGE, 0x23, 20, 99, 23)
    told(ME, 0x21, 1, 99, 45)
    ap('damagelog off')
    play(2)
    end_cast(MAGE, 'Cure IV', BUDDY, 7, 612)
    end_cast(BUDDY, 'Cure', BUDDY, 7, 50)
    end_ws(ME, 'Savage Blade', mob.id, {param = 4321})
    told(MAGE, 0x23, 20, 75, 0) -- Level Sync
    play(2)
    end_cast(MAGE, 'Cure IV', BUDDY, 7, 612)
    told(MAGE, 0x23, 0, 0, 0) -- anonymous
    play(2)
    end_cast(MAGE, 'Cure IV', BUDDY, 7, 612)
    says(mob.id, BUDDY, 6)
    ap('damagelog on')
    local l = lines()
    same(#l, 6, 'lines')
    is(l[1], {who = 'Magey', level = '99', ['master level'] = '23'})
    is(l[2], {who = 'Buddy', level = '', ['master level'] = ''})
    is(l[3], {who = 'Tester', level = '99', ['master level'] = '45'})
    is(l[4], {who = 'Magey', level = '75', ['master level'] = '0'})
    is(l[5], {who = 'Magey', level = '', ['master level'] = ''})
    is(l[6], {kind = 'died', who = 'Test Crab', level = '', ['master level'] = ''})
end)

test('a file from before the ID keeps its lines and gets the new first line, once', function()
    begin()
    local old = log.HEAD:gsub('\tenemy id\t.*$', '\n')
    local f = io.open(PATH, 'wb') f:write(old, 'an old line\n') f:close()
    says(mob.id, BUDDY, 6)
    play(6)
    local text = read_file(PATH)
    same(text:sub(1, #log.HEAD + 12), log.HEAD .. 'an old line\n', 'the start')
    check(text:find('\tdied\t[^\n]*\t5000\t\t\n$'), 'the new line: ' .. text)
    local before = #text
    require('lib/files').retitle(PATH, log.HEAD)
    same(#read_file(PATH), before, 'a second time')
end)
