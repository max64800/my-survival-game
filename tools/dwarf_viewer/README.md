# Dwarf weapon review

Open the standalone Dwarf Weapons.html at the project root in a current browser. It contains recorded poses, the default body and the copper equipment set. It works offline. Drag to orbit, use the wheel to zoom and use the arrow keys to inspect frames. The impact button uses the combat timing for the selected move.

To refresh after changing the rig, run these from the project root with the Godot 4 console executable and the existing video/editor/motion Node dependencies.

```
godot --headless --audio-driver Dummy --fixed-fps 30 --path . --script res://tools/asset_forge/dwarf_anim_export.gd -- res://tools/dwarf_viewer/player.glb review=1 tools=1
node tools/dwarf_viewer/build.cjs
```

The exported player.glb is an intermediate file. Full combo plays the light attacks in sequence at their game timings. Next hit steps through the approximate contact frames in a combo. Sword also includes Run to walk. The remaining clips are recorded individually. Live input can change the timing of transitions.
