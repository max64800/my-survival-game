# Leather shoulder fit

The owner marked the raised edge and split straps on Ginger from the front and above the side. My earlier full-width yoke still looked like added shoulder pads. Matching the shaders alone failed because the geometry overlapped and the straps followed different joints.

Narrowed the mesh to a stand collar in tools/dwarf_v3/armor.js. The fitted coat and lining cover the sleeves. Both use the same moving collarbone and arm frame for the strap path and stitch spacing in armor.js and tailor.js. Kept the dyes, beard fit and cape anchors. Updated docs/art/DWARF-VISUAL-GUIDE.md and rebuilt Dwarves V3.html.

Extended check_beard.mjs to check all four collar widths against the strap in the rest pose. It passed along with 177 sampled Ginger frames. Local armor-motion sampled 48 fits. Offline Chrome checked the marked angles, lineup and movement with frame stepping and playback. This is sampled viewer verification, not a full collision test or a Godot change.
