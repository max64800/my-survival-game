## Dec 6 — F1171: the rebuilt tower's doorway goes back in the middle

**What happened:** in Episode 1 the owner deleted the doorway of the tower they had just rebuilt. Putting it back, it
only fitted a bit to the left or right of the gap, never in the middle where it was.

**Why:** the building hammer snaps every piece to a grid of 1 m squares, like lines on graph paper that run through
the whole world. Pieces you build by hand all sit on those lines. A rebuilt ruin doesn't: it stands exactly where the
ruin was found, for example 20.43 m along. So the hammer could offer 20 or 21, never 20.43.

**What we did:**
- Found the moment in the edited Episode 1 (10:37, "I accidentally deleted a wall") through the video's transcript
  (the written-out speech), then looked at one sheet of 12 small frames instead of the whole video.
- `Pieces.snap` (src/build/pieces.gd): when you aim at a built piece, the hammer now snaps to *that piece's* grid
  (new `Pieces.grid_offset`). For hand-built pieces that's the same grid as before, so nothing else changes.
- New test `tests/test_rebuilt_door.gd`: builds the Stone Watchtower at an untidy spot (also turned), removes its
  doorway, aims a little left, middle and right: the doorway must land back where it was and fit. A second check
  makes sure hand-built walls still snap to the same spots.

**Mistakes and hurdles:**
- The raw 30-minute video doesn't match the edited video's times. Using the edited video's transcript found the spot
  in one search.
- The first frame grab failed: the wrong video was picked (a Short), and the picture tool needed a colour setting
  (`format=yuvj420p`) to save a JPG.
- To be sure the test really catches the bug, Claude switched the fix off for one run: the test failed with exactly
  the owner's problem (20.0 or 21.0 instead of 20.43), then passed with the fix back on.
