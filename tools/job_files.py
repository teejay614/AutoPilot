"""Writes the best sets of //ap best into the job files in gearswap/data.

    pip install lupa==2.8
    python tools/job_files.py exports/NAME_gear.json            every job
    python tools/job_files.py exports/NAME_gear.json DRK RDM    only these

A set is only written when it scores at least 2% higher than yours or has more of the damage taken cap. What stays as it is:
weapons, shields, ranged weapons, everything that is not armor, sets with a few pieces that go over another set, and the sets not in WRITE,
which have a purpose that a score doesn't know. Gear in the file that you don't own yet moves to  goals = {...}  in the same set:
BestInSlot keeps it as a goal for that set, and wears it when you have it and it makes the set better. The files are in git, so git diff shows it all and git checkout takes it back.
"""
import json, os, re, shutil, sys, tempfile

import best_sets
from best_sets import REPO, run

SLOTS = {'ammo': 'ammo', 'head': 'head', 'body': 'body', 'hands': 'hands', 'legs': 'legs', 'feet': 'feet', 'neck': 'neck', 'waist': 'waist', 'back': 'back',
         'left_ear': 'left_ear', 'ear1': 'left_ear', 'lear': 'left_ear', 'learring': 'left_ear', 'right_ear': 'right_ear', 'ear2': 'right_ear', 'rear': 'right_ear', 'rearring': 'right_ear',
         'left_ring': 'left_ring', 'ring1': 'left_ring', 'lring': 'left_ring', 'right_ring': 'right_ring', 'ring2': 'right_ring', 'rring': 'right_ring'}
ORDER = ['ammo', 'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist', 'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back']
WRITE = re.compile(r'''^(Idle(\.(TP|ACC|DT|PDT|PDL|SB|CRIT|MEVA))?|MEVA|Enmity|JA\.Provoke|Midcast\.Flash
    |OffenseMode(\.(TP|ACC|ATK|DT|PDT|PDL|CRIT|MEVA|SB|AoE))?|Step|Waltz
    |Precast\.(FastCast|Cure|Enhancing|Healing|BlueMagic|RA)
    |Midcast(\.(Cure|Curaga|Cura|SIRD|Enhancing|Enhancing\.Skill|Regen|Phalanx|Temper\ II|Enfeebling|Enfeebling\.(MACC|Potency|Duration|Drain|Aspir)|Dark|Dark\.(MACC|Absorb|Enhancing)
        |Divine|Diaga|Nuke|Burst|RA|RA\.ACC|Summon|MAB|BlueMagic\.(ACC|Healing|Nuke|Skill)))?|SIRD
    |QuickDraw\.(DMG|ACC)|WS(\.(ACC|PDL|WSD|CRIT|MAB|MEVA))?)$''', re.X)


def end_of(text, at):
    """Where the bracket that opens at `at` closes, past strings and comments."""
    depth = 0
    while at < len(text):
        c = text[at]
        if c in '"\'':
            at += 1
            while text[at] != c:
                at += 2 if text[at] == '\\' else 1
        elif text.startswith('--', at):
            at = text.find('\n', at)
        elif c in '({[':
            depth += 1
        elif c in ')}]':
            depth -= 1
            if not depth:
                return at
        at += 1
    raise ValueError('a bracket does not close')


def entries(body):
    """The fields of a table with the comment behind each: [(key, text, comment)]"""
    out, start, at = [], 0, 0
    while at <= len(body):
        c = body[at] if at < len(body) else ','
        if at < len(body) and c in '"\'':
            at += 1
            while body[at] != c:
                at += 2 if body[at] == '\\' else 1
        elif body.startswith('--', at):
            stop = body.find('\n', at)
            stop = len(body) if stop < 0 else stop
            body = body[:at] + ' ' * 0 + body[stop:]
            continue
        elif c in '({[':
            at = end_of(body, at)
        elif c in ',;' or at == len(body):
            field = body[start:at].strip()
            if field:
                m = re.match(r'(\w+)\s*=|\[\s*["\'](.+?)["\']\s*\]\s*=', field)
                out.append((m and (m[1] or m[2]), field))
            start = at + 1
        at += 1
    return out


def statements(text):
    """{path: [(start, end)]} of every  sets.A.B = ...  in the file"""
    out = {}
    for m in re.finditer(r'^[ \t]*(sets(?:\.\w+|\[\s*(?:"[^"\n]+"|\'(?:[^\'\\\n]|\\.)+\')\s*\])+)[ \t]*=[ \t]*(?=[\w{])', text, re.M):
        names = re.findall(r'\.(\w+)|\[\s*(?:"([^"\n]+)"|\'((?:[^\'\\\n]|\\.)+)\')\s*\]', m[1])
        out.setdefault('\0'.join(a or b or c.replace("\\'", "'") for a, b, c in names), []).append(m.end())
    return out


def quoted(s):
    return '"%s"' % s.replace('\\', '\\\\').replace('"', '\\"')


def as_field(g, rank):
    parts = ['name = ' + quoted(g['name'])]
    if g.get('augments'):
        parts.append('augments = { %s }' % ', '.join(quoted(a) for a in g['augments']))
    if g.get('bag'):
        parts.append('bag = ' + quoted(g['bag']))
    if rank:
        parts.append('priority = %d' % rank)
    return quoted(g['name']) if len(parts) == 1 else '{ %s }' % ', '.join(parts)


def rewrite(path, rows, say, owned):
    with open(path, encoding='utf-8', newline='') as f:
        text = f.read()
    crlf, text = '\r\n' in text, text.replace('\r\n', '\n')
    where, edits = statements(text), []

    def wanted(row, s):
        name, raw = s['name'], s.get('raw') if isinstance(s.get('raw'), dict) else {}
        named_ws = s['path'][0] == 'WS' and len(s['path']) == 2 and row['label'] == s['path'][1]
        if not (WRITE.match(name) or named_ws) or sum(1 for k in raw if k in ORDER and k != 'ammo') < 8:
            return False
        less = min(row.get('pdt') or 0, 50) > (s.get('was_pdt') or 0) + .5 or min(row.get('mdt') or 0, 50) > (s.get('was_mdt') or 0) + .5
        return (s.get('gain') or 0) >= 2 or less

    for row in rows:
        chosen = {'\0'.join(s['path']) for s in row['sets'] if wanted(row, s)}
        for s in row['sets']:
            name = s['name']
            raw = s.get('raw') if isinstance(s.get('raw'), dict) else {}
            if not wanted(row, s):
                continue
            found = where.get('\0'.join(s['path']), [])
            if len(found) != 1:
                say('%s: written %d times in the file, left alone' % (name, len(found)))
                continue
            at = found[0]
            if text.startswith('set_combine(', at):
                stop = end_of(text, at + 11) + 1
                table = next((i for i in range(at + 12, stop) if text[i] == '{'), -1)
                if table < 0 or text[end_of(text, table) + 1:stop].strip() != ')':
                    say('%s: not a plain set_combine, left alone' % name)
                    continue
                head, tail = text[at:table], ')'
                body = text[table + 1:end_of(text, table)]
            elif text[at] == '{':
                stop = end_of(text, at) + 1
                head, tail, body = '', '', text[at + 1:stop - 1]
            else:
                continue  # the same set as another one
            own = entries(body)
            keep = [f for k, f in own if k not in SLOTS]
            gear = {g['slot']: g for g in row['gear']}
            if raw.get('range') or raw.get('ranged'):
                gear.pop('ammo', None)  # an instrument or another ranged piece and ammo push each other out
            base = re.fullmatch(r'set_combine\((sets\S*),\s*', head)
            if base and next(iter(statements('\n' + base[1] + ' = {')), None) in chosen:  # it gets all this gear from the set it is made of
                if not any(k == 'goals' for k, _ in own):
                    keep.append('goals = %s.goals' % base[1])
                edits.append((at, stop, head + '{ %s }' % ', '.join(keep) + tail, name))
                continue
            if not any(k == 'goals' for k, _ in own):
                hoped = [(x, raw[x]) for x in ORDER if x in gear and isinstance(raw.get(x), (str, dict))]
                hoped = [(x, r if isinstance(r, dict) else {'name': r}) for x, r in hoped]
                hoped = ['%s = %s' % (x, as_field({'name': r['name'], 'augments': r.get('augments')}, None)) for x, r in hoped if r.get('name') and r['name'].lower() not in owned]
                if hoped:
                    keep.append('goals = { %s }' % ', '.join(hoped))
            keep += [f for k, f in own if k in SLOTS and SLOTS[k] not in gear]
            ranks = {}
            if 'priority' in json.dumps(raw):  # most HP first, so your HP doesn't dip in between
                rich = sorted((g for g in gear.values() if (g.get('hp') or 0) >= 50), key=lambda g: g['hp'])
                ranks = {g['slot']: i + 1 for i, g in enumerate(rich)}
            lines = ['{ --~ ' + row['total']]
            lines += ['\t\t%s,' % re.sub(r'\n\s*', '\n\t\t\t', f) for f in keep]
            lines += ['\t\t%s = %s,%s' % (x, as_field(gear[x], ranks.get(x)), ' --~ ' + gear[x]['stats'] if gear[x].get('stats') else '') for x in ORDER if x in gear]
            edits.append((at, stop, head + '\n'.join(lines) + '\n\t}' + tail, name))
    for at, stop, new, _ in sorted(edits, reverse=True):
        text = text[:at] + new + text[stop:]
    with open(path, 'w', encoding='utf-8', newline='') as f:
        f.write(text.replace('\n', '\r\n') if crlf else text)
    return [e[3] for e in edits]


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sys.stdout.reconfigure(errors='replace')
    data = best_sets.read_gear(sys.argv[1])
    names = best_sets.item_names()
    owned = {n for x in data['gear'] for n in names.get(x['id'], ())}
    root = os.path.realpath(tempfile.mkdtemp(prefix='autopilot_files_'))
    try:
        run.make_windower(root)
        for job in [j.upper() for j in sys.argv[2:]] or best_sets.JOBS:
            for j in best_sets.make(root, data, job)['jobs']:
                if j.get('problem'):
                    print('%s: %s' % (j['job'], j['problem']))
                    continue
                done = rewrite(os.path.join(REPO, 'gearswap', 'data', j['file']), j['rows'], lambda what: print('  %s %s' % (job, what)), owned)
                print('%s: %d sets written' % (j['job'], len(done)))
    finally:
        shutil.rmtree(root, ignore_errors=True)


if __name__ == '__main__':
    main()
