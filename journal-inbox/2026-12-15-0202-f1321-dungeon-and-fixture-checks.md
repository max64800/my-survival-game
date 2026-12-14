# F1321 · Hammerfall room restoration and focused test fixes

The first Mac quick run passed 1,491 of 1,526 checks, with 35 failures and 171 slow checks skipped. A later Hammerfall plan had lost the four shaped rooms the owner approved in F1304. Reapplied the existing room shape rules to the current plan without regenerating the dungeon. The four shape records match the original approved plan. All prop, creature and chest indexes and identities were preserved. Comparisons found 25 adjusted props, one moved creature and no changed chests. The wall-seat check found no loose hung pieces before or after.

All five dungeon shape checks passed. Hammerfall's plan, stair walk and wrecked appearance checks passed in focused runs. The Pell pipe rack check now measures its front, because its mount puts the center at the wall line. The Ember Deep hood check now verifies vertical contact, yaw and supported overlap with the hearth after the wall-seating change. The historical cave shape test checks the three shapes used by its layout. Both tests passed. Captain wall charge passed against a fixed physical wall. The knockdown check passed with one clock driving each part of its fixture, including the original 2.5-second boundary.

The restored rooms were announced for playtest. The fresh quick and full suites are still pending. All game checks used the scratch profile on Godot 4.7.2.
