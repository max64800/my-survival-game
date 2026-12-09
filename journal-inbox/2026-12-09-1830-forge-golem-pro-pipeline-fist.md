# Forge Golem: research + the "pro way" stone fist (F1305)

**What we did**
- Owner rated the hand-built golem 1/10 ("Play-Doh Roblox"). Claude ran a deep research job on how real artists make stylized monsters
  (report: `reports/Quality 3D monster pipeline.md`, not committed).
- Main lesson: stylized stone looks good when it is **chopped into flat faces with soft rounded edges**, then a detailed copy is
  **baked** onto a simple model, then **painted** (light top, dark bottom, worn light edges, dark hollows, speckles).
  Soft round lumps = Play-Doh; flat single colours = Roblox. Picture-to-3D AI tools are only rough guides (the best ones need a much bigger
  graphics card, and Hunyuan's licence excludes the EU/UK).
- New script `tools/asset_forge/golem_chunk_test.py`: every stone = low model (~350 triangles) + detailed copy (chips, cracks, bumps),
  baked normal/AO/edge masks, then painted with numpy. Seven stones, a rusty iron band with rivets (it measures the stone so it hugs it)
  and an ember heart glowing through the seam make a golem fist.

**Mistakes and hurdles**
- Test chunk try 1: Voronoi cracks covered the whole stone like floor tiles. Try 2: the cracks vanished (the gate was too strict). Fix: hand-placed
  wobbly crack lines that taper out.
- Round dents read as moon craters. Fix: dents only for metal (hammer marks); chips only on the sharpest 5% of edges, made shallow.
- Adding vertex colour layers in bmesh made the old vertex list invalid (ReferenceError). Fix: loop over `hb.verts` again after adding layers.
- A text-replace script stopped on one line that didn't match, so the next render used the old settings. Claude noticed and re-ran it.
- Forearm as one block looked like a hat; split into 2 stones. The first glow core was a big lamp in a V-shaped gap; made it a thin, dim sheet.
- Too many small cuts made the stones look like gems: fewer cuts + bigger bevel = chunkier.

**Where it stands**
Fist about 7/10 vs the concept. Next: build the whole golem (body, head, arms, legs) with this script, then the fight code.
