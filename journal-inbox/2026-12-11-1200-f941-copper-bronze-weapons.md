## 2026-12-11 · F941 Copper and bronze weapons rebuilt by script, now in the game (Mac, Opus)

**What we did**
- Rebuilt all 14 copper and bronze weapons (sword, spear, mace, great maul, great axe, crossbow, shield in both metals)
  by script in `tools/asset_forge/builds/metal_weapons.py`, the same way as the plate armour (F914).
- Showed them on a private 3D page ("Copper and bronze weapons: new vs old", `tools/art/f941_weapons_page/`) so the
  owner could spin them next to the old ones. Five review rounds:
  1. "not sharp, too short, too blocky, too bright; bronze must be a better weapon, not a recolour"
  2. bronze pommel round, slim bronze spear socket, thin wedge axe blades, darker overall
  3. "still childish; axes look like plastic; the square + spikes note was for the GREAT MAUL"
  4. "30% darker; bronze axe looks like paper" → blade textures, a wide honed edge band, fewer green stains
  5. "way better, put them in the game"
- Built with `game=1`: the 14 `.glb` files in `assets/models/items/` plus previews in `journey/3d/v2_hand_built/items/`.
  All 14 pass the model checks. F941 moved to `FEEDBACK-done.md`. Silver weapons (F83) are still open.

**Mistakes and hurdles**
- A comment written at the end of a code line broke the line, so one build made 0 models. Moved the comment to its own line.
- Claude put "square + spikes" on the one-handed mace; the owner meant the great maul. The mace went back to its
  round-2 look, the great maul became square with spikes.
- The wood never got darker: `handle()` used the texture directly instead of the `wood()` / `leather()` helpers.
  Every handle now goes through the helpers.
- Blender colours are "linear", so they look lighter in the render than the number suggests. The darkening was done
  on the textures instead.
- Had to wait for another chat's Godot test before importing (only one Godot at a time on the Mac).
