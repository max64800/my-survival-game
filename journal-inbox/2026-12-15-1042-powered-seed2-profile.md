# F1320 · Cold seed 2 on AC power

Ran Godot 4.7.2 on an Apple M3 with a fresh isolated layout 30 profile. The world picked variant 0 and planned all 12 dungeons in 148.3 s. Ruin placement took 66.8 s and walking-route repair took 66.5 s. The interrupted low-battery suite recorded 547.8 s and 518.5 s for the same phases. Ordinary trail planning also fell from 42.9 s to 4.8 s. The trace shows a broad slowdown in the overnight run. It does not isolate battery throttling from other machine conditions.

Prow Hall took 14.8 s and Twin Gate took 14.2 s. Those two searches accounted for 43% of the ruin phase. The walking repair spent 43.1 s in the reachability scans from the starting cave and 14.4 s scanning areas cut off from it. Route candidate scoring took only a few seconds. The repair added nine pieces over four rounds. The probe was isolated from game saves and left the source tree untouched. The raw trace and an unverified optimization patch are in the ignored F1321 scratch folder.

The texture audit found 7,674 model JPG imports still pointing to a general texture and 4,402 compressed JPG imports with usable artifacts. Resumed the full import on AC power. The same High 1600×900 Cinderhold and Iron King robot remains queued after import.
