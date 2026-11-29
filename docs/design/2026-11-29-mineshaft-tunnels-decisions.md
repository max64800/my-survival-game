# F983 Mineshaft tunnels — decisions (Nov 29)

| Decision | Choice | Why | Revisit when |
|---|---|---|---|
| How many | ~28% of room-to-room tunnels (layout 20+ only), own dice per tunnel | owner: "25-30%"; own dice so nothing else in the world moves | owner says too many / too few |
| Tunnel shape | new passage kind `MINE`: flat floor, straight walls, flat-ish ceiling, ~3.8 m wide, ~3.4 m tall, calm walls | owner picked "dug-out shape"; frames fit snugly | frames float or poke through |
| Path | keeps the same wander points as the tunnel it replaces | straightening could cut through ruins/dungeon rock | owner wants straighter shafts |
| Timber | a frame (two posts + cap) every ~4 m, some cracked, now and then one fallen; not inside rooms, ruins, dungeon rock, bridges | owner: beams and supports along the walls | |
| Junk | scenery from models we have (carts, rails, broken picks, shovels, lamps, timber stacks); now and then a searchable crate/cart (LootProps) | owner picked "mostly looks, some loot" | |
| Ladder shafts | 2-4 per zone: a 2 x 2 m shaft from a high mineshaft down to a lower tunnel, root wood ladder pieces on one wall (2 m out of the top to step off, like Old Pell's) | owner picked "shortcut shafts"; the normal way still exists | players miss them / fall in |
| Climbing | `MineshaftField.ladder_at(pos)`, checked by `dwarf._ladder_here()` like Old Pell's | same feel as every other ladder | |
| Frame height | each frame measures the real floor and ceiling and stretches (0.85-1.4x) to touch the roof; no rock wall within 3.3 m = no frame | first frames floated or poked through the rock | |
| Whole shaft climbs | standing anywhere in the shaft counts as on the ladder; the tunnel stubs stop at the ladder wall so you walk straight into it | robot slid off sideways and walked past the ladder | |
| Mine tunnels join crisply | mine pieces blend with each other at 0.8 m, then with the cave at the normal 3 m | normal blending made overlapping pieces bulge, so frames had no wall to stand on | |
| New models | Blender script, workbench style: tunnel frame, cracked frame, fallen frame, shaft collar | owner picked "reuse + a few new" | |
| Co-op | everything comes from the world seed (every player makes the same mineshafts); loot goes through the existing LootProps host check | request → host approves → everyone updates | |

## Open / deferred
- Rails along the floor: only short broken pieces at first (a full rail line would be "all over the place").
