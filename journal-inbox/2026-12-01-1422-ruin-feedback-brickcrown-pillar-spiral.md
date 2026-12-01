## Dec 1, 2026: Ruin feedback: Brickcrown Keep rock + Pillar Spiral walkways (F993, F994)

**What we did**
- **Brickcrown Keep (F993):** the right round tower stands on a rock lump. Before, the ruin's "air" (the space it
  digs clear) also dug out the rock under the tower, so one world had no rock there, and every rebuild dug it away
  again. `BlueprintLibrary.brick_keeps_rock` now keeps the rock up to just above the lump's top, out to 5.8 m round
  that tower, and `_brickcrown()` hands it to `_air_only_round_pieces`.
  The ruin's first making had its own bite too: its 1.1 m dig balls (courtyard and air) start only 0.9 m over
  the ground, so over the lump they scooped 0.2 m into it and, at one corner, right under a footing stone. Now
  `RuinBrickcrown._bites_tower_rock` keeps every first-making ball over the lump's top far enough up.
- **Pillar Spiral (F994), the owner's 3 walking problems:**
  - Lamp House (orange brick, side 0): it got a doorway on the bridge side and its stair moved, so you can walk from
    the bridge into the house and on.
  - Store House (north) and Bell Tower (south): two stairs stood side by side in the same narrow room with no gap
    between them. Now the stairs of each house climb in one line (same column), so the floor beside them stays
    free to walk. The Bunk House got the same rule; its storey 2 keeps a small nook at the far end (a search showed
    3 stacked stairs can't all fit there without one).
  - The woven-together houses and the gazebo (the Eyrie) at the top are kept, as the owner asked.
  - The ruin file was made again (`make_pillar_spiral_ruin.py`): walk path into the Lamp House, the pigeonholes and
    the quiver rack moved off the new stair paths.
- **New tests** (`tests/test_pillar_spiral_design.gd`): "pour water" from the bridge (ReachMap flood with the dwarf's
  size) through the real pieces. Every stair's foot and top and both sides of every door must get wet. Then each
  house is flooded on its own from its own door, so a room cut in two by stairs is caught.
- `ReachMap.step` can now also step down a stair under a low ceiling (a third move, -0.25).

**Mistakes and hurdles**
- **The first flood test passed for nothing:** it started on the cave floor, not on the bridge, so it never
  checked the houses. Fixed by starting on the bridge deck (y 5.6).
- **The flood couldn't go down some stairs** where the ceiling hangs low over the stair's foot: one-way stairs in
  the test, not in the game. Fixed with the extra "step down" move in ReachMap.
- **The flood test passed even on the old, broken layout:** it reached both halves of a split room through two
  different doors. The per-house flood fixed that; it fails on the old layout in the Store House and the Bell
  Tower, which proves it catches the owner's problem.
- False alarm on stairs that continue straight on (a stair's top is the next stair's foot): the test skips that top.
- Bell Tower storey 0 is a separate room on purpose (hall stairs + terrace door), so its own check starts higher.
- Two props stood on the new stair paths (ruin rules caught it); moved.
- Three hole railings poked past their floors after the stairs moved (ruin rule "railing ends poking out"). The side
  railing at the stair's top end is now left out (the stair itself closes that side).
- **Brickcrown rebuild test stalled ("someone is in the way")**, and it stalled the same with my change taken back,
  so it was there before. The test dwarf stood beside the chest, on a spot the rebuild digs. Ruins rebuild without
  the dwarf, so the test now lifts the dwarf far above the site.
- **The rock check kept failing after the stall was fixed** (2 of 12 spots dug). Three causes, found one by one with
  printouts: (1) the check spots sat only 0.35 m deep, but the lump is grown from 1.6 m rock balls, so its top is
  that bumpy anyway; (2) where the curtain walls meet the tower, their low walls stand in the lump's edge and the
  rebuild clears rock for them (fine: that's the wall's own space); (3) the real one: the first making's dig balls
  bit under one footing stone (it was air **before** the rebuild). The check now looks under the middle of every
  footing stone of the right tower, 20 and 60 cm down.
- A "texture is null" error failed the test once and passed the next run: a hiccup, not this change.
- The Brickcrown ruin's game files (`src/world/ruin_brickcrown.gd`, its ruin file and tests) are another chat's
  unsaved work from Nov 25. My fixes in them stay on disk with that work; only my lines of the shared
  `blueprint_library.gd` were committed.
- **Claude's slip:** the commit that claimed F993/F994 in FEEDBACK.md also took other chats' unsaved FEEDBACK.md edits
  with it. Lesson: before committing a shared file, check `git diff` for lines that aren't yours.
