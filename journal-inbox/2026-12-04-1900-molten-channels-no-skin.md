## 2026-12-04: Emberdeep's and Hammerfall's molten channels: the same hidden rock skin removed (F988 follow-up)

**What we did**
- Cinderhold's moulds had a paper-thin sheet of rock where the pit met the room above (fixed earlier today). The same
  pattern sat in two older dungeons: Emberdeep's quench channel and Hammerfall's molten channel each touch their
  hall's floor at exactly one height. The owner said fix both. Each channel now reaches 0.5 m up into its hall, and
  each dungeon's tests measure the rock where the two meet, so it can't come back.
- The owner picked how Cinderhold's last small traps work: the push wall gets a real 3 m drop (part of the Upper Gantry
  sinks), and one half of the Ash Stair folds into a slide. Written into the decisions file.

**Mistakes and hurdles (and fixes)**
- The full test list (40 minutes) ended with 23 failures, but Claude only kept its last 25 lines, so most failure
  names were lost. The two visible ones (robot save folder, ruin stairs) had nothing to do with this work. Instead of
  another 40 minutes, Claude re-ran only the dungeon checks its changes could touch: 141 checks, all passed.
  Lesson: keep the FAIL lines (`grep FAIL`) instead of just the tail.
- Another chat's to-do commit (549cb36c) had swept up the files Claude had restored and staged, because all chats
  share one staging tray. The content was right, so nothing was lost; Claude's own commit says so.
- `git pull --rebase` refused because other chats had unsaved work in the folder. A plain merge pull worked (never stash).
- FEEDBACK.md held both this chat's F988 note and the Kingdom Door chat's unsaved F1129 note. Only the F988 line was
  committed (written straight into git's tray with a small script), so the other chat's note stays theirs to commit.
