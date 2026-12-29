# Automatic area weaponskills: the plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans, in one session.

**Goal:** With enough enemies close, use the area weaponskill by itself, and only when it takes more HP off them than the usual one.

**Architecture:** `lib/overkill.lua` also remembers what each weaponskill does to each enemy, and answers how much of it an enemy would really lose.
`lib/area.lua` keeps its safety checks and then compares the two with those answers.

**Tech Stack:** Lua 5.1, plain JavaScript in `docs/index.html`, tests in `tests/`.

**Spec:** `specs/2026-12-28-automatic-area-weaponskills-design.md`

## Global Constraints

- `CLAUDE.md` applies: no new top-level locals in `AutoPilot.lua`, no globals, plain English, lines under about 160 characters.
- The safety checks come before the comparison and don't change.
- A missing number means: go by how many enemies there are.
- Never touch the live folder's `profiles/` or `data/`.

## Review Focus

- A tough enemy loses only a few % in a long fight, so its HP is never "known": it must still not get area weaponskills all the time.
- Someone types `//ap area off`, then changes the number or saves from the page: it stays off.
- A `data/NAME_overkill.json` from before this, or a damaged one: it loads, without the new numbers.
- An area weaponskill misses some of them: a miss counts as 0, and one miss doesn't change the middle.
- No usual weaponskill at all: it uses the area one, as before.

## Task 1: What a weaponskill does

**Files:** `lib/overkill.lua`, `tests/test_overkill.lua`.

**Produces:**
- `overkill.does(ws, enemy)`: the middle of its last 5 on that kind of enemy, or on any enemy, or nil. Skillchain damage is left out.
- `overkill.takes(id, name, damage)`: how much of that damage this enemy would really lose, or nil if nothing says so.
  It goes by the HP left, from this fight, from kills of its kind, or from another one of its kind in this fight.
  Without those, damage so far can still show that it has more HP than the weaponskill does. Then it loses all of it.

- [ ] Tests: 100, 900, 200, 300, 250 gives 250; a new kind of enemy gets the middle on any; an area one with 3 targets remembers three;
  9,000 HP at 50% takes 4,500 of 18,000; one that was barely hit goes by another of its name; 18,000 took off 12% so it takes all 18,000; nothing known is nil;
  all of it is there after a restart; a damaged file.
- [ ] Write it until `python tests/run.py overkill` passes. Commit.

## Task 2: The choice

**Files:** `lib/area.lua` (`area.settings`, `area.command`, `area.choose`), `tests/test_area.lua`.

**Consumes:** `overkill.does`, `overkill.takes`.
**Produces:** `area.settings(raw)` returns `{on, count, pick, auto = true}`. Without `auto` in `raw`, `on` is true.

- [ ] Tests: each row of the table in the design, with the text in the box; a tie keeps the usual one; missing numbers go by the count;
  a profile saved with `on = false` and no `auto` is on; off stays off after the number changes and a reload; a sleeping enemy still stops it when it would win.
- [ ] Write it until `python tests/run.py area` passes. Commit.

## Task 3: Saying it once

**Files:** `AutoPilot.lua` (setting `area_told`, where an action is carried out), `tests/test_area.lua`.

- [ ] Test: the first one says `Several enemies on you: Fell Cleave hits them all. //ap area off to stop that`, and the second says nothing.
- [ ] Write it, and check that `AutoPilot.lua` still compiles. Commit.

## Task 4: The page and the README

**Files:** `docs/index.html` (`areaSet`, the text of `area-card` and `area-note`, one line in `NEWS`), `tests/page.py` if it checks `areaSet`, `README.md` (Area weaponskills).

- [ ] `python tests/page.py` passes, and the card is looked at in a browser. Commit.

## Task 5: Ship

- [ ] Run the test files that have several enemies in them, have the whole branch reviewed, merge `origin/main`, open the pull request, read the CI result.
- [ ] Bring the live folder level with `main`, with the owner's changes kept.
