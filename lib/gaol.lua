-- Which bosses of Sheol Gaol (Odyssey) you have beaten. Each gives a key item, "information on NAME", the first time, and you keep it.
-- So for that it only has to look, and what you beat before you had AutoPilot counts too.
-- The Vengeance levels come from three places:
-- 1. The Pilgrim Moogle in Rabao. "Sheol: Gaol" in his status report makes the game ask for them, and the answers have the highest level
--    you beat and your RP, for all 17. Kept for each character in data/gaol.json.
-- 2. The boss and level you pick in the Gaol. If that boss then dies, you beat it at that level.
-- 3. The rank of a boss's gear, which says the least it can be, as BG Wiki has it (Category:Odyssey, December 2026):
-- up to rank 15 needs any level, up to 20 needs V15, up to 25 needs V20 and up to 30 needs V25, the highest. It goes by the boss the gear is from.
local json = require('lib/json')
local extdata = require('extdata')
local files = require('lib/files')
local gaol = {}

local FIRST = 3237 -- the key item of the first boss. The others follow in the order they have here
local ATONEMENTS = {
    {'Dealan-dhe', 'Sgili', 'U Bnai', 'Gogmagog'},
    {'Aristaeus', 'Marmorkrebs', 'Gigelorum', 'Raskovniche', 'Procne', 'Henwen'},
    {'Xevioso', 'Ngai', 'Kalunga', 'Ongo', 'Mboze', 'Arebati'},
    {'Bumba'},
}
local TOTAL = 17
local LEVELS = {{over = 25, level = 25}, {over = 20, level = 20}, {over = 15, level = 15}} -- gear over this rank: beaten at this level or higher
local HIGHEST = 25

-- Whose gear each item is. The armour is five times the same seven sets in a row.
local FROM = {
    [21430] = 'Dealan-dhe', [21432] = 'Sgili', [21433] = 'U Bnai', [21431] = 'Gogmagog', -- Hesperiidae, Epitaph, Neo Animator, Coiste Bodhar
    [21568] = 'Aristaeus', [21926] = 'Marmorkrebs', [26116] = 'Gigelorum', -- Acrontica, Tsuru, Schere Earring
    [26218] = 'Raskovniche', [26362] = 'Procne', [26363] = 'Henwen', -- Beithir Ring, Tellen Belt, Obstinate Sash
    [21723] = 'Xevioso', [21884] = 'Xevioso', [21925] = 'Xevioso', -- Ikenga's Axe and Lance, Kunimitsu
    [21567] = 'Ngai', [22150] = 'Ngai', [21979] = 'Ngai', -- Gleti's Knife and Crossbow, Gekkei
    [21527] = 'Kalunga', [21637] = 'Kalunga', -- Sakpata's Fists and Sword
    [21675] = 'Ongo', [21724] = 'Ongo', [21832] = 'Ongo', -- Agwu's Claymore, Axe and Scythe
    [21780] = 'Mboze', [22041] = 'Mboze', -- Bunzi's Chopper and Rod
    [22100] = 'Arebati', [22151] = 'Arebati', -- Mpaca's Staff and Bow
}
for i = 0, 34 do FROM[23755 + i] = ({'Xevioso', 'Ngai', 'Kalunga', 'Arebati', 'Ongo', 'Mboze', 'Bumba'})[i % 7 + 1] end

-- The highest rank among each boss's gear, in all your bags: [boss] = rank.
local function ranks()
    local best = {}
    for _, bag in pairs(windower.ffxi.get_items() or {}) do
        for _, item in pairs(type(bag) == 'table' and bag or {}) do
            local boss = type(item) == 'table' and FROM[item.id]
            if boss then
                local ok, more = pcall(extdata.decode, item)
                local rank = ok and type(more) == 'table' and tonumber(more.rank) or 0
                if rank <= 30 and rank > (best[boss] or 0) then best[boss] = rank end
            end
        end
    end
    return best
end

-- What a rank says: the level, and whether that is it (true) or the least it can be (false). Nothing for a rank any level allows.
local function level_from(rank)
    for _, x in ipairs(LEVELS) do if (rank or 0) > x.over then return x.level, x.level == HIGHEST end end
end

-- The order the game itself has them in, for the moogle and for the boss you pick. It isn't quite the order of the key items.
local ORDER = {'Dealan-dhe', 'Sgili', 'U Bnai', 'Gogmagog', 'Aristaeus', 'Raskovniche', 'Marmorkrebs', 'Gigelorum', 'Procne', 'Henwen',
    'Xevioso', 'Ngai', 'Kalunga', 'Ongo', 'Mboze', 'Arebati', 'Bumba'}
local RABAO, MOOGLE, PICK = 247, 2001, 1001 -- the zone, and the numbers of the two menus
local PARTS = {[8] = {0, 7}, [9] = {7, 7}, [10] = {14, 3}} -- what the moogle's menu asks for: how many bosses come before it, and how many are in it
local MOST_RP = 50000

local asked, heard = nil, {} -- what the moogle's menu asked last, and the answers so far
local picked -- {name, level}: the fight you chose

local function path() return windower.addon_path .. 'data/gaol.json' end
local function me()
    local p = windower.ffxi.get_player()
    return p and p.name and p.name .. ' ' .. tostring(windower.ffxi.get_info().server)
end
-- What is kept of this character: levels and rp by boss, and told, when the moogle said it.
local function kept()
    local mine = me() and files.read_json(path())[me()]
    mine = type(mine) == 'table' and mine or {}
    return {levels = type(mine.levels) == 'table' and mine.levels or {}, rp = type(mine.rp) == 'table' and mine.rp or {}, told = tonumber(mine.told)}
end
local function keep(mine)
    local all = files.read_json(path()) -- your other characters may have written since
    all[me()] = mine
    files.write(path(), json.encode(all))
end
local function number(data, at, size)
    local n = 0
    for i = at + size - 1, at, -1 do n = n * 256 + data:byte(i) end
    return n
end

-- For every packet you send. 0x05B is a choice in a menu, or a menu asking for more. 0x05C is one that moves you, like into a fight.
function gaol.outgoing(id, data)
    if id == 0x05B and #data >= 0x14 then
        local option = number(data, 0x09, 4)
        local ours = number(data, 0x11, 2) == RABAO and number(data, 0x13, 2) == MOOGLE and data:byte(0x0F) == 1
        asked = ours and PARTS[option] and option or nil
        if asked == 8 then heard = {} end
    elseif id == 0x05C and #data >= 0x1C and number(data, 0x1B, 2) == PICK then
        local boss, level, what = ORDER[data:byte(0x15) + 1], data:byte(0x16), number(data, 0x17, 2)
        if boss and level <= HIGHEST and what == 2 then picked = {name = boss, level = level} end
    end
end

-- For every packet 0x05C, the answer to what a menu asked. Each boss is one number: the level in the lowest 5 bits, and the RP in 16 from the 8th on.
function gaol.incoming(data, now, say)
    local part = PARTS[asked]
    asked = nil
    if not part or #data < 0x24 then return end
    for i = 1, part[2] do
        local n = number(data, 1 + 4 * i, 4)
        local level, rp = n % 32, math.floor(n / 128) % 65536
        if level > HIGHEST or rp > MOST_RP then heard = {} return end -- not what we think it is
        heard[part[1] + i] = {level = level, rp = rp}
    end
    if part ~= PARTS[10] or not me() then return end
    for i = 1, TOTAL do if not heard[i] then return end end
    local before, mine = kept(), {levels = {}, rp = {}, told = now}
    local same = before.told ~= nil
    for i, name in ipairs(ORDER) do
        mine.levels[name], mine.rp[name] = heard[i].level, heard[i].rp
        if before.levels[name] ~= heard[i].level then same = false end
    end
    heard = {}
    keep(mine)
    if not same then say('Your Vengeance levels are saved. See them with //ap gaol, or on the Odyssey page') end
end

-- Something died. If it is the boss you picked, you beat it at that level.
function gaol.died(id, say)
    if not picked then return end
    local mob = windower.ffxi.get_mob_by_id(id)
    if not mob or mob.name ~= picked.name or not me() then return end
    local name, level, mine = picked.name, picked.level, kept()
    picked = nil
    if level <= (tonumber(mine.levels[name]) or -1) then return end
    mine.levels[name] = level
    keep(mine)
    say(('%s beaten at V%d. That is saved as your highest'):format(name, level))
end

-- You changed zones, so the fight you picked is over.
function gaol.left() picked, asked, heard = nil, nil, {} end

-- What is best to beat now.
local function what_next(areas)
    for n, area in ipairs(areas) do
        local left = {}
        for _, x in ipairs(area.list) do if not x.done then left[#left + 1] = x.name end end
        if #left > 0 then
            local text = 'Next: ' .. table.concat(left, ', ') .. '.'
            if n == #areas then return text end
            local opens = {n + 1}
            while opens[#opens] < #areas and areas[opens[#opens]].done == #areas[opens[#opens]].list do opens[#opens + 1] = opens[#opens] + 1 end
            return ('%s With all of Atonement %d beaten, you can open Atonement %s as party leader.'):format(text, n, table.concat(opens, ' and '))
        end
    end
    return 'You have beaten them all. A higher Vengeance level lets the gear go further: V15 for rank 20, V20 for rank 25 and V25 for rank 30.'
end

-- For the page: every Atonement with its bosses.
function gaol.state()
    local keys = windower.ffxi.get_player() and windower.ffxi.get_key_items() or {}
    if not next(keys) then return {known = false} end
    local has, best, mine, areas, count, id = {}, ranks(), kept(), {}, 0, FIRST
    for _, key in pairs(keys) do has[key] = true end
    for a, names in ipairs(ATONEMENTS) do
        local area = {name = 'Atonement ' .. a, done = 0, list = json.list({})}
        for i, name in ipairs(names) do
            local x = {name = name, done = has[id] == true}
            if x.done then
                area.done = area.done + 1
                x.level, x.sure = level_from(best[name])
                x.rank = x.level and best[name]
                local saved = tonumber(mine.levels[name])
                if saved and saved >= (x.level or 0) then -- the gear can know better, if you beat it since without picking the fight yourself
                    x.level, x.sure, x.rank = saved, mine.told ~= nil or saved == HIGHEST, nil
                end
            end
            x.rp = tonumber(mine.rp[name])
            area.list[i], id = x, id + 1
        end
        areas[a], count = area, count + area.done
    end
    return {known = true, done = count, total = TOTAL, next = what_next(areas), areas = json.list(areas),
        told = mine.told and os.date('%d %B %Y', mine.told):gsub('^0', '') or nil}
end

local function level_text(x) return x.sure and 'V' .. x.level or 'at least V' .. x.level end

-- //ap gaol, with the number of an Atonement for all of that one.
function gaol.command(word, say)
    local s = gaol.state()
    if not s.known then return say('The game didn\'t tell your key items yet. Try again in a moment') end
    if word then
        local area = s.areas[tonumber(word) or 0]
        if not area then return say('There is no Atonement ' .. word .. '. Use 1, 2, 3 or 4') end
        say(area.name)
        for _, x in ipairs(area.list) do
            local level = x.rank and (' (%s, as its gear is rank %d)'):format(level_text(x), x.rank) or x.level and (' (%s)'):format(level_text(x))
                or x.done and ' (Vengeance level not known)' or ''
            say(('%s  %s%s%s'):format(x.done and 'beaten' or 'TO DO', x.name, level, (x.rp or 0) > 0 and (', %d RP'):format(x.rp) or ''))
        end
        return
    end
    say(('Sheol Gaol: %d of %d beaten'):format(s.done, s.total))
    local levels = {}
    for _, area in ipairs(s.areas) do
        local left = {}
        for _, x in ipairs(area.list) do
            if not x.done then left[#left + 1] = x.name end
            if x.level then levels[#levels + 1] = x.name .. ' ' .. level_text(x) end
        end
        say(area.name .. ': ' .. (#left == 0 and 'all beaten' or 'to do: ' .. table.concat(left, ', ')))
    end
    say(s.next)
    if #levels > 0 then say('Vengeance: ' .. table.concat(levels, ', ')) end
    if not s.told then say('To save your real Vengeance levels, ask the Pilgrim Moogle in Rabao for a status report on Sheol: Gaol') end
end

return gaol
