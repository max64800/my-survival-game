# Leather shoulder surface

The owner circled the area from shoulder to shoulder on Blond. Interpreted this as a distinct top layer with interrupted straps. My initial close-up showed a smaller mismatch than the screenshot. The shirt lining, coat and yoke had separate grain and stitching. Matching their patterns and adjusting the overlap shadow alone left a dark band.

Shared shoulderLeather and blendShoulderLight in tools/dwarf_v3/armor.js and tailor.js. Applied a common curved normal in chest space and blended the upper panels to one matte finish using the preview light directions. Retained the collar geometry, dyes, beard fit and sleeve trim. Revisit that finish if preview lighting changes. Rebuilt Dwarves V3.html. Updated the visual guide.

Compared Blond at a high front angle in offline Chrome. Local armor-motion sampled 48 fits and check_beard.mjs passed 177 frames during iteration. Those checks measure motion and clearance, not surface appearance. No game integration or Godot tests.
