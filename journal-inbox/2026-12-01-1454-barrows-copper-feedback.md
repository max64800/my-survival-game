## Dec 1: The Quiet Barrows + copper armour play-test fixes (F996-F1019)

**What we did.** The owner played The Quiet Barrows (the spear dungeon) in copper armour and sent 25 notes with
10 pictures. Fixed 24 of them in one go:
- **Traps:** every spike (trench, chest, spears) gives 1 poison stack (F1009). Bear jaws catch you from further away
  (F1010). The Hall of Bones plate now really fires darts (F1011). The trap chest opens from a normal distance, faces
  you, and its spikes hit (F1012). The boss hallway's harmless spear wall is now 3 bear jaws (F1015). Ghosts float
  through the swinging boulders (F1014). The rolling boulder's rumble fades out when it stops (F999).
- **Creatures:** the alcove spiders leap out (F1000), the spider on the dungeon roof climbs back in (F1001), and ghosts
  go straight up stairs (F1004). Boss: lower health bar (F1016), steps toward you during his combo (F1017), and his
  rune bolts curve after you a little, so walking gets hit and running dodges (F1018).
- **Looks:** the copper shine is duller (F997), the floating braid ring is gone (F1003), the brown blob is removed
  (F998), the moss bed is remade as a low moss mat with an old slab and two mushroom clumps (F1013), and the barred
  gate no longer shimmers (F1019).
- **Screen:** a hit no longer stops bandage healing (F1006). Healing (bandage or fountain) shows a green-cross circle
  with a countdown (F1007), and stun is a circle with stars instead of a bar (F1008). Aiming the crossbow with a wall
  behind you hides your dwarf instead of filling the screen with your back (F1002). The dev-menu dungeon test shows the
  dungeon's name top right (F1005) and gives a hip lantern (F996, the owner's pick: the back lantern floated).

**Mistakes and hurdles (Claude's own):**
- **The dart wall that never fired (twice).** The first spot I picked for the dart holes (west wall, z 29) was a
  doorway, so no wall piece was there and nothing got placed. When I moved it, the build stopped because a heap of earth
  was too close. I then tried 6 spots before finding one free (z 25). Second mistake: I used `trap_dart_wall.glb`,
  which is a **show-only** prop (it never fires; F587 said so in another dungeon's file). The working one is
  `trap_tripwire_wall_stone.glb`. The new test (`test_dec1_traps`) caught both.
- **My own test was broken:** it asked "which room is this?" with the dungeon plan instead of the built dungeon, and
  plan spots must be turned into world spots first (`DungeonMap.to_world`). Fixed.
- **My stair fix broke stairs.** I tilted the ghosts' "feelers" up the steps whenever you were higher up. But on the flat
  floor before a stair the tilted feelers hit the low ceiling, so ghosts thought they were blocked and never climbed.
  Fix: the way is open if EITHER the straight feelers or the tilted ones are clear, and the tilted look also needs a step
  under its end (not the open middle of a spiral stair).
- **An old bug the stair test found:** at the top of the Spiral Stair a Bearded Shade stood still for good. Its "is
  there a pit ahead?" check used 3 rays side by side, and all 3 fell through the thin seam between two floor slabs that
  ran across its path. Now 2 more rays (a hand ahead and behind), so a seam can't fool it. The old code only passed the
  test by luck: it stopped 3.18 m away and the test wanted under 3.2.
- **Another chat's work in my file:** ghost.gd also holds the Hald-tomb chat's unfinished path-finding (F910). I only
  turned my own part off and on to compare, never theirs, and I copied the file before each experiment.

**Still open:** F995 (two thin dark lines on the copper armour; the owner says they're stuck to the armour and move with
you). I checked the copper plate model: no missing bones, no weightless points. The belt's sides take shoulder bones,
which looked wrong, but the body under it does the same, so I didn't ship that guess. It needs a look in the game.
