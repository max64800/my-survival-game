# Nov 29: old mineshaft tunnels (F983)

## What we did
- About 1 in 4 cave tunnels (31% on seed 42, 21% on seed 7) is now an old dwarf mineshaft:
  - a flat floor, straight walls and a flat-ish roof (a new tunnel kind called `MINE`);
  - a timber frame every ~4 m (some cracked, some fallen);
  - mining junk from models we already had;
  - now and then a crate or cart you can search.
- Each world has 2 ladder shafts (a new kind called `SHAFT`). Each one is a square hole that links a high mineshaft to a lower tunnel, with a root-wood ladder on one wall. They're shortcuts; the normal way round still exists.
- 4 new models, all made by Blender script in the workbench style: a mine frame, a cracked frame, a fallen frame and a shaft collar.
- Nothing the world grows (crystals, roots, plants, rocks, water, vines) gets placed inside a mineshaft. A test checks this.
- A new robot, `shaftcheck`, takes pictures inside mineshafts and then climbs every ladder shaft.
- New code: `src/world/mineshaft_field.gd`, `src/debug/shaftcheck.gd` and `tests/test_mineshafts.gd`. Changed: `cave_maker.gd`.
- Choices are written in `docs/design/2026-11-29-mineshaft-tunnels-decisions.md`.

## Mistakes and hurdles (and fixes)
- **Almost every frame was thrown out at first.** Where tunnel pieces overlapped, the soft blend made the walls bulge, so frames had no wall to stand on. Fixed in two steps:
  1. Mine pieces now join each other with a tight 0.8 m blend.
  2. Each frame measures the real floor and roof, then stretches (0.85-1.4 times) to touch the roof.
- **Only 1 ladder shaft per world.** The good spots were 12-16 m to the side, but I only searched up to 12 m. I widened the search.
- **Junk landed in side openings** instead of in the tunnel. Fixed: junk must stand inside the mineshaft.
- **The robot walked past the ladder.** The bottom tunnel stub poked out past the ladder wall. The stub now ends at the wall, so you walk straight into the ladder.
- **The dwarf slid off the ladder sideways.** Fixed: standing anywhere in the shaft counts as being on the ladder.
- **The robot reported failures that weren't real.** There were three causes:
  - Its "made it to the top" check was too strict.
  - It kept walking after it got out, then fell off a ledge.
  - The game's own start-up moved the dwarf back after the robot's teleport. Fixed by waiting 8 s first.
- **Two scripted text edits failed** because of tab depth. I now check the exact spaces first (`cat -A`).
- **Three test_authority checks failed.** None of them came from mineshafts:
  - The stone dig test picked rock 6 m deep. Digging that deep frees too few bits of rock to drop a stone. The test now picks rock just under the surface.
  - The vine test picked a vine 25 m from the start, where the world isn't loaded yet, so it read as air and couldn't regrow. It now picks the vine nearest the start.
  - The sword test (`test_needs_pickaxe_selected`) is an older failure, already in the journal. It's not mine.
- Other chats were running big test suites. So that the PC wouldn't run out of memory again (Nov 28), I ran the tests one file at a time.
