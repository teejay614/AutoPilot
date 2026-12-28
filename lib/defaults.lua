-- What everything starts with, and what the Default buttons go back to. Mostly the way Silmaril sets it up. docs/index.html has the same lists.
local defaults = {}

defaults.ORDER = {'food', 'medicine', 'cura', 'curaga', 'cures', 'waltz', 'blue', 'removal_high', 'removal', 'removal_low', 'topup', 'rolls', 'songs', 'geo', 'runes', 'abilities', 'dispel', 'debuffs_high', 'debuffs', 'debuffs_low', 'raise', 'burst',
    'buffs_high', 'buffs', 'buffs_low', 'trusts', 'weaponskills', 'combat'} -- removal, buffs and debuffs: the normal ones

local function set(list) local t = {} for _, v in ipairs(list) do t[v] = true end return t end
local HIGH = set({'Reraise', 'Doom', 'Curse', 'Petrification', 'Charm', 'Max HP Down'})
local LOW_STATUS = set({'Flash', 'Burn, Frost and the like', 'Requiem', 'Nocturne', 'Lowered stats'}) -- status effects on you and your party
local ORDERED = {'Haste', 'Refresh', 'Utsusemi', 'Reprisal', 'Protect', 'Shell'}
local NORMAL_BUFFS = set(ORDERED)
local LOW_BUFFS = {'Regen', 'Phalanx', 'Adloquium', 'Flurry', 'Animus Augeo', 'Animus Minuo', 'Blink', 'Klimaform', 'Aquaveil', 'Temper', 'Stoneskin', 'Auspice', 'Crusade'}
-- Debuffs on enemies, in the order they are cast.
local DEBUFFS = {
    high = {'Slow', 'Paralyze', 'Silence', 'Elegy', 'Nocturne', 'Addle', 'Dia', 'Bio'},
    normal = {'Distract', 'Frazzle', 'Gravity', 'Blind', 'Requiem'},
    low = {'Poison', 'Flash', 'Inundation', 'Shock', 'Rasp', 'Choke', 'Frost', 'Burn', 'Drown'},
}
local DEBUFF_LEVEL, DEBUFF_RANK, debuffs = {}, {}, 0
for _, l in ipairs({'high', 'normal', 'low'}) do
    for _, n in ipairs(DEBUFFS[l]) do
        debuffs = debuffs + 1
        DEBUFF_LEVEL[n], DEBUFF_RANK[n] = l, debuffs
    end
end
-- Which step something belongs to until you move it.
function defaults.level(name, kind)
    if kind == 'debuffs' then return DEBUFF_LEVEL[name] or 'normal' end
    if HIGH[name] then return 'high' end
    if kind == 'buffs' then return NORMAL_BUFFS[name] and 'normal' or 'low' end
    return LOW_STATUS[name] and 'low' or 'normal'
end

-- Where a buff or debuff goes in its step: these first, the others keep their order.
function defaults.rank(name, kind)
    if kind == 'debuffs' then return DEBUFF_RANK[name] or debuffs + 1 end
    for i, n in ipairs(ORDERED) do if n == name then return i end end
    for i, n in ipairs(LOW_BUFFS) do if n == name then return #ORDERED + i end end
    return #ORDERED + #LOW_BUFFS + 1
end

-- Other ways to heal than Cure and Curaga. single: one person, area: everyone close to you. The numbers are the HP each restores, until it has seen yours.
defaults.HEALS = {
    cura = {title = 'Cura', area = {['Cura'] = 150, ['Cura II'] = 350, ['Cura III'] = 450}, group_hpp = 75, group_over = 10},
    waltz = {title = 'Waltzes', ja = true, hpp = 75, over = 30, group_hpp = 80, group_over = 30,
        single = {['Curing Waltz'] = 60, ['Curing Waltz II'] = 130, ['Curing Waltz III'] = 270, ['Curing Waltz IV'] = 450, ['Curing Waltz V'] = 600},
        area = {['Divine Waltz'] = 60, ['Divine Waltz II'] = 280}},
    blue = {title = 'Blue magic cures', hpp = 75, over = 30, group_hpp = 75, group_over = 10,
        single = {['Pollen'] = 14, ['Wild Carrot'] = 120, ['Magic Fruit'] = 250, ['Plenilune Embrace'] = 350, ['Restoral'] = 640},
        area = {['Healing Breeze'] = 40, ['White Wind'] = 250}, me = {'Pollen', 'Restoral'}}, -- me: only works on yourself
}

return defaults
