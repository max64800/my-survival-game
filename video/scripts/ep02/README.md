# Episode 2 long-form edit scripts (Dec 12)

Copies of the scripts that built the Episode 2 let's play (`video/raw/ep02.mp4`, 32.5 min recording -> 16.4 min video).
They run inside `video/work/ep02/` (not in git: it holds the footage). Same steps as Episode 1 v4 (`../ep01/README.md`).

1. `clean_audio.sh`: mic clean-up (noise cut, EQ, de-ess, gentle compression, +13 dB) -> `audio_clean.wav`.
2. `transcribe_ep02.py`: words with times, 3 slices at once (`runs.json`).
3. `cut_ep02.py`: 4 hook clips + kept talk, drops slips and side-talk, closes gaps (`cut.json`).
   Drop phrases must match the words inside that segment; a phrase that isn't found is printed as NOTFOUND.
4. `build_base.py`: cuts the game video and voice (`base.mp4`, `base.wav`). Face cam box for this recording:
   `1651, 544, 269, 202` (it moved since Episode 1). Only the game gets the colour grade.
5. `events_ep02.py`: pop-ups, chapters, teasers, captions, sounds -> `props_ep02.json`.
   Sorts the words by output time first (the hook words sit out of order in `cut.json`).
   Sends `face` in the props so `src/ep01.tsx` draws the face cam in the new spot.
   Lists have at most 4 lines: a 5th line would cover the face cam (it sits higher than in Episode 1).
6. Music: `bed_cat.txt` joins the 4 CC0 tracks, `bed_duck.txt` makes them quieter under the voice -> `public_ep02/music/bed.wav`.
7. Render: `bash render_chunks.sh ../../work/ep02/props_ep02.json ep02_v1` (uses `PUB=public_ep02`).
   `public_ep02/img` and `sfx` must be real copies, not folder links: Remotion can't copy links on Windows.
