# Automatic area weaponskills: the design

Status: approved by the owner on 28 December 2026.

## What it is for

The owner had six enemies on them in Rala Waterways and expected AutoPilot to use an area weaponskill by itself. It can, but it was switched off.
They want it to happen without switching anything on, and only when it is better than their usual weaponskill.

## What the logs show

WAR/DRG with a sword, 28 December 2026, 22:15 to 22:17. Five Pewter Diremites and a Flavescent Slime. HP is an estimate, about 9,000 to 9,500 each.

- AutoPilot's two Savage Blades showed 80,551 damage. The enemies had only about 8,000 left to lose.
- The two Circle Blades, most likely pressed by hand, showed 26,220. About 25,000 of that counted.
- On an Ironhide Matamata, which has far more HP, Savage Blade did about 18,000 and all but the last counted.
  Circle Blade does about 3,700 to each enemy, so on three of those Savage Blade would win.

## Approaches

1. **On by itself, only when better.** Picked by the owner. It compares the two weaponskills. It needs numbers from the weaponskill overkill work first.
2. On by itself, always from 3 enemies. Quick to build, but slower on tough groups.
3. Stay off, and say once that it is there. The smallest change, but the player still has to switch it on.

## How it chooses

When enough enemies are close, it adds up what each weaponskill would really take off:

- **Area:** what it does to one enemy, for each enemy it would hit, but never more than that enemy has left.
- **Usual:** what it does to your target, but never more than your target has left.

The higher one is used. If they are the same, it is the usual one.

| Fight | Circle Blade | Savage Blade | It uses |
|---|---|---|---|
| 4 Diremites, 9,000 HP each | 4 x 3,700 = 14,800 | 9,000 | Circle Blade |
| 3 tough ones, 100,000 HP each | 3 x 3,700 = 11,100 | 18,000 | Savage Blade |
| 2 Diremites, the target at 50% (if you set it to 2) | 2 x 3,700 = 7,400 | 4,500 | Circle Blade |

Where the numbers come from:

- **What a weaponskill does:** the middle one of its last 5 on that kind of enemy, or on any enemy if it is new. Each enemy an area one hits counts as one.
- **HP left:** worked out in the fight, from the damage done and how far the HP% dropped. For one that was barely touched, it takes the full HP of others with the same name, from this fight or earlier kills.
  A tough one hardly loses any %, so there the damage so far can show that it has more HP than a weaponskill does.
- **When a number is missing, it goes by how many enemies there are.** So it uses the area one from 3 enemies until it knows better, which is also how it learns.

## What you see

It is on by itself, also in profiles where it is off now. A saved "off" can't be told from never having touched it.
The first time it uses one, it says once in chat:

```
Several enemies on you: Circle Blade hits them all. //ap area off to stop that
```

After that, off stays off, for each job as now. The box says why it chose:

```
Circle Blade: 4 enemies, about 14,800 against 9,000
Savage Blade: 3 enemies, but about 18,000 against 11,100
Circle Blade: 4 enemies close, nobody asleep          (no numbers yet)
```

The Weaponskills page keeps its switch, its number and its choice of weaponskill. Its text says that it compares. No new settings.
The number stays 3 and now means "from this many, compare them". Setting it to 2 makes sense now.

## What stays the same

- Nobody close by may be asleep, nobody may be casting sleep, and no enemy that isn't in the fight may be close.
- A skillchain under way is finished first. Sneak Attack and Trick Attack keep the usual weaponskill.
- Enemies count when they hit you or your party, or when your side has claimed them, and only when close enough to your target to be hit.
- Weapons without an area weaponskill, like an axe, change nothing.

## Not in this

- Changing weapon for it. That loses TP.
- Spells and job abilities that hit a group.
- Moving so that more enemies are in reach.

## Together with weaponskill overkill

- **Its first pull request, the log, comes before this.** It brings the HP left and what each weaponskill does. This reads them and keeps no numbers of its own.
- Its log is merged, without what each weaponskill does, so this adds that to `lib/overkill.lua`.
- This needs three things from it: every enemy an area weaponskill hit is remembered, not only the first. The middle of the last 5 can be asked for, as well as the lowest.
  And the full HP learned for a name can be asked for.
- Its setting, "Save TP on nearly dead enemies", can come before or after. The area choice is made first. Saving TP is only asked when the weaponskill is for one enemy.
- If the owner drops the overkill idea, this brings those numbers itself, and is a bigger piece of work.

## How it is built

- `lib/area.lua`: `area.choose` does the safety checks as now, then compares. It asks `lib/overkill.lua` for the numbers, and never calls the game.
- The usual weaponskill is the one `brain.plan` was going to use next.
- A profile's `area` gets a mark that it was saved after this change. Without the mark, `on` becomes true once. The page's `areaSet` does the same.
- Whether the chat line was said is kept in the settings.
- Tests in `tests/test_area.lua`: each row of the table, missing numbers, old profiles, off staying off, and every safety rule with it on by itself.
- One pull request, with the README's part on area weaponskills.

## What only the game can show

- Whether Circle Blade really does about the same to each enemy, and on other kinds.
- How good the HP estimate is with several enemies and trusts.
- Whether groups die faster. The diary's kill times will show it.
