## Dec 9: the whole Forge Golem, built stone by stone (F1305)

**What we did**
- After the owner OK'd the test fist, Claude turned the fist tricks into a reusable "stone kit"
  (`tools/asset_forge/stone_kit.py`). It cuts chunky stones with flat cuts, bakes the fine detail from a
  high copy onto a light copy, hand-paints them in code (worn edges, dark joins between stones, glowing cracks),
  and makes riveted iron bands, straps, rings and chains.
- Used the kit to build the whole golem (`tools/asset_forge/builds/monster_forge_golem.py`): body, head,
  two arms and two legs as separate moving parts, sized from the concept picture (2× dwarf height, 3.1 m).
  About 26,700 triangles, no shimmer spots.
- The old TRELLIS golem script is retired (MODEL-RULES Rule 1 now lists only two picture-to-3D exceptions).
- Owner said "good for now", asked for curved shoulder straps; those now hug the shoulder stone.
- Made a rotatable 3D page of the golem (Front / ¾ / Side / Back buttons, Spin off by default).

**Mistakes and hurdles**
- First shape: arms like towers, a small body, and a hole in the chest where the glowing core showed.
  Fix: measured the sizes off the concept, made the fist 1.3× bigger, and made stones deeper so the outer shell trims them.
- 15 shimmer spots (two stone faces in the same place: chest top on head bottom, jaw front on skull front,
  straps on stones). Fix: moved/resized stones, lifted straps 1 cm, added a bump where two straps cross.
- A maths mistake in the script (`Vector * Matrix` is not allowed in Blender 5); fixed with `Matrix @ Vector`.
- First paint was too light, had a web of light lines on every edge, and chips looked like craters.
  Fix: darker stone colours, only the sharpest edges get light, fewer and smaller chips, and a new
  "where do stones touch" pass that darkens the joins.
- Second paint: every join glowed like neon. Fix: glow only in short patches, weaker glow.
- The jaw stuck out like a snout; pulled it back.
- Shoulder straps were flat plates floating on round stones. Fix: a new `surface_strap` that shoots
  rays at the stone for each strip of the strap, so it bends with the surface.
- The 3D page host won't serve `.glb` files. Fix: the model is packed into a text script file the page unpacks.
- Model-rules test: one failure, but it belongs to another chat's unsaved ruin walls, not the golem.
