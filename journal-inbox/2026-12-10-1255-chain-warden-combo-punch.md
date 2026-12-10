# Chain Warden page: longer follow-through, one flowing combo, left punch (F1315)

**What we did**
- After each hit the chain now keeps swinging round until it is behind him (about 185 degrees, up from about 145).
- "Both swings" is now one move. The right-to-left swing flows straight into the left-to-right swing, with no reset to the start pose in between.
- New "Left punch (dwarf close)" button. A dwarf stand-in walks right up to him, and he jabs with his LEFT fist. The punch does little damage but throws the dwarf about 2 m back with a hop, a skid and dust puffs.

**Mistakes and hurdles**
- In the combo, the chain turned around in a single frame (it jumped from one side to the other). Fixed by letting the swing direction speed up and slow down smoothly, like a car braking instead of hitting a wall. The big direction flips dropped from 15 to 8, and the 8 left are the real turnaround.
- The fist first stopped short of the dwarf. We moved the dwarf closer twice, until a side-view screenshot showed the fist touching its face.
- `git pull` stopped because another chat has unsaved changes in FEEDBACK.md. Our commits stay local until that is sorted.

**Left for later:** the game version waits for the owner's OK. In the game, the punch would start when a player comes within about 2 m.
