-- The heal log, data/heals.tsv: what you healed, how hurt they were, and who died.
start_addon()
local PATH = windower.addon_path .. 'data/heals.tsv'
local buddy

local function begin()
    become('WHM', 'SCH')
    game.party.p1, game.party.p2 = nil, nil
    buddy = add_friend('p1', BUDDY, 'Buddy')
    os.remove(PATH)
    ap('heallog on')
    play(1)
end
local function lines()
    local text, out = read_file(PATH) or '', {}
    for line in text:gmatch('[^\n]+') do
        local f = {}
        for x in (line .. '\t'):gmatch('([^\t]*)\t') do f[#f + 1] = x end
        out[#out + 1] = f
    end
    return out
end

test('a cure by hand: who, their HP before, how much, and the overheal', function()
    begin()
    health(buddy, 40) -- 400 of 1000 HP
    end_cast(ME, 'Cure IV', BUDDY, 7, 700)
    play(0.5)
    local l = lines()
    same(#l, 2, 'lines, with the heading')
    same(l[1][2], 'kind', 'the heading')
    local f = l[2]
    same(f[2], 'heal', 'kind')
    same(f[3], 'Cure IV', 'what')
    same(f[4], 'Buddy', 'target')
    same(f[5], '40', 'hp before')
    same(f[6], '700', 'healed')
    same(f[7], '600', 'missing')
    same(f[8], '100', 'overheal')
    same(f[9], '0', 'auto')
    same(f[10], 'WHM/SCH', 'job')
end)

test('a -na and a spell that is not healing', function()
    begin()
    end_cast(ME, 'Paralyna', BUDDY, 83, 4)
    end_cast(ME, 'Haste', BUDDY, 230, 33)
    play(0.5)
    local l = lines()
    same(#l, 2, 'lines, with the heading')
    same(l[2][2], 'removed', 'kind')
    same(l[2][3], 'Paralyna', 'what')
end)

test('somebody else casting is left out', function()
    begin()
    end_cast(BUDDY, 'Cure', ME, 7, 100)
    play(0.5)
    same(#lines(), 0, 'lines')
end)

test('off writes nothing', function()
    begin()
    ap('heallog off')
    end_cast(ME, 'Cure', BUDDY, 7, 100)
    play(0.5)
    same(#lines(), 0, 'lines')
    ap('heallog on')
end)
