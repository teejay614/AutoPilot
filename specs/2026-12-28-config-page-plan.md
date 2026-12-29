# Config page: the plan

> **For agentic workers:** use superpowers:executing-plans and work through the tasks in order. Steps use checkboxes.

**Goal:** One page, and one command, to switch whole parts of AutoPilot on or off without losing any setting.

**Architecture:** `lib/parts.lua` holds the nine parts, the picks and the rules, and is the only place that knows them. Everything that acts asks it.
The choice is kept in `data/switches.xml` beside `show`. The page gets the parts as rows in its usual news, and changes them through one new address.

**Tech stack:** Lua 5.1 (Windower), one HTML page without libraries, tests with lupa and node.

**Spec:** `specs/2026-12-28-config-page-design.md`

## Rules for every task

- No new top-level locals in `AutoPilot.lua`: `parts` hangs on the `switches` table, as `switches.parts`.
- `lib/parts.lua` never calls `windower.*`.
- Never write a part into `settings.show`, `settings.gearswap` or `settings.callout`.
- Plain, short, British English in everything a player reads. Test files are run one at a time, a few side by side, never the whole suite.
- Two pull requests: tasks 1 to 5, then 6 and 7. The second opens after the first has merged.

## Decided while planning

- **Prices without the Shop prices box.** The helper that reads FFXIAH is loaded while any part is on. `parts.asks()` (Fishing, Crafting or Prices on) says whether it may ask the site,
  and `parts.runs('shopprices')` whether it may show its box and answer `//shop`. That gives the Diary and Gear pages the prices it already has when all three are off.
  Market trends and the Watch list still need Shop prices on, as today.
- **AutoRA and GearSwap** have switches of their own, so Fighting and Changing my gear get a Choose beside Open.
- **`//ap use fishing`** without on or off switches it on: that is what it says.
- `zone`, `lowhp`, `log`, `heallog`, `profile`, `export`, `import` and the main box belong to Settings, so they always work.

## What is most likely to bite

1. A damaged or half-written `<parts>` in `switches.xml`: everything it can't read is on (task 1).
2. Switching Fighting off in the middle of following, a route, a pact or a skill-up: all of it stops, and you stand still (task 2).
3. Another character of yours says "follow me" while Fighting is off here: nothing happens (task 2).
4. GearSwap's own messages (`//ap gs Normal,Auto`, `gsmodes`, `gsmore`) while the gear part is off: no line in chat (task 1).
5. Zoning: the page loses the game for a moment, and the pages of parts that are off must not flash back (task 4).

## Task 1: the parts

**Files:** create `lib/parts.lua`, `tests/test_parts.lua`; change `lib/help.lua`.

**Makes, for the other tasks:**

- `parts.LIST`: `{key, name, displays = {...}, commands = {...}}` in the order of the page. Keys: `fighting gear boxes fishing crafting prices bags world party`.
- `parts.setup(given)`: `given.file()` the table from `switches.xml`, `given.settings`, `given.save()`, `given.stop[key]()`, `given.started(key)`.
- `parts.on(key)`, `parts.any()`, `parts.asks()`, `parts.of(display)` (its part), `parts.runs(display)` (part and own switch), `parts.loaded(display)` (the same, but for `shopprices` it is `parts.any()`).
- `parts.blocked(cmd, a2)`: the line to say when that command is in a part that is off, or nil. Exactly `Fishing is off. Type //ap use fishing on`.
- `parts.change(text)`: `'fishing on'`, `'just fishing'`, `'everything'`. Returns what to say, or nil and why not.
- `parts.command(args, say)`: `//ap use ...`. `parts.guard(routes)`: refuses the page's orders for a part that is off.
- `parts.state()`: `{{key, on}, ...}` for the page.

- [ ] Tests, on the module alone: the table and `displays.LIST` cover each other exactly; each pick and its line (`Just fishing: Fishing is on, the other 8 are off.`);
  a missing table, a text, or a wrong value counts as on; `runs` leaves `settings.show` alone; each command of an off part is named, and `sc`, `gear` and `gs Normal,Auto` go the right way.
- [ ] See them fail, write the module, see them pass, commit.

## Task 2: an off part does nothing in game

**Files:** change `AutoPilot.lua`, `lib/displays.lua`, `lib/replaced.lua`, `lib/crafter.lua`, `lib/skillup.lua`, `lib/options.lua`, `lib/view.lua`; test in `tests/test_parts.lua`.

- `crafter.finish(why)`: ends after the synthesis that is going. `skillup.stop()`: ends it without a word. `replaced.again(key)`: looks once more for the separate addons of that part.
- `replaced.LIST` rows get `part` from `parts.of(display)`, `boxes` for `box`, `gear` for `gearswap`, `fighting` for Silmaril.
- `handle()` and `//fisher` ask `parts.blocked` once, first.

- [ ] Tests in the pretend game, for each part: off stops what the table says and nothing else, on brings it back, and `switches.xml` keeps every inner switch.
  Also: Auto, following, route and pact stop with Fighting; `ipc` follow is ignored; a craft ends after the one it is on; the main box is hidden with Fighting off and there while you fish;
  separate addons stay when their part is off, and leave when it comes on; the choice is still there for another character and after a reload.
- [ ] See them fail, build, see them pass, then run the test files of what changed. Commit.

## Task 3: prices

**Files:** change `displays/shopprices/shopprices.lua`, `lib/fishmarket.lua`, `lib/craftmarket.lua`, `lib/trend.lua`, `lib/watch.lua`, `lib/runprices.lua`, `docs/index.html`; tests in `test_parts`, `test_market`, `test_craft`, `test_runs`, `test_watch`.

- [ ] Tests: with only Fishing on the Fish market reads prices, a shop shows no box and asks nothing, `//shop` is not taken; with only Fighting on the Diary shows an old price, `asks = false`, and no page is asked for.
- [ ] Build, run those files, commit.

## Task 4: the page

**Files:** change `docs/index.html`, `lib/view.lua`; create `tests/config.js`, run by `tests/page.py`.

- `view.message` adds `part <key> <1|0>` rows and the feature `config`. `POST /parts` takes what `parts.change` takes.
- The page has `PARTS`, `partOf(page)`, `offPages(on)` between `// <config>` and `// </config>`, so node can test them. `partsNow` keeps the last known state while the game is away.
- `panel-config`: picks, then a row `part-<key>` for each part with its switch, `Open` (first page of the part) and `<details>` `Choose` with the switches moved from Settings.
- `whyHidden` says `Off in Config` and leads to the row. `goPage` to an off page does the same. `drawMenu` hides pages and empty groups, and lands on Config.

- [ ] `tests/config.js`: the keys, names and picks are those of `lib/parts.lua`; each page of the menu is in one part or always there; each display switch is in the row of its part.
- [ ] Build, then look at it in the browser against a pretend game: light, dark, narrow, keyboard. Commit.

## Task 5: words, README, first pull request

- [ ] `design:design-critique` and `design:ux-copy` on the page. README: a Config section, the command table, every "under Settings" that moved. What's new.
- [ ] Review the whole diff, run the test files of what changed, push, open the pull request, see it merge.

## Task 6: somebody new chooses first

**Files:** change `AutoPilot.lua`, `lib/parts.lua`, `lib/replaced.lua`, `lib/view.lua`, `docs/index.html`, README; tests in `test_parts`, and the tests that start as somebody new.

- `parts.look(there)`: called before `config.load`, with whether `data/settings.xml` or `data/switches.xml` exists. New: every part off and `parts_chosen = false`, until the first change.
- Chat: `Ready. Type //ap ui to choose what you want to use`. `//ap on` before choosing: `Choose what you use first: //ap ui, or //ap use everything`.
- Start here: connect, choose the parts (the same buttons), then the two steps about fighting only while Fighting is on.
- `replace_addons` moves to `switches.xml`, starting as what this character has. On Config as "Close separate addons that do the same as a part I use".

- [ ] Tests: somebody new has nothing running and closes nothing; old `settings.xml` without `switches.xml` keeps everything on; switching a part on first closes the separate ones;
  replace off never looks, and switching one display on by hand still closes its own.
- [ ] Build, look at it in the browser, README, review, second pull request, see it merge.

## Task 7: the live folder

- [ ] In `addons/AutoPilot`: check what the owner changed there, `git pull --ff-only`, and check their changes are still there.
