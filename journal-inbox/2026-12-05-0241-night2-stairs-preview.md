## 2026-12-05 — Night shift 2: stairs bundle (F838–F840, F816) and the yellow building preview (F768)

**What we did**
- **F838, F839, F840 (stairs):** these were already built on Nov 24. Checked them again: their tests still pass. No new code.
- **F816 (camera on stairs):** a new test walks the real dwarf up and down two built stair flights and counts camera jumps.
  Going up was already calm. Going down, the camera jumped in 3 times. Why: the flight above rises behind the dwarf's back,
  and the camera "feeler" thought it was a floor under his chest, so it pulled the camera in. Fix: a stair only stops the camera
  if the feeler touches it below the dwarf's chest (`CameraRoom.see_through`, new `at_y`). A flight the camera ends up inside
  now fades see-through, like walls (`CameraFade._pieces_in`). Result: 0 jumps both ways. Test: `tests/test_stairs_camera.gd`.
- **F768 (preview colour):** the see-through building preview is now green (steady), yellow (it holds but is under half steady,
  the same line where the hammer's warning glow starts) or red (can't be placed; placing is still refused). The support rule
  itself is unchanged. The host still checks again, so co-op stays safe. Test: `test_preview_goes_yellow_when_shaky`.

**Choices made without asking (owner asleep)**
- Yellow starts below 0.5 steadiness, to match the existing yellow warning glow.

**Mistakes and hurdles**
- The game didn't load at first ("Dwarf.new nonexistent"). The cause was `monster.gd`, broken by the King's Captains commit.
  I fixed it, but another chat fixed the same thing at the same time. The merge then had the functions twice, which broke it
  again for a moment. Fixed by deleting my copies (81a6890c). Lesson: pull right before fixing a shared break.
- This worktree had no picture files (they're not stored in git), so models failed to load. I copied them from the main folder.
  That also copied a stray `.import` file, which I left out of the commits.
- Git commands mixed with `cd`/`&&` are refused in a worktree helper. Run them one at a time.
- The Pillar Spiral stacked-stairs test still fails. That is F1134, which is waiting for the owner's choice, so I didn't touch it.
