## Dec 4 — Cinderhold small traps: the Gantry Pit push walls and the folding Ash Stair (F988, build step 2 finished)

**What we did**
- The owner picked "3 m drop + ladder" for the push wall. The Upper Gantry now has a 3 m pit (a new space `gantry_pit`).
  Four push walls stand round it and shove you in. It hurts but never kills. A ladder on the pit's west wall gets you out,
  and a lamp lights it.
- The Ash Stair's east half is now a new hand-built model, `trap_ash_fold.glb`: 20 iron steps on hinges with ash on them.
  Walk up the middle and the steps shake, then fold flat in 0.2 s. You take a little damage and slide to the bottom
  (a new "ramp" mode for `Dwarf.slide_down`). After 4 s the steps fold back up. A crossbow bolt also sets it off.
  The brick half beside it is safe.
- It is co-op ready: the host checks who stands on it, then tells every player "fold" and "slide".
- Tests: new checks in `tests/test_cinderhold.gd` (pit, push walls, fold). The robot `cindercheck` got a `smallonly` mode
  and takes pictures of both traps. All 21 checks pass.

**Mistakes and hurdles**
- An old check broke: "a guard follows you up the Ash Stair". The new slope sat up to 25 cm higher than the brick steps
  beside it (a "lip" setting on the slope collider), so the guard drifted sideways and got stuck. I proved it by
  swapping the old blueprint back in (the check passed), then fixed it: no lip, a 2 m wide slope, and the slope line
  set to exactly match the brick steps.
- Two script edits missed because of tabs versus spaces in the lines I tried to replace. I redid them with the right indents.
- The robot's game log showed `Parameter "material" is null` (336 times, in the shadow renderer). Every part of the new
  model has a material, and there were no older robot logs to compare against. Cause unknown; left for later.
