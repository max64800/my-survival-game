## Dec 7 (PC): smooth stairs (F1155), bridge cuts (F1158) and shrine smoke (F1153) hunted

**What we did**
- **F1155 stairs fixed.** Logs showed the dwarf's speed drop from 3 to 0 at the front of every step, then climb back over 5 frames.
  That stop-and-go was the "skipped beats". On tall steps the smooth body glide (a fixed 1.5 m/s) fell behind and then snapped,
  which made the "little hops". Fix in `dwarf.gd`: after a step-up he keeps his walking speed, and the glide speeds up when it is far behind.
  New test `test_walks_up_stairs_smoothly` (two kinds of stairs: speed never drops below 80%, height never jumps).
- **F1158 bridges: not reproduced.** In seeds 42 and 7 (layout 28) every kept bridge is whole. I checked the full bridge volume against
  the cave shape, the ruin dig-out points, dungeons, the start room, the world edge, the far-away rough shape and the terrain shader. None of them cuts a bridge.
  Best guesses: an older world (from before the F1140 fix, when ruins still sliced bridges), or the 128 m view edge seen while flying.
- **F1153 shrine smoke: not reproduced.** No mist reaches any shrine, and the robot found no fire, particles or see-through mesh within 3 m of any altar.
  New robot mode: `beaconcheck shrines` photographs the first 3 shrines and lists effects near the altar.
  Older worlds put the shrine's blue fire low on the wall next to the rune stone, which could look like smoke.

**Mistakes and hurdles**
- My first debug test extended `test_dwarf.gd`, so all of its tests ran too. Fixed by using `fn=`.
- `git pull --rebase` refused because of an uncommitted code-map refresh. Committed it, then pull and push worked.
- Two older test_dwarf tests fail without my change (the camera slide test also fails at HEAD; the aim test only fails in a full-file run). Not touched.
- A grep over the whole folder timed out (the folder is big). I used the Grep tool on `src/` instead.
