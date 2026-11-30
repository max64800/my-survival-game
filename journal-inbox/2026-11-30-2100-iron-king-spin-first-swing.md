## 2026-11-30: Iron King page v10, the Axe Spin's first swing hits (F981)

**What we did:** the owner looked at page v9 and said it was good, except "the very first axe spin doesn't actually hit the dwarf".
I asked to be sure which moment they meant: the spin's first pass in front of him. Fixed in the game and on the page (v10).

**Why it missed:** in the spin he leans his chest into the swing (`SPIN_DIP`) so the big axe comes down to a dwarf's height.
But the lean only came in fully halfway through the swing. On the first pass in front of him he had barely leaned, so the axe went
1.34 m up, just over a dwarf's head (about 1.2 m). Only the second pass, later in the circle, was low enough to hit.
**Fix:** he is now fully leaned in by 12% of the swing (`SPIN_LEAN_IN`). The first pass goes about 1.1 m up and hits.

**Hurdles (mine):**
- The owner's voice typing wrote "X bin" for "axe spin". I asked instead of guessing.
- I measured on the page first: a small script in the browser stepped through the spin frame by frame and printed how close the
  axe came to the dwarf. That showed the first pass stopping short and too high.
- The `ironhits` robot printed nothing at all for the spin. I thought it was a missing hit, but `quiet_run.py` keeps only the
  first 40 and last 80 lines of a long log, and the spin lines were in the cut middle. Running without it showed them.
- New dev helpers: `ironreach` prints where the axe tip is each Spin frame (how far out, how high, which way), and `ironhits`
  now prints how far into the blow each hit lands.

**Checks:** `ironhits` robots: every blow hits (spin at 0.13 s now); `test_iron_king_brain` passes; page v10 checked in a
browser (the dwarf goes red on the first swing).
