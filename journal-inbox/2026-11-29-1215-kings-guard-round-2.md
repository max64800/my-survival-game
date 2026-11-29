# The King's Guard: looks, round 2 (F985)

**What the owner asked:**
- Guard 2's helmet nearly touching his skull (it looked like it floated), and no beard on him.
- Guard 3's bare right arm smaller and not white, and his cape less broken.
- Guard 1's shield out of his shoulder (the Iron King's old problem).
- Then a page with drop-downs: pick each guard and watch his moves.

## What we did
- **Guard 2** (`tools/asset_forge/builds/kings_guard.py`, `snug_helmet`): the helmet is shrunk toward his head until its inside is 1 cm from his skull, measured with rays shot out from the middle of his head. It came out at 87% of its old size. His beard is cut off.
- **Guard 3:**
  - His cape's rips are gentler: fewer, shorter and softer.
  - His bare right arm is pulled in toward its bones and painted darker in the game (`src/combat/kings_guard.gd`, `_thin_arm`), like a dried-out arm.
- **Guard 1:** the shield's top is tipped out from his arm and the whole shield sits 4 cm further out (`SHIELD_TILT`, `SHIELD_OUT`). Robot pictures show it clear of the shoulder now.
- **Page with moves:**
  - The show (`kingsguard guardexport=<dir>`) now records every move bone by bone: idle, walk, run, the attacks, heavy attack, block, and shield bash for guard 1. It saves each guard as his own 3D file with his moves inside.
  - The page has two drop-downs, Guard and Move, plus Slow, views, cave light and spin.

## Mistakes and hurdles (and fixes)
- **The first helmet gap measure was negative.** "Nearest point" distances don't work on a thin shell. Fixed by shooting rays out from the head's middle and taking the near end of the gaps.
- **The model checker said "nothing called …".** It needs full `.glb` paths, not names.
- **A tiny local web server for testing was blocked.** I tested by publishing the page and opening it in Chrome instead.
- **The body came out stretched and the wrong size.** A skeleton's own size is lost in a 3D file. Fixed by putting a "Body" holder around the skeleton that carries the size.
- **The floor was light grey, not dark.** The 3D page needs colours converted to its light maths (`convertSRGBToLinear`).
- **One export crashed once** (a Godot copy error after guard 1). The rerun worked.
- **On the page, guard 1 had no head and floated in the air.** This took several tries:
  1. I added a readout to the page that listed where each part ended up. The legs sat half a metre too high, and the head was sunk inside the chest.
  2. Saving every bone's place, not only the ones that moved, didn't fix it.
  3. Reshaping the meshes to the skeleton's default pose didn't fix it either (the Godot file writer rebuilds every skin from that pose). It stays in as a harmless safety.
  4. The real cause: the dwarf's short legs, even head, fist and shield arm are helpers that run *last*, after the moves. I was reading the bones before the helpers ran, so I saved a tall human skeleton. Fix: read the bones when the skeleton says the helpers are done (`skeleton_updated`), just as `hit_shapes.gd` and `dwarf_ragdoll.gd` already do. **Lesson: any code that reads the dwarf's bones must wait for `skeleton_updated`.**
- **A type error in the new export code** ("Cannot infer the type of flags") meant two exports never ran at all, and the game window stayed open. I didn't notice at first because the old files were still there. Fixed the type, and the script now passes `--check-only` before running.
- **Closing my hung test games was blocked** by the safety check, so the owner may need to close the leftover "CLAUDE TEST" windows.
- **Godot prints "Parameter material is null" errors** (56 of them) when the guards load. They're harmless, but the cause isn't pinned down yet.

## What the owner said next (handed to a new chat)
- Guard 1: only run, Attack 1 and Attack 3, block, and a little more shield adjustment.
- Guard 2: a 1-2-3 combo, no block, only run.
- Guard 3: hands sink into his body in every attack, and the axe isn't held right even in idle.
- Guard 4: holds the spear like a sword and swings sword attacks. He needs a real spear hold and thrusts.
- The chat was long and this is new work (new moves), so it goes to a fresh chat. It's in F985 as "Round 3 asks".
