## 2026-12-09 — Forge Golem round 3: hand-built again, scored 1/10 (F1305)

**What we did**
- The owner called the part-by-part TRELLIS golem "really bad": the head became a knight's helmet, the gauntlets
  red barrels, no upper arms, the pauldrons stood up like wings. Cause: each ChatGPT part sheet drifted away from
  the concept, and TRELLIS copied the wrong pictures faithfully.
- The owner chose "do it in Blender". New `tools/asset_forge/builds/monster_forge_golem.py`: each body part is a
  solid stone lump cut into fitted chunks (Voronoi cells) with thin cracks, a dark core with glowing patches, and
  iron straps laid along the stone. New paint: `tools/asset_forge/golem_stone_tex.py` (golemstone / golemrust).
- The owner scored it 1/10: "back to square one".

**Mistakes and hurdles**
- Claude went back to a method that had already gone in circles (the Dec 9 lesson said: change the method
  instead of tweaking). The cut-chunk lumps read as stacked eggs and soccer balls, the straps as flat bands,
  the fists as boxes. Simple shapes made by script can't reach a painted concept like this one.
- The first straps stood out like fins, because they followed the curved stone under them. Fixed by facing
  them straight out from their arc's centre.
- `ck.reset()` after making the materials deleted them ("StructRNA of type Material has been removed").
  Fixed by resetting first.
- Pinched "poked" faces made the stones look crumpled, so they were removed again.

**Next**
- The owner picks the next method. Claude suggested: the whole-golem TRELLIS shape (round 1 had the best shape)
  with the concept picture itself projected onto it as paint (front, side and back views), so every crack,
  rivet and chain detail comes straight from the picture.
