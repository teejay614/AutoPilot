"""Turns your Silmaril job setups into AutoPilot profiles.

    python tools/silmaril.py C:/Games/Settings C:/Games/Windower/addons/AutoPilot/profiles

Reads every JOB_SUB_Name.xml in the first folder and writes JOB_SUB.json in the second. A profile that is already there is left alone.
It begins with the job's starter profile and adds what was switched on in Silmaril, so nothing the starter does is taken away.
What AutoPilot can't do yet is listed and left out."""
import json, pathlib, re, sys
import xml.etree.ElementTree as ET

root = pathlib.Path(__file__).resolve().parent.parent
def constants(path): return {m[1]: m[2] for m in re.finditer(r'^const (\w+) = (.*);$', path.read_text(encoding='utf8'), re.M)}
DATA = {k: json.loads(v) for k, v in constants(root / 'docs/data.js').items()}
text = (root / 'docs/examples.js').read_text(encoding='utf8')
STARTERS = {m[1]: json.loads(m[2]) for m in re.finditer(r'^  ([A-Z]{3}): (\{.*\}),$', text, re.M)}
ORDER = re.findall(r"'(\w+)'", re.search(r'defaults\.ORDER = \{(.*?)\}', (root / 'lib/defaults.lua').read_text(encoding='utf8'), re.S)[1])

FULL = dict(WAR='Warrior', MNK='Monk', WHM='White_Mage', BLM='Black_Mage', RDM='Red_Mage', THF='Thief', PLD='Paladin', DRK='Dark_Knight', BST='Beastmaster', BRD='Bard', RNG='Ranger',
    SAM='Samurai', NIN='Ninja', DRG='Dragoon', SMN='Summoner', BLU='Blue_Mage', COR='Corsair', PUP='Puppetmaster', DNC='Dancer', SCH='Scholar', GEO='Geomancer', RUN='Rune_Fencer')
STEPS = {'Food Use': 'food', 'Medicine': 'medicine', 'Cure': 'cures', 'Curaga': 'curaga', 'Cura': 'cura', 'Curing Waltz': 'waltz', 'Blue Healing': 'blue', 'Job Abilities': 'abilities',
    'Debuff (High Priority)': 'removal_high', 'Debuff (Normal Priority)': 'removal', 'Debuff (Low Priority)': 'removal_low', 'Auto Raising': 'raise', 'Magic Burst #1': 'burst',
    'Enhancing (High Priority)': 'buffs_high', 'Enhancing (Normal Priority)': 'buffs', 'Enhancing (Low Priority)': 'buffs_low', 'Weaponskills': 'weaponskills', 'Skillchain (Follower 1)': 'weaponskills',
    'Combat': 'combat', 'Fighting': 'combat', 'Trusts': 'trusts', 'Enfeebling (High Priority)': 'debuffs_high', 'Enfeebling (Normal Priority)': 'debuffs', 'Enfeebling (Low Priority)': 'debuffs_low',
    'Songs': 'songs', 'Geomancy (Luopan)': 'geo', 'Geomancy (Indi)': 'geo', 'Geomancy (Entrust)': 'geo', 'Dispelling': 'dispel'}
# These need a rule for when to use them.
LEAVE = {'Dark Seal', 'Nether Void', 'Elemental Seal', 'Mana Wall', 'Cascade', 'Immanence', 'Manifestation'}
# These are set with songs, rolls and geomancy, not as abilities of their own.
ELSEWHERE = {'Phantom Roll', 'Quick Draw', 'Crooked Cards', 'Full Circle', 'Ecliptic Attrition', 'Life Cycle', 'Blaze of Glory', 'Dematerialize', 'Radial Arcana', 'Double-Up', 'Snake Eye', 'Fold', 'Entrust',
    'Nightingale', 'Troubadour', 'Marcato', 'Clarion Call'}
REMOVES = {'Slow': 'Slow and Elegy', 'Disease': 'Disease and Plague', 'Bind': 'Bind and Weight', 'Dia': 'Dia, Bio and other damage', 'Max MP Down': 'Max MP and TP Down', 'STR Down': 'Lowered stats',
    'Burn': 'Burn, Frost and the like'}
BUFFS = {'STR': 'Boost-STR', 'DEX': 'Boost-DEX', 'VIT': 'Boost-VIT', 'AGI': 'Boost-AGI', 'INT': 'Boost-INT', 'MND': 'Boost-MND', 'CHR': 'Boost-CHR', 'Spike_Blaze': 'Blaze Spikes', 'Spike_Ice': 'Ice Spikes', 'Spike_Shock': 'Shock Spikes',
    'Spike_Dread': 'Dread Spikes', 'Storm_Aurora': 'Aurorastorm', 'Storm_Void': 'Voidstorm', 'Storm_Sand': 'Sandstorm', 'Storm_Rain': 'Rainstorm', 'Storm_Wind': 'Windstorm', 'Storm_Fire': 'Firestorm', 'Storm_Hail': 'Hailstorm', 'Storm_Thunder': 'Thunderstorm'}
plain = lambda s: re.sub(r'[^a-z0-9]', '', s.lower())
ABILITY = {plain(n): n for n in DATA['ABILITY_JOB']}


def convert(path, job, sub):
    r = ET.parse(path).getroot()
    get = lambda p: (r.findtext(p) or '').strip()
    yes = lambda p: get(p) == 'true'
    num = lambda p, d: round(float(get(p))) if re.fullmatch(r'[\d.]+', get(p)) else d
    texts = lambda p: [(x.text or '').strip() for x in r.findall(p + '/string')]
    can = lambda jobs: job in jobs or sub in jobs
    rank, added, left = texts('Priority/Priority_Rank'), [], set()
    p = json.loads(json.dumps(STARTERS[job]))
    support = p.pop('support', {})
    p.update(job=job, sub=sub)
    p['abilities'] += support.get(sub, [])
    m = p.setdefault('magic', {})

    # job abilities
    entries = {a['name']: a for s in STARTERS.values() for a in [*(x for g in s.get('support', {}).values() for x in g), *s['abilities']]}
    helpers = []
    for part, j in (('Main_Job', job), ('Sub_Job', sub)):
        block = r.find(f'Abilities/{part}/{FULL[j]}') if yes('Abilities/Enabled') and 'Job Abilities' in rank else None
        for e in block if block is not None else []:
            name = ABILITY.get(plain(e.tag)) if (e.text or '').strip() == 'true' else 'Haste Samba' if e.tag == 'Samba' and (e.text or '').strip() == 'Haste Samba' else None
            if not name or DATA['ABILITY_JOB'][name] != j and name != 'Dark Arts': continue
            if name in ELSEWHERE: continue
            if name in LEAVE or part == 'Sub_Job' and name in ('Saber Dance', 'Fan Dance'): left.add(name)
            elif name in DATA['HELPERS']: helpers.append(name)
            else:
                have = next((a for a in p['abilities'] if a['name'] == name), None)
                if not have:
                    have = {**entries.get(name, {'name': name, **DATA['ABILITIES'].get(name, {})})}
                    p['abilities'].append(have)
                have['on'] = True
                if name == 'Convert': have['below'] = max(1, round(float(block.findtext('Convert_MP') or 0))) or 20
                added.append(name)
    if helpers: m['helpers'] = {'on': True, 'list': sorted(set(helpers))}; added += helpers

    # rolls, geomancy and runes
    def job_block(x): return next((r.find(f'Abilities/{part}/{FULL[j]}') for part, j in (('Main_Job', job), ('Sub_Job', sub)) if j == x), None)
    is_on = lambda e, tag: e is not None and (e.findtext(tag) or '').strip() == 'true'
    jobs_on = yes('Abilities/Enabled') and 'Job Abilities' in rank
    b = job_block('COR') if jobs_on else None
    if is_on(b, 'Phantom_Roll') or is_on(b, 'Quick_Draw'):
        rolls = [n for n in (b.findtext(f'Roll_{i}/Name') for i in (1, 2)) if n in DATA['ROLLS']] if is_on(b, 'Phantom_Roll') else []
        who = [n for n in (b.findtext(f'Player_{i}') for i in range(1, 6)) if n]
        if rolls:
            m['rolls'] = {'on': True, 'list': rolls, 'crooked': is_on(b, 'Crooked_Cards'), 'who': who}
            added.append(' and '.join(rolls))
        if is_on(b, 'Quick_Draw'): left.add('Quick Draw (no element was picked)')
    g = {}
    for step, key, tag in (('Indi', 'indi', 'Indi'), ('Luopan', 'geo', 'Geo'), ('Entrust', 'entrust', 'Entrust')):
        spell = get('Geomancy/' + tag).partition('-')[2]
        if can(['GEO']) and f'Geomancy ({step})' in rank and yes('Geomancy/Enable_' + step) and spell in DATA['GEO']: g[key] = spell
    b = job_block('GEO')
    if b is not None:
        of = lambda tag, d: round(float(b.findtext(tag) or d))
        care = {'circle': is_on(b, 'Full_Circle'), 'circle_at': of('Full_Circle_Target', 6), 'blaze': is_on(b, 'Blaze_of_Glory'), 'dematerialize': is_on(b, 'Dematerialize'), 'ecliptic': is_on(b, 'Ecliptic_Attrition'),
            'cycle': is_on(b, 'Life_Cycle'), 'cycle_at': of('Life_Cycle_HPP', 40), 'arcana': is_on(b, 'Radial_Arcana'), 'arcana_at': of('Radial_Arcana_MPP', 10)} if jobs_on else {}
        if g.get('entrust') and get('Geomancy/Entrust_Target'): g['entrust_to'] = get('Geomancy/Entrust_Target')
        elif g.get('entrust'): left.add('who gets Entrust (nobody was picked)')
        m['geo'] = {'on': bool(g), **({'indi': '', 'geo': ''} if g else {k: v for k, v in m.get('geo', {}).items() if k != 'on'}), **g, **care}
        if g: added.append(', '.join({'indi': 'Indi-', 'geo': 'Geo-', 'entrust': 'Entrust Indi-'}[k] + v for k, v in g.items() if k != 'entrust_to'))
    if can(['BRD']) and 'Songs' in rank and yes('Songs/Enabled'):
        pick = lambda kind, most: list(dict.fromkeys(n for n in (get(f'Songs/{kind}_{i}/Name') for i in range(1, 6)) if n in DATA['SONGS']))[:most]
        songs, b = pick('Song', 5), job_block('BRD')
        if get('Songs/Marcato') in songs: songs.sort(key=lambda n: n != get('Songs/Marcato'))  # AutoPilot uses Marcato before the first one
        if songs:
            used = lambda n: jobs_on and is_on(b, n)
            m['songs'] = {'on': True, 'list': songs, 'count': max(1, min(5, num('Songs/Base_Count', 2))), 'dummies': pick('Dummy', 3)[:max(0, num('Songs/Dummy_Count', 2))], 'renew': num('Songs/Rebuff_Time', 65) or 65,
                'nitro': used('Nightingale') and used('Troubadour'), 'marcato': used('Marcato') and bool(get('Songs/Marcato')), 'clarion': used('Clarion_Call')}
            added.append('songs ' + ', '.join(songs))
    b = job_block('RUN') if jobs_on else None
    if is_on(b, 'Rune_Enchantment'):
        runes = [n for n in (b.findtext(f'Runes_{i}') for i in (1, 2, 3)) if n in DATA['RUNES']]
        if runes:
            m['runes'] = {'on': True, 'list': runes, 'fight': b.findtext('Mode') == 'Engaged'}
            added.append('runes ' + ', '.join(runes))
    run_spells = [n for n in ('Foil', 'Flash') if is_on(b, n)]

    # weakening the enemy
    if 'Dispelling' in rank and yes('Enfeebling/Dispelling_Enable') and can(['RDM', 'SCH', 'BRD', 'BLU', 'COR']):
        m['dispel'] = {'on': True}
        added.append('Dispel')
    on = {e.tag.replace('_', ' ') for e in r.findall('Enfeebling/Default_List/Enemy_Enfeebling/*') if (e.text or '').strip() == 'true'}
    listed = [n for level in ('High', 'Normal', 'Low') if f'Enfeebling ({level} Priority)' in rank and yes(f'Enfeebling/{level}_Enable') for n in texts(f'Enfeebling/{level}_Priority') if n in on]
    level_of = {n: level.lower() for level in ('Low', 'Normal', 'High') for n in texts(f'Enfeebling/{level}_Priority')}
    weaken = [n for n in listed if n in DATA['DEBUFFS']] + (['Flash'] if 'Flash' in run_spells else [])
    if listed: left.update(on - set(weaken))
    if weaken:
        m['debuffs'] = {'on': True, 'mpp': 40, 'hpp': 25, 'list': [{'name': n, 'on': True, **({'level': level_of[n]} if n in level_of else {})} for n in dict.fromkeys(weaken)] + [{**x, 'on': False} for x in m.get('debuffs', {}).get('list', []) if x['name'] not in weaken]}
        added += weaken

    # weaponskills
    ws = 'Fighting/Weaponskills/'
    if 'Weaponskills' in rank and yes(ws + 'Enabled') and get(ws + 'WeaponSkill') in DATA['WEAPONSKILLS'].get(get(ws + 'WeaponType'), []):
        kind, name = get(ws + 'WeaponType'), get(ws + 'WeaponSkill')
        p['ws']['prefer'][kind] = [name] + [x for x in p['ws']['prefer'].get(kind, []) if x != name]
        p['ws'].update(on=True, tp=max(1000, min(3000, num(ws + 'TP_Threshold', 1000))))
        added.append(f"{name} at {p['ws']['tp']} TP")

    # healing
    def tiers(p_, names): return [n for n, tag in names.items() if not yes(f'{p_}/{tag}_Enabled')]
    roman = ['I', 'II', 'III', 'IV', 'V', 'VI']
    def family(base, tag, count): return {base + ('' if i == 0 else ' ' + roman[i]): f'{tag}_{roman[i]}' for i in range(count)}
    H = 'Healing/Spells/'
    if can(DATA['CURE_JOBS']) and 'Cure' in rank and yes(H + 'Cure/Enabled'):
        group = can(DATA['CURAGA_JOBS']) and 'Curaga' in rank and yes(H + 'Curaga/Enabled')
        m['cures'] = {'on': True, 'hpp': num(H + 'Cure/Threshold', 75), 'danger': 40, 'over': num(H + 'Cure/Over_Cure', 30), 'first_hpp': num(H + 'Cure/Priority_Threshold', 85), 'group': group,
            'group_hpp': num(H + 'Curaga/Threshold', 80), 'group_count': num(H + 'Curaga/Targets', 3), 'group_over': num(H + 'Curaga/Over_Cure', 30),
            'skip': tiers(H + 'Cure', family('Cure', 'Cure', 6)) + (tiers(H + 'Curaga', family('Curaga', 'Curaga', 5)) if group else [])}
        added.append('cures' + (' and Curaga' if group else ''))
    def area(p_, names): return {'group_hpp': num(p_ + '/Threshold', 75), 'group_count': num(p_ + '/Targets', 3), 'group_over': num(p_ + '/Over_Cure', 30), 'skip': tiers(p_, names)}
    if can(['WHM']) and 'Cura' in rank and yes(H + 'Cura/Enabled'):
        m['cura'] = {'on': True, 'misery': job == 'WHM', **area(H + 'Cura', family('Cura', 'Cura', 3))}  # a support job can't have Afflatus Misery
        added.append('Cura')
    W, D = 'Healing/Jigs/Curing_Waltz', 'Healing/Jigs/Divine_Waltz'
    if can(['DNC']) and 'Curing Waltz' in rank and yes(W + '/Enabled'):
        several = yes(D + '/Enabled')
        m['waltz'] = {'on': True, 'hpp': num(W + '/Threshold', 75), 'over': num(W + '/Over_Cure', 30), 'group': several, **area(D, family('Divine Waltz', 'Divine_Waltz', 2) if several else {})}
        m['waltz']['skip'] += tiers(W, family('Curing Waltz', 'Curing_Waltz', 5))
        added.append('waltzes')
    B, A = 'Healing/Blue_Healing', 'Healing/Blue_Healing_AoE'
    if can(['BLU']) and 'Blue Healing' in rank and yes(B + '/Enabled'):
        several = yes(A + '/Enabled')
        m['blue'] = {'on': True, 'hpp': num(B + '/Threshold', 75), 'over': num(B + '/Over_Cure', 30), 'group': several, **area(A, {n: n.replace(' ', '_') for n in ('Healing Breeze', 'White Wind')} if several else {})}
        m['blue']['skip'] += tiers(B, {n: n.replace(' ', '_') for n in ('Pollen', 'Wild Carrot', 'Magic Fruit', 'Plenilune Embrace', 'Restoral')})
        added.append('blue magic cures')
    if any(x in m for x in ('cures', 'cura', 'waltz', 'blue')) and added: m['who'] = {'me': True, 'players': True, 'trusts': True, 'alliance': yes('Healing/Alliance')}
    if 'Auto Raising' in rank and yes('Healing/Raise/Enabled') and can([j for x in DATA['RAISES'] for j in (DATA['RAISES'][x] if isinstance(DATA['RAISES'], dict) else ['WHM', 'RDM', 'SCH'])]):
        m['raise'] = {'on': True, 'players': yes('Healing/Raise/Party'), 'alliance': yes('Healing/Raise/Alliance'), 'list': [n for n in ('Arise', 'Raise III', 'Raise II', 'Raise') if yes('Healing/Raise/' + n.replace(' ', '_'))]}
        added.append('raising')
    if 'Debuff (High Priority)' in rank and any(can(x['jobs']) for x in DATA['REMOVALS']):
        rows, seen = [], set()
        for level in ('high', 'normal', 'low'):
            for n in texts(f'Debuff/{level.capitalize()}_Priority'):
                name = REMOVES.get(n, n)
                if name not in seen and any(x['name'] == name for x in DATA['REMOVALS']): rows.append({'name': name, 'on': True, 'level': level}); seen.add(name)
        m['removal'] = {'on': True, 'list': rows, **{level: yes(f'Debuff/{level.capitalize()}_Enable') for level in ('high', 'normal', 'low')}}
        added.append('status effects')

    # buffs
    if 'Enhancing (High Priority)' in rank or 'Foil' in run_spells:
        wanted, levels = [], {}
        for level in ('High', 'Normal', 'Low'):
            for n in texts(f'Enhancing/{level}_Priority'): levels[plain(n)] = level.lower()
        def buff(tag):
            if tag == 'En_Dark': names = ['Endark']
            elif tag.startswith('En_'): names = ['En' + tag[3:].lower()]
            elif tag.startswith('Bar_') and not tag.endswith('_Party'):
                x = 'Bar' + tag[4:].lower().replace('bar', '')
                names = [n for n in DATA['BUFFS'] if n.startswith(x[:-1])]  # Barfire or Barfira, whichever these jobs have
            else: names = [BUFFS.get(tag, tag.replace('_', ' '))]
            return next((n for n in names if n in DATA['BUFFS'] and can(DATA['BUFFS'][n]['jobs'])), None)
        me = path.stem.split('_')[2]
        own = next((c for c in r.findall('Enhancing/Enhancing_List/Character_Enhancing') if c.findtext('Name') == me), [])
        if 'Foil' in run_spells: wanted.append('Foil')
        for e in [*r.findall('Enhancing/Enhancing_Player/*'), *own] if 'Enhancing (High Priority)' in rank else []:
            if (e.text or '').strip() != 'true': continue
            n = buff(e.tag)
            if n and n not in wanted: wanted.append(n)
        rest = [x for x in m.get('buffs', {}).get('list', []) if x['name'] not in wanted]
        if wanted:
            m['buffs'] = {'on': True, 'mpp': 30, 'list': [{'name': n, 'on': True, **({'me': True, 'everyone': False} if DATA['BUFFS'][n].get('to') == 'one' else {}), **({'fight': True} if n == 'Foil' else {})} for n in wanted] + [{**x, 'on': False} for x in rest]}
            added += wanted

    # magic bursts
    b = 'Fighting/Burst/Burst_I/'
    if 'Magic Burst #1' in rank and yes(b + 'Enabled'):
        each = {'mode': 'chain' if get(b + 'Mode') == 'Skillchain' else 'any', 'type': 'nuke', 'tier': num(b + 'Tier', 0), 'up': yes(b + 'Promote'), 'down': yes(b + 'Demote'), 'seal': yes(b + 'Elemental_Seal'), 'ebullience': yes(b + 'Ebullience')}
        m['burst'] = {**m.get('burst', {}), 'on': True, 'count': 1, 'mpp': num(b + 'MP', 20), 'each': [each]}
        added.append('a magic burst')

    # medicine and food
    med = p['medicine']
    if 'Food Use' in rank and yes('Items/Enable_Food') or r.find('Items/Enable_Food') is not None and 'Food Use' in rank:
        foods = [n for n in texts('Items/Food_List') if n in DATA['FOODS']]
        med['food'] = yes('Items/Enable_Food') and bool(foods)
        if med['food']:
            med['rules'] = [x for x in med['rules'] if not x.get('food')] + [{'item': n, 'on': True, 'food': True} for n in foods]
            added.append(' then '.join(foods))
    if 'Medicine' in rank and yes('Items/Enable_Medicine'):
        med['on'] = True
        for tag, item, cures in (('Echo_Drop', 'Echo Drops', ['Silence']), ('Antidote', 'Antidote', ['Poison']), ('Remedy', 'Remedy', ['Paralysis']), ('Holy_Water', 'Holy Water', ['Doom'])):
            if not yes('Items/' + tag): continue
            if not any(x['item'] == item for x in med['rules']) and item in DATA['MEDICINES']: med['rules'].insert(0, {'item': item, 'on': True, 'cures': cures})
        added.append('medicine')

    # fighting
    fight = next((c for c in r.findall('Fighting/Combat_Action/Combat') if c.findtext('Enabled') == 'true'), None)
    if fight is not None and ('Combat' in rank or 'Fighting' in rank):
        move = {'run': fight.findtext('Run') == 'true', 'face': fight.findtext('Face_Toward') == 'true', 'close': True}
        offense, listed = 'Fighting/Offense/', texts('Fighting/Offense/White_List')
        if 'Fighting' in rank and yes(offense + 'Enabled'):
            move['engage'] = 'list' if get(offense + 'Targeting_Mode') == 'White List' and listed else 'party' if get(offense + 'Fighting_Mode') == 'Passive' else 'any'
            if move['engage'] == 'list': move['enemies'] = [{'mob': n} for n in listed]
        p['move'] = move
        added.append('fighting (' + {'list': 'your list', 'party': "your party's enemies", 'any': 'any enemy near'}.get(move.get('engage'), 'you attack, it runs in and faces') + ')')
    for step in rank:
        if step not in STEPS: left.add(step)
    if 'Trusts' in rank: left.add('which trusts')

    order = list(dict.fromkeys([STEPS[x] for x in rank if x in STEPS] + ORDER))
    p['priority'] = {'order': order, 'abilities': True, 'combat': True}
    p.update(app='AutoPilot', version=1)
    return p, added, sorted(left)


if __name__ == '__main__':
    source, target = map(pathlib.Path, sys.argv[1:3])
    for f in sorted(source.glob('???_???_*.xml')):
        job, sub = f.stem.split('_')[:2]
        out = target / f'{job}_{sub}.json'
        if job not in FULL or sub not in FULL: continue
        if out.exists(): print(f'{job}/{sub}: kept your own AutoPilot profile'); continue
        p, added, left = convert(f, job, sub)
        if added: out.write_text(json.dumps(p, indent=2, ensure_ascii=False) + '\n', encoding='utf8', newline='\n')
        print(f"{job}/{sub}: {', '.join(added) if added else 'nothing AutoPilot can do was on, no profile made'}" + (f"\n         left out: {', '.join(left)}" if left else ''))
