## 2026-12-11 — F988 step 5: Cinder Foundry's still-burning royal look (Mac)

**What we did**
- Owner chose (multiple choice): the niche statues show **the Iron King** (King's Guards are retired, F1305).
- Walls: worn bricks went from 1 in 5 to **1 in 8** (proud, mostly whole brick).
- **Molten channel:** glowing molten metal runs the whole chasm floor (60 m, 4 m wide) under the spikes, with 4 lights.
- **Two King niches:** the Iron King in stone (Ore Dock north wall, Smelter Row south wall), a brick column each side,
  his red banner over his head, a burning brazier by each column (`king_niche` in `make_cinderhold.py`).
- **Banners:** six more of the King's faded-red banners (Casting Floor, Far Landing, Tapping Hall before the throne door).
- **Lit smelters:** 4 crucible furnaces with real fire (Smelter Row, Casting Floor); 2 more braziers on the Far Landing.
- **Foundry things:** ingot cart + ingot stack (Ore Dock), mould board + crucible shelf (Pattern Store), ingot mould row
  (Tapping Hall); broken crucible moulds added to the junk on both sides of the chasm.
- Robot: `cindercheck lookonly` takes pictures of the new things. Test `test_cinderhold` now counts the chasm's channel.

**Mistakes and hurdles**
- My first props stood 0.25 m low (pieces use the floor line, props the floor boards' top). Fixed.
- Decor check caught furnaces under banners and a mould board touching the chest. Moved them.
- The test counted every molten pool as "under a cracked lid" (82 vs 22). It now counts only the moulds' pools.
- Banner style 2 turned out dark blue, not the King's red: switched every new banner to style 1.
- My first "wait until Godot is free" loop matched its own command line, so it would never end. Fixed the pattern.
- Godot isn't on the Mac's PATH: tests need `GODOT=~/Applications/Godot.app/Contents/MacOS/Godot`.
- Second picture round: the dwarf got knocked down and the camera dropped, so the pictures were messy. Stopped at the
  2-round limit; the chasm channel's glow is not yet seen in a picture (owner's play test).
