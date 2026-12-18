# Animation rules (read before changing any dwarf move)

Like `MODEL-RULES.md`, but for moves. Written Nov 20, 2026 from the 7 dwarf-animation chats (F282, F389).
When a rule changes, delete the old text that disagrees. Chat 11 (Nov 20): the great axe uses the Lampwick Foreman's
KayKit moves (owner OK'd); next job: sword and mace from the same pack.

## 1. Know his body (measured, not guessed)
- Arm: **27 cm** shoulder to wrist. Left arm reaches ~33 cm. Beard sticks out **48 cm**, belly **38 cm**.
- Numbers from another rig (KayKit, Quaternius, a human) are wrong for him: measure on his own skeleton
  (`twohand_preview.gd markers=1`, `great_pose_tuner.gd`).
- His belly is bound to the low spine bones: chest twist must go mostly there, or it won't show.
- Elbows **out to the sides**, fists **in front of the shoulders**. Elbows that keep the idle bend fold the arms into
  his belly (chat 6: the real reason "the axe can't be held in front of him").

## 2. Don't search again (already checked)
- Quaternius UAL 1 + 2 (his own pack): no two-handed weapon moves.
- KayKit Character Animations (CC0): tried in chat 5 with a weaker copy (hands bunched, head and mirror wrong):
  owner said no. The **KayKit Skeletons pack** (`tools/asset_forge/packs/kaykit_skeletons/`, the Foreman's) has the
  same kind of moves: 1H chop, slash diagonal/horizontal, jump chop, stab, block/blocking/block attack, dual-wield,
  dodges, hits, deaths. Copied the chat 11 way, the owner liked them.
- Kevin Iglesias melee (no stated licence), KinemIQ, Modular RPG Characters: not usable in a public repo.
- Mixamo: fine in a sold game but its files can't go in the public repo. Cascadeur free: no commercial use.
- MoCap Online free T.C. Sword pack: its licence forbids any AI use (AI retargeting named) and sharing the files: not usable (chat 14).
- The owner's own filmed videos (chat 13-14, `one_hand_*.py`): too hard to read from one front camera; owner: "still really bad".
- **Godot's import retarget renames every bone** and breaks his other moves: retarget in code.

## 2b. How to copy a pack move onto him (chat 11, works: `tools/asset_forge/great_kaykit_bake.gd`)
- Both rigs stand in a T pose facing the same way: give each dwarf bone the KayKit bone's turn away from its rest in
  **whole-skeleton space**, set parents first (the squashed dwarf bones skew local turns). Bake to JSON in `assets/anim/`.
- **Mirror** left/right when the pack holds the weapon in the other hand than the owner wants.
- **Neck and head follow the HIPS' turn**, none of the pack's own head nods: his belly and shirt bend with the hips;
  a head following the chest stays behind the shirt's neck hole (owner said "head not moving" 3 times).
- The game's hit is at 0.40 of a swing: time-warp each clip so its strike (the fastest frames) lands there.
- Our code then puts the fists on the handle (left at the end, right GAP up), keeps it out of his body, and lays the
  blade by the pack's hand-slot frame (the edge = the way it moves). A double-bit head: find the blade by its main
  spread, not a plain sum (it cancels out and shows the flat side).
- The 3D page recorder must save **every bone's place every frame** (head and hair hang on root helper bones), and
  check the page itself in a browser before telling the owner it's fixed.

## 2c. How to copy the owner's own videos (one-handed, chat 13: `tools/mocap/one_hand_*.py`, `one_video_bake.gd`)
- Track every frame (`track_all_frames.py`), then `one_hand_scan.py` (mends lost frames, finds the white stick with
  `stick_finder.py`), `one_hand_targets.py` (bone directions), `one_video_bake.gd` -> `assets/anim/one_video.json`,
  pictures with `one_video_preview.gd` (front with the shield hidden + behind, next to his frames).
- Measure only round the combo (his first seconds walking in are tracked wildly). Bone lengths and the picture-plane
  directions come from the pixels; the tracker's depth only gives the sign. Body turn = middle of the tracker's guess and
  the shoulder width in the picture.
- **The hit = where the weapon is stretched out furthest**, not the fastest frame (owner, Nov 20).
- His long arm carries the fist far out; the dwarf's can't: the weapon's tip aims at the filmed tip spot measured
  against the body (side-to-side in shoulder widths, up-down in shoulder heights), only for low swings.
- Raised: a short-looking stick leans back; the sword never cuts through his big head (`_clear_head`).
- The shield fist reaches a guard spot in front of his chest (`_guard`), never the filmed arm directions (his chest
  and belly are much wider than the owner's: the fist ended at his side).
- The pale blue glove reads as white: use the tracker's hand points, not colour.

## 3. What the owner wants (two-handed)
- Great axe and great maul (done, chat 11): the Foreman's **2H stance**, **light = Chop**, **heavy = Spin**. Left fist
  at the end of the handle, right fist slid high up it (46 cm). Never invent poses: copy pack moves (2b).
- Walking and running (not swinging): the great weapon rests on his right shoulder in **one** hand (approved, round 3).
- Next: sword and mace from the same pack, a 3D page with 2-3 moves per weapon first, the owner picks.

## 4. How a heavy swing moves (so it reads as heavy)
- **Wind-up:** slow and clear, 0.3–0.5 s. The player must see it coming.
- **Hold at the top:** a short still moment, 0.05–0.15 s.
- **Strike:** fast, 0.1–0.2 s. Heavy means a longer wind-up and recovery, **not** a slower strike.
- **Contact:** the game already freezes both fighters (`HIT_STOP` 0.06 / 0.11 s) and shakes the screen. Don't add more.
- **Recovery:** 0.3–0.5 s, the weapon's weight pulls him a little past the hit.
- **Hips lead:** hips start turning before the chest, the chest before the arms. Knees bend at the hit.
- **Arcs:** the axe head follows one smooth curve. If it wobbles or cuts a corner, add a middle key.
- Copy **directions, angles, twist, lean and timing** from the owner's video; never his distances (his arms are long).

## 5. Checks (a move isn't done until they pass)
- Both fists on the handle (within 2 cm of their spots) at every key **and** in between: check about one moment per
  game frame (`great_pose_tuner.gd check=1`: 120 per swing; the test: 60). 10 moments missed real touches (chat 8):
  the strike crosses most of its arc in 2% of the swing.
- Handle at least **3 cm clear** of his body (belly, beard, chest) at every key and in between. The keep-out guard
  (`DwarfFist._keep_out`, small balls on his skin) slides the handle out every frame; key poses still matter (the
  guard moves the axe head away from its target when it has to push hard).
- Axe head ends **in front** of him at the hit (never sticking out to his side or behind).
- Tuner tip: polish each key pose from its **own** best start. Starting from the pose before makes it get stuck.
- Test: `test_dwarf_fist` (+ any new check goes there).

## 6. Working with the owner
- Show a **picture sheet** before building into the game: each key pose from the front, the side and from behind
  (the game camera), the handle and fists marked.
- For a new pose: **3 versions side by side**, the owner picks one. Picking is faster than fix-and-look rounds.
- At most 2 rounds of pictures before asking the owner what's wrong.
- The owner looks at moves mostly **from behind** (game camera): that view matters most.

## 7. Mistakes not to repeat
- Swing clock must count **game time** (`delta`), not real time: slow frames skipped key poses in the preview.
- Never stop all Godot programs (other chats' games run too): stop only your own.
- Untyped `:=` from Arrays and a function named `convert` broke the build for every chat: type everything, run the
  file's test before pushing.
- Preview pages may show cached files: load with `no-cache`.
- A long Python edit inside a shell command broke the quoting: save scripts as files.
- **Push the work at the end of every chat.** Chats 6-7 (great swing + tuner) were left unsaved on the PC.
- Use `/effort high` for animation chats: normal thinking failed this job many times.
- `pass` is a GDScript keyword; `Basis.get_column` doesn't exist (use `basis[i]`); a Packed array read out of a
  Dictionary is a copy (appending to it does nothing). Check-compile `dwarf_fist.gd` before every run: a parse error
  there breaks the game for every chat.
- One shape per bone is far too fat for his body (the head bone carries the beard): use many small balls.

## Hands and weapons in the isolated study

1. Use one final grip transform for the visible digits and a fixed socket for a firmly held weapon. Check the full hand-relative transform against the first frame. A test of the shaft axis or grip position alone misses rotation inside the fist. Use local +Y toward the striking end. A sliding hand can change its axial position. Keep it on the same shaft and maintain finger order.
2. Solve the shoulder, elbow and wrist first. Use an elbow direction that stays away from the reach axis, including the unloaded hand. Clamp unreachable targets before attaching geometry. Finish both hands after every override. In this study hand_r is the proximal guide and grip_r drives the sculpt and sword. Never rotate the sword alone at the end of apply().
3. Separate bending at the elbow from twisting the bracer. The hinge follows half the upper-to-forearm bend. The radius carries part of the distal roll. A weighted blend between strongly opposed frames can collapse the sleeve. Inspect the bare tattoo, sleeve opening and metal cuff.
4. Verify visible continuity. Transform the actual skinned vertices using each skin bind and bone pose. Check that the distal arm and palm both enter the wrist mesh. Sample both hands, outfit switches, loading, impact, recovery, reload, pause and the loop seam. An endpoint test alone cannot catch a short mesh or an invisible hand.
5. Check each weapon's purpose. Measure the mace head moving down at each contact. Check the spear under the wrist and elbow. Use separate trigger and support orientations on a crossbow. Inspect the draw hand at release, the catch and the rail. Review the free arm on tools in profile.
6. Run tests/test_sword_study.gd and render tools/capture_study_hands.gd in the isolated viewer. Compare both sides at normal speed and paused. Keep motion unapproved until owner review. The overlap test samples representative frames. It does not exclude clipping elsewhere.

Rebuild the meshes in a scratch Godot study project. Run Blender in background with tools/asset_forge/builds/study_grip.py and pass the scratch project root after --. Run tools/bake_study_hands.gd there and copy only the five study_*.res assets from assets/models/equipment. Raw intermediate files stay outside the repository.

References for the design

- [Godot skeleton pose spaces](https://docs.godotengine.org/en/4.6/classes/class_skeleton3d.html) and [bone following](https://docs.godotengine.org/en/stable/classes/class_boneattachment3d.html)
- [Godot elbow pole direction](https://docs.godotengine.org/en/stable/classes/class_twoboneik3d.html)
- [Epic skeletal mesh sockets](https://dev.epicgames.com/documentation/unreal-engine/skeletal-mesh-sockets-in-unreal-engine) and [hand IK retargeting](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-hand-ik-retargeting-in-unreal-engine)
- [Kavan et al., Geometric Skinning with Approximate Dual Quaternion Blending](https://users.cs.utah.edu/~ladislav/kavan08geometric/kavan08geometric.pdf), figure 4. The study uses corrective bones.

### Visible handedness and spear clearance

Check thumb mesh chirality separately from the axis pointing to the weapon head. The thumb cap above local Y 54 mm sits toward +Z for the right mesh and -Z for the left. Sample those directions in actor space during overhead sword, mace, spear, pick and wood axe cycles. Allow the sword hand to rotate with the edge through diagonal cuts. Adjust elbow direction and palm roll together. Test the loose hand too.

For underarm thrusts sample the actual shaft at elbow depth, including recovery. Require a rear segment under the elbow with less than 68 mm lateral error and more than 80 mm vertical clearance. The seat is 900 mm up this study spear. Check the fitted shield loop after scale. Run test_study_thumb_side_and_spear_seat alongside seam and wrist checks.

### Combat study update, 18 December — elbow-length seat and turning attacks

This replaces the 900 mm spear seat above. Place the butt one forearm plus palm length behind grip center (190 + 89 mm). Compare longitudinal reach when the forearm is level. Keep the shaft below the elbow throughout the three thrusts. Test the visible weapon vertices against the scaled shield bounds through recovery as well as contact.

For the hammer and great axe combo, shift weight to the pivot foot, lift the free boot and rotate the assembly about the planted ankle. Land before contact. Verify foot position in world space, reset on equip and keep the separate heavy strike grounded. A study turn does not change gameplay hit volumes.

### Strike paths and side view, 18 December

Use the annotated green spear silhouette. At guard the upper arm hangs down and the forearm runs forward almost level. The previous minimum elbow height of 75 mm forced a steep bend. Check the elbow against the butt at shaft depth, with 30–65 mm vertical separation and under 5 mm lateral error. Keep the measured 279 mm seat.

Test every mace load behind the chest and head travel beyond impact. Evaluate spinning finishers in world space including the foot pivot. The shaft stays level and the working face leads the head through the active sweep. Review the side and rear sheets using tools/capture_study_sweeps.gd.

### Rear clearance and shovel grip, 18 December

The spear butt now continues 155 mm past the elbow, half the center wrap. Preserve the hanging guard. The shovel has the right hand on the leather end and left hand forward on wood. Swap the elbow and palm roles together. The axe links a low cut into a rising back-edge return before gathering for the level spin.

December 18 gameplay pass. One gameplay hit maps to one contact in the pose library. Retiming is split at the live hit frame. Keep the hammer turn on light hit two, the great axe turn on light hit three and every spear hit forward. Attack angle and target count are separate. Use tests/test_live_pose.gd for interruption, equipment and timing, and tools/capture_live_pose.gd for the armored model. Recheck world reach with enemies before changing the measured reach table.
