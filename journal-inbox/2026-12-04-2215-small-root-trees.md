## Dec 4, 2026: Small Root Trees in other caves and dungeon halls (F1143)

**What we did**
- The three big Root Trees in the first cave now have little cousins, about 60% as wide.
  - **In caves:** about 1 in 3 caves gets one (big caves sometimes two). Never in the first cave, never in sealed rooms.
  - **In dungeon halls:** about 6 in 10 dungeons get one or two, in halls 4 to 5.2 m tall. No trees in the three forges
    (Emberdeep, Hammerfall, Cinderhold), because of fire and molten metal.
- They chop and regrow just like the big ones, but give half the wood: 15 chops instead of 30, then they crack.
- The big trees keep their numbers, so old saves still remember which big trees you chopped. The small ones are
  added after them in the list.
- Dev menu (P): new "Go: Small Root Tree N" buttons. Each puts you in open air right beside a tree.
- New test file `tests/test_small_root_trees.gd` (4 checks on 3 worlds):
  - they grow, and they are rare;
  - they keep out of built things, places, paths, bridges, stone columns, dungeon props, chests, lights, creatures and doorways;
  - they stand on the floor, and their trunk is never in a wall;
  - a small tree gives half the wood.
- Also a chop test in `tests/test_authority.gd`.
- New robot picture mode: `artpreview smalltrees`.

**Mistakes and hurdles**
- **No tree fit in any dungeon hall at first.** Every spot was "blocked". The dungeon plans also list the ceiling's
  floor tiles and pieces from other floors at the same spot. Seen from above, they covered the whole hall.
  Fix: only count things at the hall's own height, and ignore the floor and ceiling tiles.
- **A test took 16 minutes.** The tree list was worked out again every time anyone asked for it.
  Fix: work it out once per world and keep it (a memo, like writing an answer down instead of redoing the sum).
- **The first small trees looked like plain wooden posts** (Claude's choice: too thin for their height). The model is
  stretched floor to ceiling, so a thin tree means a thin trunk and no visible roots.
  Fix: made them squatter (width about as big as the height, 3 to 4.4 m).
- **Then no dungeon hall had a tree at all** (0 on 3 test worlds): the thicker trees didn't fit beside the doors and
  the walk between them. Fix: a hall tries a thick tree first, then a little slimmer each try, down to 3 m.
  Indoors they still look more like a wooden pillar than a tree: that's for the owner to judge.
- **The robot's pictures in dungeons showed a door frame instead of the tree.** Its "can I see the tree?" check only
  looked at rock. Fix: it now checks walls and props too. It also waits longer for far caves to load.

**Still open:** the owner judges how they look (F1143 stays open until then).
