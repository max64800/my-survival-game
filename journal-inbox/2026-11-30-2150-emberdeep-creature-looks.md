## Nov 30: Emberdeep step 3, the forge creatures get their own looks (F982)

**What we did**
- The owner picked three looks (all the recommended ones):
  - **Slag Thrower**: a short skeleton with a burnt leather apron from the waist to the shins, a belt and buckle, a soft leather smith's cap with a neck flap, and long iron tongs holding a glowing lump of slag.
  - **Forge Guard**: a tall skeleton in sooty black iron, with a flat-top helmet with a face grille of iron bars, and a big smith's hammer.
  - **Forge Foreman**: the boss of the floor. He wears the apron, a black iron helmet with glowing ember cracks running over it, an ember-red beard, and a long hammer whose two striking faces glow red-hot.
- All three are built in Blender by script (`tools/asset_forge/builds/kaykit_miners.py`) from the free CC0 KayKit skeletons, then reshaped and repainted.
- The game and the dungeon plan now use them (`monster_model.gd`, `make_emberdeep.py`, plan rebuilt). The 6 King's Guards are kept.
- The model check passes for all three. The 25 Emberdeep tests pass.

**Mistakes and hurdles (and fixes)**
- **A Python edit script typed straight into the terminal broke on its quotes.** Fix: write edit scripts to a scratch file first.
- **I thought the kit's shapes stored their position inside their points.** They don't: the position sits on the object. So the grille helmet's lid was scaled wrong at first. Fix: scale the points around zero.
- **Ragged apron hem kept getting more ragged.** Each step added its random wiggle on top of the last one. Fix: give each point its own wiggle.
- **The first apron only covered the hips.** Fix: it now hangs from the waist to just below the knees. Its lower part follows the thighs, so the knees don't poke through when the skeleton runs.
- **Shimmer (two surfaces in the same spot, which flicker):**
  - The belt pieces' tops lined up. Fix: every other piece is a bit taller and thicker.
  - The Forge Guard's flat helmet top sat right on the skull. Fix: the helmet is taller, so it clears the skull.
  - The hammer handle ran right through the head. Fix: the handle now stops in the middle of the head.
  - The collar round the Foreman's hammer handle was exactly as wide as the handle. Its sides touched the handle's sides. Fix: the collar is wider.
  - The Foreman's beard locks overlapped. Fix: the beard is a little narrower.
- The build left a folder of loose texture pictures (`creatures/_tex`) next to the models. The pictures are already packed inside each model, so I deleted the folder.

**Next**: Emberdeep step 4, the forge look (decor and a brick-look push wall).
