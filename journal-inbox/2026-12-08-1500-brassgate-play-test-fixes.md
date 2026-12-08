## Dec 8 — Brassgate Vault play test fixes (F1214-F1218, F1198 again)

**What the owner said:** the big skeleton down the stairs doesn't fit through the doorway and gets angry from the next
room; two ghosts won't cross a spike pit; ghosts get stuck at the crushers; in the treasure hallway you get poisoned while
standing off the spikes ("cover this entire hallway in spikes"); the zing is when ENEMIES hit you; a boss killed by a
wall sometimes falls through it.

**What we did**
- F1214: the Vault Guard now "keeps to his room": he only wakes when you come into his own room, so he never tries to
  squeeze through a doorway that is too small for him.
- F1215: ghosts no longer see the spike pit as a drop. They float over it.
- F1216: ghosts pass through the coin presses (crushers). They ignore the press's solid body and the "don't step under a
  press" rule, and a press no longer kills them.
- F1217: the treasure hallway now has six spike floors, wall to wall. Opening a chest without shooting it first fires
  that chest's half (three floors at once). Everyone standing on those floors is stabbed and poisoned, players and
  creatures alike. Anyone standing off them is safe.
- F1218: when a big creature dies next to a wall, it first steps out from the wall, then falls over. It can't fall
  into the rock any more.
- F1198: the "hit" sound you hear when a skeleton's weapon lands on you was made from two sword recordings, so it rang
  like metal. Armed creatures now land with the dull mace knock (`hit_blunt`). Our first F1198 fix had softened the
  player's own swing, which was the wrong sound.

**Mistakes and hurdles**
- F1198's first fix aimed at the wrong sound (the player's swing). The owner's second report ("when enemies hit me")
  pointed at the real one.
- My new wall check wrote `var from := ...` inside a loop over a plain list. Godot couldn't guess the type, so a whole
  batch of scripts failed to compile and every monster test broke at once. Fixed by giving the loop a type (`for h: float`).
- An older test reads every prop's `label`. The new spike floors had none, so it crashed. Each floor now says
  "Spike holes".
- The test opened the second chest from the doorway, but that's out of arm's reach, so nothing happened. The tests now
  fire the spikes directly to check who gets hurt.
- A test tool line tried to call a function that might not exist (`request_hit` on the trap system). Replaced it with
  something simpler.
- The JSON was edited by hand (never regenerated, so props don't reshuffle). `make_brassgate.py` was changed to match.
