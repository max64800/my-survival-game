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

## Done (Dec 2, zone 1 quest chat)
- **F1132** Homing Stone and **F1128** quest + journal Quest/Creatures tabs + title card are in
  (`src/progress/quest.gd`, `game_authority.gd quest_start / quest_reach / quest_add_page`; pages go in `Quest.PAGES`).
  Until F1129, the quest starts by itself 4 s into a real game (`quest_auto`); F1129 should switch that to the door.

## F1129 art: done and OK'd by the owner (Dec 2, Kingdom Door chat)
Built by `tools/asset_forge/builds/kingdom_door.py` (run one with `-- <name>`), 3D page shown to the owner, 11 rounds:
- `assets/models/decor/kd_kingdom_door.glb`: the gate wall (15.6 wide, 11.5 high, 2.3 deep; front of the wall = Blender
  y 0 = Godot z 0, carvings stand out toward Godot +z), landing 1.4 m up with 7 steps down (stair 7.3 wide, front edge
  Godot z +2.6 + 7 x 0.45), fire braziers on the stair posts, crystal braziers on the landing, glowing runes on the arch.
  Fire spots (Godot, gate origin): fire bowls at (±3.95, 1.7, 6.35); crystal bowls on the landing at (±3.95, 2.6, 2.05).
  The fire must be animated (owner: "it does not look like fire"): real flickering flames + light, not a still shape.
- `kd_door_wheel.glb`: the round door, its own model (saved at the gate's origin, middle at x 0, y ZC 4.7). It is 1.1 m
  thick. **Opening (owner):** the key goes in (a key turns 90°), the wheel pushes back 0.56 m (`PUSH`), then rolls
  7.4 m (`ROLL`) to the right (+x), turning as it rolls (rotation = -distance / R, R 3.65). The slot inside the wall
  stops 15 cm short of the wall's right end: in the game, cave rock must stand right of the gate (x 7.8 to 11.5)
  so the rolled-away wheel is hidden.
- `kd_king_statue.glb` (two, at x ±10.2, 4.2 in front of the wall, **both facing straight ahead**, owner: "one is twisted")
  and `kd_pillar_broken.glb` (broken pillars; page spots (x, z, turn rad): (-10.5, 12.5, 0.6), (10, 11.2, 2.1), (-6.4, 15.6, 4.0)).
- Opening timing the owner saw on the page (smoothstep each): key slides in 0-1.2 s (from 1.2 m out to 0.25 m, at
  (0, ZC - 2.57)), turns 90° 1.2-1.8 s, wheel pushes back 2-3.5 s, rolls 3.8-8.8 s; key hidden after 3.9 s.

## Owner's picks, round 2 (Dec 2, multiple choice, all the recommended ones)
- **Pages: every dungeon boss drops one** of the king's pages; the last one gives the King's Seal.
- **Page texts: Claude drafts** short diary pages from the king (where he went, what he found, the curse creeping in);
  the owner OKs or changes them.
- **Co-op: one key for everyone.** The door opens for the whole group, for good (like the seals).
- **Great Hall: a big showpiece** (throne, pillars, statues), the stairs down to zone 2 at the far end.

## The king's pages, built (F1130, owner, Dec 3)
- **Story** (owner): see `lore.md` "Who you are". The pages are the king's journal from his march into the deep roads.
  They never say what turns dwarves to stone (still open).
- **Every boss of every dungeon** (once per dungeon per world) gives the next page in story order (p1..p10).
- **Stone (medium) and brick (big) dungeons' bosses also give a seal piece**; wood (small) ones don't; Cinderhold
  (the king's home) gives nothing. **Any 3 pieces** = the last page "The Last Page" + **the King's Seal**, which opens
  Cinderhold Foundry's sealed front door. One count for the whole group.
- **Writing** (owner): 2 short paragraphs of 3-5 sentences, Lord of the Rings in tone, simple words.
- **How you get one:** the page sits in the boss's stone body; mine it, pick the page up (it never goes in the bag),
  it opens on screen as a scroll (`ScrollReveal`), then it's in the journal (J, Quest tab) for everyone. A page lost
  with a crumbled body goes into the journal by itself. Each page marks the nearest dungeon that still has a seal
  piece on the map; the last page marks Cinderhold.
- **Scroll opening: 5 options recorded for the owner** (A unroll, B quill, C ghost glow, D slide, E ember; preview:
  `src/debug/scroll_show.gd`). `ScrollReveal.style` holds the pick (now "unroll" until the owner picks).

## Still to decide (ask the owner when the step comes)
- Death must cost something, or players will die on purpose instead of using a Homing Stone.

## F1131 owner's picks (Dec 10, multiple choice, all the recommended ones)
- **Key hand-over: automatic.** His dark ghost breaks up; a few seconds later his calm ghost forms, floats to you and
  gives the group the King's Key (quest card "Bring the king home"). Nothing to press.
- **Following: ghost-style.** He floats behind you through rock; if you get far ahead or use a Homing Stone he fades
  out and back in beside you. Never stuck.
- **Look: the Iron King himself, calm:** his own body and crown, pale blue see-through glow, no weapons, slow.
- **Split in 2 chats:** this one: key, ghost, the door opening with him walking in first, the hall room dug behind the
  door (using the door's statues/pillars) and the sealed stairs. Next chat: the hall's own showpiece models (throne,
  new statues) with picture pages for the owner.

## Owner, Dec 11: zone 1 ends at key + door (replaces the Dec 10 ghost picks above)
- "We are not doing anything past zone 1. Boss drops the key, you can open the door. Done. We need to optimize zone 1 first."
- **The calm ghost is gone** (king_ghost.gd deleted). Beating the Iron King gives the group the King's Key at once
  (`GameAuthority.king_freed`, quest card "Open the Kingdom Door"); E on the door opens it; quest step "done".
- **The Great Hall stays plain:** the door's king statues, fires, the sealed stairs. No throne, no new statues.
  (The throne/statue concept sheets in `assets/concepts/great_hall/` were made first; owner liked throne C, the
  mountain throne, and 2 hammer + 2 lantern statues, in case it ever comes back. Not planned.)
