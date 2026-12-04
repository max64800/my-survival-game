## 2026-12-03: Cinderhold Foundry, build step 2: the three star traps (F988)

**What we did**
- **Swinging crucibles on the First Bridge.** We reused Emberdeep's crucible model and its swing code. The bridge has
  no ceiling to hang them from, so a new iron girder runs along above it. Three crucibles hang from it, out of step,
  and swing out over the chasm on both sides. A crossbow bolt in a chain drops one.
- **Iron lids on the casting moulds.** All 40 mould squares got a lid. 22 are cracked: molten metal glows through the
  cracks from a pool under them. Stand on a cracked one and it splits with sparks and a clank, and you fall into the
  deadly mould. The plain lids and the walkway across are safe. The cracked lids reuse the "fake floor" kind that
  Hald's and Orrin's breaking floors already use.
- **Dropping chain bridge.** This is a new trap kind in MineTraps (`drop_deck`), copied from how the great press
  works. Step on the cracked plate and it creaks for 0.6 s, then the 4 m deck swings down on its hinge into the
  chasm. It hangs there 2.5 s, chains winch it back up in 3 s, then it rests 3 s: that's your moment to run across.
  A bolt or a hit sets it off from the edge. It never breaks for good. The chains are re-aimed and stretched every
  frame, so they stay hooked to the deck's corners. Co-op: the host decides, then every computer plays the same
  drop off the same clock.
- 4 new hand-built models (`builds/dungeon_cinderhold_traps.py`): cinder_girder, mould_lid, mould_lid_cracked,
  trap_chain_drop. 4 new checks in `tests/test_cinderhold.gd`.

**Mistakes and hurdles (and fixes)**
- The deck's posts and hinge pins were first built standing at the deck's bottom. In the game that would have put
  them 25 cm inside the bridge floor. They were raised to stand on the floor's top.
- The deck wasn't solid in the first test. Blender gives every model part its own middle point, and the deck's middle
  isn't its hinge. So the walk-on box sat 3 m off to the side. Fix: place the box in the whole model's measurements
  (walking up from the deck part to the model).
- A test asked "which room is this crucible in?" and got "chasm". The chasm's space covers the bridges too. The test
  now checks the bridge's x/z edges instead.
- The model checker found small gaps (chains ending 3 cm short of their rings, the hinge pins 7 cm behind the deck,
  rivets floating over the sunk lid plates). It also found two faces in the same place (a hinge bracket's bottom on
  a post's foot plate). All were fixed: chains run into the rings, pins sit on the deck's back edge, the sunk plates'
  rivets have "popped out", and the brackets sit 5 mm up. All 4 models pass now.

**Not done yet:** the push wall and the falling Ash Stair half (small extras in the decisions file). Next: step 3, the
Iron King.
