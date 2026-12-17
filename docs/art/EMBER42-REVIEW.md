# Ember, seed 42

Use this private pilot in a fresh chat on the Windows machine. The base is c67b66fd (c0b5d0ee^). No merge into 3a0d78c7 or its uncommitted work. Keep seed 42, layout 31 and the first natural cavern. Preserve other chats and real saves.

## Next visual review

- Extract Seed42-Windows.zip to a short writable path. Use the official Godot 4.7.2 stable x64 editor. Run Compare.cmd and inspect the matched views at gameplay size. Inspect engine.log for import and shader errors first. Review frames.csv for the walk and the separate paused shots.
- Play.cmd opens a muted test world. [ toggles the pilot. ] saves a pair from the player camera. Preserve the original if it wins. Review the approach to the tower first, then the main tree, steps, lighting on the dwarf and enemies in motion. Check stars, rock relief, branch contact, foliage overhangs and the path while digging. Give the owner one short visual review using actual captures.
- Neither Blender inspection nor headless Godot established visual acceptance. The target remains a mature, imperfect, warm underground kingdom with restrained glow. Avoid smooth toys, blue washes, repeated blocks, floating steps, rocks through trees and losing the hero design. No wider rollout.
- The Mac sandbox could run Godot without a display. A windowed launch exited before a frame. Check native performance on the PC. F1321 covers pre-existing carved shrine failures away from spawn. One run emitted RID errors from dungeon_build.gd before the pilot initialized. Inspect repeat runs.

## Implementation

The switch lives in src/art/ember42.gd. See src/art/ember_detail.gd for creature swaps, src/debug/ember_check.gd for the automated walk and cameras and tests/test_ember42.gd for the focused regression. Detailing preserves the original moving parts, cave collision, tower kit and trunk colliders. Cave pendants and new high branches are visual geometry. Only the three starting creature families have rebuilt surfaces.

To regenerate assets, run tools/ember/survey.gd from the game in headless Godot, then tools/ember/forge.py in background Blender, then tools/ember/bake.gd in Godot. Keep the engine and Blender working directory at the project root. Run tools/ember/materials.py and tools/ember/pack.gd for stone. Run tools/ember/roads.gd for the trail mask. The game loads baked resources directly. The PC archive includes the pilot and focused test, while the Mac workspace keeps the full test suite.
