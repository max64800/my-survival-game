## Dec 2 — Checked that every Emberdeep Forge (dungeon 10) note from today really made it into the game

The owner found that a lot of the Hammerfall (dungeon 11) notes had not really been done, so they asked for a check of
all 23 Emberdeep notes from today's play test (F1052-F1074).

**What we did**
- Read each note's "done" line, then looked at the real code change behind it (commit 7a545c80 for the behaviour,
  9c32a9ef and 40db13de for the looks), not just the feedback list.
- Checked that no later chat undid anything: no commit after them touches make_emberdeep.py or the Emberdeep blueprint,
  the King's Guard numbers are still the strong ones (the Hammerfall chat only slowed the spear and mace guards further),
  the Foreman's pour has no lie-down (daze 0), and the slag embers are hooked into the thrown slag.
- Ran test_emberdeep (27 checks), test_kings_guard (8) and test_rune_bolt (8): all passed.
- Result: 21 notes done and proven. F1072 (the locked door) was no bug; its sign now names who has the key, so it waits
  for the owner's test. F1041 (a sliver left in the boss bar after the kill) is still open: 3rd time it came back.

**Mistakes and hurdles**
- `git pull` was blocked by another chat's unsaved change in mine_traps.gd. We didn't stash it (that would hide their
  work); we used `git fetch` and read the newest copy of the feedback lists straight from origin/main instead.
