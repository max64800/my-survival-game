# F1320 · Mac Cinderhold route

Measured on an Apple M3, Metal Forward+, High at 1600×900 and render scale 1.0. Used seed 42, layout 30, the Zone 1 robot with monsters enabled and only Cinderhold selected. The game reached ready in 185.8 s. Planning, dungeon model preparation and the remaining cave decoration work took 85.4 s, 19.0 s and 38.5 s. That start includes existing cache entries.

| Place | Average FPS | 1% low | Worst measured frame |
| --- | ---: | ---: | ---: |
| Start cave | 33 | 26 | 43 ms |
| Cinderhold dock | 18 | 7 | 135 ms |
| Throne room, King seated | 9 | 8 | 132 ms |
| Iron King fight | 10 | 4 | 251 ms |

The separate arrival windows recorded 527 ms at the dock and 357 ms at the throne room. The terrain-ready wait reached its 20 s limit in both rooms, so the dungeon FPS figures are provisional. The dock’s largest frame registered no new shaders or nodes. The throne approach compiled two specialized shaders, and the fight logged another 238 ms compilation spike. The Metal viewport reported zero GPU timing, so there is no CPU/GPU comparison for the longest frames.

The Mac had 10,890 uncompressed model textures according to its generated import settings. Restored those local settings. The full texture job was still progressing slowly and was paused so the final floor meshes, screenshots and game tests could use the shared slot. A repeat after the cache refresh is still open.
