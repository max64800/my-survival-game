## Dec 2, 2026: Open-world play test notes (F1113-F1127) + 4 quick fixes

**What we did**
- Logged the owner's 10-picture open-world play test as F1113-F1127. F1113 is a 🔁 of F261/F329 (rock no longer
  crumbles like Conan Exiles), and F417 (low FPS) was said again (13 FPS flying).
- Found what the "thing on the ground" (picture 1) was: a breadcrumb (F752/F987), the crystal in a rune ring whose
  arrow points along the old path. The owner chose to remove all breadcrumbs.
- Owner's answers: a hand-drawn parchment map for F1127; for F1115 the dwarf's fall looks stiff and goes the wrong way.
- Fixed: F1114 (the place card shows only the name, no "Ruin found" line), F1116 (standing in any room of a
  dungeon now finds it, not only walking past the fire bowl by its door), F1117 (breadcrumbs no longer built; the
  cave still plans their spots so nothing else in old worlds moves), F1126 (no beetle nest egg dish; the beetles stay).
- Pulled the Mac's loading screen update (F1097) at the owner's request and told the other chats.

**Mistakes and hurdles**
- `git pull` was blocked: another chat had unsaved edits in hud.gd, and the Mac changed hud.gd too. They touched
  different lines, so Claude saved that chat's edit as a patch, pulled, and put it straight back (no `git stash`).
- First push of the feedback list went through a side copy (git worktree) because of that same block. Later this
  made FEEDBACK.md clash with itself in the merge; kept the newer local side.
- JOURNAL.md clashed too (both computers added an entry at the end); kept both.
- game_authority.gd had another chat's unsaved F1110 lines. Claude committed only its own 2 lines by building the
  staged copy by hand (git hash-object + update-index), so their unfinished work wasn't committed for them.
- The new dungeon test takes 74 s (it makes a whole world), so the quick suite may skip it next time.
