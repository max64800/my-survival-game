## Nov 29 — F748 part 1 checked in the finished game

**What we did:** made the finished game (export) and ran the "new looks" tour twice on seed 42: once with the
look warm-up, once without it (`nowarm`).

- Without the warm-up: 64 new looks were made after you spawned (start 21, great hall 25, ruin 5, dungeon 9).
- With it: 17 (start 11, great hall 5, rest 0). The warm-up added about 5 seconds to the loading screen.
- Neither run had a SHADER HICCUP after spawning; the one in each run was still behind the loading screen.

**Hurdles:**
- The PC was very busy with other chats' runs, so both tours only reached the geode/dungeon after ~15 minutes.
  Times (ms) are unreliable; the look counts are not.
- My first commit try failed: Python on Windows can't write to `/tmp`. Used the scratchpad folder instead.
- After committing through a private list, git's shared list still had the old `main.gd` and `FEEDBACK.md`
  (it looked like my change was about to be undone). Fixed by pointing the shared list at the new versions.

**Left:** part 2, build ruins + tower during loading (new chat).
