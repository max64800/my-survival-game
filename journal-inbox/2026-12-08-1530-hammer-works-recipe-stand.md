## Dec 8: Hammer Works' recipe stand turned around

**What we did:** While fixing F1255 (Ember Deep's recipe stand faced the wall), Claude saw the Hammer Works' stand had the
same mistake (yaw 180 on a north wall). The owner OK'd turning it. Stand and scroll now use yaw 0, so they face into the treasury.

**Hurdles:**
- Running `make_hammerfall.py` again scattered the junk (bones, rubble, buckets) in different spots and reordered the wall
  pieces. That would have been a 640-line change to the map for a 1-word fix. Claude kept the saved map and changed only
  the stand's and scroll's lines (8 lines).
- `test_hammerfall_bosses.test_three_burning_rings_and_his_rage` fails. That comes from another chat's unsaved boss work, not this change.

**Lesson:** a north-wall item that should face into the room uses yaw 0 (west 90, east 270, south 180). If a dungeon script
doesn't give the same map twice, patch the saved map by hand rather than committing a reshuffle.
