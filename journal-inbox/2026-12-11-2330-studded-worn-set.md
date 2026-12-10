## 2026-12-11: F736 worn Studded set, built with the plate method (rounds 1-2)

**What we did**
- `copper_plate_armor.py metal=studded` builds `armor_studded_plate.glb`: the copper set's plate shapes in thick
  dark leather (`hide2_worn`, darkened + browner) with copper trim and rivets; the chest's own shoulder caps and arm
  lames copper (new `mid=` slot in `plate()`); copper knee cops and toe caps, leather thigh lames, greaves and boots.
- The Iron King's shoulders/legs/boots code moved out of `iron_king_parts.py` into a shared `plate_limbs.py`
  (`LIMB_MATS` picks each part's material, `LIMB_SKIP` leaves parts out). The king still builds (checked to a scratch file).
- Game: `dwarf_rig.gd` ARMOR_FILES + ARMOR_PLATES "studded" point at the new file (the Hide shortcut is gone); the
  same file brings legs + boots. `dwarf_studio.gd armor` now shows hide/studded/copper/bronze with legs, plus
  close-ups of each set (front/side/back). Test `test_studded_armour` checks its own file has head/chest/legs/feet.
- Owner looked at round 2 (`assets/concepts/outfits/studded_plate_round_2.png`), asked "is it copper armor?" and
  picked: **change the shapes** so it is clearly not the copper set (crossed straps, big belt buckle, open-face
  helmet, leather leggings under the leg plates). Next chat.

**Mistakes and hurdles**
- Round 1 laid the king's layered shoulders over the chest's own caps: puffy and too wide. Round 2 used the
  chest's own caps in copper instead.
- Round 1 leather and copper were the same orange: read as one material. Darkened the leather (x0.5, a bit grey).
- Moving the shoulders under an `if` hid `_sdg`, which the legs need: NameError, moved it above the `if`.
- Model check found a knee rivet floating 2.6 cm off its knee cop (in the king's code too): now 4 mm, on it.
  The king's file wasn't rebuilt, so his rivet stays off until his next build.
- The plate script's own review photos are tight and draw untextured parts grey: used the game studio instead.
- Lesson again: same shapes in new colours still reads as the old set ("is it copper armor?"). New tier = new shapes.
