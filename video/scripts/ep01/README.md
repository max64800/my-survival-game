# Episode 1 long-form edit scripts

Copies of the scripts that built the Episode 1 let's play. They run inside `video/work/ep01/` (not in git: it holds the footage).

1. `transcribe_ep01.py`: words with times (`runs.json`).
2. `cut_ep01.py`: picks the kept talk, drops slips and repeats, closes gaps (`cut.json`).
3. `build_base.py`: cuts the gameplay video and voice to match (`base.mp4`, `base.wav`). `build_base.py join` only re-joins.
4. `events_ep01.py`: every pop-up, card, picture, stamp, chapter, caption, sound and zoom, pinned to the words (`props_ep01.json`).
5. Render: `cd video/editor/motion && CONC=12 node render_ep01.mjs video ../../work/ep01/props_run.json ../../out/ep01.mp4`
   (`stills <props> <outdir> t1,t2` for checking frames). The look lives in `video/editor/motion/src/ep01.tsx`.

`reorder.py` moves an event line when two phrases are out of time order.

## Versions 2 and 3 (Dec 6)
- `menu_detect.py`: finds menu screens in base.mp4 and the busiest part of each. Writes `menu_runs.json` (menu zooms in v3).
- `render_chunks.sh <props> <name>`: renders 60 s muted pieces plus one sound pass, joins them and sets loudness to -14 (3x faster than one long render).
  `EQ="eq=gamma=1.15:saturation=1.12:contrast=1.03"` in front also brightens the picture (used for v3).

## Version 4 (Dec 6, owner's 15 notes in `video/scripts/ep01-feedback-v3.md`)
- **No zooms at all** (owner rule). Instead `highlights_v4.json` lists glowing boxes: `[phrase, x, y, w, h, label, seconds]`.
- **Half the pop-ups** (98 events, was about twice that), only ones that teach. New "3 damage types" panel (pierce / slash / blunt).
- **Hook fixed** in `cut_ep01.py` + `build_base.py`: each hook clip is cut on its own (one shared cut played them in source
  order, so the picture didn't match the words), and the "rebuild" clip shows the tower building, sped up.
- **Colour**: `build_base.py` grades only the game (curves + saturation 1.3); the face cam stays natural. Don't use `EQ=` any more.
- **Clean mic**: `audio_clean.wav` = noise cut, EQ, de-ess, gentle compression (filter in the journal entry).
- **Music bed**: `bed_cat.txt` joins 4 CC0 tracks, `bed_duck.txt` makes them quieter under the voice -> `public_ep01/music/bed.wav`.
- **Very quiet sound effects** (volumes 0.04-0.1, were 0.16-0.42).
- "STILL TO COME" teasers sit small above the face cam. No-game-sound note at 0:11 (`youtube-description-v4.md` for YouTube).
- Render: `cd video/work/ep01 && bash render_chunks3.sh ../../work/ep01/props_v4.json ep01_v4` (no `EQ`).
