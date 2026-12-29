# Hunt helper: the design

Status: approved by the owner on 28 December 2026.

## What it is for

The Adoulin areas have 24 NMs that leave a Treasure Box (August 2026) or a Treasure Chest (December 2026) with armour and Celestites.
Hunting them means keeping track of respawn times, placeholders, keys and what you still miss, often for two NMs in two areas at once.
The hunt helper keeps track of all that in one box in game.

## What the owner decided

- The idea: "Pop timers, placeholders, keys and the pieces you still miss, in one box."
- The approach: a box that follows you.
- All 17 missing pieces count, whatever job they are for.
- The Celestites are listed too.

They approved the rest of this design as it is written here.

## Approaches

1. **A box that follows you (picked).** It shows the area you are in, and timers from other areas. It doesn't choose your next NM.
2. A box that guides you to one piece. Easy to follow, but poor for two NMs at once, which is how the owner hunts.
3. A table on the page, with a small timer box. Good for planning, but you leave the game window to see what you miss.

## What counts as missing

- All 40 armour pieces, for all jobs. A piece is yours when it is in any of your bags, wardrobes or storage.
- The 13 Celestites these NMs give. You need each one only once, as Syndella registers it for good.
  AutoPilot remembers each one it has seen in your bags, so it still counts after you trade it.
  For one you traded before this was made, type `//hunt got regen`. `//hunt miss regen` puts it back.
- On 28 December the owner misses 17 pieces and 9 Celestites. That leaves something to get from 15 of the 24 NMs.

## The box

In a hunting area. Something is near you:

```
Hunt: Rala Waterways
 Stoneskin Slime  D-8/D-9  here, 23 yalms NE
   Caligo Boots
 Resilient Slug   L-6/L-7  placeholder back in 1:20
   Rayless Socks, Celestite (Inhibit)
Keys  Box yes, Chest no (sold again in 14:20)
```

Right after a kill, with another NM's timer running elsewhere:

```
Hunt: Foret de Hennetiel
Treasure Box  2:41 left
Elsewhere
 Stoneskin Slime  Rala Waterways  back in about 6:10
Keys  Box yes, Chest yes
```

Rules:

- **When it shows:** in a hunting area with something you miss, in Western Adoulin where Shabi sells the keys, and anywhere while a timer runs. The chest countdown shows in the area the chest is in.
  Otherwise it is hidden. In Western Adoulin it goes away for good once you miss nothing.
- **Order:** the box or chest countdown first, as it is the shortest. Then the NMs here, then the ones elsewhere, then the keys.
- **Only what you miss:** an NM with nothing left for you isn't listed. The chest countdown still shows if you kill it.
- **Elsewhere:** a line goes away 30 minutes after the NM died if it is a timed one, or 10 minutes after it can come again if it has a placeholder.
- **Colours:** green is near you now, yellow is due, grey can wait. The words always say it too, so nobody needs the colours.
- **Moving it:** drag it, like the other boxes.

What it says about a timed NM:

| Words | When |
|---|---|
| `here, 23 yalms NE` | it is alive within 50 yalms |
| `back in about 6:10` | counts down to 17 minutes after it died |
| `any time now` | 17 to 20 minutes after it died |
| `should be up` | later than that, or you saw it alive in the last 30 minutes |
| `time not known` | you haven't seen it die in the last 3 hours |

What it says about an NM with a placeholder:

| Words | When |
|---|---|
| `here, 23 yalms NE` | the NM is alive within 50 yalms |
| `placeholder here, 12 yalms N` | the placeholder is alive within 50 yalms |
| `placeholder back in 1:20` | counts down to 3 minutes after it died |
| `kill the placeholder` | it should be up, or you haven't seen it die |
| `can come again in 18:00` | December NMs: 30 minutes after the NM died, 45 for Duskblade Dullahan |

The August NMs have no known wait after they die, so they go straight back to the placeholder.
The NM being near goes before everything else. `can come again in` goes before the placeholder lines.

Keys: `yes` when you hold one. `no` when you don't and Shabi should have one. `no (sold again in 14:20)` when you bought one and it isn't midnight in Vana'diel yet.

## In chat

- `Hunt: Stoneskin Slime is here, 23 yalms NE.` Once each time it appears near you, if it has something you miss.
- `Hunt: Stoneskin Slime can be back any time now, in Rala Waterways (D-8/D-9).` Once, wherever you are, if it has something you miss.
- `Hunt: the Treasure Chest goes away in 1 minute.` Once, if you are still in the area. Not after you have used a key on it.

There is nothing in chat about placeholders, as that would be a line every 3 minutes.

## Commands

- `//hunt`: every NM that has something you miss, by area. The area with the most to get comes first. Each line has the place, what you miss, and the advice below.
- `//hunt got <name>` and `//hunt miss <name>`: change what counts as yours.
- `//hunt box` and `//hunt tell`: turn the box or the chat lines on or off.
- `//hunt help`.

Advice, for three NMs:

- Ethereal Umbril: `It can doom you. Bring Holy Water or someone with Cursna.`
- Duskblade Dullahan: `Its attacks in front of it hit hard. Put Reraise on.`
- Everlasting Marolith: `It lies there as stones you can't target. Walk up to it.`

## Settings

Under Settings on the page: on or off, the box, the chat lines, the timers from elsewhere, the size of the text and the background. It starts on. There is no page of its own.

## How it knows

- **Near you:** it looks at what the game already sent, up to 50 yalms, once a second. It asks the game nothing and sends nothing.
- **Deaths:** the game's own message that something died, whoever killed it, if you were close enough to get it. Timers use the PC's clock, so they go on when you change area or log out.
- **Placeholders:** it is one certain enemy, not every enemy with that name. In the game's list of the area it is the one right before the NM.
  The wiki describes which one it is for four NMs, and all four match this. The other seven have the right kind of enemy there, but nobody confirmed them.
- **Keys:** from your bags. Buying one is a key that appears while you are in Western Adoulin. Midnight comes from the game's clock.
- **Where it is kept:** `data/NAME_hunt.json`, one for each character: deaths, when keys are sold again, and Celestites you had.

## What it can't do

- It doesn't know an NM is up until you are within 50 yalms.
- It can't see a death while you are away, so a timer is wrong if someone else kills the NM after you.
- The respawn times are from players' reports, not from the game.
- It doesn't know about a key bought or a kill made on the other PC.

## Not part of this

- Moving, targeting or fighting by itself, buying keys or opening chests.
- Asking the game for a wide scan.
- Sharing timers with other players, or between your characters.
- Celestites from anywhere else, and picking only certain jobs.

It has failed if it is one more box in the way outside a hunt, or if it says something is certain when it is a guess.

## The NMs

`No.` is the number of the NM in the game's list of its area, in hex. The placeholder's number is one lower.
Pieces are by item id. The full ID is 0x1000000 + area * 4096 + number.

| Area | NM | No. | How | Place | Pieces | Celestite |
|---|---|---|---|---|---|---|
| Rala Waterways 258 | Stoneskin Slime | 025 | timed | D-8/D-9 | 24317, 24327 | Conceal |
| | Resilient Slug | 057 | New Moon Bats | L-6/L-7 | 24317, 24337 | Inhibit |
| Sih Gates 268 | Bruteforce Lyngbakr | 01F | timed | H-8 | 24345, 24347 | Conceal |
| | Belligerent Acuex | 06D | Fulvous Jagil | I-11 | 24347, 24314 | Grit |
| Moh Gates 269 | Counterspell Leech | 016 | timed | I-8/I-9 | 24315, 24343 | Conceal |
| | Ethereal Umbril | 049 | Disturbed Matamata | F-7/G-7 | 24343, 24324 | Casting |
| Cirdas Caverns 270 | Swiftstrike Toad | 038 | timed | D-12/E-12 | 24333, 24325 | Conceal |
| | Everlasting Marolith | 05B | Tunnel Lizard | F-9 | 24344, 24333 | Refresh |
| Dho Gates 272 | Runic Worm | 027 | timed | H-8/I-8 | 24335, 24313 | Conceal |
| | Bruiser Crab | 030 | Firth Umbril | K-7 | 24323, 24334 | Stalwart |
| Woh Gates 273 | Evanescent Bat | 0E0 | timed | map 2, H-7 | 24326, 24316 | Conceal |
| | Duskblade Dullahan | 100 | Bound Twitherym | map 2, G-8 | 24346, 24336 | Might |
| Yahse Hunting Grounds 260 | Jolly Twitherym | 028 | timed | J-6 | 24310, 24342 | Fervor |
| Ceizak Battlegrounds 261 | Feral Chapuli | 049 | timed | H-9 | 24308, 24320 | Fervor |
| Foret de Hennetiel 262 | Ironshell Craklaw | 03A | Hoary Craklaw | J-7 | 24319, 24311 | Regen |
| | Spellward Orobon | 0CE | timed | G-11/H-11 | 24311, 24330 | Fervor |
| Yorcia Weald 263 | Ravenous Snapweed | 0A7 | Snapweed | J-10 | 24321, 24329 | Store TP |
| | Voracious Rafflesia | 0DB | timed | H-9 | 24321, 24340 | Fervor |
| Morimar Basalt Fields 265 | Ironhide Matamata | 177 | Sinewy Matamata | E-7 | 24318, 24331 | Sustain |
| | Spellward Ameretat | 1BB | timed | H-5 | 24318, 24312 | Fervor |
| Marjami Ravine 266 | Swiftwing Tulfaire | 026 | Tulfaire | K-12/L-12 | 24341, 24328 | Velocity |
| | Elusive Stryx | 08A | timed | G-8 | 24322, 24328 | Fervor |
| Kamihr Drifts 267 | Keenfang Raaz | 016 | Cicatricose Raaz | I-11 | 24309, 24339 | Counter |
| | Fierce Yztarg | 08A | timed | G-8/H-8 | 24338, 24332 | Fervor |

Other ids: Orvail Box Key 1065, Orvail Chest Key 1066, Western Adoulin 256.
Celestites as items: Regen 30726, Refresh 30727, Casting 30728, Store TP 30729, Counter 30732, Inhibit 30733, Velocity 30734, Grit 30737,
Stalwart 30738, Sustain 30742, Fervor 30745, Conceal 30746, Might 30747.
The game has the same names at 29425 to 29452, but those aren't the ones in your bags.

The names, numbers and item ids are from the game's own files. The places, times and what each NM gives are from players' articles on wiki.ffo.jp.
The owner's diary confirms Conceal from Stoneskin Slime and Regen from Ironshell Craklaw.

## For the builder

- `lib/hunt.lua` has the list above and decides everything: it gets plain tables and the time, and returns lines. It never calls `windower.*`.
- `displays/hunt/hunt.lua` reads the game, draws the box and answers `//hunt`. It is built like `displays/limbus/limbus.lua`.
- Also: `lib/displays.lua`, `lib/options.lua`, `lib/help.lua`, the defaults and other names in `AutoPilot.lua` (no new top-level locals),
  the switch on `docs/index.html`, `OURS` in `tests/upstream.py`, and the README in the same commit.
- Bags look empty while you change area, so keep the last answer until they are back.
- Damaged or missing `data/NAME_hunt.json` starts empty and never stops the addon.
- Tests in `tests/test_hunt.lua`: each line of both tables above, timers across areas and a reload, someone else's kill, only the right placeholder counting,
  keys before and after midnight, a Celestite that was traded, a damaged file, and the box staying hidden elsewhere.
- One pull request.
