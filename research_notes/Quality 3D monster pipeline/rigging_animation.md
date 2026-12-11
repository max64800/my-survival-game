# Rigging and Animating a Stone Golem (2024-2026, solo indie, Godot 4)

Scope: how to rig and animate a heavy stone golem (big arms, haymaker punches, ground slam, stomp walk) and similar monsters. Focus on free or cheap tools with clear commercial-use licences, and on what works in Godot 4.

Verified on 2026-12-09 from the sources linked below. Where a fact could not be confirmed, it is listed under Gaps.

## 1. Rigging: how to rig a segmented stone creature

### Takeaway
For a golem made of rock pieces, the simplest reliable approach is rigid parenting: each rock chunk is its own mesh, parented to one bone, so it moves as one solid piece. Skinning (one mesh bent smoothly by many bones) is for soft bodies and humanoids. Rigid parts are the better fit for stone, and they also match the project's "every part touching, chunky" art rule. (Inference from the cited tool docs and the project art rules; no source found that states the pro practice directly.)

### Cited Findings
- UniRig's README says it "Aims to handle diverse model categories (humans, animals, objects)", with examples of a giraffe, a dragon and a rabbit. These are project claims; the README reports no separate test on non-humanoid models. [UniRig README](https://raw.githubusercontent.com/VAST-AI-Research/UniRig/main/README.md)
- UniRig needs a CUDA GPU with at least 8 GB VRAM, Python 3.11 and PyTorch 2.3.1 or later. Its own README says the skeleton and skinning checkpoint trained on Articulation-XL2.0 is available, while the "Full UniRig model checkpoints (Skeleton + Skinning) trained on Rig-XL/VRoid" are still "planned". [UniRig README](https://raw.githubusercontent.com/VAST-AI-Research/UniRig/main/README.md)
- The UniRig paper (SIGGRAPH 2025 / TOG) reports rigging in about 1-5 seconds. [arXiv 2504.12451](https://arxiv.org/html/2504.12451v1) and [Tripo blog](https://www.tripo3d.ai/blog/unrig-automated-3d-rigging)
- UniRig's README now points to SkinTokens as its successor. [GitHub](https://github.com/VAST-AI-Research/UniRig)
- Licence of UniRig code and weights: the README I fetched states no licence. A third-party ONNX export describes it as MIT, but I could not confirm that from the official page. Check the repo's LICENSE file before using it. [UniRig on Hugging Face](https://huggingface.co/VAST-AI/UniRig) and [ONNX export](https://huggingface.co/fernandotonon/QtMeshEditor-unirig-onnx)
- Puppeteer (NeurIPS 2025 Spotlight) releases inference code and checkpoints for automatic rigging and animation of 3D objects, and says it is template-free. A Gitee mirror lists Apache-2.0, but that is a third-party mirror and must be checked against the official GitHub repo. [Puppeteer README](https://raw.githubusercontent.com/Seed3D/Puppeteer/main/README.md), [Puppeteer paper](https://arxiv.org/html/2508.10898v1), [Gitee mirror](https://gitee.com/monkeycc/Puppeteer)
- MagicArticulate (CVPR 2025) is a template-free skeleton generator; its README says skeleton-generation weights were released. Its licence was not found. [MagicArticulate README](https://raw.githubusercontent.com/Seed3D/MagicArticulate/main/README.md)
- RigAnything (TOG / SIGGRAPH 2025) is aimed at diverse non-humanoid categories. I could not confirm that official code is released. [arXiv 2502.12135](https://arxiv.org/abs/2502.12135), [Adobe research page](https://research.adobe.com/publication/riganything-template-free-autoregressive-rigging-for-diverse-3d-assets)
- Mixamo: forum answers from Adobe community say commercial games are fine when the assets are embedded in the game, and that redistributing or reselling the raw files is restricted. One answer says the research exception excludes training machine-learning models. These are informal forum posts, not the official terms. The official FAQ (helpx.adobe.com) returned HTTP 403, so it could not be read. [Adobe community thread](https://community.adobe.com/t5/mixamo-discussions/mixamo-characters-for-commercial-games/td-p/11815020), [Adobe licensing FAQ thread](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775)
- Mixamo is built for humanoid skeletons only (a standard human bone layout). It cannot rig a golem. (Known from the tool's design; no source fetched to confirm the wording.)
- AccuRIG (Reallusion): free to use. The export step needs a free ActorCore account. A Reallusion forum reply says AccuRIG can be used for personal and commercial projects, and a staff reply says a fully self-made character can be rigged for a game. Reallusion describes it as a humanoid auto-rigger; no source confirmed non-humanoid support. Check the current EULA. [CG Channel, July 2025](https://www.cgchannel.com/2025/07/rig-and-animate-3d-characters-for-free-with-accurig-2-0/), [Reallusion forum](https://forum.reallusion.com/551972/reallusion-Accu-Rig-Free), [EULA thread](https://discussions.reallusion.com/t/question-about-accurig-2s-eula/15034)
- Auto-Rig Pro (Blender add-on): listed at about $50 for the full version with 12 months of updates on Superhive, and a $25 Lite tier on Blender Market. Licence is listed as GPL on Superhive, though one Superhive page mentions multiple licences. Its smart rig is aimed at biped (two-legged) bodies, so a golem would need manual setup. Prices from a sorceress.games blog conflict with vendor pages, so treat those as unreliable. [Superhive FAQ](https://superhivemarket.com/products/auto-rig-pro/faq), [Blender Market ratings](https://blendermarket.com/products/auto-rig-pro/ratings?page=29)
- Meshy API docs: automatic rigging costs 5 credits per request and animation 3 credits per action (up to 10 actions per request); the API needs a Pro plan or higher. Sources disagree on whether rigging and animating are free in the Meshy web app. Tripo rigging cost was reported as 25 credits per model via the API, not confirmed on Tripo's pricing page. [Meshy API pricing](https://docs.meshy.ai/api/pricing.md), [Tripo free auto-rig post](https://www.tripo3d.ai/blog/free-ai-auto-rigging-indie-games)

### Inferences
- For the golem, the most practical plan is: model each rock chunk as its own piece, rig a simple bone chain (spine, two big arms, two legs, a head), and parent each chunk to its bone. Auto-rigging tools that are built for humanoids (Mixamo, AccuRIG, Auto-Rig Pro's smart mode) will not fit a golem well.
- UniRig-type tools could help generate a first skeleton for a non-humanoid mesh, but the missing full checkpoint and unclear licence make them risky for a shipped game right now. Test on a copy first.
- Blender's built-in Rigify is free and open source (GPL). It is designed for humanoids but can be used for custom rigs. (Known from the tool's public licence; not searched in this round.)
- Any AI-made mesh still needs the project's rules (hand-built or reshaped in Blender by script). Auto-rigging a shipped model is fine if the mesh itself meets those rules.

### Gaps
- No source found for how the pros rig rock golems in practice (rigid chunks vs skinned shells). The rigid-parent approach is inference.
- Official Mixamo terms could not be read (403). Commercial-game use is supported only by forum posts.
- UniRig licence and full-checkpoint release status are unconfirmed.
- RigAnything and MagicArticulate licences are unconfirmed.
- Non-humanoid performance of any auto-rigger was not verified by an independent test.

## 2. Animation: making a heavy creature feel heavy

### Takeaway
Weight comes mostly from timing: slow windups, long pauses, and heavy follow-through. Squash and stretch should be small for stone. Big hits need a short freeze and a camera shake.

### Cited Findings
- Timing reflects weight: light objects move fast and heavy objects move slowly. [University animation course notes via search](https://courses.cs.washington.edu/courses/cse457/03sp/lectures/animation-principles.pdf)
- Anticipation: the longer the windup, the more powerful the action looks. [Michael Jungbluth, "Adding Weight to Your Game Design: Anticipation", Game Developer](https://gamedeveloper.com/design/adding-weight-to-your-game-design-part-2-anticipation)
- Follow-through: heavier parts lag further and stop more slowly. A very big thing can skip anticipation but needs strong follow-through to sell its mass. [Jungbluth, "Follow-through and overlap", Game Developer](https://gamedeveloper.com/design/adding-weight-to-your-game-design-part-5-follow-through-overlap)
- Exaggeration is a separate part of the same series. [Jungbluth, "Exaggeration", Game Developer](https://gamedeveloper.com/design/adding-weight-to-your-game-design-part-10-exaggeration)
- Squash and stretch can imply material: more means rubbery, less means hard. For stone, keep it small. Extreme squash or stretch can break the fit with collision shapes, so limit it to a few frames. [Game Developer, "12 principles for game animation"](https://www.gamedeveloper.com/game-platforms/12-principles-for-game-animation)
- Ben Fiquet's GDC 2018 talk "The Art of Wonder Boy: The Dragon's Trap" covers principle-based animation choices. It is not about golems. [Same article](https://www.gamedeveloper.com/game-platforms/12-principles-for-game-animation)

### Inferences
- Stomp walk: a slow lift, a held pause, a short camera dip and a dust puff on the landing sell mass. Keep arms moving a little behind the body (follow-through).
- Haymaker punch: long windup with the arm pulled back, a fast strike, a 2-4 frame freeze on impact, then a slow recovery.
- Ground slam: a tall raise, a hold, a sharp drop, a short shake, then a slow settle. Add rock chunks that lag behind for a second.
- Camera shake is best kept short and on big hits only.

### Gaps
- No GDC talk specifically about golem or boss creature animation was found in this search. A search of the GDC Vault for "large creature" or "boss animation" is the next step.

## 3. Animation generation and motion libraries

### Takeaway
Free and commercial-safe motion sources are: Quaternius Universal Animation Library (CC0, humanoid), and hand-keyframing in Blender for the golem. AI text-to-motion tools are research projects with unclear commercial terms, and SMPL body models carry non-commercial limits. Cascadeur's free tier cannot be used commercially.

### Cited Findings
- Quaternius Universal Animation Library: CC0 (public domain). 120+ animations on a universal humanoid rig, compatible with Godot. The second pack (January 2026) is also CC0. Humanoid only, so it cannot drive a golem directly, but it could be used for a humanoid enemy. [itch.io](https://quaternius.itch.io/universal-animation-library), [Godot Asset Library](https://store.godotengine.org/asset/quaternius/universal-animation-library/), [OpenGameArt](https://opengameart.org/content/universal-animation-library)
- Cascadeur: the free plan is non-commercial only. The EULA (version 2025.1) says a Free licence cannot be used in any project involving users for commercial use. The paid Indie tier is for small businesses under $100k a year; price figures on the plans page are inconsistent. [Cascadeur plans](https://cascadeur.com/plans), [Cascadeur EULA](https://cascadeur.com/agreement), [Cascadeur licensing FAQ](https://cascadeur.com/blog/general/cascadeurs-new-licensing-structure-comprehensive-faq)
- MotionGPT (OpenMotionLab, NeurIPS 2023): code under MIT. It needs SMPL, SMPL-X and PyTorch3D, and the datasets have their own licences. SMPL-X terms, as quoted in a dataset licence, are non-commercial research only. [MotionGPT repo](https://github.com/Davidciw/MotionGPT), [MotionGPT3 repo](https://github.com/OpenMotionLab/MotionGPT3)
- Mixamo: the AI/ML training restriction (forum post, not official) makes it unsafe as training data for any AI motion tool. [Adobe community](https://community.adobe.com/questions-696/commercial-use-of-mixamo-characters-in-ai-generated-videos-grok-imagine-1656292)

### Inferences
- Text-to-motion tools (MotionGPT and similar) output humanoid motion. Retargeting that to a golem is hard, and the SMPL licence blocks commercial use. Not recommended for shipping.
- Mixamo animations are fine in a game but cannot be fed into AI training, and cannot be used on a non-humanoid rig.
- Motion capture from video (DeepMotion, Move AI) was not researched in this round. Their costs and licences are unconfirmed; they are humanoid tools.

### Gaps
- DeepMotion, Move AI, ActorCore and Meshy/Tripo animation presets: licence and cost not checked in depth (Meshy/Tripo costs are in section 1).
- No check of the official Mixamo FAQ (403).

## 4. Procedural and code-driven animation in Godot 4

### Takeaway
Godot 4.6 brings back IK (inverse kinematics: solving a limb's bend from its target point) through IKModifier3D. This makes code-driven feet and hands on a rigid golem practical. Use AnimationPlayer for the main attacks and Tweens for small moves such as chunk wobble and camera shake.

### Cited Findings
- Godot 4.6 reintroduces IK. IKModifier3D has seven child classes, including FABRIK3D, CCDIK3D and JacobianIK3D. [Godot blog, "Inverse Kinematics returns to Godot 4.6"](https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/)
- FABRIK3D is position-based and good for simple chains; it can zig-zag when the target is close to the root. CCDIK3D is rotation-based and suited to chains with joint limits. JacobianIK3D is described as natural for organic movement. [Godot 4.6 class docs, FABRIK3D](https://docs.godotengine.org/en/4.6/classes/class_fabrik3d.html), [SkeletonModifier3D](https://docs.godotengine.org/en/4.6/classes/class_skeletonmodifier3d.html)
- In 4.6, BoneConstraint3D can target Node3D objects, not just bones. [Godot blog](https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/)
- Retargeting in Godot 4: Bone Rest is folded into animation values, which changes behaviour from Godot 3. Use a bone map and common bone names. [Godot 4.6 retargeting docs](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- Source note: one search summary called 4.6 a beta; the official docs pages are marked unstable. Check the stable release notes for the version used.

### Inferences
- Golem feet: use a FABRIK3D or CCDIK3D leg chain with a raycast to the ground for uneven floors. CCDIK3D fits joint-limited knees.
- Rigid chunks: a tween or a code spring on the chunk nodes gives a cheap follow-through lag, with no skinning needed.
- Walk cycle: an AnimationPlayer stomp cycle, with a code-driven camera dip on each landing.
- Ragdoll: not recommended for the golem; a chunk breaking off on death could use physics bodies on the chunk pieces.

### Gaps
- No source found on specific games with good procedural monster animation. Known examples from general experience are not cited here; the writer should check before using them.
- The exact release status of IK nodes in the Godot version in use needs a check.

## 5. Importing rigged glTF from Blender into Godot 4

### Cited Findings
- Apply all transforms in Blender before export. A glTF exported without this can leave a transform on the skeleton node, which breaks sharing. [Godot docs, Retargeting 3D Skeletons](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- Import animations as a shared AnimationLibrary. Godot recommends the track-removal options for this. If you import as scenes, some options should be off, or animated accessories may stop animating. [Godot docs](https://docs.godotengine.org/en/4.5/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- Root motion: position tracks are usually kept on the root and hips. A forum user found that a missing waist bone name broke retargeting. [Godot forum](https://forum.godotengine.org/t/retargeting-mixamo-animations-fails/39619)
- For shared animations with the original rest pose, Godot's Realtime Retarget Module is suggested. [Godot docs](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/retargeting_3d_skeletons.html)

### Inferences
- Name bones in plain English (Spine, UpperArm_L, Hand_R) to help auto-mapping.
- Keep rock chunks as separate meshes on bone attachments (BoneAttachment3D) or as meshes parented to bones in the scene, not as skinned pieces.

## Source list (for the writer)
- [UniRig README](https://raw.githubusercontent.com/VAST-AI-Research/UniRig/main/README.md)
- [UniRig on GitHub](https://github.com/VAST-AI-Research/UniRig)
- [UniRig on Hugging Face](https://huggingface.co/VAST-AI/UniRig)
- [UniRig paper](https://arxiv.org/html/2504.12451v1)
- [Puppeteer README](https://raw.githubusercontent.com/Seed3D/Puppeteer/main/README.md)
- [MagicArticulate README](https://raw.githubusercontent.com/Seed3D/MagicArticulate/main/README.md)
- [RigAnything paper](https://arxiv.org/abs/2502.12135)
- [Adobe Mixamo community threads](https://community.adobe.com/t5/mixamo-discussions/mixamo-characters-for-commercial-games/td-p/11815020)
- [AccuRIG 2.0 coverage, CG Channel](https://www.cgchannel.com/2025/07/rig-and-animate-3d-characters-for-free-with-accurig-2-0/)
- [Auto-Rig Pro FAQ, Superhive](https://superhivemarket.com/products/auto-rig-pro/faq)
- [Meshy API pricing](https://docs.meshy.ai/api/pricing.md)
- [Quaternius Universal Animation Library](https://quaternius.itch.io/universal-animation-library)
- [Cascadeur plans](https://cascadeur.com/plans)
- [Cascadeur EULA](https://cascadeur.com/agreement)
- [MotionGPT](https://github.com/Davidciw/MotionGPT)
- [Godot 4.6 IK blog](https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/)
- [Godot 4.6 SkeletonModifier3D docs](https://docs.godotengine.org/en/4.6/classes/class_skeletonmodifier3d.html)
- [Godot retargeting docs](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/retargeting_3d_skeletons.html)
- [Jungbluth, Adding Weight series, Game Developer](https://gamedeveloper.com/design/adding-weight-to-your-game-design-part-2-anticipation)
- [12 principles for game animation, Game Developer](https://www.gamedeveloper.com/game-platforms/12-principles-for-game-animation)

## Recommendation summary (for the writer)
1. Rig the golem by hand in Blender: one bone chain, rock chunks rigidly parented to bones. Use Blender's built-in Rigify (free, GPL) or a simple hand rig. Avoid humanoid auto-riggers for this body.
2. Animate the key moves by hand in Blender (windup, strike, freeze, recovery), following the weight principles above.
3. Use Godot 4.6+ IK (FABRIK3D or CCDIK3D) for feet on uneven ground, and tweens for chunk wobble and camera shake.
4. Free motion sources: Quaternius (CC0) for humanoid enemies only. Do not use Cascadeur's free plan for this commercial project; its Indie plan needs a check. Skip SMPL-based text-to-motion tools for commercial work.
5. Possible later test: UniRig or Puppeteer on a copy of a golem mesh, only after the licence is confirmed in the official repo.
6. Verify before relying on it: Mixamo official terms (not read), AccuRIG non-humanoid support, UniRig licence, Cascadeur Indie pricing.
