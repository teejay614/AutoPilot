# NMs on the Zone page: the design

Status: approved by the owner on 28 December 2026. They picked approach 2: "List plus right now", with timers and what they still miss.

## What it is for

Seeing at a glance which NMs your zone has, whether it is worth going to one now, and what you still need from it.
The page has the list already, but it is called Bosses, comes after Fish, and says nothing about right now.

## Approaches

1. Only the list: call it NMs and put it first. Quick, but no timers.
2. **The list, plus what is happening now (picked).** It answers "is it worth going there now?".
3. A hunt planner, with other zones, keys and where to go next. The box in game and `//hunt` show most of that already.

## What you see

```
NMs  2
 Stoneskin Slime                          back in about 6:10
   Where: D-8/D-9
   You still miss: Caligo Boots
   You last killed it today at 21:38
 Resilient Slug                         kill the placeholder
   Where: L-6/L-7
   Placeholder: New Moon Bats
   You still miss: Rayless Socks, Celestite (Inhibit)
```

- **Bosses is called NMs, and is the first section.** What each row shows now stays: family, whether it attacks you, and its drops.
- **The 24 Adoulin NMs of the hunt helper** get its words, the same as in the box in game: `here, 23 yalms NE`, `back in about 6:10`, `any time now`,
  `kill the placeholder` and the others. With its colours too: green is near, yellow is due, grey can wait.
- **What you miss** from those 24, or `You have everything it gives`. The timer still shows then, unlike in the box.
- **NMs of any other zone** say `near you, 23 yalms` when one is within about 50 yalms, and nothing when it isn't.
- **When you last killed it**, for every NM: `You last killed it today at 21:38`, or the date. Only kills by you or your party since this version, as the time of a kill was not kept before.
- It changes by itself while the page is open, about once a second. What you folded stays folded, and the page doesn't jump.
- If the wiki can't be read, or leaves one out, the hunt helper's NMs of that zone are still listed, with their name and place.

## When something is off

| What | What the page says |
|---|---|
| The hunt helper is off, in one of its 13 zones | The list, kills and `near you` stay. One line: `Hunt helper is off, so there are no timers here. Switch it on under World in Config.` |
| World is off | The Zone page isn't in the menu, as now. Nothing here is asked of the game |
| Your bags are still loading, just after you zone | The timers show. What you miss comes a moment later |
| The addon in game is older than the page | The list only |
| The page is open without the game | As now: type `//ap ui` in game |

## What it can't do

- Know that an NM is up until you are within about 50 yalms. With nothing near it never says that one isn't there.
- See someone else kill it while you are away. The timer is then wrong.

## Not part of this

Timers from other zones, your keys, buttons that move or target, and guessing which other enemies are NMs from the game's files.

It has failed if it makes a guess look certain, or says something else than the box in game.

## For the builder

- `lib/hunt.lua` gets one function that returns the NMs of your zone as plain rows, from `hunt.status` and `hunt.missing`. No second set of rules.
- `displays/hunt/hunt.lua` hands that out as `d.env` does for Limbus, and one new route in `AutoPilot.lua` passes it on, with the last kills from `lib/met.lua`.
  No new top-level locals. `features` gets a word for it, so the page knows an older addon.
- The page asks only while the Zone page is open, and changes only those lines, as `drawZoneFish` does.
- What you folded under Bosses counts for NMs.
- Tests: `tests/test_hunt.lua`, the web test, `tests/zone.js` and `tests/folds.js`. README in the same commit. One pull request.
