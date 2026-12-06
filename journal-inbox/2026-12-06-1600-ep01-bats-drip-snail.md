## Dec 6: Episode 1 notes: bats, the first cave's drip, snail spit (F1171-F1175)

The owner recorded a 30-minute let's play (Episode 1, with their own OBS; the auto-recorder was switched off for it)
and listed what went wrong in it. Claude logged five items (F1171-F1175), fixed three here, and wrote new-chat prompts
for the other two (the tower door that won't fit back in the middle, and the lag while holding the build hammer). It
also wrote the prompt for a new chat that edits the video into a 12+ minute YouTube episode.

**What changed**
- **F1173, bats:** they notice your light from 8 m instead of 12 m, and a roost within 120 m of where you wake up has
  2-3 bats instead of 4-6 (`Monsters` cave_bat `wake_light`, `MonsterManager.BATS_NEAR_START`, `NEAR_START`).
- **F1174, no drip in the first cave:** the first cave always got a dripping stalactite (F140), but a later step
  could hide it (on a path, a bridge, built ground, by a chest or in a Root Tree), and nothing checked again. The
  test only asked "is there a drip?", not "is it showing?". Made the test stricter (shown, drips onto floor, 8 worlds
  instead of 3): on the old code 2 worlds of 8 (seeds 42 and 555) had none. New last step
  `GlowPlacer._ensure_first_drip` hangs one where nothing hides it. It goes last so every older spot keeps its number
  (saved harvests use those numbers).
- **F1175, snail spit:** the owner asked to confirm that a countered spit does no damage but still poisons. The code
  did something else: a counter cancelled the poison too. Asked the owner (multiple choice); they chose "no hit, still
  poisoned". A parried spit now gives its full poison (a shield block still stops it completely, as before).

**Hurdles**
- The first helper report called dripstone "only decoration". The owner meant the dripping stalactites a Drip
  Bucket needs (`GlowPlacer.DRIP`); Claude found that by searching for the bucket.
- `run_tests.sh only=<test name>` ran 0 checks: `only=` takes the file (`test_glow_placer`), `fn=` the test.
- One check over 8 worlds takes about 18 minutes (world making), so it ran in the background.
- No automatic test for the snail change: the poison rule sits inside a long fight function.
