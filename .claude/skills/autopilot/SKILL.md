---
name: autopilot
description: Work on AutoPilot, the owner's Windower addon for FFXI. Use for "/autopilot <anything>": a new idea or change, a problem in game (often with a screenshot), GearSwap or another built-in part that stopped working, or "look at my logs and see what you could build".
argument-hint: "<idea, problem, or 'look at my logs'>"
---

# /autopilot

The owner types `/autopilot` and then what they want, in their own words. First decide which of the four kinds below it is,
say in one line which you took it as, and follow that part. If it fits none, treat it as an idea.

Before any of them:

1. Read `CLAUDE.md` in the AutoPilot folder. Its rules (where to work, tests, how the code is built, writing) apply to all of this.
2. Find the AutoPilot folder: `C:\Games\Windower\addons\AutoPilot` on this PC. If it isn't there, ask where Windower is.
3. `git fetch` first: the owner works from two PCs, and the other one may have changed `main`.
4. Say what you are doing in plain, short sentences. The owner is a player, not a programmer.

## 1. An idea: "I want it to do ..."

1. Say back in a sentence or two what a player would see when it's done, and ask only what you truly can't work out
   (which job, which situation). Look for it in the README and the code first: it may be there already, or half there.
2. Look at how the nearest thing is built (`CLAUDE.md`, "Adding something") and build it the same way, in a worktree from `origin/main`:
   `git worktree add ../../AutoPilot-wt/NAME -b NAME origin/main`.
3. Add or change a test with it, and the README if a player can see it.
4. Commit, push, and open the pull request. Tests run on GitHub, and an owner's pull request merges by itself when they pass,
   so tell the owner it's on its way and what to try in game once it has merged and the live folder has pulled `main`.
5. If an idea is big, split it into pull requests a player would notice one at a time, and say which comes first.

## 2. "Look at my logs and see what you could build"

The logs are the owner's own play, on this PC. They are in `data/` in the AutoPilot folder. Read them, don't change them.

| File | What it holds |
| --- | --- |
| `debuffs.tsv` | each debuff landing and ending: expected and real seconds, who cast it, the job |
| `heals.tsv` | cures, raises and deaths: HP before, healed, overheal, MP left, the job |
| `party.tsv` | what everyone in the party and alliance did, with trusts and pets: cures, debuffs removed, raises, damage, damage taken and deaths, with who, their job, level and master level, target and amount. Swings are added up per minute. The owner's own cures and damage are only in `heals.tsv` and `damage/`. With two of their characters in the game, count the lines of one `seen by`. It has names of other players: never commit or post it. `enemy id` is the same number here, in the damage log, `enemy_moves.tsv` and `debuffs.tsv` (from 2027-01-01, older lines have none), so lines can be matched by it. `lib/partylog.lua` explains it |
| `my_party_chat.tsv` | what the owner said in party chat, and what AutoPilot posted there (`by`), once `//ap chatlog on` is set. Good for wording the posts the way they do. Never commit it. `lib/saylog.lua` explains it |
| `damage/NAME_DATE.tsv` | the damage done to enemies, a file for each day: what it was, hits, misses, damage, TP, kill, buffs, effects on the enemy, and `outfit`, the id of what was worn. `lib/damagelog.lua` explains each column at the top |
| `damage/NAME_outfits.tsv` | each outfit by its id: one column for each slot, with augments. Look an `outfit` of the damage log up here. Earlier ones may be in `.old` |
| `damage/NAME_totals.tsv` | the averages the page shows: job, kind, what, outfit, set, last used, then uses, hits, misses, crits, damage, lines, sum of damage squared / uses, TP added up, lines with TP. The first line is how far the log was read. Weaponskills that were absorbed or had no effect are not in it |
| `damage/NAME_gear.tsv` | each gear change: what was asked for, how long until it was on, what did not go on and what stayed instead, and slots the fighting set has nothing for |
| `moves.tsv` | enemy moves seen, by enemy |
| `enemy_moves.tsv` | each enemy move that reached you or was stopped: damage, max HP, debuffs it gave, buffs it took, what stopped it. `lib/movelog.lua` explains it |
| `price_history_*.tsv`, `shop_prices.tsv` | auction house and shop prices (server Asura) |
| `quest_log.json`, `*_fishing.json`, `besieged.json`, `assaults.json` | what was done, caught or joined |
| `findall/*.lua` | what each character owns |

Look for what the owner keeps doing by hand, or what AutoPilot gets wrong, for example:

- countdowns that are often wrong (`wore off` rows only: `died`, `cast again` and `replaced` ended early);
- a lot of overheal, or deaths with MP still to spare;
- enemy moves that keep coming with no answer in `react`;
- gear sets that do less than another one, from the damage log. Compare only lines of the same weaponskill with alike enemies, TP, `buffs` and `on enemy`,
  count uses with `place` 1 only, and take `over` off the damage of a kill if you want what it really did;
- items worth selling or buying, from the prices.

Then give the owner a short list, best first: for each, what you saw (with numbers and dates), what you'd build, and how big it is.
Don't build anything until the owner picks one. Then it's an idea (part 1).

## 3. A problem: "this is wrong", often with a screenshot

1. Look at the screenshot properly. Note the job, the zone, any red error text in chat or the console, and what AutoPilot's box says it is doing and why.
   If there is no screenshot and you need one, Windower's are in `C:\Games\Windower\screenshots`, newest last.
2. A Lua error names the file and line: start there. If there is no error, find the decision in `lib/brain.lua` or the module it asks,
   and the reason text the box showed, which you can search for.
3. Check whether `main` on GitHub already has a fix (the other PC may have made one), and whether the live folder is behind it.
4. Say in plain words what went wrong and why, before fixing it.
5. Fix it in a worktree, with a test in `tests/` that builds the same situation in the pretend game and failed before the fix.
   Then as in part 1, from step 4.
6. If it is something the owner set (a profile, a setting) and not the code, say so and how to change it, and don't open a pull request.

## 4. GearSwap stopped working

GearSwap is built into AutoPilot: `lib/gearswap.lua` runs the copy in `gearswap/engine` (Byrth's, brought in by `tools/upstream.py`),
with the owner's job files in `gearswap/data`. The separate GearSwap addon was moved to `addons-old`. Go through these in order and stop at the first that explains it:

1. **Is it switched on?** `settings.gearswap` in `data/settings.xml` and `gearswap` in `data/switches.xml`, for that character.
   `//ap gearswap on` turns it on. It turns itself off if it finds the owner's own GearSwap files for that character (`gearswap.own`).
2. **Did it start?** `lib/gearswap.lua` keeps a `problem` when it can't start, and says it in chat. Ask for the chat line, or a screenshot.
3. **Is the separate addon loaded as well?** Look in `C:\Games\Windower\scripts\init.txt` and `settings.xml` for a `lua load gearswap`,
   and in `addons` for a `GearSwap` folder. Two GearSwaps fight over `//gs`.
4. **The job file.** Does `gearswap/data/JOB.lua` (or `NAME_JOB.lua`) exist for the job they were on, and does it load? A syntax check of that one file is fine.
5. **Did something change?** `git log -- gearswap lib/gearswap.lua` on `main`, for a recent pull request or a weekly upstream update that touched it.
6. **Something AutoPilot sent.** It sends `gs disable` while fishing and `gs c autobuff OFF` while it buffs. A `gs disable` that was never undone
   leaves those slots stuck: `//gs enable all` in game tells you if that's it.

Tell the owner what you found and what to type to get going again now, then fix the cause as in part 3.
