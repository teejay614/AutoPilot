-- What in your bags could be kept somewhere else: on a Porter Moogle's storage slip, or with an NPC who holds it for you.
-- It reads the bags findAll saved for each of your characters. Nothing here moves an item.
local storage = {}

-- The NPCs who hold ordinary items, checked on BG-Wiki in December 2026. Names are as the game's item list spells them.
local function each(names, ...) -- 'Leaf%s Stone' with tip, slit... and then '', ' +1', ' +2'
    local out = {}
    for _, a in ipairs(names) do for _, b in ipairs({...}) do out[#out + 1] = a .. b end end
    return out
end
local AUGMENT = {}
for _, kind in ipairs({'Leaf', 'Snow', 'Dusk'}) do
    for _, x in ipairs(each({kind .. 'tip Stone', kind .. 'slit Stone', kind .. 'dim Stone', kind .. 'orb Stone'}, '', ' +1', ' +2')) do AUGMENT[#AUGMENT + 1] = x end
end
for _, x in ipairs(each({'Ghastly Stone', 'Verdigris St.', 'Wailing Stone'}, '', ' +1', ' +2')) do AUGMENT[#AUGMENT + 1] = x end
local CHAPTERS = {}
for n = 1, 10 do CHAPTERS[n] = "Rem's Tale Ch." .. n end
local CRYSTALS = {}
for _, e in ipairs({'Fire', 'Ice', 'Wind', 'Earth', 'Lightning', 'Water', 'Light', 'Dark'}) do
    CRYSTALS[#CRYSTALS + 1] = e .. ' Crystal'
    CRYSTALS[#CRYSTALS + 1] = e .. ' Cluster'
end

storage.NPCS = {
    {npc = 'Shami', at = 'Port Jeuno (H-8)', most = '9,999 of each', items = {"Beastmen's Seal", "Kindred's Seal", "Kindred's Crest", 'H. Kindred Crest', 'S. Kindred Crest'}},
    {npc = 'Monisette', at = 'Port Jeuno (I-8)', most = '255 of each', note = 'Talk to Sagheera once first', items = CHAPTERS},
    {npc = 'Oseem', at = 'Norg (I-7)', most = '250 of each', note = '100 silt for each one you give', items = {'Pellucid Stone', 'Fern Stone', 'Taupe Stone'}},
    {npc = 'Divainy-Gamainy', at = 'Western Adoulin (J-10)', items = AUGMENT},
    {npc = 'Lola', at = 'Eastern Adoulin (G-8)', most = '999 of each', note = 'Talk to Oston once, then to Lola twice', items = {'Lebondopt Wing', 'Pulchridopt Wing'}},
    {npc = 'Lorissa', at = 'Yorcia Weald (I-10), the ??? by the Augural Conveyor', items = {'Mellidopt Wing'}},
    {npc = 'Ephemeral Moogle', at = 'By the crafting guilds, and in your Mog Garden', most = '5,000 crystals of each element, a cluster counts as 12', items = CRYSTALS},
}

-- Things people would like an NPC to hold, but none does: not on BG-Wiki, its forums or patch notes in December 2026.
-- They are listed anyway, so you can see how much room they take and whether another character could keep them.
storage.NOBODY = {"Pluton", "Beitetsu", "Riftborn Boulder", "Riftcinder", "Riftdross", "Heavy Metal", "Alexandrite", "H-P Bayld", "Umbral Marrow",
    "Mulcibar's Scoria", "Voiddust", "Cobalt Cell", "Rubicund Cell", "Xanthous Cell", "Jade Cell", "Phase Displacer",
    "O. Bronzepiece", "M. Silverpiece", "R. Goldpiece", "1 Byne Bill", "100 Byne Bill", "10,000 Byne Bill", "T. Whiteshell", "L. Jadeshell", "R. Stripeshell"}

local function has(flags, name) -- the resources library gives flags as a set
    if type(flags) ~= 'table' then return false end
    for k, v in pairs(flags) do if v == name or k == name and v == true then return true end end
    return false
end

-- Not bags you keep things in, or not ones a slip or an NPC empties.
local SKIP = {['key items'] = true, gil = true, temporary = true, recycle = true}

local made -- item number -> the NPC who holds it, and -> the slip it goes on
local function index(res)
    if made then return made end
    local by_name = {}
    for id, x in pairs(res.items) do if type(x) == 'table' and x.en and not by_name[x.en] then by_name[x.en] = id end end
    local npc, slip, nobody = {}, {}, {}
    for _, name in ipairs(storage.NOBODY) do if by_name[name] then nobody[by_name[name]] = true end end
    for _, n in ipairs(storage.NPCS) do
        for _, name in ipairs(n.items) do if by_name[name] then npc[by_name[name]] = n end end
    end
    for _, s in pairs(res.slips or {}) do
        if type(s) == 'table' and s.item_id then
            for _, id in ipairs(s.items or {}) do if id > 0 then slip[id] = s end end
        end
    end
    made = {npc = npc, slip = slip, nobody = nobody}
    return made
end
storage.index = index

local function by(a, b)
    if a.first ~= b.first then return a.first < b.first end
    if a.who ~= b.who then return a.who < b.who end
    if a.to ~= b.to then return a.to < b.to end
    return a.name < b.name
end

-- everyone: {name = {bag = {['item number'] = count}}}, as findAll saves it. me: your character's name, to put you first.
-- Returns {slips = rows, npcs = rows, nobody = rows}. A row: who, name, count, where (the bags), and for a slip: slip, have (you own that slip),
-- stored (one is on it already, so this one can't go); for an NPC: npc, at, most, note; for nobody: mine (only this character can hold it).
function storage.scan(everyone, res, me)
    local i = index(res)
    local slips, npcs, nobody = {}, {}, {}
    for who, bags in pairs(everyone) do
        local found, owned, on_slip = {}, {}, {}
        for bag, items in pairs(bags) do
            if type(items) == 'table' and bag:find('^slip ') then
                for id in pairs(items) do on_slip[tonumber(id)] = true end
            elseif type(items) == 'table' and not SKIP[bag] then
                for id, count in pairs(items) do
                    id = tonumber(id)
                    if id and res.items[id] then
                        owned[id] = true
                        if i.npc[id] or i.slip[id] or i.nobody[id] then
                            local f = found[id] or {count = 0, bags = {}}
                            found[id] = f
                            f.count = f.count + count
                            f.bags[#f.bags + 1] = bag
                        end
                    end
                end
            end
        end
        for id, f in pairs(found) do
            table.sort(f.bags)
            local row = {first = who == me and 0 or 1, who = who, name = res.items[id].en, count = f.count, where = f.bags}
            local s, n = i.slip[id], i.npc[id]
            if s then
                row.to, row.slip, row.have, row.stored = s.en, s.en, owned[s.item_id] == true, on_slip[id] == true
                slips[#slips + 1] = row
            elseif n then
                row.to, row.npc, row.at, row.most, row.note = n.npc, n.npc, n.at, n.most, n.note
                npcs[#npcs + 1] = row
            else
                local flags = res.items[id].flags
                row.to, row.mine = '', has(flags, 'Exclusive') or has(flags, 'No PC Trade')
                nobody[#nobody + 1] = row
            end
        end
    end
    table.sort(slips, by)
    table.sort(npcs, by)
    table.sort(nobody, by)
    return {slips = slips, npcs = npcs, nobody = nobody}
end

return storage
