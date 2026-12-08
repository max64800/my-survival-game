## Dec 8: Cinderhold play test, groups 2 and 3 (King's Guards, and how ailments look on the dwarf)

**What we did:**
- **Group 2, the King's Guards** (commit 195ef638):
  - F1205 🔁: a stunned guard now falls flat, using the player's own fall, and gets up with the player's get-up move.
  - F1278: a dying guard falls the same way, then turns to stone where he lies.
  - F1288: a dead stone guard no longer moves.
  - F1277: the pale-blue "nearly stunned" bubbles are now a golden dizzy swirl (the owner picked it).
  - F1287: the charging Captain knocks guards aside, and both Captains get the big boss bar.
  - F1289: the FPS drop is fixed (see below).
- **Group 3, the player's look:**
  - F1279: hanging icicles stuck to his bones (helmet brim, shoulders, back, arms).
  - F1294: small flames on his back, shoulders and arms instead of one fire.
  - F1300: exhausted now shows and does something. He hunches and pants (friends see it too), walks 15% slower and hits 15% weaker until stamina is back to 30%. The badge says "slower, weaker".

**Mistakes and hurdles:**
- **F1289, measure first.** The owner said "don't guess", so I built a robot that counts what each guard costs.
  - My first suspect was the guard's animation script. It cost almost nothing (0.18 ms).
  - The real cause: each guard's 51 armour pieces had 41 separate copies of the bone list (Godot calls it a "Skin"). So the game moved 4,760 bones per guard every frame, where only 430 were really different.
  - Fix: pieces with the same list now share one copy. 12 guards fighting went from about 15 ms per frame to about 3 ms.
- **The robot itself had a typo.** I used the same name twice in one script, so the robot didn't start. Renamed it.
- **Icicles took several tries** (comparing pictures each time):
  - too small, and the camera was too close;
  - buried inside his bulky armour (pushed them 1.5× further out);
  - the "Head" bone sits at his neck, so the head icicles were too low;
  - they pointed the wrong way, then some floated in the air. They were placed on the wrong body shape (the skeleton's default pose). Placing them on the shape the armour was built around fixed both.
  - A blue lump "on his helmet" was a creature far behind him, not ice.
- **The flames were too small at first.** In the pictures they were faint glows, so I made them twice as big. On the white test floor glowing fire always looks pale; in the dark cave it shows much better.
- **The exhausted slowdown had a co-op trap.** Each player's stamina is worked out on their own computer, so the host didn't know who was worn out. Now the player's game sends "I'm exhausted" (like crouching), and the host uses that for the weaker hits.
- **The hunch test read the bones at the wrong moment.** Godot's bone add-ons only bend the bones for drawing, then put them back. So the test saw a 6 mm move instead of 13 cm. Fixed by reading right after the add-on runs.
- **Not ours:** two test_dwarf checks (the camera slide and the aim) and one test_ghost check fail. They fail without my changes too.
- **Shared files:** another chat had unsaved changes in FEEDBACK.md and monster.gd. I committed only my own lines (written straight into git's list, no stash). I kept their fix for monster.gd's bad merge.
