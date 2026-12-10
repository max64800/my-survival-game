# Dec 10: the new Soot Moth goes into the game (F1317)

**What the owner said:** "Okay, this looks great, implement it in the game."

**What we did**
- Every Soot Moth now wears the new v1 model. The game picks a model by counting the files soot_moth_v0, v1 and so on,
  so half the moths would have kept the old one. A new list, NEWEST_ONLY, now makes the moth always use its newest version.
  The old file stays on disk, unused.
- Wings: the new model has 5 joints after each wing root. Each one beats a little later and a little further than the
  one before, so the beat rolls out to the tip like a wave, the same as on the 3D page. In the dive warning, the joints curl
  only a little each, because 5 small curls add up.
- Embers: a stream of glowing embers comes off the back edge of each wing while it flies. They stay in the air where they
  fell, so they hang behind it as a trail, fade from yellow-orange to red, and float up a little. They stop when it sleeps.
- The claws already reached forward in the dive, and the dive already burns and poisons (done in round 2).
- Tests: the moth check now looks for the new model, 10 wing joints, 2 ember trails that run while it flies, and a wing tip
  that really moves. The moth and bat tests all pass (the bat uses the same wing code).

**Mistakes and hurdles**
- An old check still expected the old wing (4 extra pieces), so it failed until I changed it to 10.
- I wanted to look at it in the game engine, but the PC's memory was at 91%. The rule is no new game above 85%, so I
  skipped the picture. The owner sees it in their own play test.
