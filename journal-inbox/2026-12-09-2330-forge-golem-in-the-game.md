## Dec 9 — The Forge Golem walks into Ember Deep (F1305)

**What we did.** The owner OK'd the Forge Golem's look and moves on the 3D page and asked for him in the game.

- **His moves in the game.** A new move player, `GolemRig`, copies the page's moves pose for pose: the heavy walk with
  knees, the slow breathing, both haymakers and the Two-Fist Slam. He has no skeleton (his stone parts turn on their own
  hinges), so the rig turns the parts itself every frame. It also keeps his feet on the floor and sinks him in the slam
  until both fists reach the floor, the same way the page does. When he dies he sags forward and turns to stone.
- **The fight.**
  - **Haymaker combo:** right haymaker, then straight into the left one. A hit does a lot of damage and throws the
    dwarf (the rag doll). You can block it with a shield or roll through it.
  - **Slow turning:** he turns slowly, and his haymakers only hit in front of him, so a dwarf who keeps running round
    him can hit his back safely.
  - **Fed up:** if two haymakers miss, or you stay behind him for 2 seconds, he does the **Two-Fist Slam**: a long
    wind-up, both fists hammer the floor, then two shock rings roll out 9 m, half a second apart. Jump the first ring
    and roll through the second, or run far away.
- **Where:** Ember Deep's Furnace Gallery (level 3), where one King's Guard used to stand.
- **Sounds:** no new files. He reuses the game's own: a low rumble for the wind-up, a heavy thud for each step, and
  stone breaking for the slam.
- **Tests:** 7 new ones in `tests/test_forge_golem.gd` (combo, front-only hits, rolling, the rag doll, slam after
  missing or staying behind, slow turning, his rig and his spot). All pass.

**Mistakes and hurdles.**
- My first rig file used a constant called `IMPACT`, but the parent rig already had one with that name. The whole
  monster code then failed to load. I renamed it `GOLEM_IMPACT`.
- A script I used to break a long code line wrote the two letters `\n` instead of a real line break, which also stopped
  the game from loading. I found it with Godot's script check and fixed it.
- My first test run said "0 checks": `only=` picks test **files** by name, not single tests. `only=forge_golem` ran them all.
- The test game log showed `Parameter "material" is null` many times. The journal already has this from another
  model's robot run (cause unknown), so it isn't from the golem. Left for later.
- Two monster files also had other chats' unfinished changes. I staged only my own parts so their work stays theirs.
