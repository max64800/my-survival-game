## 2026-12-14 (PC, Fable): the Vault Captain page gets in-game pictures of Astra's rig changes

**What we did.** ChatGPT Astra (Codex) reworked how the game poses the Vault Captain (shield forward while
walking and charging, axe tucked back, a corrected chop grip, the shield turning with him in the sweep, blocking
that stays up through recovery). Those changes are in the game code (`creature_rig.gd`, `shield_arm.gd`,
`monster_manager.gd`, `monsters.gd`, `test_brassgate.gd`, left uncommitted by Astra), not in the model file, so
the review page's 3D viewer can't show them: it plays the pack's raw moves from the glb. The owner asked to see
how he looks now, so the robot `captaincheck` took pictures in the real game (walk, charge, chop, sweep, rest, each
at wind-up and a moment later), and a row of 8 brightened pictures went onto the page under the 3D viewer, with a
note saying why the viewer can't show the change. Page: https://claude.ai/artifact/KPS7RPb3emaSHmHsxX9877.
The page source in the repo was put back to the version without the pictures (they are a one-off, 575 KB).

**Mistakes and hurdles (Claude's own).**
1. *The robot's camera stood behind him.* `captaincheck._shot` takes the model's front as `-basis.z`, but this
   rig faces the other way, so half the pictures showed the back of his shield up close. Flipped to `+basis.z` for
   the run (and moved the camera from 4.5 m to 3.4 m, added a second picture 0.45 s into each move), then put
   Astra's file back exactly as it was. If the robot's pictures are wanted again, that flip should go into the
   robot for good: ask the owner first since the file is Astra's uncommitted work.
2. *Dark pictures.* The robot's lamp stands on the dwarf's side, so from his front he is lit from behind. Brightened
   the pictures 1.7× for the page; good enough for a first look, not for judging colours.

**Checks.** Robot: 1079 frames, "blocked with the shield down 0, open with the shield up 0" (Astra's rule holds).
