## 2026-12-08 — F1269: mossy walls and barred windows in the brick dungeons

**What the owner asked:** "Brick dungeons need more variety: the walls all look the same. Add things like windows and
moss on some." The owner picked: a barred window and a moss-grown wall, about 1 wall in 4, in all 4 brick dungeons.

**What we did**
- New moss textures (`tools/asset_forge/derive_tex_brick_moss.py`): moss clumps, plus brick and lime-mortar pictures with
  moss growing over them (light and heavy), made from the kit's own brick textures (our own art, no new credits needed).
- New Blender build script `tools/asset_forge/builds/brick_wall_aged.py`, in the same chunky hand-painted style as the
  Hearthbrick walls:
  - **Barred window wall** (2 looks): the Hearthbrick wall with its arched window, the glass taken out, a dark
    bricked-up back, and a chunky iron grille. The 2nd look is rusty, with one bar missing.
  - **Mossy wall** (3 looks): moss climbs up from the floor to a wavy line. Bricks under it turn green, a few bricks are
    missing and moss cushions fill the holes, and moss strips grow in the joints. One look has a drip stain where water runs down.
- Two new "legacy" pieces in `src/build/pieces.gd` (`wall_barred`, `wall_mossy`): only the world places them, players can't build them.
- `tools/dungeons/brick_variety.py`: swaps about 1 plain brick wall in 4 for one of the new walls (about 2 in 3 mossy).
  Each pick comes from a hash of the wall's spot, not the dungeon's dice, so nothing else moves. Walls with a torch or
  trap within 1.2 m stay plain. All 4 makers (`make_hammerfall/cinderhold/emberdeep/orrin.py`) call it before writing.
  The 4 dungeon files were changed by loading and saving them the same way (checked first: a plain load + save gives the
  exact same bytes), not by running the makers again.
  Totals: Hammer Works 199 mossy + 111 barred, Cinderhold 213 + 119, Ember Deep 193 + 90, Orrin 52 + 34.
- New test `tests/test_brick_variety.gd`. The 4 dungeon tests now count the new walls as walls.

**Mistakes and hurdles**
- Round 1 moss looked like "green speckles": too thin and pale. Made it calmer olive but bolder: heavy moss textures,
  more missing bricks, and bigger cushions.
- **Shimmer on the moss walls** (two surfaces in the same place) took 4 tries:
  1. moss cushions overlapping each other at the same depth;
  2. joint strips running across the holes;
  3. a cushion's face landing exactly on a brick's face;
  4. picking a "free depth" with a safety margin, which just hit the main cushion instead.
  The fix that worked: each cushion stays inside its own hole (one chunky pillow right through the wall) and never
  spreads over the bricks next to it. With nothing to overlap, there's no shimmer. All 5 walls now pass every model check.
- Saving one model failed once with "permission denied" (Godot or OneDrive had the file open). Trying again worked.
- `pieces.gd`, `dungeon_build.gd` and `FEEDBACK.md` also held another chat's unfinished work (F1229 broken-wall versions),
  so only our own lines were committed, from a separate index (never git stash).
- `only=test_hammerfall` also runs the boss tests; `test_jump_the_rolling_gear` fails there. It was already a known
  problem (written in FEEDBACK.md) and has nothing to do with the walls.
