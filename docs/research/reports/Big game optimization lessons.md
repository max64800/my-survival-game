# Big game optimization lessons, and what they mean for us

Date: 2026-11-29. Research by web search and page reading. Not committed.

Plain words first: a **draw call** is one "please draw this" order the CPU sends to the GPU. Thousands of them cost time even when each piece is small. A **LOD** (level of detail) is a cheaper copy of a model used far away. An **impostor** is a flat picture that stands in for a far-away object. **HLOD** (hierarchical LOD) is one cheap stand-in for a whole group of far-away objects. **Occlusion culling** skips things hidden behind walls.

Honesty note: several sources were unreachable (Guerrilla streaming pages and the Cyberpunk slide PDF returned 504 errors), and the GDC Vault pages are members-only. Where a claim comes from a search snippet or a mod author, it is marked "unverified".

---

## 1. Per-game lessons

### 7 Days to Die (voxel, building, LOD)
Public technical detail is thin. The only 2026 article found covers the Unity 1.0 move and lighting, not meshing or LOD.
- Voxel meshing uses greedy meshing: merge neighbouring flat faces of the same material into bigger quads. Source: [Voxel Meshing in Exile](https://thenumbat.github.io/Voxel-Meshing-in-Exile) (general technique, not 7DTD code).
- Remeshing cost grows with chunk size, so chunks cannot be too big. Source: [Making meshes done right](https://untodesu.itch.io/voxelius/devlog/831851/making-meshes-done-right) (developer write-up, unverified for 7DTD).
- Structural-integrity cost: not researched in depth; no public source found. Treat as unknown.
- Source for the 1.0 context: [7 Days to Die 1.0 technical leap (foro3d, May 2026)](https://foro3d.com/en/2026/mayo/7-days-to-die-10-el-salto-tecnico-de-un-voxel-veterano-en-unity.html).

### Conan Exiles (big player bases, building pieces)
- Funcom hand-optimized 140 destructible building pieces after Unreal's automatic reduction was not good enough. Average polygon cut: 86%. Example: a destructible wall went from 39,205 to 6,527 triangles. Source: [Weekly community letter, optimizations](https://www.conanexiles.com/?p=3042).
- Fewer point lights (brighter torches) gave framerate back. Same source.
- Building load was reworked so nearby pieces load faster. Same source.
- Patch notes list "Building Optimizations" (2018 test patch) with no detail. Source: [Testlive patch 21.12.2018](https://forums.funcom.com/t/testlive-patch-21-12-2018-purge-fixes-and-building-optimizations/49442).
- Merging/HLOD for player bases: not found in public sources.

### Valheim (building pieces, zones) — community mods only, unverified
- Mods merge static decoration meshes in 32x32 grids to cut draw calls on big bases. Source: [ValheimBuildOptimization (Thunderstore)](https://thunderstore.io/c/valheim/p/RockBreaker/ValheimBuildOptimization/v/0.5.5/).
- Mods put static building pieces to "sleep" after 2 idle frames, freeing CPU. Source: same page family, changelog.
- A mod author reports about 20 to 55 FPS on a 24,000-instance base. Unverified, mod author's own test. Source: [Valheim Performance Overhaul](https://new.thunderstore.io/c/valheim/p/Skarif/ValheimPerformanceOverhaul/).
- The world is cut into 64 m zones. Source: [server performance guide](https://xgamingserver.com/docs/valheim/server-performance) (not official).

### Enshrouded (voxel + building)
- Keen uses its own "Holistic Engine". No GDC talk on its voxel renderer was found. Source: [Technical analysis of Enshrouded's Holistic Engine (foro3d, Mar 2026)](https://foro3d.com/en/2026/march/technical-analysis-of-the-holistic-engine-from-enshrouded.html) (says long-draw-distance efficiency is a major challenge; no answer given).
- Post-1.0 patch notes list many performance fixes; no specifics pulled. Source: [PCGH Enshrouded 1.0 test](https://www.pcgameshardware.de/Enshrouded-Spiel-74267/Specials/1-0-Technik-Test-Benchmarks-Release-1556566/).
- Academic cousin with numbers: Aokana (below).

### Cyberpunk 2077 (REDengine 4: streaming, crowds, LOD)
- Crowd and animation work is skipped when occluded, except within about 5 m of the player. Animation streaming has a fixed budget (about 40 MB for roughly 3,000 to 4,000 animations). Resource loading runs at the lowest job priority, and no frame-critical job may wait on streaming. Source: [GDC 2024 "Anatomy of a Frame", slides by Charles Tremblay](https://media.gdcvault.com/gdc2024/Slides/GDC+slide+presentations/Tremblay_Charles_Anatomy_of_a.pdf) (figures taken from a search summary, unverified against the PDF).
- Everything is a job, thousands of jobs per frame. Source: [GDC 2024 "The Job System in Cyberpunk 2077"](https://schedule.gdconf.com/session/the-job-system-in-cyberpunk-2077-scaling-night-city-on-the-cpu/899530) (session description).
- The world is built from prefabs and streamed per system. Source: [GDC 2023 "Building Night City: The Technology"](https://gdcvault.com/play/1028981/Building-Night-City-The-Technology) (members-only; summary only).
- CDPR's rule of thumb (per German press): general streaming rules cover about 95% of cases, with hand control for the rest. Source: [PCGH Cyberpunk Gamescom tech info](https://www.pcgameshardware.de/Cyberpunk-2077-Spiel-20697/Specials/Gamescom-Technikinfos-1328835/) (unverified).

### GTA V / GTA VI (public info)
- Public detail is mostly from fan-compiled sources, marked speculative.
- Discrete LOD (swap models at set distances, with fades), HLOD (merge far city blocks into one proxy), and imposters are standard. Source: [LOD Systems in GTA VI (unofficial report)](https://rockstar-files.pages.dev/reports/04_technical/0320_LOD_Systems.html).
- RDR2-style HLOD: far towns batched into "a handful of draw calls". Same unofficial source.

### Horizon Zero Dawn (Decima: GPU-driven placement, streaming)
- Visibility: a hierarchy of objects is culled quickly, with batch rendering added after shipping. Sources: [Decima visibility talk](https://www.guerrilla-games.com/read/decima-engine-visibility-in-horizon-zero-dawn) (page timed out during research; points only from search summary) and [Streaming the World of HZD](https://guerrilla-games.com/read/Streaming-the-World-of-Horizon-Zero-Dawn) (timed out; not read).
- GPU-based run-time procedural placement: plants and props placed on the GPU near the camera. Source: [GDC 2017 talk listing](https://gdcvault.com/play/1024120/GPU-Based-Run-Time-Procedural).
- Our takeaway: visibility and streaming decisions are made on large batches of objects, not one by one. Numbers were not retrieved.

### Red Dead Redemption 2 (streaming, foliage, LOD)
- Multi-tier discrete LOD with HLOD clusters for far towns. Imposter cards and baked silhouettes at extreme distance. Terrain tiles drop to a few thousand triangles per km. Source: [LOD Systems (unofficial)](https://rockstar-files.pages.dev/reports/04_technical/0320_LOD_Systems.html).
- Fog and atmosphere hide the LOD pop. Same source.
- No primary GDC talk on foliage LOD was found.

### Adjacent research: Aokana (voxel GPU renderer, open world)
- Chunks merge into the next LOD level (8 to 1). Chunks load by an error rule based on distance. Only about 5% of the voxel scene is in VRAM at once. Source: [Aokana, arXiv 2505.02017](https://arxiv.org/html/2505.02017v1).
- GPU culling uses the previous frame's Hi-Z (depth pyramid) buffer and a second pass for fast camera moves.
- Frame time about 6 ms on an RTX 3060 Ti at 64K voxels (about ten billion voxels). Same source.

### Voxel Tools and Godot docs (our own stack)
- Mesh block size 16 is the default. 32 gives fewer draw calls but slower edits. Source: [Voxel Tools performance](https://voxel-tools.readthedocs.io/en/latest/performance/).
- Destroying many small meshes at once is costly on Vulkan. Same source.
- Main-thread mesh budget defaults to about 8 ms. Colliders cost 3 to 5 times meshing and must run on the main thread. Same source.
- Automatic instancing only for Forward+, same mesh and same opaque material. Source: [Godot 4.7 optimizing 3D performance](https://docs.godotengine.org/en/4.7/tutorials/performance/optimizing_3d_performance.html).
- Visibility ranges: "Dependencies" fade mode gives HLOD parents and children; "Disabled" fade is cheapest; dithering beats alpha fade. Source: [Godot 4.7 visibility ranges](https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html).
- Occlusion baking skips MultiMesh and CSG (CSG works after 4.4 if converted to a mesh). Source: [Godot occlusion culling](https://docs.godotengine.org/en/stable/tutorials/3d/occlusion_culling.html).
- Shader pipelines: Godot 4.4+ precompiles one pipeline per shader and builds variants in the background. 2D is not precompiled. Mid-game feature changes stutter. Source: [Godot 4.7 pipeline compilations](https://docs.godotengine.org/en/4.7/tutorials/performance/pipeline_compilations.html).

---

## 2. Ranked "What we should do in Godot 4.7"

Ranked by expected gain for our actual problem (2,300 draw calls and 3,000 objects at a ruin). "Effort" S = under a day, M = a few days, L = a week or more.

| # | Technique | From | Godot way | Expected gain | Effort | Risk (digging, co-op) |
|---|---|---|---|---|---|---|
| 1 | Merge static ruin/building pieces into one mesh per material per chunk of the ruin (a "room" or 8 m cell) | Conan (batched pieces), Valheim mods, Decima batching | Build an `ArrayMesh` with `SurfaceTool` or `ArrayMesh.add_surface_from_arrays` at load time, one surface per material. Swap the pieces for the merged mesh. Keep the original pieces only for collision/hit logic | Very high: ruin draw calls could drop from about 2,300 to a few hundred | M | Medium. A dug or broken piece must rebuild its cell's mesh (do it on a background thread, then swap). Co-op: nothing is sent over the network, each peer merges locally. Placement rule still applies |
| 2 | Visibility ranges with a near mesh and a far "HLOD" proxy per ruin cell, using fade mode Dependencies or dithering | RDR2, GTA (HLOD), Godot docs | `visibility_range_begin/end` on each `GeometryInstance3D`. Use a Visibility Parent for the proxy. Use dithering (no alpha) for fades | High at distance: far ruins become one or two draw calls | S-M | Low. Pops can show if margins are too small; test with the camera on the ruin's edge |
| 3 | Bake occluders for ruin walls, including merged meshes (use `ArrayOccluder3D` when baking misses them) | Our occlusion work plus Godot docs | Add `OccluderInstance3D` on the merged wall cells. Do not move occluders at runtime (forces a BVH rebuild); toggle visibility instead | Medium: extends the -25% GPU win to ruin interiors | S | Medium. Stale bakes can hide a dug-out passage. Re-bake or disable occluders for cells that change |
| 4 | Warm up shaders and materials on the loading screen, then watch pipeline monitors for hitches | Cyberpunk (preloading), Godot 4.4+ docs | Render each ruin and building material once off-screen (SubViewport behind a loading screen) for a frame. Check the debugger's pipeline compilation monitor in play. Pre-load 2D UI shaders separately, since they are not precompiled | Medium: removes first-visit hitches; big for co-op joiners | S | Low. Keep feature toggles (MSAA, SDFGI, light types) on the settings screen |
| 5 | Try voxel mesh block size 32 and measure digging speed on a potato PC | Voxel Tools docs | `VoxelTerrain` mesh block size setting (32 instead of 16). Compare draw calls and dig stutter | Medium: fewer terrain draw calls in caves | S | High for digging feel: slower edits, bigger stalls on Vulkan. Only ship if dig feel stays good |
| 6 | Tune the voxel main-thread budget and collider timing (about 8 ms default); spread collider creation over frames | Voxel Tools docs | `voxel/threads/main/time_budget_ms` project setting; test with the frame graph | Medium: smoother frame pacing when digging fast | S | Low. Too low makes terrain appear late; test while digging in co-op |
| 7 | MultiMesh for repeated small props (rocks, debris, torches, bricks) in a ruin cell | Godot docs, Valheim decor batching (mod) | `MultiMeshInstance3D` with a `MultiMesh` per cell; set transforms per instance; rebuild the cell's buffer when a rock is dug | High for props (hundreds of rocks become one call). Not for unique pieces | M | Medium. Individual removal needs a rebuild. Keep rocks and columns out of built areas (placement rule) |
| 8 | Ruin LOD: far pieces use simpler meshes (import LOD or hand-made LOD1) | RDR2, GTA, Conan (poly cuts of 86%) | Our Blender pipeline makes LOD1 with fewer triangles. Godot uses `visibility_range` to switch | Medium at distance; mostly triangle cost | M | Low. Adds art work per piece; follow MODEL-RULES |
| 9 | Keep a "sleep" for static, settled building pieces (no scripts, no animation, no per-frame `_process`) | Valheim mod (sleep after idle) | Set `process_mode` off or remove per-frame scripts from static pieces; use `set_process(false)` | Low to medium on CPU | S | Low. Check hit/break code still runs on events |
| 10 | Stream a far ruin's visibility by cells (load/unload by distance, like Aokana's error rule) | Aokana, Decima streaming, CDPR streaming | Group ruin pieces under per-cell `Node3D` and show/hide by distance with a background thread for building | Medium: lower memory and fewer objects in view | M-L | Medium. Co-op: each cell must agree on state. Keep background build from blocking the main thread |

Not recommended now: a full GPU-driven renderer (Decima, Aokana). Godot 4.7 has no public API for it, and effort is L with high risk.

---

## 3. Top 5 picks for us, in order

1. **Merge each ruin cell's static pieces into one mesh per material**, built on a background thread (table row 1). Biggest single draw-call cut.
2. **Visibility ranges with a far proxy per ruin cell, dithered fade** (row 2). Makes far ruins almost free.
3. **Shader and material warm-up on the loading screen, plus the pipeline monitor check** (row 4). Cheap, and it stops joiner hitches in co-op.
4. **Bake occluders for merged ruin walls and keep them off moving parts** (row 3). Extends the occlusion win into ruin interiors.
5. **Trial voxel mesh block size 32 against dig feel** (row 5). Quick test, big terrain draw-call effect, but only keep it if digging still feels good.

Open questions to check next: the Decima visibility and streaming numbers (pages timed out), the Cyberpunk slide figures (PDF timed out), and whether Godot 4.7 `MultiMesh` respects `visibility_range` per instance (not stated in docs; test in game).

---

## Sources

- [Voxel Meshing in Exile](https://thenumbat.github.io/Voxel-Meshing-in-Exile)
- [Making meshes done right (voxelius devlog)](https://untodesu.itch.io/voxelius/devlog/831851/making-meshes-done-right)
- [7 Days to Die 1.0 article (foro3d)](https://foro3d.com/en/2026/mayo/7-days-to-die-10-el-salto-tecnico-de-un-voxel-veterano-en-unity.html)
- [Conan Exiles weekly letter, optimizations](https://www.conanexiles.com/?p=3042)
- [Conan Exiles testlive patch 2018](https://forums.funcom.com/t/testlive-patch-21-12-2018-purge-fixes-and-building-optimizations/49442)
- [ValheimBuildOptimization (Thunderstore)](https://thunderstore.io/c/valheim/p/RockBreaker/ValheimBuildOptimization/v/0.5.5/)
- [Valheim Performance Overhaul (Thunderstore)](https://new.thunderstore.io/c/valheim/p/Skarif/ValheimPerformanceOverhaul/)
- [Valheim server performance guide](https://xgamingserver.com/docs/valheim/server-performance)
- [Enshrouded Holistic Engine analysis (foro3d)](https://foro3d.com/en/2026/march/technical-analysis-of-the-holistic-engine-from-enshrouded.html)
- [Enshrouded 1.0 tech test (PCGH)](https://www.pcgameshardware.de/Enshrouded-Spiel-74267/Specials/1-0-Technik-Test-Benchmarks-Release-1556566/)
- [GDC 2024 Anatomy of a Frame, Cyberpunk 2077 (slides)](https://media.gdcvault.com/gdc2024/Slides/GDC+slide+presentations/Tremblay_Charles_Anatomy_of_a.pdf)
- [GDC 2024 The Job System in Cyberpunk 2077](https://schedule.gdconf.com/session/the-job-system-in-cyberpunk-2077-scaling-night-city-on-the-cpu/899530)
- [GDC 2023 Building Night City: The Technology](https://gdcvault.com/play/1028981/Building-Night-City-The-Technology)
- [PCGH Cyberpunk Gamescom tech info](https://www.pcgameshardware.de/Cyberpunk-2077-Spiel-20697/Specials/Gamescom-Technikinfos-1328835/)
- [LOD Systems in GTA VI (unofficial)](https://rockstar-files.pages.dev/reports/04_technical/0320_LOD_Systems.html)
- [Decima visibility talk (Guerrilla)](https://www.guerrilla-games.com/read/decima-engine-visibility-in-horizon-zero-dawn)
- [Streaming the World of Horizon Zero Dawn (Guerrilla)](https://guerrilla-games.com/read/Streaming-the-World-of-Horizon-Zero-Dawn)
- [GDC 2017 GPU-Based Run-Time Procedural Placement](https://gdcvault.com/play/1024120/GPU-Based-Run-Time-Procedural)
- [Aokana, arXiv 2505.02017](https://arxiv.org/html/2505.02017v1)
- [Voxel Tools performance docs](https://voxel-tools.readthedocs.io/en/latest/performance/)
- [Godot 4.7 optimizing 3D performance](https://docs.godotengine.org/en/4.7/tutorials/performance/optimizing_3d_performance.html)
- [Godot visibility ranges](https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html)
- [Godot occlusion culling](https://docs.godotengine.org/en/stable/tutorials/3d/occlusion_culling.html)
- [Godot 4.7 pipeline compilations](https://docs.godotengine.org/en/4.7/tutorials/performance/pipeline_compilations.html)
- [Godot MultiMeshInstance3D tutorial](https://docs.godotengine.org/en/stable/tutorials/3d/using_multi_mesh_instance.html)
