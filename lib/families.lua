-- Which kind of monster an enemy is, for the abilities that only help against one kind: the "circles".
-- The game doesn't say a monster's family, but it does send the model it is drawn with, mob.models[1].
-- Models come from the Trust addon's list (cylibs/res/monsters.lua). A model not on it falls back to words in the name.
local families = {}

-- The ability, and the kind of monster it works against.
families.CIRCLES = {['Ancient Circle'] = 'Dragon', ['Holy Circle'] = 'Undead', ['Arcane Circle'] = 'Arcana', ['Warding Circle'] = 'Demon'}
families.PLURAL = {Dragon = 'dragons', Undead = 'undead', Arcana = 'arcana', Demon = 'demons'}

-- Model id = kind. Only the kinds a circle works against.
families.MODELS = {
    [318] = 'Dragon', [398] = 'Dragon', [421] = 'Dragon', [1744] = 'Dragon',                      -- wyverns, dragons, puks
    [368] = 'Undead', [369] = 'Undead', [564] = 'Undead', [1732] = 'Undead',                      -- ghosts, bhoots, skeletons, qutrubs
    [1751] = 'Undead', [1758] = 'Undead', [1766] = 'Undead',
    [290] = 'Arcana', [412] = 'Arcana', [451] = 'Arcana',                                         -- clusters, magic pots, evil weapons
    [264] = 'Demon', [1727] = 'Demon', [1775] = 'Demon',                                          -- ahrimans, imps, soulflayers
}
-- Other models we know are none of these, so their names are never guessed at.
local OTHER = {[256] = true, [260] = true, [268] = true, [272] = true, [276] = true, [277] = true, [284] = true, [288] = true, [289] = true,
    [294] = true, [296] = true, [301] = true, [308] = true, [312] = true, [316] = true, [332] = true, [336] = true, [341] = true, [344] = true,
    [349] = true, [352] = true, [356] = true, [367] = true}

-- Whole words in a name. Lower case.
families.WORDS = {
    Dragon = {'dragon', 'wyvern', 'wyrm', 'drake', 'puk', 'hydra'},
    Undead = {'skeleton', 'ghoul', 'ghast', 'ghost', 'corse', 'bhoot', 'lich', 'qutrub', 'wight', 'revenant', 'spectre', 'specter', 'phantom', 'zombie', 'vampyr'},
    Arcana = {'bomb', 'cluster', 'golem', 'snoll', 'evil weapon', 'magic pot', 'magic urn', 'doll'},
    Demon = {'ahriman', 'imp', 'demon', 'soulflayer'},
}

-- 'Dragon', 'Undead', 'Arcana', 'Demon', or nil for any other kind or one we can't tell.
function families.of(mob)
    if not mob then return end
    local model = mob.models and mob.models[1]
    if model and families.MODELS[model] then return families.MODELS[model] end
    if model and OTHER[model] then return end
    local name = ' ' .. (mob.name or ''):lower():gsub('[^%a]+', ' ') .. ' '
    for kind, words in pairs(families.WORDS) do
        for _, w in ipairs(words) do
            if name:find(' ' .. w .. ' ', 1, true) then return kind end
        end
    end
end

-- Why this ability should wait, or nil. Only the circles wait: until your target is the kind they work against.
function families.waits(name, s)
    local kind = families.CIRCLES[name]
    if not kind then return end
    if families.of(s.target) ~= kind then return 'only against ' .. families.PLURAL[kind] end
end

return families
