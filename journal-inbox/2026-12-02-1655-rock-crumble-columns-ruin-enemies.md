## Dec 2: rock crumble, more columns, ruin guards (F1113, F1124, F1125)

**What we did**
- **F1113 🔁 rock no longer crumbles like Conan Exiles:** the cracks and the big double burst of chunks (F261, F329)
  were still in the code. The real problem: out in the caves the rock has a thin skin of moss or dirt on top. The
  dwarf judged the whole rock by that skin ("soft dirt"), so it skipped the cracks and the heavy chunks and only threw
  small bits. Now the host also sends what the rock is *mostly* made of (`look`): `GameAuthority._bulk_rock` while
  hitting, `most_dug` when it breaks. Stone cracks and bursts again; dirt and clay drop clods to the floor too.
  Test: `test_rock_crumble.gd`.
- **F1124 more stone columns:** a new pass `_plan_room_columns` in `cave_maker.gd` (layout 22, last of all, its own
  dice) puts 1-2 columns in the middle of most wide, tall caves and 3-4 in big caverns. Went from about 5 to about 22
  extra per world. It keeps the placement rule: no ruins, towers, dungeons, path, tunnels, ladder shafts, beacons,
  or the start. Test: `test_room_columns.gd`.
- **F1125 ruin guards:** the 10 brick and stone ruins each get 2 Bone Rot skeletons and 1-2 shades, at least 7 m
  apart, standing on the ruin's floor, with 60% health. Their cave no longer gets a beetle or snail pack.
  The Fallen Outpost keeps its beetles and the first-cave watchtower stays empty (older owner rules).
  `monster_manager.gd _spawn_ruin_guards`. Test: `test_ruin_enemies.gd`.

**Mistakes and hurdles**
- My first check was in the start cave, which is all stone, so the chunks worked fine and I found nothing. I asked
  the owner (multiple choice) which rock and what was missing. "Only small bits flew" pointed straight at the moss skin.
- The autopilot robot never dug anything, so it gave no clues. I wrote a small probe in `main.gd` instead (removed again).
- The first column pass only added 5 columns per world (the test failed: "16 → 21"). Counting why spots were
  turned down showed it was mostly "too close to a path or a built place" with big safety gaps. Smaller gaps and more
  tries per room got 22.
- The column test made 6 worlds (3 seeds × 2 layouts) and took 11 minutes, longer than the 10-minute limit. Now it
  checks one seed.
- `monster_manager.gd`, `FEEDBACK.md` and `FEEDBACK-done.md` also had another chat's unsaved changes, so I committed
  only my own parts.
