# AutoPilot

Keeps buffs up, weaponskills and skillchains for you. The addon makes every decision in game.
The browser page shows what it is doing and edits your profile. Auto mode keeps running if you close the page.

## Start

1. Put this folder at `Windower/addons/AutoPilot`, then in FFXI: `//lua load AutoPilot`
2. `//ap ui` opens the editor in your browser. No exe needed.
3. Engage a monster, then press the Auto button on the page or type `//ap on`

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
follow Light and make Radiance.

If the game refuses the same link twice, AutoPilot stops trying it until you reload, and says so in its log.

### Repeat one weaponskill instead

To zerg with one weaponskill, turn off "Auto skillchain" on the page and pick it, or type `//ap spam savage blade`.
This is remembered for each weapon type, so Sword can repeat Savage Blade while Great Axe keeps its chain.

## Commands

Names can be typed in lower case. Type `//ap help` in game for a short list.

| Auto mode | |
|---|---|
| `//ap on`, `off`, `toggle` | Start or stop Auto |
| `//ap zone on` or `off` | Whether Auto turns off when you zone |
| `//ap ui` | Open the editor in your browser |
| `//ap overlay full`, `small`, `off` | In-game display |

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

| Gear and movement | |
|---|---|
| `//ap gear DT`, `//ap weapon Chango` | Change your GearSwap modes (needs the GearSwap link below) |
| `//ap lowhp on` or `off` | Switch to safer gear when HP is low |
| `//ap chase on` or `off` | Run to the target while engaged |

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
- **Abilities** tab: listed A to Z by main and support job. "Which one goes first" sets the order they are used in.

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
- `lib/chain.lua` plans chains, `lib/brain.lua` decides, `lib/view.lua` builds the overlay and messages,
  `lib/profile.lua` checks shared files, `lib/web.lua` serves the page.
- `tools/make_site_data.py` rebuilds `docs/data.js` after a game update.
  `tools/ability_jobs.py` lists which job has each ability, so add new abilities there.
- `app-source/`: an older, optional desktop app (status and toggles). Build it with `dotnet publish -c Release -o ../app` from that folder.

## GearSwap (optional)

Copy `gearswap/AutoPilot-Link.lua` to `GearSwap/data/`, then add `include('AutoPilot-Link')` as the last line of your job file.
It lets the page show and AutoPilot change your gear and weapon modes. It expects `state.OffenseMode` and `state.WeaponMode`,
as used by Mirdain's GearSwap files.
