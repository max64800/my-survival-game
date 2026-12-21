# Credits

Everything in the game that we didn't make ourselves, with its license.
Rule: only things allowed in a game you sell (best: CC0).

| What | Where it came from | License | Date added |
|---|---|---|---|
| Skeleton Bosses offline animation viewer | Existing game skeletons, equipment and Godot poses, [Three.js](https://threejs.org/) 0.186.1 and the project's Cinzel Bold | Three.js MIT and Cinzel OFL notices embedded in the HTML | 2026-12-21 |
| Painted kitchen, jeweler’s bench and cave floor in `assets/ui/craft/` | Original OpenAI ImageGen backgrounds made for Dwarves Never Fall | Project assets | 2026-12-20 |
| Craft work surfaces and tools in `assets/models/workshop/` | Built with the project Blender kit and existing painted textures. Activity cards in `assets/ui/craft/` are in-engine renders. | Project assets | 2026-12-20 |
| Dwarves V3 comparison viewer. Revised sculpts use the game's four dwarf bodies and recorded movement. | `assets/characters/dwarf/` and the existing Quaternius animation sources credited below. Three.js license embedded in `Dwarves V3.html`. | Project art, CC0 animation sources, MIT viewer library | 2026-12-14 |
| Dwarves V2 review viewer uses Three.js. The four models were built for this project in Blender using the existing dwarf concepts as reference. | Three.js from the repo's `video/editor/motion` dependencies, with its license embedded in `Dwarves V2.html`. Reference art in `assets/concepts/dwarf/`. | Three.js MIT. Models and reference art are ours. | 2026-12-14 |
| Glow grove trees, rocks, pebbles and plants in `assets/models/cave/` (`gtree_*`, `dtree_*`, `grock_*`, `gpebble_*`, `gplant_*`, `gfungus_*`): free pack models rebuilt by our scripts `tools/asset_forge/builds/glow_trees.py` and `grove_dressing.py` (our bark and stone paintings, leaf cards kept). Sources in `tools/asset_forge/packs/`: "Stylized Nature MegaKit" (Standard) by Quaternius, "Forest Nature Pack" (Free) by Kay Lousberg (KayKit), "Low Poly Nature Pack" by flo-bit | https://quaternius.itch.io/stylized-nature-megakit · https://kaylousberg.itch.io/kaykit-forest · https://flo-bit.itch.io/low-poly-nature-pack | CC0 | 2026-11-19 |
| Furniture in `assets/models/decor/` (`furn_*`, 32 pieces of the Furnish tab): free pack models rebuilt by our script `tools/asset_forge/builds/furniture.py` (wood and metal repainted with our own hand-painted pictures; pots, jars and the dummy's sack too). Source in `tools/asset_forge/packs/quaternius_fantasy_props_megakit/`: "Fantasy Props MegaKit" (Standard) by Quaternius | https://quaternius.itch.io/fantasy-props-megakit | CC0 | 2026-11-19 |
| Treasure in `assets/models/treasure/` (`tr_*`: books, scrolls, maps, coins, keys, mug, chalice, plate, cutlery, candles, pouch) and the ruins' loot chest `assets/models/stations/chest_loot.glb`: free pack models rebuilt by our script `tools/asset_forge/builds/treasure.py` (repainted with our leather, copper, silver, iron, wood and sack pictures). Sources in `tools/asset_forge/packs/`: "Fantasy Props MegaKit" (Standard) by Quaternius, "RPG Tools Bits" by Kay Lousberg (KayKit) | https://quaternius.itch.io/fantasy-props-megakit · https://kaylousberg.itch.io/kaykit-rpg-tools | CC0 | 2026-11-19 |
| Lampwick Drift's creatures in `assets/models/creatures/` (`tunnel_rat`, `lost_miner`, `foreman`): free pack skeletons (body, bones and moves) rebuilt by our script `tools/asset_forge/builds/kaykit_miners.py` (reshaped, repainted with our own painted bone, wool, iron and leather pictures; our own beards, helmets and tools). Source in `tools/asset_forge/packs/kaykit_skeletons/`: "KayKit Character Pack: Skeletons" (1.0) by Kay Lousberg (KayKit), www.kaylousberg.com | https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0 · https://kaylousberg.itch.io/kaykit-skeletons | CC0 | 2026-11-20 |
| Cave Spider `assets/models/monsters/cave_spider_v0..3.glb`: the free spider rebuilt by our script `tools/asset_forge/builds/monster_cave_spider.py` (its rest shape cut into body and 8 moving legs, repainted with our creature skins). Source in `tools/asset_forge/packs/quaternius_easy_enemies/`: "Easy Animated Enemy Pack" by Quaternius | https://quaternius.com | CC0 | 2026-11-19 |
| Voxel Tools 1.7 (GDExtension) — the dig-anywhere smooth terrain add-on, in `addons/zylann.voxel/` | https://github.com/Zylann/godot_voxel (release v1.7x) | MIT (see `addons/zylann.voxel/LICENSE.md`) | 2026-11-14 |
| Godot Engine 4.7.2 (the game engine; not stored in this repo) | https://godotengine.org | MIT | 2026-11-14 |
| GodotSteam 4.24 GDExtension (Steam co-op), in `addons/godotsteam/` (branches step-2 and later) | https://codeberg.org/godotsteam/godotsteam (release v4.24-gde) | MIT (see `addons/godotsteam/license.md`) | 2026-11-14 |
| Sound effects in `assets/sfx/` (mining, impacts, footsteps, glass, wood, bell): from "Impact Sounds" by Kenney | https://kenney.nl/assets/impact-sounds | CC0 | 2026-11-14 |
| Waterfall sound `assets/sfx/waterfall_trickle.ogg`: "Waterflow sound" (a real recording, "self sampled") by TyberiusGames; we cut the quiet start, blended the end into the start so it loops without a click, and made it mono | https://opengameart.org/content/waterflow-sound | CC0 | 2026-11-19 |
| Sound effects in `assets/sfx/` (pluck, open, close, glass): from "Interface Sounds" by Kenney | https://kenney.nl/assets/interface-sounds | CC0 | 2026-11-14 |
| Sound effects in `assets/sfx/` (metal click, leather, cloth; chest_open = doorOpen_1/2 (first 0.4 s), chest_close = doorClose_1-4, Nov 19): from "RPG Audio" by Kenney | https://kenney.nl/assets/rpg-audio | CC0 | 2026-11-14 |
| 3D creature models in `assets/models/monsters/` (Rock Snail ×3, Cave Bat ×4, Rock Beetle ×4, Great Rock Beetle ×4 versions): hand-built by Claude 3 with Blender scripts (`tools/asset_forge/creature_kit.py` on top of Claude 2's `kit.py`, `builds/monster_*.py`, `build_creatures.py`). Textures in `assets/textures/creatures/` (made by `tools/asset_forge/creature_textures.py`): snail skin, knobbly rock, waxy beetle shell, pebbles and mossy rock are generated by our own code; **AI-derived:** the bat fur/wing/skin, chitin, soft back and shell-rock textures are toned-down, tinted copies of the ChatGPT-made kit textures. Steam: disclose as pre-generated AI content | This repo | Ours | 2026-11-14 |
| Sound effects in `assets/sfx/` (open, close, pickup, refill, death, and the creature sounds bat_screech, bat_flap, snail_slam, shell_clunk, shell_clank, beetle_hiss, beetle_rumble): **made by us** with `tools/art/make_creature_sounds.py`, from Kenney's CC0 "RPG Audio" recordings (creaks, cloth, leather, doors, footsteps, metal latch; mirror: https://opengameart.org/content/50-rpg-sound-effects) and our Kenney "Impact Sounds" hits, pitched, sped up and layered | ours + CC0 sources | CC0 | 2026-11-14 |
| Combat mix in `assets/sfx/` (Dec 14): swings, melee impacts, dwarf and creature reactions, block and parry. Made with `tools/art/mix_combat.py` from our existing CC0 recordings listed here, including swing, hit, hurt, chop, build_wood, bat_flap, block, shell_clank and the Quiet Graves layers. | ours + CC0 sources | CC0 | 2026-12-14 |
| Ghost hit sound `assets/sfx/ghost_hit_0..2.ogg` (F874: a weapon hitting a ghost, no ring): **made by us** with `tools/art/make_ghost_hit.py`, layering our existing sounds (bat_flap cloth slowed, hit_heavy thump made dull, beetle_hiss breath), all from the CC0 recordings listed here | ours + CC0 sources | CC0 | 2026-11-25 |
| Bat hit sound `assets/sfx/bat_hit_0..2.ogg` (F1160: a Cave Bat's dive hitting you): **made by us** with `tools/art/make_bat_hit.py`, layering our existing sounds (bat_flap sped up into one wing slap, hit_0/1 made soft, a short bit of bat_screech), all from the CC0 recordings listed here | ours + CC0 sources | CC0 | 2026-12-07 |
| Soot Moth sounds `assets/sfx/moth_flap_0..3.ogg`, `moth_warn_0..1.ogg`, `moth_death_0..1.ogg` (F1305: its soft wing beat, its rising warning before a dive, its burst into ash): **made by us** with `tools/art/make_moth_sounds.py`, layering our existing sounds (bat_flap slowed and dulled, cook sizzle as crackling embers, hit made soft), all from the CC0 recordings listed here | ours + CC0 sources | CC0 | 2026-12-08 |
| Quiet Graves sounds (Dec 13): `assets/sfx/parry_clash_0.ogg` (F1371: the parry's metal clash, short ring), `ghost_hit_0..2.ogg` (F1373: a ghost hit is its cry + old bones cracking; `ghost_hit_3` is the Nov 25 cloth take), `trap_snap_0..1.ogg` (F1374: bear jaws, iron on iron + chain), `ghost_strike_0..1.ogg` (F1375: a ghost's blow on you, cold breath + dull blow): **made by us** with `tools/art/make_dec13_sounds.py`, layering our existing sounds (parry_0, parry_ring_0, ghost_notice_0, warn_ghost_0, bones_hurt, hit_heavy, block_0, clink), all from the CC0 recordings listed here | ours + CC0 sources | CC0 | 2026-12-13 |
| Coin press slam (Dec 13, F1381): `assets/sfx/crusher_slam_0..1.ogg` (the Brass Vault crushers landing: a heavy iron slam, a ring and a chain rattle): **made by us** with `tools/art/make_crusher_slam.py`, layering our existing sounds (block_0, shell_clank, hit_heavy, parry_ring_0, clink), all from the CC0 recordings listed here | ours + CC0 sources | CC0 | 2026-12-13 |
| Creature death sounds `assets/sfx/{beetle,bones,ghost}_death_0..1.ogg` (spider_death replaced Nov 26, see round 6+7 below) (owner, Nov 25: every creature dies with its own sound): **made by us** with `tools/art/make_death_sounds.py`, layering our existing sounds (shell_clank, dig_break, beetle_hiss, beetle_rumble, hit_heavy, build_wood, chop, clink, bat_flap), all from the CC0 recordings listed here | ours + CC0 sources | CC0 | 2026-11-25 |
| Sound effects `assets/sfx/snail_spit_0..2.ogg` (the Rock Snail's spit): `spit_01..03.ogg` from "80 CC0 creature SFX" by rubberduck | https://opengameart.org/content/80-cc0-creature-sfx | CC0 | 2026-11-18 |
| (REMOVED Dec 11, F1329: the owner cut it) Rock thud `assets/sfx/thud_0..1.ogg` (stalactites and crushers landing; `thud_1` is the same sound pitched lower, both made mono): "boulder_drop.ogg" from "Moving Boulder" by themightyglider (made from real Freesound recordings by IDLauncher and magnuswaker) | https://opengameart.org/content/moving-boulder | CC0 | 2026-11-20 |
| Hurt sound `assets/sfx/hurt_0..3.ogg` (when you take damage or fall, F551): **made by us** with `tools/art/make_hurt_sound.py`, from Kenney's CC0 "RPG Audio" recordings (dropLeather, cloth1-4, beltHandle1-2, handleSmallLeather, clothBelt; mirror: https://opengameart.org/content/50-rpg-sound-effects), pitched and layered | ours + CC0 sources | CC0 | 2026-11-21 |
| Character model candidates in `assets/art_candidates/`: "Adventurer" and "Hooded Adventurer" by Quaternius | https://poly.pizza/m/5EGWBMpuXq · https://poly.pizza/m/y9KWOVG21R | CC0 | 2026-11-14 |
| Character model candidate in `assets/art_candidates/`: "Adventurer" by Polygonal Mind | https://poly.pizza/m/BCMT02FrVE | CC0 | 2026-11-14 |
| Loading screen pictures in `assets/ui/loading/` (7): our own in-game screenshots (the Steam page shots of Nov 18, shrunk to 1280×720) | made by us | ours | 2026-12-02 |
| **AI-made.** Item icons in `assets/icons/` (170 pictures): made by us with ChatGPT image generation (owner's ChatGPT Plus), cut apart and background removed with our `tools/asset_forge/icons.py` (rembg + ISNet, Apache-2.0) | Our own prompts: `tools/asset_forge/ICON_PROMPTS.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-14 |
| **AI-made.** 6 more item icons in `assets/icons/` (heartwood, tree_moss, bat_meat, spider_silk, bandage, dish_seared_critter): ChatGPT image generation (owner's ChatGPT Plus), one 3x2 sheet `tools/asset_forge/sheet_new_items_nov19.png`, cut and background removed with rembg + ISNet (Apache-2.0), same as `icons.py` | Our own prompt (in JOURNAL, Nov 19) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-19 |
| **AI-made.** Six roll and armor set medallions in `assets/icons/status/gear_badges.png`, generated with OpenAI ImageGen as a transparent 3×2 atlas for the HUD and Gear menu | Our own prompt (Dec 19 gear icon journal) | Generated for this project. Steam: disclose as pre-generated AI content | 2026-12-19 |
| **AI-made.** The Homing Stone icon `assets/icons/homing_stone.png` (F1132): ChatGPT image generation (owner's ChatGPT Plus), one 2x2 sheet of four ideas `tools/art/sheets/homing_stone_sheet_dec02.png`, cut and background removed with rembg + ISNet (Apache-2.0) by `tools/art/cut_homing_stone_icon.py` | Our own prompt (in JOURNAL, Dec 2; chat "Create Homing Stone Icons") | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-19 |
| **AI-made.** The Studded set icons `assets/icons/{cap,jerkin,leggings,boots}_studded.png` (F736) and its concept `assets/concepts/outfits/outfit_medium_abc.png`: ChatGPT image generation (owner's ChatGPT), one 2x2 sheet `assets/concepts/outfits/icons_studded_sheet.png`, cut and white background removed by flood fill (Pillow) | Our own prompt (chat "Create Medium Dwarf Armor Ideas", Dec 10) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-12-10 |
| **AI-made.** Steam store art in `docs/steam/page/art/` (key art wide + tall, the "Dwarves Never Fall" title logo, the app icon; originals in `source/`), cut to Steam sizes with Pillow | Our own prompts in the owner's ChatGPT Plus (chat "Generate Steam Key Art"), with two real game screenshots as reference | Ours (OpenAI terms give the output to the user). Disclosed in Steam's AI content survey | 2026-11-18 |
| **AI-made.** Menu mock-ups and the UI kit sheet in `assets/concepts/ui/` (5 pictures; the kit is cut into `assets/ui/kit/` by `tools/ui_kit/cut_ui_kit.py`): made by us with ChatGPT image generation (owner's ChatGPT Plus) | Our own prompts (in `docs/design/MENU-OVERHAUL.md`) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-16 |
| **AI-made.** Perk pictures in `assets/icons/perks/` (44, cut by `tools/art/cut_perk_icons.py` from the 4 sheets in `assets/concepts/perks/`), the skill pictures in `assets/icons/skills/` (14, F1165, cut by the same script from `assets/concepts/perks/skill_icons_sheet_dec05.png`), the skills-window background `assets/ui/skills_background.jpg`, and the placeholder `assets/icons/gold_coin.png` (drawn by our own script), and the Tuber Seed item icon `assets/icons/tuber_seed.png` (source `assets/concepts/tuber_seed_source.png`, white background cut by script): made by us with ChatGPT image generation (owner's ChatGPT Plus, chat "Create skill icon sprite sheet") | Our own prompts | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-19 |
| **AI-made.** Hand-painted tiling textures for hand-built models in `assets/textures/kit/` (stone, wood, iron, copper, fur, straw, leather, soil; 4 brightness copies each): made by us with ChatGPT image generation | Our own prompts (see `journey/3d/README.md`) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-14 |
| 3D models in `assets/models/stations/` (22 stations and chests): hand-built by Claude with Blender scripts (`tools/asset_forge/kit.py`, `builds/*.py`), using the kit textures above | This repo | Ours | 2026-11-14 |
| 3D model `assets/models/stations/armoury_bench.glb` (the Armoury Bench, F894) and its icon `assets/icons/armoury_bench.png` (cut from the model's own render): hand-built by Claude with a Blender script (`tools/asset_forge/builds/armoury_bench.py`, `kit.py`), using the kit textures above | This repo | Ours | 2026-11-25 |
| Rock, moss, dirt, clay textures (made "hand-painted" by `tools/art/bake_terrain_textures.py`, in `assets/textures/terrain/`): ambientCG Ground068, Rock022, Ground048, Rock058, Rock035, Ground054, Ground037, Rock051, Rock028 | https://ambientcg.com | CC0 | 2026-11-14 |
| **AI-made.** Cave ground textures, 4 looks each of stone, dirt, clay and moss (`assets/concepts/terrain/*_sheet.png`, cut into `assets/textures/terrain/` by `tools/art/bake_terrain_looks.py`): made by us with ChatGPT image generation (owner's ChatGPT Plus, chat "Generate Cave Texture Sheet") | Our own prompts (in `docs/design/rock-textures-plan.md`) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-16 |
| **AI-made.** Concept pictures for cave walls and ceilings in `assets/concepts/cave-decor/` (dripstone, rock shelves, hanging roots and moss, glow-thread looks; references only: the game models are hand-built in Blender): made by us with ChatGPT image generation (owner's ChatGPT Plus, chat "Generate Cave Texture Sheet") | Our own prompts (in `docs/design/cave-walls-plan.md`) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-17 |
| **AI-made.** Root Tree bark textures: `assets/concepts/cave-decor/root_tree_bark_sheet.png`, cut into the tiles `assets/textures/kit/bark_tree_a/b/c/moss.png` (painted onto the hand-built Root Tree models and the three raised bark meshes in `assets/models/cave/hearth_root_*.glb`, made with our Blender script `tools/asset_forge/builds/hearth_roots.py`) | Made by us with ChatGPT image generation (owner's ChatGPT Plus), our own prompt | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-18 |
| Fonts in `assets/fonts/`: Cinzel (titles, buttons) by Natanael Gama, and Alegreya Sans (all other text) by Juan Pablo del Peral / Huerta Tipográfica, from Google Fonts. Licence files are next to the fonts. `Cinzel-Bold.ttf` is our fixed-Bold copy of Cinzel with each letter's overlapping pieces joined (made by `tools/fonts/make_cinzel_bold.py`, F1136; the OFL allows changed copies) | https://fonts.google.com | SIL Open Font License 1.1 (fine in a paid game; the font can't be sold on its own) | 2026-11-17 |
| Fonts in `assets/fonts/` for the place names that come up when you find a place: IM FELL English SC by Igino Marini, and Noto Sans Runic (the runes that flicker before each letter) by the Noto Project Authors, from Google Fonts. Licence files are next to the fonts | https://fonts.google.com | SIL Open Font License 1.1 (fine in a paid game; the font can't be sold on its own) | 2026-12-02 |
| Surface grain for props (stone, wood, fungus, cloth, leather, metal, bark), in `assets/textures/props/` (by `tools/art/bake_prop_textures.py`): ambientCG Rock030, Wood049, Plaster001, Fabric030, Leather026, Metal032, Bark007 | https://ambientcg.com | CC0 | 2026-11-14 |
| The dwarf's clothes: "Male Ranger" outfit from "Modular Character Outfits – Fantasy" (Standard) by Quaternius, in `assets/characters/dwarf/` (textures shrunk to 1024 px) | https://quaternius.com/packs/modularcharacteroutfitsfantasy.html | CC0 | 2026-11-14 |
| The dwarf's head, eyes, eyebrows and beard: "Universal Base Characters" (Standard) by Quaternius, in `assets/characters/dwarf/` | https://quaternius.com/packs/universalbasecharacters.html | CC0 | 2026-11-14 |
| **AI-made.** Concept pictures in `assets/concepts/night-2026-11-15/` (32: dwarf heads, stations, model-fix references, material items, decor): made by us with ChatGPT image generation (owner's ChatGPT Plus). Reference only, not shipped in the game | Prompts and list: `docs/art/NIGHT-PICTURES-2026-11-15.md` | Ours (OpenAI terms give the output to the user) | 2026-11-15 |
| The dwarf's animations: "Universal Animation Library" 1 and 2 (Standard) by Quaternius, in `assets/characters/anims/` | https://quaternius.com/packs/universalanimationlibrary.html · https://quaternius.com/packs/universalanimationlibrary2.html | CC0 | 2026-11-14 |

## Music (in the game, `assets/music/`, trimmed and converted to .ogg; added 2026-11-25)

| Used for | Title and artist | Link | Licence |
|---|---|---|---|
| Explore | "Solo Violin" by ztn | https://opengameart.org/content/solo-violin | CC0 |
| Explore | "Meadow Thoughts" and "Stop dreaming about it" by Écrivain | https://opengameart.org/content/meadow-thoughts · https://opengameart.org/content/stop-dreaming-about-it | CC0 |
| Explore | "Short kalimba loop" and "Emotional piano loop" by extenz | https://opengameart.org/content/short-kalimba-loop · https://opengameart.org/content/emotional-piano-loop | CC0 |
| Explore | "Soundscape Dust Ambient Guitar" and "Soundscape D125" by Tri-Tachyon | https://opengameart.org/content/soundscape-dust-ambient-guitar · https://opengameart.org/content/soundscape-d125 | **CC-BY 4.0: credit needed** |
| Explore | "Solo Guitar - Celtic #32" by Ellary | https://opengameart.org/content/solo-guitar-celtic-32 | **CC-BY 4.0: credit needed** |
| Caves | "Crystal Cave (song18)" by cynicmusic; "Crystal Caverns" and "Dark Ambient Drone" by Tsorthan Grove | https://opengameart.org/content/crystal-cave-song18 · https://opengameart.org/content/crystal-caverns · https://opengameart.org/content/dark-ambient-drone | CC0 |
| Caves, Boss | "Cavernous Depths" and "Final Confrontation" by tcarisland | https://opengameart.org/content/cavernous-depths · https://opengameart.org/content/final-confrontation | **CC-BY 4.0: credit needed** |
| Caves | "Cave" by maggie.beans3696 | https://opengameart.org/content/cave-1 | **CC-BY 4.0: credit needed** |
| Fights | "Cinematic percussion loop" by Marwan Antonios | https://opengameart.org/content/cinematic-percussion-loop | CC0 |
| Fights | "Wasteland Showdown" by Matthew Pablo (www.matthewpablo.com) | https://opengameart.org/content/wasteland-showdown-battle-music | **CC-BY 3.0: credit needed** |
| Boss | "Dark Descent (Extended Cut)" by Matthew Pablo (www.matthewpablo.com) | https://opengameart.org/content/dark-descent-extended-cut | **CC-BY 3.0: credit needed** |
| Boss defeated | "The Last Horn" by redFireMeat | https://opengameart.org/content/the-last-horn | CC0 |
| Small / medium / large ruin done | Horns by adharca (539956), kirmm (392180), Vendarro (328541) | https://freesound.org/s/539956/ · https://freesound.org/s/392180/ · https://freesound.org/s/328541/ | CC0 |
| Recipe learned | "Music Box Chime" by Qvantor (879799); "Good answer harp glissando" by oggraphics (610703, cooking recipes) | https://freesound.org/s/879799/ · https://freesound.org/s/610703/ | CC0 |

The CC-BY tracks must be named in the game's credits screen (none exists yet: add it when the credits screen is built, Step 7).

The monsters, crystals, mushrooms and building pieces are still made from simple
shapes in our own code (now with the shared painted look from `src/art/look.gd`).
Quaternius asks (but doesn't require) a credit: "Characters and animations by Quaternius". Kenney asks (but doesn't require) a credit:
"Sounds by Kenney (www.kenney.nl)" goes in the game's credits screen in Step 7.
| **AI-made.** Creature concept pictures in `assets/concepts/creatures/` (Rock Snail, Cave Bat, Rock Beetle + a 2×2 grid of 4 variants each): made by us with ChatGPT image generation (owner's ChatGPT Plus, chat "Creature Image Prompt"), saved with the owner's OK | Prompts: `docs/art/CREATURE-STYLE.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-15 |
| **AI-made.** 3D creatures in `assets/models/creatures/` (3 creatures × 4 looks): forged from the concept pictures above with TripoSR (MIT, run on our PC), then painted, split into moving parts and textured by our own Blender script `tools/asset_forge/creature_forge.py` | `tools/asset_forge/forge_creatures.py` | Ours. Steam: disclose as pre-generated AI content | 2026-11-15 |
| **Made by us.** Zone 1 building kit (`assets/models/build/*__plank_root|cut_stone|clay_brick.glb`), the 17 stations, 48 material items and 68 decor pieces (`assets/models/decor/`) remade from the night pictures: hand-built by Claude in Blender by script (`tools/asset_forge/builds/kit_zone1.py`, `night_*.py`), painted with our own kit textures. The night pictures were only a guide. | Ours (commercial OK) |
| **Made by us.** Delver's Shack pictures and paintings (`assets/concepts/building-kit/shack_*.png`): made with ChatGPT in the owner's own chat; cut into kit textures `shackbark`, `shackplank`, `shackshingle`, `shacklogend`, `shackstone`, `shackdark` (`assets/textures/kit/`) by `tools/asset_forge/derive_tex_shack.py`. | Ours (commercial OK) |
| **Made by us.** Hearthbrick dwarven brick wall ideas and the 4-piece turnaround (`assets/concepts/building-kit/hearthbrick_dwarven_wall_ideas.png`, `hearthbrick_turnaround_4pieces.png`, Nov 20): made with ChatGPT in the owner's own chat "Generate Building Kit Sheet"; design reference only. Texture sheet `hearthbrick_texture_sheet.png` (same chat), cut into `assets/textures/kit/hb*.png` by `tools/asset_forge/derive_tex_hearthbrick.py`. The green door wood `hbgreen_a/b.png` is `hbtimber_a` tinted green by `tools/asset_forge/builds/hearthbrick_v2_round.py`. Roof-tile sheet `hearthbrick_roof_tile_sheet.png` (same chat, Nov 20), cut into `assets/textures/kit/hbtile_*.png` by `tools/asset_forge/derive_tex_hearthbrick_roof.py`. | Ours (commercial OK) |
| **Made by us.** Kit textures `bark`, `greywood`, `rooftile`, `limestone`, `brickochre`, `greenpaint`, `greystone`, `warmstone` (`assets/textures/kit/`; the last two by `tools/asset_forge/derive_tex_calm.py`): recoloured by script from our own ChatGPT-made kit textures (wood, brown rock, clay, marble, brick). | Ours (commercial OK) |
| **Made by us.** Hand-built Rock Beetle (`assets/models/creatures/rock_beetle_*.glb`, 4 looks): Blender script `tools/asset_forge/builds/monster_rock_beetle.py`; its textures are our kit textures recoloured by the script | `tools/asset_forge/build_creatures.py` | Ours | 2026-11-15 |
| **Made by us.** Hand-built cave plants and crystals (`assets/models/cave/`: root, glowcap cluster, crystal node, giant mushroom): Blender script `tools/asset_forge/builds/cave_plants.py`, sculpted and painted by our own shaders, baked to pictures (no outside textures) | `tools/asset_forge/builds/cave_plants.py` | Ours | 2026-11-16 |
| **Made by us.** The Tomb of Hald Ironbrow's rusted portcullis (`assets/models/dungeon/portcullis.glb`, F843): the Stonehold round doorway with a rusted iron gate that slides up and down, hand-built in Blender by `tools/asset_forge/builds/dungeon_portcullis.py`, painted with our own kit textures (no outside asset) | `tools/asset_forge/builds/dungeon_portcullis.py` | Ours | 2026-11-25 |
| **Made by us.** The Tomb of Hald Ironbrow's stone and iron models (F856-F859, F863): the stone entrance, the iron way-out gate, the iron and stone lever, the stone cracked wall and the stone spike holes round the hoard chest (`assets/models/dungeon/entrance_stone.glb`, `gate_iron.glb`, `lever_iron.glb`, `wall_cracked_stone.glb`, `trap_chest_spikes_stone.glb`), hand-built in Blender, painted with our own kit textures (no outside asset); the spikes are copied from our own `dungeon_mine.py` | `tools/asset_forge/builds/dungeon_stonehold.py` | Ours | 2026-11-25 |
| **Made by us.** Cinderhold Foundry's star traps (F988 step 2): the iron girder the crucibles hang from, the iron mould lids (sound and cracked, glowing from below) and the dropping chain bridge deck with its posts and chains (`assets/models/dungeon/cinder_girder.glb`, `mould_lid.glb`, `mould_lid_cracked.glb`, `trap_chain_drop.glb`), hand-built in Blender, painted with our own kit textures (no outside asset) | `tools/asset_forge/builds/dungeon_cinderhold_traps.py` | Ours | 2026-12-03 |
| **Made by us.** Cave ground cover (`assets/models/cave/`: moss, moss_drape, grass, rootlet, rootlet_b, lichen, fern) and its fuzzy-moss and bending-plant shaders (`src/art/moss_shell.gdshader`, `plant_bend.gdshader`): Blender script, painted by our own shaders, baked to pictures (no outside textures) | `tools/asset_forge/builds/cave_cover.py` | Ours | 2026-11-16 |
| **AI-made.** `assets/concepts/creatures/rock_beetle_turnaround.png`: the approved Rock Beetle from the front, side, back and top (a modelling reference), made by us with ChatGPT image generation in the chat "Creature Image Prompt", saved with the owner's OK | `docs/art/CREATURE-STYLE.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-15 |
| **AI-made.** `assets/concepts/creatures/rock_snail_turnaround.png` (the approved Rock Snail from the front, side, back and top) and `rock_snail_textures.png` (4 hand-painted tiles: shell stone, crack moss, body skin, moss moustache; cut into `assets/textures/creatures/snail_*_tile.png`), made by us with ChatGPT image generation in the chat "Creature Image Prompt" at the owner's request | `docs/art/CREATURE-STYLE.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-17 |
| **AI-made.** `assets/concepts/creatures/rock_snail_turnaround.png` (the approved Rock Snail from the front, side, back and top) and `rock_snail_textures.png` (4 hand-painted tiles: shell stone, crack moss, body skin, moss moustache; cut into `assets/textures/creatures/snail_*_tile.png`), made by us with ChatGPT image generation in the chat "Creature Image Prompt" at the owner's request | `docs/art/CREATURE-STYLE.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-17 |
| **AI-made.** `assets/concepts/creatures/cave_bat_turnaround.png` (the approved Cave Bat from the front, side, back and top) and `cave_bat_textures.png` (4 hand-painted tiles: back fur, belly fur, wing skin, wing bones; cut into `assets/textures/creatures/batv2_*_tile.png`), made by us with ChatGPT image generation in the chat "Creature Image Prompt" at the owner's request | `docs/art/CREATURE-STYLE.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-18 |
| **AI-made.** Dwarf and outfit concept pictures in `assets/concepts/dwarf/` (the Happy dwarf in A-pose, turnaround, head sheet, the Strong and Smart heads, the dwarf wearing Leather/Copper/Shell, three lineups) and `assets/concepts/outfits/` (Leather, Copper aged, Shell outfit sheets): made by us with ChatGPT image generation (owner's ChatGPT Plus, chat "Generate Building Kit Sheet"), saved with the owner's OK. Modelling references only (the 3D is hand-built) | `docs/design/dwarf-character-plan.md` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-16 |
| **AI-made.** `assets/concepts/creatures/cave_bat_real_ideas.png` (3 ideas for a less round, more real Cave Bat; also `tools/art/sheets/cave_bat_real_sheet_dec03.png`) and `cave_bat_real_turnaround.png` (the picked idea B from the front, side, top and a head close-up), made by us with ChatGPT image generation at the owner's request (F1119) | `tools/asset_forge/builds/monster_cave_bat.py` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-12-03 |
| **Made by us (code).** `assets/textures/armor/copper_hammered_col.png` + `copper_hammered_nrm.png`: hammered copper (round dents in a honeycomb), drawn by `tools/art/make_hammered_copper.py` | `tools/asset_forge/builds/copper_plate_armor.py` | Ours | 2026-11-26 |
| **AI-made.** `assets/concepts/outfits/armor_hide_sheet.png` (leather, red leather, fleece, brass) and `armor_hide2_sheet.png` (quilted, woven, worn and belt leather): hand-painted tiles for the Hide armor, made by us with ChatGPT image generation (owner's ChatGPT, chat "Generate Cave Texture Sheet"), cut into `assets/textures/armor/hide_*.png` by `tools/art/cut_armor_tiles.py` and painted onto the hand-built armor | `tools/asset_forge/builds/dwarf_armor.py` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-18 |

## Music in the Shorts (marketing videos, not in the game)
- "Medieval: Exploration" and "Medieval: The Old Tower Inn" by RandomMind, OpenGameArt.org, **CC0**
  (https://opengameart.org/content/medieval-exploration, https://opengameart.org/content/medieval-the-old-tower-inn).
  Used faintly (about 17 dB under the voice) behind Shorts 049-055 and on.
- Shorts 063-076 (Dec 6, v3) use these **CC0** tracks from OpenGameArt.org (no CC-BY track is used in them):
  "Medieval: Rejoicing", "Medieval: Minstrel Dance" and "Medieval: King's Feast" by RandomMind
  (https://opengameart.org/content/medieval-rejoicing, https://opengameart.org/content/medieval-minstrel-dance,
  https://opengameart.org/content/medieval-kings-feast); "Medieval fair [Loop]" by Woli34
  (https://opengameart.org/content/medieval-fair-loop); "Celtic Loop" by stereoscopic (https://opengameart.org/content/celtic-loop);
  "Hope (Orchestral battle music)" by MintoDog (https://opengameart.org/content/hopeorchestral-battle-music);
  "Determined Pursuit" by Emma_MA (https://opengameart.org/content/determined-pursuit-epic-orchestra-loop).
- Episode 1 let's play v4 (Dec 6): "Minstrel Dance", "King's Feast", "Rejoicing" (RandomMind) and "Celtic Loop" (stereoscopic),
  all **CC0**, play as a quiet bed under the whole video (about 21 dB under the voice, quieter while he talks).
| **AI-made.** `docs/design/pictures/cave-grass-6-ideas.png` and `cave-grass-mixed.png`: six cave-floor grass ideas and how they mix (concept pictures for the owner), made by us with ChatGPT image generation in the chat "Create Concept Art Grid". Not used in the game; the mushroom grass model is hand-built in Blender (`cave_mushgrass.py`). | `docs/design/pictures/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-18 |
| **AI-made.** `docs/art/dungeon-model-sheets/*.jpg` (25 concept pictures of the Zone 1 dungeon traps, doors and ways out, shrunk to 1024 px): made by us with ChatGPT image generation in the chat "Describe dungeon trap props", style copied from our own workbench and anvil pictures. Design reference only, not used in the game | `docs/art/dungeon-model-sheets/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-20 |
| **AI-made.** `docs/art/dungeon-model-sheets/junk_*.jpg` (4 concept sheets of dungeon floor junk, shrunk to 1024 px): made by us with ChatGPT image generation, 3 in the chat "Describe dungeon trap props" and `junk_shared.jpg` in a second ChatGPT account (chat "Create Game Prop Sheet"). Design reference only, not used in the game | `docs/art/dungeon-model-sheets/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-20 |
| **AI-made.** `assets/icons/mortar.png`, `gold_coin.png`, `stone_oven.png` (replacing script placeholders) cut from `assets/concepts/icons_nov20/icons_mortar_coin_oven.png`, made by us with ChatGPT image generation in the chat "Create Inventory Sprite Sheet" (same style as the other item icons); background removed by a simple flood fill | `assets/icons/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-20 |
| **AI-made.** The 27 gem icons `assets/icons/gem_<id>.png` (Rough), `gem_<id>_2.png` (Cut), `gem_<id>_3.png` (Polished) for the 9 normal gems (replacing the old ones), cut from the 3 sheets in `assets/concepts/gems_nov20/`, made by us with ChatGPT image generation in the chat "Create Inventory Sprite Sheet" (our old gem icons as the style reference); background removed by a simple flood fill | `assets/icons/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-20 |
| **AI-made.** The 4 status badges `assets/icons/status/burn.png`, `chill.png`, `poison.png`, `frozen.png` (shown above the health bar), cut from `assets/concepts/status_nov20/status_badges.png`, made by us with ChatGPT image generation in the chat "Create Inventory Sprite Sheet"; background removed by a round mask | `assets/icons/status/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-20 |
| **AI-made.** Hunger and thirst dial pictures `assets/icons/hud/hunger.png` (stew bowl) and `thirst.png` (water drop): ChatGPT image generation (owner's ChatGPT Plus), one 3x2 sheet `tools/art/sheets/hud_vitals_sheet_nov22.png`, cut and background removed with rembg + ISNet (Apache-2.0) by `tools/art/cut_hud_vitals.py` | Our own prompt (in JOURNAL, Nov 22) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-22 |
| **AI-made.** Carry weight dial picture `assets/icons/hud/weight.png` (stone weight with an iron handle): ChatGPT image generation (owner's ChatGPT Plus), one 3x2 sheet `tools/art/sheets/hud_weight_sheet_nov23.png` (cell 4), cut with `tools/art/cut_hud_vitals.py` (rembg + ISNet, Apache-2.0) | Our own prompt (in JOURNAL, Nov 23) | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-23 |
| **AI-made (derived).** Tin ore (F697): the cave-wall look `assets/textures/terrain/terrain_albedo.png` slices 24-27 = our ChatGPT stone looks (row above) with grey-silver flecks painted on by our own script (`fleck_looks` in `tools/art/bake_terrain_looks.py`); the item icon `assets/icons/tin_ore.png` = the ChatGPT copper ore icon recoloured grey by script; the dropped-item model `assets/models/items/tin_ore.glb` hand-built in Blender by `tools/asset_forge/builds/items_materials.py` from our kit textures | Our own scripts | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-25 |
| **AI-made (derived).** Bronze (F697 step 4): textures `assets/textures/kit/bronze_{a,b,c,dark}.png` = our ChatGPT copper kit textures repainted gold-brown by our own script (`tools/art/make_bronze.py`); the 14 icons `assets/icons/*_bronze.png` + `bronze_ingot.png` = our copper icons with only the metal repainted by the same script; the 14 models `assets/models/items/*_bronze.glb` + `bronze_ingot.glb` hand-built in Blender by `tools/asset_forge/builds/items_tools.py`, `items_gear.py`, `items_materials.py` (the copper builds painted bronze) | Our own scripts | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-25 |
| **AI-made (derived).** Tin (F894): textures `assets/textures/kit/tin_{a,b,c,dark}.png` and the icon `assets/icons/tin_ingot.png` = our ChatGPT silver kit textures / silver ingot icon made duller and blue-grey by our own script (`tools/art/make_bronze.py tin`); the model `assets/models/items/tin_ingot.glb` hand-built in Blender by `tools/asset_forge/builds/items_materials.py` | Our own scripts | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-25 |
| **AI-made (derived).** Rust (F1081): textures `assets/textures/kit/rust_{a,b,c,dark}.png` = our ChatGPT iron kit textures repainted rusty orange-brown by our own script (`tools/asset_forge/derive_tex_rust.py`), used on Hammerfall's gear teeth | Our own script | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-12-02 |
| **AI-made.** `docs/art/2h-reference/great_axe_poses_side.jpg`: key-pose reference sheet of our dwarf with a great axe (made from a render of our own dwarf model), made by us with ChatGPT image generation in the chat "Create Concept Art Grid". Animation reference only, not used in the game | `docs/art/2h-reference/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-20 |
| **AI-made.** `docs/art/creatures/ghost_concepts_v1.png`: concept sheet of the dungeon ghosts (hooded, misty tail, mace), made by us with ChatGPT image generation; only a picture to model from (the models are built by script in Blender) | `docs/art/creatures/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-22 |
| **AI-made.** `assets/concepts/healing-fountain/fountain_ideas.png` (4 healing fountain ideas) and `fountain_turnaround.png` (design 1 from front, side, back, top), made by us with ChatGPT image generation; pictures to model from only (the model is built by script in Blender). The 4 views also went into the free TRELLIS website (MIT) in `journey/3d/trellis_f706/`; that TRELLIS model, reworked by script (`builds/healing_fountain_trellis.py`), is the F782 healing fountain (owner's one-time OK) | `assets/concepts/healing-fountain/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-22 |
| **AI-made.** Bronze armour (F697 step 7): `assets/concepts/dwarf/dwarf_wearing_bronze_a.png` + `_b.png` (dwarf wearing bronze, 2 options), `tools/art/sheets/bronze_armour_sheet_nov26.png` (helm, mail, greaves, boots, cut into `assets/icons/{helm,mail,greaves,boots}_bronze.png`, background removed with rembg) and `tools/art/sheets/bronze_textures_sheet_nov26.png` (knot bands, medallion, hammered plate, cut into `assets/textures/kit/bronzeknot_*`, `bronzemedal_a`, `bronzeplate_*`), made by us with ChatGPT image generation in the chat "Create Bronze Armour Image". The armour pieces from the sheet (cut out in `journey/3d/trellis_bronze/`) went into the free TRELLIS.2 website (MIT, like the healing fountain); the helm model `assets/models/items/helm_bronze.glb` is that TRELLIS model reworked by `tools/asset_forge/builds/bronze_armour_trellis.py` (owner's Nov 26 exception); mail, greaves, boots are hand-built by script (`items_gear.py`, owner's pick Nov 26 when the free TRELLIS time ran out), their quilted padding `assets/textures/kit/bronzepad_*` painted from our leather textures by `tools/art/make_bronze_padding.py` | `assets/concepts/dwarf/`, `tools/art/sheets/`, `assets/icons/`, `assets/textures/kit/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-26 |
| **AI-made.** Forge Golem (F1305), made part by part: our ChatGPT part sheets `assets/concepts/creatures/new_enemies/forge_golem_parts/` (gauntlet, pauldron, torso, head, leg; owner's ChatGPT Plus, after our sheet `forge_golem_v2.png`), one view of each with the background cut by rembg (isnet-general-use model, Apache-2.0), turned into 3D parts by TRELLIS v1 (MIT; the gauntlet on the free Hugging Face space trellis-community/TRELLIS, the rest on our own PC with the free Windows build trellis-stable-projectorz, MIT). The parts `journey/3d/trellis_golem/parts/*.glb`, put together by `tools/asset_forge/builds/monster_forge_golem_trellis.py` (owner's Dec 9 exception), are `assets/models/monsters/forge_golem_v0.glb`. (Round 1, one TRELLIS shape of the whole golem, is kept in `journey/3d/trellis_golem/forge_golem_trellis.glb`) | `assets/models/monsters/`, `journey/3d/trellis_golem/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-12-09 |
| **AI-made.** Copper plate armour concept (F914 round 2): `assets/concepts/dwarf/dwarf_copper_plate.png` (dwarf in closed copper helm, plate lames, gauntlets, metal boots), made by us with ChatGPT image generation, saved with the owner's OK. Modelling reference only (the 3D is hand-built by `tools/asset_forge/builds/dwarf_armor.py`) | `assets/concepts/dwarf/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-11-26 |
| **AI-made.** Dwarf face 4 "blond" (F737): `assets/concepts/dwarf/dwarf_faces_blonde_v1.png` (3 blond ideas, owner picked A, young twin-braids) and `dwarf_face_blond_head.png` (idea A, front + side), made by us with ChatGPT image generation in the chat "Create Dwarf Face Sheet" (owner's ChatGPT Plus). Reference only, not shipped in the game | Prompt by Claude | Ours | 2026-11-29 |
| **AI-made.** Copper and tin ore sheets (F1151): `assets/concepts/terrain/copper_sheet.png`, `tin_sheet.png`, made by us with ChatGPT image generation (owner's ChatGPT Plus); `tools/art/bake_terrain_looks.py` tints their rock part and bakes them into the cave rock textures `assets/textures/terrain/terrain_albedo.png` / `terrain_normal.png` | `assets/concepts/terrain/` | Ours (OpenAI terms give the output to the user). Steam: disclose as pre-generated AI content | 2026-12-05 |
| **AI-made.** New enemy concept sheets (F1305): `assets/concepts/creatures/new_enemies/forge_golem_v1.png`, `soot_moth_v1.png`, `chain_warden_v1.png`, made by us with ChatGPT image generation in the chat "Create Golem Concept Sheet" (owner's ChatGPT Plus), style matched to our cave bat sheet. Modelling reference only, not shipped in the game | Prompt by Claude | Ours | 2026-12-08 |
| **AI-made.** Soot Moth concept sheet v2 (F1305, dwarf size): `assets/concepts/creatures/new_enemies/soot_moth_v2.png`, made by us with ChatGPT image generation (owner's ChatGPT Plus) from `soot_moth_v1.png` + our cave bat sheet as style refs. Modelling reference only, not shipped in the game | Prompt by Claude | Ours | 2026-12-08 |
| **AI-made.** Lost Miner concept sheet (F1362): `assets/concepts/creatures/new_enemies/lost_miner_v1.png`, made by us with ChatGPT image generation in the chat "Lost Miner Concept Sheet" (owner's ChatGPT Plus), style refs our `forge_golem_v2.png` + `chain_warden_jailer_v3.png`. Owner picked the right-hand miner. Modelling reference only, not shipped in the game | Prompt by Claude | Ours | 2026-12-11 |
| Soot Moth model `assets/models/monsters/soot_moth_v0.glb` (F1305): **made by us**, hand-built in Blender by `tools/asset_forge/builds/monster_soot_moth.py` after our concept sheet v2; its fur and wing paint are our own bat tiles (`batv2_fur_tile.png`, `batv2_membrane_tile.png`) recoloured in the script | ours | Ours | 2026-12-08 |
| Chain Warden models (F1305): his outfit `assets/characters/dwarf/armor_chainwarden_plate.glb` (hood, tattered coat, apron, belt, worn on the dwarf body, weights copied from the dwarf) and his chain `assets/models/monsters/chain_warden_link.glb` + `chain_warden_hook.glb`: **made by us**, hand-built in Blender by `tools/asset_forge/builds/chain_warden.py` and `chain_warden_hook.py` after our concept sheet v2; the paint is our own kit tiles (`rugcloth_dark`, `leather_dark`, `rust_a`, `hide2_worn`) | ours | Ours | 2026-12-08 |
| **AI-made.** New enemy concept sheets (F1305): `assets/concepts/creatures/new_enemies/chain_warden_v2.png` (chain and hook moved to his right hand; whip spin and hook throw poses), made by us with ChatGPT image generation (owner's ChatGPT Plus) from `chain_warden_v1.png`, style matched to our cave bat sheet. Modelling reference only, not shipped in the game | Prompt by Claude | Ours | 2026-12-08 |
| **AI-made.** Forge Golem concept sheet v2 (F1305, owner's changes: stone fists, no chest grate, 2x dwarf height, haymaker + stomp poses): `assets/concepts/creatures/new_enemies/forge_golem_v2.png`, made by us with ChatGPT image generation in its own chat (owner's ChatGPT Plus), style matched to v1 and our cave bat sheet. Modelling reference only, not shipped in the game | Prompt by Claude | Ours | 2026-12-08 |
| **AI-made.** Great Hall concept sheets (F1131): `assets/concepts/great_hall/gh_throne_concepts_v1.png` (3 throne ideas) and `gh_statue_concepts_v1.png` (3 king statue ideas), made by us with ChatGPT image generation, style matched to our Kingdom Door + king statue renders. Modelling reference only, not shipped in the game | Prompt by Claude | Ours | 2026-12-11 |


## Freesound sounds, owner's picks (Nov 24, 2026; replaces the older sound rows for these slots)
All CC0 (public domain), checked on each page. Trimmed, loudness-matched and converted to .ogg by us. Files are in `assets/sfx/`.

| Sound | Author | Link | License | Used as |
|---|---|---|---|---|
| Voice_AdultMale_PainGrunts_09.wav | MrFossy | https://freesound.org/s/547209/ | CC0 | hurt_0 |
| Oof (original) | unfa | https://freesound.org/s/719053/ | CC0 | hurt_1 |
| malegrunt03 | samrad20 | https://freesound.org/s/874593/ | CC0 | hurt_2 |
| Man Dying | Under7dude | https://freesound.org/s/163442/ | CC0 | death_0 |
| EatingSFX.wav | maugusto_sfx | https://freesound.org/s/521253/ | CC0 | eat_0 |
| Crunch | LilMati | https://freesound.org/s/348112/ | CC0 | eat_1 |
| heavy_swallow.wav | Mikes-MultiMedia | https://freesound.org/s/368711/ | CC0 | refill_0 |
| Drink / Drinking liquid | Breviceps | https://freesound.org/s/445970/ | CC0 | refill_1 |
| ItemPickup.wav | nicholasdaryl | https://freesound.org/s/563465/ | CC0 | pickup_0 |
| Concrete SMASH 2 | magnuswaker | https://freesound.org/s/522099/ | CC0 | dig_break_0 |
| Chopping wood 02 | micahlg | https://freesound.org/s/421929/ | CC0 | chop_0 (replaced Nov 28 by round 13) |
| Chopping wood 01 | micahlg | https://freesound.org/s/421928/ | CC0 | chop_1 (replaced Nov 28 by round 13) |
| Surge Leech 2 | scorpion67890 | https://freesound.org/s/205754/ | CC0 | beetle_hiss_0 |
| Water drops with reverb | Patrick_Corra | https://freesound.org/s/696438/ | CC0 | cave_drip_0 (not wired yet) |
| hammer_hit | link4541 | https://freesound.org/s/816051/ | CC0 | craft_0 (replaced Nov 28 by round 13) |
| Bing1.wav | BMacZero | https://freesound.org/s/96132/ | CC0 | craft_1 (replaced Nov 28 by round 13) |
| Repair_metal.wav | zbig77 | https://freesound.org/s/244985/ | CC0 | craft_2 (replaced Nov 28 by round 13) |
| Right Gravel Footstep 5 | Ali_6868 | https://freesound.org/s/384880/ | CC0 | step_0 |
| Knight Right Footstep on Gravel 5 (With Chainmail) | Ali_6868 | https://freesound.org/s/384890/ | CC0 | step_1 |
| sandwalking_step1.wav | BranndyBottle | https://freesound.org/s/464699/ | CC0 | step_2 |
| two footsteps on gravel | PostProdDog | https://freesound.org/s/537835/ | CC0 | step_3 |
| swing.mp3 | GaussTheWizard | https://freesound.org/s/367182/ | CC0 | swing_0 |
| swosh swinging sword 37.flac | qubodup | https://freesound.org/s/60024/ | CC0 | swing_1 |
| body_hit.wav | insanity54 | https://freesound.org/s/276600/ | CC0 | hit_0 |
| BODY FALL - V HVY - DIRT | leonelmail | https://freesound.org/s/504626/ | CC0 | hit_heavy_0 |
| shield guard | nekoninja | https://freesound.org/s/370203/ | CC0 | block_0 |
| Sword.wav | hello_flowers | https://freesound.org/s/37596/ | CC0 | parry_0 |
| stonehit3.wav | aerror | https://freesound.org/s/350748/ | CC0 | thud_0 |
| Wilkies Pools Waterfalls.mp3 | laughatlantic | https://freesound.org/s/565737/ | CC0 | waterfall_trickle_0 |
| Page Turn 01 | LilMati | https://freesound.org/s/397548/ | CC0 | open_0 |
| Page Turn 02 | LilMati | https://freesound.org/s/397549/ | CC0 | open_1 |
| Page Turn 04 | LilMati | https://freesound.org/s/397551/ | CC0 | open_2 |
| GRUNT 2.wav | vmgraw | https://freesound.org/s/257709/ | CC0 | hurt_3 (owner's MAYBE pick, added so hurt has 4 takes) |

### Freesound sounds, owner's picks round 2 + 3 (Nov 25, 2026; replace older rows for these slots)

| Title | Author | Link | Licence | Used as |
|---|---|---|---|---|
| Footstep_Walk_HardSurface_8.wav | nicholasdaryl | https://freesound.org/s/563471/ | CC0 | step_0 |
| Slicing through flesh | NeoSpica | https://freesound.org/s/504615/ | CC0 | swing_0 |
| whip03.wav | snowflakes | https://freesound.org/s/72191/ | CC0 | swing_1 |
| Water Pouring Onto Stone | TheWoodlandNomad | https://freesound.org/s/363119/ | CC0 | waterfall_trickle |
| Zipper,Unzip,Leather Pouch.wav | Mediaman57 | https://freesound.org/s/347152/ | CC0 | close_0 |
| turnPage.mp3 | partheeban | https://freesound.org/s/457767/ | CC0 | close_1 |
| Stone,Block,Drag,Wood,Grind.wav | Mediaman57 | https://freesound.org/s/347149/ | CC0 | build_stone_0 |
| wooden impact | agaisgsbs | https://freesound.org/s/803551/ | CC0 | build_wood_0 |
| bricks | (see page) | https://freesound.org/s/735273/ | CC0 | build_brick_0 (MAYBE) |
| bodyfall thump over motorbike seat Parking Space.flac | kyles | https://freesound.org/s/454418/ | CC0 | hit_heavy_0 (MAYBE) |
| Hit Impact Sword 3 | (see page) | https://freesound.org/s/547042/ | CC0 | hit_heavy_1, block_1, parry_0 (MAYBE) |
| Sword Thud.wav | (see page) | https://freesound.org/s/435210/ | CC0 | block_0 (MAYBE) |
| Shovel_dirt.wav | (see page) | https://freesound.org/s/353907/ | CC0 | dig_soft_0 (MAYBE) |
| Pick Hitting Rock.wav | (see page) | https://freesound.org/s/202103/ | CC0 | clink_0..3 (four hits cut from one file) |
| helmet clash | Luisa_Sanchez | https://freesound.org/s/816987/ | CC0 | shell_clank_0, shell_clunk_0 (MAYBE) |
| Dropping Rocks | (see page) | https://freesound.org/s/567250/ | CC0 | thud_0 |
| Bricks/Stones/Rocks/Gravel Falling | (see page) | https://freesound.org/s/567249/ | CC0 | thud_1 (MAYBE) |

### Freesound sounds, owner's picks round 4 (Nov 25, 2026; replace older rows for these slots)

| Title | Author | Link | Licence | Used as |
|---|---|---|---|---|
| Hit Swing Sword | CogFireStudios | https://freesound.org/s/547038/ | CC0 | hit_0 |
| sword slash.wav | ethanchase7744 | https://freesound.org/s/441666/ | CC0 | hit_1 (MAYBE) |
| Impact: Metal 1 | Sheyvan | https://freesound.org/s/475221/ | CC0 | block_0, parry_0, shell_clank_1, shell_clunk_1 |
| Single Rock hit Dirt.wav | worthahep88 | https://freesound.org/s/319222/ | CC0 | dig_soft_0 |
| Impact Hit at soft but big material | doudar41 | https://freesound.org/s/728515/ | CC0 | shell_clank_0, shell_clunk_0 |
| Ceramic Plate Set Down.wav | bbrocer | https://freesound.org/s/382643/ | CC0 | build_brick_0, build_brick_1 (MAYBE; two takes cut from it) |
| Ceramic clank and sliding over wooden table.wav | kessir | https://freesound.org/s/264757/ | CC0 | build_brick_2 (MAYBE) |
(Shovel_dirt.wav 353907 is now cut to its first 1.2 s as dig_soft_1; "bricks" 735273 is cut to one clatter as build_brick_3.)

### Freesound sounds, owner's picks round 5 (Nov 25, 2026)

| Title | Author | Link | Licence | Used as |
|---|---|---|---|---|
| Horses running final.wav | C-V | https://freesound.org/s/583261/ | CC0 | beetle_rumble_0 (charge stomps) |
| Stampede | bevibeldesign | https://freesound.org/s/350425/ | CC0 | beetle_rumble_1 (MAYBE) |
| thud.wav | OtisJames | https://freesound.org/s/215162/ | CC0 | hit_heavy_2 (MAYBE) |
| Hundreds of bats screaming and coming out of their nest | felix.blume | https://freesound.org/s/245768/ | CC0 | bat_screech_0 (MAYBE) |
| Bat chirp (close-up) | coelhoigor | https://freesound.org/s/455593/ | CC0 | bat_screech_1 (MAYBE) |
| Pickaxe3 | NoisyRedFox | https://freesound.org/s/760567/ | CC0 | dig_rock_0 (round 10, Nov 26: replaces Pickaxe2) |

### Freesound sounds, F870 parry and block (Nov 25, 2026)

| Title | Author | Link | Licence | Used as |
|---|---|---|---|---|
| Single Sword Clash.MP3 | FunWithSound | https://freesound.org/s/361482/ | CC0 | parry_ring_0 (two real swords; one clash cut out, clock rumble filtered, faded) |
| Single Sword Clash.MP3 | FunWithSound | https://freesound.org/s/361482/ | CC0 | ear_ring_0 (F1133 stun ear-ringing: the clash's ring tail slowed 8x, high-passed, echoed; tools/audio/make_ear_ring.sh) |
| Sword Thud.wav | sefu2010 | https://freesound.org/s/435210/ | CC0 | block_thud_0 (cut to one hit, softened) |

## Nov 25 play-note sounds (F854 mace, F881 bat and snail deaths, F883 lantern refill)
All CC0 (public domain), checked on each page. Cut, pitched and layered by us with `tools/art/make_nov25_sounds.py`.
The new `refill_0..1` (lantern) replace the older refill rows above (heavy_swallow, Drink).

| Title | Author | Link | Licence | Used as |
|---|---|---|---|---|
| GASP_Weapon Knock_2.wav | Rob_Marion | https://freesound.org/s/541990/ | CC0 | hit_blunt_0..2 (the mace's knock, pitched down) |
| body_hit.wav | insanity54 | https://freesound.org/s/276600/ | CC0 | hit_blunt_0..2 (the thump) |
| Bone Crunch Fast.wav | BrassKnucklesFilms | https://freesound.org/s/192146/ | CC0 | hit_blunt_0..2, snail_death_0..1 (crunch underneath) |
| Bats squeak in the small cave | Selector | https://freesound.org/s/404152/ | CC0 | bat_death_0..1 (one squeak each, sliding down in pitch; plus our bat_flap) |
| egg shell crunch crack | spanrucker | https://freesound.org/s/272224/ | CC0 | snail_death_0..1 (slowed: a bigger shell; plus our snail_spit, dulled) |
| Oil Lantern Open and Close | ImAFoley | https://freesound.org/s/516740/ | CC0 | refill_0..1 (lid opening and clicking shut) |
| Pouring oil.wav | clement.bernardeau | https://freesound.org/s/699231/ | CC0 | refill_0..1 (a second of pouring) |

### Freesound sounds, owner's picks rounds 6 + 7 (Nov 26, 2026; trimmed, levelled, cut short; replace older rows for these slots)

| Title | Author | Link | Licence | Used as |
|---|---|---|---|---|
| Beetle Squark5.wav | warrenXG | https://freesound.org/s/502211/ | CC0 | spider_hurt_0 |
| Fast Crawling Bu | dasrealized | https://freesound.org/s/266014/ | CC0 | spider_move_0 |
| Insect Animal Growl Chitter | SecureSubset | https://freesound.org/s/800277/ | CC0 | spider_notice_0 |
| monster_dying.wav | vox_artist | https://freesound.org/s/513621/ | CC0 | spider_death_0 |
| Pound of Flesh 1 | magnuswaker | https://freesound.org/s/522091/ | CC0 | snail_hurt_0 |
| Splat/Squish 3 | mrickey13 | https://freesound.org/s/515620/ | CC0 | snail_move_0 |
| Egg Crack | davdud101 | https://freesound.org/s/150479/ | CC0 | beetle_hurt_0 |
| insectoid monster clicking | LucasDuff | https://freesound.org/s/467700/ | CC0 | beetle_notice_0 |
| creature noise yyaauu.mp3 | FairCashew | https://freesound.org/s/684864/ | CC0 | bat_hurt_0 |
| Bone Crunch Fast.wav | BrassKnucklesFilms | https://freesound.org/s/192146/ | CC0 | bones_hurt_0 |
| Bone Crack! | Robo9418 | https://freesound.org/s/869107/ | CC0 | bones_hurt_1 |
| Rattling Bones.wav | spookymodem | https://freesound.org/s/202102/ | CC0 | bones_move_0 |
| bones.mp3 | Kneeling | https://freesound.org/s/473526/ | CC0 | bones_move_1 |
| Zombie Groan 0 | OwNathan | https://freesound.org/s/754438/ | CC0 | bones_notice_0 |
| Deep Monster Growl | uagadugu | https://freesound.org/s/222523/ | CC0 | boss_notice_0 |
| Demonic Woman Scream.wav | nick121087 | https://freesound.org/s/333832/ | CC0 | boss_death_0 |
| Scary horror terror shriek (your MAYBE in round 5) | SamsterBirdies | https://freesound.org/s/580320/ | CC0 | ghost_notice_0 |
| Creepy Whispering | RaspberryTickle | https://freesound.org/s/234044/ | CC0 | ambient_stone_0 |
| rnd_moan13.ogg | EugenSid90 | https://freesound.org/s/344251/ | CC0 | ambient_wood_0 |
| Tape Bandages Rip | SecureSubset | https://freesound.org/s/800275/ | CC0 | bandage_0 |
| BodyHit_5 | BenParamoreAudio | https://freesound.org/s/868718/ | CC0 | hit_mace_0 |
| Hit Impact Sword 3 | CogFireStudios | https://freesound.org/s/547042/ | CC0 | hit_axe_2h_0 |
| Heavy Slam Impact | Qvantor | https://freesound.org/s/879268/ | CC0 | hit_warhammer_0 |
| Staking a vampire | randbsoundbites | https://freesound.org/s/792418/ | CC0 | hit_spear_0 |
| Slash1.ogg | Wenpire | https://freesound.org/s/574821/ | CC0 | hit_axe_0 |
| FX - Swoosh - Low Pitch | bolkmar | https://freesound.org/s/475135/ | CC0 | swing_heavy_0 |
| swoosh-1.mp3 | lesaucisson | https://freesound.org/s/585257/ | CC0 | swing_heavy_1 |
| Monster.wav | anwul | https://freesound.org/s/185366/ | CC0 | ghost_boss_death_0 (round 8) |
| crab walking | stuniverso | https://freesound.org/s/761559/ | CC0 | beetle_move_0 (round 8) |
| Whoosh Short | FartCTO | https://freesound.org/s/789840/ | CC0 | swing_light_0 (round 8; low-passed at 1.4 kHz Dec 8, F1198: no bright "zing") |
| Yeaah-hah-hah.wav | HenKonen | https://freesound.org/s/682138/ | CC0 | boss_cheer_0 (round 9: plays with the boss-defeated music) |
| Treasure Chest Reveal | Qvantor | https://freesound.org/s/878615/ | CC0 | level_up_0 (round 10) (replaced Nov 28 by round 15) |
| Men Shouting Hey.wav | Jace | https://freesound.org/s/57204/ | CC0 | level_up_0 (round 15: a new level, the owner's "good for now" pick, F944) |
| Insect | NoisyRedFox | https://freesound.org/s/760564/ | CC0 | warn_spider_0 (round 11) |
| Bones Breaking | hudbud321 | https://freesound.org/s/579802/ | CC0 | warn_bones_0 (round 11) |
| Stretch - Medium | NearTheAtmoshphere | https://freesound.org/s/676987/ | CC0 | warn_bones_1 (cut to 1 s) (round 11) |
| Spectral Ghost Whisper Breeze Whoosh | brktkrgll | https://freesound.org/s/856169/ | CC0 | warn_ghost_0 (round 11) |
| Cryptic Whoosh Sting | ChuckChuckGoof | https://freesound.org/s/869997/ | CC0 | warn_ghost_sting_0 (Wrathful Shade's swoop) (round 11) |
| land.wav | kfatehi | https://freesound.org/s/363922/ | CC0 | jump_0 (round 11) |
| jump.wav | cartchaos | https://freesound.org/s/678839/ | CC0 | jump_1 (round 11) |
| Body fall_01.wav | deleted_user_2104797 | https://freesound.org/s/346695/ | CC0 | land_0 (round 11) |
| Wood Creak Single V2 | Rudmer_Rotteveel | https://freesound.org/s/502504/ | CC0 | ladder_0 (round 11) |
| Wood Creak Single V1 | Rudmer_Rotteveel | https://freesound.org/s/502505/ | CC0 | ladder_1 (round 11) |
| Wood Creak Single V3 | Rudmer_Rotteveel | https://freesound.org/s/502511/ | CC0 | ladder_2 (round 11) |
| Crossbow Shot | LeMudCrab | https://freesound.org/s/163453/ | CC0 | crossbow_shot_0 (round 11) |
| Mechanical switch (latch) 02 | xkeril | https://freesound.org/s/815493/ | CC0 | crossbow_reload_0 (round 11) |
| Bolt Lock 5 | LordForklift | https://freesound.org/s/448416/ | CC0 | key_unlock_0 (round 11) |
| Metal Plate Hit 5 | loganzsound | https://freesound.org/s/784156/ | CC0 | skill_up_0 (round 13) |
| chop2.mp3 | FairCashew | https://freesound.org/s/684857/ | CC0 | chop_0 (round 13) |
| Chop.ogg | egomassive | https://freesound.org/s/536736/ | CC0 | chop_1 (round 13) |
| Axe Chop.mp3 | Evcy | https://freesound.org/s/583272/ | CC0 | chop_2 (round 13) |
| Axe Cut #9 | birdswkaren | https://freesound.org/s/712103/ | CC0 | chop_3 (round 13) |
| hammer v1.wav | blukotek | https://freesound.org/s/337816/ | CC0 | craft_0 (round 13) |
| Outside Hammer | sgrowe | https://freesound.org/s/342542/ | CC0 | craft_1 (round 13) |
| frying steak.wav | simosco | https://freesound.org/s/235537/ | CC0 | cook_0 (round 13) |
| frying in pan.aif | purge63 | https://freesound.org/s/94227/ | CC0 | cook_1 (round 13) |

## Other games' store pictures in the let's play videos (marketing only, never in the game; added 2026-12-06)
Official Steam store images, shown for a few seconds as commentary while the owner talks about each game.
Each one carries an "Image: Steam store" label on screen. Never copied into the game's art.
| Game (owner) | Images used | Where | Video |
|---|---|---|---|
| Deep Rise | store header, screenshot 1 | Steam store page | Episode 1 let's play |
| Valheim (Iron Gate / Coffee Stain) | store header, screenshots 2, 3, 4 | Steam store page | Episode 1 let's play |
| Grounded (Obsidian / Xbox Game Studios) | store header, screenshot 2 | Steam store page | Episode 1 let's play |
| 7 Days to Die (The Fun Pimps) | store header | Steam store page | Episode 1 let's play |
| Conan Exiles (Funcom) | store header, screenshot 2 | Steam store page | Episode 1 let's play |
| Conan Exiles (Funcom) | classic 2018 store header (v4 uses it instead of the new update art) | Steam store page, saved by the Wayback Machine | Episode 1 let's play v4 |
| The Lord of the Rings: Return to Moria (Free Range Games / North Beach Games) | store header | Steam store page | Episode 1 let's play |
| The Elder Scrolls V: Skyrim Special Edition (Bethesda) | store header | Steam store page | Episode 2 let's play |

## Ember, isolated seed 42 visual study
The original creature meshes, masks, paper sketches and textures retain the credits above. The new reliefs and karst, bracken and hart's tongue, digitised trail mask, height data and fitted creature surfaces were made for this study from project assets and original procedural geometry. See tools/ember/forge.py, tools/ember/materials.py, tools/ember/roads.gd and tools/asset_forge/builds/understory.py. No assets were taken from the reference games.
