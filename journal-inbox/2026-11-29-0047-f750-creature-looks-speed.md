## 2026-11-29 — F750: creatures you can't see animate less often

**What we did**
- Measured first. Added a `looks` option to the speed check (`perfcheck at=ruin fight=<kind>*N looks`): it times each
  creature's per-frame looks work directly, then switches the looks and the skeleton players off and on, twice in a row,
  and finally compares "slowed when unseen" with "every creature every frame" in the same spot.
- Numbers: one cave spider's looks cost about 26 microseconds a frame, a skeleton guard's about 11. With 16-24 guards,
  all their animation together (script + skeleton bones) is under 1 ms of a ~9-11 ms frame.
- The fix (`src/combat/monster.gd`, `_looks_rate` / `_set_looks_every` / top of `_process`): near (10 m) or in plain
  sight = every frame; in sight but past 35 m = every 2nd frame; off-screen or behind rock (one ray from the camera,
  4 times a second, spread out) = every 6th frame. The skipped time is saved up and used at once, so moves, sounds and
  timers never fall behind. Skeleton creatures' bone players switch to "move only when told" while slowed and get
  stepped by the same saved-up time; on death they go back to moving by themselves (the death fall plays after
  `_process` is switched off).
- A waking bat's body still drops out of the ceiling every frame (that part is gameplay: bolts must find it).

**Mistakes and hurdles**
- The first measurements lied: the scene was still settling (draw calls fell from 3100 to 1800 mid-test), so "looks
  off" looked 4 ms faster by luck. Fixed by measuring later and switching on/off twice in a row.
- Other chats' game runs and Blender shared the PC (free memory 6-12 GB, graphics card once at 54 ms a frame), so
  small gains drown in noise. The saving is real but small (a fraction of 1 ms per 24 creatures).
- Every guard counted as "behind rock" even when "facing them": printed where the ray hit. It hit a wall 6.5 m in
  front of the camera, and the guards had wandered 35-50 m away behind it: the test was right.
- Wrong field names in the new speed-check line (`r.avg`, `r.script`): `_measure` returns `ms` and `proc`.

**What we learned**
- Creature animation is cheap here. The 12 FPS Nipper Queen fight (F384) was physics (25-30 ms a step), not
  animation; F750 won't fix it. Also: there is no creature called "Nipper Queen" in `monsters.gd` any more.
