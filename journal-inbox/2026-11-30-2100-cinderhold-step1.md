## 2026-11-30: Cinderhold Foundry step 1 (F988): the 12th dungeon's rooms, doors, lift and slide

**What we did**
- **The whole dungeon is in the game** (the dev menu's "Dungeon 12"). It has 66 spaces (rooms, doors and stairs) on
  three levels: the docks at the bottom, the crucible level 10 m up, the crown level 20 m up. They sit round a giant
  chasm, 60 m long and 12 m wide. You climb the Ash Stair, cross the first bridge, ride the lift 10 m up to the
  gantry, cross the chain bridge and fight through the Tapping Hall to the throne. The way out is the Ash Slide: down
  14 m to a ledge over the front hall, where you jump onto a soft heap of rags.
- **The sealed front door.** It is a round door with an empty socket. In a real world it stays shut until you bring
  its item (`seal_cinderhold`, a stand-in that nothing gives out yet; the owner decides later). In the Dungeon 12 test
  world, E opens it anyway, so the owner can play it now (`DungeonKeys.request_unseal`).
- **Keys and doors.** The Crucible Captain drops the Foundry Key, the Watch Captain the Crown Key, and the throne door
  needs both. The treasury portcullis starts down and lifts when the Iron King falls. The recipe stand in the treasury
  teaches the two-handed Bronze Axe.
- **48 creatures:** King's Guards, skeletons, Rune Callers and Slag Throwers. Plus old traps
  reused: tipping braziers, bear jaws, a hidden boulder, spike-hole chests, the spiked flail, a loose stone, cracked
  walls and spikes at the bottom of the chasm.
- **Stand-ins for now:** the two captains are bigger King's Guards, the Iron King is a stand-in, and the moulds and
  the chasm simply kill you. The star traps (swinging crucible, molten moulds, dropping chain bridge) are step 2.
- The plan maker is `tools/dungeons/make_cinderhold.py` (copied from the Hammerfall one) and the checks are
  `tests/test_cinderhold.gd` (14 tests: the seal, both locks, the portcullis, every stair, the lift, what kills).

**Mistakes and hurdles**
- Claude first tried to write the whole plan script through one long terminal command. Windows refused it ("name too
  long"). Fixed by writing the file directly instead.
- The new tests found two real bugs before the owner did: (1) the seal's item didn't exist in the item list, so you
  could never pick it up or put it in the socket. Fixed: every seal item is now made next to the dungeon keys.
  (2) The top of the lift counted as "the shaft" instead of "the lift's top room", because the shaft box was listed
  first. Fixed by listing the top room first (as Emberdeep already does).
- Claude passed the wrong thing to the "is the seal open?" check in a test (a door number instead of the dungeon).
  The test runner caught it right away.
- A small slip in Claude's own commit helper: a file was saved in a way its other half could not read back. Caught
  and fixed before committing.
