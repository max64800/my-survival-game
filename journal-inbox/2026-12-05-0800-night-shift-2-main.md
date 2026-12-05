## 2026-12-05 — Night shift 2 (main chat): ruins dug like caves, faster loading, robot sword fixed

**What we did** (the owner asked for 10 heavy jobs overnight; helpers did co-op, swings, text size, stairs and the code check, each with its own journal entry)
- **F1123:** the rock dug round the Brewhall, Outpost and Manor was a neat square pit. New `RuinTower.rough_box`: the building's own
  space is still fully dug, but the margin round it gets round corners, a wobbly edge and a sloping bank at its foot. It never digs
  wider than before. Test `test_rough_box`.
- **Robot sword "0 damage":** the game was fine; the robot's test was off. The pack knocked it down or killed it, and a menu from
  step 4 had released its pretend mouse. Now it uses god mode, holds the pack still, grabs the mouse again and faces the nearest
  creature. Result: 121 damage, 2 kills. The crossbow already hit (88). The robot also waits up to 300 s for loading (was 90).
- **F1146 / F309 loading:** puddles, mist and waterfalls, and the old mineshafts' plan, are now worked out on the loading helper,
  like the Root Trees. Mac, seed 42: puddles and mist 6.7 s → under 0.4 s, mineshafts 5.4 → 3.6 s, whole load 365 → 215 s.
  "Setting up the game" is split into named parts in the STEP lines so the next slow one shows.
- **F637 and F644** were already done (F929 on Nov 27, and the Monster Arena on Nov 23): moved to the done list.
- **F1150 (Claude noticed):** two old checks in `test_keep_clear` are out of date (the kept-clear ground count is 185 where 14 is expected; there are 102 boulders where at least 120 are expected).

**Mistakes and hurdles**
- Helpers ended their turn while their test runs were still going in the background (nothing woke them). Fixed by telling them to run tests in the foreground.
- The robot printed nothing: `quiet_run` and a pipe swallowed its report. Ran Godot straight into a log file instead.
- "Subtitles not declared" and "FreeCam not declared" parse errors came from a stale class cache after pulling. Fixed with `--import`.
- My own dead ends: (1) a bigger ruin look-ahead (`ruin_preload.gd`) measured 244 vs 249 s, no gain, reverted. (2) Adding the
  mineshafts' ~1000 collision boxes before the body joins the world measured no change (3.6 s both ways), reverted. The rest is
  most likely the models loading from the drive the first time.
- `run_tests.sh` showed "2 failed" without the failing lines once; `verbose=1` showed them.
- Old failing checks seen, not caused tonight: the outpost chest spot, a shield-hand check in `test_dwarf_fist`, a ghost mace check, and F1150.

**Left**
- Loading: "making the cave" ~17 s, the mineshaft models 3.6 s, and the ruins building behind the loading screen.
- The FPS pass: the robot's lowest-6-FPS reading came from a Mac busy with other test games. F751 says to measure only in the finished game on the PC, so this was skipped.
