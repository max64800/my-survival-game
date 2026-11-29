## Nov 29: F748 part 2 (ruins built during loading): first finished-game tests, then handed over

**What we did**
- The owner found 7 Godot programs open with only 5 chats running, and the PC at 98% memory. Three were King's Guard
  picture tests left open since the morning (10:39, 11:46, 12:10). Claude closed those three and left the ones other
  chats had started minutes before.
- New rule (owner): before starting a game, list the running Godots, close your own leftovers and any `claude=` game
  over 1 hour old, and don't start a game above 85% memory. Added to CLAUDE.md and to Claude's memory.
- Re-exported the finished game and ran it with `seed=42 perfcheck allruins`. All 12 ruins were built behind the
  loading screen (none popped in after "ready to play"), but one frame froze for 53.7 s. It came right after the
  Mine-head, Cliff Galleries and Pillar Spiral all dug their rooms at the same moment.
- Tried a fix: a lock in `RuinTower._build` so only one ruin places pieces at a time. Run 2 still froze for 62.8 s,
  this time filed under "physics", and the loader gave up at 150 s with 8 ruins still to build.
- Started making the loader give its "eye" (the thing that loads the rock) to one ruin at a time.

**Mistakes and hurdles**
- Two chats worked on the same job: the owner had opened a second F748 part 2 chat, thinking this one had closed.
  Claude noticed when `ruin_preload.gd` changed under it, asked every running chat, and handed the job to the other
  chat. That chat had already found the likely cause of the freeze: each hole dug in the rock re-checked every
  nearby ruin piece (thousands × thousands).
- `git pull` was blocked by another chat's unsaved King's Guard files clashing with ones it had already uploaded.
  Claude left them alone (they're that chat's files; never stash).
- The first "one at a time" fix treated the wrong thing: the building step wasn't the slow part, the digging was.
  Lesson: when a freeze moves from one part of the timing to another but stays the same size, the cause is probably
  something they share (here, the digging), not the part named in the log.

**Left:** chat 71 owns F748 part 2 and has the notes and log paths.
