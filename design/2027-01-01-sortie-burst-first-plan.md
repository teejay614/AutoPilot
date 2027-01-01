# Sortie burst first: building plan

**Goal:** Auto doesn't kill a Cachaemic enemy before somebody has magic burst on it, and a box says how it stands.
**Spec:** `design/2027-01-01-sortie-burst-first.md`. Built by one person in one go, each step with its test first.

## Rules for all of it

Plain Lua 5.1, no new top-level locals in `AutoPilot.lua`, no `windower.*` in `lib/sortie.lua`, times passed in. Never touch `_addon.version`, `NEWS` or tags.

## 1. The rules: `lib/sortie.lua`, `tests/test_sortie.lua`

- `sortie.setup({on = function, settings = table, messages = res.action_messages})`
- `sortie.seen(a, who)`: every action. `sortie.died(id)`, `sortie.clear()`
- `sortie.needs(m)`: whether this enemy still needs a burst
- `sortie.look(s, path)`: nil, or `{done, count, free, pause, kills, low, turn, why}` for your target
- `sortie.line(s)`: the text of the box, or nil
- `sortie.command(args, target, say, save)`: `on`, `off`, `kill`, `reset`

Tests: a burst, one on another enemy, resisted, by an avatar, an area spell on two, the 6th, died, zoned.

## 2. Auto holds back: `lib/brain.lua`, `lib/landed.lua`, `AutoPilot.lua`

`brain.decide` puts the reason in `ctx.held.weaponskills`, so reactions and chains respect it too. Below the low line damaging abilities, Quick Draw and damaging debuffs wait.
Below the turn line `ctx.away` is the enemy, without stopping the rest. `finish.plan` is skipped for the target, `area.plan` while one is within 20 yalms.

Tests: could kill and could not, 31% and 29% without numbers, the pause and its end, turned at 14% and back, a cure while turned, by hand, `kill`, feature off.

## 3. Box, command, switch and choices

`settings.sortie` (off), `sortie_low` 30, `sortie_turn` 15, `sortie_box`. A feature `sortie` under World. Help, Commands page, README, `changes/burst-first.md`.

## Most likely to bite

- An area weaponskill kills a second enemy that needs its burst.
- A weaponskill goes off while turned away: it can't, so it waits.
- The mob's number is used again after it died: forget it.
- No burst ever comes: `kill`, and what you press by hand.
- Turned off halfway: it must turn you back.
