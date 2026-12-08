## Dec 8: King's Guard: the grey blob (F1235) and the hurt move with no hit (F1237)

**What we did:**
- F1235: a beaten King's Guard turned into a grey blob. Claude added a robot to the Monster Arena
  (`arenatest guarddeath=<folder>`) that kills a guard and takes pictures as he falls. The very first picture, 0.05 s
  after death, showed it: all his armour, helmet and tabard were gone, and only his bare dried body was left.
  Cause: each armour piece was set to delete itself when its holder "left the scene". When a guard dies, his body is
  moved into a new "corpse" node, and moving counts as leaving the scene for a moment. So the armour deleted itself.
  Fix (`DwarfRig._free_with`): the pieces only go when the holder is really being thrown away. Now he falls in his
  armour and the stone creeps over the armour.
- F1237: a guard played his hurt move when nobody was hitting him. Only real hits call the flinch. But when hits fill
  his dizzy meter, he is dazed for a few seconds, and his stagger move replayed every 1.1 s for the whole daze. That
  looked like more hits. Now he staggers once, then only sways slowly until he gets up (`KingsGuardRig.step`).
- New checks: `test_beaten_he_falls_and_turns_to_stone_with_his_scrap` now also checks his stone body still wears his
  armour; new `test_dazed_he_staggers_once_then_sways`.

**Hurdles:**
- The first arena pictures were confusing: the body seemed to fly away. The arena has grown too small for every
  creature, so the back-row guards stand past the floor's edge and had already fallen 40 m onto the cave below. The
  robot now moves the guard onto the floor first.
- The robot's camera got replaced by the player's camera after the first picture; it is now made current before each one.
- Claude's first edit to the test file failed because the file uses Windows line endings; the script now handles both.
- `test_kings_captains.test_a_charge_into_a_wall_leaves_him_dazed` failed once, passed on a rerun (flaky, as before).
- `test_dwarf.test_aim_skips_things_behind_the_dwarf` and `test_camera_slides_in_for_rock_and_glides_back_out` fail.
  They are about aiming and the camera, not armour; most likely other chats' unsaved work.

**Lesson:** `tree_exiting` also fires when a node is only moved (`reparent`). To free something together with its
owner, check `is_queued_for_deletion()` first. A picture 0.05 s after the event found in one look what reading code hadn't.
