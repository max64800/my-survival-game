## Dec 8, 2026: Round and shaped rooms, first dungeon: Hald's Tomb (F1304)

**What we did.** The owner said every dungeon room is a square box. They picked four shapes (round rooms, rounded-corner
halls, half-round ends, round towers in corners), 2-4 rooms in every dungeon, and Hald first so they can play test it.
- New helper `tools/dungeons/shapes.py`, shared by all the dungeon makers.
- Hald now has a round Quiet Chapel with a Conan-style floor (6 triangles round the middle, 6 squares, 6 more
  triangles), a 12-sided Hald's Tomb, a half-round end behind the Honour Chapel's altar, and a Wardens' Hall with
  rounded corners.
- New test `tests/test_dungeon_shapes.gd`: the walls close all the way round, everything stands inside them, and the
  round floor has no gaps or overlaps.

**The puzzle, and how it was solved.** The dungeons sit on a 2 m grid, but a 12-sided ring uses walls turned 30° and
60°, and those don't land on whole metres (√3 never comes out even).
- The trick: every flat side next to a rounded corner moves in by 0.268 m (that's 2 − √3). Then every wall starts and
  ends on a whole metre.
- 0.268 m is thinner than a wall (0.3 m), so the doorways, traps and rock can stay exactly where they were. The new
  wall still touches each doorway.

**Mistakes and hurdles.**
- My first FEEDBACK claim commit also picked up another chat's half-done line in `dungeon_build.gd`. It was in the
  "ready to save" list (git calls this "staged"). Fixed by taking it back out (5ddf70c8). The line is still there,
  unsaved, for that chat.
- My first "move things off the moved walls" rule pushed torches 45 cm off the wall, and two candles landed on the very
  same spot. Fixed:
  - Things against a wall keep their distance from the new wall.
  - Loose junk only slides toward the middle, just far enough, so piles stay piles.
- The junk test only knew square rooms and said moved junk was "not by a wall". It now also counts the shaped walls.
- A test run's "5 checks" looked too few. Each test counts as one check, so I made the tests stricter on purpose for
  one run to prove they really look at the walls. They failed, then I put them back.
- I tried to empty the pictures folder with `rm`, but a safety check stopped it (the folder name was in a variable).
  I used a new folder instead.

**Still open.** The other 11 dungeons. The Cinderhold rooms chat will use `shapes.py` for Cinderhold. Some tests fail
in brick dungeons another chat is changing right now (not from this work): test_the_tomb_is_dark (Emberdeep,
Hammerfall, Cinderhold), a Cinderhold junk spacing check, and a Lampwick decor check.
