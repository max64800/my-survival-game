## Nov 29: F795, the game skips drawing caves hidden behind rock (occlusion culling)

**What we did**
- The graphics card used to draw every cave, plant and creature in view, even ones behind solid rock walls.
  Now there are invisible "blocker boxes" deep inside the rock. Godot doesn't draw what hides behind them.
  Think of cardboard boxes inside the walls: the painter skips what the boxes cover.
- How it works (`src/world/rock_occluders.gd`): a helper thread cuts the world into 4 m cells and marks the cells
  that may hold air. A cell is "deep" when it and all 26 cells around it are solid. Deep cells are merged into
  big boxes, one batch per 32 m patch.
- Safety: the camera can slip up to 8 m into rock behind the dwarf. So no box is ever within 14 m of the camera.
  When you dig, the cells next to the hole stop being deep, and that patch's boxes are hidden straight away and rebuilt.
- Owner picked: build the blocker boxes, safe distance (the "12 m" choice).
- Speed check at a ruin, 2 rounds (three other chats' games were running, so the absolute numbers are slow):
  culling on 31 / 34 ms a frame, off 39 / 45 ms. That's about 20-25% less work for the graphics card.
  Things drawn went from 3,150 to 2,120, and draw calls from 2,330 to 1,550.
- 3 tests (`tests/test_rock_occluders.gd`): boxes sit only in solid rock, there is no box near the camera
  (also right after it moves), and digging takes the boxes away.
- A deep research report on how big games stay fast (7 Days to Die, Conan Exiles, Valheim, Enshrouded,
  Cyberpunk, GTA, Horizon, RDR2): `docs/research/reports/Big game optimization lessons.md`.

**Mistakes and hurdles**
- Claude's claim command hung: `cat > file` was waiting for keyboard input. Stopped it and redid the claim without it.
- "RockOccluders not declared": Godot hadn't registered the new class name yet. Fixed by running an import first.
- First design (no box within 12 m of any cave) hid only 3% of things, because most walls between caves are thinner
  than that. Fixed: boxes now go up to one cell from the air, and only the camera keeps a 14 m bubble.
- A test hung for 25 minutes: the rebuild loop never crossed patches off its list. Fixed.
- When the camera moved, re-placing the nearby boxes took 13 ms in one frame (a small stutter). Fixed: it's now
  spread over frames, with a safety check that hides any patch whose box comes within 10 m of the camera.
- `git pull` failed because other chats have changes they haven't saved yet. We didn't use stash (owner rule).
  We committed with a private index instead (only this chat's lines).

**Left:** the owner's play test (walk past cave walls and dig a lot: nothing may pop in or vanish).
