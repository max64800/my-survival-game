## 2026-11-30 — Iron King page v8: the axe goes over his shoulder (F981)

**What we did**
- The owner said twice that in the Axe Chop and the Axe Spin wind-up, the Iron King's hands and axe sat in the middle of his body.
- The owner picked "copy the King's Guard fix" (round 7). The axe has a guard that keeps it from passing through the dwarf's body.
  That guard counted the King's big breastplate, shoulder plates and cape as "body", so it pushed the axe into a strange spot in front of him.
  Now it counts only his own body and his helmet (`keep_skip` on the other armour pieces), and it checks 0.5 m (times his size) more of
  the long axe handle (`AXE_ROOM` → `DwarfFist.keep_room_more`). Code: `src/combat/iron_king.gd` `_dress` and `arm()`.
- Result on page v8: the axe swings over his right shoulder, behind the helmet, not across his face.
- Checks: robot `ironhits` (every blow still hits) and `test_iron_king_brain` pass. Page re-recorded and published as v8.

**Mistakes and hurdles**
- **My edit broke FEEDBACK.md's line endings.** A Python edit on Windows wrote Windows-style line ends into the whole file, so git saw
  every line as changed and the sync hit a giant conflict. Fixed by turning them back into normal line ends, byte by byte.
  Lesson: edit shared files in Python with binary mode (`rb`/`wb`), never plain text mode on Windows.
- **JOURNAL.md merge conflict:** another chat added an entry at the end at the same time as mine. Kept both entries and finished the merge.
- **Page server not ready:** the first page load right after starting the little web server failed ("connection refused"). Trying again a second later worked.
