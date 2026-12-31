-- Which bosses of Sheol Gaol (Odyssey) you have beaten. Each gives a key item, "information on NAME", the first time, and you keep it.
-- So this only has to look: nothing is saved, and what you beat before you had AutoPilot counts too.
-- The game doesn't send the Vengeance level. The rank of a boss's gear says something about it, as BG Wiki has it (Category:Odyssey, December 2026):
-- up to rank 15 needs any level, up to 20 needs V15, up to 25 needs V20 and up to 30 needs V25, the highest. It goes by the boss the gear is from.
local json = require('lib/json')
local extdata = require('extdata')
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
    local has, best, areas, count, id = {}, ranks(), {}, 0, FIRST
    for _, key in pairs(keys) do has[key] = true end
    for a, names in ipairs(ATONEMENTS) do
        local area = {name = 'Atonement ' .. a, done = 0, list = json.list({})}
        for i, name in ipairs(names) do
            local x = {name = name, done = has[id] == true}
            if x.done then
                area.done = area.done + 1
                x.level, x.sure = level_from(best[name])
                x.rank = x.level and best[name]
            end
            area.list[i], id = x, id + 1
        end
        areas[a], count = area, count + area.done
    end
    return {known = true, done = count, total = TOTAL, next = what_next(areas), areas = json.list(areas)}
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
            local level = x.level and (' (%s, as its gear is rank %d)'):format(level_text(x), x.rank) or x.done and ' (Vengeance level not known)' or ''
            say(('%s  %s%s'):format(x.done and 'beaten' or 'TO DO', x.name, level))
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
    if #levels > 0 then say('Vengeance, from the rank of your gear: ' .. table.concat(levels, ', ')) end
    if s.done > #levels then say('For the Vengeance levels I can\'t tell, ask the Pilgrim Moogle in Rabao') end
end

return gaol
