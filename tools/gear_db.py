"""Makes gearswap/data/BestInSlot-Gear.lua, the gear AutoPilot knows about without the internet.

    python tools/bis.py ideal.json
    python tools/gear_db.py fetch PAGES ideal.json      reads what is missing from BG Wiki into the folder PAGES
    python tools/gear_db.py build PAGES ideal.json      writes the file
    python tools/gear_db.py where PAGES IDS.json        only looks up where these pieces come from, and adds that to the file. IDS.json is a list of item numbers

Stats come from Windower's item list, so this only has what that leaves out: the numbers of the top augments, where a piece comes from,
and which pieces are worth having for each job (tools/bis.py). Only such facts are taken over from BG Wiki, no text.
Their robots.txt asks for 30 seconds between pages, so a whole fetch takes hours. It goes on where it stopped, and only reads a page once.
"""
import html, json, os, pathlib, re, sys, time, urllib.error, urllib.parse, urllib.request

REPO = pathlib.Path(__file__).resolve().parent.parent
RES = pathlib.Path(os.environ.get('WINDOWER_RES') or REPO.parent.parent / 'res')
WAIT = 30.5
SETS = ['Adhemar Attire Set', 'Kaykaus Attire Set', 'Amalric Attire Set', 'Argosy Armor Set', 'Souveran Armor Set', 'Lustratio Armor Set', 'Apogee Attire Set',
        'Carmine Armor Set', 'Emicho Armor Set', 'Rao Attire Set', 'Ryuo Attire Set']
NECKS = 'JSE Necks'
SKIRMISH = {  # the page Alluvion Skirmish Armor: what these are still worn for
    'telchine': ['Enh. Mag. eff. dur. +10 "Fast Cast"+5'],
    'taeon': ['"Fast Cast"+5 "Phalanx" +3', '"Snapshot"+5 "Phalanx" +3']}


def items():
    """{id: (short name, full name)}"""
    text = (RES / 'items.lua').read_text(encoding='utf-8')
    return {int(a): (b.replace('\\', ''), c.replace('\\', '')) for a, b, c in re.findall(r'\[(\d+)\] = \{id=\d+,en="((?:[^"\\]|\\.)*)"[^\n]*?enl="((?:[^"\\]|\\.)*)"', text)}


def page_title(short, full):
    """What BG Wiki calls the page: the full name, with capitals"""
    if short.lower() == full.lower():
        return short
    return ' '.join(w if w in ('of', 'the', 'no', 'del') else w[:1].upper() + w[1:] for w in full.split())


def page_file(pages, name):
    return pages / (urllib.parse.quote(name.replace(' ', '_'), safe='') + '.html')


def read_page(pages, name):
    """The text of a page: a line for each cell, or None when it was not read yet."""
    file = page_file(pages, name)
    if not file.exists():
        return None
    text = file.read_text(encoding='utf-8', errors='replace')
    text = text[text.find('mw-parser-output'):].split('Retrieved from')[0]
    text = re.sub(r'<(script|style).*?</\1>', '', text, flags=re.S)
    text = html.unescape(re.sub(r'<[^>]+>', '', re.sub(r'</t[dhr]>|<br ?/?>|</p>|</h\d>|</li>|</div>', '\n', text)))
    text = re.sub(r'[“”�]', '"', text)
    return '\n'.join(x for x in (re.sub(r'\s+', ' ', line).strip() for line in text.split('\n')) if x)


def in_game_words(text):
    """The wiki's way to write augments, as the game does, which is what BestInSlot.lua reads."""
    one = r'(?:[A-Z]{3}|Accuracy|Magic Accuracy|Attack)'
    text = re.sub(r'(?:^|(?<=[\s:]))(%s(?:(?:/| & )%s)+) ?(\+\d+)' % (one, one), lambda m: ' '.join(x + m[2] for x in re.split(r'/| & ', m[1])), ' ' + text if text[:1] != ' ' else text)
    for a, b in ((r'Dbl\. Atk\.', 'Double Attack'), (r'Magic Burst DMG(?!\.)', 'Magic burst damage'), (r'Skillchain dmg\.', 'Skillchain Bonus'), (r'Magic Attack Bonus', 'Magic Atk. Bonus'), (r'Trip\. Atk\.', 'Triple Attack'), (r'Crit\.? Rate', 'Critical hit rate'), (r'Magic Defense Bonus', 'Magic Def. Bonus'),
                 (r'Mag\. Atk\. Bns\.', 'Magic Atk. Bonus'), (r'M\. Acc\.', 'Mag. Acc.'), (r'Weapon ?skill dmg\.', 'Weapon Skill Damage'), (r'"+', '"')):
        text = re.sub(a, b, text, flags=re.I)
    return re.sub(r'\s+', ' ', re.sub(r'\[\d+\]', ' ', text)).strip(' ,:-')


def neck_ranks(pages):
    """{full name: (top rank, augments)}"""
    text, out, base = read_page(pages, NECKS), {}, None
    if not text:
        return out
    lines = text[text.find('Maximum Augments'):].split('\n')
    for i, line in enumerate(lines):
        if i + 1 < len(lines) and re.fullmatch('[A-Z]{3}', lines[i + 1]):
            name = base = line
        elif line in ('+1', '+2') and base:
            name = base + ' ' + line
        else:
            continue
        rest = lines[i + 1:]
        at = next((k for k, x in enumerate(rest[:8]) if x in ('15', '20', '25')), None)
        if at is None:
            continue
        got = []
        for k, x in enumerate(rest[at + 1:at + 6]):
            following = rest[at + 2 + k] if at + 2 + k < len(rest) else ''
            if x in ('+1', '+2') or re.fullmatch('[A-Z]{3}', following) or not re.search(r'\d', x):
                break
            got.append(x)
        out[name.lower()] = (int(rest[at]), in_game_words(' '.join(got)))
    return out


def with_game_names(necks, names):
    """The wiki shortens some: Warrior's Beads is warrior's bead necklace in the game"""
    out = {}
    for name, info in necks.items():
        plus = name[-2:] if name[-2] == '+' else ''
        kind = re.sub(r' ?\+\d$', '', name).split()[-1][:4]
        fits = [full.lower() for _, full in names.values() if full.lower() == name] or [full.lower() for _, full in names.values()
            if full.lower()[:6] == name[:6] and re.search(r'\b' + kind, full.lower()) and (full[-2:] if full[-2:-1] == '+' else '') == plus]
        if len(set(fits)) == 1:
            out[fits[0]] = info
        else:
            print('Not one piece for', name, sorted(set(fits)))
    return out


def set_paths(pages):
    """{full name: [augments of path A, B, ...]} of the abjuration sets"""
    out = {}
    for name in SETS:
        text = read_page(pages, name)
        if not text:
            continue
        piece = None
        first = name.split()[0]
        for line in text.split('\n'):
            m = re.match(r'(?:(?:Head|Body|Hands|Legs|Feet) )?(%s .+?)(?= DEF:|$)' % first, line)
            if m and 'Set' not in m[1] and len(m[1]) < 40:
                piece = m[1].lower()
            for path in re.findall(r'Path [A-D]: ?(.+?)(?=Path [A-D]:|$)', line):
                if piece:
                    out.setdefault(piece, []).append(in_game_words(path.replace(',', ' ')))
    return out


def top_rank(text):
    """(top rank, path, augments) from the page of one piece, or None"""
    m = re.search(r'Augments\s*(?:- )?(?:\(?R(?:ank)?:? ?(\d+)\)?)[^\n]*\n(.+?)(?:\nNotes|\nAn augment breakdown|\nAugment Path|\n\w[^\n]*Rank: 1\b|$)', text, re.S)
    if not m or int(m[1]) < 15:
        return None
    lines = [x for x in m[2].split('\n') if re.search(r'\d', x)]
    lines.sort(key=lambda x: bool(re.search(r'(Pet|Avatar|Wyvern|Automaton|Luopan):', x)))  # what follows a pet's stats counts as the pet's too
    path = re.search(r'Path:? ([A-D])', m[2])
    return int(m[1]), path and path[1], in_game_words(' '.join(x for x in lines if not re.match(r'(Path|Rank)', x)))


FROM = [  # what the page says, and what to call it. The first that fits
    (r'Voracious Resurgence', 'The Voracious Resurgence'), (r'Ygnas Directive|The Light Within', 'Seekers of Adoulin'), (r'Domain Points', 'Domain Invasion'), (r'Walk of Echoes', 'Walk of Echoes'),
    (r'Dynamis - [^\n]+ \(D\)', 'Dynamis Divergence'),
    (r'Information on|Sheol|Odyssey', 'Odyssey'), (r'Sortie|Gallimaufry', 'Sortie'), (r'Dynamis - Divergence|Dynamis-D\b', 'Dynamis Divergence'), (r'\bOmen\b', 'Omen'),
    (r'Ambuscade|Hallmarks', 'Ambuscade'), (r'Limbus|Temenos|Apollyon', 'Limbus'), (r'Unity|Wanted', 'Unity Wanted'), (r'Vagary', 'Vagary'), (r'Geas Fete|Escha|Reisenjima', 'Geas Fete'),
    (r'Master Trial', 'Master Trial'), (r'High-Tier|HTB|★|\(Very Difficult\)', 'High-Tier Battlefield'), (r'Sinister Reign', 'Sinister Reign'), (r'Delve', 'Delve'), (r'Skirmish', 'Skirmish'),
    (r'Incursion', 'Incursion'), (r'Wildskeeper|Reive', 'Reives'), (r'Abyssea', 'Abyssea'), (r'Records of Eminence|Sparks|Deeds', 'Records of Eminence'), (r'Login|Mog Pell|Kupon', 'Campaigns'),
    (r'A\.M\.A\.N\. Trove', 'A.M.A.N. Trove'), (r'Orvail Chest Key', 'Adoulin monsters with a chest')]
FAMILIES = [  # by the full name, for the sets everybody knows, so their pages don't have to be read
    (r"^(nyame|sakpata's|gleti's|bunzi's|mpaca's|agwu's|ikenga's) ", 'Odyssey'), (r'^(adhemar|kaykaus|amalric|argosy|souveran|lustratio|apogee|carmine|emicho|rao|ryuo) ', 'Abjuration, crafted'),
    (r"^(flamma|ayanmo|mummu|mallquis|tali'ah|meghanada|hizamaru|jhakri|inyanga|sulevia's) ", 'Ambuscade')]


def job_armor():
    """Ids of artifact, relic and empyrean armor +1 and up: armor for one job that has a +1 and better versions"""
    text = (RES / 'items.lua').read_text(encoding='utf-8')
    out = set()
    for i, name, rest in re.findall(r'\[(\d+)\] = \{id=\d+,en="((?:[^"\\]|\\.)*)"([^\n]*)', text):
        jobs, slots = re.search(r'[,{]jobs=(\d+)', rest), re.search(r'[,{]slots=(\d+)', rest)
        if jobs and slots and bin(int(jobs[1])).count('1') == 1 and int(slots[1]) & 0x1F0 and re.search(r'\+[1-4]$', name) and 'level=99' in rest:
            out.add(int(i))
    return out


JOB_ARMOR = job_armor()
CAPES = range(26246, 26268)  # the page JSE Capes


def kind_of(name, i=None):
    if i in CAPES:
        return 'Ambuscade'
    if i in JOB_ARMOR:
        return 'Reforged armor'
    return next((what for pattern, what in FAMILIES if re.search(pattern, name.lower())), None)


def source(text):
    """Where a piece comes from, by its page: the first part of it, before what it is good for"""
    part = text[text.find('\nJobs:'):]
    part = re.split(r'\nThis item is able|\nAugments\n|\nUsed In|\nNotes\n(?=[A-Z][^\n]{60})', part)[0][:3000]
    found = [what for pattern, what in FROM if re.search(pattern, part)]
    if 'Main Craft' in part:
        return 'Crafted'
    return found[0] if found else None


def wanted(ideal, names):
    """{job: ids}, and how many sets each piece is in, all jobs together"""
    jobs, uses = {}, {}
    for job, rows in ideal.items():
        ids = set()
        for row in rows:
            for i in [g['id'] for g in row['gear']]:
                uses[i] = uses.get(i, 0) + 1
                ids.add(i)
            ids.update(row['next'])
        jobs[job] = sorted(i for i in ids if i in names)
    return jobs, uses


def fetch(pages, ideal):
    names = items()
    jobs, uses = wanted(ideal, names)
    ids = sorted({i for v in jobs.values() for i in v}, key=lambda i: (-uses.get(i, 0), i))
    read_from_wiki(pages, SETS + [NECKS] + [page_title(*names[i]) for i in ids if not kind_of(names[i][1], i)])


def where(pages, ids):
    """Adds where these pieces come from to the file, and leaves the rest of it alone"""
    names = items()
    ids = [i for i in ids if not kind_of(names[i][1], i)]
    read_from_wiki(pages, [page_title(*names[i]) for i in ids])
    file = REPO / 'gearswap' / 'data' / 'BestInSlot-Gear.lua'
    head, rest = file.read_text(encoding='utf-8').split('\nfrom = {\n')
    old, rest = rest.split('\n},\n', 1)
    lines, unread = {int(re.match(r'\s*\[(\d+)\]', x)[1]): x for x in old.split('\n')}, []
    for i in ids:
        text = read_page(pages, page_title(*names[i]))
        found = text and source(text)
        if found:
            lines[i] = '    [%d] = %s, -- %s' % (i, lua(found), names[i][0])
        else:
            unread.append(names[i][1] + ('' if text else ' (not read)'))
    file.write_text(head + '\nfrom = {\n' + '\n'.join(lines[i] for i in sorted(lines)) + '\n},\n' + rest, encoding='utf-8', newline='\n')
    print(len(ids) - len(unread), 'found,', len(unread), 'without a source, like', ', '.join(unread[:20]))


def read_from_wiki(pages, todo):
    pages.mkdir(exist_ok=True)
    todo = [t for t in todo if not page_file(pages, t).exists()]
    print(len(todo), 'pages,', round(len(todo) * WAIT / 60), 'minutes', flush=True)
    for name in todo:
        time.sleep(WAIT)
        url = 'https://www.bg-wiki.com/ffxi/' + urllib.parse.quote(name.replace(' ', '_'), safe=':')
        try:
            page_file(pages, name).write_bytes(urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (compatible; gear-notes/1.0)'}), timeout=60).read())
        except urllib.error.HTTPError as e:
            print(e.code, name, flush=True)
            if e.code != 404:
                sys.exit('BG Wiki does not want to be read now. Try again later')
        except OSError as e:
            print(name, e, flush=True)


def lua(text):
    return "'" + text.replace('\\', '\\\\').replace("'", "\\'") + "'"


def build(pages, ideal):
    names = items()
    jobs, _ = wanted(ideal, names)
    ranks, augments, origin, unread = {}, {}, {}, []
    necks, paths = with_game_names(neck_ranks(pages), names), set_paths(pages)
    worth_having = {i for v in jobs.values() for i in v}
    for i, (short, full) in sorted(names.items()):
        if full.split()[0].lower() in SKIRMISH:
            augments[short.lower()] = SKIRMISH[full.split()[0].lower()]
        if i not in worth_having and full.lower() not in necks and full.lower() not in paths and not page_file(pages, page_title(short, full)).exists():
            continue
        key = short.lower()
        text = read_page(pages, page_title(short, full))
        if full.lower() in necks:
            ranks[key], origin[i] = (necks[full.lower()][0], None, necks[full.lower()][1]), 'Dynamis Divergence'
        elif text and top_rank(text):
            ranks[key] = top_rank(text)
        if full.lower() in paths:
            augments[key] = paths[full.lower()]
        if i not in worth_having:
            origin.pop(i, None)
            continue
        origin[i] = origin.get(i) or kind_of(full, i) or text and source(text)
        if not origin[i]:
            unread.append(full + ('' if text else ' (not read)'))
    L = ['-- Made by tools/gear_db.py. Which gear is worth having, and what the item list of the game leaves out.',
         '-- The numbers and where things come from were looked up on BG Wiki, ' + time.strftime('%B %Y') + '.', 'return {',
         '-- the augments at the top rank', 'ranks = {']
    L += ['    [%s] = {max = %d,%s text = %s},' % (lua(k), n, ' path = %s,' % lua(p) if p else '', lua(t)) for k, (n, p, t) in sorted(ranks.items())]
    L += ['},', '-- pieces with a choice of augments', 'augments = {']
    L += ['    [%s] = {%s},' % (lua(k), ', '.join(map(lua, v))) for k, v in sorted(augments.items())]
    L += ['},', '-- where a piece comes from', 'from = {']
    L += ['    [%d] = %s, -- %s' % (i, lua(origin[i]), names[i][0]) for i in sorted(origin) if origin[i]]
    L += ['},', '-- what is in a best set of each job, or comes close (tools/bis.py)', 'jobs = {']
    L += ['    %s = {%s},' % (job, ', '.join(map(str, v))) for job, v in jobs.items()]
    L += ['}}']
    (REPO / 'gearswap' / 'data' / 'BestInSlot-Gear.lua').write_text('\n'.join(L) + '\n', encoding='utf-8', newline='\n')
    print(len(origin), 'pieces,', len(ranks), 'with ranks,', len(augments), 'with a choice of augments')
    print(len(unread), 'without a source, like', ', '.join(unread[:20]))


if __name__ == '__main__':
    if len(sys.argv) != 4 or sys.argv[1] not in ('fetch', 'build', 'where'):
        sys.exit(__doc__)
    sys.stdout.reconfigure(errors='replace')
    {'fetch': fetch, 'build': build, 'where': where}[sys.argv[1]](pathlib.Path(sys.argv[2]), json.loads(pathlib.Path(sys.argv[3]).read_text(encoding='utf-8')))
