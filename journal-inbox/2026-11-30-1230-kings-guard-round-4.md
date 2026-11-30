## Nov 30 — The King's Guard, round 4 (F985)

**What we did**
- **Guard 1 (shield + mace):** his Attack 1 and Attack 3 are now one combo. His shield is back snug on his forearm
  (tilt 0.4 instead of 0.5, 3 cm out instead of 7).
- **Guard 4 (spear):** holds the bronze spear in one hand, exactly like the player, with the player's spear moves.
  Round 3's two-handed hold, the "slide the spear back" trick and the special stance are gone.
- **Guard 3 (two-handed axe):** his hands no longer go behind him in his big swings. Why they did: the game keeps the
  axe handle from passing through the body, using little invisible balls fitted over everything on the skeleton.
  On a guard that meant his helmet, shoulder plates and cape too, plus an extra 6 cm on top "for the armour". So the
  handle was pushed far out and round behind his neck. Now only his own dried body and his helmet count.
- **Capes on guards 3 and 4:** the cape was copied from the Iron King, who is much bigger. It hung 5 cm off the widest
  point above it, like a board, so on a guard it stood off his back in stiff steps with gaps under it (the owner's red
  lines). A new step in the model script, `hug_cloak`, looks at each guard from behind, finds his back, and lays the
  cape 1.5 cm off it (4 cm near the hem so his legs don't poke through). The side edges wrap forward round his sides.
- **Guard 2 (sword):** the pale lump under his skull was the dwarf's own thick neck showing through his open collar.
  In the game it is now pulled in thinner and darker, like his skull.
- Page republished with all four guards.

**Mistakes and hurdles**
- `git pull` failed because the pull tries to tuck away local changes (autostash), and other chats had files open.
  Nothing broke. Fix: only `git fetch`, never pull or stash while other chats work.
- Two of my edit scripts stopped on their safety checks: once I guessed the indentation wrong (two tabs instead of
  one), once the text I searched for was in the file twice. The checks did their job and nothing was half-changed.
  Fix: copy the exact text from the file, and pick a longer, unique piece.
- My first cape try only pulled the cape in toward his back. The side photos still showed a flap at the top and the
  flat side edges sticking out. Second try: hug the top too and wrap the sides forward. That fixed it.
- Other chats had changed the dwarf body and Iron King armour files on disk without committing them. Building the
  guards from those would have mixed their unfinished work into mine. Fix: a new `from=<dir>` option builds from
  GitHub's copies.
- Found that this PC's local `main` and GitHub's `main` have split (local is 57 ahead, 8 behind). The King's Guard
  chats push straight to GitHub, the other chats commit locally. Asked the owner instead of merging alone.
- Guard 2's model file came out slightly different after a check rebuild (same look, different bytes). I put
  GitHub's copy back so only real changes get committed.
- New model lines had different line endings from the rest of the file. Committed clean copies.
- The first quick test run was cut off when the chat was compacted, and the second needed over 10 minutes, so it
  ran in the background. 24 checks failed with other chats' unfinished work on disk. Re-running the ones near my
  code: combat, equipment and model rules pass. `test_dwarf_fist` fails on the player's spin, and
  `test_skeleton_miners` fails on the Foreman. Neither is from this work (my one fist line only skips meshes marked
  on the guards), but the fist one should be checked again once the Iron King chat commits its fist changes.
- Checking guard 2's neck in Blender didn't work: Blender ignores the vertex colours that darken it, so it still
  looked pale. A headless-Chrome photo of the real page showed it right (thin and dark).
