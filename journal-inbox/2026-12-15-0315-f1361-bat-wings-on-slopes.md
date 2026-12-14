# F1361 · Bat wings on sloped ground

The corpse ray now uses the contact plane for wings and webs on a slope. The existing score measures distance to that surface. Flat ground and snail eye stalks use their original height comparisons.

The regression fixture failed with the old code. The downhill wing tip floated 49 cm above the ramp and the uphill tip clipped 36 cm into it. The revised solver passed both tip contacts and surface clearance. The existing flat-ground bat and beetle death tests passed in the first focused group.

The first grouped snail check reported four grazing points on a stalk tip. Kept the exact original arithmetic for non-wing parts and replayed the snail case on old and updated code. Both standalone checks passed. The test runner still reported its existing leaked-resource messages during teardown.
