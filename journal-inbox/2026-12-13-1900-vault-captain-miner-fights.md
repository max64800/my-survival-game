## 2026-12-13: Vault Captain shield, tougher Captain, lost miners keep fighting (F1387, F1384, F1378)

**What we did**
- **F1387, the Captain's shield.** Three things were wrong:
  1. His "block" pose held the shield out at his left side, edge-on, even when it was "up".
  2. During his two-handed sweep, and in the rest after every swing, the shield dropped.
  3. The "blocked" rule didn't look at the shield at all. It only checked whether you hit him from the front.
     A robot counted 53 frames that said "blocked" while his shield was down.
  Fixes:
  - A new front-guard pose in `shield_arm.gd` turns his arm so the shield stands flat in front of his chest, face forward. The pose is held relative to his chest, so it turns with him.
  - The shield now comes up with every new swing and charge, the sweep included.
  - The host's block check (`_shield_blocks`) now asks where the shield really faces, and lets every hit through while the shield is down.
  - The odd thing in the middle of the shield was a brass lock plate with a keyhole. It's gone from the Blender build, the model was rebuilt, and the model check passes.
- **F1384.** Health 420 → 546; each attack does +30% damage.
- **F1378, lost miners.** Their only attack is a short leap. Short leaps could only start from more than 2 m away (ghosts were the exception). But miners stop 1.5 m from you. So once a miner was close (after you hit it, or after it got up next to you), it never attacked again. Now short leaps may start from close up for every creature.
- New robot `captaincheck` takes a photo of the Captain in each move and counts any "blocked" that doesn't match the shield. New tests: `test_the_captain_is_tougher`, `test_lost_miner_fights_up_close`, and more checks in `test_the_captain_lowers_his_shield`.

**Mistakes and hurdles**
- My first robot spawned the Captain 9 m away. He never woke up, so it recorded nothing. Fixed by spawning him at 7 m.
- The photos from the dwarf's camera were too close to show anything. I gave the robot its own camera.
- The model check failed with plain Python (it needs Blender's tools). I ran it through Blender instead.
- I ran `run_tests.sh only=<test name>` and it ran 0 checks: `only=` takes file names, and `fn=` picks one test.
- My new shield-direction test failed. The Captain spawns lying on his throne, so his chest (and shield) pointed sideways. The test now stands him in his rest pose first.
- The ghost chat committed its whole `monster_manager.gd`, and that included my block-rule change. Nothing was lost.
- `kaykit_miners.py` had the skeleton chat's unfinished edits in it, so I committed only my own shield hunks.
- I gave a new "Claude noticed" item a number that was already used (F1387), then renumbered it to F1388.
- The full quick test run took longer than the 10-minute limit, so I ran it again in the background.

**Left for later**
- The old beard and axe belong to the skeleton rebuild chat (F1362). I told that chat the Captain needs the new-gear flags and a rebuild.
- F1388 (waiting for the owner's OK): the Prop Warden and the armoury shield boss may also hold their shields out at their side.
