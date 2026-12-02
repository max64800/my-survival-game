## 2026-12-02 — Emberdeep Forge looks, batch 1 (F1060, F1065, F1058, F1056)

**What we did**
- **F1060, lava under the crucible bridge:** a new moving lava look (`src/art/lava.gdshader` + `src/art/lava.gd`). Orange
  molten metal that churns and flows slowly, dark crust plates drifting on it with glowing cracks, a gentle heave, and sparks
  floating up. It works in world space, so the 2 x 2 m pit tiles join into one sea with no seams. `molten_pool.glb` is now
  just a flat grid that the game paints.
- **F1065, the Forge Foreman's Molten Pour:** the old "carpet" (a flat brown sheet) is gone. Now a thick glowing stream
  falls beside the furnace chain, sparks splash where it lands, and a lumpy bright front rolls out over the floor. When the
  pour ends it cools down to dark slag.
- **F1058, the rolling anvil:** a new model. A real smith's anvil (splayed feet, narrow waist, heel with a hardy tool,
  step, curved horn, a red-hot bar left on the face) strapped onto a low forged iron sled. Its side skirts hide the four
  small wheels, so it no longer looks like "an anvil on a cart". The parts and wheel spots are the same, so the trap moves
  exactly as before.
- **F1056, slag rocks in the Bellows Walk trough:** big glassy black and basalt lumps that glow orange through their
  cracks, on a bed of crushed slag with a few hot bits.
- The test robot (`dungeon_test_start.gd`) can now take pictures from any spot (`view=name@x,y,z@x,y,z`) and start the pour.

**Mistakes and hurdles**
- The first lava was pale cream with white cracks: the same "white strips" the owner complained about. Fixed with
  deeper colours, less glow, and blobby crust islands instead of tiles.
- The lava pattern went blocky far from the world's middle: the usual `sin` random-number trick loses precision with big
  numbers. Swapped it for a `fract` one and wrapped the coordinates (a seam line showed at 512 m, so 2048 m).
- A tween couldn't find the shader's `heat` until it was set once by hand. One-line lambdas with `;` didn't work: written out.
- Screenshots: the dwarf's camera was stuck behind walls, and no creatures spawned (they only wake near the dwarf), so the
  robot got its own free camera and moves the hidden dwarf to the view spot.
- Claude built a model with a relative output path, and Blender saved its preview pictures to `C:\assets`. Rebuilt with the
  full path, and removed only Claude's own stray pictures.
- First slag "cracks" were straight glowing bars lying on top of the rocks (they looked like sticks). Better trick: a glowing
  core a little smaller than each rock, turned 31°, so the glow only shows between the rock's faces.
- The model check found shimmer (the anvil's strap ends against the bolt heads, the slag cores flat against their rocks):
  fixed by making the bolt heads bigger and turning the cores.
- Claude left a stray `cat >` line in a command, which sat waiting for input until it timed out. Stopped and re-run.
- Other chats had changed the same files (the Rage Slam and the looping lifts). Only Claude's own hunks were committed.

**Still open:** "Parameter material is null" errors (x52) appear in dungeon test runs; not yet traced. Batch 2 waits for the
owner's OK: F1054 brazier embers, F1073 door bands on both sides, F1063 copper scrap icon.
