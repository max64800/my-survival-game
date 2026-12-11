# Professional pipeline for stylized, hand-painted creatures (stone golem example)

Scope: what game artists do for stylized hand-painted creatures, 2024-2026, and what separates good results from "Play-Doh" or "Roblox" looks. Built from about 17 web searches and 5 page reads. Several sources are old (2017-2018) or vendor marketing. Those are marked. Gaps are listed at the end of each section and in the final list.

## Key question 1: Pipeline stages, tools, and time

### Takeaway
The standard chain is concept/turnaround, blockout, high-poly sculpt, retopology/decimation, UV, bake, hand-paint, rig, animate. Silhouette is tested in flat black at the blockout stage, before any detail is added. Detail is then split between the sculpt (big and medium forms) and the paint (small forms, edges, colour).

### Cited Findings
- Stage order and tools for a 2026 stylized pipeline: Blender 4.5+ for blockout (primitives, scale check against a 180 cm mannequin, silhouette test in flat black), ZBrush for high-poly sculpt, Decimation in ZBrush, UV in Blender, bake and paint in Substance 3D Painter, engine in UE5.5 or Unity 6 — [UnboxFuture 2026 guide](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html). Note: this is a single blog. Its figures are unsourced (see Gaps).
- Bake set used in a 2026 stylized guide: Normal, AO, Curvature, Position, then a layered stylized material: gradient base colour, AO crevice pass, curvature highlights, stylization filter; roughness/AO/metallic packed into one ORM map — [UnboxFuture 2026](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html).
- Workflow from a senior stylized environment artist (interview, 2017): sculpt high-detail in ZBrush, retopologize in 3ds Max, bake in Knald, add height/normal/decal detail in Substance Painter, Ndo2 for specific normal details. A generic Substance base texture is generated from the baked maps, then diffuse, specular and gloss are repainted on top so the artist sees the real look in real time — [80.lv, Stephane Fontaine interview, 13 Jan 2017](https://80.lv/articles/stylized-meshes-and-textures-for-games). Old, but the order is the same as today.
- Breakdown from a Gnomon student (2018): sculpt in ZBrush, decimate, retopologize in Maya to a medium-high mesh for baking, bake normal, world-space normal, position and colour/mask in Marmoset Toolbag or Substance Designer. Derive curvature from the baked normal map instead of a baked curvature map, which the author says gives better results. Finish the first texture pass, then go back to the modelling tool with the diffuse applied in the viewport and remove edges that do not define the silhouette — [80.lv, Julian Elwood, 2 May 2018](https://80.lv/articles/optimization-of-stylized-game-assets).
- Hand-paint over baked maps: one artist sculpts in ZBrush, UVs the low-poly in Maya, bakes in Substance Painter, then paints the albedo in Photoshop for control over brush strokes — [search summary of polycount/80.lv results](https://80.lv/articles/stylized-meshes-and-textures-for-games). Painting straight onto the low-poly UV is still used by some artists (Polycount forum comment, undated).
- Time: an anecdote from a Polycount thread says hand-modelling from a blockout took "two to three days" for one character, and a generated mesh of about 500k triangles was compared with a hand-optimized 130k version. No dated survey of indie creature hours was found — [Polycount, AI mesh cleanup thread](https://polycount.com/discussion/238705/how-are-you-actually-handling-ai-generated-mesh-cleanup-before-engine-handoff) (anecdote, undated).

### Inferences
- A solid chain for one creature is: blockout and silhouette test (hours), sculpt big-to-small (the bulk of the time), retopo or decimate, UV, bake, then a paint pass that adds the hand-painted light, dirt, cracks and colour.
- The colour and edge work lives in the paint stage. The sculpt only has to get the shape and the big edges right.

### Gaps
- No dated 2025 source with per-stage hours for an indie creature was found. The only time figure is an undated forum anecdote.
- Reliable 2024-2026 interviews on paint workflow were hard to find. Most 80.lv results are 2017-2018 or undated.

## Key question 2: Rock and stone golem techniques (ZBrush/Blender)

### Takeaway
Rock creatures are built as a few big planar masses first, then broken with planar trims, then chipped with a few brushes. The planes and chipped edges give the "made of stone" look. Pieces are usually separate or split shapes, not one smooth lump.

### Cited Findings
- Maxon's Trim Adaptive workflow (via NOVEDGE tip): work on DynaMesh or mid-res remesh; use BackfaceMask on thin shells; MatCap Gray, LazyMouse on, low LazyStep; block form with Move and ClayBuildup; find planes with short light drags, commit breaks with firmer pressure; outermost breaks first, then secondary planes; mask landmarks; re-DynaMesh regularly; HPolish to link planes, light Polish by Features, nicks with DamStandard; finish with ZRemesher (KeepGroups) and Project All — [NOVEDGE, ZBrush Trim Adaptive tip](https://novedge.com/blogs/design-news/zbrush-tip-trim-adaptive-workflow-for-carving-organic-planes-on-dynamesh). Settings: keep ZIntensity modest, build planes in passes; slightly negative Focal Shift for crisper edges; re-DynaMesh higher or ZRemesh if edges look jagged.
- Trim Adaptive gives planes that bend slightly with the form. Trim Dynamic gives flatter planes (implied contrast in the same tip; the article gives no Trim Dynamic steps) — [NOVEDGE](https://novedge.com/blogs/design-news/zbrush-tip-trim-adaptive-workflow-for-carving-organic-planes-on-dynamesh). Trim/Clip Curves are for surgical graphic edges (same source).
- Rock breakdown, 27 Feb 2026: JaviSkau sculpts a stone with just three brushes for an hour. The focus is a strong silhouette and a rock that reads from every angle, not fine detail, for use in UE5 — [80.lv, zbrush artist shared rock sculpting process](https://80.lv/articles/zbrush-artist-shared-his-rock-sculpting-process). Cracks are made by duplicating a large rock and splitting it with a Trim Curve, cut slightly off-plane so the break looks worn (search summary of the same 80.lv article; the fetch did not confirm this step). The article points to outside brush packs for stone cracks (Oleksandr Bohdan) and rock surfaces (Michael Dunnam).
- Stylized rock via Orb_Cracks, TrimDynamic and ClayBuildup brushes, with soft chamfered bevels instead of sharp edges or fine micro-detail — [UnboxFuture 2026](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html).
- Separate pieces vs one sculpt: not stated in any source found. The known practice is one DynaMesh per big stone with the chunks as subtools or split groups, but no source confirmed this in 2024-2026. Treat as unverified.

### Inferences
- For a chunky golem: block the body as 4-8 big stone masses, trim planes on each, chip the edges with Orb_Cracks or a crack brush, then add the iron straps as separate clean bands that sit on the stone.
- Chiselled edges read best when the planes are flat and the corners are slightly soft (a small bevel). Razor-sharp corners look like CG primitives.

### Gaps
- No tutorial with a full stone golem start-to-finish in 2024-2026 was found.
- Whether pieces should be separate subtools or one mesh: no confirmed source.
- Flipped Normals stylized-rock course: not found in search.

## Key question 3: What makes stylized creatures look high quality

### Takeaway
Quality comes from a readable silhouette at a glance, from big forms that break into clear planes, from crisp but slightly soft edges (bevels and wear), and from paint that adds light, dirt, colour variation and emissive cracks. Flat primitives look like Roblox because they have no planes, no edge wear and no colour variation. Soft, rounded, unbroken blobs look like Play-Doh.

### Cited Findings
- Silhouette must read from every angle: "must be readable from every angle", tested with simple blockouts from near and far before detailing; sculpt with "bulky shapes, broken angles" for the stylized feel — [80.lv, Fontaine, 2017](https://80.lv/articles/stylized-meshes-and-textures-for-games).
- Silhouette first at blockout: test in flat black — [UnboxFuture 2026](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html).
- Details that do not change the silhouette can be painted instead of sculpted — [search summary of artist write-ups](https://80.lv/articles/stylized-character-production-tips-and-tricks-2) (artist advice, undated in the snippet).
- Too many small details undercut the stylized look — same source.
- Interior details should echo silhouette shapes; rim highlights can replace dark outlines; characters stay identifiable in silhouette with no internal shading — [GDC 2008, Valve, "Stylization with a Purpose" (TF2)](https://cdn.fastly.steamstatic.com/apps/valve/2008/GDC2008_StylizationWithAPurpose_TF2.pdf). Old, but the principle is still the core reference.
- Value first: one artist works in black and white to set contrast before colour; another avoids pure black in textures to prevent muddy colour (search summary, artist blog; not fetched in full).
- Bevels: the chamfer ("soft, chamfered bevels rather than sharp edges") — [UnboxFuture 2026](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html). The UnboxFuture bevel figure (2-4 mm) is unsourced. Hard edges need controlled holding edges so bevels read correctly when smoothed (artist blog, search summary).
- Emissive cracks, edge wear and colour variation: no source fetched that gives a 2024-2026 rule. The paint layers in the 2026 guide (gradient base, AO crevice, curvature highlight) are the closest — [UnboxFuture 2026](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html).
- Curvature derived from the baked normal gives better edge highlights than a baked curvature map (Elwood, 2018) — [80.lv](https://80.lv/articles/optimization-of-stylized-game-assets).
- Hand-painted colour check: a flat colour per blockout piece to check repetition in the scene (Fontaine, 2017) — [80.lv](https://80.lv/articles/stylized-meshes-and-textures-for-games).

### Inferences (mine, not directly sourced)
- Play-Doh look: round, soft, unbroken masses with no planes and no edge breaks. The normals are smooth everywhere, so light has no edge to catch. The texture is a single soft colour with no dirt or wear. Fix: planar cuts, chiselled breaks, bevels at the breaks, and paint edge highlights.
- Roblox look: primitives with flat colour and no bevels. Sharp 90-degree edges with no break, no wear and one colour. Fix: bevels, wear, and at least two or three colour zones per piece.
- Good-quality stylized mass is usually: a clear large shape, 3-6 medium planes that break it, then small chips at the edges. Paint adds light and dirt on top.
- For the lava cracks: an emissive mask on the crack lines, a soft glow, and no emissive on the rest of the stone. Keep the emissive colour in the same warm hue as the paint.

### Gaps
- No 2024-2026 source directly compares Play-Doh and Roblox looks. The explanations above are my inference.
- Emissive crack specifics: no source found.
- Riot/Blizzard GDC talks from 2024-2026 on stylized creatures were not found. The closest found is the Valve GDC 2008 talk and an undated Naughty Dog session on painting-as-shader-stages (GDC schedule page).

## Key question 4: Polycount and texture budgets (indie mid-size enemy)

### Takeaway
No reliable 2024-2026 indie-enemy budget was found. The sources give rough ranges. Pick one target per enemy and check it at gameplay camera distance.

### Cited Findings
- Stylized prototype characters: about 5,800 to 11,700 triangles for entry and standard views, with 50,000-70,000 for close-up hero characters (main characters, not enemies) — [Tripo polycount guide](https://www.tripo3d.ai/tutorials/polycount-guide). Vendor source.
- Hero prop 4,500-8,000 tris, medium prop 1,500-3,500 tris; texture 2K vs 4K mixed in table — [UnboxFuture 2026](https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html) (unsourced figures).
- Cited as "often under 5000 tris for characters" for stylized game assets — [80.lv, Elwood, 2018](https://80.lv/articles/optimization-of-stylized-game-assets).
- An indie developer cut one enemy from 5,000 to 300 triangles with barely visible difference — [search summary, itch.io and Patreon dev blogs](https://itch.io/post/13365703) (anecdote, undated).
- Tripo: a prop's budget is often 1-5% of a hero character's; enemies sit between — [Tripo polycount budgeting](https://www.tripo3d.ai/blog/explore/polycount-budgeting-for-realtime-assets) (vendor).
- Meshy: remesh AI models above about 50,000 faces for PC games — [Meshy docs](https://docs.meshy.ai/en/webapp/guides/3d-model/remesh) (vendor).

### Inferences
- For a chunky golem enemy at gameplay distance: roughly 5k-15k triangles is a sensible range. Use 2k-2048 textures for the main creature atlas. This is a judgement from the range above, not one source.
- Texture budget: one 2048 atlas for the creature, plus small masks as needed. Unsourced beyond this.

### Gaps
- No Polycount thread from 2025 with an indie enemy budget was found.
- Texture size guidance for indie stylized enemies: only unsourced figures.

## Key question 5: Time and buy vs make

### Takeaway
A skilled artist needs days per creature. Indie teams often buy or reshape CC0/packs. The owner's rule (reshape CC0 pack models into the house style) matches common indie practice. No cost survey was found.

### Cited Findings
- Hand modelling from blockout: "two to three days" for a character, anecdote from a Polycount thread — [Polycount](https://polycount.com/discussion/238705/how-are-you-actually-handling-ai-generated-mesh-cleanup-before-engine-handoff).
- AI-generated meshes need cleanup: non-manifold check, remesh when density is chaotic, LODs, rename and export. Commenters say generation shifts the effort rather than removing it — same Polycount thread (anecdotal). Remesh holes usually come from non-manifold edges in the source — [Meshy docs](https://docs.meshy.ai/en/webapp/guides/3d-model/remesh) (vendor).
- Stylized-art sources recommend a hand-built or hand-retopologized low-poly; AI output is raw sculpt-like geometry with irregular topology — same Meshy and Polycount sources.

### Gaps
- No 2024-2026 source gives indie creature hours or prices per stage.
- No survey of how many indie games buy vs commission creatures.

## Notes on AI meshes (for the "Play-Doh" question)
- Meshy and CGTrader describe AI output as dense and with poor topology, and their fix is automated remeshing (vendor claims) — [Meshy](https://docs.meshy.ai/en/webapp/guides/3d-model/remesh), [CGTrader](https://www.cgtrader.com/ai-3d-model-generator/tools/retopology).
- Practitioners on Polycount describe the output as photogrammetry-like and needing heavy cleanup (anecdotal) — [Polycount](https://polycount.com/discussion/238705/how-are-you-actually-handling-ai-generated-mesh-cleanup-before-engine-handoff).
- The lack of sharp planar forms and soft normals is my inference from these sources. No source directly named "Play-Doh" as an AI-mesh symptom.

## Source list (fetched or seen)
- https://www.unboxfuture.com/2026/07/how-to-sculpt-bake-and-texture-stylized.html (2026 guide, many unsourced figures)
- https://novedge.com/blogs/design-news/zbrush-tip-trim-adaptive-workflow-for-carving-organic-planes-on-dynamesh (Maxon-related tip)
- https://80.lv/articles/zbrush-artist-shared-his-rock-sculpting-process (27 Feb 2026)
- https://80.lv/articles/stylized-meshes-and-textures-for-games (2017 interview)
- https://80.lv/articles/optimization-of-stylized-game-assets (2018)
- https://cdn.fastly.steamstatic.com/apps/valve/2008/GDC2008_StylizationWithAPurpose_TF2.pdf (GDC 2008)
- https://www.tripo3d.ai/tutorials/polycount-guide (vendor)
- https://docs.meshy.ai/en/webapp/guides/3d-model/remesh (vendor)
- https://polycount.com/discussion/238705/how-are-you-actually-handling-ai-generated-mesh-cleanup-before-engine-handoff (anecdotal)

## Overall gaps
- Few 2024-2026 primary sources. Many are blogs, vendor pages, or 2017-2018 interviews.
- No Riot/Blizzard GDC talk from 2024-2026 found.
- No Flipped Normals course description found.
- No per-stage hours or polycount survey for indie creatures.
- Several figures in the 2026 guide are unsourced and should not be treated as facts.
