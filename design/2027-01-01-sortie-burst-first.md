# Sortie: burst first, then kill

Status: approved by the owner and built. Not tried in Sortie yet.

## Why

In Sector C of Sortie, one chest needs a magic burst on 3 Cachaemic enemies before they die, and another needs 3 more
([BG Wiki](https://www.bg-wiki.com/ffxi/Category:Sortie)). The owner hits, somebody else bursts. Auto must not kill an enemy before that burst,
and everybody should see when it is safe.

## Goals

- A clear message for your target: BURST FIRST, HOLDING or OK TO KILL, with how many of the 6 are done.
- Auto never uses a weaponskill that would probably kill an enemy that still needs its burst.
- You still help to make the skillchain the burst needs.

## Not in it

- Sectors B (a weaponskill first) and D (a 4-step skillchain first). Keep the rule for "what this enemy still needs" in one place, so they can come later.
- Stopping other players, trusts, pets or AutoRA.
- Messages in party chat, and talking to your other game windows.

It has failed if Auto stands there holding back on an enemy that needs no burst, or says OK TO KILL when nobody burst.

## Ways considered

1. **By damage (the owner picked this).** Hold a weaponskill only when it could kill, and pause after a skillchain. Most work, and damage is an estimate.
2. **By HP only.** Hold below 30%. Simple, but then you can't help with a skillchain any more, and a strong weaponskill can kill from above it.
3. **Only after each skillchain.** Smallest, but nothing protects an enemy with low HP.

## What it does

An enemy **needs a burst** when its name starts with `Cachaemic `, nobody has burst on it, fewer than 6 are done, and the feature is on.

While your target needs one:

- **After a skillchain on it**, your weaponskills wait until a burst lands or the time for it is over (`burst_until`). Then you go on as usual.
- **A weaponskill that could kill waits.** It could kill when twice its usual damage is at least the HP the enemy has left. Twice leaves room for the skillchain.
  Without numbers for the weaponskill or the enemy, it waits below 30% HP.
- **Below 30% HP** damaging debuffs like Dia, Quick Draw and the abilities that do damage wait too. Your own magic bursts still go.
- **Below 15% HP** it turns you away, so your swings stop. Weaponskills wait then too, as they need you to face it. Cures, buffs and medicine go on.
- The choice of a strongest weaponskill for a nearly dead enemy is off for it.
- Weaponskills that hit several enemies are not picked while one near you needs a burst.

When a burst lands on it, all of that ends at once, and you turn back.

**What counts as a burst:** a spell by anyone, when the game's message for that one enemy says Magic Burst. Each enemy an area spell hits is looked at by itself.
A resisted spell doesn't count. Blood pacts don't either, as the wiki says.

**What you do by hand always goes.** If you were turned away, it turns you back for it. `//ap sortie kill` stops protecting your target, for when no burst is coming.

**The count** goes up once for each enemy when its burst lands. It starts again when you zone, or with `//ap sortie reset`.
When an enemy dies it is forgotten, so the same one coming back needs a new burst.

## What you see

One box you can drag, in the style of the others, also with Auto off. Only there while your target is a Cachaemic enemy.

    BURST FIRST   2 of 6
    HOLDING       2 of 6   Upheaval could kill it
    HOLDING       2 of 6   turned away
    OK TO KILL    3 of 6

With Auto off it says BURST FIRST until the burst, as nothing is held.
The main box gives the same reason for waiting as its line for what Auto is doing.

## Commands

- `//ap sortie [on|off]`. Starts **off**: with nobody to burst, Auto would hold back for nothing.
- `//ap sortie kill`, `//ap sortie reset`
- The switch is also on the Config page, under World. The 30 and 15 can be changed there.

## How it fits in

- A new module `lib/sortie.lua` remembers bursts, the count and what was let go, and answers what an enemy needs and what has to wait. It never calls `windower.*`.
- `lib/landed.lua` tells it about each action. `lib/brain.lua` asks it, and `lib/overkill.lua` has the damage and the HP left.
- Turning away uses what reactions use, but must not stop cures and buffs the way a reaction does.

## Tests

In the pretend game: a burst on your target and on another one, a resisted one, a blood pact, an area spell that bursts on one of two;
a weaponskill that could kill and one that couldn't, without numbers at 31% and 29%; the pause and its end; turning away at 14% while a cure still goes, and back after the burst;
by hand, `kill`, `reset`, zoning, the 6th one, another enemy's name, and the feature off.

## Not known

- Whether a burst that kills the enemy counts. It doesn't matter for holding back.
- Whether an enemy that comes back counts again. The count says what AutoPilot saw, and not what the game counted.
- None of it is tried in Sortie until the owner does a run.

## My calls, not the owner's

Starting off, the double damage, 30 and 15, only spells counting, the `//ap sortie` name, the box of its own, and `kill` and `reset`.
This file is in `design/` and not in `docs/`, as `docs/` is the website.
