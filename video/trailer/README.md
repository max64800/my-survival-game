# Dwarves Never Fall • PC cinematic handoff

## Start with the five-second fight

Build the 13–18 second sequence first. Deliver one playable five-second test plus its editable scene for one visual review. The owner wants film-quality motion, physical acting and the painted finish in boards 04 and 08. Keep costs at zero. Use the PC GPU. Check its model, available VRAM and installed tools first. A high frame rate alone will not fix sparse poses.

No new dungeon scene exists yet. The earlier Blender rough lost the painted look and was rejected. The painted preview had only three poses per fight. The owner rejected both. Do not animate a panorama, warp stills, reuse a slideshow or cover cuts with white flashes. Keep the game and real saves unchanged. Work on a separate cinematic scene. The proposed local route is Godot 4.7.2 with the project's extensions, the live rigs and a dedicated cinematic camera, lighting and effects. No paid or external generation is authorized.

### One room, one take, four fights

- Block one vaulted dungeon with a wet flagstone floor, warm braziers, cool shafts of light, foreground broken pillars and real depth. Place pairs at staggered depths around a central space. Avoid a row of isolated fights. Light the faces, hands and silhouettes. Use earlier gear.
- Keep all eight fighters moving on one timeline from before the first frame. Stage visible overlaps. Start with Ginger and the small Mossy Rock Snail in front, Elder already fighting beyond them. Keep the snail's head out and its moss moustache legible. Spit hits Ginger and he recoils.
- As Ginger ducks back, follow the spray past his shoulder into Elder's shield parry against the Lost Miner's pick. Keep the miner's tool on the shield at contact. Continue around Elder as the Soot Moth dives and Blond ducks under its wing.
- Descend with the moth into the masked Chain Warden's low chain sweep. Topknot compresses, jumps clear, lands and absorbs his weight. Show the moving chain below his boots. Finish wide enough to see the other fights still going. No internal cuts, teleports or scene resets.
- Try impact beats at 0.55, 1.75, 2.95 and 4.20 seconds. Prioritize readable anticipation, contact, recoil and follow-through. Use the camera to guide attention without obscuring the action.
- Render at least 120 genuinely animated frames at 24 fps or 150 at 30 fps, 16:9, 1080p if practical. Simulate at a fixed step and capture frames offline if the GPU cannot run in real time. Inspect the intended camera and a side angle. Frame-step all four contacts. Check foot plants, both hands on two-handed grips, intersections, facial acting, cape motion and chain clearance. Verify MP4 duration, decoding and actual motion. Sound should lead the camera into each beat.

## Files and decisions

Open boards/01 through 07 for shot direction. Board 03 defines old architecture. Board 04 is a cast and action reference. Its panel layout is obsolete. Board 08 is the painted light target. Boards 09 and 10 are live V3 armor captures. Ignore orange test UI. The images are references only.

Read AGENTS.md, docs/art/DWARF-VISUAL-GUIDE.md, docs/art/ANIMATION-RULES.md, docs/art/MODEL-RULES.md, docs/art/CREATURE-STYLE.md, docs/design/RUIN-RULES.md and docs/design/building-kit-zone1.md. Use the startup map. Relevant game entry points include src/player/dwarf_model.gd, dwarf_rig.gd, dwarf_outfit.gd and src/combat/monster_model.gd, creature_rig.gd, chain_warden.gd, chain_warden_rig.gd and warden_chain.gd.

The game's current armor_chainwarden_plate.glb has a skull. Use cast/warden_masked.glb from afc4d370 for this movie's riveted iron mask and ember slits, matching board 04. Keep the game's asset intact. This folder has .gdignore. Copy only needed cinematic assets to the separate scene's import directory. The body IDs are happy, oldsly, blond and topknot. See assets/characters/dwarf/v3, assets/models/creatures, assets/models/monsters, assets/models/items and assets/models/build.

## Full 30-second edit after motion review

- 00–04. Ginger cracks out. His mouth clears, he coughs out falling dust and grimaces. Fade the blue-green magic. Follow a falling chip to the kick.
- 04–08. Three distinct mid-motion statues with a thin stone skin from face to boot. Ginger's boot breaks Topknot's chest shell before any living detail appears. “Wake up, you twat.” Elder and Blond break free. Move behind a turning shoulder into the reveal.
- 08–13. Behind all four, reveal the star cavern. A shattered watchtower leads to roofless halls, partial arches and an enormous bridge missing a span. Every ruin has visible damage. Move through a broken arch into the dungeon.
- 13–18. Single fight take above. Match the hook hitting flagstone to the first squared block landing.
- 18–22. Start on a completely bare natural terrace, then footings and first blocks. Use one locked view through the jump forward to a supported Stonehold keep, ramparts, flanking towers and round gate. Keep stairs and paths usable. Distant ruins remain distinct. Match the gate arch into the mystery door.
- 22–27. Rear view of all four. Ginger in bronze with great axe, Elder in copper with spear, Topknot in copper with sword and shield, Blond in bronze with both hands on the mace in front. Two game-scale Forge Golems stand still before a closed unmarked door. Ginger says “He has to be in there.” Hold still through the final word, then charge heavily. Keep the door shut, reveal nobody. Cut on an advancing footfall before contact.
- 27–30. Hold DWARVES NEVER FALL and WISHLIST ON STEAM.

## Archive only

timing/Ginger.mp4 and timing/Transitions.mp4 are rejected timing references. Both were decoded and checked at 720p24, four and 30 seconds. The guide mix includes synthetic scratch speech. Do not use it as release audio. The timing/source folder preserves the drawn frames, old compositing code, title and guide mix. No need to rebuild these tests. The earlier Blender experiment is local to the Mac and is not a dependency.
