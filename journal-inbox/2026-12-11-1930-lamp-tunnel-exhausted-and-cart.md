## Dec 11: Lamp Tunnel play test: the Exhausted look, debuff circles, and the stuck minecart (F1344, F1345)

**What the owner said:** the Exhausted badge still has words on it (third time for this one), the stun and poison
circles touch the health bar, and at the end of the Lamp Tunnel, after the boss, a minecart blocks the way.

**What we did**
- **Exhausted (F1344):** the words "Exhausted / slower, weaker" are gone from the badge. Instead the screen itself shows
  it: while you're exhausted the edges turn dark and grey and close in and open again with each heavy breath, like
  tunnel vision when you're out of breath. The middle stays clear so you can still fight. (Screen look in
  `screen_edge_flash.gdshader`, `tired_fx`.)
- **Debuff circles:** they now sit 16 px above the bars, and the gap is measured from the bars' real height every
  frame (the new iron frames can make the bars taller than the old numbers said, and the circles grow a bit when
  they throb).
- **The minecart (F1345):** the "jammed cart" and a signal lamp post stood in the turn where the back rails go west,
  leaving a 15 cm gap: a dwarf can't fit. Rails cover every other spot in that hall, so all three corner pieces
  (cart, switch lever, lamp post) were moved round inside the 4 m corner: now there's a 2 m lane.

**Mistakes and hurdles**
- First I slid the cart west along the corridor. The dungeon builder said no: the rails fill that whole corridor
  and nothing may stand on them. Fix: keep everything in the rail-free corner and move the lever too.
- Then a test said the pieces were "inside a room, not in a wall": pieces must stay 10 cm clear of the walls. Nudged.
- The main folder couldn't `git pull`: other chats had unsaved edits in the same files. Rule: never stash other
  chats' work. Fix: did the save from a separate clean copy (a git "worktree") of the latest code.
- Rebuilding the Lamp Tunnel plan also undid another chat's small fix (a shelf turned 213° to sit on its wall, done
  outside the builder). Caught it in the diff and put it back.
- Not mine, still failing in the main folder: the boss health-bar tests and the loot-door test (files another chat
  is editing).
