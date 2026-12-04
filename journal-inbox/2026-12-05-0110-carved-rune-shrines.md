## Dec 5, 2026: carved rune shrines (F1122), paused

**What we did.** The owner said twice that rune shrines look bad (a plain square pit with two ladders). Claude made
a 3D page with three ideas: a grotto, a spring and a ledge, each cut into a tunnel's wall. The owner picked "mix all
3". Claude built it as cave layout 26:
- Every open shrine is now one of the three, cut into the side of a tunnel.
- Each is dressed with our own decor models: a family shrine, ancestor stones, candles, lanterns, a glowing pool for the spring.
- Nothing the cave grows can stand inside one (the placement rule).
- New tests: `tests/test_carved_shrines.gd`.

**Mistakes and hurdles.**
- The claim commit by mistake took another chat's staged `src/main.gd`. Claude undid it in the next commit.
  Lesson: commit through a separate scratch "index" (git's list of what goes in the commit) and check what is in it first.
- The browser tool couldn't open the 3D page, so Claude used a plain headless Chrome to check it.
- At first the game made **0** carved shrines. The checks only allowed one tunnel type and wanted 5 m flat pieces.
  Allowing every tunnel type (with its own width) gave 12–15 per world.
- The tunnel floor was about 1 m lower than planned (where tunnel pieces join, the cave melts them together and
  digs deeper). The shrines started too high, like a shelf you can't climb. Fix: measure the real floor before
  placing the shrine.
- The test first measured floors in 25 cm jumps, so a 0.38 m step looked like 0.53. It now measures to about 1 cm.
- One ledge on seed 7 still had a 0.61 m rise (the dwarf steps 0.5 m). The tunnel there slopes, and the ledge is 6 m
  wide. Making the stairs smaller didn't help. The real fix is to measure the floor where the ledge's stair starts.
  That fix is in, but not yet tested (the owner paused the chat here).
- Another chat had unsaved changes in the same cave file (layout 25, secret caves). Claude committed only its own
  parts by applying its changes onto the last saved version of the file.

**Left:** re-run `only=test_carved_shrines`, the old shrine tests, robot pictures, the quick suite, then the owner's play test.
