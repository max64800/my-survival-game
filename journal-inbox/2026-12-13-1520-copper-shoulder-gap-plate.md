## Dec 13: a copper plate fills the gap in front of each shoulder cap (F1368, second half)

**What we did**
- **F1368, the plain brown bit on the shoulders.** In front of each copper shoulder cap, the dark leather undercoat showed through a gap. The owner picked a small hammered-copper plate there, for copper armour only. I found the gap's exact spot by painting the leather bright green in a Blender render and measuring where the green showed (a strip about 10 cm long, from the collar's corner down to the front of the arm).
- The new plate is built in `tools/asset_forge/builds/copper_plate_armor.py` (the shoulders loop, `if METAL == "copper"`). It follows the shirt's shape (it isn't a stiff "rigid" plate), so it stays 1-2 cm off his body. It tucks under the breastplate and the cap, and has a raised edge and two rivets. A check in the build log counts any points of it poking out through the cap: 0.
- Bronze, studded and iron armour are unchanged (their builds skip the plate).

**Mistakes and hurdles**
- **The first try only covered the lower half** of the gap. Round 2 moved it up and in toward the neck and made it a little bigger.
- **A crease came up on top of the cap,** although the new plate didn't touch it. I compared old and new models point by point and found ~4,600 points had moved. Two causes, found one at a time:
  1. **Dice rolls.** The builder uses one shared random-number dice for small details. My plate used up some rolls, so everything built after it came out a little different. Fix: save the dice before the plate, put it back after.
  2. **Bone blending.** To make plates bend smoothly with the arm, the builder smooths bones over 6,000 randomly chosen plate points. With my plate's points in the pile, a different 6,000 got chosen, so the cap bent differently: that was the crease. Fix: the gap plate is made as its own piece *after* all the others are tied to the bones, then glued onto them. Now only the new plate's own points are new; nothing else moved (checked by comparing every point).
- **Then the new plate looked crumpled,** because each point copied the bones of just its single nearest neighbour, sometimes the cap (arm bones), sometimes the breastplate (chest bones). Fix: each point blends the bones of all plate points within 6 cm. It now bends smoothly.
- I first used `join()` for the gluing, but that helper is only defined further down the file. I glued it with Blender's join step directly instead.
- Learned: when adding a part to a model builder that uses random numbers or random sampling, compare the whole old and new model point by point. A "small" addition can quietly change everything after it.

**Checked:** green-leather renders (gap covered), close-up of the cap old vs new (no crease), studio `shoulders` mode (the dark strip beside the beard is copper now). Quick test suite run.
