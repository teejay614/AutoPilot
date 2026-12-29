# Hunt helper: the build plan

**Goal:** the box, chat lines and commands of `specs/2026-12-28-hunt-helper-design.md`.

**How:** `lib/hunt.lua` decides, from plain tables and the date. `displays/hunt/hunt.lua` reads the game, draws, and answers `//hunt`. Built in one session, one task after the other.

**Rules for all of it:** those of `CLAUDE.md`. Lua 5.1, no new globals in AutoPilot, no new top-level locals in `AutoPilot.lua`, `lib/hunt.lua` never calls `windower.*`, words as the design has them.

## What could go wrong that the design doesn't spell out

Each of these has a test:

- Bags are empty or half full while you change area: nothing you own may turn into something you miss, and a key may not look newly bought.
- An NM that walks in and out of 50 yalms: one line in chat, not one each time.
- The game still lists the NM for a moment after it dies: it must not count as here again.
- A kill from days ago, after a restart: no `any time now`, no line in chat.
- Another character logs in in the same window: it gets its own file.

## Task 1: what it decides (`lib/hunt.lua`, `tests/test_hunt.lua`)

A `state` is `{died = {[id] = date}, sold = {[key id] = date it is sold again}, had = {[item id] = true}, seen = {[id] = date}}`. All ids in it are text, as it goes to JSON. `seen` isn't saved.
A `ctx` is `{zone, area, state, have = {[item id] = true}, near = {[id] = '23 yalms NE'}, date, name = function(item id), elsewhere = true or false}`.

- `hunt.LIST`: each NM as `{zone, area, name, id, placeholder = its name or nil, at, pieces = {ids}, stone, wait = minutes or nil, advice}`. The placeholder's id is `id - 1`.
- `hunt.state(raw)`: a clean state from what was in the file, whatever that was.
- `hunt.missing(nm, ctx)`: the names of what you miss from it.
- `hunt.died(state, id, date)`: true if that was an NM or a placeholder.
- `hunt.bags(ctx, before, minute)`: notes Celestites, and a key that is new in Western Adoulin. `before` is the last `have`, or nil. Returns true if the state changed, and the key that is gone.
- `hunt.status(nm, ctx)`: the words and the colour (`near`, `due` or `wait`).
- `hunt.box(ctx)`: a list of `{text, colour}`, or nil to hide it.
- `hunt.news(ctx, told)`: the lines for chat. `told` is a table it keeps for itself.
- `hunt.list(ctx)`: the lines of `//hunt`.
- `hunt.mark(ctx, text, got)`: for `got` and `miss`. Returns whether it changed, and what to say.

Steps: write the tests for both tables of the design with the clock at each edge, see them fail, write the module, see them pass.

## Task 2: the box and the commands (`displays/hunt/hunt.lua`)

- Settings: `show`, `tell`, `elsewhere`, all on, and `box`.
- It looks once a second. Deaths come from packet 0x029, messages 6, 20 and 97. Bags are read again after packets 0x01D to 0x020, and 10 seconds after a change of area.
- `data/NAME_hunt.json`, with `lib/files`, written when something changed.
- Tests in the pretend game: a kill, a new area, a restart, a damaged file, buying a key, the switches and every command.

## Task 3: the rest of AutoPilot, then ship

- `lib/displays.lua`, `lib/options.lua`, `lib/help.lua`, `show` and `SAME` in `AutoPilot.lua`, the switch in `docs/index.html`, `OURS` in `tests/upstream.py`, the README.
- Review the whole change, open one pull request, read the tests on GitHub, and bring the live folder level with `main`.
