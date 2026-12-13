## 2026-12-13 (PC, Opus): F1362 round 1 of the Vault Captain, the last skeleton rebuild

**What we did.** The Vault Captain (the Brass Vault boss, 1.9 m) is now built bone by bone like the Foreman,
with the owner's picks: "more knightly" (more armour than bone), a new hand-built battle axe, a new shield that
looks like a vault door, a bigger scarier helmet, and more age and damage.

- **Armour** (`skeleton_body.py`, `outfit="captain"`): a brass chest plate pushed 2 cm off the ribs (with a ridge,
  dents, a flared bottom edge, rim and rivets), shoulder bowls with two hanging strips (lames) under each, upper-arm
  guards with brass bands, shin plates and knee caps, three hip plates (tassets) over each thigh hanging from the
  belt, all in a green-stained brass ("verdigris" = the green that old brass gets), over a torn red tabard.
- **Helmet** (`knight_helm`): the brass dome with a tall crest, a red plume down the back of the head, a nose guard,
  cheek guards with rims and rivets. Covers the back of the head (owner's hat rule).
- **Axe** (`skeleton_gear.battle_axe`): oak haft with a leather grip and three brass wire rings, an iron butt knob,
  a forged eye, iron side straps (langets) with brass rivets, a tall crescent blade with a hanging "beard", worn
  bright at the edge with nicks, and a short back spike.
- **Shield** (`skeleton_body.vault_shield`): a round brass door with a slight dome, an outer rim, an inner ring, 16
  bolts, two hinges with knuckles, three lock bars with guides, a six-spoke lock wheel with a hub, a keyhole plate,
  two leather straps behind for the forearm. Dented.
- **Moves:** Axe Chop uses the Foreman's own-arm swing (`diagonal_chop`), the blade leads. The Shield Sweep (spin)
  now holds the axe level (`spin_flat = true` in monsters.gd; another chat had already put the shield in front of him
  today, F1387, and bumped his health, F1384: both kept).
- Installed to `assets/models/creatures/vault_captain.glb`. Page retitled for the Captain (only the new model).

**Mistakes and hurdles (Claude's own).**
1. *The shield's back was a giant cone.* The round-part helper (a "lathe": spin a side-view line round an axis)
   got a line that started with two points at the same height, so the back face pinched into a point far behind him.
   Fix: give the back a slight dome instead.
2. *The green stain looked like army camouflage.* First verdigris was far too strong. Softened it to a few pale
   patches in the dents and seams.
3. *Blender isn't on the PATH on this PC.* It lives at `C:/Program Files/Blender Foundation/Blender 5.3/blender.exe`.
   Same for the model check: `check_models.py` needs Blender's own Python (`import bmesh`), so run it inside Blender
   with `--python tools/model_check/check_models.py -- <glb>`, not with plain python3.
4. *Model check: two loose parts.* (a) A 0 cm "part" 28 cm from everything: a ring helper divided by zero when its
   "up" direction ran along the part (the pommel points straight down the haft). The helper now picks a spare "up"
   when that happens. This also cleared the exporter's "Mesh shield_bolt is not valid" warning. (b) The hanging
   shoulder strips floated 1 cm under the shoulder bowl (on purpose, so they don't shimmer), but then nothing held
   them. Added two brass straps running from inside the bowl down behind the strips, like real armour's leathers.
5. *The Chrome screenshot tool couldn't connect* (three tries, 60 s each). The page was opened with Start-Process
   for the owner; the page edit was only name swaps, checked by hand in the HTML.

**Checks.** Build: pass (24 moves). Model check: ok. `test_skeleton_miners`: 19 checks, 0 failed.
`test_brassgate`: 27 checks, 0 failed. Renders looked at: front/side/back/rest (two rounds) and three frames of the
chop.
