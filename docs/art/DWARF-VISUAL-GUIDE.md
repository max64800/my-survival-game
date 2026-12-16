# Player dwarves • visual guide

Updated 14 December 2026. Read alongside [model rules](MODEL-RULES.md) and [animation rules](ANIMATION-RULES.md). These notes cover the four player dwarves. Enemy models have their own direction.

**Start from the moving game dwarves.** The owner prefers their existing character, with more expressive beards, believable cloth and individual builds. Keep the four recognizable at game distance. Compare the same pose from the same angle before and after a change.

## What the owner wants

| Keep or improve | Avoid |
|---|---|
| Use the actual animated 3D characters as the reference. Preserve faces, proportions and familiar motion. | Treating the drawings on the left of the earlier review as the game models. |
| Strong, rugged fantasy shapes, with Conan Exiles as a mood reference. Stout bodies with natural curves and a little unevenness. | The blocky, Roblox-like V2 rebuild. The owner also disliked overly perfect, Sims-like characters. |
| Keep the better beard shapes from the experiments. Give hair, braids and loose clothing a little delayed movement. | Rigid hair, vibrating idle poses, or changing approved strides while adding secondary motion. |
| Put detail into the tunic, sleeves, skin, repairs, seams, creases and cape fabric. Make clothing look worn and fitted. | The added fur, leaf and metal shoulder pads on the tunics. The owner explicitly asked to remove them. Keep that decision separate from the existing metal armor designs. |
| Belts stay outside the shirt. Straps and buckles move with the wearer. Arms taper into visible wristbands. | Belts disappearing under cloth, straps fixed to the frame, inflated forearms and skin covering the cuffs. |
| Capes start high, touching the shoulder straps, and hang close down the back. Long hems can brush the floor. Show a clear sway when walking and flowing, separately moving corners when running. | A low attachment, a hovering collar, a tent-shaped gap behind the back, clipping through shoulders or belts, and a stiff sheet during a run. |
| Give the four personalities through readable differences in build, grooming and clothing. Let the owner spin, pause and compare them in one review. | Replacing all four designs or piling on unrelated accessories after a narrow fix request. |

The owner liked the V3 direction and found copper a good starting point. The first leather coat looked plastic, the pants stayed unchanged and bronze looked like a copper recolor. Treat the entire outfit as a set. Give higher tiers a distinct shape. **The owner really likes the revised bronze armor, especially the small mohawk. Preserve it.** Leather still needs a mature, practical look. The new shoulder and collar fit awaits review.

## What is in the game

The dwarf should start falling as soon as a hit stuns or knocks him down. Check the fall, floor contact and get-up from the side and the game camera, including with a two-handed weapon. For F1204, the body sank into the floor when the game checked its height before the dwarf's final pose. Measure contact after the skeleton modifiers run.

[Dwarves V3](../../Dwarves%20V3.html) remains the orbit viewer. The playable player models now use the V3 shapes, clothing and armor through [DwarfOutfit](../../src/player/dwarf_outfit.gd). [V2](../../Dwarves%20V2.html) remains a historical comparison for beard and silhouette experiments.

The local player and remote players both use DwarfModel and the existing equipment messages. Leave enemy rigs alone. Preserve the game's walking, hand sockets and hair springs. The game uses its own shaders and samples the viewer's cape motion at 16 points each for idle, walk, run and sprint. The cape follows the chest and blends as speed changes. It has a floor limit and no collision solver for walls or other players. Check crouching, rolls and steep hills separately.

- Use a single shoulder pattern on the leather lining and the outside. Project the same strap across the moving shoulder. The owner rejected patches that looked like extra pads. Keep the beard above the chest opening.
- Fit trousers directly to the legs. The old fallback thigh tubes and the new trousers occupy the same space. Remove the old braid rings when a helmet supplies fitted braids.
- Bind every extra mesh to its parent skeleton. Merge bone lists by **name** before combining meshes. Elder and Blond have fewer hair joints, so copying indices made some gear use the wrong joints and caused Godot bounds errors.
- Save the painted maps as ImageTexture resources with mipmaps. The first headless compressed texture export produced bright pink cloth in Forward+. Always check a rendered frame after a headless conversion.
- Keep the per-face sculpt and the original game rig scale. Copying the viewer's extra width and height multiplier onto the skeleton skewed a forearm socket and broke the grip test. Verify an equipped walk from the side.

### Rebuilding the playable assets

After the viewer exports below, run `node tools/dwarf_v3/game_textures.cjs` and `node tools/dwarf_v3/bake_game.mjs --cloth` from the repository root. The texture script uses a temporary Chrome profile. The bake uses Three from the motion editor. Run `tools/dwarf_v3/convert_game.gd` with the project's muted headless Godot script runner. Keep the resulting [native resources](../../assets/characters/dwarf/v3/) with the game. The browser and intermediate build files are unnecessary at play time.

Use `python tools/codex_start.py --test only=dwarf_outfit` for full sets, mixed gear and removal. For a visual check run `tools/dwarf_v3/check_game.gd` in windowed Godot at 1400×600 with `--fixed-fps 30` and `-- claude=v3`. Inspect `tools/dwarf_v3/build/game-*.jpg` for front idle, rear sprint, side walk with a held tool and a high view during a transition. Check the log for rendering errors. This uses real player models in a review scene, separate from a world playthrough.

### The four looks

These are current design choices. The owner has not assigned gameplay roles or approved every accessory.

| Dwarf and file ID | Visual cues | Current accessories |
|---|---|---|
| Ginger, `happy` | Stout, copper braids, teal cape with peaks and a sun | Turquoise clasp and leather pouch |
| Topknot, `topknot` | Broad, dark braids, red cape with a flame and forked hem | Red clasp and overlapping belt plates |
| Elder, `oldsly` | Narrower, white hair, green cape with a tree and rounded hem | Green clasp and corked bottles |
| Blond, `blond` | Taller, blond double braids, blue cape with a winged star and pointed hem | Blue clasp and brass compass |

### Trailer direction

Keep the four tough and fun, with dry reactions and recognizable faces. The owner wants dark, stylized 3D with visible magic. The first movie-style pass went too far toward realistic skin and hair, and the first stylized pass made the dwarves look too angry and childish.

Use the owner-selected cavern and Rock Beetle board as the style reference. The owner rejected the first fortress and weapons board, particularly the unconvincing castle and the mace behind the dwarf. Block the fortress with the Stonehold kit, and check the mace and other weapon grips on the actual rigs.

For the awakening, Ginger breaks his own stone shell, then kicks through the other dwarves' shells. At the final doors, the four have distinct weapons and a mix of current copper and bronze armor. Use the live player sets as reference. The doorway and dialogue keep the person beyond it a mystery. The draft uses fading light in the cracks to show the curse breaking.

The owner wants Ginger coughing stone dust as he breaks free. Keep the other three fully petrified until their shells break. The stone follows their faces, hair and clothes, and each dwarf is frozen in a different interrupted pose. At the doors, shoot from behind the four. The golems start their charge after Ginger finishes the line.

For the trailer, the four fights happen together in one dungeon. The camera moves among the fighters in one continuous shot. The owner rejected the still-board pan and stepped character poses. Preserve the painted character of the boards with fully animated acting, real depth and physical contact. See [the PC trailer brief](../../video/trailer/README.md).

### Armor

In the viewer use **Armor** to choose Tunic, Leather, Copper or Bronze. Toggle Helmet and Cape separately. Original and Revised share the camera and animation time. In the game, equip the existing items. The chest determines the cape.

| Set | Existing game base | Details added in V3 |
|---|---|---|
| Leather | `armor_hide.glb` with fitted bracers, a cap seal and layered buckle tab | The owner likes the dyed redesign and flagged top coverage on all four. Preserve deep teal for Ginger, oxblood for Topknot, forest green for Elder and dark blue for Blond. Keep grain and natural hide edges. |
| Copper | `armor_copper_plate.glb` plus legs and boots from `armor_copper.glb` | Softer hammered highlights, dark engraved bands and copper trim. Keep the earlier F997 request for less glare in mind. |
| Bronze | `armor_bronze_plate.glb` plus legs and boots from `armor_bronze.glb` | Muted gold, green patina, a raised enamel crest and three overlapping pointed waist plates. Check the outline from the side. |

The plates retain their existing shoulder shapes. Each revised suit has a separate clasp with a colored stone. Preserve the owner's ability to judge these choices before changing the game.

## Failures worth testing again

| What went wrong | What worked in V3 | How to catch a return |
|---|---|---|
| Idle shivered and running looked backward. Headless export timestamps skipped poses. | Read consecutive fixed 30 Hz keys after settling. Use the source cycle and game playback rate. Close the loop and blend changes over 180 ms. | Step across the loop seam. Watch head motion at idle and check planted feet travel backward relative to the runner. Switch between all four speeds. |
| A belt followed every wrinkle or picked the shirt lining. Long shirt triangles crossed its upper edge. | Sample the outer shirt at 32 points, fit a continuous beveled oval, gather the cloth underneath and tuck strap ends into it. | With the cape off, orbit the waist in sprint. Test triangle edges at both belt boundaries as well as vertices. |
| Topknot's inner forearms ballooned above both cuffs. The waist deformation reached the elbows. | Exclude arms using the unposed mesh before applying belt pressure. Taper the revised arm by up to 21% near the elbow and leave wrist and hand joints intact. | Recreate the owner's front walk screenshot around frames 8–11 at 30 Hz. Check both black bands, the gap to the ribs and the bent elbow in side sprint. |
| Raising the cape made the gold collar float. A single sloping support plane pushed the whole panel backward. Bringing it closer then exposed the belt through the crest. | Pin the collar ends to the moving straps. Blend shoulder clearance into a vertical fall and give the belt its own clearance. Keep delayed waves, independent corners and floor contact. | Match the owner's Blond side idle and high rear close-up. Look for air under the collar, a large bow behind the ribs or a broken star. Check Elder in side sprint and the entire lineup from behind. |
| Large shoulder pieces swung across the chest. | Joint anchoring improved motion, but the owner disliked the design. The pieces were removed. Sleeve borders and tunic stitching replaced them. | Check the plain tunic with the cape off. Keep the small strap clasp distinct from a shoulder pad. |
| Shared armor moved incorrectly on Elder and Blond. | Map shared joints by name. Their rigs have 91 joints versus 105 on Ginger and Topknot. Use the wearer's own skeleton for fitted helmet hair. | Check all four faces, legs and boots together. Switching sets on Ginger alone missed this. |
| Helmets turned faces black. Ginger's old cap used the wrong face texture layout. Crown compression then distorted his eyebrows. A braid ring floated behind metal armor. | Disable missing vertex colors on helmet hair. Fit Ginger's own painted head under the lining, preserving eyes and front braids. Hide loose rings with metal helmets. | Inspect face and rear views with helmets on and off. Look for dark patches, exposed eyes, flattened brows, braids buried in plates or detached rings. |
| Tunic fabric showed through the leather body. | Disable tunic belt pressure under armor and ease the garment inward. Keep the decorative clasp rigid by sharing one set of skin weights. | Inspect the waist and chest in a bend. Switch back to Tunic and verify its belt and accessories return. |
| Ginger's hair pierced the cap. Blond had an empty opening for a rear braid. | Tuck Ginger's crown and roots under the cap. Fit Blond's lining to his bare nape. | Orbit each helmet from above and behind. |
| Topknot's rear ring floated. Front rings slipped on Topknot, Elder and Blond. | Match each band's shape and motion to the braid it wraps. Hide ties covered by the helmet. | Step through a stride from front and rear with helmets on and off. |
| Coats and backplates broke through capes. | Fit the cloth to moving armor, belt and rivets. Keep the shirt fit for Tunic. | Check the collar, emblem and sides at rest and during a deep forward lean. |
| Pushing the entire cape clear left leather floating and metal collars flickering. | Bury the top edge under the coat near the neck. Bind it to fixed samples of that suit and blend into free cloth below. | Watch the upper edge over several strides from behind, including Blond. Check side gaps while paused. |
| Raising the whole coat and shrinking the shirt left hollow shoulders and pushed the collar across Ginger's beard. Front and side views missed the holes. | Keep the rear cape seat high. Scoop only the front below the beard. Use the continuous shirt mesh as a leather lining across both shoulders and turn in only the cuff. Fit the upper chest beneath the neckline. Keep pads off. | From Face, orbit high above Ginger until the cap crown and both shoulders are visible together. Check behind the stitches, under the beard and around the neck. Repeat on Blond and inspect all four from the front, including a forward lean. |
| Topknot and Elder rear braids hovered. Elder's hair showed through metal headwear. | Bend the tips and bands down toward leather capes at rest. Ease off during a sprint. Tuck short hair under metal helmets. | A rear view hides the gap. Inspect the profile and toggle the cape. |
| Ginger's collar crossed all three braids in the owner's close-up. A clean idle pose missed overlap in motion. | Move the front locks and bands together as the torso leans. Leave the face and rear hair alone. | Open `Dwarves V3.html#leather`. Check the front, side and overhead, especially Walk frame 15 and Run frame 6. Run `node tools/dwarf_v3/check_beard.mjs`. Count individual points because rounded percentages hid six overlaps. The check samples the outer coat only. |
| The first dyed prototype looked too bright in the lineup. | Darken the dye, break up the shoulders with saddle straps, leave the lower boots russet and repeat the cap color on the knees and bracers. | Check the full lineup before close-ups. Look for a gap between glove cuff and bracer, floating cap trim and a buckle tab buried in the thighs during a sprint. |
| The shirt lining alone left the top looking incomplete. Extending the collar over both shoulders looked like separate pads. Ginger's marked side view showed the rear strap split where the layers crossed. | End the collar inside the coat before either strap. Keep the existing fitted coat and lining across the shoulders. Project each strap and both rows of stitching in a single moving frame shared by those surfaces. | Inspect Ginger from a high side angle with the cape visible, then from the front. Follow the strap all the way from the cape down to the trim while walking and running. Check all four for holes from above. |
| Blond's marked screenshot showed a lighter band across the shoulders and short straps. Matching the colors alone left a dark step across the chest. | Use the same grain, strap path, stitching and matte lighting across coat, lining and yoke. Fade into the decorative trim. | Check Blond in Face view angled down until the upper chest and both sleeves fill the frame. Trace each strap across the join. Inspect in motion and with the other dyes. |
| Copper and bronze fist bands floated and armpits were bare. | Seat glove plates on the liner with matching joint weights. Bridge the underarm with flexible mail. | Pause a sprint at peak arm swing. Inspect both fists and the gaps below the shoulders. |

## Review and rebuild

1. Check current work and recent commits. Preserve other chats' edits. Use the project launch and memory rules in [AGENTS.md](../../AGENTS.md).
2. Start with **Original** and **Revised** at the same frame. Check all four dwarves solo and together. Orbit front, side, back and above the collar. Test idle, walk, run, sprint, transitions, pause, slow play and frame stepping. Compare with supplied screenshots.
3. For armor, cover four dwarves × three sets × four clips, plus switching back to the tunic. Check the helmet and cape independently. Numerical checks can miss visible intersections. Record which poses were actually seen.
4. Keep one visual feedback round per request. Give the owner a direct viewer link and a short list of changes and unverified items. For game integration, repeat inspection in Godot, including grips, foot contact and clearance, then run the relevant game tests.

The source lives in [tools/dwarf_v3](../../tools/dwarf_v3/). Edit the source and rebuild the HTML. Keep the last working viewer until the replacement passes. An earlier edit accidentally wrote build code into `viewer.js`. The working HTML and earlier source excerpts allowed recovery.

| Task | Entry points |
|---|---|
| Body, hair and timing | `export.py`, `sculpt.py`, `check_motion.mjs` |
| Belt, straps and accessories | `harness.js` |
| Tunic, forearm taper, braid motion and cape | `tailor.js` |
| Armor data and fitting | `pack_armor.py`, `armor.js`, [game rig](../../src/player/dwarf_rig.gd) and [game assets](../../assets/characters/dwarf/) |
| Controls and offline build | `index.html`, `viewer.js`, `build.cjs`. Three.js and esbuild come from `video/editor/motion`. |

From the repository root, reuse existing local exports for viewer-only changes. If the four review meshes are missing or the bodies changed, run `python tools/dwarf_v3/export.py` under the Godot rules, then run Blender 5.3 through `python tools/quiet_run.py <Blender-executable> -b -t 4 --python-exit-code 1 --python tools/dwarf_v3/sculpt.py`. Pack armor after the review meshes exist. Repack if the kits are missing or their sources changed.

```text
python tools/dwarf_v3/pack_armor.py
node tools/dwarf_v3/check_motion.mjs
node tools/dwarf_v3/build.cjs
```

The motion check covers 16 body loops. The December 14 armor check sampled vertices over 48 combinations. Fit probes, browser scripts and screenshots under `build/` are local and ignored. They may be missing on another machine. The offline preview uses procedural cloth and sampled clearance. It does not guarantee collision-free gameplay.

## Keeping this guide current

When the owner responds, update the relevant preference or pending decision here. Replace superseded advice, keep the failure and regression check, and put the dated details in the session journal. The December 14 entries cover V2 review, V3, motion and clothing, capes, belt fit, personality, arms, screenshot comparison, cape contact and armor. Search the journal by those topics after inbox entries are merged.
