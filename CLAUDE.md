# AutoPilot: notes for Claude

A Windower 4 addon for FFXI that plays a job by itself, and folds in the displays, tools and GearSwap so it can be the only addon loaded.
`README.md` is the manual for players. This file is for working on the code.

## Where to work

- The owner works on it from two PCs, both pushing to `teejay614/AutoPilot`. Fetch first, and start new work from `origin/main`.
- The folder in `Windower/addons/AutoPilot` is what the game loads. Keep it on `main` and never do branch work there:
  use a git worktree beside it (`git worktree add ../../AutoPilot-wt/NAME -b NAME origin/main`). After a merge, put it back on `main` and pull.
- `profiles/*.json` and `data/` are the owner's own saves. Keep their changes, and leave them out of commits unless asked.

## Tests

- GitHub runs them on every pull request into `main` (`.github/workflows/tests.yml`). **A pull request by the owner merges by itself when they pass,
  and then gets a public release**, so opening one is shipping it.
- Don't run the whole suite locally: it takes minutes. Push a branch and read the CI result.
  One test file is fine, like `python tests/run.py magic`, to find out why it failed. From a worktree, set `WINDOWER_LIBS` and `WINDOWER_RES` to Windower's `addons/libs` and `res`.
- `tests/game.lua` is the pretend game. `tests/test_NAME.lua` runs with `python tests/run.py NAME`. Add or change a test with each change in behaviour.
- `play(seconds)` lets time go by there. A wait of a minute or more takes bigger steps in the middle, to save time. Use `play(seconds, 'closely')`
  when something has to be noticed quickly halfway too, as in a fight.
- `tests/page.py` checks the script of the editor page, `tests/upstream.py` the weekly look at the addons, `tests/release.py` how versions and releases are made.

## The version number

GitHub gives every pull request its version, its What's new and its public release, right after the merge. **Never change `_addon.version` or `NEWS` in `docs/index.html` yourself**,
and don't make, change or delete a tag or release by hand.

- Every pull request brings one new file, `changes/NAME.md`, named after its branch. Also one with only tests, tools or notes. The tests stop a pull request without it.
  The first line is how big it is. Each line under it goes to What's new and is the text of the release, so write it for players. If they would notice nothing, say so in it.

  ```
  fix
  Jumps are done in your fighting gear now, on every job.
  ```

- You choose the size: `fix` for a fix or a small change (0.14.0 to 0.14.1), `new` for something new (0.14.1 to 0.15.0). `big` is for 1.0.0, only when the owner says so.
- Two pull requests can be open at once without waiting for each other. If they merge within the same minute, they can end up in one release.
- Start a new branch for each pull request, or merge `origin/main` first: GitHub deletes the file after the merge, and changing it again would clash.
- Somebody else's pull request doesn't need the file to pass. Add it to theirs before you merge it by hand, or it gets no release until the next one, and no notes.
- `python tools/release.py show` prints the next release as it will be. After a merge, GitHub adds a commit `Version X` to `main`, so pull once more.

## How the code is built

Keep to this when adding to it. It is what makes the addon testable without the game.

1. **Read the game.** `snapshot.take(now)` in `lib/snapshot.lua` asks Windower (`windower.ffxi.*`) and turns that into one plain table: you, your party, your target, what is ready.
   Packets and events come in through `AutoPilot.lua`. What happens in battle, the `action` event, goes to `lib/landed.lua`.
2. **Decide.** `lib/brain.lua` takes that snapshot and the profile and returns what to do and why. It and the modules it uses (`chain`, `magic`, `attack`, `heal`, `react`, `roles`, `support`)
   **never call `windower.*`**. They only get tables and return answers, so the tests can hand them any situation.
3. **Act.** `acting.act(action, s)` in `lib/acting.lua` sends the command and checks later whether it worked, and `lib/view.lua` shows the reason.

- A module that has to talk to the game (`pact`, `fisher`, `assault`...) gets what it needs passed in, such as a `say` function or `now`, rather than reaching for globals. Then a test can pass in its own.
- What `AutoPilot.lua` and those modules both change (`busy_until`, `backoff`, `camp`...) is on one table, `shared`, made at the top of `AutoPilot.lua` and handed to each `setup()`.
  Always write `shared.camp`, never keep a copy: the values are replaced, on zoning for example. The profile, `saved` and `on` are asked for each time, as `given.profile()`.
- **A GM who writes stops everything** until `//ap gm ok`: `lib/gm.lua`. Something new that acts by itself gets a stop in the list at `gm.setup` in `AutoPilot.lua`,
  and a command or page button that starts something goes in the lists of `lib/gm.lua`. In `displays/`, ask `autopilot.may()` first. Never add anything that answers a GM.
- In anything that decides or waits, time is `now` passed in from `prerender`, not `os.clock()` called inside the module, so the tests can move the clock.
  `os.time()` for the date in a log or save file is fine.
- `prerender` runs every frame. It does the real work at most every 0.1 s (`last_tick`), so anything added there should be cheap or wait its turn.
- Wrap anything that reads files the player wrote (profiles, job files, saved JSON) in `pcall`, and say in chat what was wrong instead of crashing the addon.
- No new globals. Everything is `local` or on a module's table. Windower addons share nothing, but a stray global hides typos.
  `tests/test_globals.lua` reads the compiled code of `AutoPilot.lua` and `lib/`, and stops you with the file and line. It takes two seconds: `python tests/run.py globals`.
  If a library of Windower makes a name you need, add it to the list there.

## Lua rules

- Write plain Lua 5.1: no `goto`, no integer division `//`, no `table.unpack` (use `unpack`). The tests run it in Lua 5.1.
- Windower allows a method call on a value with no brackets around it, like `'text':upper()` or `{1, 2}:map(f)`. The tests turn that into plain Lua with `tests/dialect.py`,
  so if it is used, check that the dialect test handles it.
- **Lua allows 200 locals in one function**, and the main chunk of `AutoPilot.lua` counts as one. It has about 120. Don't add top-level `local`s there.
  Put new code in a module in `lib/` and require it, or keep new state on a module's table, as `gearswap` and the heal log do.
  It was right at the limit once, and even a `for` loop at the top level was too many, as its counters are locals too. Check with a compile after each change there.
- New work goes in `lib/`, not in `AutoPilot.lua`. Each module returns a table.
- Settings come from `config.load` at the top of `AutoPilot.lua`, with a comment for each one. A setting that runs once on upgrade is a `took_...` or `..._first` switch.
- Define a module's functions in the module. `AutoPilot.lua` still adds a few to other tables (`track.party_hp`, `pulling.choices`).
  Leave those until they are moved, but don't add more.
- Keep new lines under about 160 characters, so a diff shows what changed. Don't rewrap old lines only for that.
- Name things by what they mean in the game (`busy_until`, `friends`, `pact`), and give each function a one-line comment that says what it is for when the name doesn't.

## Adding something

- **A new command**: add a function to `commands` (or `early`, if it works before a profile is loaded) just above `handle()` in `AutoPilot.lua`.
  Each gets `(args, a2, cmd)`, and one that changes the profile ends with `save()`. If the work belongs to a module, give the module a `command(...)` function
  and keep the one in `AutoPilot.lua` to a line or two, as `assault`, `besieged`, `pact` and `follow` do. Commands that change your magic are in `lib/magiccommands.lua`.
  Tell about it in `lib/help.lua`, give it a group, an example and a label (switch, setting, action or shows) in `tools/commands.py`,
  say there what a new `<word>` can be, and run that for the Commands page.
- **A new decision** (when to cast, use or wait): in `brain` or the module it asks, with a test in `tests/test_fight.lua`, `test_magic.lua` or `test_heal.lua` that builds the situation in the pretend game.
- **A new display or tool**: in `displays/`, run by `lib/displays.lua`, with its choices in `lib/options.lua` so the editor page can show them.
- **New game data** (spells, items, abilities): change the script in `tools/` that makes the file, and run it. Don't edit what it makes.
- **A new setting**: in `config.load` with a comment, in the README, and on the editor page if a player should be able to change it there.
- Keep each pull request to one thing a player would notice, so its title says what it does and it can be undone alone.

## Worth doing some day

These are known and are not mistakes to copy:

- Move the other long commands (`ws`, `trust`, `med`, the movement ones) out of `AutoPilot.lua`, as the magic ones went to `lib/magiccommands.lua`.
- Move `draw`, and `describe` and `working` that feed it, out of `AutoPilot.lua` into `lib/`, as `lib/snapshot.lua`, `lib/landed.lua` and `lib/acting.lua` were.
- Make the `took_...` switches one settings version number, with steps that run in order on upgrade.

## Files not to change by hand

- `docs/data.js`, `lib/items.lua`, `lib/spells.lua`: made by `tools/make_site_data.py`.
- `docs/history.js`: the Release notes page. GitHub adds each version to it with the release (`tools/history.py`), and then keeps only the newest ten in `NEWS`. Don't add to it in a pull request.
- `docs/commands.js`: made by `tools/commands.py`. Run it after a change to a command, `lib/help.lua` or the list in `lib/displays.lua`, or the tests stop you.
- `profiles/JOB.lua` and `docs/examples.js`: made by `tools/starters.py`. `examples/` comes from `tools/examples.py`.
- `displays/` and `gearswap/engine/` are other people's addons. Keep our changes to them small, as the weekly job (`tools/upstream.py`) brings in their authors' changes
  and stops on lines we changed too. If you bring something in by hand, change `seen` in `tools/upstream.json`.

## Writing

- The README, comments, chat messages and commit messages are in plain, everyday English, for players and not programmers: short sentences, no jargon, British spelling (favourite, licence).
- Each change a player can see goes in the README in the same commit, and in the file in `changes/`.
- Commit title: `Area: what changed, as a player sees it`. The body says what and why, in the same plain words.
- `docs/` is the editor page, served by GitHub Pages from `main`. It has no server of its own, and only the page opened by `//ap ui` talks to the game.
