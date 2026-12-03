## 2026-12-03: the 13 FPS was the graphics card's memory filling up (F417, F751)

**What the owner asked:** raise the FPS, in order: measure F417 ("9 FPS", "13 FPS flying around the world") in the
finished game (F751), then dungeon props, then light fade, then far creatures thinking less.

**What we did:**
- **Measured first, from the owner's own play log.** On Dec 2 the graphics card's time per picture jumped from 10-15 ms
  to 70-100 ms at 15:21 and stayed there, even at spots that were cheap earlier. A content problem would come and go
  with the spot. This stayed, so the card itself was struggling: its 8 GB of memory was full.
- **Why it was full:** Godot pulls the pictures out of every 3D model (12,319 .jpg files). They were all set to
  "lossless", so the card kept them uncompressed. The game alone used 6 GB of the 8 GB card, 5.3 GB of it pictures.
  With Chrome or Zoom open as well, the card overflowed and every frame crawled.
- **Fix:** the pictures now use the card's own compression (BC7; bumpy-surface "normal" pictures use BC5), with
  smaller copies for far away. New tool `tools/perf/compress_textures.py`, a project-wide default so new pictures start
  compressed, and the test `test_card_memory`.
- **Result in the finished game, the owner's Dec 2 route (seed 83943, 15 spots × 4 views):** game card memory
  6025 → 2373 MB, pictures 5353 → 1643 MB, whole card 7939 → 4562 MB, graphics time 7.6 → 5.0 ms, 118 → 153 fps.
- **Dungeons (the big surprise):** the prompt said "give props a fade distance or batch them". They were already
  batched, and the batches were the problem. One batch per piece type for the WHOLE dungeon is drawn whole, every copy
  at full detail, as soon as any part is in view. Cinderhold: 13 million triangles, 27 ms graphics time, 36 fps.
  A new robot switch `perfcheck tris` listed the worst: the clay-brick floor tile (8.9M) and wall (4.0M).
  Split into 16 m blocks: **36 → 68 fps**. 32 m blocks were tested too: slower (59 fps).
- **Lights:** torches, trap lamps, embers, the peephole and glow bolts fade out far away. Only ~0.25 ms, because they
  had no shadows already. Kept, since it is harmless.
- **Creatures:** monster thinking was already cheap (~0.5 ms; far ones already think every 4th frame), so left alone.
  The tiny cave animals cost 1.48 ms → 0.11 ms: with no crystal near, 10 moths searched for one every frame, and the
  glowing beetles felt the wall 7 times a frame while crawling 8 cm a second.

**Mistakes and hurdles:**
- `tools/quiet_run.py` failed with "file not found" on a relative path to the game. Fixed with the full path.
- A "wait until all Godots are closed" loop would never end, because two test runs from other chats were stuck. The
  owner said to close them, but the safety check blocked Claude from closing them, so the owner has to close them in
  Task Manager. Claude stopped the loop and waited on the output file instead.
- The model pictures are not in git (gitignored, remade on each computer), so changing their settings only helped
  this PC. That's why the project-wide default was added. The Mac needs the fixer run once.
- Seed 42 has no Cinderhold ("only its test world has it"). The first dungeon measurement silently used another
  dungeon. Fixed by starting its test world (`dungeontest dungeon12`).
- Claude first trusted the prompt's idea that dungeon props needed batching. Measuring showed the opposite: the
  batching itself was too big.
- The finished game grew 3.6 → 4.2 GB, because compressed-for-the-card pictures are bigger on disk than jpgs. Fine
  for Steam, but worth knowing.

**Left:** the owner's play test. Cinderhold's floor tile is ~8,300 triangles (a model job if more speed is needed),
and the lantern's shadow costs ~2.3 ms in dungeons.
