## Dec 1: Brassgate Vault feedback fixed (F1020-F1026, F572 🔁)

**What we did**
- F1021: the Guard Corridor crossbow bolt now poisons you (a full dose) as well as hitting hard.
- F1022: the Weighing Hall floor plate "did nothing". Root cause: a plate fires the nearest dart wall within 6 m, and
  the nearest one (the crossbow) was about 12 m away. A dart hole now sits in the wall beside the plate. (The Quiet
  Barrows' F1011 is the same kind of bug; another chat owns it.)
- F1023: the two coin presses (crushers) stood under the clerks' hoard. A press is 8 m tall, so its top and chains came
  up through that room's floor. They moved 2 m north. A new test checks that no room sits over a press.
- F1024: a bigger swinging stone (1.34 m across, was 1 m), as its own model `trap_swing_boulder_big`, with the same frame and chain.
- F1025: the push wall into the spikes now waits 0.45 s (was 0.15 s). You get past if you run, but not if you walk.
- F1026: every ghost has 80% of its health. XP is the same, as the owner chose.
- F572 🔁 / F1020: skeletons that saw you didn't follow into the healing room. Root cause: only ghosts used the
  doorway-by-doorway route finder. Every other creature walked straight at you, pressed into the wall and gave up after 3 s.
  Now every creature that chases you out of its room uses the ghosts' route finder.

**Mistakes and hurdles**
- Claude used `git commit -a` in the shared folder and swept in other chats' unfinished files. It was undone with a new
  commit (no force-push). Lesson: only stage your own files or hunks. A small script now picks the changed parts that carry
  this job's F-numbers and stages only those.
- A Python edit turned mine_traps.gd's line endings from Windows style to Unix style. Fixed: edits now keep each file's endings.
- Blender wrote to `C:\assets` because the output path was relative. Fixed by always giving it the full path.
- The model check found 1 cm chain gaps at stone sizes 0.65 and 0.66. 0.67 passes.
- Claude's first skeleton test passed even *without* the fix (from that corner the skeleton slid along the wall into the
  doorway anyway), so it proved nothing. Claude turned the fix off to check this, found the problem, and switched to the
  real case: a Weighing Hall skeleton right above, which has to find the stairs down. Without the fix it fails; with it, it passes.
