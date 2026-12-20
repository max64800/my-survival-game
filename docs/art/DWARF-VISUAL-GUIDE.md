# Player dwarves • visual guide

Updated 16 December 2026. Read alongside [model rules](MODEL-RULES.md) and [animation rules](ANIMATION-RULES.md). These notes cover the four player dwarves. Enemy models have their own direction.

**Start from the moving game dwarves.** The owner prefers their existing character, with more expressive beards, believable cloth and individual builds. Keep the four recognizable at game distance. Compare the same pose from the same angle before and after a change.

## What the owner wants

16 December • More visible detail on the dwarves at normal play distance in warm, dark caves. No specific outfit or body redesign was chosen. Review separately from enemies.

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

Keep the tool planted in the same place in the palm from walk through sprint, especially the pickaxe. Keep mace hits forward, the larger shield clear of the knuckles and the cape behind the back during sword cuts and axe carries.

Let the shield lead the sword wind-up and open away from the follow-through. Even from a standstill the dwarf should step into each cut and change sides on the next. Avoid a spinning maul. From the side, the cape should curve over the shoulder blades, tuck in above the belt and trail away at the hem.

### Pending arena experiment

The arena should reward learning one weapon. Keep the results of a given input consistent, change the attack that follows a roll or a parry and let the player choose whether to stay close for a finisher. Check neutral, recovery, fast follow-up, miss and counter against a moving enemy. Timing alone cannot validate the pose.

| Weapon | Neutral rhythm | After roll | After parry |
| --- | --- | --- | --- |
| Sword | High right cut, high return, overhead | Low entry into thrust | Directed thrust |
| Mace | Drop, rise, sweep, overhead | Rising blow | Overhead punish |
| Spear | Low rake, high hook, long thrust | Rising point | Direct point |

Keep the shield boss facing the forward hemisphere. Aim the grip from the current shoulder and let the elbow bend away from the ribs. Check the side and back of the standing cape, the roll at floor contact and the sword edge against the palm. Evaluate proportions only after inspecting those poses. A previous short roll travelled 3 m then drifted roughly another 0.58 m on the flat test floor.

The [Miyazaki interview](https://www.famitsu.com/news/201109/07049733.html) covers familiar weapons, intuitive actions and progression. [Valheim stagger](https://valheim.weirdgloop.org/w/Damage_mechanics) illustrates the value of a defensive opening. The [Grounded 1.3 changes](https://grounded.obsidian.net/news/grounded/update-1-3) give a reason to finish a chain. These informed the experiment. The new moves need live validation.

In the Iron Trial only, let the great axe and maul trail from one hand. Sweep broadly with the left arm out for balance and displace nearby targets. Check both swing directions, the return to rest and the rear camera before promoting this style to regular play.

#### Combat reference and test criteria

- [Eric Jacobus on performing Demon's Souls](https://blog.playstation.com/2021/03/26/what-demons-souls-can-teach-stunt-performers-about-human-movement/) describes matching anticipation to the action and varying recovery by weapon. Check for a strong opening silhouette and a visible brake after contact.
- [Dark Souls longsword](https://darksouls.wikidot.com/longsword) and [mace](https://darksouls.wikidot.com/mace) distinguish alternating cuts from chops. For the dwarf, check the mace head rises higher than the sword and completes the blow below the hand. Preserve the previous end pose for the return stroke.
- [Dark Souls animation study](https://tom-baas.nl/wp-content/uploads/2024/01/Game_Research_DS1.pdf) separates hit detection from wind-up and blend-out for an ultra greatsword. [Game Developer's attack breakdown](https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3) examines enemy readability. Use these as qualitative references. All distances and timings below were chosen for this dwarf.

- [Valheim swords](https://valheim.weirdgloop.org/w/Swords) have a quicker second swing and a stronger finish, with a forward step on each hit. The dwarf closes distance early, then slows down for the follow-through. [Grounded 1.3](https://grounded.obsidian.net/news/grounded/update-1-3) made the first two hits consistent and rewarded completion. Keep the existing dwarf damage tables while evaluating that rhythm.
- The owner wants stronger side coverage from sword, mace and spear. Remove the spear spin and keep the last thrust in front. Use Dark Souls, Valheim and Grounded for combat feel. Exclude Conan Exiles and 7 Days to Die from combat references.

| Trial opener | Duration (s) | Contact (s) | Forward step (m) | Damage arc |
| --- | ---: | ---: | ---: | ---: |
| Sword | 0.69 | 0.27 | 0.56 | 186° |
| Mace | 0.78 | 0.32 | 0.57 | 176° |
| Spear | 0.62 | 0.24 | 0.43 | 152° |
| Great axe | 0.91 | 0.39 | 0.72 | 208° |
| Great maul | 1.01 | 0.44 | 0.68 | 202° |

Check for two sweeping spear cuts followed by a planted 58° thrust. On heavy attack, the axe sweeps broadly while the maul gets a supporting hand and comes down hard. Check the new hit pause on a target and compare with a miss. Confirm the impact pause releases before the next input.

Check a fourth consecutive sword hit with no direction input. The lateral step should reverse even when the damage combo restarts. Repeat next to a wall to check the collision response. Review the shield and cape from opposite sides. Footwork uses the normal walking blend and the character collision solver. The combat system still checks a cone at the contact beat.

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


## Combat studio, 17 December

Owner direction. Use broad cuts from both sides with the legs and torso driving the shoulders. Reserve the point for deliberate thrusts. Grip the shield near its leading rim and pass the forearm through one broad central cuff. Keep the collar against the shoulders and allow the cape to drop naturally.

Experiment. CombatStudio.cmd uses the Iron Trial rig in isolation. Drag to orbit, use the wheel to zoom and right drag for elevation. Choose an individual move or loop a chain. Inspect the fist, inside of the shield, knee plant and cape from both sides. The studio tracks the actor during steps. Damage, opponents and collision response remain in PlayIronTrial.cmd. Rebuild the test backs with GEAR_KIND=shield and STRAPPED=1 in dwarven_tiers.py and bake the four braced files using BAKE_EQUIPMENT=1.

## Unarmored sword study, December 17

Owner direction. Start with a simple dwarven body and the existing sword and shield. Judge movement without armor or character decoration.

Experiment on the review branch. SwordStudy.cmd launches a separate mannequin with its own skeleton. It has fixed arm segments, a bent elbow plane, articulated feet, grip-relative hand frames and unscaled braced bronze shield. The sword keys are continuous through crosscut, return, overhead and thrust. The single-clip viewer adds a guard recovery which is separate from the combo. Use the timeline, side views and overhead camera. The four focused checks are in test_sword_study.gd. Inspect wrist alignment, body clearance, perceived mass and boot planting before considering an equipment or gameplay port. Cape and beard remain out of scope.

Sword study follow-up. Both cuts now lead with separate feet. Check the plant before each hit, the shoulder drawing the shield out of the way, and the direct point after the chop. Contact freezes the selected attack and shows a ring at its intended height and reach. Green means the blade segment passes within 13.5 cm of the ring center. This is a pose check. Live damage, enemy reactions and equipment fit need separate testing.

Wrist feedback. The owner still saw broken wrist poses and poor blade travel despite the first contact checks. Review full swings with Blade path enabled. Check the continuous low exit into the rising return, the overhead load and the straight thrust. The wrist should retain its seat on the grip in every view. Check absolute bend, per-frame change and pommel clearance separately. The viewer draws the sword tip from its mesh-local endpoint. Gold marks the strike interval and blue shows preparation and recovery.

### December 18 sword review

Owner feedback on the PC study. Make the thumb clearly sit at the guard and the little finger at the pommel. Extend early, stay long through both diagonals, and fold only as the cut finishes low outside the left boot. Keep the hand low and off the chin at rest, after the chop and through thrust recovery. Keep the overhead load. Carry a substantial dwarven shield.

Mac study experiment, awaiting review. Compare the lowered guard and new thumb silhouette from the sword side. Check the crosscut, low reversal, shorter rising path and shield clearance in the full sequence and in repeat mode. The board scale is local to this viewer. No equipped or gameplay changes.

Edge feedback, December 18. Lead the descending diagonal with the sharp edge from the start. Bias the wrist slightly left through contact. Roll the grip with the forearm at the low stop so the same edge leads back up, then turn again for the chop. Keep the thrust. Use Edge in the viewer to trace the same bevel through both turns. The new sequence remains a study pending review.

Close guard feedback. Drop the wrist slightly as the first cut comes past the face. Keep the elbow steady as the hand turns low. Keep the shield shoulder connected, carry the shield out to the side during attacks and bring the hand close to the right ribs for the thrust wind-up. Check the opening from the front and the low turn from above. This is still an unapproved study.

Straight opening revision, December 18. Load the first diagonal with the arm extended. In the top view the point should continue beyond the wrist along the shoulder-to-hand diagonal at contact. Keep both reversals local to the grip with a quiet elbow. The thrust now draws behind the sword shoulder with a deep torso turn, replacing the short rib-level chamber. Preserve the forward drive. Pending review in the isolated viewer.

Video reference revision. Use the two front takes and side take for poses only. Keep normal combat durations. Carry the sword level beside the hip, board lowered at the other side. Bend the elbow on the draw as demonstrated, then extend through contact. Maintain forward lean through the low turnover and unfold with the rising cut. Avoid an elbow orbit when the forearm turns. Review pending.

Side-by-side feedback. In the opening crosscut, keep the fist near shoulder level with the point diagonally up as the body turns. For the thrust, draw back near the belt with the blade nearly level. Keep the same final target and attack durations. Check the transition from the front and the thrust chamber from the sword side.

Direct thrust feedback. Preserve the start of the first cut. Once the sword comes down, carry the fist continuously down past the torso, clear of the mouth. Keep the thrust simple. Draw the hand back at the waist and stab forward with no grip roll. Check both the full sequence and the isolated repeat.

Thrust extension feedback. Match the near-straight shoulder, elbow and wrist shown in the side reference. Keep a soft bend at contact and let the elbow fold back without lifting above the reach line. Maintain the direct grip and waist-level pullback.

Sword wardrobe feedback. Compare the unarmored tunic, leather, copper and bronze on the same pose. Broaden the shoulder silhouette slightly, keep both relaxed arms outside the belt and leave visible neck between the collar and the head. Fit the armor to this rig and let the braids lag behind turns. The study keeps the mannequin available for joint checks. This is a preview and does not replace gameplay equipment.

December 18 wardrobe and weapon feedback. Check the waist draw from above and the sword side. Keep the blade outside the breastplate, the elbow soft and below the reach line through the first reversal, and the shield clear of the cutting arm. Seat the metal helmets over the eyes with the nose behind the guard. Check the back of the belt and skirt for exposed pants and stray textures during deep bends. Keep the rear braid rooted at the head and let the beard follow turns in all four outfits.

Motion study scope. Review the mace, spear, two-handed hammer, two-handed axe, crossbow, pickaxe, wood axe and shovel separately. Check grip, weight transfer, contact and recovery with the same cameras used for the sword. All remain pending owner review.

December 18 combo feedback. The first tool pass was rated 4/10 by the owner. Prioritize recognizable weapon-specific combos and impact, a slim spearhead, wider two-handed spacing and distinct heavy attacks for weapons without a shield. Make the crossbow reload readable and require it between manual shots. Give the pick a long diagonal stroke, the wood axe a broad swing and the shovel more size. Keep these in review until the owner has assessed them in motion.

December 18 owner review, bronze combat. Preserve the sword, spear and wood axe motions. Shoulder armor has to travel with the upper arm. Check both sides for sleeves cutting through the chest, crossed forearms, twisted wrists and a stationary shoulder shell. The warhammer must land on the flat face and the great axe on a cutting edge. Show a substantial wind-up and body movement on the mace. Give the shovel a recognizable dig and lift. Carry and swing the pick with one hand.

### Owner hand review, 18 December 2026

Use two broad curled fingers and one opposing thumb on each hand. Show a connected wrist on both sides, including the empty hand. Keep elbow thickness through the bend. Turn the visible fist with the sword. The mace hits on the way down with a forward grip. Carry a longer spear underneath the elbow and forearm, with the gripping hand level through all three thrusts. Inspect the trigger, support, string draw and bolt pickup on the crossbow. Check the left arm on both the pick and wood axe. These requirements supersede the earlier rising mace and high spear stop. Isolated study pending visual approval.

### Combat study, December 18 — grip silhouette

In front view, the single opposing thumb belongs on the torso side in high guard and both pick poses, including the loose left hand. Read two straight arm segments, a defined hinge at the tattoo and a tapered wrist. Avoid smoothing the bend over the full arm. Fit the shield loop to the forearm independently of the face of the shield. Show the rear half of the spear beneath the elbow in side view.

### Combat study — rigid metal and arm profile

Keep engraving on the backplate rigid. Identify shoulder pieces by connected geometry so no triangle spans a moving cap and fixed plate. Seat the cap between clavicle and moving socket. Recess duplicate shirt and leather sleeve layers inside the mail. Review from the back during reach as well as the front in guard. Keep the two muscle bellies asymmetric and the elbow crease localized.

### Armor review from the back

Check the inside rim against the collar and the outer rim against the moving upper arm. Rigid motion can still leave a visible gap. Use the stepped underplates on both copper and bronze. Review at rest, full reach and during turns.

### Rear shoulder fit

Check the underside of each spike and the inside edge beside the backplate from directly behind. Taper the underplates toward the collar, fill the space beneath the crown and keep the lining recessed during protraction. See tools/capture_study_fit.gd.

### December 18 gameplay integration

The owner approved the rear shoulder fit, extended spear seat, distinct great axe sequence and reversed shovel hands for gameplay for now. Keep the same pose sources in the viewer and player. The normal player model uses DwarfCombatPose (dwarf_combat_pose.gd) for supported actions. Locomotion, reactions, unsupported wardrobe combinations, enemy rigs and the separate iron trial retain their earlier presentation. Check the seam with movement, guard, cape and lantern in a playable build. A still capture alone cannot approve that transition.

December 20, craft close-ups. The owner wants hands to match the actual dwarves or to leave them out. Keep tools animated on their own until a convincing dwarf grip is ready. Match the backdrop detail and scale to the game gear. Keep the sword and mail prominent and give gems irregular cuts, chips and cracks.
