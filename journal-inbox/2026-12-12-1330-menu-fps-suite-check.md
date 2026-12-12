## Dec 12 — F1364 follow-up: full quick test suite after the menu FPS fix

**What we did:** ran the whole quick suite (51 min) after the iron-frame batching fix.

**Result:** 1454 checks, 39 failed. None of them touch windows or menus. My two UI tests (test_menu_draw_cost, test_ui_kit) pass.
- 23 fails say `Parameter "material" is null` (creatures, ghosts, bosses, camera). The journal already has this error three
  times (cause unknown). I ran test_ghost on its own: 18/18 pass. So in the big run it leaks over from an earlier test
  and is blamed on whichever test runs next. Not from F1364. Left for later.
- The others are world/ruin/dungeon checks (ruin junk on pillar_spiral stairs, dungeon shaped rooms, landmarks, chests,
  Pell dart plate, tower plank cost, a root tree, floor levelling, beetle ragdoll). Other chats were working on ruins and
  dungeons today (F1365, F1320), so I left them alone (fixing rule: ask first).

**Hurdle:** the suite output was piped through `tail`, so nothing showed for 50 minutes; I checked the Godot process
was still using CPU before waiting longer.
