## Dec 13 — F1367 dwarf too glowy, F1368 shoulder armour through the shield

**What we did**
- **F1367 (fixed):** the belt lantern's soft glow (from F1332) was far too strong. The beard shone white and the shield got lost.
  In `src/player/lantern.gd` the glow is now much softer: strength 0.85 → 0.3, shine 1.2 → 0.35. It reaches a bit further
  (2.4 → 2.8 m) and sits a bit further from him toward the camera (0.75 → 1.1 m), so the nearest parts (the beard) don't blow out.
  From behind he is still easy to see.
- **F1368, poking through (fixed):** a hammered copper bump showed through the middle of the hanging shield.
  Hiding pieces one at a time showed it was his arm plates by the elbow (part of the chest/shoulder set).
  Now the hanging shield turns 6° round its own handle, like a door on its hinge, so its elbow end moves away from his arm.
  His fist stays on the handle (`DwarfFist.shield_tilt` in `src/player/dwarf_fist.gd`).
- **F1368, plain brown shoulders (owner picked the next step):** the plain bit is not the copper cap. It is the dark
  leather undercoat, showing through a gap in front of each cap. The owner picked: a small hammered-copper plate to fill that gap (copper only).
- The dwarf studio got a `shoulders` mode: shield before/after, and a dark cave lit only by the belt glow, old vs new.

**Mistakes and hurdles**
- The first glow before/after in the real game wasn't fair: the two pictures were a moment apart and the cave's light had changed.
- Close-up cameras in the real game (glowcheck) kept ending inside walls, and moving the dwarf made him drift. One "after"
  picture was just black. Fix: did the close-ups in the dwarf studio instead, with a fake dark cave and the same glow.
- I first thought the plain shoulders were a stretched copper picture. A colour-coded studio picture showed it was the leather undercoat.
- Making the shoulder cap bigger or moving it forward made it stand 6-10 cm off his shoulder (the old "wing").
  Undid that and asked the owner instead.
- First shield fix (moving the whole board 3 cm out) worked in pictures, but pulled the handle out of his fist.
  Another chat spotted the failing test (`test_shield_worn_on_the_forearm`). Fix: turn the board round its handle instead.
  8° still left a strap loop 2.5 cm off his arm; 6° passes every check.
- My scratch folder had a helper file named `inspect.py`. It hid Python's own `inspect` module and broke picture-making. Renamed it.
- `test_dwarf.test_camera_slides_in_for_rock_and_glides_back_out` fails, but not from this work (camera work from another chat).
