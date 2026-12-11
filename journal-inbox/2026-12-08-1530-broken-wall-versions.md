## Dec 8 — F1229: many broken-wall versions

**What we did**
- The owner saw the same broken wall over and over in Orrin's Watch (top-left bricks missing, every time). There was only one worn wall and one collapsed wall per material.
- New build script `tools/asset_forge/builds/ruin_wall_versions.py`. It builds the whole approved wall, takes away every brick or stone above a "broken top" line, knocks a few out lower down, then cuts the inner mortar sheet again to follow what's left.
- Each version is just a different broken-top line, plus a few holes.
- The owner reviewed it in rounds:
  - Brick batch: "More broken".
  - Brick + stone: "more options pls another 3".
  - Then OK'd all 8 worn versions and the 5 collapsed ones.
- In all that makes 9 worn and 6 collapsed looks per material (the old one counts as version 0): 26 new models, and all of them pass the model checks.
- In the game, `Pieces.look_at(piece, pos)` picks a version, and in ruins a left-right mirror, from the wall's spot alone. Co-op, reloads and saves all see the same wall there. Piece ids didn't change, so saves, blueprints and ruin repairs still work.
  - Ruins load every version ahead of time (ruin_tower warm-up).
  - Dungeons use the version too (DungeonBuild.placements), but no mirror, because their batched drawing can't flip a model safely.
- Each version and its mirror collides as its own broken top, so you can still jump through the gaps. Tests: `test_broken_walls_collide_as_their_broken_top` covers all of them; the new `test_broken_walls_differ_along_a_wall` checks that the looks vary along a wall.

**Mistakes and hurdles**
- `blender` isn't on the PC's PATH; I had to use the full exe path. `K.E` didn't exist (it's `HB.E`).
- **The carved band floated over broken parts.** Blender hadn't updated the positions of the parts it had just made, so my "where is this part" check read old positions. Fix: `bpy.context.view_layer.update()` before measuring.
- **Holes knocked out top-row bricks**, because "not broken" counted as a top 9 m up. Capped at the wall's real height.
- **Stone holes made big black patches.** Fewer and smaller holes for stone.
- **A hole next to a break left thin stone pillars standing alone.** Holes now keep clear of any break within 35 cm.
- **A dark "hole back" plate floated in brick v4.** A tall corner column counted as "a brick still above the gap". Now a gap only gets a dark back where the sheet really covers it.
- **The model check found 19 shimmer spots** (two surfaces in the same place):
  1. My first guess (the sheet's top touching a brick's top) fixed nothing.
  2. A debug script printed the clashing triangles: the sheet's steep drop sat right on a brick's end face.
  3. Moving the drop inside the brick helped, but bricks are rounded, so their real ends are 1–2 cm inside their outline.
  4. Final fix: every jump in the sheet is straight up and down, 2 cm inside the higher brick, and at least 6 mm from any brick's end. 26 of 26 pass.
- **The "SCRIPT" check couldn't find the version names**, because they're put together in code. The script's header now lists every name.
- **Test hurdles:**
  - Running all of test_ruin_twin_gate took over 10 minutes (slow ruin rebuilds). I stopped it and closed its 2 Godots; `fn=broken_walls` runs just the two wall tests.
  - The mirror test compared positions as decimal numbers, which never match exactly; it now compares whole centimetres.
  - Some new collapsed walls are low all along (the stump with one tooth), so the old "gap is 0.8 m lower" rule became 0.45 m. All are still low enough to jump.
- Every version saves its own copy of the same textures, as every model in the game already does. Sharing them would save graphics memory. Not done; it would be a change to the whole art pipeline.

**Left open**
- F1231: Orrin's broken floors (match a89850cb, Shield Hall's broken floors).
