## Nov 30 — The Iron King: the Sword Lunge lands, the ghost fade is clean (F981)

**What we did**
- The robot check (`-- ironking ironhits`) said the Sword Lunge and the Fade and Rush always "Missed you!", even
  against a dwarf standing still right in front of him. Now every blow of every move hits, in all 3 phases.
- Why they missed (3 reasons, found one after the other):
  1. The stab clip is a dwarf's punch at his own chest height, with the blade standing up out of the fist. He is twice
     as tall as a dwarf, so the point went 2-3 m up, over the dwarf's head. The old arm helper could only bend the
     wrist one way (in the plane of the forearm and blade), so the blade stayed high. Now `IronKingArms._aim` does it
     in 3 small steps, like a real arm: the shoulder lowers the arm, the elbow and wrist bend, then the wrist turns the
     last bit straight at the dwarf's chest.
  2. He aimed at "0.9 m above **his own** feet". In the test he stood on a 38 cm bump, so the aim spot floated above
     the dwarf. The move order now carries the dwarf's floor height (`floor_y`, so every co-op computer aims the same),
     and the aim is 0.7 m above the dwarf's feet.
  3. From 2 m away his shortest step (0.8 m) took him so close that the dwarf stood inside the blade's near end
     (the part of the sword near his hand that can't reach you). The shortest step is now 0.5 m.
- The ghost-dot fade: when he is half see-through, his helmet, hair, ghost face and mist beard (and the apron, plates and
  chainmail) all show through each other and pile up into dark, muddy patches. Fix: before drawing him see-through,
  an invisible "front only" pass draws him once and only remembers how far away each bit is (a depth pre-pass). Then
  only his nearest layer shows. Pictures before/after during the Fade and Rush: before = muddy layered patches,
  after = one clean green ghost.
- New test lines in `test_iron_king_brain`: close by the lunge takes only a short step; it aims from your feet.

**Mistakes and hurdles (Claude's own too)**
- My first measuring code read the sword box's tilt the wrong way (`basis[ax]` gives a row, not the box's own axis), so
  the blade looked like it was rising. I wasted a round before checking it against the mesh and the arm.
- Fixing that, I wrote `var half := [..][ax] * ...`, which Godot can't guess the type of: a parse error that stopped the
  whole game at start. Fixed with `var half: Vector3`.
- `quiet_run.py` folds repeated lines, which hid the per-frame measurements. Debug runs wrote raw output to a scratch file
  instead.
- The first fix (the 3 arm steps) made the Rush hit but the Lunge still missed. Printing each move order (distance,
  step, height difference) showed the two other reasons: the bump and the too-long short step.
- With `ironplain` (arm helper off) the lunge and rush still miss. That's expected, because the helper is what aims them.
- `git pull` couldn't run (other chats' unsaved work, and the branches had split). Left alone, no stash; committed only
  my own lines with a temp index.
- Seen, not mine: 4 "material is null" lines when his weapons swap (also there with the old code), and a headless
  "t is null" texture line from dungeon_build.gd.
