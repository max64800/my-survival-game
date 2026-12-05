# Dec 5: rune shrines (F1122) re-checked

**What we did:** the rune shrine chat had paused with one fix not yet tested (a ledge shrine on seed 7 had a 0.61 m step where the tunnel slopes; the ledge now measures its floor at the foot of its stairs). Ran `test_carved_shrines` on the Mac: all 3 checks pass. F1122 marked built, waiting for the owner's play test.

**Hurdles:** the shrine check is slow (about 9 minutes, it grows whole worlds). Another chat was running Godot tests at the same time, so the full quick suite was not run here to keep the Mac free; it should run on the PC or at the next quiet moment.
