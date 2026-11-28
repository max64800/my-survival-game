## Nov 28, 2026: the Iron King gets his own armour and weapons (F981 step 2)

**What we did**
- The Iron King used to wear the player's bronze armour painted dark as a stand-in. Now he has his own set, built
  by script in Blender:
  - A closed iron helmet with glowing eye slits.
  - A spiky iron crown grown into the helmet. The front spike is the tallest and has two side barbs.
  - A long beard of pale-green ghost mist: five braids threaded with iron rings.
  - Three layered iron plates over each shoulder, laid like roof tiles.
  - A tattered, faded-red cloak and a red banner hanging from his belt.
- The same build script as the copper/bronze plate sets (`copper_plate_armor.py`) now has a `metal=iron` mode, and
  every iron change is switched off for copper and bronze. The king-only parts live in their own file,
  `iron_king_parts.py`, which the plate script runs.
- New pictures, `tools/art/make_iron_plate.py`: dark battle-worn iron (rust, scratches, big dents) and the faded-red
  cloak wool.
- His three weapons, `tools/asset_forge/builds/iron_king_weapons.py`: a warhammer (square face, beak, top spike),
  a round iron shield (plate ring, spiked boss) and a double-bladed greataxe. The moves still use the old
  stand-in items for their hand poses. His own models are swapped in at the same spot.
- In the game (`src/combat/iron_king.gd`), the ghost only shows in the gaps: the eye slits, the mist beard and the
  body at the joints. The dwarf's own beard, hair and beard rings are hidden.

**Mistakes and hurdles**
- The shoulder plates were joined into one model, and then the code asked the old (now deleted) pieces for their
  names. Blender crashed ("StructRNA removed"). Fix: make both lists first, then join.
- The cloak's ragged hem: a tatter at the very edge was cut short, so the sizes didn't match. Fix: trim the
  last piece to fit.
- A cloth with "no bevel" made Blender refuse the edge step ("modifier is disabled"). Fix: a tiny 0.6 mm bevel.
- 1st look: the cloak looked like camouflage (fade patches too strong) and hung flat like a board, and the
  beard was white. Fix: calmer fading, deeper folds, a greener and dimmer beard.
- 2nd look (in the game): the beard looked like flat mint paint. Fix: it now takes light and is more see-through.
- To check I didn't change the copper/bronze sets, I rebuilt them with the old and the new script and compared.
  They differed by a few bytes. Then I found the old script doesn't even match *itself* from one run to the next
  (Blender has tiny run-to-run noise). Same size and same layout means nothing changed.
- The game prints 32 extra "material is null" warnings when his own weapons are swapped in. Hiding the stand-in
  instead of deleting it didn't help. Nothing looks wrong, so this is left as a note for the fight-brain step.
