## Nov 30, 2026 (PC): Dungeon 12, Cinderhold Foundry, planned (F988)

**What we did:** planned the grand finale of zone 1, the same way as dungeons 10 and 11: eight multiple-choice
questions to the owner, then a decisions file (`docs/design/zone1-dungeons/2026-11-30-cinderhold-decisions.md`).
No building yet.

**The owner's choices:**
- The boss is **the Iron King**. Cinderhold becomes his throne hall, so the zone's main boss (F741's lair) now waits
  at the top of the last dungeon, and his Heartstone drop opens the way to zone 2.
- Look: **still burning and royal**, the only foundry that still works (glowing moulds, lit fires, his banners).
- Monsters: **King's Guards + skeletons** (about 18 guards, many more than dungeons 10 and 11).
- Shape: **climb a giant chasm up**, 3 levels, crossing it twice on brick bridges.
- The **front door is sealed** with an empty socket. What fits in it is picked later, as the owner asked.
- **Two King's Captains** hold the two keys of the throne door, on two branches, so co-op friends can split up.
- Star traps: the old plan's three (swinging crucible, molten moulds, dropping chain bridge).
- Way out: the **Ash Slide** down to a ledge over the front door.

**Map:** 68 spaces drawn on the 2 m grid and checked with a small script (nothing overlapping, at least 3 m of rock
between rooms stacked over each other). It goes 32 m up from its door, much taller than any other dungeon, so the
world-placing step must check the rock (and ask the owner before growing the zone).

**Hurdles:**
- Claude's first idea for the stairs crashed into Smelter Row (a stair step inside the room below). Fixed by
  writing the whole map in a small checking script and moving rooms until it printed 0 clashes.
- The owner picked "two captains so friends can split up", but the old draft was one straight climb, where both
  captains would come one after the other. Fixed by making the Far Landing a hub with two branches (Casting Floor
  west, lift east).
- The Iron King's old plan (`zone1-progression.md`) had his lair at the copper stage, sealed with copper-only stone.
  Now he is at the very end (after the bronze dungeons). Claude added a note there instead of rewriting it, since
  the key item (maybe the seal stone, markings or offering) is still the owner's choice.
- A shell call was refused once because a hook changed it; the same files were read with the Read tool instead.

**Next:** build step 1 (rooms, chasm, stairs, lift, slide, guards, reused traps, the sealed door, the two-lock
throne door) with a new `tools/dungeons/make_cinderhold.py`.
