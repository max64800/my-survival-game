## Nov 29, 2026: landmark beacons (F970 part 1)

**What we did**
- The owner picked how the landmark glows look (all four recommended choices): an old dwarf **beacon fire** at each
  place, **one colour per kind** (ruins amber, dungeons red, shrines blue, Great Hall gold), the fire **turns small
  once found**, and **no glow through rock** (real light only).
- No new model needed: the game already had the Lantern Spire's stone **Fire Bowl**. Each beacon is that bowl with a
  coloured flame (Fire got a `tint`) and a big coloured light that washes the cave walls (seen up to 110 m).
- Where they stand: beside the old dirt path where it comes up to each place (`src/world/landmarks.gd`, planned in
  `CaveMaker._plan_landmarks` right after the path). Their ground is kept clear, so nothing grows in them.
- Found: the host checks once a second who stands within 9 m of a beacon, adds it to `world_state.found` and sends it
  to everyone (co-op ready, saved with the world).
- About 41 beacons per world (seed 42): 6 dungeon doors, 10 ruins, 24 shrines, the Great Hall.
- Test `tests/test_landmarks.gd` (4 checks) and robot `beaconcheck` (pictures of each kind).

**Mistakes and hurdles**
- A missing type (`for s in [1.0, -1.0]`) stopped the whole game's code from loading for a minute. Fixed with
  `for s: float in`. Lesson: run the test right after making a new file, before anything else uses it.
- The first "nothing grows in a beacon" test failed because it counted plants the game had already hidden (they stay
  in the list so their numbers don't shift). The test now skips hidden ones.
- Only 18 of 30 shrines got a bowl: most shrines sit in narrow tunnels with no room beside the path. Fix: their blue
  fire burns in the shrine's own wall nook instead. Six "shrines" were sealed ones in zone 2 (found by digging); the
  test now counts only open ones.
- The test runs from the other chats were already using most of the memory, so the "remaining test files in chunks"
  job was put off to keep the PC from running out of memory (Nov 28 crash).
- The first robot run was cut off when the chat ended, but its pictures were already saved.
