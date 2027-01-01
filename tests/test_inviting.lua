-- Players who ask to join in a tell: the whole way from the tell to the trusts that come back, and who it says no to.
start_addon()
local json = require('lib/json')
local inviting = require('lib/inviting')
local mob
local FRIEND = 0x100010

local function tell(name, text, mode) -- the packet of a line in chat
    fire('incoming chunk', 0x017, '\23\0\0\0' .. string.char(mode or 3) .. '\0\0\0' .. name .. ('\0'):rep(15 - #name) .. text .. '\0', '', false, false)
end
local function levels(id, job, level, master) -- 0x0DD
    fire('incoming chunk', 0x0DD, ('\0'):rep(4) .. bytes(id, 4) .. ('\0'):rep(26) .. string.char(job, level, 1, 1, master) .. '\0', '', false, false)
end
local function trust(place, id, name) add_friend(place, id, name).mob.is_npc = true end
local function empty()
    for i = 1, 5 do
        local m = game.party['p' .. i]
        if m then game.mobs[m.mob.id] = nil end
        game.party['p' .. i] = nil
    end
    game.party.party1_count, game.party.party1_leader = 1, nil
end
local function begin()
    ap('invite stop')
    become('WAR', 'SAM')
    wear('main', 'Bravura')
    empty()
    stop_fighting()
    game.mobs[5000] = nil
    for _, line in ipairs({'on', 'fight any', 'run off', 'camp off', 'trust off', 'invite on', 'invite add Goodfriend', 'invite sync off', 'invite word inv', 'invite limit dps 3', 'invite limit carry 5'}) do ap(line) end
    play(6)
    clear()
end
local function sync_packet() for _, x in ipairs(packets_sent) do if x.id == 0x077 and not x.incoming then return x.data end end end

test('it ends the fight, sends the trusts away, invites, and then fights on', function()
    begin()
    trust('p1', 0x200009, 'Kupipi')
    mob = add_mob({id = 5000, name = 'Test Crab'})
    fight(mob)
    tell('Goodfriend', 'inv please')
    play(5)
    check(did('^/t Goodfriend One moment'), 'no answer')
    check(not did('returntrust') and not did('pcmd'), 'it did not wait for the fight')
    stop_fighting()
    mob.claim_id, mob.status, mob.distance, mob.x = 0, 0, 64, 8
    clear()
    same(wait_for('^/returntrust', 6), '/returntrust all', 'typed')
    check(not did('pcmd'), 'the invite came before the trusts were gone')
    empty()
    same(wait_for('^/pcmd', 3), '/pcmd add Goodfriend', 'typed')
    clear()
    same(wait_for_attack(6), nil, 'attacked while it waits')
    add_friend('p1', FRIEND, 'Goodfriend')
    same(wait_for_attack(6), 5000, 'attacked once they are here')
    check(said('The party is ready'), 'it does not say so')
end)

test('only tells with the word, from players you allow', function()
    begin()
    tell('Stranger', 'inv')
    tell('Goodfriend', 'how are you? still involved?')
    tell('Goodfriend', 'inv', 0)
    play(6)
    same(#typed, 0, 'things typed')
    ap('invite word Banana')
    tell('Goodfriend', 'inv')
    play(6)
    same(#typed, 0, 'typed for the old word')
    tell('Goodfriend', 'Banana!')
    same(wait_for('^/pcmd', 8), '/pcmd add Goodfriend', 'typed')
    begin()
    ap('invite off')
    tell('Goodfriend', 'inv')
    play(6)
    same(#typed, 0, 'typed when it is off')
end)

test('it says no when there is no place, or you are not the leader', function()
    begin()
    ap('invite limit dps 1') -- and that is you
    tell('Goodfriend', 'inv dps')
    play(1)
    check(did('no place for another DPS'), 'a second DPS')
    clear()
    tell('Goodfriend', 'inv healer')
    same(wait_for('^/pcmd', 8), '/pcmd add Goodfriend', 'a healer')
    begin()
    add_friend('p1', FRIEND + 1, 'Boss')
    game.party.party1_leader = FRIEND + 1
    tell('Goodfriend', 'inv')
    play(1)
    check(did('not the party leader. That is Boss'), 'somebody else leads')
    begin()
    for i = 1, 5 do add_friend('p' .. i, FRIEND + i, 'Player' .. ('abcde'):sub(i, i)) end
    tell('Goodfriend', 'inv')
    play(1)
    check(did('the party is full'), 'a full party')
end)

test('somebody who does not accept is not waited for', function()
    begin()
    tell('Goodfriend', 'inv')
    check(wait_for('^/pcmd', 8), 'no invite')
    play(185)
    check(said('Goodfriend did not accept'), 'it does not say so')
    same(inviting.busy(), false, 'busy')
end)

test('two who ask both get an invite, one after the other', function()
    begin()
    ap('invite add Otherfriend')
    tell('Goodfriend', 'inv')
    tell('Otherfriend', 'inv')
    same(wait_for('^/pcmd', 8), '/pcmd add Goodfriend', 'the first')
    add_friend('p1', FRIEND, 'Goodfriend')
    same(wait_for('^/pcmd', 3), '/pcmd add Otherfriend', 'the second')
end)

test('Level Sync goes to who joined, or to the lowest', function()
    begin()
    ap('invite sync joined')
    tell('Goodfriend', 'inv')
    check(wait_for('^/pcmd', 8), 'no invite')
    add_friend('p1', FRIEND, 'Goodfriend')
    clear()
    play(1)
    same(sync_packet(), '\119\12\0\0Goodfriend\0\0\0\0\0\0\0\6\0\0', 'the order')
    game.player.buffs = {269}
    play(1)
    check(said('Level Sync to Goodfriend'), 'it does not say so')

    begin()
    ap('invite sync lowest')
    add_friend('p1', FRIEND + 1, 'Lowfriend')
    levels(FRIEND + 1, 1, 99, 5)
    levels(FRIEND, 1, 99, 20)
    tell('Goodfriend', 'inv')
    check(wait_for('^/pcmd', 8), 'no invite')
    game.player.buffs = {269} -- synced to somebody else: off first
    add_friend('p2', FRIEND, 'Goodfriend')
    clear()
    play(2)
    same(sync_packet():byte(22), 7, 'off first')
    clear()
    game.player.buffs = {}
    play(1)
    same(sync_packet():sub(5, 13), 'Lowfriend', 'the lowest')
    play(12)
    check(said('did not go on'), 'it does not say that it failed')
end)

test('trusts wait two minutes, and leave the places that players fill', function()
    begin()
    knows({'Kupipi', 'Joachim', 'Ulmia'})
    ap('trust preset set brd, brd, whm')
    ap('trust preset on')
    ap('trust use preset')
    tell('Goodfriend', 'inv brd')
    check(wait_for('^/pcmd', 8), 'no invite')
    add_friend('p1', FRIEND, 'Goodfriend')
    clear()
    same(wait_for('^/ma', 110), nil, 'called too soon')
    same(wait_for('^/ma', 20), '/ma "Kupipi" <me>', 'the healer first')
    trust('p2', 0x200009, 'Kupipi')
    same(wait_for('^/ma', 15), '/ma "Joachim" <me>', 'then one bard')
    trust('p3', 0x20000A, 'Joachim')
    same(wait_for('^/ma', 15), nil, 'a second bard')
    ap('trust preset off')
end)

-- Who comes back, in order, when each one that is called also comes out. At most 5.
local function come_back(from, seconds)
    local out = {}
    for i = from, 5 do
        local line = wait_for('^/ma', seconds or 130)
        if not line then break end
        local name = line:match('"(.-)"')
        out[#out + 1] = name
        trust('p' .. i, 0x200020 + i, (name:gsub(' %(UC%)$', '')))
        seconds = 15
    end
    return table.concat(out, ', ')
end
local function joined(as, mine)
    tell('Goodfriend', 'inv ' .. (as or ''))
    check(wait_for('^/returntrust', 8), 'the trusts stay')
    empty()
    check(wait_for('^/pcmd', 8), 'no invite')
    add_friend('p1', FRIEND, 'Goodfriend')
end
local ALL = {'Monberaux', 'Kupipi', 'Cornelia', 'Sylvie (UC)', 'Joachim', 'Ulmia', 'Koru-Moru'}

test('trusts you called by hand come back, by who is in the party', function()
    begin()
    knows(ALL)
    trust('p1', 0x200009, 'Joachim')
    trust('p2', 0x20000A, 'Ulmia')
    ap('off') -- also with Auto off
    play(1)
    joined('dps')
    same(come_back(2), 'Monberaux, Cornelia, Sylvie (UC), Joachim', 'with nobody to heal')
    begin()
    knows(ALL)
    trust('p1', 0x200009, 'Joachim')
    play(1)
    joined('healer')
    same(come_back(2), 'Cornelia, Sylvie (UC), Joachim', 'with a healer')
    begin()
    knows(ALL)
    trust('p1', 0x200009, 'Joachim')
    play(1)
    joined('geo')
    same(come_back(2), 'Monberaux, Cornelia, Joachim', 'with a geomancer')
end)

test('trusts you called by hand all come back when nobody joins', function()
    begin()
    knows(ALL)
    trust('p1', 0x200009, 'Joachim')
    play(1)
    tell('Goodfriend', 'inv')
    check(wait_for('^/returntrust', 8), 'the trusts stay')
    empty()
    same(come_back(1, 200), 'Joachim', 'who comes back')
end)

test('a list of a job goes by the party too, and you choose who comes first', function()
    begin()
    knows(ALL)
    ap('trust clear')
    for _, n in ipairs({'Koru-Moru', 'Ulmia', 'Joachim', 'Kupipi'}) do ap('trust add ' .. n) end
    ap('trust use own')
    ap('invite first ulmia')
    add_friend('p1', FRIEND, 'Goodfriend')
    ap('trust on')
    same(come_back(2, 15), 'Kupipi, Ulmia, Koru-Moru, Joachim', 'who comes')
    clear()
    ap('invite first nobody at all')
    check(said('No trust called'), 'a name that is no trust')
    ap('invite first monberaux, cornelia, sylvie')
    ap('trust off')
end)

test('your other characters wait while one of them invites', function()
    begin()
    add_friend('p1', BUDDY, 'Buddy')
    add_mob({id = 5000, name = 'Test Crab', far = 8})
    fire('ipc message', 'autopilot inviting Buddy')
    same(wait_for_attack(5), nil, 'attacked')
    fire('ipc message', 'autopilot inviting Buddy done')
    same(wait_for_attack(5), 5000, 'attacked after that')
end)

test('the page can change it, and it is kept', function()
    begin()
    local function change(id, value) return browse('POST', '/tool', json.encode({key = 'inviting', id = id, value = value})) end
    same(change('allowed', {'goodfriend', 'Newfriend'}), 200, 'the list')
    same(change('sync', 'lowest'), 200, 'Level Sync')
    same(change('carry', 2), 200, 'how many')
    same(change('word', 'two words'), 400, 'a word that is two')
    local kept = json.decode(read_file(windower.addon_path .. 'data/Tester_invites.json'))
    same(table.concat(kept.allowed, ','), 'Goodfriend,Newfriend', 'who') same(kept.sync, 'lowest', 'sync') same(kept.limits.carry, 2, 'limit') same(kept.word, 'inv', 'word')
    ap('use inviting off')
    tell('Goodfriend', 'inv')
    play(5)
    same(#typed, 0, 'typed with the feature off')
    ap('use inviting on')
end)
