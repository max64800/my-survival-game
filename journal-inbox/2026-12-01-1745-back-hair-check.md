## 2026-12-01 · Back-hair swing check follows the owner's choice (copper lines chat)

**What we did**
- The owner chose (multiple choice): keep the lively back-hair sway, fix the check. `test_braid_tufts_swing_when_moving`
  now lets the tip sway up to 20 cm when he starts or stops (measured 15.5 cm), and a new part runs him at an even speed
  for a while: there the tip must stay within 5 cm of its place (measured 1.6 cm). That second part guards the old
  "headwind" bug the 10 cm limit was meant for.

**Mistakes and hurdles**
- The first test run failed with "file not found": the Godot path was copied with a wrong grep instead of read from
  the memory note. Fixed by using the path in the note.
- Before trusting the green result, the limits were briefly set near zero to print the real numbers, so we know the
  check measures something (it does: 15.5 and 1.6 cm), then the file was put back.
