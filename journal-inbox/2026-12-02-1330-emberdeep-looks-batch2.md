## Dec 2, 2026: Emberdeep looks batch 2: ember spill, door backs, copper scrap icon (F1054, F1073, F1063)

**What we did**
- **Spilled embers (F1054):** when a fire bowl tips, the coals on the floor used to be one plain heap. Now it is a burnt ash patch with a ragged edge. It has coals in 3 sizes: white-hot in the middle, orange, then dull red, then black at the edge. There are charred wood chunks glowing at their broken ends and tiny sparks all over it (`ember_spill` in `dungeon_forge_traps.py`).
- **Door backs (F1073):** the loot door had iron bands only on the front. The back now gets the same 3 bands with rivets, set between the wooden battens.
- **Copper scrap icon (F1063):** the old icon was a 3D render that looked flat next to the painted icons. ChatGPT painted 4 ideas on one sheet (`tools/art/sheets/copper_scrap_sheet_dec02.png`). The owner picked idea 1: a heap of torn copper armour with a buckle. `tools/art/cut_copper_scrap_icon.py` cuts it out. All 4 ideas are kept in `journey/icons/`.
- Model checks pass, and the Emberdeep tests pass (27 checks, 0 failed). The owner play-tested it and OK'd all three.

**Mistakes and hurdles (and fixes)**
- The first ember spill failed the "nothing floats" check. Small coals sat just above the flat ash sheet, and the glowing ends of the wood chunks sat past the log tips. Fix: the coals now poke down through the ash, the glowing ends sit half inside the logs, and the sparks stay on the patch.
- Making the ash a thick slab fixed that, but broke the low bowl. The floor patch then got bigger than the hanging bowl, so the check called the bowl "floating". Fix: a thin ash sheet again (the coals touch it because they poke through).
- Claude's script that moved the 3 done items wiped `FEEDBACK-done.md`. It opened the file for writing before reading it, which empties it first. Caught at once by the size check (947 lines gone). It was restored from git and the 3 lines were added again. Lesson: read the file first, then write it.
- A file saved to `/tmp` in Git Bash wasn't found by Windows Python (they see different `/tmp` folders). Fix: use a file in the game folder or the scratchpad.
- A search across the whole game folder took over 2 minutes. Searching only `src` and `tools` is much faster.
