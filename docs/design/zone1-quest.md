# Zone 1 quest: the Kingdom Door and the lost king (owner, Dec 2, 2026)

Why: the critical early-access review (Dec 2) found zone 1 has no goal, no story and no ending. A new player must see
the goal in the first minute and always know the next step. This page replaces the "3 wall markings" in
`zone1-progression.md` step 6 and `lore.md` (the last line about wall markings). Everything else there still applies.

## The story in one breath
You wake from stone in the spawn cave. In it stands a huge, majestic, locked **Kingdom Door**: the way into your
ancestors' kingdom. Touching it starts the quest (shown as the big title card, like finding a place): *"The Kingdom Door
is sealed. Only the King's Key opens it. The last king left on an expedition and never came back. Find him."*
The lost king is **the Iron King**: on his trip he was cursed into the ghost you fight in the Throne Hall of
Cinderhold Foundry. Beating him lifts the curse. His calm ghost gives you the **King's Key** and follows you home.
At the door he walks through first. Behind it: the **Great Hall** and the stairs down to zone 2.

## Owner's picks (Dec 2, multiple choice, all the recommended ones)
1. **The lost king = the Iron King** (cursed ghost; beaten → calm ghost, King's Key, walks home with you).
2. **Behind the door: a Great Hall + the way to zone 2.** A grand dwarf hall (a big base spot; the king's ghost rests
   there) with the stairs down. Zone 2 may open in a later update (the stairs can stay sealed until then).
3. **Guidance: the king's expedition pages.** A few dungeon bosses each drop one page of his journal. Reading a page
   tells a bit of his story, marks the next place on your map and updates the quest. The **last page gives the King's
   Seal**, the item that opens Cinderhold Foundry's sealed front door (`dungeon_keys.gd` SEALS, now a placeholder).
4. **Going home: the Homing Stone.** Any 3 Rough gems at the Gem Bench → 1 Homing Stone (used up). Use it: you glow and
   stand still for 5 s, a hit cancels it, then you arrive at your bed (or the world start). In co-op it takes only you.

## The journal (J)
The skills window's Notes tab (F870) already keeps every hint card. Add:
- **Quest** page: the current step, the steps done, and the pages found (each readable again).
- **Creatures** page: every creature you've met, with what it does and how to beat it.

## Build order (each step playable before the next)
1. **F1128** Quest system + journal Quest/Creatures pages + quest title card. **F1132** Homing Stone (small, can go first).
2. **F1129** The bigger spawn cave + the Kingdom Door (hand-built in Blender in the workbench style, round door,
   MODEL-RULES.md and RUIN-RULES.md; the placement rule keeps growth off it). Touching it starts the quest.
3. **F1130** Expedition pages from chosen dungeon bosses (which bosses and how many: ask the owner, about 3), map marks,
   the King's Seal opens Cinderhold Foundry.
4. **F1131** The Iron King's ending: calm ghost, King's Key, he follows you; the door opens, he walks in; the Great Hall.

## Still to decide (ask the owner when the step comes)
- Which dungeon bosses drop the pages, and the page texts (short, 5th-grade, mostly mood).
- Death must cost something, or players will die on purpose instead of using a Homing Stone.
- The Great Hall's size and what's in it.
- Co-op: everyone needs the Key? (Suggest: one key opens the door for everyone, for good, like the seals.)
