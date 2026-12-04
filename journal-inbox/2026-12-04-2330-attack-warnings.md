## 2026-12-04 — Every enemy attack warns you first (F743), F792 crossed off

**What we did**
- F743 (research rule: every enemy attack warns at least about a third of a second, heavy hits longer). We wrote it down
  as one rule next to the creature list (`Monsters.MIN_TELL` 0.5 s for a first blow, `FOLLOW_TELL` 0.34 s for a combo's
  later blows, `HEAVY_TELL` 0.75 s for blows of 20+ damage) and a new check, `tests/test_attack_warnings.gd`, that walks
  every attack of every creature (combo follow-ups too), the bat's dive, the spider's drop and the Iron King's combos.
- What it found: every attack already followed the rule except one. A bat diving from its closest distance (3 m) warned
  only 0.42 s. It now glides 0.36 s (was 0.25 s) along its line before shooting, so even the closest dive warns 0.51 s.
- F792 (a sound when an enemy notices you) had been built on Nov 26 (sound rounds 6+7) but was still on the to-do list.
  Crossed off.

**Mistakes and hurdles**
- The first claim commit failed: Claude wrote a temp file to `/tmp`, which Python and git read as two different folders
  on Windows. Nothing was broken (the shared staging area was never touched). Fixed by using the chat's scratchpad folder.
- `monster.gd` and `FEEDBACK.md` held another chat's unsaved changes, so Claude committed only its own lines through a
  private index again (HEAD + its edit).
- A one-line guess ("the warnings look fine") would have missed the bat: it isn't in the creature list as a number, its
  warning is worked out from how far it flies. Measuring the shortest case found it.
