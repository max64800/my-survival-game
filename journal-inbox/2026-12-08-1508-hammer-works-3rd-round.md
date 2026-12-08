## Dec 8 — Hammer Works (dungeon 11), 3rd round of the owner's feedback

**What we did**
- Part 1 (already in): the chest, the anvils, the bridge knock, the push walls, the "tired" badge, the Master takes half damage while he is down, the gate guards stay home, and the big "TAP key" prompt (F1257-F1260, F1264, F1266-F1268, F1270-F1272).
- Morning stars (F1261): they whoosh once every swing. A dodge-roll slips through them. A hit now does 15 damage, gives 1 poison stack and a small shove, instead of a rag-doll fling that got you stuck.
- Gearmaster (F1262/F1263): every gear in his fan now rolls along the floor (jump them), and his rolling-gear attack sends 3 gears. He is harder to keep stunned (280 → 480).
- Master of the Works:
  - F1273: his shock ring is now a jagged crack of fire on a dark scorch band, made as a mesh by `_make_crack`, and the floor spikes are black.
  - F1274: tall creatures' spins can now reach further down, up to 1.4 m instead of 1 m. He is 2.6 m tall, so the old limit swung over a dwarf's head.
  - F1275: every Rage Slam is now a little hop, so lines and spikes only ever come from a jump.
- Smeltwarden (F1265 🔁): the puddles were still invisible, so this time I tried a different look: a ring of flickering flame tongues stands up out of each puddle.
- Lantern after the boss (F1276): it lies on its side, and its broken front is its local +Z. Both earlier turns (63° and 243°) pointed it at an east or west wall. It is now at 170°, facing the way in (north).

**Mistakes and hurdles**
- My hunk-staging script first broke the patch: text mode changed the line endings. I fixed it by reading and writing raw bytes.
- Rolling-gear test: a gear rolled right through a standing dwarf. On the bumpy test floor the dwarf stood 0.8 m higher than the gear's floor, so the game counted it as a jump. Fix: a dwarf standing on the ground counts as "under" the gear.
  - The test still fails some runs: on the lumpy test cave the gears never get close enough.
  - Letting gears climb bumps up to 0.7 m (it was 0.4 m) didn't fix it. Not solved; the real Gearmaster room has a flat floor.
- Ring test: it counted rings by their old torus shape, so it had to count the new crack mesh instead. The rage-slam part also failed: the Master was still lying dazed from his jump. And the "before" count included rings from his own slams. Now the test waits for him to stand and counts right before the slam.
- Folded test output hid my repeated debug prints; `QUIET=0` showed them.
- The other chat's staged FEEDBACK.md change had already been committed by the time I committed, so my "put it back" step found an empty patch. Nothing was lost.
- F1230 (rock sounds): reading the code didn't show which sound it is. Push-wall thuds, statues crumbling and the Master's falling stones all sound like rock. I asked the owner instead of guessing.

**Left open**
- F1269: brick variety. This is an art job (read MODEL-RULES first), so it should get its own chat.
- F1230: waiting for the owner's answer.
