## 2026-11-30: The King's Guards wake up in dungeons 10 and 11 (F985)

**What we did**
- The King's Guard is now a real enemy, not just a dressed-up model. There are 4 kinds (`kings_guard_1..4` in `Monsters.LIST`).
  - Each one uses the skeletons' brain ("brain" = the code that decides what an enemy does).
  - He fights with his own moves, the ones the owner approved on the page. Each swing is 1.35× slower than the player's, so you can see it coming.
  - The blow lands exactly when the host's hit lands, so everyone in co-op sees the same fight.
- A new "rig" (`src/combat/kings_guard_rig.gd`; a rig = the part that moves the body) handles how he acts:
  - He stands frozen like old armour on display.
  - When you come close he creaks, shakes off dust, shudders and staggers loose.
  - When he is dazed he staggers on his feet.
  - When he is beaten he falls in a heap and sinks into the floor.
- **New item: Copper Scrap** (the owner picked it).
  - It has its own model, built in Blender by script: a dented shoulder plate with rivets and a green tarnish. Its icon is made from that model.
  - It falls loose when a guard is beaten. No stone body is left to mine.
  - In the smelter, 2 scrap make 1 copper bar.
- Placed 6 guards in Emberdeep Forge and 4 in the Hammerfall Works. All stand in big rooms, at least 4.7 m from stairs and doorways.
- Tests in `tests/test_kings_guard.gd`:
  - the 4 kinds and their copper drop
  - he has his own rig
  - he stays a statue, then wakes when you come near
  - he swings his moves
  - he leaves loose scrap and no statue
  - he stands in both dungeons, clear of stairs and doors

**Mistakes and hurdles**
- My first rig looked for a node named "Guard", but the guard's real node has a different name. Fixed: it now looks for the KingsGuard child, whatever it is called.
- I first gave only guard 2 the "skip the slow start of combo hit 2" trick. The approved page uses it for guard 1's combo too. Fixed so every combo guard gets it.
- The dungeon makers stopped with "missing models". They check each creature's model file, and the guards are dressed by the game itself. Fixed: the plans use the foreman's model as a stand-in, and the game puts the real armour on.
- The first Copper Scrap picture: the green tarnish looked like floating paper, and the icon was too dark. Fixed with flatter, darker tarnish and a brighter icon.
- A test crashed with "resumed after the guard was gone". The guard's arming code waited one frame, and the test removed the guard during that wait. Fixed: it now listens for the next frame (a "signal") instead of waiting. If the guard is gone by then, the signal simply drops.
- One test read "swinging" too early, before the swing had begun. A "material is null" error from one test's clean-up also showed up in the next test. Fixed: the test waits a moment before checking, and the clean-up now clears materials the same way the ghost tests do.
- **Sharing files with another chat:** the Emberdeep traps chat had already put its unfinished trap edits into `make_emberdeep.py` and `emberdeep_forge.json`, the same two files I needed. I committed only my guard lines on top of the shared version. For the json, I put my 6 guards into the clean file instead of regenerating it, so their traps were not pushed half-done. Then I told them to go ahead.
- Two other tests fail, but they are not from this work:
  - The "only 8 creatures" check in `test_item_sources` is out of date.
  - A missing icon for `waterskin_moss_tea` belongs to another chat.
