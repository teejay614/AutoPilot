# AutoPilot

Keeps buffs up, weaponskills and skillchains for you. It can also call your trusts, use medicine and move you in fights. The addon makes every decision in game.
The browser page shows what it is doing and edits your profile. Auto mode keeps running if you close the page.

## Start

1. Download `AutoPilot.zip` from [the latest release](https://github.com/teejay614/AutoPilot/releases/latest) and unzip it into `Windower/addons`,
   so you have `Windower/addons/AutoPilot`. Then in FFXI: `//lua load AutoPilot`
2. `//ap ui` opens the editor in your browser. No exe needed.
3. Engage a monster, then press the Auto button on the page or type `//ap on`

To update, unzip the new one over the old folder and type `//lua reload AutoPilot`. Profiles saved from the page are kept.

Auto always starts OFF. It turns off when you zone, change job or log out, and does nothing in towns.
To keep it on when you zone, turn off "Turn Auto off when I zone" under Settings, or type `//ap zone off`.
Turning it on switches off GearSwap's Auto Buff and stops Silmaril, so two tools don't act at once.

## Skillchain modes

| Mode | What it does |
|---|---|
| `off` | Weaponskills only |
| `auto` | Closes a chain off any weaponskill it sees, yours or anyone else's |
| `custom` | Your own order, set on the page or with `//ap chain` |
| `2` to `6` | Plans a chain that long with your weapon, saves TP for it, and shows each step in order |

Solo chains need 1000 TP again before the window shuts (about 10 seconds at first, shorter each step).
If TP comes too slowly the chain ends early and it plans a new one.
Chains of 3 or more steps wait for 2000 TP first. If TP stops rising for 10 seconds, they start with what you have.

Each weapon type has its own chain. Aeonic weapons such as Chango are supported: with aftermath up, Upheaval can
follow Light and make Radiance. With the game connected, the page goes by the weapon you are holding.

If the game refuses the same link twice, AutoPilot stops trying it until you reload, and says so in its log.

### Repeat one weaponskill instead

To zerg with one weaponskill, turn off "Auto skillchain" on the page and pick it, or type `//ap spam savage blade`.
This is remembered for each weapon type, so Sword can repeat Savage Blade while Great Axe keeps its chain.

## Trusts

Pick up to five on the Trusts tab, or get them out yourself and type `//ap trust save`. With this on, Auto calls any that are
missing, from the top of the list down, while you are out of combat and standing still. Any that fall are called again after the fight.

The list shows each trust's job and what it does in a party, like RDM/WHM, support.
Auto has to be on. The Trusts tab says what it is waiting for, if anything.
It waits while you are fighting, while enemies are on you, while you are Invisible or silenced, and in a party where someone else is the leader.
If the game refuses, for example in an area that doesn't allow trusts, it tries less and less often.

## Medicine and food

Each item on the Medicine tab has its own reasons to be used: status effects, HP, MP or TP below a number, or no food active.
Adding one fills in its usual reason. Press Edit to change it. You can only pick what that item can fix, so Remedy offers
five effects and Echo Drops is always for Silence.

- Items are checked from the top down. Doom always comes first.
- Only items in your inventory (or temporary items) are used, and you need to be standing still. If AutoPilot is running for you, it stops first.
- If an item is used up but doesn't fix the problem, it waits longer before each new try. Doom, HP and MP are exceptions.
- Nothing except a Doom cure is used while you are Invisible.

## Priorities

When several things could be done at once, the Priorities tab decides which goes first. It starts as medicine, trusts, abilities,
then weaponskills. Curing Doom always comes before everything, and abilities still wait when they would make you miss a skillchain.

"Hold back" stops some things until a problem is gone. It starts with one rule: no weaponskills while you have Doom.
Add your own for any status effect, Weakness or low HP, and hold weaponskills, abilities, starting fights or moving.
Medicine is never held back.

## Moving and starting fights

All of this is off until you turn it on, on the Combat tab or with the commands below.

- **Attack** decides which enemy it fights. Apart from `assist`, it leaves enemies claimed by others alone:

  | Mode | What it attacks |
  |---|---|
  | `off` | Nothing. You start each fight |
  | `target` | The enemy you target |
  | `party` | Enemies already fighting you or your party. It never starts a new fight |
  | `assist` | Whatever one other player is fighting, once they start |
  | `list` | Only enemies on your list, one after another |
  | `any` | Any enemy, one after another. The ones on your list go first, then the nearest |

  `list` and `any` start new fights by themselves and finish off whatever is already fighting you first.
  If you stop attacking, they stay stopped until you target another enemy, or turn Auto off and on.
- **Within this many yalms**: how far away it may attack from, 1 to 30. It starts at 20. The game says "out of range" until you
  have run up to the enemy, so use a smaller number to see less of that.
- **Camp**: with "Stay near my camp" on, it only picks enemies within the distance you set from your camp, 25 yalms to start with.
  It also stops following one that goes more than 5 yalms past that, and walks back to camp after each fight unless you turn that off.
  Your camp is where you stood when you turned Auto on, until you zone or set it again. It fights what is already hitting you, wherever you are.
  Camps work in every mode but `off` and `target`.
- **Enemy list**: add an enemy by name for every one of them, or by ID for exactly one. With the game connected, the Combat tab shows
  the enemies around you with their IDs, ready to add. The order is who goes first. `Never attack` leaves one alone in every mode.
  The short ID some addons show (the enemy's index, like 192) works too, but means a different enemy in each zone.
- **Run to the enemy**: with "Get close enough to hit" on, as it is at first, it stops about 1 yalm from the enemy's edge. Turn that off
  to choose your own distance, and to back away when too close. It can't see walls, only that it isn't getting any
  closer. Then it steps around to the left and right, a little further each time. That gets past rocks, trees and corners, not long walls.
  If it still can't get there it waits 15 seconds. In `list` and `any` it stops attacking instead, and picks another.
  It leaves that enemy and any within 10 yalms of it alone for a minute. If it fails there again, it skips them until you move
  30 yalms away, zone, or turn Auto off and on. Distance is from the enemy's edge to yours. Weaponskills need about 3 yalms.
- Weaponskills wait until you are about 2.7 yalms from its edge, or closer while it is moving away from you. If the game refuses one,
  AutoPilot gets closer before it tries again.
- **Stand**: behind, in front, left or right of the enemy. If it keeps turning to face you, AutoPilot stops trying for 15 seconds.
  Going around an enemy or backing away releases your target lock.
- **Keep facing the enemy**: turns you back when you are standing still.

## Commands

Names can be typed in lower case. You only need `//ap ui`: it opens the editor, and almost everything below can be set there.
Type `//ap help` (or `//ap -help`) in game for a short list from A to Z,
or `//ap help trust` for everything about trusts.

| Auto mode | |
|---|---|
| `//ap on`, `off`, `toggle` | Start or stop Auto |
| `//ap zone on` or `off` | Whether Auto turns off when you zone |
| `//ap ui` | Open the editor in your browser |
| `//ap overlay full`, `small`, `off` | In-game display: what it is doing and the chain in progress, just what it is doing, or nothing |
| `//ap overlay timers` | Same as full, plus your job abilities and their timers |

| Skillchains | |
|---|---|
| `//ap sc auto`, `custom`, `2` to `6`, `off` | Skillchain mode, see above |
| `//ap chain full break > upheaval > ukko's fury` | Your own order for the weapon you are holding |
| `//ap chain clear` | Remove that order |
| `//ap sc tp 2000` | TP to open chains of 3 or more steps |
| `//ap spam upheaval` | Repeat one weaponskill, no skillchains. The same again goes back to skillchains |
| `//ap spam`, `spam on`, `spam off` | The same, with the last one you picked or your top favourite |

| Weaponskills and abilities | |
|---|---|
| `//ap ws on` or `off` | Use weaponskills at all |
| `//ap ws tp 1000` | TP for every weaponskill |
| `//ap ws tp 1750 ukko's fury` | TP for just this one. `0` goes back to the general TP |
| `//ap ws first upheaval` | Always prefer this one. `none` goes back to the profile order |
| `//ap ws use raging rush off` | Never pick this one. `on` allows it again |
| `//ap ja berserk off` | Turn an ability off or `on` |

| Trusts | |
|---|---|
| `//ap trust on` or `off` | Call missing trusts for you |
| `//ap trust add joachim`, `trust remove joachim` | Change your list |
| `//ap trust save` | Use the trusts you have out now as your list |
| `//ap trust list`, `trust clear` | Show or empty the list |

| Medicine and food | |
|---|---|
| `//ap med on` or `off` | Use them for you |
| `//ap med add echo drops`, `med remove echo drops` | Change your list |
| `//ap med remedy off` | Turn one item off or `on` |
| `//ap med list` | Show the list |

| Priorities | |
|---|---|
| `//ap order medicine abilities weaponskills trusts` | What goes first. Any you leave out go last |
| `//ap hold doom weaponskills` | Hold weaponskills while you have Doom. The same again undoes it |
| `//ap hold hp 30 abilities` | The same, while HP is below 30%. You can hold `weaponskills`, `abilities`, `fights` or `moving` |
| `//ap hold list` | Show what is held back |

| Moving and starting fights | |
|---|---|
| `//ap fight target`, `party`, `list`, `any`, `off` | What to attack, see above |
| `//ap fight assist clumps` | Attack what this player is fighting |
| `//ap range 12` | How many yalms away it may attack from |
| `//ap camp on` or `off` | Only pick enemies near your camp |
| `//ap camp here` | Set your camp where you stand |
| `//ap camp 25` | How many yalms from camp it may fight |
| `//ap camp back on` or `off` | Walk back to camp after each fight |
| `//ap enemy add`, `enemy never` | Put every enemy with your target's name on the list, to attack or leave alone |
| `//ap enemy id` | Add only the exact one you target |
| `//ap enemy add goblin shaman`, `enemy never 17227968` | The same, by typing a name or ID |
| `//ap enemy remove goblin shaman` | Take one off the list |
| `//ap enemy list`, `enemy clear` | Show or empty the list |
| `//ap run on` or `off` | Run to your enemy. `//ap chase` does the same |
| `//ap run close` | Run to it, close enough to hit |
| `//ap run 10` | Run to it, and stop at this many yalms instead |
| `//ap back 1` | Back away when closer than this. `0` is never |
| `//ap side behind`, `front`, `left`, `right`, `any` | Where to stand |
| `//ap face on` or `off` | Keep facing the enemy |

| Gear | |
|---|---|
| `//ap gear DT`, `//ap weapon Chango` | Change your GearSwap modes (needs the GearSwap link below) |
| `//ap lowhp on` or `off` | Switch to safer gear when HP is low |

| Profiles | |
|---|---|
| `//ap export` | Write `exports/JOB_SUB.json` to share |
| `//ap import` | Load `profiles/JOB_SUB.json` |
| `//ap reload` | Read the profile again after editing a file |

After updating the addon itself, use `//lua reload AutoPilot`.

## The editor page

- **Auto sync** saves your edits about a second after you make them, and shows changes made with `//ap` commands.
  Turn it off to save only when you press Save profile.
- Opening a file, a shared link, the example or an empty profile never replaces yours until you press Save profile.
- **Weaponskills** tab: the General TP is for all of them. Give any weaponskill its own TP below that. In a chain, only the
  first step waits for its TP. Later steps go as soon as the window opens and you have 1000.
- **Abilities** tab: every ability your main and support job can have, A to Z. Switch on the ones you want used.
  Merit abilities are marked. With the game connected, the ones you can't use right now are in their own section below,
  and move up by themselves once you can. Level, master level and merits all count.
  "Which one goes first" sets the order they are used in.

## Sharing profiles

A profile is one `.json` file with no character name in it. It is only data, so loading one can't run code,
and any name the game doesn't know is skipped.

- Share: press Copy share link, or Download for a file. `//ap export` also writes the file.
  The whole profile is inside the link, so nothing is uploaded and the link never expires.
- Use someone's: press Open file on the page, then Save profile.
  Or save it as `profiles/WAR_SAM.json` (your own job and sub) and type `//ap import`
- Undo: delete that `.json` file and type `//ap reload` to go back to the built-in `.lua` profile

## Hosting the page

`docs/` is a plain page with no server. GitHub Pages serves it from the `main` branch, `/docs` folder.
The public page only edits files. Only the page opened by `//ap ui` can talk to your game.
`SITE` near the top of the script in `docs/index.html` holds the public address, so share links work from `//ap ui` too.

## Files

- `profiles/WAR_SAM.lua`: the rules for WAR/SAM. Copy it to `JOB_SUB.lua` for another job.
- `profiles/default.lua`: used for jobs with no profile (weaponskills and chains only).
- `profiles/JOB_SUB.json`: your edited profile, used instead of the `.lua` one.
- `data/`: your remembered choices. Delete a character's file to go back to the profile.
- `lib/chain.lua` plans chains, `lib/brain.lua` decides, `lib/support.lua` handles trusts, medicine and movement, `lib/view.lua` builds the overlay and messages,
  `lib/profile.lua` checks shared files, `lib/web.lua` serves the page.
- `tools/make_site_data.py` rebuilds `docs/data.js` and `lib/items.lua` after a game update.
  `tools/items.py` lists the medicines it may use and what each one is for.
  `tools/ability_jobs.py` lists which job has each ability, so add new abilities there.
- `app-source/`: an older, optional desktop app (status and toggles). Build it with `dotnet publish -c Release -o ../app` from that folder.

## GearSwap (optional)

Copy `gearswap/AutoPilot-Link.lua` to `GearSwap/data/`, then add `include('AutoPilot-Link')` as the last line of your job file.
It lets the page show and AutoPilot change your gear and weapon modes. It expects `state.OffenseMode` and `state.WeaponMode`,
as used by Mirdain's GearSwap files.
