## Dec 12 — F1320 part 2: the Iron King's hall stops freezing when you walk in

**What we did.** Walking into the Iron King's Throne Hall froze the game for about half a second, and the fight had
stutters of up to 0.2 s. We measured it with the speed robot (`perfcheck zone withmonsters only=cinder`, seed 42),
then added stopwatches inside the creature-making code to find what was slow.

**What we found.**
- The King, his two captains and the Chain Wardens don't have simple monster models. Each one wears a whole dwarf
  body with armour, like the player. Making the King's body took ~0.42 s, and each Chain Warden took 0.08-0.15 s.
- After one slow frame the game "catches up" by running several physics steps at once, so 2-3 Chain Wardens got made
  in the same frame.
- The first Soot Moth and the first Forge Golem had to read their files from disk the moment they appeared (~0.07-0.11 s).

**What we changed.**
- The loading screen (LookWarmup) now builds every body creature that appears only once in the world's dungeons
  (the King, captains, Hald Ironbrow…) and keeps it ready. When the creature appears it puts on that ready body
  instead of making a new one (MonsterModel.build → LookWarmup.take_body). Making the King went from 424 ms to 1 ms.
- The loading screen also builds one of every other dungeon creature once, so their files are already in memory.
- Waiting creatures now appear at most one per drawn frame, not one per physics step.
- New test: `test_ready_bodies` (a ready body is handed out once, never after it's freed, never to a leader).

**Result (seed 42):** hall arrival 455 ms → 121 ms; fight worst frame 207 ms → 52 ms; the shader hiccup during play
is gone. Loading takes ~3.5 s longer (OK: the owner said long world building is fine).

**Mistakes and hurdles.**
- My first stopwatches showed ~15 ms on tiny steps. It turned out that printing a line on the Windows console costs
  about 15 ms itself. Fixed by restarting the stopwatch after each print.
- My test probe first asked for a "kings_guard" creature, which isn't a creature kind (the King's Guard is a shape).
  Swapped to iron_king and chain_warden.
- The first ready-body try still showed slow frames: the BODY_SHAPES list in LookWarmup was missing "iron_king", so
  his body was never built ahead. Added it.
- `take_body` first stored the body in a typed variable, which errors if the body was already freed (a new world loaded).
  Changed it to check first.

**Left for later:** the hall is ~2.4 million triangles (graphics card 9 ms, 44-51 fps in the fight), and Chain Wardens
still take ~80 ms each as they appear (now one per frame). `test_iron_king_fight.test_his_parry_star_and_his_fists_out_of_his_chest`
failed (fist 16.6 cm in his chest while winding up). That test makes the King directly and doesn't use this change;
it's probably from today's F1359 wrist change in another chat.
