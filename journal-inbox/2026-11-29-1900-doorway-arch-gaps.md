# Building fixes: the stone doorway's arch gaps (F814)

**What the owner asked:** a group of building fixes, in order: F839 (stairs not lining up), F840 (green stair
preview filled underneath), F837 (no 20 m Workbench rule), F814 (small gaps where the round doorway's arch meets the wall).

## What we did
- **Checked first:** F837, F839 and F840 were already built on Nov 24 by another chat. They are waiting for the
  owner's play test, so nothing more to do there. Only F814 was really open. Claimed it in `FEEDBACK.md`.
- **Found the cause of F814** with close-up pictures of the Stonehold doorway (bright pink sheet behind it, so any
  hole shows pink). Two problems:
  1. The stones cut to the round opening had dozens of extra points along their straight sides (the cutting helper
     tests each side 24 times and kept every point). When the chisel edge shrinks the stone's front face, the points
     near each corner crossed over each other, so the front face **folded over itself**. The game draws a folded
     face badly: dark lines and slits across the stones next to the arch.
  2. The dark sheet behind the stones stopped 4 cm short of the opening, so **light came through** between the
     wedge stones of the arch.
- **Fixes** (`tools/asset_forge/builds/stonehold_v2.py`):
  - `_cut_by_circle` now drops the in-between points on straight sides (the brick doorway script already did this).
  - `prism` checks its front face with the new `_folds`; a thin sliver gets a smaller chisel edge, and a stone with
    a side only millimetres long (beside the keystone) gets plain straight edges.
  - The dark sheet now reaches 8 mm from the opening (doorway and the big gateway).
- Rebuilt `doorway__cut_stone.glb` and `gateway__cut_stone.glb`. Bonus: the doorway went from 10,220 to 2,412
  triangles (lighter for the game).
- **New test** `tests/test_arch_gaps.gd`: shines thousands of straight rays through the wall all round each arch;
  every one must hit stone. It found 58 holes in the old doorway and 42 in the old gateway, and 0 in the new ones.

## Mistakes and hurdles (and fixes)
- **`git pull` was blocked** by other chats' unsaved files. Claimed the item with a commit built in a temporary
  git index (only my one line), so nobody else's work was touched.
- **My first claim commit failed:** another chat committed in the same second. Simply retried.
- **My first close-up picture was useless:** the pink sky also tinted the stones, so holes and shading looked the
  same. Fixed with a grey sky and a glowing pink sheet only behind the wall.
- **The first fold fix left 2 stones still folded:** slivers above the arch thinner than two chisel edges. Even a
  tiny chisel edge folded there, because one side is only 4 mm long. Those two now get straight edges.
- The owner's screenshot for F814 wasn't saved anywhere, so I had to find the slits myself from pictures.
