## 2026-12-10 · F941: copper and bronze weapons rebuilt by hand (waiting for OK)

**What we did:** Built a new Blender script, `tools/asset_forge/builds/metal_weapons.py`, that makes all 7 weapons
(sword, mace, spear, shield, great axe, great maul, crossbow) from one shape each, in copper and bronze, the same way
as the plate armour. Copper is hammered with near-black edges; bronze has green edges, raised knot bands and knot
medallions. Blades are thick with a raised middle and sharp edges so nothing looks like a flat line from the side.
Sizes and grips match the old models. All 14 pass the model check. Made a 3D page showing old next to new, turning,
with a "Thin side" button and a notes box. Not in the game yet: the owner OKs it on the page first.

**Mistakes and hurdles:**
- `git pull --ff-only` refused ("multiple branches"); `git fetch` + `git merge --ff-only origin/main` worked.
- A text-replace script broke on clashing triple quotes; used the Edit tool instead.
- First renders: hammered dents read as fish scales (tile 0.22 → 0.16), files were too big (pictures to 1024,
  smaller medallion grids), and the axe blades looked like boxes (stronger crescent curve).

**Next:** owner reviews the page; fix notes, then `blender ... metal_weapons.py -- game=1` and test in game.
