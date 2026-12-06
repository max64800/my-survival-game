# Dwarf Shorts: owner feedback on Shorts 063-076 (Dec 6, 2026), HARD

1. **No dead air: every pause 0.3 s max (0.5 s at most).** Cut quiet stretches everywhere, also at the start and end of
   each cut piece (that's where most pauses hid in v3). **Measure before handing over:** `video/work/dec06/gaps.py 0.4`
   lists every pause left in the cut talk; it must be empty.
2. **Repeated phrase = keep only the SECOND take.** Whisper often hides the first take (it merges both into one
   stretched word). Check: a word longer than ~1 s, or a voice block with no words, means a hidden retake.
   Re-transcribe that short piece on its own (`condition_on_previous_text=False`) to see both takes.
3. **Talk 1.2x faster** (`SPEED = 1.2`, pitch kept).
4. **Upbeat music, never sleepy.** Lively CC0 medieval/orchestral tracks (raw/music_cc0), start past quiet intros (`music_ss`).
5. **The LOGO zooms on the ending:** small on "Wishlist", one zoom step on each of "Dwarves", "Never", "Fall";
   on "Fall" it is almost full width but never past the screen edge. The spoken word sits under it at normal size.
6. **Game footage must be colourful:** decode with the bt709 matrix + the curves/saturation grade (no grey look).
7. **No frozen footage:** check every shot moves (tower rebuilds, loading, menus, bag/chest screens are out).
8. **Captions appear only when the word is said** (never early).
