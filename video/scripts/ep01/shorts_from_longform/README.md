# Shorts cut from a finished long-form (Ep 1, Dec 7 2026) — 17 Shorts

Result: `video/out/ep01-shorts-dec07/` (01-turns-to-stone ... 17-glowcaps), 19-36 s each, 1080x1920, 30 fps.
Owner: "these are really good". Reuse this recipe for Ep 2+.

## Why from the finished video
The raw recording (`raw/ep01.mp4`) lives on the gaming PC, not the Mac. Only `out/.../ep01_v4.mp4` (1080p60, voice +
music bed + burned-in captions/pop-ups, face cam bottom-right) was here. So the Shorts are re-framed crops of it.
If the raw is available, cut from it instead (sharper face cam, own captions, own music).

## Steps
1. **Audio + transcript.** `ffmpeg -i ep01_v4.mp4 -vn -ac 1 -ar 16000 $WORK/ep01.wav`, then
   `HF_HUB_OFFLINE=1 editor/.venv/bin/python transcribe_finished.py` (faster-whisper medium.en, word times, ~3 min)
   -> `$WORK/runs.jsonl`. Needs the cached model (offline flag avoids a download).
2. **Pick moments.** Read the transcript, list self-contained beats (one idea, a payoff, 20-45 s). Start from
   `scripts/ep01-shorts.md` (idea list; its times are for v3, so re-find them in the v4 transcript). Rejected: beats
   under ~20 s (lantern-eats-crystals, map) unless merged with a neighbour.
3. **Fill the `SH` list** in `make_shorts.py`: name, start s, end s, hook text, max gap. Max gap = longest pause kept
   (0.6 default, 0.7-0.9 where silent gameplay is the payoff: stone, tower rebuild).
4. **Run** `WORK=/tmp/ep01shorts editor/.venv/bin/python make_shorts.py <outdir> [name filter]`. About 90 s per Short.
   Needs ffmpeg (no drawtext on this Mac build, so hook/end text are PNGs drawn with PIL + Impact) and PIL.

## What the script does per Short
- Keeps the words between start and end (a word counts if it STARTS before end-0.3 s: keeps the last word whole),
  cuts every pause longer than max gap down to ~0.27 s (edges: 0.12 s before, 0.15 s after each word), 10 ms audio fades.
- Appends the spoken ending "Wishlist Dwarves Never Fall on Steam today." (15:20.5 in v4, "Bye." trimmed off).
- Speed 1.2x (pitch kept, per `rules/dwarf-shorts-dec06-feedback.md`), loudnorm -14 LUFS, 30 fps.
- Layout: blurred, darkened copy of the frame as background; game crop `crop=1472:1080:160:0` -> 1080x792 at y 430
  (x 160 drops the top-left chapter chip but keeps the left pop-ups; a tighter 1260 crop cut pop-ups off);
  face cam `crop=288:215:1632:640` -> 600x448 with white border at (236,1290).
- Hook box (PNG) at y 255 for the first 3.6 s. End card (logo + WISHLIST ON STEAM, opaque) over the game area for the
  last line; face cam hidden then, because the source's own end card sits in the cam corner.

## Known limits / next time
- Burned-in captions show only 3-4 words and can't be restyled; music bed can't be replaced (voice not separable).
- Face cam is a 288 px corner upscaled 2x: a bit soft. Raw from the PC fixes it.
- Cuts follow whisper times: some Shorts start mid-phrase; no repeated-take scan (run `final_check.py` style checks if raw).
- Not posted. Posting rules: `video/README.md` (show title + caption, wait for a yes).
