## Dec 11 — Root Mine play-test feedback (F1352–F1358)

**What we did.** Seven fixes from the owner's Root Mine play test:
- **F1352 menu runes:** the runes burned into the menus were blurry. They were thin 1–2 pixel lines with a wide soft glow
  drawn as many overlapping short bits. Now they are bigger and thicker, each drawn as one smooth line, with a dark
  scorched rim and a thin hot centre; the wide glow is gone.
- **F1353 great-axe spin:** the click-to-spin delay was the clip's slow 0.6 s lean-back plus an ease-in timing. The
  dwarf's spin now skips the lean-back and the hit lands at 22% of the swing. The Iron King (who uses the same body)
  keeps the slow wind-up, because players need that warning.
- **F1354 ragdoll with the great maul:** the two-hand grip set his hips, spine and arms *after* the rag doll every
  frame, so he never fell. While floppy, the weapon now just stays in one fist.
- **F1355 longer wall spikes:** Root Mine's 3 spear walls now use the long spear wall (1.7 m stakes); the box behind
  the Climbers' Rest wall was made deeper so the stakes fit.
- **F1356 boss bar too early:** the Prop Warden could wake from the next room (he "chases out" within 10 m). A sleeping
  boss now wakes only for a player inside his room.
- **F1357 shield in front:** the Prop Warden lowered his shield for any "2H_" attack clip. New `shield_always` keeps it up.
- **F1358 King's Journal page:** it borrowed the armour-recipe picture. It now has its own torn diary page with a crown
  and a red wax seal.

**Mistakes and hurdles.**
- My first rune-line helper changed outside variables inside a GDScript lambda; lambdas get a copy, so nothing
  happened. Fixed by keeping the state in a dictionary.
- The first page picture had little tear-shadow dots floating outside the paper. Moved the torn edge and shadow in.
- The new ragdoll test passed even with the fix switched off. Three reasons, found one by one: it read the bones
  before the grip had posed them (fixed by reading after the skeleton finishes), the game resets what he holds from
  his hotbar every frame (fixed by giving him a real maul in his bag and drawing it), and the bag already had a starter
  pickaxe in slot 0 (fixed by finding the maul's slot). Now it fails without the fix and passes with it.
- The shared folder was 71–90 commits behind and couldn't pull, because several chats had unsaved edits in the same
  files. I committed only my own lines (a private git index for monster.gd/monsters.gd), then merged in a separate
  worktree made from the latest GitHub version.
- **Number clash:** while the folder was behind, other chats used F1344–F1351 for Lamp Tunnel and Tomb of Hald items.
  I had numbered mine F1344–F1350 from the old file. Renumbered them to F1352–F1358 in my code comments and the
  feedback list. Lesson: check the F-numbers on origin/main right before writing them into code, not only at the start.
- test_monsters had 4 failing checks (Halfhelm's bash reach, spiders in the first cave, statue hits, bat waking).
  None touch my changes; they come from the stale folder plus other chats' unsaved edits.
