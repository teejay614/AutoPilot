"""What one point of a stat is worth, for the weights in gearswap/data/BestInSlot-Data.lua.

    python tools/weights.py

It works out the damage per second of a plain fight (hit until 1000 TP, weapon skill, again), adds a little of one stat, and
looks at how much that changed. The gear you hit in and the gear for the weapon skill are looked at apart. The formulas are the ones on BG Wiki
(PDIF, Hit_Rate, TP, Attack_Speed, Critical_Hit_Rate, Physical_Damage_Limit). The fighter is made up: the weights move a bit with
your buffs, weapon and target, so don't read more into them than one digit.
"""


def base_tp(delay):
    for top, start, base, slope in ((180, 180, 61, 63), (540, 180, 61, 88), (630, 540, 149, 20), (720, 630, 154, 28), (900, 720, 161, 24)):
        if delay <= top:
            return base + (delay - start) * slope / 360
    return 173 + (delay - 900) * 28 / 360


def qratio(w):
    """The average of the lowest and the highest pDIF for this ratio, before the cap."""
    high = w + .5 if w < .5 else 1 if w < .7 else w + .3 if w < 1.2 else 1.25 * w if w < 1.5 else w + .375
    low = 0 if w < .38 else 1176 / 1024 * w - 448 / 1024 if w < 1.25 else 1 if w < 1.51 else 1176 / 1024 * w - 755 / 1024 if w < 2.44 else w - .375
    return (high + low) / 2


def pdif(ratio, cap, pdl, crit):
    cap = cap * (1 + pdl / 100)
    crit = min(crit, 100) / 100
    return (1 - crit) * min(qratio(ratio), cap) + crit * min(qratio(ratio + 1), cap + 1)


# hands: how many weapons. cap: the pDIF cap of the weapon. ftp, extra: of the weapon skill, and its hits after the first (they multi-attack too).
WEAPONS = {
    'one-handed, two weapons': dict(hands=2, damage=175, delay=236, cap=3.25, ftp=10.5, wsc=250),
    'two-handed': dict(hands=1, damage=330, delay=480, cap=3.75, ftp=4.2, wsc=230),
}
BASE = dict(stp=45, da=25, ta=15, qa=1, crit=20, att=0, acc=0, pdl=10, wsd=30, critdmg=10, haste=25, str=0, dex=0)


def dps(weapon, tp, ws, attack, hit, magic_haste, crits):
    """tp, ws: the stats of the gear you hit in, and of the gear for the weapon skill. attack: what you have, against 1300 defense.
    hit: hit rate in % before gear. crits: does the weapon skill crit."""
    def swings(s):
        da, ta, qa = s['da'] / 100, s['ta'] / 100, s['qa'] / 100
        return 1 + 3 * qa + (1 - qa) * (2 * ta + (1 - ta) * da)

    def rate(s, more=0):
        return min(99, hit + more + (s['acc'] + .75 * s['dex']) / 2) / 100

    def ratio(s):
        return (attack + s['att'] + s['str']) / 1300

    def crit(s):
        return s['crit'] + s['dex'] * .1

    def bonus(s, chance):  # critical hit damage only counts for the part that crits
        chance = min(chance, 100) / 100
        return 1 + chance * s['critdmg'] / 100

    both = weapon['hands'] == 2
    delay = weapon['delay'] * max(.2, 1 - (min(tp['haste'], 25) + magic_haste) / 100 - (.15 if both else 0))
    tp_hit = base_tp(weapon['delay']) * (1 + tp['stp'] / 100)
    white = (weapon['damage'] + tp['str'] / 4) * pdif(ratio(tp), weapon['cap'], tp['pdl'], crit(tp)) * bonus(tp, crit(tp))
    per_round = swings(tp) * rate(tp) * weapon['hands']
    rounds = max(1, (1000 - 1.5 * tp_hit) / (tp_hit * per_round) + .5)  # the weapon skill gives TP too, and the last round goes over
    chance = crit(ws) if crits else 0
    skill = (weapon['damage'] + ws['str'] / 4 + weapon['wsc'] + .5 * ws['str']) * pdif(ratio(ws), weapon['cap'], ws['pdl'], chance) * bonus(ws, chance)
    ftp = 1.3 if crits else weapon['ftp']
    hits = (swings(ws) - 1 + (swings(ws) if both else 0) + (2 if crits else 0)) * rate(ws)
    skill *= ftp * (1 + ws['wsd'] / 100) * rate(ws, 50) + hits * (ftp if crits else 1)
    return (rounds * per_round * white + skill) / (rounds * delay * weapon['hands'] / 60 + 2)


FIGHTS = {
    'balanced': dict(attack=2900, hit=90, magic_haste=43),
    'missing a lot': dict(attack=2900, hit=70, magic_haste=43),
    'attack capped, hitting well': dict(attack=6000, hit=99, magic_haste=43),
}


def worth(weapon, fight, gear='tp', crits=False, base=BASE):
    """How many % more damage one more point of each stat gives, in the TP gear or in the weapon skill gear."""
    now = dps(weapon, base, base, crits=crits, **fight)
    out = {}
    for stat in base:
        step = -1 if stat == 'haste' else 1  # haste is at its cap
        more = dict(base)
        more[stat] += step
        sets = (more, base) if gear == 'tp' else (base, more)
        out[stat] = (dps(weapon, *sets, crits=crits, **fight) / now - 1) * 100 * step
    return out


if __name__ == '__main__':
    for gear, crits, unit in (('tp', False, 'stp'), ('ws', False, 'wsd'), ('ws', True, 'wsd')):
        for name, fight in FIGHTS.items():
            print('%s gear%s, %s. Compared to 1 %s' % (gear.upper(), ' for one that crits' if crits else '', name, unit))
            for kind, weapon in WEAPONS.items():
                w = worth(weapon, fight, gear, crits)
                print('  %-24s' % kind, '  '.join('%s %.2f' % (k, v / w[unit]) for k, v in w.items() if abs(v) > 1e-9))
