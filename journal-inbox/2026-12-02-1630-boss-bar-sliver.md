## Dec 2 — F1041 (4th look): the boss bar sliver after a kill

The owner asked to fix the sliver of health that stays in the boss bar after the kill (said 3 times).

**What we did**
- Built a test that spawns the real Forge Foreman and Bell-Ringer, hits them to death through the normal damage code,
  with a real boss bar and a camera, and watched the bar frame by frame. Both times the bar hid the moment the boss died.
  So the sliver still didn't show up in a test.
- Found a real bug on the way: the Dec 2 change that added the "BOSS_BAR sliver" log line moved the bar's repaint
  (`queue_redraw`) into the "hidden" branch. A shown bar then kept the picture it had when it first appeared.
  Fixed: it repaints every frame it shows.
- Made the bar safe on every side: when its boss dies it wipes its old health (`BossBar._clear`), and an empty bar
  (health 0) is never shown. Two new checks in `test_the_boss_bar_follows_its_boss`.
- Waiting for the owner's test: kill a boss and watch the bar.

**Mistakes and hurdles**
- The first test showed nothing because a bar with no camera never finds a boss; the second one told it which boss to
  follow, the third gave it a camera like the real game.
- Reading the owner's play log for the "BOSS_BAR sliver" line was blocked by a safety check (the recordings folder),
  so the hunt went by code and tests only.
- Note from the open-world chat (Dec 2): it pulled the Mac's F1097 loading screen from GitHub into this folder and pushed
  it (src/ui/hud.gd now uses LoadingScreen, `_loading_bar` is gone; src/main.gd; new src/ui/loading_screen.gd;
  JOURNAL.md), kept other chats' unsaved edits (hud.gd F1103, game_authority.gd F1110), and added F1113-F1127
  (F1114, F1116, F1117, F1126 done).
