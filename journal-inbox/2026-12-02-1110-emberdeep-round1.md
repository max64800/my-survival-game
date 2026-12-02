## Dec 2 — Emberdeep Forge, 1st round of play-test fixes (F1052-F1074)

The owner played dungeon 10, Emberdeep Forge, and sent 23 notes with 10 pictures. This chat fixed the creatures, the
layout and how the traps behave. The new looks (lava, anvil model, copper scrap picture, door bands, slag rocks, ember
detail, the Molten Pour effect) go to a second chat.

**What we did**
- F1052: beaten King's Guards now topple over backwards and turn to stone (`Statue.from_guard`). You mine the stone
  for their copper scrap.
- F1057, F1064, F1071: King's Guards are much stronger (about 1.7x health, more armour, a 200 stagger bar, 30% harder
  hits). The sword guard swings slower. Forge Guards got a 300 stagger bar.
- F1066, F1074: the Foreman no longer lies down after his Molten Pour, and mining him gives copper bars and coal.
- F1054: the fire bowls tip in 0.2 s, swing back up after spilling, spread their embers 1.5x wider, and the embers
  stay hot while you are in the dungeon.
- F1056: the Bellows Walk is one square wide now, with 5 fast pistons along the whole wall. The slag burns 25.
- F1058: the rolling anvil rolls on past the door to the far end of the Hall of Anvils.
- F1059: 4 crucibles swing over the bridge. F1068: the Hammer Row anvils hang left, right, left.
- F1069: iron spikes stand in the molten channel, and a weapon hit knocks the plank bridge down.
- F1053, F1055, F1062, F1067: the floating chest is on the floor, the grey slab is brick, one guard is gone from the
  Furnace Gallery, and the tunnel chest has poison spikes.
- F1061: new `SlagEmbers`. Every slag lump leaves a glowing patch for 12 s. Stand in it and you burn once a second.
  Like the bolts, each computer checks only its own dwarf (co-op safe).
- F1070: the boss room's two Forge Guards were jammed in corners (one against the furnace). They now stand in the
  open, and a test checks 2.2 m of room round every big skeleton.
- F1072: no bug found. The left door is the treasury's locked door, and the Foreman carries its key. Its sign now
  says who has the key. Waiting for the owner's test.

**Mistakes and hurdles**
- The Bellows Walk can't simply be made narrower: the dungeon builder demands 4 m wide doorways. Fix: the push walls
  stand one square in, and the strip behind them is walled off.
- My first "embers stay hot" check broke because "forever" (INF) minus a number is still forever. A separate
  "burn from" time fixed it.
- The King's Guard wake-up test failed because another chat (Orrin) made skeletons get up faster. In the test the
  guard then gave up chasing. I made the test shorter, not the game.
- Moving decor off the anvil's new path put a blade-on-anvil on a walk line. The builder's own check caught it, and
  I moved it again.
- Two old tests still expected the grey flagstone and a crucible at x 37. I updated them to the new layout.
- test_pell's dart plate test fails, but none of my changes touch that trap. It is likely from another chat's
  uncommitted work, so I left it for them.
- Other chats (Orrin, Hammerfall) had changes in the same files, so I committed only my own parts.
