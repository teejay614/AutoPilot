# Weaponskill overkill: the design

Status: waiting for the owner's approval.

## What it is for

The owner saw weaponskills kill enemies that were nearly dead. That spends all the TP on something a few normal hits would finish.
They like numbers on how they fight, so they want the overkill written down, and a setting for the enemy's HP% to stop it.

With the TP saved, the next enemy gets a weaponskill early, when it still has a lot of HP. That is where the time is won.

## What the logs show

31 Matamata and Hoary Craklaw that died to a weaponskill, 26 to 28 December 2026. HP is an estimate from the total damage that killed them.

- Nearly all were overkill. A Sinewy Matamata has about 9,000 HP, and one Savage Blade did 35,217. So the game reports the whole hit, not only what was left.
- Only about 29% of that damage was needed.
- 7 of the 31 had under 25% HP left. In the first 9 Savage Blade kills on 28 December it was 4, at about 10%, 12%, 13% and 22%.
- Those 9 split in two: 5 at over 90% HP, which mostly took 0 to 7 seconds, and those 4, which took 15 to 27.

One weaponskill kills these from full HP, so some waste is normal. Using one early on a full enemy is good, even if the log calls it overkill.

## Approaches

1. One number for every enemy. Simple, but the last 30% of a big NM is a lot of HP, and those fights would get slower.
2. **The same number, only on small enemies.** Picked by the owner: "Small enemies only".
3. Automatic, with no number. It is harder to see why it waits, and the owner asked for a number.

The owner picked the approach only. Everything below is a proposal until they approve it.

## The setting

On the Weaponskills page, off until you switch it on, and kept in each profile:

```
Save TP on nearly dead enemies                      [off]
Below this HP %  [30]
Only when one weaponskill would kill what is left. Normal hits finish it,
and your TP is ready for the next one.
```

In game: `//ap ws save 30` switches it on at 30%, and `//ap ws save off` switches it off.

**Why 30:** all 7 wasteful kills were under 25%, so 30 leaves a little room. On a Matamata, the last 30% is about 2,700 HP, a few seconds of normal hits.

## What counts as a small enemy

There is no list, and no limit on its full HP. An enemy counts as small when **one of your weaponskills would kill what it has left**. For example:

| Enemy | HP left | Your weaponskill does | What happens |
|---|---|---|---|
| Matamata, 9,000 HP | 20%, about 1,800 | 16,000 | Saved, normal hits finish it |
| Matamata, 9,000 HP | 60%, about 5,400 | 16,000 | Used, as it is above 30% |
| NM, 130,000 HP | 25%, about 32,000 | 7,000 | Used |
| The same NM | 4%, about 5,200 | 7,000 | Saved |

- **HP left:** worked out in the fight itself, from the damage everyone did and how far the HP% dropped. Trusts and party members count.
  This is better than learning it from earlier kills: it works on the first one you meet, and on ones of another level.
- **What your weaponskill does:** the lowest of its last 5 on this kind of enemy, or on any enemy if it is new. The lowest, so it only waits when the kill is nearly sure.
- **When it can't tell, it does not wait.** That is when the enemy lost less than 20% HP since you first saw it, or you haven't used that weaponskill yet.

## When it does not wait

- A skillchain under way is still finished. Starting a new one does wait.
- An area weaponskill on a group is still used.
- If the enemy's HP hasn't dropped for 10 seconds, it stops waiting. So it can't get stuck when you keep missing.
- Weaponskills you use yourself always work.

Abilities that go right before a weaponskill, like Warrior's Charge, wait with it. The status line says why: `Saving TP: Sinewy Matamata has 12% HP left`.

## The log

Every weaponskill in the diary says how much HP the enemy had. A kill by a weaponskill also says what was wasted:

```
Used Savage Blade on Sinewy Matamata at 10% HP: 35,217 damage
Defeated Sinewy Matamata in 21 s. You: 43,289 damage, ... Savage Blade had about 900 HP left to do, 34,300 wasted
```

- Wasted is the damage of the killing weaponskill, with its skillchain if it closed one, minus the HP that was left.
- If it died from full HP, there was no damage to work from. Then it uses the HP learned from earlier kills of that enemy. If there were none, it leaves the waste out.
- The HP is always called "about". Poison and other damage over time isn't seen, which makes the estimate a little low.

On the Weaponskills page, under the setting, your own numbers. They are there with the setting on or off:

```
Your last 50 weaponskills
Used at 61% HP on average. 31 of them killed, and about 71% of the damage of those was more than needed.
```

This is how I read "average": the setting is a limit, and the page shows the average you get. It counts the ones you use yourself too.

It is kept in `data/NAME_overkill.json`, so it is still there after a reload and with the diary off.

## Buffs

Nothing new, because the settings are there already. Under Edit on the Abilities page, each job ability has "Not on enemies below HP %" and "Only on enemies that last".
The owner's WAR profiles use neither. For Berserk, Aggressor, Warcry and Blood Rage, 15 seconds is a good start.
Buff spells are left alone: they mostly outlast one enemy.

## Not in this

- No changes to the TP your weaponskills go at.
- No choosing another weaponskill for a small enemy.
- No average to aim for. It can't choose the HP% an enemy has when your TP is ready.

## How it is built

- A new module, `lib/overkill.lua`, holds what was seen of each fight, the learned numbers and the page's numbers. `lib/landed.lua` tells it what happens in battle, and `lib/snapshot.lua` the enemy's HP%.
- The HP% of a weaponskill is the one from just before it landed.
- `lib/brain.lua` asks it whether to wait, in the part that picks weaponskills, before the abilities that go with one. It gets `now` and the snapshot, and never calls the game.
- The setting is `ws.save = {on, hpp}` in the profile, off and 30 when missing.
- The diary keeps its columns, as the Diary page reads them.

It ships in two pull requests, each with its tests and its part of the README:

1. The log and the average. Nothing about your fights changes, and it shows how things are before the setting.
2. The setting.

## What only the game can show

- Whether the HP% read just before the hit is the right one, or a moment old.
- How close the HP estimate is with trusts and a party.
- Whether 30% feels right. The average, and the time each kill takes, will show it.
