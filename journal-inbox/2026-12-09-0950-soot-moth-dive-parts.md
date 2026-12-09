## Dec 9: Soot Moth round 2: more wing bones, fluffier, a scary dive (F1305)

**What the owner asked:** more "bones" in the wings (like the bat), red eyes in the dive, antennae that bend while
flying, more fluff, and front claws that reach out at you in the dive.

**What we did**
- Each wing is now built whole, then sliced straight across in two places into 3 pieces (inner wing, middle, tip).
  The pieces hang on each other like finger joints, so the bat's "wave down the wing" code moves them for free.
  More veins too (one to every corner of the wing's outline).
- creature_kit can now hang one part on another (`part(name, hinge, parent=...)`), so the antenna tip and claw hand follow.
- Fluff: 430 tufts on the body instead of 170, plus a double ruff around the neck.
- Antennae in 2 pieces: they bob with every wing beat; in a dive they bend back like wind in the face.
- New front legs + 3-claw hands: tucked under while flying; in a dive they swing forward (claws 38 cm forward) and open.
- In a dive the eyes turn red (game already did this; the page now shows it too), and the wing tips curl down and tremble.
- Test: `test_in_a_dive_its_eyes_go_red_antennae_bend_and_claws_reach_out`. Page republished.

**Hurdles**
- The test runner's `only=` takes a file name, not a test name (that is `fn=`): two runs found 0 tests before I noticed.
- On the 3D page the "red" eyes looked orange: the page reads colours as light values, so a small green 0.08
  becomes a lot of green on screen. Used the light-value red (green 0.005) instead.
- From the front the dive legs looked like they hung down. Measured the claw positions on the page instead
  (they move 38 cm forward), then a side view showed it clearly.
- The monster test file has 4 failures (spawner, bats waking, statues, arena) from other chats' unsaved monster edits;
  none of those creatures have the new part names, so they're not from this change.
