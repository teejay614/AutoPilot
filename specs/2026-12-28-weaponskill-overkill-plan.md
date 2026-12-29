# Weaponskill overkill log: the plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans, in one session.

**Goal:** Write down at what HP% each weaponskill was used and what a killing one wasted, and show the average on the Weaponskills page.

**Architecture:** `lib/overkill.lua` hears every action from `lib/landed.lua`, and the enemies' HP% from `lib/snapshot.lua`. The diary and the page ask it.

**Tech Stack:** Lua 5.1, plain JavaScript in `docs/index.html`, tests in `tests/`.

**Spec:** `specs/2026-12-28-weaponskill-overkill-design.md`. Only the log. Nothing here changes what AutoPilot does in a fight.

## Global Constraints

- `CLAUDE.md` applies: no new top-level locals in `AutoPilot.lua`, no globals, plain English, lines under about 160 characters.
- HP left is always called "about". No number is shown when it can't be worked out.
- Never touch the live folder's `profiles/` or `data/`.

## Review Focus

- Jump comes in as category 3 with the number of Gale Axe: not counted, and no HP% in its diary line.
- The enemy's HP% can lag behind a hit: a lag must not throw away the damage seen so far.
- Others began the fight before you saw it: count from the HP% it had then.
- The diary and the addon hear about a death in either order: same answer.
- A damaged `data/NAME_overkill.json`, or none: it starts empty and nothing stops.

## Task 1: The module

**Files:** create `lib/overkill.lua`, `tests/test_overkill.lua`. Change `lib/landed.lua` (`landed.action`), `lib/snapshot.lua` (end of `take`), `lib/diary.lua` (make `outcome` reachable),
`AutoPilot.lua` (death, zoning, logout, unload, beside the same calls to `lasts`; `GET /overkill`), `lib/view.lua` (feature `overkill`).

**Produces:**
- `overkill.look(s)`: each snapshot. Keeps the HP% of the target and the enemies around.
- `overkill.seen(a, me_id)`: each action event, before anything else can return.
- `overkill.hpp(id)`: the HP% at the last look, or nil.
- `overkill.left(id)`: about how much HP it has left, or nil. From this fight once it lost 20% or more, or else from the middle of the last 5 kills of its kind.
- `overkill.is_ws(a)`: whether an action is a weaponskill that ended. Category 3, and not one that `diary.is_ability` knows as a Jump.
- `overkill.died(id)`: call it as often as you like. Returns `{name, left, wasted}` if your weaponskill killed it and the HP is known, or nil.
- `overkill.state()`: `{count, hpp, kills, wasted}`. `hpp` is the average, `wasted` a % of the damage of the killing ones, nil without any.
- `overkill.clear()`, `overkill.save()`.

- [ ] Tests, each failing first: the average of two at 80% and 20% is 50; 7,000 damage took it to 30%, then a 10,000 weaponskill kills, so left is 3,000 and wasted 7,000;
  a trust's damage counts; one you met at 50%; a one-shot is unknown the first time and known after a slower kill; a hit after the weaponskill means that one killed it;
  Jump is left out; HP% that lags keeps the damage; only the last 50 count; it survives a restart; a damaged file.
- [ ] Write the module until `python tests/run.py overkill landed lasts snapshot` passes. Commit.

## Task 2: The diary

**Files:** `lib/diary.lua`, `tests/test_diary.lua`, `tests/runs.js` if the page's reading of a kill line changes.

- [ ] Tests: `Used Savage Blade on Apex Toad at 30% HP: 10,000 damage`, and at the end of the kill line
  `. It had about 3,000 HP left before Savage Blade, 7,000 wasted`. Without a known HP, or with nothing wasted, the kill line is as it was. Jump gets no HP%.
- [ ] Write it until `python tests/run.py diary` passes. Commit.

## Task 3: The page and the README

**Files:** `docs/index.html` (a card `overkill-card` on `panel-ws`, `loadOverkill`, `drawOverkill`, `NEEDS_GAME`, one line in `NEWS`), `README.md` (Diary, the weaponskill part, the list of files in `lib/`).

- [ ] The card is titled "Your last 50 weaponskills" (the real count when there are fewer) with the text from the design, or "Nothing yet. It fills up as you play."
- [ ] `python tests/page.py` passes, and the card is looked at in a browser with sample numbers. Commit.

## Task 4: Ship

- [ ] Review the whole branch, merge `origin/main`, open the pull request, read the CI result.
- [ ] Bring the live folder level with `main`, with the owner's changes kept.
