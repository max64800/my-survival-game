## 2026-11-30: Iron King, the owner's play-test list (F981)

**What we did:** fixed all 11 things the owner found while play-testing the Iron King's moves:
- hammer shows a handle below his fist;
- the Shield Charge shield faces forward;
- the Shield Bash steps instead of jumping at the end;
- the Axe Chop hands sit apart;
- the Axe Spin's blades stay flat at the end;
- a much bigger sword;
- an upright Sword Lunge;
- the 2nd slash no longer goes through his head;
- no floor warnings;
- the phase changes and the Fade and Rush now break him into tiny green ghost dots, which fly to the new spot and gather into him again, and the Rush brings him back BEHIND you.

The 3D moves page was recorded again (v4) and now shows the dots too.

**Mistakes and hurdles (and fixes):**
- **The whole-body lunge clip bent him into a kneel.**
  - The next try, another clip, turned out to be a jumping spin.
  - Fix: a plain punch-thrust on his upper body while his legs walk, with the sword turned to point at a dwarf's chest where he lands.
  - At first the blade was level at his shoulder and missed every dwarf. Aiming low at chest height fixed it.
- **The dots were invisible, for two reasons:**
  - The body spots were read before the hit shapes were updated, so every dot started at the world's middle (fix: `sync()` first).
  - The dots' "draw me" box sat round the world's middle, so the game skipped drawing dots 400 m away in the test (fix: the box sits round the King).
  - The ghosts (ghost.gd) have the same box. That is now a question for the owner.
- **The axe flipped at the end of the spin.** Pictures taken every 0.12 s showed the clip rolls the axe head a quarter turn while the haft lies level, so the blades stood on edge.
  - Fix: `_flat_axe` rolls the head back flat while the haft is level, then lets go.
- **Smaller hurdles:**
  - A Python edit silently didn't run, because a grep earlier in the same `&&` chain failed.
  - Robot pictures came out too close because I forgot the `ironmovie` word.
  - The output filter folded away my debug lines (fix: ran the raw program into a file).
- **The page:**
  - A local web server to check the page was blocked, so I published first and checked the live page in the browser.
  - On the page the Rush's dots fly 18 m, out of the Front camera's view. The phase change shows them well.
  - The dots looked chunky, so I set them to the game's size.
- **New tool:** `tools/art/iron_king_page/prep_page.py` turns a recording into the page's files. It drops unused data: 36.5 MB down to 29.5 MB.
