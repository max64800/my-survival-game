## Dec 13, 2026: ghost and sound fixes from the Quiet Graves play test (F1369, F1371-F1375)

**What we did**
- **F1371 parry sound:** found that the Dec 11 sound page cut the metal clash layer (parry_ring), so only the dull knock was left: "it sounds like wood". The owner had also said "not a ring" on Dec 11, so the new `parry_clash` keeps the clash of two real swords but lets the ring die within half a second.
- **F1373 🔁 ghost hit "like a blanket":** a different approach this time, a voice instead of a material. The ghost cries out (a short, higher bit of its own shriek) and its old bones crack. The old cloth sound stays as 1 of 4 takes (owner: OK now and then).
- **F1374 bear jaws:** the shell clunk was replaced with iron on iron (a low sword clash + the metal impact + a chain rattle).
- **F1375 ghost hits you:** before, there was only the "oof". Now `ghost_strike` adds a cold breath and a dull blow.
- All 4 sounds were made with `tools/art/make_dec13_sounds.py` from our own CC0 recordings and logged in CREDITS.md.
- **F1372 ghost friends:** the cause was that a hurt creature gets a "grudge" that lets it leave its room (F572), but its pack-mates were only woken up, so they stayed inside their room. Ghost friends (same pack, within 20 m) now share the grudge. Skeleton packs keep the old way (Nov 20: "the pack came out and crushed me in the hallway").
- **F1369 (owner's idea):** aiming the crossbow at a ghost makes it blink behind you (vanishes in 0.06 s, shows again in about 0.3 s, plays a sting, then swings). The aiming player's game asks, and the host checks and picks the spot (co-op ready). An aimed bolt at a ghost that just blinked finds nothing. If there's no room behind you, it stays put. Boss ghosts don't blink. Hip shots still hit.

**Mistakes and hurdles**
- My first `test_ghost_friends` used `_setup()` as if the test runner called it. It doesn't: each test calls its own setup. Then adding MonsterManager to the tree crashed, because its `_ready` wants a whole game. Fixed by keeping it out of the tree.
- My first push failed (`cannot pull with rebase: You have unstaged changes`) because of other chats' unsaved files. `git pull --no-rebase` worked without touching them (never stash).
- The full quick suite: 39 failures, none in my areas. They come from other chats' work in progress (dwarf_studio.gd doesn't compile, lost miner up close, Brass Vault presses), the dummy renderer "material is null" error leaking from one test into the next (those tests pass alone), and test_pell dart plate + test_hald shades (they fail alone too; my only change in mine_traps.gd was the jaws sound line). Gave `test_ghost_friends` the same material clean-up as test_ghost, so it can't leak that error.
- I can't hear sounds, so the owner's play test judges them.
