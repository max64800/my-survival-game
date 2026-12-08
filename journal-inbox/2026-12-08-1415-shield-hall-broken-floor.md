## 2026-12-08: Shield Hall's fake floors look half gone (F1223)

**What we did**
- The owner said the collapsing floors were too hard to spot: "I barely noticed, there's like 1 stone missing."
  Claude asked which look to go for; the owner picked **"half gone, rubble"**.
- New model `floor_broken_flagstone` (in `tools/asset_forge/builds/dungeon_orrin.py`). It is Orrin's crumbling
  stone floor with three new settings: how many stones fall out (`extra`), whether holes may sit side by side
  (`spread`), and heaps of broken stone on top (`heaps`). The new floor loses 10 of its 19 stones, has bigger
  see-through holes (`lip` 2.5 cm instead of 6 cm) and 5 rubble heaps. Orrin's own floor is unchanged (same
  default settings).
- It is saved in 9 chunks, so the game already knows how to break it up piece by piece.
- All 6 fake floors in Shield Hall use it now. The Kitchens' secret loose stone stays the old model.
- Game: added to the collision table, the "floor" trap list and the "cracks like stone" list in `dungeon_build.gd`.
- Test `test_the_reused_traps` now expects 1 loose stone and 6 broken floors. Shield Hall (17), model rules (9)
  and Orrin (29) tests pass.

**Mistakes and hurdles**
- Round 1 looked barely different. Claude printed the numbers: 10 of 19 stones *were* gone. Two reasons it didn't
  show: the preview had a grey background (no dark pit), and a 6 cm strip of dark stone bed round each hole ate
  half of it. Fix: a render over a black pit (like the game) and a thinner strip.
- A debug print read a stone after it had been deleted (Blender "StructRNA removed" error). Fixed by printing
  the saved hole sizes instead.
- Another chat had FEEDBACK.md staged in the shared git index, and also had changes in `dungeon_build.gd`.
  Claude committed through a private index with only its own lines, then synced the shared index.
