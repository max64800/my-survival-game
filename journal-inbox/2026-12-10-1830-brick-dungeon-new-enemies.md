## Dec 10: Soot Moths, Forge Golems and Chain Wardens in every brick dungeon (F1318)

**What the owner asked:** the moth, the golem and the Chain Warden must be in the brick dungeons.

**What we found:** three of the four brick dungeons (Cinder Foundry, Ember Deep, Hammer Works) already had all three
since the F1305 guard swap (it reached main as c17e2b49). The fourth, the Vigil of Orrin Stonejaw, had none.

**What we did**
- Orrin's Watch (`tools/dungeons/make_orrin.py`) got 6 new enemies, next to its skeletons and Rune Callers:
  - 2 Chain Wardens: the Hall of Pillars (level 1) and the Rune Door hall (level 2).
  - 3 Soot Moths: two flying over the Hall of Echoes' spike pit, one over the Broken Bridge's chasm.
  - 1 Forge Golem: in the Antechamber, in front of the door to the Bell-Ringer boss.
- Tests: `test_orrin` (29 checks, placement rules included) and `test_dungeon_shapes` pass.

**Mistakes and hurdles**
- Hammer Works' maker once dropped 21 pieces when re-run, so before touching Orrin I re-ran its maker unchanged and
  checked the saved dungeon came out exactly the same (it did). Only then added the enemies.
- Other failing tests in this run (Halfhelm's Shield Sweep, Lampwick's lamp rack, the pack spawn, a graphics
  "material is null" warning) belong to other chats' unfinished work, not to these enemies.
- The owner said "columns"; read as "golems" (the three new forge enemies are moth, golem, Chain Warden).
