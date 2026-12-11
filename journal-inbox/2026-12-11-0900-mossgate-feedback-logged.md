## Dec 11: Mossgate Hold play-test feedback logged (F1327-F1337)

**What we did:** wrote the owner's Mossgate Hold notes into FEEDBACK.md. Three came back after being marked fixed:
F1327 (spike pit leaves 1 HP, was F1222), F1328 (the "zing", was F1198), F1329 (too much rock falling, was F1230).
New: F1330 red glow on some enemies (unsure), F1331 no more beetle wall climbing (undoes the beetle part of F474),
F1332 the lantern doesn't light the sword nicely, F1333 swords still the old models, F1334 beetles dazed twice as long
after a charge, F1335 a hit sound when a beetle bumps you, F1336 a page with every fight sound to pick from,
F1337 don't record dungeon test runs started from the dev menu. The fixes go to new chats.

**Mistakes and hurdles**
- `git pull` was blocked: other chats have unsaved work in FEEDBACK.md, monsters.gd, dungeon_build.gd, mine_traps.gd
  and ruin_tower.gd. Fix: made the FEEDBACK commit in a separate clean copy of the latest version (git worktree) and
  pushed from there, so nobody's unsaved work was touched.
- In the merge before that (Dec 10), my FEEDBACK.md unstage dropped the other chats' pulled lines from the merge
  commit; caught it and put them back with a follow-up commit.
