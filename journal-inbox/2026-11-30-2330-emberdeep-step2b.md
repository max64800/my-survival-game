## 2026-11-30: Emberdeep Forge step 2b (F982): slag throw, Molten Pour, secret lever

**What we did**
- **The Slag Thrower throws slag now** (it was only a close fighter). From 4.5 to 13 m away a lump of slag glows and
  hisses in its hand, then flies in a low arc to where you stood. A hit burns, and a shield stops it. Up close it
  still swipes with its tongs. It reuses the rune bolt (the glowing thing the Rune Callers throw), with a new look: a
  tumbling, lumpy ball, dark on the outside and glowing inside. Gravity pulls it down, so it flies in an arc, not a
  straight line (`RuneBolt.look = "slag"`, `MonsterManager.lob`).
- **The Forge Foreman's Molten Pour** (before, he borrowed the Pit Boss's moves). He walks to the great furnace's chain
  on the Heart's south wall and hauls it, a long 2.8 s wind-up. The whole floor then floods with glowing metal and burns
  everyone standing on it every second for 6 s. Four raised brick blocks (1 m high, you jump up) are safe. Afterwards he
  stands dazed for 4 s, and that is your chance to hit him. The host does the burning, and everyone sees the glow
  (`MonsterManager.molten_pour`, `pour_catches`, `pour_burn_once`).
- **The Master's Study secret lever.** The Study's round door has no handle now. A sooty lever hidden in the Slag Pits'
  dark north-west corner opens it. It reuses the hand doors' saved "opened" list, so it is saved and works in co-op
  with no new save data (`DungeonBuild.is_secret_lever`, `_pull_secret_lever`).
- New tests in `tests/test_emberdeep.gd`: the secret lever, the slag throw data, the lump's arc landing on the spot, and
  the Molten Pour (one chain in the Heart, the floor floods, safe on each block, burns the dwarf on the floor).

**Mistakes and hurdles**
- I guessed a `ps.peer_id` field that doesn't exist. Fixed by passing the player number in.
- My arc test said every throw goes upward first. That's wrong when you're far below him: then he just throws it down
  at you. The test was fixed, not the game.
- I used the type name `PlayerState` in a test, and the test file can't see it. Dropped the type.
- The furnace chain is plain decoration in other dungeons, so the game never made it a "thing" the Foreman could find.
  A prop marked `pour_chain` now becomes its own thing kind.
- The pour's glow first had a home-made rotation built from two directions. It now uses the dungeon's own turn.

**Left:** the owner's play test. Then step 3 (own looks for the Slag Thrower, the Forge Guards and the Foreman) and
step 4 (the forge look).
