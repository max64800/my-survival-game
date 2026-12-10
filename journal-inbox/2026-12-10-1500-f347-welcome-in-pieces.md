## 2026-12-10 — F347: friends can join a big, well-dug world (welcome in pieces)

**What we did**
- When a friend joins, the host sends them the whole world's changes (every dig, chest, station…) as one "welcome" message.
  Steam refuses any single message over 512 KB.
- Measured first: 50,000 digs make a 976 KB welcome (about 20 bytes a dig), so the old way broke at roughly 26,000 digs.
- Now the host packs the welcome (zstd compression, like zipping a file) and cuts it into pieces of at most 400 KB.
  The friend's game collects them, shows "Loading the world 1/2…", and only starts the game after the last one.
  50k digs → 2 pieces, 605 KB in total.
- Safety: pieces travel on the reliable, in-order channel and are all sent at once, so later news (new digs, "a friend joined")
  always lands after the last piece. A piece out of order is ignored; a welcome that doesn't unpack shows
  "The world didn't load. Try joining again." instead of loading a broken world. F348 (own dwarf by Steam ID) untouched.
- New test `test_welcome_pieces`; `test_rejoin` and `test_net_ping` still pass.

**Mistakes and hurdles**
- `git pull --ff-only` failed with "Cannot fast-forward to multiple branches"; `git fetch` showed main already matched origin, so nothing was missing.
- `tools/run_tests.sh` couldn't find `godot` on the Mac; fixed by setting `GODOT=~/Applications/Godot.app/Contents/MacOS/Godot`.
- My first test run failed: a half-arrived welcome unpacked to nothing and Godot complained while reading it. Fixed by checking
  the unpacked size before reading.

**Still open**
- A real 2-PC Steam test (direct-IP games don't have the 512 KB limit, so only Steam proves it).
- Later idea from the item: send only the changed chunks instead of every dig.
