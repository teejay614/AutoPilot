"""Medicines AutoPilot may use, what each one is usually for, and everything you can choose for it."""
# what you see: buff ids in the game
STATUS = {
    'Doom': [15], 'Curse': [9, 20], 'Silence': [6], 'Paralysis': [4, 566], 'Blindness': [5], 'Poison': [3, 540],
    'Disease': [8], 'Plague': [31], 'Bind': [11], 'Weight': [12, 567], 'Slow': [13, 565], 'Elegy': [194], 'Addle': [21],
    'Attack Down': [147, 557], 'Defense Down': [149, 558], 'Accuracy Down': [146, 561], 'Evasion Down': [148, 562],
    'Magic Def. Down': [167, 560], 'Magic Evasion Down': [404, 564], 'Magic Atk. Down': [175, 559], 'Magic Acc. Down': [174, 563],
    'Max HP Down': [144], 'Max MP Down': [145], 'Max TP Down': [189], 'STR Down': [136], 'DEX Down': [137], 'VIT Down': [138],
    'AGI Down': [139], 'INT Down': [140], 'MND Down': [141], 'CHR Down': [142], 'Dia': [134], 'Bio': [135], 'Weakness': [1],
}
REMEDY = {'cures': ['Silence', 'Paralysis', 'Blindness', 'Poison', 'Disease']}
WATER = {'cures': ['Doom', 'Curse']}
WING = {'tp': 500, 'fight': True}
MEDICINES = {
    'Echo Drops': {'cures': ['Silence']}, 'Eye Drops': {'cures': ['Blindness']}, 'Antidote': {'cures': ['Poison']},
    'Remedy': REMEDY, 'Rmdy. Ointment': REMEDY, 'Holy Water': WATER, 'Hallowed Water': WATER,
    'Panacea': {'cures': ['Slow', 'Elegy', 'Weight', 'Bind', 'Attack Down', 'Defense Down', 'Accuracy Down', 'Magic Def. Down', 'Magic Evasion Down', 'Max HP Down', 'Max TP Down']},
    'Catholicon': REMEDY, 'Catholicon +1': REMEDY,
    'Icarus Wing': WING, 'Daedalus Wing': WING, 'Dusty Wing': WING, 'Lucid Wings I': WING, 'Lucid Wings II': WING,
    'Vile Elixir': {'hpp': 30}, 'Vile Elixir +1': {'hpp': 30}, 'Hi-Elixir': {'hpp': 30}, 'Elixir': {'hpp': 30},
    'Lucid Elixir I': {'hpp': 30}, 'Lucid Elixir II': {'hpp': 30}, 'Dusty Elixir': {'hpp': 30},
    'Lucid Potion I': {'hpp': 50}, 'Lucid Potion II': {'hpp': 50}, 'Lucid Potion III': {'hpp': 50}, 'Dusty Potion': {'hpp': 50},
    'Lucid Ether I': {'mpp': 30}, 'Lucid Ether II': {'mpp': 30}, 'Lucid Ether III': {'mpp': 30}, 'Dusty Ether': {'mpp': 30},
}
for kind, use in (('Potion', {'hpp': 50}), ('Hi-Potion', {'hpp': 50}), ('X-Potion', {'hpp': 50}), ('Max-Potion', {'hpp': 50}),
                  ('Ether', {'mpp': 30}), ('Hi-Ether', {'mpp': 30}), ('Super Ether', {'mpp': 30}), ('Pro-Ether', {'mpp': 30})):
    for plus in ('', ' +1', ' +2', ' +3'):
        MEDICINES[kind + plus] = use
MEDICINES.update({'Hyper Potion': {'hpp': 50}, 'Hyper Ether': {'mpp': 30}})

# Temporary items, the ones you get for a fight.
HP, MP = {'hpp': 50}, {'mpp': 30}
MEDICINES.update({
    'Healing Powder': HP, 'Healing Mist': HP, 'Mana Powder': MP, 'Mana Mist': MP, 'Megalixir': {'hpp': 30},
    'Healing Salve I': {'pet': 50}, 'Healing Salve II': {'pet': 30}, "Vicar's Drink": REMEDY, "Cleric's Drink": REMEDY,
})
# These are used when you don't have what they give: the name on the page, and the buff ids in the game.
# Left out, because the game doesn't tell the addon when they are needed: Clear Salve (your pet's status effects) and Super Revitalizer.
GIVES = {
    "Barbarian's Drink": ('Attack Boost', [91, 549]), "Soldier's Drink": ('Attack Boost', [91, 549]), # they overwrite each other
    "Fighter's Drink": ('Accuracy Boost', [90, 553]), "Oracle's Drink": ('Magic Atk. Boost', [190, 551]),
    "Assassin's Drink": ('Magic Acc. Boost', [555]), "Braver's Drink": ('CHR Boost', [86, 125, 548]), # all stats, and nothing else you use gives CHR
    "Champion's Drink": ('Potency', [169]), "Monarch's Drink": ('Regain', [170]), "Gnostic's Drink": ('Pax', [171]),
    "Spy's Drink": ('Haste', [33, 580]), "Sprinter's Drink": ('Flee', [32]),
    "Savior's Tonic": ('Negate Doom', [296]), "Moneta's Tonic": ('Negate Amnesia', [295]), "Mirror's Tonic": ('Negate Petrify', [293]),
    'Steadfast Tonic': ('Negate Terror', [294]), 'Poison Buffer': ('Negate Poison', [297]), 'Curse Buffer': ('Negate Curse', [609]),
    'Charm Buffer': ('Negate Charm', [610]), 'Dusty Reraise': ('Reraise', [113]), 'Instant Reraise': ('Reraise', [113]),
}
ANY_TIME = ('Reraise', 'Flee') # the others only in a fight, unless you say otherwise
for name, (buff, _) in GIVES.items():
    MEDICINES[name] = {} if buff in ANY_TIME else {'fight': True}

# What the page offers for an item: the effects it can remove, or which of HP, MP and TP it restores.
AILMENTS = REMEDY['cures']
ERASABLE = ['Bind', 'Weight', 'Slow', 'Elegy', 'Addle'] + [n for n in STATUS if n.endswith('Down')] + ['Dia', 'Bio']
OPTIONS = {}
for name, use in MEDICINES.items():
    if name in GIVES:
        OPTIONS[name] = {'gives': GIVES[name][0]}
    elif name.endswith("'s Drink"):
        OPTIONS[name] = {'cures': AILMENTS + ['Curse', 'Plague'] + ERASABLE}
    elif 'cures' in use:
        OPTIONS[name] = {'cures': ERASABLE if name == 'Panacea' else AILMENTS + ['Curse', 'Plague'] if name.startswith('Catholicon') else use['cures']}
    elif 'Elixir' in name or name == 'Megalixir':
        OPTIONS[name] = {'below': ['hpp', 'mpp']}
    else:
        OPTIONS[name] = {'below': [k for k in ('hpp', 'mpp', 'tp', 'pet') if k in use]}
