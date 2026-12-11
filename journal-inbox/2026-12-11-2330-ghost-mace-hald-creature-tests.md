## Dec 11: ghost mace jump, Hald's tomb hunt, creature tests (F1359, F1325, F1360)

Three problems Claude had noticed in the tests; the owner said "fix them" on Dec 11.

### F1359: a ghost's mace jumped at the end of its Chop swing
- **What it really was:** not the week's swing changes. Every ghost's mace popped about 1 cm at the same moments,
  while the bones stayed smooth. The hand code turns the wrist step by step until the handle lines up, and stopped
  once it was within 0.5 degrees. As the idle pose swayed, the number of steps flipped between 1 and 2, and the
  weapon jumped each time. Only ghost_c failed because its long Chop happened to catch a jump.
- **Fix:** stop at 0.02 degrees instead (`dwarf_fist.gd`). All four ghosts now pass easily.

### F1325: Hald couldn't reach the spot behind his tomb
- Two causes. (1) The "don't push the player" stop made Hald halt 3 m off on the far side of his tomb, where he
  can't swing, and wait there forever. Now he only stops early when nothing solid is between you. (2) The test
  loaded the real cave's rock around its test room. Since the world changed, that rock poked up through the room's
  east half, right where you hide, so no path existed. The test no longer loads the cave's rock.
- **Hurdle:** first I gave Hald a bigger path-finding map. It didn't help; drawing the map as text showed the rock
  in the room. Once the real cause was fixed, the bigger map wasn't needed, so I took it back out.

### F1360: creature tests
- **Bats scraped the ceiling** (game): a bat looked for rock with one line straight up its middle and missed a lump
  of the sloping ceiling beside it. Now it checks over its whole body and where it will be a moment later.
- **First cave sometimes had no bats** (game): each bat got one try at a spot; spots in rock were skipped, so the
  roost could end up empty. It now keeps trying spots until the roost is full.
- **Cave spider in the first cave** (test): that's the owner's first-fight spider (F1156); the test now allows it.
- **Bats woke at 10 m** (test): the owner set the wake-up distance to 8 m (F1173); the test now uses 6 m.
  - **My mistake:** moving the near bat put it 19 m from the "far" bat. A waking bat calls its roost-mates within
    20 m, so the far one woke too. Moved the far bat so they are over 20 m apart.
- **Dead bat's wing stuck up** (test): the new start cave is sloped 4 m from the start. The dead bat rolled on its
  side and a wing pointed up. The test now drops it on flat floor. A second slip: the bat was moved there just
  before dying and sometimes still died where it was, so now it's spawned right over the flat spot.
  (Wings on a slope is noted for the owner as a separate question, F1361.)
- **Climbing tests found no ceiling** (test): the start cave's roof is now ~17 m up; the test only looked within
  6 m for a roof 3-9 m up. It now looks up to 30 m out.
- **Spider never got off the wall** (game): in the pit test the dwarf now stands on a 48 degree slope. The spider
  climbed out, reached him, and hugged the slope for 10 s without biting, because it only let go when you were
  below it. Now a spider on a wall right beside you, level with you, steps off and bites.

### Claude's other mistakes
- Twice I put a debug print into the wrong test, because the same line appears in two tests. Fixed by restoring
  the file from a backup and inserting after the right test's name.
- A background search over the whole folder ran far too long; I stopped it and searched narrower folders.
