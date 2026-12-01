## 2026-12-01: Hammerfall step 6, the grand-but-wrecked look (F984)

**What we did**
- The owner picked a huge, climbable broken giant anvil and broken giant gears.
- New build script `tools/asset_forge/builds/dungeon_hammerfall_wreck.py` makes 4 hand-built models:
  - `hw_giant_anvil`: 10 m long, split in two. The heel half stands. The horn half slid away and tipped into the cracked floor.
  - `hw_giant_gear_leaning`: a cog leaning on the wall.
  - `hw_giant_gear_sunk`: a cog sticking out of the floor.
  - `hw_giant_gear_fallen`: a cog lying flat.
- The anvil stands in the Great Anvil Hall's middle. It has its own collision boxes (`DungeonBuild.BOXES`). You climb it like stairs: a rubble block (0.44 m), then a fallen chunk (1.35 m), then the top (2.5 m). The two Slag Throwers now stand on top of it.
- The DECOR list in `make_hammerfall.py` is filled: 37 works pieces (32 kinds) in 15 rooms, at the spots the catalogue gives.
- The big halls' top wall rows are broken off about 1 in 3 (78 pieces). Their dice are separate, so the worn walls stay where they were. Nothing was placed in the Masterwork Hall.
- New tests: `test_the_wrecked_look` and `test_climb_the_giant_anvil`.
- Not done: the hoist's hammer counterweight and fallen ceiling blocks. The junk rubble stands in for the blocks.

**Mistakes and hurdles**
- **Floating rubble and shimmer (model check).** The model check takes the model's lowest point as "the ground". The tipped anvil half and the sunk gear go below the floor, so the "ground" was 0.3 m to 1.1 m too low. Every lump on the real floor then counted as floating, and bottoms on the floor counted as shimmer.
  - Fix: a `clip_floor()` step cuts off everything below the floor (y = 0) and fills the cut. Sunk parts now really end at the floor, and all 4 models pass.
- **The anvil can't pass the decor check.** The walk lines between the hall's 4 doors cross its middle. So the anvil goes in as a prop of its own, before the check. The check then treats it as furniture, and the junk keeps clear of it.
- **About 20 clashes on the first try.** Most were with wall lamps and creatures. I listed every lamp, creature and chest per room from the plan, then moved the pieces. 4 creatures and 1 chest moved a little. The Yard's snapped chain was left out because every free spot was on a walk line.
- **My own test was wrong twice.** I assumed broken tops were always above 1.5 m. But rooms below ground have their top rows at -2, and the 12 m hall's top row is at 10. The test now checks each piece against the room it's in: it must be that room's top row.
  - The test also caught broken tops in the hoist shaft, where the walls meet the room above. Shafts are now left out.
- `only=test_the_wrecked_look` ran 0 checks. `only=` picks test files, not single tests, so use `only=test_hammerfall.`
- I forgot to claim F984 step 6 in FEEDBACK.md at the start, so it was only updated at the end.
- Another chat had its staged changes in the shared index. My commit used a separate index built from HEAD plus my own files and blocks.
