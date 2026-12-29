-- Numbers used by BestInSlot.lua. You can tune anything here; nothing in this file runs by itself.
-- Sources: item stats come from Windower's resources at run time. Caps, haste values, set bonuses, augment
-- ranks and weapon skill modifiers are from BG Wiki (Attack_Speed, Dual_Wield, Hit_Rate, Fast_Cast, the armor
-- set pages and each weapon skill's own page), read December 2026. The weights for hitting and
-- weapon skills follow tools/weights.py, which works them out from the damage formulas. The other weights are judgement calls.

local D = {}

------------------------------------------------------------------------------------------------------------
-- Reading item text: the game's wording -> short stat name
------------------------------------------------------------------------------------------------------------
D.alias = {
    ['def'] = 'def', ['hp'] = 'hp', ['mp'] = 'mp',
    ['str'] = 'str', ['dex'] = 'dex', ['vit'] = 'vit', ['agi'] = 'agi', ['int'] = 'int', ['mnd'] = 'mnd', ['chr'] = 'chr',
    ['accuracy'] = 'acc', ['acc.'] = 'acc', ['attack'] = 'att', ['atk.'] = 'att',
    ['ranged accuracy'] = 'racc', ['rng. acc.'] = 'racc', ['rng.acc.'] = 'racc', ['ranged acc.'] = 'racc',
    ['ranged attack'] = 'ratt', ['rng. atk.'] = 'ratt', ['rng.atk.'] = 'ratt',
    ['magic accuracy'] = 'macc', ['mag. acc.'] = 'macc', ['mag. acc'] = 'macc', ['magic acc.'] = 'macc',
    ['magic atk. bonus'] = 'mab', ['mag.atk.bns.'] = 'mab', ['mag. atk. bonus'] = 'mab',
    ['magic damage'] = 'mdmg', ['mag. dmg.'] = 'mdmg',
    ['evasion'] = 'eva', ['eva.'] = 'eva', ['magic evasion'] = 'meva', ['mag. eva.'] = 'meva', ['magic eva.'] = 'meva',
    ['magic def. bonus'] = 'mdb', ['mag. def. bonus'] = 'mdb', ['mag. def. bon.'] = 'mdb', ['m. def. b.'] = 'mdb',
    ['haste'] = 'haste', ['double attack'] = 'da', ['dbl.atk.'] = 'da', ['triple attack'] = 'ta', ['triple atk.'] = 'ta',
    ['double shot'] = 'dshot', ['triple shot'] = 'tshot', ['quad attack'] = 'qa', ['quadruple attack'] = 'qa', ['store tp'] = 'stp', ['tp bonus'] = 'tpb',
    ['critical hit rate'] = 'crit', ['crit.hit rate'] = 'crit', ['crit. hit rate'] = 'crit',
    ['critical hit damage'] = 'critdmg', ['crit. hit damage'] = 'critdmg',
    ['weapon skill damage'] = 'wsd', ['physical damage limit'] = 'pdl',
    ['damage taken'] = '-dt', ['physical damage taken'] = '-pdt', ['phys. dmg. taken'] = '-pdt', ['magic damage taken'] = '-mdt',
    ['fast cast'] = 'fc', ['cure spellcasting time'] = '-curecast', ['snapshot'] = 'snap', ['rapid shot'] = 'rapid',
    ['cure potency'] = 'cure', ['potency of cure'] = 'cure', ['cure potency ii'] = 'cure2',
    ['potency of cure effect received'] = 'curerecv', ['enmity'] = 'enmity',
    ['refresh'] = 'refresh', ['regen'] = 'regen', ['regen potency'] = 'regenpot', ['regain'] = 'regain',
    ['magic burst damage'] = 'mbd', ['mag. burst dmg.'] = 'mbd', ['magic burst dmg.'] = 'mbd', ['magic burst damage ii'] = 'mbd2',
    ['skillchain bonus'] = 'scb', ['subtle blow'] = 'sb', ['subtle blow ii'] = 'sb2',
    ['spell interruption rate down'] = 'sird', ['spell interruption rate'] = '-sird',
    ['blood pact ability delay'] = '-bpd', ['blood pact ability delay ii'] = '-bpd2', ['blood pact ab. del. ii'] = '-bpd2',
    ['dual wield'] = 'dw', ['martial arts'] = 'ma', ['counter'] = 'counter', ['conserve mp'] = 'cmp',
    ['treasure hunter'] = 'th', ['movement speed'] = 'move', ['waltz potency'] = 'waltz', ['zanshin'] = 'zanshin',
    ['enhancing magic skill'] = 'enhskill', ['enhancing magic duration'] = 'enhdur', ['enhancing magic effect duration'] = 'enhdur', ['enh. mag. eff. dur.'] = 'enhdur',
    ['enfeebling magic skill'] = 'enfskill', ['enfeebling magic duration'] = 'enfdur', ['enfeebling magic effect'] = 'enfeff',
    ['healing magic skill'] = 'healskill', ['elemental magic skill'] = 'elemskill', ['dark magic skill'] = 'darkskill',
    ['divine magic skill'] = 'divskill', ['blue magic skill'] = 'blueskill', ['summoning magic skill'] = 'sumskill',
    ['singing skill'] = 'singskill', ['string instrument skill'] = 'strskill', ['wind instrument skill'] = 'windskill',
    ['song effect duration'] = 'songdur', ['all songs'] = 'songs', ['ninjutsu skill'] = 'ninskill',
    ['geomancy'] = 'geo', ['geomancy skill'] = 'geoskill', ['handbell skill'] = 'bellskill',
    ['drain and aspir potency'] = 'drain', ['cursna'] = 'cursna', ['potency of cursna effects received'] = 'cursnarecv',
    -- read and deliberately ignored, so they are not mistaken for the shorter names above
    ['magic accuracy skill'] = false, ['weapon skill acc.'] = false, ['weapon skill accuracy'] = false, ['weapon skill dex'] = false,
    ['en spell damage'] = false, ['enemy critical hit rate'] = false, ['magic critical hit rate'] = false,
    ['absorb effect duration'] = false, ['breath damage taken'] = false, ['light elemental damage'] = false,
    ['double attack damage'] = false, ['triple attack damage'] = false, ['potency of regen effects received'] = false,
    ['duration of refresh effects received'] = false,
    ['r. accuracy'] = 'racc', ['m. accuracy'] = 'macc', ['m. acc.'] = 'macc',
    -- only for one ability, one element, or on some days
    ['step accuracy'] = false, ['kick attacks attack'] = false, ['kicks attack'] = false, ['magic critical hit damage'] = false, ['counter attack'] = false, ['perfect counter attack'] = false,
    ['counter critical hit rate'] = false, ['violent flourish accuracy'] = false, ['sneak attack'] = false, ['trick attack'] = false, ['magic attack'] = 'mab', ['efflux tp bonus'] = false,
    ['all jumps tp bonus'] = false, ['sic tp bonus'] = false, ['ready tp bonus'] = false, ['spirit jump attack'] = false, ['soul jump attack'] = false, ['barrage accuracy'] = false,
    ['magic burst accuracy'] = false, ['augments concentric pulse drain and aspir potency'] = false, ['of physical damage taken to mp damage taken'] = false, ['absorbs magic damage taken'] = false,
    ['elemental weapon skill damage'] = false, ['earth elemental magic atk. bonus'] = false, ['light elemental magic atk. bonus'] = false, ['dark elemental magic atk. bonus'] = false,
    ['earth elemental magic accuracy'] = false, ['water elemental magic accuracy'] = false,
    ['water elemental magic atk. bonus'] = false, ['refresh potency'] = false, ['phalanx received'] = false,
}

-- Items whose text says "Enhances ..." without a number.
D.hidden = {
    ['loquac. earring'] = {fc = 2},
    ['suppanomimi'] = {dw = 5},
    ['brutal earring'] = {da = 5},
    ['excelsis ring'] = {drain = 5},
    ["eshmun's ring"] = {cursnarecv = 20},
    ['geomancy pants'] = {fc = 10},
    ['runeist bandeau'] = {fc = 10},
    ['piety bliaut +4'] = {acc = -45, macc = 45}, -- its text says Accuracy twice, and the second one is Magic Accuracy (the Japanese text has it right)
    ['fotia gorget'] = {wsd = 10, acc = 10}, ['fotia belt'] = {wsd = 10, acc = 10}, -- its latent effect works with every weapon skill
}

-- The same for more gear, from LandSandBoat (tools/hidden.py). The list above goes first.
for name, stats in pairs(include('BestInSlot-Hidden')) do D.hidden[name] = D.hidden[name] or stats end

-- Numbers nobody picks gear for. For the rest that has no name in D.alias, //ap fit tells you to look at the piece yourself.
D.dull = {'resist', 'killer', 'skill', 'dmg', 'delay', 'parrying', 'guarding', 'evasion'}
-- A piece must make a set score this many percent higher before //ap fit names it. The weights are not more exact than that.
D.fit_least = 2
-- With more pieces than this to choose from for one slot, only the best of each kind are tried
D.most_choices = 24

------------------------------------------------------------------------------------------------------------
-- Set bonuses. Keyed by the first word of the item's full name.
-- step: the bonus per step. 2 pieces = 1 step, up to 4 steps (5 pieces). Rings count for Ambuscade sets.
------------------------------------------------------------------------------------------------------------
D.set_bonus = {
    flamma = {str = 8, dex = 8, vit = 8},
    ayanmo = {str = 8, vit = 8, mnd = 8},
    mummu = {dex = 8, agi = 8, chr = 8},
    mallquis = {vit = 8, int = 8, mnd = 8},
    ["tali'ah"] = {dex = 8, vit = 8, chr = 8},
    meghanada = {regen = 3},
    hizamaru = {counter = 4},
    jhakri = {fc = 3},
    inyanga = {refresh = 1},
    ["sulevia's"] = {sb = 5},
    -- For these: the bonus with 2, 3, 4 and 5 pieces (BG Wiki)
    adhemar = {crit = {4, 6, 8, 10}}, kaykaus = {cure2 = {4, 6, 8, 10}}, amalric = {mab = {20, 30, 40, 50}}, argosy = {da = {4, 6, 8, 10}},
    souveran = {dt = {4, 6, 8, 10}}, lustratio = {wsd = {4, 6, 8, 10}},
    lethargy = {enfdur = {10, 20, 35, 50}}, -- with Composure
    -- Adoulin, 2026. BG Wiki marks Slate's as not checked yet, and for Olorun it only has 4 to 10, so its middle steps are a guess.
    -- It has no numbers for Ruwa, Nero, Caligo, Nzame and Rayless, so those count for nothing here.
    egbesu = {refresh = {2, 3, 4, 5}}, slate = {refresh = {2, 3, 4, 5}}, olorun = {regen = {4, 6, 8, 10}},
}
-- Of these only the +1 pieces have it
D.plus_one = {adhemar = true, kaykaus = true, amalric = true, argosy = true, souveran = true, lustratio = true}
-- Artifact +2/+3/+4, with the Regal Ring/Earring counting as a piece. Never more than 5 pieces' worth.
D.artifact_bonus = {acc = 15, racc = 15, macc = 15}
-- Warrior empyrean: a chance that a double attack does double damage, 2% to 5%. Worth about a third of that much Double Attack.
D.boii_da = true

------------------------------------------------------------------------------------------------------------
-- Augment ranks ("Path: A" items say nothing in their text). max = top rank.
-- exact: the wiki gives every rank. stats: only the top rank is known, so lower ranks are scaled in proportion.
------------------------------------------------------------------------------------------------------------
local function over(rank, start) return math.max(0, rank - start) end
D.ranks = {
    ['nyame helm'] = {max = 30, path = 'B', stats = {att = 35, ratt = 35, wsd = 11, da = 5, acc = 10, racc = 10}},
    ['nyame mail'] = {max = 30, path = 'B', stats = {att = 35, ratt = 35, wsd = 13, da = 7, str = 10, vit = 10}},
    ['nyame gauntlets'] = {max = 30, path = 'B', stats = {att = 35, ratt = 35, wsd = 11, da = 5, vit = 15}},
    ['nyame flanchard'] = {max = 30, path = 'B', stats = {att = 35, ratt = 35, wsd = 12, da = 6, str = 15}},
    ['nyame sollerets'] = {max = 30, path = 'B', stats = {att = 35, ratt = 35, wsd = 11, da = 5, acc = 13, racc = 13}},
    ["sakpata's helm"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, cure = 5}},
    ["sakpata's plate"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, crit = 5}},
    ["sakpata's gauntlets"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, stp = 8, vit = 5}},
    ["sakpata's cuisses"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, str = 5}},
    ["sakpata's leggings"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, sb = 15}},
    ["gleti's mask"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, counter = 10, regen = 3}},
    ["gleti's cuirass"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, da = 10}},
    ["gleti's gauntlets"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, stp = 8, dex = 5}},
    ["gleti's breeches"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, sb = 15, ta = 5}},
    ["gleti's boots"] = {max = 30, stats = {att = 30, acc = 15, macc = 15, eva = 15, str = 5}},
    ["bunzi's hat"] = {max = 30, stats = {att = 30, mdmg = 30, acc = 15, macc = 15, stp = 8, qa = 3}},
    ["bunzi's robe"] = {max = 30, stats = {att = 30, mdmg = 30, acc = 15, macc = 15, pdl = 8, dex = 5}},
    ["bunzi's gloves"] = {max = 30, stats = {att = 30, mdmg = 30, acc = 15, macc = 15, mbd2 = 6, mnd = 5}},
    ["bunzi's pants"] = {max = 30, stats = {att = 30, mdmg = 30, acc = 15, macc = 15, pet_dt = 5}},
    ["bunzi's sabots"] = {max = 30, stats = {att = 30, mdmg = 30, acc = 15, macc = 15, regenpot = 10}},
    ['war. beads +2'] = {max = 25, stats = {hp = 100, str = 15, dex = 15, da = 7}},
    ['domin. earring +1'] = {max = 15, stats = {acc = 10, dex = 6}},
    ['coiste bodhar'] = {max = 30, exact = function(r) return {att = math.min(r, 15), str = over(r, 15), dex = over(r, 20)} end},
    ['sailfi belt +1'] = {max = 15, exact = function(r) return {str = r, da = math.floor(over(r, 4) / 2)} end},
    ['vim torque +1'] = {max = 15, exact = function(r) return {acc = r, stp = over(r, 5)} end},
    ['loricate torque +1'] = {max = 15, exact = function(r) return {def = 3 * r, sird = math.floor(over(r, 4) / 2)} end},
    ['odnowa earring +1'] = {max = 15, exact = function(r) return {def = 2 * r, dt = r >= 13 and 3 or r >= 10 and 2 or r >= 6 and 1 or 0} end},
    ["warder's charm +1"] = {max = 15, exact = function(r) return {scb = r, mbd = over(r, 5)} end},
    ['murky ring'] = {max = 30, exact = function(r) return {acc = math.min(r, 15), racc = math.min(r, 15), macc = math.min(r, 15),
        eva = math.min(over(r, 15), 10), meva = math.min(over(r, 15), 10), crit = over(r, 25)} end},
}

-- More of them, and where gear comes from: BestInSlot-Gear.lua, made by tools/gear_db.py. The list above goes first.
D.gear = include('BestInSlot-Gear')
for name, info in pairs(D.gear.ranks) do D.ranks[name] = D.ranks[name] or info end

-- Rewards you can only have one of (BG Wiki, The Voracious Beast and Haverton Ring +1). You can change your mind later
D.one_of = {}
for reward, names in pairs({
    ['The Voracious Resurgence'] = {"Medada's Ring", "Gurebu's Ring", "Cornelia's Ring", "Ragelise's Ring", "Lehko's Ring", "Fickblix's Ring", "Ephramad's Ring"},
    ['Seekers of Adoulin'] = {'Woltaris Ring', 'Weather. Ring', 'Janniston Ring', 'Renaye Ring', 'Gorney Ring', 'Haverton Ring', 'Karieyh Ring', 'Vocane Ring', 'Thurandaut Ring', 'Shneddick Ring', 'Orvail Ring',
        'Woltaris Ring +1', 'Weather. Ring +1', 'Jann. Ring +1', 'Renaye Ring +1', 'Gorney Ring +1', 'Haverton Ring +1', 'Karieyh Ring +1', 'Vocane Ring +1', 'Thur. Ring +1', 'Shneddick Ring +1', 'Orvail Ring +1'},
}) do for _, name in ipairs(names) do D.one_of[name] = reward end end

-- Ambuscade capes: the one of each job, and what is worth putting on it (BG Wiki, JSE Capes). For the pieces to aim for.
D.cape_first = 26246 -- Warrior's. The other jobs follow in order
D.cape = {
    -- thread and dye together, and the dust that goes with it
    base = {{'STR', 'melee'}, {'DEX', 'melee'}, {'VIT', 'melee'}, {'AGI', 'melee'}, {'AGI', 'ranged'}, {'INT', 'magic'}, {'MND', 'melee'}, {'MND', 'magic'}, {'CHR', 'melee'}, {'CHR', 'magic'}},
    dust = {melee = 'Accuracy+20 Attack+20', ranged = 'Rng.Acc.+20 Rng.Atk.+20', magic = 'Mag. Acc+20 Mag. Dmg.+20'},
    sap = {'Weapon skill damage +10%', 'Crit.hit rate+10', '"Store TP"+10', '"Dbl.Atk."+10', 'Haste+10', '"Dual Wield"+10', 'Enmity+10', '"Snapshot"+10', '"Mag.Atk.Bns."+10', '"Fast Cast"+10', '"Cure" potency +10%', '"Waltz" potency +10%'},
    resin = {'Phys. dmg. taken-10%', 'Damage taken-5%'},
}

------------------------------------------------------------------------------------------------------------
-- What each kind of set wants. w = value of one point, cap = points past this are worth nothing,
-- need = a filler piece must have this stat, or the slot is left to the set underneath.
------------------------------------------------------------------------------------------------------------
local function mix(base, extra)
    local out = {base = base.base or base, w = {}, cap = {}, ref = extra.ref or base.ref, hit = extra.hit or base.hit, safe = extra.safe == nil and base.safe or extra.safe or nil, caster = extra.caster or base.caster, need = extra.need or base.need, importance = extra.importance or base.importance, label = extra.label or base.label}
    for _, src in ipairs({base, extra}) do
        for k, v in pairs(src.w or {}) do out.w[k] = v end
        for k, v in pairs(src.cap or {}) do out.cap[k] = v end
    end
    return out
end
D.mix = mix

-- What everybody wants capped, in this order. The best sets of //ap best reach them before they look at anything else:
--   damage taken    50% physical and 50% magic from gear (sets with safe = true: all but weapon skills, Fast Cast and Snapshot)
--   haste           25% from gear (sets you hit in)
--   accuracy        95% hit rate. hit is how much Accuracy + 3/4 DEX that takes from gear. More is worth nothing.
-- hit rate = 75 + (your accuracy - their evasion) / 2, so for 95% you need their evasion + 40. Without gear, with 2100 job points and food,
-- you have about 800. An Apex Toad (level 132) has 1133 evasion: 373, and some to spare is 400. Hard targets have about 1350: 590.
-- Attack can't be capped with gear: 3.25 times 1239 defense is 4000, and that takes Berserk, songs, rolls and Dia. So it counts for what it adds.
D.goal = {dt = 50, haste = 25}

-- The most a stat does, in percent (BG Wiki). Past it the rest is wasted, so the gear box shows it orange and //ap best counts it for nothing.
-- Fast Cast, Snapshot and Subtle Blow count what your job has without gear (D.trait) too. Cure Potency II and Magic Burst II go on top
-- of Cure Potency and Magic Burst. Subtle Blow and Subtle Blow II together stop at 75%. Treasure Hunter is in levels, by your main job.
-- Spell interruption counts your merits in it, 2% for each.
D.caps = {fc = 80, snap = 70, sb = 50, sb2 = 50, sb_both = 75, cure = 50, cure2 = 30, mbd = 40, critdmg = 100, sird = 102}
-- Blood Pact delay, in seconds off the 60: 15 from gear, 15 more from gear "II", and 30 for all of it together, with job points
D.caps.bpd, D.caps.bpd2, D.caps.bpd_both = 15, 15, 30
D.th_cap = {THF = 8, other = 4}
-- Thief's own Treasure Hunter, which counts towards those: one level each at 15, 45 and 90. As a sub job only the first two.
D.th_trait = {levels = {15, 45, 90}, sub_most = 2}

local S = {}
-- From tools/weights.py: 1% Triple Attack is worth 2 to 2.5 Store TP, as the Community Thief Guide says too, and 1% haste about 6 Store TP.
-- Gear haste caps at 25%; the wiki says wear 26. You hit in this gear, but the weapon skill has its own, so attack does little here.
S.tp = {label = 'TP', importance = 3, hit = 400, safe = true,
    w = {haste = 6, stp = 1, ta = 2.4, da = 1.2, qa = 3.5, acc = 1.3, att = .04, dex = .05, str = .1, crit = .35, critdmg = .15, pdl = .3, zanshin = .2, dt = .3, pdt = .1, mdt = .1, regain = 2, sb = .03},
    cap = {haste = 26, dt = 50}}
S.tp_acc = mix(S.tp, {label = 'TP accuracy', importance = 2, hit = 600, w = {att = .02}})
S.tp_atk = mix(S.tp, {label = 'TP attack', importance = 2, hit = 250, w = {att = .06, str = .12}})
-- Attack is capped and you hit: more of it does nothing, a higher damage limit does. A critical hit goes 1 over the cap, which is worth less than it sounds.
S.tp_capped = mix(S.tp, {label = 'TP attack capped', importance = 1, w = {att = 0, str = .08, pdl = .65, crit = .3}})
S.tp_dt = mix(S.tp, {label = 'TP defensive', importance = 2, w = {dt = 3, pdt = 1.6, mdt = 1, meva = .06, hp = .02}, cap = {dt = 50, pdt = 30, mdt = 25}})
S.tp_meva = mix(S.tp_dt, {label = 'TP magic evasion', importance = 1, w = {meva = .3, mdb = .8, dt = 2.4}})
S.tp_crit = mix(S.tp, {label = 'TP critical', importance = 1, w = {crit = 2.4, critdmg = 2, dex = .1}, cap = {critdmg = D.caps.critdmg}})
S.tp_sb = mix(S.tp, {label = 'TP Subtle Blow', importance = 1, w = {sb = 1.6, sb2 = 2.2}, cap = {sb = D.caps.sb, sb2 = D.caps.sb_both - D.caps.sb}})

-- 250 TP Bonus at 1250 TP: Savage Blade does 28% more, Cross Reaper 20%, Torcleaver 12%, and 1% weapon skill damage is about .8%.
-- With more TP it adds less, so this counts it for about half of the middle one.
S.ws = {label = 'Weapon skill', importance = 3, w = {wsd = 3, att = .17, acc = .2, da = .5, ta = 1, qa = 1.5, pdl = 1.2, tpb = .12, str = .25, dt = .1}, cap = {dt = 50}}
S.ws_acc = {label = 'WS accuracy', importance = 1, w = {acc = 1, dex = .75, wsd = 1.5, tpb = .05, att = .05, str = .1}, cap = {}}
S.ws_crit = mix(S.ws, {label = 'Critical weapon skill', importance = 2, w = {crit = 2.2, critdmg = 2, wsd = 1, da = 1, ta = 2.1, qa = 3, acc = .5, dex = .3, str = .3, att = .15, tpb = .06}, cap = {critdmg = D.caps.critdmg}})
S.ws_pdl = mix(S.ws, {label = 'WS attack capped', importance = 1, w = {pdl = 4, att = 0}})
S.ws_magic = {label = 'Magic weapon skill', importance = 2, w = {mab = 1.5, mdmg = .2, macc = .3, wsd = 3, int = .2, str = .1, dex = .1, tpb = .25}, cap = {}}
S.ws_ranged = {label = 'Ranged weapon skill', importance = 3, w = {wsd = 3, ratt = .2, racc = .25, agi = .4, pdl = 1.2, tpb = .12, ta = .3}, cap = {}}
S.ws_meva = mix(S.ws, {label = 'WS magic evasion', importance = 1, w = {meva = .15, dt = 1, wsd = 2}})

S.fc = {label = 'Fast Cast', importance = 2, caster = true, ref = 400, need = 'fc', w = {fc = 5, curecast = 1.5, hp = .01, dt = .4, haste = .1}, cap = {fc = D.caps.fc}}
S.snap = {label = 'Snapshot', importance = 2, ref = 350, need = 'snap', w = {snap = 5, rapid = 2, dt = .2}, cap = {snap = D.caps.snap}}
S.ra = {label = 'Ranged attack', importance = 2, w = {ratt = .12, racc = 1, stp = 1, agi = .3, pdl = .3, crit = .7, dshot = 1.7, tshot = 3}, cap = {}}
S.ra_acc = mix(S.ra, {label = 'Ranged accuracy', importance = 1, w = {racc = 2, agi = 1.5, ratt = .05, stp = .5}})
S.cure = {label = 'Cure', importance = 2, caster = true, ref = 250, w = {cure = 4, cure2 = 5, healskill = .2, mnd = .25, vit = .07, enmity = -.2, cmp = .2, fc = .2, haste = .2, dt = .3}, cap = {cure = D.caps.cure, cure2 = D.caps.cure2}}
S.enh = {label = 'Enhancing', importance = 1, caster = true, ref = 250, w = {enhdur = 4, enhskill = .8, fc = .3, cmp = .3, dt = .3, haste = .1}, cap = {}}
S.enf = {label = 'Enfeebling', importance = 1, w = {macc = 1, enfskill = 1, enfdur = 1.5, enfeff = 3, mnd = .5, int = .3}, cap = {}}
S.enf_macc = mix(S.enf, {label = 'Enfeebling accuracy', w = {enfeff = .5, enfdur = .8, mnd = .4, int = .4}})
S.enf_pot = mix(S.enf, {label = 'Enfeebling potency', w = {enfeff = 5, mnd = .9, macc = .6, enfdur = 1}})
S.enf_dur = mix(S.enf, {label = 'Enfeebling duration', w = {enfdur = 3, enfeff = 2, macc = .8}})
S.enh_skill = mix(S.enh, {label = 'Enhancing skill', w = {enhskill = 3, enhdur = 2}})
S.regen = mix(S.enh, {label = 'Regen', w = {regenpot = 3, enhskill = .1}})
S.dark = {label = 'Dark magic', importance = 1, w = {macc = .8, darkskill = 1, drain = 2, int = .4}, cap = {}}
S.drain = mix(S.dark, {label = 'Drain and Aspir', w = {drain = 4, darkskill = 1.2, macc = .5}})
S.dark_self = mix(S.dark, {label = 'Dark magic on yourself', w = {darkskill = 2, macc = 0, int = 0, drain = 0, hp = .05}})
S.stun = mix(S.dark, {label = 'Stun', w = {macc = 1, darkskill = 1, drain = 0, fc = 1, haste = .5}})
-- One Magic Attack Bonus is about .3% when you have 250, one Magic Damage about .09% of a tier V spell, one INT about .2%
S.nuke = {label = 'Nuke', importance = 2, w = {mab = 1, mdmg = .17, int = .65, macc = 1, elemskill = .9}, cap = {}}
S.quickdraw = {label = 'Quick Draw', importance = 1, w = {mab = 1, mdmg = .5, macc = .4, agi = .3}, cap = {}}
S.burst = mix(S.nuke, {label = 'Magic burst', w = {mbd = 2.4, mbd2 = 2.4}, cap = {mbd = D.caps.mbd}})
S.macc = {label = 'Magic accuracy', importance = 1, w = {macc = 1, chr = .2, dt = .3, hp = .01}, cap = {}}
S.song = {label = 'Songs', importance = 2, w = {songs = 30, songdur = 3, singskill = .4, strskill = .3, windskill = .3, chr = .5, macc = .4, dt = .2}, cap = {}}
S.blue = {label = 'Blue magic skill', importance = 1, w = {blueskill = 1, macc = .1, dt = .2}, cap = {}}
S.summon = {label = 'Summoning skill', importance = 1, w = {sumskill = 1, dt = .2}, cap = {}}
S.geo = {label = 'Geomancy', importance = 2, w = {geo = 8, geoskill = 1, bellskill = 1, dt = .3, cmp = .3}, cap = {}}
S.sird = {label = 'Interruption', importance = .5, caster = true, ref = 400, need = 'sird', w = {sird = 4, dt = .6, hp = .01}, cap = {sird = D.caps.sird, dt = 50}}
S.idle = {label = 'Idle', importance = 2, w = {dt = 2, pdt = 1, mdt = .8, refresh = 8, regen = 1.5, regain = 3, meva = .07, eva = .02, mdb = .4, hp = .015, def = .02}, cap = {dt = 50}}
S.idle_meva = mix(S.idle, {label = 'Idle magic evasion', importance = 1, w = {meva = .2, mdb = .8}})
S.enmity = {label = 'Enmity', importance = .5, ref = 200, w = {enmity = 2, dt = .5, hp = .02}, cap = {enmity = 200}}
S.waltz = {label = 'Waltz', importance = .5, ref = 250, w = {waltz = 4, chr = .4, vit = .2, dt = .6, hp = .01}, cap = {waltz = 50, dt = 50}}
S.pet = {label = 'Pet', importance = 2, w = {pet_acc = .4, pet_racc = .2, pet_att = .4, pet_macc = .3, pet_mab = .8, pet_da = 1.2, pet_stp = .8, pet_haste = 1.5, pet_dt = 1, pet_regen = .6, sumskill = .2, dt = .3}, cap = {pet_dt = 38}}
-- Worn as a Blood Pact is used (sets.Precast.BP), for its delay. The pact's damage gear goes on after, in sets.Midcast.BP.
S.bp_delay = {label = 'Blood Pact delay', importance = 2, ref = 150, w = {bpd = 5, bpd2 = 5, sumskill = .05, dt = .1, hp = .005},
    cap = {bpd = D.caps.bpd, bpd2 = D.caps.bpd2}}
S.th = {label = 'Treasure Hunter', importance = .3, ref = 100, need = 'th', w = {th = 10}, cap = {th = D.th_cap.other}} -- //ap best makes it 8 on Thief
S.move = {label = 'Movement', importance = .3, ref = 100, need = 'move', w = {move = 1}, cap = {move = 25}}
S.cursna = {label = 'Cursna', importance = .3, ref = 100, need = 'cursna', w = {cursna = 1, healskill = .3}, cap = {}}
S.cursnarecv = {label = 'Cursna received', importance = .3, ref = 100, need = 'cursnarecv', w = {cursnarecv = 1}, cap = {}}
for _, name in ipairs({'ra', 'ra_acc', 'cure', 'enh', 'enh_skill', 'regen', 'enf', 'enf_macc', 'enf_pot', 'enf_dur', 'dark', 'dark_self', 'drain', 'stun', 'nuke', 'burst',
    'quickdraw', 'macc', 'song', 'blue', 'summon', 'geo', 'sird', 'idle', 'idle_meva', 'enmity', 'waltz', 'pet'}) do
    local sc = S[name]
    sc.safe = true
    for _, stat in ipairs({'dt', 'pdt', 'mdt'}) do sc.w[stat] = sc.w[stat] or .1 end
end
for _, sc in pairs(S) do if sc.w and sc.w.hp then sc.w.hppct = sc.w.hp * 20 end end -- 1% of about 2,000 HP
D.scenarios = S

-- For //ap best: what every fighter, caster and shooter needs, also when the job file has no set for it. {path, which}
D.always = {
    fight = {{'OffenseMode.TP', 'tp'}, {'OffenseMode.ACC', 'tp_acc'}, {'OffenseMode.ATK', 'tp_atk'}, {'OffenseMode.PDL', 'tp_capped'}, {'OffenseMode.DT', 'tp_dt'}, {'OffenseMode.CRIT', 'tp_crit'}},
    all = {{'Idle', 'idle'}, {'Idle.MEVA', 'idle_meva'}, {'Precast.FastCast', 'fc'}},
    cast = {{'Midcast.SIRD', 'sird'}, {'Midcast.Cure', 'cure'}, {'Midcast.Enhancing', 'enh'}, {'Midcast.Enfeebling', 'enf'}, {'Midcast.Nuke', 'nuke'}, {'Midcast.Burst', 'burst'}},
    shoot = {{'Precast.RA', 'snap'}, {'Midcast.RA', 'ra'}, {'Midcast.RA.ACC', 'ra_acc'}},
    pact = {{'Precast.BP', 'bp_delay'}},
}
-- What the job has without gear, so less gear reaches the cap (BG Wiki, Fast Cast).
-- With job points and merits. Subtle Blow, Snapshot and Fast Cast: BG Wiki.
D.trait = {RDM = {fc = 38}, RNG = {snap = 10}, COR = {snap = 10}, MNK = {sb = 35}, DNC = {sb = 32}, NIN = {sb = 27}}
-- The HP and MP your job gives each tick, 3 seconds, by level: {level, amount}. Auto Regen and Auto Refresh on BG Wiki.
-- A Blue Mage's depend on the spells it has set, so they are not here.
D.tick_traits = {
    regen = {WHM = {{25, 1}, {76, 2}}, RUN = {{35, 1}, {65, 2}, {95, 3}}},
    refresh = {PLD = {{35, 1}}, SMN = {{25, 1}, {90, 2}}},
}
-- What a spell on you or a drink gives each tick (BG Wiki, Refresh and Regain). The caster's gear can make a spell stronger, never weaker.
D.tick_spells = {[109] = 3, [473] = 6, [894] = 9, [662] = 3} -- Refresh, II, III and Battery Charge
D.tick_items = {
    [4422] = {refresh = 1}, [4423] = {refresh = 1}, [4425] = {refresh = 1}, [4442] = {refresh = 1}, -- Orange, Apple, Tomato and Pineapple Juice
    [4441] = {refresh = 2}, [4424] = {refresh = 2}, [4558] = {refresh = 2}, [5932] = {refresh = 3}, -- Grape and Melon Juice, Yagudo Drink, Kitron Juice
    [5393] = {regain = 30}, [5944] = {regain = 5}, -- Monarch's Drink, Frontier Soda
}
D.tick_buffs = {refresh = {43, 'Refresh'}, regain = {170, 'Regain'}} -- the buff those give, and its name for when nobody saw what gave it
D.tick_named = { -- buffs that give some each tick, but how much depends on who gave them
    {42, 'Regen'}, {539, 'Geo-Regen'}, {541, 'Geo-Refresh'}, {195, 'Paeon'}, {196, 'Ballad'}, {228, 'Embrava'},
    {324, "Evoker's Roll"}, {328, "Dancer's Roll"}, {334, "Tactician's Roll"},
}
-- Only the highest piece counts for these, they don't add up
D.highest = {geo = true, move = true}
-- How a stat is written next to a piece
D.short = {dt = 'DT-', pdt = 'PDT-', mdt = 'MDT-', curecast = 'Cure cast-', stp = 'STP+', da = 'DA+', ta = 'TA+', qa = 'QA+', acc = 'Acc+', racc = 'R.Acc+', macc = 'M.Acc+', att = 'Att+', ratt = 'R.Att+',
    haste = 'Haste+', wsd = 'WSD+', pdl = 'PDL+', crit = 'Crit+', critdmg = 'Crit dmg+', fc = 'FC+', cure = 'Cure+', cure2 = 'Cure II+', mbd = 'MB+', mbd2 = 'MB II+', mdmg = 'M.Dmg+', snap = 'Snapshot+',
    rapid = 'Rapid Shot+', sird = 'SIRD-', refresh = 'Refresh+', regen = 'Regen+', enmity = 'Enmity+', meva = 'M.Eva+', eva = 'Eva+', enhdur = 'Enh. duration+', enhskill = 'Enh. skill+', enfskill = 'Enf. skill+',
    enfdur = 'Enf. duration+', enfeff = 'Enf. effect+', darkskill = 'Dark skill+', drain = 'Drain+', regenpot = 'Regen potency+', cmp = 'Conserve MP+', sb = 'SB+', sb2 = 'SB II+', tpb = 'TP Bonus+', th = 'TH+',
    bpd = 'BP delay-', bpd2 = 'BP delay II-', move = 'Speed+', songs = 'All songs+', songdur = 'Song duration+', waltz = 'Waltz+', healskill = 'Healing skill+', elemskill = 'Elemental skill+', def = 'DEF+',
    hppct = 'HP%+', mppct = 'MP%+'}

------------------------------------------------------------------------------------------------------------
-- Weapon skills. [name] = {weapon skill id, kind, modifiers}. kind: hit (one or two big hits), multi (damage
-- carries to every hit), crit, w: weights of its own, magic, hybrid, ranged. notp = more TP does not raise its damage.
------------------------------------------------------------------------------------------------------------
D.ws = {
    ["Savage Blade"] = {3, 'hit', {str = .5, mnd = .5}, w = {tpb = .35}},
    ["Chant du Cygne"] = {3, 'crit', {dex = .8}},
    ["Requiescat"] = {3, 'multi', {mnd = .85}, notp = true},
    ["Expiacion"] = {3, 'hit', {str = .3, dex = .2, int = .3}},
    ["Seraph Blade"] = {3, 'magic', {str = .4, mnd = .4}},
    ["Sanguine Blade"] = {3, 'magic', {mnd = .5, str = .3}, notp = true},
    ["Upheaval"] = {6, 'hit', {vit = .85}},
    ["Ukko's Fury"] = {6, 'crit', {str = .8}, w = {wsd = 2, crit = 2, critdmg = 2, da = 1.7, ta = 3.3}},
    ["Decimation"] = {5, 'multi', {str = .5}, notp = true},
    ["Primal Rend"] = {5, 'magic', {chr = .6, dex = .3}},
    ["Cloudsplitter"] = {5, 'magic', {str = .4, mnd = .4}},
    ["Evisceration"] = {2, 'crit', {dex = .5}},
    ["Rudra's Storm"] = {2, 'hit', {dex = .8}},
    ["Mandalic Stab"] = {2, 'hit', {dex = .6}},
    ["Exenterator"] = {2, 'multi', {agi = .85}, notp = true},
    ["Aeolian Edge"] = {2, 'magic', {dex = .4, int = .4}},
    ["Mordant Rime"] = {2, 'hit', {chr = .7, dex = .3}, notp = true},
    ["Victory Smite"] = {1, 'crit', {str = .8}},
    ["Shijin Spiral"] = {1, 'multi', {dex = .85}, notp = true},
    ["Howling Fist"] = {1, 'multi', {vit = .5, str = .2}},
    ["Torcleaver"] = {4, 'hit', {vit = .8}},
    ["Resolution"] = {4, 'multi', {str = .85}, w = {tpb = .3}},
    ["Dimidiation"] = {4, 'hit', {dex = .8}},
    ["Cross Reaper"] = {7, 'hit', {str = .6, mnd = .6}},
    ["Entropy"] = {7, 'multi', {int = .85}},
    ["Impulse Drive"] = {8, 'hit', {str = 1}},
    ["Stardiver"] = {8, 'multi', {str = .85}, w = {tpb = .2}},
    ["Camlann's Torment"] = {8, 'hit', {str = .6, vit = .6}, notp = true},
    ["Drakesbane"] = {8, 'crit', {str = .5}},
    ["Blade: Shun"] = {9, 'multi', {dex = .85}},
    ["Blade: Ten"] = {9, 'hit', {str = .3, dex = .3}},
    ["Blade: Hi"] = {9, 'crit', {agi = .8}, w = {wsd = 3, crit = 2.5, critdmg = 2.4, da = 1, ta = 2}},
    ["Blade: Chi"] = {9, 'hybrid', {str = .3, int = .3}},
    ["Tachi: Fudo"] = {10, 'hit', {str = .8}},
    ["Tachi: Shoha"] = {10, 'hit', {str = .85}},
    ["Tachi: Jinpu"] = {10, 'hybrid', {str = .3}},
    ["Black Halo"] = {11, 'hit', {mnd = .7, str = .3}},
    ["Realmrazer"] = {11, 'multi', {mnd = .85}, notp = true},
    ["Mystic Boon"] = {11, 'hit', {mnd = .7, str = .3}},
    ["Judgment"] = {11, 'hit', {str = .5, mnd = .5}},
    ["Cataclysm"] = {12, 'magic', {str = .3, int = .3}},
    ["Last Stand"] = {26, 'ranged', {agi = .85}, w = {wsd = 1.5, racc = .5, ta = 0}},
    ["Leaden Salute"] = {26, 'magic', {agi = 1}},
    ["Wildfire"] = {26, 'magic', {agi = .6}, notp = true},
    ["Trueflight"] = {26, 'magic', {agi = 1}},
    ["Jishnu's Radiance"] = {25, 'ranged', {dex = .8}},
}

------------------------------------------------------------------------------------------------------------
-- Haste, in percent. "Total delay reduction" caps at 80%, so Dual Wield gear past what is needed is wasted.
------------------------------------------------------------------------------------------------------------
D.haste = {
    gear_cap = 25, magic_cap = 43.75, ja_cap = 25,
    -- by spell id, learned from the cast you received
    spells = {[57] = 15, [511] = 30, [710] = 30, [530] = 10, [661] = 15, [358] = 15},
    -- marches depend on the bard; these sit inside BG Wiki's ranges
    marches = {[417] = 14, [419] = 13, [420] = 20},
    unknown_march = 13, geo = 30, embrava = 25.9, mighty_guard = 15,
    samba = 5, samba_dnc = 10, hasso = 10, last_resort = 25,
}

return D
