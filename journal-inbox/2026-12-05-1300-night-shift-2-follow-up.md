## 2026-12-05: night shift 2 follow-up (F1147, F1149, F442, F791, F744, F1150, old tests)

**What we did**
- F1147: a friend who rejoins now comes back with the health, food and drink they left with. Each friend's computer
  sends its vitals to the host every 5 s; the host's save keeps them and hands them back on rejoin.
  The join/leave robot (4 rounds) checks it: rejoined at 37% health, not 100%. NETSTRESS PASS.
- F1149: the owner chose (a). The host leaving still ends the game, but everyone is saved first, now with real vitals.
- F442: dungeon chests give about half the gold. Bandages became a rare extra (Mossgate Hold: ~45 gold instead of ~88,
  2-3 bandages instead of ~12).
- F791: ledge help. If a jump falls up to 0.5 m short of a ledge and you push into it, the dwarf is pulled up onto it.
  New test `test_ledge_help`: it fails without the change and passes with it. A 2.8 m wall is still not climbed.
- F744: coyote time and the jump buffer were already in the game (since Nov 14). Crossed off.
- F1150: the keep-clear checks were updated to today's caves (more kept-clear ground, 102 boulders). All 12 pass.
- Old tests:
  - item weights for the King's pages and the Keeper's Heartstone;
  - the shield-hand check now measures the finger bend itself (the standing pose already curls the fingers ~77°,
    so the old fingertip-distance check moved only 3%);
  - the outpost chest spot.
- **Real bug found by the outpost test:**
  - What went wrong: the Rebuilding Chest looked for the floor with the *planned* cave shape. A ruin dug into solid rock
    has no planned floor in front of its door, so every chest spot was rejected. The chest then fell back to the
    middle of the gate path.
  - The fix: it now reads the real, dug rock (`RuinTower._add_rebuild_chest`).
  - The test now loads the rock in front of the gate first, because the test world has no camera.

**Mistakes and hurdles**
- `git pull` hung in the background for minutes (a stuck fetch). The remote was fine (`git ls-remote` answered), so
  I killed the stuck pull and pulled again.
- Some test failures only showed up when tests ran together, or while another test run was using the Mac:
  - test_dungeon_keys "material is null";
  - test_dwarf "floor got built around spawn".

  They pass alone, so they are not from these changes.
- Loading rock for *both* outpost tests made the stone rebuild time out ("Clearing rock…"). Only the wood test loads
  it now.
- test_dwarf "camera slides in for rock" and test_ghost "mace eases back" (ghost_c) still fail. Both fail without
  today's changes too. The ghost check times frames with the real clock, so it is likely flaky on a busy computer.
- F1134 (Pillar Spiral stairs) is waiting for the owner's pick (a or b).
- The ruin test run after the chest fix also showed these failures (each also fails without the fix, or has nothing to do with it):
  test_ruin_tower "chest stands in open air" (fails without the fix too), test_ruin_junk (Pillar Spiral washbasin
  not on a floor), test_ruin_spire "same spot every time", test_tower_rebuild_play 190 ms step (busy Mac).
