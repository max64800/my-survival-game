# Skeleton Bosses

Download [Skeleton-Bosses.zip](Skeleton-Bosses.zip?raw=true), unzip it and open **Skeleton Bosses.html** in a WebGL 2 browser. All six animated models and the viewer live in the one file. **Save model .glb** exports the selected boss with all its clips. **Copy frame** pauses and copies a short text reference for feedback.

## First visual check

Pick **Pit Boss → Pick Whirl → Top**. Turn on **Hands** and **Weapon path**, then step through the gold diamonds with **Hit**. The path tracks the long point. It should lead each of the five turns. Use **Right** to check the low start, then **Front** to check the grip through recovery, including frames 359–360. The gold diamonds are game warning deadlines rounded to the nearest recorded frame. A timing marker alone cannot confirm physical contact with a target.

- **Space** plays or pauses. Use **← →** for one frame, Shift with an arrow for ten, Home and End for the first and last frame.
- Drag to orbit, scroll to zoom, and use **Reset view** to fit the move again.
- **Recovery** pauses 15 frames after the last hit. **Check return** replaces it when the tracked point jumps over 85 cm in one 60 Hz step after the last hit. Some fast moves travel far on purpose.
- On **Pit Boss → Pick Crack**, check frames 24–40 from **Left**. The left arm should come in front of the jaw. From **Front**, the forearm can pass across the silhouette. The side view shows whether there is space between them.
- For the new armor and cloth, switch to **Guard** and rotate around the model. Compare the Bell-Ringer's fluted maul with the Forge Foreman's hammer and the Master's spiked head. Check the split aprons as the bosses step.
- The preview shows the body and weapon in place. The arena, horizontal pursuit, hit detection, stun, projectiles, particles and dungeon shaders stay in the game. A fresh replay starts each loop. The cut at that boundary is separate from the recovery within a move.

## What is captured

The exporter starts a real Monster in the chase state and calls show_tell for each attack and its follow-ups. CreatureRig plays the clip. EnemyRelics.live_step and RelicMotion add the final grip and body motion. The recorder samples the [Godot skeleton_updated signal](https://docs.godotengine.org/en/4.7/classes/class_skeleton3d.html#class-skeleton3d-signal-skeleton-updated) after all bone modifiers finish. The GLBs reuse the game's refined triangles, skin, original materials and embedded textures. The browser uses studio lighting.

The Pit Boss, Bell-Ringer, Forge Foreman and Master of the Works share the heavy weapon code. The Gearmaster and Smeltwarden have separate staff and ladle poses. Shield users, the Iron King and the smaller creatures use different attacks and are outside this review.

## Rebuild

Use an imported scratch copy of this project with its own user directory, the project extensions and official Godot 4.7.2. Run from the scratch root with GODOT set to the executable. Check memory and the free Godot slot first. Node 24 and Chrome were used for verification. Dependencies stay in the temporary build folder.

```sh
OUT="$(mktemp -d)"
npm install --prefix "$OUT" --no-fund --no-audit three@0.186.1 esbuild@0.28.2 playwright-core@1.66.1 gltf-validator@2.0.0-dev.3.10
export NODE_PATH="$OUT/node_modules"
QUIET_LOG="$OUT/bake.log" python3 tools/quiet_run.py "$GODOT" --headless --audio-driver Dummy --fixed-fps 60 --path . --script res://tools/boss_viewer/bake.gd -- "$OUT"
node tools/boss_viewer/build.cjs "$OUT"
node tools/boss_viewer/verify.cjs "$OUT"
```

Copy the finished HTML and optional GLBs from OUT. The checker opens the file offline, exercises the controls, checks the downloads with the Khronos validator, then compares both grip points, the head and the weapon tip on every exported frame against Godot. It also checks both arms against approximate chest, jaw and helmet bounds, checks aim at the hit markers and flags raised hammer heads at the Master's Rage Slams. Inspect the rendered fingers, elbows and weapon clearance too. Joint distances cannot tell whether the fingers wrap the handle.

## Armor sources

The Pit Boss keeps his original outfit. The other five use the same carved bones and hands, with fitted plate, cloth, headgear and tools from `tools/asset_forge/builds/works_regalia.py` and `skeleton_body.py`. To regenerate the five source models in a separate folder, run the following from the project root with the local art kit installed. Check the models, then copy the reviewed GLBs to `assets/models/creatures` and reimport before recording.

```sh
mkdir -p "$OUT/art"
QUIET_LOG="$OUT/armor.log" python3 tools/quiet_run.py blender -b -t 5 --python-exit-code 1 -P tools/asset_forge/builds/kaykit_miners.py -- "$OUT/art" only=bell_ringer,forge_foreman,master_of_works,gearmaster,smeltwarden
```

## Animation notes for the next pass

- In [Tripo's Astra 6.3 Blender walkthrough](https://www.tripo3d.ai/blog/gpt-6-3-astra-3d-models), the artist used reference footage, solved limb bends from the hand and foot positions, recorded the evaluated motion, then imported the export for inspection. Keep this game's existing skeleton and inspect the actual grip from several angles after export.
- [GDQuest's attack timing breakdown](https://www.gdquest.com/library/juicy_attack/) shows how anticipation and changes in speed make a strike easy to read. Check the silhouette at normal speed before using slow motion to isolate wrist or shoulder issues.
- One [reported Blender comparison](https://www.ai-primer.com/creative/stories/mushich-astra-blender-skill-tests) found that hand appearance and rig quality did not improve together. For these bosses, track palm spacing and the path of the actual striking end through recovery. Review changes on one boss at a time.
