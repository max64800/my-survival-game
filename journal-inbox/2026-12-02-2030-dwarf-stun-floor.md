## Dec 2: dwarf stun round 3, he floated (F1133)

**What the owner said** (screenshot from the 3D page): "Now he's floating a little bit above the ground. He can sink in
a little bit, but not too much."

**What was wrong:** round 2's floor check lifted him until his *lowest* bit of skin touched the floor. Lying on his back,
that lowest bit was his long hair at the back of his head, which hung 13 cm below his body. So the whole dwarf hovered
to keep a lock of hair out of the floor.

**Fix:** soft bits (hair, braids, beard, cloth) now squash on the floor and no longer count (`BodyFloor.SOFT`), and his
firm body may sink 4 cm in (`DwarfModel.FLOOR_GAP` = -0.04). He now lies about 15 cm lower. The test checks both ways:
he never sinks more than 9 cm, and he never floats. The 3D page was rebuilt and checked in the browser.

**Hurdles:** I measured every bone first instead of guessing (lesson from round 1), which found the hair in one run.
A few of my file edits didn't apply the first time, because the files use Windows line endings; redone.
