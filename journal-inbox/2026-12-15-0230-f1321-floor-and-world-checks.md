# F1321 · Floor cut and world check fixes

The original floor test found a 0.62 m ridge where the four round digs met. An independent calculation reproduced it and showed why a center cut removes the ridge. The floor and foundation plan now checks that center and uses the existing host dig when there is a bump. Fill costs and saved edit formats are unchanged. The tall-bump fixture uses a separate spot outside the two placed floors. The focused test passed its dip, dirt cost, bump and steepness checks in Godot 4.7.2. The owner was invited to playtest.

The POI check now counts secret-cave chest rewards and verifies each ruin or camp's own chest and loot. The tunnel wall check measures each tunnel instead of counting floor wear from other tunnels crossing it. The breadcrumb test measures straight-line distance between the same snapped road endpoints as the route. These focused checks passed. Hammerfall's enemy placement check passed as part of the all-dungeon check.

Replaying the rebuilding chest and spike tests in suite order produced no chest refresh error. The spike case passed. The related tower rebuild case reported a 263 ms step against its 80 ms limit in this run, after passing in the original quick suite. The timing check stays in place. All runs used isolated scratch data. A fresh quick and full suite are pending.
