<img src="docs/emblem.svg" alt="" width="220">

# AutoPilot

A Windower addon for Final Fantasy XI that plays along with you. It does the weaponskills and skillchains, and can heal, buff, change your gear, call trusts, lot on treasure, move you in fights and go fishing.
You choose what it may do on a page in your browser, also while you play. The crystal at the top of the page glows while Auto is on.

## Quick start

You need [Windower 4](https://www.windower.net). Nothing else has to be installed.

1. **Download** `AutoPilot.zip` from [the latest release](https://github.com/teejay614/AutoPilot/releases/latest) and unzip it into `Windower/addons`, so you have `Windower/addons/AutoPilot`.
2. **Load it.** Log in to your character and type `//lua load AutoPilot`.
3. **Open the editor.** Type `//ap ui`. It opens in your browser, on a page called Start here.
4. **Choose what you use.** Nothing runs until you do. Press Everything, Just fishing, Just farming or Just prices, or pick the parts yourself on the Config page. If you only fish or look at prices, you are done.
5. **Choose what it may do in a fight.** Every job starts filled in, with weaponskills, skillchains and the safe abilities on. Healing, buffs, trusts and medicine are one switch each.
6. **Turn Auto on** with the button on the page or `//ap on`, and attack something. `//ap off` stops it.

That is all. To load it every time, add `lua load AutoPilot` to the end of `Windower/scripts/init.txt`.

Good to know:

- **Auto always starts off**, unless you tick "Keep Auto on when I reload" on the Config page. It also turns off when you zone, change jobs or log out, and in towns it only buffs, so you can buff up before you head out. "Turn Auto off when I zone" is on the Config page, under The same for every job.
- **It only starts fights if you ask it to**, on the Combat page. Until then you pick the enemy.
- **Your gear:** AutoPilot changes it too, and the job files it comes with name their author's gear. Put your own in `gearswap/data/` as [explained below](#changing-your-gear), or type `//ap gearswap off` to keep using the GearSwap addon you have.
- **Looking for something?** Type it in the search box at the top of the page. In the game, `//ap help` lists the commands.
- **Use it at your own risk.** Square Enix doesn't allow third party tools in the game.

| If | Then |
|---|---|
| The page says it isn't connected | Use the page that `//ap ui` opens. The public one can only edit files |
| Auto is on but nothing happens | Read the line under the Auto button. It says what AutoPilot is waiting for |
| It does too much or too little | Start here on the page has one switch for each thing |
| Your gear changes to nothing or the wrong things | Type `//ap gearswap off`, then see [Changing your gear](#changing-your-gear) |

## Updating

Unzip the new version over the old folder and type `//lua reload AutoPilot`, or use `git pull` if you cloned it.
If you forget to reload, AutoPilot says so in chat about a minute later, and again every half hour. Until you reload, the game still runs the old one.
With "Reload by itself after an update" on the Config page, it does that for you between two fights. That is handy when you are away for hours, but nobody is there if the new version has a mistake in it.
An update from the zip never changes your profiles or the choices in `data/`. The zip leaves out `profiles/*.json`: those in this repo are the owner's own, so a `git pull` takes them to the owner's other PCs. It does replace the job files in `gearswap/data/`, so name yours after your character, like `Anna_WAR.lua`. Those are used first and no update touches them.

## What is in here

- Playing: [starter profiles](#starter-profiles), [skillchains](#skillchain-modes), [magic](#magic), [songs, rolls, geomancy and runes](#songs-rolls-geomancy-and-runes), [attack magic](#attack-magic), [reactions](#reactions), [trusts](#trusts), [medicine and food](#medicine-and-food), [priorities](#priorities)
- Moving: [starting fights](#moving-and-starting-fights), [walking a route](#walking-a-route), [following someone](#following-another-player), [inviting players by tell](#inviting-players-by-tell)
- The world: [the zone you are in](#the-zone-you-are-in), [fishing](#fishing)
- Switching parts off: [choosing what you use](#choosing-what-you-use)
- Your screen and bags: [displays](#displays), [tools](#tools), [changing your gear](#changing-your-gear)
- Looking things up: [the editor page](#the-editor-page), [every command](#commands), [sharing profiles](#sharing-profiles), [files](#files)

## Choosing what you use

AutoPilot has nine parts with 71 features in them, and you can switch off what you don't use. Open `//ap ui` and go to **Config**, under Setup.

| Part | What is in it |
|---|---|
| **Fighting** | Weaponskills, skillchains, abilities, reactions, magic, trusts, medicine, food, pulling, following and AutoRA |
| **Changing my gear** | The built-in GearSwap and the Gear page |
| **Boxes on screen** | Debuffs, enemy moves, geomancy, timers and the [displays](#displays) |
| **Fishing** | The fishing, its log and the fish market |
| **Crafting** | Crafting and the craft market |
| **Prices** | Prices at shops, market trends, the watch list and your auctions |
| **Bags and treasure** | SellNPC, Treasury, findAll, dupefind, Pouches, SpellCheck and your [currencies](#currencies) |
| **World** | The clock, missions and quests, Odyssey, Limbus, assaults, Omen, the hunt helper and its Hunts page, Besieged, [Sortie](#sortie), the zone page and Domain Invasion |
| **Party and chat** | Party invites, [inviting by tell](#inviting-players-by-tell), instaLS, RollTracker and ailments in party chat |

- A part that is off does nothing in the game, its commands say that it is off, and its pages leave the menu. Your settings for it are kept, so it is as you left it when you switch it on again.
- **Start from** has ready-made picks: Everything, Just fishing, Just farming and Just prices. Farming has Fighting, gear, boxes, and bags and treasure.
- **Choose** opens the features inside a part, like Omen or the watch list, each with its own switch and a line about what it does. **Find a feature** finds one by its name or by what else people call it, like "dps" for the scoreboard.
- A feature that is off does nothing: no box, no lines in chat, and it reads and writes nothing. What you saved, like your watch list, is kept. What happens in the game meanwhile, like a Besieged, it doesn't know about later.
- Its page says that it is off and has a button to turn it on. In the menu it is grey. A link or a search still opens the page, also when the whole part is off.
- In Fighting there are two switches for most things. The one here says whether you use it at all, on any job. The one on its own page, like Weaponskills or Trusts, says whether this job does. It is only done when both are on, and Config never changes the one of a job.
- Pulling, Camp and Routes need Starting fights and moving. Following doesn't. Healing off also stops abilities like Divine Seal. Light Arts and Accession go on while you use Buffs, Magic bursts or Debuffs. Rolls, runes and Waltzes don't stop with Abilities.
- `//ap use skillchains off` is about making skillchains. The box that shows them is `//ap use skillchain box off`.
- In game: `//ap use fishing on` or `off`, `//ap use watch list off`, `//ap use just fishing` and `//ap use everything`. `//ap use` says what is on, and what is off inside. The names are those on the page.
- Everything switches all nine parts on. A feature that you switched off yourself stays off.
- Your choice is the same for all your characters, except for the damage log, which each of them has its own switch for. If you had AutoPilot already, everything is on until you change it. If it is new to you, everything is off until you choose.
- The fish market and the craft market still read their prices with Prices off. When both of them, Shop prices, Market trends, the watch list and My auctions are off, AutoPilot asks FFXIAH for nothing.

### Overlay

Also on the Config page: the main box in the game. It always says what AutoPilot is doing, and you tick what comes below that:

| Tick | What it shows |
|---|---|
| **List of priorities** | What is on, in its order, with what each is up to or why it waits |
| **Ability names** | The names of the abilities that are on, under Abilities in that list |
| **Skillchain steps** | What is done and what comes next, while a skillchain is going |
| **Ability timers** | Each ability that is on, and when it is ready again |
| **Recent actions** | The last weaponskills, abilities, spells and items you used, with the time and what came of it. Off until you tick it |

Recent actions has the oldest at the top and the newest at the bottom, like `21:04:12 Savage Blade  12,345`. What you press by hand is in it as well as what AutoPilot does.
Ordinary swings and shots are not, and neither is what never went off, like an interrupted spell. If the same thing misses or is resisted again and again, it stays one line, with `x3` behind it.
It shows 5 lines. Choose 3 to 15 beside the tick, or type `//ap overlay history 8`.

#### Fight window

Tick **Fight window**, or type `//ap overlay fight on`, and one box goes in place of all of those. It comes in three shapes, and each stays where you drag it. Choose under **Shape** on the page, or type `//ap overlay fight small`, `wide` or `tall`.

**The small box** has only what you look up all the time. It starts on top of your chat, with a box each around your damage, your party and the enemy:

```
DAMAGE  1,404 a second  2nd of 6  top 1,610
PARTY   Joachim Silence  Ulmia Bio*
ENEMY   Bubble Shower           on you   now
        Big Scissors               339   12s
        Metallic Body          stopped   31s
```

- **Damage**: how much you do a second, your place, and the most anyone does. Green when you keep up, yellow under 70% of the most. It needs the scoreboard to be on, and that one's own box stays away. A skillchain counts for nobody here.
- **Party**: who has a debuff. Red stops them from acting and goes first, yellow is something you can remove. `fine` is nobody.
- **Enemy**: what it is starting now, in pink, and its last moves, three in all. Those that hit you are bright.
- **The skillchain** comes up in a box of its own, near the middle of your screen, and only while there is one:

  ```
  SKILLCHAIN step 1  GO   6.5
  Fusion
  Next  King's Justice   Light
        Ukko's Fury      Light
  ```

  It stays 5 seconds after the skillchain is over, in grey. `//ap overlay popup 10` makes that 10. To drag it, type `//ap overlay move`, which shows an example.
- Debuffs on your enemy, what AutoPilot is doing, your points and your gear modes are not in it, and their boxes stay away. F9, F11 and F12 still show your modes for a moment. Your equipment is where you had it.

**The wide strip** is what you get first. It starts on top of your chat, between the game's menu and your party. Each part has a box of its own around it:

```
AutoPilot ON  WAR/SAM     Merits 12/30     Limit 61.4k/hr     Exemplar 88.2k/hr  ML 24 in 2h 10m                                                                       | GEAR Chango
YOU  TP 1,840              | LOCUS GHOST CRAB  61%  +2  | DEBUFFS             | PARTY DEBUFFS         | DAMAGE     DPS  Total | TAKEN       /s  Total | SKILLCHAIN step 2 GO 4.2s     | DT TH None
Now  Using King's Justice  | Now  Bubble Shower  on you | Paralyze II    ! ~8 | You      STR Down     | Teejay    1404 412.0k | Kujat       28   8.2k | Fusion                        | PDT 50% MDT 50%
 3s  Upheaval       21,287 |  8s  Big Scissors      339 | Slow II         ~24 | Joachim  Silence +2   | Joachim    321  94.5k | Teejay       9   2.6k | > King's Justice 3 Light      | Haste 38% 29% 10%
 9s  Full Break      7,293 | 19s  Bubble Showe STR Down | Dia III       ~2:44 | Ulmia    Bio*         | Apururu    252  74.3k |                       |   Ukko's Fury    3 Light      | HP+0 MP+0 TP+0
14s  Berserk               | 31s  Metallic Body stopped | Distract III  ~4:38 |                       | Ulmia      207  60.8k | HEALS      HPS  Total |                               | Hit 95% Crit 50%
21s  Ukko's Fury    23,474 | 44s  Big Scissors   missed |                     |                       | Qultada    115  33.8k | Apururu    105  31.0k |                               | DA 93% TA 4%
29s  Full Break      3,220 | 52s  Big Scissors      247 |                     |                       |                       | Joachim     42  12.4k | MB 8s Fire, Light             | Acc 1597 Att 3666
```

Your equipment is at its right end. It needs a screen about 1900 wide for all of that. On a smaller one, leave out what you can do without: `//ap overlay fight gear`, `equipment`, `taken` or `heals`. The same again brings it back.

**Each card on its own**: the boxes of the strip are cards. Tick **Each card of the strip on its own** on the page, or type `//ap overlay fight apart`. They start where they were in the strip, and you drag each one where you want it. It remembers them for each character.
A card with nothing in it goes away, like Party debuffs while nobody has one, and comes back in the same spot. To see them all while you place them, type `//ap overlay move`.

- The first line, with Auto and your job, is a box of its own too. Taken and Heals share one.
- **Points an hour** get a small box of their own, in place of the long first line. It starts at the nearest free place, and is there while you are getting any.
- The box of **Party debuffs** grows, so after something like Bad Breath you see all of them, on up to four lines for each person. The **Skillchain** box is only there while there is one, and `//ap overlay move` shows an example to drag. It gets a second line when the elements to burst don't fit on one.
  On the lower half of your screen both grow upwards, so they stay off your chat.
- Your equipment goes back to its own place, and you drag that one as well.
- **Cards all the same size**, on the page or with `//ap overlay fight same`, makes each as wide and as high as the others. Eight of them fit beside each other on a screen 1920 wide.
- **Skillchain**: step 2 is two weaponskills in a row on the enemy, step 3 is three, and so on. GO is how long you have for the next one. Light and Radiance are yellow, Darkness and Umbra purple, as those four hit hardest.
- **Party buffs** is a card you can add: tick it on the page, or type `//ap overlay fight buffs`. At the top is what most of you have, two on a line and always in the same order, like Haste and Protect: green when all of you have it,
  yellow when somebody doesn't. When somebody misses one, it says who under a line, like "Tom no Haste". The game doesn't say what trusts have on, so they don't count. What you only use on yourself isn't on it.
  Refresh and Ballad only count for those who use MP, so a Warrior or a Thief doesn't miss them.
  Geomancy has the name of its spell, like `Fury` and `Precision`. `Att+` and `Acc+` are from something else, like food or a Boost spell.
- Your points an hour can go beside AutoPilot ON in place of on a card: tick it on the page, or type `//ap overlay fight points`.
- What you are doing now can go there too, in front of your points, like "Now Building TP to 2000": tick it on the page, or type `//ap overlay fight now`. Your own card, with the last things you did, goes away then.
- What you are running low on can go at the bottom of the Damage card, in place of its own box: tick it on the page, or type `//ap overlay fight low`. It names three, and then how many more.
- **Arrange my cards** on the page, or `//ap overlay arrange`, puts them in a layout like the one of FFXIV. What you watch in a fight goes in a row above your chat: You, Skillchain, your enemy, its debuffs and Party debuffs.
  Gear, Damage, Taken and what you are low on go down the left edge, with Points beside them. You can still drag each one.
  **Back to my own places**, or `//ap overlay arrange back`, undoes it.
- **Your screen** on the page is a small picture of your screen with these boxes on it. Drag one there, and it moves in the game.
- **Saved layouts**: give where your cards are now a name, like solo or party, and switch between them on the page or with `//ap overlay layout solo`. `//ap overlay layout save solo` saves one and `delete solo` deletes it.
  All your characters have the same ones, up to 20. They are for the boxes of the fight window and the box of what you are low on. The other boxes stay where they are.
- The same again puts them all back together in the strip, where the first line is. Your own places are kept for the next time.

**The tall box** has the same in less width:

```
AutoPilot ON  WAR/SAM
YOU  TP 1,840                   |  LOCUS GHOST CRAB  61%  +2       |  DEBUFFS
Now  Using King's Justice       |  Now  Bubble Shower      on you  |  Paralyze II     ! ~8
 3s  Upheaval           21,287  |   8s  Big Scissors          339  |  Slow II          ~24
 9s  Full Break          7,293  |  19s  Bubble Shower    STR Down  |  Dia III        ~2:44
14s  Berserk                    |  31s  Metallic Body     stopped  |  Distract III   ~4:38

PARTY DEBUFFS  You STR Down  Joachim Silence, Poison +1  Ulmia Bio*

SKILLCHAIN  GO 4.2s   Fusion   step 2
 >  King's Justice     Lv.3 Light   USING
    Ukko's Fury        Lv.3 Light
```

What is in the wide and the tall one:

- **You**: what AutoPilot is doing or waiting for, and the last five things you did, the newest at the top.
- **Your enemy**: what it is starting now, in pink, and its last five moves: the damage or the debuff you got, `missed`, `stopped`, or who else it was on. `+2` is how many others are fighting you. `other mob` is a move that one of those aims at you. After a fight its moves stay, in grey.
- **Debuffs**: those on your enemy, the first to wear off at the top. A `~` is a guess, as the game only says when your own wear off. Under 10 seconds it gets a `!`.
- **Party debuffs**: who in your party has any, you and your trusts too. Red stops them from acting, yellow is something you can remove, `+1` is how many more there are, and a `*` seems to come from an enemy's aura. The box for it stays away then. With Auto off that box is back, if you have it on.
- **Skillchain**: how long to wait, or how long you still have, and which of your weaponskills go on from it. `>` is the one AutoPilot picks. On a mage it says which elements to magic burst, and the wide strip does so on every job, after `MB`.
- **Points**: on the first line, or in a box of their own with [each card on its own](#fight-window), how many you get an hour and how long it is to your next level. Only the kinds you are getting, and only while Points an hour is on. That box stays away then too.
- **Damage**: the five with the most, from the scoreboard, with how much a second and their total. In the tall box it is the three with the most. `SC` is a skillchain.
- **Taken**: the three who lost the most HP to enemies, with how much a second and their total. Only in the wide strip.
- **Heals**: the two who gave your party and alliance the most HP back, in the same way. It also counts what your chat log leaves out. Regen and potions are not in it. `//sb reset` starts it again, with the damage.
- **Gear**: what GearSwap's box has, only in the wide strip, with a border around each section: your weapon and what it is, like Chango (GAXE), gear mode and Treasure Hunter, PDT and MDT, haste (from gear, spells and your own abilities), HP, MP and TP each tick, and your hit, crit, double and triple attack rates. F9, F11 and F12 change your modes as before, and GearSwap's own box then shows the choices for a moment. It needs GearSwap to be on.
- **Equipment**: the equipment display sits at the right end of the wide strip. In the tall box it is back where you had it. With Auto off it is [away](#displays), or back there if you keep your boxes.
- Damage, taken and heals are there while the scoreboard is on, and the scoreboard's own box stays away then.
- The boxes for debuffs on your target and enemy moves stay away while it is on, and the Skillchains box is turned off. `//ap show skillchains on` brings that one back.
- With Auto off it is one line. With each card on its own, untick "Hide my boxes when I turn Auto off" on the Config page to keep your cards up, and your points beside AutoPilot OFF. While you fish, craft or record a route, you see the usual box.

**Main box** switches the whole box on or off, for all your characters. The ticks are for the character you are on.

### The same for every job

Below that, the Config page has the settings you only want to set once:

| Setting | What it does |
|---|---|
| **Hide my boxes when I turn Auto off** | `//ap off` and the Auto button also take the boxes off your screen: see [Displays](#displays) |
| **Hide my boxes while a game window is open** | So you can read and click the window: see [While a game window is open](#while-a-game-window-is-open) |
| **Turn Auto off when I zone** | You turn it on again yourself in the new zone |
| **Keep Auto on when I reload** | After `//lua reload autopilot`, Auto goes on by itself after two seconds, with the same camp. Only if it was on, and you are still in the same zone and on the same job. `//ap use stayon on` does the same. Off to start with |
| **Reload by itself after an update** | When a new version is in your folder, AutoPilot reloads as soon as you are between two fights, and not while you cast, pull, fish or craft. Auto goes on afterwards with the same camp, if it was on. It says so in chat and in the Diary. It doesn't get updates for you. `//ap use newest on` does the same. Off to start with |
| **Low HP gear** | Changes to safer gear when your HP is low: below which HP%, to which gear mode, and until which HP% |
| **Diary** | Writes down what you do each day |
| **Healing log**, **Debuff log** | Write down your cures and raises, and how long debuffs last |
| **Party log** | Writes down what everyone in your party and alliance does: the [Party log](#party-log) |
| **Enemy records** | Learns how long enemies last and how much HP they have, to save abilities for the ones that last and to pick area weaponskills. Off, area weaponskills go by how many enemies there are, and what you chose for an enemy yourself still counts |

- They count on every job and for all your characters. Everything else in a profile stays with the job.
- Turning Auto off when you zone and the low HP gear used to be kept for each job, and the main box, the Diary and the healing and debuff logs for each character. The others always count everywhere. Each keeps what it had until you change it, and the card says which those are. **Use these everywhere** takes over all of them at once, as they are on the job you are on.
- With several game windows open, the others take over what you change.
- It doesn't matter where you change one. `//ap use diary off`, `//ap diary off` and the switch on the Diary page are the same switch.

## Addons it replaces

AutoPilot does the work of Silmaril, GearSwap, equipviewer, scoreboard, Skillchains, battlemod, DistancePlus, TParty, PetTP, PointWatch, Debuffed, dbTracker and tTracker,
and of the small [tools](#tools) Omen, autojoin, AutoRA, rolltracker, instaLS, SellNPC, dupefind, findAll, Pouches, SpellCheck, Treasury and Whereisdi. It also shows [auction house prices](#shop-prices) at an NPC's shop.
If Windower still loads one of those when the game starts, AutoPilot turns it off and writes that in the log on the editor page, so two tools don't act at once. In chat it only says how to open the editor when it starts. Displays and tools you had as addons are switched on in AutoPilot the first time.
It only does that for the [parts](#choosing-what-you-use) you use: Silmaril stays while Fighting is off. Nothing is deleted.
To keep them, switch off "Close separate addons that do the same as a part I use" on the Config page. It is the same for all your characters.
A display, tool or GearSwap that is on in AutoPilot still closes its own separate one, as two at once would clash.

Your old macros keep working: `//gs`, `//sb`, `//ev`, `//tr`, `//fisher` and the others do the same as before, while that part is on. The Commands page of the editor shows each one with the `//ap` command that does the same, and you can use either. Three things to know:

- With words after it, the old name and `//ap` do the same: `//sb reset` is `//ap scoreboard reset`. With nothing after it they differ: `//omen` hides the box, but `//ap omen` switches Omen off or on.
- `//sc` is the skillchain box, and `//ap sc` is how AutoPilot makes skillchains. `//ap gear` is your gear mode, and not the box with your equipment.
- If you also load a separate addon with the same command, that one gets it. Windower's own small distance addon has `//distance` too, so use `//dp` then.

## Starter profiles

Every job starts with a filled in profile: which weaponskills to favour with each weapon, and which abilities of your main and support job to use.
Mages, tanks and healers also get buffs, debuffs, cures and burst spells that suit them, and Dark Knights get buffs. Medicine and all magic start switched off.

You get it by itself the first time you play a job. Once you change something, your own version is used instead. To go back, open `//ap ui`,
press "Load the WAR starter" (it names your job) under Settings, then Save profile.

They follow the job guides on BG Wiki and FFXIAH. Some of those are old, and many don't rank weaponskills, so where they don't, the order is
common practice. The best choice depends on your gear: change what you like.

- Strong or risky abilities start off, such as Mighty Strikes, Souleater, Sentinel, and anything that uses up an item.
- Sneak Attack is only used from behind the enemy, or while you are hidden. From anywhere else the weaponskill goes without it. Each ability has this choice under Edit.
- Each ability is used in fights, unless you pick another time beside "When" under Edit: in or out of combat, or only out of combat. Only out of combat means nobody in your party is fighting either.
- To save an ability with a long wait for the next enemy, press Edit beside it and set "Not on enemies below HP %" to, say, 30. It is held while your enemy has less than that, and the box says why. It is off until you set it.
- To save one for tougher enemies, set "Only on enemies that last" there to, say, 15 seconds. It is then held on an enemy that normally dies faster, and the box says so: "Berserk: Sinewy Matamata dies fast". It is off until you set it.
  - AutoPilot learns how long each enemy lasts by its name, from the time you fight it yourself. It takes the middle one of your last 5 fights, so new gear or another party shows after about 3 kills. It is kept for each character in `data/NAME_lasts.json`. Enemy records on the Config page switches it off.
  - An enemy it doesn't know yet gets the ability, as it may be a tough one. One kill later it knows.
  - With several enemies on you, their times are added up, so a group of quick ones can still get your Berserk. If one takes longer than usual and still has half its HP, it gets the ability too.
  - To choose for an enemy yourself, use "How long enemies last" on the Abilities page, or `//ap lasts`.
  - Warcry and Blood Rage help your whole party, also in the next fight. If you kill quick enemies one right after another, you may want to leave this off for those two.
- **Running low**: Tomahawk, Angon and ninjutsu use something up. While Auto is on, AutoPilot says once when you have 25 or fewer left, about a quarter of a stack,
  and once when you have none: "Low on Throwing Tomahawks: 25 left", then "Out of Throwing Tomahawks, can't use Tomahawk". It is in chat and in the log on the editor page.
  - It only does this for what is switched on and works on your job. It says it again after you had more than 25 and ran low again.
  - Without any, it stops trying, and the ability shows "out of Throwing Tomahawks". It goes on by itself once you have more.
  - Only what the game can use counts: your inventory, and for Tomahawk and Angon your wardrobes too. Open a toolbag yourself, as it doesn't count what is inside.
  - With Ninja as your main job, Shikanofuda, Inoshishinofuda and Chonofuda count as well.
- Weaponskills that hit an area are on every starter's "Never use" list, so they are never picked for one enemy. For several at once, see [area weaponskills](#area-weaponskills). Ranged ones use ammo, so they are never picked by themselves either, except for Ranger and for Corsair with a dagger.
- Some things a job does are still up to you: shooting, blue magic that doesn't heal, avatars (but see [Blood pacts](#blood-pacts)) and other pets, offensive ninjutsu and most flourishes.

## Area weaponskills

With several enemies on you, AutoPilot uses a weaponskill that hits them all, like Fell Cleave in place of Upheaval, when that takes more HP off them than your usual one. It does this by itself. `//ap area off` stops it, or "Use area weaponskills" on the Weaponskills page. It was off at first, so it goes on once where it was off, and says so in chat the first time it uses one.

- It compares them from 3 enemies. `//ap area 2` changes that.
- Only the HP they have left counts. Four enemies with 9,000 HP lose about 14,800 to a Fell Cleave that does 3,700 to each, and at most 9,000 to any weaponskill on one. Three with 100,000 HP lose more to an Upheaval of 18,000.
- What a weaponskill does is the middle of its last 5 on that kind of enemy, or on any if it is new. It is kept in `data/NAME_overkill.json`. The HP they have left is an estimate, from the damage so far and from earlier kills.
- Until it has seen enough of both, it goes by how many enemies there are. So a new kind of tough enemy may get an area weaponskill or two first. With Enemy records off, on the Config page, it always goes by that.
- An enemy counts when it is fighting you or your party and stands close enough to your target to be hit at any TP.
- It stays with your usual weaponskill while an enemy close by is asleep, or while anyone near you is casting sleep or just did. That goes for spells, songs, blue magic and avatars, from trusts and strangers too.
- It also stays with one enemy when an enemy that isn't in the fight is close, as the area could pull it.
- The box says why, like "Fell Cleave: 4 enemies, about 14,800 against 9,000", "Upheaval: 3 enemies, but about 18,000 against 11,100" or "Upheaval: an enemy is asleep".
- "Never use" means "not by itself on one enemy". Area weaponskills work while they are on that list.
- A skillchain it can continue is finished first. After that it uses the area one again and again, and doesn't start your own chain or a planned one until there are fewer enemies.
- It doesn't save up TP for a chain. It goes at your general TP, or at its own: `//ap ws tp 1500 fell cleave`.
- Sneak Attack and Trick Attack are for one enemy. While one is up it uses your usual weaponskill, and it doesn't use them right before an area one. Other abilities go as always.

| Weapon | Weaponskill | Yalms from your target that count |
|---|---|---|
| Great Axe | Fell Cleave | 4 |
| Sword | Circle Blade | 4 |
| Hand-to-Hand | Spinning Attack | 4 |
| Scythe | Spinning Scythe | 4 |
| Dagger | Aeolian Edge or Cyclone | 8 |
| Staff | Cataclysm or Earth Crusher | 8 |

With two to choose from it takes the first one you have. `//ap area use cyclone` picks the other. Shockwave is left out because it puts enemies to sleep, and Sonic Thrust because nobody is sure how wide it hits.
It can't know about an enemy that fell asleep before AutoPilot was loaded or while you were far away. An enemy it saw fall asleep counts as asleep until it is hit, acts, or the game says it woke up, or for 5 minutes at most.
The sizes come from BG Wiki. Where it has none, and for where the circle is centred, they come from the LandSandBoat server, so they may be a little off.

## Songs, rolls, geomancy and runes

Each has its own page in `//ap ui` when one of your jobs can use it, and a command. They start switched off.

- **Songs** (`//ap song`): up to five in your order, sung again before they end. Nightingale, Troubadour, Marcato and Clarion Call go with them, and Pianissimo for songs on one person.
  A third or fourth song needs an instrument that adds songs. Pick "songs to make room", and let your GearSwap put that instrument on for them.
- **Rolls** (`//ap roll chaos > samurai`): doubles up to the total you choose and stops on the lucky number or 11. Uses Snake Eye, Crooked Cards and Fold, and Quick Draw if you pick an element. While Bolter's Roll is up it starts no other roll until you engage or stand still in a fight, unless Bolter's Roll is one of your two. `//ap roll now` starts your rolls right away, like before a boss.
- **Geomancy** (`//ap geo`): your Indi spell, then a luopan in fights, then Entrust. Buffs and debuffs below it in your order don't slip in between them. Full Circle when the luopan is too far away. `//ap geo engaged on` keeps all of it, and Bolster, for when you engage yourself.
- **Runes** (`//ap rune ignis ignis lux`): keeps them up. Abilities that need a rune wait for one.
- **Dispel** (`//ap dispel`): when the game says the enemy got a buff.

## Blood pacts

`//ap pact volt strike` does all of it: calls Ramuh, sends it at your target with Assault, and does the pact. It knows which avatar each pact belongs to, and leaves out what is done already,
so the same command works again and again. Another avatar is released first. In a game macro, write `/console ap pact volt strike`.

- It works with Auto on or off. Auto waits until the pact is done.
- The first letters are enough, like `//ap pact volt`. `//ap pact ramuh` only calls the avatar, and `//ap pact list ramuh` shows its Rage and Ward pacts.
- Pacts on an enemy go on the one you had targeted when you typed it. The others go on you, or on the party member you target if the pact allows that.
- `//ap pact assault off` leaves out Assault. `//ap pact stop` stops halfway.
- Stand still while it calls the avatar. If the pact timer has more than 10 seconds left, it says so and does nothing.

## Summoning Magic skill-ups

`//ap skillup` calls every avatar and spirit you know, one after another, and releases each one as soon as it is out. Every call is a chance at a skill-up. When MP runs too low for the cheapest one, it rests and gets up again once MP is full.

- Ward pacts count too, so when the Ward timer is ready it has the avatar do its cheapest ward on you (like Healing Ruby or Aerial Armor) before the release. `//ap skillup nowards` leaves them out. Rage pacts need an enemy, so it leaves those alone.
- No enemy is needed. Avatars can't be called in towns, so go to a quiet field first: resting near enemies that aggro is risky.
- `//ap skillup 400` stops when Summoning Magic reaches 400. `//ap skillup stop` stops it, and either way it tells you how many calls it made and how far the skill went.
- It works with Auto on or off. Auto waits while it runs. Stand still while it casts.
- A summon that doesn't come out three times is left out. If none comes out, it stops.

## Skillchain modes

| Mode | What it does |
|---|---|
| `off` | Weaponskills only |
| `auto` | Closes a chain off any weaponskill it sees, yours or anyone else's |
| `custom` | Your own order, set on the page or with `//ap chain`. If somebody else's weaponskill comes in between and your next step doesn't fit on it, it closes that with one that makes at least a level 2 skillchain, like Fusion or Light. While your order is empty for the weapon you hold, it works like `auto` |
| `2` to `6` | Plans a chain that long with your weapon, saves TP for it, and shows each step in order |

Solo chains need 1000 TP again before the window shuts (about 10 seconds at first, shorter each step).
If TP comes too slowly the chain ends early and it plans a new one.
Chains of 3 or more steps wait for 2000 TP first, unless you gave the first step of your own chain its own TP. If TP stops rising for 10 seconds, they start with what you have.

An enemy that is nearly dead gets your strongest weaponskill instead of the start of a new chain, and without waiting for 2000 TP. That is for your own order and for planned chains.
Nearly dead is when two of that weaponskill would take what it has left. It goes by what your weaponskills did to that kind of enemy before, so a new kind gets your chain as always.
A chain that is already going is finished first. `//ap sc finish off` stops it, or the switch on the Weaponskills page.

Full Break, Armor Break, Weapon Break and Shield Break are used once on each enemy, as they do little damage and what they leave on it stays for minutes. Somebody else's counts too.
Your own order goes on with the next step, and the one after the break opens the chain. It uses a break again after 2 minutes.
On an enemy that four of your strongest weaponskill would kill, it leaves them out. `//ap sc breaks off` stops this, or the switch on the Weaponskills page.

When it closes a skillchain with one weaponskill, it picks the one that does the most together with the skillchain. So Upheaval with Fusion can go before Ukko's Fury with Light.
It goes by what your weaponskills did to that kind of enemy before. Without numbers yet, or with Enemy records off on the Config page, it makes the highest level it can.

Each weapon type has its own chain. Aeonic weapons such as Chango are supported: Upheaval has Light too then, so it can
follow Light or another Upheaval. With aftermath up that makes Radiance. With the game connected, the page goes by the weapon you are holding.

If the game refuses the same link twice, AutoPilot stops trying it until you reload, and says so in its log.
A link that has worked for you since you loaded AutoPilot is never given up, as others in your party can spoil one by using a weaponskill in between.

### Repeat one weaponskill instead

To zerg with one weaponskill, turn off "Auto skillchain" on the page and pick it, or type `//ap spam savage blade`.
This is remembered for each weapon type, so Sword can repeat Savage Blade while Great Axe keeps its chain.

## Trusts

### One preset for every job

Set your trusts up once, and every job can call them. Type `//ap trust preset on`, or switch on **Preset for every job** on the Trusts page.
From then on each job that has no trust list of its own uses the preset, as long as Auto is on. Lists you already made for a job stay as they are.

A preset is a list, and each step in it is one trust: a role (`geo`, `brd`, `tank`, `rdm`, `whm`, `cor`) or a trust by name.
A role is filled with one you have learned, and one that is out already counts. It starts with two geomancers, two bards, a tank, a red mage and a healer, in that order.
You can only have five, so the red mage and healer come when you haven't learned some of the others. With other players in your party there is less room, and the last ones stay home.

- **Change it**: `//ap trust preset set geo, geo, brd, brd, tank`, or with names, like `set Sylvie, Joachim, tank`. `//ap trust preset add whm` and `remove whm` change one.
- **See who it picks now**: `//ap trust preset`.
- **More than one**: `//ap trust preset new Sortie` makes a copy and switches to it. `//ap trust preset main` goes back.
- **A job with its own list** can use the preset too: `//ap trust use preset`. Its list is kept, and `//ap trust use own` goes back to it.
- **No trusts on this job**: `//ap trust off`. The other jobs still use the preset.

The presets are kept for each character, in `data/NAME_trusts.json`.

### Priorities with other players

With other players in your party there isn't room for all your trusts. Say who gets a place first, and it counts for every job, with a preset or a list of its own:

- `//ap trust priority monberaux, sylvie, cornelia, joachim, ulmia`: from the left. The places that are left after these go to the others you use.
  A healer like Monberaux stays home when a White Mage is in your party, or you are one. Players take the place of a trust with their job, so with a Bard there is one bard trust less.
  `//ap invite role <name> healer` says that somebody on another job heals.
- `//ap trust first cornelia`: out of those that get a place, she is called before the others. The sooner you call a trust, the closer it follows you.
- `none` instead of names empties one, and without names it says what you chose. Both are on the Trusts page too. Trusts that are already out are not sent away for it.

### A list for one job

Pick up to five on the Trusts page (type a name, job or role to search), or get them out yourself and type `//ap trust save`. With this on, Auto calls any that are
missing, from the top of the list down, while you are out of combat and standing still. Any that fall are called again after the fight.

The list shows each trust's job and what it does in a party, like RDM/WHM, support.

Auto has to be on. The Trusts page says what it is waiting for, if anything.
It waits while you are fighting, while enemies are on you, while you are Invisible or silenced, and in a party where someone else is the leader.
If trusts come before combat in your [order](#priorities), Auto calls them before it starts a fight. One that doesn't come out is tried once more first.
It doesn't wait for a trust that is still recharging, or when an enemy is already on you.
When it was only too soon after a fight, it calls again a few seconds later, before the next fight.
When somebody leaves or loses their connection, the game can keep their place for a while. AutoPilot fights on, and tries again between fights, at most 3 minutes apart, until the trust comes out.
If the game refuses, for example in an area that doesn't allow trusts, it fights without them and tries less and less often.
The [Diary](#diary) says which trust didn't come out, and what the game said about it.

## Magic

Cures, status removal, buffs and the abilities that go with them, for any job that has the spells. Each part has its own switch
on the Healing and Buffs pages, and all of them start off.

- **Cures**: anyone below 75% HP gets the smallest cure that does the job. Below 40% they are in danger: they go first and get the
  strongest cure they need. Curaga is used when 3 or more are below 80% and close enough together. You can change all of these numbers.
  When 3 or more close together are in danger, Curaga goes before a cure for the worst one, even if you put Cures first on the Priorities page.
  A Curaga that heals less than half as much as that cure waits.
- **Who to look after**: you, players in your party, trusts, and the rest of your alliance. This is for cures and removing status effects.
  Your own party goes first unless someone in the alliance is in danger. Curaga, Erase and buffs only work on your own party.
- **Remove status effects**: Cursna, Stona, Paralyna, Erase and so on, in the order of the list. Sleep is woken with a cure.
  In a fight it leaves what an enemy's aura puts on you or your party, as that comes straight back. Doom is always removed, and the rest once the fight is over.
  A Dancer uses Healing Waltz, for 200 TP, and other jobs with Dancer as support job do when no spell of theirs is ready. It takes off one effect and the game picks which.
  It can't take off Doom, Petrification, songs or helixes, and leaves what an aura puts on you, as that comes straight back.
  While a skillchain is open it keeps your TP for that, unless the effect is under High. If nothing came off, it waits longer before each new try.
  They start in the same high, normal and low groups as Silmaril: Flash, Burn, Frost, Choke, Rasp, Shock, Drown, Requiem, Nocturne and lowered stats go last.
  - **Charm**: a charmed player fights for the enemy, and no spell takes it off. So they are put to sleep with Sleep II, Repose, Sleep or Foe Lullaby,
    and again if they wake up while still charmed. They get no cures or buffs until it is over. Then they are woken as usual, if you have a cure.
  If a spell doesn't help, it waits longer before each new try. Doom is always tried again.
- **Raise**: raises players who are knocked out, in your party first and then the alliance, with the strongest spell you picked that is
  ready. Pick any of Arise, Raise III, Raise II and Raise. It gives people two minutes to accept before trying again, and leaves
  them alone if someone else is raising them. It can wait until the fight is over, and stops below 30% MP. Cures come first.
- **Buffs**: pick the ones you want and they are cast again when they wear off, in the strongest version you have. Press Edit to choose
  who gets one (you, everyone, or only some people) and whether it is only for fights, or only for outside them. Buffs stop below 30% MP, to save it for cures.
  - **Leaving buffs to others**: Protect is left to a Paladin, Refresh to a Red Mage and Regen to a Scholar, until somebody has gone 45 seconds without it.
    Haste is left to a Red Mage for as long as a player with that job is in your party and on their feet. Without one, you cast it. `//ap buff leave off` stops all of this.
  - **Barspells follow the enemy**: tick one barspell for an element, and one against a status effect if you like. When an enemy you are fighting starts to cast,
    you get the one that helps against that spell instead: Baraera for Aeroja, Barsilencera for Silence. If it mixes them, the one you have on stays
    while it still helps, until two spells in a row need the other or the enemy it was for dies. Three minutes after its last spell, the one you ticked counts again.
    They keep the step (high, normal or low) of the one you ticked. In the high step, one you need right now also goes before cures,
    unless someone is in danger (below 40% HP, or what you set for cures). Turn it off with **Barspells follow what the enemy casts** on the Buffs page.
  - **Ask for buffs**, on the Buffs page or with `//ap buff ask on`, asks in party chat for what you go without: a Red Mage for Refresh and Haste,
    a Bard for Ballad, all in one line. It uses the game's auto-translate words for all of it, like `{Haste} + {Phantom Roll} {please}`, so Japanese players read it in Japanese. It starts once your party has been fighting for a minute, and asks again every minute
    until you have it. Going to the next enemy within 15 seconds counts as the same fight. Trusts are not asked, nor for a buff you keep up on yourself, unless you leave it to them.
    Refresh does nothing while Sublimation is on, so Sublimation waits up to 5 minutes for the Red Mage. After that it goes on, and Refresh is not asked for while it is on.
    On a job that fights with its weapon (WAR, MNK, THF, DRK, BST, SAM, NIN, DRG, DNC and PUP) it asks for what helps your hits instead: Haste from a Red Mage, or a White Mage if there is none,
    songs from a Bard, rolls from a Corsair, Geomancy from a Geomancer, Boost-STR from a White Mage, and Protect and Shell. One song or one roll that helps a fighter is enough.
    It asks for Haste every minute, and for the others three times at most, until you have had them. A Dark Knight also asks for Refresh and Ballad.
    It is off until you switch it on, for each job, and only works while Auto is on.
  - Dark Knights can also pick the **Absorb** spells (the stats and accuracy) and **Drain II**, which uses Drain III too. These are cast on the
    enemy you are fighting, and again once the buff they give you is gone, but not within a minute. A sleeping enemy is left alone.
- **Abilities that help**: Afflatus Solace, Light Arts, Addendum: White and Sublimation are kept up. Divine Seal is used right before
  curing someone in danger, and Divine Caress right before removing a status effect.
  - **Afflatus Misery when you are alone** is for a White Mage who fights with only trusts, or with nobody. It is off until you tick it under Afflatus Solace
    on the Healing page, or type `//ap helper misery on`. Misery is then kept up in place of Solace. While it is up, Cura heals more after you have taken a hit,
    the most after one of 200 damage, and that is used up by the next Cura. Auspice then also adds light damage to your own swings and accuracy when you miss,
    if you keep Auspice up on the Buffs page. You go without what Solace gives, like the Stoneskin from its cures.
    - Several hurt people get Cura, with the numbers under Cura, also while Enable Cura is off. Cures have to be on. Someone in danger still gets a Cure.
    - As soon as a player is in your party or alliance, even in another area, it goes back to Solace and the usual cures. In a fight it only changes when a player joins or leaves.
  - **Accession** spreads one spell to your party, for double MP and one stratagem, while Light Arts or Addendum: White is up. It is used when
    several people share a status effect, when several are hurt and you have no Curaga ready, and for buffs you tick it for under Edit.
    The Buffs page lists those buffs under **Accession first**. The one at the top gets your stratagems first. While it is still needed, the ones below
    wait. Without a stratagem left, a buff for your party waits for the next one, for up to 3 minutes, and then goes round one person at a time.
    Buffs you only cast on yourself, like Stoneskin, don't wait: you get them at once. You can also keep your last stratagem for status effects and cures.
    With **Call my party in first**, it says "Gather together. Accession" in party chat before it spreads a buff, in the game's auto-translate words.
    It only does that when another player who needs the buff is too far away to get it, but within 30 yalms of you, and once a minute at most.
    It waits until they are close, or 6 seconds, and then spreads it anyway. Cures and removing status effects never wait for this. It is off until you switch it on.
  - **Martyr** heals a party member below 30% HP at once, for a quarter of your HP. Only while you are above 60% HP and cures are on.
  - **Devotion** gives MP to a party member below 30% MP, for a quarter of your HP. Only while you are above 70% HP. You can name who gets it.

It only casts while you are standing still. If AutoPilot is running for you, it stops first, but it never stops your own running.
It waits while you are silenced, asleep, out of MP, resting or riding a mount, and skips spells you don't know, can't use on this job or that are
still recharging. If the game refuses a spell, it tries less and less often. While you are Invisible and not fighting, it only casts for
Doom or someone in danger.

The starter profiles have these filled in for jobs with magic, with every main switch off until you turn it on.

## Your turn

Press something yourself while Auto is on, and it goes next: a spell, ability, weaponskill, ranged attack or item, typed or from a macro.
AutoPilot finishes what it is on, starts nothing new, and your command goes to the game. Then Auto carries on where it was. The box says `Your turn: Warp Ring`.

- **Press it as often as you like**: it goes off once. Another command takes the place of the one that waits.
- **A Warp Ring or anything else you put on to use**: AutoPilot waits until it is ready, and the ring stays on. `//ap gs warp` puts it on for you, then uses it.
  Putting it on with `/equip` in a macro also makes it wait. Gear that has to be on for more than a minute first is not waited for.
- **It can't work**: AutoPilot says why once, like not enough TP or not ready for 3:20, and carries on. It never sends your command a second time.
- **Somebody is about to die**: one cure can still go before yours. That is anyone your [cures](#magic) count as in danger, below 40% HP.
- Turn Auto off or change zones, and what was waiting is forgotten.

It can't tell your keys from another separate addon that types commands by itself, so those go first too.

## When a GM writes to you

When a GM writes to you, in a tell or anywhere else in chat, everything AutoPilot does by itself stops at once. A red box says:

> A GM wrote to you at 21:14. AutoPilot has stopped everything. Read your chat and answer yourself. Type //ap gm ok when you want to use it again.

**AutoPilot never answers a GM.** You do that yourself.

- **What stops**: Auto, your camp, pulling, following, routes, crafting, fishing, skill-ups, blood pacts, inviting and Level Sync, calling trusts, lines in party chat,
  and a key press that waited for [its turn](#your-turn). AutoRA, AutoJoin, Treasury, SellNPC and Pouches stop too.
- **What you do by hand still works.** GearSwap keeps changing your gear for it, but uses no items. If you were fighting, your character keeps swinging until you stop it, as when you turn Auto off.
- **It stays stopped** after a reload, an update, zoning, another job and logging out. Each of your characters has its own.
- **Only `//ap gm ok` ends it.** `//ap on`, your Auto key, the page and "follow me" from another game window say why they don't work now. After `//ap gm ok` nothing you had going starts again,
  and what was waiting is forgotten. Turn on what you want yourself. Your settings stay as they were, so a friend's next tell can get an invite again, and AutoJoin takes the next one.
- `//ap gm` says how it is now. `//ap gm test` stops everything for real, with a box that says it is a test, so you know what to expect.

It goes by the mark the game itself puts on a GM's line. A player with GM in their name, or people who talk about GMs, don't stop it.

What it can't do:

- A command that Windower already has in line, like the next part of a macro with waits in it, can't be called back.
- A party invite only gives a name. If a GM invites you before they write anything, AutoJoin can't tell, and goes by your list.
- A synthesis that has begun ends as usual, and a fish on the line stays there until you deal with it. With the stamina bar on, the game may still reel in one that was nearly done.
- It stops AutoPilot and what is built in. Other addons you load yourself, like Silmaril or a separate GearSwap, go on, and so do your characters in other game windows.
The switch is on the Config page, under Fighting, and `//ap yourturn off` does the same.

## Medicine and food

Medicine and food each have their own page, switch and place in the order.

Each item on the Medicine page has its own reasons to be used: status effects, HP, MP or TP below a number.
Adding one fills in its usual reason. Press Edit to change it. You can only pick what that item can fix, so Remedy offers
five effects and Echo Drops is always for Silence.

Temporary items work too. Healing Salve is for your pet's HP. Drinks, tonics, buffers and reraise items are used while you don't have
what they give, so Monarch's Drink waits until you have no Regain. Most of those start as "only while fighting".
Clear Salve and Super Revitalizer can't be added: the addon can't tell when they are needed.

- Items are checked from the top down. Doom always comes first.
- Food is eaten when none is active: the first one on the Food page that you are carrying.
- While Auto is on and food is switched on, AutoPilot says once when you have 2 or fewer left, "Low on food: 2 Grape Daifuku left",
  and once when you have none: "Out of food: no more Grape Daifuku". All the food that is on in your list counts together.
  It says it again after you had more than 2 and ran low again.
- The Supplies box in the game shows food and medicine that is on and that you have 2 or fewer of, next to Throwing Tomahawks, Angons and ninjutsu tools.
  Medicine you only get inside a battlefield, like Lucid Potions, is left out. What doesn't stack, like elixirs and potions, only shows when you have none. `//ap overlay supplies off` hides the box.
- Only items in your inventory (or temporary items) are used, and you need to be standing still. If AutoPilot is running for you, it stops first.
- If an item is used up but doesn't fix the problem, it waits longer before each new try. Doom, HP and MP are exceptions.
- Nothing except a Doom cure is used while you are Invisible.

## Priorities

When several things could be done at once, the Priorities page decides which goes first. It starts as cures, removing
status effects, raising, medicine, food, trusts, abilities, magic bursts, weaponskills, debuffs, buffs, then combat. Medicine for Doom always comes before everything, and abilities still wait when they would make you miss a skillchain.

Each one has the same on and off switch as on its own page, and a line saying what it is set to. Press the name to go to its settings.

Combat is starting fights and moving. Anything above it can stop AutoPilot's running, like a cure on the way to an enemy.
Anything below it that needs you to stand still waits until it gets there. Last is how it worked before it was in the list.

"Hold back" stops some things until a problem is gone. It starts with one rule: no weaponskills while you have Doom.
Add your own for any status effect, Weakness or low HP, and hold weaponskills, abilities, healing, buffs, attack magic, starting fights or moving.
Medicine is never held back.

## Reactions

Answers an enemy's move the moment it starts, before anything on the Priorities page. The idea comes from Sammeh's React addon.

- **Stun it** with Stun, Weapon Bash, Shield Bash or Violent Flourish, whichever you have ready. Weaponskills that stun (Brainshaker, Flat Blade,
  Smash Axe, Leg Sweep, Shoulder Tackle, Tachi: Hobaku) only if you allow them. Only enemies your side is fighting.
- **Turn away** from gaze moves. You face the enemy again when the move is over.
- **Stun it, or turn away** does the second when the first isn't ready.

Each rule is for a move or spell from any enemy, or only from one. The game tells AutoPilot when a move starts, but not beforehand which moves an
enemy has. So it writes down each one it sees in `data/moves.tsv`, and the page lists them to pick from.

**Suggested**, on the Reactions page, picks out the moves you have already met that are worth answering: gazes to turn away from, and moves
to stun, like charm, petrify, sleep, terror, amnesia, losing all your buffs or half your HP. It goes by what they did to you and by BG Wiki, and says why.
One click adds each one as a rule: for any enemy, or only for that enemy when it is suggested for what it did to you. It doesn't switch
reactions on for you. AutoPilot knows a short list of well-known ones, like Mortal Ray, Sleepga and Self-Destruct. For the rest, the page reads
the BG Wiki page of each monster family you have met while you are on the Reactions page, one at a time, and keeps a copy for a week.

Each enemy move or spell that reaches you is written down in `data/enemy_moves.tsv`: its damage and your max HP, the debuffs it gave you, how many buffs it took off,
or that it was stopped, and by what you used, with the ID of the enemy. A move is suggested for that when it took 25% of your HP or more at once, left you helpless (or silenced, if you have MP), or took off 3 buffs or more.
The effects are what changed in the 1.5 seconds after the move, so now and then one belongs to something else.

To pick moves before you have seen them, use **Look up a monster's moves** on the Reactions page, or Moves next to a monster on the Zone page. It reads the
monster's family page on BG Wiki when you ask and keeps a copy for a week. Gaze moves come first and can be added as turn away. The others that are worth stunning say so.

What it reads about a family is also shown in the box with enemy moves (`//ap overlay moves on`): a few words under each move, like *Deals fire damage, area*. They are kept in
`data/move_notes.json`, so the page doesn't have to be open while you play. AutoPilot knows a few others itself, like Ward Breach from Ambuscade. A move without any gets what it did to you before, if it hit you. Spells get no words.

It can't stun while you are casting, recovering from a spell, or running yourself. Some moves are over too fast, and some enemies can't be stunned.

## Attack magic

Debuffs and magic bursts, for any job that has the spells. Each has its own page, and both start off.

They are cast on your target while you or your party are fighting it. With no target, they go on whatever your party is fighting, so a healer
can stay back. Enemies claimed by others are left alone.

- **Magic bursts**: when anyone makes a skillchain on that enemy, it casts spells of the right element until the 10 seconds are over.
  - Choose how many spells per skillchain, from 1 to 6. How many really fit depends on your casting speed: usually two, or three with fast casting.
  - The first spell on your list that fits the skillchain is cast, in its strongest version that is ready. The next one uses a different version or
    the next spell, like Holy II, then Holy, then Banish III.
  - You can leave out single versions, for example Thunder V because it is slow.
  - It learns how fast you cast, and skips a spell that wouldn't land in time. Another weaponskill on the enemy ends the burst early.
  - **Each burst** can have its own settings on the page: your own list, any element, one element first, only one element, or an element you pick
    for each kind of skillchain. Also the type and tier of spell, a wait, how late it may start, MP, the enemy's HP, and Elemental Seal or Ebullience first.
    A burst with nothing to cast is passed over for the next one.
  - "Debuffs first" uses one of them for a debuff you picked, because those land more easily in a burst.
- **Debuffs**: Dia, Slow, Paralyze, Addle, Silence and more, in the order of your list, and again when they wear off.
  - If the enemy resists, it waits longer before each new try. If it is immune, that debuff is left out for that kind of enemy.
  - Black mages also get Burn, Frost, Choke, Rasp, Shock and Drown. Each one removes another, so three fit at once: Burn, Choke and Shock,
    or Frost, Rasp and Drown. With all six on, it goes by your order and never replaces one that is still on.
  - It doesn't cast on enemies below 25% HP, and stops below 40% MP. A sleeping enemy is never woken.
  - Dia and Bio can't both be on an enemy, so it leaves the one that is there.

White magic only bursts on Light, Fusion and Transfixion skillchains. With another element you need the black magic of your jobs.

## Moving and starting fights

All of this is off until you turn it on, on the Combat page or with the commands below.

- **Attack** decides which enemy it fights. On the Combat page you pick **Aggressive** (`any`), **Passive** (`party`) or **Selective** (`list`). The note under it says what the one you picked does.
  The other modes still work with `//ap fight`, and the page shows one while your profile uses it. Apart from `assist`, it leaves enemies claimed by others alone:

  | Mode | What it attacks |
  |---|---|
  | `off` | Nothing. You start each fight |
  | `target` | The enemy you target |
  | `party` | Enemies already fighting you or your party, including one that has hit any of you before anyone has hit it back. It never starts a new fight |
  | `assist` | Whatever one other player is fighting, once they start |
  | `list` | Enemies on your list, one after another, and anything already fighting you or your party. It leaves the rest alone |
  | `any` | Any enemy, one after another. The ones on your list go first, then the nearest |

  `list` and `any` start new fights by themselves and finish off whatever is already fighting you first.
  An enemy counts as fighting you for 30 seconds after its last attack, spell or move on you, your party or your pet.
  If you stop attacking, they stay stopped until you target another enemy, or turn Auto off and on.
  It attacks in one go, the way Silmaril did: it doesn't wait for your cursor to get there, and it starts running in straight away,
  before the game shows you fighting. If the game ignores the attack, as it can when the enemy has only just appeared, it tries again right away,
  up to 5 times, and then waits a little longer each time. The [Diary](#diary) says so when an attack took more than one try, and why if the game gave a reason.
  With "Seconds before it attacks" above 0, or Pull on, it targets the enemy first and waits.
- **Within this many yalms**: how far away it may attack from, 1 to 30. It starts at 20. The game says "out of range" until you
  have run up to the enemy, so use a smaller number to see less of that.
- **Camp**: with "Stay near my camp" on, it only picks enemies within the distance you set from your camp, 25 yalms to start with.
  It also stops following one that goes more than 5 yalms past that, and walks back to camp after each fight unless you turn that off.
  Your camp is where you stood when you turned Auto on, until you zone or set it again with `//ap camp here`. It fights what is already hitting you, wherever you are.
  Camps work in every mode but `off` and `target`.
- **Pull**: with "Pull enemies before attacking" on, it brings each new enemy to you instead of running in. Make a list of what to pull with:
  any ability or spell that goes on an enemy, like Provoke, Flash or Dia, or Ranged attack. It uses the first one that is ready, and waits for one if none are.
  - Right after a kill the game can ignore targeting for some seconds. It then keeps trying the nearest enemy, and only goes on to the next one after about 5 seconds.
  - It runs until the enemy is in reach (about 16 yalms for Provoke, 20 for spells, 24 for a ranged attack), then pulls.
    If the pull is still recharging, it runs there meanwhile and pulls as soon as it is ready. With a camp, it waits at the camp instead.
  - If the game ignores the pull, as it can when the enemy has only just appeared, it tries again right away, up to 5 times. After that it waits a little longer each time.
    With an ability, like Provoke, it runs closer while it tries again. Spells and ranged attacks need you to stand still.
    The box, the recent list and the [Logs](#logs) page say how far away you were and the game's reason, like `too far away` or `you can't see it`, if it gave one.
  - With a camp, it walks back there and attacks when the enemy arrives. Without one, it waits where it pulled from, for up to 12 seconds.
  - It only pulls in the `target`, `list` and `any` modes, and never what is already fighting you. Set "Within this many yalms" high enough to see enemies that far away.
  - Something on your list that your jobs can't use is passed over. If none of them can be used, it attacks the usual way.
- **Enemy list**: add an enemy by name for every one of them, or by ID for exactly one. With the game connected, the Combat page shows
  the enemies around you with their IDs, ready to add. The order is who goes first. `Never attack` leaves one alone in every mode.
  Under Met before is every enemy you targeted, or your party claimed or killed, with how often, where and when. So you can add one that isn't around now.
  AutoPilot keeps the latest 500 for each character, in `data/NAME_enemies.json`.
  With the game connected, you can type the hex ID a wiki gives for a placeholder, like `176`, while you are in its zone. It finds the enemy and
  fills in its name, also when you never met it. `176` can also be a normal number, which is another enemy, so it may show two to pick from.
  Each enemy's ID in the lists has its hex ID next to it.
  The short ID some addons show (the enemy's index, like 192) works too, but means a different enemy in each zone.
- **Run to the enemy**: with "Get close enough to hit" on, as it is at first, it stops about 1 yalm from the enemy's edge. Turn that off
  to choose your own distance, and to back away when too close. It runs in a straight line at the enemy, as Silmaril did, and doesn't
  step aside. It can't see walls, so if it gets no closer for 10 seconds it stops and waits 15 seconds. In `list` and `any` it stops attacking instead, and picks another.
  It leaves that enemy and any within 4 yalms of it alone for a minute, or two minutes if it fails there again. Moving 30 yalms away,
  zoning, or turning Auto off and on ends that sooner. With nothing else to attack, the box says so, like
  "Skipping Locus Dire Bat: couldn't get to it, trying again in 45s". Distance is from the enemy's edge to yours. Weaponskills need about 3 yalms.
- **Abilities on the way**: once it has attacked and is running to the enemy, it uses your abilities that go on an enemy as soon as each one reaches,
  like Provoke from about 15 yalms. The box says "Provoke on the way to Sinewy Matamata". There is nothing to switch on: it does this with every such ability you have on.
  - If the enemy isn't on you yet, Provoke goes before Hasso, Berserk and the like. The rest of the run is for those.
  - If the game refuses it, it tries again right away while you get closer, up to 5 times. After that it waits 5 seconds first.
  - Abilities with a short reach, like Shield Bash and steps, still wait until you are next to the enemy. Jumps go from about 7 yalms, Tomahawk and Angon from about 9.
  - It never does this to an enemy somebody else has claimed, or to one it couldn't get to before.
- Weaponskills wait until you are about 2.7 yalms from its edge, or closer while it is moving away from you. If the game refuses one,
  AutoPilot gets closer before it tries again.
- **Stand**: behind, in front, left or right of the enemy. If it keeps turning to face you, AutoPilot stops trying for 15 seconds.
  Going around an enemy or backing away releases your target lock.
- **Keep facing the enemy**: turns you back when you are standing still. Running to the enemy always does this too, so the page only shows this switch while running is off.

## Walking a route

The game only shows enemies within about 50 yalms, so AutoPilot can't look through a whole zone from one spot. Walk a path once instead, and it walks that path again and again,
fighting what it finds along the way. It is on the Combat page under Route, or use these commands:

1. Set Attack to Selective or Aggressive, and turn on "Run to the enemy". On Passive it never starts a fight, so a route won't start.
2. Type `//ap route record Matamata loop` and walk your path, with Auto off. End within 8 yalms of where you started and it goes round. Otherwise it walks to the end and back.
3. Type `//ap route stop`. The route is saved for this zone.
4. Type `//ap route start` near the path. That turns Auto on too. `//ap route stop` or `//ap off` ends it.

**Stay at the keyboard and watch it, above all the first few times round.** Square Enix doesn't allow automated play. Running around a zone by itself is easier for other players and the game's staff
to notice than standing at a camp, and it can cost you your account.

- **What it can't see**: walls, ledges, doors and zone lines. It only knows the ground you walked, so keep well away from zone lines, ledges and tight corners.
- **Fights**: it picks enemies by the usual rules, no further from the path than "Within this many yalms", and leaves those claimed by others alone. After a fight it goes back the way it came to where it left the path.
- **Resting**: below 75% HP it stands still and starts no new fights until you are at 90%. It doesn't kneel to rest, so that takes cures, regen or medicine.
  It also waits while it can call your trusts. One whose timer is still running is called later, along the way.
- **It stops** when Auto goes off, your HP drops below 25%, you are knocked out, you zone, it is stuck, or the game moves you somewhere else. Also after 3 minutes of waiting for HP, or for an enemy that is on you
  but doesn't come. It never starts again by itself, also not after a raise. Only the walking stops: Auto stays on, unless it was Auto that went off.
- **Starting**: stand within 15 yalms of the path. It starts at the nearest point.
- **Zone lines**: if you zone while recording, the recording ends, and what is within 30 yalms of that spot is left off.
- **Camp, follow and pull**: your camp is ignored on a route, and is where you stand once it stops. It won't walk a route while you follow somebody. Pull works as always.
- The box says what it is doing, like `Route: point 12 of 40, looking for enemies`.
- Routes are kept for each character in `data/NAME_routes.json`.

## Inviting players by tell

Friends can join you while you farm, without you stopping for it. They send you a tell, and AutoPilot does the rest. It does the work of the addon PartyManager by Frodobald, so unload that one if you have it.

Switch it on with `//ap invite on` and say who may ask with `//ap invite add <name>`, or use the Party invites page. Anyone else is ignored. You have to be the party leader.

1. They send you a tell with `inv` or `invite` in it. Choose another word with `//ap invite word <word>`. They can say what they come as too, like `inv healer`:
   `dps`, `healer`, `tank`, `support`, `geo`, `brd`, `cor`, `rdm`, or `carry` for somebody who only comes along.
2. They get a tell back. You finish the fight you are in, and no new one starts.
3. Your trusts are sent away, and they get the invite. They have 3 minutes to accept, and then 10 minutes to get to you. After that it goes on without waiting for them, and nobody is kicked.
4. With Level Sync on, it syncs to them (`//ap invite sync joined`), to the lowest level in the party (`lowest`) or to one player (`sync <name>`). It starts off.
5. The game lets nobody call trusts for 2 minutes after that. Then yours come back, and Auto goes on fighting. Stand still for that.

- **Which trusts come back** goes by who is in your party:
  1. With no healer among you, a healer first. That is Monberaux, or the next one you have learned.
  2. Then Cornelia, and then Sylvie (UC). Change who comes first with `//ap invite first monberaux, cornelia, sylvie`, or `invite first none`.
  3. Then the others you use: your list for this job or your [trust preset](#trusts). When you call trusts by hand, those that were out before, also with Auto off.

  Players fill their own role, so with one geomancer in your party, one geomancer less is called. Your lists and presets themselves don't change, and without other players they work as always.
- **How many of each**: at most 5 to carry, 2 healers and 3 DPS, you included. `//ap invite limit carry 1` changes one. Somebody who doesn't say what they are counts as DPS until they are there, and then by their job.
  `//ap invite role <name> tank` changes what somebody counts as.
- **Somebody leaves**: trusts fill the place, as always. If they were the one you were synced to, it syncs again with `lowest` or a name.
- **Somebody joins another way**, like by your own invite: with Level Sync on, it is set again if it has to change. It ends the fight and sends your trusts away for that, as in the steps above.
  With `lowest` it waits until the game has told the level of who joined, and does nothing if you all have the same.
- **Level Sync for the party you are in**: `//ap invite sync now` sets it right away, to the lowest level, or to the player you chose with `sync <name>`. `invite sync now <name>` syncs to somebody else this once.
  It works with inviting off too, and there is a button for it on the page. You have to be the party leader.
  `//ap invite levels` says everybody's level and master level, the lowest first. Of somebody who is anonymous it can't know them.
- **More than one character**: your other characters in the party, in other windows with AutoPilot, start no new fights while it is busy. So it works when another one pulls.
- `//ap invite now <name>` invites somebody without a tell, and `//ap invite stop` stops halfway. It stops when you zone too.

What you chose is kept for each character, in `data/NAME_invites.json`.

## Following another player

On the Combat page under Follow another player, or with a command: `//ap follow <name>` runs after another player, like Silmaril's follow, whether Auto is on or off. A few letters of a party member's name
are enough, and `//ap follow t` follows the player you target.

- It starts running when they are more than 1 yalm past the distance you set (2 yalms to start with, `//ap follow 4` for 4) and stops at it.
- It waits while you fight, rest, are knocked out or the moving is held back, and while they are knocked out, out of sight or more than 50 yalms away.
- It steps around what is in the way: it can't see walls, only that it isn't getting any closer, so it tries left and right, a little further each time. If it still can't get there, it tries again 3 seconds later.
- **Zone lines**: when you play more than one character on this PC, each in its own game window with AutoPilot, the one you follow tells the others
  when it walks into a zone line. Followers in the same zone within 25 yalms of that spot run to it, and keep following on the other side.
- `//ap follow me` makes your characters in the other game windows follow this one. `//ap follow me off` stops them.
- Following stops with `//ap follow off` and when you log out. `//ap follow on` follows the same player again.

## The zone you are in

The Zone page shows what BG Wiki knows about where you are: the fish and the skill each one needs, NMs and monsters with what they drop, people and quests. It changes when you zone.

- Press a heading, like Fish or NMs, to fold that section shut or open it again. Your browser remembers it, for every zone. People and Quests start shut.
- Press Keep next to a fish to add it to your fishing list.
- A name opens its page on BG Wiki. Names without a page there aren't links. The same goes for what quests give you. AH next to an item opens its prices on FFXIAH, for items the auction house takes.
- The Adoulin NMs that leave a Treasure Box or Chest, like Ironhide Matamata, are under NMs too. BG Wiki has them on pages of their own and mostly not in its list of the zone, so AutoPilot reads those pages as well.
- **NMs** comes first, and also says what is happening right now, about once a second while the page is open:
  - For those Adoulin NMs it says the same as the [hunt helper](#hunt-helper)'s box in game: when each one can be back, whether to kill its placeholder, and what you still miss from it. Switch the hunt helper off and the list stays, without the timers. All of them stay in this list, also the ones you left out on the Hunts page. Choose what to hunt opens that page.
  - Any other NM says `near you` when it is within about 50 yalms.
  - `You last killed it` is for kills by you or your party. It starts counting from this version, so older kills have no date.
  - The game doesn't show AutoPilot what is farther away, so the page can't tell you an NM is up on the other side of the zone. If someone else kills one while you are away, its timer is wrong.
- Monsters that attack you come first. "Not known" means the wiki doesn't say, so be careful around those.
- Players write the wiki, so things can be missing or wrong. The link at the top opens the whole page. A few battlefields and special areas have no lists.
- Your browser asks bg-wiki.com for the page, only while the Zone page is open. It keeps a copy and asks again after a week, or when you press Read it again.
- The wiki sometimes turns programs away. Then the page shows its last copy if it has one, and the link still opens the page in your browser.

## Fishing

1. On the Fishing page, pick what to keep and which bait to use. Anything else that bites is let go.
2. Stand at the water, then press Start fishing or type `//ap fish on`.

- The Bait card shows how many you have of each bait you picked, and a button for every other bait in your bags: press one to add it.
  Bait in your satchel, sack or case is shown too, but move it to your inventory before you fish, because it can't be put on from there.
- It puts your rod and bait on from your inventory or any wardrobe, casts, and reels in or lets go. With a full inventory, it moves your catches to your satchel, sack or case.
- With GearSwap, it locks the range and ammo slots while you fish, so your rod stays on, and unlocks them when it stops. The rod stays on after that too, until you fight or type `//gs c fish`.
- Everything else AutoPilot does waits until the fishing stops, because doing anything else ends it. Auto can be on or off, and towns are fine.
  It also waits while you fish by hand.
- To fish by hand, put your rod and lure on and cast. With the GearSwap inside AutoPilot they stay on until you fight, pick another weapon mode or take the rod off.
  `//gs c fish` puts your rod on, on any job, and takes it off again. It uses the best rod you carry, or the one you pick with `//gs c rod lu shang`.
- The page shows how many you caught and why it stopped, for example a full inventory, no bait left or an enemy attacking you. If Auto is on, it carries on
  from there.
- Your fishing skill-ups are counted from when you logged in or loaded AutoPilot, also when you fish by hand. While it fishes, the box in the game shows
  your skill now, what it was when you started and how much you gained, like `Skill now 44, started at 42 (+1.6)`, and how much bait you have left,
  and the Fishing page and `//ap fish skill` list each one with the time and the last bite.
- The [Fish market](#fish-market) page shows what fish sell for and how fast. There is a [Craft market](#craft-market) too, and a [Crafting](#crafting) page that counts what you can make.
- The [Vana'diel clock](#vanadiel-clock) page shows which fish the Fish Ranking contest in Selbina wants.
- The [Fishing log](#fishing-log) page keeps every cast and skill-up, with graphs. `//ap fish log` says today's numbers in chat.
- It doesn't press the arrows: it waits about as long as the fight would take, then tells the game the stamina is gone.
- **The stamina bar going down is just for show.** AutoPilot isn't fighting the fish, and nobody else can see the bar. It doesn't make fishing any safer: faking the fight is against
  Square Enix's rules, and your account could be suspended or banned for it. `//ap fish bar` keeps the bar full, until you type it again or reload AutoPilot.
- Your picks are saved for each character, not in the profile. If you used the separate fisher addon, they start as what you had picked there. Changes count right away, also while you are fishing.
- Like the fisher addon, it says in chat what it is doing: what is hooked, when it catches, lets go and casts, how many are left to your limit, and your fishing fatigue out of 200 a day.
  When you fish by hand it says what is hooked as soon as it bites, so you can decide whether to fight it.
- You don't need the separate fisher addon any more, and AutoPilot unloads it when you start. Its commands still work:
  `//fisher start [how many]`, `stop`, `add`, `remove`, `list`, `fatigue` and `trace`.
- If it keeps losing fish, type `//ap fish trace`, fish for a while, then type it again. What happened is in `data/fishing_trace.txt`.

### Fishing log

Every cast is written down from now on, also when you fish by hand: what you caught, what was let go, what got away and why, and casts without a bite. So are
your skill-ups. The Fishing log page shows today, the last 7 or 30 days, or everything, for one zone or all of them:

- Numbers: caught and how many an hour, got away, let go, no bite, how many you landed of those you tried, skill gained and time spent fishing.
- A graph of your casts and one of your skill-ups, by hour, day, week or month. Point at a bar for its numbers.
- A table by fish, bait or zone, so you can see which bait works best.
- Why fish got away: your skill is too low, the line or rod broke, or the fish was too big or small for the rod.
- Every cast and skill-up, newest first, to search by fish, bait or zone.

"Got away" is a fish that you or AutoPilot tried to catch. "Let go" is one that wasn't on your list. A monster on the hook counts as caught.
The log is `data/<your character>_fishing_log.tsv`. Delete it to start again. The page reads the newest 15000 lines or so.

### Fish market

The Fish market page helps you pick what to fish for gil. Press Read prices, and it reads what every fish goes for on your server from FFXIAH. The first time takes several minutes, while you go on playing.

- For each fish: the price of one and of a stack (the middle of the last 10 sales), how many sell in a day, and the two together as gil a day. That is what all buyers on the server spend, so you only get a part of it.
- Sort by gil a day, price, or how many sell. The ten best are shown, and Show more has the rest.
- It also shows the skill each fish needs to stop giving skill-ups, and where to catch it, from BG Wiki. "Only up to my skill" hides the harder ones.
- Trend is a small graph of the last 20 sales, and how much the newer half of them is above or below the older half. Point at it for the lowest and highest price.
- Keep puts a fish on your fishing list.
- The name of your server is at the top. Prices are always for the server your character is on.
- Prices are kept like those of [Shop prices](#shop-prices), also when its box is off. Pressing Read prices again only reads what is older than a day.

### Crafting

The Crafting page counts what you can make from the crystals and ingredients in your bags right now. Type part of a name to look up any recipe, also one you have nothing for.

- Carried is your inventory. With bags adds your satchel, sack and case, and With Mog House your safes, storage and locker. What you wear or have in your bazaar doesn't count.
- Under each item is what you carry of every ingredient and how many one synth takes, like Copper Ore 17/4. Runs out first is the ingredient that stops you from making more.
- If your crystals run out and you carry clusters of them, it says so. It doesn't count the crystals inside.
- "Only what my skill is enough for" hides recipes above your skill, in every craft they need, and those that need a key item you don't have.

**Crafting by itself:** put on your crafting gear, turn Auto off, fill in how many and press Make. In game: `//ap craft bronze ingot 12`, and `//ap craft stop`.

- It makes one about every 24 seconds. If you run out in your inventory, it takes more out of your satchel, sack or case. GearSwap leaves your gear on meanwhile.
- It stops, and says why in chat, when it has made enough, an ingredient runs out, your inventory is full, you move, zone, change job or do something else, or the game refuses the recipe.
- A synth that breaks counts as one of the number you asked for. Recipes above your skill are fine for skill-ups, but they break more often.
- Square Enix doesn't allow crafting without you there, as with fishing.

### Craft market

The Craft market page has a market for each craft: Woodworking, Smithing, Goldsmithing, Clothcraft, Leathercraft, Bonecraft, Alchemy and Cooking. It starts with the craft you are best at, at your level. Pick a craft and a level range, then press Read prices.
A range is about 100 recipes and takes about 5 to 20 minutes the first time, while you go on playing.

- For each thing you can make: what the crystal and ingredients cost, what it sells for, its trend, the profit, the profit when it comes out high quality, how many sell in a day, and the gil a day all crafters on the server could make with it together.
- Each ingredient counts at its cheapest: a single one, a share of a stack, or what an NPC or guild shop asked. AutoPilot remembers what every shop asks when you open it, so open your guild's shop now and then. A ? means that no price is known for an ingredient. Point at it to see which.
- "Only what I can make" hides recipes above your skill, in every craft they need, and those that need a key item you don't have.
- Auction house fees, failed synths and your chance of high quality are not counted.
- A recipe is on the market of the craft that needs the highest level. If there are more ways to make something, you see the best one.

### Market trends

The Market trends page shows what just jumped or dipped in price on your server, what is going up or down, and what most gil is spent on. It counts everything AutoPilot has read in the last two weeks for the market pages and Shop prices, if it costs at least 1,000 gil and sells at least every other day.

- Click the trend of anything, here or on the Fish market or a craft's market, for its long-term graph: 30 days, a year or everything, for one or a stack. With many sales, each point is the middle price of a day. Point at the graph for a date and price.
- FFXIAH only lists the last 25 sales of an item. AutoPilot keeps every sale it reads for good, in `data/price_history_<server>_<year>.tsv`: the item number, 1 for a stack or 0 for one, the time and the price. It has no names of players.
  It only knows about things you had it read, so read a market now and then to keep its history complete.

### Watch list

The Watch list page keeps an eye on things you want to buy. Name an item and the most you'd pay, and go on playing. AutoPilot reads its page on [FFXIAH](https://www.ffxiah.com) for your server
every 30 minutes, and tells you in chat. Only you see it. It never buys anything.

- **Bazaars**: when somebody sells it for your price or less and was seen in the last day, with who, how many, the price, the zone and how long ago. Each one is said once, and again if the price changes or you reload AutoPilot.
- **Auction house**: when it is back after there were none, and when one sold for your price or less in the last day. The auction house never shows what a seller asks, so it can't tell you that.
- Without a price, you hear of every new bazaar and when it is back on the auction house. The first look is quiet then.
- A whole stack: tick it to watch stacks on the auction house. Your price is then for the stack, and a bazaar counts if that many would cost no more.
- The page shows it all: how many are for sale, the last sale, and the bazaars, the cheapest first. Green is your price or less.
- FFXIAH may be some time behind the game, so a bazaar can be gone or sold out when you get there.
- With two game windows on one PC, both look and both tell you.
- There is room for 20 things, for each server. Look every 15, 30, 60 or 120 minutes. Your list is in `data/watch.json`. The names of sellers are not kept.
- It works without the box of [Shop prices](#shop-prices). It sends nothing about you or what you'd pay.

### My auctions

The My auctions page shows what you have up on the auction house, for how much and since when, and the last 50 that sold or came back.

- The game only says how your auctions are doing at an auction counter. Open Sales Status there, and AutoPilot reads along. What is new since last time gets a line in chat, and one in your [diary](#diary) if that is on.
- While you play, it reads the pages of what you have up on [FFXIAH](https://www.ffxiah.com), each every 30 minutes, and tells you the same way when one of yours sold, with what the buyer paid. FFXIAH may be some time behind the game.
  If it doesn't say who sold something, the page only shows that it may be yours. Your name is not sent, and no names of sellers are kept.
- The first time, it also learns what you put up before.
- What you hear of at a counter first only has the price you asked. A buyer may have paid more: the gil is in your delivery box.
- What you put up or took back while playing on another PC, it learns at the next counter.
- Each character has its own list, in `data/NAME_auctions.json`. It never puts up, takes back or buys anything.

### Currencies

The Currencies page shows your gil, gallimaufry and everything else in the game's two currency menus: how much you have, and how much more or less that is than yesterday, 7 days and 30 days ago.

- Click one for its chart. The line is what you had. The bars under it are what you earned (up) and spent (down) each day, or each week when you look at a long time. A week or more without earning any is shaded, and it says how long ago you last earned some.
- It counts from the day you get this version. Before that nobody kept it, so the charts fill up as you play.
- It asks the game for the same numbers as the currency menu does, a few seconds after you log in or zone, then every 10 minutes, and every minute while you have the page open. The page says how old the numbers are. When you open the menu yourself, it reads along.
- If you earn and spend some between two looks, it only sees the difference. What changed while AutoPilot wasn't running counts on the day it sees it.
- When the game closes, an open page keeps the last numbers and says so.
- Each character has its own, in `data/NAME_currencies.json`, with up to 400 days of changes for each currency. Your gil is with the [diary](#diary). Two PCs each keep their own.
- Turn it off under Bags and treasure on the Config page, or with `//ap use currencies off`.

### Vana'diel clock

The Vana'diel clock page shows the time and day in the game, the moon, and what depends on them. It works without the game too, from your computer's clock.

- The next eight days: when each begins in your own time, and its moon. Also the next new moon and full moon.
- Guild shops: open or closed, for how much longer, and their hours. That is every town, the ferries, Bibiki Bay and Carpenters' Landing, and also the Tenshodo and the goblin chip and linkshell sellers.
- Ferries and airships: where each one leaves from and goes to, when the next one leaves, and whether you can board now.
- The next conquest tally.
- Fish Ranking: the fish that Chenon in Selbina (H-9) takes for the contest, whether size or weight counts, whether the greatest or the smallest wins, and how long it takes them.
  Nobody publishes which fish is next and no order is known, so talk to Chenon once in each contest. AutoPilot remembers the answer for every character on that server.
  It reminds you in chat to talk to Chenon: each time you come to Selbina without knowing the fish, and once wherever you are when a new contest should have begun. `//ap fish contest off` stops that.
  It also shows the best fish you have for it in your bags, and where to catch one. Fish that were entered before can't be used again, so it leaves those out.
  Chenon takes fish for two weeks, then the results are up for two weeks. What comes after the part you asked about is an estimate.

The clock's idea and much of its timetable come from [FFXI Time Information by Pyogenes](https://www.pyogenes.com/ffxi/timer/v2.html).

### Missions and quests

The Missions and quests page shows every storyline and area, with what you finished, what you are doing now and what is left. Search for a name, or show only what is left. Each name opens its page on BG Wiki.

- The game sends this each time you change zones, so change zones once on each character. After that it is remembered, and it keeps itself up to date.
- In game, `//ap missions` and `//ap quests` say how many you have done, and `//ap quests bastok` lists what is left in one area.
- For the newer storylines the game only says which mission you are on, so everything before it counts as done.
- Quests that nobody can finish any more are marked, and don't count for the total. Of quests where you can only do one or the other, one is listed.
- San d'Oria, Bastok and Windurst each have their own missions. What you did for a nation you left still counts.

### Sortie

In Sector C, two chests each need a magic burst on 3 Cachaemic enemies before they die. Turn this on with `//ap sortie on`, or under World in Config, when you hit and somebody else bursts. It starts off.

- A box says how your target stands, also with Auto off: **BURST FIRST**, **HOLDING** with the reason, or **OK TO KILL**, and how many of the 6 are done. Drag it with `//ap overlay move`.
- After a skillchain your weaponskills wait until the burst lands, or until the 10 seconds for it are over.
- A weaponskill that could kill the enemy waits. It counts double its usual damage, to leave room for the skillchain. If it doesn't know the damage yet, they wait below 30% HP.
- Below 30% HP, Jumps, Quick Draw, Dia and other things that do damage wait too. Your own magic bursts go on.
- Below 15% HP it turns you away, so your swings stop. Your weaponskills wait then too, as they need you to face it. Cures and buffs go on. Both numbers are under its Choices in Config.
- It doesn't use a weaponskill that hits several enemies while one close to you still needs its burst.
- When anyone's burst lands it all goes again. After 6 it holds nothing back.
- What you press by hand still goes. `//ap sortie kill` lets your target die without a burst, for when none is coming. `//ap sortie reset` counts from 0 again, and so does zoning.
- It can't stop other players, trusts, pets or AutoRA. It counts the bursts it saw, and the game doesn't say what it counted itself. Blood pacts don't count, as [BG Wiki](https://www.bg-wiki.com/ffxi/Category:Sortie) says.

### Besieged

The Besieged page shows the level of the Mamool Ja Savages, the Troll Mercenaries and the Undead Swarm on your server, what each is doing, its forces and Archaic Mirrors, and who has the Astral Candescence.

- When a level goes up or down, or an army starts preparing, marches, attacks or goes home, you get a line in chat, wherever you are. Only you see it. `//ap besieged off` or the switch on the page stops that.
- Under it is a log of those changes with the time you got them. It keeps the last 200 for each server in `data/besieged.json`. `//ap besieged log` says the last 10 in chat.
- The game sends this when you change zones or open its region map, so it is as new as the last time you did. If you stay in one zone for long, open the region map to hear the latest.

### Limbus

When a ??? or one of the roaming NMs is within 50 yalms of you in Temenos or Apollyon, AutoPilot says in chat what it is, on which floor and in what direction.

- A box shows the floor you are on and what was found, only while you are in Limbus. Green is what is near you right now. Drag it to move it.
- `//limbus` lists everything found on your server, also when you are somewhere else. Your characters share the list.
- `//limbus copy` copies the list, so you can paste it in Discord.
- A ??? that isn't there any more when you come back to it is taken off, and so is an NM you saw die. The rest is forgotten after 72 hours.
- That list only has what your own characters came near. AutoPilot doesn't scan the rest of the zone, and it sends your finds to nobody.
- Under it, the page shows what other players reported on your server, from [Vana Portal](https://vana-portal.com). It is only read while the page is open, every 5 minutes, and the site isn't told your server or anything else about you.
  Reports can be old or miss things, as somebody has to send them in. They are not in the box in game, `//limbus` or the copy for Discord. Turn them off under World in Config: press Choose, then Choices under Limbus.
- If you load AutoPilot in the middle of a floor in Apollyon, the floor can be wrong until you go to the next one.

### Assaults

The Assaults page shows all 50, which ones you finished and the rank each one needs. Each name opens its page on BG Wiki. `//ap assault` says it in chat, and you get a line when you finish a new one.
The game sends this each time you change zones, so change zones once on each character. Nyzul Isle isn't in it.

### Odyssey

The Odyssey page shows the 17 bosses of Sheol Gaol by Atonement: which you have beaten, at what Vengeance level, your RP, which are left and what to beat next. `//ap gaol` says it in chat, and `//ap gaol 2` lists all of one Atonement.

- Which ones you have beaten fills itself in. Each boss gives a key item the first time, "information on" and its name, so what you beat long ago counts too.
- You can have beaten a later Atonement before an earlier one, as only the party leader needs to have opened it. To open one yourself, you need all of the ones before.
- **For your Vengeance levels and RP,** talk to the Pilgrim Moogle in Rabao (the ??? at G-6), choose "Give me a status report" and then "Sheol: Gaol". AutoPilot saves what he says, for each character. Once is enough.
- After that it keeps the levels up to date by itself: pick a boss and its level in the Gaol, and when it dies that level is saved, if it is higher. This only works for the one who picks the fight.
  Did somebody else in your party pick it? Then ask the moogle again. The RP is always from the last time you asked.
- Until you asked the moogle, it works out the least the level can be from the rank of that boss's gear in your bags: above rank 15 needs V15, above 20 needs V20 and above 25 needs V25. So it says "at least V15".

### Hunt helper

The notorious monsters (NMs) of every zone in the game are on the Hunts page, under World. Press the star of the ones you hunt. A box in game then keeps track of those favourites for you, and of nothing else.

**The Hunts page**

- Favourites are at the top, with where each one is and its timer. One press on a star adds or takes out an NM.
- Under All NMs they are grouped by expansion, region and zone. Press a heading to fold or open it. They start folded, except where you are, and the page remembers what you opened.
- Find looks for an NM, a zone, a region or an expansion, and opens what fits. When it finds more than 150, the zones stay folded.
- Show has a choice for how they appear: on their own, from a placeholder, with an item you trade or a key item, or for a quest or mission. Pops on its own leaves only the ones you can wait for.
- For each NM it shows where it is, how it appears, when it can be back and what it drops. Where nobody wrote that down, it says "not known" instead of a guess.
- Add all and Take all out do it for a whole zone.
- You start with the 24 Adoulin NMs that leave a Treasure Box or Chest. If you had switched some of those off before, they stay out. Your kills and timers stay too.
- Each character has its own favourites, and they stay after a restart.

**The box in game**

- It shows your favourites in your zone: where they are and when they can be back. They are numbered. Green is near you, yellow is due.
- The nearest one is first, and the order changes as you move around the map. What the game sees near you, within 50 yalms, goes before the rest. After that it counts the squares of the map between you and the nearest place of each NM.
  It waits until you have been in another square for 5 seconds, so the lines don't jump when you fight on a border. An NM whose place isn't known is at the end.
- It has room for the nearest 10. Under them it says how many more there are and how many of those are due. It names up to 3 due ones that you saw alive or saw die.
- Under each one it says how to get it, also before you saw it die: which placeholder to kill with its number, or which item or quest it takes.
- How long each one takes to come back is left out, to keep the box short. Switch on **How long each one takes to come back** with the Hunt helper's choices in [Config](#choosing-what-you-use) to have that too.
- ToD is the time of defeat: how long ago it died, or Unknown when you haven't seen that. It starts right after the kill, and runs by the second, like `1:05:32 ago`. After a day it says how many days.
- The placeholder's line says when it is back, or where it is when it is near you.
- The place turns green when you are in its square of the map. In a zone with several maps it can't tell which one you are on, so check that it is the right map. The order goes by the square alone there.
- Everything it drops has a line of its own: green if you have it, grey if you don't. Upgraded pieces, Celestites you traded and what is on your storage slips count as yours.
  Only the NM you are close to shows its drops, or else the nearest one that is due, or the nearest of all, and the ones you have everything from. One that needs its placeholder killed only counts as due there once you saw it die. `//hunt drops all` shows them for all your favourites there, `//hunt drops none` for none, and `//hunt drops close` puts it back.
- A favourite you have everything from stays in the box until you take it out. The lines in chat leave it alone.
- When an NM is back by time, or after its placeholder, it counts down from when it died. If its time isn't known, there is no countdown.
- An NM that there are several of in one zone, or that shares its timer with another NM, gets no countdown either.
- Timers go on when you change zone, log out or restart. The ones from other zones are under Elsewhere. A long one only shows there in its last hour.
  An NM from a placeholder whose time nobody knows for sure, like Ravenous Snapweed, stays there with its ToD for 3 hours after it died.
- You get a line in chat when a favourite is near you, and when it can be back. `//hunt tell` stops that.
- Drag the box to move it, or turn it off with `//hunt box`.

**Messages in Slack**, for when you are away from the keyboard

- AutoPilot can post in your own Slack when a favourite is near you, when you start to fight it, when it dies, and when it can be back. It is off until you give it a link.
- The first and the last ping the whole channel (`@channel`), so your phone can make a sound. The other two are only a line. Make a channel of your own for it if others don't want that.
- In Slack, make an app at [api.slack.com/apps](https://api.slack.com/apps), turn on Incoming Webhooks and add one for your channel. Copy its link.
- Type `//hunt slack ` with the link behind it, or save the link in a text file `data/slack.txt` in the AutoPilot folder and type `//hunt slack test`. A test appears in your channel.
- Keep the link to yourself: whoever has it can post in your channel. It stays on your PC, in that file. `//hunt slack off` deletes it.
- It only sees an NM within 50 yalms, so stay close to where it comes. The game and AutoPilot have to be running.
- An NM you have everything from is left out, as in chat. One whose time nobody knows, like Ravenous Snapweed, gets no message that it can be back. Without Kill timers there is none about its death or that either.
- `//hunt tell` only turns off the lines in chat, not the ones in Slack.

**In game**

- `//hunt add emperor` makes an NM a favourite and `//hunt skip emperor` takes it out. It looks in your zone first.
- `//hunt all` and `//hunt none` do it for every NM of the zone you are in.
- `//hunt` lists your favourites. `//hunt kills` says how often you killed each one, and when.

**The Adoulin NMs** that leave a Treasure Box or a Treasure Chest with armour and Celestites have some more:

- `//hunt` lists what you still miss from each one.
- Some come back about 17 to 20 minutes after they die. The others take the place of one certain enemy, their placeholder, which is back 3 minutes after you kill it.
  `//hunt` gives its number too, as other enemies there have the same name.
- For five of those nobody knows how soon after a kill they can come back: Ravenous Snapweed, Ironshell Craklaw, Ironhide Matamata, Swiftwing Tulfaire and Keenfang Raaz.
  Players say 20 to 60 minutes, and it can take a few hours. The box says so next to the running ToD, and doesn't count down to a guess.
- After a kill it counts down the 3 minutes the box or chest stays, with a line in chat when a minute is left.
- Under Keys are the Orvail Box Key and the Orvail Chest Key: green if you have it, grey if you don't. It says when Shabi in Western Adoulin sells you the next one.
- What you have comes from your bags. It remembers each Celestite it has seen there, so it still counts after you trade it to Syndella. For one you traded before, type `//hunt got regen`. `//hunt miss regen` puts it back.

**Kills and timers** on the page shows your favourites that died while you were near: when, how long ago, when each can be back, and how often you killed it. AutoPilot notes them by itself.

- Your kills are the ones by you or your party, trusts and pets too. One that somebody else kills sets the timer as well, but isn't counted as yours.
- Under each NM are your last kill times. They stay for as long as the file does, also after a restart. The page shows the last 5, and AutoPilot keeps 10.
- When it can be back is only there for NMs where players know it.
- Kill timers have their own switch under World on the Config page, or type `//ap use kill timers off`. Then the hunt helper notes no kills, and there is no countdown, not for a box or chest either. The hunt box still shows which favourites are near you.
  The kills you had are kept for when you turn it on again. What died meanwhile isn't known, so a timer from before can be wrong then.
  The Enemy list on the Combat page keeps its own record, so the Zone page still says when you last killed one.

It has limits. AutoPilot only sees an NM within about 50 yalms, and a timer is wrong if somebody else kills the NM while you are away. It doesn't know what you did on another PC.
The list is from what players wrote on [BG Wiki](https://www.bg-wiki.com) and in [LandSandBoat](https://github.com/LandSandBoat/server), in December 2026, so some of it can be wrong or missing.
For most battlefields, Campaign, Assault, Limbus, Salvage and other events there is little or nothing.
For 46 NMs with a placeholder, like Golden Bat and Valkurm Emperor, how soon they can come again is from players on [wiki.ffo.jp](https://wiki.ffo.jp), by way of
[NMTimer](https://github.com/hikaruoshino/NMTimer-EN). Where the wiki is sure there is a countdown, unless the NM comes in several places. Where it is only what some players saw, the box says "Players say" and doesn't count.
For the 24 Adoulin NMs, the times and places are from players' reports on [wiki.ffo.jp](https://wiki.ffo.jp), and most of the placeholders are a good guess.
It only tells you things: it doesn't move, fight, buy keys or open chests.

To make the list again after an update of the game: `python tools/nms.py FOLDER`. It reads BG Wiki slowly, as the wiki asks, so the first time takes more than half an hour. It keeps what it read in that folder.
The waits from wiki.ffo.jp are in `tools/nm_waits.py`. After a change there, `python tools/nms.py waits` is enough.

## Displays

AutoPilot comes with seven well known addons, so you don't need them separately, and a box of its own, Points an hour. Equipment, Distance, Party TP, Pet and Points an hour start on and the others off. Change that under Boxes on screen in [Config](#choosing-what-you-use) or with `//ap show`.

| Display | Turn it on | Move it | Its own commands |
|---|---|---|---|
| Equipment: what you are wearing, as icons | `//ap show gear` | `//ev pos 1600 900` | `//ev help` |
| Skillchains: the chain on your target, its timer and what can close it | `//ap show skillchains` | `//sc move`, then drag it | `//sc` |
| Scoreboard: damage for everyone in your alliance | `//ap show scoreboard` | drag it. It is in the box of [Points an hour](#points-an-hour) while that is on | `//sb help` |
| Distance: how many yalms away your target is, and your pet | `//ap show distance` | drag it | `//dp help` |
| Party TP: everyone's TP next to the game's party list, and your target's HP% | `//ap show tparty` | it stays at the list | `//ap tparty tp` or `hp` switches one part |
| Pet: your pet's HP, MP and TP | `//ap show pettp` | drag it | `//ptp help` |
| [Points an hour](#points-an-hour): the exp, limit, capacity and exemplar points you get | `//ap show points` | drag it | `//pw`, `//pw reset`, `//pw box` |
| Battlemod: a shorter battle log in chat, with hits added up | `//ap show battlemod` | it's in your chat | `//bm help` |

- `//ap off` hides the displays above, the boxes for debuffs, enemy moves, timers and your priority, and GearSwap's box. `//ap on` brings back the ones you had.
  They keep counting while they are away. The main box stays as one line, and so do Battlemod and the tools. They don't go away when Auto turns off by itself, like when you zone.
  To see one with Auto off, type `//ap show points on`, and they all come back. To always keep them, untick "Hide my boxes when I turn Auto off" on the Config page.
- If you used equipviewer, Skillchains, scoreboard, DistancePlus, TParty, PetTP or battlemod before, your positions and choices are copied the first time.
- Turning one on closes the separate addon, because two would draw over each other. Take the separate ones out of the Windower launcher, or they load again next time.
- Distance is green when a mage's spells reach your target. On COR it shows your shooting range: green is good, blue is best. On RNG, say what you shoot with first: `//ap distance gun`, `bow` or `xbow`.
- Which lines Battlemod leaves out, and its colors, are under its Choices in Config. A hit it leaves out takes its added effect with it. The files are in `data/battlemod/`, and a job can have its own, like `filters/filters-WAR.xml`. ModernXI's combat log does the same job, so use one of the two.
- The scoreboard shows the 5 names with the most damage, as Name, DPS, Pct and Total. A skillchain has a line of its own. Set a filter, and the box says which enemies count. Under its Choices in Config you can have more names, and bring back the lines for its clock, for the enemies and for the alliance's DPS. If you had it before, this is changed once, and a number of names you chose yourself stays.
- The scoreboard has the same font and background as AutoPilot's own boxes. If you had it before, that is changed once, and a font or background you chose yourself stays.
- The Skillchains box stays on screen, and says "No skillchain open" when there is none. It hides in cutscenes, while you talk to an NPC and while you zone. To see it only during a skillchain, switch off "Stay on screen without a skillchain" under its Choices in Config.
- The Skillchains box has the same text size, background and border as AutoPilot's own boxes too. If you had it before, that is changed once, and a size or background you chose yourself stays.
- They work with Auto on or off. Which ones are on is the same for all your characters. Their own choices are saved for each character, and neither is in the profile. They start once you are logged in.

### Points an hour

A box like the one of PointWatch, that says how fast your points come in:

```
Points    an hour        total
Limit      412.5k      206,250  12/30 merits
Capacity   185.0k       92,500  312 job points
Exemplar    88.2k       44,100  ML 24 in 2h 10m
```

- It comes with the first points you get, and has a line for each kind: exp, limit, capacity and exemplar points.
- An hour is worked out from the last 10 minutes, so it follows what you are doing now. It needs a minute before it says anything, and after 10 minutes without points it starts again.
- The total is what you got since you logged in, or since `//pw reset`. `//pw` says it in chat, with the average over all that time.
- Behind it is how long it takes to your next level or master level at this speed, or how many merits and job points you have to spend. Merits can be missing until you zone.
- While the [scoreboard](#displays) is on, its names with the most damage are under your points, and it has no box of its own. Before you get any points, only the damage is there.
  `//sb reset`, its filters and how many names you want work as before. For two boxes, switch off "The scoreboard in it too" under the Choices of Points an hour in Config.
- If Windower still loads PointWatch, AutoPilot turns it off, so you don't have two. PointWatch also has timers and lights for Dynamis and Abyssea, which this doesn't.
  To keep PointWatch, turn this one off with `//ap show points off`.

## Tools

Twelve small addons also come with AutoPilot, and two tools of its own, Shop prices and Limbus. findAll, Whereisdi, Shop prices and Limbus start on. The others start off, except the ones Windower was loading for you: those are switched on the first time, with your settings and lists.
Change that in [Config](#choosing-what-you-use) or with `//ap show <name>`. `//ap tools` says which are on.

| Tool | Turn it on | Its own commands |
|---|---|---|
| Omen: your objectives in Omen, with the time left | `//ap show omen` | `//omen` hides or shows the box |
| AutoJoin: accepts party invites, from people on your list or from everyone except a list | `//ap show autojoin` | `//aj` shows your choices, `//aj w add Name`, `//aj mode blacklist` |
| AutoRA: keeps shooting while you are engaged, from the distance you pick | `//ap show autora` | Ctrl+D starts, Alt+D stops, `//ara range best`, `//ara autostart`, `//ara haltontp` |
| RollTracker: Corsair rolls in chat right away, with the bonus and who got it | `//ap show rolltracker` | `//rt help` |
| instaLS: talk in your linkshell right after you zone | `//ap show instals` | none |
| SellNPC: sells the items you picked when you open a shop | `//ap show sellnpc` | `//sellnpc <item>`, `//sellnpc auto add <item>`, `//sellnpc auto on` |
| dupefind: items you keep in more than one place, and furniture you have more than one of | `//ap show dupefind` | `//dupe`, `//dupe nostack` |
| findAll: where you keep an item, on all your characters | on by itself | `//find <item>` for your own bags, `//findall <item>` for everyone, `//findall :Name <item>` for one character |
| Pouches: uses every one of an item you have | `//ap show pouches` | `//pouches <item>`, and `/heal` stops it |
| SpellCheck: the spells you are missing | `//ap show spellcheck` | `//spellcheck whm` |
| Treasury: lots on, passes or drops items by your lists, and stacks your bag | `//ap show treasury` | `//tr lot add <item>`, `//tr pass add <item>`, `//tr lot list`, `//tr lotall`, `//tr passall`, `//tr help` |
| Whereisdi: where Domain Invasion is on your server, from [whereisdi.com](https://whereisdi.com) | on by itself | `//di`, `//di mireu` (when Mireu was last beaten), `//di show` and `//di hide` for a box, `//di chat` for a line in chat when it moves, `//di send` |
| Shop prices: what the item you pick in an NPC's shop goes for on the auction house, from [FFXIAH](https://www.ffxiah.com) | on by itself | `//shop`, `//shop again`, `//shop stacks`, `//shop bag`, `//shop help` |
| [Limbus](#limbus): where the ??? and the roaming NMs are in Temenos and Apollyon | on by itself | `//limbus`, `//limbus copy`, `//limbus box`, `//limbus tell` |
| [Hunt helper](#hunt-helper): your favourite NMs of any zone, when they can be back, and what the Adoulin ones still have for you | on by itself | `//hunt`, `//hunt skip <name>`, `//hunt add <name>`, `//hunt none`, `//hunt all`, `//hunt kills`, `//hunt drops`, `//hunt got <name>`, `//hunt miss <name>`, `//hunt box`, `//hunt tell` |

- Sold items are gone. With `//sellnpc auto on`, everything on that list is sold each time you open a shop. `//sellnpc auto list` shows it.
- RollTracker stops your first Double-Up on a lucky roll, and your first Fold without a bust. Do it again if you mean it.
- AutoRA shoots by itself, apart from Auto. `//ap off` doesn't stop it, Alt+D does.
  `//ara range good` only shoots from Square Shot distance and `//ara range best` from True Shot distance, for the bow, crossbow or gun you have on. `//ara range any` shoots from anywhere up to 25 yalms.
  It waits while you walk or stand in the wrong place, says once whether you are too close or too far, and goes on when you are there. A shot that was interrupted is tried again.
  With `//ara autostart` it starts by itself in each fight, and goes on after 1000 TP once you use the TP. Alt+D stops it until the next fight. It starts off.
  On Corsair with a gun and an empty ammo slot, it puts on the highest level bullet you carry in your inventory and wardrobes. It leaves out bullets that don't stack, like Animikii and Hauksbok, because a shot would use them up.
  If you have none of the bullet in your job file, the built-in GearSwap now shoots the ordinary one you have on.
- Nearly all of this can be done in the [editor](#the-editor-page) while you play: the Selling, Treasure, Party invites and Find items pages, and Choices under each display and tool in Config.
- findAll knows a character from the first time you play it with findAll on. The lists are in `data/findall/`, and the ones you had in the separate addon are copied the first time.
  Its Choices can put a box in the game that counts the items you name, and your free room.
  Add `--export=name` to a search to save what it found as `data/findall/name.csv`.
- SellNPC's lists are in `data/sellnpc/`, with your item groups in `profiles.lua` there. Under its Choices you can also sell something just once, or add one of those groups.
- Treasury works with Auto on or off, and each character has its own lists. With `//tr alwayslot on` it lots on everything that isn't on your pass or drop list, as long as your bag has room.
  Things on the drop list are passed. They are only thrown out of your bag after `//tr autodrop on`, and then they are gone. `//tr autostack off` stops the stacking.
  Names can have wildcards, like `//tr pass add *crystal`, or be a group: `crystals`, `seals`, `currency`, `geodes`, `avatarites`, `detritus`, `heroism`, `moldy`, `dynad`, `papers` or `pool` (what is in the pool now).
  Put `global` before the name to do it for your characters in the other game windows too.
- Whereisdi is crowdsourced: when the Unity chat says where DI is, it tells whereisdi.com, so other players know too. It sends your server and a scrambled form of your name that nobody can turn back into it,
  and the first time it signs that up with the site. `//di send` stops the sending and starts it again. The game doesn't wait for the site: the answer comes a moment later. `//di show` and `//di chat` ask once a minute.
  `//di chat` starts off. Only you see those lines.
- **[Invite by tell](#inviting-players-by-tell)** (`//ap invite on`) invites players you allow when they send you a tell, and sets your party up again.
- **Ailments in party chat** (`//ap callout on`) asks politely, like `{Stona} {please}: {Petrified}`. The words in `{ }` are the game's auto-translate, so everyone reads them in their own language. It says it when you are asleep, petrified, charmed, doomed, silenced and so on, so someone can help. You pick which ones. Only with other players in your party, and once in 30 seconds for each.
  - It gives them 5 seconds to help first, and says nothing if it is gone by then. Only doom, Dispel and Stun are said right away.
  - `//ap callout add erase` asks for Erase when you have something it takes off, and `//ap callout add dispel` asks for Dispel when the enemy you fight
    has put a buff on itself, like `{Dispel} {please} Locus Ghost Crab used {Metallic Body}: {Stoneskin}`, with the game's auto-translate words. Not once it is below 15% HP. You can tick both on the page too.
  - `//ap callout add thanks` thanks the player whose Erase took something off you: `{Thank you.} Pal`. Once in 30 seconds for each player, and never a trust.
  - `//ap callout stun add mega scissors` asks for Stun the moment the enemy you fight starts that move: `{Stun} {please} Locus Ghost Crab: Mega Scissors`. Nothing is on that list at first.
    When your own weaponskill, job ability or Stun stops a move on that list, it says so too: `Used {Smash Axe} on Locus Ghost Crab: {Stun} Mega Scissors`.
    Pick only the dangerous ones, as your party has just a few seconds. You can add them on the page too.
  - `//ap posts off` holds back everything it says in party chat by itself, on every job: these, asking for buffs and calling your party in for Accession. Your choices are kept.
    `//ap posts on` switches them all on: the usual ailments, Erase, a thank you for it, Dispel, Stun on your list, and asking for buffs on the job you are on.
  - It only asks for those three if a player in your party has a job that can do it, as main or support job. If it doesn't know their jobs, it asks.
- Some addons can't move in: XIPivot, ModernXI, XIris and Guildwork have parts of their own outside Lua. Keep loading those separately.

### While a game window is open

Open a menu, talk to an NPC or get a question like the one for Level Sync, and all boxes go off your screen, so you can read the window and click it. Just under a second after you close it they are back where they were. Auto goes on all the while, and the boxes keep counting.

- **It doesn't hide anything in a fight.** Windower says a menu is open nearly all the time then, also when there is none. To look at a window in a fight, use [the peek button](#the-peek-button).
- Right after a fight it waits two seconds, for the same reason. So a window you open straight from a fight is free after that.
- The box of [Shop prices](#shop-prices) stays, as it is made for the shop window. So does the red box that says a GM wrote to you.
- While you place your boxes with `//ap overlay move`, everything stays on screen.
- It is for AutoPilot's own boxes, the displays and tools in it, and the boxes of your GearSwap files. An addon you load separately keeps its boxes.
- To keep your boxes on screen, type `//ap overlay menus off`, or untick "Hide my boxes while a game window is open" on the Config page.

### The peek button

One button takes every box off your screen, also in a fight, and the same button brings them back. Put this line in a game macro, and you can press it from your controller too:

`/console ap overlay peek`

- If you forget to press it again, the boxes come back by themselves when the fight ends. Pressed outside a fight, they stay away until you press it again, or until your next fight ends.
- Auto goes on all the while, and the boxes keep counting.
- It takes the box of Shop prices away too. Only the red box that says a GM wrote to you always stays.
- Boxes you had hidden yourself stay hidden after it. And if a game window is open when you press it again outside a fight, they come back once you close that window.
- It also works with `//ap overlay menus off`. `//ap overlay move` ends it, and so does a reload or another character.

### Shop prices

Open the shop of an NPC or a guild, and one box shows the item you picked in the game: what the shop asks for it, or what the NPC pays when you sell it, the middle price of the last 10 sales on your server's auction house for one and for a stack, how fast each sells, and in plain words whether it's worth more on the auction house or at this NPC.

- The game only tells Windower about an item when you choose it, not while the cursor moves over a list. When you sell, the item shows as soon as you pick it in the sell list, which is when the NPC says what it pays. When you buy, it shows the item you just bought. Until you pick one, the box shows the best deal in the shop: what sells for the most more on the auction house than the shop asks.
- Green sells for more on the auction house. Amber is cheaper on the auction house, so buy it there, or sell it to the NPC. Gray can't be sold there. Look at how fast it sells too: a high price means little if nobody buys.
- How fast it sells is in FFXIAH's words: Very Fast is 8 or more in a day, Fast 4, Average 1, Slow at least one in a week, Very Slow at least one in a month, and Dead Slow even less.
- For your own items it uses the better of selling one or a full stack, and the price of a stack only counts if you have a full one. AutoPilot reads the prices of what you carry while you're at the shop, so they're there when you pick one, and it remembers what an NPC pays.
- Items you wear, have in your bazaar or can't sell to an NPC are left out. At a guild only what it sells is shown. `//shop bag` turns your own items on or off.
- The prices come in one by one while you look, so a long list takes a little while. They are kept in `data/shop_prices.tsv`, so the next time they are there at once. A price older than a day is still shown while AutoPilot reads the new one.
  It finishes the list after you leave the shop, and "Hours to keep a price" under Prices in Config can make that day up to a week.
- The box goes away when you leave the shop. `//shop` hides it sooner, or shows the last shop again. `//shop again` reads new prices. `//shop stacks` turns the price of a stack on or off. Drag the box to move it.
- It asks ffxiah.com for the pages of those items, for your server. It sends nothing about you or your character. `//ap show shopprices off` stops it.

## Commands

Names can be typed in lower case. You only need `//ap ui`: it opens the editor, and almost everything below can be set there.
Type `//ap help` (or `//ap -help`) in game for a short list from A to Z,
or `//ap help trust` for everything about trusts.
A switch without `on` or `off` goes the other way round. After a word it doesn't know, like `//ap ws 1500`, nothing changes, and chat says how to type it: `//ap ws tp 1500`.

The **Commands** page of the editor, under Setup, has all of them with a search box. Each has a label: a switch, a setting, an action, or one that only shows something. Press one for all you can type, what each word can be, an example to copy, and the old addon commands that do the same.
It works without the game too, on [the public page](https://teejay614.github.io/AutoPilot/#tab=commands).

| Auto mode | |
|---|---|
| `//ap on`, `off`, `toggle` | Start or stop Auto |
| `//ap gm` | Whether everything stopped because [a GM wrote to you](#when-a-gm-writes-to-you) |
| `//ap gm ok` | You have answered, so AutoPilot can be used again. Nothing starts by itself |
| `//ap gm test` | Stop everything as if a GM wrote, to see what that looks like |
| `//ap yourturn on` or `off` | What you press by hand [goes first](#your-turn), and then Auto carries on |
| `//ap use` | Which [parts](#choosing-what-you-use) are on. `//ap use fishing on` or `off` switches one, `//ap use omen off` a single feature, `//ap use just fishing` leaves only that on, and `//ap use everything` switches all on |
| `//ap zone on` or `off` | Whether Auto turns off when you zone, on every job |
| `//ap ui` | Open the editor in your browser. If it is open already, it tells you so instead of opening another |
| `//ap ui new` | Open one more anyway |
| `//ap overlay full`, `small`, `on`, `off` | In-game display. `full` shows what it is doing now, by name, like `Using Savage Blade`, or what it waits for. Below that, only what is switched on, in its order, with anything held back in red, and the chain in progress. Under Abilities are the names of the ones that are on, as far as this job has them. `small` is just what it is doing, `off` is nothing, for all your characters, and `on` brings it back as it was |
| | Both show `TH 6` next to ON when the game says Treasure Hunter went up on your target. So does the page. The game doesn't say what it starts at |
| `//ap show gear`, `skillchains`, `scoreboard`, `distance`, `tparty`, `pettp`, `points`, `battlemod`, `all` | Turn a [display](#displays) on or off. Add `on` or `off` to be exact. `all` leaves battlemod and the tools as they are |
| `//ap tools` | Which [tools](#tools) are on |
| `//ap missions`, `//ap quests` | How many [missions and quests](#missions-and-quests) you finished in each storyline or area |
| `//ap missions promathia`, `//ap quests bastok` | What is left in that one |
| `//ap auctions` | [What you had up](#my-auctions) on the auction house when you last looked at a counter |
| `//ap watch` | Your [watch list](#watch-list), with how many are for sale and the cheapest bazaar |
| `//ap watch add shard of mercy 350k` | Watch it, for up to that price. `watch add stack fire crystal 5000` for a stack. Add it again to change the price |
| `//ap watch remove <item>`, `watch now`, `watch on` or `off` | Take it off, look right away, or start or stop looking |
| `//ap sortie on` or `off` | In [Sortie](#sortie), leave Cachaemic enemies alive until somebody magic bursts on them |
| `//ap sortie kill` | Your target may die without a burst |
| `//ap sortie reset` | Count the bursts from 0 again |
| `//ap besieged` | The [Besieged](#besieged) level of each beastman army and what it is doing |
| `//ap besieged log`, `//ap besieged off` or `on` | The last 10 changes, or stop or start the lines in chat |
| `//ap assault` | How many [assaults](#assaults) you finished, and which are left |
| `//ap assault lebros` | All ten of one area, with the rank each one needs |
| `//ap gaol`, `//ap gaol 2` | Which bosses in [Sheol Gaol](#odyssey) you have beaten, at what level, and what is next, or all of one Atonement |
| `//ap show omen`, `autojoin`, `autora`, `rolltracker`, `instals`, `sellnpc`, `dupefind`, `findall`, `pouches`, `spellcheck`, `treasury`, `whereisdi`, `shopprices`, `limbus`, `hunt` | Turn a tool on or off |
| `//ap scoreboard reset`, `//ap equipviewer size 32` | The displays' own commands, once they are on. `//sb`, `//ev` and `//sc` do the same |
| `//ap show list` | Which displays are on |
| `//ap posts on` or `off` | Everything it says in party chat by itself, all at once |
| `//ap callout on` or `off` | Say in party chat when you are asleep, petrified, doomed and so on. `callout add paralysis`, `callout add dispel`, `callout add erase`, `callout stun add mega scissors`, `callout remove sleep`, `callout list`, `callout reset` |
| `//ap overlay timers` | Same as full, plus your job abilities and their timers |
| `//ap overlay list [on\|off]`, `names`, `chain`, `timers on` or `off` | Only that part of the main box: the list of priorities, the ability names in it, the skillchain steps, or the ability timers. `full`, `small` and `timers` set them all at once |
| `//ap overlay popup 5` | How many seconds the skillchain beside the small fight window stays after it is over, 0 to 60 |
| `//ap overlay fight [on\|off\|small\|wide\|tall]` | The [fight window](#fight-window): one box for the whole fight, in place of the main box and the boxes with debuffs and enemy moves |
| `//ap overlay fight taken`, `//ap overlay fight heals` | Who takes the most damage, or who heals the most, in the fight window, or not |
| `//ap overlay fight gear`, `//ap overlay fight equipment` | Your gear modes and stats, or your equipment, in the wide fight window, or not |
| `//ap overlay history [on\|off]`, `//ap overlay history 8` | The last things you did, in the main box, and how many lines of them, 3 to 15. `full`, `small` and `timers` switch it off, as they set all the parts |
| `//ap overlay foe [on\|off]` | Box with the debuffs on your target, the time left on each and who cast it. A `~` before the time means it is a guess: the game only says when your own debuffs wear off, so someone else's leaves the box when its time is up |
| `//ap overlay moves [on\|off]` | Box with the moves and spells enemies are starting. Each enemy's last one stays until it starts another or dies, with a few words under a move about what it does |
| `//ap overlay geo [on\|off]` | Box with your Indi spell and its time left, your luopan with its HP and distance, and who has your Entrust, each with the stat it changes. Only shows on Geomancer |
| `//ap overlay countdown [on\|off]` | Timers: the time left on everything that is on you, and when your abilities and spells are ready again. Spells with a recast under 15 seconds are left out |
| `//ap overlay supplies [on\|off]` | Box with what you are out of, in red, or low on: Throwing Tomahawks, Angons, ninjutsu tools, medicine and food. Only what is switched on, and no box when you have enough |
| `//ap overlay party [on\|off]` | Box with the debuffs on your party and trusts. `(aura)` after one means it seems to come from an enemy's aura, so it will be back if you remove it while they stand there. The game doesn't say, so it goes by a debuff turning up with no enemy move behind it. It can miss one when an enemy is using moves at the same time, and can't tell for trusts |
| `//ap log on` or `off` | Write when each debuff lands and ends to `data/debuffs.tsv` on your PC, to check the countdowns: it wore off, was cast again or replaced, the enemy died, or a hit woke it up. Someone else's says `ran out` when its time is up, as the game never says it wore off. Resists are in it too, and spells that had no effect. For all your characters |
| `//ap diary on` or `off` | Write down what you do, for the [Diary](#diary) page |
| `//ap damagelog on` or `off` | Write down the damage you do and what you wore for it: the [Damage log](#damage-log) |
| `//ap damagelog` | How much is in it, and the averages of what you used most on this job |
| `//ap damagelog savage blade` | Compare the outfits you used one with |
| `//ap heallog on` or `off` | Write each cure, -na and raise you cast (who, their HP before, how much it healed, overheal, AutoPilot or by hand) and each party death to `data/heals.tsv`. For all your characters |
| `//ap partylog on` or `off` | Write down what everyone in your party and alliance does to `data/party.tsv`: the [Party log](#party-log). For all your characters |
| `//ap chatlog on` or `off` | Write down what you say in party chat, typed or from a macro, and what AutoPilot posts there, to `data/my_party_chat.tsv`. Never what others say, and it stays on your PC. Off at first. For all your characters |
| `//ap overlay plan [on\|off]` | What is switched on in a box of its own, instead of in the main box |
| `//ap overlay menus [on\|off]` | Your boxes go away [while a game window is open](#while-a-game-window-is-open), but not in a fight. The same switch as on the Config page |
| `//ap overlay peek` | Every box off your screen, also in a fight, and back with the same command or when the fight ends. Made for [a macro](#the-peek-button) |
| `//ap overlay move` | Show examples in the boxes so you can drag them. Again when you are done |

| Skillchains | |
|---|---|
| `//ap sc auto`, `custom`, `2` to `6`, `off` | Skillchain mode, see above |
| `//ap chain full break > upheaval > ukko's fury` | Your own order for the weapon you are holding |
| `//ap chain clear` | Remove that order |
| `//ap sc tp 2000` | TP to open chains of 3 or more steps |
| `//ap sc finish on` or `off` | Your strongest weaponskill for a nearly dead enemy, instead of starting a new chain |
| `//ap sc breaks on` or `off` | Full Break and the other breaks only once on each enemy |
| `//ap spam upheaval` | Repeat one weaponskill, no skillchains. The same again goes back to skillchains |
| `//ap spam`, `spam on`, `spam off` | The same, with the last one you picked or your top favourite |

| Weaponskills and abilities | |
|---|---|
| `//ap ws on` or `off` | Use weaponskills at all |
| `//ap ws tp 1000` | TP for every weaponskill |
| `//ap ws tp 1750 ukko's fury` | TP for just this one. `0` goes back to the general TP |
| `//ap ws first upheaval` | Always prefer this one. `none` goes back to the profile order |
| `//ap area on` or `off` | Use an [area weaponskill](#area-weaponskills) when several enemies are on you |
| `//ap area 2` | From how many enemies, 2 to 10. It starts at 3 |
| `//ap area use cyclone` | Which one to use, for a weapon that has two |
| `//ap ws use raging rush off` | Never pick this one. `on` allows it again |
| `//ap ja berserk off` | Turn an ability off or `on` |
| `//ap ja berserk calm` | Only use it out of combat. `always` uses it in and out of combat, `fight` goes back to fights |
| `//ap ja provoke hate` | Only use it when the enemy you fight turns on someone else in your party, so it is ready for your next pull. `fight` goes back. Any ability can have it, also on the Abilities page |
| `//ap ja on` or `off` | All abilities at once. Your choices are kept |
| `//ap lasts` | How long the enemies you fought last, for abilities you [save for the ones that do](#starter-profiles) |
| `//ap lasts sinewy matamata long` | Always use those abilities on it. `short` always saves them, `auto` goes by the time. Without a name it is your target |

| Trusts | |
|---|---|
| `//ap trust on` or `off` | Call missing trusts for you |
| `//ap trust add joachim`, `trust remove joachim` | Change your list |
| `//ap trust save` | Use the trusts you have out now as your list |
| `//ap trust list`, `trust clear` | Show or empty the list |
| `//ap trust preset on` or `off` | Use the preset on every job without a list of its own |
| `//ap trust preset`, `trust preset set geo, geo, brd, brd, tank` | Show or change the preset |
| `//ap trust preset new sortie`, `trust preset main` | Make another preset, or switch between them |
| `//ap trust use preset` or `own` | What this job uses |

| Medicine and food | |
|---|---|
| `//ap med on` or `off`, `//ap food on` or `off` | Use medicine, or eat food, for you |
| `//ap med add echo drops`, `med remove echo drops` | Change your list |
| `//ap med remedy off` | Turn one item off or `on` |
| `//ap med list` | Show the list |
| `//ap food add pear crepe`, `food remove`, `food list` | The same for food |

| Magic | |
|---|---|
| `//ap cure on` or `off` | Cure people for you |
| `//ap cure hp 75` | Cure people below this HP% |
| `//ap cure danger 40` | Below this they go before anything else |
| `//ap cure alliance 60` | Cure your alliance below this HP%. Your own party keeps `cure hp` |
| `//ap cure top 92` | Keep your own party above this HP% with small cures that fit, after everything urgent. `cure top mp 50`: only with at least this much MP. `cure top off` |
| `//ap waltz on` | Heal with Curing Waltz, the smallest that fits. `waltz hp 75`, `waltz danger 40`, `waltz over 30`, `waltz use curing waltz v off`. `waltz group on` adds Divine Waltz. Someone a waltz can't reach is left out until they come closer, or for 20 seconds |
| `//ap blue on` | Heal with the blue magic you have set. Same words as `waltz`. `blue group on` adds Healing Breeze and White Wind |
| `//ap cura on` | Heal everyone near you with Cura. `cura 3`: how many must be hurt. `cura hp 75`. `cura misery off`: also without Afflatus Misery |
| `//ap default all` | Healing, status effects, buffs and the order back to how they start. Or one of `cures`, `cura`, `waltz`, `blue`, `status`, `buffs`, `order` |
| `//ap cure first Joachim` | Cure them before the others, and from a higher HP%: `//ap cure first hp 85`. The name again takes them off |
| `//ap cure over 30` | How many % more than what is missing a cure may heal. `cure group over 30` for Curaga |
| `//ap cure use cure vi off` | Leave a cure or Curaga out |
| `//ap cure group on` or `off` | Use Curaga |
| `//ap cure group 3`, `cure group hp 80` | How many must be hurt, and below which HP% |
| `//ap cure who trusts off` | Who to look after: `me`, `players`, `trusts` or `alliance`, `on` or `off` |
| `//ap status on` or `off` | Remove status effects for you |
| `//ap status waltz off` | Don't use Healing Waltz for them, or `on` |
| `//ap status paralysis off` | Leave this one alone, or `on` to go back to removing it |
| `//ap status first silence` | Remove this one before the others |
| `//ap status list` | Show the list |
| `//ap raise on` or `off` | Raise people for you |
| `//ap raise arise off` | Leave this spell out, or `on` to use it: `arise`, `3`, `2` or `1` |
| `//ap raise who alliance off` | Who gets raised: `players` or `alliance`, `on` or `off` |
| `//ap raise fight off` | Wait until the fight is over |
| `//ap raise mp 30` | Don't raise below this MP% in a fight. After it, anyone is raised as soon as you have the MP |
| `//ap raise list` | Show your raises |
| `//ap burst on` or `off` | Magic burst on skillchains |
| `//ap burst 3` | How many spells in one skillchain, 1 to 6 |
| `//ap burst holy on` | Pick a spell, or `off` to drop it. `//ap burst banish ii off` leaves out one version |
| `//ap burst first banish` | Try it before the others |
| `//ap burst debuffs on` | Your debuffs go first in a burst |
| `//ap burst mp 20` | Stop bursts below this MP% |
| `//ap burst list` | Show your bursts |
| `//ap debuff on` or `off` | Weaken enemies for you |
| `//ap debuff slow on` | Pick a debuff, or `off` to drop it |
| `//ap debuff first dia` | Cast it before the others |
| `//ap debuff high slow` | Put a debuff in the `high`, `normal` or `low` step. Each has its own place in `//ap order` |
| `//ap debuff low off` | Turn off a whole step |
| `//ap debuff hp 25` | Not on enemies below this HP% |
| `//ap debuff mp 40` | Stop debuffs below this MP% |
| `//ap debuff list` | Show your debuffs |
| `//ap buff on` or `off` | Keep buffs up for you |
| `//ap buff haste on` | Pick a buff, or `off` to drop it |
| `//ap buff high reraise` | Put a buff in the `high`, `normal` or `low` step. Each has its own place in `//ap order` |
| `//ap buff low off` | Turn off a whole step |
| `//ap buff who haste everyone` | Who gets it: `me`, `everyone` or a name. The same again undoes it |
| `//ap buff fight haste on` | Cast it only while fighting |
| `//ap buff rest blink on` | Cast it only while not fighting. This and `fight` switch each other off |
| `//ap buff accession regen on` | Spread it to your party with Accession |
| `//ap buff accession first regen` | It gets Accession before the others. `//ap buff accession list` shows the order |
| `//ap buff accession keep on` | Keep your last stratagem for status effects and cures |
| `//ap buff accession gather on` | Say "Gather together. Accession" in party chat first, when somebody who needs the buff is too far away |
| `//ap buff first reraise` | Cast it before the others |
| `//ap buff mp 30` | Stop buffs below this MP% |
| `//ap buff gather 3` | Protectra, Shellra, songs and rolls wait until this many of your party are close to you (up to 30 seconds) |
| `//ap buff ask on` | In a fight, ask in party chat for the buffs you go without: Refresh, Haste and Ballad, or Haste, songs, rolls and more on a job that fights with its weapon |
| `//ap buff follow off` | Always cast the barspell you ticked, and not the one against what the enemy casts |
| `//ap buff list` | Show your buffs |
| `//ap helper on` or `off` | Use the abilities that help your magic |
| `//ap helper divine seal on` | Pick one, or `off` to drop it |
| `//ap helper misery on` | Afflatus Misery and Cura while no other player is in your party or alliance, and Solace when one is |
| `//ap helper martyr 30` | Use Martyr on someone below this HP% |
| `//ap helper devotion 30` | Use Devotion on someone below this MP% |
| `//ap helper devotion who Bob` | Only give MP to these people. The same again undoes it |
| `//ap helper list` | Show them |

| Reactions | |
|---|---|
| `//ap react on` or `off` | Answer enemy moves |
| `//ap react stun sonic boom` | Stun any enemy that starts this move |
| `//ap react turn mortal ray` | Turn away until it is over |
| `//ap react either mortal ray` | Stun it, or turn away when you can't |
| `//ap react ws on` or `off` | Also stun with a weaponskill |
| `//ap react remove sonic boom`, `react list` | Take one off, or show them all |

| Priorities | |
|---|---|
| `//ap order curaga cures removal` | What goes first. Any you leave out follow in the order they had. The others are `topup`, `food`, `trusts`, `abilities`, `weaponskills`, `debuffs_high`, `debuffs`, `debuffs_low`, `buffs_high`, `buffs`, `buffs_low` and `combat` |
| `//ap hold doom weaponskills` | Hold weaponskills while you have Doom. The same again undoes it |
| `//ap hold hp 30 abilities` | The same, while HP is below 30%. You can hold `weaponskills`, `abilities`, `healing`, `buffs`, `fights` or `moving` |
| `//ap hold list` | Show what is held back |

| Moving and starting fights | |
|---|---|
| `//ap combat on` or `off` | Starting fights and moving, all of it. Your choices are kept |
| `//ap fight target`, `party`, `list`, `any`, `off` | What to attack, see above. `aggressive` is `any`, `passive` is `party` and `selective` is `list` |
| `//ap fight wait 1.5` | Seconds between targeting an enemy and attacking it, from 0 to 10. It starts at 0: it attacks straight away |
| `//ap fight assist clumps` | Attack what this player is fighting |
| `//ap range 12` | How many yalms away it may attack from |
| `//ap pull on` or `off` | Pull each new enemy to you before attacking |
| `//ap pull add provoke` | Add something to pull with: an ability, a spell, or `ranged` |
| `//ap pull first dia`, `//ap pull remove dia`, `//ap pull clear`, `//ap pull list` | Change the order, take one off, empty the list, see it |
| `//ap camp on` or `off` | Only pick enemies near your camp |
| `//ap camp here` | Set your camp where you stand |
| `//ap camp 25` | How many yalms from camp it may fight |
| `//ap camp back on` or `off` | Walk back to camp after each fight |
| `//ap route record <name>` | Record a [route](#walking-a-route) while you walk it |
| `//ap route stop`, `route cancel` | Stop and save the recording, or stop walking. `cancel` throws the recording away |
| `//ap route start`, `route start <name>` | Walk the route you used last here, or another one, with Auto on |
| `//ap route list` | Your routes in this zone |
| `//ap route rename <old> to <new>`, `route delete <name>` | Rename or delete one |
| `//ap invite on`, `invite add <name>` | Invite players you allow when they send you a tell. `invite remove`, `invite list` |
| `//ap invite word <word>` | What they have to say. It starts as `inv` |
| `//ap invite sync joined`, `lowest`, `<name>` or `off` | Who to Level Sync to once they are there |
| `//ap invite sync now`, `invite sync now <name>` | Set Level Sync for the party you are in, to the lowest level or to one player |
| `//ap invite levels` | The level and master level of everybody in your party, the lowest first |
| `//ap invite limit carry 1` | At most this many to `carry`, `healer` or `dps` |
| `//ap invite now <name>`, `invite role <name> tank`, `invite stop` | Invite somebody yourself, say what they count as, or stop halfway |
| `//ap follow <name>`, `//ap follow t` | Follow a player, or the one you target, also through zone lines |
| `//ap follow off`, `follow on` | Stop following, or follow the same player again |
| `//ap follow 4` | How many yalms away to stop, from 1 to 20. It starts at 2 |
| `//ap follow me`, `follow me off` | Your characters in other game windows follow you, or stop |
| `//ap pact volt strike` | Call the avatar, Assault your target and do the pact. Also `//ap bp` |
| `//ap skillup` | Summoning Magic skill-ups: call each summon in turn, do a ward, release it, rest for MP. `//ap skillup 400` stops at 400 |
| `//ap pact ramuh`, `pact list ramuh` | Only call the avatar, or show its pacts |
| `//ap pact assault off`, `pact stop` | Leave out Assault, or stop halfway |
| `//ap enemy add`, `enemy never` | Put every enemy with your target's name on the list, to attack or leave alone |
| `//ap enemy id` | Add only the exact one you target |
| `//ap enemy add goblin shaman`, `enemy never 17227968` | The same, by typing a name or ID |
| `//ap enemy remove goblin shaman` | Take one off the list |
| `//ap enemy list`, `enemy clear` | Show or empty the list |
| `//ap run on` or `off` | Run to your enemy. `//ap chase` does the same |
| `//ap run close` | Run to it, close enough to hit |
| `//ap run 10` | Run to it, and stop at this many yalms instead |
| `//ap back 1` | Back away when closer than this. `0` is never |
| `//ap side behind`, `opposite`, `front`, `left`, `right`, `any` | Where to stand. `opposite` is across from your party, for when the enemy is on you: a move in a cone, like Mega Scissors, then misses them. You go there once for each enemy. It goes by where your party and trusts within 20 yalms of the enemy are, and you stay put while they are all around it |
| `//ap face on` or `off` | Keep facing the enemy, also when you don't run to it. With `//ap run on` you always do |

| Fishing | |
|---|---|
| `//ap fish on` or `off` | Start or stop fishing |
| `//ap fish add moat carp` | Keep this fish or other catch. `any fish` is all of them |
| `//ap fish bait insect ball` | Use this bait. The same again undoes it |
| `//ap fish remove moat carp` | Take a catch or bait off your lists |
| `//ap fish limit 50` | Stop after this many catches, up to 200. `0` keeps going |
| `//ap fish list`, `fish clear` | Show or empty your lists |
| `//ap fish contest` | The Fish Ranking fish and what wins, once Chenon in Selbina told you |
| `//ap fish contest off` or `on` | Stop or start the reminders to ask Chenon about a new contest |
| `//ap fish log` | Today's catch in numbers. The Fishing log page has the rest |
| `//ap fish skill` | Your fishing skill-ups since you logged in |
| `//ap fish bar` | Keep the stamina bar full while it reels in. Again to let it go down, which is just for show |
| `//ap fish trace` | Write down what happens while you fish, to find a problem. Again to stop |

| Gear | |
|---|---|
| `//ap gear DT`, `//ap weapon Chango` | Change your GearSwap modes (see [Changing your gear](#changing-your-gear)) |
| `//ap gearswap on` or `off` | Change your gear for you, without the GearSwap addon |
| `//ap gs` | Your gear modes and keys. `//ap gs warp`, `//ap gs use <item>`, `//ap gs sets cure` and `//ap gs reload` are the same as with `//gs c` and `//gs` |
| `//ap needs`, `//ap needs war` | The 5 items that would help this job the most, see [Gear to go for](#gear-to-go-for) |
| `//ap needs full` | The whole list in a file, by what the job does |
| `//ap needs off`, `//ap needs on` | Whether it says the list once after you change jobs |
| `//ap best`, `//ap best war` | Make the best set you can for each kind of action, and list what to get next, see [Best sets from your gear](#best-sets-from-your-gear) |
| `//ap best use war`, `//ap best use all` | Put those sets in your job file. It saves the old file first |
| `//ap best undo war` | Put the old job file back |
| `//ap fit`, `//ap fit war` | Where your gear fits best, over all your job files or one job, see [Where your gear fits](#where-your-gear-fits) |
| `//ap lowhp on` or `off` | Switch to safer gear when HP is low, on every job. Off also puts your own gear mode back |

| Profiles | |
|---|---|
| `//ap export` | Write `exports/JOB_SUB.json` to share. With one of your [other profiles](#several-profiles-for-one-job) in use, its name is in the file name too |
| `//ap export all` | Write `exports/NAME_gear.json`: all your gear with its stats, see [Where your gear fits](#where-your-gear-fits) |
| `//ap logs`, `//ap logs 3`, `//ap logs save` | The [log](#logs): its level, change it (1 to 4), or write it to `exports/NAME_log.txt` |
| `//ap profile` | The profiles you have for this job. See [Several profiles for one job](#several-profiles-for-one-job) |
| `//ap profile sortie`, `//ap profile main`, `//ap profile next` | Switch to it, to the first one, or to the next, for a macro |
| `//ap profile new Sortie` | Copy the one in use and switch to the copy. `rename` and `delete` work the same way |
| `//ap profile start`, `//ap profile start now` | The commands this profile runs when it goes on, and run them now |
| `//ap profile gear TP`, `//ap profile weapon Black Halo` | The gear mode and weapon mode this profile puts you in. `off` leaves yours as it is |
| `//ap import` | Load `profiles/JOB_SUB.json`, into Main if you have several |
| `//ap reload` | Read the profile again after editing a file |

After updating the addon itself, use `//lua reload AutoPilot`.

## The editor page

- **Start here** has the steps to get going: connect, choose what you use, and for fighting one switch for each thing AutoPilot can do on your job. **Hide this page** takes it out of the menu, and Settings brings it back.
- **Config**, under Setup, is where you [choose what you use](#choosing-what-you-use), and where the switches of the displays and tools are.
- **Release notes**, under Setup, has every version since the first: its date, what changed, and links to its pull requests on GitHub. There are ten on a page, and you can search them by a word, a version like `0.44` or a pull request like `#292`.
  On the page opened with `//ap ui` it marks the version you have. After an update there is a small **New in** button at the top of the page, which goes once you open the Release notes. You don't have to press it.
- **Search**, at the top, looks through every page. Type a word, then press Enter or pick one, and it takes you there. Press `/` or Ctrl+K to jump to the box.
  It knows other words for things, like hotkey, dps or auto sell, and finds spells, abilities, weaponskills, food, medicine and trusts by name.
  When something can't be used yet, it says what to do first and takes you there.
- **Auto sync** saves your edits about a second after you make them, and shows changes made with `//ap` commands.
  Turn it off to save only when you press Save profile.
- Opening a file, a shared link, a starter, an example or an empty profile never replaces yours until you press Save profile.
- **The menu** on the left groups the pages: Fighting, Magic, Support, World, Tools and Setup. Press a name to open or shut its group. A dot next to a shut one means something inside is on, and a ring that it waits for Auto. In a narrow window it is a list at the top. Each page has a switch to turn it on or off
  without opening it, and a light: green when it's doing something now, a ring when it's on but waiting for you to turn Auto on.
  Fishing and the tools don't wait for Auto. Healing has several switches, so it has its light only.
- **Skillchain** page: type the TP for each weaponskill right beside it. A blank box uses the grey number in it. In your own chain
  the later steps wait for their TP too, but go with 1000 or more when the window is about to shut, so the chain isn't lost.
  A weaponskill has one TP, so if it is in the chain twice, both steps use it.
- **Weaponskills** page: your favourites, and the ones never to use.
  With a gun or bow on (or as Corsair or Ranger), its weaponskills are listed with your main weapon's, so one favourites list
  puts them all in order, like Leaden Salute, then Last Stand, then Evisceration. Adding one to Favourites takes it off Never use.
- **Abilities** page: every ability your main and support job can have, A to Z. Switch on the ones you want used.
  Merit abilities are marked. With the game connected, the ones you can't use right now are in their own section below,
  and move up by themselves once you can. Level, master level and merits all count.
  "Which one goes first" sets the order they are used in.
  - The ones that help your magic, like Light Arts and Afflatus Solace, say "Used by Healing". They have one switch, shown here and
    under "Abilities that help" on the Healing page. Change it on either page and both change. If that part of Healing was off,
    switching one on here turns it on with only that one.
- **What does this do?** Point at the name of an ability, spell, weaponskill, medicine or food to read the game's own description.
  With a keyboard, Tab to its switch. On a touch screen, press the ? next to it.

- **Selling** page: what SellNPC sells when you open a shop. Drag items from your inventory onto the list or press +, and search for any other item.
  It asks before adding Rare or Exclusive ones, and says what the next shop would buy.
- **Party invites** page: whose invites AutoJoin accepts. Drag a name to move it between Allowed and Blocked.
  Invite by tell, further down the page, is the other way round: who you invite when they ask.
- **Treasure** page: what Treasury lots on, passes and drops. Drag items between the lists, press Lot, Pass or Drop next to one, search for any item, or add a whole group like crystals or seals.
  It shows the treasure pool, with buttons to lot or pass on one thing or everything, and has switches for lotting on everything else, throwing away the Drop list and stacking your bag.
  It asks before anything is thrown away.
- These three pages change the same lists as `//sellnpc auto`, `//aj` and `//tr`, save right away, and belong to your character, not to the profile.
- **Gear** page: the modes of your job file, such as gear, weapon and Treasure Hunter. Buttons keep on what you are wearing, put your fishing rod on, use a Warp Ring or teleport ring, or read the job file again.
  **What you are wearing**, at the top, lists what your gear gives you right now and changes with it: per tick, melee, ranged, magic, defence, other, STR to CHR, and your pet's.
  Press a stat to see which pieces give it, and what set bonuses, your job and buffs add. It says the cap of each one that has a cap, and how much is too many. Nobody knows a cap for Regen, Refresh and Regain.
  Gear and buffs whose strength it can't know are named, and what only works sometimes is listed below and not counted. It needs the built-in GearSwap.
  What a piece gives only to citizens of San d'Oria, Bastok or Windurst counts if that is your nation, and is left out if it isn't.
  **Best sets from your gear** makes a set for each kind of action, see [below](#best-sets-from-your-gear).
  **Gear to go for** has your need list: what would help a job the most, see [Gear to go for](#gear-to-go-for).
  **Where your gear fits** below that has the answers of `//ap fit`, job by job, and saves your gear to a file.
- **Find items** page: where something is on all your characters, what you have in more than one bag or on more than one character, using all of one item, and the spells you are missing. The answers are on the page instead of in chat.
- **Choices** on the Config page, after pressing Choose: under each display and tool that is on, its own settings, such as the size and color of the text, what Battlemod shortens and leaves out, which enemies the scoreboard counts, what dupefind ignores, where AutoRA shoots from and what stops it,
  and which ailments are said in party chat. Buttons do the rest, like starting the scoreboard again or asking where Domain Invasion is. They work right away and are saved for this character.
- **Keys** on the Settings page: pick a key to start and stop Auto, and one to open this page. They start as none.
- **Finding a problem** on the Settings page: write down what happens while you fish, for when something goes wrong. The healing log and the debuff log are on the Config page.
- **Order**: drag a row to move it in its list, or use its arrows. On a touch screen, drag it by its number.
- **Back** in your browser returns to the page you were on before.

## Several profiles for one job

You can keep more than one profile for each job and support job, for different content. The one you have now is called **Main**.

- Type `//ap profile new Sortie`, or press **Profiles** at the top of the page. The new one starts as a copy of the one in use, and AutoPilot switches to it.
- What you change, on the page or with a command, goes to the one in use. The others stay as they are.
- Switch with the menu at the top of the page or `//ap profile sortie`. In a macro: `/console ap profile sortie`. Auto stays on or off as it was.
- AutoPilot remembers the one in use for each job and support job. The box in game shows its name, unless it is Main.
- A profile can also pick your gear and weapon mode, so you can't forget them. With the profile in use, type `//ap profile gear TP` and `//ap profile weapon Black Halo`, or pick them on the **Gear** page
  under **Gear for this profile** and **Weapon for this profile**. They go on once, each time you switch to the profile, change to its job or log in. What you pick yourself after that stays.
  In a fight the weapon waits until it is over, as another weapon empties your TP. `off`, or **Leave it as it is**, stops it. This needs [GearSwap](#changing-your-gear).
- A profile can also run commands when it starts, like `use fishing off`, `overlay on` or `on`. Press **Profiles** at the top of the page and write them under **When this profile starts**, one on each line,
  or press **Run at start** beside an example on the Commands page. Up to 20, without the `//ap`. They run from top to bottom, once, each time you log in, change to its job or switch to the profile.
  Saving, renaming or copying the profile doesn't run them, and neither does `//lua reload autopilot` while you are in the game, so what you changed by hand since then stays. Most of what you set is remembered without this, so it is for starting things and for what belongs to one kind of content.
  Write `on` or `off` after a switch, so it does the same each time. `profile`, `reload` and `import` can't be in the list. `//ap profile start` shows it, and `//ap profile start now` runs it.
  They are never in a share link, a download or an export, and are left out of a file you open or import, so nobody else's commands run in your game. Copying a file into `profiles` by hand does bring them along.
- `//ap profile delete Sortie` moves its file to `backup/profiles`, so you can get it back. A `.lua` file beside it holds what you changed with commands. Main always stays.
- Opened someone's file or link? Give it a name under **Profiles** and press **Create**, and it becomes a profile of its own.

## Sharing profiles

A profile is one `.json` file. Your own name isn't in it, but names you picked are, such as who gets Haste or who you assist. It is only data, so loading one can't run code,
and any name the game doesn't know is skipped.

- From Silmaril: `python tools/silmaril.py C:/Games/Settings C:/Games/Windower/addons/AutoPilot/profiles` turns its job setups into profiles. Ones you already have are left alone.
- Share: press **Profiles** at the top of the page, then Copy share link, or Download for a file. `//ap export` also writes the file.
  The whole profile is inside the link, so nothing is uploaded and the link never expires.
- Use someone's: press **Profiles**, then Open file. Give it a name and press Create to keep it next to your own, or close the window and press Save profile to replace the one in use.
  Or save it as `profiles/WAR_SAM.json` (your own job and sub) and type `//ap import`
- Try a real one: the buttons under **Examples** in Settings load the profiles in the `examples/` folder, which people play with themselves.
  They are only copies to start from. The game never reads that folder, so updating it can't change your setup.
- Add yours to the examples: `python tools/examples.py WAR_SAM` copies your saved WAR/SAM profile there without other players' names.
  With no name, `python tools/examples.py` copies all your profiles, and your settings of the built-in addons to `examples/settings/`.
  Then open a pull request. If that name is taken, call the file something like `WAR_SAM_tank.json` and run `python tools/starters.py`.
- Undo: delete that `.json` file and type `//ap reload` to go back to the built-in `.lua` profile

## Diary

The Diary page has what you do in game, a page for each day, with the day in short on top. It is on from the start, and the switch on the page or `//ap diary off` stops it, for all your characters.

- Fights are one line each: how long, your damage, hits, double attacks and weaponskills, and what it did to you. Your double attack rate for the day is on top. Weaponskills, spells and abilities you use have their own line, and so do enemy moves that hit you. Jumps count as abilities, not weaponskills.
- A weaponskill's line says how much HP the enemy had, like `at 10% HP`. If it killed, the line of the fight says about how much HP was left and how much damage was wasted.
  The game only gives an enemy's HP in %, so AutoPilot works out the rest from the damage everyone did. One that dies from full HP says nothing about waste until you have killed that kind more slowly.
  Your average over the last 50 is on the Weaponskills page. It counts with the diary off too, but not with Enemy records off, and is kept in `data/NAME_overkill.json`.
- What you get, buy, sell, trade, craft, fish up or throw away, and the gil that came or went with it. Things you use up bit by bit, like arrows and bait, are one line once you stop.
- Your gil: how much you have now, and a list of the last 30 days with what you had at the end of each, and what came in and went out. It is for the character you play, starts on the day you get this, and is kept in `data/NAME_gil.json`. The [Currencies](#currencies) page has a chart of it, and keeps counting it with the diary off.
- Farming runs has a row for each run: kills and points an hour, how much of the time you waited between fights, and about what it made or cost in gil. Click one for the details.
  A run is three or more enemies defeated in one zone, without leaving it and without a break of over 10 minutes. It works for earlier days too.
  A key counts for the run you used it in, at what you paid for it that day. If the diary of that day doesn't say what it cost, it is named and not counted. So is an item without a price.
  Read prices asks FFXIAH what your items sell for, through [Shop prices](#shop-prices). Nothing is asked until you press it, and nothing is ever bought or sold.
- Points, skill-ups and levels, zones, how far you walked, who you talked to, your job, and when Auto was on.
- Pick a day to look back. Next to each is the size of its file. "Clear this day" and "Clear everything" throw files away for good, after asking.

It is in `data/diary/NAME_DATE.tsv` on your PC, a file for each character and day, and nothing is sent anywhere. What people say is never in it, but names of players you cast on are, so look before you share a file.
It works out why items and gil came or went from what you did just before, so now and then it may name the wrong reason. Damage by your trusts and your party isn't counted.

## Damage log

AutoPilot writes down the damage you do to enemies, with what you really wore at that moment, so gear sets can be compared later. It never changes your gear by itself.
It is on from the start. The switch is on the Config page, under Fighting, and `//ap damagelog off` does the same. With Fighting switched off nothing is written.

- It has your swings, shots, weaponskills, spells, magic bursts, skillchains, damaging abilities, counters and your pet. Swings are one line for up to 5 seconds.
- Each line has the enemy, the damage, hits, misses, critical hits, your TP, your outfit and its GearSwap set, food, songs, rolls and other buffs, and what is on the enemy.
- A weaponskill counts the gear you had on when you used it, not what you changed back to right after.
- When it killed, the line says so, and about how much of the damage was more than the enemy had left.
- Compare your outfits, on the Weaponskills page, shows the average of each outfit for each job and weaponskill, best first, and what is different. It warns you when there are too few to compare:
  an outfit needs 30 uses, or 200 rounds for swings and shots. When two do about the same it says they are too close to call.
  It also tells you when the TP was too different to compare. Swings are compared for each round, which leaves out how fast you swing: a set with more haste can still win.
- GearSwap puts several sets on top of each other and doesn't say which. So the name of the set is the one that is most like what you wore.

For numbers you can trust, use each outfit on the same kind of enemy, with the same food and buffs, and at about the same TP.

`NAME_gear.tsv` has a line for each time your gear changed: what was asked for, how long it took, what the game did not put on and what stayed on instead,
and the slots your fighting set has no gear for. Look there when a piece stays on or off and you don't know why. It starts over at 5 MB and keeps the last one as `.old`.

The files are in `data/damage/` on your PC, and nothing is sent anywhere: `NAME_DATE.tsv` for each day, `NAME_outfits.tsv` with what is in each outfit, and `NAME_totals.tsv` with the averages.
All days of a character together stay under 60 MB. A long day of fighting is about 1 MB, so that is some two months, and then the oldest day goes. The averages still count it.
Names of other players and chat are never in it.

## Party log

AutoPilot writes down what everyone in your party and alliance does, so you can look up later who healed, who did the damage and who died to what.
It hears this from the game itself, so it also works for what you hide in chat. It is on from the start. `//ap partylog off` stops it, and so does Party log on the Config page, for all your characters.

- Cures with the HP they gave back and who got them, debuffs taken off, and raises.
- Damage by weaponskills, spells and abilities, and skillchains. Ordinary swings and shots are added up: one line a minute for each person and enemy.
- Damage you all take from enemies, added up in the same way for their swings, and deaths with what did it.
- The ID of the enemy is on each line about one, so you can tell two with the same name apart, and see which one killed somebody.
  It is the same number in the damage log, the log of enemy moves and the one of debuffs.
- Trusts are in it, and pets with the name of their owner. Each line has the time, the zone, and the job of who did it if the game told it. It doesn't for most trusts, or for somebody who is anonymous.
- The level and master level of who did it are on each line too, as they were at that moment, so Level Sync can make them lower. They are empty for trusts and pets, for somebody who is anonymous,
  and until the game has told about them. That can take until they change something or you zone.
- It only has what happened near enough for the game to tell you.
- What you do yourself is in the other logs, and not here again: your cures in the healing log, your damage in the [Damage log](#damage-log), and enemy moves that reach you in `data/enemy_moves.tsv`.
  With the healing log or the damage log off, those of yours are written here.
- With two of your characters in the game on one PC, both write in it. Look at the lines of one of them, by the name under `seen by`.

It is `data/party.tsv` on your PC, and opens in a spreadsheet. It starts over at 5 MB and keeps the last one as `party.tsv.old`.
Nothing is sent anywhere. It has the names of the players you play with, so look before you share it. What people say is never in it.

## Logs

The Logs page shows what happened, newest first, with a search and a button to export it to `exports/NAME_log.txt`. You choose how much is written down. The higher, the closer to the game itself:

1. What AutoPilot, its displays and its GearSwap say in chat. It starts here.
2. Also the commands they send to the game, and the `//ap` commands you type.
3. Also game events: zones, jobs, targets, status effects and every action near you.
4. Also packets, with their name, size and first 48 bytes. Those about where everyone stands are only counted.

Each level has the ones before it too. It keeps the last 4000 lines in memory, so a crash or `//lua reload` loses them, and then it is at level 1 again. Lua errors are in Windower's console, not here.
If something in AutoPilot breaks while it plays, it stops running, turns Auto off and says in chat what broke.
Chat, tells, bazaar messages and what the game sends when you log in are never written down, only their size. Levels 3 and 4 do have the names of players near you.

## Hosting the page

`docs/` is a plain page with no server. GitHub Pages serves it from the `main` branch, `/docs` folder.
The public page only edits files. Only the page opened by `//ap ui` can talk to your game.
`SITE` near the top of the script in `docs/index.html` holds the public address, so share links work from `//ap ui` too.

## Files

- `profiles/JOB.lua`: the starter profile of each job. Made by `tools/starters.py`, which also makes `docs/examples.js` for the page.
- `profiles/default.lua`: explains the settings in these files. Only used if a job's file is gone.
  If you write one by hand and a part is missing, AutoPilot says which in chat and uses the next one it finds: `JOB_SUB.lua`, `JOB.lua`, then `default.lua`.
- `profiles/JOB_SUB.json`: your edited profile, used instead of the `.lua` one. `profiles/JOB_SUB@NAME.json` are the others you made for that job.
- `examples/JOB_SUB.json`: profiles people share. `tools/examples.py` copies yours there and adds them to the page.
- `examples/settings/`: settings of the built-in addons people play with, laid out like `data/`. Copy a file into `data/` to use it.
- `data/`: your remembered choices, and your fishing picks. Delete a character's file to go back to the profile.
  `gm_NAME.json` is there while that character is stopped because a GM wrote, and `//ap gm ok` takes it away. `lib/gm.lua` explains it.
  If a file there can't be read, like after a crash, AutoPilot says so in chat, starts a new one and keeps the old one with `.damaged` after its name.
- `lib/chain.lua` plans chains, `lib/brain.lua` decides, `lib/magic.lua` picks spells, `lib/status.lua` knows who has which status effect, `lib/track.lua` remembers what the smaller boxes show, `lib/colure.lua` your geomancy for its box, `lib/react.lua` picks the answer to a move, `lib/supplies.lua` knows when you run low on tomahawks and ninjutsu tools, `lib/pact.lua` does blood pacts, `lib/support.lua` handles trusts, medicine and movement, `lib/fisher.lua` fishes, `lib/fishing.lua` keeps your fishing picks, `lib/fishlog.lua` keeps the fishing log, `lib/fishmarket.lua` has the prices of fish, `lib/craftmarket.lua` what crafts earn, `lib/crafter.lua` crafts, `lib/met.lua` the enemies you met, `lib/diary.lua` writes your diary, `lib/overkill.lua` how much HP your weaponskills wasted, `lib/crafting.lua` how many you can make from your bags, `lib/recipes.lua` every recipe, `lib/trend.lua` where prices are going, `lib/contest.lua` remembers the Fish Ranking contest, `lib/besieged.lua` Besieged, `lib/watch.lua` your watch list, `lib/fishdata.lua` knows every fish and rod, `lib/auction.lua` knows what the auction house takes, `lib/lists.lua` changes the lists of SellNPC and AutoJoin for the page, `lib/view.lua` builds the overlay and messages,
  `lib/profile.lua` checks shared files, `lib/web.lua` serves the page, `lib/options.lua` describes every choice of the displays and tools for it, `lib/treasure.lua` and `lib/finder.lua` are behind the Treasure and Find items pages, `lib/keys.lua` sets your keys, `lib/magiccommands.lua` has the commands that change your magic, `lib/gearfit.lua` checks your gear against all your job files,
  `lib/partylog.lua` writes down what your party does, `lib/saylog.lua` what you say to it, `lib/damagelog.lua` your damage, `lib/outfits.lua` what you wore for it, and `lib/damagesums.lua` compares them.
- `lib/curtain.lua` hides all boxes while a game window is open.
- `displays/`: the displays and tools, by their own authors. `lib/displays.lua` runs each one apart from the rest. Their settings are in `data/`.
- `gearswap/engine/`: GearSwap itself, unchanged. `lib/gearswap.lua` runs it apart from the rest. `gearswap/data/`: the job files and what they share.
- `tools/history.py` keeps `docs/history.js`, the versions on the Release notes page. GitHub runs it with each release.
- `tools/commands.py` makes `docs/commands.js`, the list on the Commands page, from what `//ap help` says.
- `tools/make_site_data.py` rebuilds `docs/data.js`, `lib/items.lua` and `lib/spells.lua` after a game update.
  `tools/items.py` lists the medicines it may use and what each one is for, and `tools/spells.py` does the same for spells.
  `tools/ability_jobs.py` lists which job has each ability, so add new abilities there.
  `tools/descriptions.py` reads the game's help texts from your FFXI folder. `tools/trust_jobs.py` has each trust's job.

## Changing your gear

AutoPilot can change your gear for every spell, weaponskill and ability by itself, with [GearSwap](https://github.com/Windower/Lua/tree/live/addons/GearSwap) built in.
You don't need the separate GearSwap addon. It starts switched on, and if you had it off from before version 0.10 it is switched on once.

1. Your job files go in `gearswap/data/`. The 22 that are there are the author's own, so they name the author's gear. Use them as a start, or put yours there under a name like `Anna_WAR.lua`, which no update replaces:
   a job file made for GearSwap works as it is. If it includes other files, such as Mote's from `GearSwap/libs/`, put those there too.
2. Type `//gs reload` to read your files again. The separate GearSwap is unloaded, if you have it, because two of them would fight over your gear.
3. Once you are happy with it, untick GearSwap in the Windower launcher. `//ap gearswap off` goes back to the separate one, and AutoPilot remembers that.

`//gs` commands work as before. The job files here use `AutoGear.lua`, which decides when each set is worn, and these keys and commands:

| Key | Command | |
|---|---|---|
| F12 | `//gs c gear` | Next gear mode, such as TP, ACC or DT. `//gs c gear DT` picks one, `//gs c gear list` shows them. On Red Mage, `//gs c gear Naked` takes off everything but your weapon, also while you cast, so ailments land on you in the assault Azure Ailments |
| F9 | `//gs c weapon` | Next weapon mode. On Corsair and Red Mage, `//gs c weapon Damage 1` holds damage 1 daggers, to hit without killing, as in the assaults Deserter and Azure Ailments. Without Dual Wield it is one dagger |
| F11 | `//gs c th` | Treasure Hunter: None, Tag or Full Time. Behind it is what is on your target: `TH9` when the game said so, `TH4?` when it is a guess from the gear of your first hit |
| Ctrl+F12, Ctrl+F11 | `//gs c jobmode`, `jobmode2` | Extra modes, on jobs that have them |
| Ctrl+F10 | `//gs c modes` | Every mode you have, what it can be, and its key |
| Ctrl+F9 | `//gs c hold` | Keep on what you are wearing. Again, or `//gs c auto`, to go back |
| | `//gs c kite` | Kiting: your idle DT gear with running speed, and it stays on in a fight. Again to turn it off. `on` and `off` work too |
| | `//gs c sets cure` | The names of your sets with that word in them |
| | `//gs c wear Midcast.Cure` | Put on a set and keep it on until `//gs c auto` |
| | `//gs c use <item>` | Put on an enchanted item and use it. Also `warp`, `holla`, `dem`, `mea` and `cp` |
| | `//gs c fish` | Put your fishing rod on, on any job, or take it off again |
| | `//gs c rod <name>` | Which rod that is, on every job. `best` is the best one you carry, and no name shows what is picked |
| | `//gs c needs` | Gear to go for on this job, the same as `//ap needs`. `//gs c wishlist` does it too |
| | `//gs c stats` | Show or hide your stats in the box |
| | `//gs c stats all` | All your stats in the box, or only DT, haste, hit, crit and double attack again |

For each spell, ability and weaponskill, the [Logs](#logs) page has a line that says which of your sets went on and who it was on, like `set JA.Provoke <t>` or `set JA.Berserk <me>`.
`<t>` is your enemy, `<me>` is you and `pt` is your party. On a friend it gives their name.
When the set isn't named after what you used, the name is added at the end: `set Midcast.Cure Cirem (Cure IV)`.
A set with nothing in it gets no line. `//gs c info` also shows these lines in chat, and again to stop that.

Jumps are hits, so they are done in your fighting gear (`sets.OffenseMode`), also on jobs with Dragoon as their support job. A set of their own, like `sets.JA["Jump"]`, goes on top.

If you carry a Shneddick Ring, it is on for every job whenever you are not fighting, so you always walk fast. The ring of your set goes on when you fight, cast or rest.
To wear it only while you move, put `Idle_Ring = false` near the top of your job file, under `include('AutoGear')`. `Idle_Ring_Slot = 'left_ring'` puts it on the other hand, as on Ninja and Puppetmaster.

The idle sets in the job files it comes with take the most damage off that counts, 50%, with the Shneddick Ring on, standing or running. That is for their author's gear. They also give some Regain, so your TP goes up a little while you stand or run:

- **Every job** wears the Rep. Plat. Medal. Its Regain only counts for citizens of Bastok.
- **Thief, Beastmaster, Dragoon, Blue Mage and Dancer** also wear Gleti's Cuirass and Breeches, for Regain +10 in all. It costs some magic evasion and HP.
- **Pet sets** can be under 50%, as they keep your pet alive first. So can Dancer's Farm set.

`//ap fit` and `//ap best` count the Shneddick Ring as well when they look at an idle set, and give Regain a value there.

Your weapon can follow your support job. Put a line like `Subjob_Weapon = { DRG = 'Savage Blade', SAM = 'Chango' }` near the top of your job file, under `include('AutoGear')`, with the names of your weapon modes.
It picks that weapon when you change to the job or change support job. A support job that isn't in the list gets the weapon your job file starts on. One you pick yourself with F9 stays until you change support job.
The Warrior file here starts on Savage Blade with Dragoon, and on Chango with any other.

To run from a monster, `//gs c kite` keeps you fast and hard to kill until you turn it off, and your box says KITING. Put `/console gs c kite` in a macro to have it ready.
It wears your `sets.Idle.DT` with the Shneddick Ring, or your `sets.Movement` if you don't carry the ring. Gear in `sets.Kiting` in your job file goes on top.
Spells, abilities and weaponskills still change your gear for a moment.

Put on a Warp Ring by hand, or anything else you use, and it stays on for a minute so you can use it. After that, even if you stand still, or when you zone, your normal gear comes back by itself. If the game misses that while you warp, it tries again every few seconds. `//gs c warp` does it all for you.

The box in the game shows each key and what it is set to. When you change one, it lists all the choices for a few seconds. Drag it where you like, or `//gs c display` to hide it.

Under your modes, the box shows your **DT** (damage taken), **Haste**, what you get **Per tick**, **Hit** rate, **Crit** rate and **Double** attack rate. `//gs c stats all` shows the rest too, for when you build a set.
You don't need to watch the rest in a fight: with the automatic TP gear, GearSwap already wears more accuracy when you miss, and the Dual Wield your haste needs.
The numbers are percentages, coloured as the game shows your skills: **white** under the cap, **blue** at it,
and **orange** past it, where the rest does nothing.
Orange is not always a mistake. A piece can be worth wearing for its other stats when some of its haste or damage taken is wasted: Lehko's Ring still gives its Store TP and critical hits.
`//ap best` counts nothing past the cap, so a set it makes can still be orange. Then it found nothing better among your gear.

- **DT**: physical (PDT) and magic (MDT) damage taken from your gear, each with plain DT in it. The cap is 50%. With `all`, also the plain DT, PDT and MDT it is made of, and `Shell on: magic hurts less` while you have Shell: it cuts magic damage again, on top of the MDT from your gear. The game doesn't tell how strong your Shell is, so there is no number for it.
- **Haste**: where your haste comes from, each counted apart: **Equip** (cap 25%), **Spell** others cast on you (cap 43.75%):
  Haste and Haste II, Bard Marches, Geo-Haste, Embrava, and Blue Magic such as Erratic Flutter, and **JA**, your own abilities such as Hasso and Samba (cap 25%), only when you have one on.
  Each is coloured as above. With Dual Wield, also how much you wear and how much you need.
- **Per tick**: the HP, MP and TP you get every 3 seconds, like `HP +10  MP +4  TP +0`. It counts your gear (Regen, Refresh and Regain), set bonuses, Auto Regen and Auto Refresh of your main and support job,
  and the Refresh spells and drinks like Yagudo Drink that AutoPilot saw you get. A Refresh spell counts at its plain amount: the caster's gear can make it stronger.
  After `more from` it names what gives more when it can't know how much: gear that only says `Adds "Refresh" effect` without a number, Regen spells, Ballad, Paeon, Embrava, Geomancy, and the rolls of Evoker, Dancer and Tactician. A Refresh that was already on when AutoPilot loaded is named too.
  What takes HP or MP, like poison or an avatar, isn't subtracted. Auto Refresh and Auto Regen of a Blue Mage aren't counted, as they depend on the spells you set. There is no cap that anybody knows of.
- **Accuracy**, **Attack** and **Defence** (with evasion), with `all`: as the game counts them, with your food and buffs, also for your off hand and ranged weapon when you have one.
- **Hit**: how often you hit the monster you are fighting. Blue means you have enough accuracy: near 99%, the most with a one-handed weapon, or 95% with a two-handed one.
  White below that. It can't go past the cap, so it is never orange. Grey for the first few swings, and a grey `-` before you swing at this monster.
  Then **Acc** and **Att**, your accuracy and attack as the game counts them, with your food and buffs, so you can see what a set does to them.
  It asks with `/checkparam <me>` a few seconds after your gear stops changing, and keeps the answer out of your chat. Grey means it is waiting to ask again.
  It doesn't ask again when only a buff comes or goes, as that happens all fight, so the numbers count your buffs as they were when it last asked.
- **Crit**: how many of your hits on this monster were critical hits.
  With `all`, the **Melee** line has the critical hit rate your gear adds, as `Crit`. Your real rate is higher, as it also has the base rate, your DEX against the monster's AGI, traits and buffs.
  It has no real cap, so it stays white. Grey for the first few hits, and a grey `-` before your first.
- **Double**: how many of your attacks were double attacks. It counts on every monster, each hand apart, and shows **Triple** once you had one.
  Grey for the first 20 attacks, and a grey `-` before your first.
  With `all`, the **Melee** line has the Double Attack your gear adds, as `DA`. Your real rate is normally higher, as traits, merits and buffs count too.
  An attack that starts with a miss isn't counted, as Zanshin swings again after a miss and looks the same. A swing that kills ends the attack, so the rate comes out a little low on weak monsters.
- **M.Acc**, with `all`: magic accuracy from your gear, and how many of your spells on this monster landed. Magic accuracy has no cap: what you need depends on the monster.
- **M.Attack**, **M.Defence**, **Melee**, **Ranged**, **Casting** and **Other**, with `all`: more from your gear, such as magic attack bonus and magic damage, magic evasion,
  Store TP, double attack, critical hit rate, PDL, Subtle Blow, Snapshot, Fast Cast, Cure Potency, Treasure Hunter and movement speed. Set bonuses count in all of these.
  Each line shows only when you wear some of it. The ones with a cap are coloured as above (numbers from BG Wiki):
  Fast Cast 80%, Snapshot 70%, Subtle Blow 50% and Subtle Blow II 50% (75% for both), Cure Potency 50% and Cure Potency II 30% on top,
  Magic Burst 40% (Magic Burst II has none), critical hit damage 100%, Treasure Hunter 8 on Thief and 4 on other jobs,
  spell interruption down 102% (your merits count, Aquaveil is apart), and Blood Pact delay 15 seconds, with 15 more from Blood Pact delay II (30 for both).
  Fast Cast, Snapshot and Subtle Blow count what your job has without gear, so a Red Mage's Fast Cast starts at 38.
  Treasure Hunter counts the 3 a Thief has without gear, or 2 with Thief as your sub job.
  Store TP, double, triple and quadruple attack, critical hit rate, weapon skill damage and Conserve MP have no cap, so they stay white.

On Red Mage, Black Mage, Scholar and White Mage, `all` also shows **M.Acc** for your debuff set (`sets.Midcast.Enfeebling`), whatever you wear right now.
It is a plain number with no cap: what you need depends on the monster.

The game does not give AutoPilot your elemental resistances. Your Equipment menu shows them, under Attack and Defense.

These lines come with `BestInSlot.lua`. `//gs c stats` hides them.

Hold Shift with F9 to F12 to go back one. With the Ctrl+F11 and Ctrl+F12 modes, hold Alt instead of Ctrl.

`BestInSlot.lua` fills those sets from the gear you own, with BG Wiki's and the game's own numbers. It counts set bonuses, and while you fight it changes to more attack once
your haste and accuracy are enough. What to go for next is in the [need list](#gear-to-go-for). Both files explain themselves at the top.
The set bonuses of the Adoulin armour from 2026 are in it for Egbesu, Slate and Olorun. Ruwa, Nero, Nzame, Rayless and Caligo have one too, but BG Wiki has no numbers for it yet, so it isn't counted.

### Gear to go for

Change to a job, and AutoPilot says the 5 items that would help that job the most, best first. The first time that takes a few minutes, and after that it is there at once. This is your need list. For example:

    1. Clr. Torque +2 (Healing). Cure: about +5.2% over your Cleric's Torque. Can be bought, or made from your Cleric's Torque, from Dynamis Divergence.
    2. Embla Sash (Enhancing). Enhancing: about +6.2% over your Plat. Mog. Belt. From Domain Invasion.

It says this once for each job until you log out or reload AutoPilot, and never while you or your party fight. `//ap needs off` or the switch on the Gear page stops that. `//ap needs` shows it any time.
The Need list also has a switch on the Config page, under Changing my gear. With that off it does nothing at all, and the same goes for `//ap use need list off`.

**Gear to go for** on the Gear page has the whole list for any of your jobs. `//ap needs full` writes it to `exports/NAME_JOB_need_list.txt`.

- **By what the job does**: hitting, weaponskills, shooting, pet, healing, magic damage, enfeebling, enhancing, songs, geomancy, casting speed, staying alive and idle. A job only has the ones it uses.
- **The first 5 take turns.** 4% more healing is not the same as 4% more damage, so these are not put in one ranking. What matters most to the job has more turns:
  a White Mage gets healing first, then enhancing and casting speed.
- **What it gains** is about how much more damage, healing or shorter casting that one piece gives in the set it helps the most, over what you have now. For idle and staying alive it only says which stats you win.
  An item that helps many of the job's sets goes before one that helps a single set.
- **What it costs you is counted.** Damage taken and haste stay at the cap they are at now, and anything past a cap (Fast Cast, Cure Potency and so on) counts for nothing.
- **What it takes to get**: where it comes from, or that this is not known here, whether it can be bought, whether it is an upgrade of a piece you have, whether you have it and it only misses its rank or augments, and whether it is a long project.
- **You have it already, but not in a wardrobe or your inventory**: those are in a list of their own. An item to get has to beat them.
- **Not interested** leaves an item out for that job, and **I have it** for all jobs. The next best takes its place. **Put back**, under Left out, brings it back.
- When fewer than 5 items would really help, it says so and doesn't fill up the list.
- **Look first** means that the piece you have now does something that has no number, so look at that yourself.

It makes the list a little at a time, so the game goes on, and waits while you or your party fight. One you ask for goes faster, and first. The answer is kept in `data/needs`. When your gear or your job file changes, or an update of AutoPilot changes how gear is scored, it is made again.

It is an estimate from the stats on the gear at its top rank and augments, not a damage test. Weapons, shields and instruments are not scored: the ones your job file names and you don't have are at the end of the list.
Which sections a job has, how much each counts and which weaponskills it looks at are in `gearswap/data/BestInSlot-Need.lua`.

### Best sets from your gear

`//ap best war` makes the best set you can for each kind of action of a job, whatever job you are on: idle, Fast Cast before a spell, Blood Pact delay, cures, enfeebling, nukes and bursts while casting, hitting, shooting and each weapon skill.
`//ap best` does all your jobs, which takes some minutes. You can go on playing.

It starts from nothing, so your job file is not taken as right. Each set is then compared to yours. The Gear page and `exports/NAME_JOB_best_sets.lua` show:

- the piece for each slot with the stats that matter there, and what you wear now
- the totals, and how close the set is to the caps. These come before anything else:
  - **damage taken**: 50% physical and 50% magic from gear, in every set but weapon skills, Fast Cast and Snapshot, which are only on for a moment
  - **haste**: 25% from gear, in the sets you hit in
  - **accuracy**: enough for a 95% hit rate on enemies around level 132, or 138 in the accuracy set. More than that is worth nothing
  - attack can't be capped with gear alone. It takes songs, rolls and Dia too
  - the other caps the gear box shows (Fast Cast, Snapshot, Subtle Blow, Cure Potency, Magic Burst, crit damage, spell interruption, Treasure Hunter and Blood Pact delay):
    what goes past the cap counts for nothing. What your job and merits give without gear counts first, so a Red Mage's Fast Cast set stops at 42 from gear,
    and a Thief's Treasure Hunter set at 5
- on Summoner, a **Blood Pact delay** set for `sets.Precast.BP`, also when your job file has none. GearSwap wears it as you use a Blood Pact,
  so the pact comes back sooner, then your `sets.Midcast.BP` for its damage. It stops at 15 seconds of each kind, and less of the second kind once your job points take some of the 30
- sets for hitting with normal accuracy, for when you miss, and for when your attack is capped (`PDL`). The game doesn't tell when attack is capped, so you pick that one yourself
- better pieces that are in a bag you can't equip from
- how close the set is to the best there is, and the pieces that would help it most, with where they come from.

`//ap best` never changes a job file by itself. Copy the sets you like, or let AutoPilot put them in (below). Weapons, shields, instruments, ability sets (`sets.JA`) and Dual Wield gear are left out. For set conditions like weather or the time of day, look at the piece yourself.

#### What to get next

`//ap best` also compares your sets with the best gear in the game, and writes `exports/NAME_upgrades.txt`: the pieces to get, those that help the most sets by the most first. It says where a piece comes from, which jobs and sets it is for, what it would replace, and its price if the shop prices tool knows it. Pieces you have, but not at their top rank or with the right augments, are in a list of their own. So are rewards you can only have one of, like the rings of The Voracious Resurgence, when you took another one.
For one job, as with `//ap best war`, it also says how close each set is to the best there is. For all jobs that would take too long in the game, so use `python tools/best_sets.py exports/NAME_gear.json` for it.

None of this needs the internet. The stats are Windower's own, and `gearswap/data/BestInSlot-Gear.lua` has what those leave out: the numbers of the top augments, where a piece comes from, and which pieces are in the best sets of each job.

- "The best there is" goes by the same weights as your own sets, so it is an estimate too, not a damage test. Weapons, shields and instruments are not in it.
- Ambuscade capes count with their best augments. Gear with random augments, like Herculean, Merlinic, Odyssean and Dark Matter augments, counts without any, so your own can be better than it says.
- After an update of the game: `python tools/bis.py ideal.json`, then `python tools/gear_db.py fetch PAGES ideal.json` and `python tools/gear_db.py build PAGES ideal.json`. That reads BG Wiki, one page every 30 seconds as they ask, and only the pages it doesn't have yet.

#### Putting them in your job file

`//ap best use war` makes the sets and writes them into the job file, and `//ap best use all` does that for every job. The Gear page has a button for it.

- **Your old file is always saved first**, in `AutoPilot/backup/gearswap`, with the date and time in its name. If it can't be saved, or if the new file would not load, nothing is changed. AutoPilot never deletes these copies.
- `//ap best undo war`, or **Undo** on the Gear page, puts the old file back. Do it again to go back one more. The file you had until then is saved too.
- `//ap gs reload` uses the file that is there now, if you are on that job.
- Only sets that get at least 2% better or closer to the damage taken cap are changed. Weapons and everything else in the file stay, and so do sets with a purpose a score doesn't know, like Refresh, songs and pets.
- Gear your file names that you don't have yet moves to the set's `goals`, so you wear it as soon as you have it.
- It knows the set names of the job files that come with AutoPilot, like `sets.OffenseMode.TP` and `sets.WS`. In your own file, sets with other names stay as they are.

The weights are in `BestInSlot-Data.lua`. Those for hitting and weapon skills come from `tools/weights.py`, which works out what one point of each stat adds, with BG Wiki's damage formulas. The others are judgement calls.
Without the game, `python tools/best_sets.py exports/NAME_gear.json WAR` does the same with a file from `//ap export all`. Your nation is in that file since December 2026: make a new one if yours is older.
`python tools/job_files.py exports/NAME_gear.json WAR` writes them into the job file, for the sets that get at least 2% better or closer to the damage taken cap.
Weapons stay, and so do sets with a purpose a score doesn't know, like Refresh, songs and pets.

**Goals**: gear a set named that you don't own yet moves to `goals = { body = "..." }` in that set. You wear it once you own it, if the set gets better by it without losing damage taken or haste.

### Where your gear fits

`//ap fit` scores everything you own in the sets of all your job files, whatever job you are on. It takes a minute or less, and you can go on playing. `//ap fit war` does one job.
The Gear page of the editor and `exports/NAME_gear_fit.txt` then show:

- pieces you own that score higher than what a set has now, with the sets they are for
- gear your job file names that is in a bag you can't equip from
- gear that is in no set, with where it comes closest. What is on a storage slip is left out, as it takes no room.

It only tells you, and never changes a job file. The scores are estimates from the stats on the gear, with the weights in `BestInSlot-Data.lua`. They are not a damage test.
"Look first" means the piece it would replace does something the numbers leave out. Weapons, shields, grips and instruments are not scored.
It understands job files with sets named like the ones here, such as `sets.OffenseMode`, `sets.WS` and `sets.Midcast`.

`//ap export all` (or `export gear`) writes every piece you own, from every bag, wardrobe and storage slip but no fishing bait, to `exports/NAME_gear.json`, like xigear does, with its bag, augments, rank, stats, jobs and the game's text, links to BG Wiki and FFXIAH,
and what it sells for if the shop prices tool is on. The file is there at once. If there are prices to read, they are added about a minute later.
The file has your character's name in it, and nothing is sent anywhere.

To use the separate GearSwap with AutoPilot instead, copy `gearswap/AutoPilot-Link.lua` to `GearSwap/data/` and add `include('AutoPilot-Link')` as the last line of your job file.
It lets the page show and AutoPilot change your gear and weapon modes, if your file calls them `state.OffenseMode` and `state.WeaponMode`.

## Tests

The tests play AutoPilot in a pretend game: they change your HP, TP, buffs and enemies and check what it types. You don't need the game open, and your own settings aren't touched.

    pip install lupa==2.8
    python tests/run.py

Add a name to run one part, like `python tests/run.py heal`, or `--coverage` to see which functions no test has run. Several parts run at the same time. GitHub runs them on every pull request,
and one by the owner of the repository merges by itself when they pass. `tests/game.lua` is the pretend game.

## Using Windower's own version instead

AutoPilot's versions of the displays and tools are changed to fit in, and it uses those. If you would rather have the original of one, tick it in Windower's launcher (or put its folder in `Windower/addons`),
then pick "Windower's own" under Settings, Whose version, or type `//ap show battlemod original`. AutoPilot then loads that one and leaves its own off. `//ap show battlemod ours` goes back.
The original keeps its own settings, and its page and choices in the editor only work with AutoPilot's version. For your gear, `//ap gearswap off` goes back to the separate GearSwap.

## When their authors update the built-in addons

Windower's launcher can't update the addons that are inside AutoPilot. So once a week GitHub looks if their authors changed them, and opens
[an issue](https://github.com/teejay614/AutoPilot/issues) that says what is new.

Most of those addons were changed to fit in, and those changes stay. It only adds what the author changed since the version we have, and puts that on a branch with a link to make
a pull request of it. The tests run on that, and it merges when they pass. If the author changed the same lines as we did, it leaves the addon alone and says it has to be done by hand.

    python tools/upstream.py

shows the same list on your PC, with [gh](https://cli.github.com) signed in. `tools/upstream.json` says where each one comes from and which version we have. If you bring something in by hand, change `seen` there too. The issue closes when all is in.

## Licence

AutoPilot is free software under the [GNU General Public License](LICENSE), version 3 or later. You can use, change and share it, as long as what you share
stays under the same licence, with its source.

The fishing comes from [fisher](https://svanheulen.gitlab.io/fisher/fisher.zip) by Seth VanHeulen, under the same licence. `lib/fisher.lua` is a changed version of it
and `lib/fishdata.lua` is its data.

The recipes in `lib/recipes.lua` come from [LandSandBoat](https://github.com/LandSandBoat/server), under the GNU General Public License, version 3. `tools/recipes.py` makes that file.

The list of NMs in `lib/nms.lua` is made by `tools/nms.py`. It has facts from [BG Wiki](https://www.bg-wiki.com), like places, times and drops, but none of its text. The rest is from
[LandSandBoat](https://github.com/LandSandBoat/server), under the GNU General Public License, version 3, and the game's own files.

The Zone page and the move lookup show text from [BG Wiki](https://www.bg-wiki.com), which its writers share under [CC BY-NC-SA 3.0](https://creativecommons.org/licenses/by-nc-sa/3.0/). None of it is part of AutoPilot: your browser gets it from there.

The displays keep their authors' own BSD licence, which is in each file (PetTP's has no licence text): Equipviewer by Tako and Rubenator, SkillChains by Ivaar,
Scoreboard by Suji (Jerry Hebert), DistancePlus by Sammeh, TParty by Cliff, PetTP by SnickySnacks, and BattleMod by Byrth, SnickySnacks and Kenshi.

So do the tools: Omen by Braden and Sechs, AutoJoin by Arcon, AutoRA by Banggugyangu, RollTracker by Balloon, instaLS by Byrth, dupefind by Lili, findAll by Zohno (Giuliano Riccio), Pouches by Omnys, SpellCheck by Zubis (Damien Dennehy) and Treasury by Ihina.
SellNPC by Ivaar and Kaiconure is under the MIT licence, in `displays/sellnpc/LICENSE`. So is [Whereisdi](https://github.com/aphung/whereisdi) by Kosumi (Asura), in `displays/whereisdi/LICENSE`,
with sha2.lua by Egor Skriptunoff (MIT) and the JSON reader from a gist by Tyler Neylon that Whereisdi ships. AutoPilot makes it ask only once a minute and without holding up the game, and added `//di chat`.

Where the floors of Limbus are and what the NMs there are called was learned from [Where Is NM](https://github.com/Mandracord/whereisnm-addon) by the Mandracord team, whose site Vana Portal also has the reports of other players. The numbers of the assaults are
from [LandSandBoat](https://github.com/LandSandBoat/server) and [Chronicle](https://github.com/jintawk/ffxi-chronicle). The code is AutoPilot's own.

The names of the missions and quests, and how to read each storyline, come from [Chronicle](https://github.com/jintawk/ffxi-chronicle) by jintawk, under a BSD licence, which is in `lib/journaldata.lua`.

The gear changing is [GearSwap](https://github.com/Windower/Lua/tree/live/addons/GearSwap) by Byrth, under its own BSD licence, which is in each file of `gearswap/engine/`.
The job files began from Mirdain's. Thank you for those.
