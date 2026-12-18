# Workshop III materials

The reference pieces are the single and twin smelters, stone oven, anvil, bellows, chopping block and copper drip basin. Their local wear stays in forged_goods.gdshader. A shared material pass applies to other 3D artwork. This is a surface treatment. Asset silhouettes, imported GLBs, pivots, rigging, collision and gameplay data stay intact.

## Integration

- hand_wear.gdshaderinc holds the model-space cuts, chipped pigment, softened fibres and edge highlights. It attenuates fine detail as the pixel footprint grows. The shared shader uses no extra texture reads.
- hand_wear.gd maps source material names to profiles and caches replacements on imported models. worn_import.gdshader samples the existing paint, normal, metallic, roughness and light maps. Leave transparent cutouts, glass, eyes, frost and unlit effects with their dedicated materials. Keep alpha masks and emission intact.
- CameraFade and MergedLook store the profile above the original two flag bits. Single and merged surfaces use the same finish without splitting a batch. Rootwood, Stonehold, Hearthbrick, dungeon and workshop materials keep their original techniques underneath.
- Cloth on moving outfits uses the bind pose. Gameplay shaders for terrain, capes and plants use their own existing masks. The project retains the Ember42 pilot switch, which controls its original scene details independently.

## Reproduction

Run the project with Godot 4.7.2. Use the normal isolated launch flags and quiet runner. For an inventory of imported GLBs use the headless script res://tools/material_audit.gd. An eligible model has at least one surface accepted by the material converter. This count measures source compatibility, not runtime use.

For 960 by 720 captures use res://tools/material_gallery.gd with HOLD_OUT set to an empty directory and WEAR_REVIEW unset. The raw folder holds the original six direct imports. For comparison use tools/hold_album.py with baseline, current and output folders followed by --workshop. Keep the old views of the other 24 samples from the previous revision. Set WEAR_REVIEW to the resulting directory of JPEGs to run the interactive gallery in the same script. Left and right switch subjects, space opens the comparison, and the mouse controls the view.

Run the seed 42 layout 31 pilot for the in-world check. Both sides of the pilot use the installed material code. Its A/B labels refer to the Ember42 switch, so those frames cannot measure the cost of this patch alone.
