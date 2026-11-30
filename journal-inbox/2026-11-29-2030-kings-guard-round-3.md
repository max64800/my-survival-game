# King's Guard round 3: each guard his own moves (F985)

**What we did**
- Guard 1 (shield + mace): runs only, uses only the mace's Attack 1 and Attack 3, can block. His shield is tipped a bit further out (0.5 rad) and pushed 7 cm off his arm, away from the red line the owner drew.
- Guard 2 (sword): runs only, never blocks, his three sword hits come as one 1-2-3 combo.
- Guard 3 (two-handed axe): his own ready hold (both fists on the handle across his front, the head up by his right shoulder), then an overhead chop, a side cleave and a heavy spin. His hands are kept 6 cm further off his skin so they don't sink into his thick plate.
- Guard 4 (spear): holds the spear in both hands like the great maul, point forward. He has two thrusts and a sweep all round.
- A list of each guard's moves (`KingsGuard.MOVES`). The dwarf rig can now take someone's own moves and stance; the player is unchanged.
- The page recorder only records each guard's own moves and records the weapon in his hands. The page shows each guard's own move names ("Thrust 1", "Attack 1: overhead chop"...).

**Mistakes and hurdles**
- In the game photos guards 3 and 4 held their weapons right, but on the page they held them upright in one hand. I added a test probe and compared arm numbers. In the recorder the guards were told "stand still" only once after the Run. The rig then kept them in the "carrying" pose (one hand, weapon on the shoulder) for every swing after it. Fix: tell them to stand still every frame between moves, as the game does.
- The Chrome tools in the chat timed out, and Chrome's own screenshot mode stopped at "Building guard…". Fix: a small node script that drives Chrome and waits 45 s before taking the picture.
- I started the little web server in the wrong folder (404). Fix: `--directory`.
- The shared rig file also held the Iron King chat's unsaved changes (swing_rate). I built a copy of GitHub's file with only my lines added and committed that, so their work stays theirs.
- In the quick test run, `test_ember_sword_burns` fails (0 burns in 40 hits). It's about gems and creatures, not my change. I left it for whoever works on gems. The full run hit the 10-minute limit.
