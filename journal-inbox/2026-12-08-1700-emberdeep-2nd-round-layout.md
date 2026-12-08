## Dec 8: Ember Deep 2nd round play test, part 1 (layout, traps, lift)

**What we did:** the owner's 2nd Ember Deep play test gave 22 items (F1235-F1256). This part did the dungeon ones:
- More small skeletons: 8 in the dormitory by the hidden door, 6 on the piston walk, 7 at the bridge's end, a Lost Miner and 3 more at the Great Door, 5 in the anvil ramp's side nooks.
- Pistons wait 0.45 s between pushes, so you can run through.
- No more dead end: a new rubble way leads from the dart-wall tunnel on to the Deep Stair's landing (a loop).
- The rolling anvil lost its tracks, and the swinging crucibles lost their floor strips and swing faster (3.6 s).
- The study near the boss has no door at all (owner's pick).
- The lift out sets off 0.4 s after you step on, and the ride takes 6.5 s.

**Hurdles:**
- The blueprint file is `emberdeep_forge.json`, not `emberdeep.json`.
- 2 old tests still expected the fast pistons and the secret study lever. They were changed to the owner's new choices.
- Other chats had unsaved changes in the same code files, so a small script staged only this chat's parts. The first try failed because Windows changed the line endings; writing the patch as raw bytes fixed it.
- The Hammerfall boss tests (rings, rolling gear) fail with other chats' unsaved combat changes. This chat didn't touch those, so they were left for those chats.

**Left:** the King's Guard combat items (F1235-F1237, F1242-F1245), the slag that follows its thrower (F1250), the Foreman's lava and blocks (F1251-F1253), and the lantern after the boss (F1255).
