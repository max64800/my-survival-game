## Dec 4, 2026: Cinderhold step 4: the two King's Captains (F988)

**What we did**
- You picked each captain's look and special move (all four recommended choices).
- **The Crucible Captain** (shield + mace, holds the Foundry Key):
  - New armour: a long deep-red royal cape and a tall iron fan crest on his helmet.
  - His special move is the **Shield Charge**. He crouches behind his shield (a red outline means only a shield stops
    it), leans in and runs straight at you. A hit knocks you flat.
  - If you sidestep, he runs on. If he hits a wall head-on, he crashes: a boom, a clang, a burst of grit and a little
    screen shake. Then he is dazed with stars. His shield can't block while he is dazed, so that's your chance to hit him.
- **The Watch Captain** (great axe, holds the Crown Key):
  - New armour: a long blue-black cape and a helmet with two big iron horns sweeping back.
  - His special move is the **Leap Slam**, from 5 to 11 m away. He crouches, a dark shadow grows where you stand,
    then he jumps 2.2 m high and lands axe-first there.
  - The landing knocks you flat. A small dust ring rolls out (jump it), and then he is stuck for 2 seconds.
  - It reuses the Master of the Works' Hammerfall, but lower (the captains' rooms are 7 m tall) and without falling
    stones (those stay the Master's).
- Both captains keep their guard's normal swings. Only their armour changed. A new "look" number picks the armour file
  (5 and 6), separate from the guard number that picks the moves.
- New test file `tests/test_kings_captains.gd` (5 checks: armour, moves, charge pose, wall crash + daze, leap landing).
- New robot mode `cindercheck captainsonly`: it takes pictures of both moves in the real dungeon.

**Mistakes and hurdles**
- Blender isn't on the PC's PATH (the list of folders Windows searches for programs). Fix: use its full path.
- The texture script re-saved 4 older dried-skin pictures a tiny bit differently. Fix: put those 4 back with git, and
  give the captain textures their own random seed so they never touch the old ones.
- The model check found 6 new shimmer spots on the captain's crest: the fin sides sat almost in the same place. Fix:
  every second fin is a bit thicker (only on the captain; Guard 4's crest is unchanged).
- The model check also wanted the new armour files named in the build script's header. Added them.
- My first wall-crash test looked for a wall within 7 m of the spawn. The test cave is too open, so it found none.
  Fix: look up to 30 m away, then start the captain 4 m in front of that wall.
- Other chats had unsaved edits in the same monster files and FEEDBACK.md, so I committed only my own changed lines.
