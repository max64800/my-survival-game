# Ginger leather beard clearance

The owner showed leather crossing Ginger's beard from the front. The rebuilt idle close-up did not reproduce the full obstruction. A depth check found 241 samples behind the coat on Run frame 6. The initial report rounded six on Walk frame 15 down to zero percent. Switched to raw counts and adjusted the walking blend.

In tools/dwarf_v3/armor.js added a paired hair and band shape for Ginger with the leather helmet. viewer.js blends it with effort and supports #leather for a paused face close-up. Rebuilt Dwarves V3.html. Documented the regression in the visual guide.

New check_beard.mjs passed 177 frames with zero flagged samples after the walking change. It compares selected front vertices in a 1 cm grid. It cannot prove clearance at every triangle, lining, angle or transition. Reviewed idle and running frames in Chrome. Checked switching to copper and back. No game changes or Godot tests.
