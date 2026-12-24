# AutoPilot: notes for Claude

A Windower 4 addon for FFXI that plays a job by itself, and folds in the displays, tools and GearSwap so it can be the only addon loaded.
`README.md` is the manual for players. This file is for working on the code.

## Where to work

- The owner works on it from two PCs, both pushing to `teejay614/AutoPilot`. Fetch first, and start new work from `origin/main`.
- The folder in `Windower/addons/AutoPilot` is what the game loads. Keep it on `main` and never do branch work there:
  use a git worktree beside it (`git worktree add ../../AutoPilot-wt/NAME -b NAME origin/main`). After a merge, put it back on `main` and pull.
- `profiles/*.json` and `data/` are the owner's own saves. Keep their changes, and leave them out of commits unless asked.

## Tests

- GitHub runs them on every pull request into `main` (`.github/workflows/tests.yml`). **A pull request by the owner merges by itself when they pass**, so opening one is shipping it.
- Don't run the whole suite locally: it takes minutes. Push a branch and read the CI result. A syntax check of one file is fine.
- `tests/game.lua` is the pretend game. `tests/test_NAME.lua` runs with `python tests/run.py NAME`. Add or change a test with each change in behaviour.
- `tests/page.py` checks the script of the editor page, `tests/upstream.py` the weekly look at the addons.

## Lua rules

- Write plain Lua 5.1: no `goto`, no integer division `//`, no `table.unpack` (use `unpack`). The tests run it in Lua 5.1.
- Windower allows a method call on a value with no brackets around it, like `'text':upper()` or `{1, 2}:map(f)`. The tests turn that into plain Lua with `tests/dialect.py`,
  so if it is used, check that the dialect test handles it.
- **`AutoPilot.lua` is close to Lua's limit of 200 locals in one function** (the main chunk counts as one). Don't add top-level `local`s there.
  Put new code in a module in `lib/` and require it, or keep new state on a module's table, as `gearswap` and the heal log do.
- New work goes in `lib/`, not in `AutoPilot.lua`. Each module returns a table.
- Settings come from `config.load` at the top of `AutoPilot.lua`, with a comment for each one. A setting that runs once on upgrade is a `took_...` or `..._first` switch.

## Files not to change by hand

- `docs/data.js`, `lib/items.lua`, `lib/spells.lua`: made by `tools/make_site_data.py`.
- `profiles/JOB.lua` and `docs/examples.js`: made by `tools/starters.py`. `examples/` comes from `tools/examples.py`.
- `displays/` and `gearswap/engine/` are other people's addons. Keep our changes to them small, as the weekly job (`tools/upstream.py`) brings in their authors' changes
  and stops on lines we changed too. If you bring something in by hand, change `seen` in `tools/upstream.json`.

## Writing

- The README, comments, chat messages and commit messages are in plain, everyday English, for players and not programmers: short sentences, no jargon, British spelling (favourite, licence).
- Each change a player can see goes in the README in the same commit.
- Commit title: `Area: what changed, as a player sees it`. The body says what and why, in the same plain words.
- `docs/` is the editor page, served by GitHub Pages from `main`. It has no server of its own, and only the page opened by `//ap ui` talks to the game.
