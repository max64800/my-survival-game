## Dec 4: the Kingdom Door goes into the game (F1129)

- **What we did:** the start hall with the Kingdom Door is now in new worlds (cave layout 23). You wake in a big hall
  facing the round door, with the two king statues and the broken pillars around you. Pressing E on the door asks the
  host, and the host starts the zone 1 quest (the title card). A second touch says "sealed, only the King's Key opens it".
  Worlds made before layout 23 keep the small room, and their quest still starts by itself.
- **Where the work came from:** a Dec 3 chat built it but never finished. It was parked on branch `wip-dec3-leftovers`
  in ONE commit together with two other chats' work. We copied back only the door parts, file by file, and in the shared
  files (cave_maker, main, dwarf, game_authority, peephole, two tests) only the door pieces. The other chats' pieces
  stayed out.
- **Hurdle: two chats in one file.** The smoother-caves chat (F1120) was changing cave_maker.gd at the same moment.
  We sent each other messages. They kept layout 24 (worn floors), we kept 23, and each committed only its own lines.
  No layout number had to move.
- **Hurdle: the shared "ready to commit" list.** All chats use one folder, so files one chat gets ready can end up in
  another chat's commit. Our door script and its test went in with the loading-screen chat's commit (549cb36c). No harm
  done, but it's a good reason to commit only your own files by name. In main.gd the Cinderhold chat had an unfinished
  change, so we committed only our 3 pieces of that file.
- **Hurdle: the first test picture was the loading screen.** The start check (`startcheck`) waited 90 s at most for the
  world, but worlds now take 3–5 minutes, so it took its pictures during loading. It now waits up to 10 minutes.
- **Hurdle: the startcheck was still looking for the old small room.** It searched for roots and the soft wall around
  the middle of the old room, so it said "0 roots, no pickaxe, wall not dug". Not a game problem. We taught it about
  the hall: now rocks, roots, pickaxe, lantern and digging through the wall all work, and you walk out into the cavern.
- **Bug found by `test_start`: only 1 crystal glowing past the soft wall (it wants 2+).** The tunnel now runs under a
  patch of glow-worm "stars" on the ceiling, and a rule there removes 7 of every 8 ceiling crystals. The start tunnel's
  3 crystals are placed on purpose (the glow you see through the peephole), so they now skip that rule (`keep`).
- **Checked:** `test_kingdom_door` (3 checks pass; the world check takes ~9 min), `test_start`, `test_keep_clear`, plus a
  test game picture: door, glowing runes, fire bowls, statues and a pillar all show. The test game ran at 6 FPS while
  other games and tests were running at the same time. Worth watching when the owner plays.
- **Not ours, noticed:** `test_keep_clear.test_clutter_keeps_clear_of_boxes` fails. 8 fungus "nub" pebbles stay on ruin
  chests in the Fungal Jungle (x 430–990), 400 m+ from the start hall, so the hall didn't cause it. Left for whoever
  touched jungle clutter or chests last (not fixed here).
- **Left:** the King's Key and the door opening for real (F1131). The opening animation is already written and tested
  (key in, turn, push back, roll right).
