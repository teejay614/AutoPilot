-- The Logs page: four levels, nothing private, and a file when you ask.
start_addon()
become('WAR', 'SAM')
play(2)
local json = require('lib/json')
local function ask(t) local code, text = browse('POST', '/logbook', json.encode(t or {})) same(code, 200, text) return json.decode(text) end
local function has(kind, text) for _, l in ipairs(ask().lines) do if l.kind == kind and l.text:find(text, 1, true) then return l end end end
local function all_events()
    windower.send_command('gs c test one')
    fire('gain buff', 33)
    fire('incoming chunk', 0x0DF, bytes(0xAB, 20), '', false, false)
end

test('level 1 has what AutoPilot says, and nothing more', function()
    ap('logs')
    check(has('chat', 'Logs are at level 1'), 'what it says')
    all_events()
    check(not has('send', 'gs c test one') and not has('buff on', '33') and not has('packet in', '0x0DF'), 'too much')
end)

test('each level adds something, and has the ones before it', function()
    ap('logs 2')
    all_events()
    check(has('send', 'gs c test one') and not has('buff on', '33'), 'level 2')
    same(ask({level = 3}).level, 3, 'from the page')
    all_events()
    check(has('buff on', 'Haste (33)') and not has('packet in', '0x0DF'), 'level 3')
    ap('logs 4')
    all_events()
    check(has('packet in', 'AB'), 'level 4')
end)

test('what people say is never in it, and where they stand is only counted', function()
    fire('incoming chunk', 0x017, 'SECRETWORDS', '', false, false)
    fire('outgoing chunk', 0x0B6, 'SECRETWORDS', '', false, false)
    local found = has('packet in', '0x017')
    check(found and found.text:find('private') and not found.text:find('53 45 43'), 'the text of a tell')
    check(has('packet out', '0x0B6').text:find('private'), 'a tell you send')
    fire('incoming chunk', 0x00D, bytes(1, 20), '', false, false)
    check(not has('packet in', '0x00D'), 'where someone stands')
end)

test('the page gets only what is new, clears it, and gets no for nonsense', function()
    local a = ask()
    windower.add_to_chat(207, 'one more \31\207line')
    local b = ask({after = a.last, started = a.started})
    local texts = {}
    for _, l in ipairs(b.lines) do check(l.id > a.last, 'an old line') texts[l.text] = true end
    check(texts['one more line'], 'the new line, without colors')
    same(#ask({clear = true}).lines, 0, 'cleared')
    same(browse('POST', '/logbook', 'nonsense'), 400, 'nonsense')
    same(browse('POST', '/logbook', '{"level":9}'), 400, 'level 9')
    ap('logs 9')
    check(said('Use //ap logs'), 'level 9 in chat')
end)

test('it stays small, and goes in a file', function()
    for i = 1, 4500 do windower.add_to_chat(207, 'line ' .. i) end
    local a = ask()
    check(a.last - a.first < 4001 and #a.lines <= 500, 'too many lines')
    check(ask({save = true}).note:find('Saved %d+ lines'), 'the note')
    local text = read_file(windower.addon_path .. 'exports/' .. game.player.name .. '_log.txt')
    check(text:find('line 4500', 1, true) and not text:find('line 100\r', 1, true), 'the file')
end)
