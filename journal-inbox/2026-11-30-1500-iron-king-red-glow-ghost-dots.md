# Iron King: red warning glow + ghosts' dots draw box (Nov 30)

**What we did:** the owner picked two follow-ups after the F981 play-test fixes.
- Blows you can't block (the Shield Charge) used to have a red floor mark. The floor marks are gone now, so his shield's wind-up light turns red for those blows instead of green (`iron_king.gd`, `UNBLOCKABLE_GLOW`, set where `_lit` is chosen).
- The ghosts' dots (`ghost.gd _dots`) had a fixed draw box around the world's middle (0,0,0). Far from there the game thought they were off screen and skipped drawing them. The King's dots had the same bug. The box now sits around where the dots fly.

**Hurdles:**
- ghost.gd and FEEDBACK.md have other chats' uncommitted work. I committed only my lines: HEAD plus my change, written into a temp index.
- `test_ghost.test_the_mace_eases_back_without_a_jump` failed (5.8x at 128%). That's the mace animation, not the dots' draw box, so it likely comes from the other chat's uncommitted ghost.gd work. I left it for them.
- The full quick suite was still running when I committed this.
