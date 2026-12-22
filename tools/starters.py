"""Writes the starter profile of every job: profiles/JOB.lua for the game and docs/examples.js for the page.
The page also gets the profiles in examples/, which are people's own. See tools/examples.py.
Change them here, not in those files, then run:  python tools/starters.py   (after tools/make_site_data.py, if you run both)

Where the choices come from: the community job guides on BG Wiki, and FFXIAH's guides where those are empty or thin (NIN, GEO, SMN, BST,
BRD, DRG, RUN). Some FFXIAH ones are old. Where no guide ranks the weaponskills, the order is common practice.
Weaponskills you don't have are skipped, so the best ones can come first and simple ones after them."""
import json, pathlib, re

root = pathlib.Path(__file__).resolve().parent.parent
data = {m[1]: json.loads(m[2]) for m in re.finditer(r'^const (\w+) = (.*);$', (root / 'docs/data.js').read_text(encoding='utf8'), re.M)}
WS = {n: kind for kind, group in data['WEAPONSKILLS'].items() for n in group}

# ------------------------------------------------------------------ abilities
# Only settings that differ from what the game says. Numbers are buff ids, like 354 for Seigan.
RULES = {
    'Hasso': dict(blocked_by=[354]), 'Seigan': dict(blocked_by=[353]), 'Meditate': dict(max_tp=2000, when='always', fuel=True),
    'Sekkanoki': dict(buff=408, timing='before_ws', chain_only=True), 'Hagakure': dict(timing='before_ws'),
    'Berserk': dict(tp=1000), 'Aggressor': dict(tp=1000), 'Warcry': dict(tp=1000, blocked_by=[460]), 'Blood Rage': dict(tp=1000, blocked_by=[68]),
    "Warrior's Charge": dict(timing='before_ws'), 'Tomahawk': dict(tp=1000, buff=None), 'Mighty Strikes': dict(tp=1000), 'Brazen Rush': dict(tp=1000),
    'Last Resort': dict(tp=1000), 'Souleater': dict(tp=1000), 'Consume Mana': dict(timing='before_ws'),
    'Footwork': dict(blocked_by=[461]), 'Boost': dict(timing='before_ws'),
    # One of these per weaponskill, so both are not spent on the same one.
    'Sneak Attack': dict(timing='before_ws', blocked_by=[87]), 'Trick Attack': dict(timing='before_ws', blocked_by=[65]), "Assassin's Charge": dict(timing='before_ws'),
    'Haste Samba': dict(tp=350, blocked_by=[411]), 'Saber Dance': dict(blocked_by=[411]), 'Fan Dance': dict(blocked_by=[410]),
    'Innin': dict(blocked_by=[420]), 'Yonin': dict(blocked_by=[421]),
    **{n: dict(max_tp=1000) for n in ('Jump', 'High Jump', 'Spirit Jump', 'Soul Jump')},
    'Angon': dict(buff=None), 'Composure': dict(when='always'),
    'Dark Arts': dict(when='always', blocked_by=[358, 401, 402]),
    'Fire Maneuver': dict(buff=300, blocked_by=[299]), 'Wind Maneuver': dict(buff=302, blocked_by=[299]), 'Light Maneuver': dict(buff=306, blocked_by=[299]),
}


def ability(name, on):
    a = {'name': name, 'on': on, **data['ABILITIES'][name], **RULES.get(name, {})}
    return {k: v for k, v in a.items() if v is not None}


# From a support job. Only the ones of the support job you are on are loaded.
SUBS = {
    'WAR': ['Berserk', 'Aggressor', 'Warcry'], 'SAM': ['Hasso', 'Meditate', 'Sekkanoki'], 'DRG': ['Jump', 'High Jump'],
    'DNC': ['Haste Samba'], 'DRK': ['Last Resort'],
}
def subs(*jobs): return {k: SUBS[k] for k in jobs}
TANK = {'WAR': ['Provoke']}

# ------------------------------------------------------------------ weaponskills
AREA = ['Cyclone', 'Aeolian Edge', 'Circle Blade', 'Shockwave', 'Fell Cleave', 'Spinning Scythe', 'Sonic Thrust', 'Spinning Attack', 'Earth Crusher', 'Cataclysm']
AMMO = [n for n, kind in WS.items() if kind in ('Archery', 'Marksmanship')]  # each one uses up ammo, so only where a job asks for it
SWORD = ['Savage Blade', 'Chant du Cygne', 'Requiescat', 'Swift Blade', 'Vorpal Blade']
GREATSWORD = ['Resolution', 'Fimbulvetr', 'Ground Strike', 'Spinning Slash']
GREATAXE = ['Upheaval', "Ukko's Fury", 'Disaster', "King's Justice", 'Full Break', 'Steel Cyclone', 'Raging Rush']
AXE = ['Decimation', 'Ruinator', 'Mistral Axe', 'Calamity', 'Rampage']
POLEARM = ['Impulse Drive', 'Stardiver', 'Wheeling Thrust', 'Penta Thrust']
CLUB = ['Black Halo', 'Judgment', 'Realmrazer', 'Hexa Strike', 'True Strike']
STAFF = ['Shattersoul', 'Retribution', 'Full Swing']
KATANA = ['Blade: Ten', 'Blade: Shun', 'Blade: Hi', 'Blade: Metsu', 'Blade: Kamu', 'Zesho Meppo', 'Blade: Ku', 'Blade: Jin']
GREATKATANA = ['Tachi: Fudo', 'Tachi: Shoha', 'Tachi: Mumei', 'Tachi: Kasha', 'Tachi: Gekko', 'Tachi: Rana', 'Tachi: Yukikaze', 'Tachi: Jinpu']
SHOTS = ['Last Stand', "Jishnu's Radiance", 'Trueflight', 'Wildfire', 'Coronach', 'Namas Arrow', 'Detonator', 'Empyreal Arrow']


# ------------------------------------------------------------------ magic. All of it starts switched off.
def buffs(*names):  # 'x everyone' casts it on the party too, 'x fight' only in fights
    out = []
    for text in names:
        name, marks = re.match(r"(.*?)((?: everyone| fight| accession)*)$", text).groups()
        out.append({'name': name, 'on': True, **({'me': True} if data['BUFFS'][name]['to'] == 'one' else {}), **{k: True for k in marks.split()}})
    return out


NUKES = ['Thunder', 'Blizzard', 'Fire', 'Aero', 'Water', 'Stone']
WHITE = ['Accession', 'Addendum: White', 'Afflatus Solace', 'Divine Caress', 'Divine Seal', 'Light Arts', 'Sublimation']
def picked(names): return [{'name': n, 'on': True} for n in names]


def magic(cures=75, own=(), helpers=WHITE, weaken=(), burst=(), count=2, raises=None):
    return {
        'cures': {'on': False, 'hpp': cures, 'danger': 40},
        'removal': {'on': False},
        'raise': {'on': False, **({'list': raises} if raises else {})},
        'buffs': {'on': False, 'mpp': 30, 'list': buffs(*own)},
        'helpers': {'on': False, 'list': sorted(helpers)},
        'debuffs': {'on': False, 'mpp': 40, 'hpp': 25, 'list': picked(weaken)},
        'burst': {'on': False, 'count': count, 'mpp': 20, 'list': picked(burst)},
    }


def medicine(food, *more):
    rules = [{'item': 'Holy Water', 'on': True, 'cures': ['Doom']}, {'item': 'Remedy', 'on': True, 'cures': ['Paralysis']}, *more, {'item': food, 'on': True, 'food': True}]
    return {'on': False, 'rules': rules}
ECHO = {'item': 'Echo Drops', 'on': True, 'cures': ['Silence']}
FIGHTER, MAGE, GUARD = medicine('Grape Daifuku'), medicine('Tropical Crepe', ECHO), medicine('Miso Ramen', ECHO)

# ------------------------------------------------------------------ the jobs
# on / off: this job's abilities, in the order they are used. left_out: what AutoPilot can't do for the job yet.
JOBS = {
    'WAR': dict(name='Warrior',
        on=['Berserk', 'Aggressor', 'Warcry', 'Blood Rage', 'Retaliation', 'Restraint', "Warrior's Charge"],
        off=['Tomahawk', 'Mighty Strikes', 'Brazen Rush', 'Provoke', 'Defender'],
        subs=subs('SAM', 'DRG', 'DNC', 'DRK'),
        ws={'Great Axe': GREATAXE, 'Great Sword': GREATSWORD, 'Sword': ['Savage Blade', 'Vorpal Blade'], 'Axe': AXE, 'Polearm': POLEARM, 'Club': ['Judgment', 'Black Halo', 'True Strike'],
            'Dagger': ['Evisceration'], 'Scythe': ['Guillotine', 'Spiral Hell', 'Vorpal Scythe'], 'Staff': STAFF},
        by_mode={'Ukonvasara': ["Ukko's Fury", 'Upheaval', "King's Justice", 'Full Break']}),
    'MNK': dict(name='Monk',
        on=['Impetus', 'Footwork', 'Focus'],
        off=['Dodge', 'Mantra', 'Boost', 'Formless Strikes', 'Perfect Counter', 'Counterstance', 'Hundred Fists', 'Inner Strength'],
        subs=subs('WAR', 'DRG', 'DNC'),
        ws={'Hand-to-Hand': ['Victory Smite', 'Howling Fist', 'Raging Fists', 'Final Heaven', "Ascetic's Fury", 'Maru Kala', 'Shijin Spiral', 'Tornado Kick', 'Asuran Fists', 'Dragon Kick'],
            'Staff': ['Shell Crusher', *STAFF]}),
    'WHM': dict(name='White Mage',
        ws={'Club': ['Black Halo', 'Hexa Strike', 'Realmrazer', 'Judgment', 'True Strike'], 'Staff': STAFF}, by_mode={'Seraph Strike': ['Seraph Strike']},
        magic={
            'cures': {'on': False, 'hpp': 75, 'danger': 40, 'group': True, 'group_hpp': 80, 'group_count': 3},
            'who': {'me': True, 'players': True, 'trusts': True, 'alliance': True},
            'removal': {'on': False},
            'raise': {'on': False, 'mpp': 30, 'list': ['Arise', 'Raise III']},
            'buffs': {'on': False, 'mpp': 30, 'list': buffs('Reraise', 'Haste', 'Protect', 'Shell', 'Regen fight accession', 'Blink accession', 'Klimaform', 'Aquaveil accession',
                'Stoneskin accession', 'Auspice fight', 'Boost-STR fight', 'Ice Spikes', 'Barfira', 'Barsleepra', 'Aurorastorm accession')},
            'helpers': {'on': False, 'list': sorted([*WHITE, 'Devotion', 'Martyr'])},
            'debuffs': {'on': False, 'mpp': 40, 'hpp': 25, 'list': picked(['Dia', 'Slow', 'Paralyze', 'Addle'])},
            'burst': {'on': False, 'count': 3, 'mpp': 20, 'list': picked(['Holy', 'Banish'])},
        },
        medicine=medicine('Pear Crepe', ECHO),
        order=['cures', 'abilities', 'removal', 'burst', 'buffs', 'raise', 'medicine', 'trusts', 'weaponskills', 'debuffs']),
    'BLM': dict(name='Black Mage',
        on=['Dark Arts'],
        off=['Elemental Seal', 'Mana Wall', 'Manawell', 'Cascade', 'Enmity Douse', 'Manafont', 'Subtle Sorcery'],
        ws={'Staff': ['Vidohunir', *STAFF], 'Club': ['Judgment', 'True Strike'], 'Scythe': ['Spiral Hell', 'Vorpal Scythe'], 'Dagger': ['Evisceration']},
        magic=magic(helpers=['Sublimation'], own=['Haste', 'Klimaform', 'Stoneskin', 'Blink', 'Aquaveil'], burst=[*NUKES, 'Comet']), medicine=MAGE),
    'RDM': dict(name='Red Mage',
        on=['Composure'], off=['Saboteur', 'Convert', 'Spontaneity', 'Chainspell', 'Stymie'],
        subs=subs('WAR'),
        ws={'Sword': ['Savage Blade', 'Chant du Cygne', 'Death Blossom', 'Knights of Round', 'Imperator', 'Seraph Blade', 'Requiescat', 'Vorpal Blade'],
            'Dagger': ['Evisceration', 'Mercy Stroke', 'Exenterator'], 'Club': ['Black Halo', 'Judgment', 'True Strike'], 'Staff': STAFF},
        magic=magic(own=['Haste everyone', 'Refresh', 'Phalanx', 'Temper fight', 'Boost-STR fight', 'Enblizzard fight', 'Protect', 'Shell', 'Stoneskin', 'Aquaveil', 'Blink'],
            weaken=['Dia', 'Frazzle', 'Distract', 'Slow', 'Paralyze', 'Blind', 'Addle'], burst=NUKES), medicine=MAGE),
    'THF': dict(name='Thief',
        on=['Conspirator', 'Feint', 'Bully', 'Sneak Attack', 'Trick Attack'],
        off=["Assassin's Charge", 'Mug', 'Despoil', 'Steal', 'Accomplice', 'Collaborator', 'Perfect Dodge', 'Larceny'],
        subs=subs('WAR', 'DRG', 'DNC'),
        ws={'Dagger': ["Rudra's Storm", 'Ruthless Stroke', 'Mandalic Stab', 'Shark Bite', 'Evisceration', 'Mercy Stroke', 'Exenterator', 'Dancing Edge'],
            'Sword': ['Savage Blade'], 'Hand-to-Hand': ['Asuran Fists', 'Raging Fists']}),
    'PLD': dict(name='Paladin',
        on=['Majesty'],
        off=['Sentinel', 'Rampart', 'Palisade', 'Divine Emblem', 'Chivalry', 'Shield Bash', 'Fealty', 'Holy Circle', 'Sepulcher', 'Invincible', 'Intervene'],
        subs=TANK,
        ws={'Sword': ['Savage Blade', 'Knights of Round', 'Atonement', 'Chant du Cygne', 'Requiescat', 'Swift Blade', 'Vorpal Blade'], 'Great Sword': ['Torcleaver', *GREATSWORD],
            'Club': ['Black Halo', 'Judgment', 'Realmrazer'], 'Polearm': ['Impulse Drive', 'Stardiver'], 'Staff': STAFF},
        magic=magic(cures=60, own=['Crusade', 'Phalanx', 'Protect', 'Shell', 'Reraise']), medicine=GUARD),
    'DRK': dict(name='Dark Knight',
        on=['Last Resort', 'Scarlet Delirium'],
        off=['Diabolic Eye', 'Souleater', 'Consume Mana', 'Arcane Circle', 'Arcane Crest', 'Weapon Bash', 'Dark Seal', 'Nether Void', 'Blood Weapon', 'Soul Enslavement'],
        subs=subs('SAM', 'WAR', 'DRG', 'DNC'),
        ws={'Great Sword': ['Torcleaver', 'Fimbulvetr', 'Resolution', 'Scourge', 'Ground Strike', 'Spinning Slash'],
            'Scythe': ['Cross Reaper', 'Origin', 'Insurgency', 'Quietus', 'Catastrophe', 'Entropy', 'Guillotine', 'Spiral Hell'],
            'Axe': AXE, 'Great Axe': ['Upheaval', 'Full Break', 'Steel Cyclone', 'Raging Rush'], 'Sword': ['Savage Blade', 'Vorpal Blade'], 'Club': ['Judgment']},
        magic=magic(helpers=[], own=['Endark fight', 'Drain II', 'Absorb-STR', 'Absorb-ACC', 'Dread Spikes fight'])),
    'BST': dict(name='Beastmaster',
        on=['Killer Instinct'], off=['Spur', 'Run Wild', 'Reward', 'Snarl', 'Feral Howl', 'Familiar', 'Unleash'],
        subs=subs('DNC', 'WAR', 'SAM', 'DRG', 'DRK'),
        ws={'Axe': ['Decimation', 'Blitz', 'Primal Rend', 'Cloudsplitter', 'Calamity', 'Mistral Axe', 'Onslaught', 'Ruinator', 'Rampage'], 'Scythe': ['Entropy', 'Guillotine', 'Spiral Hell', 'Vorpal Scythe'],
            'Dagger': ['Evisceration'], 'Sword': ['Savage Blade'], 'Club': ['Judgment']},
        left_out='your pet'),
    'BRD': dict(name='Bard',
        off=['Nightingale', 'Troubadour', 'Marcato', 'Soul Voice', 'Clarion Call'],
        subs=subs('WAR', 'DRG', 'DNC'),
        ws={'Dagger': ["Rudra's Storm", 'Mordant Rime', 'Ruthless Stroke', 'Mercy Stroke', 'Evisceration', 'Exenterator', 'Shark Bite'], 'Sword': ['Savage Blade', 'Vorpal Blade'], 'Staff': STAFF},
        tp_by={"Rudra's Storm": 1250},  # grows fast with TP, and is weaker than the others at 1000
        roles={'songs': {'on': False, 'list': ['Honor March', 'Valor Minuet V', 'Valor Minuet IV', 'Victory March', 'Blade Madrigal'], 'count': 4, 'dummies': ['Fowl Aubade', 'Goblin Gavotte']}}),
    'RNG': dict(name='Ranger',
        on=['Velocity Shot', 'Double Shot'], off=['Hover Shot', 'Sharpshot', 'Barrage', 'Decoy Shot', 'Bounty Shot', 'Camouflage', 'Overkill', 'Eagle Eye Shot'],
        subs=subs('WAR', 'SAM', 'DNC'),
        ws={'Dagger': [*SHOTS, 'Evisceration'], 'Axe': [*SHOTS, 'Decimation'], 'Sword': ['Savage Blade']},
        left_out='shooting'),
    'SAM': dict(name='Samurai',
        on=['Hasso', 'Meditate', 'Sekkanoki', 'Hagakure'],
        off=['Seigan', 'Third Eye', 'Sengikori', 'Konzen-ittai', 'Hamanoha', 'Warding Circle', 'Shikikoyo', 'Blade Bash', 'Meikyo Shisui', 'Yaegasumi'],
        subs=subs('WAR', 'DRG', 'DNC', 'DRK'),
        ws={'Great Katana': GREATKATANA, 'Polearm': POLEARM, 'Sword': ['Savage Blade']}),
    'NIN': dict(name='Ninja',
        off=['Innin', 'Yonin', 'Futae', 'Issekigan', 'Sange', 'Mikage'],
        subs=subs('WAR', 'DRG', 'DNC', 'DRK'),
        ws={'Katana': KATANA, 'Sword': ['Savage Blade'], 'Dagger': ['Evisceration'], 'Great Katana': ['Tachi: Kasha', 'Tachi: Gekko', 'Tachi: Jinpu']},
        magic={'buffs': {'on': False, 'mpp': 30, 'list': buffs('Utsusemi fight')}}, left_out='ninjutsu, except shadows and buffs'),
    'DRG': dict(name='Dragoon',
        on=['Spirit Jump', 'Soul Jump', 'Jump', 'High Jump'],  # the first two share timers with the last two and give more TP
        off=['Angon', 'Dragon Breaker', 'Super Jump', 'Spirit Link', 'Spirit Bond', 'Ancient Circle', 'Call Wyvern', 'Steady Wing', 'Spirit Surge', 'Fly High'],
        subs=subs('SAM', 'WAR', 'DNC', 'DRK'),
        ws={'Polearm': ['Stardiver', 'Drakesbane', "Camlann's Torment", 'Diarmuid', 'Impulse Drive', 'Geirskogul', 'Wheeling Thrust', 'Penta Thrust'], 'Sword': ['Savage Blade'], 'Staff': STAFF}),
    'SMN': dict(name='Summoner',
        off=["Avatar's Favor", 'Elemental Siphon', 'Apogee', 'Mana Cede', 'Astral Flow', 'Astral Conduit'],
        subs=subs('SAM', 'WAR'),
        ws={'Staff': ['Garland of Bliss', 'Oshala', 'Retribution', 'Shattersoul', 'Full Swing'], 'Club': ['Judgment', 'True Strike']},
        magic=magic(own=['Reraise', 'Haste', 'Protect', 'Shell', 'Stoneskin', 'Blink', 'Aquaveil']), medicine=medicine('Grape Daifuku', ECHO), left_out='avatars and blood pacts by itself, only with //ap pact'),
    'BLU': dict(name='Blue Mage',
        off=['Chain Affinity', 'Burst Affinity', 'Efflux', 'Diffusion', 'Convergence', 'Unbridled Learning', 'Azure Lore', 'Unbridled Wisdom'],
        subs=subs('WAR', 'DRG', 'DNC'),
        ws={'Sword': ['Expiacion', 'Savage Blade', 'Chant du Cygne', 'Imperator', 'Requiescat', 'Vorpal Blade'], 'Club': CLUB}, left_out='blue magic, except cures'),
    'COR': dict(name='Corsair',
        on=['Triple Shot'], off=['Random Deal', 'Snake Eye', 'Fold', 'Crooked Cards', 'Wild Card', 'Cutting Cards'],
        subs=subs('WAR', 'DRG', 'DNC', 'SAM'),
        ws={'Sword': ['Savage Blade', 'Requiescat'], 'Dagger': ['Leaden Salute', 'Last Stand', 'Wildfire', 'Detonator', 'Evisceration', 'Exenterator']},
        roles={'rolls': {'on': False, 'list': ['Chaos Roll', 'Samurai Roll']}}, left_out='shooting'),
    'PUP': dict(name='Puppetmaster',
        on=['Fire Maneuver', 'Wind Maneuver', 'Light Maneuver'],
        off=['Activate', 'Deploy', 'Deus Ex Automata', 'Cooldown', 'Repair', 'Maintenance', 'Role Reversal', 'Ventriloquy', 'Tactical Switch', 'Overdrive', 'Heady Artifice'],
        subs=subs('WAR', 'DRG', 'DNC'),
        ws={'Hand-to-Hand': ['Victory Smite', 'Stringing Pummel', 'Shijin Spiral', 'Howling Fist', 'Raging Fists', 'Asuran Fists']}, left_out='picking maneuvers for your automaton'),
    'DNC': dict(name='Dancer',
        on=['Haste Samba'], off=['Saber Dance', 'Fan Dance', 'Box Step', 'Quickstep', 'Feather Step', 'Presto', 'No Foot Rise', 'Reverse Flourish', 'Trance', 'Grand Pas'],
        subs=subs('WAR', 'SAM', 'DRG', 'DRK'),
        ws={'Dagger': ["Rudra's Storm", 'Pyrrhic Kleos', 'Ruthless Stroke', 'Evisceration', 'Mercy Stroke', 'Exenterator', 'Shark Bite', 'Dancing Edge'], 'Hand-to-Hand': ['Asuran Fists', 'Raging Fists']},
        magic={'waltz': {'on': True}}, left_out='flourishes, except Reverse Flourish'),
    'SCH': dict(name='Scholar',
        off=['Dark Arts', 'Enlightenment', 'Modus Veritas', 'Tabula Rasa'],
        ws={'Staff': ['Omniscience', *STAFF], 'Club': ['Realmrazer', 'Judgment', 'True Strike'], 'Dagger': ['Evisceration']},
        magic=magic(own=['Reraise', 'Haste', 'Protect accession', 'Shell accession', 'Regen fight accession', 'Aurorastorm', 'Klimaform', 'Stoneskin accession', 'Blink', 'Aquaveil'],
            weaken=['Dia', 'Paralyze', 'Slow'], burst=[*NUKES, 'Helix']), medicine=MAGE),
    'GEO': dict(name='Geomancer',
        off=['Blaze of Glory', 'Life Cycle', 'Ecliptic Attrition', 'Lasting Emanation', 'Dematerialize', 'Collimated Fervor', 'Radial Arcana', 'Full Circle', 'Bolster'],
        ws={'Club': ['Judgment', 'Black Halo', 'Hexa Strike', 'Realmrazer', 'Exudation', 'True Strike'], 'Staff': STAFF, 'Dagger': ['Evisceration']},
        magic=magic(own=['Reraise', 'Haste', 'Refresh', 'Protect', 'Shell', 'Stoneskin', 'Blink', 'Aquaveil'], weaken=['Dia', 'Slow', 'Paralyze'], burst=NUKES), medicine=MAGE,
        roles={'geo': {'on': False, 'indi': 'Fury', 'geo': 'Frailty'}}),
    'RUN': dict(name='Rune Fencer',
        on=['Swordplay', 'Battuta'],
        off=['Vallation', 'Valiance', 'Pflug', 'Liement', 'Embolden', 'Vivacious Pulse', 'Gambit', 'Rayke', 'One for All', 'Elemental Sforzo', 'Odyllic Subterfuge'],
        subs={**TANK, **subs('SAM', 'DRK')},
        ws={'Great Sword': ['Dimidiation', *GREATSWORD], 'Sword': ['Savage Blade', 'Requiescat', 'Vorpal Blade'], 'Great Axe': ['Upheaval', 'Full Break', 'Steel Cyclone', 'Raging Rush'], 'Axe': ['Decimation', 'Ruinator']},
        magic=magic(own=['Crusade', 'Phalanx', 'Temper fight', 'Refresh', 'Regen fight', 'Protect', 'Shell', 'Stoneskin', 'Aquaveil', 'Shock Spikes']), medicine=GUARD,
        roles={'runes': {'on': False, 'list': ['Tenebrae', 'Tenebrae', 'Tenebrae']}}, left_out='picking runes for the enemy, so set them yourself'),
}


def build(job, j):
    from_sub = [n for names in j.get('subs', {}).values() for n in names]
    names = [(n, True) for n in j.get('on', [])] + [(n, False) for n in j.get('off', [])]
    used = {n for group in j['ws'].values() for n in group}
    p = {
        'abilities': [ability(*x) for x in names],
        'support': {k: [ability(n, True) for n in group] for k, group in j.get('subs', {}).items()},
        'ws': {'on': True, 'tp': 1000, 'prefer': j['ws'], 'prefer_by_mode': j.get('by_mode', {}), 'avoid': AREA + AMMO, **({'tp_by': j['tp_by']} if 'tp_by' in j else {})},
        'chain': {'mode': 'auto', 'start_tp': 2000},
        'low_hp': {'on': False, 'hpp': 50, 'restore': 80, 'mode': 'DT'},
    }
    if 'magic' in j or 'roles' in j: p['magic'] = {**j.get('magic', {}), **j.get('roles', {})}
    p['medicine'] = j.get('medicine', FIGHTER)
    if 'order' in j: p['priority'] = {'order': j['order']}
    # Catch typing mistakes here, not in someone's game.
    assert len({n for n, _ in names} | set(from_sub)) == len(names) + len(from_sub), (job, names)
    for n in from_sub: assert data['ABILITY_JOB'][n] != job, (job, n)
    for n in j.get('on', []) + j.get('off', []): assert data['ABILITY_JOB'][n] == job or n == 'Dark Arts', (job, n)
    for n in [*used, *j.get('tp_by', {}), *(n for group in j.get('by_mode', {}).values() for n in group)]: assert n in WS, (job, n)
    for k in j['ws']: assert k in data['WEAPONSKILLS'], (job, k)
    for r in p['medicine']['rules']: assert r['item'] in data['MEDICINES'] or r['item'] in data['FOODS'], r
    m = p.get('magic', {})
    for part, known in (('debuffs', data['DEBUFFS']), ('burst', data['NUKES'])):
        for x in m.get(part, {}).get('list', []): assert x['name'] in known, x
    for n in [*m.get('songs', {}).get('list', []), *m.get('songs', {}).get('dummies', [])]: assert n in data['SONGS'], n
    for n in m.get('rolls', {}).get('list', []): assert n in data['ROLLS'], n
    for n in m.get('helpers', {}).get('list', []): assert n in data['HELPERS'], n
    return p


def lua(v, depth=0):
    if v is True or v is False: return str(v).lower()
    if isinstance(v, (int, float)): return str(v)
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list): inner = [lua(x, depth + 1) for x in v]
    else: inner = [(k if re.fullmatch(r'[a-z_]+', k) else f'[{json.dumps(k)}]') + ' = ' + lua(x, depth + 1) for k, x in v.items()]
    flat = '{' + ', '.join(inner) + '}'
    if depth and len(flat) + 4 * depth <= 140 and '\n' not in flat: return flat
    if isinstance(v, list) and all(isinstance(x, str) for x in v):  # names: as many as fit on a line
        lines = ['']
        for x in inner:
            if len(lines[-1]) + len(x) > 110: lines.append('')
            lines[-1] += x + ', '
        inner = [line.rstrip(', ') for line in lines]
    pad = '    ' * (depth + 1)
    return '{\n' + ''.join(f'{pad}{x},\n' for x in inner) + '    ' * depth + '}'


out = {job: build(job, j) for job, j in JOBS.items()}
assert len(out) == 22
for job, p in out.items():
    j = JOBS[job]
    text = f"-- Starter profile for {j['name']} with any support job. Made by tools/starters.py. What you don't have is skipped.\n"
    if 'left_out' in j: text += f"-- AutoPilot doesn't do {j['left_out']}.\n"
    text += '-- To change it, type //ap ui. Your own version is saved as JOB_SUB.json and used instead. profiles/default.lua explains the settings.\n'
    (root / f'profiles/{job}.lua').write_text(text + 'return ' + lua(p) + '\n', encoding='utf8', newline='\n')
page = ''.join(f'  {job}: ' + json.dumps({'app': 'AutoPilot', 'job': job, **p}, ensure_ascii=False, separators=(',', ':')) + ',\n' for job, p in out.items())
left_out = {job: j['left_out'] for job, j in JOBS.items() if 'left_out' in j}
examples = {}
for f in sorted((root / 'examples').glob('*.json')):  # JOB_SUB.json, or JOB_SUB_something.json for a second one
    p, name = json.loads(f.read_text(encoding='utf8')), re.fullmatch(r'([A-Z]{3})_([A-Z]{3,4})(?:_([\w-]+))?', f.stem)
    assert name and p.get('app') == 'AutoPilot' and (p['job'], p['sub']) == name.groups()[:2], f'{f.name}: the name must match the job and support job inside'
    examples[f'{name[1]}/{name[2]}' + (f' {name[3]}' if name[3] else '')] = p
shared = ''.join(f'  {json.dumps(k)}: ' + json.dumps(p, ensure_ascii=False, separators=(',', ':')) + ',\n' for k, p in examples.items())
(root / 'docs/examples.js').write_text('// Made by tools/starters.py\nconst STARTERS = {\n' + page + '};\nconst LEFT_OUT = ' + json.dumps(left_out, ensure_ascii=False) + ';\nconst EXAMPLES = {\n' + shared + '};\n', encoding='utf8', newline='\n')
print(f'{len(out)} starter profiles, {len(examples)} examples')
