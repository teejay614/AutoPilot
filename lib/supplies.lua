-- What gets used up: tomahawks, angons, ninjutsu tools and your food. Says when you are low or out, and holds back what you can't use.
-- It only looks at tables. lib/snapshot.lua counts your bags, and AutoPilot.lua says the lines.
local spells = require('lib/spells')
local supplies = {}

supplies.LOW = 25 -- about a quarter of a stack of 99
supplies.LOW_FOOD = 2 -- an hour or more, as most food lasts 30 minutes or longer
supplies.LOW_MEDICINE = 2
local SLOW = 30   -- seconds after zoning to believe your bags anyway, if the game never said it was done with them

-- Those are worn in your ammo slot, so your wardrobes count for them too.
local ABILITIES = {Tomahawk = {id = 18258, name = 'Throwing Tomahawks'}, Angon = {id = 18259, name = 'Angons'}}
local INO, SHIKA, CHO = {id = 2971, name = 'Inoshishinofuda'}, {id = 2972, name = 'Shikanofuda'}, {id = 2973, name = 'Chonofuda'}
-- The tool of each ninjutsu, whether Ichi, Ni or San, and the one a main job Ninja can use in its place.
local TOOLS = {
    Katon = {id = 1161, name = 'Uchitake', any = INO}, Hyoton = {id = 1164, name = 'Tsurara', any = INO}, Huton = {id = 1167, name = 'Kawahori-Ogi', any = INO},
    Doton = {id = 1170, name = 'Makibishi', any = INO}, Raiton = {id = 1173, name = 'Hiraishin', any = INO}, Suiton = {id = 1176, name = 'Mizu-Deppo', any = INO},
    Utsusemi = {id = 1179, name = 'Shihei', any = SHIKA}, Myoshu = {id = 2642, name = 'Kabenro', any = SHIKA}, Kakka = {id = 2644, name = 'Ryuno', any = SHIKA},
    Migawari = {id = 2970, name = 'Mokujin', any = SHIKA}, Gekka = {id = 8803, name = 'Ranka', any = SHIKA}, Yain = {id = 8804, name = 'Furusumi', any = SHIKA},
    Jubaku = {id = 1182, name = 'Jusatsu', any = CHO}, Hojo = {id = 1185, name = 'Kaginawa', any = CHO}, Kurayami = {id = 1188, name = 'Sairui-Ran', any = CHO},
    Dokumori = {id = 1191, name = 'Kodoku', any = CHO}, Aisha = {id = 2555, name = 'Soshi', any = CHO}, Yurin = {id = 2643, name = 'Jinko', any = CHO},
}
supplies.WORN = {[18258] = true, [18259] = true}
supplies.IDS = {[INO.id] = true, [SHIKA.id] = true, [CHO.id] = true} -- everything worth counting
for _, list in ipairs({ABILITIES, TOOLS}) do for _, x in pairs(list) do supplies.IDS[x.id] = true end end

local function tool(spell) return TOOLS[spell:match('^(%a+): ') or ''] end

local loading         -- since when the game is sending your bags again, or nil
local told, who = {}, nil -- [item id, or the names of your food] = 'low' or 'out': what was said about it, for the character called who

-- Zoning empties your bags, and the game fills them again bit by bit.
function supplies.incoming(id, data, now)
    if id == 0x00A or id == 0x00B then loading = now
    elseif id == 0x01D and data:byte(5) == 1 then loading = nil end -- it sent all of them
end
function supplies.loading(now)
    if loading and (now - loading > SLOW or now < loading) then loading = nil end
    return loading ~= nil
end

-- What is switched on, can be used on this job, and uses something up: {name, item, any = the other tool, cast = it is a spell}.
function supplies.wanted(s, p)
    local out, seen = {}, {}
    local function add(name, item, cast)
        if not item or seen[item.id] then return end
        seen[item.id] = true
        out[#out + 1] = {name = name, item = item, any = cast and s.player.main_job == 'NIN' and item.any or nil, cast = cast}
    end
    if p.priority.abilities ~= false then
        for _, a in ipairs(p.abilities) do if a.on and s.have[a.name] then add(a.name, ABILITIES[a.name]) end end
    end
    local b = p.magic.buffs
    for _, x in ipairs(b.on and b.list or {}) do
        local def = x.on and b[x.level or 'normal'] ~= false and spells.buffs[x.name]
        for _, name in ipairs(def and def.spells or {}) do if s.spells[name] then add(x.name, tool(name), true) end end
    end
    for name, m in pairs(s.pull_moves or {}) do -- what you pull with
        if m.known then add(name:match('^%a+'), m.kind == 'ja' and ABILITIES[name] or m.kind == 'spell' and tool(name), m.kind == 'spell') end
    end
    return out
end

-- Notes what you are out of: s.out[ability] says why it can't be used, and those spells and pulls are held back.
-- counts: {[item id] = how many, [name of a food] = how many}, or nil while your bags are not known.
function supplies.look(s, p, counts)
    s.out, s.supplies, s.stock = {}, {}, counts
    if not counts then return end
    local ninja = s.player.main_job == 'NIN'
    local function short(item, cast)
        if not item or (counts[item.id] or 0) > 0 or cast and ninja and (counts[item.any.id] or 0) > 0 then return end
        return 'out of ' .. item.name
    end
    for _, x in ipairs(supplies.wanted(s, p)) do -- before the pulls are held back
        x.count, x.others = counts[x.item.id] or 0, x.any and counts[x.any.id] or 0
        s.supplies[#s.supplies + 1] = x
    end
    for name, item in pairs(ABILITIES) do s.out[name] = short(item) end
    for name, sp in pairs(s.spells) do sp.out = short(tool(name), true) end
    for name, m in pairs(s.pull_moves or {}) do
        if m.kind == 'ja' and s.out[name] or m.kind == 'spell' and short(tool(name), true) then m.known, m.ready, m.recharging = false, false, false end
    end
end

-- Medicine you only get inside a battlefield or the like. Having none is normal, so the box leaves it out.
local GIVEN = {'^Lucid ', '^Dusty ', ' Drink$', ' Tonic$', ' Buffer$', '^Healing ', '^Mana ', '^Hyper ', '^Megalixir$', '^Catholicon', '^Daedalus Wing$'}
-- The medicine that stacks. Of the rest one is a normal number to carry, so those only show when you have none.
local STACKS = {['Echo Drops'] = true, ['Eye Drops'] = true, ['Antidote'] = true, ['Remedy'] = true, ['Rmdy. Ointment'] = true,
    ['Holy Water'] = true, ['Hallowed Water'] = true, ['Panacea'] = true, ['Icarus Wing'] = true}
local function given(name)
    for _, pattern in ipairs(GIVEN) do if name:find(pattern) then return true end end
    return false
end

-- What you are out of or low on, for the box: {name, count}, the ones you are out of first. Only what is switched on.
function supplies.short(s, p)
    local out, low, seen = {}, {}, {}
    local function add(name, count, most)
        if count > most or seen[name] then return end
        seen[name] = true
        local list = count == 0 and out or low
        list[#list + 1] = {name = name, count = count}
    end
    if not s.stock then return out end -- your bags are not all there yet
    for _, x in ipairs(s.supplies or {}) do
        add(x.count == 0 and x.others > 0 and x.any.name or x.item.name, x.count + x.others, supplies.LOW)
    end
    local foods, total = {}, 0
    for _, r in ipairs(p.medicine.rules) do
        local count = s.items[r.item] or 0
        if not r.on then -- nothing to say about it
        elseif r.food then
            foods[#foods + 1], total = {name = r.item, count = count}, total + count
        elseif p.medicine.on and not given(r.item) then
            add(r.item, count, STACKS[r.item] and supplies.LOW_MEDICINE or 0)
        end
    end
    if p.medicine.food and total <= supplies.LOW_FOOD then -- one of them is enough, so it is about all of them together
        for _, f in ipairs(foods) do if total == 0 or f.count > 0 then add(f.name, f.count, supplies.LOW_FOOD) end end
    end
    for _, x in ipairs(low) do out[#out + 1] = x end
    return out
end

-- The line about your food, or nil. All that is switched on in your list counts together, as it eats the next one when the first is gone.
local function food_news(s, p)
    if not s.stock or not p.medicine.food then return end
    local names, have, total = {}, {}, 0
    for _, r in ipairs(p.medicine.rules) do
        if r.food and r.on then
            local n = s.stock[r.item] or 0
            names[#names + 1], total = r.item, total + n
            if n > 0 then have[#have + 1] = n .. ' ' .. r.item end
        end
    end
    if #names == 0 then return end
    local key = table.concat(names, ', ')
    if total > supplies.LOW_FOOD then told[key] = nil
    elseif not s.on then return -- it is said when Auto starts
    elseif total == 0 then
        local before = told[key]
        told[key] = 'out'
        if before ~= 'out' then return 'Out of food: no more ' .. table.concat(names, ' or ') end
    elseif not told[key] then
        told[key] = 'low'
        return ('Low on food: %s left'):format(table.concat(have, ' and '))
    end
end

-- The lines to say now. Each is said once, and again only after you had more than LOW (or LOW_FOOD) in between.
function supplies.news(s, p)
    local lines = {}
    if who ~= s.player.name then told, who = {}, s.player.name end
    for _, x in ipairs(s.supplies or {}) do
        local item, any, total = x.item, x.any, x.count + x.others
        if any and x.others > supplies.LOW then told[any.id] = nil end
        if total > supplies.LOW then told[item.id] = nil
        elseif not s.on then -- it is said when Auto starts
        elseif total == 0 then
            if told[item.id] ~= 'out' then
                lines[#lines + 1] = ("Out of %s, can't %s %s"):format(item.name .. (any and ' and ' .. any.name or ''), x.cast and 'cast' or 'use', x.name)
            end
            told[item.id] = 'out'
        else
            local both = x.count > 0 and x.others > 0
            local main = x.count > 0 and item or any -- several ninjutsu can live off the same tool: that is said once
            if not told[main.id] and not told[item.id] then
                lines[#lines + 1] = ('Low on %s: %d left'):format(both and item.name .. ' and ' .. any.name or main.name, total)
            end
            told[item.id] = told[item.id] or 'low'
            if x.others > 0 then told[any.id] = told[any.id] or 'low' end
        end
    end
    lines[#lines + 1] = food_news(s, p)
    return lines
end

return supplies
