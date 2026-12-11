# AI image-to-3D and text-to-3D tools for game-ready stylized creatures (state as of Dec 2026)

Scope note: this run used about 12 searches and fetches. Primary sources (GitHub, Hugging Face, licence texts) were read for TRELLIS.2, Hunyuan3D-2.1 and the Hunyuan licence. Everything else is from search snippets or vendor pages. Items marked **GAP** were not verified. In particular, there is no independent side-by-side geometry test for a stylized rock golem, and no Reddit thread was found.

## Key question 1: Which tool gives the sharpest, least "melted" geometry for a stylized rock golem?

### Takeaway
No source in this run compares the tools on stylized creatures. The best-documented options for sharp geometry are TRELLIS.2 (O-Voxel representation, which the authors claim keeps sharp features) and Hunyuan3D-2.x (the most documented open option with a PBR texture model). Hunyuan3D-Omni is the only one found that takes extra shape hints. Treat any "sharpest" ranking as unverified until you run a test with your own rock-golem concept sheet.

### Cited Findings
- TRELLIS.2 is a 4B-parameter image-to-3D model that uses a "field-free" sparse voxel structure (O-Voxel). The authors say it handles open surfaces, non-manifold geometry and sharp features, and outputs base colour, roughness, metallic and opacity. It generates up to 1536³ resolution. Release is Dec 2025 (repo created 2025-11-26). Source: [microsoft/TRELLIS.2 README](https://github.com/microsoft/TRELLIS.2)
- TRELLIS.2 timings on an H100 (author figures): 512³ about 3 s, 1024³ about 17 s, 1536³ about 60 s. Source: [microsoft/TRELLIS.2 README](https://github.com/microsoft/TRELLIS.2)
- Hunyuan3D-2.1 (released 13 June 2025) is an image-to-shape model plus a PBR texture model. Shape model Hunyuan3D-Shape-v2-1 is 3.3B; texture model Hunyuan3D-Paint-v2-1 is 2B. Source: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)
- Hunyuan3D-2.1's own benchmark (authors' numbers, not independent) shows Hunyuan3D-Paint-2.1 beating Hunyuan3D-2.0 and SyncMVD/TexGen on its texture metrics. Source: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)
- Hunyuan3D 2.0 was released 21 Jan 2025 (Hunyuan3D-DiT for shape, Hunyuan3D-Paint for texture). Source: [Hunyuan3D 2 on Hugging Face](https://huggingface.co/tencent/Hunyuan3D-2) (via search snippet)
- Hunyuan3D 2.5 has a tech report dated 23 June 2025, but no feature details were found. **GAP**
- Hunyuan 3D 3.0 is in ComfyUI from 13 Feb 2026 as a hosted Partner Node, not a local model. It supports text, single image, and 2–4 multi-view images. ComfyUI lists "texture editing, semantic UV unwrapping, 3D part decomposition" as coming soon. Source: [ComfyUI blog, Hunyuan 3D 3.0](https://blog.comfy.org/p/hunyuan-3d-30-in-comfyui-state-of)
- Hunyuan3D-Omni is built on Hunyuan3D 2.1 and accepts point clouds, voxels, bounding boxes and skeletal pose priors alongside images. Source: arXiv 2509.21245 (via search snippet, [arxiv.org/pdf/2509.21245](https://arxiv.org/pdf/2509.21245)); official repo [huggingface.co/tencent/Hunyuan3D-Omni](https://huggingface.co/tencent/Hunyuan3D-Omni)
- Hunyuan3D 3.0 open weights: not confirmed. The ComfyUI local-run guide covers 2.0 and 2.1 only. **GAP**
- Meshy 6 (Oct 2025 preview) and Tripo, Rodin: no verified quality data in this run. **GAP** (see Key Q2 for licence and pricing).

### Inferences
- For a rock golem (hard planes and chunks), TRELLIS.2's sharp-feature claim is the most relevant. Test it first, but expect that the mesh still needs hand cleanup.
- Multi-view input is the best way to fix the back side. The vendor-documented multi-view path is Hunyuan 3D 3.0 (hosted) and Hunyuan3D-2.x via its multi-view texture pipeline (see Key Q2).

### Gaps
- No independent test compares TRELLIS.2, Hunyuan3D, Tripo, Meshy, Rodin, Sparc3D, Step1X-3D, Direct3D-S2, SPAR3D, CraftsMan or Hi3DGen on stylized creatures.
- Sparc3D, Step1X-3D, Direct3D-S2, CraftsMan, Hi3DGen, TRELLIS v1 details: **GAP**, not checked this run.
- Tripo v3 and Rodin Gen-2 specifics: the search returned Tripo v3.1 / P1 / P2 and Rodin Gen-2.5. **GAP** on exact names and versions.

## Key question 2: Does it support multi-view input (front, side, back)?

### Takeaway
Hunyuan 3D 3.0 (hosted in ComfyUI) explicitly supports 2–4 views. TRELLIS.2 and Hunyuan3D-2.1 are documented as single-image inputs in the sources read. Tripo and Meshy multi-view support was not verified. **GAP**

### Cited Findings
- Hunyuan 3D 3.0 in ComfyUI: "Support for 2–4 multi-view images improves geometry and material fidelity." Source: [ComfyUI blog](https://blog.comfy.org/p/hunyuan-3d-30-in-comfyui-state-of)
- Hunyuan3D-2.1 README and examples show single-image shape generation, with Paint generating texture across up to 6 views (`max_num_view=6`). Source: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)
- TRELLIS.2 README describes single-image input (image-to-3D). Source: [microsoft/TRELLIS.2 README](https://github.com/microsoft/TRELLIS.2)

### Inferences
- A front/side/back concept sheet is best fed to a tool that accepts 2–4 views (Hunyuan 3D 3.0 hosted). For local work, the main route is a single clean front image, then fix the back by hand.

### Gaps
- Multi-view for Tripo, Meshy, Rodin, TRELLIS.2 (multi-image mode if any) and the local Hunyuan3D-2.x shape model: **GAP**.

## Key question 3: Licence details

### Hunyuan3D (Tencent Community Licence)
- Hunyuan3D 2.1 licence text: "THIS LICENSE AGREEMENT DOES NOT APPLY IN THE EUROPEAN UNION, UNITED KINGDOM AND SOUTH KOREA." Territory is defined as "the worldwide territory, excluding the territory of the European Union, United Kingdom and South Korea." Source: [Hunyuan3D-2.1 LICENSE](https://huggingface.co/tencent/Hunyuan3D-2.1/blob/main/LICENSE)
- The Hunyuan3D 2.0 licence has the same exclusion. Source: [Hunyuan3D 2.0 licence, via scancode-licensedb](https://scancode-licensedb.aboutcode.org/tencent-hunyuan-3d-2.0-cla.html) (secondary)
- Omni: a secondary wiki summary lists EU, UK, South Korea as "Not Licensed." Check the text directly. Source: [DeepWiki Omni licensing](https://deepwiki.com/Tencent-Hunyuan/Hunyuan3D-Omni/6.1-licensing-and-legal) (secondary)
- The grant is royalty-free and limited, for the Territory only. A secondary summary says commercial use is limited (under 1M MAU) and extra rights need a request to hunyuan3d@tencent.com. Source: [search summary of Hunyuan3D 2.0 licence]
- **Impact for this project:** the owner is outside the territory if they live in the EU, UK or South Korea. Hunyuan models should not be used for a commercial Steam release if the owner or the company is in those places. Have a lawyer confirm. The licence is also restrictive on Model Derivatives (a fine-tuned or distilled model counts as a derivative). Do not train a model from Hunyuan outputs.
- Note: the Hunyuan3D-2.1 licence says Output by itself is not a Model Derivative, so the generated meshes are not the restricted part. The territory restriction still applies to the use of the tool.

### TRELLIS.2 (Microsoft)
- Licence: MIT (GitHub repo). Source: [microsoft/TRELLIS.2](https://github.com/microsoft/TRELLIS.2)
- The model weights licence on Hugging Face was not checked. **GAP** Check [microsoft/TRELLIS.2-4B](https://huggingface.co/microsoft/trellis.2-4b) before shipping.
- TRELLIS v1 MIT: from prior knowledge, not verified in this run. **GAP**

### Stability (SF3D and SPAR3D)
- Stability AI Community Licence. Commercial use is free for organisations under $1M annual revenue; above that, an Enterprise Licence is needed. The SF3D Hugging Face discussion flagged conflicting wording on the threshold; the licence text sets the free tier under $1M. Source: [Stability licence page](https://stability.ai/license); [SF3D model card discussion](https://huggingface.co/stabilityai/stable-fast-3d/discussions/1)
- SPAR3D: the announcement says free for commercial and non-commercial use under the Community Licence, with the same $1M rule. Source: [Stability SPAR3D announcement](https://stability.ai/news/stable-point-aware-3d) (listed, not fetched)

### Meshy, Tripo, Rodin (paid-tier ownership)
- Meshy: free-plan outputs are CC BY 4.0 (commercial use with attribution). All paid plans include commercial-use rights. Source: [Meshy pricing docs](https://docs.meshy.ai/en/webapp/pricing) (search snippet); aggregator summary.
- Tripo: free tier is non-commercial, and free-tier models are public. Paid plans give commercial rights and private models. Source: [Tripo commercial licence blog](https://www.tripo3d.ai/blog/commercial-use-ai-3d-models) (vendor-authored; treat with caution).
- Rodin: free-tier outputs are watermarked and non-commercial. Source: aggregator summary (no direct source fetched). **GAP** on the vendor's own terms.
- Rule of thumb for Steam: use a paid plan, keep the plan's terms text and the date of each asset's generation, and log it in `CREDITS.md`.

### Outputs and Steam
- The sources read do not say that outputs from any of these tools are blocked for commercial games, except for the Hunyuan territory restriction on the tool's use. Output-ownership language varies by vendor. **GAP** on an explicit legal opinion. Ask a lawyer before release.

## Key question 4: Local running, VRAM, Windows, installers

### Hardware check (user: 8–16 GB VRAM, already runs TRELLIS v1 fp16)

| Tool | Stated VRAM | Fits 8 GB? | Fits 16 GB? | Windows? |
|---|---|---|---|---|
| Hunyuan3D-2.1 (shape only) | ~10 GB (official) | Not per official figure. One community report says shape ran on 6 GB with low-VRAM mode. | Yes | Yes (README says macOS, Windows, Linux) |
| Hunyuan3D-2.1 (texture only) | ~21 GB (official) | No | No (unless offloaded) | Yes |
| Hunyuan3D-2.1 (shape + texture) | ~29 GB (official) | No | No | Yes |
| TRELLIS.2-4B | ~24 GB minimum (model-card mirrors; official README says "at least 24GB", tested on A100/H100) | No, official | No, official | Official README says Linux only |
| TRELLIS.2, StableProjectorz fork (IgorAherne) | Author claims it was "optimised to fit better into 8GB gpus, even with 1024³ voxels" | Claimed, not verified | Yes | Yes, one-click installer (Python 3.11, CUDA 12.8, Torch 2.8) |
| Hunyuan 3D 3.0 | Hosted (ComfyUI Partner Node) | n/a | n/a | n/a |
| Hunyuan3D-Omni | Mirror says 10 GB (not from official repo) | Unverified | Likely | Unverified |

Source for Hunyuan VRAM: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1). Source for TRELLIS.2 VRAM: [microsoft/TRELLIS.2 README](https://github.com/microsoft/TRELLIS.2). Source for StableProjectorz fork: [IgorAherne/TRELLIS.2-stableprojectorz](https://github.com/IgorAherne/TRELLIS.2-stableprojectorz).

### ComfyUI and installers
- ComfyUI has a local guide for Hunyuan3D 2.0 and 2.1 (open weights). Hunyuan 3D 3.0 is hosted only. Source: [ComfyUI Hunyuan3D docs](https://docs.comfy.org/catalog/models/tencent/hunyuan3d.md) (via search snippet)
- Community wrapper: ComfyUI-Hunyuan3d-2-1 by visualbruno (listed in the Hunyuan3D-2.1 README). Source: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)
- TRELLIS.2 one-click Windows installer: StableProjectorz fork (above).
- ComfyUI-3D-Pack and Pinokio: **GAP**. Not checked this run.
- Hunyuan3D-2.1 install needs PyTorch 2.5.1 + cu124 and the custom rasterizer and mesh painter compiled (`custom_rasterizer`, `compile_mesh_painter.sh`). That is a hard install step on Windows. Source: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)

### Practical advice
- Hunyuan3D-2.1 shape alone may fit a 16 GB card. Texture at 21 GB will not run on 8–16 GB without offloading. Texture may be done in a hosted tool or by hand (see Key Q5).
- TRELLIS.2 is not realistic locally on 8–16 GB unless the StableProjectorz fork's 8 GB claim holds. Test it on the user's card before planning around it.
- Hosted option for texture or big jobs: Hunyuan 3D 3.0 in ComfyUI Partner Nodes (paid, pricing **GAP**).

## Key question 5: Pro cleanup workflows

### Takeaway
Professional use is: AI mesh as a blockout, then retopology (quad-dominant for deforming parts), then bake high-to-low detail, then hand-paint the texture in the project's own style. Vendor guides say the same. The Polycount threads are sceptical that AI meshes save much time for stylized work.

### Cited Findings
- Generated meshes are usually dense and unevenly triangulated, so they need retopology before engine use. Source: [Meshy AI retopology guide](https://www.meshy.ai/tutorials/ai-retopology-guide) (vendor)
- Meshy's Remesh tool outputs quad-dominant or triangle topology. Quads for animated or subdivided models, triangles for static props. Source: [Meshy remesh docs](https://docs.meshy.ai/en/webapp/guides/3d-model/remesh) (vendor)
- High-poly/low-poly bake: retopologize, then bake normal, AO and displacement. Goal is watertight, quad-dominant geometry, triangles only in non-deforming areas. Source: [Tripo retopology pipeline article](https://www.tripo3d.ai/blog/ai-workflow-to-reduce-manual-retopology) (vendor)
- Retopologize before texturing, so materials map to the final mesh. Source: [Tripo workflow guide](https://www.tripo3d.ai/blog/ai-workflow-reduce-manual-retopology-generated-3d-models) (vendor)
- Free tools: Blender (manual edge flow), Instant Meshes (automatic retopology). Most artists pair one AI tool with one manual tool. Source: [Tripo workflow guide](https://www.tripo3d.ai/blog/ai-workflow-to-reduce-manual-retopology) (vendor)
- Polycount forum: one artist says image-to-3D saves little time because the cleanup is like photogrammetry clean-up. Another says these tools suit 3D printing or bad scans more than game art. Source: [Polycount thread](https://polycount.com/discussion/comment/2809109) (anecdotal)
- Hunyuan3D-2.1 texture model outputs PBR (base, metal, roughness). Texture is unwrapped by the tool; the mesh needs clean UVs before any re-texture. Source: [Hunyuan3D-2.1 README](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)

### Recipe for this project (suggested, not verified by a source)
1. Generate blockout from a clean, flat-lit, front + side reference (see Key Q6).
2. Cut the AI mesh into chunks in Blender. Re-make the rock-golem silhouette by hand. The project's art rules want chunky, touching, non-perfect-box parts, so use the AI mesh only as a guide.
3. Retopologize chunks in Blender (Remesh or Instant Meshes for static rock; hand quads for limbs).
4. Bake normal and AO from the AI/high mesh to the low mesh.
5. Texture by hand in the project's style (hand-painted), not the AI texture. Re-texture via projection of concept art (StableProjectorz with the TRELLIS.2 fork, Substance Painter if available) only after the shape is final.
6. Run the project's model-rule checks (no shimmer, layered parts, round doors) before accepting.

### Gaps
- No ZBrush, QuadRemesher or ZRemesher comparisons found. **GAP**
- No 80.lv or YouTube comparison found. **GAP**
- No Reddit r/gamedev or r/blender thread was found by search. **GAP**

## Key question 6: Failure modes and input tips

### Cited Findings
- Hunyuan3D-2.x and TRELLIS.2 are reported as producing sharp, complex surfaces. Per-tool failure cases on stylized creatures are not documented in the sources read. **GAP**
- Multi-view input (2–4 views) is the documented route to better geometry and material fidelity in Hunyuan 3D 3.0. Source: [ComfyUI blog](https://blog.comfy.org/p/hunyuan-3d-30-in-comfyui-state-of)
- TRELLIS.2 reports that it handles thin and open structures, but the back side of a single-image input is still a guess. This is an inference from the single-image design, not a sourced claim.

### Inferences (typical failure modes; from general knowledge, not from sources read)
- Soft, blobby shapes: common with single images. Fix with a stronger front reference and a higher-resolution setting.
- Baked lighting in the texture: AI textures often carry shadows from the reference. Use a flat-lit, orthographic reference to limit this.
- Bad back side: single-image input guesses the back. Use multi-view or a hand-modelled back.
- Melted rock edges: sharp-feature tools (TRELLIS.2) may still round edges. Expect to re-chamfer by hand.

### Input advice for the rock golem
- Clean orthographic front, side and back (or a turnaround) with flat, even light and no cast shadows.
- Plain background; one object per image.
- High resolution (at least 1024 px per side) with the subject filling most of the frame.

## Newer 2026 tools
- No 2026 tools were verified in this run beyond Hunyuan 3D 3.0 (Feb 2026, hosted). **GAP** for a full 2026 survey.

## Gaps summary (what was NOT verified)
1. Independent quality comparison on stylized creatures (all tools).
2. Sparc3D, Step1X-3D, Direct3D-S2, CraftsMan, Hi3DGen: no sources read.
3. Tripo and Meshy current model versions and their multi-view support. Pricing sources disagree (see below).
4. Rodin Gen-2 / Gen-2.5 terms.
5. Hunyuan 3D 3.0 and Omni open-weight status and local VRAM.
6. TRELLIS.2-4B model-weight licence on Hugging Face.
7. Legal opinion on Steam use of AI outputs and the Hunyuan territory rule.
8. Reddit, 80.lv and YouTube reviews (not found).

## Pricing (conflicting; verify live)
- Meshy: Pro around $20/month (1,000 credits) per one aggregator; another lists Max $39.90 and Ultra $99.90. Source: [Meshy pricing docs](https://docs.meshy.ai/pricing) and aggregators. Sources conflict.
- Rodin: Creator plan around $30/month for 30 credits per one aggregator; API via Business plan ($120). Source: aggregator. Conflicting.
- Per-generation rough cost (Sloyd comparison): Meshy 6 about $0.40, Tripo v3.1 about $0.30, Rodin Gen 2.5 about $0.29. Source: [Sloyd pricing blog](https://www.sloyd.ai/blog/ai-3d-model-generator-pricing) (vendor comparison; rough).
- Hunyuan 3D 3.0 hosted pricing: **GAP**.
- Rule: check each vendor's live pricing page on the day of purchase; the aggregator pages were checked at different dates.

## Recommendation for this project (short)
1. Do not use Hunyuan3D models for a commercial release if the owner or the company is in the EU, UK or South Korea. Check the licence text with a lawyer first.
2. Test TRELLIS.2 with the StableProjectorz 8 GB fork on the user's card on a rock-golem concept sheet. Judge geometry sharpness against the project's model rules.
3. Test Hunyuan3D-2.1 shape-only locally on a 16 GB card, if the owner is outside the excluded territories.
4. Keep the AI mesh as a blockout only. Retopologize, bake, and hand-paint in the project's style (consistent with the project's art rules and the "no Play-Doh" rule).
5. Log the tool, version, licence text, plan and date for every generated asset in `CREDITS.md`.
