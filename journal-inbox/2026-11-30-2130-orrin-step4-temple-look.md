## Nov 30: Dungeon 9 (Vigil of Orrin Stonejaw) step 4, the temple look (F980)

**What we did**
- 5 new hand-built models (`tools/asset_forge/builds/dungeon_orrin.py`):
  - a stone **rune band** whose carved runes glow amber
  - an iron-armed **wall bell**
  - a **peg rail with two old robes** (one with its hood down) and a cord
  - a puddle of **lit candles**
  - a ring of carved stones laid flat in the floor: the **rune circle**
- They're placed by hand in `make_orrin.py`, new section 4d, after the junk:
  - 16 rune bands high on the old halls' walls, 6 wall bells, 2 robe rails, 6 candle groups (each with its own light), 2 rune circles.
  - Junk under them is removed.
  - The rune bands, candles and circles don't block you (DungeonBuild NO_BODY).
- Own looks for the temple's monsters (`kaykit_miners.py`):
  - **Rune Caller:** red robe, the skeleton's own hood kept up, a tall rune staff with a glowing amber stone in an iron claw.
  - **Rune Elder:** deep red robe, a tall pointed cap with a glowing rune on the front.
  - **Bell-Ringer:** dull bronze armour, a bronze helm with a bell's loop on top, a great bronze bell hammer.
- New test: `test_the_temple_look` in `tests/test_orrin.gd`.

**Mistakes and hurdles (including Claude's)**
- A bash "heredoc" (a way to paste a block of text into a command) broke on quote marks. Fix: write the edit scripts as small files and run those.
- The rune circle crashed Blender with "Material has been removed". The paint helper keeps a memory of paints, and that memory outlived the scene reset between models. Fix: clear that memory before each model.
- Claude tried to run the model checker with plain Python. It needs Blender's own Python (it uses Blender's mesh tools). Fix: run it inside Blender.
- Two shimmer failures (two surfaces in the same place flicker):
  - The rune band's body touched its top and bottom lips. Fix: a shorter body, hidden inside the lips.
  - The two robes' sleeves overlapped. Fix: hang the second robe on the far peg.
- Render round 1: the robes looked like wooden planks and the candle wax pool was too big. Round 2 rebuilt the robes (sloped shoulders, sleeves, folds, a hood, real cloth paint) and shrank the pool.
- Placing them, the placement check caught a robe rail touching furniture, then too close to a chest. A candle group was too close to the Antechamber chest. Fix: moved each to another wall or corner.
