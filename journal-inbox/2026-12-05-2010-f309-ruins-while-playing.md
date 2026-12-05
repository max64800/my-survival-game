## Dec 5: F309, ruins are built while you play (and two HUD fixes)

**What we did**
- The owner chose: "build the ruins slowly while the player plays; if he gets close, speed up". The loading screen now
  waits only for ruins within 160 m of a dwarf. The rest are built one at a time while you play: the nearest first,
  a few ms a frame while everyone is far, full speed when someone is within 60 m of being able to see it (100 m).
  Old saves with unbuilt ruins do the same. Seed 42 on the PC: about 140 s to play instead of about 650 s.
- While playing, a ruin's rock is dug in small bites (150 balls a step instead of a whole 16 m patch, which took
  110-240 ms).
- New check: test_ruin_preload (near ruins hold the loading screen, nearest goes first, a stuck one waits).
- Owner's screenshots: the door message sat on top of the "Next: ..." goal line (moved under it), and the quest
  card's long line ran across the screen (now wraps). test_hud_text_fits.
- The owner play-tested: "FPS is so much better". They then sent 14 screenshots: logged as F1151-F1170 and split
  into 3 new chats.

**Mistakes and hurdles**
- Every code edit changed the code fingerprint, so each test run re-did the 4-5 minute spot search. Fix: a dev
  option `samespots` that keeps the spots while testing.
- The new test called `add_child` on a TestCase (which is not a node): parse error. Fixed with `tree.root.add_child`.
- My first timing label was overwritten every frame by main.gd's "doing" text, so it lied about what was slow.
  Switched to printed timing lines.
- One run looked like it waited for every ruin; it was the busy PC and a stale "doing" label. A run with a gate log
  showed the gate was right.
- Left open: small ~0.1 s hiccups while far ruins build (warm_up of brick pieces, finish_batch). Noted on F309.
