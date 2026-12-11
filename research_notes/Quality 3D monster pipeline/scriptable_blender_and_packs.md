# Scriptable Blender techniques and free creature packs for a stylized monster pipeline

Scope: what a coding agent can drive in Blender 4.x/5.x via `blender -b --python script.py`, and which free packs could be kitbashed. Research budget was about 13 tool calls, so several API points are marked **unverified** (from general knowledge, not confirmed by a source in this session). Check them in a real Blender console before relying on them.

## 1. Free creature packs (kitbash sources)

### Quaternius "Ultimate Monsters" (50 monsters, animated)
- **Licence: CC0.** Page says "free to use in personal and commercial projects." — [Quaternius pack page](https://quaternius.com/packs/ultimatemonsters.html); also listed on [Sketchfab](https://sketchfab.com/3d-models/ultimate-monsters-pack-fd72e114d119488da71fe3a16f216c4f)
- Formats: FBX, OBJ, Blend, glTF (per the page).
- 50 models, "fully animated." Sketchfab lists attack, death, run, walk and more.
- **Rig not confirmed.** The page does not say "rigged"; animations imply a skeleton. Check the downloaded files before planning retargeting.
- Smaller CC0 option: Quaternius "LowPoly Animated Monsters" — [itch.io](https://quaternius.itch.io/lowpoly-animated-monsters) (CC0 per search snippet; FBX/OBJ/Blend).
- Style fit: Quaternius is low-poly, soft-colour. It is close to "stylized," but not hand-painted chunky rock. Use as a proportion/silhouette reference or as a base to reshape and repaint.

### KayKit Character Pack: Skeletons (golem candidate)
- **Licence: CC0 1.0** ("Free for personal and commercial use, no attribution required") — [KayKit Skeletons on itch.io](https://kaylousberg.itch.io/kaykit-skeletons). The author asks that you "don't resell unmodified copies or claim them as your own." That is a request, not a CC0 term.
- Tiers on that page:
  - Free: 4 skeletons (Warrior, Rogue, Mage, Minion) with a few accessories.
  - Extra, $7.95+: adds the **Skeleton Golem** ("big bulky Skeleton Golem, perfect for use as a boss enemy") and a Necromancer, plus an alternative texture.
  - Source, $11.95+: .blend files with all 6 characters, 50+ accessories, 75 animations.
- **Conflict:** the search snippet called the whole Skeletons pack "free." The fetched page puts the golem behind the paid tier. Confirm before downloading. Only the free tier is guaranteed free.
- Rigged and animated: yes, "fully rigged and animated," and works with the free KayKit Character Animations pack.
- Formats: FBX and glTF (Godot-compatible).
- Style: KayKit is chunky, bevelled, hand-painted-looking. It is the closest free match to our house style of the packs found. The golem is skeleton-themed, not rock, so it is a reshape candidate (strip the bones, rebuild as stone chunks), not a drop-in.

### Other free sources (not checked in this session)
- Kenney, Poly Pizza, OpenGameArt, Sketchfab CC0 filters: not searched. Use only after checking each licence page.
- Any "golem" or rock-creature pack specifically: **none found yet.** The rock-creature lead is still open (gap).

## 2. Scriptable Blender techniques

### 2a. Rock / chiselled form generation
- **Geometry Nodes rock generators** (drive via `modifier` setup in script):
  - YASRG ("Yet Another Stylized Rock Generator"): Geometry Nodes, pure Python, open-source (GPL per listing), targets Blender 4.5 LTS+. Free and node-based. Best free fit found. — [Superhive listing](https://superhivemarket.com/products/yetanotherstylizedrockgenerator). Verify the price on the page.
  - 5by4 "Stylized Rock Generator": free, but the listing does not say it is Geometry Nodes-based. Check before use. — [itch.io](https://5by4.itch.io/stylized-rock-generator)
  - Paid options (Superhive/Blender Market, roughly $7–9): not for us unless free ones fail.
- **Pitfall:** Geometry Nodes must be applied (`bpy.ops.object.modifier_apply`) or the mesh exported with the modifier evaluated, or glTF export gets nothing.
- **Cell Fracture addon / Voronoi fracture:** not verified in this session. Commonly used for chunky stone pieces. Widely known to produce many small planar pieces, which then need bevel and decimate.
- **Boolean planar cuts:** build a cutter from a plane, run `Boolean` modifier with `EXACT` solver, and apply. Known pitfalls (from general knowledge): many cuts make slow, non-manifold results. Apply each cut in order.

### 2b. Remesh, multires, decimate
- **Voxel remesh:** `bpy.types.RemeshModifier` (mode `VOXEL`, `voxel_size`) — [API docs (5.x)](https://docs.blender.org/api/5.3/bpy.types.RemeshModifier.html). The operator name `bpy.ops.object.voxel_remesh` was not confirmed by search; use the modifier API. Pitfalls:
  - Needs a closed (watertight) volume. Open meshes give garbage. Fill holes first. (Source: Blender sculpt manual, [Adaptive Resolution / remesh notes](https://docs.blender.org/manual/en/dev/sculpt_paint/sculpting/introduction/adaptive.html).)
  - Voxel size smaller than holes makes problems.
- **Multires:** `Multiresolution` modifier; `bpy.ops.object.multires_subdivide()` adds a level; `bpy.ops.object.multires_base_apply()` applies base. Pitfalls:
  - Base mesh should be mostly quads, not non-manifold.
  - Multires can only be moved to the stack position below any geometry-changing modifier. Keep generator/boolean modifiers **below** it, or apply them first. ([Multires docs](https://docs.blender.org/manual/de/2.80/_sources/modeling/modifiers/generate/multiresolution.rst.txt))
- **Decimate planar:** `Decimate` modifier, `DECIMATE`/planar mode. Use before baking to keep low-poly counts. Not separately verified here; general knowledge.
- **Bevel + weighted normals:** `Bevel` modifier with harden normals / `WeightedNormal` modifier. Gives the "hand-cut" look on hard edges. Known pitfall: needs Auto Smooth (old versions) or the 4.1+ custom-normal workflow. Check the version.

### 2c. Displacement from height maps
- `Displace` modifier with a `Texture` (image or noise) and a `Subdivision` base. Works headless.
- Pitfall: needs enough subdivision before displacement, or it looks like crumpled paper. Subdivide first.

### 2d. Sculpting from script
- `bpy.ops.sculpt.*` operators: the official API lists them (see [5.0 sculpt operators](https://docs.blender.org/api/5.0/bpy.ops.sculpt.html)). Search found **no source** saying they run in background mode.
- **Unverified (general knowledge):** stroke operators need an active 3D viewport and stroke input, so they usually fail under `blender -b`. Treat scripted sculpting as **not reliable headless**. Use direct mesh edits (vertex offsets with `bmesh`, `Displace`, noise) instead.

### 2e. Baking (high-poly to low-poly, and procedural stylized shading)
- `bpy.ops.object.bake(type=...)` works in background mode. Confirmed by a bug report that `bpy.ops.object.bake(type='NORMAL')` bakes correctly. Setting `scene.cycles.bake_type` alone did **not** work in that report. ([Blender API docs for BakeSettings](https://docs.blender.org/api/blender_python_api_current/bpy.types.BakeSettings.html))
- Pitfall: the image must be assigned to the material's Image Texture node and be the active node before baking, or the bake writes nothing.
- Pitfall: bake needs the target UVs to exist and not overlap.
- **Curvature / pointiness / cavity:** not confirmed by a source. From general knowledge: `bpy.ops.object.bake` has types such as `AO`, `NORMAL`, `DIFFUSE`, `EMIT`. There is no dedicated pointiness type. Pointiness is baked by building a shader with a Geometry node's Pointiness output into an Emission shader, then baking `EMIT`. Mark **unverified**.
- Procedural stylized look (plan, not verified): bake AO and normal, then combine in a material: a colour ramp on AO (darken crevices), a pointiness/curvature mask for edge highlights, a Gradient/Object-space top-light, and a noise colour variation. Bake the combined result to one texture for glTF export.

### 2f. Projection texture painting from concept art
- **UV Project modifier** (`UV Project`, with a camera object as projector) and "Project from view" in edit mode (`bpy.ops.uv.project_from_view`). Known pitfalls (general knowledge):
  - Occlusion: faces behind the projector get the wrong colour. Hide back faces or project per side.
  - Seams: blend front/side/back by normal angle (dot product of normal and view direction) to avoid hard lines.
- **StableProjectorz:** free Windows app using Stable Diffusion via Automatic1111; standalone, not a Blender add-on. **Licence not confirmed**; check its GitHub LICENSE file. — [GitHub](https://github.com/IgorAherne/StableProjectorz)
- **StableGen:** Blender add-on, GPL-3.0 — [GitHub](https://github.com/Zaws77/StableGen). Does AI texturing inside Blender. Uses generative models, so review licences of the model weights too.
- Given our rule that the owner wants hand-painted, we do not need a generative texturer. Painted projection is only useful for placing concept-art detail.

### 2g. AI meshes (TRELLIS / Hunyuan) as high-poly source
- Auto-retopology options callable from script:
  - `bpy.ops.object.quadriflow_remesh` exists in the API (bpy.ops.object). Pitfalls from bug tracker: it can crash on non-manifold input ([T70095](https://developer.blender.org/T70095)), fails on some models ([T70608](https://developer.blender.org/T70608)), and looping it over objects in one script misbehaves after the first one or two ([T71871](https://developer.blender.org/T71871)). Background-mode behaviour not confirmed. Test one object at a time.
  - Instant Meshes: BSD-3-Clause per FreeBSD ports listing (not confirmed upstream); command line exists but is limited. Upstream LICENSE should be checked at wjakob/instant-meshes. [Smithsonian tool page](https://smithsonian.github.io/dpo-cook/tools/instant-meshes)
  - Voxel remesh + Decimate: safest headless path (see 2b). Needs watertight input.
- Recommended order: voxel remesh the AI mesh, decimate planar, then bake normal/AO from the high to the low.

## 3. Pitfalls for the agent (summary)
1. Use `blender -b` with a fixed script; always save `.blend` and export `.glb` in the same run.
2. Geometry Nodes, Booleans and Multires: apply before export.
3. Sculpt operators: avoid headless. Use bmesh and modifiers.
4. Bake: assign target image to active Image Texture node; use one UV island set per material.
5. QuadriFlow: one object per run; check watertight first.
6. glTF export: apply all modifiers, check normals (`WeightedNormal` often breaks on export; bake normals instead).
7. Licence check on every pack download; log in `CREDITS.md` per the project rule.

## 4. Gaps (not answered)
- No verified source for pointiness/curvature bake types in `bpy.ops.object.bake` (Blender 4.x/5.x). Needs a check in the Blender console.
- No verified source that `bpy.ops.sculpt` is unusable headless. Test directly.
- No verified source on `bpy.ops.object.voxel_remesh` name. Use the `RemeshModifier` API.
- No verified background-mode behaviour for `quadriflow_remesh` in current Blender.
- No free rock-creature or golem pack found yet. Next to search: "CC0 rock golem 3D model", Sketchfab CC0 filter, OpenGameArt "golem", Kenney "dungeon" packs.
- YASRG price and licence not confirmed on its page.
- StableProjectorz licence not confirmed.
- Quaternius rig status not confirmed (check downloaded files).
- KayKit golem: free or paid tier, confirm on itch.io page before download.

## 5. Recommended next steps (for the project)
1. Test one Blender script headless: Remesh modifier (voxel) on a primitive, then `bpy.ops.object.bake(type='AO')` to an image. Confirm it runs in `blender -b`.
2. Test the pointiness-to-EMIT bake in the same way.
3. Download the Quaternius Ultimate Monsters blend file (CC0) and check for a rig, to decide whether to kitbash its bodies.
4. Confirm the KayKit golem tier. If paid tier is needed, decide with the owner first (paid assets are fine if licence allows, but the owner decides spending).
</content>
