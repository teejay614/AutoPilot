# Config: choose what you use

Status: approved by the owner on 28 December 2026. Nothing is built yet.

## What it is for

AutoPilot does everything, and some people only want a part of it: just the farming, just the fishing, or just the auction prices.
The owner wants that too, for example to run only the fishing. Today that means finding many switches in several places.
Config is one page where you choose the parts you use. Everything else stays out of the way.

## What the owner decided

- One page of parts to switch on or off, with ready-made picks. It is a config page, so it is called Config.
- It stays one addon that does everything, where each person chooses what they want.

The parts, the picks, the words and the rules below were proposals, and the owner approved them as a whole.

## Approaches

1. **One page of parts, with ready-made picks (picked).** One place to look, and a part that is off really stops.
2. Only the ready-made picks. Smallest, but the switches stay spread over the pages.
3. A separate addon for each part. You load only what you want, but the parts share a lot of code, and it is no longer one addon.

## How it is today

- The switches are on Start here, in the menu, on Priorities, and in three lists on Settings.
- Most tools and displays really stop when they are off. Fighting waits for Auto. Fishing, the market pages, crafting and the World pages have nothing that takes them away.
- A new player starts with GearSwap and eight displays and tools on.
- AutoPilot closes the separate addons it replaces. Keeping them means editing `data/settings.xml`.

## The page

```
Config
Choose what you use. A part that is off does nothing in the game, and its pages leave the menu.
Your settings for it are kept.

Start from:  [Everything] [Just fishing] [Just farming] [Just prices]

[on ] Fighting            weaponskills, magic, trusts, pulling, following        Open
[on ] Changing my gear    GearSwap and the Gear page                             Open
[on ] Boxes on screen     10 of 13 on                                            Choose
[off] Fishing             the fishing, its log and the fish market
[off] Crafting            crafting and the craft market
[off] Prices              prices at shops, market trends and the watch list
[on ] Bags and treasure   6 of 6 on                                              Choose
[off] World               clock, missions, Limbus, Omen, Besieged, Domain Invasion
[off] Party and chat      invites, linkshell, rolls and ailments in chat

Other addons
[on ] Close separate addons that do the same as a part I use
```

- **Open** goes to the part's page. **Choose** opens the list of its displays and tools right there, with the switches and choices they have now.
- The three lists on Settings (boxes, displays and tools) move here, each under its part. Settings keeps the main box, keys, safety, whose version, finding a problem and profiles.
- A button under Start from switches the parts at once, and says what changed: `Just fishing: Fishing is on, the other 8 are off.` No other setting changes, so Everything brings it all back.
- Config is the first page under Setup. Start here links to it too.
- Without a game connected, the page says: `Open this page with //ap ui in the game to choose.` All the other pages stay, as you may be editing a file.

## The parts

| Part | Pages | In the game |
|---|---|---|
| Fighting | Start here's steps 2 and 3, Combat, Weaponskills, Skillchain, Abilities, Reactions, all of Magic and Support, Priorities | Auto, blood pacts, Summoning skill-ups, routes, following, AutoRA |
| Changing my gear | Gear | the built-in GearSwap |
| Boxes on screen | none | debuffs, enemy moves, party debuffs, geomancy, timers, priority list, Equipment, Skillchains, Scoreboard, Distance, Party TP, Pet, Battlemod |
| Fishing | Fishing, Fishing log, Fish market | fishing, and the Fish Ranking reminder |
| Crafting | Crafting, Craft market | crafting for you |
| Prices | Market trends, Watch list | Shop prices and the watch list |
| Bags and treasure | Selling, Treasure, Find items | SellNPC, Treasury, findAll, dupefind, Pouches, SpellCheck |
| World | Vana'diel clock, Missions and quests, Limbus and assaults, Besieged, Zone | Omen, Limbus, Whereisdi, Besieged news in chat, and the hunt helper once it is in |
| Party and chat | Party invites | AutoJoin, instaLS, RollTracker, ailments in party chat |

Always there: Config, Settings, Diary, Logs, What's new, profiles, `//ap ui` and `//ap help`. The diary keeps its own switch.

## The ready-made picks

| Pick | Parts on |
|---|---|
| Everything | all |
| Just fishing | Fishing |
| Just farming | Fighting, Changing my gear, Boxes on screen, Bags and treasure |
| Just prices | Prices |

## Rules

- **Two switches:** something runs when its part is on and its own switch is on. Switching a part off never changes the switches inside it.
- **For all your characters:** the same as displays and tools are now. Each job keeps its own profile.
- **Right away:** switching a part off stops it. Fighting turns Auto off and stops moving. Fishing stops fishing. Crafting stops after the craft it is on. A display goes off your screen.
- **Changing my gear off** does what `//ap gearswap off` does: your separate GearSwap comes back if you have it. Fishing still puts your rod and bait on.
- **Market pages:** Fish market and Craft market get their prices from the same helper as Shop prices. It runs when Fishing, Crafting or Prices is on.
  Its box at a shop and `//shop` need Prices. With all three off, the Diary and Gear pages show the prices it already has, and ask for no new ones.
- **The main box:** with Fighting off, it only shows while AutoPilot is doing something you asked for, like fishing.
- **Menu:** a group with no pages left goes too. If you are on a page that goes away, you land on Config.
- **Search** still finds things in a part that is off. It says `Off in Config`, and takes you to that part there.
- **Commands** of a part that is off say so: `Fishing is off. Type //ap use fishing on`. A display's own command, like `//sb`, is left alone, so the separate addon can answer it.

## Commands

- `//ap use`: what is on and off.
- `//ap use fishing on`, or `off`. One word is enough: fighting, gear, boxes, fishing, crafting, prices, bags, world, party.
- `//ap use just fishing`, `just farming`, `just prices`, and `//ap use everything`.

## Somebody new, and everybody else

- **You already use AutoPilot:** every part starts on, so nothing changes until you change it.
- **New:** nothing runs until you choose. The page opens on Start here, where choosing the parts is now step 2, with the same buttons as Config.
  The line in chat becomes `Ready. Type //ap ui to choose what you want to use`. Without the page, `//ap use everything` does it.
  `//ap on` before that says `Choose what you use first: //ap ui, or //ap use everything`.
- Start here only shows the steps about fighting when Fighting is on.

## Other addons

- AutoPilot only closes a separate addon when the part and the display or tool that replaces it are on. Silmaril is only stopped or closed when Fighting is on.
- The switch on Config is the `replace_addons` setting from today. It becomes the same for all your characters, and starts as what this character has.
- Off means it doesn't look for them when the game starts. Switching on one display or GearSwap by hand still closes its separate one, as two at once would clash.

## Not part of this

- Splitting AutoPilot into several addons, or a smaller download.
- Different parts for each character or job.
- New displays or tools, or changing what the parts do.

It has failed if somebody who only fishes still sees boxes, gear changes or closed addons they didn't ask for, or if the owner loses a setting.

## For the builder

- `lib/parts.lua` holds the list above and all the rules, and never calls `windower.*` except through what `setup()` is given. It answers: is this part on, does this display run, which part has this command.
- Keep the choice in `data/switches.xml`, next to `show`. Check the values, and treat a damaged or missing part as on for somebody who had AutoPilot before.
- New or not: whether `data/settings.xml` or `data/switches.xml` was there before `config.load` made them. `switches.new` alone isn't enough, as it is also true for old versions.
- Don't write the part into `settings.show`. These read it now and must ask `lib/parts.lua` instead: `displays.sync`, `draw_boxes`, `replaced.sync`, `gearswap.sync` (from `settings.gearswap`), `callout` and `view`.
  The page still needs the real switches, and the parts besides them.
- `replaced.sync` runs once now. Run it again when a part is switched on.
- `handle()` asks once, before `early`, `pass_on` and `commands`. The same for `//fisher`.
- No new top-level locals in `AutoPilot.lua`.
- The page's text and tests that name Settings for displays and tools need to follow them: search words, `data-at` links, the README.
- The hunt helper is being designed at the same time. Whichever merges second puts its switch under World.
- Tests, in `tests/test_parts.lua`: each part off stops what the table says and nothing else; its settings come back; each pick; somebody new, somebody from an old version, a damaged file;
  the market pages with Prices off; separate addons left alone when their part is off; each command of a part that is off. `tests/page.py`: menu, search and landing on Config.
- Two pull requests, each with its README part:
  1. **Config:** the parts, the page, the picks and the commands. Everybody starts with everything on.
  2. **Somebody new chooses first:** Start here, the chat line, and the switch for other addons.
