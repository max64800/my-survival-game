# Code map (made by tools/codemap/make_codemap.py — do not edit by hand)

Never read this whole file: Grep it for a word (e.g. `Grep "loot" docs/CODE-MAP.md`), then read
only ~60 lines of the file around the line number it gives. Line numbers are from the last chat start.

## src/art/ambience.gd (349 lines) — The cave's mood: light, fog, colours, and the stuff floating in the air.
- src/art/ambience.gd:1 Ambience
- src/art/ambience.gd:40 _ready
- src/art/ambience.gd:97 _process
- src/art/ambience.gd:123 _haunt
- src/art/ambience.gd:148 _way_sounds
- src/art/ambience.gd:178 nearest_within
- src/art/ambience.gd:208 _dungeon_mood
- src/art/ambience.gd:219 _in_big_cavern
- src/art/ambience.gd:236 _look_around
- src/art/ambience.gd:256 set_dev_bright
- src/art/ambience.gd:263 _apply
- src/art/ambience.gd:281 _make_motes
- src/art/ambience.gd:341 _warm_up

## src/art/boulders.gd (348 lines) — Breakable boulders (owner, Nov 18: "rocks like in Conan Exiles that you can break to get some stone, multiple 
- src/art/boulders.gd:1 Boulders
- src/art/boulders.gd:19 _models
- src/art/boulders.gd:35 build
- src/art/boulders.gd:45 _finish
- src/art/boulders.gd:62 _exit_tree
- src/art/boulders.gd:69 cached_plan
- src/art/boulders.gd:75 plan
- src/art/boulders.gd:107 _deeper_in_another
- src/art/boulders.gd:121 _try
- src/art/boulders.gd:195 near_wall
- src/art/boulders.gd:205 _make
- src/art/boulders.gd:240 _on_rock_changed
- src/art/boulders.gd:261 _settle
- src/art/boulders.gd:294 id_of
- src/art/boulders.gd:301 middle
- src/art/boulders.gd:305 rock
- src/art/boulders.gd:310 set_broken
- src/art/boulders.gd:331 _process

## src/art/cave_critters.gd (256 lines) — Tiny harmless cave life (owner, Nov 18, F190): glowing beetles crawling over the walls, little moths flutterin
- src/art/cave_critters.gd:1 CaveCritters
- src/art/cave_critters.gd:28 setup
- src/art/cave_critters.gd:55 _model
- src/art/cave_critters.gd:64 _process
- src/art/cave_critters.gd:81 _beetle
- src/art/cave_critters.gd:125 _on_rock_changed
- src/art/cave_critters.gd:139 _moth
- src/art/cave_critters.gd:181 _moth_anchor
- src/art/cave_critters.gd:192 _cricket
- src/art/cave_critters.gd:227 _nearest_feet
- src/art/cave_critters.gd:243 _ray_from
- src/art/cave_critters.gd:251 _normal

## src/art/cave_life.gd (852 lines) — Life on the cave floors and walls, only for looks (owner's cave-life plan, batch 1, F188): small roots poking 
- src/art/cave_life.gd:1 CaveLife
- src/art/cave_life.gd:72 build
- src/art/cave_life.gd:88 is_built
- src/art/cave_life.gd:92 _make_all
- src/art/cave_life.gd:117 breakable_at
- src/art/cave_life.gd:139 position_of
- src/art/cave_life.gd:147 remove_plant
- src/art/cave_life.gd:162 kind_of
- src/art/cave_life.gd:168 restore_plant
- src/art/cave_life.gd:181 home_of
- src/art/cave_life.gd:188 _exit_tree
- src/art/cave_life.gd:195 nearest
- src/art/cave_life.gd:210 count
- src/art/cave_life.gd:220 cached_plan
- src/art/cave_life.gd:226 plan
- src/art/cave_life.gd:367 in_cave
- src/art/cave_life.gd:382 _parallel
- src/art/cave_life.gd:401 _plan_everywhere
- src/art/cave_life.gd:454 _on_ore
- src/art/cave_life.gd:463 _feel_floors
- src/art/cave_life.gd:487 _fuzz
- src/art/cave_life.gd:494 _source
- src/art/cave_life.gd:510 _clearance
- src/art/cave_life.gd:518 _pick
- src/art/cave_life.gd:530 _tint
- src/art/cave_life.gd:551 _upright
- src/art/cave_life.gd:559 Rock
- src/art/cave_life.gd:619 _ledge
- src/art/cave_life.gd:636 _key
- src/art/cave_life.gd:640 _take
- src/art/cave_life.gd:647 _free
- src/art/cave_life.gd:658 _cell
- src/art/cave_life.gd:662 _make_set
- src/art/cave_life.gd:699 mesh_of
- src/art/cave_life.gd:730 _shell_mesh
- src/art/cave_life.gd:769 _bend_part
- src/art/cave_life.gd:776 _material
- src/art/cave_life.gd:809 _process
- src/art/cave_life.gd:834 _on_rock_changed

## src/art/cave_water.gd (447 lines) — Water in the caves (owner, Nov 18, F190: "water: puddles, small streams, a low mist in the deepest spots").
- src/art/cave_water.gd:1 CaveWater
- src/art/cave_water.gd:22 _enter_tree
- src/art/cave_water.gd:26 _exit_tree
- src/art/cave_water.gd:32 water_near
- src/art/cave_water.gd:41 plan
- src/art/cave_water.gd:57 build
- src/art/cave_water.gd:110 plan_falls
- src/art/cave_water.gd:188 _fall_clear
- src/art/cave_water.gd:210 _make_fall
- src/art/cave_water.gd:233 _add_trickle
- src/art/cave_water.gd:257 _smoothed
- src/art/cave_water.gd:268 _fit_fall
- src/art/cave_water.gd:291 _on_rock_changed
- src/art/cave_water.gd:300 _make_pool
- src/art/cave_water.gd:316 _shape_fall
- src/art/cave_water.gd:345 _make_splash
- src/art/cave_water.gd:379 plan_puddles
- src/art/cave_water.gd:421 _flat
- src/art/cave_water.gd:431 plan_mist

## src/art/chest_open.gd (101 lines) — Opening a chest (owner F345, Nov 18: no long wobble/spring/burst show; the lid swings open on its hinge and
- src/art/chest_open.gd:1 ChestOpen
- src/art/chest_open.gd:13 open
- src/art/chest_open.gd:28 close
- src/art/chest_open.gd:48 _slide
- src/art/chest_open.gd:68 lid_of
- src/art/chest_open.gd:74 _fresh_tween
- src/art/chest_open.gd:84 _pop
- src/art/chest_open.gd:97 _look_of

## src/art/clutter.gd (707 lines) — Small loose things on cave floors, only for looks: pebbles, chunky rocks,
- src/art/clutter.gd:1 Clutter
- src/art/clutter.gd:57 build
- src/art/clutter.gd:69 is_built
- src/art/clutter.gd:73 _exit_tree
- src/art/clutter.gd:80 _cached_plan
- src/art/clutter.gd:93 _plan
- src/art/clutter.gd:148 _finish
- src/art/clutter.gd:169 _ceiling
- src/art/clutter.gd:210 _try
- src/art/clutter.gd:235 _pick
- src/art/clutter.gd:251 _make_set
- src/art/clutter.gd:298 _near_drips
- src/art/clutter.gd:319 _place_hanging_roots
- src/art/clutter.gd:357 _make_model_cells
- src/art/clutter.gd:393 hroot_near_ray
- src/art/clutter.gd:413 hroot_top
- src/art/clutter.gd:424 hide_hroot
- src/art/clutter.gd:434 _hroot_mm
- src/art/clutter.gd:447 _make_drip_set
- src/art/clutter.gd:482 _model_mesh
- src/art/clutter.gd:529 _mesh
- src/art/clutter.gd:581 _stalactite_mesh
- src/art/clutter.gd:618 _on_rock_changed
- src/art/clutter.gd:639 _hide_dug
- src/art/clutter.gd:645 _hide_dug_now
- src/art/clutter.gd:685 _roots_box
- src/art/clutter.gd:695 _dug_near

## src/art/dig_cracks.gd (125 lines) — Cracks spreading on the rock you're digging (owner, Nov 17, F261: "the rock cracks in stages, then crumbles").
- src/art/dig_cracks.gd:1 DigCracks
- src/art/dig_cracks.gd:20 hit
- src/art/dig_cracks.gd:42 warm_up
- src/art/dig_cracks.gd:48 clear
- src/art/dig_cracks.gd:54 _init
- src/art/dig_cracks.gd:62 _process
- src/art/dig_cracks.gd:73 _make_textures
- src/art/dig_cracks.gd:98 _grow
- src/art/dig_cracks.gd:112 _line

## src/art/fire.gd (152 lines) — A real-looking little fire made of particles: soft flame tongues, sparks (embers) drifting up,
- src/art/fire.gd:1 Fire
- src/art/fire.gd:14 _init
- src/art/fire.gd:19 _ready
- src/art/fire.gd:26 _flames
- src/art/fire.gd:49 _embers
- src/art/fire.gd:69 _smoke
- src/art/fire.gd:89 _emitter
- src/art/fire.gd:102 _quad
- src/art/fire.gd:118 _soft_tex
- src/art/fire.gd:135 _curve
- src/art/fire.gd:144 _ramp

## src/art/glow_groves.gd (378 lines) — Glow groves (owner, Nov 19, 2026: "the trees glow ... sometimes the main source of light in some caves"; decis
- src/art/glow_groves.gd:1 GlowGroves
- src/art/glow_groves.gd:47 build
- src/art/glow_groves.gd:63 plan
- src/art/glow_groves.gd:112 wood_for
- src/art/glow_groves.gd:118 _plant
- src/art/glow_groves.gd:161 _dress
- src/art/glow_groves.gd:210 _clear
- src/art/glow_groves.gd:230 near
- src/art/glow_groves.gd:237 _add_tree
- src/art/glow_groves.gd:270 id_of
- src/art/glow_groves.gd:277 tree
- src/art/glow_groves.gd:282 set_used
- src/art/glow_groves.gd:293 set_regrow
- src/art/glow_groves.gd:298 _show
- src/art/glow_groves.gd:307 _add_dressing
- src/art/glow_groves.gd:339 _settle_dressing
- src/art/glow_groves.gd:350 _tinted
- src/art/glow_groves.gd:361 _add_lights

## src/art/glow_swarms.gd (416 lines) — Glowing swarms (owner, Nov 18: "a pack, circular, 100-150 of them, moving like a pack... the first part is wid
- src/art/glow_swarms.gd:1 GlowSwarms
- src/art/glow_swarms.gd:26 build
- src/art/glow_swarms.gd:50 _make
- src/art/glow_swarms.gd:91 _finish
- src/art/glow_swarms.gd:103 _ring_step
- src/art/glow_swarms.gd:119 _finish_some
- src/art/glow_swarms.gd:140 _finish_end
- src/art/glow_swarms.gd:179 _head_at
- src/art/glow_swarms.gd:197 _round_trunks
- src/art/glow_swarms.gd:210 _process
- src/art/glow_swarms.gd:332 _above_floor
- src/art/glow_swarms.gd:359 _keep_out
- src/art/glow_swarms.gd:384 _floor_under
- src/art/glow_swarms.gd:401 _floor_under_now
- src/art/glow_swarms.gd:412 _place

## src/art/ground_snap.gd (170 lines) — Puts floor things down on the REAL rock (owner, Nov 18: boulders, mushroom grass, bones, rocks and moss "float
- src/art/ground_snap.gd:1 GroundSnap
- src/art/ground_snap.gd:19 _enter_tree
- src/art/ground_snap.gd:23 _exit_tree
- src/art/ground_snap.gd:30 take
- src/art/ground_snap.gd:38 add_batch
- src/art/ground_snap.gd:51 when_built
- src/art/ground_snap.gd:56 _physics_process
- src/art/ground_snap.gd:100 _near_player
- src/art/ground_snap.gd:108 _built
- src/art/ground_snap.gd:114 _settle
- src/art/ground_snap.gd:153 floor_at

## src/art/lava.gd (68 lines) — Molten metal (F1060, F1065, owner Dec 2): the moving lava look (src/art/lava.gdshader) and the sparks that dri
- src/art/lava.gd:1 Lava
- src/art/lava.gd:12 material
- src/art/lava.gd:19 fresh
- src/art/lava.gd:27 sparks

## src/art/look.gd (125 lines) — One place that decides how things look. Every prop, station, building piece, monster and
- src/art/look.gd:1 Look
- src/art/look.gd:20 mat
- src/art/look.gd:59 guess
- src/art/look.gd:75 forged
- src/art/look.gd:91 start_preloading
- src/art/look.gd:103 start_loading
- src/art/look.gd:111 finish_preloading
- src/art/look.gd:116 _collect
- src/art/look.gd:121 _load

## src/art/look_warmup.gd (321 lines) — F748 (Nov 29): the loading screen's last job. The graphics card makes a "look" (a pipeline: a program that pai
- src/art/look_warmup.gd:1 LookWarmup
- src/art/look_warmup.gd:33 pipes
- src/art/look_warmup.gd:40 start
- src/art/look_warmup.gd:52 _run
- src/art/look_warmup.gd:94 _warm_bodies
- src/art/look_warmup.gd:120 _hold_files
- src/art/look_warmup.gd:146 _settle
- src/art/look_warmup.gd:158 _set_situation
- src/art/look_warmup.gd:187 _collect_tree
- src/art/look_warmup.gd:202 _collect_models
- src/art/look_warmup.gd:214 _add_mesh_instance
- src/art/look_warmup.gd:222 _add_mesh
- src/art/look_warmup.gd:253 _mat_key
- src/art/look_warmup.gd:283 _lay_out

## src/art/mushroom_grass.gd (271 lines) — Mushroom grass in the first cave (owner, Nov 18: "a small mushroom grass just in the first cave on most of the
- src/art/mushroom_grass.gd:1 MushroomGrass
- src/art/mushroom_grass.gd:29 build
- src/art/mushroom_grass.gd:66 is_built
- src/art/mushroom_grass.gd:70 _exit_tree
- src/art/mushroom_grass.gd:76 plan
- src/art/mushroom_grass.gd:147 _finish
- src/art/mushroom_grass.gd:172 _draw
- src/art/mushroom_grass.gd:226 colour_at
- src/art/mushroom_grass.gd:235 _on_rock_changed
- src/art/mushroom_grass.gd:258 clear_ground
- src/art/mushroom_grass.gd:266 count

## src/art/pick_glint.gd (82 lines) — The star that twinkles on an enemy's pick a moment before its blow lands (owner, Nov 20: "I don't see them
- src/art/pick_glint.gd:1 PickGlint
- src/art/pick_glint.gd:19 on
- src/art/pick_glint.gd:29 _ready
- src/art/pick_glint.gd:49 _process
- src/art/pick_glint.gd:62 _follow
- src/art/pick_glint.gd:67 _star

## src/art/rock_shatter.gd (283 lines) — The rock you just broke bursts into real chunks (owner, Nov 17, F261: "break in a lot of different pieces, lik
- src/art/rock_shatter.gd:1 RockShatter
- src/art/rock_shatter.gd:26 burst
- src/art/rock_shatter.gd:80 _material
- src/art/rock_shatter.gd:104 _sized_shape
- src/art/rock_shatter.gd:116 _heavy
- src/art/rock_shatter.gd:126 warm_up
- src/art/rock_shatter.gd:133 _physics_process
- src/art/rock_shatter.gd:152 _release
- src/art/rock_shatter.gd:169 _take
- src/art/rock_shatter.gd:196 _make_shapes
- src/art/rock_shatter.gd:237 _icosphere
- src/art/rock_shatter.gd:264 _hull_mesh

## src/art/root_curtains.gd (391 lines) — Root curtains (owner, Nov 17, F189): across some tunnel mouths, a curtain of thin roots hangs from the ceiling
- src/art/root_curtains.gd:1 RootCurtains
- src/art/root_curtains.gd:30 build
- src/art/root_curtains.gd:44 is_built
- src/art/root_curtains.gd:48 _exit_tree
- src/art/root_curtains.gd:53 _finish
- src/art/root_curtains.gd:101 cached_plan
- src/art/root_curtains.gd:105 plan
- src/art/root_curtains.gd:161 _plan_tunnels
- src/art/root_curtains.gd:174 _plan_under_bridges
- src/art/root_curtains.gd:199 _curtain_across
- src/art/root_curtains.gd:217 _add_strand
- src/art/root_curtains.gd:226 _big_room_at
- src/art/root_curtains.gd:239 _strand_mesh
- src/art/root_curtains.gd:250 _tube
- src/art/root_curtains.gd:276 _process
- src/art/root_curtains.gd:291 strand_near_ray
- src/art/root_curtains.gd:315 bunch_of
- src/art/root_curtains.gd:329 top_of
- src/art/root_curtains.gd:336 hide_strands
- src/art/root_curtains.gd:351 home_of
- src/art/root_curtains.gd:356 restore_strands
- src/art/root_curtains.gd:374 _on_rock_changed

## src/art/root_pillars.gd (458 lines) — Root Trees (owner, Nov 18: "this is a perfect way to get trees... enormous roots"; plan: docs/design/root-tree
- src/art/root_pillars.gd:1 RootPillars
- src/art/root_pillars.gd:29 build
- src/art/root_pillars.gd:41 plan
- src/art/root_pillars.gd:57 _plan_fresh
- src/art/root_pillars.gd:127 _small_width
- src/art/root_pillars.gd:132 _trunk_free
- src/art/root_pillars.gd:143 _plan_small
- src/art/root_pillars.gd:195 chops_of
- src/art/root_pillars.gd:210 _lowest_foot
- src/art/root_pillars.gd:231 _clear
- src/art/root_pillars.gd:248 _add_tree
- src/art/root_pillars.gd:265 _show
- src/art/root_pillars.gd:310 _add_skin
- src/art/root_pillars.gd:327 trunks
- src/art/root_pillars.gd:337 set_used
- src/art/root_pillars.gd:364 _wood_burst
- src/art/root_pillars.gd:369 bark_spot
- src/art/root_pillars.gd:382 add_planted
- src/art/root_pillars.gd:392 regrow_stage
- src/art/root_pillars.gd:403 set_regrow
- src/art/root_pillars.gd:411 stage_of
- src/art/root_pillars.gd:420 set_growth
- src/art/root_pillars.gd:425 _process
- src/art/root_pillars.gd:442 id_of
- src/art/root_pillars.gd:448 pillar
- src/art/root_pillars.gd:453 near

## src/art/ruin_treasure.gd (101 lines) — Treasure and lost things in old places (owner, Nov 19, 2026; batch 4 in docs/research/asset-picks-placement.md
- src/art/ruin_treasure.gd:1 RuinTreasure
- src/art/ruin_treasure.gd:18 plan
- src/art/ruin_treasure.gd:46 rng_for
- src/art/ruin_treasure.gd:53 chest_spot
- src/art/ruin_treasure.gd:65 keep_clear
- src/art/ruin_treasure.gd:78 dress
- src/art/ruin_treasure.gd:94 _settle

## src/art/tool_models.gd (176 lines) — The things a dwarf holds: pickaxes, axes, swords, maces, spears, hammers, shields,
- src/art/tool_models.gd:1 ToolModels
- src/art/tool_models.gd:17 build
- src/art/tool_models.gd:118 _head_surface
- src/art/tool_models.gd:122 _handle
- src/art/tool_models.gd:127 _grip
- src/art/tool_models.gd:131 _add
- src/art/tool_models.gd:141 _cyl
- src/art/tool_models.gd:151 _cone
- src/art/tool_models.gd:155 _box
- src/art/tool_models.gd:161 _sphere
- src/art/tool_models.gd:170 _torus

## src/art/trail_decor.gd (143 lines) — What's left along the old dirt path (owner, Nov 25, F870 step 5): stretches of old sunken stones, now and then
- src/art/trail_decor.gd:1 TrailDecor
- src/art/trail_decor.gd:24 build
- src/art/trail_decor.gd:39 is_built
- src/art/trail_decor.gd:44 plan
- src/art/trail_decor.gd:81 _h
- src/art/trail_decor.gd:85 _draw
- src/art/trail_decor.gd:115 _on_rock_changed
- src/art/trail_decor.gd:138 count

## src/art/weapon_trail.gd (106 lines) — A swoosh behind a swinging weapon or tool (only looks). Round 2 (owner, Nov 18: "juicy sword swipes", the 5 st
- src/art/weapon_trail.gd:1 WeaponTrail
- src/art/weapon_trail.gd:27 follow
- src/art/weapon_trail.gd:44 _tool_length
- src/art/weapon_trail.gd:54 _ready
- src/art/weapon_trail.gd:61 _process
- src/art/weapon_trail.gd:93 _curve

## src/build/blueprint.gd (215 lines) — A saved building (world doc section 7). Saved as JSON text so friends can share them.
- src/build/blueprint.gd:1 Blueprint
- src/build/blueprint.gd:23 capture
- src/build/blueprint.gd:51 cost
- src/build/blueprint.gd:63 world_pieces
- src/build/blueprint.gd:72 carve_cells
- src/build/blueprint.gd:91 ground_cells
- src/build/blueprint.gd:105 to_json
- src/build/blueprint.gd:118 from_json
- src/build/blueprint.gd:177 _fail
- src/build/blueprint.gd:182 _rle
- src/build/blueprint.gd:197 _unrle
- src/build/blueprint.gd:210 _checksum

## src/build/blueprint_library.gd (4972 lines) — The ready-made blueprints that come with the game (building polish spec §7). Built here in
- src/build/blueprint_library.gd:1 BlueprintLibrary
- src/build/blueprint_library.gd:67 list
- src/build/blueprint_library.gd:74 make
- src/build/blueprint_library.gd:157 _delvers_hut
- src/build/blueprint_library.gd:236 _homestead
- src/build/blueprint_library.gd:286 _stone_hall
- src/build/blueprint_library.gd:331 _forge
- src/build/blueprint_library.gd:365 _watchtower
- src/build/blueprint_library.gd:430 _dir
- src/build/blueprint_library.gd:435 _rot
- src/build/blueprint_library.gd:440 _ring_layer
- src/build/blueprint_library.gd:452 _ring_edges
- src/build/blueprint_library.gd:461 _ring_pillars
- src/build/blueprint_library.gd:473 _ring_stairs
- src/build/blueprint_library.gd:480 _ring_rails
- src/build/blueprint_library.gd:490 _hex_layer
- src/build/blueprint_library.gd:496 _hex_edges
- src/build/blueprint_library.gd:504 _hex_pillars
- src/build/blueprint_library.gd:510 _hex_ladder
- src/build/blueprint_library.gd:515 _hex_bands
- src/build/blueprint_library.gd:525 _big_ring_layer
- src/build/blueprint_library.gd:547 _tri_fan
- src/build/blueprint_library.gd:557 _big_ring_edges
- src/build/blueprint_library.gd:567 _big_ring_corners
- src/build/blueprint_library.gd:576 _big_ring_stairs
- src/build/blueprint_library.gd:583 _big_ring_rails
- src/build/blueprint_library.gd:591 _stone_watchtower
- src/build/blueprint_library.gd:627 _lantern_spire
- src/build/blueprint_library.gd:681 _stone_outpost
- src/build/blueprint_library.gd:824 _outpost_part
- src/build/blueprint_library.gd:837 _outpost_line_up
- src/build/blueprint_library.gd:857 _round_tower
- src/build/blueprint_library.gd:879 _sq_tower
- src/build/blueprint_library.gd:934 _hall
- src/build/blueprint_library.gd:988 _brewhall
- src/build/blueprint_library.gd:1098 _brew_chimney_level
- src/build/blueprint_library.gd:1107 _brewhall_chimney_stays_brick
- src/build/blueprint_library.gd:1135 _old_kiln
- src/build/blueprint_library.gd:1233 _kiln_stays_brick
- src/build/blueprint_library.gd:1270 _twin_gate
- src/build/blueprint_library.gd:1295 _twin_trims
- src/build/blueprint_library.gd:1363 _tp
- src/build/blueprint_library.gd:1368 _twin_tower
- src/build/blueprint_library.gd:1446 _twin_wall
- src/build/blueprint_library.gd:1468 _twin_ring_stage
- src/build/blueprint_library.gd:1502 _twin_gatehouse
- src/build/blueprint_library.gd:1549 _twin_yard
- src/build/blueprint_library.gd:1560 _twin_barracks
- src/build/blueprint_library.gd:1676 _hearth_manor
- src/build/blueprint_library.gd:1892 _cliff_watch
- src/build/blueprint_library.gd:2052 _round_tower_test
- src/build/blueprint_library.gd:2138 _prow_tall_stairs
- src/build/blueprint_library.gd:2146 _stacked_stairs
- src/build/blueprint_library.gd:2163 prow_rock_top
- src/build/blueprint_library.gd:2169 _prow_hall
- src/build/blueprint_library.gd:2407 _air_only_round_pieces
- src/build/blueprint_library.gd:2433 _prow_tower
- src/build/blueprint_library.gd:2476 smelt_rock_top
- src/build/blueprint_library.gd:2480 _smeltery
- src/build/blueprint_library.gd:2860 brick_rock_top
- src/build/blueprint_library.gd:2868 brick_keeps_rock
- src/build/blueprint_library.gd:2882 _brick_ground
- src/build/blueprint_library.gd:2896 _brickcrown
- src/build/blueprint_library.gd:3227 mine_rock
- src/build/blueprint_library.gd:3231 _mine_rock
- src/build/blueprint_library.gd:3242 _mine_ground
- src/build/blueprint_library.gd:3259 _minehead
- src/build/blueprint_library.gd:3277 _mine_terrace
- src/build/blueprint_library.gd:3291 _mine_engine_house
- src/build/blueprint_library.gd:3340 _mine_roof
- src/build/blueprint_library.gd:3357 _mine_boiler_and_stack
- src/build/blueprint_library.gd:3395 _mine_headframe
- src/build/blueprint_library.gd:3513 _mine_trestle
- src/build/blueprint_library.gd:3542 _mine_ore_shed
- src/build/blueprint_library.gd:3605 _mine_shaft
- src/build/blueprint_library.gd:3617 _mine_dig
- src/build/blueprint_library.gd:3645 cliff_rock
- src/build/blueprint_library.gd:3649 _cliff_rock
- src/build/blueprint_library.gd:3662 _cliff_ground
- src/build/blueprint_library.gd:3672 _cliff_galleries
- src/build/blueprint_library.gd:3688 _cg_roof
- src/build/blueprint_library.gd:3704 _cg_hall
- src/build/blueprint_library.gd:3782 _cg_bridge
- src/build/blueprint_library.gd:3798 _cg_ledge_house
- src/build/blueprint_library.gd:3846 _cg_cliff_stairs
- src/build/blueprint_library.gd:3883 _cg_tower
- src/build/blueprint_library.gd:3975 _cg_shed
- src/build/blueprint_library.gd:4012 sink_rock
- src/build/blueprint_library.gd:4018 _sink_ground
- src/build/blueprint_library.gd:4030 _sinkhole_ring
- src/build/blueprint_library.gd:4046 _sr_roof
- src/build/blueprint_library.gd:4067 _sr_tower
- src/build/blueprint_library.gd:4108 _sr_keep_and_crown
- src/build/blueprint_library.gd:4203 _sr_gatehouse
- src/build/blueprint_library.gd:4277 _sr_ledge_house
- src/build/blueprint_library.gd:4326 _sr_pit_stairs
- src/build/blueprint_library.gd:4342 _sr_high_bridge_and_winch_house
- src/build/blueprint_library.gd:4411 pillar_rock
- src/build/blueprint_library.gd:4421 ps_column
- src/build/blueprint_library.gd:4429 _ps_ground
- src/build/blueprint_library.gd:4443 _pillar_spiral
- src/build/blueprint_library.gd:4460 _ps_p
- src/build/blueprint_library.gd:4470 _ps_add
- src/build/blueprint_library.gd:4475 _ps_wall_a
- src/build/blueprint_library.gd:4479 _ps_wall_b
- src/build/blueprint_library.gd:4484 _ps_on_wall_a
- src/build/blueprint_library.gd:4489 _ps_on_wall_b
- src/build/blueprint_library.gd:4495 _ps_roof
- src/build/blueprint_library.gd:4518 _ps_ring_hall
- src/build/blueprint_library.gd:4567 _ps_storey
- src/build/blueprint_library.gd:4591 _ps_house
- src/build/blueprint_library.gd:4619 _ps_houses
- src/build/blueprint_library.gd:4671 _ps_spiral
- src/build/blueprint_library.gd:4694 _ps_bridge_and_kiln
- src/build/blueprint_library.gd:4754 _ps_shrine
- src/build/blueprint_library.gd:4785 bracket_on_glass
- src/build/blueprint_library.gd:4799 _brackets_off_windows
- src/build/blueprint_library.gd:4835 _smelt_top_stays_brick
- src/build/blueprint_library.gd:4846 _start
- src/build/blueprint_library.gd:4857 _prow_keep_top_stays_stone
- src/build/blueprint_library.gd:4881 _brick_chimney_stays_brick
- src/build/blueprint_library.gd:4890 _to_wood
- src/build/blueprint_library.gd:4903 _stairs_on_the_floor
- src/build/blueprint_library.gd:4937 _key
- src/build/blueprint_library.gd:4941 _add
- src/build/blueprint_library.gd:4946 _floors
- src/build/blueprint_library.gd:4953 _wall_x
- src/build/blueprint_library.gd:4958 _wall_z
- src/build/blueprint_library.gd:4964 _on_wall_z
- src/build/blueprint_library.gd:4970 _on_wall_x

## src/build/build_mode.gd (481 lines) — Build mode: active while the Build Hammer is in your hand.
- src/build/build_mode.gd:1 BuildMode
- src/build/build_mode.gd:30 _ready
- src/build/build_mode.gd:39 active
- src/build/build_mode.gd:49 choose
- src/build/build_mode.gd:64 next_piece
- src/build/build_mode.gd:82 start_blueprint
- src/build/build_mode.gd:114 stop_blueprint
- src/build/build_mode.gd:135 warning_tint
- src/build/build_mode.gd:139 _update_tints
- src/build/build_mode.gd:200 _update_work
- src/build/build_mode.gd:223 turn
- src/build/build_mode.gd:229 _step
- src/build/build_mode.gd:235 _turn_unit
- src/build/build_mode.gd:245 held_steps
- src/build/build_mode.gd:250 _keep_turning
- src/build/build_mode.gd:271 _show_fill
- src/build/build_mode.gd:298 level_text
- src/build/build_mode.gd:307 _process
- src/build/build_mode.gd:379 recheck
- src/build/build_mode.gd:396 _unhandled_input
- src/build/build_mode.gd:466 _save_blueprint

## src/build/builder.gd (2140 lines) — Builder: everything that's been built, and every cave-in. A helper of the GameAuthority,
- src/build/builder.gd:1 Builder
- src/build/builder.gd:50 _prof
- src/build/builder.gd:63 _ready
- src/build/builder.gd:72 ask_place
- src/build/builder.gd:80 ask_remove
- src/build/builder.gd:90 ask_door
- src/build/builder.gd:98 _rpc_door
- src/build/builder.gd:104 _rpc_place
- src/build/builder.gd:110 _rpc_remove
- src/build/builder.gd:119 _ev_message
- src/build/builder.gd:127 problem
- src/build/builder.gd:176 _level_ground
- src/build/builder.gd:195 request_place
- src/build/builder.gd:224 pickup_seconds_left
- src/build/builder.gd:233 request_remove
- src/build/builder.gd:261 request_door
- src/build/builder.gd:293 _flip_gate_leaves
- src/build/builder.gd:307 _find_gate_partner
- src/build/builder.gd:326 ladder_at
- src/build/builder.gd:339 chest_spot
- src/build/builder.gd:360 free_build
- src/build/builder.gd:364 station_problem
- src/build/builder.gd:388 _ev_add_piece
- src/build/builder.gd:455 finish_batch
- src/build/builder.gd:476 touch_up_later
- src/build/builder.gd:505 end_batch
- src/build/builder.gd:518 _ev_remove_piece
- src/build/builder.gd:552 _ev_door
- src/build/builder.gd:562 _ev_warn
- src/build/builder.gd:568 _ev_cave_in
- src/build/builder.gd:574 _apply_pending_falls
- src/build/builder.gd:591 queue_check
- src/build/builder.gd:599 reanchor_near
- src/build/builder.gd:615 reanchor_near_many
- src/build/builder.gd:640 _process
- src/build/builder.gd:690 _exit_tree
- src/build/builder.gd:696 _start_check
- src/build/builder.gd:707 _check_job
- src/build/builder.gd:722 _run_check
- src/build/builder.gd:731 _warn_falls
- src/build/builder.gd:738 support_points
- src/build/builder.gd:751 _after_fall
- src/build/builder.gd:767 _queue_shaky
- src/build/builder.gd:780 _ev_shake
- src/build/builder.gd:791 _ev_collapse
- src/build/builder.gd:800 _add_rubble
- src/build/builder.gd:810 _ev_add_rubble
- src/build/builder.gd:815 _landing_for
- src/build/builder.gd:829 ask_hit_rubble
- src/build/builder.gd:837 _rpc_hit_rubble
- src/build/builder.gd:843 request_hit_rubble
- src/build/builder.gd:864 _ev_rubble_hit
- src/build/builder.gd:871 _ev_remove_rubble
- src/build/builder.gd:881 _rubble
- src/build/builder.gd:920 rock_mesh
- src/build/builder.gd:949 _bounds
- src/build/builder.gd:957 site_status
- src/build/builder.gd:964 ask_dev_fill
- src/build/builder.gd:972 _rpc_dev_fill
- src/build/builder.gd:979 request_dev_fill
- src/build/builder.gd:1001 ask_place_blueprint
- src/build/builder.gd:1009 _rpc_place_blueprint
- src/build/builder.gd:1016 request_place_blueprint
- src/build/builder.gd:1043 _ev_site
- src/build/builder.gd:1092 _ev_site_piece
- src/build/builder.gd:1104 _plan_step
- src/build/builder.gd:1112 _ev_site_status
- src/build/builder.gd:1118 _ev_site_done
- src/build/builder.gd:1126 work_site_for
- src/build/builder.gd:1141 site_progress
- src/build/builder.gd:1153 _someone_building
- src/build/builder.gd:1162 _tick_sites
- src/build/builder.gd:1190 _rush
- src/build/builder.gd:1206 _site_mark
- src/build/builder.gd:1215 _carve_step
- src/build/builder.gd:1252 _fill_step
- src/build/builder.gd:1279 site_steps
- src/build/builder.gd:1299 plan_cost
- src/build/builder.gd:1307 ruin_share_costs
- src/build/builder.gd:1323 still_needed
- src/build/builder.gd:1336 missing_for
- src/build/builder.gd:1351 _list_text
- src/build/builder.gd:1358 _build_step
- src/build/builder.gd:1457 _in_the_way
- src/build/builder.gd:1489 _refresh_site_cache
- src/build/builder.gd:1515 _rock_in_the_way
- src/build/builder.gd:1525 _rock_changed
- src/build/builder.gd:1536 _identical_exists
- src/build/builder.gd:1574 _under_flight
- src/build/builder.gd:1580 _in_plan
- src/build/builder.gd:1588 _ruin_reach
- src/build/builder.gd:1593 ruin_keeps_worn
- src/build/builder.gd:1599 _plan_keeps_worn
- src/build/builder.gd:1608 ruin_intro
- src/build/builder.gd:1618 ruin_hard
- src/build/builder.gd:1623 ruin_choices
- src/build/builder.gd:1640 ruin_needs
- src/build/builder.gd:1660 ruin_picture
- src/build/builder.gd:1680 _ruin_broken_at
- src/build/builder.gd:1689 ruin_chest_changed
- src/build/builder.gd:1724 _ruin_ground
- src/build/builder.gd:1734 _ruin_slot_whole
- src/build/builder.gd:1747 _ruin_same_here
- src/build/builder.gd:1762 _worn_to_go
- src/build/builder.gd:1785 _ruin_step
- src/build/builder.gd:1873 _ruin_dig_rock
- src/build/builder.gd:1886 _finish_ruin
- src/build/builder.gd:1923 _set_status
- src/build/builder.gd:1930 snapshot
- src/build/builder.gd:1946 load_snapshot
- src/build/builder.gd:1973 _spill_furniture
- src/build/builder.gd:1986 _clear_of_spiral
- src/build/builder.gd:1999 _recap_spirals
- src/build/builder.gd:2010 _relip_stairs
- src/build/builder.gd:2015 _relip_one
- src/build/builder.gd:2035 _affects_gaps
- src/build/builder.gd:2041 _stacks
- src/build/builder.gd:2047 _refill_gaps
- src/build/builder.gd:2052 _refill_one
- src/build/builder.gd:2062 gap_fill_for
- src/build/builder.gd:2094 seams_for
- src/build/builder.gd:2121 _floor_fills
- src/build/builder.gd:2135 _spiral_at

## src/build/cave_ins.gd (150 lines) — Decides which rock falls after a dig (world doc section 6). Works on a copy of the voxels
- src/build/cave_ins.gd:1 CaveIns
- src/build/cave_ins.gd:23 box_for
- src/build/cave_ins.gd:32 find_falls
- src/build/cave_ins.gd:92 _fill
- src/build/cave_ins.gd:124 _rock_count_5x5
- src/build/cave_ins.gd:134 _rock
- src/build/cave_ins.gd:138 _inside
- src/build/cave_ins.gd:142 _idx
- src/build/cave_ins.gd:146 _to_world

## src/build/piece_mesh.gd (1179 lines) — The shapes of building pieces (building polish spec §6). Each (piece, material) shape is built
- src/build/piece_mesh.gd:1 PieceMesh
- src/build/piece_mesh.gd:20 style_of
- src/build/piece_mesh.gd:32 visual
- src/build/piece_mesh.gd:40 solid
- src/build/piece_mesh.gd:46 _make
- src/build/piece_mesh.gd:106 _plain_piece
- src/build/piece_mesh.gd:141 _wall_with_hole
- src/build/piece_mesh.gd:161 _steps
- src/build/piece_mesh.gd:170 _open_steps
- src/build/piece_mesh.gd:188 _ramp
- src/build/piece_mesh.gd:201 _roof
- src/build/piece_mesh.gd:209 _ridge
- src/build/piece_mesh.gd:218 _roof_outer
- src/build/piece_mesh.gd:234 _roof_spire
- src/build/piece_mesh.gd:248 _head_wheel
- src/build/piece_mesh.gd:263 _roof_inner
- src/build/piece_mesh.gd:281 _gable
- src/build/piece_mesh.gd:293 _arch
- src/build/piece_mesh.gd:305 _arch_doorway
- src/build/piece_mesh.gd:309 _round_hole
- src/build/piece_mesh.gd:329 _round_top
- src/build/piece_mesh.gd:347 _column
- src/build/piece_mesh.gd:361 _column_part
- src/build/piece_mesh.gd:379 _table
- src/build/piece_mesh.gd:391 _chair
- src/build/piece_mesh.gd:404 _shelf
- src/build/piece_mesh.gd:416 _barrel
- src/build/piece_mesh.gd:426 _crate
- src/build/piece_mesh.gd:441 _banner
- src/build/piece_mesh.gd:449 _plaque
- src/build/piece_mesh.gd:454 _wall_shield
- src/build/piece_mesh.gd:465 _wall_sconce
- src/build/piece_mesh.gd:471 _weapon_rack
- src/build/piece_mesh.gd:484 _brace
- src/build/piece_mesh.gd:491 _ladder
- src/build/piece_mesh.gd:499 _railing
- src/build/piece_mesh.gd:508 _stair_railing
- src/build/piece_mesh.gd:524 _square_exit
- src/build/piece_mesh.gd:555 stair_underside
- src/build/piece_mesh.gd:584 _corner_steps
- src/build/piece_mesh.gd:602 _sq
- src/build/piece_mesh.gd:609 spiral_tread
- src/build/piece_mesh.gd:624 spiral_slope_y
- src/build/piece_mesh.gd:631 spiral_rail_parts
- src/build/piece_mesh.gd:645 _panel
- src/build/piece_mesh.gd:658 _spiral_steps
- src/build/piece_mesh.gd:676 spiral_slope_faces
- src/build/piece_mesh.gd:702 _floor_hatch
- src/build/piece_mesh.gd:723 _roof_cap
- src/build/piece_mesh.gd:736 _flat_roof
- src/build/piece_mesh.gd:742 _battlement
- src/build/piece_mesh.gd:752 _bartizan
- src/build/piece_mesh.gd:769 _battlement_corner
- src/build/piece_mesh.gd:776 _tri
- src/build/piece_mesh.gd:792 _circle_half
- src/build/piece_mesh.gd:801 _circle_hole
- src/build/piece_mesh.gd:819 _circle_door
- src/build/piece_mesh.gd:834 _door
- src/build/piece_mesh.gd:850 _triangle
- src/build/piece_mesh.gd:860 _diagonal
- src/build/piece_mesh.gd:877 _slab
- src/build/piece_mesh.gd:895 _wood
- src/build/piece_mesh.gd:924 _blocks
- src/build/piece_mesh.gd:963 _plates
- src/build/piece_mesh.gd:990 _axis
- src/build/piece_mesh.gd:995 _shingles
- src/build/piece_mesh.gd:1016 _push
- src/build/piece_mesh.gd:1021 _pop
- src/build/piece_mesh.gd:1025 _box
- src/build/piece_mesh.gd:1039 _prism_x
- src/build/piece_mesh.gd:1049 _prism_z
- src/build/piece_mesh.gd:1059 _prism_y
- src/build/piece_mesh.gd:1068 _prism_sides
- src/build/piece_mesh.gd:1083 _cyl
- src/build/piece_mesh.gd:1095 _face
- src/build/piece_mesh.gd:1120 islands
- src/build/piece_mesh.gd:1128 islands_of
- src/build/piece_mesh.gd:1175 _root

## src/build/piece_node.gd (931 lines) — One built piece in the world: its look and its solid shape.
- src/build/piece_node.gd:1 PieceNode
- src/build/piece_node.gd:20 _ready
- src/build/piece_node.gd:51 set_shaking
- src/build/piece_node.gd:58 _process
- src/build/piece_node.gd:68 set_tint
- src/build/piece_node.gd:92 set_open
- src/build/piece_node.gd:104 _apply_swing
- src/build/piece_node.gd:122 set_look_flipped
- src/build/piece_node.gd:142 mirrored_z
- src/build/piece_node.gd:189 set_ghost_ok
- src/build/piece_node.gd:196 set_ghost_plan
- src/build/piece_node.gd:208 set_legs
- src/build/piece_node.gd:265 hide_when_far
- src/build/piece_node.gd:271 _part_mesh
- src/build/piece_node.gd:284 rebuild
- src/build/piece_node.gd:299 set_capped
- src/build/piece_node.gd:306 stacked_mesh
- src/build/piece_node.gd:333 start_loading
- src/build/piece_node.gd:347 model_key
- src/build/piece_node.gd:352 start_checking
- src/build/piece_node.gd:373 check_done
- src/build/piece_node.gd:379 _island_result
- src/build/piece_node.gd:390 warm_up
- src/build/piece_node.gd:403 forged_mesh
- src/build/piece_node.gd:445 clear_glass
- src/build/piece_node.gd:462 floating_parts
- src/build/piece_node.gd:466 _floating_of
- src/build/piece_node.gd:476 model_misfit
- src/build/piece_node.gd:493 _build
- src/build/piece_node.gd:557 set_gap_fill
- src/build/piece_node.gd:561 set_fills
- src/build/piece_node.gd:574 _beam_in
- src/build/piece_node.gd:588 _backing_in
- src/build/piece_node.gd:603 _add_fills
- src/build/piece_node.gd:630 _decor_extras
- src/build/piece_node.gd:671 _cloth
- src/build/piece_node.gd:683 _box
- src/build/piece_node.gd:710 _model_slices
- src/build/piece_node.gd:723 slice_tops
- src/build/piece_node.gd:749 _top_in_slab
- src/build/piece_node.gd:762 _ramp_shape
- src/build/piece_node.gd:844 corner_slope
- src/build/piece_node.gd:879 stairs_slope
- src/build/piece_node.gd:902 set_lip
- src/build/piece_node.gd:911 _mat

## src/build/pieces.gd (1233 lines) — The building catalog (world doc section 5 + the building polish spec, Nov 14 2026).
- src/build/pieces.gd:1 Pieces
- src/build/pieces.gd:543 look_at
- src/build/pieces.gd:553 station_for
- src/build/pieces.gd:567 needed_level
- src/build/pieces.gd:589 cost
- src/build/pieces.gd:615 allowed
- src/build/pieces.gd:625 hp
- src/build/pieces.gd:642 steps_of
- src/build/pieces.gd:647 fives_of
- src/build/pieces.gd:654 rot_from_fives
- src/build/pieces.gd:660 turns_freely
- src/build/pieces.gd:666 rot_from_steps
- src/build/pieces.gd:671 yaw_of
- src/build/pieces.gd:677 valid_rot
- src/build/pieces.gd:681 add_rot
- src/build/pieces.gd:689 is_tri
- src/build/pieces.gd:694 on_square_grid
- src/build/pieces.gd:699 turned_size
- src/build/pieces.gd:705 outline
- src/build/pieces.gd:718 footprint
- src/build/pieces.gd:727 box
- src/build/pieces.gd:741 edges
- src/build/pieces.gd:761 outlines_overlap
- src/build/pieces.gd:784 _yaw_toward
- src/build/pieces.gd:788 _steps_for
- src/build/pieces.gd:802 snap
- src/build/pieces.gd:893 grid_offset
- src/build/pieces.gd:916 snap_stairs_on_stairs
- src/build/pieces.gd:936 _snap_spiral
- src/build/pieces.gd:964 _snap_to_edges
- src/build/pieces.gd:1018 _snap_tri_free
- src/build/pieces.gd:1036 _on_grid
- src/build/pieces.gd:1058 check_points
- src/build/pieces.gd:1089 rock_problem
- src/build/pieces.gd:1102 _where_rock
- src/build/pieces.gd:1121 levels_ground
- src/build/pieces.gd:1127 level_plan
- src/build/pieces.gd:1153 ground_height
- src/build/pieces.gd:1164 levelled_sdf
- src/build/pieces.gd:1193 leg_spots
- src/build/pieces.gd:1198 leg_drops
- src/build/pieces.gd:1215 touches_rock

## src/build/rubble.gd (57 lines) — A building piece that fell down (owner, Nov 15, F90): it tumbles to where the host says it lands,
- src/build/rubble.gd:1 Rubble
- src/build/rubble.gd:17 setup
- src/build/rubble.gd:45 landing

## src/build/structure.gd (557 lines) — Everything that's been built, and how steady each piece is (world doc 5.6).
- src/build/structure.gd:1 Structure
- src/build/structure.gd:22 add
- src/build/structure.gd:45 _join_neighbors
- src/build/structure.gd:55 _leave_neighbors
- src/build/structure.gd:62 _cells_of
- src/build/structure.gd:75 near
- src/build/structure.gd:86 _unindex
- src/build/structure.gd:93 is_foundation
- src/build/structure.gd:98 strength_color
- src/build/structure.gd:108 remove
- src/build/structure.gd:124 remove_settled
- src/build/structure.gd:185 _note
- src/build/structure.gd:192 changed_since
- src/build/structure.gd:204 box_of
- src/build/structure.gd:214 overlaps
- src/build/structure.gd:237 _overlap_outline
- src/build/structure.gd:261 overlapping
- src/build/structure.gd:282 _y_range
- src/build/structure.gd:289 _touching
- src/build/structure.gd:300 fits_under_stairs
- src/build/structure.gd:333 halves_fit
- src/build/structure.gd:342 fits_inside
- src/build/structure.gd:347 _shrunk
- src/build/structure.gd:352 neighbors
- src/build/structure.gd:369 preview_stability
- src/build/structure.gd:383 recompute
- src/build/structure.gd:411 settle_added
- src/build/structure.gd:439 settle_many
- src/build/structure.gd:448 settle_start
- src/build/structure.gd:453 settle_step
- src/build/structure.gd:492 _loss
- src/build/structure.gd:500 to_data
- src/build/structure.gd:509 _Heap

## src/combat/ability_fx.gd (66 lines) — Looks only (every computer plays them from GameAuthority._ev_ability; the host does the healing and resisting)
- src/combat/ability_fx.gd:1 AbilityFx
- src/combat/ability_fx.gd:12 throw_flask
- src/combat/ability_fx.gd:30 plant_banner
- src/combat/ability_fx.gd:45 _ring

## src/combat/ailment_looks.gd (536 lines) — F461 (owner OK'd Dec 4): you can SEE poison, fire and frost on a creature or another dwarf.
- src/combat/ailment_looks.gd:1 AilmentLooks
- src/combat/ailment_looks.gd:24 looks_of
- src/combat/ailment_looks.gd:37 apply
- src/combat/ailment_looks.gd:52 clean
- src/combat/ailment_looks.gd:61 _ready
- src/combat/ailment_looks.gd:66 show_looks
- src/combat/ailment_looks.gd:78 _set_part
- src/combat/ailment_looks.gd:89 _process
- src/combat/ailment_looks.gd:124 _make_burn
- src/combat/ailment_looks.gd:156 _make_frost
- src/combat/ailment_looks.gd:231 _icicle
- src/combat/ailment_looks.gd:243 _make_burn_on
- src/combat/ailment_looks.gd:284 _pose_built
- src/combat/ailment_looks.gd:294 _skeleton
- src/combat/ailment_looks.gd:305 _make_poison
- src/combat/ailment_looks.gd:343 _model
- src/combat/ailment_looks.gd:350 _meshes
- src/combat/ailment_looks.gd:363 _update_tint
- src/combat/ailment_looks.gd:390 _take_tint_off
- src/combat/ailment_looks.gd:398 _exit_tree
- src/combat/ailment_looks.gd:405 _measure
- src/combat/ailment_looks.gd:427 _k
- src/combat/ailment_looks.gd:431 _particles
- src/combat/ailment_looks.gd:444 _blob
- src/combat/ailment_looks.gd:461 _bubble_tex
- src/combat/ailment_looks.gd:480 _icicle_mesh
- src/combat/ailment_looks.gd:516 _tri
- src/combat/ailment_looks.gd:525 _ice_mat

## src/combat/chain_warden.gd (120 lines) — The Chain Warden (F1305, owner Dec 8; concept assets/concepts/creatures/new_enemies/chain_warden_v2.png): an u
- src/combat/chain_warden.gd:1 ChainWarden
- src/combat/chain_warden.gd:23 build_model
- src/combat/chain_warden.gd:33 _init
- src/combat/chain_warden.gd:41 _dress
- src/combat/chain_warden.gd:98 _tint
- src/combat/chain_warden.gd:112 _ember

## src/combat/chain_warden_rig.gd (174 lines) — The Chain Warden's looks in a fight (F1305): played on every computer from the host's orders (Monster.show_tel
- src/combat/chain_warden_rig.gd:1 ChainWardenRig
- src/combat/chain_warden_rig.gd:33 make_warden
- src/combat/chain_warden_rig.gd:49 attack
- src/combat/chain_warden_rig.gd:66 _punch
- src/combat/chain_warden_rig.gd:79 _combo
- src/combat/chain_warden_rig.gd:100 _throw
- src/combat/chain_warden_rig.gd:115 _later
- src/combat/chain_warden_rig.gd:125 stumble
- src/combat/chain_warden_rig.gd:149 off_balance
- src/combat/chain_warden_rig.gd:153 knock_down
- src/combat/chain_warden_rig.gd:158 die
- src/combat/chain_warden_rig.gd:165 step

## src/combat/combat.gd (268 lines) — Fighting rules (docs/design/combat-and-monsters.md sections 1-3).
- src/combat/combat.gd:1 Combat
- src/combat/combat.gd:101 combo_hits
- src/combat/combat.gd:107 has_heavy
- src/combat/combat.gd:112 is_finisher
- src/combat/combat.gd:119 effect
- src/combat/combat.gd:127 damage
- src/combat/combat.gd:146 situation
- src/combat/combat.gd:160 boost_block
- src/combat/combat.gd:165 shot_damage
- src/combat/combat.gd:181 range_falloff
- src/combat/combat.gd:187 stun_value
- src/combat/combat.gd:208 defend
- src/combat/combat.gd:223 weapon_of
- src/combat/combat.gd:245 type_text
- src/combat/combat.gd:254 damage_text

## src/combat/creature_rig.gd (436 lines) — Creatures that move by a skeleton (the KayKit miners of Lampwick Drift and Old Pell's Diggings, Nov 20).
- src/combat/creature_rig.gd:1 CreatureRig
- src/combat/creature_rig.gd:56 find
- src/combat/creature_rig.gd:97 hold_shield
- src/combat/creature_rig.gd:109 flat_spin
- src/combat/creature_rig.gd:119 lower_shield
- src/combat/creature_rig.gd:125 shield_lowered
- src/combat/creature_rig.gd:130 lie
- src/combat/creature_rig.gd:136 rise
- src/combat/creature_rig.gd:146 rise_time
- src/combat/creature_rig.gd:154 attack
- src/combat/creature_rig.gd:199 glint_wait
- src/combat/creature_rig.gd:208 tool_tips
- src/combat/creature_rig.gd:250 lead_tip
- src/combat/creature_rig.gd:261 _glint_later
- src/combat/creature_rig.gd:287 _swing_trail
- src/combat/creature_rig.gd:307 hit
- src/combat/creature_rig.gd:322 die
- src/combat/creature_rig.gd:332 stands_dazed
- src/combat/creature_rig.gd:337 daze
- src/combat/creature_rig.gd:352 undaze
- src/combat/creature_rig.gd:364 knock_down
- src/combat/creature_rig.gd:380 get_up
- src/combat/creature_rig.gd:393 step

## src/combat/critter_moves.gd (71 lines) — F1182 (Claude noticed Dec 7, owner said yes): the bug creatures' own attack and hurt moves, made with their le
- src/combat/critter_moves.gd:1 CritterMoves
- src/combat/critter_moves.gd:13 has_moves
- src/combat/critter_moves.gd:18 flaps
- src/combat/critter_moves.gd:23 pose

## src/combat/dwarf_fight.gd (744 lines) — The dwarf's fighting controls (combat doc 1.5), used while a weapon or shield is in hand:
- src/combat/dwarf_fight.gd:1 DwarfFight
- src/combat/dwarf_fight.gd:56 item
- src/combat/dwarf_fight.gd:62 weapon_mode
- src/combat/dwarf_fight.gd:66 weapon
- src/combat/dwarf_fight.gd:70 tier
- src/combat/dwarf_fight.gd:77 has_shield
- src/combat/dwarf_fight.gd:97 shield_item
- src/combat/dwarf_fight.gd:118 off_hand_free
- src/combat/dwarf_fight.gd:123 shield_blocked_by_lantern
- src/combat/dwarf_fight.gd:137 shield_tier
- src/combat/dwarf_fight.gd:147 is_crossbow
- src/combat/dwarf_fight.gd:151 aiming
- src/combat/dwarf_fight.gd:156 block_action
- src/combat/dwarf_fight.gd:164 tool_blocks
- src/combat/dwarf_fight.gd:168 is_blocking
- src/combat/dwarf_fight.gd:173 dodging
- src/combat/dwarf_fight.gd:178 blinking
- src/combat/dwarf_fight.gd:184 dodge_dir
- src/combat/dwarf_fight.gd:188 invulnerable
- src/combat/dwarf_fight.gd:195 defense_state
- src/combat/dwarf_fight.gd:218 take_stun
- src/combat/dwarf_fight.gd:223 _start_stun
- src/combat/dwarf_fight.gd:238 stun_tap
- src/combat/dwarf_fight.gd:245 is_stunned
- src/combat/dwarf_fight.gd:249 _stun_sync
- src/combat/dwarf_fight.gd:263 _stun_step
- src/combat/dwarf_fight.gd:286 guard_break
- src/combat/dwarf_fight.gd:294 knock_down
- src/combat/dwarf_fight.gd:307 got_parry
- src/combat/dwarf_fight.gd:317 step
- src/combat/dwarf_fight.gd:393 has_heavy
- src/combat/dwarf_fight.gd:397 weapon_has_heavy
- src/combat/dwarf_fight.gd:403 _shield_bash
- src/combat/dwarf_fight.gd:421 dodge_velocity
- src/combat/dwarf_fight.gd:430 dodge_expected_duration
- src/combat/dwarf_fight.gd:443 _attack
- src/combat/dwarf_fight.gd:481 swing_yaw
- src/combat/dwarf_fight.gd:486 _lock_targets
- src/combat/dwarf_fight.gd:503 soft_lock_yaw
- src/combat/dwarf_fight.gd:525 _impact
- src/combat/dwarf_fight.gd:609 _crossbow_step
- src/combat/dwarf_fight.gd:634 start_reload
- src/combat/dwarf_fight.gd:654 _bolt_wheel_step
- src/combat/dwarf_fight.gd:678 bolt_choices
- src/combat/dwarf_fight.gd:690 bolt
- src/combat/dwarf_fight.gd:701 _shoot
- src/combat/dwarf_fight.gd:742 _ps

## src/combat/enemy_bar.gd (151 lines) — The little health bar over a creature's head (owner, Dec 2, F1111: the flat red strip looked "Roblox": "more e
- src/combat/enemy_bar.gd:1 EnemyBar
- src/combat/enemy_bar.gd:22 _init
- src/combat/enemy_bar.gd:37 set_fill
- src/combat/enemy_bar.gd:50 set_leader
- src/combat/enemy_bar.gd:54 _process
- src/combat/enemy_bar.gd:65 _push
- src/combat/enemy_bar.gd:70 shader

## src/combat/fair_reach.gd (43 lines) — F789 fair hitboxes (owner, Dec 4: "dwarf +40 cm, enemies -15 cm"): a blow lands by how far its weapon LOOKS li
- src/combat/fair_reach.gd:1 FairReach
- src/combat/fair_reach.gd:15 dwarf_reach
- src/combat/fair_reach.gd:23 body
- src/combat/fair_reach.gd:31 enemy_reach
- src/combat/fair_reach.gd:40 enemy_start

## src/combat/fair_reach_table.gd (107 lines) — Written by tools/reach_measure.gd (write=1), F789: how far each blow's hit box really gets in front of
- src/combat/fair_reach_table.gd:1 FairReachTable

## src/combat/gems.gd (246 lines) — Gems (owner's plan, Nov 20: docs/design/gems.md). Socketed at a Gem Bench into weapons, shields, tools
- src/combat/gems.gd:1 Gems
- src/combat/gems.gd:80 item_id
- src/combat/gems.gd:85 base_of
- src/combat/gems.gd:91 level_of
- src/combat/gems.gd:95 with_level
- src/combat/gems.gd:100 gem_of
- src/combat/gems.gd:108 full_name
- src/combat/gems.gd:116 slot_kind
- src/combat/gems.gd:129 socket_count
- src/combat/gems.gd:138 epic_socket_count
- src/combat/gems.gd:144 can_socket
- src/combat/gems.gd:157 effect
- src/combat/gems.gd:168 bonus
- src/combat/gems.gd:184 armor_bonus
- src/combat/gems.gd:196 describe
- src/combat/gems.gd:213 dungeon_key
- src/combat/gems.gd:221 dungeon_gems
- src/combat/gems.gd:226 end_chest_gem
- src/combat/gems.gd:234 roll
- src/combat/gems.gd:240 shield_slot

## src/combat/ghost.gd (768 lines) — The dungeon ghosts of the medium dungeons (#5-#8, Claude, Nov 22, 2026; owner: "the ghost uses the dwarf's ske
- src/combat/ghost.gd:1 Ghost
- src/combat/ghost.gd:41 build_model
- src/combat/ghost.gd:56 _dress
- src/combat/ghost.gd:123 reshape_mace
- src/combat/ghost.gd:165 _add_depth
- src/combat/ghost.gd:173 mats
- src/combat/ghost.gd:178 set_fade
- src/combat/ghost.gd:189 jump_owed
- src/combat/ghost.gd:194 jump_after_hit
- src/combat/ghost.gd:216 facing
- src/combat/ghost.gd:228 spot_behind
- src/combat/ghost.gd:242 open_spot
- src/combat/ghost.gd:279 ambush
- src/combat/ghost.gd:289 ambush_due
- src/combat/ghost.gd:301 show_fade
- src/combat/ghost.gd:328 rush
- src/combat/ghost.gd:333 hidden
- src/combat/ghost.gd:341 _dots
- src/combat/ghost.gd:430 _body_point
- src/combat/ghost.gd:440 _dot_mesh
- src/combat/ghost.gd:470 vanish
- src/combat/ghost.gd:496 boxes_at
- src/combat/ghost.gd:508 links
- src/combat/ghost.gd:537 way_to
- src/combat/ghost.gd:571 first_door
- src/combat/ghost.gd:603 clear_to
- src/combat/ghost.gd:620 around
- src/combat/ghost.gd:652 _open
- src/combat/ghost.gd:672 _width
- src/combat/ghost.gd:690 _plan_way
- src/combat/ghost.gd:711 _plan
- src/combat/ghost.gd:754 _unstick

## src/combat/ghost_rig.gd (187 lines) — How a dungeon ghost moves (Ghost): the dwarf's own skeleton and moves under a ghost body. It floats with a slo
- src/combat/ghost_rig.gd:1 GhostRig
- src/combat/ghost_rig.gd:20 make
- src/combat/ghost_rig.gd:32 hold_shield
- src/combat/ghost_rig.gd:39 knock_down
- src/combat/ghost_rig.gd:47 get_up
- src/combat/ghost_rig.gd:55 lie
- src/combat/ghost_rig.gd:59 rise
- src/combat/ghost_rig.gd:63 rise_time
- src/combat/ghost_rig.gd:72 attack
- src/combat/ghost_rig.gd:105 _glint_later
- src/combat/ghost_rig.gd:126 mace_tip
- src/combat/ghost_rig.gd:144 swing_seconds
- src/combat/ghost_rig.gd:151 hit
- src/combat/ghost_rig.gd:155 die
- src/combat/ghost_rig.gd:160 step
- src/combat/ghost_rig.gd:186 shield_open

## src/combat/golem_rig.gd (477 lines) — The Forge Golem's moves (F1305, owner Dec 9). He has no skeleton: his model is stone parts that turn round the
- src/combat/golem_rig.gd:1 GolemRig
- src/combat/golem_rig.gd:62 make_golem
- src/combat/golem_rig.gd:82 _build
- src/combat/golem_rig.gd:104 _low_points
- src/combat/golem_rig.gd:126 _some_points
- src/combat/golem_rig.gd:138 full
- src/combat/golem_rig.gd:145 with
- src/combat/golem_rig.gd:152 mirror
- src/combat/golem_rig.gd:157 mix
- src/combat/golem_rig.gd:164 ease_k
- src/combat/golem_rig.gd:175 _make_moves
- src/combat/golem_rig.gd:202 _keys
- src/combat/golem_rig.gd:216 lie
- src/combat/golem_rig.gd:220 rise
- src/combat/golem_rig.gd:224 rise_time
- src/combat/golem_rig.gd:228 stands_dazed
- src/combat/golem_rig.gd:233 attack
- src/combat/golem_rig.gd:244 hit
- src/combat/golem_rig.gd:249 die
- src/combat/golem_rig.gd:256 knock_down
- src/combat/golem_rig.gd:264 get_up
- src/combat/golem_rig.gd:273 daze
- src/combat/golem_rig.gd:277 undaze
- src/combat/golem_rig.gd:282 step
- src/combat/golem_rig.gd:291 _play
- src/combat/golem_rig.gd:300 tick
- src/combat/golem_rig.gd:346 sample
- src/combat/golem_rig.gd:358 idle_pose
- src/combat/golem_rig.gd:367 walk_pose
- src/combat/golem_rig.gd:378 _leg
- src/combat/golem_rig.gd:385 pose
- src/combat/golem_rig.gd:405 _arm
- src/combat/golem_rig.gd:409 _turn
- src/combat/golem_rig.gd:414 _keep_swing
- src/combat/golem_rig.gd:426 fist_passed
- src/combat/golem_rig.gd:434 _lowest
- src/combat/golem_rig.gd:446 _feet_on_floor
- src/combat/golem_rig.gd:455 _footsteps
- src/combat/golem_rig.gd:472 GolemTicker

## src/combat/golem_slam_fx.gd (310 lines) — F1311 (owner Dec 9: "add the floor effects"): the Forge Golem's Two-Fist Slam as on his 3D page
- src/combat/golem_slam_fx.gd:1 GolemSlamFx
- src/combat/golem_slam_fx.gd:36 impact
- src/combat/golem_slam_fx.gd:54 zone_spots
- src/combat/golem_slam_fx.gd:67 quake_zone
- src/combat/golem_slam_fx.gd:101 _zone_boom
- src/combat/golem_slam_fx.gd:114 crater
- src/combat/golem_slam_fx.gd:128 _crack_decal
- src/combat/golem_slam_fx.gd:146 flash
- src/combat/golem_slam_fx.gd:163 rocks
- src/combat/golem_slam_fx.gd:199 slab
- src/combat/golem_slam_fx.gd:226 spike
- src/combat/golem_slam_fx.gd:246 keep_off_decals
- src/combat/golem_slam_fx.gd:254 _load
- src/combat/golem_slam_fx.gd:277 _make_lump

## src/combat/hit_shapes.gd (855 lines) — Shape hitboxes (owner, Nov 22: "the boss's spin hits me even when the pick points away").
- src/combat/hit_shapes.gd:1 HitShapes
- src/combat/hit_shapes.gd:75 Part
- src/combat/hit_shapes.gd:104 _ready
- src/combat/hit_shapes.gd:108 _exit_tree
- src/combat/hit_shapes.gd:114 _process
- src/combat/hit_shapes.gd:118 _physics_process
- src/combat/hit_shapes.gd:125 for_dwarf
- src/combat/hit_shapes.gd:136 for_monster
- src/combat/hit_shapes.gd:145 _build_monster
- src/combat/hit_shapes.gd:218 add_humanoid
- src/combat/hit_shapes.gd:248 weapon_box
- src/combat/hit_shapes.gd:274 creature_tool_box
- src/combat/hit_shapes.gd:308 ball_on_bone
- src/combat/hit_shapes.gd:325 _follow
- src/combat/hit_shapes.gd:330 _on_bones
- src/combat/hit_shapes.gd:348 _unit_now
- src/combat/hit_shapes.gd:357 hurt_box
- src/combat/hit_shapes.gd:362 mesh_box
- src/combat/hit_shapes.gd:390 charge_box
- src/combat/hit_shapes.gd:420 front_box
- src/combat/hit_shapes.gd:445 spit_ball
- src/combat/hit_shapes.gd:464 _slam_zone
- src/combat/hit_shapes.gd:476 remove
- src/combat/hit_shapes.gd:483 get_part
- src/combat/hit_shapes.gd:491 flash
- src/combat/hit_shapes.gd:498 is_active
- src/combat/hit_shapes.gd:506 touch
- src/combat/hit_shapes.gd:524 touches
- src/combat/hit_shapes.gd:542 touch_lifted
- src/combat/hit_shapes.gd:558 _seg
- src/combat/hit_shapes.gd:570 _half
- src/combat/hit_shapes.gd:582 _seg_box
- src/combat/hit_shapes.gd:598 sync
- src/combat/hit_shapes.gd:642 draw_all
- src/combat/hit_shapes.gd:660 _draw_shape
- src/combat/hit_shapes.gd:699 _ring
- src/combat/hit_shapes.gd:706 _line
- src/combat/hit_shapes.gd:715 _new_part
- src/combat/hit_shapes.gd:734 _frame
- src/combat/hit_shapes.gd:740 _mesh_points
- src/combat/hit_shapes.gd:765 warm_corners
- src/combat/hit_shapes.gd:778 mesh_corners
- src/combat/hit_shapes.gd:800 _box_along
- src/combat/hit_shapes.gd:833 _main_axis
- src/combat/hit_shapes.gd:838 _bone
- src/combat/hit_shapes.gd:845 _unit
- src/combat/hit_shapes.gd:854 _named

## src/combat/homing_glow.gd (55 lines) — F1132: the Homing Stone's glow on a player (everyone sees it). A cool blue light that swells over the wait,
- src/combat/homing_glow.gd:1 HomingGlow
- src/combat/homing_glow.gd:9 set_on

## src/combat/iron_king.gd (836 lines) — The Iron King (F981, owner Nov 28; design: docs/design/combat-and-monsters.md 8.2). Step 1, the MOVES TEST:
- src/combat/iron_king.gd:1 IronKing
- src/combat/iron_king.gd:89 _init
- src/combat/iron_king.gd:102 _dress
- src/combat/iron_king.gd:164 _padded_mat
- src/combat/iron_king.gd:182 _mail_mat
- src/combat/iron_king.gd:221 _legs_padded_mat
- src/combat/iron_king.gd:236 _ghost_mat
- src/combat/iron_king.gd:252 _paint_iron
- src/combat/iron_king.gd:264 _iron_of
- src/combat/iron_king.gd:273 arm
- src/combat/iron_king.gd:287 _iron_weapons
- src/combat/iron_king.gd:304 _swap_model
- src/combat/iron_king.gd:323 _paint_iron_all
- src/combat/iron_king.gd:336 play
- src/combat/iron_king.gd:361 _begin
- src/combat/iron_king.gd:414 _star_later
- src/combat/iron_king.gd:439 _start_move
- src/combat/iron_king.gd:455 _rate
- src/combat/iron_king.gd:460 _land
- src/combat/iron_king.gd:478 _fade_to
- src/combat/iron_king.gd:489 _change_phase
- src/combat/iron_king.gd:509 _rage
- src/combat/iron_king.gd:521 revive
- src/combat/iron_king.gd:531 _process
- src/combat/iron_king.gd:591 _judge_blow
- src/combat/iron_king.gd:613 _keep_feet_up
- src/combat/iron_king.gd:640 _face_shield
- src/combat/iron_king.gd:682 _dip_axe
- src/combat/iron_king.gd:719 _reach_probe
- src/combat/iron_king.gd:739 held_model
- src/combat/iron_king.gd:752 _flat_axe
- src/combat/iron_king.gd:776 _lunge_weight
- src/combat/iron_king.gd:785 _thrust_spot
- src/combat/iron_king.gd:801 walk
- src/combat/iron_king.gd:809 _carried
- src/combat/iron_king.gd:822 _step_legs

## src/combat/iron_king_arms.gd (376 lines) — The Iron King's arms (F981, owner's look at page v4, Nov 30). The owner: the moves "were fine as plain dwarf c
- src/combat/iron_king_arms.gd:1 IronKingArms
- src/combat/iron_king_arms.gd:44 _process_modification_with_delta
- src/combat/iron_king_arms.gd:71 _bone
- src/combat/iron_king_arms.gd:77 _world
- src/combat/iron_king_arms.gd:82 _blade
- src/combat/iron_king_arms.gd:87 _length
- src/combat/iron_king_arms.gd:98 _turn
- src/combat/iron_king_arms.gd:114 _aim
- src/combat/iron_king_arms.gd:153 _clear
- src/combat/iron_king_arms.gd:217 head_boxes
- src/combat/iron_king_arms.gd:235 box_depth
- src/combat/iron_king_arms.gd:256 _closest
- src/combat/iron_king_arms.gd:288 _haft_out
- src/combat/iron_king_arms.gd:335 _reach
- src/combat/iron_king_arms.gd:364 _point
- src/combat/iron_king_arms.gd:372 _lean

## src/combat/iron_king_brain.gd (305 lines) — The Iron King's fight brain (F981, owner Nov 29: "because he's big, I want his attacks to be telegraphed. And 
- src/combat/iron_king_brain.gd:1 IronKingBrain
- src/combat/iron_king_brain.gd:103 reset
- src/combat/iron_king_brain.gd:113 walk_speed
- src/combat/iron_king_brain.gd:119 think
- src/combat/iron_king_brain.gd:159 next_attack
- src/combat/iron_king_brain.gd:170 _next_name
- src/combat/iron_king_brain.gd:175 phase_for
- src/combat/iron_king_brain.gd:185 order
- src/combat/iron_king_brain.gd:215 tell
- src/combat/iron_king_brain.gd:220 hit_time
- src/combat/iron_king_brain.gd:225 more
- src/combat/iron_king_brain.gd:230 length
- src/combat/iron_king_brain.gd:237 change_spot
- src/combat/iron_king_brain.gd:245 unblockable
- src/combat/iron_king_brain.gd:249 forward
- src/combat/iron_king_brain.gd:254 aim_turn
- src/combat/iron_king_brain.gd:262 aim
- src/combat/iron_king_brain.gd:270 hit_at
- src/combat/iron_king_brain.gd:275 marker
- src/combat/iron_king_brain.gd:281 _marker
- src/combat/iron_king_brain.gd:298 ring_spot
- src/combat/iron_king_brain.gd:303 _yaw_to

## src/combat/iron_king_fade.gd (263 lines) — The Iron King's ghost dissolve (F981, owner Nov 30: "he should dissipate into little tiny dots and then appear
- src/combat/iron_king_fade.gd:1 IronKingFade
- src/combat/iron_king_fade.gd:31 play
- src/combat/iron_king_fade.gd:43 _plan
- src/combat/iron_king_fade.gd:69 _r
- src/combat/iron_king_fade.gd:75 _body_spots
- src/combat/iron_king_fade.gd:118 _start
- src/combat/iron_king_fade.gd:145 _step
- src/combat/iron_king_fade.gd:168 dot_at
- src/combat/iron_king_fade.gd:192 _see_through
- src/combat/iron_king_fade.gd:218 _front
- src/combat/iron_king_fade.gd:229 _done
- src/combat/iron_king_fade.gd:239 _dot_mesh

## src/combat/iron_king_marks.gd (141 lines) — The Iron King's floor warnings (F981, owner Nov 29: telegraphed attacks). Each blow first draws its shape on t
- src/combat/iron_king_marks.gd:1 IronKingMarks
- src/combat/iron_king_marks.gd:19 show_marker
- src/combat/iron_king_marks.gd:59 fire_ring
- src/combat/iron_king_marks.gd:80 _decal
- src/combat/iron_king_marks.gd:96 _shape_tex
- src/combat/iron_king_marks.gd:127 _ring_tex

## src/combat/iron_king_rig.gd (214 lines) — The Iron King in the real fight (F988 step 3, Cinderhold's Throne Hall; his moves: F981, IronKing). Only looks
- src/combat/iron_king_rig.gd:1 IronKingRig
- src/combat/iron_king_rig.gd:36 build_model
- src/combat/iron_king_rig.gd:47 make
- src/combat/iron_king_rig.gd:58 seat_spot
- src/combat/iron_king_rig.gd:62 _fwd
- src/combat/iron_king_rig.gd:66 waking
- src/combat/iron_king_rig.gd:71 lie
- src/combat/iron_king_rig.gd:76 rise
- src/combat/iron_king_rig.gd:94 _light_braziers
- src/combat/iron_king_rig.gd:114 rise_time
- src/combat/iron_king_rig.gd:119 hit
- src/combat/iron_king_rig.gd:126 knock_down
- src/combat/iron_king_rig.gd:133 get_up
- src/combat/iron_king_rig.gd:138 die
- src/combat/iron_king_rig.gd:144 vanish
- src/combat/iron_king_rig.gd:167 step

## src/combat/kings_guard.gd (392 lines) — The King's Guard (F985, owner Nov 29; concept assets/concepts/kings_guard/kings_guard_v1.png). LOOKS ONLY for 
- src/combat/kings_guard.gd:1 KingsGuard
- src/combat/kings_guard.gd:64 move_seconds
- src/combat/kings_guard.gd:71 build_model
- src/combat/kings_guard.gd:83 _init
- src/combat/kings_guard.gd:93 _dress
- src/combat/kings_guard.gd:165 _swing_cape
- src/combat/kings_guard.gd:199 _arm
- src/combat/kings_guard.gd:212 _arm_models
- src/combat/kings_guard.gd:220 _swap_model
- src/combat/kings_guard.gd:268 _thin_arm
- src/combat/kings_guard.gd:328 _thin_neck
- src/combat/kings_guard.gd:372 _skin_mat
- src/combat/kings_guard.gd:381 _tile_mat
- src/combat/kings_guard.gd:388 _flat

## src/combat/kings_guard_rig.gd (268 lines) — How a King's Guard moves in a fight (F985, owner Nov 30): the guard's own approved moves (KingsGuard.MOVES) on
- src/combat/kings_guard_rig.gd:1 KingsGuardRig
- src/combat/kings_guard_rig.gd:32 make
- src/combat/kings_guard_rig.gd:47 hold_shield
- src/combat/kings_guard_rig.gd:51 lower_shield
- src/combat/kings_guard_rig.gd:55 shield_lowered
- src/combat/kings_guard_rig.gd:62 lie
- src/combat/kings_guard_rig.gd:72 rise
- src/combat/kings_guard_rig.gd:88 rise_time
- src/combat/kings_guard_rig.gd:95 attack
- src/combat/kings_guard_rig.gd:134 _glint_later
- src/combat/kings_guard_rig.gd:155 hit
- src/combat/kings_guard_rig.gd:169 knock_down
- src/combat/kings_guard_rig.gd:183 get_up
- src/combat/kings_guard_rig.gd:200 die
- src/combat/kings_guard_rig.gd:230 step

## src/combat/monster.gd (2725 lines) — One monster. On the host it thinks (states from combat doc 5.1); on other computers it
- src/combat/monster.gd:1 Monster
- src/combat/monster.gd:112 setup
- src/combat/monster.gd:138 _ready
- src/combat/monster.gd:208 show_shell
- src/combat/monster.gd:216 show_rise
- src/combat/monster.gd:228 _awake_looks
- src/combat/monster.gd:233 _voice
- src/combat/monster.gd:238 hit_flash
- src/combat/monster.gd:279 _step_off_walls
- src/combat/monster.gd:292 wall_clearance
- src/combat/monster.gd:321 die_visual
- src/combat/monster.gd:384 max_hp
- src/combat/monster.gd:389 stats
- src/combat/monster.gd:394 attack_options
- src/combat/monster.gd:402 is_alive
- src/combat/monster.gd:407 damage_mult
- src/combat/monster.gd:422 knock
- src/combat/monster.gd:435 _king_think
- src/combat/monster.gd:472 king_in_room
- src/combat/monster.gd:488 _king_room_ok
- src/combat/monster.gd:495 can_knock_down
- src/combat/monster.gd:501 start_knockdown
- src/combat/monster.gd:516 show_knockdown
- src/combat/monster.gd:529 is_down
- src/combat/monster.gd:535 is_behind
- src/combat/monster.gd:550 _red_outline
- src/combat/monster.gd:570 _clear_outline
- src/combat/monster.gd:576 clear_red
- src/combat/monster.gd:586 hit_stop
- src/combat/monster.gd:590 think
- src/combat/monster.gd:1008 _perceive
- src/combat/monster.gd:1028 _start_rise
- src/combat/monster.gd:1044 alert
- src/combat/monster.gd:1066 _try_blink
- src/combat/monster.gd:1082 _circle_and_dive
- src/combat/monster.gd:1109 _new_circle
- src/combat/monster.gd:1118 _clear_line
- src/combat/monster.gd:1126 _start_dive
- src/combat/monster.gd:1138 _dive_step
- src/combat/monster.gd:1157 _charge_clear
- src/combat/monster.gd:1176 shove_aside
- src/combat/monster.gd:1202 _pick_attack
- src/combat/monster.gd:1238 _golem_pick
- src/combat/monster.gd:1258 _golem_tally
- src/combat/monster.gd:1266 leap_spot
- src/combat/monster.gd:1278 _leap_step
- src/combat/monster.gd:1298 start_named
- src/combat/monster.gd:1305 _start_attack
- src/combat/monster.gd:1344 charge_faces_target
- src/combat/monster.gd:1360 _drop_ahead
- src/combat/monster.gd:1399 add_buildup
- src/combat/monster.gd:1404 chases_out
- src/combat/monster.gd:1416 hurt_by_someone
- src/combat/monster.gd:1425 big_bar
- src/combat/monster.gd:1429 rise_near
- src/combat/monster.gd:1435 _over_pit
- src/combat/monster.gd:1441 angry
- src/combat/monster.gd:1449 may_step
- src/combat/monster.gd:1460 _crusher_in_way
- src/combat/monster.gd:1468 _pass_crushers
- src/combat/monster.gd:1486 _step_up
- src/combat/monster.gd:1500 _move
- src/combat/monster.gd:1592 climbs
- src/combat/monster.gd:1596 clinging
- src/combat/monster.gd:1601 may_cling
- src/combat/monster.gd:1610 up_on
- src/combat/monster.gd:1620 apply_surface
- src/combat/monster.gd:1627 cling_to
- src/combat/monster.gd:1636 let_go
- src/combat/monster.gd:1650 knocked_off
- src/combat/monster.gd:1655 _tell_surface
- src/combat/monster.gd:1661 _set_surface
- src/combat/monster.gd:1667 _feel
- src/combat/monster.gd:1676 _try_cling
- src/combat/monster.gd:1693 _cling_think
- src/combat/monster.gd:1745 _crawl
- src/combat/monster.gd:1806 _step_onto_floor
- src/combat/monster.gd:1817 _thin_top
- src/combat/monster.gd:1826 _landed
- src/combat/monster.gd:1851 lunge_speed
- src/combat/monster.gd:1857 mgr_target_near
- src/combat/monster.gd:1863 _face_along
- src/combat/monster.gd:1873 high_spot
- src/combat/monster.gd:1902 high_spot_clear
- src/combat/monster.gd:1921 _rock_above
- src/combat/monster.gd:1935 _body_height
- src/combat/monster.gd:1940 _face_way
- src/combat/monster.gd:1948 _face
- src/combat/monster.gd:1973 weave
- src/combat/monster.gd:1977 _turn_toward
- src/combat/monster.gd:1995 set_net
- src/combat/monster.gd:2000 puppet_step
- src/combat/monster.gd:2010 show_tell
- src/combat/monster.gd:2074 _spit_fx
- src/combat/monster.gd:2108 _bolt_glow
- src/combat/monster.gd:2157 tong_lump
- src/combat/monster.gd:2169 _ladle_glow
- src/combat/monster.gd:2182 _leap_look
- src/combat/monster.gd:2201 _ring_warning
- src/combat/monster.gd:2272 fair_stop
- src/combat/monster.gd:2278 _no_push_stop
- src/combat/monster.gd:2289 bolt_look
- src/combat/monster.gd:2294 bolt_color
- src/combat/monster.gd:2298 _land_sound
- src/combat/monster.gd:2309 _check_roost
- src/combat/monster.gd:2335 _hang_body
- src/combat/monster.gd:2361 _looks_rate
- src/combat/monster.gd:2382 _set_looks_every
- src/combat/monster.gd:2390 _process
- src/combat/monster.gd:2470 show_cling
- src/combat/monster.gd:2485 _lie_on_back
- src/combat/monster.gd:2506 move_sound
- src/combat/monster.gd:2520 _creature_fx
- src/combat/monster.gd:2573 set_hp
- src/combat/monster.gd:2585 _update_label
- src/combat/monster.gd:2598 charge_line
- src/combat/monster.gd:2608 daze_after_charge
- src/combat/monster.gd:2618 charge_rear
- src/combat/monster.gd:2626 daze_sway
- src/combat/monster.gd:2631 _draw_trail
- src/combat/monster.gd:2672 wobbly
- src/combat/monster.gd:2678 _daze_stars
- src/combat/monster.gd:2705 hit_wall_head_on
- src/combat/monster.gd:2717 _crash_into_wall

## src/combat/monster_manager.gd (3990 lines) — All monsters (Authority/Monsters on every computer).
- src/combat/monster_manager.gd:1 MonsterManager
- src/combat/monster_manager.gd:61 _ready
- src/combat/monster_manager.gd:68 player_node
- src/combat/monster_manager.gd:73 get_monster
- src/combat/monster_manager.gd:77 uid_of
- src/combat/monster_manager.gd:85 _physics_process
- src/combat/monster_manager.gd:102 _host_step
- src/combat/monster_manager.gd:139 _update_boosts
- src/combat/monster_manager.gd:149 _spawn_and_despawn
- src/combat/monster_manager.gd:211 _group_step
- src/combat/monster_manager.gd:233 _dungeon_groups
- src/combat/monster_manager.gd:262 _dev_dungeon_world
- src/combat/monster_manager.gd:276 spawn_pending_now
- src/combat/monster_manager.gd:284 _now_or_later
- src/combat/monster_manager.gd:289 _spawn_dungeon_group
- src/combat/monster_manager.gd:323 _spawn_one
- src/combat/monster_manager.gd:338 roost_variant
- src/combat/monster_manager.gd:346 _spawn_roost
- src/combat/monster_manager.gd:380 ruin_guard_spots
- src/combat/monster_manager.gd:397 ruin_guard_rooms
- src/combat/monster_manager.gd:404 ruin_guard_kinds
- src/combat/monster_manager.gd:409 _spawn_ruin_guards
- src/combat/monster_manager.gd:452 near_start
- src/combat/monster_manager.gd:461 start_spider_spot
- src/combat/monster_manager.gd:469 _spawn_start_spider
- src/combat/monster_manager.gd:476 _spawn_pack
- src/combat/monster_manager.gd:546 knock_off_near
- src/combat/monster_manager.gd:554 _built_near
- src/combat/monster_manager.gd:568 monster_cling
- src/combat/monster_manager.gd:573 _ev_cling
- src/combat/monster_manager.gd:585 _room_respawn
- src/combat/monster_manager.gd:594 _nearest_player_dist
- src/combat/monster_manager.gd:602 ignores
- src/combat/monster_manager.gd:611 nearest_noticer
- src/combat/monster_manager.gd:670 in_cave
- src/combat/monster_manager.gd:680 inside_room
- src/combat/monster_manager.gd:690 seen_by_a_player
- src/combat/monster_manager.gd:705 _can_see
- src/combat/monster_manager.gd:710 alert_pack
- src/combat/monster_manager.gd:717 send_tell
- src/combat/monster_manager.gd:743 is_charge
- src/combat/monster_manager.gd:747 _heaviest
- src/combat/monster_manager.gd:754 monster_changed
- src/combat/monster_manager.gd:762 monster_ailments
- src/combat/monster_manager.gd:771 _ev_ailments
- src/combat/monster_manager.gd:780 dwarf_ailments
- src/combat/monster_manager.gd:792 _rpc_dwarf_ailments
- src/combat/monster_manager.gd:798 _ev_dwarf_ailments
- src/combat/monster_manager.gd:804 dwarf_looks
- src/combat/monster_manager.gd:814 ask_attack
- src/combat/monster_manager.gd:822 _rpc_attack
- src/combat/monster_manager.gd:834 request_attack
- src/combat/monster_manager.gd:942 _shield_blocks
- src/combat/monster_manager.gd:957 _shield_slot
- src/combat/monster_manager.gd:970 _perk_buff
- src/combat/monster_manager.gd:984 _pierced
- src/combat/monster_manager.gd:994 whirlwind
- src/combat/monster_manager.gd:1007 _gem_buildup
- src/combat/monster_manager.gd:1015 _hurt_monster
- src/combat/monster_manager.gd:1082 ask_hit_friend
- src/combat/monster_manager.gd:1090 _rpc_hit_friend
- src/combat/monster_manager.gd:1095 request_hit_friend
- src/combat/monster_manager.gd:1128 ask_shoot
- src/combat/monster_manager.gd:1136 _rpc_shoot
- src/combat/monster_manager.gd:1143 request_shoot
- src/combat/monster_manager.gd:1199 _ev_shot
- src/combat/monster_manager.gd:1222 _ev_glow_bolt
- src/combat/monster_manager.gd:1234 max_targets_for
- src/combat/monster_manager.gd:1240 _kill
- src/combat/monster_manager.gd:1304 _ev_tell
- src/combat/monster_manager.gd:1394 sweep_start
- src/combat/monster_manager.gd:1409 weapon_touches
- src/combat/monster_manager.gd:1422 spin_reach_down
- src/combat/monster_manager.gd:1434 spawn_cloud
- src/combat/monster_manager.gd:1439 _ev_cloud
- src/combat/monster_manager.gd:1490 _clouds_step
- src/combat/monster_manager.gd:1522 _has_mask
- src/combat/monster_manager.gd:1531 _judge_incoming
- src/combat/monster_manager.gd:1671 throw_bolt
- src/combat/monster_manager.gd:1749 warden_chain
- src/combat/monster_manager.gd:1765 in_front
- src/combat/monster_manager.gd:1778 golem_attack
- src/combat/monster_manager.gd:1803 golem_quake
- src/combat/monster_manager.gd:1827 _zone_burst
- src/combat/monster_manager.gd:1838 zone_catches
- src/combat/monster_manager.gd:1842 ask_fling
- src/combat/monster_manager.gd:1850 _rpc_fling
- src/combat/monster_manager.gd:1856 request_fling
- src/combat/monster_manager.gd:1866 ask_hook
- src/combat/monster_manager.gd:1874 _rpc_hook
- src/combat/monster_manager.gd:1880 request_hook
- src/combat/monster_manager.gd:1901 after_drag
- src/combat/monster_manager.gd:1916 _ev_hook_drag
- src/combat/monster_manager.gd:1930 _drag_step
- src/combat/monster_manager.gd:1962 _chain_check
- src/combat/monster_manager.gd:1986 feet_up
- src/combat/monster_manager.gd:1998 _hook_missed
- src/combat/monster_manager.gd:2012 _ev_stumble
- src/combat/monster_manager.gd:2020 fan_count
- src/combat/monster_manager.gd:2031 attack_named
- src/combat/monster_manager.gd:2053 stone_spots
- src/combat/monster_manager.gd:2065 _ev_hammerfall
- src/combat/monster_manager.gd:2083 hammer_land
- src/combat/monster_manager.gd:2125 _shock_ring_later
- src/combat/monster_manager.gd:2136 rage_slam
- src/combat/monster_manager.gd:2153 shock_catches
- src/combat/monster_manager.gd:2159 stone_catches
- src/combat/monster_manager.gd:2163 _grounded
- src/combat/monster_manager.gd:2170 wall_crash
- src/combat/monster_manager.gd:2184 _land_fx
- src/combat/monster_manager.gd:2194 _shadow
- src/combat/monster_manager.gd:2221 _shock_ring
- src/combat/monster_manager.gd:2290 _make_crack
- src/combat/monster_manager.gd:2329 _shards
- src/combat/monster_manager.gd:2365 _make_shard
- src/combat/monster_manager.gd:2386 _one_stone
- src/combat/monster_manager.gd:2422 _stone_node
- src/combat/monster_manager.gd:2447 splash_spots
- src/combat/monster_manager.gd:2464 ladle_splash
- src/combat/monster_manager.gd:2477 _splash_burns
- src/combat/monster_manager.gd:2486 splash_burn_once
- src/combat/monster_manager.gd:2505 _splash_fx
- src/combat/monster_manager.gd:2562 _blob_mat
- src/combat/monster_manager.gd:2573 _add_blob
- src/combat/monster_manager.gd:2605 _puddle_flames
- src/combat/monster_manager.gd:2642 _puddle_sparks
- src/combat/monster_manager.gd:2660 pour_info
- src/combat/monster_manager.gd:2685 pour_holds_spikes
- src/combat/monster_manager.gd:2690 pour_catches
- src/combat/monster_manager.gd:2704 molten_pour
- src/combat/monster_manager.gd:2725 _pour_burns
- src/combat/monster_manager.gd:2734 pour_burn_once
- src/combat/monster_manager.gd:2748 _pour_fx
- src/combat/monster_manager.gd:2880 lob
- src/combat/monster_manager.gd:2895 ring_wave
- src/combat/monster_manager.gd:2917 ring_catches
- src/combat/monster_manager.gd:2932 _ring_track
- src/combat/monster_manager.gd:2954 _floor_under
- src/combat/monster_manager.gd:2964 ring_jumped
- src/combat/monster_manager.gd:2972 _ring_fx
- src/combat/monster_manager.gd:3040 _ring_piece
- src/combat/monster_manager.gd:3056 _ring_mat
- src/combat/monster_manager.gd:3073 bolt_hit
- src/combat/monster_manager.gd:3085 _parry_feel
- src/combat/monster_manager.gd:3099 ask_hit_back
- src/combat/monster_manager.gd:3107 _rpc_hit_back
- src/combat/monster_manager.gd:3112 request_hit_back
- src/combat/monster_manager.gd:3128 ask_blocked
- src/combat/monster_manager.gd:3136 _rpc_blocked
- src/combat/monster_manager.gd:3141 request_blocked
- src/combat/monster_manager.gd:3159 standing_over
- src/combat/monster_manager.gd:3175 may_dive
- src/combat/monster_manager.gd:3183 note
- src/combat/monster_manager.gd:3190 charge_smash
- src/combat/monster_manager.gd:3226 smash_statues_in_reach
- src/combat/monster_manager.gd:3250 attack_smash_things
- src/combat/monster_manager.gd:3276 smash_statue
- src/combat/monster_manager.gd:3291 charge_shove
- src/combat/monster_manager.gd:3305 _charge_ran_into
- src/combat/monster_manager.gd:3312 _in_reach
- src/combat/monster_manager.gd:3324 ask_parried
- src/combat/monster_manager.gd:3332 _rpc_parried
- src/combat/monster_manager.gd:3340 request_parried
- src/combat/monster_manager.gd:3364 _ev_spawn
- src/combat/monster_manager.gd:3387 death_sound
- src/combat/monster_manager.gd:3403 hurt_sound
- src/combat/monster_manager.gd:3422 you_hit_sound
- src/combat/monster_manager.gd:3437 hit_sound
- src/combat/monster_manager.gd:3451 _ev_remove
- src/combat/monster_manager.gd:3466 hitter_feel
- src/combat/monster_manager.gd:3485 add_statue
- src/combat/monster_manager.gd:3497 ask_hit_statue
- src/combat/monster_manager.gd:3505 _rpc_hit_statue
- src/combat/monster_manager.gd:3511 request_hit_statue
- src/combat/monster_manager.gd:3549 raisable_statues
- src/combat/monster_manager.gd:3580 start_raise
- src/combat/monster_manager.gd:3590 combo_goes_on
- src/combat/monster_manager.gd:3595 cancel_raise
- src/combat/monster_manager.gd:3606 finish_raise
- src/combat/monster_manager.gd:3633 _ev_stir
- src/combat/monster_manager.gd:3639 _ev_statue_gone_raised
- src/combat/monster_manager.gd:3644 _statues_step
- src/combat/monster_manager.gd:3653 _ev_statue_hit
- src/combat/monster_manager.gd:3658 _ev_statue_gone
- src/combat/monster_manager.gd:3663 _ev_hp
- src/combat/monster_manager.gd:3670 monster_shell
- src/combat/monster_manager.gd:3680 _ev_shell
- src/combat/monster_manager.gd:3694 ghost_owed_jump
- src/combat/monster_manager.gd:3710 ghost_fade
- src/combat/monster_manager.gd:3724 _ev_ghost_fade
- src/combat/monster_manager.gd:3732 notice_sound
- src/combat/monster_manager.gd:3745 monster_notice
- src/combat/monster_manager.gd:3754 _ev_notice
- src/combat/monster_manager.gd:3761 knock_down_monster
- src/combat/monster_manager.gd:3769 _ev_knockdown
- src/combat/monster_manager.gd:3776 monster_rise
- src/combat/monster_manager.gd:3781 _ev_rise
- src/combat/monster_manager.gd:3789 _ev_note
- src/combat/monster_manager.gd:3796 _ev_hit
- src/combat/monster_manager.gd:3845 _ev_poses
- src/combat/monster_manager.gd:3865 number_scale
- src/combat/monster_manager.gd:3870 _float_number
- src/combat/monster_manager.gd:3902 snapshot
- src/combat/monster_manager.gd:3909 load_snapshot
- src/combat/monster_manager.gd:3922 king_order
- src/combat/monster_manager.gd:3927 _ev_king
- src/combat/monster_manager.gd:3944 _king_hit
- src/combat/monster_manager.gd:3955 king_blow
- src/combat/monster_manager.gd:3966 _king_struck
- src/combat/monster_manager.gd:3971 _king_ring_burns
- src/combat/monster_manager.gd:3980 king_ring_burn_once

## src/combat/monster_model.gd (1136 lines) — Placeholder monster looks made of simple shapes (until the art pack).
- src/combat/monster_model.gd:1 MonsterModel
- src/combat/monster_model.gd:28 look_of
- src/combat/monster_model.gd:32 build
- src/combat/monster_model.gd:168 _bat_wing
- src/combat/monster_model.gd:188 set_shell
- src/combat/monster_model.gd:213 _forged_shell
- src/combat/monster_model.gd:237 variant_count
- src/combat/monster_model.gd:265 _vary_stone
- src/combat/monster_model.gd:285 _tag_forged
- src/combat/monster_model.gd:414 _tag_parts
- src/combat/monster_model.gd:437 _unbox
- src/combat/monster_model.gd:457 animate
- src/combat/monster_model.gd:592 _wing_embers
- src/combat/monster_model.gd:637 _moth_dive_parts
- src/combat/monster_model.gd:666 _moth_flutter
- src/combat/monster_model.gd:676 _snail
- src/combat/monster_model.gd:770 _blinks
- src/combat/monster_model.gd:787 dazed_sway
- src/combat/monster_model.gd:808 _shell_parts
- src/combat/monster_model.gd:829 add_daze_stars
- src/combat/monster_model.gd:855 spin_daze_stars
- src/combat/monster_model.gd:868 add_dizzy_swirl
- src/combat/monster_model.gd:891 _swirl_mesh
- src/combat/monster_model.gd:921 spin_swirl
- src/combat/monster_model.gd:930 _head_spot
- src/combat/monster_model.gd:960 _in_model
- src/combat/monster_model.gd:971 _star_mesh
- src/combat/monster_model.gd:1008 add_crystals
- src/combat/monster_model.gd:1035 _back_top
- src/combat/monster_model.gd:1065 set_glow
- src/combat/monster_model.gd:1080 set_angry
- src/combat/monster_model.gd:1091 _add
- src/combat/monster_model.gd:1102 _mat
- src/combat/monster_model.gd:1106 _sphere
- src/combat/monster_model.gd:1115 _capsule
- src/combat/monster_model.gd:1124 _cyl
- src/combat/monster_model.gd:1133 _box

## src/combat/monsters.gd (671 lines) — Monster data for Mossy Hollows and the Fungal Jungle (combat doc 5.2, 5.3, 6, 7).
- src/combat/monsters.gd:1 Monsters
- src/combat/monsters.gd:556 info
- src/combat/monsters.gd:606 roll_variant
- src/combat/monsters.gd:619 target_stats
- src/combat/monsters.gd:627 max_hp
- src/combat/monsters.gd:633 rank
- src/combat/monsters.gd:651 party_share
- src/combat/monsters.gd:656 party
- src/combat/monsters.gd:662 food_guard

## src/combat/ragdoll.gd (469 lines) — When a creature dies it goes limp (owner, Nov 18; the Rock Beetle first, data.ragdoll): it keeps the speed it 
- src/combat/ragdoll.gd:1 Ragdoll
- src/combat/ragdoll.gd:27 make
- src/combat/ragdoll.gd:168 _close_eyes
- src/combat/ragdoll.gd:187 _dead_pose
- src/combat/ragdoll.gd:221 _settle
- src/combat/ragdoll.gd:271 _sample_points
- src/combat/ragdoll.gd:287 _in_solid
- src/combat/ragdoll.gd:298 _eggs
- src/combat/ragdoll.gd:309 _drape_when_still
- src/combat/ragdoll.gd:323 _later
- src/combat/ragdoll.gd:328 lies_still
- src/combat/ragdoll.gd:332 _redrape_when_still
- src/combat/ragdoll.gd:344 _drape
- src/combat/ragdoll.gd:408 _shin
- src/combat/ragdoll.gd:417 _knee_pose
- src/combat/ragdoll.gd:442 _shape_all
- src/combat/ragdoll.gd:461 _shape

## src/combat/rune_bolt.gd (277 lines) — A glowing rune bolt a monster throws (the Barrow Keeper, F906, owner Nov 25: "a rune ghost who throws glowing 
- src/combat/rune_bolt.gd:1 RuneBolt
- src/combat/rune_bolt.gd:54 setup
- src/combat/rune_bolt.gd:66 _build
- src/combat/rune_bolt.gd:90 _gear
- src/combat/rune_bolt.gd:102 _slag_lump
- src/combat/rune_bolt.gd:125 _quad
- src/combat/rune_bolt.gd:146 _soft_dot
- src/combat/rune_bolt.gd:160 _physics_process
- src/combat/rune_bolt.gd:165 step
- src/combat/rune_bolt.gd:225 _my_dwarf
- src/combat/rune_bolt.gd:233 _touches
- src/combat/rune_bolt.gd:240 _spark
- src/combat/rune_bolt.gd:250 _roll_touches
- src/combat/rune_bolt.gd:264 _burst

## src/combat/shield_arm.gd (87 lines) — The Prop Warden's plank shield held up in front of him (owner, Nov 21, F548: "no shield showed"). His shield b
- src/combat/shield_arm.gd:1 ShieldArm
- src/combat/shield_arm.gd:21 setup
- src/combat/shield_arm.gd:53 _face_front
- src/combat/shield_arm.gd:79 _process_modification_with_delta

## src/combat/slag_embers.gd (129 lines) — Burning embers where a Slag Thrower's lump lands (F1061, owner Dec 2): a small glowing patch on the floor that
- src/combat/slag_embers.gd:1 SlagEmbers
- src/combat/slag_embers.gd:28 drop
- src/combat/slag_embers.gd:48 _ready
- src/combat/slag_embers.gd:98 _physics_process
- src/combat/slag_embers.gd:103 step

## src/combat/spin_grip.gd (65 lines) — The Bell-Ringer's Hammer Whirl (F1233, owner Dec 8: "the hammer is just above his head"). The pack's
- src/combat/spin_grip.gd:1 SpinGrip
- src/combat/spin_grip.gd:22 setup
- src/combat/spin_grip.gd:38 weight_at
- src/combat/spin_grip.gd:48 _process_modification_with_delta

## src/combat/statue.gd (378 lines) — A dead creature turns to stone (owner, Nov 18): it falls and lies still (Ragdoll), then dark cracks run out fr
- src/combat/statue.gd:1 Statue
- src/combat/statue.gd:16 id_of
- src/combat/statue.gd:25 claim
- src/combat/statue.gd:31 _meshes
- src/combat/statue.gd:40 _bounds
- src/combat/statue.gd:56 petrify
- src/combat/statue.gd:101 _freeze_when_still
- src/combat/statue.gd:112 hit
- src/combat/statue.gd:121 where
- src/combat/statue.gd:132 distance_to
- src/combat/statue.gd:145 remove
- src/combat/statue.gd:180 stir
- src/combat/statue.gd:219 raise_away
- src/combat/statue.gd:231 _free
- src/combat/statue.gd:240 from_rig
- src/combat/statue.gd:272 bone_box
- src/combat/statue.gd:295 from_guard
- src/combat/statue.gd:339 _hips
- src/combat/statue.gd:351 _ragdoll
- src/combat/statue.gd:359 from_model

## src/combat/stun_meter.gd (82 lines) — A monster's stun meter (doc 2.5). Parries and heavy hits fill it. Full = dazed.
- src/combat/stun_meter.gd:1 StunMeter
- src/combat/stun_meter.gd:26 _init
- src/combat/stun_meter.gd:32 is_stunned
- src/combat/stun_meter.gd:37 add
- src/combat/stun_meter.gd:53 take_crush
- src/combat/stun_meter.gd:60 tick
- src/combat/stun_meter.gd:77 immune_time
- src/combat/stun_meter.gd:81 fraction

## src/combat/warden_chain.gd (422 lines) — The Chain Warden's chain and hook (F1305): a long chain of iron links held in his right hand
- src/combat/warden_chain.gd:1 WardenChain
- src/combat/warden_chain.gd:75 setup
- src/combat/warden_chain.gd:87 _lay_straight
- src/combat/warden_chain.gd:96 _build
- src/combat/warden_chain.gd:126 _first_mesh
- src/combat/warden_chain.gd:140 whirl
- src/combat/warden_chain.gd:146 combo
- src/combat/warden_chain.gd:152 combo_angle
- src/combat/warden_chain.gd:170 combo_reach
- src/combat/warden_chain.gd:176 fly
- src/combat/warden_chain.gd:182 hooked
- src/combat/warden_chain.gd:188 hang
- src/combat/warden_chain.gd:192 _enter
- src/combat/warden_chain.gd:200 _process
- src/combat/warden_chain.gd:234 _driven_end
- src/combat/warden_chain.gd:263 _forward
- src/combat/warden_chain.gd:271 _rope
- src/combat/warden_chain.gd:308 _pull_straight
- src/combat/warden_chain.gd:325 _settle
- src/combat/warden_chain.gd:340 coil_on
- src/combat/warden_chain.gd:386 _lay_links
- src/combat/warden_chain.gd:410 _link_basis
- src/combat/warden_chain.gd:421 _hand_at

## src/debug/aimcheck.gd (82 lines) — Aim camera check (F452): photos while aiming the crossbow, zoomed right in and at the normal zoom, plus one no
- src/debug/aimcheck.gd:10 _ready
- src/debug/aimcheck.gd:19 _wait
- src/debug/aimcheck.gd:23 _shot
- src/debug/aimcheck.gd:28 _run

## src/debug/artpreview.gd (762 lines) — Art pack lineup: today's placeholder dwarf next to free CC0 character candidates, in the
- src/debug/artpreview.gd:19 _ready
- src/debug/artpreview.gd:28 _wait
- src/debug/artpreview.gd:32 _run
- src/debug/artpreview.gd:158 _fit
- src/debug/artpreview.gd:175 _creatures
- src/debug/artpreview.gd:253 _live
- src/debug/artpreview.gd:292 _boulders
- src/debug/artpreview.gd:328 _chunkbench
- src/debug/artpreview.gd:345 _procbench
- src/debug/artpreview.gd:370 _avg_process
- src/debug/artpreview.gd:381 _digbench
- src/debug/artpreview.gd:469 _treestages
- src/debug/artpreview.gd:526 _smalltrees
- src/debug/artpreview.gd:589 _secretcaves
- src/debug/artpreview.gd:625 _perfbench
- src/debug/artpreview.gd:680 _frame_cost
- src/debug/artpreview.gd:698 _vinetest
- src/debug/artpreview.gd:735 _falls

## src/debug/autopilot.gd (483 lines) — Autopilot: plays a short scripted run by itself, takes screenshots, prints a report
- src/debug/autopilot.gd:12 _ready
- src/debug/autopilot.gd:26 _process
- src/debug/autopilot.gd:34 _wait
- src/debug/autopilot.gd:38 _shot
- src/debug/autopilot.gd:45 _run
- src/debug/autopilot.gd:328 _visit_jungle
- src/debug/autopilot.gd:448 _to_hotbar
- src/debug/autopilot.gd:460 _teleport
- src/debug/autopilot.gd:478 _hut_pos

## src/debug/bagcheck.gd (74 lines) — Bag check (F825, F826, owner Nov 23): photos of the new bag window (Gear panel left, bag middle, crafting righ
- src/debug/bagcheck.gd:10 _ready
- src/debug/bagcheck.gd:19 _wait
- src/debug/bagcheck.gd:23 _shot
- src/debug/bagcheck.gd:28 _run

## src/debug/beaconcheck.gd (214 lines) — Robot (Nov 29, F970): pictures of a few landmark beacons (a ruin's, a dungeon's, a shrine's, the Great Hall's)
- src/debug/beaconcheck.gd:10 _ready
- src/debug/beaconcheck.gd:20 _wait
- src/debug/beaconcheck.gd:24 _shot
- src/debug/beaconcheck.gd:30 _go
- src/debug/beaconcheck.gd:44 _run
- src/debug/beaconcheck.gd:160 _crumbs
- src/debug/beaconcheck.gd:195 _shrines

## src/debug/buildcheck.gd (547 lines) — Build check: puts every building piece in each Mossy material in rows, and each ready-made
- src/debug/buildcheck.gd:11 _ready
- src/debug/buildcheck.gd:20 _wait
- src/debug/buildcheck.gd:24 _shot
- src/debug/buildcheck.gd:29 _place
- src/debug/buildcheck.gd:35 _clear
- src/debug/buildcheck.gd:42 _look
- src/debug/buildcheck.gd:51 _run
- src/debug/buildcheck.gd:163 _stacked_stairs
- src/debug/buildcheck.gd:204 _extras
- src/debug/buildcheck.gd:242 _stacked
- src/debug/buildcheck.gd:263 _edges
- src/debug/buildcheck.gd:301 _snap_place
- src/debug/buildcheck.gd:317 _edge_toward
- src/debug/buildcheck.gd:327 _top_near
- src/debug/buildcheck.gd:334 _side_of
- src/debug/buildcheck.gd:339 _house
- src/debug/buildcheck.gd:513 _windows

## src/debug/camcheck.gd (87 lines) — Camera check (F807): builds a small stone room up in the air, stands the dwarf inside and takes pictures from
- src/debug/camcheck.gd:11 _ready
- src/debug/camcheck.gd:20 _wait
- src/debug/camcheck.gd:24 _shot
- src/debug/camcheck.gd:29 _place
- src/debug/camcheck.gd:34 _run

## src/debug/carrycheck.gd (42 lines) — Carry check (F793, owner Nov 23): photos of the weight dial above hunger + thirst, light (green),
- src/debug/carrycheck.gd:10 _ready
- src/debug/carrycheck.gd:19 _wait
- src/debug/carrycheck.gd:23 _shot
- src/debug/carrycheck.gd:28 _run

## src/debug/cavecheck.gd (192 lines) — Cave check (owner's cave-floor notes, Nov 19: F404-F407, F350): starts a fresh world and photographs the Rebui
- src/debug/cavecheck.gd:11 _ready
- src/debug/cavecheck.gd:20 _wait
- src/debug/cavecheck.gd:24 _shot
- src/debug/cavecheck.gd:29 _run
- src/debug/cavecheck.gd:165 _floor
- src/debug/cavecheck.gd:170 _open_spot_near
- src/debug/cavecheck.gd:181 _teleport

## src/debug/cindercheck.gd (580 lines) — Robot (F988, Dec 4): Cinderhold Foundry's three star traps in the real game. In Dungeon 12's test world the dw
- src/debug/cindercheck.gd:31 _process
- src/debug/cindercheck.gd:64 _physics_process
- src/debug/cindercheck.gd:75 _ready
- src/debug/cindercheck.gd:85 _wait
- src/debug/cindercheck.gd:89 _shot
- src/debug/cindercheck.gd:96 _thing
- src/debug/cindercheck.gd:110 _run
- src/debug/cindercheck.gd:202 _small_traps
- src/debug/cindercheck.gd:229 _stand
- src/debug/cindercheck.gd:251 _king
- src/debug/cindercheck.gd:269 _king_feet
- src/debug/cindercheck.gd:330 _fps
- src/debug/cindercheck.gd:469 _measure
- src/debug/cindercheck.gd:495 _part_key
- src/debug/cindercheck.gd:509 _captain
- src/debug/cindercheck.gd:555 _clear_creatures
- src/debug/cindercheck.gd:564 _lid

## src/debug/claude_test.gd (106 lines) — Marks games that Claude starts for testing (owner, Nov 19), so the owner can tell them apart
- src/debug/claude_test.gd:1 ClaudeTest
- src/debug/claude_test.gd:25 active
- src/debug/claude_test.gd:41 what
- src/debug/claude_test.gd:47 world_name
- src/debug/claude_test.gd:55 clean_old_worlds
- src/debug/claude_test.gd:70 _ready

## src/debug/climbcheck.gd (98 lines) — Robot (Nov 20, creature climbing F474/F475): a Cave Spider and a Rock Snail on the ceiling near the start, a R
- src/debug/climbcheck.gd:11 _physics_process
- src/debug/climbcheck.gd:17 _ready
- src/debug/climbcheck.gd:25 _shot
- src/debug/climbcheck.gd:31 _ray
- src/debug/climbcheck.gd:36 _run

## src/debug/dashcheck.gd (83 lines) — Robot (Nov 23, dash/dodge roll F798): holds the real "dodge" input (Ctrl) for a long dash, like the owner's
- src/debug/dashcheck.gd:16 _ready
- src/debug/dashcheck.gd:24 _sim_now
- src/debug/dashcheck.gd:28 _photo
- src/debug/dashcheck.gd:37 _run

## src/debug/democheck.gd (89 lines) — F311 check: in the demo, a sealed dungeon's way in is shut (no gap to slip through) and says "in the full game
- src/debug/democheck.gd:10 _ready
- src/debug/democheck.gd:20 _wait
- src/debug/democheck.gd:24 _shot
- src/debug/democheck.gd:29 _run

## src/debug/dungeon_test_start.gd (420 lines) — "Test the dungeon" (owner, Nov 19): the dev-only start menu button makes a new world, then this puts the dwarf
- src/debug/dungeon_test_start.gd:37 _ready
- src/debug/dungeon_test_start.gd:44 _run
- src/debug/dungeon_test_start.gd:208 _pell_walks
- src/debug/dungeon_test_start.gd:292 _walk_rails
- src/debug/dungeon_test_start.gd:325 _walk_drips
- src/debug/dungeon_test_start.gd:370 _name_tag
- src/debug/dungeon_test_start.gd:388 _arg_views
- src/debug/dungeon_test_start.gd:400 _pour_now
- src/debug/dungeon_test_start.gd:412 _free_cam

## src/debug/dungeoncam.gd (107 lines) — Camera check (F766, owner Nov 23): the dwarf stands with his back to a dungeon wall, then to cave rock, and th
- src/debug/dungeoncam.gd:11 _ready
- src/debug/dungeoncam.gd:21 _wait
- src/debug/dungeoncam.gd:25 _shot
- src/debug/dungeoncam.gd:31 _nearest_wall
- src/debug/dungeoncam.gd:61 _back_to
- src/debug/dungeoncam.gd:76 _run

## src/debug/dungeoncheck.gd (93 lines) — Dungeon check: starts a fresh world, takes the dwarf to the first dungeon (Mossgate Hold) and photographs the 
- src/debug/dungeoncheck.gd:11 _ready
- src/debug/dungeoncheck.gd:20 _wait
- src/debug/dungeoncheck.gd:24 _run
- src/debug/dungeoncheck.gd:80 _teleport

## src/debug/dwarf_studio.gd (676 lines) — Photo studio for the dwarf: bright even light, front + side cameras, a few poses
- src/debug/dwarf_studio.gd:12 _init
- src/debug/dwarf_studio.gd:47 _wait
- src/debug/dwarf_studio.gd:51 _view
- src/debug/dwarf_studio.gd:56 _shot
- src/debug/dwarf_studio.gd:62 _both
- src/debug/dwarf_studio.gd:69 _run
- src/debug/dwarf_studio.gd:226 _running_test
- src/debug/dwarf_studio.gd:263 _tool_strikes
- src/debug/dwarf_studio.gd:314 _grip_check
- src/debug/dwarf_studio.gd:337 _far_end
- src/debug/dwarf_studio.gd:350 _sword_test
- src/debug/dwarf_studio.gd:369 _rot_lineup
- src/debug/dwarf_studio.gd:393 _fire_test
- src/debug/dwarf_studio.gd:421 _anim_sheet
- src/debug/dwarf_studio.gd:446 _props_test
- src/debug/dwarf_studio.gd:471 _monster_lineup
- src/debug/dwarf_studio.gd:489 _armor_lineup
- src/debug/dwarf_studio.gd:516 _three_lineup
- src/debug/dwarf_studio.gd:558 _creature
- src/debug/dwarf_studio.gd:569 _aim
- src/debug/dwarf_studio.gd:574 _creature_shoot
- src/debug/dwarf_studio.gd:653 _variety_shoot

## src/debug/free_cam.gd (88 lines) — F1137 (owner, Dec 4): a free camera for screenshots, dev builds only (F4).
- src/debug/free_cam.gd:1 FreeCam
- src/debug/free_cam.gd:20 _init
- src/debug/free_cam.gd:26 _ready
- src/debug/free_cam.gd:48 leave
- src/debug/free_cam.gd:58 _apply_look
- src/debug/free_cam.gd:63 _input
- src/debug/free_cam.gd:77 _process
- src/debug/free_cam.gd:84 step

## src/debug/freeze_watch.gd (291 lines) — Writes slowdowns and freezes into the game's log, so a play session's log says what happened (owner, Nov 17:
- src/debug/freeze_watch.gd:1 FreezeWatch
- src/debug/freeze_watch.gd:39 open_player_file
- src/debug/freeze_watch.gd:44 _say
- src/debug/freeze_watch.gd:59 _ready
- src/debug/freeze_watch.gd:72 _exit_tree
- src/debug/freeze_watch.gd:79 time_part
- src/debug/freeze_watch.gd:100 _on_physics_frame
- src/debug/freeze_watch.gd:105 _on_process_frame
- src/debug/freeze_watch.gd:111 _on_post_draw
- src/debug/freeze_watch.gd:117 _on_pre_draw
- src/debug/freeze_watch.gd:150 _process
- src/debug/freeze_watch.gd:170 _low_check
- src/debug/freeze_watch.gd:214 _gpu_users
- src/debug/freeze_watch.gd:222 _gpu_users_from
- src/debug/freeze_watch.gd:231 _count_others
- src/debug/freeze_watch.gd:257 _tally
- src/debug/freeze_watch.gd:269 _watch
- src/debug/freeze_watch.gd:290 _clock

## src/debug/gemcheck.gd (175 lines) — Gem check (Mac gem rebuild, Nov 20; docs/design/gems.md): in a real game, combine 3 Rough gems at a Gem Bench,
- src/debug/gemcheck.gd:13 _ready
- src/debug/gemcheck.gd:22 _wait
- src/debug/gemcheck.gd:26 _shot
- src/debug/gemcheck.gd:31 _say
- src/debug/gemcheck.gd:35 _run
- src/debug/gemcheck.gd:50 _ahead
- src/debug/gemcheck.gd:59 _gem_bench
- src/debug/gemcheck.gd:90 _snail
- src/debug/gemcheck.gd:101 _attack
- src/debug/gemcheck.gd:116 _snail_poison
- src/debug/gemcheck.gd:135 _fire_through_block

## src/debug/ghostcheck.gd (133 lines) — Robot (Nov 22): the dungeon ghosts in the real game (Ghost). In the dungeon test world, in front of Mossgate's
- src/debug/ghostcheck.gd:12 _physics_process
- src/debug/ghostcheck.gd:18 _ready
- src/debug/ghostcheck.gd:26 _shot
- src/debug/ghostcheck.gd:32 _run
- src/debug/ghostcheck.gd:126 _look

## src/debug/glowcheck.gd (55 lines) — Lantern glow check (F1332, owner Dec 11: from behind "the dwarf is dark, only the shield rim is lit"): starts 
- src/debug/glowcheck.gd:11 _ready
- src/debug/glowcheck.gd:21 _wait
- src/debug/glowcheck.gd:25 _shot
- src/debug/glowcheck.gd:30 _run

## src/debug/guidecheck.gd (88 lines) — Guide check (F103): photographs the "Next:" goal line under the compass, and the hover note on a missing
- src/debug/guidecheck.gd:10 _ready
- src/debug/guidecheck.gd:19 _wait
- src/debug/guidecheck.gd:23 _shot
- src/debug/guidecheck.gd:28 _run
- src/debug/guidecheck.gd:73 _put

## src/debug/iron_king_anim_export.gd (391 lines) — Records the Iron King doing every attack (F981) into one 3D file with animations, for the owner's 3D page
- src/debug/iron_king_anim_export.gd:1 IronKingAnimExport
- src/debug/iron_king_anim_export.gd:42 _sword_probe
- src/debug/iron_king_anim_export.gd:66 run
- src/debug/iron_king_anim_export.gd:85 _settle
- src/debug/iron_king_anim_export.gd:94 _record
- src/debug/iron_king_anim_export.gd:151 _dissolve
- src/debug/iron_king_anim_export.gd:165 _sample
- src/debug/iron_king_anim_export.gd:207 _mats
- src/debug/iron_king_anim_export.gd:217 _export
- src/debug/iron_king_anim_export.gd:311 _all_names
- src/debug/iron_king_anim_export.gd:320 _animation
- src/debug/iron_king_anim_export.gd:357 _node_tracks
- src/debug/iron_king_anim_export.gd:366 _key
- src/debug/iron_king_anim_export.gd:372 _first_sk
- src/debug/iron_king_anim_export.gd:380 _first_rigid
- src/debug/iron_king_anim_export.gd:388 _own

## src/debug/iron_king_show.gd (352 lines) — The Iron King's moves test (F981, owner Nov 28: "moves test first"). Dev only, launched with `ironking`.
- src/debug/iron_king_show.gd:1 IronKingShow
- src/debug/iron_king_show.gd:35 _ready
- src/debug/iron_king_show.gd:55 _run
- src/debug/iron_king_show.gd:112 _save_3d
- src/debug/iron_king_show.gd:162 _process
- src/debug/iron_king_show.gd:225 _hands_probe
- src/debug/iron_king_show.gd:266 _on_hit
- src/debug/iron_king_show.gd:281 _on_struck
- src/debug/iron_king_show.gd:289 _face
- src/debug/iron_king_show.gd:295 _snap
- src/debug/iron_king_show.gd:312 _save
- src/debug/iron_king_show.gd:317 _build_floor
- src/debug/iron_king_show.gd:347 _snap_fade

## src/debug/jumpcheck.gd (83 lines) — Robot (Nov 23, jump animation F807/F798): sprints forward then jumps (a real running "long jump").
- src/debug/jumpcheck.gd:18 _ready
- src/debug/jumpcheck.gd:26 _sim_now
- src/debug/jumpcheck.gd:30 _photo
- src/debug/jumpcheck.gd:39 _run

## src/debug/kings_guard_probe.gd (215 lines) — Measures a King's Guard's hold, frame by frame (F985 round 6, owner Nov 30: "his hand doesn't hold the axe", "
- src/debug/kings_guard_probe.gd:1 KingsGuardProbe
- src/debug/kings_guard_probe.gd:14 probe
- src/debug/kings_guard_probe.gd:163 _picks
- src/debug/kings_guard_probe.gd:214 _off_axis

## src/debug/kings_guard_shield_probe.gd (98 lines) — Finds guard 1's armour that pokes into or through his shield (F985 round 7, owner Nov 30: "a round lump pokes
- src/debug/kings_guard_shield_probe.gd:1 KingsGuardShieldProbe
- src/debug/kings_guard_shield_probe.gd:10 probe

## src/debug/kings_guard_show.gd (589 lines) — The King's Guard looks show (F985, owner Nov 29). Dev only, launched with `kingsguard`.
- src/debug/kings_guard_show.gd:1 KingsGuardShow
- src/debug/kings_guard_show.gd:25 _ready
- src/debug/kings_guard_show.gd:41 _run
- src/debug/kings_guard_show.gd:87 _shield_probe
- src/debug/kings_guard_show.gd:96 _cam
- src/debug/kings_guard_show.gd:109 _take_shots
- src/debug/kings_guard_show.gd:139 _save_moves
- src/debug/kings_guard_show.gd:197 _print_probes
- src/debug/kings_guard_show.gd:217 _moves
- src/debug/kings_guard_show.gd:221 _lights
- src/debug/kings_guard_show.gd:226 _pose_shots
- src/debug/kings_guard_show.gd:267 _snap
- src/debug/kings_guard_show.gd:272 _weapon
- src/debug/kings_guard_show.gd:276 _secs
- src/debug/kings_guard_show.gd:294 _keep_bones
- src/debug/kings_guard_show.gd:331 _hand_meshes
- src/debug/kings_guard_show.gd:347 _record
- src/debug/kings_guard_show.gd:409 _to_rest
- src/debug/kings_guard_show.gd:457 _save_guard
- src/debug/kings_guard_show.gd:563 _build_floor

## src/debug/kitcheck.gd (216 lines) — Kit check (Claude 2, art): builds one small house in each Zone 1 building style with the hand-made
- src/debug/kitcheck.gd:12 _ready
- src/debug/kitcheck.gd:21 _wait
- src/debug/kitcheck.gd:25 _shot
- src/debug/kitcheck.gd:30 _place
- src/debug/kitcheck.gd:35 _look
- src/debug/kitcheck.gd:47 _house
- src/debug/kitcheck.gd:93 _run
- src/debug/kitcheck.gd:150 _stations
- src/debug/kitcheck.gd:180 _triangles
- src/debug/kitcheck.gd:197 _doors

## src/debug/laddercheck.gd (90 lines) — Robot (Nov 25, F845): climbs every built ladder near the start in a ruin test world, the way you do (hold forw
- src/debug/laddercheck.gd:12 _ready
- src/debug/laddercheck.gd:22 _wait
- src/debug/laddercheck.gd:26 _shot
- src/debug/laddercheck.gd:33 _stand_side
- src/debug/laddercheck.gd:44 _run

## src/debug/lookdev.gd (566 lines) — Look test: visits a few fixed spots (Mossy spawn, a ruin, the great hall, the Fungal Jungle),
- src/debug/lookdev.gd:19 _ore_shots
- src/debug/lookdev.gd:78 _ready
- src/debug/lookdev.gd:97 _process
- src/debug/lookdev.gd:102 _wait
- src/debug/lookdev.gd:106 _shot
- src/debug/lookdev.gd:111 _teleport
- src/debug/lookdev.gd:129 _portrait
- src/debug/lookdev.gd:145 _wall_shot
- src/debug/lookdev.gd:174 _plant_shots
- src/debug/lookdev.gd:213 _cover_shots
- src/debug/lookdev.gd:272 _clear_view
- src/debug/lookdev.gd:291 _kind_shots
- src/debug/lookdev.gd:439 _nearest_room
- src/debug/lookdev.gd:452 _lamp_shot
- src/debug/lookdev.gd:473 _run

## src/debug/mapcheck.gd (73 lines) — Robot (F1167-F1170, Dec 5): pictures of the map with the group's own markers, the "name your marker" card, the
- src/debug/mapcheck.gd:10 _ready
- src/debug/mapcheck.gd:20 _wait
- src/debug/mapcheck.gd:24 _shot
- src/debug/mapcheck.gd:30 _run

## src/debug/menucheck.gd (107 lines) — Menu check (menu overhaul, owner F187): fills the bag with a few things, then photographs the bag +
- src/debug/menucheck.gd:10 _ready
- src/debug/menucheck.gd:19 _wait
- src/debug/menucheck.gd:23 _shot
- src/debug/menucheck.gd:28 _run
- src/debug/menucheck.gd:86 _put

## src/debug/minercheck.gd (152 lines) — Robot (Nov 20): the skeleton miners in the real game. In the dungeon test world, on the cave floor in front of
- src/debug/minercheck.gd:12 _physics_process
- src/debug/minercheck.gd:18 _ready
- src/debug/minercheck.gd:26 _shot
- src/debug/minercheck.gd:32 _run
- src/debug/minercheck.gd:145 _report

## src/debug/monster_arena.gd (952 lines) — The Monster Arena (owner, Nov 23): a dev-only test place. A flat grey floor high above the cave with ONE of ev
- src/debug/monster_arena.gd:1 MonsterArena
- src/debug/monster_arena.gd:52 layout
- src/debug/monster_arena.gd:62 _ready
- src/debug/monster_arena.gd:67 _run
- src/debug/monster_arena.gd:166 _warden_fight_check
- src/debug/monster_arena.gd:185 _summon_all_check
- src/debug/monster_arena.gd:227 _guard_death_shots
- src/debug/monster_arena.gd:262 icon_for
- src/debug/monster_arena.gd:275 _make_icons
- src/debug/monster_arena.gd:352 _golem_shots
- src/debug/monster_arena.gd:395 _ailment_shots
- src/debug/monster_arena.gd:419 _dwarf_ailment_shots
- src/debug/monster_arena.gd:467 _build_floor
- src/debug/monster_arena.gd:496 _build_menu
- src/debug/monster_arena.gd:613 _unhandled_input
- src/debug/monster_arena.gd:633 _update_fight_text
- src/debug/monster_arena.gd:638 reset_all
- src/debug/monster_arena.gd:650 clear_all
- src/debug/monster_arena.gd:662 summon
- src/debug/monster_arena.gd:678 summon_again
- src/debug/monster_arena.gd:683 _clear_pressed
- src/debug/monster_arena.gd:688 _update_summon_text
- src/debug/monster_arena.gd:697 _spawn
- src/debug/monster_arena.gd:725 toggle_fight_back
- src/debug/monster_arena.gd:736 _heal_everyone
- src/debug/monster_arena.gd:742 give_all_food
- src/debug/monster_arena.gd:770 heal_me
- src/debug/monster_arena.gd:781 to_start
- src/debug/monster_arena.gd:787 toggle_god
- src/debug/monster_arena.gd:796 _update_god_text
- src/debug/monster_arena.gd:800 _on_hp_slider
- src/debug/monster_arena.gd:806 _hold_health
- src/debug/monster_arena.gd:815 _process
- src/debug/monster_arena.gd:823 _build_summon_column
- src/debug/monster_arena.gd:879 _picker
- src/debug/monster_arena.gd:897 _gear_changed
- src/debug/monster_arena.gd:920 put_weapon
- src/debug/monster_arena.gd:938 put_shield
- src/debug/monster_arena.gd:949 put_armour

## src/debug/monster_export.gd (129 lines) — Saves the creatures as 3D files (.glb) so they can be looked at outside the game
- src/debug/monster_export.gd:34 _init
- src/debug/monster_export.gd:42 _run
- src/debug/monster_export.gd:88 _drop_hidden
- src/debug/monster_export.gd:95 _habitat
- src/debug/monster_export.gd:105 _plain_materials

## src/debug/nan_watch.gd (39 lines) — A lookout for "broken numbers" (Claude, Nov 19): the owner's log had ~1,300 "Vector3 cannot be normalized" war
- src/debug/nan_watch.gd:1 NanWatch
- src/debug/nan_watch.gd:16 _process

## src/debug/netcheck.gd (307 lines) — Co-op robot test. Start two copies of the game:
- src/debug/netcheck.gd:23 _ready
- src/debug/netcheck.gd:36 _wait
- src/debug/netcheck.gd:40 _run
- src/debug/netcheck.gd:55 _stress_client
- src/debug/netcheck.gd:74 _stress_host
- src/debug/netcheck.gd:113 _run_client
- src/debug/netcheck.gd:208 _run_host
- src/debug/netcheck.gd:296 _report
- src/debug/netcheck.gd:301 _ready_to_fight
- src/debug/netcheck.gd:306 _want_door

## src/debug/outpostcheck.gd (71 lines) — Outpost check: starts a fresh world, moves the dwarf to the Fallen Outpost's cavern (so its rock loads and the
- src/debug/outpostcheck.gd:10 _ready
- src/debug/outpostcheck.gd:19 _wait
- src/debug/outpostcheck.gd:23 _run
- src/debug/outpostcheck.gd:60 _teleport

## src/debug/perfcheck.gd (1354 lines) — Speed check: turns off the frame cap (vsync), stands in the first big cavern and measures
- src/debug/perfcheck.gd:10 _ready
- src/debug/perfcheck.gd:20 _wait
- src/debug/perfcheck.gd:26 _measure
- src/debug/perfcheck.gd:55 frame_stats
- src/debug/perfcheck.gd:65 _line
- src/debug/perfcheck.gd:71 _run
- src/debug/perfcheck.gd:278 dungeon_room_spot
- src/debug/perfcheck.gd:291 _pick_dungeon
- src/debug/perfcheck.gd:302 hall_spot
- src/debug/perfcheck.gd:311 stamp_big_base
- src/debug/perfcheck.gd:329 _base_why
- src/debug/perfcheck.gd:401 _pipes
- src/debug/perfcheck.gd:408 _shader_tour
- src/debug/perfcheck.gd:455 _warmup
- src/debug/perfcheck.gd:496 _Stamp
- src/debug/perfcheck.gd:520 _tw_scan
- src/debug/perfcheck.gd:527 _tw_step_all
- src/debug/perfcheck.gd:601 _hitch_start
- src/debug/perfcheck.gd:666 _hitch_loop
- src/debug/perfcheck.gd:721 _split_process
- src/debug/perfcheck.gd:762 _lantern_modes
- src/debug/perfcheck.gd:785 _tri_census
- src/debug/perfcheck.gd:849 _split_avg
- src/debug/perfcheck.gd:920 _zone_tour
- src/debug/perfcheck.gd:967 _zone_arrive
- src/debug/perfcheck.gd:986 _room_tour
- src/debug/perfcheck.gd:1014 _approach_tour
- src/debug/perfcheck.gd:1066 _hitch_walk
- src/debug/perfcheck.gd:1090 _spawn_cost
- src/debug/perfcheck.gd:1147 _fight
- src/debug/perfcheck.gd:1204 _looks_cost
- src/debug/perfcheck.gd:1246 _hitches
- src/debug/perfcheck.gd:1305 _spot_tour
- src/debug/perfcheck.gd:1340 _preset_sweep

## src/debug/photo.gd (370 lines) — Steam photographer (Nov 30): rides along with a start robot and shoots store pictures, no HUD, a bit brighter.
- src/debug/photo.gd:22 _ready
- src/debug/photo.gd:39 _wait
- src/debug/photo.gd:43 _run
- src/debug/photo.gd:84 _set_up
- src/debug/photo.gd:113 _place_dwarf
- src/debug/photo.gd:122 _around_ruin
- src/debug/photo.gd:171 _in_dungeon
- src/debug/photo.gd:222 _clear_spot
- src/debug/photo.gd:253 _ray
- src/debug/photo.gd:259 _around_dwarf
- src/debug/photo.gd:273 _floor_of
- src/debug/photo.gd:278 _hide_tags
- src/debug/photo.gd:284 _subject_at
- src/debug/photo.gd:314 _shoot
- src/debug/photo.gd:332 _grove_round
- src/debug/photo.gd:363 _built_over

## src/debug/ragdoll_room.gd (69 lines) — Test room for big hits (F237): a floor, a wall, a dwarf thrown from a different side every 3.5 s.
- src/debug/ragdoll_room.gd:10 _init
- src/debug/ragdoll_room.gd:18 _block
- src/debug/ragdoll_room.gd:36 _run
- src/debug/ragdoll_room.gd:68 _shot

## src/debug/reach_map.gd (100 lines) — Every spot the dwarf's body can walk to from a start (F783, Nov 23): a flood fill in 25 cm steps using the bod
- src/debug/reach_map.gd:1 ReachMap
- src/debug/reach_map.gd:17 step
- src/debug/reach_map.gd:47 flood
- src/debug/reach_map.gd:73 distance
- src/debug/reach_map.gd:83 flight_ends
- src/debug/reach_map.gd:90 name_of
- src/debug/reach_map.gd:99 _key

## src/debug/ruin_test_start.gd (381 lines) — The dev "Ruins" test worlds (owner, Nov 21; RuinTests): waits for the ruin to stand, puts the dwarf beside its
- src/debug/ruin_test_start.gd:14 _ready
- src/debug/ruin_test_start.gd:19 _run
- src/debug/ruin_test_start.gd:77 _process
- src/debug/ruin_test_start.gd:86 _rebuild
- src/debug/ruin_test_start.gd:96 _robot_shots
- src/debug/ruin_test_start.gd:128 _measure
- src/debug/ruin_test_start.gd:152 _perf_line
- src/debug/ruin_test_start.gd:160 _hammer_perf
- src/debug/ruin_test_start.gd:189 _slow_perf
- src/debug/ruin_test_start.gd:242 _perf
- src/debug/ruin_test_start.gd:372 _shot

## src/debug/ruin_tests.gd (39 lines) — The dev "Ruins" test worlds (owner, Nov 21): one small cave with one ruin in it, the dwarf at its Rebuilding C
- src/debug/ruin_tests.gd:1 RuinTests
- src/debug/ruin_tests.gd:27 of_layout
- src/debug/ruin_tests.gd:35 of_key

## src/debug/ruincheck.gd (60 lines) — Ruin check: visits old dwarf stonework (ruins, column rows, the Great Hall) and takes a
- src/debug/ruincheck.gd:10 _ready
- src/debug/ruincheck.gd:19 _wait
- src/debug/ruincheck.gd:23 _run

## src/debug/savecheck.gd (49 lines) — Save robot test, in two runs:
- src/debug/savecheck.gd:10 _ready
- src/debug/savecheck.gd:18 _wait
- src/debug/savecheck.gd:22 _run

## src/debug/scroll_show.gd (43 lines) — F1130: shows the 5 ways a king's page can open (ScrollReveal.STYLES), one after another, then quits. Dev only:
- src/debug/scroll_show.gd:14 _initialize
- src/debug/scroll_show.gd:35 _run

## src/debug/shaftcheck.gd (110 lines) — Robot (Nov 29, F983): pictures inside a few old mineshafts (looking down the tunnel at the timber), then stand
- src/debug/shaftcheck.gd:11 _ready
- src/debug/shaftcheck.gd:21 _wait
- src/debug/shaftcheck.gd:25 _shot
- src/debug/shaftcheck.gd:32 _go
- src/debug/shaftcheck.gd:49 _run

## src/debug/skillscheck.gd (55 lines) — Skills window check (owner's mock-up, Nov 19): a level-18 dwarf with a few perks and skills,
- src/debug/skillscheck.gd:10 _ready
- src/debug/skillscheck.gd:19 _wait
- src/debug/skillscheck.gd:23 _shot
- src/debug/skillscheck.gd:28 _run

## src/debug/spirecheck.gd (80 lines) — Spire check (F479): starts a fresh world, moves the dwarf to the Lantern Spire's cavern (so its rock loads and
- src/debug/spirecheck.gd:10 _ready
- src/debug/spirecheck.gd:19 _wait
- src/debug/spirecheck.gd:23 _run
- src/debug/spirecheck.gd:69 _teleport

## src/debug/startcheck.gd (161 lines) — Start check: plays the first minutes of a real new game by itself (feedback F10/F11) and
- src/debug/startcheck.gd:12 _ready
- src/debug/startcheck.gd:21 _wait
- src/debug/startcheck.gd:25 _shot
- src/debug/startcheck.gd:30 _say
- src/debug/startcheck.gd:34 _face
- src/debug/startcheck.gd:40 _run
- src/debug/startcheck.gd:156 _finish

## src/debug/steamshots.gd (130 lines) — Steam shots: store-page pictures at full window size, no HUD (owner, Nov 18: dwarf facing the camera with the
- src/debug/steamshots.gd:12 _ready
- src/debug/steamshots.gd:21 _wait
- src/debug/steamshots.gd:25 _run
- src/debug/steamshots.gd:112 _floor
- src/debug/steamshots.gd:116 _mesh_around
- src/debug/steamshots.gd:123 _shoot

## src/debug/stuncheck.gd (93 lines) — Robot (F1133, dwarf stun): fills your stun meter to 85% (the warning: throbbing circle, hazy edges, ringing),
- src/debug/stuncheck.gd:11 _ready
- src/debug/stuncheck.gd:19 _photo
- src/debug/stuncheck.gd:27 _run
- src/debug/stuncheck.gd:73 _arrows

## src/debug/tower_walk.gd (179 lines) — Robot (Nov 23, F783/F781/F803): walks the REAL dwarf (its own body, its own camera) over every flight of stair
- src/debug/tower_walk.gd:17 run
- src/debug/tower_walk.gd:54 _flight_path
- src/debug/tower_walk.gd:68 _walk
- src/debug/tower_walk.gd:132 _blockers
- src/debug/tower_walk.gd:151 _reach
- src/debug/tower_walk.gd:175 _note

## src/debug/towercheck.gd (68 lines) — Tower check (F254): starts a fresh world, waits until the ruined Stone Watchtower in the first cave is built,
- src/debug/towercheck.gd:10 _ready
- src/debug/towercheck.gd:19 _wait
- src/debug/towercheck.gd:23 _run
- src/debug/towercheck.gd:57 _teleport

## src/debug/trailcheck.gd (104 lines) — Trail check (F870 step 5): photos of the old road near the start (and its bricks close up, F900), old stones, 
- src/debug/trailcheck.gd:9 _ready
- src/debug/trailcheck.gd:18 _wait
- src/debug/trailcheck.gd:22 _shot
- src/debug/trailcheck.gd:27 _run
- src/debug/trailcheck.gd:81 _look_along

## src/debug/turncheck.gd (83 lines) — Turn check (F397, owner Nov 19): holds a workbench, taps Q and holds Q, and writes down how far
- src/debug/turncheck.gd:10 _ready
- src/debug/turncheck.gd:19 _wait
- src/debug/turncheck.gd:23 _shot
- src/debug/turncheck.gd:28 _deg
- src/debug/turncheck.gd:32 _run
- src/debug/turncheck.gd:74 _tap

## src/demo.gd (48 lines) — The Steam Next Fest demo (F311, docs/design/DEMO-PLAN.md). One game, two builds: the "Windows Demo" export pre
- src/demo.gd:1 Demo
- src/demo.gd:20 on
- src/demo.gd:27 steam_app_id
- src/demo.gd:32 dungeon_sealed
- src/demo.gd:42 last_dungeon
- src/demo.gd:47 time_left

## src/items/crafting.gd (84 lines) — Crafting with a bag (and later, nearby chests). All-or-nothing: if anything is missing,
- src/items/crafting.gd:1 Crafting
- src/items/crafting.gd:6 missing
- src/items/crafting.gd:17 can_craft
- src/items/crafting.gd:24 craft
- src/items/crafting.gd:36 _fits
- src/items/crafting.gd:48 plan
- src/items/crafting.gd:60 _need_inputs
- src/items/crafting.gd:68 _take
- src/items/crafting.gd:79 _maker_of

## src/items/drop.gd (145 lines) — A chunk of stuff that fell out of the rock. It bounces on the floor, and when
- src/items/drop.gd:1 Drop
- src/items/drop.gd:34 _ready
- src/items/drop.gd:72 _dress_kings_key
- src/items/drop.gd:89 look_scale_of
- src/items/drop.gd:95 _mesh_for
- src/items/drop.gd:108 _physics_process
- src/items/drop.gd:141 pickup_refused

## src/items/durability.gd (61 lines) — Tools and weapons wear out (Nov 20; Quick Fix repairs anywhere, Thrifty makes gear wear slower).
- src/items/durability.gd:1 Durability
- src/items/durability.gd:15 wears
- src/items/durability.gd:19 max_uses
- src/items/durability.gd:23 used
- src/items/durability.gd:27 left
- src/items/durability.gd:31 broken
- src/items/durability.gd:36 fraction
- src/items/durability.gd:41 wear
- src/items/durability.gd:51 needs_repair
- src/items/durability.gd:56 status_text

## src/items/equip_time.gd (24 lines) — How long putting something on takes (F826, owner Nov 23: "like Valheim"). While the ring fills you walk very
- src/items/equip_time.gd:1 EquipTime
- src/items/equip_time.gd:11 seconds_for
- src/items/equip_time.gd:16 seconds_off
- src/items/equip_time.gd:21 progress

## src/items/inventory.gd (411 lines) — Inventory: the hotbar (slots 0-8, keys 1-9) plus the bag (slots 9-38).
- src/items/inventory.gd:1 Inventory
- src/items/inventory.gd:30 _init
- src/items/inventory.gd:37 equip_index
- src/items/inventory.gd:41 is_equip_index
- src/items/inventory.gd:45 is_pack_index
- src/items/inventory.gd:50 equip_slot_for
- src/items/inventory.gd:61 equipped
- src/items/inventory.gd:67 worn_slot
- src/items/inventory.gd:81 is_worn
- src/items/inventory.gd:88 add_worn
- src/items/inventory.gd:99 set_worn
- src/items/inventory.gd:125 equip_problem
- src/items/inventory.gd:143 toggle_equip
- src/items/inventory.gd:159 take_slot
- src/items/inventory.gd:173 best_of_kind
- src/items/inventory.gd:184 pack_open
- src/items/inventory.gd:189 _carry
- src/items/inventory.gd:195 add
- src/items/inventory.gd:228 count_of
- src/items/inventory.gd:238 remove
- src/items/inventory.gd:266 get_slot
- src/items/inventory.gd:271 fits
- src/items/inventory.gd:286 swap
- src/items/inventory.gd:297 swap_allowed
- src/items/inventory.gd:312 split
- src/items/inventory.gd:328 quick_move
- src/items/inventory.gd:355 _pack_slots_empty
- src/items/inventory.gd:363 to_data
- src/items/inventory.gd:367 load_data
- src/items/inventory.gd:379 _split_big_stacks
- src/items/inventory.gd:396 hand_slots_out

## src/items/item_weights.gd (153 lines) — Carry weight (owner, Nov 23, F793; choices in docs/decisions/2026-11-23-carry-weight.md).
- src/items/item_weights.gd:1 ItemWeights
- src/items/item_weights.gd:73 weight
- src/items/item_weights.gd:84 default_stack
- src/items/item_weights.gd:90 _kind_row
- src/items/item_weights.gd:95 is_unsorted
- src/items/item_weights.gd:103 total
- src/items/item_weights.gd:114 bonus
- src/items/item_weights.gd:122 limits
- src/items/item_weights.gd:128 load_of
- src/items/item_weights.gd:135 speed_mult
- src/items/item_weights.gd:145 for_player
- src/items/item_weights.gd:152 pretty

## src/items/items.gd (353 lines) — The list of every item in the game, and what it is.
- src/items/items.gd:1 Items
- src/items/items.gd:256 _data
- src/items/items.gd:283 exists
- src/items/items.gd:287 info
- src/items/items.gd:291 stack_size
- src/items/items.gd:295 display_name
- src/items/items.gd:299 color
- src/items/items.gd:303 short_label
- src/items/items.gd:313 icon
- src/items/items.gd:322 kind
- src/items/items.gd:327 dig_power
- src/items/items.gd:332 tier
- src/items/items.gd:338 boost
- src/items/items.gd:343 rank
- src/items/items.gd:348 fuel_seconds
- src/items/items.gd:352 ids

## src/items/recipes.gd (399 lines) — Every recipe (progression doc sections 1.6, 3.2, 4, 5.4, 6, 10.2).
- src/items/recipes.gd:1 Recipes
- src/items/recipes.gd:215 get_recipe
- src/items/recipes.gd:220 station_type
- src/items/recipes.gd:224 for_station
- src/items/recipes.gd:276 how_to_get
- src/items/recipes.gd:289 where_from
- src/items/recipes.gd:313 page_kind
- src/items/recipes.gd:330 page_recipes
- src/items/recipes.gd:359 random_page
- src/items/recipes.gd:373 unlock_hint
- src/items/recipes.gd:386 is_unlocked

## src/items/storage.gd (633 lines) — Storage: chests, graves and Builder's Chests. A helper of the GameAuthority (Authority/Storage),
- src/items/storage.gd:1 Storage
- src/items/storage.gd:23 _ready
- src/items/storage.gd:30 get_box
- src/items/storage.gd:34 box_id_of
- src/items/storage.gd:43 ask_transfer
- src/items/storage.gd:53 ask_place
- src/items/storage.gd:61 _rpc_place
- src/items/storage.gd:68 ask_pick_up
- src/items/storage.gd:78 _rpc_pick_up
- src/items/storage.gd:84 request_pick_up
- src/items/storage.gd:103 ask_store_same
- src/items/storage.gd:111 _rpc_store_same
- src/items/storage.gd:116 request_store_same
- src/items/storage.gd:136 ask_take_all
- src/items/storage.gd:144 _rpc_transfer
- src/items/storage.gd:151 ask_read
- src/items/storage.gd:159 _rpc_read
- src/items/storage.gd:164 request_read
- src/items/storage.gd:181 _rpc_take_all
- src/items/storage.gd:188 request_transfer
- src/items/storage.gd:208 request_place
- src/items/storage.gd:255 _fits
- src/items/storage.gd:263 _move_slot
- src/items/storage.gd:290 request_take_all
- src/items/storage.gd:306 _take_page
- src/items/storage.gd:325 craft_boxes
- src/items/storage.gd:338 craft_stock
- src/items/storage.gd:352 pull_for_craft
- src/items/storage.gd:373 accepts
- src/items/storage.gd:390 _piece_extras
- src/items/storage.gd:399 create_box
- src/items/storage.gd:407 put
- src/items/storage.gd:416 _changed
- src/items/storage.gd:432 _far
- src/items/storage.gd:439 _ev_add_box
- src/items/storage.gd:459 _ev_box
- src/items/storage.gd:473 fill_level
- src/items/storage.gd:482 show_fill
- src/items/storage.gd:492 _ev_remove_box
- src/items/storage.gd:501 _is_furniture
- src/items/storage.gd:506 model_id
- src/items/storage.gd:510 _build_look
- src/items/storage.gd:616 _mat
- src/items/storage.gd:622 snapshot
- src/items/storage.gd:630 load_snapshot

## src/items/upgrades.gd (82 lines) — Gear upgrades +1 to +3 (building polish spec §4).
- src/items/upgrades.gd:1 Upgrades
- src/items/upgrades.gd:18 level
- src/items/upgrades.gd:23 bonus
- src/items/upgrades.gd:27 can_upgrade
- src/items/upgrades.gd:32 display_name
- src/items/upgrades.gd:37 is_metal
- src/items/upgrades.gd:44 station_for
- src/items/upgrades.gd:51 needed_level
- src/items/upgrades.gd:57 material_for
- src/items/upgrades.gd:75 next_cost

## src/main.gd (1695 lines) — Starts a game: makes the cave, the glow, the referee, the dwarf(s) and the screen.
- src/main.gd:62 _ready
- src/main.gd:431 _on_defended
- src/main.gd:441 _start_ruin_test
- src/main.gd:451 _show_menu
- src/main.gd:580 _with_loading
- src/main.gd:606 _plan_ahead_seed
- src/main.gd:611 _prefetch
- src/main.gd:662 _warm_held_models
- src/main.gd:674 _new_world
- src/main.gd:682 pause_action
- src/main.gd:706 _close_menu
- src/main.gd:714 start_game
- src/main.gd:1054 _spawn_dwarf
- src/main.gd:1105 _spawn_spot
- src/main.gd:1119 player_name
- src/main.gd:1125 _peer_key
- src/main.gd:1136 _slot_for
- src/main.gd:1149 _free_slot
- src/main.gd:1156 _on_peer_connected
- src/main.gd:1166 _send_hello
- src/main.gd:1171 _hello
- src/main.gd:1177 _admit
- src/main.gd:1209 _on_peer_disconnected
- src/main.gd:1228 _on_server_disconnected
- src/main.gd:1236 _on_connection_failed
- src/main.gd:1248 pack_welcome
- src/main.gd:1261 unpack_welcome
- src/main.gd:1276 _welcome_piece
- src/main.gd:1297 _welcome
- src/main.gd:1308 _player_joined
- src/main.gd:1319 _make_environment
- src/main.gd:1325 _process
- src/main.gd:1412 saves_world
- src/main.gd:1417 save_now
- src/main.gd:1432 _notification
- src/main.gd:1451 menu_wants_cursor
- src/main.gd:1457 _turn_with_e
- src/main.gd:1473 _unhandled_input
- src/main.gd:1671 _set_bag
- src/main.gd:1677 toggle_free_cam
- src/main.gd:1686 take_screenshot
- src/main.gd:1694 is_ready_to_play

## src/music.gd (181 lines) — The game's music (owner's picks, Nov 25): calm solo tracks while exploring, darker ones in caves and dungeons,
- src/music.gd:1 Music
- src/music.gd:45 stream
- src/music.gd:51 state_for
- src/music.gd:60 hold_time
- src/music.gd:69 fade_db
- src/music.gd:73 ruin_stinger
- src/music.gd:77 _ready
- src/music.gd:88 play_stinger
- src/music.gd:98 _process
- src/music.gd:126 _left
- src/music.gd:133 _look
- src/music.gd:153 _in_cave
- src/music.gd:165 _play

## src/net/demo_end.gd (134 lines) — F311: the end of the Steam Next Fest demo (docs/design/DEMO-PLAN.md). A helper of the GameAuthority, only made
- src/net/demo_end.gd:1 DemoEnd
- src/net/demo_end.gd:20 _ready
- src/net/demo_end.gd:24 _process
- src/net/demo_end.gd:33 ended
- src/net/demo_end.gd:38 tick
- src/net/demo_end.gd:57 _ev_end
- src/net/demo_end.gd:63 check_on_join
- src/net/demo_end.gd:69 show_screen
- src/net/demo_end.gd:117 open_store
- src/net/demo_end.gd:126 _on_leave

## src/net/game_authority.gd (4565 lines) — The referee. Every action that changes the shared world goes through here:
- src/net/game_authority.gd:1 GameAuthority
- src/net/game_authority.gd:113 PlayerState
- src/net/game_authority.gd:209 _enter_tree
- src/net/game_authority.gd:213 _ready
- src/net/game_authority.gd:235 _exit_tree
- src/net/game_authority.gd:240 is_host
- src/net/game_authority.gd:244 local_peer_id
- src/net/game_authority.gd:259 add_player
- src/net/game_authority.gd:279 remove_player
- src/net/game_authority.gd:283 get_player
- src/net/game_authority.gd:292 _rpc_my_vitals
- src/net/game_authority.gd:298 _process
- src/net/game_authority.gd:368 ask_select_slot
- src/net/game_authority.gd:383 ask_hit
- src/net/game_authority.gd:392 ask_hit_boulder
- src/net/game_authority.gd:400 _rpc_hit_boulder
- src/net/game_authority.gd:405 request_hit_boulder
- src/net/game_authority.gd:441 ask_hit_column
- src/net/game_authority.gd:449 _rpc_hit_column
- src/net/game_authority.gd:454 request_hit_column
- src/net/game_authority.gd:489 smash_boulder
- src/net/game_authority.gd:508 smash_column
- src/net/game_authority.gd:529 _ev_column
- src/net/game_authority.gd:535 _ev_boulder
- src/net/game_authority.gd:541 _tick_boulders
- src/net/game_authority.gd:554 ask_chop_pillar
- src/net/game_authority.gd:562 _rpc_chop_pillar
- src/net/game_authority.gd:568 onyx_wood
- src/net/game_authority.gd:574 request_chop_pillar
- src/net/game_authority.gd:624 ask_chop_grove
- src/net/game_authority.gd:632 _rpc_chop_grove
- src/net/game_authority.gd:637 request_chop_grove
- src/net/game_authority.gd:666 _ev_grove_used
- src/net/game_authority.gd:673 _ev_grove_back
- src/net/game_authority.gd:680 _ev_tree_used
- src/net/game_authority.gd:691 _plant_seed
- src/net/game_authority.gd:717 _ev_planted
- src/net/game_authority.gd:723 _tick_trees
- src/net/game_authority.gd:748 _ev_regrow
- src/net/game_authority.gd:756 _ev_grow
- src/net/game_authority.gd:763 ask_break_hanging
- src/net/game_authority.gd:771 _rpc_break_hanging
- src/net/game_authority.gd:776 request_break_hanging
- src/net/game_authority.gd:800 _ev_break_hanging
- src/net/game_authority.gd:818 ask_pick_plant
- src/net/game_authority.gd:826 _rpc_pick_plant
- src/net/game_authority.gd:831 request_pick_plant
- src/net/game_authority.gd:841 ask_harvest
- src/net/game_authority.gd:849 ask_use
- src/net/game_authority.gd:857 ask_body_xp
- src/net/game_authority.gd:865 ask_ability
- src/net/game_authority.gd:873 ask_set_ability_key
- src/net/game_authority.gd:881 ask_respec
- src/net/game_authority.gd:888 ask_buy_perk
- src/net/game_authority.gd:896 ask_poi
- src/net/game_authority.gd:904 ask_socket
- src/net/game_authority.gd:911 ask_unsocket
- src/net/game_authority.gd:919 _rpc_socket
- src/net/game_authority.gd:925 _rpc_unsocket
- src/net/game_authority.gd:931 ask_combine
- src/net/game_authority.gd:939 _rpc_combine
- src/net/game_authority.gd:944 request_combine
- src/net/game_authority.gd:976 ask_homing_stone
- src/net/game_authority.gd:984 _rpc_homing_stone
- src/net/game_authority.gd:990 homing_gems
- src/net/game_authority.gd:1005 request_homing_stone
- src/net/game_authority.gd:1024 request_homing
- src/net/game_authority.gd:1036 ask_homing_cancel
- src/net/game_authority.gd:1044 _rpc_homing_cancel
- src/net/game_authority.gd:1049 _cancel_homing
- src/net/game_authority.gd:1058 _tick_homing
- src/net/game_authority.gd:1082 home_of
- src/net/game_authority.gd:1087 _rpc_go_home
- src/net/game_authority.gd:1091 _go_home_here
- src/net/game_authority.gd:1103 _ev_homing
- src/net/game_authority.gd:1114 _near_kind
- src/net/game_authority.gd:1122 request_socket
- src/net/game_authority.gd:1142 request_unsocket
- src/net/game_authority.gd:1168 taught_recipes
- src/net/game_authority.gd:1176 _ev_learned_blueprint
- src/net/game_authority.gd:1183 _ev_ruin_rebuilt
- src/net/game_authority.gd:1189 _ev_stinger
- src/net/game_authority.gd:1196 _ev_learned
- src/net/game_authority.gd:1203 give_stamina
- src/net/game_authority.gd:1215 _rpc_stamina
- src/net/game_authority.gd:1221 heal
- src/net/game_authority.gd:1236 _rpc_heal
- src/net/game_authority.gd:1242 ask_pickup_station
- src/net/game_authority.gd:1250 _rpc_pickup_station
- src/net/game_authority.gd:1255 request_pickup_station
- src/net/game_authority.gd:1272 _ev_remove_station
- src/net/game_authority.gd:1293 slot_of
- src/net/game_authority.gd:1301 peer_of_slot
- src/net/game_authority.gd:1308 slot_name
- src/net/game_authority.gd:1313 bed_wake_spot
- src/net/game_authority.gd:1323 bed_label
- src/net/game_authority.gd:1333 set_bed
- src/net/game_authority.gd:1346 ask_claim_bed
- src/net/game_authority.gd:1354 _rpc_claim_bed
- src/net/game_authority.gd:1360 request_claim_bed
- src/net/game_authority.gd:1382 bed_gone
- src/net/game_authority.gd:1398 _ev_bed_owner
- src/net/game_authority.gd:1405 ask_carve
- src/net/game_authority.gd:1412 ask_craft
- src/net/game_authority.gd:1419 ask_pickup
- src/net/game_authority.gd:1426 ask_refill
- src/net/game_authority.gd:1434 ask_upgrade
- src/net/game_authority.gd:1442 _rpc_upgrade
- src/net/game_authority.gd:1448 request_upgrade
- src/net/game_authority.gd:1479 ask_repair
- src/net/game_authority.gd:1487 _rpc_repair
- src/net/game_authority.gd:1493 request_repair
- src/net/game_authority.gd:1516 ask_repair_all
- src/net/game_authority.gd:1524 _rpc_repair_all
- src/net/game_authority.gd:1530 request_repair_all
- src/net/game_authority.gd:1552 thrifty_skips
- src/net/game_authority.gd:1565 wear_slot
- src/net/game_authority.gd:1579 ask_swap
- src/net/game_authority.gd:1588 _rpc_select_slot
- src/net/game_authority.gd:1594 _rpc_hit
- src/net/game_authority.gd:1600 _rpc_harvest
- src/net/game_authority.gd:1606 _rpc_use
- src/net/game_authority.gd:1613 _rpc_body_xp
- src/net/game_authority.gd:1619 _rpc_ability
- src/net/game_authority.gd:1625 _rpc_set_ability_key
- src/net/game_authority.gd:1631 _rpc_respec
- src/net/game_authority.gd:1637 _rpc_low_health
- src/net/game_authority.gd:1644 tell
- src/net/game_authority.gd:1652 _rpc_tell
- src/net/game_authority.gd:1661 send_cooldown
- src/net/game_authority.gd:1669 _rpc_cooldown
- src/net/game_authority.gd:1673 _cooldown_started
- src/net/game_authority.gd:1678 cooldown_left
- src/net/game_authority.gd:1687 send_effect
- src/net/game_authority.gd:1698 _rpc_effect
- src/net/game_authority.gd:1703 _rpc_buy_perk
- src/net/game_authority.gd:1709 _rpc_poi
- src/net/game_authority.gd:1715 _rpc_carve
- src/net/game_authority.gd:1721 _rpc_craft
- src/net/game_authority.gd:1727 _rpc_pickup
- src/net/game_authority.gd:1733 _rpc_refill
- src/net/game_authority.gd:1739 _rpc_swap
- src/net/game_authority.gd:1746 request_select_slot
- src/net/game_authority.gd:1756 ask_stow_lantern
- src/net/game_authority.gd:1767 _rpc_stow_lantern
- src/net/game_authority.gd:1772 request_stow_lantern
- src/net/game_authority.gd:1779 ask_draw_weapon
- src/net/game_authority.gd:1790 _rpc_draw_weapon
- src/net/game_authority.gd:1795 request_draw_weapon
- src/net/game_authority.gd:1808 ask_equip
- src/net/game_authority.gd:1824 ask_equip_move
- src/net/game_authority.gd:1841 _queue_equip
- src/net/game_authority.gd:1852 _job_valid
- src/net/game_authority.gd:1860 tick_equip
- src/net/game_authority.gd:1883 cancel_equip
- src/net/game_authority.gd:1890 _send_equip
- src/net/game_authority.gd:1901 _rpc_equip
- src/net/game_authority.gd:1907 request_equip
- src/net/game_authority.gd:1924 ask_throw
- src/net/game_authority.gd:1932 _rpc_throw
- src/net/game_authority.gd:1938 request_throw
- src/net/game_authority.gd:1956 request_swap
- src/net/game_authority.gd:1963 ask_split
- src/net/game_authority.gd:1970 ask_quick_move
- src/net/game_authority.gd:1978 _rpc_split
- src/net/game_authority.gd:1984 _rpc_quick_move
- src/net/game_authority.gd:1989 request_split
- src/net/game_authority.gd:1995 request_quick_move
- src/net/game_authority.gd:2003 request_hit
- src/net/game_authority.gd:2015 ore_too_hard
- src/net/game_authority.gd:2020 ore_needs
- src/net/game_authority.gd:2029 _break_plant_at
- src/net/game_authority.gd:2045 _judge_hit
- src/net/game_authority.gd:2108 _open_secret
- src/net/game_authority.gd:2126 _bulk_rock
- src/net/game_authority.gd:2132 most_dug
- src/net/game_authority.gd:2151 _judge_level
- src/net/game_authority.gd:2198 _raise_ground
- src/net/game_authority.gd:2228 host_fill
- src/net/game_authority.gd:2248 _dig_ramp
- src/net/game_authority.gd:2284 request_harvest
- src/net/game_authority.gd:2352 _read_page
- src/net/game_authority.gd:2361 _learn_from_page
- src/net/game_authority.gd:2400 ask_eat
- src/net/game_authority.gd:2408 _rpc_eat
- src/net/game_authority.gd:2413 request_eat
- src/net/game_authority.gd:2423 ask_read
- src/net/game_authority.gd:2431 _rpc_read
- src/net/game_authority.gd:2436 request_read
- src/net/game_authority.gd:2447 request_use
- src/net/game_authority.gd:2541 ask_farm
- src/net/game_authority.gd:2549 _rpc_farm
- src/net/game_authority.gd:2556 request_farm
- src/net/game_authority.gd:2590 _ev_farm
- src/net/game_authority.gd:2598 ask_collect_water
- src/net/game_authority.gd:2606 _rpc_collect_water
- src/net/game_authority.gd:2613 request_collect_water
- src/net/game_authority.gd:2636 _ev_water
- src/net/game_authority.gd:2645 now
- src/net/game_authority.gd:2649 add_boost
- src/net/game_authority.gd:2656 boost_total
- src/net/game_authority.gd:2665 damage_boost
- src/net/game_authority.gd:2683 _ev_horn
- src/net/game_authority.gd:2692 _ev_throw
- src/net/game_authority.gd:2713 ask_train
- src/net/game_authority.gd:2721 _rpc_train
- src/net/game_authority.gd:2726 request_train
- src/net/game_authority.gd:2739 _take_sip
- src/net/game_authority.gd:2755 raw_food_hint
- src/net/game_authority.gd:2759 _eat
- src/net/game_authority.gd:2802 request_poi
- src/net/game_authority.gd:2828 request_carve
- src/net/game_authority.gd:2852 request_body_xp
- src/net/game_authority.gd:2867 request_ability
- src/net/game_authority.gd:2918 _war_horn
- src/net/game_authority.gd:2926 brew_flight
- src/net/game_authority.gd:2931 _ev_ability
- src/net/game_authority.gd:2950 request_respec
- src/net/game_authority.gd:2966 request_set_ability_key
- src/net/game_authority.gd:2980 request_buy_perk
- src/net/game_authority.gd:3000 craft_sound_name
- src/net/game_authority.gd:3004 _craft_sound
- src/net/game_authority.gd:3015 craft_sound_delay
- src/net/game_authority.gd:3026 request_craft
- src/net/game_authority.gd:3108 _pull_for_craft
- src/net/game_authority.gd:3150 request_pickup
- src/net/game_authority.gd:3186 request_refill
- src/net/game_authority.gd:3216 spawn_start_items
- src/net/game_authority.gd:3232 start_lantern_spot
- src/net/game_authority.gd:3241 _host_dig
- src/net/game_authority.gd:3259 _host_remove_glow
- src/net/game_authority.gd:3270 ready_spot
- src/net/game_authority.gd:3282 spawn_drop
- src/net/game_authority.gd:3291 _tell_feedback
- src/net/game_authority.gd:3298 _send_inventory
- src/net/game_authority.gd:3306 host_world_digs
- src/net/game_authority.gd:3329 _ev_world_digs
- src/net/game_authority.gd:3340 _ev_dig
- src/net/game_authority.gd:3348 _apply_pending_digs
- src/net/game_authority.gd:3384 _queue_pending_dig
- src/net/game_authority.gd:3391 _wait_try_one
- src/net/game_authority.gd:3420 _wait_older_touching
- src/net/game_authority.gd:3437 _wait_gather
- src/net/game_authority.gd:3452 _wait_gather_box
- src/net/game_authority.gd:3460 _wait_sweep_some
- src/net/game_authority.gd:3470 _start_regrow
- src/net/game_authority.gd:3477 _root_regrow_mult
- src/net/game_authority.gd:3482 _tick_regrow
- src/net/game_authority.gd:3521 _ev_restore_glow
- src/net/game_authority.gd:3528 _ev_restore_strands
- src/net/game_authority.gd:3538 _ev_restore_plant
- src/net/game_authority.gd:3545 _ev_break_plant
- src/net/game_authority.gd:3551 _ev_remove_glow
- src/net/game_authority.gd:3557 _ev_spot_chops
- src/net/game_authority.gd:3563 wall_spot
- src/net/game_authority.gd:3571 _ev_place_station
- src/net/game_authority.gd:3584 _ev_spawn_drop
- src/net/game_authority.gd:3602 _ev_remove_drop
- src/net/game_authority.gd:3611 _ev_drop_count
- src/net/game_authority.gd:3620 _rpc_feedback
- src/net/game_authority.gd:3625 _rpc_inventory
- src/net/game_authority.gd:3634 ask_pin
- src/net/game_authority.gd:3642 _rpc_pin
- src/net/game_authority.gd:3647 request_pin
- src/net/game_authority.gd:3661 _ev_state
- src/net/game_authority.gd:3679 _ev_slab
- src/net/game_authority.gd:3684 rune_biome_at
- src/net/game_authority.gd:3688 _seed_fungal_loot
- src/net/game_authority.gd:3709 seed_poi_loot
- src/net/game_authority.gd:3745 seed_secret_loot
- src/net/game_authority.gd:3773 _rpc_consumed
- src/net/game_authority.gd:3782 _rpc_progress
- src/net/game_authority.gd:3789 _rpc_refilled
- src/net/game_authority.gd:3794 _rpc_fuel
- src/net/game_authority.gd:3804 snapshot
- src/net/game_authority.gd:3828 load_snapshot
- src/net/game_authority.gd:3929 _pay_hit
- src/net/game_authority.gd:3937 _give_dig_drops
- src/net/game_authority.gd:3969 ask_died
- src/net/game_authority.gd:3977 _rpc_died
- src/net/game_authority.gd:3984 request_died
- src/net/game_authority.gd:4021 _banner_guard
- src/net/game_authority.gd:4031 _death_skill_loss
- src/net/game_authority.gd:4043 _track_safe_spots
- src/net/game_authority.gd:4069 grave_spot
- src/net/game_authority.gd:4081 _bond_of_the_clan
- src/net/game_authority.gd:4095 _rpc_respawn
- src/net/game_authority.gd:4099 _respawn_here
- src/net/game_authority.gd:4114 hurt
- src/net/game_authority.gd:4127 _rpc_hurt
- src/net/game_authority.gd:4133 _take_hurt
- src/net/game_authority.gd:4148 set_friendly_fire
- src/net/game_authority.gd:4154 friendly_fire
- src/net/game_authority.gd:4159 give_xp
- src/net/game_authority.gd:4182 quest_start
- src/net/game_authority.gd:4191 quest_reach
- src/net/game_authority.gd:4207 quest_add_page
- src/net/game_authority.gd:4217 ask_touch_kingdom_door
- src/net/game_authority.gd:4225 _rpc_touch_kingdom_door
- src/net/game_authority.gd:4231 request_touch_kingdom_door
- src/net/game_authority.gd:4252 open_kingdom_door
- src/net/game_authority.gd:4262 king_freed
- src/net/game_authority.gd:4271 kingdom_door_open
- src/net/game_authority.gd:4277 quest_boss_beaten
- src/net/game_authority.gd:4305 _page_to_stand
- src/net/game_authority.gd:4327 quest_read_page
- src/net/game_authority.gd:4359 _show_page
- src/net/game_authority.gd:4367 _ev_page
- src/net/game_authority.gd:4373 _quest_settle_owed
- src/net/game_authority.gd:4395 _quest_next_dungeon
- src/net/game_authority.gd:4410 dungeon_at
- src/net/game_authority.gd:4419 _quest_send
- src/net/game_authority.gd:4427 _ev_quest
- src/net/game_authority.gd:4432 _check_landmarks
- src/net/game_authority.gd:4451 _first_tower_point
- src/net/game_authority.gd:4464 _peer_of
- src/net/game_authority.gd:4475 _tick_vitals
- src/net/game_authority.gd:4532 station_near
- src/net/game_authority.gd:4543 pack_fill
- src/net/game_authority.gd:4547 pack_dig
- src/net/game_authority.gd:4552 unpack_dig
- src/net/game_authority.gd:4556 drop_count
- src/net/game_authority.gd:4560 pending_dig_count
- src/net/game_authority.gd:4564 _chest

## src/net/map_pins.gd (69 lines) — The group's own map markers (F1167, owner Dec 5: "players mark the map themselves like in Valheim"). Right-cli
- src/net/map_pins.gd:1 MapPins
- src/net/map_pins.gd:17 list
- src/net/map_pins.gd:22 clean_name
- src/net/map_pins.gd:29 add
- src/net/map_pins.gd:43 remove
- src/net/map_pins.gd:53 rename
- src/net/map_pins.gd:63 draw_pin

## src/net/net_ping.gd (88 lines) — F758: how good each friend's connection is. The host pings every friend every 2 s (a tiny message: works on a
- src/net/net_ping.gd:1 NetPing
- src/net/net_ping.gd:19 _process
- src/net/net_ping.gd:41 grade
- src/net/net_ping.gd:48 look
- src/net/net_ping.gd:57 _ping
- src/net/net_ping.gd:62 _pong
- src/net/net_ping.gd:71 _quality
- src/net/net_ping.gd:75 _set_quality

## src/net/session.gd (142 lines) — Session: connects friends together.
- src/net/session.gd:1 Session
- src/net/session.gd:30 _ready
- src/net/session.gd:35 _process
- src/net/session.gd:42 host_direct
- src/net/session.gd:55 join_direct
- src/net/session.gd:71 steam_available
- src/net/session.gd:88 host_steam
- src/net/session.gd:97 join_steam_lobby
- src/net/session.gd:106 _on_lobby_created
- src/net/session.gd:120 _on_lobby_joined
- src/net/session.gd:134 _on_join_requested
- src/net/session.gd:138 leave

## src/player/body_floor.gd (107 lines) — F1133 (owner, Dec 2: "he still falls through the ground"): how low the dwarf's skin reaches in the pose he's i
- src/player/body_floor.gd:1 BodyFloor
- src/player/body_floor.gd:21 lowest
- src/player/body_floor.gd:39 _points
- src/player/body_floor.gd:103 _soft

## src/player/camera_fade.gd (280 lines) — F807 (owner, Nov 23, "best case"): a built piece between the camera and the dwarf turns see-through, so you
- src/player/camera_fade.gd:1 CameraFade
- src/player/camera_fade.gd:49 update
- src/player/camera_fade.gd:92 faded
- src/player/camera_fade.gd:98 world_faded
- src/player/camera_fade.gd:104 see_mesh
- src/player/camera_fade.gd:130 _world_between
- src/player/camera_fade.gd:154 _pieces_between
- src/player/camera_fade.gd:168 _pieces_on_screen
- src/player/camera_fade.gd:181 _pieces_in
- src/player/camera_fade.gd:206 _swap_in
- src/player/camera_fade.gd:231 _own_copy
- src/player/camera_fade.gd:238 _swap_out
- src/player/camera_fade.gd:249 _see_version
- src/player/camera_fade.gd:278 _set_see_through

## src/player/camera_room.gd (132 lines) — How far back the camera can really go (F783, owner Nov 23: "the camera jitters" walking the Twin Gate's wall w
- src/player/camera_room.gd:1 CameraRoom
- src/player/camera_room.gd:22 see_through
- src/player/camera_room.gd:33 room
- src/player/camera_room.gd:45 side_room
- src/player/camera_room.gd:56 best_side
- src/player/camera_room.gd:86 slips_through_rock
- src/player/camera_room.gd:94 _free

## src/player/chunk_swarm.gd (111 lines) — A broken block bursts into lots of little bits (feedback F13): 25-50 pieces pop out,
- src/player/chunk_swarm.gd:1 ChunkSwarm
- src/player/chunk_swarm.gd:24 burst
- src/player/chunk_swarm.gd:40 _mesh_for
- src/player/chunk_swarm.gd:54 _setup
- src/player/chunk_swarm.gd:81 _process
- src/player/chunk_swarm.gd:107 _write

## src/player/controls.gd (197 lines) — The game's buttons. Kept in one place so the Settings panel can change them (F759).
- src/player/controls.gd:1 Controls
- src/player/controls.gd:86 captured
- src/player/controls.gd:91 set_captured
- src/player/controls.gd:99 setup
- src/player/controls.gd:119 codes
- src/player/controls.gd:126 event_for
- src/player/controls.gd:137 code_of
- src/player/controls.gd:146 code_name
- src/player/controls.gd:151 key_name
- src/player/controls.gd:158 set_key
- src/player/controls.gd:173 reset_keys
- src/player/controls.gd:179 _remappable
- src/player/controls.gd:183 _save
- src/player/controls.gd:193 _ensure

## src/player/dwarf.gd (1659 lines) — The dwarf: walking, running, jumping, the camera behind them, and swinging the pickaxe.
- src/player/dwarf.gd:1 Dwarf
- src/player/dwarf.gd:89 _notification
- src/player/dwarf.gd:142 _ready
- src/player/dwarf.gd:180 set_respawn
- src/player/dwarf.gd:184 _build_camera
- src/player/dwarf.gd:211 build_lifts
- src/player/dwarf.gd:219 _input
- src/player/dwarf.gd:225 shift_is_really_up
- src/player/dwarf.gd:239 _unhandled_input
- src/player/dwarf.gd:305 set_dev_fly
- src/player/dwarf.gd:312 _fly
- src/player/dwarf.gd:332 _roll_through_ghosts
- src/player/dwarf.gd:349 _physics_process
- src/player/dwarf.gd:580 _process
- src/player/dwarf.gd:682 _head_bob
- src/player/dwarf.gd:692 _sprint_turn
- src/player/dwarf.gd:706 _place_camera
- src/player/dwarf.gd:720 _hide_if_camera_inside
- src/player/dwarf.gd:741 _jump_hang_guess
- src/player/dwarf.gd:755 aim_far
- src/player/dwarf.gd:771 aim
- src/player/dwarf.gd:793 _piece_of
- src/player/dwarf.gd:800 _aim_info
- src/player/dwarf.gd:879 _on_swing_impact
- src/player/dwarf.gd:965 is_small_thing
- src/player/dwarf.gd:969 _slide_off_small_things
- src/player/dwarf.gd:987 _try_step_up
- src/player/dwarf.gd:1026 on_steep_stairs
- src/player/dwarf.gd:1034 step_down_steepest
- src/player/dwarf.gd:1044 _try_step_down
- src/player/dwarf.gd:1058 _grounded
- src/player/dwarf.gd:1074 _footsteps
- src/player/dwarf.gd:1098 _kick_dust
- src/player/dwarf.gd:1107 floor_surface
- src/player/dwarf.gd:1139 defense_state
- src/player/dwarf.gd:1143 is_invulnerable
- src/player/dwarf.gd:1147 guard_break
- src/player/dwarf.gd:1157 _guard_fall
- src/player/dwarf.gd:1184 slide_down
- src/player/dwarf.gd:1190 sliding
- src/player/dwarf.gd:1194 _slide_step
- src/player/dwarf.gd:1220 hold_legs
- src/player/dwarf.gd:1234 shove
- src/player/dwarf.gd:1242 drag
- src/player/dwarf.gd:1246 knock_down
- src/player/dwarf.gd:1257 big_hit
- src/player/dwarf.gd:1263 _net_big_hit
- src/player/dwarf.gd:1284 got_parry
- src/player/dwarf.gd:1289 add_shake
- src/player/dwarf.gd:1299 fov_kick
- src/player/dwarf.gd:1313 kill_push
- src/player/dwarf.gd:1318 _kill_push_step
- src/player/dwarf.gd:1333 got_hurt
- src/player/dwarf.gd:1346 hit_stop
- src/player/dwarf.gd:1359 _ladder_here
- src/player/dwarf.gd:1377 face_camera
- src/player/dwarf.gd:1381 _holding_hammer
- src/player/dwarf.gd:1388 _send_body_xp
- src/player/dwarf.gd:1401 _update_carry
- src/player/dwarf.gd:1411 is_overloaded
- src/player/dwarf.gd:1415 _progress
- src/player/dwarf.gd:1421 _vitals
- src/player/dwarf.gd:1428 _can_swing
- src/player/dwarf.gd:1439 _on_dig_feedback
- src/player/dwarf.gd:1493 vine_in_aim
- src/player/dwarf.gd:1505 sit_on
- src/player/dwarf.gd:1515 stand_up
- src/player/dwarf.gd:1526 _sit_step
- src/player/dwarf.gd:1541 crouched
- src/player/dwarf.gd:1546 sitting
- src/player/dwarf.gd:1552 is_exhausted
- src/player/dwarf.gd:1560 _update_tired
- src/player/dwarf.gd:1571 _net_tired_rpc
- src/player/dwarf.gd:1576 _net_sit
- src/player/dwarf.gd:1581 _set_crouch
- src/player/dwarf.gd:1593 _room_to_stand
- src/player/dwarf.gd:1606 _net_crouch
- src/player/dwarf.gd:1612 _online
- src/player/dwarf.gd:1617 _net_pose
- src/player/dwarf.gd:1623 _net_swing
- src/player/dwarf.gd:1629 _net_look
- src/player/dwarf.gd:1638 _worn_items
- src/player/dwarf.gd:1658 _net_react

## src/player/dwarf_face.gd (40 lines) — (F737, owner Nov 29: "remembered for me") which of the 4 dwarf faces you play. The menu's "Your Dwarf" picker 
- src/player/dwarf_face.gd:1 DwarfFace
- src/player/dwarf_face.gd:12 valid
- src/player/dwarf_face.gd:16 _path
- src/player/dwarf_face.gd:21 mine
- src/player/dwarf_face.gd:30 remember
- src/player/dwarf_face.gd:38 portrait

## src/player/dwarf_feel.gd (93 lines) — THE KNOBS: how the camera and the sprint feel (F469, F766, F775).
- src/player/dwarf_feel.gd:1 DwarfFeel
- src/player/dwarf_feel.gd:89 fov_kick_at

## src/player/dwarf_fist.gd (1142 lines) — The dwarf's fists (owner, Nov 19: "the handle runs past his hand and his fingers stay open; he isn't really gr
- src/player/dwarf_fist.gd:1 DwarfFist
- src/player/dwarf_fist.gd:96 setup
- src/player/dwarf_fist.gd:121 _bend_axis
- src/player/dwarf_fist.gd:132 _process_modification_with_delta
- src/player/dwarf_fist.gd:183 _floppy
- src/player/dwarf_fist.gd:195 _close
- src/player/dwarf_fist.gd:201 _hold
- src/player/dwarf_fist.gd:286 _roll_forearm
- src/player/dwarf_fist.gd:310 _great_hold
- src/player/dwarf_fist.gd:390 _apply_pose
- src/player/dwarf_fist.gd:430 _reach_shoulder
- src/player/dwarf_fist.gd:448 _lay_weapon
- src/player/dwarf_fist.gd:472 _arms
- src/player/dwarf_fist.gd:512 _fit_shapes
- src/player/dwarf_fist.gd:520 _shape_key
- src/player/dwarf_fist.gd:530 _fit_shapes_work
- src/player/dwarf_fist.gd:596 _keep_out
- src/player/dwarf_fist.gd:637 _within_reach
- src/player/dwarf_fist.gd:665 _clearance
- src/player/dwarf_fist.gd:720 _to_sk_turn
- src/player/dwarf_fist.gd:727 _fist_to
- src/player/dwarf_fist.gd:755 _turn_fist
- src/player/dwarf_fist.gd:767 _one_aim
- src/player/dwarf_fist.gd:790 _tip_dir
- src/player/dwarf_fist.gd:815 _clear_head
- src/player/dwarf_fist.gd:854 _blade_of
- src/player/dwarf_fist.gd:900 _set_turn
- src/player/dwarf_fist.gd:907 _reach
- src/player/dwarf_fist.gd:943 _guard
- src/player/dwarf_fist.gd:979 _wear_shield
- src/player/dwarf_fist.gd:1047 _handle_of
- src/player/dwarf_fist.gd:1085 _old_hold
- src/player/dwarf_fist.gd:1099 _measure
- src/player/dwarf_fist.gd:1110 _measure_side

## src/player/dwarf_great_swing.gd (171 lines) — How the dwarf holds and swings the great axe and the great maul (F389, owner's decision Nov 20: "use the Lampw
- src/player/dwarf_great_swing.gd:1 DwarfGreatSwing
- src/player/dwarf_great_swing.gd:41 _load
- src/player/dwarf_great_swing.gd:64 has_moves
- src/player/dwarf_great_swing.gd:70 clip_length
- src/player/dwarf_great_swing.gd:76 clip_pose
- src/player/dwarf_great_swing.gd:89 stance
- src/player/dwarf_great_swing.gd:97 swing
- src/player/dwarf_great_swing.gd:115 hit_share
- src/player/dwarf_great_swing.gd:120 swing_quick
- src/player/dwarf_great_swing.gd:128 quick_time
- src/player/dwarf_great_swing.gd:141 clip_time
- src/player/dwarf_great_swing.gd:151 rhythm_time
- src/player/dwarf_great_swing.gd:159 blend

## src/player/dwarf_model.gd (540 lines) — The dwarf's body. Normally the real rigged, animated dwarf (DwarfRig, src/player/dwarf_rig.gd).
- src/player/dwarf_model.gd:1 DwarfModel
- src/player/dwarf_model.gd:52 _ready
- src/player/dwarf_model.gd:107 hip_point
- src/player/dwarf_model.gd:114 work
- src/player/dwarf_model.gd:123 swing
- src/player/dwarf_model.gd:151 attack
- src/player/dwarf_model.gd:194 set_held
- src/player/dwarf_model.gd:218 _fit_shield_box
- src/player/dwarf_model.gd:224 _fit_weapon_box
- src/player/dwarf_model.gd:234 _build_rig
- src/player/dwarf_model.gd:267 _rig_play
- src/player/dwarf_model.gd:283 set_motion
- src/player/dwarf_model.gd:303 set_climbing
- src/player/dwarf_model.gd:309 set_sitting
- src/player/dwarf_model.gd:315 set_tired
- src/player/dwarf_model.gd:321 set_crouching
- src/player/dwarf_model.gd:327 set_wear
- src/player/dwarf_model.gd:334 set_shield
- src/player/dwarf_model.gd:349 set_pose
- src/player/dwarf_model.gd:363 react
- src/player/dwarf_model.gd:420 _process
- src/player/dwarf_model.gd:430 _build_dwarf_rig
- src/player/dwarf_model.gd:455 hurt_flash
- src/player/dwarf_model.gd:478 _rest
- src/player/dwarf_model.gd:485 _part
- src/player/dwarf_model.gd:495 _mat
- src/player/dwarf_model.gd:499 _cyl
- src/player/dwarf_model.gd:509 _capsule
- src/player/dwarf_model.gd:518 _sphere
- src/player/dwarf_model.gd:527 _hemisphere
- src/player/dwarf_model.gd:537 _box

## src/player/dwarf_one_swing.gd (88 lines) — How the dwarf swings the sword and the mace (F389, owner Nov 20: "do the same for the sword and the mace", he 
- src/player/dwarf_one_swing.gd:1 DwarfOneSwing
- src/player/dwarf_one_swing.gd:30 _load
- src/player/dwarf_one_swing.gd:37 _load_file
- src/player/dwarf_one_swing.gd:65 has_move
- src/player/dwarf_one_swing.gd:71 clip_length
- src/player/dwarf_one_swing.gd:77 swing

## src/player/dwarf_proportions.gd (374 lines) — Turns a normal human skeleton into a dwarf, every frame, AFTER the animation.
- src/player/dwarf_proportions.gd:1 DwarfProportions
- src/player/dwarf_proportions.gd:86 setup
- src/player/dwarf_proportions.gd:131 _shoulders_forward
- src/player/dwarf_proportions.gd:153 set_arm_gap
- src/player/dwarf_proportions.gd:181 no_skew
- src/player/dwarf_proportions.gd:207 _total_thickness
- src/player/dwarf_proportions.gd:215 _thick
- src/player/dwarf_proportions.gd:221 _rest_global
- src/player/dwarf_proportions.gd:239 set_neck_lift
- src/player/dwarf_proportions.gd:251 set_stand_tall
- src/player/dwarf_proportions.gd:285 _process_modification_with_delta
- src/player/dwarf_proportions.gd:340 _settle_feet
- src/player/dwarf_proportions.gd:350 _lowest_foot
- src/player/dwarf_proportions.gd:363 _pose_global

## src/player/dwarf_ragdoll.gd (205 lines) — Big hits (F237: mine cart, swinging boulder or anvil, spiked flail): the dwarf goes floppy like a rag doll,
- src/player/dwarf_ragdoll.gd:1 DwarfRagdoll
- src/player/dwarf_ragdoll.gd:47 _ready
- src/player/dwarf_ragdoll.gd:53 for_dead
- src/player/dwarf_ragdoll.gd:71 floppy
- src/player/dwarf_ragdoll.gd:75 down
- src/player/dwarf_ragdoll.gd:80 start
- src/player/dwarf_ragdoll.gd:151 _physics_process
- src/player/dwarf_ragdoll.gd:188 _process_modification_with_delta

## src/player/dwarf_rig.gd (2060 lines) — The real dwarf: a rigged, animated model built from free CC0 Quaternius packs
- src/player/dwarf_rig.gd:1 DwarfRig
- src/player/dwarf_rig.gd:28 _face_from_cmdline
- src/player/dwarf_rig.gd:36 body_path
- src/player/dwarf_rig.gd:164 loop_rate
- src/player/dwarf_rig.gd:295 build
- src/player/dwarf_rig.gd:377 _wear_body
- src/player/dwarf_rig.gd:445 _hide_skin_under_shirt
- src/player/dwarf_rig.gd:545 _bind_to_skeleton
- src/player/dwarf_rig.gd:586 _fit_colliders
- src/player/dwarf_rig.gd:597 _torso_mesh_id
- src/player/dwarf_rig.gd:605 _fit_colliders_work
- src/player/dwarf_rig.gd:664 _add_swing_bones
- src/player/dwarf_rig.gd:705 _hair_on_shirt
- src/player/dwarf_rig.gd:715 _hair_on_shirt_work
- src/player/dwarf_rig.gd:759 _torso_mesh
- src/player/dwarf_rig.gd:769 _add_springs
- src/player/dwarf_rig.gd:782 dwarf_rest_poses
- src/player/dwarf_rig.gd:796 _process
- src/player/dwarf_rig.gd:818 lower_foot
- src/player/dwarf_rig.gd:826 _watch_feet
- src/player/dwarf_rig.gd:851 hold_turn
- src/player/dwarf_rig.gd:880 _lift_roll
- src/player/dwarf_rig.gd:891 _update_grip
- src/player/dwarf_rig.gd:910 great_two_hands
- src/player/dwarf_rig.gd:916 great_pose
- src/player/dwarf_rig.gd:944 own_stance
- src/player/dwarf_rig.gd:961 one_pose
- src/player/dwarf_rig.gd:995 grip_transform
- src/player/dwarf_rig.gd:1004 shield_transform
- src/player/dwarf_rig.gd:1010 snap_grip
- src/player/dwarf_rig.gd:1020 set_climbing
- src/player/dwarf_rig.gd:1026 set_sitting
- src/player/dwarf_rig.gd:1032 set_tired
- src/player/dwarf_rig.gd:1038 set_crouching
- src/player/dwarf_rig.gd:1045 set_hold
- src/player/dwarf_rig.gd:1061 set_motion
- src/player/dwarf_rig.gd:1120 play_upper
- src/player/dwarf_rig.gd:1125 stop_upper
- src/player/dwarf_rig.gd:1137 play_full
- src/player/dwarf_rig.gd:1151 set_swing_rate
- src/player/dwarf_rig.gd:1166 ual_slow
- src/player/dwarf_rig.gd:1170 attack_seconds
- src/player/dwarf_rig.gd:1183 attack
- src/player/dwarf_rig.gd:1193 stab
- src/player/dwarf_rig.gd:1197 _play
- src/player/dwarf_rig.gd:1234 _build_tree
- src/player/dwarf_rig.gd:1341 _add_oneshot
- src/player/dwarf_rig.gd:1358 _arm_filter
- src/player/dwarf_rig.gd:1370 _roll_on
- src/player/dwarf_rig.gd:1375 _upper_filter
- src/player/dwarf_rig.gd:1386 _hand_socket
- src/player/dwarf_rig.gd:1396 _borrow_meshes
- src/player/dwarf_rig.gd:1412 set_wear
- src/player/dwarf_rig.gd:1513 _wear_armor
- src/player/dwarf_rig.gd:1571 _dull_shine
- src/player/dwarf_rig.gd:1586 _wear_built_armor
- src/player/dwarf_rig.gd:1626 _face_hat_hair
- src/player/dwarf_rig.gd:1636 _helmet_shape
- src/player/dwarf_rig.gd:1660 _on_bone
- src/player/dwarf_rig.gd:1673 _free_with
- src/player/dwarf_rig.gd:1681 _head_space
- src/player/dwarf_rig.gd:1694 _piece
- src/player/dwarf_rig.gd:1705 _ball
- src/player/dwarf_rig.gd:1715 _ring
- src/player/dwarf_rig.gd:1724 _tube
- src/player/dwarf_rig.gd:1736 _wear_spore_mask
- src/player/dwarf_rig.gd:1772 _build_helmet
- src/player/dwarf_rig.gd:1822 _build_beard
- src/player/dwarf_rig.gd:1873 _quad
- src/player/dwarf_rig.gd:1880 _big_beard
- src/player/dwarf_rig.gd:1909 _add_rim
- src/player/dwarf_rig.gd:1926 _tint_clothes
- src/player/dwarf_rig.gd:1940 _made_library
- src/player/dwarf_rig.gd:1978 _split_anim
- src/player/dwarf_rig.gd:2008 _source
- src/player/dwarf_rig.gd:2014 _library
- src/player/dwarf_rig.gd:2027 _head_only

## src/player/dwarf_tired.gd (41 lines) — F1300 (owner, Dec 8: "it just says exhausted"): an exhausted dwarf SHOWS it. He hunches forward (back bent, he
- src/player/dwarf_tired.gd:1 DwarfTired
- src/player/dwarf_tired.gd:22 _process_modification_with_delta

## src/player/dwarf_weight.gd (206 lines) — Makes the dwarf feel heavy and chunky (owner, Nov 19: "heavy + chunky"; F30, F342 squash and stretch).
- src/player/dwarf_weight.gd:1 DwarfWeight
- src/player/dwarf_weight.gd:60 setup
- src/player/dwarf_weight.gd:100 _sign_of
- src/player/dwarf_weight.gd:106 land
- src/player/dwarf_weight.gd:111 takeoff
- src/player/dwarf_weight.gd:115 _process_modification_with_delta
- src/player/dwarf_weight.gd:173 _begin
- src/player/dwarf_weight.gd:187 _turn
- src/player/dwarf_weight.gd:198 _squash

## src/player/even_head.gd (63 lines) — Keeps the dwarf's neck and head their own shape whatever the body does (F280, owner Nov 17: "the head is squas
- src/player/even_head.gd:1 EvenHead
- src/player/even_head.gd:24 setup
- src/player/even_head.gd:43 _process_modification_with_delta
- src/player/even_head.gd:59 _nearest_turn

## src/player/fx.gd (429 lines) — Little visual effects: rock bits flying when you dig, plus a puff of dust.
- src/player/fx.gd:1 Fx
- src/player/fx.gd:12 burst
- src/player/fx.gd:61 hit_body
- src/player/fx.gd:68 hit
- src/player/fx.gd:100 parry_star
- src/player/fx.gd:122 dust
- src/player/fx.gd:170 material_color
- src/player/fx.gd:183 _chunk
- src/player/fx.gd:194 _chunk_mat
- src/player/fx.gd:211 ash_burst
- src/player/fx.gd:265 _dust
- src/player/fx.gd:297 run_kick
- src/player/fx.gd:350 build_dust_kind
- src/player/fx.gd:361 build_dust_colors
- src/player/fx.gd:377 build_puff
- src/player/fx.gd:424 _chip

## src/player/hair_swing.gd (280 lines) — Hair that swings (owner, F192: "the 3 braids need a lot of skeleton points where it bends, so it actually look
- src/player/hair_swing.gd:1 HairSwing
- src/player/hair_swing.gd:73 setup
- src/player/hair_swing.gd:128 _pose_global
- src/player/hair_swing.gd:139 _process_modification_with_delta
- src/player/hair_swing.gd:158 _on_shirt
- src/player/hair_swing.gd:174 _step

## src/player/lantern.gd (305 lines) — The dwarf's lantern. Bright while it has fuel; a small dim glow when empty,
- src/player/lantern.gd:1 Lantern
- src/player/lantern.gd:48 _ready
- src/player/lantern.gd:112 _piece
- src/player/lantern.gd:123 is_on_hip
- src/player/lantern.gd:129 hands_free
- src/player/lantern.gd:134 spot_of
- src/player/lantern.gd:141 tip
- src/player/lantern.gd:151 is_on_back
- src/player/lantern.gd:159 has_lantern
- src/player/lantern.gd:168 _process
- src/player/lantern.gd:210 _glow_step
- src/player/lantern.gd:228 _hang
- src/player/lantern.gd:235 _swing_step
- src/player/lantern.gd:267 swing_degrees
- src/player/lantern.gd:272 place
- src/player/lantern.gd:300 _to_belt

## src/player/place_ghost.gd (141 lines) — Holding a station or chest (workbench, campfire, bed, chest...): a see-through copy shows where it
- src/player/place_ghost.gd:1 PlaceGhost
- src/player/place_ghost.gd:23 _ready
- src/player/place_ghost.gd:29 _ghost_mat
- src/player/place_ghost.gd:37 _process
- src/player/place_ghost.gd:62 where
- src/player/place_ghost.gd:84 turn
- src/player/place_ghost.gd:92 held_turn
- src/player/place_ghost.gd:96 _keep_turning
- src/player/place_ghost.gd:107 _unhandled_input
- src/player/place_ghost.gd:113 _show
- src/player/place_ghost.gd:136 _paint

## src/player/station_links.gd (81 lines) — Station helper lines (owner, Nov 20): while you hold a station, a helper (chopping block, bellows...) or the b
- src/player/station_links.gd:1 StationLinks
- src/player/station_links.gd:16 _ready
- src/player/station_links.gd:26 _process
- src/player/station_links.gd:49 links
- src/player/station_links.gd:62 ghost_links
- src/player/station_links.gd:73 _ribbon

## src/progress/progression.gd (645 lines) — How a dwarf grows (progression doc section 7):
- src/progress/progression.gd:1 Progression
- src/progress/progression.gd:132 xp_to_next
- src/progress/progression.gd:136 _zeros
- src/progress/progression.gd:144 skill_xp_to_next
- src/progress/progression.gd:149 weapon_skill
- src/progress/progression.gd:154 has_star
- src/progress/progression.gd:158 total_xp_for_level
- src/progress/progression.gd:166 points_for_level
- src/progress/progression.gd:173 add_xp
- src/progress/progression.gd:196 lose_skills_on_death
- src/progress/progression.gd:211 points_total
- src/progress/progression.gd:215 points_free
- src/progress/progression.gd:219 perk_rank
- src/progress/progression.gd:224 why_not
- src/progress/progression.gd:237 buy_perk
- src/progress/progression.gd:248 respec_cost
- src/progress/progression.gd:253 respec
- src/progress/progression.gd:260 ability_slots
- src/progress/progression.gd:265 set_ability_key
- src/progress/progression.gd:276 _fill_free_key
- src/progress/progression.gd:285 dig_power_mult
- src/progress/progression.gd:289 chop_power_mult
- src/progress/progression.gd:294 swing_stamina_mult
- src/progress/progression.gd:299 lantern_range_mult
- src/progress/progression.gd:303 run_speed_mult
- src/progress/progression.gd:307 run_stamina_mult
- src/progress/progression.gd:311 jump_speed_mult
- src/progress/progression.gd:315 jump_stamina_mult
- src/progress/progression.gd:321 _lv
- src/progress/progression.gd:326 attack_stamina_mult
- src/progress/progression.gd:332 skill_armor_pierce
- src/progress/progression.gd:342 skill_stun_mult
- src/progress/progression.gd:355 reach_mult
- src/progress/progression.gd:360 block_bonus
- src/progress/progression.gd:365 parry_mult
- src/progress/progression.gd:372 crossbow_reload_mult
- src/progress/progression.gd:377 craft_time_mult
- src/progress/progression.gd:383 star_damage_bonus
- src/progress/progression.gd:408 riposte_crits
- src/progress/progression.gd:413 extra_targets
- src/progress/progression.gd:419 dig_swing_mult
- src/progress/progression.gd:424 guard_walk_mult
- src/progress/progression.gd:429 weapon_damage_bonus
- src/progress/progression.gd:435 gather_extra_chance
- src/progress/progression.gd:439 hunger_drain_mult
- src/progress/progression.gd:443 thirst_drain_mult
- src/progress/progression.gd:447 food_duration_mult
- src/progress/progression.gd:452 max_health_bonus
- src/progress/progression.gd:456 max_stamina_bonus
- src/progress/progression.gd:460 health_regen_bonus
- src/progress/progression.gd:465 ailment_resist
- src/progress/progression.gd:472 armor_bonus
- src/progress/progression.gd:477 perk_damage_bonus
- src/progress/progression.gd:481 dodge_stamina_mult
- src/progress/progression.gd:485 reload_mult
- src/progress/progression.gd:490 armor_pierce
- src/progress/progression.gd:494 heavy_stun_mult
- src/progress/progression.gd:499 ore_power_mult
- src/progress/progression.gd:503 smelt_time_mult
- src/progress/progression.gd:507 extra_ore_chance
- src/progress/progression.gd:511 save_material_chance
- src/progress/progression.gd:515 extra_drop_chance
- src/progress/progression.gd:520 quality_smithing
- src/progress/progression.gd:525 roll_quality
- src/progress/progression.gd:537 quality_bonus
- src/progress/progression.gd:543 add_kill
- src/progress/progression.gd:548 meet
- src/progress/progression.gd:556 creatures_met
- src/progress/progression.gd:564 kills_of
- src/progress/progression.gd:574 hunter_rank
- src/progress/progression.gd:582 hunter_bonus
- src/progress/progression.gd:587 hunter_title
- src/progress/progression.gd:594 total_kills
- src/progress/progression.gd:603 to_data
- src/progress/progression.gd:613 load_data

## src/progress/quest.gd (190 lines) — F1128 (owner, Dec 2): zone 1's quest, "The Lost King" (docs/design/zone1-quest.md). One quest per world, share
- src/progress/quest.gd:1 Quest
- src/progress/quest.gd:36 card_line
- src/progress/quest.gd:71 gives_piece
- src/progress/quest.gd:76 next_page
- src/progress/quest.gd:84 owed
- src/progress/quest.gd:89 marks
- src/progress/quest.gd:94 page_of_item
- src/progress/quest.gd:99 item_data
- src/progress/quest.gd:107 index_of
- src/progress/quest.gd:114 started
- src/progress/quest.gd:119 step
- src/progress/quest.gd:123 step_id
- src/progress/quest.gd:128 pages
- src/progress/quest.gd:133 fresh
- src/progress/quest.gd:149 creature_lines

## src/progress/rune_slab.gd (171 lines) — The world's Rune Slab (progression doc section 8). One per world, shared by every player.
- src/progress/rune_slab.gd:1 RuneSlab
- src/progress/rune_slab.gd:55 shrine_roll
- src/progress/rune_slab.gd:59 shrine_colour
- src/progress/rune_slab.gd:63 colour_of
- src/progress/rune_slab.gd:67 set_of
- src/progress/rune_slab.gd:71 runes_in_set
- src/progress/rune_slab.gd:81 offer
- src/progress/rune_slab.gd:92 carve_with_shards
- src/progress/rune_slab.gd:101 _carve
- src/progress/rune_slab.gd:109 is_set_done
- src/progress/rune_slab.gd:116 finished_sets
- src/progress/rune_slab.gd:125 bonus
- src/progress/rune_slab.gd:133 taught_recipes
- src/progress/rune_slab.gd:145 pick_drop
- src/progress/rune_slab.gd:163 to_data
- src/progress/rune_slab.gd:167 load_data

## src/save_game.gd (231 lines) — Saving and loading a world (spec 5.11: autosave every 5 minutes and when you quit,
- src/save_game.gd:1 SaveGame
- src/save_game.gd:16 folder
- src/save_game.gd:26 path_for
- src/save_game.gd:31 new_path
- src/save_game.gd:36 list_worlds
- src/save_game.gd:55 load_world
- src/save_game.gd:65 delete_world
- src/save_game.gd:78 rename_world
- src/save_game.gd:111 world_name
- src/save_game.gd:117 save
- src/save_game.gd:166 read
- src/save_game.gd:183 upgrade
- src/save_game.gd:193 newest
- src/save_game.gd:217 player_data
- src/save_game.gd:222 apply_player

## src/sfx.gd (103 lines) — Plays sound effects from assets/sfx (CC0 sounds by Kenney, see CREDITS.md).
- src/sfx.gd:1 Sfx
- src/sfx.gd:18 _variants
- src/sfx.gd:34 warm_up
- src/sfx.gd:41 play
- src/sfx.gd:61 fade_out
- src/sfx.gd:71 cut
- src/sfx.gd:81 has
- src/sfx.gd:86 pick
- src/sfx.gd:91 ui

## src/survival/ailments.gd (117 lines) — Poison, burn and chill on a dwarf or a creature (docs/design/gems.md, owner Nov 20).
- src/survival/ailments.gd:1 Ailments
- src/survival/ailments.gd:31 add
- src/survival/ailments.gd:43 _stack
- src/survival/ailments.gd:63 tick
- src/survival/ailments.gd:79 has
- src/survival/ailments.gd:83 stacks_of
- src/survival/ailments.gd:88 blocks_regen
- src/survival/ailments.gd:93 speed_mult
- src/survival/ailments.gd:99 clear
- src/survival/ailments.gd:108 describe

## src/survival/comfort.gd (53 lines) — How cozy a spot is (the "Cozy" rest buff). Rest near a campfire or bed for a few seconds and you
- src/survival/comfort.gd:1 Comfort
- src/survival/comfort.gd:29 score
- src/survival/comfort.gd:52 duration

## src/survival/darkness.gd (28 lines) — F293 (owner, Nov 19): standing in the dark hurts. No healing at all, and every action costs 50% more stamina.
- src/survival/darkness.gd:1 Darkness
- src/survival/darkness.gd:13 mark
- src/survival/darkness.gd:18 is_lit

## src/survival/fall_damage.gd (35 lines) — Falling hurts (Nov 20; Jumping ★100 is "no fall damage"). Runs on the player's own computer, like the rest of
- src/survival/fall_damage.gd:1 FallDamage
- src/survival/fall_damage.gd:16 damage_for
- src/survival/fall_damage.gd:21 step

## src/survival/foods.gd (90 lines) — Every buff dish and brewed drink (progression doc 6.6).
- src/survival/foods.gd:1 Foods
- src/survival/foods.gd:44 is_buff_food
- src/survival/foods.gd:48 buff_of
- src/survival/foods.gd:52 minutes_of
- src/survival/foods.gd:57 is_purge
- src/survival/foods.gd:61 is_drink
- src/survival/foods.gd:67 heart_halves
- src/survival/foods.gd:74 effect_lines

## src/survival/vitals.gd (343 lines) — A dwarf's body: health, stamina, hunger, thirst, and the food buffs (2 foods + 1 drink).
- src/survival/vitals.gd:1 Vitals
- src/survival/vitals.gd:60 buff_total
- src/survival/vitals.gd:71 _rank
- src/survival/vitals.gd:76 status
- src/survival/vitals.gd:87 is_tired
- src/survival/vitals.gd:91 max_health
- src/survival/vitals.gd:95 max_stamina
- src/survival/vitals.gd:100 regen_per_second
- src/survival/vitals.gd:104 health_regen_mult
- src/survival/vitals.gd:114 set_cozy
- src/survival/vitals.gd:121 stamina_regen_mult
- src/survival/vitals.gd:140 tick
- src/survival/vitals.gd:182 use_stamina
- src/survival/vitals.gd:190 spend_stamina
- src/survival/vitals.gd:200 drain_stamina
- src/survival/vitals.gd:210 take_damage
- src/survival/vitals.gd:230 add_ailment
- src/survival/vitals.gd:236 add_effect
- src/survival/vitals.gd:244 consume
- src/survival/vitals.gd:268 has_room_for
- src/survival/vitals.gd:273 meal_fits
- src/survival/vitals.gd:287 food_slots
- src/survival/vitals.gd:291 _add_buff
- src/survival/vitals.gd:308 respawn
- src/survival/vitals.gd:322 is_dead
- src/survival/vitals.gd:328 to_data
- src/survival/vitals.gd:332 load_data
- src/survival/vitals.gd:342 exhausted_speed_mult

## src/ui/ailment_badges.gd (173 lines) — Round badges above the health bar for Burning / Chilled / Poisoned / Frozen (owner, Nov 20). A ring round each
- src/ui/ailment_badges.gd:1 AilmentBadges
- src/ui/ailment_badges.gd:18 _init
- src/ui/ailment_badges.gd:24 show_ailments
- src/ui/ailment_badges.gd:43 show_extras
- src/ui/ailment_badges.gd:67 _extra
- src/ui/ailment_badges.gd:84 Badge

## src/ui/blueprint_menu.gd (201 lines) — The blueprint book (V while holding the Build Hammer). Blueprints that ship with the
- src/ui/blueprint_menu.gd:1 BlueprintMenu
- src/ui/blueprint_menu.gd:23 _ready
- src/ui/blueprint_menu.gd:79 all_files
- src/ui/blueprint_menu.gd:92 ready_made_keys
- src/ui/blueprint_menu.gd:100 ready_made_name
- src/ui/blueprint_menu.gd:106 _known
- src/ui/blueprint_menu.gd:112 entries
- src/ui/blueprint_menu.gd:126 still_hidden
- src/ui/blueprint_menu.gd:131 refresh
- src/ui/blueprint_menu.gd:169 _show_page
- src/ui/blueprint_menu.gd:196 _place_picked

## src/ui/blueprint_preview.gd (116 lines) — A small turning 3D picture of a blueprint for the blueprint book (owner F99: "the list has no
- src/ui/blueprint_preview.gd:1 BlueprintPreview
- src/ui/blueprint_preview.gd:14 _init
- src/ui/blueprint_preview.gd:43 show_blueprint
- src/ui/blueprint_preview.gd:63 show_ruin
- src/ui/blueprint_preview.gd:95 _glow
- src/ui/blueprint_preview.gd:114 _process

## src/ui/bolt_wheel.gd (70 lines) — F956 (owner, Nov 28): "holding R when the crossbow is already loaded opens a wheel of your bolt types".
- src/ui/bolt_wheel.gd:1 BoltWheel
- src/ui/bolt_wheel.gd:18 _init
- src/ui/bolt_wheel.gd:24 show_wheel
- src/ui/bolt_wheel.gd:34 slice_of
- src/ui/bolt_wheel.gd:41 _draw

## src/ui/boss_bar.gd (207 lines) — The boss's name and a long health bar at the top of the screen (owner, Nov 20, F237). Owner, Dec 1 (F1031: "a 
- src/ui/boss_bar.gd:1 BossBar
- src/ui/boss_bar.gd:37 _init
- src/ui/boss_bar.gd:52 track
- src/ui/boss_bar.gd:67 follow
- src/ui/boss_bar.gd:85 _process
- src/ui/boss_bar.gd:109 _clear
- src/ui/boss_bar.gd:119 fighting
- src/ui/boss_bar.gd:123 _eye
- src/ui/boss_bar.gd:131 _still_on
- src/ui/boss_bar.gd:145 _find
- src/ui/boss_bar.gd:164 _draw

## src/ui/box_panel.gd (253 lines) — A chest, grave or Builder's Chest. Click a stack to move it to your bag;
- src/ui/box_panel.gd:1 BoxPanel
- src/ui/box_panel.gd:21 _ready
- src/ui/box_panel.gd:54 open
- src/ui/box_panel.gd:69 _on_visibility
- src/ui/box_panel.gd:74 _shut_lid
- src/ui/box_panel.gd:83 has_items
- src/ui/box_panel.gd:90 refresh
- src/ui/box_panel.gd:152 _on_slot_input
- src/ui/box_panel.gd:165 _show_ways
- src/ui/box_panel.gd:190 _show_missing
- src/ui/box_panel.gd:208 _need_row
- src/ui/box_panel.gd:234 _process
- src/ui/box_panel.gd:240 _drag
- src/ui/box_panel.gd:248 _can_drop
- src/ui/box_panel.gd:252 _drop

## src/ui/build_menu.gd (518 lines) — Pick what to build (B while holding the Build Hammer).
- src/ui/build_menu.gd:1 BuildMenu
- src/ui/build_menu.gd:25 _ready
- src/ui/build_menu.gd:51 pieces_in
- src/ui/build_menu.gd:60 tab_of
- src/ui/build_menu.gd:68 tab_pieces
- src/ui/build_menu.gd:78 can_build
- src/ui/build_menu.gd:83 card_note
- src/ui/build_menu.gd:92 refresh
- src/ui/build_menu.gd:118 _heading
- src/ui/build_menu.gd:137 _material_column
- src/ui/build_menu.gd:146 _material_card
- src/ui/build_menu.gd:183 _piece_column
- src/ui/build_menu.gd:266 piece_for_material
- src/ui/build_menu.gd:277 _family_for
- src/ui/build_menu.gd:282 station_item
- src/ui/build_menu.gd:286 _cost_text
- src/ui/build_menu.gd:295 _piece_button
- src/ui/build_menu.gd:343 _detail_box
- src/ui/build_menu.gd:385 _need_row
- src/ui/build_menu.gd:407 _key_hints
- src/ui/build_menu.gd:434 zoom_for
- src/ui/build_menu.gd:438 _z
- src/ui/build_menu.gd:442 _v
- src/ui/build_menu.gd:447 _cap_style
- src/ui/build_menu.gd:461 _icon
- src/ui/build_menu.gd:472 _tick
- src/ui/build_menu.gd:486 _ignore_mouse
- src/ui/build_menu.gd:493 piece_picture
- src/ui/build_menu.gd:499 missing
- src/ui/build_menu.gd:511 needs_text

## src/ui/compass.gd (333 lines) — The compass strip at the top of the screen (F970 part 3, owner, Nov 29: "compass like skyrim, when u get close
- src/ui/compass.gd:1 Compass
- src/ui/compass.gd:43 _ready
- src/ui/compass.gd:82 _make_label
- src/ui/compass.gd:94 _process
- src/ui/compass.gd:102 _me
- src/ui/compass.gd:107 strip_x
- src/ui/compass.gd:115 bearing
- src/ui/compass.gd:119 _draw
- src/ui/compass.gd:188 _edge_fade
- src/ui/compass.gd:192 _marker
- src/ui/compass.gd:212 _draw_pins
- src/ui/compass.gd:244 _bed
- src/ui/compass.gd:256 _on_discovered
- src/ui/compass.gd:277 show_title
- src/ui/compass.gd:296 reveal_time
- src/ui/compass.gd:302 reveal_bbcode
- src/ui/compass.gd:324 _safe
- src/ui/compass.gd:329 _title_font

## src/ui/craft_panel.gd (914 lines) — The crafting list: by hand (shown next to the bag) or at a station (press E at it).
- src/ui/craft_panel.gd:1 CraftPanel
- src/ui/craft_panel.gd:46 _ready
- src/ui/craft_panel.gd:139 make_upgrade_panel
- src/ui/craft_panel.gd:158 reset_amount
- src/ui/craft_panel.gd:165 tab_of
- src/ui/craft_panel.gd:182 open_for
- src/ui/craft_panel.gd:189 refresh
- src/ui/craft_panel.gd:292 craft_time
- src/ui/craft_panel.gd:304 stock_of
- src/ui/craft_panel.gd:312 can_make_count
- src/ui/craft_panel.gd:323 batch_time
- src/ui/craft_panel.gd:329 start_making
- src/ui/craft_panel.gd:354 cancel_making
- src/ui/craft_panel.gd:363 _finish
- src/ui/craft_panel.gd:368 _me
- src/ui/craft_panel.gd:374 _process
- src/ui/craft_panel.gd:403 _prog
- src/ui/craft_panel.gd:412 _upgrade_rows
- src/ui/craft_panel.gd:441 _upgrade_card
- src/ui/craft_panel.gd:534 repairable_here
- src/ui/craft_panel.gd:543 _ready_to_make
- src/ui/craft_panel.gd:551 _can_chain
- src/ui/craft_panel.gd:556 _chain_plan
- src/ui/craft_panel.gd:568 chain_lines
- src/ui/craft_panel.gd:586 _fuel_have
- src/ui/craft_panel.gd:591 _card
- src/ui/craft_panel.gd:665 _name_detail
- src/ui/craft_panel.gd:675 timed_text
- src/ui/craft_panel.gd:688 _show_detail
- src/ui/craft_panel.gd:740 _gem_bench
- src/ui/craft_panel.gd:826 _rune_slab
- src/ui/craft_panel.gd:869 station_role
- src/ui/craft_panel.gd:881 _food_lines

## src/ui/dev_items.gd (134 lines) — The owner's item menu (F8, Nov 19: "a menu where if I click an item, it just gets into my inventory so I don't
- src/ui/dev_items.gd:1 DevItems
- src/ui/dev_items.gd:18 _ready
- src/ui/dev_items.gd:63 tabs_of
- src/ui/dev_items.gd:88 all_ids
- src/ui/dev_items.gd:100 refresh
- src/ui/dev_items.gd:124 give

## src/ui/dev_menu.gd (117 lines) — The owner's dev menu (P, Nov 16): place ANY ready-made blueprint to preview it (learned or not, no hammer
- src/ui/dev_menu.gd:1 DevMenu
- src/ui/dev_menu.gd:15 enabled
- src/ui/dev_menu.gd:20 all_blueprints
- src/ui/dev_menu.gd:30 _ready
- src/ui/dev_menu.gd:53 places
- src/ui/dev_menu.gd:77 refresh

## src/ui/farm_panel.gd (103 lines) — F892 (owner, Nov 25: "open the plot's menu, put a seed in, and see that plant growing on the plot"): E at a Fa
- src/ui/farm_panel.gd:1 FarmPanel
- src/ui/farm_panel.gd:18 _ready
- src/ui/farm_panel.gd:34 open
- src/ui/farm_panel.gd:41 _process
- src/ui/farm_panel.gd:47 plantable
- src/ui/farm_panel.gd:55 _refresh
- src/ui/farm_panel.gd:89 _button
- src/ui/farm_panel.gd:101 _ask

## src/ui/first_cards.gd (122 lines) — F870 (owner, Nov 25: "teach with pictures, not words"): the first time you meet something new (your lantern, a
- src/ui/first_cards.gd:1 FirstCards
- src/ui/first_cards.gd:52 _init
- src/ui/first_cards.gd:64 _in_auto_checks
- src/ui/first_cards.gd:69 load_setting
- src/ui/first_cards.gd:75 set_hints
- src/ui/first_cards.gd:84 picture
- src/ui/first_cards.gd:92 meet
- src/ui/first_cards.gd:103 check

## src/ui/food_slots.gd (140 lines) — The foods and drink you have eaten, as picture slots next to the health bar (owner, Nov 23, F426):
- src/ui/food_slots.gd:1 FoodSlots
- src/ui/food_slots.gd:24 _init
- src/ui/food_slots.gd:38 show_buffs
- src/ui/food_slots.gd:52 slot_count
- src/ui/food_slots.gd:57 shown
- src/ui/food_slots.gd:64 _fit
- src/ui/food_slots.gd:77 Slot

## src/ui/goal_line.gd (106 lines) — F103 (owner, Dec 4: "don't know how to progress", "a stone sword should come quickly"): one short goal under t
- src/ui/goal_line.gd:1 GoalLine
- src/ui/goal_line.gd:28 _ready
- src/ui/goal_line.gd:45 menu_open
- src/ui/goal_line.gd:52 next_step
- src/ui/goal_line.gd:60 goal_text
- src/ui/goal_line.gd:74 _process

## src/ui/graphics_settings.gd (172 lines) — Graphics settings (owner, Nov 19: "optimize... for potato computers"; plan: docs/research/Voxel game performan
- src/ui/graphics_settings.gd:1 GraphicsSettings
- src/ui/graphics_settings.gd:33 load_and_apply
- src/ui/graphics_settings.gd:51 guess
- src/ui/graphics_settings.gd:57 choose
- src/ui/graphics_settings.gd:67 set_value
- src/ui/graphics_settings.gd:76 set_fps
- src/ui/graphics_settings.gd:83 apply
- src/ui/graphics_settings.gd:105 apply_env
- src/ui/graphics_settings.gd:118 light_count
- src/ui/graphics_settings.gd:123 grass
- src/ui/graphics_settings.gd:128 chunk_share
- src/ui/graphics_settings.gd:134 lantern_shadow_mode
- src/ui/graphics_settings.gd:140 cheap_light
- src/ui/graphics_settings.gd:148 apply_window
- src/ui/graphics_settings.gd:158 set_fullscreen
- src/ui/graphics_settings.gd:164 save

## src/ui/hit_arrows.gd (68 lines) — F765 (research, owner asked Nov 22): when a creature you can't see winds up to hit you (behind you, or off the
- src/ui/hit_arrows.gd:1 HitArrows
- src/ui/hit_arrows.gd:16 _init
- src/ui/hit_arrows.gd:23 _process
- src/ui/hit_arrows.gd:28 arrow_dir
- src/ui/hit_arrows.gd:36 edge_pos
- src/ui/hit_arrows.gd:42 _draw

## src/ui/hitbox_debug.gd (418 lines) — Press F10 in-game to open/close this overlay (F9 is already "god mode").
- src/ui/hitbox_debug.gd:1 HitboxDebug
- src/ui/hitbox_debug.gd:35 _ready
- src/ui/hitbox_debug.gd:44 _setup_mesh
- src/ui/hitbox_debug.gd:59 _exit_tree
- src/ui/hitbox_debug.gd:64 set_dwarf
- src/ui/hitbox_debug.gd:72 _unhandled_input
- src/ui/hitbox_debug.gd:86 _process
- src/ui/hitbox_debug.gd:118 _batch_rings
- src/ui/hitbox_debug.gd:135 _draw_capsule
- src/ui/hitbox_debug.gd:157 _build_panel
- src/ui/hitbox_debug.gd:265 _hdr
- src/ui/hitbox_debug.gd:273 _row
- src/ui/hitbox_debug.gd:307 _refresh_label
- src/ui/hitbox_debug.gd:320 _update_all_labels
- src/ui/hitbox_debug.gd:329 _adjust
- src/ui/hitbox_debug.gd:342 _live_set
- src/ui/hitbox_debug.gd:359 _save
- src/ui/hitbox_debug.gd:369 _load
- src/ui/hitbox_debug.gd:387 _reset
- src/ui/hitbox_debug.gd:399 _print_final
- src/ui/hitbox_debug.gd:414 _find_row

## src/ui/hud.gd (1799 lines) — Everything drawn on top of the game: crosshair, what you're aiming at,
- src/ui/hud.gd:1 Hud
- src/ui/hud.gd:109 _ready
- src/ui/hud.gd:126 _build
- src/ui/hud.gd:533 _build_gear_panel
- src/ui/hud.gd:569 aim_parts
- src/ui/hud.gd:588 _label
- src/ui/hud.gd:598 _overlay
- src/ui/hud.gd:620 _make_slot
- src/ui/hud.gd:654 _add_key_plate
- src/ui/hud.gd:678 _size_slot
- src/ui/hud.gd:712 _slot_style
- src/ui/hud.gd:724 _refresh_slots
- src/ui/hud.gd:793 _show_cooldown
- src/ui/hud.gd:842 cooldown_seconds
- src/ui/hud.gd:848 cooldown_shade_height
- src/ui/hud.gd:856 _show_wear
- src/ui/hud.gd:891 wear_bar_rect
- src/ui/hud.gd:897 wear_color
- src/ui/hud.gd:901 _on_slot_input
- src/ui/hud.gd:967 _slot_drag
- src/ui/hud.gd:978 _slot_can_drop
- src/ui/hud.gd:982 _slot_drop
- src/ui/hud.gd:997 drag_picture
- src/ui/hud.gd:1013 _slot_outline
- src/ui/hud.gd:1022 wants_equip_click
- src/ui/hud.gd:1031 _quick_equip
- src/ui/hud.gd:1044 _on_dig_feedback
- src/ui/hud.gd:1058 show_first_card
- src/ui/hud.gd:1067 show_quest
- src/ui/hud.gd:1077 show_toast
- src/ui/hud.gd:1087 set_loading_progress
- src/ui/hud.gd:1091 set_loading
- src/ui/hud.gd:1098 is_bag_open
- src/ui/hud.gd:1104 _layout_panels
- src/ui/hud.gd:1143 _place_hotbar
- src/ui/hud.gd:1160 _place_vitals
- src/ui/hud.gd:1207 _size_hotbar
- src/ui/hud.gd:1214 is_hotbar_in_bag
- src/ui/hud.gd:1218 set_bag_open
- src/ui/hud.gd:1233 open_farm
- src/ui/hud.gd:1242 open_box
- src/ui/hud.gd:1250 is_build_menu_open
- src/ui/hud.gd:1254 set_build_menu_open
- src/ui/hud.gd:1261 is_dev_menu_open
- src/ui/hud.gd:1265 set_dev_menu_open
- src/ui/hud.gd:1273 open_builder_chest
- src/ui/hud.gd:1280 is_blueprints_open
- src/ui/hud.gd:1284 set_blueprints_open
- src/ui/hud.gd:1292 is_map_open
- src/ui/hud.gd:1296 set_map_open
- src/ui/hud.gd:1305 is_skills_open
- src/ui/hud.gd:1309 set_skills_open
- src/ui/hud.gd:1318 open_station
- src/ui/hud.gd:1324 is_paused
- src/ui/hud.gd:1328 set_paused
- src/ui/hud.gd:1349 _build_pause
- src/ui/hud.gd:1406 _update_work_bar
- src/ui/hud.gd:1425 _update_bolt_wheel
- src/ui/hud.gd:1437 _update_reload_bar
- src/ui/hud.gd:1453 _process
- src/ui/hud.gd:1584 _refresh_selection
- src/ui/hud.gd:1593 _on_hurt
- src/ui/hud.gd:1605 _lift_badges
- src/ui/hud.gd:1612 _update_edge_status
- src/ui/hud.gd:1629 _update_ghost_bar
- src/ui/hud.gd:1644 _show_carry
- src/ui/hud.gd:1657 _local_dwarf
- src/ui/hud.gd:1664 _exit_tree
- src/ui/hud.gd:1669 _unhandled_input
- src/ui/hud.gd:1682 _input
- src/ui/hud.gd:1702 hotbar_key
- src/ui/hud.gd:1710 take_down_text
- src/ui/hud.gd:1718 steadiness_text
- src/ui/hud.gd:1728 _show_worn_badge
- src/ui/hud.gd:1762 _show_equip_ring
- src/ui/hud.gd:1793 _draw_equip_ring

## src/ui/ink_reveal_fx.gd (25 lines) — F1130: the king's page's words appear one after another ([ink]...[/ink]). Letters before `front` show; the las
- src/ui/ink_reveal_fx.gd:1 InkRevealFx
- src/ui/ink_reveal_fx.gd:14 _process_custom_fx

## src/ui/iron_style.gd (391 lines) — Dec 10 (owner, artifact rounds: "dwarven strong and rough", "rusted, scratched"): old forged iron round every
- src/ui/iron_style.gd:1 IronStyle
- src/ui/iron_style.gd:21 _draw
- src/ui/iron_style.gd:63 _band
- src/ui/iron_style.gd:133 _panel_dress
- src/ui/iron_style.gd:162 _corner
- src/ui/iron_style.gd:189 _strap
- src/ui/iron_style.gd:201 _engrave
- src/ui/iron_style.gd:227 _chip
- src/ui/iron_style.gd:239 _rust_blob
- src/ui/iron_style.gd:248 _rust_run
- src/ui/iron_style.gd:257 plate
- src/ui/iron_style.gd:270 dents
- src/ui/iron_style.gd:282 rivet
- src/ui/iron_style.gd:290 hole
- src/ui/iron_style.gd:296 bolt
- src/ui/iron_style.gd:320 _bevel
- src/ui/iron_style.gd:333 _soft_dot
- src/ui/iron_style.gd:342 _fan
- src/ui/iron_style.gd:349 _bounds
- src/ui/iron_style.gd:356 _octagon
- src/ui/iron_style.gd:366 _band_pt
- src/ui/iron_style.gd:375 _iron_at
- src/ui/iron_style.gd:382 _low_index
- src/ui/iron_style.gd:390 _jit

## src/ui/item_tip_slot.gd (37 lines) — A bag/hotbar slot whose hover tip is a framed box with coloured text (F831, owner Nov 24: "better explanation
- src/ui/item_tip_slot.gd:1 ItemTipSlot
- src/ui/item_tip_slot.gd:11 _make_custom_tooltip
- src/ui/item_tip_slot.gd:30 _style

## src/ui/learned_cards.gd (97 lines) — Owner (Nov 19): "any time you learn a recipe it should say on the left-hand side, like a pop-up, and actually 
- src/ui/learned_cards.gd:1 LearnedCards
- src/ui/learned_cards.gd:15 _ready
- src/ui/learned_cards.gd:32 show_card
- src/ui/learned_cards.gd:86 show_recipe
- src/ui/learned_cards.gd:96 show_blueprint

## src/ui/loading_screen.gd (135 lines) — The loading screen (owner F1097, Dec 2): real game pictures fading one into the next every few seconds, the ti
- src/ui/loading_screen.gd:1 LoadingScreen
- src/ui/loading_screen.gd:49 glide
- src/ui/loading_screen.gd:57 _init
- src/ui/loading_screen.gd:101 _text
- src/ui/loading_screen.gd:109 _load_pic
- src/ui/loading_screen.gd:114 _process

## src/ui/map_data.gd (197 lines) — The explored map: one parchment page per "floor" (20 m of height) in each biome, 1 pixel = 1 meter.
- src/ui/map_data.gd:1 MapData
- src/ui/map_data.gd:22 _init
- src/ui/map_data.gd:33 floors_at
- src/ui/map_data.gd:37 center_x
- src/ui/map_data.gd:45 page_size
- src/ui/map_data.gd:49 floor_count
- src/ui/map_data.gd:53 floor_of
- src/ui/map_data.gd:58 to_pixel
- src/ui/map_data.gd:65 reveal
- src/ui/map_data.gd:103 shown_pages
- src/ui/map_data.gd:108 full_done
- src/ui/map_data.gd:114 fill_full
- src/ui/map_data.gd:145 _start_fill
- src/ui/map_data.gd:166 to_data
- src/ui/map_data.gd:176 load_data
- src/ui/map_data.gd:189 seen_fraction

## src/ui/map_panel.gd (254 lines) — The map screen (M). F1127 (owner, Dec 2): one hand-drawn parchment map of the biome (MapView): scroll to zoom,
- src/ui/map_panel.gd:1 MapPanel
- src/ui/map_panel.gd:28 _ready
- src/ui/map_panel.gd:96 _legend_symbol
- src/ui/map_panel.gd:104 _draw_symbol
- src/ui/map_panel.gd:122 _build_header
- src/ui/map_panel.gd:152 slots_of
- src/ui/map_panel.gd:179 refresh_header
- src/ui/map_panel.gd:200 _slot
- src/ui/map_panel.gd:230 open
- src/ui/map_panel.gd:241 show_floor
- src/ui/map_panel.gd:253 _places_seen

## src/ui/map_view.gd (439 lines) — The map's paper (F1127, owner Dec 2): one hand-drawn parchment page for the whole biome, all depths on it at o
- src/ui/map_view.gd:1 MapView
- src/ui/map_view.gd:45 _init
- src/ui/map_view.gd:62 show_map
- src/ui/map_view.gd:75 _upload_pages
- src/ui/map_view.gd:87 _process
- src/ui/map_view.gd:101 set_focus
- src/ui/map_view.gd:107 page_m
- src/ui/map_view.gd:112 min_zoom
- src/ui/map_view.gd:118 clamp_view
- src/ui/map_view.gd:124 to_view
- src/ui/map_view.gd:128 to_page
- src/ui/map_view.gd:133 world_to_view
- src/ui/map_view.gd:138 view_to_world
- src/ui/map_view.gd:145 zoom_at
- src/ui/map_view.gd:154 pan_by
- src/ui/map_view.gd:160 refresh
- src/ui/map_view.gd:169 _gui_input
- src/ui/map_view.gd:197 seen
- src/ui/map_view.gd:205 _maker
- src/ui/map_view.gd:213 _pins
- src/ui/map_view.gd:219 pins_shown
- src/ui/map_view.gd:230 pin_at
- src/ui/map_view.gd:242 places_seen
- src/ui/map_view.gd:255 place_lines
- src/ui/map_view.gd:273 dungeon_id
- src/ui/map_view.gd:282 boss_beaten
- src/ui/map_view.gd:291 player_triangle
- src/ui/map_view.gd:297 _draw_ink
- src/ui/map_view.gd:315 _draw_depth
- src/ui/map_view.gd:342 _draw_hover
- src/ui/map_view.gd:364 _build_edit
- src/ui/map_view.gd:399 open_edit
- src/ui/map_view.gd:412 close_edit
- src/ui/map_view.gd:418 edit_open
- src/ui/map_view.gd:422 _save_edit
- src/ui/map_view.gd:429 _delete_edit
- src/ui/map_view.gd:436 _edit_keys

## src/ui/perk_tree_view.gd (224 lines) — The perk tree in the middle of the skills window (owner, Nov 19-20; mock-up: claude.ai/artifact/MBTFW9LdXc4mA3
- src/ui/perk_tree_view.gd:1 PerkTreeView
- src/ui/perk_tree_view.gd:57 _ready
- src/ui/perk_tree_view.gd:93 _drag
- src/ui/perk_tree_view.gd:100 drag_picture
- src/ui/perk_tree_view.gd:111 _scale
- src/ui/perk_tree_view.gd:115 _center
- src/ui/perk_tree_view.gd:119 _gui_input
- src/ui/perk_tree_view.gd:140 _clamp_pan
- src/ui/perk_tree_view.gd:146 spot
- src/ui/perk_tree_view.gd:155 radius
- src/ui/perk_tree_view.gd:160 refresh
- src/ui/perk_tree_view.gd:174 _draw
- src/ui/perk_tree_view.gd:189 _draw_over

## src/ui/pickup_feed.gd (138 lines) — F885 (owner, Nov 25: "every resource you pick up should pop up on the left: its picture and the amount"): a sh
- src/ui/pickup_feed.gd:1 PickupFeed
- src/ui/pickup_feed.gd:19 _ready
- src/ui/pickup_feed.gd:26 quiet_for
- src/ui/pickup_feed.gd:36 watch
- src/ui/pickup_feed.gd:56 add
- src/ui/pickup_feed.gd:105 _text
- src/ui/pickup_feed.gd:111 lantern_refilled
- src/ui/pickup_feed.gd:115 clock
- src/ui/pickup_feed.gd:120 _process
- src/ui/pickup_feed.gd:130 _drop
- src/ui/pickup_feed.gd:137 shown

## src/ui/rune_burner.gd (355 lines) — Dec 10 (owner OK'd the artifact): now and then a big dwarf rune burns itself into an empty spot of a panel,
- src/ui/rune_burner.gd:1 RuneBurner
- src/ui/rune_burner.gd:30 _ready
- src/ui/rune_burner.gd:41 _process
- src/ui/rune_burner.gd:78 try_spawn
- src/ui/rune_burner.gd:111 blockers
- src/ui/rune_burner.gd:132 _make
- src/ui/rune_burner.gd:160 _glyph
- src/ui/rune_burner.gd:183 _alphabet
- src/ui/rune_burner.gd:193 _diamond
- src/ui/rune_burner.gd:197 _placed
- src/ui/rune_burner.gd:201 _word
- src/ui/rune_burner.gd:217 _bind
- src/ui/rune_burner.gd:230 _seal
- src/ui/rune_burner.gd:261 _pen
- src/ui/rune_burner.gd:276 _each_drawn
- src/ui/rune_burner.gd:293 _drawn_lines
- src/ui/rune_burner.gd:313 _draw
- src/ui/rune_burner.gd:328 _draw_glow

## src/ui/screen_edge_flash.gd (137 lines) — A glow along the screen edges (F695): a quick red flash the moment you lose health, and a look
- src/ui/screen_edge_flash.gd:1 ScreenEdgeFlash
- src/ui/screen_edge_flash.gd:49 _ready
- src/ui/screen_edge_flash.gd:59 flash_hit
- src/ui/screen_edge_flash.gd:68 set_status
- src/ui/screen_edge_flash.gd:86 set_daze
- src/ui/screen_edge_flash.gd:100 set_tired
- src/ui/screen_edge_flash.gd:105 set_health
- src/ui/screen_edge_flash.gd:110 _process

## src/ui/scroll_reveal.gd (272 lines) — F1130 (owner, Dec 3): a king's page you pick up opens on screen as a scroll, then goes into the journal (J).
- src/ui/scroll_reveal.gd:1 ScrollReveal
- src/ui/scroll_reveal.gd:42 open
- src/ui/scroll_reveal.gd:53 _ready
- src/ui/scroll_reveal.gd:62 _build
- src/ui/scroll_reveal.gd:134 _rod
- src/ui/scroll_reveal.gd:150 _center
- src/ui/scroll_reveal.gd:159 _play
- src/ui/scroll_reveal.gd:192 _fade_glow
- src/ui/scroll_reveal.gd:198 _rolled
- src/ui/scroll_reveal.gd:219 _write
- src/ui/scroll_reveal.gd:225 _process
- src/ui/scroll_reveal.gd:233 busy
- src/ui/scroll_reveal.gd:237 show_all
- src/ui/scroll_reveal.gd:244 close
- src/ui/scroll_reveal.gd:260 _input

## src/ui/settings_panel.gd (325 lines) — The Settings panel (owner F187 mock-up): sound volume, mute, mouse speed and graphics (owner, Nov 19), remembe
- src/ui/settings_panel.gd:1 SettingsPanel
- src/ui/settings_panel.gd:13 _ready
- src/ui/settings_panel.gd:241 show_tab
- src/ui/settings_panel.gd:255 _build_controls
- src/ui/settings_panel.gd:301 _show_keys
- src/ui/settings_panel.gd:307 _input
- src/ui/settings_panel.gd:321 _row

## src/ui/skill_popup.gd (104 lines) — F870 (owner, Nov 25: "too much text"): the skills are no longer always on screen (top right). A skill only pop
- src/ui/skill_popup.gd:1 SkillPopup
- src/ui/skill_popup.gd:25 _ready
- src/ui/skill_popup.gd:48 watch
- src/ui/skill_popup.gd:68 text
- src/ui/skill_popup.gd:72 _snapshot
- src/ui/skill_popup.gd:83 icon
- src/ui/skill_popup.gd:88 _show_skill
- src/ui/skill_popup.gd:99 _show_level

## src/ui/skills_panel.gd (646 lines) — The K window, two tabs (owner, Nov 20, F445):
- src/ui/skills_panel.gd:1 SkillsPanel
- src/ui/skills_panel.gd:48 perk_icon
- src/ui/skills_panel.gd:54 skill_icon
- src/ui/skills_panel.gd:59 _ready
- src/ui/skills_panel.gd:67 set_ui
- src/ui/skills_panel.gd:76 _px
- src/ui/skills_panel.gd:80 _lbl
- src/ui/skills_panel.gd:87 _build
- src/ui/skills_panel.gd:214 _framed
- src/ui/skills_panel.gd:225 _scrolled
- src/ui/skills_panel.gd:233 show_tab
- src/ui/skills_panel.gd:259 _progress
- src/ui/skills_panel.gd:265 refresh
- src/ui/skills_panel.gd:298 _show_notes
- src/ui/skills_panel.gd:334 show_quest
- src/ui/skills_panel.gd:373 _show_creatures
- src/ui/skills_panel.gd:399 _wrapped
- src/ui/skills_panel.gd:410 _show_skills
- src/ui/skills_panel.gd:438 _pad_row
- src/ui/skills_panel.gd:448 _toggle_skill
- src/ui/skills_panel.gd:454 next_star
- src/ui/skills_panel.gd:461 _skill_card
- src/ui/skills_panel.gd:536 _skill_bar
- src/ui/skills_panel.gd:559 _drag_key
- src/ui/skills_panel.gd:569 _put_on_key
- src/ui/skills_panel.gd:575 _show_detail
- src/ui/skills_panel.gd:645 _ability_keys

## src/ui/sound_settings.gd (151 lines) — Volume and mute (feedback F15) and mouse speed (F187), set on the Settings panel and remembered
- src/ui/sound_settings.gd:1 SoundSettings
- src/ui/sound_settings.gd:27 load_and_apply
- src/ui/sound_settings.gd:47 apply
- src/ui/sound_settings.gd:60 set_volume
- src/ui/sound_settings.gd:66 set_music_volume
- src/ui/sound_settings.gd:72 set_effects_volume
- src/ui/sound_settings.gd:78 set_voice_volume
- src/ui/sound_settings.gd:84 set_muted
- src/ui/sound_settings.gd:90 set_mouse_scale
- src/ui/sound_settings.gd:95 set_camera_shake
- src/ui/sound_settings.gd:100 set_fov
- src/ui/sound_settings.gd:105 set_head_bob
- src/ui/sound_settings.gd:110 set_brightness
- src/ui/sound_settings.gd:116 set_subtitles
- src/ui/sound_settings.gd:122 set_ui_size
- src/ui/sound_settings.gd:129 apply_ui
- src/ui/sound_settings.gd:135 save

## src/ui/start_menu.gd (410 lines) — The first screen (F87): your saved worlds (play, host for friends, delete), a new world
- src/ui/start_menu.gd:41 _ready
- src/ui/start_menu.gd:174 _show_part
- src/ui/start_menu.gd:182 _fill_worlds
- src/ui/start_menu.gd:238 _rename_toggle
- src/ui/start_menu.gd:258 _open_world
- src/ui/start_menu.gd:273 ask_delete
- src/ui/start_menu.gd:281 _make_confirm
- src/ui/start_menu.gd:321 _unhandled_input
- src/ui/start_menu.gd:327 _delete_confirmed
- src/ui/start_menu.gd:335 set_status
- src/ui/start_menu.gd:342 _make_face_picker
- src/ui/start_menu.gd:370 _seed
- src/ui/start_menu.gd:374 _name
- src/ui/start_menu.gd:378 _field
- src/ui/start_menu.gd:387 _button
- src/ui/start_menu.gd:397 _gold
- src/ui/start_menu.gd:408 _process

## src/ui/stun_feel.gd (78 lines) — F1133 (owner, Dec 2: "there is no warning"): what you feel as your own stun meter fills.
- src/ui/stun_feel.gd:1 StunFeel
- src/ui/stun_feel.gd:24 daze_level
- src/ui/stun_feel.gd:33 warn
- src/ui/stun_feel.gd:40 beat_hz
- src/ui/stun_feel.gd:47 ring_db
- src/ui/stun_feel.gd:60 update

## src/ui/stun_prompt.gd (72 lines) — F1271 (owner, Dec 8: "nothing tells you that you have to press a button to shorten the stun"; owner picked a b
- src/ui/stun_prompt.gd:1 StunPrompt
- src/ui/stun_prompt.gd:17 _init
- src/ui/stun_prompt.gd:23 show_for
- src/ui/stun_prompt.gd:31 _process
- src/ui/stun_prompt.gd:39 _draw

## src/ui/subtitles.gd (78 lines) — F760 (research, owner asked Nov 22): the words of a voice line under the picture, in a dark box so they read o
- src/ui/subtitles.gd:1 Subtitles
- src/ui/subtitles.gd:17 say
- src/ui/subtitles.gd:28 _init
- src/ui/subtitles.gd:58 show_line
- src/ui/subtitles.gd:67 showing
- src/ui/subtitles.gd:71 font_size
- src/ui/subtitles.gd:75 _process

## src/ui/ui_kit.gd (297 lines) — The menu look for every panel, slot and button. Dec 10 (owner: the painted oak-and-gold kit "looks AI sloppy",
- src/ui/ui_kit.gd:1 UiKit
- src/ui/ui_kit.gd:37 heading_font
- src/ui/ui_kit.gd:45 style
- src/ui/ui_kit.gd:63 _make
- src/ui/ui_kit.gd:124 _iron
- src/ui/ui_kit.gd:138 _forged_panel
- src/ui/ui_kit.gd:159 panel
- src/ui/ui_kit.gd:167 title
- src/ui/ui_kit.gd:188 label
- src/ui/ui_kit.gd:198 gold_button
- src/ui/ui_kit.gd:214 dark_button
- src/ui/ui_kit.gd:232 slider
- src/ui/ui_kit.gd:251 line_edit
- src/ui/ui_kit.gd:261 divider
- src/ui/ui_kit.gd:273 clear
- src/ui/ui_kit.gd:280 fit
- src/ui/ui_kit.gd:285 hearts

## src/ui/vital_dial.gd (106 lines) — A small round dial for hunger or thirst (F229): a bronze ring, and inside it a coloured
- src/ui/vital_dial.gd:19 _init
- src/ui/vital_dial.gd:35 _update_tip
- src/ui/vital_dial.gd:41 set_value
- src/ui/vital_dial.gd:49 _process
- src/ui/vital_dial.gd:55 _frac
- src/ui/vital_dial.gd:59 _fill_color
- src/ui/vital_dial.gd:63 _draw
- src/ui/vital_dial.gd:84 _draw_picture
- src/ui/vital_dial.gd:96 liquid_points

## src/ui/weight_dial.gd (93 lines) — Carry weight dial (owner, Nov 23, F793): sits centred above the hunger and thirst dials.
- src/ui/weight_dial.gd:16 _init
- src/ui/weight_dial.gd:23 set_carry
- src/ui/weight_dial.gd:36 _update_tip
- src/ui/weight_dial.gd:43 _process
- src/ui/weight_dial.gd:49 _frac
- src/ui/weight_dial.gd:54 _fill_color
- src/ui/weight_dial.gd:63 _draw
- src/ui/weight_dial.gd:92 _shows_heavy_line

## src/world/auto_smelt.gd (116 lines) — Furnaces that run themselves (feedback F32):
- src/world/auto_smelt.gd:1 AutoSmelt
- src/world/auto_smelt.gd:20 feed
- src/world/auto_smelt.gd:40 _has_job
- src/world/auto_smelt.gd:48 chests_near
- src/world/auto_smelt.gd:61 _count
- src/world/auto_smelt.gd:68 _take
- src/world/auto_smelt.gd:81 _fuel
- src/world/auto_smelt.gd:87 _start
- src/world/auto_smelt.gd:110 store

## src/world/breadcrumbs.gd (446 lines) — Breadcrumbs along the old path (F752, owner Nov 30: "mix, about every 40 m, along the whole old path"). About 
- src/world/breadcrumbs.gd:1 Breadcrumbs
- src/world/breadcrumbs.gd:34 plan
- src/world/breadcrumbs.gd:85 _aim
- src/world/breadcrumbs.gd:123 _walk_all
- src/world/breadcrumbs.gd:146 aim_of
- src/world/breadcrumbs.gd:156 _near
- src/world/breadcrumbs.gd:164 _rune_spot
- src/world/breadcrumbs.gd:172 _rune_at
- src/world/breadcrumbs.gd:194 _wall_ok
- src/world/breadcrumbs.gd:213 _crystal_spot
- src/world/breadcrumbs.gd:242 _init
- src/world/breadcrumbs.gd:246 _exit_tree
- src/world/breadcrumbs.gd:253 refresh
- src/world/breadcrumbs.gd:269 _frame
- src/world/breadcrumbs.gd:280 build
- src/world/breadcrumbs.gd:318 _rune
- src/world/breadcrumbs.gd:348 _crystals
- src/world/breadcrumbs.gd:370 _glow_mat
- src/world/breadcrumbs.gd:383 _light
- src/world/breadcrumbs.gd:410 _glyph_tex

## src/world/cave_generator.gd (18 lines) — Hands Voxel Tools the blocks that the Cave Maker designs.
- src/world/cave_generator.gd:1 CaveGenerator
- src/world/cave_generator.gd:9 _init
- src/world/cave_generator.gd:13 _get_used_channels_mask
- src/world/cave_generator.gd:17 _generate_block

## src/world/cave_maker.gd (4817 lines) — Cave Maker: turns a seed number into a cave.
- src/world/cave_maker.gd:1 CaveMaker
- src/world/cave_maker.gd:114 _static_init
- src/world/cave_maker.gd:132 use_layout
- src/world/cave_maker.gd:154 has_zone2
- src/world/cave_maker.gd:159 half_of
- src/world/cave_maker.gd:164 _half_at_cx
- src/world/cave_maker.gd:265 _init
- src/world/cave_maker.gd:399 _try_variants
- src/world/cave_maker.gd:417 _fit_score
- src/world/cave_maker.gd:423 _tick
- src/world/cave_maker.gd:433 _plan_secrets
- src/world/cave_maker.gd:444 _with_secrets
- src/world/cave_maker.gd:454 secret_plug_at
- src/world/cave_maker.gd:462 _secret_ore
- src/world/cave_maker.gd:474 _lay_out
- src/world/cave_maker.gd:492 _add_column
- src/world/cave_maker.gd:507 _seg_inside_room
- src/world/cave_maker.gd:536 _plan_dungeons
- src/world/cave_maker.gd:552 _make_dungeon_only
- src/world/cave_maker.gd:570 door_clear
- src/world/cave_maker.gd:576 _make_ruin_only
- src/world/cave_maker.gd:595 _dungeon_sdf
- src/world/cave_maker.gd:603 in_dungeon_stone
- src/world/cave_maker.gd:610 _overlaps_dungeon
- src/world/cave_maker.gd:617 reserve
- src/world/cave_maker.gd:622 is_reserved
- src/world/cave_maker.gd:661 _plan_breadcrumbs
- src/world/cave_maker.gd:667 _plan_mine_fires
- src/world/cave_maker.gd:673 _plan_signposts
- src/world/cave_maker.gd:679 _plan_landmarks
- src/world/cave_maker.gd:686 _plan_trail
- src/world/cave_maker.gd:701 on_trail
- src/world/cave_maker.gd:706 _trail_dist2
- src/world/cave_maker.gd:727 _trail_near_box
- src/world/cave_maker.gd:742 is_trail_floor
- src/world/cave_maker.gd:762 _reserve_tower
- src/world/cave_maker.gd:793 _spot_cache_key
- src/world/cave_maker.gd:808 _code_print
- src/world/cave_maker.gd:834 _variant_memory
- src/world/cave_maker.gd:841 _list_files
- src/world/cave_maker.gd:849 _reserve_tower_now
- src/world/cave_maker.gd:966 _pick_pillar_spiral
- src/world/cave_maker.gd:984 _plan_cavern_columns
- src/world/cave_maker.gd:1036 _plan_room_columns
- src/world/cave_maker.gd:1102 _plan_columns
- src/world/cave_maker.gd:1129 _column_fits
- src/world/cave_maker.gd:1155 _in_column
- src/world/cave_maker.gd:1174 _plan_bridges
- src/world/cave_maker.gd:1244 _plan_bridges_v11
- src/world/cave_maker.gd:1337 _over_tower_ground
- src/world/cave_maker.gd:1348 _first_cave_bridge
- src/world/cave_maker.gd:1388 _bridge_has_room
- src/world/cave_maker.gd:1405 guide_points
- src/world/cave_maker.gd:1438 _rel
- src/world/cave_maker.gd:1443 _leads_on
- src/world/cave_maker.gd:1464 on_bridge
- src/world/cave_maker.gd:1471 _bridge_blocks
- src/world/cave_maker.gd:1499 _add_bridge
- src/world/cave_maker.gd:1521 _drop_bridges_in_ruins
- src/world/cave_maker.gd:1537 _bridge_in_ruin
- src/world/cave_maker.gd:1556 _bridge_dist
- src/world/cave_maker.gd:1573 _bridges_min
- src/world/cave_maker.gd:1583 _with_columns
- src/world/cave_maker.gd:1606 _plan_colonnades
- src/world/cave_maker.gd:1651 _plan_start
- src/world/cave_maker.gd:1731 hall_to_world
- src/world/cave_maker.gd:1738 gate_xform
- src/world/cave_maker.gd:1743 _plan_hall
- src/world/cave_maker.gd:1801 _start_plan
- src/world/cave_maker.gd:1819 _hall_fits
- src/world/cave_maker.gd:1861 _great_hall_dist
- src/world/cave_maker.gd:1879 _great_hall_fits
- src/world/cave_maker.gd:1897 _hall_dist
- src/world/cave_maker.gd:1916 _round_rect
- src/world/cave_maker.gd:1922 _place_hall_things
- src/world/cave_maker.gd:1967 _hall_floor_free
- src/world/cave_maker.gd:1981 _start_fits
- src/world/cave_maker.gd:2006 _place_start_things
- src/world/cave_maker.gd:2047 _start_dist
- src/world/cave_maker.gd:2064 _capsule_dist
- src/world/cave_maker.gd:2072 _near_start
- src/world/cave_maker.gd:2091 in_start_safe
- src/world/cave_maker.gd:2103 _start_overlaps
- src/world/cave_maker.gd:2108 in_start_plug
- src/world/cave_maker.gd:2122 _setup_noise
- src/world/cave_maker.gd:2174 _place_rooms
- src/world/cave_maker.gd:2194 _count_big
- src/world/cave_maker.gd:2202 _far_from_rooms
- src/world/cave_maker.gd:2212 _connect_rooms
- src/world/cave_maker.gd:2260 _dig_gates
- src/world/cave_maker.gd:2294 _nearest_room
- src/world/cave_maker.gd:2311 mouth
- src/world/cave_maker.gd:2317 _dig_worm
- src/world/cave_maker.gd:2333 _clamp_inside
- src/world/cave_maker.gd:2396 _place_rooms_v2
- src/world/cave_maker.gd:2463 dist_scale
- src/world/cave_maker.gd:2467 _place_rooms_v20
- src/world/cave_maker.gd:2564 _place_live_halls
- src/world/cave_maker.gd:2591 _dungeon_area
- src/world/cave_maker.gd:2599 _keep_rock_for
- src/world/cave_maker.gd:2650 _keep_start_strip
- src/world/cave_maker.gd:2674 _box_hits_room
- src/world/cave_maker.gd:2679 _box_hits_keep
- src/world/cave_maker.gd:2687 _clear_of_keep
- src/world/cave_maker.gd:2696 _before_keep_door
- src/world/cave_maker.gd:2712 _off_keep
- src/world/cave_maker.gd:2734 _crosses_keep
- src/world/cave_maker.gd:2756 place_of
- src/world/cave_maker.gd:2769 ruin_room_free
- src/world/cave_maker.gd:2775 _take_ruin_room
- src/world/cave_maker.gd:2790 _clear_of_first
- src/world/cave_maker.gd:2798 huge_first
- src/world/cave_maker.gd:2805 star_room
- src/world/cave_maker.gd:2816 quiet_room
- src/world/cave_maker.gd:2825 first_cavern
- src/world/cave_maker.gd:2838 _set_proportions
- src/world/cave_maker.gd:2901 _reshape
- src/world/cave_maker.gd:2919 _is_tall
- src/world/cave_maker.gd:2925 _cliff_mouth
- src/world/cave_maker.gd:2937 _dig_ledge
- src/world/cave_maker.gd:2946 _ledge_path
- src/world/cave_maker.gd:2962 _ledge_points
- src/world/cave_maker.gd:2975 _ledge_in_air
- src/world/cave_maker.gd:2986 _link_cost
- src/world/cave_maker.gd:2990 _connect_rooms_v2
- src/world/cave_maker.gd:3069 _dig_passage
- src/world/cave_maker.gd:3125 _pick_kind
- src/world/cave_maker.gd:3139 _kind_size
- src/world/cave_maker.gd:3155 _dig_worm_v2
- src/world/cave_maker.gd:3184 _trim_in_rooms
- src/world/cave_maker.gd:3206 _deep_inside
- src/world/cave_maker.gd:3214 _assign_shapes
- src/world/cave_maker.gd:3237 _sdf_with_v2
- src/world/cave_maker.gd:3314 _floor_wear
- src/world/cave_maker.gd:3345 _wear_at
- src/world/cave_maker.gd:3352 _room_dist_v2
- src/world/cave_maker.gd:3377 _fallen_block
- src/world/cave_maker.gd:3390 _shaft_dist
- src/world/cave_maker.gd:3406 _seg_shape
- src/world/cave_maker.gd:3447 _bake_shapes
- src/world/cave_maker.gd:3514 _grid_add
- src/world/cave_maker.gd:3527 _find_spawn
- src/world/cave_maker.gd:3533 find_floor
- src/world/cave_maker.gd:3544 _plan_pois
- src/world/cave_maker.gd:3575 _plan_places_v20
- src/world/cave_maker.gd:3596 _dungeon_in_world
- src/world/cave_maker.gd:3602 _dungeon_live
- src/world/cave_maker.gd:3610 _fill_empty_v20
- src/world/cave_maker.gd:3629 _plan_shafts
- src/world/cave_maker.gd:3709 near_shaft
- src/world/cave_maker.gd:3718 _shaft_fits
- src/world/cave_maker.gd:3747 _plan_walkfix
- src/world/cave_maker.gd:3757 _index_mines
- src/world/cave_maker.gd:3768 in_mineshaft
- src/world/cave_maker.gd:3796 mine_floor
- src/world/cave_maker.gd:3805 _plan_rooms_old
- src/world/cave_maker.gd:3852 _plan_shrines
- src/world/cave_maker.gd:3906 _shrine_wall_ok
- src/world/cave_maker.gd:3940 shrine_world
- src/world/cave_maker.gd:3945 shrine_local
- src/world/cave_maker.gd:3951 _shrine_dist
- src/world/cave_maker.gd:3988 _sh_ell
- src/world/cave_maker.gd:3993 _sh_arch
- src/world/cave_maker.gd:4001 _plan_carved_shrine
- src/world/cave_maker.gd:4067 _in_shrine
- src/world/cave_maker.gd:4079 _ramp_high_holes
- src/world/cave_maker.gd:4118 _dig_ramp
- src/world/cave_maker.gd:4136 _ramp_points
- src/world/cave_maker.gd:4159 _ramp_badness
- src/world/cave_maker.gd:4174 _add_poi
- src/world/cave_maker.gd:4178 _far_from_pois
- src/world/cave_maker.gd:4189 _solid_around
- src/world/cave_maker.gd:4201 pois_of
- src/world/cave_maker.gd:4206 biome_at
- src/world/cave_maker.gd:4234 block_value
- src/world/cave_maker.gd:4244 _hash01
- src/world/cave_maker.gd:4251 _corner
- src/world/cave_maker.gd:4264 sdf_at
- src/world/cave_maker.gd:4284 _smooth_at
- src/world/cave_maker.gd:4297 material_at
- src/world/cave_maker.gd:4331 _wall_rock
- src/world/cave_maker.gd:4339 _sdf_with
- src/world/cave_maker.gd:4379 _wall_bumps
- src/world/cave_maker.gd:4392 march_slack
- src/world/cave_maker.gd:4401 _rock_detail
- src/world/cave_maker.gd:4413 _ledge
- src/world/cave_maker.gd:4421 _floor_guard
- src/world/cave_maker.gd:4434 rockiness_at
- src/world/cave_maker.gd:4439 gate_free_z
- src/world/cave_maker.gd:4452 _room_dist
- src/world/cave_maker.gd:4461 _seg_dist
- src/world/cave_maker.gd:4473 _region_dist
- src/world/cave_maker.gd:4486 _gate_dist
- src/world/cave_maker.gd:4495 _smin
- src/world/cave_maker.gd:4501 _is_clay
- src/world/cave_maker.gd:4506 _is_patch
- src/world/cave_maker.gd:4514 _pick_deeps
- src/world/cave_maker.gd:4538 in_deeps
- src/world/cave_maker.gd:4545 _is_ore
- src/world/cave_maker.gd:4564 _is_tin
- src/world/cave_maker.gd:4576 tin_kept_clear
- src/world/cave_maker.gd:4590 generate_block
- src/world/cave_maker.gd:4724 _coarse_sdf
- src/world/cave_maker.gd:4777 _block_inside_a_biome
- src/world/cave_maker.gd:4786 _fill_ore
- src/world/cave_maker.gd:4796 _fill_tin
- src/world/cave_maker.gd:4806 _fill_border
- src/world/cave_maker.gd:4815 _overlaps

## src/world/cave_walk.gd (708 lines) — The cave walker (owner, Dec 1, F989: "some caves are not connected, I had to go through walls"). Layout 21's z
- src/world/cave_walk.gd:1 CaveWalk
- src/world/cave_walk.gd:30 _init
- src/world/cave_walk.gd:38 repair
- src/world/cave_walk.gd:56 apply
- src/world/cave_walk.gd:83 floors
- src/world/cave_walk.gd:118 _index_shafts
- src/world/cave_walk.gd:130 _in_zone
- src/world/cave_walk.gd:135 walk
- src/world/cave_walk.gd:170 spot
- src/world/cave_walk.gd:180 height
- src/world/cave_walk.gd:185 pos
- src/world/cave_walk.gd:190 home
- src/world/cave_walk.gd:203 lost_rooms
- src/world/cave_walk.gd:218 wanted
- src/world/cave_walk.gd:225 room_reached
- src/world/cave_walk.gd:248 _join
- src/world/cave_walk.gd:321 _detour_path
- src/world/cave_walk.gd:405 _try
- src/world/cave_walk.gd:441 _reach
- src/world/cave_walk.gd:472 _area_of
- src/world/cave_walk.gd:493 _best_path
- src/world/cave_walk.gd:565 _best_ladder
- src/world/cave_walk.gd:636 _ladder_fits
- src/world/cave_walk.gd:654 _badness
- src/world/cave_walk.gd:692 _built
- src/world/cave_walk.gd:702 _forget

## src/world/dungeon_build.gd (2295 lines) — Builds a dungeon's insides in the game (owner, Nov 19): the root wood floors, walls, ceilings and doorways, th
- src/world/dungeon_build.gd:1 DungeonBuild
- src/world/dungeon_build.gd:302 ladder_at
- src/world/dungeon_build.gd:310 load_plan
- src/world/dungeon_build.gd:323 demo_seal
- src/world/dungeon_build.gd:334 thing_kind
- src/world/dungeon_build.gd:367 _xform
- src/world/dungeon_build.gd:374 placements
- src/world/dungeon_build.gd:395 _ready
- src/world/dungeon_build.gd:422 _hook
- src/world/dungeon_build.gd:452 place_lootables
- src/world/dungeon_build.gd:461 _exit_tree
- src/world/dungeon_build.gd:468 sign_spot
- src/world/dungeon_build.gd:487 sign_clear
- src/world/dungeon_build.gd:495 _build_sign
- src/world/dungeon_build.gd:551 update_signs
- src/world/dungeon_build.gd:556 _show_tick
- src/world/dungeon_build.gd:578 batch_cells
- src/world/dungeon_build.gd:588 _build
- src/world/dungeon_build.gd:677 _build_things
- src/world/dungeon_build.gd:735 _scene
- src/world/dungeon_build.gd:745 lies_low
- src/world/dungeon_build.gd:756 _own_mesh
- src/world/dungeon_build.gd:776 warm_look
- src/world/dungeon_build.gd:787 add_boxes
- src/world/dungeon_build.gd:791 _add_boxes
- src/world/dungeon_build.gd:825 surface_of
- src/world/dungeon_build.gd:834 _is_flat_junk
- src/world/dungeon_build.gd:838 _rel_xform
- src/world/dungeon_build.gd:849 id_of
- src/world/dungeon_build.gd:858 ask_hit
- src/world/dungeon_build.gd:869 _rpc_hit
- src/world/dungeon_build.gd:878 request_hit
- src/world/dungeon_build.gd:934 request_monster_hit
- src/world/dungeon_build.gd:959 _break
- src/world/dungeon_build.gd:971 is_broken
- src/world/dungeon_build.gd:977 _ev_hit
- src/world/dungeon_build.gd:989 _ev_broke
- src/world/dungeon_build.gd:1038 _hide
- src/world/dungeon_build.gd:1057 _tumble
- src/world/dungeon_build.gd:1097 _chunk_fall
- src/world/dungeon_build.gd:1128 _turned
- src/world/dungeon_build.gd:1133 _free_later
- src/world/dungeon_build.gd:1144 _topple
- src/world/dungeon_build.gd:1191 _apply_broken
- src/world/dungeon_build.gd:1206 _fall
- src/world/dungeon_build.gd:1219 _drip_lands
- src/world/dungeon_build.gd:1235 drip_damage
- src/world/dungeon_build.gd:1246 _drop_drip
- src/world/dungeon_build.gd:1273 _parts
- src/world/dungeon_build.gd:1283 _physics_process
- src/world/dungeon_build.gd:1348 _traps_hit_creatures
- src/world/dungeon_build.gd:1372 near_crusher
- src/world/dungeon_build.gd:1381 _under_crusher
- src/world/dungeon_build.gd:1398 _check_deadly_drop
- src/world/dungeon_build.gd:1411 _check_bites
- src/world/dungeon_build.gd:1426 biting_space
- src/world/dungeon_build.gd:1439 drip_time
- src/world/dungeon_build.gd:1444 drip_warn
- src/world/dungeon_build.gd:1448 drip_fall
- src/world/dungeon_build.gd:1453 _check_heal
- src/world/dungeon_build.gd:1492 basin_key
- src/world/dungeon_build.gd:1499 _make_crusher
- src/world/dungeon_build.gd:1525 crusher_bodies
- src/world/dungeon_build.gd:1534 crush_down
- src/world/dungeon_build.gd:1547 crushing
- src/world/dungeon_build.gd:1553 crushers_awake
- src/world/dungeon_build.gd:1561 _check_crushers_wake
- src/world/dungeon_build.gd:1572 set_crushers_awake
- src/world/dungeon_build.gd:1590 _move_crusher
- src/world/dungeon_build.gd:1637 _build_lift
- src/world/dungeon_build.gd:1667 lift_up
- src/world/dungeon_build.gd:1681 lift_state
- src/world/dungeon_build.gd:1686 _move_lift
- src/world/dungeon_build.gd:1692 on_lift
- src/world/dungeon_build.gd:1700 _host_lift
- src/world/dungeon_build.gd:1746 _set_lift
- src/world/dungeon_build.gd:1757 list_id
- src/world/dungeon_build.gd:1761 is_door_open
- src/world/dungeon_build.gd:1767 is_seal_open
- src/world/dungeon_build.gd:1774 _on_dungeon_room
- src/world/dungeon_build.gd:1793 _sync_doors
- src/world/dungeon_build.gd:1825 is_gate_open
- src/world/dungeon_build.gd:1831 opened_by_hand
- src/world/dungeon_build.gd:1837 use_info
- src/world/dungeon_build.gd:1871 ask_use
- src/world/dungeon_build.gd:1892 _rpc_use
- src/world/dungeon_build.gd:1900 request_use
- src/world/dungeon_build.gd:1923 _ev_hand_door
- src/world/dungeon_build.gd:1937 is_secret_lever
- src/world/dungeon_build.gd:1943 lever_door
- src/world/dungeon_build.gd:1954 _pull_secret_lever
- src/world/dungeon_build.gd:1972 _ev_secret_lever
- src/world/dungeon_build.gd:1979 _on_gate_changed
- src/world/dungeon_build.gd:1997 is_portcullis_shut
- src/world/dungeon_build.gd:2006 _starts_shut
- src/world/dungeon_build.gd:2011 _lift_won_gates
- src/world/dungeon_build.gd:2020 _check_portcullises
- src/world/dungeon_build.gd:2048 in_room
- src/world/dungeon_build.gd:2057 _set_portcullis
- src/world/dungeon_build.gd:2064 _store_portcullis
- src/world/dungeon_build.gd:2075 _ev_portcullis
- src/world/dungeon_build.gd:2085 _move_portcullis
- src/world/dungeon_build.gd:2117 _pull_lever
- src/world/dungeon_build.gd:2135 _on_seal_changed
- src/world/dungeon_build.gd:2143 _on_door_changed
- src/world/dungeon_build.gd:2155 _open_door
- src/world/dungeon_build.gd:2177 _close_door
- src/world/dungeon_build.gd:2190 deadly_space
- src/world/dungeon_build.gd:2214 show_scroll
- src/world/dungeon_build.gd:2272 add_chests

## src/world/dungeon_keys.gd (338 lines) — Keys and locked round doors of the medium and big Zone 1 dungeons (owner, Nov 20, F237; key names from
- src/world/dungeon_keys.gd:1 DungeonKeys
- src/world/dungeon_keys.gd:57 _ready
- src/world/dungeon_keys.gd:61 _process
- src/world/dungeon_keys.gd:70 keys_of
- src/world/dungeon_keys.gd:75 item_data
- src/world/dungeon_keys.gd:89 add_door
- src/world/dungeon_keys.gd:94 locks_of
- src/world/dungeon_keys.gd:99 is_open
- src/world/dungeon_keys.gd:105 set_lock
- src/world/dungeon_keys.gd:117 boss_has_key
- src/world/dungeon_keys.gd:122 drop_key
- src/world/dungeon_keys.gd:135 ask_unlock
- src/world/dungeon_keys.gd:143 _rpc_unlock
- src/world/dungeon_keys.gd:150 request_unlock
- src/world/dungeon_keys.gd:172 _ev_door
- src/world/dungeon_keys.gd:184 add_gate
- src/world/dungeon_keys.gd:188 gate_open
- src/world/dungeon_keys.gd:192 ask_pull_lever
- src/world/dungeon_keys.gd:200 _rpc_pull_lever
- src/world/dungeon_keys.gd:207 request_pull_lever
- src/world/dungeon_keys.gd:226 _ev_gate
- src/world/dungeon_keys.gd:238 add_seal
- src/world/dungeon_keys.gd:242 seal_open
- src/world/dungeon_keys.gd:247 _test_world
- src/world/dungeon_keys.gd:251 ask_unseal
- src/world/dungeon_keys.gd:259 _rpc_unseal
- src/world/dungeon_keys.gd:266 request_unseal
- src/world/dungeon_keys.gd:289 _ev_seal
- src/world/dungeon_keys.gd:301 tick
- src/world/dungeon_keys.gd:320 _take_back
- src/world/dungeon_keys.gd:334 _someone_near

## src/world/dungeon_list.gd (39 lines) — The 12 dungeons of Zone 1 (owner, Nov 20, F237; docs/design/zone1-dungeons/). Only the list: placing and build
- src/world/dungeon_list.gd:1 DungeonList
- src/world/dungeon_list.gd:30 get_dungeon
- src/world/dungeon_list.gd:38 recipe_of

## src/world/dungeon_loot.gd (48 lines) — Dungeon chests that fill up again (owner, Nov 19, F237; docs/design/zone1-dungeons-plan.md). An hour of play a
- src/world/dungeon_loot.gd:1 DungeonLoot
- src/world/dungeon_loot.gd:12 add
- src/world/dungeon_loot.gd:21 tick
- src/world/dungeon_loot.gd:43 _someone_near

## src/world/dungeon_map.gd (1204 lines) — Dungeons dug into solid rock (owner, Nov 19, 2026: docs/decisions/2026-11-19-dungeons.md).
- src/world/dungeon_map.gd:1 DungeonMap
- src/world/dungeon_map.gd:851 place
- src/world/dungeon_map.gd:895 mouth_z
- src/world/dungeon_map.gd:900 to_local
- src/world/dungeon_map.gd:906 to_world
- src/world/dungeon_map.gd:911 near_box
- src/world/dungeon_map.gd:920 sdf
- src/world/dungeon_map.gd:933 covers
- src/world/dungeon_map.gd:938 space_at
- src/world/dungeon_map.gd:949 space_floor
- src/world/dungeon_map.gd:958 _rough_in
- src/world/dungeon_map.gd:970 rough_bump
- src/world/dungeon_map.gd:984 _box_in
- src/world/dungeon_map.gd:997 find_spot
- src/world/dungeon_map.gd:1028 _tries_v20
- src/world/dungeon_map.gd:1054 _clear_of_keeps
- src/world/dungeon_map.gd:1066 _solid_run
- src/world/dungeon_map.gd:1075 _clear_of_dungeons
- src/world/dungeon_map.gd:1091 _no
- src/world/dungeon_map.gd:1097 _try

## src/world/dungeon_variety.gd (40 lines) — Same dungeon, a bit different in each world (owner, Nov 20, F237; docs/design/zone1-dungeons/traps-and-variety
- src/world/dungeon_variety.gd:1 DungeonVariety
- src/world/dungeon_variety.gd:19 pick
- src/world/dungeon_variety.gd:37 _rng

## src/world/glow_field.gd (777 lines) — Shows the glowing crystals and mushrooms that the Glow Placer picked.
- src/world/glow_field.gd:1 GlowField
- src/world/glow_field.gd:41 build
- src/world/glow_field.gd:66 get_spot
- src/world/glow_field.gd:70 spot_count
- src/world/glow_field.gd:74 spots_near
- src/world/glow_field.gd:92 glow_spots_near
- src/world/glow_field.gd:109 _cell
- src/world/glow_field.gd:113 _grid_add
- src/world/glow_field.gd:126 set_chops
- src/world/glow_field.gd:143 restore_spot
- src/world/glow_field.gd:160 remove_spot
- src/world/glow_field.gd:178 id_of
- src/world/glow_field.gd:184 _add_node
- src/world/glow_field.gd:264 _add_solid
- src/world/glow_field.gd:300 _model_of
- src/world/glow_field.gd:313 _cave_mesh
- src/world/glow_field.gd:338 _tint_glow_parts
- src/world/glow_field.gd:382 _bend_mushroom
- src/world/glow_field.gd:412 _push_mushrooms
- src/world/glow_field.gd:427 _add_drip
- src/world/glow_field.gd:487 drop_time
- src/world/glow_field.gd:492 _surface_of
- src/world/glow_field.gd:500 _material_for
- src/world/glow_field.gd:515 crystal_pulse
- src/world/glow_field.gd:525 _process
- src/world/glow_field.gd:591 _giant_mesh
- src/world/glow_field.gd:625 _make_crystal_mesh
- src/world/glow_field.gd:643 _make_mushroom_mesh
- src/world/glow_field.gd:668 _make_twig_mesh
- src/world/glow_field.gd:688 _make_fiber_mesh
- src/world/glow_field.gd:705 _soft_blade
- src/world/glow_field.gd:736 _make_root_mesh
- src/world/glow_field.gd:753 _root_tube

## src/world/glow_placer.gd (808 lines) — Glow Placer: picks spots on cave surfaces for things you can harvest:
- src/world/glow_placer.gd:1 GlowPlacer
- src/world/glow_placer.gd:56 place
- src/world/glow_placer.gd:66 _place
- src/world/glow_placer.gd:146 _ensure_first_drip
- src/world/glow_placer.gd:191 _add_bridge_roots
- src/world/glow_placer.gd:230 _add_low_crystals
- src/world/glow_placer.gd:273 _add_more_roots
- src/world/glow_placer.gd:305 _mix_crystal_colours
- src/world/glow_placer.gd:321 _thin_crystals_under_stars
- src/world/glow_placer.gd:340 star_patch
- src/world/glow_placer.gd:344 _shader_hash
- src/world/glow_placer.gd:349 _vnoise
- src/world/glow_placer.gd:362 _add_twigs
- src/world/glow_placer.gd:392 _add_wood_everywhere
- src/world/glow_placer.gd:426 _move_roots_to_tunnels
- src/world/glow_placer.gd:464 _root_tunnels
- src/world/glow_placer.gd:471 _tunnel_root
- src/world/glow_placer.gd:513 _add_tunnel_roots
- src/world/glow_placer.gd:539 _try_tunnel_root
- src/world/glow_placer.gd:551 _in_kept_clear
- src/world/glow_placer.gd:563 _add_first_drip
- src/world/glow_placer.gd:592 _add_start_spots
- src/world/glow_placer.gd:618 _spaced
- src/world/glow_placer.gd:627 _grid_put
- src/world/glow_placer.gd:634 _spaced_grid
- src/world/glow_placer.gd:647 _add_spot
- src/world/glow_placer.gd:652 _random_dir
- src/world/glow_placer.gd:657 _try_add
- src/world/glow_placer.gd:698 size_boost
- src/world/glow_placer.gd:710 _solid_ground
- src/world/glow_placer.gd:717 _pick_kind
- src/world/glow_placer.gd:733 _pick_fungal
- src/world/glow_placer.gd:750 _march
- src/world/glow_placer.gd:763 normal_at
- src/world/glow_placer.gd:777 drip_fall
- src/world/glow_placer.gd:786 drip_near
- src/world/glow_placer.gd:798 drips_above
- src/world/glow_placer.gd:807 is_plant

## src/world/kingdom_door.gd (279 lines) — F1129 (owner, Dec 2): the Kingdom Door in the start hall's back wall (layout 23, CaveMaker "the start hall").
- src/world/kingdom_door.gd:1 KingdomDoor
- src/world/kingdom_door.gd:51 make
- src/world/kingdom_door.gd:62 is_door
- src/world/kingdom_door.gd:66 _enter_tree
- src/world/kingdom_door.gd:70 _exit_tree
- src/world/kingdom_door.gd:75 _ready
- src/world/kingdom_door.gd:111 _dress_great_hall
- src/world/kingdom_door.gd:125 _model
- src/world/kingdom_door.gd:137 _body
- src/world/kingdom_door.gd:149 _add_trimesh
- src/world/kingdom_door.gd:162 _add_box
- src/world/kingdom_door.gd:174 _add_fire
- src/world/kingdom_door.gd:190 _add_crystal_glow
- src/world/kingdom_door.gd:202 _process
- src/world/kingdom_door.gd:216 _watch_state
- src/world/kingdom_door.gd:231 open_door
- src/world/kingdom_door.gd:240 is_open
- src/world/kingdom_door.gd:245 _pose
- src/world/kingdom_door.gd:258 _ease
- src/world/kingdom_door.gd:263 _make_key
- src/world/kingdom_door.gd:274 use_info

## src/world/landmarks.gd (502 lines) — Landmark beacons (F970 part 1, owner, Nov 29): an old dwarf Fire Bowl stands beside the old path where it reac
- src/world/landmarks.gd:1 Landmarks
- src/world/landmarks.gd:42 _init
- src/world/landmarks.gd:46 _exit_tree
- src/world/landmarks.gd:53 plan
- src/world/landmarks.gd:113 place_name
- src/world/landmarks.gd:141 _spot
- src/world/landmarks.gd:164 _edge_spot
- src/world/landmarks.gd:193 _door_spot
- src/world/landmarks.gd:213 wall_dist
- src/world/landmarks.gd:230 plan_mine_fires
- src/world/landmarks.gd:259 _mine_mouth_spot
- src/world/landmarks.gd:288 _floor_at
- src/world/landmarks.gd:293 _fits
- src/world/landmarks.gd:322 build
- src/world/landmarks.gd:378 _build_mine_fires
- src/world/landmarks.gd:416 set_found
- src/world/landmarks.gd:436 is_found
- src/world/landmarks.gd:440 _show
- src/world/landmarks.gd:462 icon
- src/world/landmarks.gd:472 _reserved_but
- src/world/landmarks.gd:487 newly_found

## src/world/loot_props.gd (302 lines) — Lootable decor (handover Nov 22, section 4): a coin chest, a charcoal bay, an ingot cart... You press E, you g
- src/world/loot_props.gd:1 LootProps
- src/world/loot_props.gd:73 _ready
- src/world/loot_props.gd:81 model_id
- src/world/loot_props.gd:86 is_lootable
- src/world/loot_props.gd:90 empty_model
- src/world/loot_props.gd:94 key_of
- src/world/loot_props.gd:100 is_looted
- src/world/loot_props.gd:106 place
- src/world/loot_props.gd:142 use_info
- src/world/loot_props.gd:152 ask_loot
- src/world/loot_props.gd:162 _rpc_loot
- src/world/loot_props.gd:169 request_loot
- src/world/loot_props.gd:197 _ev_looted
- src/world/loot_props.gd:202 _show_looted
- src/world/loot_props.gd:229 _process
- src/world/loot_props.gd:246 tidy_ruin
- src/world/loot_props.gd:256 apply_looted
- src/world/loot_props.gd:266 place_ruin

## src/world/mat.gd (71 lines) — Rock materials. Each voxel stores one of these numbers.
- src/world/mat.gd:1 Mat
- src/world/mat.gd:50 is_ore
- src/world/mat.gd:54 hardness
- src/world/mat.gd:58 min_tier
- src/world/mat.gd:63 is_diggable
- src/world/mat.gd:68 hits_needed

## src/world/mine_traps.gd (2666 lines) — Lampwick Drift's mine traps and lamps (owner, Nov 20, F477; plan: docs/design/zone1-dungeons/02-lampwick-drift
- src/world/mine_traps.gd:1 MineTraps
- src/world/mine_traps.gd:203 brazier_wait
- src/world/mine_traps.gd:207 brazier_spread
- src/world/mine_traps.gd:211 brazier_hot
- src/world/mine_traps.gd:282 kind_of
- src/world/mine_traps.gd:345 _ready
- src/world/mine_traps.gd:352 setup
- src/world/mine_traps.gd:569 show_spent
- src/world/mine_traps.gd:628 step
- src/world/mine_traps.gd:679 _near_any
- src/world/mine_traps.gd:688 lit
- src/world/mine_traps.gd:693 _light
- src/world/mine_traps.gd:713 _ev_lamp
- src/world/mine_traps.gd:728 cart_xform
- src/world/mine_traps.gd:747 _flat_dir
- src/world/mine_traps.gd:756 _place_cart
- src/world/mine_traps.gd:778 cart_distance
- src/world/mine_traps.gd:785 cart_motion
- src/world/mine_traps.gd:799 _run_cart
- src/world/mine_traps.gd:863 _release_cart
- src/world/mine_traps.gd:873 on_broke
- src/world/mine_traps.gd:940 swing_angle
- src/world/mine_traps.gd:945 swing_angle_of
- src/world/mine_traps.gd:951 _swing_pose
- src/world/mine_traps.gd:962 _flop_pose
- src/world/mine_traps.gd:976 ball_at
- src/world/mine_traps.gd:983 swing_touches
- src/world/mine_traps.gd:995 _move_swing
- src/world/mine_traps.gd:1018 _knock_creatures
- src/world/mine_traps.gd:1034 _drop_swing
- src/world/mine_traps.gd:1061 flail_angle
- src/world/mine_traps.gd:1065 _flail_pose
- src/world/mine_traps.gd:1075 flail_ball_at
- src/world/mine_traps.gd:1079 _move_flail
- src/world/mine_traps.gd:1111 _spiked_post
- src/world/mine_traps.gd:1133 _stop_flail
- src/world/mine_traps.gd:1149 brazier_spill
- src/world/mine_traps.gd:1153 _brazier_pose
- src/world/mine_traps.gd:1163 _ev_creak
- src/world/mine_traps.gd:1173 _tip_brazier
- src/world/mine_traps.gd:1218 _spread_embers
- src/world/mine_traps.gd:1229 _cool_embers
- src/world/mine_traps.gd:1243 _check_brazier
- src/world/mine_traps.gd:1271 _topple_pose
- src/world/mine_traps.gd:1279 _ev_wobble
- src/world/mine_traps.gd:1292 _topple_wall
- src/world/mine_traps.gd:1305 topple_catches
- src/world/mine_traps.gd:1312 _check_topple
- src/world/mine_traps.gd:1341 _plank_fall
- src/world/mine_traps.gd:1347 _drop_plank
- src/world/mine_traps.gd:1368 _shut_jaws
- src/world/mine_traps.gd:1394 _ev_slide
- src/world/mine_traps.gd:1404 _ev_hold
- src/world/mine_traps.gd:1415 _dart_of
- src/world/mine_traps.gd:1430 dart_line
- src/world/mine_traps.gd:1435 _fire_bolt
- src/world/mine_traps.gd:1453 _trip
- src/world/mine_traps.gd:1465 _fire_dart
- src/world/mine_traps.gd:1492 is_crossbow
- src/world/mine_traps.gd:1498 _slam_spikes
- src/world/mine_traps.gd:1511 on_spike_floor
- src/world/mine_traps.gd:1516 _fire_spikes
- src/world/mine_traps.gd:1552 spike_group
- src/world/mine_traps.gd:1565 chest_by
- src/world/mine_traps.gd:1577 fires_on_open
- src/world/mine_traps.gd:1582 open_spikes_near
- src/world/mine_traps.gd:1590 spikes_near
- src/world/mine_traps.gd:1604 bell_left
- src/world/mine_traps.gd:1611 mine_bell
- src/world/mine_traps.gd:1646 _ev_bell_hit
- src/world/mine_traps.gd:1656 _ev_bell_mined
- src/world/mine_traps.gd:1665 _bell_gone
- src/world/mine_traps.gd:1673 on_hit
- src/world/mine_traps.gd:1737 use_info
- src/world/mine_traps.gd:1754 request_use
- src/world/mine_traps.gd:1800 host_check
- src/world/mine_traps.gd:1864 _moving_box
- src/world/mine_traps.gd:1883 _shoot_box
- src/world/mine_traps.gd:1899 spear_out
- src/world/mine_traps.gd:1913 spear_reach
- src/world/mine_traps.gd:1919 in_spears
- src/world/mine_traps.gd:1931 wakes_spears
- src/world/mine_traps.gd:1937 _move_spears
- src/world/mine_traps.gd:1977 spike_pop_out
- src/world/mine_traps.gd:1994 on_pop_floor
- src/world/mine_traps.gd:2001 _pop_spikes
- src/world/mine_traps.gd:2057 _ev_spears_wake
- src/world/mine_traps.gd:2066 under_murder
- src/world/mine_traps.gd:2072 _check_murder
- src/world/mine_traps.gd:2087 _ev_murder
- src/world/mine_traps.gd:2098 _move_murder
- src/world/mine_traps.gd:2124 _ev_push
- src/world/mine_traps.gd:2135 push_wait
- src/world/mine_traps.gd:2140 push_out
- src/world/mine_traps.gd:2156 in_push
- src/world/mine_traps.gd:2163 _move_push
- src/world/mine_traps.gd:2195 _ev_press
- src/world/mine_traps.gd:2207 press_ready
- src/world/mine_traps.gd:2212 press_bait
- src/world/mine_traps.gd:2220 under_platen
- src/world/mine_traps.gd:2225 press_down
- src/world/mine_traps.gd:2241 press_slamming
- src/world/mine_traps.gd:2248 _move_press
- src/world/mine_traps.gd:2289 press_creature
- src/world/mine_traps.gd:2307 _ev_drop_deck
- src/world/mine_traps.gd:2319 deck_ready
- src/world/mine_traps.gd:2324 on_deck_plate
- src/world/mine_traps.gd:2330 deck_down
- src/world/mine_traps.gd:2347 _move_deck
- src/world/mine_traps.gd:2384 _ev_ash_fold
- src/world/mine_traps.gd:2396 fold_slope_y
- src/world/mine_traps.gd:2401 on_ash_fold
- src/world/mine_traps.gd:2406 fold_ready
- src/world/mine_traps.gd:2411 fold_down
- src/world/mine_traps.gd:2427 _check_ash_fold
- src/world/mine_traps.gd:2450 _ev_ramp_slide
- src/world/mine_traps.gd:2460 _move_ash_fold
- src/world/mine_traps.gd:2484 slag_motion
- src/world/mine_traps.gd:2495 _slag_xform
- src/world/mine_traps.gd:2503 _move_slag_roll
- src/world/mine_traps.gd:2555 slag_touches
- src/world/mine_traps.gd:2564 lift_up
- src/world/mine_traps.gd:2568 _lift_state
- src/world/mine_traps.gd:2577 lift_frac
- src/world/mine_traps.gd:2583 lift_moving
- src/world/mine_traps.gd:2588 lift_pos
- src/world/mine_traps.gd:2596 lift_of
- src/world/mine_traps.gd:2612 lift_end_near
- src/world/mine_traps.gd:2621 send_lift
- src/world/mine_traps.gd:2637 _move_lift

## src/world/mineshaft_field.gd (334 lines) — Old mineshafts (owner, Nov 29, F983): about 1 in 4 room-to-room tunnels were dug out by old dwarves (CaveMaker
- src/world/mineshaft_field.gd:1 MineshaftField
- src/world/mineshaft_field.gd:48 _init
- src/world/mineshaft_field.gd:52 _exit_tree
- src/world/mineshaft_field.gd:59 ladder_at
- src/world/mineshaft_field.gd:72 _ladder_inset
- src/world/mineshaft_field.gd:96 plan
- src/world/mineshaft_field.gd:112 _plan_fresh
- src/world/mineshaft_field.gd:208 _floor
- src/world/mineshaft_field.gd:221 _frame_fits
- src/world/mineshaft_field.gd:243 _spot_free
- src/world/mineshaft_field.gd:258 _add
- src/world/mineshaft_field.gd:265 build
- src/world/mineshaft_field.gd:291 _draw

## src/world/old_trail.gd (303 lines) — The old worn dirt path (owner, Nov 25, F870 step 5): faint packed dirt that links the start with every ruin an
- src/world/old_trail.gd:1 OldTrail
- src/world/old_trail.gd:33 plan
- src/world/old_trail.gd:228 _straight_ok
- src/world/old_trail.gd:248 _floor
- src/world/old_trail.gd:260 _nearest
- src/world/old_trail.gd:273 _push
- src/world/old_trail.gd:285 _pop

## src/world/peephole.gd (75 lines) — The glowing crack in the starting room's soft wall (feedback F10): "something is glowing
- src/world/peephole.gd:1 Peephole
- src/world/peephole.gd:17 make
- src/world/peephole.gd:42 _ready
- src/world/peephole.gd:70 _process

## src/world/plan_cache.gd (70 lines) — Faster second load (owner, Nov 19; docs/research/Voxel game performance plan.md): working out where every crys
- src/world/plan_cache.gd:1 PlanCache
- src/world/plan_cache.gd:24 get_or_make
- src/world/plan_cache.gd:47 _path
- src/world/plan_cache.gd:52 _fingerprint
- src/world/plan_cache.gd:66 _clean_old

## src/world/poi_field.gd (417 lines) — Shows the special places the Cave Maker planned (world doc 3.1): ruins, camps, rune
- src/world/poi_field.gd:1 PoiField
- src/world/poi_field.gd:22 build
- src/world/poi_field.gd:45 _ground_shrine
- src/world/poi_field.gd:79 _carved_shrine
- src/world/poi_field.gd:118 _rune_stone
- src/world/poi_field.gd:129 _decor
- src/world/poi_field.gd:133 _decor_at
- src/world/poi_field.gd:139 poi_id_of
- src/world/poi_field.gd:146 set_taken
- src/world/poi_field.gd:152 _make
- src/world/poi_field.gd:229 _col
- src/world/poi_field.gd:248 base_drop
- src/world/poi_field.gd:260 column_id_of
- src/world/poi_field.gd:266 column
- src/world/poi_field.gd:272 column_middle
- src/world/poi_field.gd:280 set_column_broken
- src/world/poi_field.gd:296 _settle_column
- src/world/poi_field.gd:328 _on_rock_changed
- src/world/poi_field.gd:348 _rng_for
- src/world/poi_field.gd:355 _on_floor
- src/world/poi_field.gd:361 _label
- src/world/poi_field.gd:374 _shape
- src/world/poi_field.gd:383 _part
- src/world/poi_field.gd:392 _mat
- src/world/poi_field.gd:396 _box
- src/world/poi_field.gd:402 _cyl
- src/world/poi_field.gd:411 _sphere

## src/world/rock_occluders.gd (346 lines) — F795 (owner, Nov 29): invisible blocker boxes inside solid rock, so the graphics card skips drawing caves,
- src/world/rock_occluders.gd:1 RockOccluders
- src/world/rock_occluders.gd:42 build
- src/world/rock_occluders.gd:61 is_built
- src/world/rock_occluders.gd:65 box_count
- src/world/rock_occluders.gd:73 _exit_tree
- src/world/rock_occluders.gd:79 _plan
- src/world/rock_occluders.gd:95 _deep_from
- src/world/rock_occluders.gd:105 _spread
- src/world/rock_occluders.gd:128 _i
- src/world/rock_occluders.gd:133 _finish
- src/world/rock_occluders.gd:149 _camera_pos
- src/world/rock_occluders.gd:159 _on_rock_changed
- src/world/rock_occluders.gd:191 _process
- src/world/rock_occluders.gd:225 _hide_too_close
- src/world/rock_occluders.gd:240 _bubble_regions
- src/world/rock_occluders.gd:256 _rebuild
- src/world/rock_occluders.gd:310 _all_ok
- src/world/rock_occluders.gd:320 _in_bubble
- src/world/rock_occluders.gd:329 _add_box
- src/world/rock_occluders.gd:338 boxes

## src/world/ruin_brewhall.gd (166 lines) — The Brewhall (owner, Nov 20, F479): the third ruin, an old dwarf tavern and brewery in clay brick, in a plain 
- src/world/ruin_brewhall.gd:1 RuinBrewhall
- src/world/ruin_brewhall.gd:26 pick_room
- src/world/ruin_brewhall.gd:46 pick
- src/world/ruin_brewhall.gd:87 _init
- src/world/ruin_brewhall.gd:99 _chest_spots
- src/world/ruin_brewhall.gd:103 _path_z
- src/world/ruin_brewhall.gd:107 _ready
- src/world/ruin_brewhall.gd:145 _process

## src/world/ruin_brickcrown.gd (544 lines) — Brickcrown Keep (owner, Nov 25, F895): the eleventh ruin, an old Stonehold stone fort built higher in Hearthbr
- src/world/ruin_brickcrown.gd:1 RuinBrickcrown
- src/world/ruin_brickcrown.gd:35 rooms_to_try
- src/world/ruin_brickcrown.gd:59 _smooth
- src/world/ruin_brickcrown.gd:66 in_rock_zone
- src/world/ruin_brickcrown.gd:80 dip_at
- src/world/ruin_brickcrown.gd:85 lump_at
- src/world/ruin_brickcrown.gd:92 ground_at
- src/world/ruin_brickcrown.gd:97 _n
- src/world/ruin_brickcrown.gd:115 yard_ceiling
- src/world/ruin_brickcrown.gd:138 ground
- src/world/ruin_brickcrown.gd:158 top_at
- src/world/ruin_brickcrown.gd:164 clear_at
- src/world/ruin_brickcrown.gd:211 back_rock
- src/world/ruin_brickcrown.gd:222 front_state
- src/world/ruin_brickcrown.gd:244 pick
- src/world/ruin_brickcrown.gd:296 _score
- src/world/ruin_brickcrown.gd:358 _column_in
- src/world/ruin_brickcrown.gd:364 columns_in
- src/world/ruin_brickcrown.gd:373 _init
- src/world/ruin_brickcrown.gd:386 _chest_spots
- src/world/ruin_brickcrown.gd:390 _path_z
- src/world/ruin_brickcrown.gd:394 _ready
- src/world/ruin_brickcrown.gd:423 lump_points
- src/world/ruin_brickcrown.gd:448 courtyard_points
- src/world/ruin_brickcrown.gd:464 carve_points
- src/world/ruin_brickcrown.gd:507 _bites_tower_rock
- src/world/ruin_brickcrown.gd:513 _process

## src/world/ruin_cliff_galleries.gd (539 lines) — The Cliff Galleries (owner, Nov 26, F913): the thirteenth ruin, dwarf homes up a tall cave wall, stone below a
- src/world/ruin_cliff_galleries.gd:1 RuinCliffGalleries
- src/world/ruin_cliff_galleries.gd:40 rooms_to_try
- src/world/ruin_cliff_galleries.gd:71 _smooth
- src/world/ruin_cliff_galleries.gd:77 _lx
- src/world/ruin_cliff_galleries.gd:81 _lz
- src/world/ruin_cliff_galleries.gd:86 in_rock_zone
- src/world/ruin_cliff_galleries.gd:92 rise_at
- src/world/ruin_cliff_galleries.gd:103 ground_at
- src/world/ruin_cliff_galleries.gd:108 in_crack
- src/world/ruin_cliff_galleries.gd:125 ground
- src/world/ruin_cliff_galleries.gd:149 top_at
- src/world/ruin_cliff_galleries.gd:155 clear_at
- src/world/ruin_cliff_galleries.gd:215 _samples
- src/world/ruin_cliff_galleries.gd:220 _off
- src/world/ruin_cliff_galleries.gd:225 back_rock
- src/world/ruin_cliff_galleries.gd:236 front_state
- src/world/ruin_cliff_galleries.gd:258 pick
- src/world/ruin_cliff_galleries.gd:312 _score
- src/world/ruin_cliff_galleries.gd:374 _column_in
- src/world/ruin_cliff_galleries.gd:380 columns_in
- src/world/ruin_cliff_galleries.gd:389 _init
- src/world/ruin_cliff_galleries.gd:402 _chest_spots
- src/world/ruin_cliff_galleries.gd:406 _path_z
- src/world/ruin_cliff_galleries.gd:410 _ready
- src/world/ruin_cliff_galleries.gd:438 fill_spots
- src/world/ruin_cliff_galleries.gd:460 carve_points
- src/world/ruin_cliff_galleries.gd:497 _process
- src/world/ruin_cliff_galleries.gd:532 fill_here

## src/world/ruin_junk.gd (234 lines) — Ruin junk (owner, Nov 20): small things "just for looks" in and around the ruins, hugging their walls. Decorat
- src/world/ruin_junk.gd:1 RuinJunk
- src/world/ruin_junk.gd:38 _init
- src/world/ruin_junk.gd:43 _ready
- src/world/ruin_junk.gd:47 _exit_tree
- src/world/ruin_junk.gd:52 junk_file
- src/world/ruin_junk.gd:56 load_list
- src/world/ruin_junk.gd:66 world_list
- src/world/ruin_junk.gd:84 floor_at
- src/world/ruin_junk.gd:98 _column_floor
- src/world/ruin_junk.gd:112 _process
- src/world/ruin_junk.gd:133 needs_junk
- src/world/ruin_junk.gd:138 _make_missing
- src/world/ruin_junk.gd:169 is_mess
- src/world/ruin_junk.gd:176 _draw

## src/world/ruin_kit.gd (164 lines) — Carved dwarf stonework for ruins and halls (feedback F9/F21: "columns should look better,
- src/world/ruin_kit.gd:1 RuinKit
- src/world/ruin_kit.gd:17 column
- src/world/ruin_kit.gd:98 broken_wall
- src/world/ruin_kit.gd:133 _block_shape
- src/world/ruin_kit.gd:142 _mesh
- src/world/ruin_kit.gd:151 _box
- src/world/ruin_kit.gd:157 _cyl

## src/world/ruin_manor.gd (167 lines) — The Hearth Manor (owner, Nov 22, F479): the seventh ruin, a big clay-brick dwarf manor house: a main hall on a
- src/world/ruin_manor.gd:1 RuinManor
- src/world/ruin_manor.gd:26 rooms_to_try
- src/world/ruin_manor.gd:48 pick
- src/world/ruin_manor.gd:95 _init
- src/world/ruin_manor.gd:107 _chest_spots
- src/world/ruin_manor.gd:111 _path_z
- src/world/ruin_manor.gd:115 _ready
- src/world/ruin_manor.gd:146 _process

## src/world/ruin_minehead.gd (511 lines) — The Mine-head Works (owner, Nov 25, F899): the twelfth ruin, an old mine's top: a stone terrace, the engine ho
- src/world/ruin_minehead.gd:1 RuinMinehead
- src/world/ruin_minehead.gd:37 rooms_to_try
- src/world/ruin_minehead.gd:68 _smooth
- src/world/ruin_minehead.gd:75 _plan_ground
- src/world/ruin_minehead.gd:80 in_rock_zone
- src/world/ruin_minehead.gd:87 dip_at
- src/world/ruin_minehead.gd:100 ground_at
- src/world/ruin_minehead.gd:117 ground
- src/world/ruin_minehead.gd:139 top_at
- src/world/ruin_minehead.gd:145 clear_at
- src/world/ruin_minehead.gd:194 back_rock
- src/world/ruin_minehead.gd:205 front_state
- src/world/ruin_minehead.gd:227 pick
- src/world/ruin_minehead.gd:283 _score
- src/world/ruin_minehead.gd:349 _column_in
- src/world/ruin_minehead.gd:355 columns_in
- src/world/ruin_minehead.gd:364 _init
- src/world/ruin_minehead.gd:377 _chest_spots
- src/world/ruin_minehead.gd:381 _path_z
- src/world/ruin_minehead.gd:385 _ready
- src/world/ruin_minehead.gd:413 carve_points
- src/world/ruin_minehead.gd:451 small_points
- src/world/ruin_minehead.gd:478 _process

## src/world/ruin_outpost.gd (186 lines) — The Fallen Outpost (owner, Nov 17): the big ruined stone fort, in a plain big cavern of Mossy Hollows about
- src/world/ruin_outpost.gd:1 RuinOutpost
- src/world/ruin_outpost.gd:22 pick_room
- src/world/ruin_outpost.gd:40 pick
- src/world/ruin_outpost.gd:81 _init
- src/world/ruin_outpost.gd:92 _chest_spots
- src/world/ruin_outpost.gd:96 _path_z
- src/world/ruin_outpost.gd:100 _ready
- src/world/ruin_outpost.gd:139 _has_chest
- src/world/ruin_outpost.gd:153 _process

## src/world/ruin_pillar_spiral.gd (546 lines) — The Pillar Spiral (owner, Nov 28, F942): the fifteenth ruin, a town wound round a rock column: the stone Ring 
- src/world/ruin_pillar_spiral.gd:1 RuinPillarSpiral
- src/world/ruin_pillar_spiral.gd:44 rooms_to_try
- src/world/ruin_pillar_spiral.gd:76 _smooth
- src/world/ruin_pillar_spiral.gd:82 _lx
- src/world/ruin_pillar_spiral.gd:86 _lz
- src/world/ruin_pillar_spiral.gd:91 in_rock_zone
- src/world/ruin_pillar_spiral.gd:98 rise_at
- src/world/ruin_pillar_spiral.gd:110 ground_at
- src/world/ruin_pillar_spiral.gd:115 in_crack
- src/world/ruin_pillar_spiral.gd:132 ground
- src/world/ruin_pillar_spiral.gd:154 top_at
- src/world/ruin_pillar_spiral.gd:160 clear_at
- src/world/ruin_pillar_spiral.gd:191 ceiling_over
- src/world/ruin_pillar_spiral.gd:202 column_r
- src/world/ruin_pillar_spiral.gd:208 in_column
- src/world/ruin_pillar_spiral.gd:218 fill_spots
- src/world/ruin_pillar_spiral.gd:258 _inside_by
- src/world/ruin_pillar_spiral.gd:271 pick
- src/world/ruin_pillar_spiral.gd:304 _score
- src/world/ruin_pillar_spiral.gd:376 front_state
- src/world/ruin_pillar_spiral.gd:393 _column_in
- src/world/ruin_pillar_spiral.gd:399 columns_in
- src/world/ruin_pillar_spiral.gd:408 _init
- src/world/ruin_pillar_spiral.gd:421 _chest_spots
- src/world/ruin_pillar_spiral.gd:429 _path_z
- src/world/ruin_pillar_spiral.gd:433 _ready
- src/world/ruin_pillar_spiral.gd:460 carve_points
- src/world/ruin_pillar_spiral.gd:497 _process
- src/world/ruin_pillar_spiral.gd:532 ceiling_here
- src/world/ruin_pillar_spiral.gd:539 fill_here

## src/world/ruin_preload.gd (209 lines) — F748 part 2 + F309: builds the world's ruins so you never see one appear.
- src/world/ruin_preload.gd:1 RuinPreload
- src/world/ruin_preload.gd:37 _init
- src/world/ruin_preload.gd:42 _ready
- src/world/ruin_preload.gd:59 _give_eye
- src/world/ruin_preload.gd:70 _drop_eye
- src/world/ruin_preload.gd:79 _reach_of
- src/world/ruin_preload.gd:89 _spots
- src/world/ruin_preload.gd:99 _near
- src/world/ruin_preload.gd:107 nearby_done
- src/world/ruin_preload.gd:123 progress
- src/world/ruin_preload.gd:135 left
- src/world/ruin_preload.gd:140 _most_urgent
- src/world/ruin_preload.gd:157 _process

## src/world/ruin_prow_hall.gd (481 lines) — The Prow Hall (owner, Nov 22, F656 + F657 + F479): the ninth ruin, a Stonehold castle: a great hall with four 
- src/world/ruin_prow_hall.gd:1 RuinProwHall
- src/world/ruin_prow_hall.gd:43 rooms_to_try
- src/world/ruin_prow_hall.gd:74 ground
- src/world/ruin_prow_hall.gd:95 clear_at
- src/world/ruin_prow_hall.gd:129 natural
- src/world/ruin_prow_hall.gd:144 back_rock
- src/world/ruin_prow_hall.gd:157 front_state
- src/world/ruin_prow_hall.gd:177 pick
- src/world/ruin_prow_hall.gd:260 _smooth
- src/world/ruin_prow_hall.gd:265 _hash
- src/world/ruin_prow_hall.gd:270 _vnoise
- src/world/ruin_prow_hall.gd:282 _fbm
- src/world/ruin_prow_hall.gd:287 _ledges
- src/world/ruin_prow_hall.gd:293 _d8
- src/world/ruin_prow_hall.gd:298 _b0
- src/world/ruin_prow_hall.gd:303 _bridge
- src/world/ruin_prow_hall.gd:310 dip_at
- src/world/ruin_prow_hall.gd:317 wall_at
- src/world/ruin_prow_hall.gd:328 rock_at
- src/world/ruin_prow_hall.gd:332 _init
- src/world/ruin_prow_hall.gd:344 _chest_spots
- src/world/ruin_prow_hall.gd:348 _path_z
- src/world/ruin_prow_hall.gd:352 _ready
- src/world/ruin_prow_hall.gd:381 carve_points
- src/world/ruin_prow_hall.gd:422 _fill_points
- src/world/ruin_prow_hall.gd:447 _process

## src/world/ruin_smeltery.gd (406 lines) — The Smeltery Terraces (owner, Nov 24-25, F845): the tenth ruin, a Hearthbrick smelting works stepped up a cave
- src/world/ruin_smeltery.gd:1 RuinSmeltery
- src/world/ruin_smeltery.gd:31 rooms_to_try
- src/world/ruin_smeltery.gd:63 ground
- src/world/ruin_smeltery.gd:80 top_at
- src/world/ruin_smeltery.gd:86 clear_at
- src/world/ruin_smeltery.gd:127 back_rock
- src/world/ruin_smeltery.gd:140 front_state
- src/world/ruin_smeltery.gd:162 pick
- src/world/ruin_smeltery.gd:213 _score
- src/world/ruin_smeltery.gd:271 _column_in
- src/world/ruin_smeltery.gd:277 columns_in
- src/world/ruin_smeltery.gd:287 _smooth
- src/world/ruin_smeltery.gd:298 dip_at
- src/world/ruin_smeltery.gd:302 _init
- src/world/ruin_smeltery.gd:314 _chest_spots
- src/world/ruin_smeltery.gd:318 _path_z
- src/world/ruin_smeltery.gd:322 _ready
- src/world/ruin_smeltery.gd:349 carve_points
- src/world/ruin_smeltery.gd:385 _process

## src/world/ruin_spire.gd (302 lines) — The Lantern Spire (owner, Nov 20, F479): the fourth ruin, a tall thin round Stonehold beacon tower whose top h
- src/world/ruin_spire.gd:1 RuinSpire
- src/world/ruin_spire.gd:30 rooms_to_try
- src/world/ruin_spire.gd:52 wreck_feet
- src/world/ruin_spire.gd:68 wreck_spots
- src/world/ruin_spire.gd:80 ground_under
- src/world/ruin_spire.gd:92 door_is_open
- src/world/ruin_spire.gd:108 pick
- src/world/ruin_spire.gd:191 _init
- src/world/ruin_spire.gd:203 _chest_spots
- src/world/ruin_spire.gd:208 _ready
- src/world/ruin_spire.gd:268 _lay_wreckage
- src/world/ruin_spire.gd:281 _process

## src/world/ruin_tower.gd (461 lines) — The ruined Stone Watchtower in the first cave of a new world (owner, Nov 17, F254): the first stone place to
- src/world/ruin_tower.gd:1 RuinTower
- src/world/ruin_tower.gd:45 add_missing_chest
- src/world/ruin_tower.gd:57 load_plan
- src/world/ruin_tower.gd:67 find_spot
- src/world/ruin_tower.gd:108 _init
- src/world/ruin_tower.gd:113 _ready
- src/world/ruin_tower.gd:149 _process
- src/world/ruin_tower.gd:182 carve_patch
- src/world/ruin_tower.gd:201 rough_box
- src/world/ruin_tower.gd:231 _margin_part
- src/world/ruin_tower.gd:239 sort_patches
- src/world/ruin_tower.gd:243 _patch_of
- src/world/ruin_tower.gd:249 _floor_at
- src/world/ruin_tower.gd:255 _start_loading_looks
- src/world/ruin_tower.gd:284 _build
- src/world/ruin_tower.gd:382 main_chest
- src/world/ruin_tower.gd:396 _tower_here
- src/world/ruin_tower.gd:420 _add_rebuild_chest
- src/world/ruin_tower.gd:454 _chest_spots
- src/world/ruin_tower.gd:460 _path_z

## src/world/ruin_twin_gate.gd (715 lines) — The Twin Gate (owner, Nov 21-22, F479 + F656 + F657): the sixth ruin, the first grand one: two Stonehold tower
- src/world/ruin_twin_gate.gd:1 RuinTwinGate
- src/world/ruin_twin_gate.gd:48 rooms_to_try
- src/world/ruin_twin_gate.gd:79 ground
- src/world/ruin_twin_gate.gd:101 clear_at
- src/world/ruin_twin_gate.gd:132 _main_body
- src/world/ruin_twin_gate.gd:139 natural
- src/world/ruin_twin_gate.gd:152 back_rock
- src/world/ruin_twin_gate.gd:166 front_state
- src/world/ruin_twin_gate.gd:186 pick
- src/world/ruin_twin_gate.gd:269 _column_in
- src/world/ruin_twin_gate.gd:275 columns_in
- src/world/ruin_twin_gate.gd:285 _smooth
- src/world/ruin_twin_gate.gd:290 _fbm
- src/world/ruin_twin_gate.gd:296 dip_at
- src/world/ruin_twin_gate.gd:306 lump_at
- src/world/ruin_twin_gate.gd:321 wall_at
- src/world/ruin_twin_gate.gd:333 rock_at
- src/world/ruin_twin_gate.gd:337 _init
- src/world/ruin_twin_gate.gd:349 _chest_spots
- src/world/ruin_twin_gate.gd:353 _path_z
- src/world/ruin_twin_gate.gd:357 _ready
- src/world/ruin_twin_gate.gd:410 _swap_old_stairs
- src/world/ruin_twin_gate.gd:421 _fix_blocked_ways
- src/world/ruin_twin_gate.gd:439 _fix_right_stage
- src/world/ruin_twin_gate.gd:474 f811_list
- src/world/ruin_twin_gate.gd:490 _fix_f811
- src/world/ruin_twin_gate.gd:537 _fix_f804
- src/world/ruin_twin_gate.gd:553 _find_pieces
- src/world/ruin_twin_gate.gd:570 _swap
- src/world/ruin_twin_gate.gd:604 _dig_box
- src/world/ruin_twin_gate.gd:621 carve_points
- src/world/ruin_twin_gate.gd:656 _fill_points
- src/world/ruin_twin_gate.gd:681 _process

## src/world/secret_caves.gd (369 lines) — Secret tunnels with loot (owner, Dec 4, F108: "Don't know where to go next"; every cave is joined by open tunn
- src/world/secret_caves.gd:1 SecretCaves
- src/world/secret_caves.gd:32 _no
- src/world/secret_caves.gd:39 plan
- src/world/secret_caves.gd:90 _try
- src/world/secret_caves.gd:148 _clear
- src/world/secret_caves.gd:191 shape
- src/world/secret_caves.gd:202 plug_dist
- src/world/secret_caves.gd:213 _seg_dist
- src/world/secret_caves.gd:221 keeps
- src/world/secret_caves.gd:234 open_balls
- src/world/secret_caves.gd:245 chest_spot
- src/world/secret_caves.gd:251 chest_yaw
- src/world/secret_caves.gd:263 build
- src/world/secret_caves.gd:272 _process
- src/world/secret_caves.gd:292 _make_face
- src/world/secret_caves.gd:345 _crack_arm
- src/world/secret_caves.gd:365 _model

## src/world/signposts.gd (517 lines) — Old dwarf wayposts at the forks of the old path (F970 part 2, owner Nov 29: "one arm per way"). A hewn post in
- src/world/signposts.gd:1 Signposts
- src/world/signposts.gd:29 _init
- src/world/signposts.gd:33 _exit_tree
- src/world/signposts.gd:48 plan
- src/world/signposts.gd:98 road_web
- src/world/signposts.gd:129 graph
- src/world/signposts.gd:164 _bridge
- src/world/signposts.gd:206 _pieces
- src/world/signposts.gd:227 _walk
- src/world/signposts.gd:244 ways_at
- src/world/signposts.gd:288 forks
- src/world/signposts.gd:313 arms_of
- src/world/signposts.gd:366 _drawn
- src/world/signposts.gd:376 _nearest
- src/world/signposts.gd:389 _spot
- src/world/signposts.gd:415 build
- src/world/signposts.gd:478 refresh
- src/world/signposts.gd:490 showing
- src/world/signposts.gd:502 _burnt

## src/world/station.gd (586 lines) — A crafting station placed in the world (campfire, workbench, smelter, ...).
- src/world/station.gd:1 Station
- src/world/station.gd:30 can_plant
- src/world/station.gd:55 on_fire_spot
- src/world/station.gd:68 fire_under
- src/world/station.gd:76 helps_kind
- src/world/station.gd:84 station_type
- src/world/station.gd:88 level
- src/world/station.gd:92 max_level
- src/world/station.gd:97 next_extra
- src/world/station.gd:105 _extras_near
- src/world/station.gd:116 _process
- src/world/station.gd:131 _ready
- src/world/station.gd:147 can_queue
- src/world/station.gd:151 queue_job
- src/world/station.gd:157 tick
- src/world/station.gd:173 tick_water
- src/world/station.gd:185 crop_ripe
- src/world/station.gd:189 set_crop
- src/world/station.gd:197 farm_text
- src/world/station.gd:212 _show_crop
- src/world/station.gd:237 _crop_piece
- src/world/station.gd:262 _local_box
- src/world/station.gd:278 set_water
- src/world/station.gd:286 busy_text
- src/world/station.gd:299 _size
- src/world/station.gd:308 scale_of
- src/world/station.gd:313 size_of
- src/world/station.gd:320 in_rock
- src/world/station.gd:335 _base_size
- src/world/station.gd:364 _add_fire
- src/world/station.gd:379 model_id
- src/world/station.gd:384 _build_look
- src/world/station.gd:543 _add_label
- src/world/station.gd:558 _part
- src/world/station.gd:567 _sphere_mesh
- src/world/station.gd:574 _box
- src/world/station.gd:580 _cyl

## src/world/world.gd (336 lines) — World: holds the dig-anywhere terrain (Voxel Tools) and changes it.
- src/world/world.gd:1 World
- src/world/world.gd:17 collision_ramp
- src/world/world.gd:31 setup
- src/world/world.gd:75 is_ready_at
- src/world/world.gd:81 material_at
- src/world/world.gd:89 sdf_at
- src/world/world.gd:96 apply_fill
- src/world/world.gd:128 sdf_smooth
- src/world/world.gd:141 rock_material_near
- src/world/world.gd:160 _material_of
- src/world/world.gd:176 apply_dig
- src/world/world.gd:212 apply_world_digs
- src/world/world.gd:250 remove_voxels
- src/world/world.gd:281 copy_area
- src/world/world.gd:300 _process
- src/world/world.gd:326 _send_guides

## tests/run_tests.gd (118 lines) — Counts every engine/script error, so a crashing check can't sneak through as PASS.
- tests/run_tests.gd:5 ErrorCounter
- tests/run_tests.gd:33 _initialize
- tests/run_tests.gd:37 _run
- tests/run_tests.gd:107 _load_times
- tests/run_tests.gd:115 _save_times

## tests/test_ailment_looks.gd (168 lines) — F461: you can see poison, fire and frost on a creature or another dwarf, on every computer.
- tests/test_ailment_looks.gd:6 _body
- tests/test_ailment_looks.gd:18 test_looks_follow_the_ailments
- tests/test_ailment_looks.gd:31 test_flames_ice_and_bubbles_go_on_and_come_off
- tests/test_ailment_looks.gd:65 test_network_looks_are_cleaned
- tests/test_ailment_looks.gd:70 test_host_tells_everyone_about_a_burning_creature_and_a_poisoned_friend
- tests/test_ailment_looks.gd:112 test_dwarves_show_no_poison_bubbles
- tests/test_ailment_looks.gd:120 test_icicles_hang_off_a_dwarfs_bones
- tests/test_ailment_looks.gd:148 test_a_burning_dwarf_has_flames_on_his_body

## tests/test_ailments.gd (89 lines) — Poison, burn and chill on a dwarf (combat doc 2.6).
- tests/test_ailments.gd:5 test_buildup_tips_over_into_poison
- tests/test_ailments.gd:17 test_poison_stacks_up_to_3_and_fire_is_a_short_burst
- tests/test_ailments.gd:35 test_buildup_drains_when_quiet
- tests/test_ailments.gd:45 test_chill_stacks_freeze_and_fire_cancels_chill
- tests/test_ailments.gd:59 test_vitals_take_poison_damage_and_respawn_clears
- tests/test_ailments.gd:69 test_jungle_attacks_poison
- tests/test_ailments.gd:75 test_badges_above_the_health_bar

## tests/test_aim_camera.gd (138 lines) — F452 (owner, Nov 20): "when I aim, I'm looking at his head, not to the right shoulder a little bit".
- tests/test_aim_camera.gd:6 _room
- tests/test_aim_camera.gd:22 _crosshair_at_dwarf
- tests/test_aim_camera.gd:33 _ray_clearance
- tests/test_aim_camera.gd:44 test_aiming_looks_past_the_right_shoulder
- tests/test_aim_camera.gd:99 _camera_gap
- tests/test_aim_camera.gd:109 test_looking_up_never_puts_the_camera_inside_him

## tests/test_arch_gaps.gd (58 lines) — F814 (owner, Nov 23, Twin Gate): dark slits where the round doorway's arch stones meet the wall. Two causes:
- tests/test_arch_gaps.gd:9 _tri_mesh
- tests/test_arch_gaps.gd:33 _holes
- tests/test_arch_gaps.gd:51 test_light_never_shines_through_the_stone_doorway_arch
- tests/test_arch_gaps.gd:56 test_light_never_shines_through_the_stone_gateway_arch

## tests/test_armoury_bench.gd (104 lines) — The Armoury Bench (F894 step 2, owner Nov 25): made at the Workbench from planks + leather, shows up once you 
- tests/test_armoury_bench.gd:10 _setup
- tests/test_armoury_bench.gd:31 _teardown
- tests/test_armoury_bench.gd:35 test_the_bench_is_made_at_the_workbench_from_planks_and_leather
- tests/test_armoury_bench.gd:47 test_all_armour_and_shields_are_made_on_it
- tests/test_armoury_bench.gd:60 test_the_anvil_keeps_weapons_and_tools
- tests/test_armoury_bench.gd:67 test_old_saves_get_the_bench_once_they_have_leather
- tests/test_armoury_bench.gd:76 test_make_a_tunic_on_the_bench_not_the_workbench
- tests/test_armoury_bench.gd:93 test_armour_is_upgraded_on_the_bench

## tests/test_attack_warnings.gd (58 lines) — F743: every enemy attack warns you first. The warning (tell) plus the swing must last at least about a third o
- tests/test_attack_warnings.gd:7 every_attack
- tests/test_attack_warnings.gd:24 test_every_attack_warns_long_enough
- tests/test_attack_warnings.gd:35 test_heavy_hits_warn_longer
- tests/test_attack_warnings.gd:43 test_attacks_worked_out_in_play_warn_long_enough

## tests/test_authority.gd (1182 lines) — Checks the referee (request → approve → everyone updates) with a real cave.
- tests/test_authority.gd:11 _setup
- tests/test_authority.gd:48 _teardown
- tests/test_authority.gd:53 _find_rock
- tests/test_authority.gd:67 test_stone_takes_three_hits_and_drops_stone
- tests/test_authority.gd:87 test_bare_hands_dig_stone_slowly
- tests/test_authority.gd:106 test_dirt_is_one_hit_moss_two
- tests/test_authority.gd:119 test_border_rock_is_blocked
- tests/test_authority.gd:128 test_needs_pickaxe_selected
- tests/test_authority.gd:142 test_too_far_is_refused
- tests/test_authority.gd:149 test_pickup_puts_items_in_bag
- tests/test_authority.gd:163 test_lantern_bearer_reaches_further
- tests/test_authority.gd:178 test_lantern_refill_uses_a_crystal
- tests/test_authority.gd:204 test_fuel_burns_down_but_not_below_zero
- tests/test_authority.gd:212 test_breaking_glow_crystal_gives_crystals
- tests/test_authority.gd:225 _first_spot
- tests/test_authority.gd:232 test_roots_give_wood_four_times
- tests/test_authority.gd:252 test_axe_beats_pickaxe_on_wood
- tests/test_authority.gd:268 test_mushrooms_by_hand
- tests/test_authority.gd:278 _slot_of
- tests/test_authority.gd:285 test_eat_from_hotbar
- tests/test_authority.gd:298 test_raw_food_says_cook_it_for_a_buff
- tests/test_authority.gd:316 test_waterskin_has_five_sips
- tests/test_authority.gd:330 test_moss_tea_is_the_easy_first_drink
- tests/test_authority.gd:344 test_craft_campfire_and_place_it
- tests/test_authority.gd:362 test_smelter_takes_time_and_fuel
- tests/test_authority.gd:383 test_digging_gives_mining_xp
- tests/test_authority.gd:393 test_unknown_player_is_ignored
- tests/test_authority.gd:401 test_copper_needs_the_fang_pickaxe
- tests/test_authority.gd:411 test_same_hotbar_number_puts_the_tool_away
- tests/test_authority.gd:429 test_lantern_put_away_uses_no_fuel
- tests/test_authority.gd:444 test_digging_up_ahead_leaves_a_ramp
- tests/test_authority.gd:466 test_station_in_the_wall_is_refused
- tests/test_authority.gd:482 test_masons_shovel_levels_the_ground
- tests/test_authority.gd:512 test_every_hit_pays
- tests/test_authority.gd:529 test_hanging_roots_break
- tests/test_authority.gd:551 test_root_pillar_chops
- tests/test_authority.gd:571 test_small_root_tree_chops
- tests/test_authority.gd:597 test_root_tree_cracks_and_replants
- tests/test_authority.gd:650 test_boulder_breaks_and_comes_back
- tests/test_authority.gd:681 test_charging_beetle_smash_gives_all_the_stone
- tests/test_authority.gd:702 _stone_on_floor
- tests/test_authority.gd:711 test_boulder_drops_when_dug_under
- tests/test_authority.gd:760 test_root_tree_is_solid_outside
- tests/test_authority.gd:788 test_root_tree_regrows_from_both_ends
- tests/test_authority.gd:822 test_floor_things_are_put_down_on_the_real_rock
- tests/test_authority.gd:860 test_running_jumping_and_shield_xp_are_checked_by_the_host
- tests/test_authority.gd:874 test_active_perks_need_the_perk_and_recharge
- tests/test_authority.gd:892 test_perk_reset_costs_gold
- tests/test_authority.gd:904 test_toughness_perks_on_the_body
- tests/test_authority.gd:924 test_skills_window_shows_perk_pictures
- tests/test_authority.gd:940 test_crafting_makes_missing_planks_first
- tests/test_authority.gd:953 test_pot_on_the_fire_makes_a_kitchen
- tests/test_authority.gd:972 test_shovel_takes_the_pebbles_with_the_ground
- tests/test_authority.gd:1013 test_shovel_right_click_raises_the_ground
- tests/test_authority.gd:1038 _floor_y
- tests/test_authority.gd:1046 test_tanning_rack_gives_leather
- tests/test_authority.gd:1068 test_picked_vines_grow_back
- tests/test_authority.gd:1099 test_first_tower_gives_the_first_perk_point
- tests/test_authority.gd:1121 test_read_a_page_from_a_chest
- tests/test_authority.gd:1157 test_waiting_digs_are_cheap_and_keep_their_order

## tests/test_auto_smelt.gd (98 lines) — Kiln and smelters that run by themselves from nearby chests (feedback F32).
- tests/test_auto_smelt.gd:7 _setup
- tests/test_auto_smelt.gd:18 _teardown
- tests/test_auto_smelt.gd:22 test_kiln_turns_chest_wood_into_coal
- tests/test_auto_smelt.gd:40 test_smelter_takes_ore_from_the_ore_crate
- tests/test_auto_smelt.gd:57 test_twin_smelter_smelts_and_makes_coal
- tests/test_auto_smelt.gd:71 test_coal_is_fuel
- tests/test_auto_smelt.gd:77 test_ore_crate_looks_fuller
- tests/test_auto_smelt.gd:95 test_builders_chest_takes_decor_extras

## tests/test_barrels.gd (13 lines) — Owner, Nov 17 ("I want to live in the first tower"): barrels hold things (one row), chests two rows, stone che
- tests/test_barrels.gd:5 test_rows
- tests/test_barrels.gd:11 test_barrel_can_be_made_and_placed

## tests/test_barrows.gd (481 lines) — The Quiet Barrows, the sixth dungeon (owner, Nov 25, F906): Stonehold stone, three levels each older than the 
- tests/test_barrows.gd:11 _test_world
- tests/test_barrows.gd:20 _barrows
- tests/test_barrows.gd:27 test_the_dungeon_6_test_world
- tests/test_barrows.gd:45 test_the_plan
- tests/test_barrows.gd:75 test_each_level_is_older_than_the_one_above
- tests/test_barrows.gd:92 test_roots_on_level_2_and_no_blobs
- tests/test_barrows.gd:109 test_creatures_stand_in_their_rooms
- tests/test_barrows.gd:119 test_no_creature_starts_above_a_ceiling
- tests/test_barrows.gd:135 test_a_shot_boulder_lands_and_its_chain_flops_over
- tests/test_barrows.gd:152 test_only_the_chasm_kills
- tests/test_barrows.gd:159 test_the_kings_grave_needs_the_keepers_key
- tests/test_barrows.gd:169 test_the_air_shaft_ladder_reaches_the_ledge
- tests/test_barrows.gd:187 test_no_spiders_in_the_keepers_fight
- tests/test_barrows.gd:196 _rig
- tests/test_barrows.gd:213 _blocked
- tests/test_barrows.gd:227 test_walk_up_every_stair
- tests/test_barrows.gd:248 _ghost_follows
- tests/test_barrows.gd:275 test_a_ghost_follows_you_up_the_spiral_stair
- tests/test_barrows.gd:279 test_a_ghost_follows_you_up_the_deep_stair
- tests/test_barrows.gd:283 test_the_warden_follows_you_up_the_spiral_stair
- tests/test_barrows.gd:289 test_a_spike_trench_you_can_see
- tests/test_barrows.gd:308 _boulder
- tests/test_barrows.gd:315 _roll
- tests/test_barrows.gd:322 test_the_boulder_comes_when_you_step_on_the_wrong_stone
- tests/test_barrows.gd:351 test_the_alcoves_are_safe_from_the_boulder
- tests/test_barrows.gd:368 test_the_boulder_has_room_to_roll
- tests/test_barrows.gd:390 test_dec1_traps
- tests/test_barrows.gd:421 _notices_from_alcove
- tests/test_barrows.gd:444 test_the_west_alcove_spider_comes_out
- tests/test_barrows.gd:448 test_the_east_alcove_spider_comes_out
- tests/test_barrows.gd:454 test_the_boulder_is_quiet_soon_after_it_lands

## tests/test_beds.gd (123 lines) — F727 (owner, Nov 22): "the bed is the spawn point, one per person". Each player owns one bed: their wake-up sp
- tests/test_beds.gd:10 _setup
- tests/test_beds.gd:42 _teardown
- tests/test_beds.gd:47 _floor_spot
- tests/test_beds.gd:59 _uid_of
- tests/test_beds.gd:63 test_one_bed_per_person_and_it_moves
- tests/test_beds.gd:84 test_a_friends_bed_isnt_yours
- tests/test_beds.gd:97 test_bed_taken_down_sends_you_to_the_world_start
- tests/test_beds.gd:119 test_owners_load_from_a_save

## tests/test_bell_strike.gd (254 lines) — The Vigil of Orrin Stonejaw, step 2 (F980, owner Nov 28): the Rune Callers' and the Rune Elder's amber rune bo
- tests/test_bell_strike.gd:12 FakeDwarf
- tests/test_bell_strike.gd:26 _setup
- tests/test_bell_strike.gd:60 _teardown
- tests/test_bell_strike.gd:64 _clear
- tests/test_bell_strike.gd:70 _spawn
- tests/test_bell_strike.gd:82 _attack
- tests/test_bell_strike.gd:89 _wave
- tests/test_bell_strike.gd:94 test_rune_callers_and_the_elder_throw_amber_bolts_from_afar
- tests/test_bell_strike.gd:112 test_a_rune_caller_really_throws_and_the_bolt_is_amber
- tests/test_bell_strike.gd:118 _a_rune_caller_really_throws_and_the_bolt_is_amber
- tests/test_bell_strike.gd:141 test_the_bell_ringer_has_a_bell_strike
- tests/test_bell_strike.gd:153 test_the_ring_knocks_you_flat_in_the_open_even_behind_a_shield
- tests/test_bell_strike.gd:159 _the_ring_knocks_you_flat_in_the_open_even_behind_a_shield
- tests/test_bell_strike.gd:180 test_a_pillar_between_you_keeps_you_safe
- tests/test_bell_strike.gd:186 _a_pillar_between_you_keeps_you_safe
- tests/test_bell_strike.gd:211 test_too_far_or_another_floor_is_safe
- tests/test_bell_strike.gd:217 _too_far_or_another_floor_is_safe
- tests/test_bell_strike.gd:230 test_jump_over_the_ring

## tests/test_blueprint.gd (75 lines) — Blueprints: capture, save, load (with the safety checks), and turning.
- tests/test_blueprint.gd:7 _hut
- tests/test_blueprint.gd:17 test_capture_and_cost
- tests/test_blueprint.gd:26 test_json_round_trip
- tests/test_blueprint.gd:37 test_bad_files_are_refused
- tests/test_blueprint.gd:60 test_turning_a_blueprint
- tests/test_blueprint.gd:70 test_starter_blueprint_file_loads

## tests/test_blueprint_library.gd (369 lines) — The 4 ready-made blueprints (building polish spec §7).
- tests/test_blueprint_library.gd:5 test_four_blueprints_exist
- tests/test_blueprint_library.gd:11 test_every_piece_is_real_and_inside_the_box
- tests/test_blueprint_library.gd:23 test_no_two_pieces_overlap
- tests/test_blueprint_library.gd:34 test_everything_stands_up
- tests/test_blueprint_library.gd:51 _on_own_ground
- tests/test_blueprint_library.gd:65 test_big_round_tower_is_sound
- tests/test_blueprint_library.gd:85 test_hearth_manor_is_sound
- tests/test_blueprint_library.gd:106 test_hearth_manor_stairs_lead_onto_floor
- tests/test_blueprint_library.gd:130 test_cliff_watch_is_layered_and_sound
- tests/test_blueprint_library.gd:175 test_prow_hall_is_sound
- tests/test_blueprint_library.gd:180 _check_prow_hall
- tests/test_blueprint_library.gd:207 test_prow_hall_stairs_lead_onto_floor
- tests/test_blueprint_library.gd:227 test_prow_hall_play_test_fixes
- tests/test_blueprint_library.gd:243 _floor_under
- tests/test_blueprint_library.gd:253 railing_ends_poking_out
- tests/test_blueprint_library.gd:268 stairs_under_a_ceiling
- tests/test_blueprint_library.gd:288 merlons_indoors
- tests/test_blueprint_library.gd:314 _any_floor_at
- tests/test_blueprint_library.gd:323 _floor_top_at
- tests/test_blueprint_library.gd:331 _blocked_edge
- tests/test_blueprint_library.gd:339 test_json_round_trip
- tests/test_blueprint_library.gd:348 test_homestead_carves_its_rooms
- tests/test_blueprint_library.gd:354 test_starter_hut_known_from_the_start

## tests/test_brassgate.gd (552 lines) — The Brassgate Vault, the seventh dungeon (owner, Nov 28, F975): Stonehold stone, grand and mostly whole, lost 
- tests/test_brassgate.gd:11 _test_world
- tests/test_brassgate.gd:20 _vault
- tests/test_brassgate.gd:27 test_the_dungeon_7_test_world
- tests/test_brassgate.gd:44 test_the_plan
- tests/test_brassgate.gd:69 test_lost_miners_above_and_ghosts_below
- tests/test_brassgate.gd:84 test_creatures_stand_in_their_rooms
- tests/test_brassgate.gd:92 test_the_strongroom_needs_the_vault_key
- tests/test_brassgate.gd:103 test_the_way_out_gate_and_lever
- tests/test_brassgate.gd:113 _rig
- tests/test_brassgate.gd:130 _blocked
- tests/test_brassgate.gd:144 test_walk_up_every_stair
- tests/test_brassgate.gd:165 _follows
- tests/test_brassgate.gd:190 test_a_ghost_follows_you_up_the_mint_stair
- tests/test_brassgate.gd:194 test_a_ghost_follows_you_up_the_back_stair
- tests/test_brassgate.gd:200 test_the_captain_lowers_his_shield
- tests/test_brassgate.gd:229 _all
- tests/test_brassgate.gd:235 test_the_tripwire_fires_the_crossbow
- tests/test_brassgate.gd:266 test_the_treasury_chests_stab_when_opened
- tests/test_brassgate.gd:310 test_treasury_spikes_stab_creatures
- tests/test_brassgate.gd:331 test_ghosts_float_through_crushers_and_over_the_chute
- tests/test_brassgate.gd:365 test_the_vault_guard_keeps_to_his_room
- tests/test_brassgate.gd:386 test_a_boss_killed_by_a_wall_falls_in_the_room
- tests/test_brassgate.gd:408 test_the_push_walls_shove_you_into_the_chute
- tests/test_brassgate.gd:431 test_only_the_chute_kills
- tests/test_brassgate.gd:447 test_brass_trim_lock_faces_coins_and_vault_furniture
- tests/test_brassgate.gd:481 test_the_brass_rings_leave_the_doorways_open
- tests/test_brassgate.gd:493 test_the_weighing_hall_plate_shoots_a_dart
- tests/test_brassgate.gd:518 test_brassgate_crushers_under_no_room
- tests/test_brassgate.gd:535 test_you_can_run_past_a_push_wall
- tests/test_brassgate.gd:541 test_ghosts_have_less_health
- tests/test_brassgate.gd:551 test_a_skeleton_follows_you_into_the_guard_shrine

## tests/test_brick_variety.gd (43 lines) — F1269 (owner, Dec 8: "brick dungeons need more variety: the walls all look the same; add windows and moss on s
- tests/test_brick_variety.gd:9 test_some_brick_walls_are_mossy_or_barred
- tests/test_brick_variety.gd:24 test_nothing_hangs_on_an_aged_wall
- tests/test_brick_variety.gd:38 test_every_look_has_a_model

## tests/test_brickcrown_design.gd (116 lines) — Ruin 11, Brickcrown Keep (owner, Nov 25, F895) and its wooden rebuild: it stands on the cave's own ground (2.2
- tests/test_brickcrown_design.gd:12 test_brickcrown_is_sound
- tests/test_brickcrown_design.gd:45 test_brickcrown_walk_through
- tests/test_brickcrown_design.gd:74 _flight_at
- tests/test_brickcrown_design.gd:80 test_brackets_keep_off_windows
- tests/test_brickcrown_design.gd:97 test_stone_below_brick_above

## tests/test_bronze.gd (76 lines) — Bronze (F697 step 4, F894): tin ore smelts into Tin Bars; 3 Copper + 1 Tin Bar at the anvil = 4 Bronze Ingots;
- tests/test_bronze.gd:9 test_tin_ore_smelts_into_a_tin_bar
- tests/test_bronze.gd:20 test_bronze_is_mixed_at_the_anvil
- tests/test_bronze.gd:31 test_every_bronze_item_has_recipe_model_and_icon
- tests/test_bronze.gd:47 test_bronze_is_between_copper_and_silver
- tests/test_bronze.gd:62 test_bronze_boost_hits_harder_but_silver_still_wins
- tests/test_bronze.gd:74 test_bronze_armour_and_upgrades_use_bronze

## tests/test_build_dust.gd (34 lines) — F724 (owner, Nov 22): a puff of dust as a piece goes up, different for each material.
- tests/test_build_dust.gd:5 test_each_material_has_its_own_dust
- tests/test_build_dust.gd:19 test_puff_makes_chips_and_dust_that_clean_up
- tests/test_build_dust.gd:32 test_loading_a_world_does_not_puff

## tests/test_build_geometry.gd (293 lines) — Building geometry (owner's test list, Nov 15): 60° triangles, snapping edge to edge, no gaps,
- tests/test_build_geometry.gd:8 _edge_pts
- tests/test_build_geometry.gd:17 _share_side
- tests/test_build_geometry.gd:26 test_triangle_is_equilateral
- tests/test_build_geometry.gd:40 test_floor_beside_a_foundation_is_level_with_its_top
- tests/test_build_geometry.gd:52 test_triangle_snaps_onto_a_square_side
- tests/test_build_geometry.gd:65 test_six_triangles_make_a_hexagon
- tests/test_build_geometry.gd:100 test_walls_stand_on_triangle_edges
- tests/test_build_geometry.gd:123 test_squares_join_with_no_gaps
- tests/test_build_geometry.gd:136 test_triangles_stack_and_take_pillars
- tests/test_build_geometry.gd:148 test_old_saves_still_load
- tests/test_build_geometry.gd:160 test_code_shapes_sit_on_their_base
- tests/test_build_geometry.gd:182 floating_islands
- tests/test_build_geometry.gd:186 test_code_shapes_have_no_floating_bits
- tests/test_build_geometry.gd:203 test_every_model_copy_is_fresh
- tests/test_build_geometry.gd:223 test_hand_made_models_fit_and_hold_together
- tests/test_build_geometry.gd:273 test_removing_a_support

## tests/test_build_menu.gd (260 lines) — Build menu tabs, the blueprint book and where a blueprint's chest goes (building polish B5).
- tests/test_build_menu.gd:5 test_every_piece_is_on_a_tab
- tests/test_build_menu.gd:23 test_six_tabs_and_buildable_pieces_get_a_tick
- tests/test_build_menu.gd:48 test_building_tabs_show_only_the_chosen_material
- tests/test_build_menu.gd:71 test_god_mode_builds_anything_free
- tests/test_build_menu.gd:84 test_blueprint_book_has_the_ready_made_buildings
- tests/test_build_menu.gd:101 test_chest_goes_on_the_open_side_nearest_you
- tests/test_build_menu.gd:118 test_steadiness_words
- tests/test_build_menu.gd:126 test_menu_refill_does_not_grow
- tests/test_build_menu.gd:145 test_q_and_e_turn_the_piece_walking_does_not
- tests/test_build_menu.gd:187 test_the_ghost_faces_the_same_way_as_what_is_placed
- tests/test_build_menu.gd:217 test_take_down_text_says_how
- tests/test_build_menu.gd:226 test_build_menu_always_shows_the_cursor
- tests/test_build_menu.gd:245 test_wheel_picks_the_next_piece_and_material_keeps_the_turn

## tests/test_builder.gd (515 lines) — Building and cave-ins in the real cave, through the referee.
- tests/test_builder.gd:10 _setup
- tests/test_builder.gd:39 _teardown
- tests/test_builder.gd:45 _floor_spot
- tests/test_builder.gd:57 test_needs_a_workbench_and_materials
- tests/test_builder.gd:76 test_soft_collapse_warns_then_tumbles
- tests/test_builder.gd:108 test_propped_up_in_time_is_saved
- tests/test_builder.gd:125 test_station_levels_unlock_pieces
- tests/test_builder.gd:152 test_pick_up_right_after_placing_or_break_for_half
- tests/test_builder.gd:179 test_cant_build_inside_rock
- tests/test_builder.gd:188 test_normal_digging_no_cave_in
- tests/test_builder.gd:215 test_cave_in_removes_rock_and_drops_rubble
- tests/test_builder.gd:231 test_mine_prop_marks_support
- tests/test_builder.gd:240 test_blueprint_builds_itself
- tests/test_builder.gd:291 _chest_spot
- tests/test_builder.gd:301 _work_by
- tests/test_builder.gd:310 test_dev_fill_builders_chest
- tests/test_builder.gd:342 test_doors_open_and_ladders_climb
- tests/test_builder.gd:416 test_falling_rocks_are_rock_shaped
- tests/test_builder.gd:427 test_blueprint_steps_go_floor_by_floor
- tests/test_builder.gd:448 test_fang_pickaxe_needs_workbench_level_2
- tests/test_builder.gd:463 test_furniture_beds_and_cupboards_do_something
- tests/test_builder.gd:485 test_floor_levels_the_ground_under_it

## tests/test_building.gd (178 lines) — Building pieces, snapping and stability (world doc section 5).
- tests/test_building.gd:7 test_costs
- tests/test_building.gd:17 test_snap_floor_to_grid
- tests/test_building.gd:22 test_snap_wall_to_edge
- tests/test_building.gd:32 test_inside_rock_is_refused
- tests/test_building.gd:39 test_ground_pieces_are_anchored
- tests/test_building.gd:45 test_foundation_legs_reach_the_ground
- tests/test_building.gd:64 test_wood_tower_and_bridge
- tests/test_building.gd:83 test_metal_reaches_further_than_stone
- tests/test_building.gd:97 test_overlap_blocks_duplicates
- tests/test_building.gd:108 test_two_wall_halves_share_one_spot
- tests/test_building.gd:124 test_removing_support_drops_the_rest
- tests/test_building.gd:134 test_room_under_the_stairs
- tests/test_building.gd:153 test_preview_goes_yellow_when_shaky

## tests/test_camera_doorway.gd (84 lines) — F806 (owner, Nov 23, BIG PRIORITY): "walking toward a door the camera jumps in drastically; standing still nea
- tests/test_camera_doorway.gd:6 _floor
- tests/test_camera_doorway.gd:21 _doorway
- tests/test_camera_doorway.gd:31 _watch
- tests/test_camera_doorway.gd:52 test_the_camera_stays_put_in_a_doorway
- tests/test_camera_doorway.gd:59 test_walking_through_a_doorway_doesnt_jam_the_camera

## tests/test_camera_fade.gd (160 lines) — F807 (owner, Nov 23, "best case"): a built piece between the camera and the dwarf turns a bit see-through.
- tests/test_camera_fade.gd:5 _piece
- tests/test_camera_fade.gd:14 _mesh_fade
- tests/test_camera_fade.gd:23 test_pieces_in_the_way_turn_see_through
- tests/test_camera_fade.gd:48 test_models_get_the_see_through_paint_and_back
- tests/test_camera_fade.gd:74 test_floor_just_over_his_head_fades_with_camera_far_back
- tests/test_camera_fade.gd:94 test_whole_ceiling_on_screen_gets_the_circle
- tests/test_camera_fade.gd:128 test_big_building_still_clears_every_slab_over_him

## tests/test_camera_rock.gd (121 lines) — F766 (owner, Nov 23): "if I am against the wall, it doesn't zoom in my camera all the way close to my characte
- tests/test_camera_rock.gd:7 _spring_at
- tests/test_camera_rock.gd:21 _rock
- tests/test_camera_rock.gd:42 _settle
- tests/test_camera_rock.gd:47 test_rock_wall_behind_him_doesnt_push_the_camera_in
- tests/test_camera_rock.gd:62 test_the_ground_still_stops_the_camera
- tests/test_camera_rock.gd:79 test_dungeon_walls_fade_but_floors_dont
- tests/test_camera_rock.gd:102 test_dungeon_paints_get_the_circle

## tests/test_camera_room.gd (50 lines) — F783 (owner, Nov 23: "the camera jitters" on the Twin Gate's wall walks): a railing or battlement passing behi
- tests/test_camera_room.gd:6 _piece
- tests/test_camera_room.gd:16 _spring_at
- tests/test_camera_room.gd:29 test_thin_pieces_dont_push_the_camera_in

## tests/test_card_memory.gd (33 lines) — F417 (Dec 3): the "13 FPS" was the graphics card running out of its own memory. The 3D models' pictures (12,00
- tests/test_card_memory.gd:13 _jpg_imports
- tests/test_card_memory.gd:21 test_model_pictures_use_card_compression

## tests/test_carry_weight.gd (171 lines) — Carry weight (F793): docs/decisions/2026-11-23-carry-weight.md
- tests/test_carry_weight.gd:5 test_every_item_has_a_real_weight
- tests/test_carry_weight.gd:13 test_owner_weight_table
- tests/test_carry_weight.gd:25 test_stack_sizes_by_kind
- tests/test_carry_weight.gd:35 test_worn_gear_weighs_the_same
- tests/test_carry_weight.gd:45 test_slowdown_two_steps
- tests/test_carry_weight.gd:56 test_backpack_perk_and_food_raise_the_limit
- tests/test_carry_weight.gd:67 test_old_big_stacks_split_on_load
- tests/test_carry_weight.gd:76 test_old_big_stack_stays_when_bag_is_full
- tests/test_carry_weight.gd:86 test_overloaded_dwarf_is_slow_and_cannot_jump_or_dodge
- tests/test_carry_weight.gd:129 _walk
- tests/test_carry_weight.gd:140 test_weight_dial_fills_and_turns_yellow_then_red
- tests/test_carry_weight.gd:159 test_weight_dial_sits_centred_above_hunger_and_thirst

## tests/test_carved_shrines.gd (113 lines) — The carved rune shrines (owner, Dec 4, F1122: "we need a better rune shrine"; layout 26). The owner picked
- tests/test_carved_shrines.gd:10 _maker
- tests/test_carved_shrines.gd:18 _carved
- tests/test_carved_shrines.gd:23 test_shrines_mix_all_three
- tests/test_carved_shrines.gd:41 test_walk_in_to_the_rune
- tests/test_carved_shrines.gd:78 test_nothing_grows_in_carved_shrines
- tests/test_carved_shrines.gd:104 _floor

## tests/test_case.gd (37 lines) — Base for auto-checks. Every method starting with "test_" is one check.
- tests/test_case.gd:1 TestCase
- tests/test_case.gd:9 check
- tests/test_case.gd:14 check_eq
- tests/test_case.gd:19 check_near
- tests/test_case.gd:25 frames
- tests/test_case.gd:32 first_item_slot

## tests/test_cave_cache.gd (61 lines) — F309: a world whose ruin spots were remembered (user://cave_cache) comes out exactly like one that searched fo
- tests/test_cave_cache.gd:5 _state
- tests/test_cave_cache.gd:14 test_remembered_ruin_spots_make_the_same_world
- tests/test_cave_cache.gd:33 _all
- tests/test_cave_cache.gd:42 test_a_remembered_variant_makes_the_same_world

## tests/test_cave_floor.gd (324 lines) — The owner's cave-floor notes of Nov 19: F404 (a calmer floor), F405 (Root Trees in the starting cave),
- tests/test_cave_floor.gd:8 _maker
- tests/test_cave_floor.gd:17 test_floor_has_no_moss_grass_or_cave_roots
- tests/test_cave_floor.gd:41 test_wood_roots_only_in_tunnels
- tests/test_cave_floor.gd:60 test_pebbles_only_in_tunnels_and_spread
- tests/test_cave_floor.gd:92 test_roots_on_bridges
- tests/test_cave_floor.gd:104 test_few_boulders_by_the_walls
- tests/test_cave_floor.gd:137 test_starting_cave_has_two_root_trees
- tests/test_cave_floor.gd:159 test_crystals_grow_back
- tests/test_cave_floor.gd:172 test_swarms_finish_a_little_each_frame
- tests/test_cave_floor.gd:199 test_swarm_stays_above_the_floor
- tests/test_cave_floor.gd:217 test_roots_in_nearly_every_tunnel
- tests/test_cave_floor.gd:243 _roots_cover_the_walk
- tests/test_cave_floor.gd:279 test_swarms_drift_slowly
- tests/test_cave_floor.gd:306 test_root_trees_stand_on_the_floor

## tests/test_cave_ins.gd (111 lines) — The cave-in rules (world doc 6.5) on a hand-made block of voxels.
- tests/test_cave_ins.gd:8 _world
- tests/test_cave_ins.gd:19 _put
- tests/test_cave_ins.gd:24 _air_box
- tests/test_cave_ins.gd:31 _rock_ball
- tests/test_cave_ins.gd:40 _total
- tests/test_cave_ins.gd:47 test_normal_mining_never_falls
- tests/test_cave_ins.gd:56 test_loose_ball_falls
- tests/test_cave_ins.gd:65 test_ball_on_a_mine_prop_stays
- tests/test_cave_ins.gd:73 test_long_icicle_falls_short_one_stays
- tests/test_cave_ins.gd:87 test_thick_ledge_and_arch_stay
- tests/test_cave_ins.gd:105 test_border_rock_is_an_anchor

## tests/test_cave_layout2.gd (345 lines) — Cave layout 2 (F211, epic caves step 1): the old caves stay exactly the same, and the new ones are big, varied
- tests/test_cave_layout2.gd:8 test_old_caves_unchanged
- tests/test_cave_layout2.gd:56 test_columns_keep_out_of_the_tower
- tests/test_cave_layout2.gd:72 test_columns_in_big_caverns
- tests/test_cave_layout2.gd:106 test_rock_bridges
- tests/test_cave_layout2.gd:125 test_bridge_in_the_starting_cave
- tests/test_cave_layout2.gd:150 test_first_cavern_columns
- tests/test_cave_layout2.gd:169 test_huge_first_cavern
- tests/test_cave_layout2.gd:189 test_cavern_kinds_and_cliffs
- tests/test_cave_layout2.gd:221 test_new_caves_have_every_kind
- tests/test_cave_layout2.gd:242 test_new_passages_fit_a_dwarf
- tests/test_cave_layout2.gd:264 test_cave_checks_pass_in_old_layout
- tests/test_cave_layout2.gd:280 test_high_holes_have_ramps
- tests/test_cave_layout2.gd:305 test_more_places_in_new_caves
- tests/test_cave_layout2.gd:315 _v2
- tests/test_cave_layout2.gd:323 _fits
- tests/test_cave_layout2.gd:337 _fingerprint

## tests/test_cave_life.gd (144 lines) — Cave life (F188, src/art/cave_life.gd): moss, grass, small roots, lichen and ferns. Hand-built models that loa
- tests/test_cave_life.gd:6 test_models_load_with_their_pictures
- tests/test_cave_life.gd:22 test_moss_is_drawn_in_fuzz_layers
- tests/test_cave_life.gd:30 test_same_cave_same_patches
- tests/test_cave_life.gd:44 test_patches_near_life_on_real_rock
- tests/test_cave_life.gd:79 test_digging_removes_what_grew_there
- tests/test_cave_life.gd:92 test_hitting_a_fern_breaks_it
- tests/test_cave_life.gd:107 test_small_roots_break_and_grow_back
- tests/test_cave_life.gd:126 test_moths_fly_slow_and_turn_gently

## tests/test_cave_maker.gd (346 lines)
- tests/test_cave_maker.gd:4 test_same_seed_same_cave
- tests/test_cave_maker.gd:18 test_different_seed_different_cave
- tests/test_cave_maker.gd:24 test_three_big_caverns_far_apart
- tests/test_cave_maker.gd:36 test_spawn_is_standing_on_rock
- tests/test_cave_maker.gd:44 test_room_centers_are_open_air
- tests/test_cave_maker.gd:51 test_tunnels_join_every_room
- tests/test_cave_maker.gd:67 test_outside_box_is_border_rock
- tests/test_cave_maker.gd:87 test_two_biomes_joined_by_gates
- tests/test_cave_maker.gd:108 test_copper_in_the_deeps_and_in_ordinary_walls
- tests/test_cave_maker.gd:146 test_generated_block_matches_queries
- tests/test_cave_maker.gd:178 test_solid_block_fast_path
- tests/test_cave_maker.gd:189 test_generation_speed
- tests/test_cave_maker.gd:206 test_there_is_clay_for_a_smelter
- tests/test_cave_maker.gd:221 test_special_places_are_planned
- tests/test_cave_maker.gd:237 test_tunnel_mouths_are_at_floor_height
- tests/test_cave_maker.gd:248 test_rock_is_chunky_blocks
- tests/test_cave_maker.gd:274 test_copper_on_the_walls_near_the_start
- tests/test_cave_maker.gd:313 test_tin_in_mossy_walls
- tests/test_cave_maker.gd:338 test_tin_needs_the_copper_pickaxe

## tests/test_cave_models.gd (32 lines) — The hand-built cave plants and crystals (tools/asset_forge/builds/cave_plants.py): each loads with its painted
- tests/test_cave_models.gd:6 test_every_part_has_its_painted_pictures
- tests/test_cave_models.gd:25 test_glow_field_uses_them

## tests/test_cave_walk.gd (39 lines) — The cave walker (owner, Dec 1, F989: "some caves are not connected, I had to go through walls"). A robot walks
- tests/test_cave_walk.gd:9 test_every_cave_walkable_there_and_back
- tests/test_cave_walk.gd:24 test_walker_mineshafts_keep_clear

## tests/test_chain_warden.gd (377 lines) — The Chain Warden (F1305, owner Dec 8): an undead forge overseer with a hook on a chain. F1315 (owner Dec 10): 
- tests/test_chain_warden.gd:13 FakeDwarf
- tests/test_chain_warden.gd:33 _setup
- tests/test_chain_warden.gd:63 _teardown
- tests/test_chain_warden.gd:70 _clear
- tests/test_chain_warden.gd:76 _warden
- tests/test_chain_warden.gd:88 _attack
- tests/test_chain_warden.gd:95 test_his_fight_is_one_string_with_a_way_out_of_each_move
- tests/test_chain_warden.gd:115 test_the_chain_path_sweeps_low_round_behind_him
- tests/test_chain_warden.gd:127 test_he_wears_his_coat_and_holds_his_chain
- tests/test_chain_warden.gd:161 test_the_chain_whirls_then_the_1_2_sweeps_wide
- tests/test_chain_warden.gd:190 _chain_hit
- tests/test_chain_warden.gd:200 test_jump_the_chain
- tests/test_chain_warden.gd:256 test_the_punch_starts_the_string
- tests/test_chain_warden.gd:281 _fly
- tests/test_chain_warden.gd:288 _hook_hit
- tests/test_chain_warden.gd:294 test_hooked_he_drags_you_in_for_a_moment
- tests/test_chain_warden.gd:340 test_roll_out_of_the_drag
- tests/test_chain_warden.gd:357 test_a_missed_hook_leaves_him_off_balance

## tests/test_chunks.gd (43 lines) — Breaking a block bursts into lots of bits that fly into the dwarf (feedback F13).
- tests/test_chunks.gd:5 test_burst_has_25_to_50_bits_that_fly_to_you_and_vanish
- tests/test_chunks.gd:27 test_bits_are_only_for_looks

## tests/test_cinderhold.gd (664 lines) — Cinderhold Foundry, the twelfth dungeon and zone 1's grand finale (owner, Nov 30, F988): the Iron King's found
- tests/test_cinderhold.gd:15 _test_world
- tests/test_cinderhold.gd:24 _foundry
- tests/test_cinderhold.gd:31 test_the_dungeon_12_test_world
- tests/test_cinderhold.gd:49 test_the_plan
- tests/test_cinderhold.gd:74 test_worn_brick
- tests/test_cinderhold.gd:89 test_the_guards_and_the_bosses
- tests/test_cinderhold.gd:111 test_creatures_stand_in_their_rooms
- tests/test_cinderhold.gd:124 _rig
- tests/test_cinderhold.gd:143 test_the_sealed_front_door
- tests/test_cinderhold.gd:195 test_one_key_opens_only_one_lock
- tests/test_cinderhold.gd:221 test_the_treasury_portcullis_lifts_when_the_king_falls
- tests/test_cinderhold.gd:263 test_the_reused_traps
- tests/test_cinderhold.gd:280 _blocked
- tests/test_cinderhold.gd:294 test_walk_every_stair
- tests/test_cinderhold.gd:315 test_the_slide_comes_out_over_the_gate
- tests/test_cinderhold.gd:327 test_a_guard_follows_you_up_the_ash_stair
- tests/test_cinderhold.gd:355 test_the_lift
- tests/test_cinderhold.gd:386 test_only_the_chasm_and_the_moulds_kill
- tests/test_cinderhold.gd:411 _all
- tests/test_cinderhold.gd:416 test_the_star_traps_are_placed
- tests/test_cinderhold.gd:458 test_the_crucibles_sweep_the_first_bridge
- tests/test_cinderhold.gd:482 test_the_mould_lids
- tests/test_cinderhold.gd:512 test_the_chain_bridge_drops
- tests/test_cinderhold.gd:559 test_the_gantry_pit
- tests/test_cinderhold.gd:585 test_the_push_walls_shove_you_into_the_pit
- tests/test_cinderhold.gd:607 test_the_slag_drums_roll_down_the_ash_stair

## tests/test_clear_windows.gd (30 lines) — F868 (owner, Nov 25: "you can't see outside at all"): window glass is clear, pale and easy to see through.
- tests/test_clear_windows.gd:5 test_brick_window_glass_is_clear
- tests/test_clear_windows.gd:23 test_other_parts_stay_solid

## tests/test_cliff_galleries_design.gd (145 lines) — Ruin 13, the Cliff Galleries (owner, Nov 26, F913; plan: docs/design/ruin13/CLIFF-GALLERIES-PLAN.md). It stand
- tests/test_cliff_galleries_design.gd:14 test_cliff_galleries_is_sound
- tests/test_cliff_galleries_design.gd:45 test_cliff_galleries_walk_through
- tests/test_cliff_galleries_design.gd:73 _flight_at
- tests/test_cliff_galleries_design.gd:79 test_every_door_has_a_floor_at_its_sill
- tests/test_cliff_galleries_design.gd:93 _top_at
- tests/test_cliff_galleries_design.gd:103 test_brackets_are_off_windows
- tests/test_cliff_galleries_design.gd:116 test_stone_below_brick_above

## tests/test_climbing.gd (289 lines) — Creatures climbing walls and ceilings (owner, Nov 20: F236, F474, F475;
- tests/test_climbing.gd:12 FakeDwarf
- tests/test_climbing.gd:25 _setup
- tests/test_climbing.gd:55 _teardown
- tests/test_climbing.gd:59 _ray
- tests/test_climbing.gd:66 _ceiling_near
- tests/test_climbing.gd:79 _spawn_at
- tests/test_climbing.gd:86 test_who_climbs_where
- tests/test_climbing.gd:101 test_body_turns_onto_the_rock
- tests/test_climbing.gd:109 test_snail_on_ceiling_knocked_down_dazed
- tests/test_climbing.gd:140 test_spider_ambush_hisses_then_drops
- tests/test_climbing.gd:172 test_climbers_get_out_of_a_pit_the_boss_doesnt
- tests/test_climbing.gd:208 test_up_high_keeps_clear_of_built_things
- tests/test_climbing.gd:248 test_a_spider_never_sits_on_a_wall_top
- tests/test_climbing.gd:278 test_everyone_sees_the_surface

## tests/test_combat.gd (244 lines) — Fighting rules, checked against the worked examples in the combat doc.
- tests/test_combat.gd:8 test_doc_example_copper_mace_on_stone
- tests/test_combat.gd:14 test_doc_example_copper_sword_on_stone
- tests/test_combat.gd:19 test_silver_sword_light_on_nothing
- tests/test_combat.gd:24 test_armor_halves_at_100
- tests/test_combat.gd:28 test_minimum_one_damage
- tests/test_combat.gd:32 test_situations_dont_stack
- tests/test_combat.gd:38 test_combo_finisher_hits_harder
- tests/test_combat.gd:45 test_combos_build_up_to_a_big_last_hit
- tests/test_combat.gd:54 test_spear_two_thrusts_then_a_spin
- tests/test_combat.gd:65 test_great_maul_slice_shove_then_whirl
- tests/test_combat.gd:77 test_stone_has_no_finisher_and_no_heavy
- tests/test_combat.gd:90 test_hit_number_colour_follows_the_damage_type
- tests/test_combat.gd:99 test_balance_plan_f532
- tests/test_combat.gd:117 test_elemental_skips_armor
- tests/test_combat.gd:124 test_parry_block_hit
- tests/test_combat.gd:139 test_crushing_needs_a_shield
- tests/test_combat.gd:144 test_stun_meter
- tests/test_combat.gd:164 test_crossbow_numbers
- tests/test_combat.gd:181 test_crossbow_uses_its_own_moves
- tests/test_combat.gd:195 test_crits_are_earned_not_luck
- tests/test_combat.gd:206 test_lock_on_turns_a_little_toward_an_enemy_in_front
- tests/test_combat.gd:211 test_lock_on_never_turns_toward_an_enemy_behind_you
- tests/test_combat.gd:219 test_lock_on_ignores_far_enemies
- tests/test_combat.gd:223 test_lock_on_turns_gently_at_most
- tests/test_combat.gd:228 test_lock_on_picks_the_enemy_you_aim_at
- tests/test_combat.gd:237 test_only_the_killer_gets_the_killing_blow_pause

## tests/test_comfort.gd (46 lines) — The Cozy rest buff: comfort from a fire/bed, different furniture nearby, and a roof.
- tests/test_comfort.gd:5 _station
- tests/test_comfort.gd:12 test_comfort_counts_different_things
- tests/test_comfort.gd:33 test_cozy_buff

## tests/test_craft_play.gd (223 lines) — The owner's crafting notes from the tower-rebuild play (Nov 21): F561 (a free shield), F555 (craft many at onc
- tests/test_craft_play.gd:9 _setup
- tests/test_craft_play.gd:32 test_no_free_shield
- tests/test_craft_play.gd:51 test_craft_the_whole_amount_in_one_go
- tests/test_craft_play.gd:93 test_upgrade_panel_never_shows_without_the_bench_window
- tests/test_craft_play.gd:115 test_bench_says_it_makes_planks_from_wood_first
- tests/test_craft_play.gd:133 test_a_batch_finishes_with_one_sound_and_a_few_spread_out
- tests/test_craft_play.gd:148 test_stone_gear_upgrades_at_a_plain_workbench
- tests/test_craft_play.gd:169 test_station_cards_say_upgrade_or_own_station
- tests/test_craft_play.gd:179 test_stations_tab_does_not_stretch_the_menu
- tests/test_craft_play.gd:204 test_locked_recipes_show_as_shadows

## tests/test_crafting.gd (190 lines)
- tests/test_crafting.gd:4 test_every_recipe_uses_real_items
- tests/test_crafting.gd:15 test_every_station_can_be_made
- tests/test_crafting.gd:24 test_every_dish_has_a_recipe
- tests/test_crafting.gd:33 test_craft_campfire_by_hand
- tests/test_crafting.gd:46 test_planks_make_two
- tests/test_crafting.gd:53 test_full_bag_takes_nothing
- tests/test_crafting.gd:63 test_inputs_free_room_for_output
- tests/test_crafting.gd:70 test_heartwood_needed_for_copper_pickaxe
- tests/test_crafting.gd:83 test_holding_the_ingredients_shows_the_station_too
- tests/test_crafting.gd:102 test_rune_slab_shows_after_any_rune
- tests/test_crafting.gd:108 test_unlocks
- tests/test_crafting.gd:116 test_copper_pickaxe_digs_border_rock
- tests/test_crafting.gd:123 test_dwarf_makes_the_in_between_items_first
- tests/test_crafting.gd:140 test_helpers_link_to_stations_within_10_m
- tests/test_crafting.gd:149 _FakeStation
- tests/test_crafting.gd:154 _fake
- tests/test_crafting.gd:162 test_kitchen_levels
- tests/test_crafting.gd:175 test_ingredient_hover_says_where_from

## tests/test_critter_moves.gd (59 lines) — F1182: the beetle and the spider attack and flinch with their own legs, jaws and body (CritterMoves).
- tests/test_critter_moves.gd:5 _model
- tests/test_critter_moves.gd:12 test_beetle_opens_and_snaps_its_jaws
- tests/test_critter_moves.gd:34 test_spider_rears_with_front_legs_up
- tests/test_critter_moves.gd:44 test_bat_raises_wings_then_dives

## tests/test_darkness.gd (34 lines) — F293: lights that count, and how far they reach.
- tests/test_darkness.gd:5 test_lights_reach_and_empty_lantern_is_dark

## tests/test_demo.gd (68 lines) — F311: the Steam Next Fest demo (docs/design/DEMO-PLAN.md). The "Windows Demo" export preset turns on the "demo
- tests/test_demo.gd:6 _demo
- tests/test_demo.gd:10 test_the_demo_has_its_own_steam_app
- tests/test_demo.gd:18 test_the_export_preset_turns_the_demo_on
- tests/test_demo.gd:31 test_only_the_first_three_dungeons_are_open
- tests/test_demo.gd:42 test_sealed_dungeons_get_a_seal_in_their_way_in
- tests/test_demo.gd:65 test_demo_worlds_save_in_their_own_folder

## tests/test_dev_menu.gd (15 lines) — F796: the dev menu's teleport list holds the start, your bed and every place the world grew.
- tests/test_dev_menu.gd:5 test_teleport_list_has_every_place

## tests/test_dungeon.gd (960 lines) — Dungeons dug into the rock (owner, Nov 19, 2026; DungeonMap). Step 1: Mossgate Hold's rooms are carved into so
- tests/test_dungeon.gd:11 _maker
- tests/test_dungeon.gd:20 test_every_new_world_gets_mossgate_hold
- tests/test_dungeon.gd:34 test_old_worlds_keep_their_caves
- tests/test_dungeon.gd:41 test_rooms_are_open_and_walls_are_old_dwarf_stone
- tests/test_dungeon.gd:60 test_every_room_can_be_reached
- tests/test_dungeon.gd:84 test_nothing_grows_inside_the_dungeon
- tests/test_dungeon.gd:117 test_the_plan_builds
- tests/test_dungeon.gd:139 test_corridors_and_doorways_are_tall_enough
- tests/test_dungeon.gd:155 test_most_floors_and_walls_are_old
- tests/test_dungeon.gd:171 test_the_bridge_is_level_with_the_floor
- tests/test_dungeon.gd:184 test_stalactites_hang_down
- tests/test_dungeon.gd:197 test_stalactites_bait_the_chests
- tests/test_dungeon.gd:219 test_chests_and_breakable_things
- tests/test_dungeon.gd:236 test_the_chasm_and_spike_pit_kill
- tests/test_dungeon.gd:251 _rig
- tests/test_dungeon.gd:270 _kind
- tests/test_dungeon.gd:277 _thing
- tests/test_dungeon.gd:285 test_stalactites_fall_fast_and_hurt
- tests/test_dungeon.gd:303 test_the_spike_pit_shows_under_the_breaking_floor
- tests/test_dungeon.gd:324 test_the_cracked_wall_breaks
- tests/test_dungeon.gd:341 test_the_shrine_basin_heals
- tests/test_dungeon.gd:357 test_the_bridge_has_ropes_and_a_gap
- tests/test_dungeon.gd:371 test_the_crushers_kill
- tests/test_dungeon.gd:399 test_the_loot_door_opens_when_the_pack_dies
- tests/test_dungeon.gd:422 test_the_dungeon_test_world_has_no_caves
- tests/test_dungeon.gd:451 test_every_boss_room_has_a_door
- tests/test_dungeon.gd:492 test_walking_under_a_stalactite_brings_it_down
- tests/test_dungeon.gd:526 test_the_bridge_is_two_big_jumps
- tests/test_dungeon.gd:553 test_the_chasm_is_as_deep_as_the_pit
- tests/test_dungeon.gd:564 test_the_pack_hall_door_and_its_crushers
- tests/test_dungeon.gd:624 test_killing_the_pack_opens_the_loot_door
- tests/test_dungeon.gd:660 test_the_lever_opens_the_way_out_gate
- tests/test_dungeon.gd:689 test_the_cracked_wall_is_wood
- tests/test_dungeon.gd:696 test_most_ceilings_are_old
- tests/test_dungeon.gd:706 test_the_scroll_rolls_up_when_taken
- tests/test_dungeon.gd:728 test_the_dungeon_hooks_in_when_built_first
- tests/test_dungeon.gd:763 test_dungeon_creatures_stay_in_their_room
- tests/test_dungeon.gd:795 test_a_charge_breaks_no_furniture
- tests/test_dungeon.gd:828 test_the_rubble_tunnel_clears
- tests/test_dungeon.gd:853 test_stalactites_hit_under_and_splash_round
- tests/test_dungeon.gd:877 test_the_basin_heals_only_30
- tests/test_dungeon.gd:891 test_bandages_have_a_cooldown
- tests/test_dungeon.gd:904 test_dungeon_creatures_notice_you_only_in_their_room
- tests/test_dungeon.gd:912 test_bandage_cooldown_shows_on_its_slot
- tests/test_dungeon.gd:931 test_mossgate_is_dark
- tests/test_dungeon.gd:939 test_mossgate_big_chest_has_the_bronze_pickaxe_page

## tests/test_dungeon_approach.gd (53 lines) — F1139 (owner, Dec 4: "the game still freezes for 5-15 s when you get close to a dungeon"): as you come near, a
- tests/test_dungeon_approach.gd:7 _beast
- tests/test_dungeon_approach.gd:15 test_a_second_creature_of_a_look_reads_nothing_again
- tests/test_dungeon_approach.gd:33 test_the_loading_screen_reads_every_creature_look_first
- tests/test_dungeon_approach.gd:44 test_corners_are_the_real_corners

## tests/test_dungeon_decor.gd (200 lines) — Dungeon decor from the decor catalogue (docs/art/DECOR-CATALOG.md, owner Nov 22: every piece in its own room a
- tests/test_dungeon_decor.gd:24 _plans
- tests/test_dungeon_decor.gd:33 _decor
- tests/test_dungeon_decor.gd:37 _xz
- tests/test_dungeon_decor.gd:42 _corners
- tests/test_dungeon_decor.gd:53 _dist
- tests/test_dungeon_decor.gd:62 _inside
- tests/test_dungeon_decor.gd:68 _on
- tests/test_dungeon_decor.gd:73 _same_level
- tests/test_dungeon_decor.gd:77 _seg
- tests/test_dungeon_decor.gd:81 test_mossgate_has_its_catalogue_decor
- tests/test_dungeon_decor.gd:92 test_the_rule_clash_pieces_are_in
- tests/test_dungeon_decor.gd:101 test_pell_has_its_catalogue_decor
- tests/test_dungeon_decor.gd:113 test_decor_stands_on_the_floor_inside_the_rooms
- tests/test_dungeon_decor.gd:132 test_decor_keeps_off_doors_paths_and_chests
- tests/test_dungeon_decor.gd:189 test_decor_pieces_do_not_overlap

## tests/test_dungeon_junk.gd (218 lines) — Dungeon junk (owner, Nov 20; traps-and-variety.md "Dungeon junk"; laid out by tools/dungeons/junk.py). The own
- tests/test_dungeon_junk.gd:19 _plans
- tests/test_dungeon_junk.gd:28 _junk
- tests/test_dungeon_junk.gd:32 _xz
- tests/test_dungeon_junk.gd:36 _inside
- tests/test_dungeon_junk.gd:40 _in_any
- tests/test_dungeon_junk.gd:51 _on
- tests/test_dungeon_junk.gd:55 _same_level
- tests/test_dungeon_junk.gd:59 _seg
- tests/test_dungeon_junk.gd:64 _doors_of
- tests/test_dungeon_junk.gd:73 test_mossgate_has_junk
- tests/test_dungeon_junk.gd:85 test_pell_has_junk_on_both_levels
- tests/test_dungeon_junk.gd:91 test_junk_lies_on_the_floor_by_a_wall
- tests/test_dungeon_junk.gd:122 test_junk_keeps_off_doors_paths_and_traps
- tests/test_dungeon_junk.gd:178 test_no_junk_over_drops_rails_or_the_plank_walk
- tests/test_dungeon_junk.gd:190 test_half_the_junk_lies_out_in_the_rooms
- tests/test_dungeon_junk.gd:197 test_no_junk_twice_in_a_room
- tests/test_dungeon_junk.gd:214 test_junk_has_no_body_but_old_props_still_smash

## tests/test_dungeon_keys.gd (177 lines) — Dungeon keys and locked doors (owner, Nov 20, F237): one key per medium and big dungeon, a door opens only for
- tests/test_dungeon_keys.gd:11 _setup
- tests/test_dungeon_keys.gd:26 _teardown
- tests/test_dungeon_keys.gd:30 test_one_key_per_medium_and_big_dungeon
- tests/test_dungeon_keys.gd:40 test_a_door_opens_only_for_its_own_key
- tests/test_dungeon_keys.gd:55 test_two_friends_open_the_twin_locks
- tests/test_dungeon_keys.gd:70 test_the_key_goes_back_to_its_boss_after_an_hour
- tests/test_dungeon_keys.gd:97 test_the_boss_bar_follows_its_boss
- tests/test_dungeon_keys.gd:129 test_a_boss_has_no_head_bar
- tests/test_dungeon_keys.gd:147 test_mini_bosses_get_the_big_bar
- tests/test_dungeon_keys.gd:161 test_the_exit_gate_opens_with_its_lever_and_closes_on_refill

## tests/test_dungeon_list.gd (54 lines) — The 12 Zone 1 dungeons (owner, Nov 20, F237): 4 small wooden, 5 medium stone, 3 big clay, and together they te
- tests/test_dungeon_list.gd:6 test_twelve_dungeons_in_three_sizes
- tests/test_dungeon_list.gd:17 test_each_dungeon_teaches_its_own_recipe
- tests/test_dungeon_list.gd:34 test_every_built_dungeon_teaches_a_bronze_recipe
- tests/test_dungeon_list.gd:48 test_mossgate_big_chest_holds_the_bronze_pickaxe_page

## tests/test_dungeon_shapes.gd (173 lines) — F1304 (owner, Dec 8: "all the rooms are square boxes. Use triangle foundations here and there to make round
- tests/test_dungeon_shapes.gd:14 _in_wall
- tests/test_dungeon_shapes.gd:21 _plans
- tests/test_dungeon_shapes.gd:30 _xz
- tests/test_dungeon_shapes.gd:34 _poly
- tests/test_dungeon_shapes.gd:42 _dist_in
- tests/test_dungeon_shapes.gd:50 _yaw
- tests/test_dungeon_shapes.gd:55 _in_room
- tests/test_dungeon_shapes.gd:64 test_every_dungeon_has_its_shaped_rooms
- tests/test_dungeon_shapes.gd:71 test_shaped_rooms_walls_close_all_the_way_round
- tests/test_dungeon_shapes.gd:105 test_things_in_shaped_rooms_stand_inside_the_walls
- tests/test_dungeon_shapes.gd:128 test_round_floors_have_no_gap_and_no_overlap
- tests/test_dungeon_shapes.gd:165 test_no_two_pieces_in_one_place

## tests/test_dungeon_test_gear.gd (40 lines) — The dev "Test the dungeon" buttons' gear (owner, Nov 21: "I only have the spear and the mace": the worn sword 
- tests/test_dungeon_test_gear.gd:8 test_every_weapon_kind_is_on_the_hotbar
- tests/test_dungeon_test_gear.gd:32 test_the_saved_perk_build_fits

## tests/test_dungeon_variety.gd (50 lines) — Dungeon variety (owner, Nov 20, F237; traps-and-variety.md "Variety"): picked from world seed + dungeon only.
- tests/test_dungeon_variety.gd:12 test_same_world_same_dungeon_same_picks
- tests/test_dungeon_variety.gd:21 test_picks_stay_inside_the_rules
- tests/test_dungeon_variety.gd:43 test_adding_a_chest_keeps_the_other_picks

## tests/test_dungeons.gd (69 lines) — Zone 1 dungeons (owner, Nov 19, F237; docs/design/zone1-dungeons-plan.md): each named page always teaches the 
- tests/test_dungeons.gd:10 _setup
- tests/test_dungeons.gd:20 _teardown
- tests/test_dungeons.gd:24 test_every_copper_recipe_has_its_own_page
- tests/test_dungeons.gd:35 test_a_dungeon_page_teaches_its_one_recipe
- tests/test_dungeons.gd:46 test_dungeon_chests_fill_up_again_after_an_hour_of_play

## tests/test_durability.gd (99 lines)
- tests/test_durability.gd:4 test_wear_numbers
- tests/test_durability.gd:28 test_broken_tools_do_nothing_and_repair_at_the_bench
- tests/test_durability.gd:58 test_repair_all_is_free_and_only_fixes_what_the_station_fixes
- tests/test_durability.gd:85 test_thrifty_makes_gear_wear_slower

## tests/test_dwarf.gd (1321 lines) — The dwarf standing in the real cave, with real physics.
- tests/test_dwarf.gd:5 test_dwarf_does_not_fall_through_floor
- tests/test_dwarf.gd:43 _room
- tests/test_dwarf.gd:52 _block
- tests/test_dwarf.gd:64 _dwarf_in
- tests/test_dwarf.gd:71 _walk_forward
- tests/test_dwarf.gd:81 test_jump_goes_up_and_lands
- tests/test_dwarf.gd:98 test_jump_pressed_just_before_landing_still_counts
- tests/test_dwarf.gd:117 test_steps_up_small_ledge
- tests/test_dwarf.gd:133 test_walks_up_stairs_smoothly
- tests/test_dwarf.gd:164 test_crouch_fits_under_low_rock
- tests/test_dwarf.gd:191 test_does_not_step_up_tall_wall
- tests/test_dwarf.gd:204 test_walk_eases_into_run_not_a_snap
- tests/test_dwarf.gd:231 test_lantern_ignores_dwarf_body_for_shadows
- tests/test_dwarf.gd:255 test_hand_built_body_fits_the_skeleton
- tests/test_dwarf.gd:281 test_hand_built_armor_fits_the_body
- tests/test_dwarf.gd:292 _armor_set_fits
- tests/test_dwarf.gd:333 _longest_edge
- tests/test_dwarf.gd:348 test_braid_tufts_swing_when_moving
- tests/test_dwarf.gd:402 test_dev_fly_floats_and_lands_again
- tests/test_dwarf.gd:424 test_aim_skips_things_behind_the_dwarf
- tests/test_dwarf.gd:452 test_holding_r_picks_the_bolt_type
- tests/test_dwarf.gd:505 test_crossbow_reload_needs_standing_still
- tests/test_dwarf.gd:559 test_holding_dodge_dashes_farther_than_a_tap
- tests/test_dwarf.gd:595 test_shiftstep_dodge_is_a_blink
- tests/test_dwarf.gd:630 test_held_dash_moves_at_the_same_speed_start_to_finish
- tests/test_dwarf.gd:659 test_dodge_while_walking_forward_rolls_forward_not_back
- tests/test_dwarf.gd:690 test_roll_snaps_to_face_its_real_direction_even_if_the_body_was_facing_elsewhere
- tests/test_dwarf.gd:718 test_the_roll_cant_be_hurt_for_almost_all_of_it
- tests/test_dwarf.gd:750 test_roll_animation_matches_how_long_the_dash_lasts
- tests/test_dwarf.gd:795 test_held_dash_roll_still_has_recovery_left_when_the_dash_ends
- tests/test_dwarf.gd:829 test_one_dropped_frame_doesnt_end_a_held_dash_early
- tests/test_dwarf.gd:866 test_dodge_ignores_one_flipped_frame_and_rolls_with_your_real_momentum
- tests/test_dwarf.gd:897 test_dodging_with_no_movement_key_rolls_forward_not_backstep
- tests/test_dwarf.gd:923 test_beetle_charge_throws_a_couple_of_metres
- tests/test_dwarf.gd:947 test_your_own_stun_meter
- tests/test_dwarf.gd:981 test_stun_falls_smoothly_taps_shake_it_off_and_warns
- tests/test_dwarf.gd:1042 _robot_room
- tests/test_dwarf.gd:1057 _flat_speed
- tests/test_dwarf.gd:1061 test_sprint_ramps_up_instead_of_snapping_to_full_speed
- tests/test_dwarf.gd:1080 test_sprint_turns_slower_than_walking
- tests/test_dwarf.gd:1103 test_letting_go_mid_sprint_skids_a_little
- tests/test_dwarf.gd:1122 test_sprinting_never_spends_the_last_dodge
- tests/test_dwarf.gd:1140 test_camera_comes_in_looking_up_and_out_looking_down
- tests/test_dwarf.gd:1156 test_camera_slides_in_for_rock_and_glides_back_out
- tests/test_dwarf.gd:1176 test_sprint_dust_knows_wood_from_rock
- tests/test_dwarf.gd:1208 test_jump_animation_is_stretched_to_match_how_long_hes_really_airborne
- tests/test_dwarf.gd:1235 test_jump_hang_guess_accounts_for_landing_lower_than_launch
- tests/test_dwarf.gd:1257 test_stuck_sprint_heals_on_the_next_mouse_move
- tests/test_dwarf.gd:1275 test_an_exhausted_dwarf_hunches
- tests/test_dwarf.gd:1305 test_death_and_parry_have_their_own_moves

## tests/test_dwarf_face.gd (24 lines) — F737 (owner, Nov 29): you pick one of the 4 dwarf faces on the menu; the game remembers it, and in co-op the h
- tests/test_dwarf_face.gd:6 test_every_face_has_a_name_picture_and_body
- tests/test_dwarf_face.gd:14 test_host_only_accepts_real_faces
- tests/test_dwarf_face.gd:20 test_choice_is_remembered

## tests/test_dwarf_fist.gd (319 lines) — The dwarf's fists (DwarfFist, owner Nov 19: "the handle runs past his hand and his fingers stay open"):
- tests/test_dwarf_fist.gd:10 _handle_line
- tests/test_dwarf_fist.gd:18 _off_line
- tests/test_dwarf_fist.gd:24 _check_grip
- tests/test_dwarf_fist.gd:46 test_fist_closes_round_the_handle
- tests/test_dwarf_fist.gd:77 test_shield_hand_makes_a_fist
- tests/test_dwarf_fist.gd:96 test_open_hand_without_a_tool
- tests/test_dwarf_fist.gd:113 test_two_handed_weapons_take_both_hands
- tests/test_dwarf_fist.gd:156 test_great_swings_keep_fists_and_handle_room
- tests/test_dwarf_fist.gd:202 test_shield_worn_on_the_forearm
- tests/test_dwarf_fist.gd:238 test_one_handed_swings_hold_and_hit_in_front
- tests/test_dwarf_fist.gd:275 test_swings_have_rhythm
- tests/test_dwarf_fist.gd:296 test_whirl_turns_the_legs_too

## tests/test_dwarf_steps.gd (56 lines) — F577 (owner, Nov 21): "walk/sprint legs need to move faster, he slides", and the step sounds should match the 
- tests/test_dwarf_steps.gd:6 test_legs_keep_up_with_the_dwarf
- tests/test_dwarf_steps.gd:14 test_plain_walking_trots_and_shift_sprints
- tests/test_dwarf_steps.gd:22 test_a_step_is_a_foot_coming_down
- tests/test_dwarf_steps.gd:32 test_the_rigged_dwarf_counts_his_steps

## tests/test_dwarf_weight.gd (81 lines) — The dwarf's weight (DwarfWeight, owner Nov 19: "heavy + chunky"): feet on the floor, a heavy landing.
- tests/test_dwarf_weight.gd:5 _make_rig
- tests/test_dwarf_weight.gd:17 _lowest_foot
- tests/test_dwarf_weight.gd:25 test_feet_stay_out_of_the_floor_walking_and_running
- tests/test_dwarf_weight.gd:44 test_landing_squashes_then_springs_back

## tests/test_edge_flash.gd (161 lines) — F695 (owner, Nov 22): the screen edges flash red the moment you're hit, and glow green/orange/blue
- tests/test_edge_flash.gd:6 test_a_real_hit_emits_damaged_but_an_ailment_tick_does_not
- tests/test_edge_flash.gd:20 test_god_mode_and_zero_damage_dont_flash
- tests/test_edge_flash.gd:29 test_small_hits_skip_the_edge_and_big_ones_flash_faintly
- tests/test_edge_flash.gd:45 test_a_fresh_hit_doesnt_get_weaker_than_the_fading_one
- tests/test_edge_flash.gd:56 test_status_look_stays_on_through_a_hit
- tests/test_edge_flash.gd:70 test_getting_hurt_bumps_the_camera_a_little_and_flashes_the_dwarf
- tests/test_edge_flash.gd:84 test_each_ailment_grows_in_its_own_look_and_melts_away
- tests/test_edge_flash.gd:112 test_hud_picks_burn_then_poison_then_cold_with_stack_strength
- tests/test_edge_flash.gd:134 test_low_health_screen_grows_from_half_health_down
- tests/test_edge_flash.gd:151 test_the_edge_effect_covers_the_whole_screen_and_follows_resizing

## tests/test_emberdeep.gd (718 lines) — Emberdeep Forge, the tenth dungeon (owner, Nov 28, F982): sooty but solid Hearthbrick, three levels going DOWN
- tests/test_emberdeep.gd:12 _test_world
- tests/test_emberdeep.gd:21 _forge
- tests/test_emberdeep.gd:28 test_the_dungeon_10_test_world
- tests/test_emberdeep.gd:46 test_the_plan
- tests/test_emberdeep.gd:64 test_sooty_but_solid_brick
- tests/test_emberdeep.gd:82 test_skeletons_slag_throwers_guards_and_one_boss
- tests/test_emberdeep.gd:99 test_creatures_stand_in_their_rooms
- tests/test_emberdeep.gd:110 test_dec8_packs_and_the_loop
- tests/test_emberdeep.gd:129 test_big_skeletons_have_room
- tests/test_emberdeep.gd:139 test_the_treasury_needs_the_forge_key
- tests/test_emberdeep.gd:150 test_the_coal_chute
- tests/test_emberdeep.gd:161 test_the_reused_traps
- tests/test_emberdeep.gd:173 _rig
- tests/test_emberdeep.gd:190 _blocked
- tests/test_emberdeep.gd:204 test_walk_every_stair
- tests/test_emberdeep.gd:225 _follows
- tests/test_emberdeep.gd:250 test_a_skeleton_follows_you_down_the_deep_stair
- tests/test_emberdeep.gd:254 test_a_skeleton_follows_you_up_the_back_stair
- tests/test_emberdeep.gd:260 test_the_ember_lift
- tests/test_emberdeep.gd:313 test_only_the_pit_and_the_channel_kill
- tests/test_emberdeep.gd:337 _all
- tests/test_emberdeep.gd:342 test_the_forge_traps_are_placed
- tests/test_emberdeep.gd:380 _swing_hits_and_drops
- tests/test_emberdeep.gd:410 test_the_hammer_row_anvils
- tests/test_emberdeep.gd:425 test_the_crucible_sweeps_the_bridge
- tests/test_emberdeep.gd:439 test_the_anvil_rolls_down_the_ramp
- tests/test_emberdeep.gd:460 test_the_alcove_is_safe_from_the_anvil
- tests/test_emberdeep.gd:475 test_the_low_braziers_tip
- tests/test_emberdeep.gd:504 test_the_drop_plank_becomes_the_bridge
- tests/test_emberdeep.gd:524 test_the_slag_trough_burns
- tests/test_emberdeep.gd:544 test_the_study_has_no_door
- tests/test_emberdeep.gd:557 test_the_slag_thrower_lobs_slag
- tests/test_emberdeep.gd:576 test_the_lump_leaves_his_tongs
- tests/test_emberdeep.gd:592 test_a_slag_lump_arcs_onto_the_spot
- tests/test_emberdeep.gd:615 test_the_molten_pour
- tests/test_emberdeep.gd:670 test_the_spike_blocks
- tests/test_emberdeep.gd:702 test_the_forge_look

## tests/test_equipment.gd (448 lines) — Equipment slots (feedback F23): pickaxe, lantern, weapon, shield, head, chest, legs, feet, pack.
- tests/test_equipment.gd:5 _dwarf_inv
- tests/test_equipment.gd:9 test_tools_and_clothes_go_into_their_slots_by_themselves
- tests/test_equipment.gd:25 test_slots_only_take_the_right_things
- tests/test_equipment.gd:36 test_backpack_opens_ten_slots_and_must_be_empty_to_take_off
- tests/test_equipment.gd:52 test_hand_uses_equipped_pickaxe_and_drawn_weapon
- tests/test_equipment.gd:87 test_armor_soaks_up_damage
- tests/test_equipment.gd:100 test_lantern_lights_only_from_its_slot
- tests/test_equipment.gd:111 test_right_click_equips_and_shield_is_usable
- tests/test_equipment.gd:139 test_equip_ring_takes_time_and_a_hit_stops_it
- tests/test_equipment.gd:171 test_weapon_put_on_from_the_bag_is_in_your_hands
- tests/test_equipment.gd:191 test_switching_slot_while_a_weapon_goes_on_keeps_the_new_pick
- tests/test_equipment.gd:217 test_armour_off_ring_queue_and_drag
- tests/test_equipment.gd:255 test_shield_stays_while_a_one_hand_weapon_goes_on
- tests/test_equipment.gd:292 test_q_throw_keeps_the_items_data
- tests/test_equipment.gd:307 test_old_save_hand_slots_move_into_the_bag
- tests/test_equipment.gd:319 test_hip_lantern_frees_both_hands
- tests/test_equipment.gd:337 test_hip_lantern_hangs_at_the_belt
- tests/test_equipment.gd:361 test_hip_lantern_swings_when_he_stops
- tests/test_equipment.gd:399 test_q_throw_makes_a_drop_and_picks_back_up
- tests/test_equipment.gd:420 test_weapon_tips_explain_the_damage_kind
- tests/test_equipment.gd:439 test_dropped_gear_is_hand_size_heavy_and_does_not_bounce

## tests/test_fair_reach.gd (74 lines) — F789 fair hitboxes (owner, Dec 4: "dwarf +40 cm, enemies -15 cm"): the dwarf's swing lands a little past where
- tests/test_fair_reach.gd:9 test_the_tilt_favours_the_dwarf
- tests/test_fair_reach.gd:14 test_every_dwarf_weapon_lands_a_little_past_its_look
- tests/test_fair_reach.gd:27 test_every_enemy_swing_lands_a_little_short_of_its_look
- tests/test_fair_reach.gd:55 test_creatures_come_near_enough_to_swing
- tests/test_fair_reach.gd:71 test_unmeasured_attacks_keep_the_old_rule

## tests/test_fall_damage.gd (46 lines) — Drops `h` metres from a ledge with real gravity (frames of 1/60 s) and returns the drop the tracker reports.
- tests/test_fall_damage.gd:5 _drop
- tests/test_fall_damage.gd:16 test_fall_damage_numbers
- tests/test_fall_damage.gd:23 test_falls_are_measured
- tests/test_fall_damage.gd:28 test_ladders_jumps_and_teleports_dont_hurt

## tests/test_farming.gd (129 lines) — Farm Plots (owner F176), crystal torches (F177), hand recipes at the workbench (F174).
- tests/test_farming.gd:8 _setup
- tests/test_farming.gd:25 _teardown
- tests/test_farming.gd:29 test_plant_grow_and_pick
- tests/test_farming.gd:51 test_tuber_seeds_and_firecaps_grow
- tests/test_farming.gd:69 test_crystal_torch_is_cheap_and_by_hand
- tests/test_farming.gd:76 test_more_fiber_and_roots_give_some
- tests/test_farming.gd:89 test_plot_menu_plants_and_it_grows_on_the_plot

## tests/test_first_cards.gd (110 lines) — F870 step 3 (owner, Nov 25: "teach with pictures, not words"): first-time picture cards, kept in the Notes tab
- tests/test_first_cards.gd:9 _fresh
- tests/test_first_cards.gd:15 test_a_card_shows_once
- tests/test_first_cards.gd:33 test_every_card_has_a_picture
- tests/test_first_cards.gd:43 test_hints_switch
- tests/test_first_cards.gd:60 test_notes_tab
- tests/test_first_cards.gd:78 test_no_old_teaching_text
- tests/test_first_cards.gd:88 test_ore_glints_in_lantern_light
- tests/test_first_cards.gd:98 test_settings_tabs

## tests/test_first_cave_wood.gd (44 lines) — F557 (owner, Nov 21, said 3×): the wood in the first cave has to pay for rebuilding the tower in wood.
- tests/test_first_cave_wood.gd:6 _in_first_cave
- tests/test_first_cave_wood.gd:15 first_cave_rootwood
- tests/test_first_cave_wood.gd:33 test_the_first_cave_pays_for_the_wooden_tower

## tests/test_food_slots.gd (62 lines) — F426 (owner, Nov 23): eaten foods and the drink show as picture slots next to the health bar.
- tests/test_food_slots.gd:5 test_food_slots_show_meals_and_drink
- tests/test_food_slots.gd:32 test_food_slots_match_the_dials
- tests/test_food_slots.gd:49 test_host_refuses_full_belly_and_bag_right_click_eats

## tests/test_forge_golem.gd (342 lines) — The Forge Golem (F1305, owner Dec 9): a slow stone giant. Right then left haymaker (a combo: hit = big damage 
- tests/test_forge_golem.gd:13 FakeDwarf
- tests/test_forge_golem.gd:28 _setup
- tests/test_forge_golem.gd:58 _teardown
- tests/test_forge_golem.gd:65 _clear
- tests/test_forge_golem.gd:71 _golem
- tests/test_forge_golem.gd:86 _face
- tests/test_forge_golem.gd:91 _attack
- tests/test_forge_golem.gd:98 test_his_attacks
- tests/test_forge_golem.gd:116 test_the_combo_lookup
- tests/test_forge_golem.gd:127 test_his_rig_moves
- tests/test_forge_golem.gd:159 test_hit_only_in_front
- tests/test_forge_golem.gd:188 _swing_to_impact
- tests/test_forge_golem.gd:197 test_a_haymaker_you_step_away_from_does_not_throw_you
- tests/test_forge_golem.gd:223 test_he_is_never_stunned
- tests/test_forge_golem.gd:237 test_he_drops_bronze_scrap_that_melts_into_bronze
- tests/test_forge_golem.gd:252 test_circle_him_and_he_slams
- tests/test_forge_golem.gd:279 test_he_turns_slowly
- tests/test_forge_golem.gd:294 test_he_stands_in_the_furnace_gallery
- tests/test_forge_golem.gd:305 test_the_slam_cracks_the_floor_and_quake_zones_burst

## tests/test_fov_kick.gd (75 lines) — F785: a big blow widens the view a little for a blink, then it eases back. Small, and off with Camera shake at
- tests/test_fov_kick.gd:5 test_kick_shape
- tests/test_fov_kick.gd:27 _ready_dwarf
- tests/test_fov_kick.gd:40 _settle
- tests/test_fov_kick.gd:45 test_kick_on_the_real_camera

## tests/test_free_cam.gd (44 lines) — F1137: the dev free camera (F4) hides the HUD and flies only the camera; F4 again gives the dwarf's camera bac
- tests/test_free_cam.gd:5 test_free_cam_moves_only_the_camera_and_gives_it_back

## tests/test_free_turn_furniture.gd (72 lines) — F726 (owner, Nov 22): furniture showed only as a box while placing and turned only in 90° steps.
- tests/test_free_turn_furniture.gd:6 test_furniture_turns_in_5_degree_steps
- tests/test_free_turn_furniture.gd:22 test_furniture_snaps_where_you_aim_with_its_turn
- tests/test_free_turn_furniture.gd:33 test_build_mode_turns_furniture_5_degrees_and_keeps_facing
- tests/test_free_turn_furniture.gd:57 test_furniture_ghost_shows_its_real_model

## tests/test_freeze_watch.gd (24 lines) — F417 (Dec 2): the play log's LOW FPS lines name the other programs sharing the graphics card (other Godots, Bl
- tests/test_freeze_watch.gd:5 test_counts_other_godots_and_blender
- tests/test_freeze_watch.gd:19 test_names_the_other_graphics_card_users

## tests/test_furniture.gd (39 lines) — The Furnish tab (owner, Nov 19): free CC0 furniture rebuilt in our paint. Every piece shows its own model (it 
- tests/test_furniture.gd:6 _furniture
- tests/test_furniture.gd:10 test_every_furniture_piece_has_a_model_that_fits
- tests/test_furniture.gd:31 test_furniture_that_does_something

## tests/test_game_name.gd (13 lines) — F307 (owner, Nov 18): the game is called "Dwarves Never Fall" and uses its own Steam App ID. Renaming must not
- tests/test_game_name.gd:6 test_the_game_has_its_steam_name
- tests/test_game_name.gd:11 test_saves_stay_in_the_old_folder

## tests/test_gems.gd (200 lines) — Gems in weapons, shields and pickaxes (combat doc 4).
- tests/test_gems.gd:10 _setup
- tests/test_gems.gd:31 _teardown
- tests/test_gems.gd:35 _slot_of
- tests/test_gems.gd:42 test_socket_counts_and_bonuses
- tests/test_gems.gd:70 test_bench_socket_and_remove
- tests/test_gems.gd:91 test_ember_sword_burns
- tests/test_gems.gd:114 test_creature_burns_and_freezes
- tests/test_gems.gd:144 test_shield_gems_change_blocks
- tests/test_gems.gd:152 test_combine_three_into_a_better_gem
- tests/test_gems.gd:168 test_where_gems_come_from
- tests/test_gems.gd:178 test_armor_gems
- tests/test_gems.gd:189 test_owner_nov21_rules

## tests/test_ghost.gd (523 lines) — The dungeon ghosts (Claude, Nov 22, 2026): the dwarf's skeleton and mace moves under a ghost body (Ghost, Ghos
- tests/test_ghost.gd:12 _setup
- tests/test_ghost.gd:41 _teardown
- tests/test_ghost.gd:48 _spawn
- tests/test_ghost.gd:55 _anims
- tests/test_ghost.gd:68 test_ghosts_wear_a_ghost_body_on_the_dwarf_skeleton
- tests/test_ghost.gd:97 test_three_different_mace_moves_and_the_boss_has_all_four
- tests/test_ghost.gd:114 test_the_ghost_swings_the_dwarf_mace_move
- tests/test_ghost.gd:130 test_after_each_quarter_it_fades_away_and_rushes
- tests/test_ghost.gd:169 test_it_dies_into_mist_not_stone
- tests/test_ghost.gd:192 test_each_ghost_has_its_own_thin_mace
- tests/test_ghost.gd:217 test_the_long_maces_stay_out_of_the_neck
- tests/test_ghost.gd:256 test_the_ghosts_are_not_fat
- tests/test_ghost.gd:273 test_it_comes_back_behind_you_and_swings
- tests/test_ghost.gd:301 test_every_ghost_swing_shows_the_star_first
- tests/test_ghost.gd:324 test_the_shield_brother_shows_and_drops_his_shield
- tests/test_ghost.gd:352 test_a_parry_doesnt_stop_halds_combo
- tests/test_ghost.gd:376 test_the_mace_eases_back_without_a_jump
- tests/test_ghost.gd:415 test_a_hard_hit_never_stuns_a_ghost_and_it_still_swings_facing_you
- tests/test_ghost.gd:444 test_the_blue_ghost_swings_when_right_next_to_you
- tests/test_ghost.gd:461 test_no_blow_knocks_a_ghost_away
- tests/test_ghost.gd:478 test_a_jump_it_couldnt_make_is_made_later
- tests/test_ghost.gd:496 test_it_walks_round_a_tomb_and_never_swings_through_it

## tests/test_glow_groves.gd (146 lines) — Glow groves (owner, Nov 19): 1-2 big caverns per biome hold a forest of glowing and dark trees, never the firs
- tests/test_glow_groves.gd:7 test_groves_per_biome
- tests/test_glow_groves.gd:27 test_grove_trees_keep_clear
- tests/test_glow_groves.gd:47 test_grove_models_exist
- tests/test_glow_groves.gd:52 test_trees_come_in_very_different_sizes
- tests/test_glow_groves.gd:75 test_chop_a_grove_tree_down_and_it_grows_back
- tests/test_glow_groves.gd:115 test_no_big_rocks_in_groves
- tests/test_glow_groves.gd:130 test_groves_glow_in_several_colours

## tests/test_glow_placer.gd (183 lines)
- tests/test_glow_placer.gd:4 test_same_seed_same_spots
- tests/test_glow_placer.gd:12 test_enough_of_every_kind
- tests/test_glow_placer.gd:28 test_roots_grow_out_of_the_floor
- tests/test_glow_placer.gd:41 test_jungle_grows_its_own_things
- tests/test_glow_placer.gd:58 test_spots_sit_on_rock_surface
- tests/test_glow_placer.gd:67 test_ids_are_unique_and_spaced
- tests/test_glow_placer.gd:76 test_first_cavern_has_a_drip
- tests/test_glow_placer.gd:93 test_drip_drops_reach_the_floor
- tests/test_glow_placer.gd:112 test_bucket_under_any_drip_fills
- tests/test_glow_placer.gd:139 test_size_boost_only_grows
- tests/test_glow_placer.gd:155 test_crystals_and_roots_are_solid
- tests/test_glow_placer.gd:172 test_twigs_on_mossy_floors

## tests/test_goal_line.gd (28 lines) — F103 (owner, Dec 4): the small "Next:" goal under the compass.
- tests/test_goal_line.gd:5 test_goals_go_in_order_and_end
- tests/test_goal_line.gd:15 test_goal_says_what_is_missing
- tests/test_goal_line.gd:25 test_every_goal_has_a_starter_recipe

## tests/test_grand_entrances.gd (44 lines) — F1314 (owner, Dec 10): every dungeon gets a grander front that grows with its size: a wooden mine frame (6 m) 
- tests/test_grand_entrances.gd:13 _map
- tests/test_grand_entrances.gd:20 test_every_front_stands_in_its_porch_and_keeps_the_floor_clear

## tests/test_graphics_settings.gd (39 lines) — Graphics presets (owner, Nov 19: "run well on potato computers"): Potato..Ultra, remembered on this computer.
- tests/test_graphics_settings.gd:7 test_presets_apply_and_are_remembered
- tests/test_graphics_settings.gd:32 test_settings_panel_has_graphics

## tests/test_hald.gd (743 lines) — The Tomb of Hald Ironbrow, the fifth dungeon (owner, Nov 24, F843): Stonehold stone, half of it fallen in, gho
- tests/test_hald.gd:10 _test_world
- tests/test_hald.gd:19 _hald
- tests/test_hald.gd:26 test_the_dungeon_5_test_world
- tests/test_hald.gd:39 test_the_plan
- tests/test_hald.gd:70 test_creatures_stand_in_their_rooms
- tests/test_hald.gd:78 test_only_the_pit_and_chasm_kill
- tests/test_hald.gd:88 test_the_fake_floors_give_way_over_a_deadly_drop
- tests/test_hald.gd:108 test_the_bronze_door_needs_the_shield_brothers_key
- tests/test_hald.gd:115 _rig
- tests/test_hald.gd:133 test_the_candle_hall_dart_wall_fires
- tests/test_hald.gd:164 test_the_honour_chapel_portcullis
- tests/test_hald.gd:208 test_the_stone_doorways_are_open
- tests/test_hald.gd:231 _blocked
- tests/test_hald.gd:246 test_over_and_under_the_spike_pit_is_safe
- tests/test_hald.gd:256 test_walk_up_every_stair
- tests/test_hald.gd:279 test_the_bronze_door_opens_with_its_key
- tests/test_hald.gd:303 test_stone_and_iron_not_wood
- tests/test_hald.gd:339 test_the_tomb_is_dark
- tests/test_hald.gd:353 test_hald_has_two_easy_shades
- tests/test_hald.gd:371 test_the_honour_chapel_is_bigger
- tests/test_hald.gd:378 test_ghosts_find_the_doorways
- tests/test_hald.gd:396 test_the_niche_and_the_stand_are_stone
- tests/test_hald.gd:414 test_the_cracked_wall_has_walls_beside_it_and_a_hole
- tests/test_hald.gd:454 test_the_lintel_runes_glow
- tests/test_hald.gd:468 test_the_recipe_stand_works_from_its_book
- tests/test_hald.gd:484 test_the_signpost_at_the_way_in
- tests/test_hald.gd:528 test_ghosts_find_a_spot_behind_you_in_the_tomb
- tests/test_hald.gd:551 test_a_ghost_follows_you_up_the_grand_stair
- tests/test_hald.gd:581 test_hald_comes_round_his_tomb_to_you
- tests/test_hald.gd:671 test_the_shield_brother_drops_the_bronze_key
- tests/test_hald.gd:710 test_spikes_you_can_see_under_every_fake_floor
- tests/test_hald.gd:726 open_over_spikes

## tests/test_hammer_lag.gd (115 lines) — F1172 (owner, Dec 6: "holding the building hammer makes the game really laggy"): the hammer's ghost checks onl
- tests/test_hammer_lag.gd:10 _setup
- tests/test_hammer_lag.gd:30 _teardown
- tests/test_hammer_lag.gd:34 test_ghost_check_does_not_rerun_when_nothing_moved
- tests/test_hammer_lag.gd:64 test_warning_colours_only_near_you
- tests/test_hammer_lag.gd:86 test_hammer_at_the_twin_gate_is_cheap

## tests/test_hammer_no_blue.gd (109 lines) — F567 🔁🔁 (owner, said 3×: "I still see the blue outlines when I'm holding a hammer"). Holds the Build Hammer
- tests/test_hammer_no_blue.gd:12 _setup
- tests/test_hammer_no_blue.gd:31 _hold
- tests/test_hammer_no_blue.gd:37 _is_blue
- tests/test_hammer_no_blue.gd:46 _blue_things
- tests/test_hammer_no_blue.gd:67 test_hammer_shows_nothing_blue

## tests/test_hammerfall.gd (832 lines) — The Hammerfall Works, the eleventh dungeon (owner, Nov 28, F984): a giant old works of Hearthbrick, grand but 
- tests/test_hammerfall.gd:15 _test_world
- tests/test_hammerfall.gd:24 _works
- tests/test_hammerfall.gd:31 test_the_dungeon_11_test_world
- tests/test_hammerfall.gd:49 test_the_plan
- tests/test_hammerfall.gd:68 test_grand_but_wrecked_brick
- tests/test_hammerfall.gd:83 test_skeletons_ghosts_and_the_bosses
- tests/test_hammerfall.gd:103 test_creatures_stand_in_their_rooms
- tests/test_hammerfall.gd:116 _rig
- tests/test_hammerfall.gd:134 test_one_key_opens_only_one_lock
- tests/test_hammerfall.gd:161 test_the_treasury_portcullis_lifts_when_the_master_falls
- tests/test_hammerfall.gd:203 test_the_reused_traps
- tests/test_hammerfall.gd:241 _blocked
- tests/test_hammerfall.gd:256 test_walk_every_stair
- tests/test_hammerfall.gd:277 _follows
- tests/test_hammerfall.gd:302 test_a_skeleton_follows_you_up_the_gear_stair
- tests/test_hammerfall.gd:306 test_a_skeleton_follows_you_down_the_undercroft_stair
- tests/test_hammerfall.gd:310 test_a_skeleton_follows_you_down_the_ore_stair
- tests/test_hammerfall.gd:316 test_the_chain_hoist
- tests/test_hammerfall.gd:359 test_only_the_chasm_and_the_channel_kill
- tests/test_hammerfall.gd:382 _all
- tests/test_hammerfall.gd:387 test_the_new_traps_are_placed
- tests/test_hammerfall.gd:407 _swing_hits_and_drops
- tests/test_hammerfall.gd:441 test_the_swinging_anvils
- tests/test_hammerfall.gd:464 test_the_pendulum_blades_sweep_the_bridge
- tests/test_hammerfall.gd:479 test_the_spiked_flail
- tests/test_hammerfall.gd:508 test_the_belt_walk_flails_and_pits
- tests/test_hammerfall.gd:548 test_the_tipping_brazier
- tests/test_hammerfall.gd:588 test_the_drop_plank_becomes_the_bridge
- tests/test_hammerfall.gd:611 test_the_gear_trough_bites
- tests/test_hammerfall.gd:631 test_the_great_press_is_the_only_way_across
- tests/test_hammerfall.gd:656 test_the_great_press_bait_slam_and_climb
- tests/test_hammerfall.gd:700 test_the_great_press_squashes_creatures
- tests/test_hammerfall.gd:721 test_the_wrecked_look
- tests/test_hammerfall.gd:756 test_climb_the_giant_anvil
- tests/test_hammerfall.gd:785 test_the_molten_hall_wakes_and_its_shades_cross_the_channel

## tests/test_hammerfall_bosses.gd (413 lines) — The Hammerfall Works' two mini bosses (F984 step 4, owner's picks Dec 1): the Gearmaster throws a fan of 3 spi
- tests/test_hammerfall_bosses.gd:12 FakeDwarf
- tests/test_hammerfall_bosses.gd:22 _setup
- tests/test_hammerfall_bosses.gd:52 _teardown
- tests/test_hammerfall_bosses.gd:56 _clear
- tests/test_hammerfall_bosses.gd:63 _boss
- tests/test_hammerfall_bosses.gd:78 _attack
- tests/test_hammerfall_bosses.gd:85 _hit
- tests/test_hammerfall_bosses.gd:91 _fly
- tests/test_hammerfall_bosses.gd:99 _bolts_of
- tests/test_hammerfall_bosses.gd:103 test_their_moves
- tests/test_hammerfall_bosses.gd:118 test_their_own_looks
- tests/test_hammerfall_bosses.gd:135 test_the_gear_fan_throws_three
- tests/test_hammerfall_bosses.gd:153 test_jump_the_rolling_gear
- tests/test_hammerfall_bosses.gd:183 test_the_ladle_splash_leaves_burning_puddles
- tests/test_hammerfall_bosses.gd:218 test_the_ladle_glows_in_the_wind_up
- tests/test_hammerfall_bosses.gd:244 test_hammerfall_and_his_look
- tests/test_hammerfall_bosses.gd:273 test_he_leaps_to_where_you_stood
- tests/test_hammerfall_bosses.gd:303 test_his_landing_ring_and_stones
- tests/test_hammerfall_bosses.gd:349 test_three_burning_rings_and_his_rage
- tests/test_hammerfall_bosses.gd:399 test_his_spin_keeps_spinning

## tests/test_hit_feel_crits.gd (122 lines) — F594 steps 4 + 5 (docs/design/HIT-FEEL-PLAN.md). Step 4: crits are earned, never luck: a hit from behind, on a
- tests/test_hit_feel_crits.gd:13 _setup
- tests/test_hit_feel_crits.gd:45 _teardown
- tests/test_hit_feel_crits.gd:50 _spawn
- tests/test_hit_feel_crits.gd:62 _hit
- tests/test_hit_feel_crits.gd:70 test_crits_come_from_behind_stunned_or_down_never_luck
- tests/test_hit_feel_crits.gd:93 test_stuns_close_together_give_a_longer_safe_time
- tests/test_hit_feel_crits.gd:108 test_a_boss_is_stunned_only_by_heavy_hits_finishers_and_parries

## tests/test_hit_feel_knockdown.gd (108 lines) — F594 step 3 (knockdowns, docs/design/HIT-FEEL-PLAN.md): the combo finisher (or a heavy hit) on an already stun
- tests/test_hit_feel_knockdown.gd:12 _setup
- tests/test_hit_feel_knockdown.gd:42 _teardown
- tests/test_hit_feel_knockdown.gd:47 _spawn
- tests/test_hit_feel_knockdown.gd:58 _run
- tests/test_hit_feel_knockdown.gd:65 test_a_finisher_on_a_stunned_creature_knocks_it_down_and_it_gets_up

## tests/test_hit_feel_step2.gd (127 lines) — F594 step 2 (feel every hit, docs/design/HIT-FEEL-PLAN.md): every hit rocks the enemy back a small step, the c
- tests/test_hit_feel_step2.gd:11 _setup
- tests/test_hit_feel_step2.gd:41 _teardown
- tests/test_hit_feel_step2.gd:46 _spawn
- tests/test_hit_feel_step2.gd:55 _frames
- tests/test_hit_feel_step2.gd:60 test_small_hits_step_back_a_little_and_the_finisher_shoves_hard
- tests/test_hit_feel_step2.gd:68 test_the_finisher_freezes_both_fighters_longer
- tests/test_hit_feel_step2.gd:75 test_a_real_finisher_pushes_harder_than_a_normal_hit
- tests/test_hit_feel_step2.gd:87 test_a_nearly_full_meter_sways_and_sweats
- tests/test_hit_feel_step2.gd:107 test_a_stunned_skeleton_falls_down_for_the_whole_stun

## tests/test_hit_feel_stun.gd (116 lines) — F594 Step 1: Valheim-style stun meter. Stun fill = weapon base damage × tier × combo mult × stun type factor.
- tests/test_hit_feel_stun.gd:7 _hits_to_stun
- tests/test_hit_feel_stun.gd:19 test_sword_stuns_skeleton_in_full_combo
- tests/test_hit_feel_stun.gd:24 test_mace_stuns_skeleton_before_finisher
- tests/test_hit_feel_stun.gd:29 test_spear_needs_more_hits_than_sword_on_skeleton
- tests/test_hit_feel_stun.gd:37 test_sword_stuns_beetle_in_full_combo
- tests/test_hit_feel_stun.gd:42 test_mace_stuns_beetle_fast
- tests/test_hit_feel_stun.gd:49 test_sword_one_hit_stuns_spider
- tests/test_hit_feel_stun.gd:54 test_mace_one_hit_stuns_spider
- tests/test_hit_feel_stun.gd:61 test_normal_stun_max_is_about_45_pct_hp
- tests/test_hit_feel_stun.gd:69 test_boss_stun_harder_than_normal
- tests/test_hit_feel_stun.gd:75 test_blunt_factor_higher_than_slash_higher_than_pierce
- tests/test_hit_feel_stun.gd:81 test_each_stun_makes_the_next_harder
- tests/test_hit_feel_stun.gd:97 test_bone_rots_poison_in_three_hits
- tests/test_hit_feel_stun.gd:108 test_tall_spins_reach_down_to_a_dwarf

## tests/test_hit_fx.gd (59 lines) — F717 + F788 (owner, Nov 23): hits throw bits matched to what you hit, at the contact point; damage numbers pop
- tests/test_hit_fx.gd:6 test_what_each_creature_is_made_of
- tests/test_hit_fx.gd:17 test_each_body_kind_throws_bits_at_the_contact_point
- tests/test_hit_fx.gd:29 test_flesh_splat_has_no_dust_but_rock_does
- tests/test_hit_fx.gd:41 test_a_crit_adds_a_flash_ring
- tests/test_hit_fx.gd:53 test_number_size_grows_with_damage_heavy_and_crit

## tests/test_home_decor.gd (59 lines) — The home decor tabs (owner, Nov 22): every approved home piece of docs/art/DECOR-CATALOG.md is in the build me
- tests/test_home_decor.gd:15 _home
- tests/test_home_decor.gd:19 test_home_tabs_are_full_and_on_the_menu
- tests/test_home_decor.gd:29 test_every_home_piece_has_a_model_a_cost_and_a_picture
- tests/test_home_decor.gd:43 test_home_pieces_hang_the_catalogue_way
- tests/test_home_decor.gd:55 test_trophies_cost_the_creature

## tests/test_homing_stone.gd (109 lines) — F1132 (owner, Dec 2): the Homing Stone. Any 3 Rough gems at the Gem Bench make one. Using it: glow and hold
- tests/test_homing_stone.gd:11 _setup
- tests/test_homing_stone.gd:32 _teardown
- tests/test_homing_stone.gd:36 _hold_stone
- tests/test_homing_stone.gd:41 _time_up
- tests/test_homing_stone.gd:46 test_three_rough_gems_make_a_stone
- tests/test_homing_stone.gd:65 test_hold_still_then_home
- tests/test_homing_stone.gd:81 test_goes_to_your_bed
- tests/test_homing_stone.gd:91 test_moving_or_a_hit_cancels_and_keeps_the_stone

## tests/test_hud_cleanup.gd (77 lines) — F870 step 1 (owner, Nov 25: "the screen is all over the place, too much text"): the HUD clean-up.
- tests/test_hud_cleanup.gd:6 test_the_screen_has_less_text
- tests/test_hud_cleanup.gd:16 test_controls_are_in_the_settings_page
- tests/test_hud_cleanup.gd:30 test_skill_pops_up_when_it_grows
- tests/test_hud_cleanup.gd:54 test_parry_is_a_spark_not_words
- tests/test_hud_cleanup.gd:70 test_aim_prompt_is_key_cap_and_name

## tests/test_hud_combat.gd (62 lines) — The owner's tower-rebuild play (Nov 21), the HUD part Claude 3 fixed: F504, F570, F571, F573, F574.
- tests/test_hud_combat.gd:6 test_durability_bar_sits_inside_the_frame
- tests/test_hud_combat.gd:20 test_bandage_cooldown_is_easy_to_see
- tests/test_hud_combat.gd:30 test_no_mining_bar_and_no_reloading_word
- tests/test_hud_combat.gd:38 test_weapons_show_their_damage
- tests/test_hud_combat.gd:54 test_off_screen_hit_arrows_point_the_right_way

## tests/test_hud_text_fits.gd (22 lines) — Owner's screenshots (Dec 5): the quest card's long line ran across the whole screen, and the door's message wa
- tests/test_hud_text_fits.gd:6 test_quest_card_wraps_and_message_sits_under_the_goal_line

## tests/test_hurt_sound.gd (16 lines) — F551 (owner, Nov 21): "I hate the sound when you take damage (falling, any hit on you)". Now an old-world body
- tests/test_hurt_sound.gd:6 test_taking_damage_sounds_old_world

## tests/test_icons.gd (52 lines) — Item pictures (F17): every item has one, and they load as small square pictures.
- tests/test_icons.gd:6 test_every_item_has_an_icon
- tests/test_icons.gd:14 test_icons_are_small_squares
- tests/test_icons.gd:22 test_runes_share_their_colour_picture
- tests/test_icons.gd:28 test_unknown_item_has_no_icon
- tests/test_icons.gd:32 test_every_perk_has_a_picture
- tests/test_icons.gd:40 test_every_recipe_scroll_has_its_own_picture

## tests/test_inventory.gd (62 lines)
- tests/test_inventory.gd:4 test_add_and_count
- tests/test_inventory.gd:11 test_full_stack_starts_new_slot
- tests/test_inventory.gd:20 test_fills_existing_stack_first
- tests/test_inventory.gd:30 test_full_bag_returns_leftover
- tests/test_inventory.gd:36 test_tools_do_not_stack
- tests/test_inventory.gd:43 test_remove
- tests/test_inventory.gd:52 test_unknown_item_rejected
- tests/test_inventory.gd:57 test_data_roundtrip

## tests/test_iron_king_brain.gd (157 lines) — The Iron King's fight brain (F981, owner Nov 29: "because he's big, I want his attacks to be telegraphed. And 
- tests/test_iron_king_brain.gd:8 test_every_attack_is_telegraphed_and_slow
- tests/test_iron_king_brain.gd:22 test_the_sword_is_quicker_than_the_shield_bash
- tests/test_iron_king_brain.gd:37 test_the_blow_lands_after_the_tell_and_the_marker
- tests/test_iron_king_brain.gd:45 test_three_phases_at_75_and_25_percent
- tests/test_iron_king_brain.gd:64 test_rage_tells_are_never_too_short
- tests/test_iron_king_brain.gd:73 test_each_phase_uses_its_own_weapon
- tests/test_iron_king_brain.gd:91 test_red_marks_only_for_blows_you_cant_block
- tests/test_iron_king_brain.gd:100 test_the_floor_shapes_sit_in_front_of_him
- tests/test_iron_king_brain.gd:113 test_he_aims_where_his_weapon_lands
- tests/test_iron_king_brain.gd:137 test_a_hit_box_only_counts_where_it_touches

## tests/test_iron_king_fight.gd (231 lines) — The Iron King as Cinderhold's real boss (F988 step 3, owner Dec 4): he sits on his iron throne like a statue,
- tests/test_iron_king_fight.gd:12 _setup
- tests/test_iron_king_fight.gd:41 _teardown
- tests/test_iron_king_fight.gd:48 _spawn
- tests/test_iron_king_fight.gd:55 test_more_players_more_health_and_harder_to_stun
- tests/test_iron_king_fight.gd:65 test_the_heartstone_and_the_keepers_pickaxe
- tests/test_iron_king_fight.gd:81 test_his_throne_stands_behind_him_where_his_rig_sits_him
- tests/test_iron_king_fight.gd:103 test_he_sits_on_his_throne_then_rises_and_walks_down
- tests/test_iron_king_fight.gd:140 test_his_blows_tell_you_what_saves_you
- tests/test_iron_king_fight.gd:153 test_his_fire_rings_burn_only_who_stands_in_them
- tests/test_iron_king_fight.gd:165 test_out_of_a_dungeon_his_moves_go_where_they_were_sent
- tests/test_iron_king_fight.gd:172 test_beaten_he_fades_and_the_heartstone_falls
- tests/test_iron_king_fight.gd:201 test_his_parry_star_and_his_fists_out_of_his_chest

## tests/test_item_sources.gd (148 lines) — Every item a recipe needs can really be got (owner, Nov 19: the bosses and most creatures were taken out, and
- tests/test_item_sources.gd:18 _sources
- tests/test_item_sources.gd:41 test_every_recipe_item_has_a_source
- tests/test_item_sources.gd:59 test_no_recipe_or_drop_names_a_missing_item
- tests/test_item_sources.gd:82 test_every_creature_lives_somewhere
- tests/test_item_sources.gd:96 test_only_the_five_creatures_are_left
- tests/test_item_sources.gd:105 test_new_drops
- tests/test_item_sources.gd:122 test_a_bandage_heals_a_little
- tests/test_item_sources.gd:138 test_old_saves_still_load

## tests/test_jungle.gd (92 lines) — The Fungal Jungle (biome 2): its monsters, plants and rocks fit together.
- tests/test_jungle.gd:5 test_every_monster_is_complete
- tests/test_jungle.gd:28 test_jungle_spawns_use_jungle_monsters
- tests/test_jungle.gd:35 test_jungle_rocks
- tests/test_jungle.gd:62 test_glow_items_exist
- tests/test_jungle.gd:71 test_jungle_runes_and_backfill
- tests/test_jungle.gd:79 test_crystal_variants

## tests/test_keep_clear.gd (375 lines) — The owner's placement rule (Nov 17): nothing the world grows stands inside something built. The ruined
- tests/test_keep_clear.gd:6 test_tower_ground_is_kept_clear
- tests/test_keep_clear.gd:46 test_root_curtains
- tests/test_keep_clear.gd:66 test_root_pillars
- tests/test_keep_clear.gd:84 test_puddles
- tests/test_keep_clear.gd:96 test_boulders_keep_clear
- tests/test_keep_clear.gd:115 test_mushroom_grass_keeps_clear
- tests/test_keep_clear.gd:140 test_nothing_grows_inside_root_trees
- tests/test_keep_clear.gd:174 test_waterfalls_keep_clear
- tests/test_keep_clear.gd:198 test_no_roots_on_crystals
- tests/test_keep_clear.gd:216 test_rune_shrines_stand_on_the_floor
- tests/test_keep_clear.gd:241 test_clutter_keeps_clear_of_boxes
- tests/test_keep_clear.gd:319 test_tin_keeps_out_of_built_places

## tests/test_kingdom_door.gd (121 lines) — F1129 (owner, Dec 2): you wake in a big start hall with the Kingdom Door in its back wall. Touching it starts 
- tests/test_kingdom_door.gd:9 _setup
- tests/test_kingdom_door.gd:19 _teardown
- tests/test_kingdom_door.gd:24 test_touch_starts_the_quest_once
- tests/test_kingdom_door.gd:41 test_hall_and_door_in_the_world
- tests/test_kingdom_door.gd:65 test_door_pose
- tests/test_kingdom_door.gd:78 test_the_key_opens_the_door
- tests/test_kingdom_door.gd:100 test_the_great_hall_behind_the_door

## tests/test_kings_captains.gd (234 lines) — Cinderhold's two King's Captains (F988 step 4, owner's picks Dec 4): the Crucible Captain (red cape, tall cres
- tests/test_kings_captains.gd:13 FakeDwarf
- tests/test_kings_captains.gd:23 _setup
- tests/test_kings_captains.gd:53 _teardown
- tests/test_kings_captains.gd:57 _attack
- tests/test_kings_captains.gd:64 _spawn
- tests/test_kings_captains.gd:71 test_each_captain_wears_his_own_armour
- tests/test_kings_captains.gd:87 test_their_special_moves
- tests/test_kings_captains.gd:99 test_charge_pose_shield_up_and_leaning
- tests/test_kings_captains.gd:117 test_a_charge_into_a_wall_leaves_him_dazed
- tests/test_kings_captains.gd:171 test_the_leap_slam_lands_where_you_stood
- tests/test_kings_captains.gd:215 test_his_charge_shoves_guards_aside_and_he_has_a_boss_bar

## tests/test_kings_guard.gd (351 lines) — The King's Guard (F985). Round 8 (owner, Nov 30): "the capes and beards should fly a little, swinging as they
- tests/test_kings_guard.gd:8 test_capes_and_beards_swing
- tests/test_kings_guard.gd:56 _binds
- tests/test_kings_guard.gd:74 _setup
- tests/test_kings_guard.gd:103 _teardown
- tests/test_kings_guard.gd:110 _spawn
- tests/test_kings_guard.gd:117 test_four_guard_kinds_a_bit_tougher_than_a_skeleton
- tests/test_kings_guard.gd:132 test_copper_scrap_is_an_item_you_can_smelt
- tests/test_kings_guard.gd:140 test_he_wears_his_own_looks_and_moves
- tests/test_kings_guard.gd:151 test_a_statue_until_you_come_near_then_he_wakes
- tests/test_kings_guard.gd:179 test_he_swings_his_own_moves
- tests/test_kings_guard.gd:194 test_beaten_he_falls_and_turns_to_stone_with_his_scrap
- tests/test_kings_guard.gd:249 test_stunned_he_falls_like_the_player_then_gets_up
- tests/test_kings_guard.gd:274 test_guards_stand_in_dungeons_10_and_11_off_the_ways
- tests/test_kings_guard.gd:297 test_a_second_guard_reuses_the_first_ones_fit
- tests/test_kings_guard.gd:329 test_his_armour_pieces_share_their_skins

## tests/test_kings_pages.gd (107 lines) — F1130 (owner, Dec 3): every dungeon's boss gives the next page of the lost king's journal (once per dungeon).
- tests/test_kings_pages.gd:12 _setup
- tests/test_kings_pages.gd:22 _teardown
- tests/test_kings_pages.gd:26 test_wood_gives_a_page_stone_and_brick_also_a_piece
- tests/test_kings_pages.gd:40 test_three_pieces_give_the_last_page
- tests/test_kings_pages.gd:50 test_reading_the_last_page_gives_the_seal
- tests/test_kings_pages.gd:66 test_a_lost_page_goes_into_the_journal_by_itself
- tests/test_kings_pages.gd:76 test_every_page_is_two_short_paragraphs
- tests/test_kings_pages.gd:87 test_the_page_waits_in_the_recipe_stand

## tests/test_lampwick.gd (517 lines) — Lampwick Drift, the second dungeon (owner, Nov 20, F477: "Dungeon 2 should be a new dungeon. We planned it.").
- tests/test_lampwick.gd:11 _maker
- tests/test_lampwick.gd:21 _test_world
- tests/test_lampwick.gd:30 _lampwick
- tests/test_lampwick.gd:37 test_new_worlds_get_lampwick_too
- tests/test_lampwick.gd:53 test_layout_14_worlds_keep_only_mossgate
- tests/test_lampwick.gd:61 test_the_dungeon_2_test_world
- tests/test_lampwick.gd:78 test_every_space_can_be_reached
- tests/test_lampwick.gd:106 test_nothing_grows_inside_lampwick
- tests/test_lampwick.gd:131 test_the_plan
- tests/test_lampwick.gd:163 test_creatures_stand_in_their_rooms
- tests/test_lampwick.gd:179 _rig
- tests/test_lampwick.gd:196 _all
- tests/test_lampwick.gd:200 test_every_trap_is_built
- tests/test_lampwick.gd:215 test_lamps_light_for_everyone
- tests/test_lampwick.gd:230 test_a_cart_comes_down_its_lane
- tests/test_lampwick.gd:253 test_the_other_lanes_wait
- tests/test_lampwick.gd:264 test_the_swinging_boulder_hits_and_can_be_shot_down
- tests/test_lampwick.gd:295 test_bear_jaws_bite_and_hold
- tests/test_lampwick.gd:313 test_the_tripwire_fires_the_dart_and_a_jump_clears_it
- tests/test_lampwick.gd:330 test_the_tripwire_can_be_cut
- tests/test_lampwick.gd:341 test_the_vault_chest_spikes
- tests/test_lampwick.gd:378 test_each_basin_keeps_its_own_water
- tests/test_lampwick.gd:385 test_the_dart_poisons_and_carts_hurt_through_armour
- tests/test_lampwick.gd:390 test_bear_jaws_can_be_sprung_safely
- tests/test_lampwick.gd:412 test_crashed_carts_leave_the_way_in_free
- tests/test_lampwick.gd:422 test_the_boss_room_has_a_door
- tests/test_lampwick.gd:435 test_stalactites_fall_slower_here_and_quieter
- tests/test_lampwick.gd:443 test_the_healing_basin_can_be_reached
- tests/test_lampwick.gd:458 test_lampwick_creatures_follow_you_out
- tests/test_lampwick.gd:466 test_the_foreman_is_weaker_and_smashes_stone
- tests/test_lampwick.gd:475 test_no_prop_in_front_of_a_doorway
- tests/test_lampwick.gd:489 test_the_back_rails_have_stalactites
- tests/test_lampwick.gd:501 test_the_boulder_spares_you_while_you_get_up
- tests/test_lampwick.gd:515 test_the_foremans_spin_shows_a_red_outline

## tests/test_landmarks.gd (460 lines) — Landmark beacons (owner, Nov 29, F970 part 1): a coloured Fire Bowl beside the old path at every ruin, dungeon
- tests/test_landmarks.gd:11 _maker
- tests/test_landmarks.gd:20 test_every_place_has_a_beacon
- tests/test_landmarks.gd:50 test_beacons_stand_beside_the_path
- tests/test_landmarks.gd:71 test_nothing_grows_in_a_beacon
- tests/test_landmarks.gd:93 test_walking_up_finds_the_place
- tests/test_landmarks.gd:102 test_fork_knows_what_lies_down_each_way
- tests/test_landmarks.gd:133 test_wayposts_stand_at_the_forks
- tests/test_landmarks.gd:163 test_nothing_grows_in_a_waypost
- tests/test_landmarks.gd:183 test_board_points_on_to_the_next_place
- tests/test_landmarks.gd:197 test_compass_puts_things_on_the_right_side
- tests/test_landmarks.gd:209 test_breadcrumbs_line_the_old_path
- tests/test_landmarks.gd:241 test_breadcrumbs_keep_clear
- tests/test_landmarks.gd:268 test_nothing_grows_in_a_breadcrumb
- tests/test_landmarks.gd:289 test_breadcrumbs_point_the_way
- tests/test_landmarks.gd:336 test_breadcrumbs_dim_once_found
- tests/test_landmarks.gd:372 test_stepping_inside_a_dungeon_finds_it
- tests/test_landmarks.gd:392 test_no_breadcrumbs_are_built
- tests/test_landmarks.gd:399 test_dungeon_fire_stands_at_its_door
- tests/test_landmarks.gd:418 test_no_bridge_runs_through_a_ruin
- tests/test_landmarks.gd:434 test_no_creature_spawns_by_the_start
- tests/test_landmarks.gd:446 test_first_fight_spider_and_calm_start

## tests/test_ledge_help.gd (47 lines) — F791 (owner, Nov 23): a jump a little short of a ledge pulls the dwarf up onto it. A wall far too tall stays a
- tests/test_ledge_help.gd:5 _try_ledge
- tests/test_ledge_help.gd:40 test_a_jump_a_little_short_gets_pulled_up
- tests/test_ledge_help.gd:45 test_a_tall_wall_is_not_climbed

## tests/test_load_freeze.gd (82 lines) — F1145 (owner OK'd Dec 4): placing crystals and roots froze loading for ~10 s (a robot start: 207 s in one fram
- tests/test_load_freeze.gd:10 test_planning_on_the_helper_keeps_every_frame_short
- tests/test_load_freeze.gd:75 test_every_start_plans_on_the_helper

## tests/test_loading_screen.gd (30 lines) — F1097 (owner, Dec 2): the loading bar glides (never back, no jumps, always moving) and is full only when the
- tests/test_loading_screen.gd:6 test_bar_glides_and_finishes_only_when_done
- tests/test_loading_screen.gd:24 test_tips_and_pictures_exist

## tests/test_loot_props.gd (277 lines) — Lootable decor (handover Nov 22, section 4; LootProps): E gives the prop's few items once, the model swaps to 
- tests/test_loot_props.gd:13 _setup
- tests/test_loot_props.gd:25 _teardown
- tests/test_loot_props.gd:29 _shown
- tests/test_loot_props.gd:33 test_the_loot_table
- tests/test_loot_props.gd:49 test_it_gives_its_items_once_and_goes_empty
- tests/test_loot_props.gd:77 test_request_host_everyone
- tests/test_loot_props.gd:104 test_it_stays_looted_after_save_and_load
- tests/test_loot_props.gd:126 test_dungeon_and_ruin_plans
- tests/test_loot_props.gd:167 test_the_strongbox_lid_opens
- tests/test_loot_props.gd:195 _body
- tests/test_loot_props.gd:208 _ray
- tests/test_loot_props.gd:214 _mesh_open
- tests/test_loot_props.gd:224 test_the_forced_vault_door_is_walk_through
- tests/test_loot_props.gd:252 test_the_spyhole_is_see_through
- tests/test_loot_props.gd:269 test_small_loot_is_not_a_step

## tests/test_map.gd (113 lines) — Pretend world: open air where x < 0, rock where x >= 0.
- tests/test_map.gd:4 test_floors_cover_the_biome
- tests/test_map.gd:10 test_reveal_draws_open_and_rock
- tests/test_map.gd:26 test_each_biome_has_its_own_pages
- tests/test_map.gd:41 test_climbing_leaves_markers
- tests/test_map.gd:51 _same
- tests/test_map.gd:56 test_old_save_still_loads
- tests/test_map.gd:78 test_zoom_and_drag_limits
- tests/test_map.gd:104 test_ladders_show_once_seen

## tests/test_map_pins.gd (79 lines) — F1167-F1170 (owner, Dec 5): the group's own map markers, no automatic marks, the 12 + 12 header, the arrow's w
- tests/test_map_pins.gd:6 test_markers_add_rename_delete
- tests/test_map_pins.gd:24 test_host_shares_markers_in_world_state
- tests/test_map_pins.gd:35 test_arrow_points_where_you_look
- tests/test_map_pins.gd:47 test_no_automatic_places_unless_flying
- tests/test_map_pins.gd:55 test_header_has_12_dungeons_and_12_ruins
- tests/test_map_pins.gd:64 test_flying_draws_the_whole_map

## tests/test_menu.gd (257 lines) — The menus (F87): the main menu lists your worlds and can delete them (after asking);
- tests/test_menu.gd:6 _fake_world
- tests/test_menu.gd:16 _clean
- tests/test_menu.gd:24 test_worlds_are_listed_and_deleted
- tests/test_menu.gd:47 test_worlds_can_be_renamed
- tests/test_menu.gd:79 test_main_menu_rows_and_delete_asks_first
- tests/test_menu.gd:102 test_escape_menu_buttons
- tests/test_menu.gd:123 test_hotbar_stays_when_the_bag_opens
- tests/test_menu.gd:144 test_carried_pickaxe_is_found
- tests/test_menu.gd:157 test_blueprints_are_learned_from_pages
- tests/test_menu.gd:175 test_crafting_takes_a_moment
- tests/test_menu.gd:187 test_campfire_says_how_long_cooking_takes
- tests/test_menu.gd:201 test_crafting_tabs_and_amounts
- tests/test_menu.gd:218 test_craft_status_keeps_its_height
- tests/test_menu.gd:235 test_number_keys_mean_hotbar_slots
- tests/test_menu.gd:243 test_settings_go_under_the_menu_on_a_narrow_screen

## tests/test_minehead_design.gd (120 lines) — Ruin 12, the Mine-head Works (owner, Nov 25, F899; plan: docs/design/ruin12/MINEHEAD-PLAN.md). It stands on th
- tests/test_minehead_design.gd:14 test_minehead_is_sound
- tests/test_minehead_design.gd:45 test_minehead_walk_through
- tests/test_minehead_design.gd:73 _flight_at
- tests/test_minehead_design.gd:79 test_head_wheel_sits_on_its_bearing_beams
- tests/test_minehead_design.gd:99 test_stone_below_wood_above

## tests/test_mineshafts.gd (134 lines) — Old mineshafts (owner, Nov 29, F983): about 1 in 4 room-to-room tunnels are dug-out mineshafts with timber fra
- tests/test_mineshafts.gd:10 _maker
- tests/test_mineshafts.gd:19 test_about_a_quarter_of_tunnels_are_mineshafts
- tests/test_mineshafts.gd:34 test_ladder_shafts_fit_a_dwarf
- tests/test_mineshafts.gd:60 test_frames_keep_off_built_things
- tests/test_mineshafts.gd:81 test_in_mineshaft_knows_inside_from_outside
- tests/test_mineshafts.gd:103 test_ladders_stand_right_f1121

## tests/test_model_pictures.gd (52 lines) — Models must arrive in the game WITH their pictures (F164, Nov 16). Blender 5.3 writes a colour profile into ev
- tests/test_model_pictures.gd:8 _baked_without_picture
- tests/test_model_pictures.gd:23 test_creatures_load_with_their_pictures
- tests/test_model_pictures.gd:38 test_dwarf_body_loads_with_its_pictures

## tests/test_model_rules.gd (143 lines) — The owner's model rules (docs/art/MODEL-RULES.md, Nov 15) as the build menu must follow them:
- tests/test_model_rules.gd:13 _menu
- tests/test_model_rules.gd:21 test_stonehold_has_flat_roofs_only
- tests/test_model_rules.gd:28 test_shack_and_hearthbrick_have_sloped_roofs_only
- tests/test_model_rules.gd:35 test_copper_is_for_decor_and_doors_only
- tests/test_model_rules.gd:43 test_one_round_doorway_and_one_door_per_style
- tests/test_model_rules.gd:56 test_old_saves_with_removed_pieces_still_load
- tests/test_model_rules.gd:65 test_wall_decor_hangs_on_walls
- tests/test_model_rules.gd:79 test_wall_decor_models_exist
- tests/test_model_rules.gd:92 test_every_model_has_a_build_script
- tests/test_model_rules.gd:104 _made_by_script
- tests/test_model_rules.gd:116 _said
- tests/test_model_rules.gd:124 _files
- tests/test_model_rules.gd:139 test_building_styles_unlock_with_station_levels

## tests/test_monster_arena.gd (81 lines) — The Monster Arena (owner, Nov 23): every creature gets its own spot on the flat floor, inside it, not on top o
- tests/test_monster_arena.gd:5 test_every_creature_has_its_own_spot_on_the_floor
- tests/test_monster_arena.gd:18 test_a_standing_dummy_does_not_walk
- tests/test_monster_arena.gd:26 test_every_arena_weapon_choice_is_worn
- tests/test_monster_arena.gd:42 test_every_arena_shield_choice_is_worn
- tests/test_monster_arena.gd:59 test_every_arena_armour_choice_is_worn
- tests/test_monster_arena.gd:70 test_summon_spot_is_on_the_floor
- tests/test_monster_arena.gd:76 test_every_creature_has_a_picture_card

## tests/test_monsters.gd (1834 lines) — Monsters and fighting, with the real cave and referee.
- tests/test_monsters.gd:11 FakeDwarf
- tests/test_monsters.gd:33 FakeModel
- tests/test_monsters.gd:37 _setup
- tests/test_monsters.gd:66 _teardown
- tests/test_monsters.gd:70 _spawn
- tests/test_monsters.gd:77 test_monster_data_is_sane
- tests/test_monsters.gd:86 test_notices_and_chases_you
- tests/test_monsters.gd:96 test_sword_damage_and_kill
- tests/test_monsters.gd:114 test_shield_bash_hits_with_the_shield
- tests/test_monsters.gd:140 test_crystal_monster_hits_harder_and_drops_crystals
- tests/test_monsters.gd:170 test_a_healthy_snail_fights_back_a_hurt_one_runs
- tests/test_monsters.gd:185 test_crossbow_shot
- tests/test_monsters.gd:207 test_friendly_fire
- tests/test_monsters.gd:232 test_spore_clouds
- tests/test_monsters.gd:250 test_sneak_attack_doubles
- tests/test_monsters.gd:261 test_parry_stuns_the_monster
- tests/test_monsters.gd:277 test_beetle_charge_cant_be_parried
- tests/test_monsters.gd:299 test_prop_warden_spin_cant_be_parried_and_his_charge_is_short
- tests/test_monsters.gd:309 test_unblocked_hit_hurts
- tests/test_monsters.gd:318 test_poison_jabs_build_up
- tests/test_monsters.gd:339 test_too_far_misses
- tests/test_monsters.gd:348 test_pack_leader_boost_ends_when_it_dies
- tests/test_monsters.gd:365 test_spawner_fills_nearby_caves
- tests/test_monsters.gd:408 test_a_pack_comes_one_per_step
- tests/test_monsters.gd:427 test_cleared_cave_waits_from_the_last_kill
- tests/test_monsters.gd:451 test_attack_animation_keeps_monster_size
- tests/test_monsters.gd:463 test_rock_snail_hides_in_its_shell
- tests/test_monsters.gd:489 test_rock_beetle_soft_back
- tests/test_monsters.gd:511 test_creature_sounds_and_tells
- tests/test_monsters.gd:539 test_shield_stops_snail_spit
- tests/test_monsters.gd:562 test_snail_foot_stays_put
- tests/test_monsters.gd:604 test_bat_wings_and_roost
- tests/test_monsters.gd:635 test_snail_turns_before_it_moves
- tests/test_monsters.gd:655 test_beetles_and_bats_turn_before_moving
- tests/test_monsters.gd:681 test_beetle_ragdoll_on_death
- tests/test_monsters.gd:729 test_snail_ragdoll_leaves_its_foot
- tests/test_monsters.gd:762 _settled_clear
- tests/test_monsters.gd:769 _flat_spot
- tests/test_monsters.gd:798 test_bat_ragdoll_falls_out_of_the_air
- tests/test_monsters.gd:844 test_running_away_from_a_lost_miner
- tests/test_monsters.gd:863 start_hits
- tests/test_monsters.gd:868 test_dead_creature_turns_to_stone_and_is_mined
- tests/test_monsters.gd:927 test_dead_snails_can_be_mined
- tests/test_monsters.gd:969 test_bat_shot_down_from_high_turns_to_stone
- tests/test_monsters.gd:1003 test_cave_spider_walks_pounces_and_turns_to_stone
- tests/test_monsters.gd:1039 test_no_broken_numbers_when_creatures_die
- tests/test_monsters.gd:1062 _all_nodes
- tests/test_monsters.gd:1070 test_a_hit_pushes_and_freezes
- tests/test_monsters.gd:1092 test_every_cave_has_its_own_bat_roost
- tests/test_monsters.gd:1109 _solid_ground
- tests/test_monsters.gd:1122 test_snails_climb_out_of_holes
- tests/test_monsters.gd:1155 test_beetles_bump_never_overlap
- tests/test_monsters.gd:1174 test_spider_pounce_doesnt_knock_down
- tests/test_monsters.gd:1184 test_bats_wake_to_light_and_stay_until_you_leave
- tests/test_monsters.gd:1218 test_bats_stay_under_the_ceiling
- tests/test_monsters.gd:1236 test_leaders_are_big_without_a_crown
- tests/test_monsters.gd:1248 test_sword_star_perks_in_a_real_fight
- tests/test_monsters.gd:1268 test_no_bat_roost_by_the_start
- tests/test_monsters.gd:1289 test_beetle_rears_up_then_charges_flat
- tests/test_monsters.gd:1311 test_charging_beetle_smashes_a_stone_body
- tests/test_monsters.gd:1339 test_daze_ends_cleanly
- tests/test_monsters.gd:1357 test_dazed_shows_stars_and_sways
- tests/test_monsters.gd:1399 test_bat_circles_then_dives_through_you
- tests/test_monsters.gd:1447 test_sidestep_a_bat_dive
- tests/test_monsters.gd:1466 test_bats_take_turns_diving
- tests/test_monsters.gd:1480 test_beetle_charge_runs_its_full_length_then_is_dazed
- tests/test_monsters.gd:1514 test_beetle_charge_hits_you_when_you_stand_still
- tests/test_monsters.gd:1545 test_stuck_dungeon_creature_only_jumps_home_unseen
- tests/test_monsters.gd:1576 test_shift_crested_bat_stays_finite_and_never_blinks
- tests/test_monsters.gd:1599 test_a_creature_at_a_broken_place_goes_home
- tests/test_monsters.gd:1614 test_bat_dive_trail_is_pale_air
- tests/test_monsters.gd:1633 test_a_hit_from_another_room_makes_it_come_after_you
- tests/test_monsters.gd:1659 test_hollow_miner_no_push
- tests/test_monsters.gd:1667 test_last_swing_heals_on_a_kill
- tests/test_monsters.gd:1687 test_crest_crystals_sit_on_the_back
- tests/test_monsters.gd:1706 test_crested_spiders_and_bats_have_no_glow
- tests/test_monsters.gd:1729 test_beetle_goes_over_a_rock
- tests/test_monsters.gd:1757 _block
- tests/test_monsters.gd:1772 test_the_pick_whirl_hits_only_where_the_pick_passes
- tests/test_monsters.gd:1817 test_beetle_turns_round_before_it_charges

## tests/test_mossprop.gd (612 lines) — Mossprop Workings, the fourth dungeon (owner, Nov 21: skeletons again, a timber prop tower to climb, a new bos
- tests/test_mossprop.gd:11 _maker
- tests/test_mossprop.gd:21 _test_world
- tests/test_mossprop.gd:30 _moss
- tests/test_mossprop.gd:37 _apart
- tests/test_mossprop.gd:42 test_new_worlds_get_mossprop_too
- tests/test_mossprop.gd:58 test_layout_16_worlds_keep_three
- tests/test_mossprop.gd:66 test_the_dungeon_4_test_world
- tests/test_mossprop.gd:83 test_nothing_grows_inside_mossprop
- tests/test_mossprop.gd:108 test_the_plan
- tests/test_mossprop.gd:136 test_creatures_stand_in_their_rooms
- tests/test_mossprop.gd:144 _rig
- tests/test_mossprop.gd:162 _all
- tests/test_mossprop.gd:167 test_the_ladders
- tests/test_mossprop.gd:191 test_the_ladder_spikes
- tests/test_mossprop.gd:236 test_rotten_boards_leave_a_way
- tests/test_mossprop.gd:272 test_the_cave_keeps_clear
- tests/test_mossprop.gd:315 test_the_prop_room_dart_wall_fires
- tests/test_mossprop.gd:348 test_shooting_the_trapped_chest
- tests/test_mossprop.gd:377 test_the_crushers_work
- tests/test_mossprop.gd:403 test_the_cave_stalactites_fall
- tests/test_mossprop.gd:437 test_the_rock_keeps_off_the_tower
- tests/test_mossprop.gd:495 _model_box
- tests/test_mossprop.gd:516 test_the_vault_wall_has_no_gaps
- tests/test_mossprop.gd:540 _place_box
- tests/test_mossprop.gd:547 test_only_the_chasm_kills
- tests/test_mossprop.gd:560 test_the_rope_slide
- tests/test_mossprop.gd:598 test_the_prop_warden

## tests/test_music.gd (63 lines) — The music (owner, Nov 25): every file loads, the right kind plays, the Music slider is remembered.
- tests/test_music.gd:7 test_every_track_and_jingle_loads
- tests/test_music.gd:16 test_the_right_music_for_the_moment
- tests/test_music.gd:26 test_music_volume_is_remembered
- tests/test_music.gd:40 test_music_blends_and_waits

## tests/test_net_ping.gd (16 lines) — F758: the connection bars over a friend's name.
- tests/test_net_ping.gd:5 test_bars_follow_the_round_trip
- tests/test_net_ping.gd:13 test_every_friend_name_tag_has_bars

## tests/test_new_pieces.gd (313 lines) — The 8 new building pieces (owner, Nov 21; docs/design/new-pieces-plan.md): every kit's model is used,
- tests/test_new_pieces.gd:13 Faller
- tests/test_new_pieces.gd:30 test_every_kit_has_its_model
- tests/test_new_pieces.gd:42 test_manor_pieces_use_their_models
- tests/test_new_pieces.gd:54 test_down_sloped_wall_is_full_along_the_top
- tests/test_new_pieces.gd:67 test_stair_railing_climbs_with_the_stairs
- tests/test_new_pieces.gd:79 _ground
- tests/test_new_pieces.gd:93 _piece
- tests/test_new_pieces.gd:102 _walk
- tests/test_new_pieces.gd:126 test_dwarf_walks_up_the_turning_stairs
- tests/test_new_pieces.gd:173 test_dwarf_drops_through_the_hatch
- tests/test_new_pieces.gd:203 test_every_tower_flight_and_door_can_be_reached
- tests/test_new_pieces.gd:254 test_dwarf_walks_up_every_tower_flight
- tests/test_new_pieces.gd:296 test_head_wheel_hangs_between_two_beams

## tests/test_old_trail.gd (168 lines) — The old worn dirt path (owner, Nov 25, F870 step 5): faint packed dirt from the start to every ruin and place.
- tests/test_old_trail.gd:7 _maker
- tests/test_old_trail.gd:12 test_trail_links_the_places
- tests/test_old_trail.gd:42 test_trail_keeps_off_built_things
- tests/test_old_trail.gd:69 test_nothing_grows_on_the_trail
- tests/test_old_trail.gd:113 test_trail_decor_along_the_path
- tests/test_old_trail.gd:131 _path_near
- tests/test_old_trail.gd:139 test_trail_reaches_every_ladder
- tests/test_old_trail.gd:157 test_road_runs_in_long_straight_stretches

## tests/test_open_stairs.gd (58 lines) — F169 / F626 (owner, Nov 22): stairs are only the steps on a thin slanted underside, open below, so you can
- tests/test_open_stairs.gd:13 test_furniture_fits_under_the_stairs
- tests/test_open_stairs.gd:35 test_the_space_under_the_stairs_is_empty

## tests/test_orrin.gd (660 lines) — The Vigil of Orrin Stonejaw, the ninth dungeon (owner, Nov 28, F980): very old Hearthbrick brick with a little
- tests/test_orrin.gd:12 _test_world
- tests/test_orrin.gd:21 _vigil
- tests/test_orrin.gd:29 _tower_top
- tests/test_orrin.gd:33 test_the_dungeon_9_test_world
- tests/test_orrin.gd:51 test_the_plan
- tests/test_orrin.gd:69 test_very_old_brick_with_a_little_stone
- tests/test_orrin.gd:93 test_skeletons_rune_callers_and_one_boss
- tests/test_orrin.gd:107 test_creatures_stand_in_their_rooms
- tests/test_orrin.gd:115 test_orrins_rest_needs_the_rune_key
- tests/test_orrin.gd:126 test_the_way_out_ledge_and_rags
- tests/test_orrin.gd:137 test_the_reused_traps
- tests/test_orrin.gd:150 _rig
- tests/test_orrin.gd:167 _blocked
- tests/test_orrin.gd:181 test_walk_up_every_stair
- tests/test_orrin.gd:202 _follows
- tests/test_orrin.gd:231 test_orrins_skeletons_are_tougher
- tests/test_orrin.gd:260 test_a_skeleton_follows_you_up_the_first_stair
- tests/test_orrin.gd:264 test_a_skeleton_follows_you_up_the_tower_stair
- tests/test_orrin.gd:268 _all
- tests/test_orrin.gd:273 test_the_tripwire_fires_the_darts
- tests/test_orrin.gd:297 test_only_the_pit_and_the_chasm_kill
- tests/test_orrin.gd:318 test_spear_gates_and_bear_jaws
- tests/test_orrin.gd:353 test_the_new_traps_are_placed
- tests/test_orrin.gd:388 _first
- tests/test_orrin.gd:397 test_the_bell_waits_up_in_its_belfry
- tests/test_orrin.gd:436 test_the_bell_drops_rolls_and_falls_over
- tests/test_orrin.gd:478 th_inst
- tests/test_orrin.gd:484 test_mine_the_fallen_bell_for_copper
- tests/test_orrin.gd:517 _copper
- tests/test_orrin.gd:525 test_the_alcove_is_safe_from_the_bell
- tests/test_orrin.gd:546 test_the_leaning_wall_falls_on_you
- tests/test_orrin.gd:585 test_a_bolt_knocks_the_leaning_wall_over
- tests/test_orrin.gd:604 test_the_temple_look
- tests/test_orrin.gd:636 test_a_skeleton_follows_you_onto_the_echo_edge
- tests/test_orrin.gd:640 test_a_skeleton_follows_you_onto_the_crumbling_floor
- tests/test_orrin.gd:644 test_a_skeleton_follows_you_from_the_sanctum
- tests/test_orrin.gd:648 test_a_bone_rot_follows_you_from_the_cells
- tests/test_orrin.gd:653 test_a_rune_caller_follows_you_from_the_gallery
- tests/test_orrin.gd:657 test_a_rune_caller_follows_you_from_the_sanctum

## tests/test_pell.gd (403 lines) — Old Pell's Diggings, the third dungeon (owner, Nov 20: "start working on dung 3"; the Foreman again as its bos
- tests/test_pell.gd:12 _maker
- tests/test_pell.gd:22 _test_world
- tests/test_pell.gd:31 _pell
- tests/test_pell.gd:38 _apart
- tests/test_pell.gd:43 test_new_worlds_get_old_pells_too
- tests/test_pell.gd:60 test_layout_15_worlds_keep_two
- tests/test_pell.gd:68 test_the_dungeon_3_test_world
- tests/test_pell.gd:85 test_every_space_can_be_reached
- tests/test_pell.gd:122 test_nothing_grows_inside_old_pells
- tests/test_pell.gd:147 test_the_plan
- tests/test_pell.gd:169 test_creatures_stand_in_their_rooms
- tests/test_pell.gd:177 _rig
- tests/test_pell.gd:194 _all
- tests/test_pell.gd:198 test_every_trap_is_built
- tests/test_pell.gd:210 test_the_ladders
- tests/test_pell.gd:222 test_only_the_spike_pit_kills
- tests/test_pell.gd:229 test_the_dart_plate_fires_and_can_be_used_up
- tests/test_pell.gd:254 test_the_crushers_never_sleep
- tests/test_pell.gd:265 test_the_spear_walls_stab_in_rhythm
- tests/test_pell.gd:289 test_the_push_wall_fires_once_and_rests
- tests/test_pell.gd:309 test_the_rope_lift
- tests/test_pell.gd:338 test_the_lift_lever_is_fixed_to_its_post
- tests/test_pell.gd:381 _model_box
- tests/test_pell.gd:400 _place_box

## tests/test_perfcheck.gd (56 lines) — F337 (Nov 26): the speed check reports more than the average: the median frame, the 1% low and the worst frame
- tests/test_perfcheck.gd:8 test_frame_stats_find_the_stutter
- tests/test_perfcheck.gd:20 test_dungeon_spot_is_inside_its_first_room
- tests/test_perfcheck.gd:33 test_lantern_shadow_is_two_sided_except_on_ultra
- tests/test_perfcheck.gd:50 test_physics_has_room_for_big_bases

## tests/test_pickup_feed.gd (78 lines) — F885 (owner, Nov 25): what you pick up pops up on the left, its picture and the amount.
- tests/test_pickup_feed.gd:5 test_pickups_pop_up
- tests/test_pickup_feed.gd:35 test_chest_takes_pop_up
- tests/test_pickup_feed.gd:62 test_shovel_shows_stone_spent

## tests/test_pieces.gd (179 lines) — The building pieces (building polish spec §1-§2): the catalog, the soft numbers, and snapping.
- tests/test_pieces.gd:8 test_every_piece_is_valid
- tests/test_pieces.gd:25 test_old_ids_still_exist
- tests/test_pieces.gd:30 test_starter_lodge_pieces_exist
- tests/test_pieces.gd:39 test_soft_numbers
- tests/test_pieces.gd:52 test_wall_snaps_to_floor_edge
- tests/test_pieces.gd:59 test_roof_sits_on_wall_top
- tests/test_pieces.gd:67 test_pillar_snaps_to_floor_corner
- tests/test_pieces.gd:72 test_half_floor_fills_1m
- tests/test_pieces.gd:77 test_no_anchor_uses_1m_grid
- tests/test_pieces.gd:81 test_floor_extends_from_side
- tests/test_pieces.gd:86 test_rotation_cycles
- tests/test_pieces.gd:95 test_foundation_always_anchored
- tests/test_pieces.gd:105 test_stone_reaches_farther_than_wood
- tests/test_pieces.gd:118 test_pillar_stack_stays_strong
- tests/test_pieces.gd:127 test_strength_colors
- tests/test_pieces.gd:137 test_stations_by_material
- tests/test_pieces.gd:150 test_ladder_snaps_onto_a_wall_face
- tests/test_pieces.gd:166 test_wall_decor_hangs_facing_out

## tests/test_pillar_spiral_design.gd (336 lines) — Ruin 15, the Pillar Spiral (owner, Nov 28, F942; plan: docs/design/ruin15/PILLAR-SPIRAL-PLAN.md). It stands on
- tests/test_pillar_spiral_design.gd:15 test_pillar_spiral_is_sound
- tests/test_pillar_spiral_design.gd:46 test_pillar_spiral_walk_through
- tests/test_pillar_spiral_design.gd:74 _flight_at
- tests/test_pillar_spiral_design.gd:80 test_every_door_has_a_floor_at_its_sill
- tests/test_pillar_spiral_design.gd:94 _top_at
- tests/test_pillar_spiral_design.gd:104 test_brackets_are_off_windows
- tests/test_pillar_spiral_design.gd:115 test_no_ladders_or_ramps
- tests/test_pillar_spiral_design.gd:122 test_ring_meets_plinth_and_bridge_flush
- tests/test_pillar_spiral_design.gd:142 test_nothing_inside_the_column
- tests/test_pillar_spiral_design.gd:164 test_materials_and_the_eyrie_on_top
- tests/test_pillar_spiral_design.gd:192 test_everything_can_be_reached_from_the_bridge
- tests/test_pillar_spiral_design.gd:200 test_the_ruin_can_be_walked_from_the_bridge
- tests/test_pillar_spiral_design.gd:208 reach_from_the_bridge
- tests/test_pillar_spiral_design.gd:325 _frame_of
- tests/test_pillar_spiral_design.gd:335 _ps_local

## tests/test_place_title_reveal.gd (32 lines) — The place name that comes up when you find a place (owner, Dec 2): read out letter by letter, each letter
- tests/test_place_title_reveal.gd:6 test_letters_come_one_by_one_through_runes
- tests/test_place_title_reveal.gd:19 test_every_place_name_reads_out_in_good_time
- tests/test_place_title_reveal.gd:29 test_the_title_font_has_runes

## tests/test_plan_cache.gd (27 lines) — Faster second load (owner, Nov 19): a cave's plans are saved the first time and read back the next time; a pla
- tests/test_plan_cache.gd:6 test_saved_plan_is_read_back_and_code_changes_plan_fresh

## tests/test_pois.gd (207 lines) — Special places: rune shrines, ruin loot, carving runes.
- tests/test_pois.gd:10 _setup
- tests/test_pois.gd:31 _teardown
- tests/test_pois.gd:35 test_shrine_gives_one_rune
- tests/test_pois.gd:49 test_ruin_and_camp_chests_have_loot
- tests/test_pois.gd:70 test_carving_runes_at_the_slab
- tests/test_pois.gd:84 test_ruin_columns_break_for_stone
- tests/test_pois.gd:111 _stone_on_floor
- tests/test_pois.gd:119 test_ruin_column_sits_on_the_real_floor
- tests/test_pois.gd:149 test_columns_stand_on_rock
- tests/test_pois.gd:180 test_broken_wall_blocks_are_solid
- tests/test_pois.gd:204 test_no_beetle_nest_dish

## tests/test_progression.gd (285 lines) — Rows from progression doc 7.3 (skipping level 1, which sits exactly on a .5 rounding edge).
- tests/test_progression.gd:4 test_level_curve_matches_doc_table
- tests/test_progression.gd:13 test_one_point_per_level
- tests/test_progression.gd:19 test_skill_curve_total
- tests/test_progression.gd:27 test_xp_goes_to_skill_and_level
- tests/test_progression.gd:36 test_level_up_signal_and_carry_over
- tests/test_progression.gd:46 test_level_cap
- tests/test_progression.gd:53 test_perk_needs_points_and_the_perk_before
- tests/test_progression.gd:68 test_respec_refunds_points
- tests/test_progression.gd:80 test_every_perk_is_reachable
- tests/test_progression.gd:99 test_ability_keys_are_chosen_and_saved
- tests/test_progression.gd:125 test_death_costs_5_percent_of_every_skill
- tests/test_progression.gd:137 test_old_tree_perks_give_their_points_back
- tests/test_progression.gd:149 test_quality_table_rows_add_to_100
- tests/test_progression.gd:157 test_quality_roll
- tests/test_progression.gd:165 test_network_roundtrip
- tests/test_progression.gd:176 test_skills_list_and_info_match
- tests/test_progression.gd:182 test_weapons_train_their_skill
- tests/test_progression.gd:192 test_stars_and_branches
- tests/test_progression.gd:201 test_old_four_skill_save_carries_over
- tests/test_progression.gd:215 test_skill_level_bonuses
- tests/test_progression.gd:234 test_star_perks
- tests/test_progression.gd:255 test_kill_counts
- tests/test_progression.gd:272 test_kill_rewards

## tests/test_quest.gd (79 lines) — F1128 (owner, Dec 2): zone 1's quest. One per world (saved in world_state), moves forward only, shows the big
- tests/test_quest.gd:9 _setup
- tests/test_quest.gd:16 _teardown
- tests/test_quest.gd:20 test_starts_once_and_only_moves_forward
- tests/test_quest.gd:40 test_auto_start_in_a_real_game
- tests/test_quest.gd:52 test_creatures_met_are_saved
- tests/test_quest.gd:62 test_every_creature_has_tips
- tests/test_quest.gd:67 test_journal_pages

## tests/test_ragdoll.gd (95 lines) — Big hits (F237): the dwarf goes floppy, tumbles the way he was pushed, stays on the floor, then gets back up.
- tests/test_ragdoll.gd:5 _room
- tests/test_ragdoll.gd:20 test_big_hit_tumbles_and_gets_up
- tests/test_ragdoll.gd:57 test_big_hit_tumbles_with_a_great_weapon

## tests/test_rebuild_lag.gd (92 lines) — F1176 (owner, Dec 6: "when the tower was rebuilding, the FPS dropped with every single piece"): a rebuild site
- tests/test_rebuild_lag.gd:9 test_taking_pieces_down_only_checks_what_leaned_on_them
- tests/test_rebuild_lag.gd:73 test_build_step_only_checks_the_floor_being_built

## tests/test_rebuilt_door.gd (52 lines) — F1171 (owner, Dec 6 let's play): in a rebuilt tower, the doorway was deleted by accident and putting it back o
- tests/test_rebuilt_door.gd:9 _put_back
- tests/test_rebuilt_door.gd:43 test_doorway_goes_back_in_the_middle
- tests/test_rebuilt_door.gd:48 test_hand_built_still_on_the_world_grid

## tests/test_regrow.gd (65 lines) — F106: chopped roots grow back after a while, so a cave never runs out of rootwood.
- tests/test_regrow.gd:5 test_roots_grow_back
- tests/test_regrow.gd:46 test_glow_light_search_matches_the_full_search

## tests/test_rejoin.gd (16 lines) — F348: a friend who comes back gets the dwarf saved with their Steam ID, whatever order friends join in.
- tests/test_rejoin.gd:5 test_friends_get_their_own_dwarf_back

## tests/test_rock_crumble.gd (65 lines) — F1113 (Dec 2, 🔁 of F261/F329): breaking rock crumbles like Conan Exiles: cracks grow with each hit, and the
- tests/test_rock_crumble.gd:8 _dwarf
- tests/test_rock_crumble.gd:15 _clear_chunks
- tests/test_rock_crumble.gd:24 _done
- tests/test_rock_crumble.gd:30 test_stone_under_a_moss_skin_cracks_and_bursts
- tests/test_rock_crumble.gd:52 test_dirt_breaks_into_clods_too
- tests/test_rock_crumble.gd:63 test_most_dug_picks_what_the_scoop_was_made_of

## tests/test_rock_occluders.gd (124 lines) — F795 (owner, Nov 29): the invisible blocker boxes in the rock (occlusion culling). They may only ever sit in s
- tests/test_rock_occluders.gd:9 _make
- tests/test_rock_occluders.gd:29 _done
- tests/test_rock_occluders.gd:36 _dist
- tests/test_rock_occluders.gd:40 test_boxes_sit_only_in_solid_rock
- tests/test_rock_occluders.gd:70 test_no_box_near_the_camera
- tests/test_rock_occluders.gd:96 test_digging_takes_the_boxes_away

## tests/test_room_columns.gd (39 lines) — Layout 22 (owner, Dec 2, F1124): more natural stone columns in the middle of rooms (they were very rare), and 
- tests/test_room_columns.gd:6 test_many_more_columns_and_none_in_built_places

## tests/test_rough_box.gd (36 lines) — F1123 (owner, Dec 2): the rock dug round a ruin was a neat square pit. RuinTower.rough_box digs the building's
- tests/test_rough_box.gd:6 test_the_building_space_is_all_dug_and_nothing_outside_the_old_box

## tests/test_ruin_brewhall.gd (272 lines) — The Brewhall (owner, Nov 20, F479): the third ruin, a clay-brick tavern and brewery. Its plan, where it goes,
- tests/test_ruin_brewhall.gd:9 _setup
- tests/test_ruin_brewhall.gd:17 test_plan_is_whole
- tests/test_ruin_brewhall.gd:29 _whole_pieces
- tests/test_ruin_brewhall.gd:35 test_blueprint_matches_its_ruin
- tests/test_ruin_brewhall.gd:60 test_steps_land_on_open_ground_and_doors_have_no_window_beside
- tests/test_ruin_brewhall.gd:78 test_spot_is_found_quickly
- tests/test_ruin_brewhall.gd:94 _build_brewhall
- tests/test_ruin_brewhall.gd:122 _rebuild
- tests/test_ruin_brewhall.gd:159 _count
- tests/test_ruin_brewhall.gd:167 test_rebuild_the_brewhall_in_wood
- tests/test_ruin_brewhall.gd:203 test_rebuild_the_brewhall_in_brick
- tests/test_ruin_brewhall.gd:235 test_a_half_rebuilt_brewhall_saves_and_is_shared

## tests/test_ruin_chests.gd (24 lines) — No ruin chest stands on stairs or where they come out (owner, Nov 22: "in the last outpost one of the chests s
- tests/test_ruin_chests.gd:7 test_no_ruin_chest_stands_on_the_stairs

## tests/test_ruin_cliff_galleries.gd (307 lines) — The Cliff Galleries (owner, Nov 26, F913): the thirteenth ruin, dwarf homes up a tall cave wall. Its plan, whe
- tests/test_ruin_cliff_galleries.gd:10 _setup
- tests/test_ruin_cliff_galleries.gd:18 _plan_pieces
- tests/test_ruin_cliff_galleries.gd:28 _box
- tests/test_ruin_cliff_galleries.gd:32 test_plan_is_whole
- tests/test_ruin_cliff_galleries.gd:56 test_ruin_stands_up
- tests/test_ruin_cliff_galleries.gd:72 test_blueprint_matches_its_ruin
- tests/test_ruin_cliff_galleries.gd:97 test_ruin_rules
- tests/test_ruin_cliff_galleries.gd:114 test_cave_shape
- tests/test_ruin_cliff_galleries.gd:150 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_cliff_galleries.gd:192 _build_galleries
- tests/test_ruin_cliff_galleries.gd:236 test_rebuild_the_galleries

## tests/test_ruin_enemies.gd (27 lines) — F1125 (owner, Dec 2): every stone or brick ruin (Stonehold, Hearthbrick; not the wood shacks or camps) gets a 
- tests/test_ruin_enemies.gd:6 test_a_couple_of_skeletons_and_one_or_two_ghosts
- tests/test_ruin_enemies.gd:17 test_easy_and_spread_out
- tests/test_ruin_enemies.gd:22 test_only_stone_and_brick_ruins

## tests/test_ruin_junk.gd (235 lines) — Ruin junk (owner, Nov 20; laid out by tools/ruins/ruin_junk.py, drawn by RuinJunk). The owner's placement rule
- tests/test_ruin_junk.gd:39 _kind
- tests/test_ruin_junk.gd:59 _ruins
- tests/test_ruin_junk.gd:66 _top
- tests/test_ruin_junk.gd:70 _fp
- tests/test_ruin_junk.gd:74 _seg_dist
- tests/test_ruin_junk.gd:78 _poly_dist
- tests/test_ruin_junk.gd:87 test_ruins_have_junk
- tests/test_ruin_junk.gd:103 test_ruin_junk_keeps_off_the_ruin
- tests/test_ruin_junk.gd:152 test_ruin_junk_keeps_off_the_way_in
- tests/test_ruin_junk.gd:176 test_rebuilt_ruin_drops_all_its_junk
- tests/test_ruin_junk.gd:192 test_smeltery_props_go_after_a_rebuild
- tests/test_ruin_junk.gd:206 test_ruins_have_their_catalogue_decor
- tests/test_ruin_junk.gd:231 test_old_ruin_junk_is_made_again

## tests/test_ruin_loot.gd (45 lines) — F554 (owner, Nov 21): a ruin gave a copper mace and copper greaves recipe. Ruins now teach food and copper too
- tests/test_ruin_loot.gd:6 test_ruin_pages_are_food_or_tools
- tests/test_ruin_loot.gd:18 test_each_copper_recipe_is_taught_by_exactly_one_ruin
- tests/test_ruin_loot.gd:31 test_each_ruin_page_lands_in_a_chest_that_spawns

## tests/test_ruin_manor.gd (165 lines) — The Hearth Manor (owner, Nov 22, F479): the seventh ruin, a big clay-brick manor house. Its plan, where it goe
- tests/test_ruin_manor.gd:9 _setup
- tests/test_ruin_manor.gd:17 test_plan_is_whole
- tests/test_ruin_manor.gd:28 _whole_pieces
- tests/test_ruin_manor.gd:34 test_blueprint_matches_its_ruin
- tests/test_ruin_manor.gd:61 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_manor.gd:91 _build_manor
- tests/test_ruin_manor.gd:118 test_rebuild_the_manor_in_brick

## tests/test_ruin_minehead.gd (317 lines) — The Mine-head Works (owner, Nov 25, F899): the twelfth ruin, an old mine's top with its shaft dug 8 m down. It
- tests/test_ruin_minehead.gd:10 _setup
- tests/test_ruin_minehead.gd:18 _plan_pieces
- tests/test_ruin_minehead.gd:28 _box
- tests/test_ruin_minehead.gd:32 test_plan_is_whole
- tests/test_ruin_minehead.gd:64 test_ruin_stands_up
- tests/test_ruin_minehead.gd:80 test_blueprint_matches_its_ruin
- tests/test_ruin_minehead.gd:104 test_ruin_rules
- tests/test_ruin_minehead.gd:123 test_cave_shape
- tests/test_ruin_minehead.gd:156 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_minehead.gd:198 _build_works
- tests/test_ruin_minehead.gd:241 test_rebuild_the_works

## tests/test_ruin_outpost.gd (325 lines) — The Fallen Outpost (owner, Nov 17): its plan, where it goes, and that building it doesn't freeze the game.
- tests/test_ruin_outpost.gd:7 _setup
- tests/test_ruin_outpost.gd:15 test_plan_is_whole
- tests/test_ruin_outpost.gd:28 test_spot_is_found_quickly
- tests/test_ruin_outpost.gd:41 test_many_pieces_check_fast
- tests/test_ruin_outpost.gd:62 _build_outpost
- tests/test_ruin_outpost.gd:103 _whole_pieces
- tests/test_ruin_outpost.gd:111 test_blueprint_matches_its_ruin
- tests/test_ruin_outpost.gd:153 _rebuild
- tests/test_ruin_outpost.gd:188 _count
- tests/test_ruin_outpost.gd:196 test_rebuild_the_outpost_in_wood
- tests/test_ruin_outpost.gd:240 test_rebuild_the_outpost_in_stone
- tests/test_ruin_outpost.gd:267 test_a_half_rebuilt_outpost_saves_and_is_shared
- tests/test_ruin_outpost.gd:308 test_old_outpost_chest_is_set_right

## tests/test_ruin_pillar_spiral.gd (333 lines) — The Pillar Spiral (owner, Nov 28, F942): the fifteenth ruin, a town wound round a rock column it grows itself.
- tests/test_ruin_pillar_spiral.gd:10 _setup
- tests/test_ruin_pillar_spiral.gd:18 _plan_pieces
- tests/test_ruin_pillar_spiral.gd:28 _box
- tests/test_ruin_pillar_spiral.gd:32 test_plan_is_whole
- tests/test_ruin_pillar_spiral.gd:57 test_ruin_stands_up
- tests/test_ruin_pillar_spiral.gd:73 test_blueprint_matches_its_ruin
- tests/test_ruin_pillar_spiral.gd:98 test_ruin_rules
- tests/test_ruin_pillar_spiral.gd:116 test_cave_shape
- tests/test_ruin_pillar_spiral.gd:176 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_pillar_spiral.gd:217 _build_spiral
- tests/test_ruin_pillar_spiral.gd:261 test_rebuild_the_spiral

## tests/test_ruin_preload.gd (38 lines) — F309 (owner, Dec 5: "build the ruins slowly while the player plays; if he gets close, speed up"): the loading
- tests/test_ruin_preload.gd:6 _ruin_at
- tests/test_ruin_preload.gd:12 test_loading_waits_only_for_near_ruins_and_nearest_goes_first

## tests/test_ruin_prow_hall.gd (342 lines) — The Prow Hall (owner, Nov 22, F656 + F657 + F479): the ninth ruin, a Stonehold castle built into the cave. Its
- tests/test_ruin_prow_hall.gd:10 _setup
- tests/test_ruin_prow_hall.gd:18 _inside
- tests/test_ruin_prow_hall.gd:22 test_plan_is_whole
- tests/test_ruin_prow_hall.gd:44 test_ruin_stands_up
- tests/test_ruin_prow_hall.gd:59 _whole_pieces
- tests/test_ruin_prow_hall.gd:65 test_blueprint_matches_its_ruin
- tests/test_ruin_prow_hall.gd:97 test_play_test_fixes_in_the_ruin
- tests/test_ruin_prow_hall.gd:121 test_cave_shape
- tests/test_ruin_prow_hall.gd:165 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_prow_hall.gd:201 _build_prow
- tests/test_ruin_prow_hall.gd:242 test_rebuild_the_prow_hall_in_stone
- tests/test_ruin_prow_hall.gd:322 test_placed_ruin_has_its_strength

## tests/test_ruin_smeltery.gd (298 lines) — The Smeltery Terraces (owner, Nov 24-25, F845): the tenth ruin, a Hearthbrick smelting works built into a natu
- tests/test_ruin_smeltery.gd:11 _setup
- tests/test_ruin_smeltery.gd:19 _plan_pieces
- tests/test_ruin_smeltery.gd:26 test_plan_is_whole
- tests/test_ruin_smeltery.gd:46 test_ruin_stands_up
- tests/test_ruin_smeltery.gd:63 test_blueprint_matches_its_ruin
- tests/test_ruin_smeltery.gd:89 test_ruin_rules
- tests/test_ruin_smeltery.gd:119 test_cave_shape
- tests/test_ruin_smeltery.gd:152 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_smeltery.gd:192 _build_smeltery
- tests/test_ruin_smeltery.gd:233 test_rebuild_the_smeltery_in_brick

## tests/test_ruin_spire.gd (319 lines) — The Lantern Spire (owner, Nov 20, F479): the fourth ruin, a tall round Stonehold beacon tower whose top half l
- tests/test_ruin_spire.gd:10 _setup
- tests/test_ruin_spire.gd:18 test_plan_is_whole
- tests/test_ruin_spire.gd:32 _whole_pieces
- tests/test_ruin_spire.gd:38 test_blueprint_matches_its_ruin
- tests/test_ruin_spire.gd:67 test_fire_bowl_is_a_real_piece_with_a_fire
- tests/test_ruin_spire.gd:88 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_spire.gd:114 test_spot_is_found_quickly
- tests/test_ruin_spire.gd:125 _build_spire
- tests/test_ruin_spire.gd:153 _rebuild
- tests/test_ruin_spire.gd:190 _count
- tests/test_ruin_spire.gd:198 _wreck_count
- tests/test_ruin_spire.gd:205 test_rebuild_the_spire_in_wood
- tests/test_ruin_spire.gd:255 test_rebuild_the_spire_in_stone
- tests/test_ruin_spire.gd:282 test_a_half_rebuilt_spire_saves_and_is_shared

## tests/test_ruin_tests.gd (39 lines) — The dev "Ruins" test worlds (owner, Nov 21; RuinTests): every ruin's cave is made, the ruin's spot is set in i
- tests/test_ruin_tests.gd:6 test_every_ruin_test_cave_holds_its_ruin

## tests/test_ruin_tower.gd (288 lines) — F254: the ruined Stone Watchtower in the first cave of a new world (owner, Nov 17).
- tests/test_ruin_tower.gd:8 _setup
- tests/test_ruin_tower.gd:27 test_plan_has_the_ruin
- tests/test_ruin_tower.gd:58 test_built_in_the_first_cave_without_monsters
- tests/test_ruin_tower.gd:123 test_plans_teach_the_watchtower
- tests/test_ruin_tower.gd:134 test_rebuilding_chest_is_there_and_explains_itself
- tests/test_ruin_tower.gd:189 test_old_world_gets_its_rebuilding_chest
- tests/test_ruin_tower.gd:229 test_rebuild_the_ruin_in_wood

## tests/test_ruin_treasure.gd (29 lines) — Treasure in old places (owner, Nov 19): ruins get coins, candles and books by the loot chest (never on it), ca
- tests/test_ruin_treasure.gd:6 test_treasure_by_the_chest_never_on_it
- tests/test_ruin_treasure.gd:23 test_loot_chest_has_a_lid

## tests/test_ruin_twin_gate.gd (540 lines) — The Twin Gate (owner, Nov 21-22, F479 + F656 + F657): the sixth ruin, a Stonehold gate built into the cave. It
- tests/test_ruin_twin_gate.gd:10 _setup
- tests/test_ruin_twin_gate.gd:18 _inside
- tests/test_ruin_twin_gate.gd:22 test_plan_is_whole
- tests/test_ruin_twin_gate.gd:42 test_ruin_stands_up
- tests/test_ruin_twin_gate.gd:57 _whole_pieces
- tests/test_ruin_twin_gate.gd:63 test_blueprint_matches_its_ruin
- tests/test_ruin_twin_gate.gd:90 test_cave_shape
- tests/test_ruin_twin_gate.gd:137 test_spot_keeps_clear_of_what_the_world_grows
- tests/test_ruin_twin_gate.gd:181 test_in_the_ruins_test_menu
- tests/test_ruin_twin_gate.gd:188 _build_twin
- tests/test_ruin_twin_gate.gd:229 test_rebuild_the_twin_gate_in_stone
- tests/test_ruin_twin_gate.gd:394 test_rebuild_the_twin_gate_in_wood_rushed_stays_fast
- tests/test_ruin_twin_gate.gd:478 test_broken_walls_collide_as_their_broken_top
- tests/test_ruin_twin_gate.gd:523 test_broken_walls_differ_along_a_wall

## tests/test_rune_bolt.gd (276 lines) — The Barrow Keeper's rune bolts (F906 step 2, owner Nov 25: "a rune ghost who throws glowing rune bolts from a
- tests/test_rune_bolt.gd:12 FakeDwarf
- tests/test_rune_bolt.gd:22 _setup
- tests/test_rune_bolt.gd:52 _teardown
- tests/test_rune_bolt.gd:56 _clear
- tests/test_rune_bolt.gd:62 _keeper
- tests/test_rune_bolt.gd:74 _bolt_attack
- tests/test_rune_bolt.gd:81 _hit
- tests/test_rune_bolt.gd:87 _fly
- tests/test_rune_bolt.gd:96 test_the_keeper_throws_only_from_afar
- tests/test_rune_bolt.gd:112 test_a_bolt_flies_and_hits
- tests/test_rune_bolt.gd:136 test_step_aside_and_it_misses
- tests/test_rune_bolt.gd:159 test_a_shield_stops_it
- tests/test_rune_bolt.gd:175 test_rock_stops_it
- tests/test_rune_bolt.gd:198 test_no_bolt_from_a_stunned_keeper
- tests/test_rune_bolt.gd:212 test_the_keeper_picks_and_throws_a_bolt
- tests/test_rune_bolt.gd:239 test_slag_leaves_burning_embers

## tests/test_rune_crafts.gd (157 lines) — Water, and the things rune carvings teach (progression doc 6.4 and 8).
- tests/test_rune_crafts.gd:10 _setup
- tests/test_rune_crafts.gd:31 _teardown
- tests/test_rune_crafts.gd:35 test_every_rune_recipe_exists
- tests/test_rune_crafts.gd:47 test_drip_bucket_fills_and_gives_water
- tests/test_rune_crafts.gd:67 test_drips_exist_in_the_cave
- tests/test_rune_crafts.gd:75 test_whetstone_and_bug_oil_boost_damage
- tests/test_rune_crafts.gd:88 test_twin_smelter_runs_two_jobs
- tests/test_rune_crafts.gd:99 test_ore_crate_only_takes_ore
- tests/test_rune_crafts.gd:105 test_recipe_pages_from_ruins
- tests/test_rune_crafts.gd:128 test_each_page_kind_teaches_its_own_kind

## tests/test_rune_slab.gd (64 lines)
- tests/test_rune_slab.gd:4 test_44_runes_in_8_sets
- tests/test_rune_slab.gd:11 test_carve_then_duplicate_becomes_shard
- tests/test_rune_slab.gd:19 test_three_shards_carve_a_missing_rune
- tests/test_rune_slab.gd:31 test_set_finish_signal
- tests/test_rune_slab.gd:41 test_runes_teach_recipes
- tests/test_rune_slab.gd:48 test_drop_prefers_missing_runes
- tests/test_rune_slab.gd:57 test_roundtrip

## tests/test_safety.gd (110 lines) — Fixes from the code review: bad messages from a friend's computer, and items that
- tests/test_safety.gd:11 _setup
- tests/test_safety.gd:32 _teardown
- tests/test_safety.gd:36 test_a_stretched_aim_cant_dig_far_away
- tests/test_safety.gd:59 test_broken_numbers_are_refused
- tests/test_safety.gd:71 test_waterskin_keeps_its_sips_in_a_chest
- tests/test_safety.gd:90 test_unknown_rune_is_not_eaten
- tests/test_safety.gd:99 test_smelting_jobs_survive_a_save

## tests/test_save.gd (189 lines) — Saving and loading a world.
- tests/test_save.gd:8 FakeMain
- tests/test_save.gd:16 _world
- tests/test_save.gd:44 _clean
- tests/test_save.gd:50 test_save_and_load_a_world
- tests/test_save.gd:105 test_backups_and_broken_saves
- tests/test_save.gd:129 test_robots_never_touch_real_saves
- tests/test_save.gd:146 test_claude_test_worlds_are_marked_and_only_they_get_deleted
- tests/test_save.gd:168 test_old_saves_load_and_newer_ones_are_kept_safe
- tests/test_save.gd:186 _write

## tests/test_scripts_load.gd (22 lines) — Every script in the game must load. (Nov 14: hud.gd had a type error that broke the game at
- tests/test_scripts_load.gd:6 test_every_script_compiles

## tests/test_secret_caves.gd (130 lines) — Secret tunnels with loot (owner, Dec 4, F108, layout 25): about 4 cracked walls per world, a stone plug that t
- tests/test_secret_caves.gd:10 _maker
- tests/test_secret_caves.gd:19 test_about_four_cracked_walls_per_world
- tests/test_secret_caves.gd:37 test_the_plug_is_rock_and_the_way_behind_is_open
- tests/test_secret_caves.gd:67 test_no_way_round_the_plug
- tests/test_secret_caves.gd:88 test_cracked_walls_keep_clear_of_built_things
- tests/test_secret_caves.gd:119 test_growers_keep_off_the_face_and_the_way

## tests/test_sfx.gd (160 lines) — Every sound the game asks for must exist (a missing file is just silence, easy to miss).
- tests/test_sfx.gd:5 _sound_names_in_code
- tests/test_sfx.gd:21 test_every_sound_used_in_code_loads
- tests/test_sfx.gd:36 test_creature_attack_sounds_exist
- tests/test_sfx.gd:49 test_mace_and_creature_death_sounds
- tests/test_sfx.gd:73 test_every_creature_dies_with_its_own_kind_of_sound
- tests/test_sfx.gd:86 test_round_6_and_7_sounds
- tests/test_sfx.gd:117 test_bites_cooking_and_skill_ups_have_their_own_sounds
- tests/test_sfx.gd:142 test_way_sounds_come_from_the_nearest_water_and_door
- tests/test_sfx.gd:153 test_cut_fight_sounds_stay_gone

## tests/test_shieldbearers.gd (373 lines) — The Hall of the Shieldbearers, the eighth dungeon (owner, Nov 28, F977): Stonehold stone, a lived-in barracks,
- tests/test_shieldbearers.gd:12 _test_world
- tests/test_shieldbearers.gd:21 _hall
- tests/test_shieldbearers.gd:28 test_the_dungeon_8_test_world
- tests/test_shieldbearers.gd:45 test_the_plan
- tests/test_shieldbearers.gd:70 test_skeleton_soldiers_and_one_boss
- tests/test_shieldbearers.gd:85 test_halfhelms_own_shield_fight
- tests/test_shieldbearers.gd:100 test_creatures_stand_in_their_rooms
- tests/test_shieldbearers.gd:109 test_lots_of_bone_rots
- tests/test_shieldbearers.gd:115 test_narrow_row_and_bosses_keep_their_rooms
- tests/test_shieldbearers.gd:124 test_the_infirmary_door_is_at_floor_level
- tests/test_shieldbearers.gd:131 test_the_captains_armoury_needs_the_armoury_key
- tests/test_shieldbearers.gd:142 test_the_way_out_gate_and_lever
- tests/test_shieldbearers.gd:153 test_the_reused_traps
- tests/test_shieldbearers.gd:170 test_barracks_row_stone_spears_and_popping_spikes
- tests/test_shieldbearers.gd:182 _rig
- tests/test_shieldbearers.gd:199 _blocked
- tests/test_shieldbearers.gd:213 test_walk_up_every_stair
- tests/test_shieldbearers.gd:234 _follows
- tests/test_shieldbearers.gd:259 test_a_skeleton_follows_you_up_the_cellar_stair
- tests/test_shieldbearers.gd:263 test_a_skeleton_follows_you_up_the_back_stair
- tests/test_shieldbearers.gd:270 test_a_skeleton_finds_the_stair_when_you_stand_to_one_side
- tests/test_shieldbearers.gd:274 _all
- tests/test_shieldbearers.gd:279 test_the_tripwire_fires_the_crossbow
- tests/test_shieldbearers.gd:303 test_only_the_chasm_and_the_pit_kill
- tests/test_shieldbearers.gd:325 test_the_new_traps_and_their_clues
- tests/test_shieldbearers.gd:340 test_the_murder_holes_hit_who_stands_still
- tests/test_shieldbearers.gd:367 test_the_barracks_look_lived_in

## tests/test_sinkhole_ring_design.gd (145 lines) — Ruin 14, the Sinkhole Ring (owner, Nov 26, F915; plan: docs/design/ruin14/SINKHOLE-RING-PLAN.md). It stands on
- tests/test_sinkhole_ring_design.gd:14 test_sinkhole_ring_is_sound
- tests/test_sinkhole_ring_design.gd:45 test_sinkhole_ring_walk_through
- tests/test_sinkhole_ring_design.gd:73 _flight_at
- tests/test_sinkhole_ring_design.gd:79 test_every_door_has_a_floor_at_its_sill
- tests/test_sinkhole_ring_design.gd:93 _top_at
- tests/test_sinkhole_ring_design.gd:103 test_brackets_are_off_windows
- tests/test_sinkhole_ring_design.gd:116 test_stone_below_wood_above

## tests/test_skeleton_miners.gd (429 lines) — The skeleton miners of Lampwick Drift and Old Pell's Diggings (Nov 20): Tunnel Rat, Lost Miner, the Foreman.
- tests/test_skeleton_miners.gd:11 _setup
- tests/test_skeleton_miners.gd:40 _teardown
- tests/test_skeleton_miners.gd:44 _spawn
- tests/test_skeleton_miners.gd:51 test_miners_have_skeletons_and_their_looks
- tests/test_skeleton_miners.gd:75 test_bones_rise_when_you_come_near
- tests/test_skeleton_miners.gd:97 test_hit_pile_gets_up
- tests/test_skeleton_miners.gd:108 test_miner_numbers
- tests/test_skeleton_miners.gd:126 test_no_crystal_miners
- tests/test_skeleton_miners.gd:134 test_falls_apart_then_stone
- tests/test_skeleton_miners.gd:165 test_foreman_spin_rests
- tests/test_skeleton_miners.gd:184 test_prop_warden_picks_his_moves
- tests/test_skeleton_miners.gd:201 test_prop_warden_raises_his_shield
- tests/test_skeleton_miners.gd:238 test_lost_miner_only_leaps
- tests/test_skeleton_miners.gd:251 test_piles_lie_every_way_and_the_foreman_smashes_stone
- tests/test_skeleton_miners.gd:267 test_stone_corpses_dont_block_and_lose_their_stars
- tests/test_skeleton_miners.gd:283 test_pick_glint_comes_before_the_blow
- tests/test_skeleton_miners.gd:295 test_foreman_whirl_chases_and_lost_miners_leap
- tests/test_skeleton_miners.gd:323 test_the_spark_sits_on_the_tool_points
- tests/test_skeleton_miners.gd:338 test_every_creature_holds_its_tool
- tests/test_skeleton_miners.gd:372 test_no_raising_in_mossprop
- tests/test_skeleton_miners.gd:388 test_prop_warden_raises_fallen_miners

## tests/test_skills_window.gd (42 lines) — F576 (owner, Nov 21): the K window opens on Perks; the Skills tab shows less. F1165: picture cards that open.
- tests/test_skills_window.gd:5 test_perks_first_and_one_line_stars

## tests/test_small_root_trees.gd (104 lines) — F1143 (owner, Dec 4): small Root Trees (about half size) in some other caves (not in dungeon halls: there they
- tests/test_small_root_trees.gd:10 _maker
- tests/test_small_root_trees.gd:19 _small
- tests/test_small_root_trees.gd:23 test_small_root_trees_grow_in_some_caves
- tests/test_small_root_trees.gd:39 test_small_root_trees_keep_out_of_built_things
- tests/test_small_root_trees.gd:59 test_small_root_trees_stand_on_the_floor
- tests/test_small_root_trees.gd:79 test_small_root_trees_give_half_the_wood

## tests/test_smeltery_design.gd (92 lines) — Ruin 10, the Smeltery Terraces (owner, Nov 24, F845): a design-stage blueprint (not in IDS yet, its 3D page fi
- tests/test_smeltery_design.gd:12 test_smeltery_is_sound
- tests/test_smeltery_design.gd:45 test_smeltery_walk_through
- tests/test_smeltery_design.gd:74 _flight_at
- tests/test_smeltery_design.gd:80 test_brackets_keep_off_windows

## tests/test_soot_moth.gd (135 lines) — The Soot Moth (F1305, owner Dec 8): a dwarf-sized moth of the last dungeons (Ember Deep first). It flutters ro
- tests/test_soot_moth.gd:7 test_it_flies_and_dives_like_a_bat
- tests/test_soot_moth.gd:21 test_one_touch_sets_you_on_fire
- tests/test_soot_moth.gd:33 test_the_model_flies_and_folds_its_wings_to_dive
- tests/test_soot_moth.gd:67 test_in_a_dive_its_eyes_go_red_antennae_bend_and_claws_reach_out
- tests/test_soot_moth.gd:95 test_it_flutters_in_zig_zags_like_a_moth
- tests/test_soot_moth.gd:110 test_it_bursts_into_ash
- tests/test_soot_moth.gd:129 test_moths_live_in_ember_deep

## tests/test_sound_settings.gd (171 lines) — The volume slider and Mute switch on the pause screen (feedback F15).
- tests/test_sound_settings.gd:7 test_mute_and_volume_change_the_sound_and_are_remembered
- tests/test_sound_settings.gd:28 test_mouse_speed_is_remembered
- tests/test_sound_settings.gd:42 test_camera_shake_is_remembered
- tests/test_sound_settings.gd:56 test_effects_and_voice_volume_are_remembered
- tests/test_sound_settings.gd:84 test_comfort_settings_are_remembered
- tests/test_sound_settings.gd:109 test_changed_keys_are_saved_and_reset
- tests/test_sound_settings.gd:138 test_subtitles_and_interface_size

## tests/test_spiral_stairs.gd (317 lines) — F780 / F781 (owner, Nov 22, night): spiral stairs snap on top of each other into a tall stair tower, and the
- tests/test_spiral_stairs.gd:12 Probe
- tests/test_spiral_stairs.gd:80 _ground
- tests/test_spiral_stairs.gd:94 _piece
- tests/test_spiral_stairs.gd:105 _round
- tests/test_spiral_stairs.gd:113 _walk_one
- tests/test_spiral_stairs.gd:131 _bumps
- tests/test_spiral_stairs.gd:143 test_climbing_is_smooth
- tests/test_spiral_stairs.gd:159 test_camera_stays_calm_on_the_climb
- tests/test_spiral_stairs.gd:183 _drive
- tests/test_spiral_stairs.gd:203 test_spiral_snaps_onto_a_spiral_and_beside_a_floor
- tests/test_spiral_stairs.gd:235 test_spiral_tower_builds_and_climbs

## tests/test_stacked_stairs.gd (83 lines) — F838 (owner, Nov 24): where a storey is taller than one stair (2 m), the blueprints (and so the ruins and towe
- tests/test_stacked_stairs.gd:9 test_no_landing_between_stacked_stairs
- tests/test_stacked_stairs.gd:26 _storey_floor_between
- tests/test_stacked_stairs.gd:33 test_stacked_stairs_are_closed_at_both_sides
- tests/test_stacked_stairs.gd:76 _local
- tests/test_stacked_stairs.gd:81 _closed

## tests/test_stairs_camera.gd (87 lines) — F816 (owner, Nov 23: "climbing the stairs, the camera moves/flickers a little now and then"): the real dwarf, 
- tests/test_stairs_camera.gd:8 _piece
- tests/test_stairs_camera.gd:20 _drive
- tests/test_stairs_camera.gd:42 _count
- tests/test_stairs_camera.gd:52 test_camera_stays_calm_on_built_stairs

## tests/test_stairs_down.gd (152 lines) — F803 (owner, Nov 23: going down the stairs "feels like jumping instead of walking down"): a body like the dwar
- tests/test_stairs_down.gd:10 _piece
- tests/test_stairs_down.gd:19 test_walking_down_the_stairs_keeps_your_feet_on_them
- tests/test_stairs_down.gd:35 test_walking_down_the_corner_stairs_keeps_your_feet_on_them
- tests/test_stairs_down.gd:76 _walk_down
- tests/test_stairs_down.gd:109 test_stairs_snap_flush_on_stairs
- tests/test_stairs_down.gd:120 test_two_flights_straight_on_walk_smoothly

## tests/test_stairs_free_block.gd (98 lines) — F811 (owner, Nov 23: "every staircase needs a whole free block after it"): past the foot and the top of every
- tests/test_stairs_free_block.gd:12 test_every_flight_has_a_free_block_at_both_ends
- tests/test_stairs_free_block.gd:54 block_ends
- tests/test_stairs_free_block.gd:67 _goes_straight_on
- tests/test_stairs_free_block.gd:74 _blocked

## tests/test_start.gd (149 lines) — The new start (feedback F10, F11, F12): a small sealed room, a soft wall, a tunnel to the
- tests/test_start.gd:6 test_every_cave_gets_a_start_room
- tests/test_start.gd:21 test_room_is_sealed_by_a_soft_dirt_wall
- tests/test_start.gd:50 test_start_room_has_roots_mushrooms_and_a_glow_behind_the_wall
- tests/test_start.gd:73 test_reachable_crystals_in_every_big_cavern
- tests/test_start.gd:89 test_first_tools_by_hand_from_the_room
- tests/test_start.gd:103 test_waking_with_nothing_and_the_lantern_rules

## tests/test_storage.gd (429 lines) — Chests, graves and dying.
- tests/test_storage.gd:10 _setup
- tests/test_storage.gd:31 _teardown
- tests/test_storage.gd:35 test_inventory_any_size
- tests/test_storage.gd:44 test_full_bag_keeps_special_stacks_in_the_chest
- tests/test_storage.gd:60 test_spilled_slot_keeps_its_data
- tests/test_storage.gd:74 test_chest_place_fill_and_empty
- tests/test_storage.gd:96 test_drag_to_a_chosen_slot
- tests/test_storage.gd:125 test_crafting_takes_from_nearby_chests
- tests/test_storage.gd:157 test_store_same
- tests/test_storage.gd:178 test_too_far_from_chest
- tests/test_storage.gd:186 test_builder_chest_only_takes_building_stuff
- tests/test_storage.gd:193 test_dying_makes_a_grave_and_keeps_tools
- tests/test_storage.gd:213 test_empty_grave_crumbles
- tests/test_storage.gd:228 test_box_menu_closes_when_emptied
- tests/test_storage.gd:251 test_drag_in_the_chest_menu
- tests/test_storage.gd:282 _mouse
- tests/test_storage.gd:293 _move
- tests/test_storage.gd:305 test_chest_lid_swings_open_and_shut
- tests/test_storage.gd:351 test_dev_item_menu_tabs
- tests/test_storage.gd:372 test_dev_item_menu_gives_items
- tests/test_storage.gd:413 test_a_failed_move_keeps_gear_worn

## tests/test_studded_armour.gd (44 lines) — F736 (owner Dec 10): the Studded set, medium armour between the leather clothes and the copper plate.
- tests/test_studded_armour.gd:9 test_studded_sits_between_leather_and_copper
- tests/test_studded_armour.gd:25 test_studded_recipes_need_copper
- tests/test_studded_armour.gd:36 test_studded_has_a_worn_model

## tests/test_test_worlds_not_saved.gd (14 lines) — Owner, Nov 21: the menu's dev Dungeon and Ruin test worlds are never saved (no test saves to delete).
- tests/test_test_worlds_not_saved.gd:5 test_dev_test_worlds_never_save

## tests/test_tower_rebuild_play.gd (151 lines) — The owner's tower-rebuild play (Nov 21, F557-F581): the Rebuilding Chest, its menu, the blue plan, the speed.
- tests/test_tower_rebuild_play.gd:8 _setup
- tests/test_tower_rebuild_play.gd:28 _tower
- tests/test_tower_rebuild_play.gd:42 _hold
- tests/test_tower_rebuild_play.gd:55 test_rebuilds_itself_no_hammer_no_blue_plan

## tests/test_ui_kit.gd (100 lines) — The "dwarf workshop" menus (owner F187): the kit pieces, and the fewer-clicks bag actions.
- tests/test_ui_kit.gd:5 test_every_piece_has_a_style
- tests/test_ui_kit.gd:20 test_runes_burn_only_into_empty_space
- tests/test_ui_kit.gd:48 test_right_click_splits_a_stack_in_half
- tests/test_ui_kit.gd:58 test_shift_click_moves_between_hotbar_and_bag
- tests/test_ui_kit.gd:76 test_blueprint_preview_builds_the_pieces
- tests/test_ui_kit.gd:95 test_heading_font_is_the_clean_bold_file

## tests/test_upgrades.gd (68 lines) — Gear upgrades +1 to +3 (building polish spec §4).
- tests/test_upgrades.gd:5 test_rules
- tests/test_upgrades.gd:24 test_upgrading_at_a_station
- tests/test_upgrades.gd:51 test_upgraded_armor_and_weapons_are_stronger
- tests/test_upgrades.gd:62 test_upgrade_level_is_saved

## tests/test_visuals.gd (256 lines) — The look of the game: shared materials, the rigged dwarf, tools, fire, rock chips, textures.
- tests/test_visuals.gd:5 test_look_materials_are_shared_and_textured
- tests/test_visuals.gd:16 test_terrain_textures_have_one_slice_per_material
- tests/test_visuals.gd:23 test_rigged_dwarf_builds_and_animates
- tests/test_visuals.gd:47 test_sword_swings_the_ual_combo_slowly
- tests/test_visuals.gd:68 test_tools_sit_right_in_the_hands
- tests/test_visuals.gd:96 test_dwarf_is_short_and_wide
- tests/test_visuals.gd:124 test_tool_models_cover_every_tool
- tests/test_visuals.gd:138 test_fire_and_chips_make_particles
- tests/test_visuals.gd:151 test_armor_and_wear_show_on_the_dwarf
- tests/test_visuals.gd:169 test_monsters_have_moving_parts
- tests/test_visuals.gd:189 test_first_three_creatures
- tests/test_visuals.gd:213 test_forged_creatures

## tests/test_vitals.gd (281 lines)
- tests/test_vitals.gd:4 _minutes
- tests/test_vitals.gd:9 test_hunger_takes_about_40_minutes
- tests/test_vitals.gd:18 test_never_dies_from_hunger
- tests/test_vitals.gd:26 test_resting_halves_drain
- tests/test_vitals.gd:35 test_worse_meter_counts
- tests/test_vitals.gd:43 test_health_regen_waits_after_damage
- tests/test_vitals.gd:52 test_heals_one_health_every_five_seconds
- tests/test_vitals.gd:62 test_no_healing_in_the_dark
- tests/test_vitals.gd:73 test_stamina_costs_more_in_the_dark
- tests/test_vitals.gd:82 test_stamina_spend_and_regen
- tests/test_vitals.gd:93 test_running_dry_makes_you_exhausted
- tests/test_vitals.gd:109 test_a_parry_costs_stamina
- tests/test_vitals.gd:117 test_buff_food_raises_max_health
- tests/test_vitals.gd:124 test_same_dish_refreshes_not_stacks
- tests/test_vitals.gd:133 test_two_foods_and_one_drink
- tests/test_vitals.gd:151 test_food_speeds_up_healing_to_the_cap
- tests/test_vitals.gd:165 test_buffs_run_out_and_clear_on_death
- tests/test_vitals.gd:178 test_raw_meat_can_upset_belly
- tests/test_vitals.gd:188 test_not_food_is_refused
- tests/test_vitals.gd:193 test_damage_reduction_food
- tests/test_vitals.gd:200 test_network_roundtrip
- tests/test_vitals.gd:210 test_meat_guards_and_bullet_lines
- tests/test_vitals.gd:222 test_second_wind
- tests/test_vitals.gd:236 test_god_mode_cannot_be_hurt_and_monsters_ignore_you
- tests/test_vitals.gd:253 test_hunger_and_thirst_dials_show_painted_pictures
- tests/test_vitals.gd:261 test_dial_liquid_always_draws
- tests/test_vitals.gd:276 test_exhausted_walks_slower

## tests/test_walk_through.gd (95 lines) — F783 (owner, Nov 23: "both doors opening towards the towers are blocked by railings", "the spiral staircase is
- tests/test_walk_through.gd:20 _edge_blocker
- tests/test_walk_through.gd:28 test_stairs_ways_in_and_out_are_open
- tests/test_walk_through.gd:50 _door_blocker
- tests/test_walk_through.gd:71 test_doors_have_room_on_both_sides
- tests/test_walk_through.gd:84 test_the_door_check_finds_the_old_twin_gate_railing

## tests/test_walking.gd (188 lines) — Can a dwarf walk on what you build? (owner's test list, Nov 15)
- tests/test_walking.gd:8 Walker
- tests/test_walking.gd:89 _piece
- tests/test_walking.gd:98 test_dwarf_walks_on_buildings

## tests/test_wall_gaps.gd (140 lines) — F833 🔁 (F165, owner Nov 24): a wall, window or doorway standing on another one with no floor between them left
- tests/test_wall_gaps.gd:6 _structure_of
- tests/test_wall_gaps.gd:16 _open_slits
- tests/test_wall_gaps.gd:44 test_prow_hall_stacked_walls_leave_no_slit
- tests/test_wall_gaps.gd:56 test_no_blueprint_leaves_a_slit_between_stacked_walls
- tests/test_wall_gaps.gd:62 test_player_stacked_walls_wood_and_stone
- tests/test_wall_gaps.gd:86 test_gap_beam_node
- tests/test_wall_gaps.gd:110 test_side_by_side_walls_get_a_seam

## tests/test_waterskin_fill.gd (52 lines) — F401 (owner, Nov 20): an empty waterskin fills with pool water at a pool or a waterfall's pool, nowhere else.
- tests/test_waterskin_fill.gd:9 _setup
- tests/test_waterskin_fill.gd:31 _held
- tests/test_waterskin_fill.gd:35 test_fills_only_at_water
- tests/test_waterskin_fill.gd:48 test_fills_standing_in_the_pool

## tests/test_welcome_pieces.gd (34 lines) — F347: a big, well-dug world reaches a joining friend in pieces Steam accepts (each under 512 KB), whole and un
- tests/test_welcome_pieces.gd:5 test_big_world_arrives_whole

## tests/test_wood_and_plants.gd (142 lines) — Owner play notes Nov 21: pickaxe on wood (F550), wood sounds (F558), no 45-min message (F552), more fiber (F57
- tests/test_wood_and_plants.gd:11 _setup
- tests/test_wood_and_plants.gd:48 _teardown
- tests/test_wood_and_plants.gd:51 _first_spot
- tests/test_wood_and_plants.gd:59 test_pickaxe_on_wood_takes_half_as_long
- tests/test_wood_and_plants.gd:79 test_used_up_tree_says_nothing
- tests/test_wood_and_plants.gd:103 test_more_fiber
- tests/test_wood_and_plants.gd:111 test_vines_pick_with_e
- tests/test_wood_and_plants.gd:121 test_a_cracking_root_tree_throws_small_chips_from_outside_its_bark

## tests/test_world.gd (78 lines) — Checks that need the real Voxel Tools terrain loaded.
- tests/test_world.gd:5 _make_world
- tests/test_world.gd:17 _wait_ready
- tests/test_world.gd:25 test_world_loads_and_matches_cave_maker
- tests/test_world.gd:36 test_digging_makes_air_and_counts_rock
- tests/test_world.gd:52 test_border_rock_cannot_be_dug
- tests/test_world.gd:65 test_collision_ramp_starts_small_and_grows_to_full_distance
- tests/test_world.gd:73 test_dig_size_survives_the_network_packing

## tests/test_worn_floors.gd (93 lines) — Worn cave floors (owner, Dec 2, F1120: "some caves are still hard to walk through"). Layout 24: on tunnel and 
- tests/test_worn_floors.gd:11 _latest
- tests/test_worn_floors.gd:23 _floor
- tests/test_worn_floors.gd:35 _ledges
- tests/test_worn_floors.gd:66 test_tunnel_floors_are_worn
- tests/test_worn_floors.gd:75 test_walls_stay_rough

## tests/test_zone1_layout20.gd (266 lines) — Cave layout 20 (owner, Nov 28: F969, F971-F974, docs/design/2026-11-28-zone1-shrink-plan.md): a smaller zone 1
- tests/test_zone1_layout20.gd:16 _maker
- tests/test_zone1_layout20.gd:24 _mossy
- tests/test_zone1_layout20.gd:28 test_zone1_size
- tests/test_zone1_layout20.gd:41 test_one_place_per_cave
- tests/test_zone1_layout20.gd:64 test_ruins_each_in_their_own_mossy_cave
- tests/test_zone1_layout20.gd:84 test_all_built_dungeons_placed
- tests/test_zone1_layout20.gd:106 test_all_12_dungeons_and_every_ruin
- tests/test_zone1_layout20.gd:124 test_no_sealed_shrines_in_mossy
- tests/test_zone1_layout20.gd:139 test_every_place_reachable_from_the_start
- tests/test_zone1_layout20.gd:165 _reach
- tests/test_zone1_layout20.gd:253 test_door_frames_cover_their_holes

## tests/test_zone1_only.gd (30 lines) — F1152 (owner, Dec 5: "zone 2 should not exist yet"; dying could wake you in it): from layout 27 a new world ha
- tests/test_zone1_only.gd:6 test_new_worlds_have_no_jungle
- tests/test_zone1_only.gd:25 test_old_worlds_keep_their_jungle

## tools/art/bake_prop_textures.py (76 lines) — Bakes the "detail" textures for props, monsters and the dwarf (src/art/prop.gdshader).
- tools/art/bake_prop_textures.py:38 bake
- tools/art/bake_prop_textures.py:59 main

## tools/art/bake_terrain_looks.py (216 lines) — Gives every cave material 4 different looks (owner F213: "many paintings, not one").
- tools/art/bake_terrain_looks.py:41 spans
- tools/art/bake_terrain_looks.py:54 cut
- tools/art/bake_terrain_looks.py:68 seamless
- tools/art/bake_terrain_looks.py:77 blur_wrap
- tools/art/bake_terrain_looks.py:86 normal_from
- tools/art/bake_terrain_looks.py:100 painted_looks
- tools/art/bake_terrain_looks.py:113 mirrored_looks
- tools/art/bake_terrain_looks.py:130 metal_mask
- tools/art/bake_terrain_looks.py:146 seamless_ore
- tools/art/bake_terrain_looks.py:159 ore_looks
- tools/art/bake_terrain_looks.py:178 main

## tools/art/bake_terrain_textures.py (166 lines) — Bakes the dig-anywhere rock textures from CC0 photo textures (ambientCG).
- tools/art/bake_terrain_textures.py:50 fetch
- tools/art/bake_terrain_textures.py:63 load
- tools/art/bake_terrain_textures.py:70 kuwahara
- tools/art/bake_terrain_textures.py:93 tint
- tools/art/bake_terrain_textures.py:100 glow_mask
- tools/art/bake_terrain_textures.py:114 bake_layer
- tools/art/bake_terrain_textures.py:142 main

## tools/art/cut_armor_tiles.py (50 lines) — Cuts an armor set's hand-painted ChatGPT sheet into 4 tiles that repeat without a seam (Claude, Nov 18, 2026).
- tools/art/cut_armor_tiles.py:24 seamless
- tools/art/cut_armor_tiles.py:34 main

## tools/art/cut_bronze_armour_icons.py (27 lines) — Cut the ChatGPT bronze armour sheet (2 x 2: helm, mail / greaves, boots) into the 4 bronze icons (F697 step 7)

## tools/art/cut_bronze_textures.py (71 lines) — Cut the painted bronze texture sheet into kit textures (F697 step 7: bronze gets its own look).
- tools/art/cut_bronze_textures.py:25 wrap_x
- tools/art/cut_bronze_textures.py:34 wrap_xy
- tools/art/cut_bronze_textures.py:42 calm
- tools/art/cut_bronze_textures.py:51 save
- tools/art/cut_bronze_textures.py:56 main

## tools/art/cut_copper_scrap_icon.py (40 lines) — Cut the ChatGPT copper scrap sheet (2 x 2: four ideas for the same item) into Copper Scrap's icon (F1063, Dec 
- tools/art/cut_copper_scrap_icon.py:21 cut

## tools/art/cut_homing_stone_icon.py (40 lines) — Cut the ChatGPT Homing Stone sheet (2 x 2: four ideas for the same item) into the Homing Stone's icon (F1132, 
- tools/art/cut_homing_stone_icon.py:21 cut

## tools/art/cut_hud_vitals.py (19 lines) — Cut the ChatGPT hunger/thirst sheet (3 x 2: food ideas on top, water ideas below) into 128 px pictures (F638).

## tools/art/cut_kingdom_sheets.py (184 lines) — Cut the Kingdom Door's ChatGPT sheets (F1129, Dec 2) into the pictures the Blender build uses.
- tools/art/cut_kingdom_sheets.py:20 items
- tools/art/cut_kingdom_sheets.py:44 norm
- tools/art/cut_kingdom_sheets.py:49 normal_map
- tools/art/cut_kingdom_sheets.py:56 save
- tools/art/cut_kingdom_sheets.py:69 gold
- tools/art/cut_kingdom_sheets.py:75 knots
- tools/art/cut_kingdom_sheets.py:90 stones
- tools/art/cut_kingdom_sheets.py:112 face
- tools/art/cut_kingdom_sheets.py:142 king_views

## tools/art/cut_perk_icons.py (53 lines) — Cut a ChatGPT perk sheet (4 x 3 grid of stone tiles) into one 128 px picture per perk.
- tools/art/cut_perk_icons.py:16 tile_box
- tools/art/cut_perk_icons.py:28 main

## tools/art/iron_king_page/prep_page.py (90 lines) — Turn the Iron King's recorded moves into the 3D moves page's files (see README.md).
- tools/art/iron_king_page/prep_page.py:21 mark
- tools/art/iron_king_page/prep_page.py:57 re

## tools/art/kings_guard_page/prep_anim.py (21 lines)

## tools/art/kings_guard_page/probe_anim.py (19 lines)

## tools/art/kings_guard_page/web_anim.py (8 lines)

## tools/art/make_bat_hit.py (41 lines) — The sound when a Cave Bat's dive hits YOU (owner, Dec 5, F1160: "getting hit by bats has no good hit sound").
- tools/art/make_bat_hit.py:21 bat_hit
- tools/art/make_bat_hit.py:33 main

## tools/art/make_bronze.py (125 lines) — Bronze paint (F697 step 4): bronze is copper repainted a darker gold-brown, so bronze is playable fast.
- tools/art/make_bronze.py:30 _hsv
- tools/art/make_bronze.py:48 _rgb
- tools/art/make_bronze.py:59 bronze
- tools/art/make_bronze.py:69 copper_weight
- tools/art/make_bronze.py:77 textures
- tools/art/make_bronze.py:86 icons
- tools/art/make_bronze.py:97 tin_paint
- tools/art/make_bronze.py:106 tin

## tools/art/make_bronze_padding.py (32 lines) — Quilted padding under the bronze armour (F697 step 7, hand-built mail/greaves/boots, Nov 26).

## tools/art/make_bronze_plate.py (199 lines) — Bronze pictures for the hand-built bronze plate armour (F914 bronze, Claude, Nov 27, 2026).
- tools/art/make_bronze_plate.py:38 wrap_blur
- tools/art/make_bronze_plate.py:46 normals
- tools/art/make_bronze_plate.py:53 save
- tools/art/make_bronze_plate.py:58 smooth01
- tools/art/make_bronze_plate.py:100 strand_height
- tools/art/make_bronze_plate.py:107 weave
- tools/art/make_bronze_plate.py:124 finish

## tools/art/make_combat_sounds.py (224 lines) — Generates organic medieval combat sounds (no synth tones, no sci-fi).
- tools/art/make_combat_sounds.py:36 lowpass
- tools/art/make_combat_sounds.py:41 bandpass
- tools/art/make_combat_sounds.py:46 fade
- tools/art/make_combat_sounds.py:53 adsr
- tools/art/make_combat_sounds.py:66 rasp
- tools/art/make_combat_sounds.py:75 hit
- tools/art/make_combat_sounds.py:90 hit_heavy
- tools/art/make_combat_sounds.py:108 parry
- tools/art/make_combat_sounds.py:137 swing
- tools/art/make_combat_sounds.py:151 clink
- tools/art/make_combat_sounds.py:177 block
- tools/art/make_combat_sounds.py:201 write
- tools/art/make_combat_sounds.py:213 main

## tools/art/make_copper_scrap_icon.py (69 lines) — (OLD, replaced Dec 2 by cut_copper_scrap_icon.py: F1063) Copper Scrap's item icon (F985, Nov 30): the item's o

## tools/art/make_creature_sounds.py (215 lines) — Makes the creature sounds, and swaps out the menu-ish sounds, using REAL recordings only.
- tools/art/make_creature_sounds.py:40 load
- tools/art/make_creature_sounds.py:47 rpg
- tools/art/make_creature_sounds.py:51 ours
- tools/art/make_creature_sounds.py:55 speed
- tools/art/make_creature_sounds.py:61 trim
- tools/art/make_creature_sounds.py:66 mix
- tools/art/make_creature_sounds.py:76 lowpass
- tools/art/make_creature_sounds.py:81 fade
- tools/art/make_creature_sounds.py:88 rasp
- tools/art/make_creature_sounds.py:97 bat_screech
- tools/art/make_creature_sounds.py:105 bat_flap
- tools/art/make_creature_sounds.py:111 snail_slam
- tools/art/make_creature_sounds.py:117 shell_clunk
- tools/art/make_creature_sounds.py:122 shell_clank
- tools/art/make_creature_sounds.py:128 beetle_hiss
- tools/art/make_creature_sounds.py:141 beetle_rumble
- tools/art/make_creature_sounds.py:159 open_
- tools/art/make_creature_sounds.py:163 close
- tools/art/make_creature_sounds.py:167 pickup
- tools/art/make_creature_sounds.py:172 refill
- tools/art/make_creature_sounds.py:177 death
- tools/art/make_creature_sounds.py:192 write
- tools/art/make_creature_sounds.py:202 main

## tools/art/make_death_sounds.py (96 lines) — Each creature's own last sound (owner, Nov 25: "fix the enemy dying, it doesn't match anyone": beetles, spider
- tools/art/make_death_sounds.py:23 sink
- tools/art/make_death_sounds.py:31 beetle_death
- tools/art/make_death_sounds.py:40 spider_death
- tools/art/make_death_sounds.py:55 bones_death
- tools/art/make_death_sounds.py:70 ghost_death
- tools/art/make_death_sounds.py:86 main

## tools/art/make_ghost_hit.py (39 lines) — The sound of a weapon hitting a ghost (owner, Nov 25, F874: "it sounds like a bell, or a spear").
- tools/art/make_ghost_hit.py:20 ghost_hit
- tools/art/make_ghost_hit.py:31 main

## tools/art/make_golem_cracks.py (102 lines) — F1311: the Forge Golem's slam cracks, drawn once like his 3D page does (journey/3d/forge_golem, CR[]):
- tools/art/make_golem_cracks.py:12 segments
- tools/art/make_golem_cracks.py:36 lines
- tools/art/make_golem_cracks.py:45 fade_edge
- tools/art/make_golem_cracks.py:56 make

## tools/art/make_hammered_copper.py (83 lines) — Hammered copper picture for the hand-built copper armour (F914, Claude, Nov 26, 2026).
- tools/art/make_hammered_copper.py:49 wrap_blur

## tools/art/make_hurt_sound.py (47 lines) — The dwarf's hurt sound (F551, owner Nov 21: "I hate the sound when you take damage"). Old-world only: a heavy
- tools/art/make_hurt_sound.py:24 main

## tools/art/make_iron_plate.py (231 lines) — Iron pictures for the Iron King's hand-built plate armour (F981 step 2, Claude, Nov 28, 2026).
- tools/art/make_iron_plate.py:19 tile_noise
- tools/art/make_iron_plate.py:94 soft_noise
- tools/art/make_iron_plate.py:106 mask
- tools/art/make_iron_plate.py:112 wool
- tools/art/make_iron_plate.py:120 zigzag
- tools/art/make_iron_plate.py:129 cloth_picture

## tools/art/make_keeper_pickaxe_icon.py (17 lines) — The Keeper's Pickaxe icon (F988): the painted Copper Pickaxe icon with the painted Heartstone icon set into it

## tools/art/make_king_mail.py (81 lines) — Paints the Iron King's chainmail skirt picture (F981 round 9, Nov 29).

## tools/art/make_kings_guard_tex.py (159 lines) — Pictures for the King's Guard (F985, Claude, Nov 29, 2026): the Iron King's own pictures, aged thousands of ye
- tools/art/make_kings_guard_tex.py:29 noise
- tools/art/make_kings_guard_tex.py:45 load
- tools/art/make_kings_guard_tex.py:49 save
- tools/art/make_kings_guard_tex.py:57 ramp

## tools/art/make_kings_page_icon.py (78 lines) — The King's Page icon (F1358, owner Dec 11: "the King's Journal pages in the chest look just like a recipe").
- tools/art/make_kings_page_icon.py:14 crown
- tools/art/make_kings_page_icon.py:23 handwriting
- tools/art/make_kings_page_icon.py:43 torn_left
- tools/art/make_kings_page_icon.py:57 royal_seal

## tools/art/make_moss_tea_icon.py (20 lines) — Moss Tea waterskin icon (F1179): the clean waterskin picture with its blue water turned into warm mossy tea.

## tools/art/make_moth_sounds.py (70 lines) — The Soot Moth's own sounds (F1305, owner Dec 8): a soft wing flutter, and the warning before it dives.
- tools/art/make_moth_sounds.py:22 moth_flap
- tools/art/make_moth_sounds.py:30 moth_warn
- tools/art/make_moth_sounds.py:49 moth_death
- tools/art/make_moth_sounds.py:57 main

## tools/art/make_nov25_sounds.py (102 lines) — Four sounds from the owner's Nov 25 play notes, from REAL recordings only (owner's sound rule), all CC0 from
- tools/art/make_nov25_sounds.py:28 fs
- tools/art/make_nov25_sounds.py:34 fade_in
- tools/art/make_nov25_sounds.py:41 glide
- tools/art/make_nov25_sounds.py:49 norm
- tools/art/make_nov25_sounds.py:53 hit_blunt
- tools/art/make_nov25_sounds.py:63 bat_death
- tools/art/make_nov25_sounds.py:70 snail_death
- tools/art/make_nov25_sounds.py:78 refill
- tools/art/make_nov25_sounds.py:89 main

## tools/art/make_page_icons.py (80 lines) — Recipe page icons (owner, Nov 19: "pages should look different"): one page kind per thing it teaches.
- tools/art/make_page_icons.py:20 norm
- tools/art/make_page_icons.py:36 tint
- tools/art/make_page_icons.py:43 ink_sketch
- tools/art/make_page_icons.py:55 seal
- tools/art/make_page_icons.py:69 sketched_page

## tools/art/make_place_icons.py (96 lines) — The place symbols (F970, owner Nov 29): one small chunky picture per kind of place, used on the fork signposts
- tools/art/make_place_icons.py:19 wob
- tools/art/make_place_icons.py:24 blob
- tools/art/make_place_icons.py:30 ruin
- tools/art/make_place_icons.py:38 dungeon
- tools/art/make_place_icons.py:49 shrine
- tools/art/make_place_icons.py:58 great_hall
- tools/art/make_place_icons.py:68 bed
- tools/art/make_place_icons.py:80 main

## tools/art/make_scroll_icons.py (19 lines) — Dungeon recipe scroll icons (F1180, owner Dec 7: "sketch of its item"): every recipe scroll shows a brown ink 

## tools/asset_forge/batch3d.py (85 lines) — Turn the icon sheets into 3D models, many at once (free, TripoSR on this PC).
- tools/asset_forge/batch3d.py:31 tool_height
- tools/asset_forge/batch3d.py:46 main

## tools/asset_forge/blender_cleanup.py (343 lines) — Blender cleanup for AI-made 3D models ("asset forge", step 4).
- tools/asset_forge/blender_cleanup.py:24 parse_args
- tools/asset_forge/blender_cleanup.py:46 load
- tools/asset_forge/blender_cleanup.py:61 join
- tools/asset_forge/blender_cleanup.py:79 drop_crumbs
- tools/asset_forge/blender_cleanup.py:112 _bounds
- tools/asset_forge/blender_cleanup.py:119 auto_level
- tools/asset_forge/blender_cleanup.py:137 place
- tools/asset_forge/blender_cleanup.py:156 tri_count
- tools/asset_forge/blender_cleanup.py:160 decimate
- tools/asset_forge/blender_cleanup.py:172 grade
- tools/asset_forge/blender_cleanup.py:180 fix_corner_colors
- tools/asset_forge/blender_cleanup.py:192 fix_textures
- tools/asset_forge/blender_cleanup.py:231 ensure_material
- tools/asset_forge/blender_cleanup.py:287 preview
- tools/asset_forge/blender_cleanup.py:321 main

## tools/asset_forge/bronze_tryon.py (105 lines) — Bronze try-on (F697, Nov 26): the dwarf body wearing the bronze set, for the 3D page (not the worn set in the 
- tools/asset_forge/bronze_tryon.py:20 bbox
- tools/asset_forge/bronze_tryon.py:25 fit
- tools/asset_forge/bronze_tryon.py:37 load
- tools/asset_forge/bronze_tryon.py:48 split_lr
- tools/asset_forge/bronze_tryon.py:69 wear

## tools/asset_forge/build_creatures.py (83 lines) — Builds every hand-made creature (by Claude 3).
- tools/asset_forge/build_creatures.py:40 blender
- tools/asset_forge/build_creatures.py:47 main

## tools/asset_forge/build_hand.py (55 lines) — Build hand-made models and keep the journey copies.
- tools/asset_forge/build_hand.py:23 blender
- tools/asset_forge/build_hand.py:30 folder_of
- tools/asset_forge/build_hand.py:35 main

## tools/asset_forge/builds/_parts.py (114 lines) — Bigger shared parts built from the kit (chests, furnace domes, fire pits, chains).
- tools/asset_forge/builds/_parts.py:8 chest
- tools/asset_forge/builds/_parts.py:38 chain
- tools/asset_forge/builds/_parts.py:53 coals
- tools/asset_forge/builds/_parts.py:63 dome
- tools/asset_forge/builds/_parts.py:85 chimney
- tools/asset_forge/builds/_parts.py:93 fire_pit
- tools/asset_forge/builds/_parts.py:108 log_pile

## tools/asset_forge/builds/ability_props.py (85 lines) — Ability props (owner, Nov 27, F917): the Healing Brew flask you throw and the Clan Banner you plant.
- tools/asset_forge/builds/ability_props.py:20 brew_flask
- tools/asset_forge/builds/ability_props.py:32 clan_banner

## tools/asset_forge/builds/anvil.py (53 lines) — Anvil (folder: stations): a forged iron anvil (stepped feet, tapered waist, heel, hardy hole, a horn that grow

## tools/asset_forge/builds/armoury_bench.py (105 lines) — Armoury Bench (folder: stations, F894): a sturdy plank bench in the workbench style. On its left end an armour
- tools/asset_forge/builds/armoury_bench.py:90 on_face

## tools/asset_forge/builds/barrel_box.py (58 lines) — Loot barrel (folder: stations): the building kit's barrel (build_pieces.py barrel(), F61), but open-topped wit
- tools/asset_forge/builds/barrel_box.py:20 G

## tools/asset_forge/builds/bed.py (65 lines) — Bed (folder: stations): a plank bed with rounded posts and one plain, slightly lumpy straw-and-linen mattress.

## tools/asset_forge/builds/bellows.py (29 lines) — Bellows (folder: stations): leather forge bellows between two wooden boards, iron nozzle and handles, on a sma

## tools/asset_forge/builds/brick_spire_roof.py (185 lines) — Hearthbrick spire roof (owner, Nov 25, F895: the pointed brick roof on Brickcrown Keep's 6-sided left tower).
- tools/asset_forge/builds/brick_spire_roof.py:33 facet

## tools/asset_forge/builds/brick_wall_aged.py (241 lines) — Old brick walls for the brick dungeons (owner, Dec 8, F1269: "Brick dungeons need more variety: the walls all 
- tools/asset_forge/builds/brick_wall_aged.py:37 since
- tools/asset_forge/builds/brick_wall_aged.py:41 tag
- tools/asset_forge/builds/brick_wall_aged.py:51 arch_top
- tools/asset_forge/builds/brick_wall_aged.py:55 dark_back
- tools/asset_forge/builds/brick_wall_aged.py:68 bar
- tools/asset_forge/builds/brick_wall_aged.py:74 grille
- tools/asset_forge/builds/brick_wall_aged.py:92 barred
- tools/asset_forge/builds/brick_wall_aged.py:104 line_at
- tools/asset_forge/builds/brick_wall_aged.py:113 moss_m
- tools/asset_forge/builds/brick_wall_aged.py:117 mossy
- tools/asset_forge/builds/brick_wall_aged.py:148 cushion
- tools/asset_forge/builds/brick_wall_aged.py:161 strip
- tools/asset_forge/builds/brick_wall_aged.py:167 joints
- tools/asset_forge/builds/brick_wall_aged.py:191 paint_moss

## tools/asset_forge/builds/bronze_armour_trellis.py (95 lines) — F697 step 7 (owner, Nov 26): the bronze helm is made the healing-fountain way, NOT hand-built:
- tools/asset_forge/builds/bronze_armour_trellis.py:32 load
- tools/asset_forge/builds/bronze_armour_trellis.py:50 metal_look
- tools/asset_forge/builds/bronze_armour_trellis.py:56 tidy

## tools/asset_forge/builds/build_pieces.py (750 lines) — Building pieces (folder: build), hand-built from the kit, in every material family.
- tools/asset_forge/builds/build_pieces.py:40 G
- tools/asset_forge/builds/build_pieces.py:44 GS
- tools/asset_forge/builds/build_pieces.py:48 tm
- tools/asset_forge/builds/build_pieces.py:52 gbox
- tools/asset_forge/builds/build_pieces.py:58 gcyl
- tools/asset_forge/builds/build_pieces.py:63 gmesh
- tools/asset_forge/builds/build_pieces.py:67 gprism_x
- tools/asset_forge/builds/build_pieces.py:78 gprism_y
- tools/asset_forge/builds/build_pieces.py:88 gprism_z
- tools/asset_forge/builds/build_pieces.py:100 wall_fill
- tools/asset_forge/builds/build_pieces.py:145 floor_fill
- tools/asset_forge/builds/build_pieces.py:172 wall_fill_floor_metal
- tools/asset_forge/builds/build_pieces.py:178 timber
- tools/asset_forge/builds/build_pieces.py:212 wall
- tools/asset_forge/builds/build_pieces.py:249 edge_trim
- tools/asset_forge/builds/build_pieces.py:260 floor
- tools/asset_forge/builds/build_pieces.py:269 foundation
- tools/asset_forge/builds/build_pieces.py:297 roof
- tools/asset_forge/builds/build_pieces.py:316 ridge
- tools/asset_forge/builds/build_pieces.py:330 roof_corner
- tools/asset_forge/builds/build_pieces.py:354 gable
- tools/asset_forge/builds/build_pieces.py:369 pillar
- tools/asset_forge/builds/build_pieces.py:376 column_parts
- tools/asset_forge/builds/build_pieces.py:407 beam
- tools/asset_forge/builds/build_pieces.py:411 brace
- tools/asset_forge/builds/build_pieces.py:419 arch
- tools/asset_forge/builds/build_pieces.py:433 stairs
- tools/asset_forge/builds/build_pieces.py:449 ramp
- tools/asset_forge/builds/build_pieces.py:471 ladder
- tools/asset_forge/builds/build_pieces.py:481 railing
- tools/asset_forge/builds/build_pieces.py:493 door
- tools/asset_forge/builds/build_pieces.py:508 ceiling_panel
- tools/asset_forge/builds/build_pieces.py:514 mine_prop
- tools/asset_forge/builds/build_pieces.py:523 diagonal
- tools/asset_forge/builds/build_pieces.py:539 wood_or
- tools/asset_forge/builds/build_pieces.py:543 table
- tools/asset_forge/builds/build_pieces.py:555 bench
- tools/asset_forge/builds/build_pieces.py:562 chair
- tools/asset_forge/builds/build_pieces.py:573 shelf
- tools/asset_forge/builds/build_pieces.py:585 barrel
- tools/asset_forge/builds/build_pieces.py:610 crate
- tools/asset_forge/builds/build_pieces.py:624 rug
- tools/asset_forge/builds/build_pieces.py:633 banner
- tools/asset_forge/builds/build_pieces.py:662 wall_shield
- tools/asset_forge/builds/build_pieces.py:675 wall_sconce
- tools/asset_forge/builds/build_pieces.py:686 weapon_rack

## tools/asset_forge/builds/campfire.py (16 lines) — Campfire (folder: stations): a ring of stones around a teepee of straight logs and glowing coals; the game pla

## tools/asset_forge/builds/carpenters_vise.py (34 lines) — Carpenter's Vise (folder: stations): a heavy plank bench with a big iron screw vise on its front edge.

## tools/asset_forge/builds/cave_boulders.py (140 lines) — Breakable boulders (owner, Nov 18, 2026: "rocks like in Conan Exiles that you can break to get some stone, mul
- tools/asset_forge/builds/cave_boulders.py:33 chunk
- tools/asset_forge/builds/cave_boulders.py:54 finish
- tools/asset_forge/builds/cave_boulders.py:61 boulder_round
- tools/asset_forge/builds/cave_boulders.py:68 boulder_tall
- tools/asset_forge/builds/cave_boulders.py:77 boulder_slabs
- tools/asset_forge/builds/cave_boulders.py:87 boulder_cluster
- tools/asset_forge/builds/cave_boulders.py:95 boulder_split

## tools/asset_forge/builds/cave_cover.py (514 lines) — Cave ground cover, batch 1 of docs/design/cave-life-plan.md (F188; owner: "I want moss to be fluffy, some gras
- tools/asset_forge/builds/cave_cover.py:47 fix_xf
- tools/asset_forge/builds/cave_cover.py:54 cut_below
- tools/asset_forge/builds/cave_cover.py:64 ribbon
- tools/asset_forge/builds/cave_cover.py:100 self_bake
- tools/asset_forge/builds/cave_cover.py:133 finish
- tools/asset_forge/builds/cave_cover.py:153 moss_paint
- tools/asset_forge/builds/cave_cover.py:157 moss_skin
- tools/asset_forge/builds/cave_cover.py:162 build_moss
- tools/asset_forge/builds/cave_cover.py:182 build_moss_drape
- tools/asset_forge/builds/cave_cover.py:211 build_grass
- tools/asset_forge/builds/cave_cover.py:242 hook_path
- tools/asset_forge/builds/cave_cover.py:255 hairs
- tools/asset_forge/builds/cave_cover.py:272 soil_heaps
- tools/asset_forge/builds/cave_cover.py:287 build_rootlet
- tools/asset_forge/builds/cave_cover.py:336 build_lichen
- tools/asset_forge/builds/cave_cover.py:371 build_fern
- tools/asset_forge/builds/cave_cover.py:423 build_gravel
- tools/asset_forge/builds/cave_cover.py:456 build_tinycaps
- tools/asset_forge/builds/cave_cover.py:487 tint_for_pictures

## tools/asset_forge/builds/cave_dripstone.py (135 lines) — Dripstone for cave ceilings (F232, owner Nov 17, 2026: "something on the walls and the roof besides crystals a
- tools/asset_forge/builds/cave_dripstone.py:37 rock_chunk
- tools/asset_forge/builds/cave_dripstone.py:48 stalactite
- tools/asset_forge/builds/cave_dripstone.py:66 drip_skin
- tools/asset_forge/builds/cave_dripstone.py:73 finish_parts
- tools/asset_forge/builds/cave_dripstone.py:87 build_a
- tools/asset_forge/builds/cave_dripstone.py:100 build_b
- tools/asset_forge/builds/cave_dripstone.py:111 build_d

## tools/asset_forge/builds/cave_hanging.py (161 lines) — Roots hanging from cave ceilings (F232, owner Nov 17, 2026; picture: assets/concepts/cave-decor/hanging_roots_
- tools/asset_forge/builds/cave_hanging.py:32 hang_path
- tools/asset_forge/builds/cave_hanging.py:42 forks
- tools/asset_forge/builds/cave_hanging.py:58 hairs
- tools/asset_forge/builds/cave_hanging.py:73 branch
- tools/asset_forge/builds/cave_hanging.py:105 bark_fn
- tools/asset_forge/builds/cave_hanging.py:114 finish
- tools/asset_forge/builds/cave_hanging.py:124 build_a
- tools/asset_forge/builds/cave_hanging.py:132 build_b
- tools/asset_forge/builds/cave_hanging.py:144 build_c

## tools/asset_forge/builds/cave_mushgrass.py (118 lines) — Mushroom grass (owner, Nov 18, 2026: "a small mushroom grass just in the first cave on most of the surfaces";
- tools/asset_forge/builds/cave_mushgrass.py:36 one
- tools/asset_forge/builds/cave_mushgrass.py:51 tuft
- tools/asset_forge/builds/cave_mushgrass.py:62 ring
- tools/asset_forge/builds/cave_mushgrass.py:72 mushgrass_a
- tools/asset_forge/builds/cave_mushgrass.py:76 mushgrass_b
- tools/asset_forge/builds/cave_mushgrass.py:82 mushgrass_c
- tools/asset_forge/builds/cave_mushgrass.py:86 mushgrass_d
- tools/asset_forge/builds/cave_mushgrass.py:90 mushgrass_e
- tools/asset_forge/builds/cave_mushgrass.py:94 mushgrass_f
- tools/asset_forge/builds/cave_mushgrass.py:106 tuft_far

## tools/asset_forge/builds/cave_plants.py (589 lines) — Cave plants and crystals, hand-built, sculpted and painted the Rock Beetle way (Claude 2, Nov 16, 2026; owner:
- tools/asset_forge/builds/cave_plants.py:49 grey
- tools/asset_forge/builds/cave_plants.py:53 tube
- tools/asset_forge/builds/cave_plants.py:59 smooth_path
- tools/asset_forge/builds/cave_plants.py:73 lump
- tools/asset_forge/builds/cave_plants.py:80 carve
- tools/asset_forge/builds/cave_plants.py:89 join
- tools/asset_forge/builds/cave_plants.py:103 bite
- tools/asset_forge/builds/cave_plants.py:114 twisted
- tools/asset_forge/builds/cave_plants.py:133 arch_path
- tools/asset_forge/builds/cave_plants.py:146 build_root
- tools/asset_forge/builds/cave_plants.py:248 mushroom
- tools/asset_forge/builds/cave_plants.py:291 build_glowcap
- tools/asset_forge/builds/cave_plants.py:328 prism
- tools/asset_forge/builds/cave_plants.py:379 build_crystal
- tools/asset_forge/builds/cave_plants.py:409 build_giant
- tools/asset_forge/builds/cave_plants.py:486 finish
- tools/asset_forge/builds/cave_plants.py:519 pictures
- tools/asset_forge/builds/cave_plants.py:566 export

## tools/asset_forge/builds/cave_rootpillar.py (207 lines) — Giant root pillars (F189, owner Nov 17, 2026: "huge twisted tree roots running floor to ceiling in some cavern
- tools/asset_forge/builds/cave_rootpillar.py:27 twist_root
- tools/asset_forge/builds/cave_rootpillar.py:45 build_a
- tools/asset_forge/builds/cave_rootpillar.py:58 build_b
- tools/asset_forge/builds/cave_rootpillar.py:75 build_braided
- tools/asset_forge/builds/cave_rootpillar.py:92 tree_bark_fn
- tools/asset_forge/builds/cave_rootpillar.py:107 tree_finish
- tools/asset_forge/builds/cave_rootpillar.py:120 moss_cushions
- tools/asset_forge/builds/cave_rootpillar.py:149 build_trunk
- tools/asset_forge/builds/cave_rootpillar.py:184 build_cage

## tools/asset_forge/builds/chain_warden.py (992 lines) — The Chain Warden's outfit (F1305, Claude, Dec 8, 2026): an undead dwarf forge overseer.
- tools/asset_forge/builds/chain_warden.py:38 log
- tools/asset_forge/builds/chain_warden.py:51 take
- tools/asset_forge/builds/chain_warden.py:77 bm_of
- tools/asset_forge/builds/chain_warden.py:84 bm_put
- tools/asset_forge/builds/chain_warden.py:90 cut
- tools/asset_forge/builds/chain_warden.py:101 tatter
- tools/asset_forge/builds/chain_warden.py:113 img
- tools/asset_forge/builds/chain_warden.py:117 lin
- tools/asset_forge/builds/chain_warden.py:122 tex_mat
- tools/asset_forge/builds/chain_warden.py:141 flat_mat
- tools/asset_forge/builds/chain_warden.py:152 paint
- tools/asset_forge/builds/chain_warden.py:172 snug
- tools/asset_forge/builds/chain_warden.py:208 skin_like_body
- tools/asset_forge/builds/chain_warden.py:264 world_pts
- tools/asset_forge/builds/chain_warden.py:276 new_obj
- tools/asset_forge/builds/chain_warden.py:295 join
- tools/asset_forge/builds/chain_warden.py:309 lump
- tools/asset_forge/builds/chain_warden.py:316 add_link
- tools/asset_forge/builds/chain_warden.py:333 resample
- tools/asset_forge/builds/chain_warden.py:345 chain_along
- tools/asset_forge/builds/chain_warden.py:358 hang_up
- tools/asset_forge/builds/chain_warden.py:380 gauss
- tools/asset_forge/builds/chain_warden.py:424 tooth
- tools/asset_forge/builds/chain_warden.py:656 arm_r
- tools/asset_forge/builds/chain_warden.py:724 irons_padlock
- tools/asset_forge/builds/chain_warden.py:751 key
- tools/asset_forge/builds/chain_warden.py:771 surface_r
- tools/asset_forge/builds/chain_warden.py:782 out_at
- tools/asset_forge/builds/chain_warden.py:865 wear

## tools/asset_forge/builds/chain_warden_hook.py (88 lines) — The Chain Warden's chain link and hook (F1305, Claude, Dec 8, 2026).
- tools/asset_forge/builds/chain_warden_hook.py:25 tube
- tools/asset_forge/builds/chain_warden_hook.py:53 finish

## tools/asset_forge/builds/chest_copper.py (45 lines) — Copper-bound Chest (folder: stations): a strongbox clad in copper corners and studs, with a raised hipped lid,

## tools/asset_forge/builds/chest_small.py (16 lines) — Chest (folder: stations): a plank chest with iron straps and a rounded lid.

## tools/asset_forge/builds/chest_stone.py (40 lines) — Stone Chest (folder: stations): a crate of thick stone slabs with iron corner bands and a hinged stone lid.

## tools/asset_forge/builds/chisel_rack.py (28 lines) — Chisel Rack (folder: stations): a stone mason's bench of cut stone with a wooden block holding a row of chisel

## tools/asset_forge/builds/chopping_block.py (27 lines) — Chopping Block (folder: stations): a thick banded stump with an axe buried in its top, wood chips around.

## tools/asset_forge/builds/cooking_pot.py (33 lines) — Cooking Pot (folder: stations): an iron pot hanging on a linked chain from a lashed log frame over a fire.

## tools/asset_forge/builds/copper_drip_basin.py (24 lines) — Copper Drip Basin (folder: stations): a riveted copper basin of still water with ripples under a falling drop.

## tools/asset_forge/builds/copper_plate_armor.py (1984 lines) — The copper armour's helmet and chest, HAND-BUILT as hard plates (F914 round 6, Claude, Nov 26, 2026).
- tools/asset_forge/builds/copper_plate_armor.py:76 log
- tools/asset_forge/builds/copper_plate_armor.py:80 verts
- tools/asset_forge/builds/copper_plate_armor.py:109 pose_arms
- tools/asset_forge/builds/copper_plate_armor.py:125 arm_weight
- tools/asset_forge/builds/copper_plate_armor.py:142 bvh_of
- tools/asset_forge/builds/copper_plate_armor.py:167 axis_y
- tools/asset_forge/builds/copper_plate_armor.py:172 image
- tools/asset_forge/builds/copper_plate_armor.py:198 material
- tools/asset_forge/builds/copper_plate_armor.py:280 height_map
- tools/asset_forge/builds/copper_plate_armor.py:294 sample
- tools/asset_forge/builds/copper_plate_armor.py:313 knot_strip
- tools/asset_forge/builds/copper_plate_armor.py:350 medallion
- tools/asset_forge/builds/copper_plate_armor.py:373 horn_tube
- tools/asset_forge/builds/copper_plate_armor.py:416 diamond
- tools/asset_forge/builds/copper_plate_armor.py:444 knot_panel
- tools/asset_forge/builds/copper_plate_armor.py:460 sheet_bvh
- tools/asset_forge/builds/copper_plate_armor.py:467 relief_object
- tools/asset_forge/builds/copper_plate_armor.py:522 mats
- tools/asset_forge/builds/copper_plate_armor.py:554 add
- tools/asset_forge/builds/copper_plate_armor.py:559 strip_uv
- tools/asset_forge/builds/copper_plate_armor.py:580 lay
- tools/asset_forge/builds/copper_plate_armor.py:595 stiffen
- tools/asset_forge/builds/copper_plate_armor.py:612 plate
- tools/asset_forge/builds/copper_plate_armor.py:715 band
- tools/asset_forge/builds/copper_plate_armor.py:761 torso_ray
- tools/asset_forge/builds/copper_plate_armor.py:772 ref_at
- tools/asset_forge/builds/copper_plate_armor.py:838 neck_ray
- tools/asset_forge/builds/copper_plate_armor.py:908 beard_back
- tools/asset_forge/builds/copper_plate_armor.py:919 press_under_beard
- tools/asset_forge/builds/copper_plate_armor.py:969 make
- tools/asset_forge/builds/copper_plate_armor.py:1041 rivets
- tools/asset_forge/builds/copper_plate_armor.py:1070 fix_normals
- tools/asset_forge/builds/copper_plate_armor.py:1079 orient_sheets
- tools/asset_forge/builds/copper_plate_armor.py:1093 torso_centre
- tools/asset_forge/builds/copper_plate_armor.py:1129 bind
- tools/asset_forge/builds/copper_plate_armor.py:1187 bind_like
- tools/asset_forge/builds/copper_plate_armor.py:1322 bot_at
- tools/asset_forge/builds/copper_plate_armor.py:1327 real_z
- tools/asset_forge/builds/copper_plate_armor.py:1332 helm_r
- tools/asset_forge/builds/copper_plate_armor.py:1351 helm_point
- tools/asset_forge/builds/copper_plate_armor.py:1425 round_ray
- tools/asset_forge/builds/copper_plate_armor.py:1438 bottom_ray
- tools/asset_forge/builds/copper_plate_armor.py:1444 back_arc
- tools/asset_forge/builds/copper_plate_armor.py:1455 ridge_ray
- tools/asset_forge/builds/copper_plate_armor.py:1477 face_ray
- tools/asset_forge/builds/copper_plate_armor.py:1498 horn
- tools/asset_forge/builds/copper_plate_armor.py:1526 nose_guard
- tools/asset_forge/builds/copper_plate_armor.py:1592 lay_over
- tools/asset_forge/builds/copper_plate_armor.py:1720 rest_bvh
- tools/asset_forge/builds/copper_plate_armor.py:1725 owner_of
- tools/asset_forge/builds/copper_plate_armor.py:1744 bone_pts
- tools/asset_forge/builds/copper_plate_armor.py:1749 unit
- tools/asset_forge/builds/copper_plate_armor.py:1754 perp
- tools/asset_forge/builds/copper_plate_armor.py:1759 line_ray
- tools/asset_forge/builds/copper_plate_armor.py:1775 piece
- tools/asset_forge/builds/copper_plate_armor.py:1843 bind_gauntlet
- tools/asset_forge/builds/copper_plate_armor.py:1861 join

## tools/asset_forge/builds/crate_ore.py (29 lines) — Ore Crate (folder: stations): an open plank crate with iron corner brackets (empty; the ore pile is crate_ore_

## tools/asset_forge/builds/crate_ore_fill.py (42 lines) — Ore Crate fill (folder: stations): the heap of ore inside the crate. Origin bottom-centre; at scale 1 and y=0.
- tools/asset_forge/builds/crate_ore_fill.py:28 surface

## tools/asset_forge/builds/critters.py (127 lines) — Tiny harmless cave life (F190, owner Nov 18: "critters: glowing beetles crawling on walls, little moths around
- tools/asset_forge/builds/critters.py:23 leg
- tools/asset_forge/builds/critters.py:29 _len
- tools/asset_forge/builds/critters.py:33 _mid
- tools/asset_forge/builds/critters.py:37 _rot
- tools/asset_forge/builds/critters.py:47 feeler
- tools/asset_forge/builds/critters.py:57 glow_beetle
- tools/asset_forge/builds/critters.py:75 moth_body
- tools/asset_forge/builds/critters.py:84 moth_wing
- tools/asset_forge/builds/critters.py:106 cave_cricket

## tools/asset_forge/builds/crystal_sconce.py (25 lines) — Crystal Sconce (folder: stations): a stone wall plate with a forged iron arm and cup holding a glowing amber c

## tools/asset_forge/builds/decor_nov21_a.py (1115 lines) — Decor group A (Nov 21): dungeon and ruin story pieces: abandoned, old, worn. Same style as night_decor.py.
- tools/asset_forge/builds/decor_nov21_a.py:27 objs
- tools/asset_forge/builds/decor_nov21_a.py:31 slim
- tools/asset_forge/builds/decor_nov21_a.py:53 turn
- tools/asset_forge/builds/decor_nov21_a.py:61 shift
- tools/asset_forge/builds/decor_nov21_a.py:66 low_z
- tools/asset_forge/builds/decor_nov21_a.py:70 rod
- tools/asset_forge/builds/decor_nov21_a.py:74 prism
- tools/asset_forge/builds/decor_nov21_a.py:87 circ
- tools/asset_forge/builds/decor_nov21_a.py:91 bar
- tools/asset_forge/builds/decor_nov21_a.py:101 chain
- tools/asset_forge/builds/decor_nov21_a.py:115 floor_cut
- tools/asset_forge/builds/decor_nov21_a.py:129 flat_back_rock
- tools/asset_forge/builds/decor_nov21_a.py:142 carve
- tools/asset_forge/builds/decor_nov21_a.py:168 groove
- tools/asset_forge/builds/decor_nov21_a.py:184 groove_path
- tools/asset_forge/builds/decor_nov21_a.py:191 groove_ring
- tools/asset_forge/builds/decor_nov21_a.py:195 rune_row
- tools/asset_forge/builds/decor_nov21_a.py:223 chip
- tools/asset_forge/builds/decor_nov21_a.py:228 tube
- tools/asset_forge/builds/decor_nov21_a.py:247 loft_x
- tools/asset_forge/builds/decor_nov21_a.py:262 rest
- tools/asset_forge/builds/decor_nov21_a.py:269 spin
- tools/asset_forge/builds/decor_nov21_a.py:275 rubble_heap
- tools/asset_forge/builds/decor_nov21_a.py:315 ancestor_stone_tall
- tools/asset_forge/builds/decor_nov21_a.py:373 ancestor_stone_small
- tools/asset_forge/builds/decor_nov21_a.py:414 paper
- tools/asset_forge/builds/decor_nov21_a.py:419 notice_board_torn
- tools/asset_forge/builds/decor_nov21_a.py:481 hanging_cage
- tools/asset_forge/builds/decor_nov21_a.py:525 wall_shackles
- tools/asset_forge/builds/decor_nov21_a.py:541 forge_bellows_broken
- tools/asset_forge/builds/decor_nov21_a.py:594 forge_anvil_cracked
- tools/asset_forge/builds/decor_nov21_a.py:632 skeleton_with_note
- tools/asset_forge/builds/decor_nov21_a.py:789 carving_slab
- tools/asset_forge/builds/decor_nov21_a.py:800 rl
- tools/asset_forge/builds/decor_nov21_a.py:805 dwarf
- tools/asset_forge/builds/decor_nov21_a.py:829 wall_carving_1
- tools/asset_forge/builds/decor_nov21_a.py:851 wall_carving_2
- tools/asset_forge/builds/decor_nov21_a.py:882 wall_carving_3
- tools/asset_forge/builds/decor_nov21_a.py:918 hit_y
- tools/asset_forge/builds/decor_nov21_a.py:926 pickaxe_in_wall
- tools/asset_forge/builds/decor_nov21_a.py:977 miner_tent
- tools/asset_forge/builds/decor_nov21_a.py:1020 lantern_post_burnt
- tools/asset_forge/builds/decor_nov21_a.py:1049 rope_ladder_broken

## tools/asset_forge/builds/decor_nov21_b.py (897 lines) — Decor group B (Nov 21): dungeon and ruin story pieces: old, abandoned, worn. Same style as night_decor.py.
- tools/asset_forge/builds/decor_nov21_b.py:27 flat_back
- tools/asset_forge/builds/decor_nov21_b.py:42 strip
- tools/asset_forge/builds/decor_nov21_b.py:54 bone
- tools/asset_forge/builds/decor_nov21_b.py:66 skull
- tools/asset_forge/builds/decor_nov21_b.py:84 crack_line
- tools/asset_forge/builds/decor_nov21_b.py:91 coin
- tools/asset_forge/builds/decor_nov21_b.py:98 _aim
- tools/asset_forge/builds/decor_nov21_b.py:109 _curl
- tools/asset_forge/builds/decor_nov21_b.py:119 stone_dwarf
- tools/asset_forge/builds/decor_nov21_b.py:177 statue_stone
- tools/asset_forge/builds/decor_nov21_b.py:184 stone_axe
- tools/asset_forge/builds/decor_nov21_b.py:201 plinth_runes
- tools/asset_forge/builds/decor_nov21_b.py:209 statue_toppled
- tools/asset_forge/builds/decor_nov21_b.py:270 statue_cracked_plinth
- tools/asset_forge/builds/decor_nov21_b.py:296 shrine_broken
- tools/asset_forge/builds/decor_nov21_b.py:327 thin_coin
- tools/asset_forge/builds/decor_nov21_b.py:338 coin_stack
- tools/asset_forge/builds/decor_nov21_b.py:347 offering_bowl_coins
- tools/asset_forge/builds/decor_nov21_b.py:396 altar_candles
- tools/asset_forge/builds/decor_nov21_b.py:428 _sarcophagus
- tools/asset_forge/builds/decor_nov21_b.py:470 sarcophagus_closed
- tools/asset_forge/builds/decor_nov21_b.py:475 sarcophagus_open
- tools/asset_forge/builds/decor_nov21_b.py:480 bone_pile
- tools/asset_forge/builds/decor_nov21_b.py:507 skull_spike
- tools/asset_forge/builds/decor_nov21_b.py:522 spider_eggs
- tools/asset_forge/builds/decor_nov21_b.py:551 web
- tools/asset_forge/builds/decor_nov21_b.py:595 cobweb_corner
- tools/asset_forge/builds/decor_nov21_b.py:639 cobweb_beams
- tools/asset_forge/builds/decor_nov21_b.py:663 stave
- tools/asset_forge/builds/decor_nov21_b.py:692 round_board
- tools/asset_forge/builds/decor_nov21_b.py:700 barrel_smashed
- tools/asset_forge/builds/decor_nov21_b.py:765 well_dry
- tools/asset_forge/builds/decor_nov21_b.py:807 wood_bucket
- tools/asset_forge/builds/decor_nov21_b.py:828 bookshelf_collapsed

## tools/asset_forge/builds/decor_nov21_bv.py (1394 lines) — Decor set BV (Nov 21): BRASSGATE VAULT, a MEDIUM dungeon in cut stone (Stonehold style): the old treasury and
- tools/asset_forge/builds/decor_nov21_bv.py:69 BRASS
- tools/asset_forge/builds/decor_nov21_bv.py:91 drop
- tools/asset_forge/builds/decor_nov21_bv.py:98 stack
- tools/asset_forge/builds/decor_nov21_bv.py:106 coin_fan
- tools/asset_forge/builds/decor_nov21_bv.py:118 ledger
- tools/asset_forge/builds/decor_nov21_bv.py:132 page
- tools/asset_forge/builds/decor_nov21_bv.py:141 open_ledger
- tools/asset_forge/builds/decor_nov21_bv.py:151 quill
- tools/asset_forge/builds/decor_nov21_bv.py:159 inkwell
- tools/asset_forge/builds/decor_nov21_bv.py:165 bell_weight
- tools/asset_forge/builds/decor_nov21_bv.py:174 disc_weights
- tools/asset_forge/builds/decor_nov21_bv.py:186 balance
- tools/asset_forge/builds/decor_nov21_bv.py:223 ingot
- tools/asset_forge/builds/decor_nov21_bv.py:230 strongbox
- tools/asset_forge/builds/decor_nov21_bv.py:281 padlock
- tools/asset_forge/builds/decor_nov21_bv.py:291 stool
- tools/asset_forge/builds/decor_nov21_bv.py:305 scales_emblem
- tools/asset_forge/builds/decor_nov21_bv.py:319 key_emblem
- tools/asset_forge/builds/decor_nov21_bv.py:330 hook
- tools/asset_forge/builds/decor_nov21_bv.py:339 tag
- tools/asset_forge/builds/decor_nov21_bv.py:345 halberd
- tools/asset_forge/builds/decor_nov21_bv.py:361 wall_slab
- tools/asset_forge/builds/decor_nov21_bv.py:367 bv_counting_table
- tools/asset_forge/builds/decor_nov21_bv.py:411 bv_count_abandoned
- tools/asset_forge/builds/decor_nov21_bv.py:445 bv_balance_great
- tools/asset_forge/builds/decor_nov21_bv.py:462 bv_ledger_desk
- tools/asset_forge/builds/decor_nov21_bv.py:493 bv_strongbox
- tools/asset_forge/builds/decor_nov21_bv.py:500 bv_strongbox_looted
- tools/asset_forge/builds/decor_nov21_bv.py:518 bv_coin_chest_tipped
- tools/asset_forge/builds/decor_nov21_bv.py:535 bv_coin_chest_tipped_empty
- tools/asset_forge/builds/decor_nov21_bv.py:539 bv_assay_bench
- tools/asset_forge/builds/decor_nov21_bv.py:582 bv_teller_counter
- tools/asset_forge/builds/decor_nov21_bv.py:627 bv_guard_post
- tools/asset_forge/builds/decor_nov21_bv.py:657 lantern
- tools/asset_forge/builds/decor_nov21_bv.py:675 bv_minting_block
- tools/asset_forge/builds/decor_nov21_bv.py:736 bv_assay_furnace
- tools/asset_forge/builds/decor_nov21_bv.py:813 bv_coin_cart
- tools/asset_forge/builds/decor_nov21_bv.py:840 bv_lockbox_pedestal
- tools/asset_forge/builds/decor_nov21_bv.py:876 bv_ledger_shelf
- tools/asset_forge/builds/decor_nov21_bv.py:933 key_board
- tools/asset_forge/builds/decor_nov21_bv.py:973 bv_key_rack
- tools/asset_forge/builds/decor_nov21_bv.py:977 bv_key_rack_looted
- tools/asset_forge/builds/decor_nov21_bv.py:981 bv_weight_shelf
- tools/asset_forge/builds/decor_nov21_bv.py:1011 bv_name_plaque
- tools/asset_forge/builds/decor_nov21_bv.py:1030 bv_coin_niche_found
- tools/asset_forge/builds/decor_nov21_bv.py:1060 bv_coin_niche_found_empty
- tools/asset_forge/builds/decor_nov21_bv.py:1064 bv_pigeonholes
- tools/asset_forge/builds/decor_nov21_bv.py:1111 bv_pigeonholes_empty
- tools/asset_forge/builds/decor_nov21_bv.py:1115 coin_bowl
- tools/asset_forge/builds/decor_nov21_bv.py:1123 vault_disc
- tools/asset_forge/builds/decor_nov21_bv.py:1155 vault_wall
- tools/asset_forge/builds/decor_nov21_bv.py:1227 bv_vault_door
- tools/asset_forge/builds/decor_nov21_bv.py:1231 bv_vault_door_forced
- tools/asset_forge/builds/decor_nov21_bv.py:1235 bv_lock_works
- tools/asset_forge/builds/decor_nov21_bv.py:1272 bv_guild_medallion
- tools/asset_forge/builds/decor_nov21_bv.py:1300 bv_wall_lantern
- tools/asset_forge/builds/decor_nov21_bv.py:1315 bv_halberd_rack
- tools/asset_forge/builds/decor_nov21_bv.py:1336 bv_lockbox_shelf

## tools/asset_forge/builds/decor_nov21_c.py (986 lines) — Decor, Nov 21 group C: dungeon and ruin story pieces, old and worn (maps, war drum, portcullis, prison bench,
- tools/asset_forge/builds/decor_nov21_c.py:30 slab_xz
- tools/asset_forge/builds/decor_nov21_c.py:38 tube
- tools/asset_forge/builds/decor_nov21_c.py:60 chain
- tools/asset_forge/builds/decor_nov21_c.py:76 line_xz
- tools/asset_forge/builds/decor_nov21_c.py:84 wall_slab
- tools/asset_forge/builds/decor_nov21_c.py:103 mug
- tools/asset_forge/builds/decor_nov21_c.py:120 plate
- tools/asset_forge/builds/decor_nov21_c.py:126 splinters
- tools/asset_forge/builds/decor_nov21_c.py:139 ground_lump
- tools/asset_forge/builds/decor_nov21_c.py:147 turn
- tools/asset_forge/builds/decor_nov21_c.py:153 low_z
- tools/asset_forge/builds/decor_nov21_c.py:158 map_torn_wall
- tools/asset_forge/builds/decor_nov21_c.py:245 tally_marks
- tools/asset_forge/builds/decor_nov21_c.py:266 graffiti_pell
- tools/asset_forge/builds/decor_nov21_c.py:305 war_drum_split
- tools/asset_forge/builds/decor_nov21_c.py:362 horn_shell
- tools/asset_forge/builds/decor_nov21_c.py:389 war_horn_stand
- tools/asset_forge/builds/decor_nov21_c.py:442 stone_column
- tools/asset_forge/builds/decor_nov21_c.py:449 portcullis_rusted
- tools/asset_forge/builds/decor_nov21_c.py:482 floor_grate
- tools/asset_forge/builds/decor_nov21_c.py:535 hanging_hook
- tools/asset_forge/builds/decor_nov21_c.py:558 plank_crate
- tools/asset_forge/builds/decor_nov21_c.py:593 dice_on_crate
- tools/asset_forge/builds/decor_nov21_c.py:622 last_meal
- tools/asset_forge/builds/decor_nov21_c.py:664 ring_wall
- tools/asset_forge/builds/decor_nov21_c.py:673 pit_bucket
- tools/asset_forge/builds/decor_nov21_c.py:707 coal_pile_shovel
- tools/asset_forge/builds/decor_nov21_c.py:785 cage_floor_open
- tools/asset_forge/builds/decor_nov21_c.py:838 prison_bench
- tools/asset_forge/builds/decor_nov21_c.py:866 chandelier_fallen
- tools/asset_forge/builds/decor_nov21_c.py:900 table_overturned
- tools/asset_forge/builds/decor_nov21_c.py:920 ore_crusher_broken

## tools/asset_forge/builds/decor_nov21_cf.py (1549 lines) — Decor set CF (Nov 21): CINDERHOLD FOUNDRY, a big clay-brick dungeon where dwarves melted metal and cast bells,
- tools/asset_forge/builds/decor_nov21_cf.py:56 P
- tools/asset_forge/builds/decor_nov21_cf.py:77 CLAY
- tools/asset_forge/builds/decor_nov21_cf.py:82 BRICK
- tools/asset_forge/builds/decor_nov21_cf.py:87 objs
- tools/asset_forge/builds/decor_nov21_cf.py:91 since
- tools/asset_forge/builds/decor_nov21_cf.py:95 turn
- tools/asset_forge/builds/decor_nov21_cf.py:102 group
- tools/asset_forge/builds/decor_nov21_cf.py:114 low_z
- tools/asset_forge/builds/decor_nov21_cf.py:119 settle
- tools/asset_forge/builds/decor_nov21_cf.py:126 rod
- tools/asset_forge/builds/decor_nov21_cf.py:130 prism
- tools/asset_forge/builds/decor_nov21_cf.py:143 strip
- tools/asset_forge/builds/decor_nov21_cf.py:163 lathe
- tools/asset_forge/builds/decor_nov21_cf.py:186 carve
- tools/asset_forge/builds/decor_nov21_cf.py:205 groove
- tools/asset_forge/builds/decor_nov21_cf.py:213 groove_path
- tools/asset_forge/builds/decor_nov21_cf.py:220 hole
- tools/asset_forge/builds/decor_nov21_cf.py:225 rune_row
- tools/asset_forge/builds/decor_nov21_cf.py:247 floor_cut
- tools/asset_forge/builds/decor_nov21_cf.py:261 spin
- tools/asset_forge/builds/decor_nov21_cf.py:266 heap
- tools/asset_forge/builds/decor_nov21_cf.py:307 brick_block
- tools/asset_forge/builds/decor_nov21_cf.py:324 brick_ring
- tools/asset_forge/builds/decor_nov21_cf.py:347 crucible
- tools/asset_forge/builds/decor_nov21_cf.py:369 bell
- tools/asset_forge/builds/decor_nov21_cf.py:382 settle_pile
- tools/asset_forge/builds/decor_nov21_cf.py:418 coal_tones
- tools/asset_forge/builds/decor_nov21_cf.py:423 bell_profile
- tools/asset_forge/builds/decor_nov21_cf.py:435 bell_r
- tools/asset_forge/builds/decor_nov21_cf.py:444 bell_big
- tools/asset_forge/builds/decor_nov21_cf.py:489 sandy
- tools/asset_forge/builds/decor_nov21_cf.py:509 ingot
- tools/asset_forge/builds/decor_nov21_cf.py:517 wall_board
- tools/asset_forge/builds/decor_nov21_cf.py:524 rack_back
- tools/asset_forge/builds/decor_nov21_cf.py:534 wall_shelf
- tools/asset_forge/builds/decor_nov21_cf.py:544 iron_hook
- tools/asset_forge/builds/decor_nov21_cf.py:553 peg
- tools/asset_forge/builds/decor_nov21_cf.py:557 tongs
- tools/asset_forge/builds/decor_nov21_cf.py:583 bowl
- tools/asset_forge/builds/decor_nov21_cf.py:590 ladle_hang
- tools/asset_forge/builds/decor_nov21_cf.py:611 shell
- tools/asset_forge/builds/decor_nov21_cf.py:627 flask
- tools/asset_forge/builds/decor_nov21_cf.py:648 cf_tongs_wall
- tools/asset_forge/builds/decor_nov21_cf.py:664 cf_ladle_rack
- tools/asset_forge/builds/decor_nov21_cf.py:684 cf_pattern_shelf
- tools/asset_forge/builds/decor_nov21_cf.py:720 cf_crucible_shelf
- tools/asset_forge/builds/decor_nov21_cf.py:738 cf_skimmer_rack
- tools/asset_forge/builds/decor_nov21_cf.py:776 cf_mould_board
- tools/asset_forge/builds/decor_nov21_cf.py:818 cf_master_mark_stone
- tools/asset_forge/builds/decor_nov21_cf.py:853 cf_strickle_board
- tools/asset_forge/builds/decor_nov21_cf.py:891 cf_casting_shelf
- tools/asset_forge/builds/decor_nov21_cf.py:926 cf_flux_shelf
- tools/asset_forge/builds/decor_nov21_cf.py:969 brick_block_y
- tools/asset_forge/builds/decor_nov21_cf.py:974 brick_floor
- tools/asset_forge/builds/decor_nov21_cf.py:991 embers
- tools/asset_forge/builds/decor_nov21_cf.py:1002 tongs_at
- tools/asset_forge/builds/decor_nov21_cf.py:1008 cf_crucible_furnace
- tools/asset_forge/builds/decor_nov21_cf.py:1035 cf_crucible_stand
- tools/asset_forge/builds/decor_nov21_cf.py:1050 cf_crucible_shank
- tools/asset_forge/builds/decor_nov21_cf.py:1066 cf_flask_stack
- tools/asset_forge/builds/decor_nov21_cf.py:1091 cf_mould_box_open
- tools/asset_forge/builds/decor_nov21_cf.py:1118 cf_ingot_mould_row
- tools/asset_forge/builds/decor_nov21_cf.py:1147 cf_ingot_stack
- tools/asset_forge/builds/decor_nov21_cf.py:1173 cf_ingot_stack_empty
- tools/asset_forge/builds/decor_nov21_cf.py:1177 cf_bell_pit
- tools/asset_forge/builds/decor_nov21_cf.py:1200 cf_bell_cracked
- tools/asset_forge/builds/decor_nov21_cf.py:1229 slag_cart
- tools/asset_forge/builds/decor_nov21_cf.py:1262 cf_slag_cart
- tools/asset_forge/builds/decor_nov21_cf.py:1266 cf_slag_cart_tipped
- tools/asset_forge/builds/decor_nov21_cf.py:1288 cf_flux_tub
- tools/asset_forge/builds/decor_nov21_cf.py:1312 cf_cooling_rack
- tools/asset_forge/builds/decor_nov21_cf.py:1347 cf_crucible_dropped
- tools/asset_forge/builds/decor_nov21_cf.py:1372 cf_sand_bin
- tools/asset_forge/builds/decor_nov21_cf.py:1398 cf_moulders_bench
- tools/asset_forge/builds/decor_nov21_cf.py:1430 cf_quench_trough
- tools/asset_forge/builds/decor_nov21_cf.py:1458 cf_scrap_crate
- tools/asset_forge/builds/decor_nov21_cf.py:1484 cf_charcoal_bay
- tools/asset_forge/builds/decor_nov21_cf.py:1516 cf_charcoal_bay_empty

## tools/asset_forge/builds/decor_nov21_d.py (421 lines) — Decor batch Nov 21 (group d): a root-wrapped column, a faded banner and home trophies.
- tools/asset_forge/builds/decor_nov21_d.py:24 tube
- tools/asset_forge/builds/decor_nov21_d.py:44 root
- tools/asset_forge/builds/decor_nov21_d.py:48 slab
- tools/asset_forge/builds/decor_nov21_d.py:58 rot2
- tools/asset_forge/builds/decor_nov21_d.py:63 glass
- tools/asset_forge/builds/decor_nov21_d.py:79 column_rootwrapped
- tools/asset_forge/builds/decor_nov21_d.py:135 banner_torn_faded
- tools/asset_forge/builds/decor_nov21_d.py:167 gem_stand
- tools/asset_forge/builds/decor_nov21_d.py:181 gem_case
- tools/asset_forge/builds/decor_nov21_d.py:209 ore_sample_shelf
- tools/asset_forge/builds/decor_nov21_d.py:236 tooth_necklace
- tools/asset_forge/builds/decor_nov21_d.py:257 bat_wing_trophy
- tools/asset_forge/builds/decor_nov21_d.py:280 sword
- tools/asset_forge/builds/decor_nov21_d.py:290 crossed_swords
- tools/asset_forge/builds/decor_nov21_d.py:297 crossed_axes
- tools/asset_forge/builds/decor_nov21_d.py:317 medal_board
- tools/asset_forge/builds/decor_nov21_d.py:335 golden_pickaxe
- tools/asset_forge/builds/decor_nov21_d.py:349 first_coin_frame
- tools/asset_forge/builds/decor_nov21_d.py:371 foreman_helmet_trophy

## tools/asset_forge/builds/decor_nov21_e.py (565 lines) — Cosy dwarf-home decor (Nov 21, group e): bedroom, washroom, study, tavern and kitchen pieces in warm wood and 
- tools/asset_forge/builds/decor_nov21_e.py:26 bar
- tools/asset_forge/builds/decor_nov21_e.py:41 floor_post
- tools/asset_forge/builds/decor_nov21_e.py:47 mug
- tools/asset_forge/builds/decor_nov21_e.py:55 rocking_chair
- tools/asset_forge/builds/decor_nov21_e.py:75 fur_rug
- tools/asset_forge/builds/decor_nov21_e.py:125 hammock
- tools/asset_forge/builds/decor_nov21_e.py:169 bunk_bed
- tools/asset_forge/builds/decor_nov21_e.py:214 wardrobe
- tools/asset_forge/builds/decor_nov21_e.py:240 bathtub_barrel
- tools/asset_forge/builds/decor_nov21_e.py:267 washbasin
- tools/asset_forge/builds/decor_nov21_e.py:288 boot_rack
- tools/asset_forge/builds/decor_nov21_e.py:304 writing_desk
- tools/asset_forge/builds/decor_nov21_e.py:332 world_stone
- tools/asset_forge/builds/decor_nov21_e.py:363 storage_trunk
- tools/asset_forge/builds/decor_nov21_e.py:411 bar_counter
- tools/asset_forge/builds/decor_nov21_e.py:430 tap_keg_stand
- tools/asset_forge/builds/decor_nov21_e.py:455 mug_rack
- tools/asset_forge/builds/decor_nov21_e.py:472 bread_oven
- tools/asset_forge/builds/decor_nov21_e.py:497 cooking_spit

## tools/asset_forge/builds/decor_nov21_ef.py (1461 lines) — Decor set EF (Nov 21): EMBERDEEP FORGE, a BIG dungeon in clay brick and fire (Hearthbrick style): the great
- tools/asset_forge/builds/decor_nov21_ef.py:81 new_since
- tools/asset_forge/builds/decor_nov21_ef.py:85 group
- tools/asset_forge/builds/decor_nov21_ef.py:97 settle
- tools/asset_forge/builds/decor_nov21_ef.py:106 rod
- tools/asset_forge/builds/decor_nov21_ef.py:110 cut
- tools/asset_forge/builds/decor_nov21_ef.py:117 brick_m
- tools/asset_forge/builds/decor_nov21_ef.py:122 brick_row
- tools/asset_forge/builds/decor_nov21_ef.py:141 brick_box
- tools/asset_forge/builds/decor_nov21_ef.py:162 brick_wall
- tools/asset_forge/builds/decor_nov21_ef.py:172 lime_cap
- tools/asset_forge/builds/decor_nov21_ef.py:189 mark
- tools/asset_forge/builds/decor_nov21_ef.py:200 turned
- tools/asset_forge/builds/decor_nov21_ef.py:217 coal_heap
- tools/asset_forge/builds/decor_nov21_ef.py:239 coal_bits
- tools/asset_forge/builds/decor_nov21_ef.py:248 tongs
- tools/asset_forge/builds/decor_nov21_ef.py:273 hammer
- tools/asset_forge/builds/decor_nov21_ef.py:290 fine
- tools/asset_forge/builds/decor_nov21_ef.py:299 sword
- tools/asset_forge/builds/decor_nov21_ef.py:325 sword_tip
- tools/asset_forge/builds/decor_nov21_ef.py:333 axe
- tools/asset_forge/builds/decor_nov21_ef.py:346 file_tool
- tools/asset_forge/builds/decor_nov21_ef.py:355 punch
- tools/asset_forge/builds/decor_nov21_ef.py:363 shield
- tools/asset_forge/builds/decor_nov21_ef.py:381 anvil
- tools/asset_forge/builds/decor_nov21_ef.py:398 stump
- tools/asset_forge/builds/decor_nov21_ef.py:409 bench
- tools/asset_forge/builds/decor_nov21_ef.py:429 ingot
- tools/asset_forge/builds/decor_nov21_ef.py:434 hood_shell
- tools/asset_forge/builds/decor_nov21_ef.py:446 tag_plate
- tools/asset_forge/builds/decor_nov21_ef.py:454 ef_tong_rack
- tools/asset_forge/builds/decor_nov21_ef.py:488 ef_hammer_rack
- tools/asset_forge/builds/decor_nov21_ef.py:517 ef_blade_rack
- tools/asset_forge/builds/decor_nov21_ef.py:540 ef_master_display
- tools/asset_forge/builds/decor_nov21_ef.py:597 ef_smiths_lintel
- tools/asset_forge/builds/decor_nov21_ef.py:615 ef_file_board
- tools/asset_forge/builds/decor_nov21_ef.py:648 ef_mould_shelf
- tools/asset_forge/builds/decor_nov21_ef.py:690 ef_chimney_hood
- tools/asset_forge/builds/decor_nov21_ef.py:736 ef_ingot_wall
- tools/asset_forge/builds/decor_nov21_ef.py:772 ef_commission_board
- tools/asset_forge/builds/decor_nov21_ef.py:814 ef_blade_on_anvil
- tools/asset_forge/builds/decor_nov21_ef.py:830 ef_cracked_quench
- tools/asset_forge/builds/decor_nov21_ef.py:853 ef_bent_blade_vise
- tools/asset_forge/builds/decor_nov21_ef.py:897 ef_axe_progression
- tools/asset_forge/builds/decor_nov21_ef.py:931 ef_fallen_hood
- tools/asset_forge/builds/decor_nov21_ef.py:964 ef_burst_crucible
- tools/asset_forge/builds/decor_nov21_ef.py:985 grind_frame
- tools/asset_forge/builds/decor_nov21_ef.py:998 ef_broken_grindstone
- tools/asset_forge/builds/decor_nov21_ef.py:1029 ef_forge_hearth
- tools/asset_forge/builds/decor_nov21_ef.py:1083 ef_quench_trough
- tools/asset_forge/builds/decor_nov21_ef.py:1109 ef_grinding_wheel
- tools/asset_forge/builds/decor_nov21_ef.py:1146 ef_swage_block
- tools/asset_forge/builds/decor_nov21_ef.py:1184 ef_coal_bunker
- tools/asset_forge/builds/decor_nov21_ef.py:1208 ef_ember_pan
- tools/asset_forge/builds/decor_nov21_ef.py:1225 ef_bar_stock_rack
- tools/asset_forge/builds/decor_nov21_ef.py:1258 ef_apprentice_bench
- tools/asset_forge/builds/decor_nov21_ef.py:1297 ef_cooling_rack
- tools/asset_forge/builds/decor_nov21_ef.py:1325 ef_whetstone_table
- tools/asset_forge/builds/decor_nov21_ef.py:1345 ef_scrap_bin
- tools/asset_forge/builds/decor_nov21_ef.py:1378 ef_coal_scuttle
- tools/asset_forge/builds/decor_nov21_ef.py:1408 ef_ring_mandrel
- tools/asset_forge/builds/decor_nov21_ef.py:1430 ef_coal_scuttle_empty
- tools/asset_forge/builds/decor_nov21_ef.py:1434 ef_cooling_rack_empty
- tools/asset_forge/builds/decor_nov21_ef.py:1438 ef_ingot_wall_empty

## tools/asset_forge/builds/decor_nov21_f.py (911 lines) — Decor batch F (Nov 21): kitchen, lights, workshop and plant decorations, hand-built in the night_decor style.
- tools/asset_forge/builds/decor_nov21_f.py:32 place_glb
- tools/asset_forge/builds/decor_nov21_f.py:65 tint
- tools/asset_forge/builds/decor_nov21_f.py:89 glass
- tools/asset_forge/builds/decor_nov21_f.py:106 aim
- tools/asset_forge/builds/decor_nov21_f.py:112 geode_half
- tools/asset_forge/builds/decor_nov21_f.py:163 lathe
- tools/asset_forge/builds/decor_nov21_f.py:186 group
- tools/asset_forge/builds/decor_nov21_f.py:197 wall_board
- tools/asset_forge/builds/decor_nov21_f.py:204 wall_shelf
- tools/asset_forge/builds/decor_nov21_f.py:215 jar
- tools/asset_forge/builds/decor_nov21_f.py:221 pouch
- tools/asset_forge/builds/decor_nov21_f.py:227 open_crate
- tools/asset_forge/builds/decor_nov21_f.py:241 veg_pile
- tools/asset_forge/builds/decor_nov21_f.py:262 candle
- tools/asset_forge/builds/decor_nov21_f.py:273 spice_shelf
- tools/asset_forge/builds/decor_nov21_f.py:289 pantry_crates
- tools/asset_forge/builds/decor_nov21_f.py:323 pie
- tools/asset_forge/builds/decor_nov21_f.py:338 pie_rack
- tools/asset_forge/builds/decor_nov21_f.py:352 kitchen_block
- tools/asset_forge/builds/decor_nov21_f.py:397 plate
- tools/asset_forge/builds/decor_nov21_f.py:403 dish_rack
- tools/asset_forge/builds/decor_nov21_f.py:428 crystal_floor_lamp
- tools/asset_forge/builds/decor_nov21_f.py:461 mushroom_lamp
- tools/asset_forge/builds/decor_nov21_f.py:497 crystal_hanging_light
- tools/asset_forge/builds/decor_nov21_f.py:528 lantern_hook
- tools/asset_forge/builds/decor_nov21_f.py:539 glowworm_jar
- tools/asset_forge/builds/decor_nov21_f.py:573 candle_wall_shelf
- tools/asset_forge/builds/decor_nov21_f.py:583 tool_wall
- tools/asset_forge/builds/decor_nov21_f.py:626 workbench_clutter
- tools/asset_forge/builds/decor_nov21_f.py:663 blueprint_table
- tools/asset_forge/builds/decor_nov21_f.py:748 gear
- tools/asset_forge/builds/decor_nov21_f.py:759 toothed_gear
- tools/asset_forge/builds/decor_nov21_f.py:786 bolt
- tools/asset_forge/builds/decor_nov21_f.py:798 parts_bin
- tools/asset_forge/builds/decor_nov21_f.py:823 glowcap_pot
- tools/asset_forge/builds/decor_nov21_f.py:844 fern_basket
- tools/asset_forge/builds/decor_nov21_f.py:863 geode_stand

## tools/asset_forge/builds/decor_nov21_g.py (409 lines) — Home decor, Nov 21 batch g: bonsai, mushroom shelf, dartboard, stone game table, drum, crystal globe, wind chi
- tools/asset_forge/builds/decor_nov21_g.py:24 chain
- tools/asset_forge/builds/decor_nov21_g.py:35 leaf_cluster
- tools/asset_forge/builds/decor_nov21_g.py:53 root_bonsai
- tools/asset_forge/builds/decor_nov21_g.py:91 mushroom_shelf_garden
- tools/asset_forge/builds/decor_nov21_g.py:126 dartboard
- tools/asset_forge/builds/decor_nov21_g.py:159 stone_game_table
- tools/asset_forge/builds/decor_nov21_g.py:188 drum_music_stand
- tools/asset_forge/builds/decor_nov21_g.py:216 crystal_globe
- tools/asset_forge/builds/decor_nov21_g.py:248 wind_chime
- tools/asset_forge/builds/decor_nov21_g.py:293 mosaic
- tools/asset_forge/builds/decor_nov21_g.py:325 _pick
- tools/asset_forge/builds/decor_nov21_g.py:329 mosaic_a
- tools/asset_forge/builds/decor_nov21_g.py:354 mosaic_b

## tools/asset_forge/builds/decor_nov21_hm.py (1070 lines) — Home decor batch Nov 21 (group hm): things the player builds for their own home, in the spirit of the owner's
- tools/asset_forge/builds/decor_nov21_hm.py:60 tube_r
- tools/asset_forge/builds/decor_nov21_hm.py:78 dome
- tools/asset_forge/builds/decor_nov21_hm.py:95 aim_obj
- tools/asset_forge/builds/decor_nov21_hm.py:100 top_groove
- tools/asset_forge/builds/decor_nov21_hm.py:108 label
- tools/asset_forge/builds/decor_nov21_hm.py:127 flame_at
- tools/asset_forge/builds/decor_nov21_hm.py:132 posts2
- tools/asset_forge/builds/decor_nov21_hm.py:139 board
- tools/asset_forge/builds/decor_nov21_hm.py:146 flatten_floor
- tools/asset_forge/builds/decor_nov21_hm.py:162 monster_head
- tools/asset_forge/builds/decor_nov21_hm.py:192 head_panel
- tools/asset_forge/builds/decor_nov21_hm.py:215 hm_spider_trophy
- tools/asset_forge/builds/decor_nov21_hm.py:221 hm_beetle_shell_trophy
- tools/asset_forge/builds/decor_nov21_hm.py:226 hm_snail_shell_trophy
- tools/asset_forge/builds/decor_nov21_hm.py:232 pick
- tools/asset_forge/builds/decor_nov21_hm.py:259 hm_pickaxe_progression
- tools/asset_forge/builds/decor_nov21_hm.py:275 hm_crossed_hammers
- tools/asset_forge/builds/decor_nov21_hm.py:302 hm_shield_spears
- tools/asset_forge/builds/decor_nov21_hm.py:341 iron_lantern
- tools/asset_forge/builds/decor_nov21_hm.py:355 clay_lamp
- tools/asset_forge/builds/decor_nov21_hm.py:368 hm_lamp_history_board
- tools/asset_forge/builds/decor_nov21_hm.py:391 hm_bat_skull_plaque
- tools/asset_forge/builds/decor_nov21_hm.py:396 hm_heirloom_axe
- tools/asset_forge/builds/decor_nov21_hm.py:426 hm_vein_slice_frame
- tools/asset_forge/builds/decor_nov21_hm.py:450 flask
- tools/asset_forge/builds/decor_nov21_hm.py:469 hm_potion_rack
- tools/asset_forge/builds/decor_nov21_hm.py:486 scroll
- tools/asset_forge/builds/decor_nov21_hm.py:495 hm_scroll_lattice
- tools/asset_forge/builds/decor_nov21_hm.py:544 crock
- tools/asset_forge/builds/decor_nov21_hm.py:553 preserve_jar
- tools/asset_forge/builds/decor_nov21_hm.py:561 hm_preserve_shelf
- tools/asset_forge/builds/decor_nov21_hm.py:597 tankard
- tools/asset_forge/builds/decor_nov21_hm.py:608 horn
- tools/asset_forge/builds/decor_nov21_hm.py:616 hm_tankard_shelf
- tools/asset_forge/builds/decor_nov21_hm.py:642 ingot
- tools/asset_forge/builds/decor_nov21_hm.py:649 ingot_stack
- tools/asset_forge/builds/decor_nov21_hm.py:657 hm_ingot_display
- tools/asset_forge/builds/decor_nov21_hm.py:678 gem_jar
- tools/asset_forge/builds/decor_nov21_hm.py:691 hm_gem_jar_shelf
- tools/asset_forge/builds/decor_nov21_hm.py:719 bundle
- tools/asset_forge/builds/decor_nov21_hm.py:736 hm_herb_ladder
- tools/asset_forge/builds/decor_nov21_hm.py:763 book_up
- tools/asset_forge/builds/decor_nov21_hm.py:774 book_flat
- tools/asset_forge/builds/decor_nov21_hm.py:782 hm_book_nook
- tools/asset_forge/builds/decor_nov21_hm.py:837 hm_carved_high_chair
- tools/asset_forge/builds/decor_nov21_hm.py:875 hm_delve_game_table
- tools/asset_forge/builds/decor_nov21_hm.py:924 hm_map_table
- tools/asset_forge/builds/decor_nov21_hm.py:971 hm_trophy_pedestal
- tools/asset_forge/builds/decor_nov21_hm.py:1003 hm_banded_sideboard

## tools/asset_forge/builds/decor_nov21_hs.py (1485 lines) — Decor set HS (Nov 21): HALL OF THE SHIELDBEARERS, a medium cut-stone dungeon (Stonehold greystone) where an ol
- tools/asset_forge/builds/decor_nov21_hs.py:72 made
- tools/asset_forge/builds/decor_nov21_hs.py:78 place
- tools/asset_forge/builds/decor_nov21_hs.py:87 xf
- tools/asset_forge/builds/decor_nov21_hs.py:92 put_frame
- tools/asset_forge/builds/decor_nov21_hs.py:103 orient
- tools/asset_forge/builds/decor_nov21_hs.py:110 tgroove
- tools/asset_forge/builds/decor_nov21_hs.py:118 tgroove_path
- tools/asset_forge/builds/decor_nov21_hs.py:125 band_path
- tools/asset_forge/builds/decor_nov21_hs.py:140 foot
- tools/asset_forge/builds/decor_nov21_hs.py:146 board
- tools/asset_forge/builds/decor_nov21_hs.py:160 dedupe
- tools/asset_forge/builds/decor_nov21_hs.py:169 _star
- tools/asset_forge/builds/decor_nov21_hs.py:174 _rays
- tools/asset_forge/builds/decor_nov21_hs.py:200 emblem
- tools/asset_forge/builds/decor_nov21_hs.py:209 heater_pts
- tools/asset_forge/builds/decor_nov21_hs.py:213 heater
- tools/asset_forge/builds/decor_nov21_hs.py:231 roundsh
- tools/asset_forge/builds/decor_nov21_hs.py:263 helm
- tools/asset_forge/builds/decor_nov21_hs.py:298 helm_stand
- tools/asset_forge/builds/decor_nov21_hs.py:303 spear
- tools/asset_forge/builds/decor_nov21_hs.py:329 broken_spear
- tools/asset_forge/builds/decor_nov21_hs.py:339 axe
- tools/asset_forge/builds/decor_nov21_hs.py:359 hammer
- tools/asset_forge/builds/decor_nov21_hs.py:368 tongs
- tools/asset_forge/builds/decor_nov21_hs.py:375 hang
- tools/asset_forge/builds/decor_nov21_hs.py:383 candle
- tools/asset_forge/builds/decor_nov21_hs.py:391 hs_shield_wall
- tools/asset_forge/builds/decor_nov21_hs.py:423 hs_spear_rack
- tools/asset_forge/builds/decor_nov21_hs.py:450 hs_axe_rack
- tools/asset_forge/builds/decor_nov21_hs.py:478 hs_helm_shelf
- tools/asset_forge/builds/decor_nov21_hs.py:505 hs_order_crest
- tools/asset_forge/builds/decor_nov21_hs.py:533 hs_roll_of_honour
- tools/asset_forge/builds/decor_nov21_hs.py:563 hs_split_shield_trophy
- tools/asset_forge/builds/decor_nov21_hs.py:588 hs_buckler_rail
- tools/asset_forge/builds/decor_nov21_hs.py:610 hs_boss_shelf
- tools/asset_forge/builds/decor_nov21_hs.py:658 hs_tool_wall
- tools/asset_forge/builds/decor_nov21_hs.py:710 hs_order_banner
- tools/asset_forge/builds/decor_nov21_hs.py:751 hs_squad_pennants
- tools/asset_forge/builds/decor_nov21_hs.py:774 hs_strap_rack
- tools/asset_forge/builds/decor_nov21_hs.py:819 hs_duty_roster
- tools/asset_forge/builds/decor_nov21_hs.py:848 hs_repair_bench
- tools/asset_forge/builds/decor_nov21_hs.py:893 slim
- tools/asset_forge/builds/decor_nov21_hs.py:904 hs_shieldbearer_stand
- tools/asset_forge/builds/decor_nov21_hs.py:952 token
- tools/asset_forge/builds/decor_nov21_hs.py:960 book
- tools/asset_forge/builds/decor_nov21_hs.py:971 hs_muster_table
- tools/asset_forge/builds/decor_nov21_hs.py:1006 hs_oath_stone
- tools/asset_forge/builds/decor_nov21_hs.py:1040 hs_guard_bunk
- tools/asset_forge/builds/decor_nov21_hs.py:1079 hs_shield_pell
- tools/asset_forge/builds/decor_nov21_hs.py:1120 hs_captains_chair
- tools/asset_forge/builds/decor_nov21_hs.py:1152 hs_fallen_shield_wall
- tools/asset_forge/builds/decor_nov21_hs.py:1173 plaque_stone
- tools/asset_forge/builds/decor_nov21_hs.py:1181 hs_last_stand_cairn
- tools/asset_forge/builds/decor_nov21_hs.py:1193 bare_shield
- tools/asset_forge/builds/decor_nov21_hs.py:1199 stencil
- tools/asset_forge/builds/decor_nov21_hs.py:1205 hs_paint_rack
- tools/asset_forge/builds/decor_nov21_hs.py:1243 hs_rim_jig
- tools/asset_forge/builds/decor_nov21_hs.py:1277 tower
- tools/asset_forge/builds/decor_nov21_hs.py:1291 hs_tower_shields_chained
- tools/asset_forge/builds/decor_nov21_hs.py:1308 hs_war_horn_stand
- tools/asset_forge/builds/decor_nov21_hs.py:1340 hs_helm_trophy_pole
- tools/asset_forge/builds/decor_nov21_hs.py:1369 hs_watch_brazier
- tools/asset_forge/builds/decor_nov21_hs.py:1406 practice_spear
- tools/asset_forge/builds/decor_nov21_hs.py:1414 practice_axe
- tools/asset_forge/builds/decor_nov21_hs.py:1423 practice_sword
- tools/asset_forge/builds/decor_nov21_hs.py:1432 hs_practice_trough

## tools/asset_forge/builds/decor_nov21_hw.py (1646 lines) — Decor for THE HAMMERFALL WORKS (Nov 21): a big clay-brick dungeon, the hold's heavy works, driven by a great w
- tools/asset_forge/builds/decor_nov21_hw.py:61 W
- tools/asset_forge/builds/decor_nov21_hw.py:84 rod
- tools/asset_forge/builds/decor_nov21_hw.py:90 beam
- tools/asset_forge/builds/decor_nov21_hw.py:99 lathe
- tools/asset_forge/builds/decor_nov21_hw.py:119 pot
- tools/asset_forge/builds/decor_nov21_hw.py:128 sector
- tools/asset_forge/builds/decor_nov21_hw.py:143 cog_wheel
- tools/asset_forge/builds/decor_nov21_hw.py:179 pinion
- tools/asset_forge/builds/decor_nov21_hw.py:192 shaft
- tools/asset_forge/builds/decor_nov21_hw.py:202 bearing
- tools/asset_forge/builds/decor_nov21_hw.py:216 wall_back
- tools/asset_forge/builds/decor_nov21_hw.py:227 peg
- tools/asset_forge/builds/decor_nov21_hw.py:233 shelf
- tools/asset_forge/builds/decor_nov21_hw.py:247 bricks_face
- tools/asset_forge/builds/decor_nov21_hw.py:266 brick_pier
- tools/asset_forge/builds/decor_nov21_hw.py:278 hammer_head
- tools/asset_forge/builds/decor_nov21_hw.py:291 open_box
- tools/asset_forge/builds/decor_nov21_hw.py:299 ingot
- tools/asset_forge/builds/decor_nov21_hw.py:306 splinters
- tools/asset_forge/builds/decor_nov21_hw.py:317 mallet
- tools/asset_forge/builds/decor_nov21_hw.py:331 wedge
- tools/asset_forge/builds/decor_nov21_hw.py:337 tappet
- tools/asset_forge/builds/decor_nov21_hw.py:347 bucket
- tools/asset_forge/builds/decor_nov21_hw.py:361 plate
- tools/asset_forge/builds/decor_nov21_hw.py:365 coal_bed
- tools/asset_forge/builds/decor_nov21_hw.py:376 rail
- tools/asset_forge/builds/decor_nov21_hw.py:384 track
- tools/asset_forge/builds/decor_nov21_hw.py:398 wheel
- tools/asset_forge/builds/decor_nov21_hw.py:412 lift_hook
- tools/asset_forge/builds/decor_nov21_hw.py:421 bell
- tools/asset_forge/builds/decor_nov21_hw.py:432 hang_ring
- tools/asset_forge/builds/decor_nov21_hw.py:440 hw_gear_wall
- tools/asset_forge/builds/decor_nov21_hw.py:466 hw_parts_rack
- tools/asset_forge/builds/decor_nov21_hw.py:518 hw_hammer_head_rack
- tools/asset_forge/builds/decor_nov21_hw.py:543 hw_tool_board
- tools/asset_forge/builds/decor_nov21_hw.py:596 hw_belt_pulley_wall
- tools/asset_forge/builds/decor_nov21_hw.py:636 hw_chain_hook_wall
- tools/asset_forge/builds/decor_nov21_hw.py:683 hw_signal_lever_wall
- tools/asset_forge/builds/decor_nov21_hw.py:731 tally
- tools/asset_forge/builds/decor_nov21_hw.py:747 hw_shift_board
- tools/asset_forge/builds/decor_nov21_hw.py:781 hw_grease_shelf
- tools/asset_forge/builds/decor_nov21_hw.py:821 stump
- tools/asset_forge/builds/decor_nov21_hw.py:831 trip_hammer
- tools/asset_forge/builds/decor_nov21_hw.py:905 hw_trip_hammer
- tools/asset_forge/builds/decor_nov21_hw.py:914 hw_jammed_hammer
- tools/asset_forge/builds/decor_nov21_hw.py:931 hand_hammer
- tools/asset_forge/builds/decor_nov21_hw.py:941 hw_plate_anvil
- tools/asset_forge/builds/decor_nov21_hw.py:967 hw_gear_train
- tools/asset_forge/builds/decor_nov21_hw.py:971 _gear_train
- tools/asset_forge/builds/decor_nov21_hw.py:1002 belt_loop
- tools/asset_forge/builds/decor_nov21_hw.py:1019 drum
- tools/asset_forge/builds/decor_nov21_hw.py:1032 hw_line_shaft
- tools/asset_forge/builds/decor_nov21_hw.py:1055 hw_wheel_trough
- tools/asset_forge/builds/decor_nov21_hw.py:1096 on_floor
- tools/asset_forge/builds/decor_nov21_hw.py:1106 sluice
- tools/asset_forge/builds/decor_nov21_hw.py:1155 hw_sluice_gate
- tools/asset_forge/builds/decor_nov21_hw.py:1159 hw_burst_sluice
- tools/asset_forge/builds/decor_nov21_hw.py:1169 hw_flume_trough
- tools/asset_forge/builds/decor_nov21_hw.py:1197 hw_plate_stack
- tools/asset_forge/builds/decor_nov21_hw.py:1230 hw_rivet_brazier
- tools/asset_forge/builds/decor_nov21_hw.py:1265 hw_chain_hoist
- tools/asset_forge/builds/decor_nov21_hw.py:1309 hw_snapped_chain
- tools/asset_forge/builds/decor_nov21_hw.py:1350 hw_broken_cog
- tools/asset_forge/builds/decor_nov21_hw.py:1377 cart
- tools/asset_forge/builds/decor_nov21_hw.py:1419 hw_ingot_cart
- tools/asset_forge/builds/decor_nov21_hw.py:1424 hw_ingot_cart_empty
- tools/asset_forge/builds/decor_nov21_hw.py:1428 hw_derailed_cart
- tools/asset_forge/builds/decor_nov21_hw.py:1435 hw_ingot_stack
- tools/asset_forge/builds/decor_nov21_hw.py:1468 hw_ingot_stack_empty
- tools/asset_forge/builds/decor_nov21_hw.py:1472 hw_overseer_platform
- tools/asset_forge/builds/decor_nov21_hw.py:1531 hw_signal_whistle
- tools/asset_forge/builds/decor_nov21_hw.py:1571 hw_spare_shaft
- tools/asset_forge/builds/decor_nov21_hw.py:1597 hw_plate_shears

## tools/asset_forge/builds/decor_nov21_lw.py (1483 lines) — Decor for LAMPWICK DRIFT (Nov 21): a small root-wood mine drift lit by oil lamps, with cart rails and an upper
- tools/asset_forge/builds/decor_nov21_lw.py:56 PL
- tools/asset_forge/builds/decor_nov21_lw.py:60 BK
- tools/asset_forge/builds/decor_nov21_lw.py:64 DK
- tools/asset_forge/builds/decor_nov21_lw.py:68 END
- tools/asset_forge/builds/decor_nov21_lw.py:86 LOG
- tools/asset_forge/builds/decor_nov21_lw.py:91 rod
- tools/asset_forge/builds/decor_nov21_lw.py:95 board
- tools/asset_forge/builds/decor_nov21_lw.py:99 peghead
- tools/asset_forge/builds/decor_nov21_lw.py:104 peg
- tools/asset_forge/builds/decor_nov21_lw.py:110 lathe
- tools/asset_forge/builds/decor_nov21_lw.py:130 cup
- tools/asset_forge/builds/decor_nov21_lw.py:136 cut
- tools/asset_forge/builds/decor_nov21_lw.py:162 wall_back
- tools/asset_forge/builds/decor_nov21_lw.py:173 shelf
- tools/asset_forge/builds/decor_nov21_lw.py:184 lamp
- tools/asset_forge/builds/decor_nov21_lw.py:208 hang_lamp
- tools/asset_forge/builds/decor_nov21_lw.py:214 chimney
- tools/asset_forge/builds/decor_nov21_lw.py:219 broken_chimney
- tools/asset_forge/builds/decor_nov21_lw.py:228 flask
- tools/asset_forge/builds/decor_nov21_lw.py:239 oil_can
- tools/asset_forge/builds/decor_nov21_lw.py:249 funnel
- tools/asset_forge/builds/decor_nov21_lw.py:256 spool
- tools/asset_forge/builds/decor_nov21_lw.py:267 staves
- tools/asset_forge/builds/decor_nov21_lw.py:300 bell
- tools/asset_forge/builds/decor_nov21_lw.py:311 rail_seg
- tools/asset_forge/builds/decor_nov21_lw.py:323 sleepers
- tools/asset_forge/builds/decor_nov21_lw.py:330 track
- tools/asset_forge/builds/decor_nov21_lw.py:343 crate
- tools/asset_forge/builds/decor_nov21_lw.py:360 ore_rock
- tools/asset_forge/builds/decor_nov21_lw.py:371 ore_pile
- tools/asset_forge/builds/decor_nov21_lw.py:389 shards
- tools/asset_forge/builds/decor_nov21_lw.py:396 stain
- tools/asset_forge/builds/decor_nov21_lw.py:402 splinters
- tools/asset_forge/builds/decor_nov21_lw.py:413 tipped
- tools/asset_forge/builds/decor_nov21_lw.py:424 tin_mug
- tools/asset_forge/builds/decor_nov21_lw.py:429 lunch_tin
- tools/asset_forge/builds/decor_nov21_lw.py:441 pickaxe
- tools/asset_forge/builds/decor_nov21_lw.py:451 lw_lamp_rack_wall
- tools/asset_forge/builds/decor_nov21_lw.py:470 lw_wick_spool_shelf
- tools/asset_forge/builds/decor_nov21_lw.py:510 lw_oil_flask_shelf
- tools/asset_forge/builds/decor_nov21_lw.py:527 lw_lamp_parts_board
- tools/asset_forge/builds/decor_nov21_lw.py:566 lw_lamp_token_board
- tools/asset_forge/builds/decor_nov21_lw.py:600 lw_signal_code_board
- tools/asset_forge/builds/decor_nov21_lw.py:660 rail_bar
- tools/asset_forge/builds/decor_nov21_lw.py:668 lw_spare_rail_rack
- tools/asset_forge/builds/decor_nov21_lw.py:701 lw_oil_barrel_tap
- tools/asset_forge/builds/decor_nov21_lw.py:740 lw_lamp_workbench
- tools/asset_forge/builds/decor_nov21_lw.py:799 lw_wick_twisting_wheel
- tools/asset_forge/builds/decor_nov21_lw.py:844 lw_ore_sorting_table
- tools/asset_forge/builds/decor_nov21_lw.py:883 lw_ore_sieve_cradle
- tools/asset_forge/builds/decor_nov21_lw.py:923 lw_rail_switch_lever
- tools/asset_forge/builds/decor_nov21_lw.py:965 lw_signal_lamp_post
- tools/asset_forge/builds/decor_nov21_lw.py:992 lw_walkway_ladder
- tools/asset_forge/builds/decor_nov21_lw.py:1026 lw_rest_nook_bench
- tools/asset_forge/builds/decor_nov21_lw.py:1063 lw_lamp_barrow
- tools/asset_forge/builds/decor_nov21_lw.py:1099 lw_oil_can_crate
- tools/asset_forge/builds/decor_nov21_lw.py:1120 lw_chimney_crate
- tools/asset_forge/builds/decor_nov21_lw.py:1151 lw_bell_frame
- tools/asset_forge/builds/decor_nov21_lw.py:1176 lw_ledger_desk
- tools/asset_forge/builds/decor_nov21_lw.py:1213 lw_ore_bucket_hoist
- tools/asset_forge/builds/decor_nov21_lw.py:1250 lw_lamp_fallen_spill
- tools/asset_forge/builds/decor_nov21_lw.py:1270 lw_cart_jammed
- tools/asset_forge/builds/decor_nov21_lw.py:1321 lw_last_shift_stool
- tools/asset_forge/builds/decor_nov21_lw.py:1340 lw_broken_lamp_rack
- tools/asset_forge/builds/decor_nov21_lw.py:1366 lw_leaking_oil_cask
- tools/asset_forge/builds/decor_nov21_lw.py:1389 lw_bell_fallen
- tools/asset_forge/builds/decor_nov21_lw.py:1424 lw_collapsed_walkway

## tools/asset_forge/builds/decor_nov21_mg.py (1485 lines) — Decor for MOSSGATE HOLD (Nov 21): the old gatehouse-hold of the first diggers, a small root-wood dungeon
- tools/asset_forge/builds/decor_nov21_mg.py:74 new_since
- tools/asset_forge/builds/decor_nov21_mg.py:78 lay
- tools/asset_forge/builds/decor_nov21_mg.py:90 hlog
- tools/asset_forge/builds/decor_nov21_mg.py:97 rod
- tools/asset_forge/builds/decor_nov21_mg.py:101 beam
- tools/asset_forge/builds/decor_nov21_mg.py:110 board
- tools/asset_forge/builds/decor_nov21_mg.py:114 peg
- tools/asset_forge/builds/decor_nov21_mg.py:124 nail
- tools/asset_forge/builds/decor_nov21_mg.py:131 arc
- tools/asset_forge/builds/decor_nov21_mg.py:141 panel
- tools/asset_forge/builds/decor_nov21_mg.py:156 shelf
- tools/asset_forge/builds/decor_nov21_mg.py:166 corner_irons
- tools/asset_forge/builds/decor_nov21_mg.py:176 cband
- tools/asset_forge/builds/decor_nov21_mg.py:184 barrel
- tools/asset_forge/builds/decor_nov21_mg.py:210 keg_lying
- tools/asset_forge/builds/decor_nov21_mg.py:216 crate
- tools/asset_forge/builds/decor_nov21_mg.py:238 mug
- tools/asset_forge/builds/decor_nov21_mg.py:247 bowl
- tools/asset_forge/builds/decor_nov21_mg.py:260 spoon
- tools/asset_forge/builds/decor_nov21_mg.py:267 smooth
- tools/asset_forge/builds/decor_nov21_mg.py:273 loft
- tools/asset_forge/builds/decor_nov21_mg.py:286 helmet
- tools/asset_forge/builds/decor_nov21_mg.py:300 shield
- tools/asset_forge/builds/decor_nov21_mg.py:334 lantern
- tools/asset_forge/builds/decor_nov21_mg.py:346 crowbar
- tools/asset_forge/builds/decor_nov21_mg.py:357 hammer
- tools/asset_forge/builds/decor_nov21_mg.py:366 splinters
- tools/asset_forge/builds/decor_nov21_mg.py:379 carve
- tools/asset_forge/builds/decor_nov21_mg.py:398 legs_log
- tools/asset_forge/builds/decor_nov21_mg.py:404 top_boards
- tools/asset_forge/builds/decor_nov21_mg.py:409 stool_logs
- tools/asset_forge/builds/decor_nov21_mg.py:418 strongbox_body
- tools/asset_forge/builds/decor_nov21_mg.py:437 key_part
- tools/asset_forge/builds/decor_nov21_mg.py:450 mg_key_board
- tools/asset_forge/builds/decor_nov21_mg.py:476 mg_shield_wall
- tools/asset_forge/builds/decor_nov21_mg.py:493 crossbow
- tools/asset_forge/builds/decor_nov21_mg.py:510 mg_crossbow_rack
- tools/asset_forge/builds/decor_nov21_mg.py:539 mg_helmet_pegs
- tools/asset_forge/builds/decor_nov21_mg.py:563 mg_bowl_shelf
- tools/asset_forge/builds/decor_nov21_mg.py:596 coil
- tools/asset_forge/builds/decor_nov21_mg.py:604 mg_rope_wall
- tools/asset_forge/builds/decor_nov21_mg.py:643 book
- tools/asset_forge/builds/decor_nov21_mg.py:653 scroll
- tools/asset_forge/builds/decor_nov21_mg.py:659 mg_ledger_shelf
- tools/asset_forge/builds/decor_nov21_mg.py:711 mg_gate_windlass
- tools/asset_forge/builds/decor_nov21_mg.py:754 mg_last_watch
- tools/asset_forge/builds/decor_nov21_mg.py:785 mg_barricade
- tools/asset_forge/builds/decor_nov21_mg.py:815 mg_gate_bar_snapped
- tools/asset_forge/builds/decor_nov21_mg.py:844 mg_crate_pried_open
- tools/asset_forge/builds/decor_nov21_mg.py:865 mg_sawhorse_left
- tools/asset_forge/builds/decor_nov21_mg.py:896 mg_strongbox_forced
- tools/asset_forge/builds/decor_nov21_mg.py:918 spear
- tools/asset_forge/builds/decor_nov21_mg.py:931 mg_spear_rack_fallen
- tools/asset_forge/builds/decor_nov21_mg.py:957 mg_collapsed_shelf
- tools/asset_forge/builds/decor_nov21_mg.py:992 mg_gatekeeper_chair
- tools/asset_forge/builds/decor_nov21_mg.py:1023 mg_gatekeeper_desk
- tools/asset_forge/builds/decor_nov21_mg.py:1070 mg_armour_stand
- tools/asset_forge/builds/decor_nov21_mg.py:1109 mg_alarm_bell
- tools/asset_forge/builds/decor_nov21_mg.py:1139 round_lid
- tools/asset_forge/builds/decor_nov21_mg.py:1163 mg_water_butt
- tools/asset_forge/builds/decor_nov21_mg.py:1172 mg_supply_shelf
- tools/asset_forge/builds/decor_nov21_mg.py:1208 mg_wheelbarrow
- tools/asset_forge/builds/decor_nov21_mg.py:1238 mg_cookpot_tripod
- tools/asset_forge/builds/decor_nov21_mg.py:1269 mg_guard_cot
- tools/asset_forge/builds/decor_nov21_mg.py:1298 mg_mess_trestle
- tools/asset_forge/builds/decor_nov21_mg.py:1332 mg_lantern_post
- tools/asset_forge/builds/decor_nov21_mg.py:1356 mg_grain_bin
- tools/asset_forge/builds/decor_nov21_mg.py:1388 mg_tool_chest
- tools/asset_forge/builds/decor_nov21_mg.py:1418 mg_toll_table

## tools/asset_forge/builds/decor_nov21_mp.py (1244 lines) — Decor for the dungeon MOSSPROP WORKINGS (Nov 21): a small, abandoned, timber-propped working mine. Root wood
- tools/asset_forge/builds/decor_nov21_mp.py:55 BARK
- tools/asset_forge/builds/decor_nov21_mp.py:59 PLK
- tools/asset_forge/builds/decor_nov21_mp.py:63 DARK
- tools/asset_forge/builds/decor_nov21_mp.py:67 END
- tools/asset_forge/builds/decor_nov21_mp.py:71 ROCK
- tools/asset_forge/builds/decor_nov21_mp.py:75 IRON
- tools/asset_forge/builds/decor_nov21_mp.py:88 place
- tools/asset_forge/builds/decor_nov21_mp.py:106 low_z
- tools/asset_forge/builds/decor_nov21_mp.py:111 drop
- tools/asset_forge/builds/decor_nov21_mp.py:119 grain_uv
- tools/asset_forge/builds/decor_nov21_mp.py:135 G
- tools/asset_forge/builds/decor_nov21_mp.py:140 bvh
- tools/asset_forge/builds/decor_nov21_mp.py:146 rest
- tools/asset_forge/builds/decor_nov21_mp.py:150 post
- tools/asset_forge/builds/decor_nov21_mp.py:161 hewn
- tools/asset_forge/builds/decor_nov21_mp.py:167 peg
- tools/asset_forge/builds/decor_nov21_mp.py:173 hpeg
- tools/asset_forge/builds/decor_nov21_mp.py:178 board
- tools/asset_forge/builds/decor_nov21_mp.py:189 shelf
- tools/asset_forge/builds/decor_nov21_mp.py:199 wedge
- tools/asset_forge/builds/decor_nov21_mp.py:208 lathe
- tools/asset_forge/builds/decor_nov21_mp.py:218 splinters
- tools/asset_forge/builds/decor_nov21_mp.py:231 staves
- tools/asset_forge/builds/decor_nov21_mp.py:247 bucket
- tools/asset_forge/builds/decor_nov21_mp.py:259 mug
- tools/asset_forge/builds/decor_nov21_mp.py:267 lamp
- tools/asset_forge/builds/decor_nov21_mp.py:281 hung_lamp
- tools/asset_forge/builds/decor_nov21_mp.py:286 coil
- tools/asset_forge/builds/decor_nov21_mp.py:297 rubble
- tools/asset_forge/builds/decor_nov21_mp.py:335 chips
- tools/asset_forge/builds/decor_nov21_mp.py:350 k_even
- tools/asset_forge/builds/decor_nov21_mp.py:355 t_axe
- tools/asset_forge/builds/decor_nov21_mp.py:368 t_maul
- tools/asset_forge/builds/decor_nov21_mp.py:376 t_pick
- tools/asset_forge/builds/decor_nov21_mp.py:383 t_shovel
- tools/asset_forge/builds/decor_nov21_mp.py:394 t_bar
- tools/asset_forge/builds/decor_nov21_mp.py:400 t_hammer
- tools/asset_forge/builds/decor_nov21_mp.py:407 t_crosscut
- tools/asset_forge/builds/decor_nov21_mp.py:425 crate
- tools/asset_forge/builds/decor_nov21_mp.py:441 mp_wedge_rack
- tools/asset_forge/builds/decor_nov21_mp.py:465 mp_saw_wall
- tools/asset_forge/builds/decor_nov21_mp.py:505 mp_tag_board
- tools/asset_forge/builds/decor_nov21_mp.py:533 mp_lamp_shelf
- tools/asset_forge/builds/decor_nov21_mp.py:551 mp_rope_rack
- tools/asset_forge/builds/decor_nov21_mp.py:580 mp_auger_rack
- tools/asset_forge/builds/decor_nov21_mp.py:607 mp_bucket_hooks
- tools/asset_forge/builds/decor_nov21_mp.py:634 mp_lagging_burst
- tools/asset_forge/builds/decor_nov21_mp.py:673 sawbuck
- tools/asset_forge/builds/decor_nov21_mp.py:680 mp_saw_bench_cut
- tools/asset_forge/builds/decor_nov21_mp.py:698 mp_prop_cracked
- tools/asset_forge/builds/decor_nov21_mp.py:719 mp_collapsed_set
- tools/asset_forge/builds/decor_nov21_mp.py:741 mp_rest_corner
- tools/asset_forge/builds/decor_nov21_mp.py:769 mp_bucket_line
- tools/asset_forge/builds/decor_nov21_mp.py:784 mp_hewing_log
- tools/asset_forge/builds/decor_nov21_mp.py:813 mp_foreman_desk
- tools/asset_forge/builds/decor_nov21_mp.py:851 mp_prop_crib
- tools/asset_forge/builds/decor_nov21_mp.py:875 mp_prop_and_cap
- tools/asset_forge/builds/decor_nov21_mp.py:891 mp_door_set
- tools/asset_forge/builds/decor_nov21_mp.py:905 mp_shaft_windlass
- tools/asset_forge/builds/decor_nov21_mp.py:945 mp_hoist_tripod
- tools/asset_forge/builds/decor_nov21_mp.py:967 mp_sorting_table
- tools/asset_forge/builds/decor_nov21_mp.py:1003 mp_tool_shed
- tools/asset_forge/builds/decor_nov21_mp.py:1041 mp_bailing_tub
- tools/asset_forge/builds/decor_nov21_mp.py:1055 mp_bell_frame
- tools/asset_forge/builds/decor_nov21_mp.py:1079 mp_wedge_crate
- tools/asset_forge/builds/decor_nov21_mp.py:1099 mp_prop_trolley
- tools/asset_forge/builds/decor_nov21_mp.py:1139 mp_lagging_stack
- tools/asset_forge/builds/decor_nov21_mp.py:1158 mp_prop_rack
- tools/asset_forge/builds/decor_nov21_mp.py:1177 mp_tool_barrel
- tools/asset_forge/builds/decor_nov21_mp.py:1203 mp_nail_keg

## tools/asset_forge/builds/decor_nov21_op.py (1611 lines) — Decor for OLD PELL'S DIGGINGS (Nov 21): the private diggings of Old Pell, a stubborn, clever, half-mad old min
- tools/asset_forge/builds/decor_nov21_op.py:78 group
- tools/asset_forge/builds/decor_nov21_op.py:91 low_z
- tools/asset_forge/builds/decor_nov21_op.py:95 settle
- tools/asset_forge/builds/decor_nov21_op.py:103 turn
- tools/asset_forge/builds/decor_nov21_op.py:110 carve
- tools/asset_forge/builds/decor_nov21_op.py:139 groove
- tools/asset_forge/builds/decor_nov21_op.py:147 ink
- tools/asset_forge/builds/decor_nov21_op.py:155 rlog
- tools/asset_forge/builds/decor_nov21_op.py:166 board
- tools/asset_forge/builds/decor_nov21_op.py:179 peg
- tools/asset_forge/builds/decor_nov21_op.py:185 nail
- tools/asset_forge/builds/decor_nov21_op.py:189 hpeg
- tools/asset_forge/builds/decor_nov21_op.py:195 shelf
- tools/asset_forge/builds/decor_nov21_op.py:204 tag
- tools/asset_forge/builds/decor_nov21_op.py:211 arc_pts
- tools/asset_forge/builds/decor_nov21_op.py:215 jaw
- tools/asset_forge/builds/decor_nov21_op.py:232 helix
- tools/asset_forge/builds/decor_nov21_op.py:239 gear
- tools/asset_forge/builds/decor_nov21_op.py:252 lantern
- tools/asset_forge/builds/decor_nov21_op.py:270 boot
- tools/asset_forge/builds/decor_nov21_op.py:285 stump
- tools/asset_forge/builds/decor_nov21_op.py:289 stool3
- tools/asset_forge/builds/decor_nov21_op.py:300 page
- tools/asset_forge/builds/decor_nov21_op.py:317 tack
- tools/asset_forge/builds/decor_nov21_op.py:322 bell
- tools/asset_forge/builds/decor_nov21_op.py:332 barrel
- tools/asset_forge/builds/decor_nov21_op.py:346 coal_bits
- tools/asset_forge/builds/decor_nov21_op.py:354 spectacles
- tools/asset_forge/builds/decor_nov21_op.py:365 op_rock_shelf
- tools/asset_forge/builds/decor_nov21_op.py:408 op_bone_board
- tools/asset_forge/builds/decor_nov21_op.py:446 op_madness_board
- tools/asset_forge/builds/decor_nov21_op.py:494 op_trap_parts_rack
- tools/asset_forge/builds/decor_nov21_op.py:528 op_key_board
- tools/asset_forge/builds/decor_nov21_op.py:568 op_warning_plank
- tools/asset_forge/builds/decor_nov21_op.py:605 sheet
- tools/asset_forge/builds/decor_nov21_op.py:628 op_map_rack
- tools/asset_forge/builds/decor_nov21_op.py:683 op_pipe_rack
- tools/asset_forge/builds/decor_nov21_op.py:720 op_still
- tools/asset_forge/builds/decor_nov21_op.py:765 op_tinker_bench
- tools/asset_forge/builds/decor_nov21_op.py:822 op_trapmaker_table
- tools/asset_forge/builds/decor_nov21_op.py:868 op_cot
- tools/asset_forge/builds/decor_nov21_op.py:907 op_root_armchair
- tools/asset_forge/builds/decor_nov21_op.py:936 op_tumbler
- tools/asset_forge/builds/decor_nov21_op.py:983 op_sieve_stack
- tools/asset_forge/builds/decor_nov21_op.py:1023 op_hearth_tripod
- tools/asset_forge/builds/decor_nov21_op.py:1058 op_signpost
- tools/asset_forge/builds/decor_nov21_op.py:1098 op_spike_crate
- tools/asset_forge/builds/decor_nov21_op.py:1131 op_wire_spools
- tools/asset_forge/builds/decor_nov21_op.py:1162 op_ore_scale
- tools/asset_forge/builds/decor_nov21_op.py:1193 op_caught_boot
- tools/asset_forge/builds/decor_nov21_op.py:1220 op_diary_table
- tools/asset_forge/builds/decor_nov21_op.py:1260 op_x_marks_dig
- tools/asset_forge/builds/decor_nov21_op.py:1325 round_bell
- tools/asset_forge/builds/decor_nov21_op.py:1337 op_bell_tripwire
- tools/asset_forge/builds/decor_nov21_op.py:1369 op_barricade
- tools/asset_forge/builds/decor_nov21_op.py:1404 op_decoy_chest
- tools/asset_forge/builds/decor_nov21_op.py:1444 op_hat_on_pick
- tools/asset_forge/builds/decor_nov21_op.py:1472 op_rat_traps
- tools/asset_forge/builds/decor_nov21_op.py:1511 op_strongbox_pried
- tools/asset_forge/builds/decor_nov21_op.py:1547 op_watch_post

## tools/asset_forge/builds/decor_nov21_qb.py (1130 lines) — Decor set QB (Nov 21): THE QUIET BARROWS, a MEDIUM dungeon in cut stone (Stonehold style): the long, low buria
- tools/asset_forge/builds/decor_nov21_qb.py:70 sb
- tools/asset_forge/builds/decor_nov21_qb.py:74 drop
- tools/asset_forge/builds/decor_nov21_qb.py:80 ashlar
- tools/asset_forge/builds/decor_nov21_qb.py:105 wall_kit
- tools/asset_forge/builds/decor_nov21_qb.py:122 crest
- tools/asset_forge/builds/decor_nov21_qb.py:160 name_stone
- tools/asset_forge/builds/decor_nov21_qb.py:175 niche_trim
- tools/asset_forge/builds/decor_nov21_qb.py:190 r_at
- tools/asset_forge/builds/decor_nov21_qb.py:197 urn
- tools/asset_forge/builds/decor_nov21_qb.py:217 corbel
- tools/asset_forge/builds/decor_nov21_qb.py:223 oil_lamp
- tools/asset_forge/builds/decor_nov21_qb.py:235 lantern
- tools/asset_forge/builds/decor_nov21_qb.py:251 chips
- tools/asset_forge/builds/decor_nov21_qb.py:258 tokens
- tools/asset_forge/builds/decor_nov21_qb.py:264 spade
- tools/asset_forge/builds/decor_nov21_qb.py:277 pickaxe
- tools/asset_forge/builds/decor_nov21_qb.py:286 mallet
- tools/asset_forge/builds/decor_nov21_qb.py:293 chisel
- tools/asset_forge/builds/decor_nov21_qb.py:299 trowel
- tools/asset_forge/builds/decor_nov21_qb.py:306 tub
- tools/asset_forge/builds/decor_nov21_qb.py:317 barrel
- tools/asset_forge/builds/decor_nov21_qb.py:326 hammers_slab
- tools/asset_forge/builds/decor_nov21_qb.py:341 lay_flat
- tools/asset_forge/builds/decor_nov21_qb.py:348 qb_loculus_wall
- tools/asset_forge/builds/decor_nov21_qb.py:369 qb_loculus_open
- tools/asset_forge/builds/decor_nov21_qb.py:390 qb_loculus_collapsed
- tools/asset_forge/builds/decor_nov21_qb.py:430 qb_urn_shelves
- tools/asset_forge/builds/decor_nov21_qb.py:451 stele
- tools/asset_forge/builds/decor_nov21_qb.py:464 qb_crest_hammers
- tools/asset_forge/builds/decor_nov21_qb.py:480 qb_crest_mountain
- tools/asset_forge/builds/decor_nov21_qb.py:503 qb_lamp_alcove
- tools/asset_forge/builds/decor_nov21_qb.py:525 qb_candle_ledge
- tools/asset_forge/builds/decor_nov21_qb.py:546 qb_ossuary_wall
- tools/asset_forge/builds/decor_nov21_qb.py:574 real_bust
- tools/asset_forge/builds/decor_nov21_qb.py:591 bust
- tools/asset_forge/builds/decor_nov21_qb.py:603 qb_family_shrine
- tools/asset_forge/builds/decor_nov21_qb.py:626 qb_name_roll
- tools/asset_forge/builds/decor_nov21_qb.py:656 qb_digger_tool_wall
- tools/asset_forge/builds/decor_nov21_qb.py:686 spandrel
- tools/asset_forge/builds/decor_nov21_qb.py:697 voussoirs
- tools/asset_forge/builds/decor_nov21_qb.py:707 qb_sealed_passage
- tools/asset_forge/builds/decor_nov21_qb.py:742 qb_vault_gate
- tools/asset_forge/builds/decor_nov21_qb.py:782 qb_mourners_bench
- tools/asset_forge/builds/decor_nov21_qb.py:798 qb_floor_slab
- tools/asset_forge/builds/decor_nov21_qb.py:823 qb_cairn_grave
- tools/asset_forge/builds/decor_nov21_qb.py:847 headstone
- tools/asset_forge/builds/decor_nov21_qb.py:859 qb_headstone_row
- tools/asset_forge/builds/decor_nov21_qb.py:880 qb_urn_pedestal
- tools/asset_forge/builds/decor_nov21_qb.py:892 wheel
- tools/asset_forge/builds/decor_nov21_qb.py:902 qb_urn_cart
- tools/asset_forge/builds/decor_nov21_qb.py:928 qb_digger_rest
- tools/asset_forge/builds/decor_nov21_qb.py:953 qb_mason_bench
- tools/asset_forge/builds/decor_nov21_qb.py:977 qb_kneeler_stele
- tools/asset_forge/builds/decor_nov21_qb.py:992 qb_bier_trestles
- tools/asset_forge/builds/decor_nov21_qb.py:1009 qb_bone_chest
- tools/asset_forge/builds/decor_nov21_qb.py:1033 qb_waymarker
- tools/asset_forge/builds/decor_nov21_qb.py:1050 qb_token_pillar
- tools/asset_forge/builds/decor_nov21_qb.py:1067 qb_incense_stand
- tools/asset_forge/builds/decor_nov21_qb.py:1086 qb_wash_basin
- tools/asset_forge/builds/decor_nov21_qb.py:1097 qb_ancestor_bust

## tools/asset_forge/builds/decor_nov21_ru.py (1531 lines) — Decor group RU (Nov 21): what lies around inside the two surface-cave ruins, and what fits once they are rebui
- tools/asset_forge/builds/decor_nov21_ru.py:79 made
- tools/asset_forge/builds/decor_nov21_ru.py:87 place
- tools/asset_forge/builds/decor_nov21_ru.py:95 settle
- tools/asset_forge/builds/decor_nov21_ru.py:102 carve1
- tools/asset_forge/builds/decor_nov21_ru.py:109 top_cut
- tools/asset_forge/builds/decor_nov21_ru.py:116 gem_at
- tools/asset_forge/builds/decor_nov21_ru.py:125 hexa
- tools/asset_forge/builds/decor_nov21_ru.py:129 rodm
- tools/asset_forge/builds/decor_nov21_ru.py:133 stake
- tools/asset_forge/builds/decor_nov21_ru.py:142 splinters
- tools/asset_forge/builds/decor_nov21_ru.py:155 bolt
- tools/asset_forge/builds/decor_nov21_ru.py:184 lying_bolt
- tools/asset_forge/builds/decor_nov21_ru.py:191 wheel
- tools/asset_forge/builds/decor_nov21_ru.py:217 keg
- tools/asset_forge/builds/decor_nov21_ru.py:226 shield_round
- tools/asset_forge/builds/decor_nov21_ru.py:245 _tread
- tools/asset_forge/builds/decor_nov21_ru.py:262 rt_stair_landing_broken
- tools/asset_forge/builds/decor_nov21_ru.py:296 rt_lookout_brazier
- tools/asset_forge/builds/decor_nov21_ru.py:339 rt_signal_mirror_stand
- tools/asset_forge/builds/decor_nov21_ru.py:387 _stool
- tools/asset_forge/builds/decor_nov21_ru.py:395 rt_watch_table_map
- tools/asset_forge/builds/decor_nov21_ru.py:463 rt_arrow_slit_shutter
- tools/asset_forge/builds/decor_nov21_ru.py:529 bell_r
- tools/asset_forge/builds/decor_nov21_ru.py:537 rt_fallen_bell
- tools/asset_forge/builds/decor_nov21_ru.py:599 _spear
- tools/asset_forge/builds/decor_nov21_ru.py:611 rt_weapon_rack
- tools/asset_forge/builds/decor_nov21_ru.py:651 rt_water_cistern
- tools/asset_forge/builds/decor_nov21_ru.py:713 _lantern
- tools/asset_forge/builds/decor_nov21_ru.py:725 _key
- tools/asset_forge/builds/decor_nov21_ru.py:734 rt_watch_hooks
- tools/asset_forge/builds/decor_nov21_ru.py:792 rt_watch_roster_slab
- tools/asset_forge/builds/decor_nov21_ru.py:835 rt_arrow_crate_spill
- tools/asset_forge/builds/decor_nov21_ru.py:876 rt_map_tube_rack
- tools/asset_forge/builds/decor_nov21_ru.py:926 ro_stake_bundle
- tools/asset_forge/builds/decor_nov21_ru.py:959 ro_gate_wing_broken
- tools/asset_forge/builds/decor_nov21_ru.py:997 ro_supply_cart
- tools/asset_forge/builds/decor_nov21_ru.py:1048 ro_camp_cookery
- tools/asset_forge/builds/decor_nov21_ru.py:1109 ro_duty_board
- tools/asset_forge/builds/decor_nov21_ru.py:1169 ro_armour_bench
- tools/asset_forge/builds/decor_nov21_ru.py:1224 ro_archery_bale
- tools/asset_forge/builds/decor_nov21_ru.py:1253 ro_flag_pole
- tools/asset_forge/builds/decor_nov21_ru.py:1301 ro_ladder_platform
- tools/asset_forge/builds/decor_nov21_ru.py:1345 _fix_crossbow_clamp
- tools/asset_forge/builds/decor_nov21_ru.py:1377 ro_quiver_rack
- tools/asset_forge/builds/decor_nov21_ru.py:1428 ro_gate_bar_brackets
- tools/asset_forge/builds/decor_nov21_ru.py:1470 ro_palisade_section

## tools/asset_forge/builds/decor_nov21_rx.py (1431 lines) — Decor set RX (Nov 21): decor for two RUINS the player can rebuild.
- tools/asset_forge/builds/decor_nov21_rx.py:90 BRASS
- tools/asset_forge/builds/decor_nov21_rx.py:112 new_since
- tools/asset_forge/builds/decor_nov21_rx.py:116 along
- tools/asset_forge/builds/decor_nov21_rx.py:130 drop
- tools/asset_forge/builds/decor_nov21_rx.py:136 ring_mesh
- tools/asset_forge/builds/decor_nov21_rx.py:145 hoop
- tools/asset_forge/builds/decor_nov21_rx.py:154 rat
- tools/asset_forge/builds/decor_nov21_rx.py:162 staves
- tools/asset_forge/builds/decor_nov21_rx.py:187 head_boards
- tools/asset_forge/builds/decor_nov21_rx.py:199 cask
- tools/asset_forge/builds/decor_nov21_rx.py:217 tankard
- tools/asset_forge/builds/decor_nov21_rx.py:228 bucket
- tools/asset_forge/builds/decor_nov21_rx.py:240 mallet
- tools/asset_forge/builds/decor_nov21_rx.py:250 turned_hoop
- tools/asset_forge/builds/decor_nov21_rx.py:255 lie_stave
- tools/asset_forge/builds/decor_nov21_rx.py:272 rb_mash_tun
- tools/asset_forge/builds/decor_nov21_rx.py:312 rb_brew_kettle
- tools/asset_forge/builds/decor_nov21_rx.py:370 rb_fermenting_vats
- tools/asset_forge/builds/decor_nov21_rx.py:406 rb_vat_burst
- tools/asset_forge/builds/decor_nov21_rx.py:443 slat_tray
- tools/asset_forge/builds/decor_nov21_rx.py:457 rb_drying_rack
- tools/asset_forge/builds/decor_nov21_rx.py:521 rb_grain_quern
- tools/asset_forge/builds/decor_nov21_rx.py:562 rb_cask_bay
- tools/asset_forge/builds/decor_nov21_rx.py:605 rb_cooper_bench
- tools/asset_forge/builds/decor_nov21_rx.py:648 hollow_tube
- tools/asset_forge/builds/decor_nov21_rx.py:682 horn
- tools/asset_forge/builds/decor_nov21_rx.py:708 horn_bottom
- tools/asset_forge/builds/decor_nov21_rx.py:715 rb_horn_wall
- tools/asset_forge/builds/decor_nov21_rx.py:748 rb_feast_table_broken
- tools/asset_forge/builds/decor_nov21_rx.py:797 rb_recipe_board
- tools/asset_forge/builds/decor_nov21_rx.py:846 rb_cask_rolled
- tools/asset_forge/builds/decor_nov21_rx.py:878 lens_disc
- tools/asset_forge/builds/decor_nov21_rx.py:884 oil_jar
- tools/asset_forge/builds/decor_nov21_rx.py:904 open_book
- tools/asset_forge/builds/decor_nov21_rx.py:916 bobbin
- tools/asset_forge/builds/decor_nov21_rx.py:928 rs_oil_jar_stand
- tools/asset_forge/builds/decor_nov21_rx.py:959 rs_lens_workbench
- tools/asset_forge/builds/decor_nov21_rx.py:1004 rs_great_lens_cradle
- tools/asset_forge/builds/decor_nov21_rx.py:1046 rs_reflector_plates
- tools/asset_forge/builds/decor_nov21_rx.py:1083 rs_signal_shutters
- tools/asset_forge/builds/decor_nov21_rx.py:1115 rs_keeper_log_desk
- tools/asset_forge/builds/decor_nov21_rx.py:1146 rs_oil_hoist
- tools/asset_forge/builds/decor_nov21_rx.py:1189 chimney
- tools/asset_forge/builds/decor_nov21_rx.py:1196 rs_chimney_rack
- tools/asset_forge/builds/decor_nov21_rx.py:1228 rs_wick_board
- tools/asset_forge/builds/decor_nov21_rx.py:1268 rs_lantern_cage_fallen
- tools/asset_forge/builds/decor_nov21_rx.py:1317 rs_lens_shattered
- tools/asset_forge/builds/decor_nov21_rx.py:1369 rs_keeper_last_watch

## tools/asset_forge/builds/decor_nov21_th.py (1345 lines) — Decor set TH (Nov 21): the Tomb of Hald Ironbrow, a MEDIUM dungeon in cut stone (Stonehold style).
- tools/asset_forge/builds/decor_nov21_th.py:70 foot
- tools/asset_forge/builds/decor_nov21_th.py:75 new_since
- tools/asset_forge/builds/decor_nov21_th.py:79 apply_mods
- tools/asset_forge/builds/decor_nov21_th.py:87 carve
- tools/asset_forge/builds/decor_nov21_th.py:111 cy
- tools/asset_forge/builds/decor_nov21_th.py:116 gline
- tools/asset_forge/builds/decor_nov21_th.py:127 runes
- tools/asset_forge/builds/decor_nov21_th.py:143 helm_emblem
- tools/asset_forge/builds/decor_nov21_th.py:156 lathe
- tools/asset_forge/builds/decor_nov21_th.py:170 group
- tools/asset_forge/builds/decor_nov21_th.py:183 rotp
- tools/asset_forge/builds/decor_nov21_th.py:188 plinth
- tools/asset_forge/builds/decor_nov21_th.py:196 frame_band
- tools/asset_forge/builds/decor_nov21_th.py:205 helm
- tools/asset_forge/builds/decor_nov21_th.py:233 hammer
- tools/asset_forge/builds/decor_nov21_th.py:254 rough_chips
- tools/asset_forge/builds/decor_nov21_th.py:261 coal_heap
- tools/asset_forge/builds/decor_nov21_th.py:270 goblet
- tools/asset_forge/builds/decor_nov21_th.py:277 candle
- tools/asset_forge/builds/decor_nov21_th.py:286 pry_bar
- tools/asset_forge/builds/decor_nov21_th.py:295 round_shield
- tools/asset_forge/builds/decor_nov21_th.py:320 niche_block
- tools/asset_forge/builds/decor_nov21_th.py:339 panel_wall
- tools/asset_forge/builds/decor_nov21_th.py:347 flat_back
- tools/asset_forge/builds/decor_nov21_th.py:361 flat_hammer
- tools/asset_forge/builds/decor_nov21_th.py:369 bounds
- tools/asset_forge/builds/decor_nov21_th.py:374 ring_at
- tools/asset_forge/builds/decor_nov21_th.py:382 face
- tools/asset_forge/builds/decor_nov21_th.py:394 beard
- tools/asset_forge/builds/decor_nov21_th.py:412 real_dwarf
- tools/asset_forge/builds/decor_nov21_th.py:461 curl
- tools/asset_forge/builds/decor_nov21_th.py:467 palm
- tools/asset_forge/builds/decor_nov21_th.py:476 guard_figure
- tools/asset_forge/builds/decor_nov21_th.py:508 th_hald_tomb
- tools/asset_forge/builds/decor_nov21_th.py:558 th_brow_helm_plinth
- tools/asset_forge/builds/decor_nov21_th.py:570 th_armour_stand
- tools/asset_forge/builds/decor_nov21_th.py:604 th_hammer_rest
- tools/asset_forge/builds/decor_nov21_th.py:627 th_drinking_horn
- tools/asset_forge/builds/decor_nov21_th.py:652 th_honour_guard
- tools/asset_forge/builds/decor_nov21_th.py:658 th_guard_snapped
- tools/asset_forge/builds/decor_nov21_th.py:673 th_brazier_grand
- tools/asset_forge/builds/decor_nov21_th.py:694 th_brazier_toppled
- tools/asset_forge/builds/decor_nov21_th.py:715 th_mourning_banner
- tools/asset_forge/builds/decor_nov21_th.py:761 th_mourning_bell
- tools/asset_forge/builds/decor_nov21_th.py:799 fig_cuts
- tools/asset_forge/builds/decor_nov21_th.py:829 th_relief_battle
- tools/asset_forge/builds/decor_nov21_th.py:858 th_relief_forge
- tools/asset_forge/builds/decor_nov21_th.py:889 th_name_plaque
- tools/asset_forge/builds/decor_nov21_th.py:908 coin_pile
- tools/asset_forge/builds/decor_nov21_th.py:916 th_niche_coins
- tools/asset_forge/builds/decor_nov21_th.py:934 th_niche_candles
- tools/asset_forge/builds/decor_nov21_th.py:948 th_niche_looted
- tools/asset_forge/builds/decor_nov21_th.py:968 urn
- tools/asset_forge/builds/decor_nov21_th.py:977 th_urn_shelf
- tools/asset_forge/builds/decor_nov21_th.py:997 th_sealed_door
- tools/asset_forge/builds/decor_nov21_th.py:1037 th_door_fallen
- tools/asset_forge/builds/decor_nov21_th.py:1083 th_chest_looted
- tools/asset_forge/builds/decor_nov21_th.py:1111 axe
- tools/asset_forge/builds/decor_nov21_th.py:1124 th_weapon_rack
- tools/asset_forge/builds/decor_nov21_th.py:1145 th_shield_wall
- tools/asset_forge/builds/decor_nov21_th.py:1160 th_ash_urn
- tools/asset_forge/builds/decor_nov21_th.py:1176 mourner
- tools/asset_forge/builds/decor_nov21_th.py:1199 th_kneeling_mourner
- tools/asset_forge/builds/decor_nov21_th.py:1205 th_robber_pinned
- tools/asset_forge/builds/decor_nov21_th.py:1231 drum
- tools/asset_forge/builds/decor_nov21_th.py:1242 th_pillar_fallen
- tools/asset_forge/builds/decor_nov21_th.py:1260 th_mourning_bench
- tools/asset_forge/builds/decor_nov21_th.py:1274 dagger
- tools/asset_forge/builds/decor_nov21_th.py:1281 th_offering_table
- tools/asset_forge/builds/decor_nov21_th.py:1305 th_wall_lamp

## tools/asset_forge/builds/decor_nov21_vo.py (1470 lines) — Decor set VO (Nov 21): the Vigil of Orrin Stonejaw, a MEDIUM dungeon in cut stone (Stonehold style).
- tools/asset_forge/builds/decor_nov21_vo.py:76 czt
- tools/asset_forge/builds/decor_nov21_vo.py:81 gtop
- tools/asset_forge/builds/decor_nov21_vo.py:86 arcpts
- tools/asset_forge/builds/decor_nov21_vo.py:90 eye_sign
- tools/asset_forge/builds/decor_nov21_vo.py:105 arc_plate
- tools/asset_forge/builds/decor_nov21_vo.py:125 dwarf_form
- tools/asset_forge/builds/decor_nov21_vo.py:167 body_pts
- tools/asset_forge/builds/decor_nov21_vo.py:171 body_ring
- tools/asset_forge/builds/decor_nov21_vo.py:189 ring_r
- tools/asset_forge/builds/decor_nov21_vo.py:196 lame_row
- tools/asset_forge/builds/decor_nov21_vo.py:228 two_mat
- tools/asset_forge/builds/decor_nov21_vo.py:237 hollow_lathe
- tools/asset_forge/builds/decor_nov21_vo.py:250 hollow_horn
- tools/asset_forge/builds/decor_nov21_vo.py:279 jaw_helm
- tools/asset_forge/builds/decor_nov21_vo.py:343 hourglass
- tools/asset_forge/builds/decor_nov21_vo.py:365 book_flat
- tools/asset_forge/builds/decor_nov21_vo.py:377 book_stand
- tools/asset_forge/builds/decor_nov21_vo.py:387 open_log
- tools/asset_forge/builds/decor_nov21_vo.py:400 inkpot_quill
- tools/asset_forge/builds/decor_nov21_vo.py:408 lantern
- tools/asset_forge/builds/decor_nov21_vo.py:424 vfig
- tools/asset_forge/builds/decor_nov21_vo.py:474 round_door_cuts
- tools/asset_forge/builds/decor_nov21_vo.py:492 hand_cuts
- tools/asset_forge/builds/decor_nov21_vo.py:502 iron_bar
- tools/asset_forge/builds/decor_nov21_vo.py:515 horn
- tools/asset_forge/builds/decor_nov21_vo.py:542 chisel_mallet
- tools/asset_forge/builds/decor_nov21_vo.py:553 vo_vigil_brazier
- tools/asset_forge/builds/decor_nov21_vo.py:579 vo_brazier_cold
- tools/asset_forge/builds/decor_nov21_vo.py:619 vo_lookout_seat
- tools/asset_forge/builds/decor_nov21_vo.py:641 vo_spyhole_wall
- tools/asset_forge/builds/decor_nov21_vo.py:675 vo_signal_horn
- tools/asset_forge/builds/decor_nov21_vo.py:695 vo_vigil_candles
- tools/asset_forge/builds/decor_nov21_vo.py:712 vo_kneeling_stone
- tools/asset_forge/builds/decor_nov21_vo.py:743 vo_oath_tablet
- tools/asset_forge/builds/decor_nov21_vo.py:767 vo_prayer_tablets
- tools/asset_forge/builds/decor_nov21_vo.py:785 vo_sealed_passage
- tools/asset_forge/builds/decor_nov21_vo.py:822 vo_bar_rack
- tools/asset_forge/builds/decor_nov21_vo.py:845 vo_jawhelm_stand
- tools/asset_forge/builds/decor_nov21_vo.py:861 mannequin
- tools/asset_forge/builds/decor_nov21_vo.py:867 pauldron
- tools/asset_forge/builds/decor_nov21_vo.py:880 vo_armour_stand
- tools/asset_forge/builds/decor_nov21_vo.py:932 vo_warning_relief
- tools/asset_forge/builds/decor_nov21_vo.py:964 vo_relief_oath
- tools/asset_forge/builds/decor_nov21_vo.py:983 vo_relief_last_watch
- tools/asset_forge/builds/decor_nov21_vo.py:1009 vo_log_lectern
- tools/asset_forge/builds/decor_nov21_vo.py:1034 vo_log_shelf
- tools/asset_forge/builds/decor_nov21_vo.py:1080 vo_hourglass_stand
- tools/asset_forge/builds/decor_nov21_vo.py:1100 vo_tally_wall
- tools/asset_forge/builds/decor_nov21_vo.py:1122 vo_final_vigil
- tools/asset_forge/builds/decor_nov21_vo.py:1171 horn_stand
- tools/asset_forge/builds/decor_nov21_vo.py:1183 vo_horn_fallen
- tools/asset_forge/builds/decor_nov21_vo.py:1208 vo_bar_snapped
- tools/asset_forge/builds/decor_nov21_vo.py:1249 vo_claw_marks
- tools/asset_forge/builds/decor_nov21_vo.py:1279 vo_dropped_lantern
- tools/asset_forge/builds/decor_nov21_vo.py:1313 vo_oil_niche
- tools/asset_forge/builds/decor_nov21_vo.py:1336 vo_candle_rack
- tools/asset_forge/builds/decor_nov21_vo.py:1365 vo_wall_brazier
- tools/asset_forge/builds/decor_nov21_vo.py:1391 vo_axe_rest
- tools/asset_forge/builds/decor_nov21_vo.py:1416 vo_orrin_bust

## tools/asset_forge/builds/drip_bucket.py (21 lines) — Drip Bucket (folder: stations): a wooden bucket with iron hoops and a handle, full of clear water.

## tools/asset_forge/builds/dungeon_barrows.py (346 lines) — The Quiet Barrows (F906 step 3, Nov 30): the rolling boulder trap and its soft landing.
- tools/asset_forge/builds/dungeon_barrows.py:26 tinted
- tools/asset_forge/builds/dungeon_barrows.py:51 blob
- tools/asset_forge/builds/dungeon_barrows.py:78 trap_roll_boulder
- tools/asset_forge/builds/dungeon_barrows.py:98 _hole_outline
- tools/asset_forge/builds/dungeon_barrows.py:103 barrow_boulder_hole
- tools/asset_forge/builds/dungeon_barrows.py:135 _tile
- tools/asset_forge/builds/dungeon_barrows.py:157 barrow_groove
- tools/asset_forge/builds/dungeon_barrows.py:161 barrow_groove_loose
- tools/asset_forge/builds/dungeon_barrows.py:166 barrow_soft_heap
- tools/asset_forge/builds/dungeon_barrows.py:201 root
- tools/asset_forge/builds/dungeon_barrows.py:214 barrow_wall_roots
- tools/asset_forge/builds/dungeon_barrows.py:248 _spill_h
- tools/asset_forge/builds/dungeon_barrows.py:252 barrow_earth_spill
- tools/asset_forge/builds/dungeon_barrows.py:278 barrow_moss_bed

## tools/asset_forge/builds/dungeon_brassgate.py (218 lines) — The Brassgate Vault (F975 step 4, Nov 30): "grand + brass" polish (owner, Nov 28: brass doors, brass lock face
- tools/asset_forge/builds/dungeon_brassgate.py:33 _arc_end
- tools/asset_forge/builds/dungeon_brassgate.py:38 _ring_face
- tools/asset_forge/builds/dungeon_brassgate.py:62 brass_door_ring
- tools/asset_forge/builds/dungeon_brassgate.py:85 brass_lock_face
- tools/asset_forge/builds/dungeon_brassgate.py:129 brass_wall_band
- tools/asset_forge/builds/dungeon_brassgate.py:158 coin_spill
- tools/asset_forge/builds/dungeon_brassgate.py:178 coin_trail

## tools/asset_forge/builds/dungeon_cinderhold_traps.py (352 lines) — Cinderhold Foundry's star traps (F988 build step 2, Dec 3): the models the dungeon adds to the forge traps
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:65 cinder_girder
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:82 _lid_plate
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:90 mould_lid
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:145 mould_lid_cracked
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:149 trap_chain_drop
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:214 _slope_box
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:222 trap_ash_fold
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:269 trap_chest_spikes_brick
- tools/asset_forge/builds/dungeon_cinderhold_traps.py:303 trap_slag_barrel

## tools/asset_forge/builds/dungeon_forge_traps.py (993 lines) — The forge traps (F984, Nov 29: The Hammerfall Works, build step 2; shared with Emberdeep, the Shieldbearers, C
- tools/asset_forge/builds/dungeon_forge_traps.py:57 iron
- tools/asset_forge/builds/dungeon_forge_traps.py:61 rivet
- tools/asset_forge/builds/dungeon_forge_traps.py:65 chain_line
- tools/asset_forge/builds/dungeon_forge_traps.py:92 vchain
- tools/asset_forge/builds/dungeon_forge_traps.py:97 girder
- tools/asset_forge/builds/dungeon_forge_traps.py:110 anvil
- tools/asset_forge/builds/dungeon_forge_traps.py:128 trap_swing_anvil
- tools/asset_forge/builds/dungeon_forge_traps.py:161 blade
- tools/asset_forge/builds/dungeon_forge_traps.py:203 trap_pendulum_blade
- tools/asset_forge/builds/dungeon_forge_traps.py:239 spiked_ball
- tools/asset_forge/builds/dungeon_forge_traps.py:257 trap_spiked_flail
- tools/asset_forge/builds/dungeon_forge_traps.py:297 bowl
- tools/asset_forge/builds/dungeon_forge_traps.py:319 coal_heap
- tools/asset_forge/builds/dungeon_forge_traps.py:338 ember_spill
- tools/asset_forge/builds/dungeon_forge_traps.py:419 trap_tipping_brazier
- tools/asset_forge/builds/dungeon_forge_traps.py:452 trap_plank_drop
- tools/asset_forge/builds/dungeon_forge_traps.py:500 gear_piece
- tools/asset_forge/builds/dungeon_forge_traps.py:546 round_stone
- tools/asset_forge/builds/dungeon_forge_traps.py:564 trough_gear_teeth
- tools/asset_forge/builds/dungeon_forge_traps.py:589 trap_tipping_brazier_low
- tools/asset_forge/builds/dungeon_forge_traps.py:593 trap_swing_crucible
- tools/asset_forge/builds/dungeon_forge_traps.py:630 loft
- tools/asset_forge/builds/dungeon_forge_traps.py:645 _cut_rect
- tools/asset_forge/builds/dungeon_forge_traps.py:651 smith_anvil
- tools/asset_forge/builds/dungeon_forge_traps.py:691 trap_roll_anvil
- tools/asset_forge/builds/dungeon_forge_traps.py:747 ember_anvil_ruts
- tools/asset_forge/builds/dungeon_forge_traps.py:766 molten_pool
- tools/asset_forge/builds/dungeon_forge_traps.py:783 slag_bed
- tools/asset_forge/builds/dungeon_forge_traps.py:816 cog
- tools/asset_forge/builds/dungeon_forge_traps.py:852 _spokes
- tools/asset_forge/builds/dungeon_forge_traps.py:857 gear_bolt
- tools/asset_forge/builds/dungeon_forge_traps.py:865 gear_roller
- tools/asset_forge/builds/dungeon_forge_traps.py:884 _arrow
- tools/asset_forge/builds/dungeon_forge_traps.py:898 flail_scrape_ring
- tools/asset_forge/builds/dungeon_forge_traps.py:924 trap_murder_holes
- tools/asset_forge/builds/dungeon_forge_traps.py:962 murder_hole_arrows

## tools/asset_forge/builds/dungeon_hammerfall_wreck.py (345 lines) — The Hammerfall Works' wrecked giants (F984 step 6, Dec 1: "grand but wrecked"; owner picked the broken giant a
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:43 _new_since
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:47 _turn
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:55 rubble
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:64 _sec
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:78 _moved
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:85 crack_face
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:96 _half
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:120 hw_giant_anvil
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:172 big_arc
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:208 gear_wheel
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:240 hw_giant_gear_leaning
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:260 _floor
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:268 hw_giant_gear_sunk
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:288 hw_giant_gear_fallen
- tools/asset_forge/builds/dungeon_hammerfall_wreck.py:299 clip_floor

## tools/asset_forge/builds/dungeon_junk.py (1965 lines) — Dungeon junk (owner's picks, Nov 20, 2026): small floor models just for looks, lying along walls and in corner
- tools/asset_forge/builds/dungeon_junk.py:66 meshes
- tools/asset_forge/builds/dungeon_junk.py:70 tinted
- tools/asset_forge/builds/dungeon_junk.py:92 BONE
- tools/asset_forge/builds/dungeon_junk.py:96 BRASS
- tools/asset_forge/builds/dungeon_junk.py:100 STEEL
- tools/asset_forge/builds/dungeon_junk.py:104 DARK
- tools/asset_forge/builds/dungeon_junk.py:108 lump
- tools/asset_forge/builds/dungeon_junk.py:122 rod
- tools/asset_forge/builds/dungeon_junk.py:152 slab
- tools/asset_forge/builds/dungeon_junk.py:171 turn
- tools/asset_forge/builds/dungeon_junk.py:184 jag
- tools/asset_forge/builds/dungeon_junk.py:191 long_bone
- tools/asset_forge/builds/dungeon_junk.py:204 skull
- tools/asset_forge/builds/dungeon_junk.py:221 junk_bones
- tools/asset_forge/builds/dungeon_junk.py:234 junk_sword_snapped
- tools/asset_forge/builds/dungeon_junk.py:258 junk_axe_head
- tools/asset_forge/builds/dungeon_junk.py:292 splinters
- tools/asset_forge/builds/dungeon_junk.py:308 junk_spear_broken
- tools/asset_forge/builds/dungeon_junk.py:328 board_slab
- tools/asset_forge/builds/dungeon_junk.py:335 board_poly
- tools/asset_forge/builds/dungeon_junk.py:352 arc_band
- tools/asset_forge/builds/dungeon_junk.py:370 shield
- tools/asset_forge/builds/dungeon_junk.py:428 junk_shield_wood
- tools/asset_forge/builds/dungeon_junk.py:432 junk_shield_iron
- tools/asset_forge/builds/dungeon_junk.py:437 rubble_board
- tools/asset_forge/builds/dungeon_junk.py:447 junk_rubble_wood
- tools/asset_forge/builds/dungeon_junk.py:461 _footprint
- tools/asset_forge/builds/dungeon_junk.py:468 _overlap
- tools/asset_forge/builds/dungeon_junk.py:481 rubble_pile
- tools/asset_forge/builds/dungeon_junk.py:521 rag
- tools/asset_forge/builds/dungeon_junk.py:565 junk_rags
- tools/asset_forge/builds/dungeon_junk.py:598 rags_pair
- tools/asset_forge/builds/dungeon_junk.py:619 dull
- tools/asset_forge/builds/dungeon_junk.py:633 GLASS
- tools/asset_forge/builds/dungeon_junk.py:645 RUST
- tools/asset_forge/builds/dungeon_junk.py:649 bolt
- tools/asset_forge/builds/dungeon_junk.py:654 junk_pickaxe_broken
- tools/asset_forge/builds/dungeon_junk.py:683 junk_shovel_bent
- tools/asset_forge/builds/dungeon_junk.py:711 hewn_beam
- tools/asset_forge/builds/dungeon_junk.py:820 beam_band
- tools/asset_forge/builds/dungeon_junk.py:842 junk_beam_snapped
- tools/asset_forge/builds/dungeon_junk.py:865 junk_helmet
- tools/asset_forge/builds/dungeon_junk.py:906 junk_lantern
- tools/asset_forge/builds/dungeon_junk.py:937 spin
- tools/asset_forge/builds/dungeon_junk.py:950 drop
- tools/asset_forge/builds/dungeon_junk.py:963 lathe
- tools/asset_forge/builds/dungeon_junk.py:993 urn_body
- tools/asset_forge/builds/dungeon_junk.py:1009 junk_urns
- tools/asset_forge/builds/dungeon_junk.py:1019 shard
- tools/asset_forge/builds/dungeon_junk.py:1027 smashed_urn
- tools/asset_forge/builds/dungeon_junk.py:1071 lid_on_floor
- tools/asset_forge/builds/dungeon_junk.py:1079 urn_broken
- tools/asset_forge/builds/dungeon_junk.py:1116 plait
- tools/asset_forge/builds/dungeon_junk.py:1130 junk_statue_head
- tools/asset_forge/builds/dungeon_junk.py:1161 sheet
- tools/asset_forge/builds/dungeon_junk.py:1182 tube
- tools/asset_forge/builds/dungeon_junk.py:1203 ring
- tools/asset_forge/builds/dungeon_junk.py:1219 old_helm
- tools/asset_forge/builds/dungeon_junk.py:1272 plate_w
- tools/asset_forge/builds/dungeon_junk.py:1278 plate_pt
- tools/asset_forge/builds/dungeon_junk.py:1290 chest_plate
- tools/asset_forge/builds/dungeon_junk.py:1339 pauldron
- tools/asset_forge/builds/dungeon_junk.py:1357 vambrace
- tools/asset_forge/builds/dungeon_junk.py:1374 junk_armour_pile
- tools/asset_forge/builds/dungeon_junk.py:1387 coffin_w
- tools/asset_forge/builds/dungeon_junk.py:1394 junk_coffin_lid
- tools/asset_forge/builds/dungeon_junk.py:1459 wavy
- tools/asset_forge/builds/dungeon_junk.py:1471 slag_lump
- tools/asset_forge/builds/dungeon_junk.py:1487 junk_slag
- tools/asset_forge/builds/dungeon_junk.py:1501 junk_tongs_hammer
- tools/asset_forge/builds/dungeon_junk.py:1543 crucible_piece
- tools/asset_forge/builds/dungeon_junk.py:1563 junk_crucible_mould
- tools/asset_forge/builds/dungeon_junk.py:1586 junk_scrap
- tools/asset_forge/builds/dungeon_junk.py:1619 junk_rubble_brick
- tools/asset_forge/builds/dungeon_junk.py:1661 CHAR
- tools/asset_forge/builds/dungeon_junk.py:1666 ASH
- tools/asset_forge/builds/dungeon_junk.py:1670 flat_lump
- tools/asset_forge/builds/dungeon_junk.py:1684 stick
- tools/asset_forge/builds/dungeon_junk.py:1721 junk_campfire_cold
- tools/asset_forge/builds/dungeon_junk.py:1756 bed_height
- tools/asset_forge/builds/dungeon_junk.py:1761 cloth_rect
- tools/asset_forge/builds/dungeon_junk.py:1803 junk_bedroll_rotten
- tools/asset_forge/builds/dungeon_junk.py:1835 junk_torch_dropped
- tools/asset_forge/builds/dungeon_junk.py:1863 junk_cookpot_tipped
- tools/asset_forge/builds/dungeon_junk.py:1910 settle

## tools/asset_forge/builds/dungeon_mine.py (712 lines) — Lampwick Drift's mine set (dungeon 2, owner Nov 20, 2026: "new assets by type of dungeon"). Built from the sam
- tools/asset_forge/builds/dungeon_mine.py:62 board
- tools/asset_forge/builds/dungeon_mine.py:69 iron
- tools/asset_forge/builds/dungeon_mine.py:73 nail
- tools/asset_forge/builds/dungeon_mine.py:78 rail_lane
- tools/asset_forge/builds/dungeon_mine.py:106 side_prism
- tools/asset_forge/builds/dungeon_mine.py:116 rail_wedge
- tools/asset_forge/builds/dungeon_mine.py:135 rail_buffer
- tools/asset_forge/builds/dungeon_mine.py:156 trap_cart
- tools/asset_forge/builds/dungeon_mine.py:212 bake
- tools/asset_forge/builds/dungeon_mine.py:220 big_stone
- tools/asset_forge/builds/dungeon_mine.py:239 trap_swing_boulder
- tools/asset_forge/builds/dungeon_mine.py:273 jaw
- tools/asset_forge/builds/dungeon_mine.py:309 trap_bear_jaws
- tools/asset_forge/builds/dungeon_mine.py:333 trap_tripwire_wall
- tools/asset_forge/builds/dungeon_mine.py:378 tripwire
- tools/asset_forge/builds/dungeon_mine.py:390 spike_floor
- tools/asset_forge/builds/dungeon_mine.py:426 trap_chest_spikes
- tools/asset_forge/builds/dungeon_mine.py:456 tri_prism
- tools/asset_forge/builds/dungeon_mine.py:468 mine_lamp
- tools/asset_forge/builds/dungeon_mine.py:513 rubble_ore
- tools/asset_forge/builds/dungeon_mine.py:596 groove_paint
- tools/asset_forge/builds/dungeon_mine.py:611 floor_grooved
- tools/asset_forge/builds/dungeon_mine.py:643 heal_fountain

## tools/asset_forge/builds/dungeon_orrin.py (986 lines) — The Vigil of Orrin Stonejaw (F980 step 3, Nov 30): the three new traps the owner picked (2026-11-28-orrin-deci
- tools/asset_forge/builds/dungeon_orrin.py:44 meshes
- tools/asset_forge/builds/dungeon_orrin.py:48 gbox
- tools/asset_forge/builds/dungeon_orrin.py:55 about
- tools/asset_forge/builds/dungeon_orrin.py:71 _flat
- tools/asset_forge/builds/dungeon_orrin.py:79 _hits
- tools/asset_forge/builds/dungeon_orrin.py:84 _cut_slabs
- tools/asset_forge/builds/dungeon_orrin.py:107 _split
- tools/asset_forge/builds/dungeon_orrin.py:129 _crack
- tools/asset_forge/builds/dungeon_orrin.py:150 _crack_paths
- tools/asset_forge/builds/dungeon_orrin.py:171 _tip_toward
- tools/asset_forge/builds/dungeon_orrin.py:182 _soil
- tools/asset_forge/builds/dungeon_orrin.py:192 _crumbs
- tools/asset_forge/builds/dungeon_orrin.py:199 _settle
- tools/asset_forge/builds/dungeon_orrin.py:235 floor_crumbling_brick
- tools/asset_forge/builds/dungeon_orrin.py:311 _chunks
- tools/asset_forge/builds/dungeon_orrin.py:346 save_parts
- tools/asset_forge/builds/dungeon_orrin.py:385 floor_crumbling_flagstone
- tools/asset_forge/builds/dungeon_orrin.py:485 floor_broken_flagstone
- tools/asset_forge/builds/dungeon_orrin.py:491 _ledge_rubble
- tools/asset_forge/builds/dungeon_orrin.py:506 trap_topple_wall
- tools/asset_forge/builds/dungeon_orrin.py:552 _clip
- tools/asset_forge/builds/dungeon_orrin.py:576 _bake
- tools/asset_forge/builds/dungeon_orrin.py:587 trap_push_wall_brick
- tools/asset_forge/builds/dungeon_orrin.py:644 save_frame_block
- tools/asset_forge/builds/dungeon_orrin.py:682 trap_roll_bell
- tools/asset_forge/builds/dungeon_orrin.py:691 orrin_bell_scrapes
- tools/asset_forge/builds/dungeon_orrin.py:716 _th
- tools/asset_forge/builds/dungeon_orrin.py:721 rune_glow
- tools/asset_forge/builds/dungeon_orrin.py:726 lit_cuts
- tools/asset_forge/builds/dungeon_orrin.py:735 orrin_rune_band
- tools/asset_forge/builds/dungeon_orrin.py:750 orrin_wall_bell
- tools/asset_forge/builds/dungeon_orrin.py:775 _cloth
- tools/asset_forge/builds/dungeon_orrin.py:788 _cord
- tools/asset_forge/builds/dungeon_orrin.py:803 _robe
- tools/asset_forge/builds/dungeon_orrin.py:875 orrin_robe_pegs
- tools/asset_forge/builds/dungeon_orrin.py:892 orrin_candles_lit
- tools/asset_forge/builds/dungeon_orrin.py:904 orrin_rune_circle

## tools/asset_forge/builds/dungeon_pell.py (208 lines) — Old Pell's Diggings' new pieces (dungeon 3, owner Nov 20, 2026: "build whatever you need for Dungeon 3"). Buil
- tools/asset_forge/builds/dungeon_pell.py:51 boards_between
- tools/asset_forge/builds/dungeon_pell.py:63 trap_spear_wall
- tools/asset_forge/builds/dungeon_pell.py:105 trap_push_wall
- tools/asset_forge/builds/dungeon_pell.py:130 floor_scrape
- tools/asset_forge/builds/dungeon_pell.py:141 lift_platform
- tools/asset_forge/builds/dungeon_pell.py:172 lift_winch

## tools/asset_forge/builds/dungeon_portcullis.py (187 lines) — The Tomb of Hald Ironbrow's portcullis (F843, Nov 25): the Honour Chapel's ambush gate. When you walk in on th
- tools/asset_forge/builds/dungeon_portcullis.py:42 meshes
- tools/asset_forge/builds/dungeon_portcullis.py:46 iron
- tools/asset_forge/builds/dungeon_portcullis.py:50 rust
- tools/asset_forge/builds/dungeon_portcullis.py:55 old_iron
- tools/asset_forge/builds/dungeon_portcullis.py:59 half_w
- tools/asset_forge/builds/dungeon_portcullis.py:63 rim
- tools/asset_forge/builds/dungeon_portcullis.py:88 gate
- tools/asset_forge/builds/dungeon_portcullis.py:117 save
- tools/asset_forge/builds/dungeon_portcullis.py:156 pictures

## tools/asset_forge/builds/dungeon_press.py (161 lines) — The great press (F984, Nov 30: The Hammerfall Works, build step 3; sheet docs/art/dungeon-model-sheets/trap_pr
- tools/asset_forge/builds/dungeon_press.py:48 trap_press

## tools/asset_forge/builds/dungeon_rootwood.py (1192 lines) — Dungeon traps in root wood, batch 2 (owner, Nov 19, 2026: dungeons, docs/decisions/2026-11-19-dungeons.md: "al
- tools/asset_forge/builds/dungeon_rootwood.py:49 meshes
- tools/asset_forge/builds/dungeon_rootwood.py:54 dart_plate
- tools/asset_forge/builds/dungeon_rootwood.py:68 bore
- tools/asset_forge/builds/dungeon_rootwood.py:83 dart_wall
- tools/asset_forge/builds/dungeon_rootwood.py:119 floor_break
- tools/asset_forge/builds/dungeon_rootwood.py:148 board_groups
- tools/asset_forge/builds/dungeon_rootwood.py:174 chain_hanging
- tools/asset_forge/builds/dungeon_rootwood.py:180 chain
- tools/asset_forge/builds/dungeon_rootwood.py:191 crusher
- tools/asset_forge/builds/dungeon_rootwood.py:238 rope
- tools/asset_forge/builds/dungeon_rootwood.py:244 bridge
- tools/asset_forge/builds/dungeon_rootwood.py:295 entrance
- tools/asset_forge/builds/dungeon_rootwood.py:325 loot_door
- tools/asset_forge/builds/dungeon_rootwood.py:373 gate_round
- tools/asset_forge/builds/dungeon_rootwood.py:401 lever
- tools/asset_forge/builds/dungeon_rootwood.py:423 lift_post
- tools/asset_forge/builds/dungeon_rootwood.py:433 railing_broken
- tools/asset_forge/builds/dungeon_rootwood.py:463 vprism
- tools/asset_forge/builds/dungeon_rootwood.py:474 jag
- tools/asset_forge/builds/dungeon_rootwood.py:479 crack_line
- tools/asset_forge/builds/dungeon_rootwood.py:484 split_board
- tools/asset_forge/builds/dungeon_rootwood.py:491 wall_frame3
- tools/asset_forge/builds/dungeon_rootwood.py:501 wall_cracked
- tools/asset_forge/builds/dungeon_rootwood.py:551 wall_old
- tools/asset_forge/builds/dungeon_rootwood.py:592 floor_old
- tools/asset_forge/builds/dungeon_rootwood.py:627 chisel_slab
- tools/asset_forge/builds/dungeon_rootwood.py:659 floor_loose_stone
- tools/asset_forge/builds/dungeon_rootwood.py:700 rot_x
- tools/asset_forge/builds/dungeon_rootwood.py:713 wall_broken
- tools/asset_forge/builds/dungeon_rootwood.py:740 recipe_stand
- tools/asset_forge/builds/dungeon_rootwood.py:773 parchment
- tools/asset_forge/builds/dungeon_rootwood.py:804 recipe_scroll
- tools/asset_forge/builds/dungeon_rootwood.py:851 bridge_posts
- tools/asset_forge/builds/dungeon_rootwood.py:876 age_paint
- tools/asset_forge/builds/dungeon_rootwood.py:919 prop_old
- tools/asset_forge/builds/dungeon_rootwood.py:939 brace_old
- tools/asset_forge/builds/dungeon_rootwood.py:956 beam_old
- tools/asset_forge/builds/dungeon_rootwood.py:971 _mine_feet
- tools/asset_forge/builds/dungeon_rootwood.py:975 _lagging
- tools/asset_forge/builds/dungeon_rootwood.py:982 mine_frame
- tools/asset_forge/builds/dungeon_rootwood.py:997 mine_frame_cracked
- tools/asset_forge/builds/dungeon_rootwood.py:1019 mine_frame_fallen
- tools/asset_forge/builds/dungeon_rootwood.py:1033 shaft_collar
- tools/asset_forge/builds/dungeon_rootwood.py:1051 shaft_ring
- tools/asset_forge/builds/dungeon_rootwood.py:1075 rope_slide
- tools/asset_forge/builds/dungeon_rootwood.py:1095 save_parts
- tools/asset_forge/builds/dungeon_rootwood.py:1134 pictures
- tools/asset_forge/builds/dungeon_rootwood.py:1140 entrance_wood_grand

## tools/asset_forge/builds/dungeon_signpost.py (106 lines) — The dungeon signpost (F844, owner Nov 25: "a sign at each dungeon's door: how hard it is and which recipe is i
- tools/asset_forge/builds/dungeon_signpost.py:33 names
- tools/asset_forge/builds/dungeon_signpost.py:37 bark
- tools/asset_forge/builds/dungeon_signpost.py:41 plank
- tools/asset_forge/builds/dungeon_signpost.py:45 signpost

## tools/asset_forge/builds/dungeon_stonehold.py (730 lines) — The Tomb of Hald Ironbrow's own stone and iron pieces (owner's play test, Nov 25: "it should look like a dark 
- tools/asset_forge/builds/dungeon_stonehold.py:65 meshes
- tools/asset_forge/builds/dungeon_stonehold.py:69 iron
- tools/asset_forge/builds/dungeon_stonehold.py:73 dark_stone
- tools/asset_forge/builds/dungeon_stonehold.py:77 tag
- tools/asset_forge/builds/dungeon_stonehold.py:82 bar
- tools/asset_forge/builds/dungeon_stonehold.py:92 bore
- tools/asset_forge/builds/dungeon_stonehold.py:106 entrance_stone
- tools/asset_forge/builds/dungeon_stonehold.py:146 rim
- tools/asset_forge/builds/dungeon_stonehold.py:166 gate_iron
- tools/asset_forge/builds/dungeon_stonehold.py:196 lever_iron
- tools/asset_forge/builds/dungeon_stonehold.py:218 wall_cracked_stone
- tools/asset_forge/builds/dungeon_stonehold.py:279 spike_floor_stone
- tools/asset_forge/builds/dungeon_stonehold.py:303 trap_chest_spikes_stone
- tools/asset_forge/builds/dungeon_stonehold.py:325 floor_loose_flagstone
- tools/asset_forge/builds/dungeon_stonehold.py:358 tilt_x
- tools/asset_forge/builds/dungeon_stonehold.py:371 recipe_stand_stone
- tools/asset_forge/builds/dungeon_stonehold.py:390 bore_z
- tools/asset_forge/builds/dungeon_stonehold.py:404 trap_tripwire_wall_stone
- tools/asset_forge/builds/dungeon_stonehold.py:446 tripwire_iron
- tools/asset_forge/builds/dungeon_stonehold.py:459 _cut_courses
- tools/asset_forge/builds/dungeon_stonehold.py:481 trap_crossbow_wall_stone
- tools/asset_forge/builds/dungeon_stonehold.py:515 trap_push_wall_stone
- tools/asset_forge/builds/dungeon_stonehold.py:536 trap_spear_wall_stone
- tools/asset_forge/builds/dungeon_stonehold.py:577 trap_floor_spikes_stone
- tools/asset_forge/builds/dungeon_stonehold.py:593 glyph
- tools/asset_forge/builds/dungeon_stonehold.py:601 entrance_stone_grand
- tools/asset_forge/builds/dungeon_stonehold.py:661 save

## tools/asset_forge/builds/dungeon_traps.py (149 lines) — Dungeon traps, batch 1 (owner, Nov 19, 2026: dungeons, docs/decisions/2026-11-19-dungeons.md): falling stalact
- tools/asset_forge/builds/dungeon_traps.py:38 cracked_skin
- tools/asset_forge/builds/dungeon_traps.py:46 drip_parts
- tools/asset_forge/builds/dungeon_traps.py:62 build_thin
- tools/asset_forge/builds/dungeon_traps.py:68 build_fat
- tools/asset_forge/builds/dungeon_traps.py:74 build_cluster
- tools/asset_forge/builds/dungeon_traps.py:83 spike_bed_rock
- tools/asset_forge/builds/dungeon_traps.py:101 build_spikes

## tools/asset_forge/builds/dwarf_armor.py (1832 lines) — The dwarf's armor sets, hand-built OVER the finished dwarf body (Claude, Nov 18, 2026; F55, MODEL-RULES Rule 1
- tools/asset_forge/builds/dwarf_armor.py:63 log
- tools/asset_forge/builds/dwarf_armor.py:78 world_verts
- tools/asset_forge/builds/dwarf_armor.py:86 bvh_of
- tools/asset_forge/builds/dwarf_armor.py:96 smin
- tools/asset_forge/builds/dwarf_armor.py:100 smax
- tools/asset_forge/builds/dwarf_armor.py:104 blur
- tools/asset_forge/builds/dwarf_armor.py:118 G
- tools/asset_forge/builds/dwarf_armor.py:185 drop_inside
- tools/asset_forge/builds/dwarf_armor.py:204 drop_crumbs
- tools/asset_forge/builds/dwarf_armor.py:216 wobble
- tools/asset_forge/builds/dwarf_armor.py:227 lumps
- tools/asset_forge/builds/dwarf_armor.py:239 ray_to
- tools/asset_forge/builds/dwarf_armor.py:248 frame_at
- tools/asset_forge/builds/dwarf_armor.py:258 small_piece
- tools/asset_forge/builds/dwarf_armor.py:304 plain
- tools/asset_forge/builds/dwarf_armor.py:389 plate_shell
- tools/asset_forge/builds/dwarf_armor.py:404 plate_tint
- tools/asset_forge/builds/dwarf_armor.py:419 hammer_dents
- tools/asset_forge/builds/dwarf_armor.py:428 plate_disp
- tools/asset_forge/builds/dwarf_armor.py:436 plate_items
- tools/asset_forge/builds/dwarf_armor.py:447 stitch_band
- tools/asset_forge/builds/dwarf_armor.py:457 sstep
- tools/asset_forge/builds/dwarf_armor.py:462 sample
- tools/asset_forge/builds/dwarf_armor.py:484 field_part
- tools/asset_forge/builds/dwarf_armor.py:501 hard_rim
- tools/asset_forge/builds/dwarf_armor.py:511 hard_plate
- tools/asset_forge/builds/dwarf_armor.py:523 union_parts
- tools/asset_forge/builds/dwarf_armor.py:534 hard_tint
- tools/asset_forge/builds/dwarf_armor.py:572 hard_helm_region
- tools/asset_forge/builds/dwarf_armor.py:583 pointed_dome
- tools/asset_forge/builds/dwarf_armor.py:602 eye_slits
- tools/asset_forge/builds/dwarf_armor.py:612 helm_region
- tools/asset_forge/builds/dwarf_armor.py:624 panel_seam
- tools/asset_forge/builds/dwarf_armor.py:636 capped_head
- tools/asset_forge/builds/dwarf_armor.py:672 dome_reach
- tools/asset_forge/builds/dwarf_armor.py:694 dome_dist
- tools/asset_forge/builds/dwarf_armor.py:709 build_helmet
- tools/asset_forge/builds/dwarf_armor.py:861 jerkin_region
- tools/asset_forge/builds/dwarf_armor.py:877 jerkin_seams
- tools/asset_forge/builds/dwarf_armor.py:891 strap_dist
- tools/asset_forge/builds/dwarf_armor.py:901 pad_zone
- tools/asset_forge/builds/dwarf_armor.py:907 pad_strips
- tools/asset_forge/builds/dwarf_armor.py:917 quilt
- tools/asset_forge/builds/dwarf_armor.py:946 chest_v
- tools/asset_forge/builds/dwarf_armor.py:953 sub_grid
- tools/asset_forge/builds/dwarf_armor.py:964 stiff_shell
- tools/asset_forge/builds/dwarf_armor.py:973 lame_lift
- tools/asset_forge/builds/dwarf_armor.py:985 jerkin_cells
- tools/asset_forge/builds/dwarf_armor.py:1017 build_jerkin
- tools/asset_forge/builds/dwarf_armor.py:1269 boot_phi
- tools/asset_forge/builds/dwarf_armor.py:1274 boot_plate_id
- tools/asset_forge/builds/dwarf_armor.py:1287 build_boots
- tools/asset_forge/builds/dwarf_armor.py:1436 part_mesh
- tools/asset_forge/builds/dwarf_armor.py:1452 build_gauntlets
- tools/asset_forge/builds/dwarf_armor.py:1555 build_legs
- tools/asset_forge/builds/dwarf_armor.py:1646 pick
- tools/asset_forge/builds/dwarf_armor.py:1728 source_points

## tools/asset_forge/builds/dwarf_body.py (1403 lines) — The player dwarf's body, hand-built around the game's real skeleton (Claude 3, Nov 16, 2026; MODEL-RULES Rule 
- tools/asset_forge/builds/dwarf_body.py:53 L2B
- tools/asset_forge/builds/dwarf_body.py:61 B
- tools/asset_forge/builds/dwarf_body.py:65 P
- tools/asset_forge/builds/dwarf_body.py:83 ring_loft
- tools/asset_forge/builds/dwarf_body.py:92 tube
- tools/asset_forge/builds/dwarf_body.py:110 Q
- tools/asset_forge/builds/dwarf_body.py:115 QV
- tools/asset_forge/builds/dwarf_body.py:119 QD
- tools/asset_forge/builds/dwarf_body.py:125 clay
- tools/asset_forge/builds/dwarf_body.py:131 torus
- tools/asset_forge/builds/dwarf_body.py:141 ering
- tools/asset_forge/builds/dwarf_body.py:149 finish
- tools/asset_forge/builds/dwarf_body.py:178 torso_at
- tools/asset_forge/builds/dwarf_body.py:187 loft
- tools/asset_forge/builds/dwarf_body.py:203 body_ring
- tools/asset_forge/builds/dwarf_body.py:212 on_torso
- tools/asset_forge/builds/dwarf_body.py:220 hem_up
- tools/asset_forge/builds/dwarf_body.py:228 chaikin
- tools/asset_forge/builds/dwarf_body.py:239 press
- tools/asset_forge/builds/dwarf_body.py:250 crease
- tools/asset_forge/builds/dwarf_body.py:328 etube
- tools/asset_forge/builds/dwarf_body.py:345 forearm_r
- tools/asset_forge/builds/dwarf_body.py:534 on_surf
- tools/asset_forge/builds/dwarf_body.py:550 groove
- tools/asset_forge/builds/dwarf_body.py:573 patch_box
- tools/asset_forge/builds/dwarf_body.py:825 weave
- tools/asset_forge/builds/dwarf_body.py:945 chain_along
- tools/asset_forge/builds/dwarf_body.py:959 path_s
- tools/asset_forge/builds/dwarf_body.py:1170 head_share
- tools/asset_forge/builds/dwarf_body.py:1175 set_weights
- tools/asset_forge/builds/dwarf_body.py:1198 along
- tools/asset_forge/builds/dwarf_body.py:1211 smooth01
- tools/asset_forge/builds/dwarf_body.py:1216 along_by_height
- tools/asset_forge/builds/dwarf_body.py:1287 main_chain

## tools/asset_forge/builds/dwarf_head.py (1993 lines) — The Happy dwarf's head, hair and beard, round 2 (Claude, Nov 16, 2026), built the Rock Beetle way
- tools/asset_forge/builds/dwarf_head.py:136 set_face
- tools/asset_forge/builds/dwarf_head.py:145 Hd
- tools/asset_forge/builds/dwarf_head.py:150 Dv
- tools/asset_forge/builds/dwarf_head.py:159 bvh_of
- tools/asset_forge/builds/dwarf_head.py:174 hit_front
- tools/asset_forge/builds/dwarf_head.py:180 hit_round
- tools/asset_forge/builds/dwarf_head.py:189 w_of
- tools/asset_forge/builds/dwarf_head.py:193 shirt_front
- tools/asset_forge/builds/dwarf_head.py:199 sblob
- tools/asset_forge/builds/dwarf_head.py:205 ell
- tools/asset_forge/builds/dwarf_head.py:219 tube
- tools/asset_forge/builds/dwarf_head.py:225 _spline
- tools/asset_forge/builds/dwarf_head.py:239 _resample
- tools/asset_forge/builds/dwarf_head.py:255 lock
- tools/asset_forge/builds/dwarf_head.py:318 jit
- tools/asset_forge/builds/dwarf_head.py:323 _smin
- tools/asset_forge/builds/dwarf_head.py:328 Clay
- tools/asset_forge/builds/dwarf_head.py:379 surface_nets
- tools/asset_forge/builds/dwarf_head.py:443 eye_centre
- tools/asset_forge/builds/dwarf_head.py:447 eye_look
- tools/asset_forge/builds/dwarf_head.py:451 build_face
- tools/asset_forge/builds/dwarf_head.py:503 build_lids
- tools/asset_forge/builds/dwarf_head.py:548 build_ear
- tools/asset_forge/builds/dwarf_head.py:582 hairline
- tools/asset_forge/builds/dwarf_head.py:587 scalp_lock
- tools/asset_forge/builds/dwarf_head.py:601 in_neck_gap
- tools/asset_forge/builds/dwarf_head.py:613 build_hair
- tools/asset_forge/builds/dwarf_head.py:771 build_topknot
- tools/asset_forge/builds/dwarf_head.py:826 build_crest
- tools/asset_forge/builds/dwarf_head.py:854 build_brows
- tools/asset_forge/builds/dwarf_head.py:895 wface
- tools/asset_forge/builds/dwarf_head.py:906 build_moustache
- tools/asset_forge/builds/dwarf_head.py:963 build_beard
- tools/asset_forge/builds/dwarf_head.py:1034 lathe
- tools/asset_forge/builds/dwarf_head.py:1056 braid
- tools/asset_forge/builds/dwarf_head.py:1170 build_beard_point
- tools/asset_forge/builds/dwarf_head.py:1196 build_braids
- tools/asset_forge/builds/dwarf_head.py:1213 arrays
- tools/asset_forge/builds/dwarf_head.py:1223 put
- tools/asset_forge/builds/dwarf_head.py:1228 line_dist
- tools/asset_forge/builds/dwarf_head.py:1238 on_face
- tools/asset_forge/builds/dwarf_head.py:1250 sculpt_face
- tools/asset_forge/builds/dwarf_head.py:1341 sculpt_hair
- tools/asset_forge/builds/dwarf_head.py:1351 lay_on_body
- tools/asset_forge/builds/dwarf_head.py:1407 pinch_rings
- tools/asset_forge/builds/dwarf_head.py:1429 creases
- tools/asset_forge/builds/dwarf_head.py:1449 nose_pockets
- tools/asset_forge/builds/dwarf_head.py:1497 hard_lines
- tools/asset_forge/builds/dwarf_head.py:1525 body_gap
- tools/asset_forge/builds/dwarf_head.py:1541 hair_mask
- tools/asset_forge/builds/dwarf_head.py:1555 smooth_values
- tools/asset_forge/builds/dwarf_head.py:1573 measure
- tools/asset_forge/builds/dwarf_head.py:1619 plain
- tools/asset_forge/builds/dwarf_head.py:1633 build
- tools/asset_forge/builds/dwarf_head.py:1889 review

## tools/asset_forge/builds/farm_plot.py (31 lines) — Farm Plot (folder: stations): a low square bed of dark soil framed with stones. Empty: what you plant shows on

## tools/asset_forge/builds/furniture.py (97 lines) — Furniture for the Decor tab (owner, Nov 19, 2026: "some do something": beds, seats, shelves, lights; decisions
- tools/asset_forge/builds/furniture.py:66 build

## tools/asset_forge/builds/gem_bench.py (56 lines) — Gem Bench (folder: stations), hand-built from the kit (follows the ChatGPT concept: stone-block top, wooden fr

## tools/asset_forge/builds/ghost_body.py (1217 lines) — The dungeon ghosts' bodies, hand-built round the dwarf's own skeleton (Claude, Nov 22, 2026; MODEL-RULES Rule 
- tools/asset_forge/builds/ghost_body.py:60 world_verts
- tools/asset_forge/builds/ghost_body.py:77 smin
- tools/asset_forge/builds/ghost_body.py:81 smax
- tools/asset_forge/builds/ghost_body.py:85 ell
- tools/asset_forge/builds/ghost_body.py:91 tube
- tools/asset_forge/builds/ghost_body.py:102 wobble
- tools/asset_forge/builds/ghost_body.py:113 to_mesh
- tools/asset_forge/builds/ghost_body.py:151 tri
- tools/asset_forge/builds/ghost_body.py:165 brow
- tools/asset_forge/builds/ghost_body.py:203 ring
- tools/asset_forge/builds/ghost_body.py:210 rbox
- tools/asset_forge/builds/ghost_body.py:219 at
- tools/asset_forge/builds/ghost_body.py:224 hit
- tools/asset_forge/builds/ghost_body.py:235 rope
- tools/asset_forge/builds/ghost_body.py:242 tail_at
- tools/asset_forge/builds/ghost_body.py:250 face_rim
- tools/asset_forge/builds/ghost_body.py:264 patch
- tools/asset_forge/builds/ghost_body.py:280 scratch_marks
- tools/asset_forge/builds/ghost_body.py:312 lumpy
- tools/asset_forge/builds/ghost_body.py:323 tail_strips
- tools/asset_forge/builds/ghost_body.py:339 hood_seam
- tools/asset_forge/builds/ghost_body.py:353 near_face
- tools/asset_forge/builds/ghost_body.py:988 angry_eye
- tools/asset_forge/builds/ghost_body.py:1075 slim
- tools/asset_forge/builds/ghost_body.py:1125 mix
- tools/asset_forge/builds/ghost_body.py:1132 weights_for

## tools/asset_forge/builds/glow_lamp.py (26 lines) — Glow Lamp (folder: stations): a short post on stone feet with a little iron cage holding a glowing green gland

## tools/asset_forge/builds/glow_marker.py (30 lines) — Glow Marker (folder: stations): a stake with spiral and cross rope lashing and an iron claw holding a glowing 

## tools/asset_forge/builds/glow_trees.py (313 lines) — Glow trees for the glow groves (owner, Nov 19, 2026: "the trees glow ... sometimes the main source of light in
- tools/asset_forge/builds/glow_trees.py:67 import_tree
- tools/asset_forge/builds/glow_trees.py:83 split_leaves
- tools/asset_forge/builds/glow_trees.py:102 glow_leaf_material
- tools/asset_forge/builds/glow_trees.py:145 wobble
- tools/asset_forge/builds/glow_trees.py:156 crack_bark_material
- tools/asset_forge/builds/glow_trees.py:190 repaint_bark
- tools/asset_forge/builds/glow_trees.py:197 scale_to
- tools/asset_forge/builds/glow_trees.py:211 export
- tools/asset_forge/builds/glow_trees.py:244 _bark_as_jpeg
- tools/asset_forge/builds/glow_trees.py:269 _leaves_cutout
- tools/asset_forge/builds/glow_trees.py:291 build

## tools/asset_forge/builds/grindstone.py (30 lines) — Grindstone (folder: stations): a round sharpening stone on an axle in a wooden frame, with a crank and a littl

## tools/asset_forge/builds/grove_dressing.py (103 lines) — The floor of the glow groves (owner, Nov 19, 2026: rocks, pebbles, grass, ferns and plants "added alongside ou
- tools/asset_forge/builds/grove_dressing.py:52 rock
- tools/asset_forge/builds/grove_dressing.py:64 plant
- tools/asset_forge/builds/grove_dressing.py:78 _cutout_all

## tools/asset_forge/builds/healing_fountain.py (163 lines) — F782: the new dungeon healing fountain (owner picked design 1, Nov 22): a rune-carved stone dwarf face over a
- tools/asset_forge/builds/healing_fountain.py:35 basin
- tools/asset_forge/builds/healing_fountain.py:72 head
- tools/asset_forge/builds/healing_fountain.py:110 timbers
- tools/asset_forge/builds/healing_fountain.py:122 roots
- tools/asset_forge/builds/healing_fountain.py:135 moss_and_rocks
- tools/asset_forge/builds/healing_fountain.py:143 build

## tools/asset_forge/builds/healing_fountain_trellis.py (158 lines) — F782 round 3 (owner, Nov 22): the owner picked the TRELLIS shape over the hand-built fountain, as a one-time
- tools/asset_forge/builds/healing_fountain_trellis.py:30 load
- tools/asset_forge/builds/healing_fountain_trellis.py:48 brighten
- tools/asset_forge/builds/healing_fountain_trellis.py:61 face_colours
- tools/asset_forge/builds/healing_fountain_trellis.py:73 cut_water
- tools/asset_forge/builds/healing_fountain_trellis.py:96 tidy
- tools/asset_forge/builds/healing_fountain_trellis.py:120 crystals

## tools/asset_forge/builds/hearthbrick_v2.py (787 lines) — Hearthbrick, version 2 (owner, Nov 20): the dwarven brick style the owner picked, idea B on
- tools/asset_forge/builds/hearthbrick_v2.py:41 tag
- tools/asset_forge/builds/hearthbrick_v2.py:47 since
- tools/asset_forge/builds/hearthbrick_v2.py:51 cbox
- tools/asset_forge/builds/hearthbrick_v2.py:60 m_brick
- tools/asset_forge/builds/hearthbrick_v2.py:64 m_lime
- tools/asset_forge/builds/hearthbrick_v2.py:68 m_mortar
- tools/asset_forge/builds/hearthbrick_v2.py:72 Panel
- tools/asset_forge/builds/hearthbrick_v2.py:99 cut_circle
- tools/asset_forge/builds/hearthbrick_v2.py:111 simplify
- tools/asset_forge/builds/hearthbrick_v2.py:127 arch_cut
- tools/asset_forge/builds/hearthbrick_v2.py:142 mortar_arc
- tools/asset_forge/builds/hearthbrick_v2.py:164 thickness
- tools/asset_forge/builds/hearthbrick_v2.py:170 thin
- tools/asset_forge/builds/hearthbrick_v2.py:175 lay_row
- tools/asset_forge/builds/hearthbrick_v2.py:189 brick
- tools/asset_forge/builds/hearthbrick_v2.py:212 bevel_seen
- tools/asset_forge/builds/hearthbrick_v2.py:234 stone
- tools/asset_forge/builds/hearthbrick_v2.py:249 in_diamond
- tools/asset_forge/builds/hearthbrick_v2.py:263 segments
- tools/asset_forge/builds/hearthbrick_v2.py:276 round_cutter
- tools/asset_forge/builds/hearthbrick_v2.py:297 ring
- tools/asset_forge/builds/hearthbrick_v2.py:327 keystone
- tools/asset_forge/builds/hearthbrick_v2.py:336 arch_backing
- tools/asset_forge/builds/hearthbrick_v2.py:356 wall_body
- tools/asset_forge/builds/hearthbrick_v2.py:456 leaded_glass
- tools/asset_forge/builds/hearthbrick_v2.py:493 glass_m
- tools/asset_forge/builds/hearthbrick_v2.py:510 wall
- tools/asset_forge/builds/hearthbrick_v2.py:514 doorway
- tools/asset_forge/builds/hearthbrick_v2.py:518 window_wall
- tools/asset_forge/builds/hearthbrick_v2.py:526 herringbone
- tools/asset_forge/builds/hearthbrick_v2.py:566 stone_frame
- tools/asset_forge/builds/hearthbrick_v2.py:595 floor
- tools/asset_forge/builds/hearthbrick_v2.py:625 foundation
- tools/asset_forge/builds/hearthbrick_v2.py:676 split_big_faces
- tools/asset_forge/builds/hearthbrick_v2.py:699 hb
- tools/asset_forge/builds/hearthbrick_v2.py:703 band_uv
- tools/asset_forge/builds/hearthbrick_v2.py:716 paint

## tools/asset_forge/builds/hearthbrick_v2_diagonal.py (107 lines) — Hearthbrick v2: the 4 old diagonal pieces (owner, Nov 20: the old ones failed the model checks). They are hidd
- tools/asset_forge/builds/hearthbrick_v2_diagonal.py:28 cut_to_square
- tools/asset_forge/builds/hearthbrick_v2_diagonal.py:65 turn

## tools/asset_forge/builds/hearthbrick_v2_frame.py (275 lines) — Hearthbrick v2, the frame pieces (owner, Nov 20: "work through all of the batches"): beam, short beam, brace,
- tools/asset_forge/builds/hearthbrick_v2_frame.py:25 timber_m
- tools/asset_forge/builds/hearthbrick_v2_frame.py:29 copper_m
- tools/asset_forge/builds/hearthbrick_v2_frame.py:33 tagged
- tools/asset_forge/builds/hearthbrick_v2_frame.py:41 rivet
- tools/asset_forge/builds/hearthbrick_v2_frame.py:46 beam
- tools/asset_forge/builds/hearthbrick_v2_frame.py:62 beam_half
- tools/asset_forge/builds/hearthbrick_v2_frame.py:67 brace
- tools/asset_forge/builds/hearthbrick_v2_frame.py:94 arch
- tools/asset_forge/builds/hearthbrick_v2_frame.py:140 railing
- tools/asset_forge/builds/hearthbrick_v2_frame.py:193 ladder
- tools/asset_forge/builds/hearthbrick_v2_frame.py:209 mine_prop
- tools/asset_forge/builds/hearthbrick_v2_frame.py:241 paint

## tools/asset_forge/builds/hearthbrick_v2_ground.py (541 lines) — Hearthbrick, version 2: the ground pieces (owner, Nov 20: "work through all of the batches"). Same look as the
- tools/asset_forge/builds/hearthbrick_v2_ground.py:27 lime_roles
- tools/asset_forge/builds/hearthbrick_v2_ground.py:34 herringbone_in
- tools/asset_forge/builds/hearthbrick_v2_ground.py:72 rect_planes
- tools/asset_forge/builds/hearthbrick_v2_ground.py:76 rect_pts
- tools/asset_forge/builds/hearthbrick_v2_ground.py:81 floor_any
- tools/asset_forge/builds/hearthbrick_v2_ground.py:110 floor_half
- tools/asset_forge/builds/hearthbrick_v2_ground.py:114 small_floor
- tools/asset_forge/builds/hearthbrick_v2_ground.py:118 ceiling_panel
- tools/asset_forge/builds/hearthbrick_v2_ground.py:126 tri_band
- tools/asset_forge/builds/hearthbrick_v2_ground.py:135 tri_box
- tools/asset_forge/builds/hearthbrick_v2_ground.py:140 floor_triangle
- tools/asset_forge/builds/hearthbrick_v2_ground.py:167 turn
- tools/asset_forge/builds/hearthbrick_v2_ground.py:174 arch_side
- tools/asset_forge/builds/hearthbrick_v2_ground.py:206 foundation_any
- tools/asset_forge/builds/hearthbrick_v2_ground.py:232 foundation_half
- tools/asset_forge/builds/hearthbrick_v2_ground.py:236 foundation_triangle
- tools/asset_forge/builds/hearthbrick_v2_ground.py:269 stairs
- tools/asset_forge/builds/hearthbrick_v2_ground.py:345 lime_waist
- tools/asset_forge/builds/hearthbrick_v2_ground.py:360 stair_sides
- tools/asset_forge/builds/hearthbrick_v2_ground.py:395 foundation_steps
- tools/asset_forge/builds/hearthbrick_v2_ground.py:400 ramp

## tools/asset_forge/builds/hearthbrick_v2_kiln.py (316 lines) — The Old Kiln (owner, Nov 21: ruin 5 of Zone 1, F479): the kiln-master's brick kiln, its crown and its wreckage
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:43 meshes
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:47 since
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:51 bake
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:62 at
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:67 ring_dir
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:72 settle
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:81 knocked
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:115 prism
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:130 turn_objs
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:134 crown_slope
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:146 under
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:151 crown
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:213 kiln_crown
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:217 kiln_crown_broken
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:222 kiln_wall_fallen
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:244 brick
- tools/asset_forge/builds/hearthbrick_v2_kiln.py:252 brick_stack_toppled

## tools/asset_forge/builds/hearthbrick_v2_manor.py (269 lines) — Hearth Manor (owner, Nov 21: ruin 7, a grand Hearthbrick manor, docs/design/GRAND-RUIN-RECIPE.md; the owner's 
- tools/asset_forge/builds/hearthbrick_v2_manor.py:40 meshes
- tools/asset_forge/builds/hearthbrick_v2_manor.py:44 side
- tools/asset_forge/builds/hearthbrick_v2_manor.py:49 stone
- tools/asset_forge/builds/hearthbrick_v2_manor.py:55 place
- tools/asset_forge/builds/hearthbrick_v2_manor.py:63 corbel
- tools/asset_forge/builds/hearthbrick_v2_manor.py:97 cornice
- tools/asset_forge/builds/hearthbrick_v2_manor.py:126 cornice_corner
- tools/asset_forge/builds/hearthbrick_v2_manor.py:136 railing_narrow
- tools/asset_forge/builds/hearthbrick_v2_manor.py:180 dormer

## tools/asset_forge/builds/hearthbrick_v2_new.py (284 lines) — Hearthbrick v2, the new pieces (owner, Nov 21: "rebuild all of the pieces that were missing for all three of
- tools/asset_forge/builds/hearthbrick_v2_new.py:27 _brick_slab
- tools/asset_forge/builds/hearthbrick_v2_new.py:38 _lime_slab
- tools/asset_forge/builds/hearthbrick_v2_new.py:43 _mortar_slab
- tools/asset_forge/builds/hearthbrick_v2_new.py:49 _brick_pier
- tools/asset_forge/builds/hearthbrick_v2_new.py:74 _ccw
- tools/asset_forge/builds/hearthbrick_v2_new.py:81 stairs_corner
- tools/asset_forge/builds/hearthbrick_v2_new.py:141 stairs_spiral
- tools/asset_forge/builds/hearthbrick_v2_new.py:168 stairs_spiral_stacked
- tools/asset_forge/builds/hearthbrick_v2_new.py:174 railing_stairs
- tools/asset_forge/builds/hearthbrick_v2_new.py:184 sloped_wall_down
- tools/asset_forge/builds/hearthbrick_v2_new.py:191 edge_strip
- tools/asset_forge/builds/hearthbrick_v2_new.py:213 floor_hatch
- tools/asset_forge/builds/hearthbrick_v2_new.py:228 lattice_wall
- tools/asset_forge/builds/hearthbrick_v2_new.py:248 roof_cap
- tools/asset_forge/builds/hearthbrick_v2_new.py:259 paint

## tools/asset_forge/builds/hearthbrick_v2_roofs.py (405 lines) — Hearthbrick v2 roofs (owner, Nov 20, F427): curved terracotta tiles, like the old dwarven kilns made them.
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:39 tag
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:47 since
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:51 col_range
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:68 tile_mesh
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:85 slope_point
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:90 tiles
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:158 box_between
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:172 normal
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:180 slope_panel
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:215 top_h
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:221 roof
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:226 ridge_tiles
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:243 prism
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:258 ridge
- tools/asset_forge/builds/hearthbrick_v2_roofs.py:289 roof_corner

## tools/asset_forge/builds/hearthbrick_v2_round.py (343 lines) — Hearthbrick, version 2: the round pieces (owner, Nov 20, F427): the deep green round door with big hammered
- tools/asset_forge/builds/hearthbrick_v2_round.py:31 make_green
- tools/asset_forge/builds/hearthbrick_v2_round.py:61 arc
- tools/asset_forge/builds/hearthbrick_v2_round.py:65 sector
- tools/asset_forge/builds/hearthbrick_v2_round.py:70 chisel_edges
- tools/asset_forge/builds/hearthbrick_v2_round.py:77 brick_course
- tools/asset_forge/builds/hearthbrick_v2_round.py:95 mortar_core
- tools/asset_forge/builds/hearthbrick_v2_round.py:102 lime_block
- tools/asset_forge/builds/hearthbrick_v2_round.py:106 lime_ring
- tools/asset_forge/builds/hearthbrick_v2_round.py:119 courses
- tools/asset_forge/builds/hearthbrick_v2_round.py:130 pillar
- tools/asset_forge/builds/hearthbrick_v2_round.py:149 col_base
- tools/asset_forge/builds/hearthbrick_v2_round.py:159 col_shaft
- tools/asset_forge/builds/hearthbrick_v2_round.py:169 col_capital
- tools/asset_forge/builds/hearthbrick_v2_round.py:180 column
- tools/asset_forge/builds/hearthbrick_v2_round.py:188 column_base
- tools/asset_forge/builds/hearthbrick_v2_round.py:192 column_shaft
- tools/asset_forge/builds/hearthbrick_v2_round.py:196 column_capital
- tools/asset_forge/builds/hearthbrick_v2_round.py:201 door
- tools/asset_forge/builds/hearthbrick_v2_round.py:266 rune_uv
- tools/asset_forge/builds/hearthbrick_v2_round.py:288 paint
- tools/asset_forge/builds/hearthbrick_v2_round.py:305 tri_count

## tools/asset_forge/builds/hearthbrick_v2_ruin.py (312 lines) — Hearthbrick ruin pieces (owner, Nov 20, F479: the Brewhall, the third ruin): the clay-brick versions of the
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:36 meshes
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:40 box_of
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:47 sheet_after
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:65 hole_backs
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:78 ruin_wall_worn
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:100 ruin_wall_collapsed
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:126 ruin_rubble
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:160 bake
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:168 chimney_section
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:187 chimney_fallen
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:230 bmesh_trim
- tools/asset_forge/builds/hearthbrick_v2_ruin.py:240 barrel_smashed

## tools/asset_forge/builds/hearthbrick_v2_walls.py (411 lines) — Hearthbrick, version 2, the wall family (owner, Nov 20: "work through all of the batches"): half wall, narrow
- tools/asset_forge/builds/hearthbrick_v2_walls.py:28 slope_line
- tools/asset_forge/builds/hearthbrick_v2_walls.py:35 body
- tools/asset_forge/builds/hearthbrick_v2_walls.py:173 coping
- tools/asset_forge/builds/hearthbrick_v2_walls.py:189 rune_roundel
- tools/asset_forge/builds/hearthbrick_v2_walls.py:199 half_wall
- tools/asset_forge/builds/hearthbrick_v2_walls.py:203 wall_narrow
- tools/asset_forge/builds/hearthbrick_v2_walls.py:207 window_wide
- tools/asset_forge/builds/hearthbrick_v2_walls.py:213 trim_tri_ends
- tools/asset_forge/builds/hearthbrick_v2_walls.py:249 sloped_wall
- tools/asset_forge/builds/hearthbrick_v2_walls.py:254 gable_26
- tools/asset_forge/builds/hearthbrick_v2_walls.py:258 gable_45
- tools/asset_forge/builds/hearthbrick_v2_walls.py:262 battlement
- tools/asset_forge/builds/hearthbrick_v2_walls.py:322 battlement_corner
- tools/asset_forge/builds/hearthbrick_v2_walls.py:364 band_uv
- tools/asset_forge/builds/hearthbrick_v2_walls.py:376 paint

## tools/asset_forge/builds/iron_king_parts.py (472 lines) — The Iron King's own parts (F981 step 2, Claude, Nov 28, 2026), on top of his iron plate set.
- tools/asset_forge/builds/iron_king_parts.py:25 closed_tube
- tools/asset_forge/builds/iron_king_parts.py:55 ring
- tools/asset_forge/builds/iron_king_parts.py:74 on_bone
- tools/asset_forge/builds/iron_king_parts.py:80 front_of_armour
- tools/asset_forge/builds/iron_king_parts.py:128 spike
- tools/asset_forge/builds/iron_king_parts.py:183 braid
- tools/asset_forge/builds/iron_king_parts.py:227 beard_bones
- tools/asset_forge/builds/iron_king_parts.py:243 hem_rag
- tools/asset_forge/builds/iron_king_parts.py:256 cloth
- tools/asset_forge/builds/iron_king_parts.py:297 back_y
- tools/asset_forge/builds/iron_king_parts.py:322 front_y
- tools/asset_forge/builds/iron_king_parts.py:337 apron_y
- tools/asset_forge/builds/iron_king_parts.py:347 back_of_armour
- tools/asset_forge/builds/iron_king_parts.py:352 back_apron_y
- tools/asset_forge/builds/iron_king_parts.py:377 _hull2
- tools/asset_forge/builds/iron_king_parts.py:392 _cast2
- tools/asset_forge/builds/iron_king_parts.py:405 _lame_arc
- tools/asset_forge/builds/iron_king_parts.py:445 cloth_bones
- tools/asset_forge/builds/iron_king_parts.py:464 apron_bones

## tools/asset_forge/builds/iron_king_weapons.py (234 lines) — The Iron King's own weapons (F981 step 2, Claude, Nov 28, 2026): a one-handed warhammer, a round iron shield a
- tools/asset_forge/builds/iron_king_weapons.py:26 iron
- tools/asset_forge/builds/iron_king_weapons.py:30 trim
- tools/asset_forge/builds/iron_king_weapons.py:34 slab
- tools/asset_forge/builds/iron_king_weapons.py:54 haft
- tools/asset_forge/builds/iron_king_weapons.py:63 langets
- tools/asset_forge/builds/iron_king_weapons.py:71 scale_all
- tools/asset_forge/builds/iron_king_weapons.py:79 warhammer
- tools/asset_forge/builds/iron_king_weapons.py:116 shield
- tools/asset_forge/builds/iron_king_weapons.py:172 greataxe
- tools/asset_forge/builds/iron_king_weapons.py:194 sword

## tools/asset_forge/builds/iron_throne.py (149 lines) — The Iron King's throne (F988 build step 3, owner Dec 4): a chunky dark-iron throne with a spiky back like his 
- tools/asset_forge/builds/iron_throne.py:37 _bricks_along
- tools/asset_forge/builds/iron_throne.py:51 dais
- tools/asset_forge/builds/iron_throne.py:70 throne
- tools/asset_forge/builds/iron_throne.py:110 brazier
- tools/asset_forge/builds/iron_throne.py:132 iron_throne

## tools/asset_forge/builds/items_food.py (201 lines) — Food and drink (folder: items), hand-built from the kit: bowls, pots, skewers, pies, roasts, tankards, cups, b
- tools/asset_forge/builds/items_food.py:17 col
- tools/asset_forge/builds/items_food.py:22 chunks
- tools/asset_forge/builds/items_food.py:33 bowl
- tools/asset_forge/builds/items_food.py:44 pot
- tools/asset_forge/builds/items_food.py:53 skewer
- tools/asset_forge/builds/items_food.py:63 pie
- tools/asset_forge/builds/items_food.py:81 board
- tools/asset_forge/builds/items_food.py:86 steak
- tools/asset_forge/builds/items_food.py:95 roast
- tools/asset_forge/builds/items_food.py:103 snail_on_stick
- tools/asset_forge/builds/items_food.py:109 mash
- tools/asset_forge/builds/items_food.py:117 risotto
- tools/asset_forge/builds/items_food.py:123 tankard
- tools/asset_forge/builds/items_food.py:134 cup
- tools/asset_forge/builds/items_food.py:141 bottle
- tools/asset_forge/builds/items_food.py:150 jug

## tools/asset_forge/builds/items_gear.py (660 lines) — Gear and armor (folder: items), hand-built from the kit, many models in one run.
- tools/asset_forge/builds/items_gear.py:21 dome
- tools/asset_forge/builds/items_gear.py:36 mat_of
- tools/asset_forge/builds/items_gear.py:40 shell_spiral
- tools/asset_forge/builds/items_gear.py:46 helm
- tools/asset_forge/builds/items_gear.py:72 chest_armor
- tools/asset_forge/builds/items_gear.py:94 legs
- tools/asset_forge/builds/items_gear.py:111 boots
- tools/asset_forge/builds/items_gear.py:136 bz
- tools/asset_forge/builds/items_gear.py:140 ellipse_loop
- tools/asset_forge/builds/items_gear.py:144 rrect_loop
- tools/asset_forge/builds/items_gear.py:155 knot_band
- tools/asset_forge/builds/items_gear.py:199 medallion
- tools/asset_forge/builds/items_gear.py:229 crest
- tools/asset_forge/builds/items_gear.py:255 front_dome
- tools/asset_forge/builds/items_gear.py:263 shell_arc
- tools/asset_forge/builds/items_gear.py:286 helm_bronze
- tools/asset_forge/builds/items_gear.py:309 pad
- tools/asset_forge/builds/items_gear.py:314 oval
- tools/asset_forge/builds/items_gear.py:325 _outward
- tools/asset_forge/builds/items_gear.py:336 loft
- tools/asset_forge/builds/items_gear.py:350 arc_plate
- tools/asset_forge/builds/items_gear.py:361 strap
- tools/asset_forge/builds/items_gear.py:380 buckle
- tools/asset_forge/builds/items_gear.py:406 to_item
- tools/asset_forge/builds/items_gear.py:421 band
- tools/asset_forge/builds/items_gear.py:428 body_loops
- tools/asset_forge/builds/items_gear.py:434 mail_bronze
- tools/asset_forge/builds/items_gear.py:476 greaves_bronze
- tools/asset_forge/builds/items_gear.py:498 boots_bronze
- tools/asset_forge/builds/items_gear.py:525 satchel
- tools/asset_forge/builds/items_gear.py:534 lantern
- tools/asset_forge/builds/items_gear.py:550 hip_hook
- tools/asset_forge/builds/items_gear.py:569 spore_mask
- tools/asset_forge/builds/items_gear.py:580 prospectors_lens
- tools/asset_forge/builds/items_gear.py:587 war_horn
- tools/asset_forge/builds/items_gear.py:613 waterskin
- tools/asset_forge/builds/items_gear.py:624 water_bucket

## tools/asset_forge/builds/items_materials.py (513 lines) — Materials, crystals, gems, runes, monster parts and odds and ends (folder: items), hand-built from the kit.
- tools/asset_forge/builds/items_materials.py:20 col
- tools/asset_forge/builds/items_materials.py:25 lump
- tools/asset_forge/builds/items_materials.py:32 rock
- tools/asset_forge/builds/items_materials.py:38 ore
- tools/asset_forge/builds/items_materials.py:48 crystal
- tools/asset_forge/builds/items_materials.py:53 block
- tools/asset_forge/builds/items_materials.py:61 bricks
- tools/asset_forge/builds/items_materials.py:69 ingot
- tools/asset_forge/builds/items_materials.py:74 planks
- tools/asset_forge/builds/items_materials.py:80 root_log
- tools/asset_forge/builds/items_materials.py:106 mush_log
- tools/asset_forge/builds/items_materials.py:112 fiber
- tools/asset_forge/builds/items_materials.py:122 moss
- tools/asset_forge/builds/items_materials.py:129 dirt
- tools/asset_forge/builds/items_materials.py:136 rope_coil
- tools/asset_forge/builds/items_materials.py:142 leather
- tools/asset_forge/builds/items_materials.py:152 scrap
- tools/asset_forge/builds/items_materials.py:161 blob
- tools/asset_forge/builds/items_materials.py:180 snail_meat
- tools/asset_forge/builds/items_materials.py:189 bug_meat
- tools/asset_forge/builds/items_materials.py:198 flesh
- tools/asset_forge/builds/items_materials.py:206 amber_block
- tools/asset_forge/builds/items_materials.py:213 tuber
- tools/asset_forge/builds/items_materials.py:221 mushroom
- tools/asset_forge/builds/items_materials.py:237 morel
- tools/asset_forge/builds/items_materials.py:243 meat
- tools/asset_forge/builds/items_materials.py:256 plate
- tools/asset_forge/builds/items_materials.py:275 curved_blade
- tools/asset_forge/builds/items_materials.py:296 fang
- tools/asset_forge/builds/items_materials.py:315 silk
- tools/asset_forge/builds/items_materials.py:320 pouch
- tools/asset_forge/builds/items_materials.py:329 brilliant
- tools/asset_forge/builds/items_materials.py:365 rune
- tools/asset_forge/builds/items_materials.py:392 bottle
- tools/asset_forge/builds/items_materials.py:401 bomb
- tools/asset_forge/builds/items_materials.py:414 page
- tools/asset_forge/builds/items_materials.py:422 whetstone
- tools/asset_forge/builds/items_materials.py:428 heartstone
- tools/asset_forge/builds/items_materials.py:441 lens
- tools/asset_forge/builds/items_materials.py:447 shell_piece

## tools/asset_forge/builds/items_tools.py (467 lines) — Tools and weapons (folder: items), hand-built from the kit, many models in one run.
- tools/asset_forge/builds/items_tools.py:21 hm
- tools/asset_forge/builds/items_tools.py:25 fr
- tools/asset_forge/builds/items_tools.py:45 stoneify
- tools/asset_forge/builds/items_tools.py:53 handle
- tools/asset_forge/builds/items_tools.py:68 cross_lash
- tools/asset_forge/builds/items_tools.py:80 pickaxe
- tools/asset_forge/builds/items_tools.py:96 axe
- tools/asset_forge/builds/items_tools.py:112 great_axe
- tools/asset_forge/builds/items_tools.py:130 sword
- tools/asset_forge/builds/items_tools.py:164 mace
- tools/asset_forge/builds/items_tools.py:183 great_maul
- tools/asset_forge/builds/items_tools.py:201 spear
- tools/asset_forge/builds/items_tools.py:224 build_hammer
- tools/asset_forge/builds/items_tools.py:238 masons_shovel
- tools/asset_forge/builds/items_tools.py:258 root_seed
- tools/asset_forge/builds/items_tools.py:268 crossbow
- tools/asset_forge/builds/items_tools.py:298 shield
- tools/asset_forge/builds/items_tools.py:315 shield_back
- tools/asset_forge/builds/items_tools.py:338 bolt
- tools/asset_forge/builds/items_tools.py:384 bone_fang
- tools/asset_forge/builds/items_tools.py:391 pickaxe_fang
- tools/asset_forge/builds/items_tools.py:400 pickaxe_keeper
- tools/asset_forge/builds/items_tools.py:422 shield_shell

## tools/asset_forge/builds/kaykit_miners.py (1636 lines) — Lampwick Drift's creatures (dungeon 2, owner Nov 20, 2026: "download them and try to adjust them a little bit"
- tools/asset_forge/builds/kaykit_miners.py:268 paint_mat
- tools/asset_forge/builds/kaykit_miners.py:306 bone_marks
- tools/asset_forge/builds/kaykit_miners.py:363 socket_mat
- tools/asset_forge/builds/kaykit_miners.py:374 glow_mat
- tools/asset_forge/builds/kaykit_miners.py:384 classify
- tools/asset_forge/builds/kaykit_miners.py:402 uv_box
- tools/asset_forge/builds/kaykit_miners.py:423 repaint
- tools/asset_forge/builds/kaykit_miners.py:454 skin_to
- tools/asset_forge/builds/kaykit_miners.py:465 unparent_bone
- tools/asset_forge/builds/kaykit_miners.py:475 apply_mods
- tools/asset_forge/builds/kaykit_miners.py:485 reshape
- tools/asset_forge/builds/kaykit_miners.py:515 slim
- tools/asset_forge/builds/kaykit_miners.py:574 bounds
- tools/asset_forge/builds/kaykit_miners.py:579 group
- tools/asset_forge/builds/kaykit_miners.py:596 new_objs
- tools/asset_forge/builds/kaykit_miners.py:602 beard
- tools/asset_forge/builds/kaykit_miners.py:645 helmet
- tools/asset_forge/builds/kaykit_miners.py:920 crack_skull
- tools/asset_forge/builds/kaykit_miners.py:1049 tool
- tools/asset_forge/builds/kaykit_miners.py:1261 moss_clump
- tools/asset_forge/builds/kaykit_miners.py:1270 brass_shield
- tools/asset_forge/builds/kaykit_miners.py:1310 tower_shield
- tools/asset_forge/builds/kaykit_miners.py:1352 shield
- tools/asset_forge/builds/kaykit_miners.py:1394 apron
- tools/asset_forge/builds/kaykit_miners.py:1492 place
- tools/asset_forge/builds/kaykit_miners.py:1498 _action_fcurves
- tools/asset_forge/builds/kaykit_miners.py:1520 _blend_walk_into_spin
- tools/asset_forge/builds/kaykit_miners.py:1555 build

## tools/asset_forge/builds/kiln.py (56 lines) — Kiln (folder: stations): a round fired-clay dome on a ring of bricks, an arched glowing mouth with coals

## tools/asset_forge/builds/kingdom_door.py (857 lines) — The Kingdom Door (F1129, owner Dec 2): the huge sealed round door in the start hall, the way into the dwarf ki
- tools/asset_forge/builds/kingdom_door.py:58 _img_mat
- tools/asset_forge/builds/kingdom_door.py:90 _height
- tools/asset_forge/builds/kingdom_door.py:100 relief
- tools/asset_forge/builds/kingdom_door.py:145 glow_cuts
- tools/asset_forge/builds/kingdom_door.py:154 glyph
- tools/asset_forge/builds/kingdom_door.py:166 _ring_pts
- tools/asset_forge/builds/kingdom_door.py:172 _round_outline
- tools/asset_forge/builds/kingdom_door.py:176 _blocks
- tools/asset_forge/builds/kingdom_door.py:189 _gable
- tools/asset_forge/builds/kingdom_door.py:194 big_crown
- tools/asset_forge/builds/kingdom_door.py:231 brazier
- tools/asset_forge/builds/kingdom_door.py:246 kd_kingdom_door
- tools/asset_forge/builds/kingdom_door.py:349 kd_door_wheel
- tools/asset_forge/builds/kingdom_door.py:391 loft
- tools/asset_forge/builds/kingdom_door.py:406 oval
- tools/asset_forge/builds/kingdom_door.py:416 blob
- tools/asset_forge/builds/kingdom_door.py:426 fist
- tools/asset_forge/builds/kingdom_door.py:435 _pixels
- tools/asset_forge/builds/kingdom_door.py:447 _smooth
- tools/asset_forge/builds/kingdom_door.py:451 _runs
- tools/asset_forge/builds/kingdom_door.py:457 _save_img
- tools/asset_forge/builds/kingdom_door.py:468 king_carved
- tools/asset_forge/builds/kingdom_door.py:613 kd_king_statue
- tools/asset_forge/builds/kingdom_door.py:725 bend
- tools/asset_forge/builds/kingdom_door.py:737 oct_ring
- tools/asset_forge/builds/kingdom_door.py:743 kd_pillar_broken
- tools/asset_forge/builds/kingdom_door.py:765 kd_kings_key
- tools/asset_forge/builds/kingdom_door.py:782 kd_stairs_sealed

## tools/asset_forge/builds/kings_guard.py (1007 lines) — The King's Guard armour (F985, Claude, Nov 29, 2026): the Iron King's own plate set, aged thousands of years.
- tools/asset_forge/builds/kings_guard.py:52 log
- tools/asset_forge/builds/kings_guard.py:87 bm_of
- tools/asset_forge/builds/kings_guard.py:94 bm_put
- tools/asset_forge/builds/kings_guard.py:100 jag
- tools/asset_forge/builds/kings_guard.py:110 inward_of
- tools/asset_forge/builds/kings_guard.py:117 hole
- tools/asset_forge/builds/kings_guard.py:142 cut
- tools/asset_forge/builds/kings_guard.py:154 islands
- tools/asset_forge/builds/kings_guard.py:175 drop_islands
- tools/asset_forge/builds/kings_guard.py:190 dent
- tools/asset_forge/builds/kings_guard.py:209 clean_floaters
- tools/asset_forge/builds/kings_guard.py:263 img
- tools/asset_forge/builds/kings_guard.py:272 lin
- tools/asset_forge/builds/kings_guard.py:300 flat_mat
- tools/asset_forge/builds/kings_guard.py:327 rust_patches
- tools/asset_forge/builds/kings_guard.py:351 shorten_beard
- tools/asset_forge/builds/kings_guard.py:375 snug_helmet
- tools/asset_forge/builds/kings_guard.py:435 tatter
- tools/asset_forge/builds/kings_guard.py:463 hug_cloak
- tools/asset_forge/builds/kings_guard.py:551 cape_free
- tools/asset_forge/builds/kings_guard.py:594 _blend_weights
- tools/asset_forge/builds/kings_guard.py:613 _hat
- tools/asset_forge/builds/kings_guard.py:626 _add_chain
- tools/asset_forge/builds/kings_guard.py:643 cape_swing
- tools/asset_forge/builds/kings_guard.py:681 beard_swing
- tools/asset_forge/builds/kings_guard.py:725 crest
- tools/asset_forge/builds/kings_guard.py:782 horns

## tools/asset_forge/builds/kings_guard_weapons.py (272 lines) — The King's Guard's weapons (F985, Claude, Nov 29, 2026): five old rusted iron weapons, hand-built from the kit
- tools/asset_forge/builds/kings_guard_weapons.py:32 _pic_mat
- tools/asset_forge/builds/kings_guard_weapons.py:48 rust
- tools/asset_forge/builds/kings_guard_weapons.py:53 trim
- tools/asset_forge/builds/kings_guard_weapons.py:57 old_wood
- tools/asset_forge/builds/kings_guard_weapons.py:61 prism
- tools/asset_forge/builds/kings_guard_weapons.py:79 notched
- tools/asset_forge/builds/kings_guard_weapons.py:93 haft
- tools/asset_forge/builds/kings_guard_weapons.py:101 mace
- tools/asset_forge/builds/kings_guard_weapons.py:124 shield
- tools/asset_forge/builds/kings_guard_weapons.py:179 sword
- tools/asset_forge/builds/kings_guard_weapons.py:197 greataxe
- tools/asset_forge/builds/kings_guard_weapons.py:217 spear

## tools/asset_forge/builds/kit_zone1.py (1509 lines) — Zone 1 building kit (folder: build): three styles, each its own design (docs/design/building-kit-zone1.md).
- tools/asset_forge/builds/kit_zone1.py:34 G
- tools/asset_forge/builds/kit_zone1.py:38 GS
- tools/asset_forge/builds/kit_zone1.py:42 J
- tools/asset_forge/builds/kit_zone1.py:46 T
- tools/asset_forge/builds/kit_zone1.py:50 blk
- tools/asset_forge/builds/kit_zone1.py:55 fix_normals
- tools/asset_forge/builds/kit_zone1.py:64 mesh
- tools/asset_forge/builds/kit_zone1.py:68 log
- tools/asset_forge/builds/kit_zone1.py:102 lash
- tools/asset_forge/builds/kit_zone1.py:112 peg
- tools/asset_forge/builds/kit_zone1.py:116 strap
- tools/asset_forge/builds/kit_zone1.py:129 layout
- tools/asset_forge/builds/kit_zone1.py:183 round_hole
- tools/asset_forge/builds/kit_zone1.py:203 rect_hole
- tools/asset_forge/builds/kit_zone1.py:211 slope_limit
- tools/asset_forge/builds/kit_zone1.py:220 slope_clip
- tools/asset_forge/builds/kit_zone1.py:225 Frame
- tools/asset_forge/builds/kit_zone1.py:238 masonry
- tools/asset_forge/builds/kit_zone1.py:278 slab_poly
- tools/asset_forge/builds/kit_zone1.py:286 clip_poly
- tools/asset_forge/builds/kit_zone1.py:305 needs_clip
- tools/asset_forge/builds/kit_zone1.py:309 area
- tools/asset_forge/builds/kit_zone1.py:313 floor_poly
- tools/asset_forge/builds/kit_zone1.py:321 tri_planes
- tools/asset_forge/builds/kit_zone1.py:336 plank_shape
- tools/asset_forge/builds/kit_zone1.py:343 planks_v
- tools/asset_forge/builds/kit_zone1.py:373 stone_tone
- tools/asset_forge/builds/kit_zone1.py:378 brick_tone
- tools/asset_forge/builds/kit_zone1.py:383 LIME
- tools/asset_forge/builds/kit_zone1.py:388 mortar_m
- tools/asset_forge/builds/kit_zone1.py:392 wood_dark
- tools/asset_forge/builds/kit_zone1.py:397 wall_body
- tools/asset_forge/builds/kit_zone1.py:444 shack_frame
- tools/asset_forge/builds/kit_zone1.py:469 wall
- tools/asset_forge/builds/kit_zone1.py:477 cap_row
- tools/asset_forge/builds/kit_zone1.py:483 half_wall
- tools/asset_forge/builds/kit_zone1.py:487 sloped_wall
- tools/asset_forge/builds/kit_zone1.py:495 coping
- tools/asset_forge/builds/kit_zone1.py:513 arch_ring
- tools/asset_forge/builds/kit_zone1.py:526 doorway
- tools/asset_forge/builds/kit_zone1.py:546 arch_backing
- tools/asset_forge/builds/kit_zone1.py:560 voussoirs
- tools/asset_forge/builds/kit_zone1.py:578 window_wall
- tools/asset_forge/builds/kit_zone1.py:629 leaded
- tools/asset_forge/builds/kit_zone1.py:665 door
- tools/asset_forge/builds/kit_zone1.py:706 tri_pts
- tools/asset_forge/builds/kit_zone1.py:710 tri_half
- tools/asset_forge/builds/kit_zone1.py:715 in_tri
- tools/asset_forge/builds/kit_zone1.py:730 tri_edges
- tools/asset_forge/builds/kit_zone1.py:742 edge_planes
- tools/asset_forge/builds/kit_zone1.py:749 tile_piece
- tools/asset_forge/builds/kit_zone1.py:760 deck
- tools/asset_forge/builds/kit_zone1.py:807 mesh_tri_slab
- tools/asset_forge/builds/kit_zone1.py:814 joists
- tools/asset_forge/builds/kit_zone1.py:833 floor
- tools/asset_forge/builds/kit_zone1.py:842 floor_triangle
- tools/asset_forge/builds/kit_zone1.py:853 shack_legs
- tools/asset_forge/builds/kit_zone1.py:864 foundation
- tools/asset_forge/builds/kit_zone1.py:888 foundation_side
- tools/asset_forge/builds/kit_zone1.py:908 ring_band
- tools/asset_forge/builds/kit_zone1.py:925 cap_top
- tools/asset_forge/builds/kit_zone1.py:953 foundation_triangle
- tools/asset_forge/builds/kit_zone1.py:993 stairs
- tools/asset_forge/builds/kit_zone1.py:1026 pillar
- tools/asset_forge/builds/kit_zone1.py:1057 beam
- tools/asset_forge/builds/kit_zone1.py:1074 railing
- tools/asset_forge/builds/kit_zone1.py:1119 Slope
- tools/asset_forge/builds/kit_zone1.py:1170 half_tube
- tools/asset_forge/builds/kit_zone1.py:1202 roof_panel
- tools/asset_forge/builds/kit_zone1.py:1263 fascia
- tools/asset_forge/builds/kit_zone1.py:1272 roof
- tools/asset_forge/builds/kit_zone1.py:1278 ridge_cap
- tools/asset_forge/builds/kit_zone1.py:1297 ridge
- tools/asset_forge/builds/kit_zone1.py:1306 roof_corner
- tools/asset_forge/builds/kit_zone1.py:1351 gable
- tools/asset_forge/builds/kit_zone1.py:1377 flat_roof
- tools/asset_forge/builds/kit_zone1.py:1385 battlement
- tools/asset_forge/builds/kit_zone1.py:1397 battlement_corner
- tools/asset_forge/builds/kit_zone1.py:1449 fit_check
- tools/asset_forge/builds/kit_zone1.py:1477 all_keys

## tools/asset_forge/builds/masonry_table.py (29 lines) — Masonry Table (folder: stations): a heavy stone-topped table with a cut block, chisel, mallet and rubble.

## tools/asset_forge/builds/metal_weapons.py (802 lines) — The copper and bronze weapons, rebuilt like the plate armour (F941, Claude, Dec 10, 2026). Owner, Nov 27: "we 
- tools/asset_forge/builds/metal_weapons.py:38 _heights
- tools/asset_forge/builds/metal_weapons.py:48 _hammered
- tools/asset_forge/builds/metal_weapons.py:66 _lowfreq
- tools/asset_forge/builds/metal_weapons.py:77 _grime
- tools/asset_forge/builds/metal_weapons.py:88 _blade_png
- tools/asset_forge/builds/metal_weapons.py:116 _dark_png
- tools/asset_forge/builds/metal_weapons.py:130 sample
- tools/asset_forge/builds/metal_weapons.py:142 _mat
- tools/asset_forge/builds/metal_weapons.py:170 Metal
- tools/asset_forge/builds/metal_weapons.py:190 mesh
- tools/asset_forge/builds/metal_weapons.py:226 loft
- tools/asset_forge/builds/metal_weapons.py:242 lathe
- tools/asset_forge/builds/metal_weapons.py:255 ball
- tools/asset_forge/builds/metal_weapons.py:259 sweep
- tools/asset_forge/builds/metal_weapons.py:275 lens
- tools/asset_forge/builds/metal_weapons.py:279 ribbed
- tools/asset_forge/builds/metal_weapons.py:284 blade_ring
- tools/asset_forge/builds/metal_weapons.py:296 blade_z
- tools/asset_forge/builds/metal_weapons.py:304 slab
- tools/asset_forge/builds/metal_weapons.py:316 _relief
- tools/asset_forge/builds/metal_weapons.py:338 knot_patch
- tools/asset_forge/builds/metal_weapons.py:355 knot_ring
- tools/asset_forge/builds/metal_weapons.py:370 knot_annulus
- tools/asset_forge/builds/metal_weapons.py:387 medallion
- tools/asset_forge/builds/metal_weapons.py:408 band
- tools/asset_forge/builds/metal_weapons.py:416 handle
- tools/asset_forge/builds/metal_weapons.py:431 collar
- tools/asset_forge/builds/metal_weapons.py:442 _darker
- tools/asset_forge/builds/metal_weapons.py:451 wood
- tools/asset_forge/builds/metal_weapons.py:455 leather
- tools/asset_forge/builds/metal_weapons.py:459 flat_disc
- tools/asset_forge/builds/metal_weapons.py:465 sword_copper
- tools/asset_forge/builds/metal_weapons.py:482 sword_bronze
- tools/asset_forge/builds/metal_weapons.py:504 flanges
- tools/asset_forge/builds/metal_weapons.py:517 mace_copper
- tools/asset_forge/builds/metal_weapons.py:525 mace_bronze
- tools/asset_forge/builds/metal_weapons.py:535 octa_x
- tools/asset_forge/builds/metal_weapons.py:541 maul_handle
- tools/asset_forge/builds/metal_weapons.py:546 mace_2h_copper
- tools/asset_forge/builds/metal_weapons.py:560 spike
- tools/asset_forge/builds/metal_weapons.py:567 mace_2h_bronze
- tools/asset_forge/builds/metal_weapons.py:587 axe_blade
- tools/asset_forge/builds/metal_weapons.py:602 axe_blade_half
- tools/asset_forge/builds/metal_weapons.py:606 axe_handle
- tools/asset_forge/builds/metal_weapons.py:612 axe_2h_copper
- tools/asset_forge/builds/metal_weapons.py:627 axe_2h_bronze
- tools/asset_forge/builds/metal_weapons.py:644 spear_shaft
- tools/asset_forge/builds/metal_weapons.py:655 spear_copper
- tools/asset_forge/builds/metal_weapons.py:663 spear_bronze
- tools/asset_forge/builds/metal_weapons.py:676 _h
- tools/asset_forge/builds/metal_weapons.py:684 shield_face
- tools/asset_forge/builds/metal_weapons.py:691 rivet_ring
- tools/asset_forge/builds/metal_weapons.py:697 shield_copper
- tools/asset_forge/builds/metal_weapons.py:708 shield_bronze
- tools/asset_forge/builds/metal_weapons.py:726 shield_back
- tools/asset_forge/builds/metal_weapons.py:742 rrect_z
- tools/asset_forge/builds/metal_weapons.py:749 crossbow_base
- tools/asset_forge/builds/metal_weapons.py:771 crossbow_copper
- tools/asset_forge/builds/metal_weapons.py:779 crossbow_bronze

## tools/asset_forge/builds/monster_cave_bat.py (866 lines) — Cave Bat, rebuilt the Rock Beetle way (Claude, Nov 18, 2026; docs/art/CREATURE-RECIPE.md).
- tools/asset_forge/builds/monster_cave_bat.py:66 mat
- tools/asset_forge/builds/monster_cave_bat.py:78 _recalc
- tools/asset_forge/builds/monster_cave_bat.py:86 mesh_obj
- tools/asset_forge/builds/monster_cave_bat.py:99 ell
- tools/asset_forge/builds/monster_cave_bat.py:112 tube
- tools/asset_forge/builds/monster_cave_bat.py:140 claw
- tools/asset_forge/builds/monster_cave_bat.py:161 torso_at
- tools/asset_forge/builds/monster_cave_bat.py:170 in_face
- tools/asset_forge/builds/monster_cave_bat.py:244 tuft
- tools/asset_forge/builds/monster_cave_bat.py:423 sheet
- tools/asset_forge/builds/monster_cave_bat.py:495 W
- tools/asset_forge/builds/monster_cave_bat.py:508 wing_normal
- tools/asset_forge/builds/monster_cave_bat.py:513 bone
- tools/asset_forge/builds/monster_cave_bat.py:528 bez
- tools/asset_forge/builds/monster_cave_bat.py:538 membrane
- tools/asset_forge/builds/monster_cave_bat.py:570 poly
- tools/asset_forge/builds/monster_cave_bat.py:578 bez_part
- tools/asset_forge/builds/monster_cave_bat.py:587 tag
- tools/asset_forge/builds/monster_cave_bat.py:604 _on_skin
- tools/asset_forge/builds/monster_cave_bat.py:619 wing_glow
- tools/asset_forge/builds/monster_cave_bat.py:719 join_objs
- tools/asset_forge/builds/monster_cave_bat.py:746 paint
- tools/asset_forge/builds/monster_cave_bat.py:800 part
- tools/asset_forge/builds/monster_cave_bat.py:814 section

## tools/asset_forge/builds/monster_cave_spider.py (116 lines) — Cave Spider, a small Zone 1 pest (owner, Nov 19, 2026: "the spider is a Zone 1 pest"; decisions in
- tools/asset_forge/builds/monster_cave_spider.py:27 build

## tools/asset_forge/builds/monster_chain_warden.py (1195 lines) — Chain Warden (F1315, owner Dec 10): a big hooded jailer, about a head taller than a dwarf (1.75 m), NOT a dwar
- tools/asset_forge/builds/monster_chain_warden.py:34 _lin
- tools/asset_forge/builds/monster_chain_warden.py:39 _frame
- tools/asset_forge/builds/monster_chain_warden.py:47 _se
- tools/asset_forge/builds/monster_chain_warden.py:51 loft
- tools/asset_forge/builds/monster_chain_warden.py:81 shell
- tools/asset_forge/builds/monster_chain_warden.py:128 slab
- tools/asset_forge/builds/monster_chain_warden.py:148 frame_box
- tools/asset_forge/builds/monster_chain_warden.py:171 quilt
- tools/asset_forge/builds/monster_chain_warden.py:186 wraps
- tools/asset_forge/builds/monster_chain_warden.py:199 wool
- tools/asset_forge/builds/monster_chain_warden.py:208 leather
- tools/asset_forge/builds/monster_chain_warden.py:218 helm_face
- tools/asset_forge/builds/monster_chain_warden.py:235 combo
- tools/asset_forge/builds/monster_chain_warden.py:247 seam
- tools/asset_forge/builds/monster_chain_warden.py:264 patch
- tools/asset_forge/builds/monster_chain_warden.py:277 _rect_d
- tools/asset_forge/builds/monster_chain_warden.py:284 holes
- tools/asset_forge/builds/monster_chain_warden.py:297 scratches
- tools/asset_forge/builds/monster_chain_warden.py:319 torn
- tools/asset_forge/builds/monster_chain_warden.py:334 bvh_of
- tools/asset_forge/builds/monster_chain_warden.py:344 hit
- tools/asset_forge/builds/monster_chain_warden.py:355 rivet_set
- tools/asset_forge/builds/monster_chain_warden.py:374 merge
- tools/asset_forge/builds/monster_chain_warden.py:390 obox
- tools/asset_forge/builds/monster_chain_warden.py:401 buckle
- tools/asset_forge/builds/monster_chain_warden.py:427 panel
- tools/asset_forge/builds/monster_chain_warden.py:449 surf_path
- tools/asset_forge/builds/monster_chain_warden.py:460 ring_rays
- tools/asset_forge/builds/monster_chain_warden.py:471 torso_r
- tools/asset_forge/builds/monster_chain_warden.py:487 _ang
- tools/asset_forge/builds/monster_chain_warden.py:491 build_body
- tools/asset_forge/builds/monster_chain_warden.py:694 build_chest
- tools/asset_forge/builds/monster_chain_warden.py:758 build_belt_things
- tools/asset_forge/builds/monster_chain_warden.py:819 skirt_ry
- tools/asset_forge/builds/monster_chain_warden.py:830 build_flaps
- tools/asset_forge/builds/monster_chain_warden.py:878 build_head
- tools/asset_forge/builds/monster_chain_warden.py:925 eyes
- tools/asset_forge/builds/monster_chain_warden.py:937 _arm_cx
- tools/asset_forge/builds/monster_chain_warden.py:942 build_arm
- tools/asset_forge/builds/monster_chain_warden.py:1020 build_leg
- tools/asset_forge/builds/monster_chain_warden.py:1125 build

## tools/asset_forge/builds/monster_forge_golem.py (407 lines) — Forge Golem (F1305, owner Dec 9): a 3 m walking heap of carved stone held together by rusty iron, embers glowi
- tools/asset_forge/builds/monster_forge_golem.py:38 _lin
- tools/asset_forge/builds/monster_forge_golem.py:43 bvh_of
- tools/asset_forge/builds/monster_forge_golem.py:53 on_surface
- tools/asset_forge/builds/monster_forge_golem.py:68 build_arm
- tools/asset_forge/builds/monster_forge_golem.py:160 pauldron_block
- tools/asset_forge/builds/monster_forge_golem.py:210 sk_dir_hit
- tools/asset_forge/builds/monster_forge_golem.py:221 build_torso
- tools/asset_forge/builds/monster_forge_golem.py:275 build_head
- tools/asset_forge/builds/monster_forge_golem.py:282 eyes
- tools/asset_forge/builds/monster_forge_golem.py:296 build_leg
- tools/asset_forge/builds/monster_forge_golem.py:322 slim
- tools/asset_forge/builds/monster_forge_golem.py:343 build

## tools/asset_forge/builds/monster_forge_golem_trellis.py (374 lines) — RETIRED (Dec 9): the golem is now hand-built by builds/monster_forge_golem.py with stone_kit.py; kept for the 
- tools/asset_forge/builds/monster_forge_golem_trellis.py:60 coords
- tools/asset_forge/builds/monster_forge_golem_trellis.py:66 set_coords
- tools/asset_forge/builds/monster_forge_golem_trellis.py:71 load
- tools/asset_forge/builds/monster_forge_golem_trellis.py:88 tidy
- tools/asset_forge/builds/monster_forge_golem_trellis.py:127 shape
- tools/asset_forge/builds/monster_forge_golem_trellis.py:152 paint
- tools/asset_forge/builds/monster_forge_golem_trellis.py:197 core_mat
- tools/asset_forge/builds/monster_forge_golem_trellis.py:206 place
- tools/asset_forge/builds/monster_forge_golem_trellis.py:223 copy
- tools/asset_forge/builds/monster_forge_golem_trellis.py:231 ball
- tools/asset_forge/builds/monster_forge_golem_trellis.py:240 join
- tools/asset_forge/builds/monster_forge_golem_trellis.py:269 build
- tools/asset_forge/builds/monster_forge_golem_trellis.py:316 views

## tools/asset_forge/builds/monster_rock_beetle.py (827 lines) — Rock Beetle, hand-built to match the owner's approved pictures (Claude 3; MODEL-RULES Rule 1: hand-built only)
- tools/asset_forge/builds/monster_rock_beetle.py:69 rim_z
- tools/asset_forge/builds/monster_rock_beetle.py:80 _sp
- tools/asset_forge/builds/monster_rock_beetle.py:84 surf
- tools/asset_forge/builds/monster_rock_beetle.py:93 dir_of
- tools/asset_forge/builds/monster_rock_beetle.py:97 dir_xy
- tools/asset_forge/builds/monster_rock_beetle.py:104 dir_back
- tools/asset_forge/builds/monster_rock_beetle.py:111 dir_side
- tools/asset_forge/builds/monster_rock_beetle.py:123 amber_at
- tools/asset_forge/builds/monster_rock_beetle.py:151 _jitter
- tools/asset_forge/builds/monster_rock_beetle.py:164 frame
- tools/asset_forge/builds/monster_rock_beetle.py:172 hull2d
- tools/asset_forge/builds/monster_rock_beetle.py:191 simplify
- tools/asset_forge/builds/monster_rock_beetle.py:205 plate
- tools/asset_forge/builds/monster_rock_beetle.py:282 in_plate_area
- tools/asset_forge/builds/monster_rock_beetle.py:287 corner_indices
- tools/asset_forge/builds/monster_rock_beetle.py:317 boundary_loop
- tools/asset_forge/builds/monster_rock_beetle.py:337 cushion_plates
- tools/asset_forge/builds/monster_rock_beetle.py:477 amber_point
- tools/asset_forge/builds/monster_rock_beetle.py:518 belly_at
- tools/asset_forge/builds/monster_rock_beetle.py:548 mandible
- tools/asset_forge/builds/monster_rock_beetle.py:682 mushroom
- tools/asset_forge/builds/monster_rock_beetle.py:693 crystal_cluster
- tools/asset_forge/builds/monster_rock_beetle.py:705 on_shell
- tools/asset_forge/builds/monster_rock_beetle.py:756 barrel
- tools/asset_forge/builds/monster_rock_beetle.py:781 talon
- tools/asset_forge/builds/monster_rock_beetle.py:790 leg

## tools/asset_forge/builds/monster_rock_snail.py (649 lines) — Rock Snail, rebuilt the Rock Beetle way (Claude, Nov 17, 2026; docs/art/CREATURE-RECIPE.md, F68/F31).
- tools/asset_forge/builds/monster_rock_snail.py:60 mat
- tools/asset_forge/builds/monster_rock_snail.py:72 mesh_obj
- tools/asset_forge/builds/monster_rock_snail.py:82 ell
- tools/asset_forge/builds/monster_rock_snail.py:95 tube
- tools/asset_forge/builds/monster_rock_snail.py:120 _recalc
- tools/asset_forge/builds/monster_rock_snail.py:128 apply_scale
- tools/asset_forge/builds/monster_rock_snail.py:147 spow
- tools/asset_forge/builds/monster_rock_snail.py:151 egg
- tools/asset_forge/builds/monster_rock_snail.py:171 seam
- tools/asset_forge/builds/monster_rock_snail.py:198 stone_of
- tools/asset_forge/builds/monster_rock_snail.py:269 crystal
- tools/asset_forge/builds/monster_rock_snail.py:294 shell_top
- tools/asset_forge/builds/monster_rock_snail.py:359 catmull
- tools/asset_forge/builds/monster_rock_snail.py:581 join
- tools/asset_forge/builds/monster_rock_snail.py:599 split_stalk

## tools/asset_forge/builds/monster_soot_moth.py (439 lines) — Soot Moth, a flying enemy for the last dungeons (F1305, owner Dec 8). Hand-built by script (MODEL-RULES rule 1
- tools/asset_forge/builds/monster_soot_moth.py:39 _tile
- tools/asset_forge/builds/monster_soot_moth.py:47 _image
- tools/asset_forge/builds/monster_soot_moth.py:57 _tex_material
- tools/asset_forge/builds/monster_soot_moth.py:71 _lin
- tools/asset_forge/builds/monster_soot_moth.py:75 fur_material
- tools/asset_forge/builds/monster_soot_moth.py:92 wing_material
- tools/asset_forge/builds/monster_soot_moth.py:110 plain
- tools/asset_forge/builds/monster_soot_moth.py:115 body_shape
- tools/asset_forge/builds/monster_soot_moth.py:130 build_body
- tools/asset_forge/builds/monster_soot_moth.py:306 wing_z
- tools/asset_forge/builds/monster_soot_moth.py:310 dense
- tools/asset_forge/builds/monster_soot_moth.py:326 wing_uv
- tools/asset_forge/builds/monster_soot_moth.py:335 one_wing
- tools/asset_forge/builds/monster_soot_moth.py:358 _apply_and_join
- tools/asset_forge/builds/monster_soot_moth.py:373 _cut_in_three
- tools/asset_forge/builds/monster_soot_moth.py:402 build_wings
- tools/asset_forge/builds/monster_soot_moth.py:422 build

## tools/asset_forge/builds/monster_soot_moth_v1.py (764 lines) — F1317: the Soot Moth at Chain Warden detail ("same level of details and amazability", owner Dec 10).
- tools/asset_forge/builds/monster_soot_moth_v1.py:43 _lin
- tools/asset_forge/builds/monster_soot_moth_v1.py:47 moth_h
- tools/asset_forge/builds/monster_soot_moth_v1.py:64 add_tube
- tools/asset_forge/builds/monster_soot_moth_v1.py:107 tubes
- tools/asset_forge/builds/monster_soot_moth_v1.py:117 egg
- tools/asset_forge/builds/monster_soot_moth_v1.py:128 stone
- tools/asset_forge/builds/monster_soot_moth_v1.py:134 fur
- tools/asset_forge/builds/monster_soot_moth_v1.py:152 chitin
- tools/asset_forge/builds/monster_soot_moth_v1.py:178 rings_along
- tools/asset_forge/builds/monster_soot_moth_v1.py:190 Near
- tools/asset_forge/builds/monster_soot_moth_v1.py:232 ragged
- tools/asset_forge/builds/monster_soot_moth_v1.py:262 hole_poly
- tools/asset_forge/builds/monster_soot_moth_v1.py:269 _inside
- tools/asset_forge/builds/monster_soot_moth_v1.py:278 veins_of
- tools/asset_forge/builds/monster_soot_moth_v1.py:303 wing_stone
- tools/asset_forge/builds/monster_soot_moth_v1.py:423 lock
- tools/asset_forge/builds/monster_soot_moth_v1.py:437 body_rings
- tools/asset_forge/builds/monster_soot_moth_v1.py:450 seg_detail
- tools/asset_forge/builds/monster_soot_moth_v1.py:468 build_body
- tools/asset_forge/builds/monster_soot_moth_v1.py:518 near_root
- tools/asset_forge/builds/monster_soot_moth_v1.py:522 near_hip
- tools/asset_forge/builds/monster_soot_moth_v1.py:526 build_head
- tools/asset_forge/builds/monster_soot_moth_v1.py:559 wing_root
- tools/asset_forge/builds/monster_soot_moth_v1.py:570 spike_specs
- tools/asset_forge/builds/monster_soot_moth_v1.py:591 leg_stone
- tools/asset_forge/builds/monster_soot_moth_v1.py:613 build_legs
- tools/asset_forge/builds/monster_soot_moth_v1.py:648 build_antenna
- tools/asset_forge/builds/monster_soot_moth_v1.py:690 build

## tools/asset_forge/builds/new_pieces_common.py (254 lines) — Shared helpers for the batch-2 new pieces (docs/design/new-pieces-plan.md), used by all three kits
- tools/asset_forge/builds/new_pieces_common.py:15 _since
- tools/asset_forge/builds/new_pieces_common.py:19 tag
- tools/asset_forge/builds/new_pieces_common.py:25 flip_down
- tools/asset_forge/builds/new_pieces_common.py:34 bevel
- tools/asset_forge/builds/new_pieces_common.py:41 lattice
- tools/asset_forge/builds/new_pieces_common.py:75 cut_round_hole
- tools/asset_forge/builds/new_pieces_common.py:117 ring_mesh
- tools/asset_forge/builds/new_pieces_common.py:139 disc_poly
- tools/asset_forge/builds/new_pieces_common.py:144 face_slab
- tools/asset_forge/builds/new_pieces_common.py:157 _fix_normals
- tools/asset_forge/builds/new_pieces_common.py:166 pyramid_cap
- tools/asset_forge/builds/new_pieces_common.py:228 clip_to_disc
- tools/asset_forge/builds/new_pieces_common.py:241 lid_boards

## tools/asset_forge/builds/new_pieces_sketch.py (221 lines) — Rough SKETCHES of 7 proposed building pieces (owner, Nov 21: the piece KINDS a big survival builder has that w
- tools/asset_forge/builds/new_pieces_sketch.py:17 mat
- tools/asset_forge/builds/new_pieces_sketch.py:28 g2b
- tools/asset_forge/builds/new_pieces_sketch.py:33 mesh
- tools/asset_forge/builds/new_pieces_sketch.py:47 prism_xz
- tools/asset_forge/builds/new_pieces_sketch.py:57 prism_xy
- tools/asset_forge/builds/new_pieces_sketch.py:67 prism_zy
- tools/asset_forge/builds/new_pieces_sketch.py:77 fix_normals
- tools/asset_forge/builds/new_pieces_sketch.py:87 box
- tools/asset_forge/builds/new_pieces_sketch.py:93 cyl
- tools/asset_forge/builds/new_pieces_sketch.py:98 boolean
- tools/asset_forge/builds/new_pieces_sketch.py:108 stairs_corner
- tools/asset_forge/builds/new_pieces_sketch.py:127 stairs_spiral
- tools/asset_forge/builds/new_pieces_sketch.py:142 railing_stairs
- tools/asset_forge/builds/new_pieces_sketch.py:152 sloped_wall_down
- tools/asset_forge/builds/new_pieces_sketch.py:157 edge_strip
- tools/asset_forge/builds/new_pieces_sketch.py:163 roof_cap
- tools/asset_forge/builds/new_pieces_sketch.py:173 floor_hatch
- tools/asset_forge/builds/new_pieces_sketch.py:189 lattice_wall

## tools/asset_forge/builds/night_decor.py (954 lines) — Decor remade from the night pictures decor_* (furniture per building style, lights, storage, mine props,
- tools/asset_forge/builds/night_decor.py:22 legs4
- tools/asset_forge/builds/night_decor.py:31 plank_top
- tools/asset_forge/builds/night_decor.py:39 rope_tie
- tools/asset_forge/builds/night_decor.py:47 blanket
- tools/asset_forge/builds/night_decor.py:53 cushion
- tools/asset_forge/builds/night_decor.py:58 stone_blocks
- tools/asset_forge/builds/night_decor.py:73 rug_mesh
- tools/asset_forge/builds/night_decor.py:91 shack_bed
- tools/asset_forge/builds/night_decor.py:105 shack_table
- tools/asset_forge/builds/night_decor.py:119 shack_stool
- tools/asset_forge/builds/night_decor.py:127 shack_bench
- tools/asset_forge/builds/night_decor.py:136 shack_shelf
- tools/asset_forge/builds/night_decor.py:149 shack_nightstand
- tools/asset_forge/builds/night_decor.py:159 shack_peg_rack
- tools/asset_forge/builds/night_decor.py:169 shack_rug
- tools/asset_forge/builds/night_decor.py:174 stone_bed
- tools/asset_forge/builds/night_decor.py:186 stone_table
- tools/asset_forge/builds/night_decor.py:197 stone_stool
- tools/asset_forge/builds/night_decor.py:207 stone_throne
- tools/asset_forge/builds/night_decor.py:220 stone_wall_shelf
- tools/asset_forge/builds/night_decor.py:230 stone_weapon_plaque
- tools/asset_forge/builds/night_decor.py:243 stone_chest
- tools/asset_forge/builds/night_decor.py:252 stone_rug
- tools/asset_forge/builds/night_decor.py:257 brick_box
- tools/asset_forge/builds/night_decor.py:274 hearth_bed
- tools/asset_forge/builds/night_decor.py:291 hearth_table
- tools/asset_forge/builds/night_decor.py:303 hearth_chair
- tools/asset_forge/builds/night_decor.py:314 hearth_fireplace
- tools/asset_forge/builds/night_decor.py:335 hearth_dresser
- tools/asset_forge/builds/night_decor.py:349 hearth_planter
- tools/asset_forge/builds/night_decor.py:358 hearth_pot_rack
- tools/asset_forge/builds/night_decor.py:378 hearth_rug
- tools/asset_forge/builds/night_decor.py:383 hanging_lantern
- tools/asset_forge/builds/night_decor.py:392 lantern_body
- tools/asset_forge/builds/night_decor.py:403 brazier
- tools/asset_forge/builds/night_decor.py:413 candle_cluster
- tools/asset_forge/builds/night_decor.py:421 chandelier
- tools/asset_forge/builds/night_decor.py:437 crystal_lamp_post
- tools/asset_forge/builds/night_decor.py:450 wall_torch
- tools/asset_forge/builds/night_decor.py:461 firefly_jar
- tools/asset_forge/builds/night_decor.py:470 stone_lantern
- tools/asset_forge/builds/night_decor.py:483 crate
- tools/asset_forge/builds/night_decor.py:495 crate_stack
- tools/asset_forge/builds/night_decor.py:500 grain_sacks
- tools/asset_forge/builds/night_decor.py:510 cheese_shelf
- tools/asset_forge/builds/night_decor.py:524 keg
- tools/asset_forge/builds/night_decor.py:537 hanging_herbs
- tools/asset_forge/builds/night_decor.py:550 ore_basket
- tools/asset_forge/builds/night_decor.py:559 firewood_rack
- tools/asset_forge/builds/night_decor.py:571 tavern_table
- tools/asset_forge/builds/night_decor.py:586 mine_cart
- tools/asset_forge/builds/night_decor.py:602 rail_track
- tools/asset_forge/builds/night_decor.py:610 signpost
- tools/asset_forge/builds/night_decor.py:618 timber_stack
- tools/asset_forge/builds/night_decor.py:634 _tight_rope
- tools/asset_forge/builds/night_decor.py:684 rope_fence
- tools/asset_forge/builds/night_decor.py:696 plank_board
- tools/asset_forge/builds/night_decor.py:709 wall_post
- tools/asset_forge/builds/night_decor.py:715 banner
- tools/asset_forge/builds/night_decor.py:724 banner_anvil
- tools/asset_forge/builds/night_decor.py:731 banner_landscape
- tools/asset_forge/builds/night_decor.py:739 horn_plaque
- tools/asset_forge/builds/night_decor.py:746 fossil_plaque
- tools/asset_forge/builds/night_decor.py:757 crossed_pickaxes
- tools/asset_forge/builds/night_decor.py:766 bat_trophy
- tools/asset_forge/builds/night_decor.py:778 rune_shield
- tools/asset_forge/builds/night_decor.py:788 map_board
- tools/asset_forge/builds/night_decor.py:800 mushroom_planter
- tools/asset_forge/builds/night_decor.py:809 potted_fungus
- tools/asset_forge/builds/night_decor.py:817 hanging_basket
- tools/asset_forge/builds/night_decor.py:833 stepping_stones
- tools/asset_forge/builds/night_decor.py:842 mushroom_fountain
- tools/asset_forge/builds/night_decor.py:855 mushroom_stool
- tools/asset_forge/builds/night_decor.py:864 glow_trellis
- tools/asset_forge/builds/night_decor.py:879 mossy_bench
- tools/asset_forge/builds/night_decor.py:891 beam
- tools/asset_forge/builds/night_decor.py:903 pole
- tools/asset_forge/builds/night_decor.py:908 brace_corner

## tools/asset_forge/builds/night_fixes.py (423 lines) — Stations remade from the night "fix" pictures (FEEDBACK F34-F65), one object per picture.
- tools/asset_forge/builds/night_fixes.py:15 _pear
- tools/asset_forge/builds/night_fixes.py:27 bellows
- tools/asset_forge/builds/night_fixes.py:52 campfire
- tools/asset_forge/builds/night_fixes.py:66 carpenters_vise
- tools/asset_forge/builds/night_fixes.py:105 tanning_rack
- tools/asset_forge/builds/night_fixes.py:161 chest_small
- tools/asset_forge/builds/night_fixes.py:192 chopping_block
- tools/asset_forge/builds/night_fixes.py:219 _chain
- tools/asset_forge/builds/night_fixes.py:232 cooking_pot
- tools/asset_forge/builds/night_fixes.py:275 grindstone
- tools/asset_forge/builds/night_fixes.py:294 stone_saw
- tools/asset_forge/builds/night_fixes.py:323 tool_rack
- tools/asset_forge/builds/night_fixes.py:355 training_dummy

## tools/asset_forge/builds/night_materials.py (421 lines) — Material items remade from the night pictures materials_1..4 (F56), one object per picture cell.
- tools/asset_forge/builds/night_materials.py:18 C
- tools/asset_forge/builds/night_materials.py:36 lump
- tools/asset_forge/builds/night_materials.py:45 sphere
- tools/asset_forge/builds/night_materials.py:57 rootwood
- tools/asset_forge/builds/night_materials.py:67 plank_root
- tools/asset_forge/builds/night_materials.py:74 mushroom_wood
- tools/asset_forge/builds/night_materials.py:83 plank_mushroom
- tools/asset_forge/builds/night_materials.py:90 rope
- tools/asset_forge/builds/night_materials.py:96 leather
- tools/asset_forge/builds/night_materials.py:105 ingot
- tools/asset_forge/builds/night_materials.py:110 clay_brick
- tools/asset_forge/builds/night_materials.py:115 block
- tools/asset_forge/builds/night_materials.py:120 lantern_lens
- tools/asset_forge/builds/night_materials.py:130 rock
- tools/asset_forge/builds/night_materials.py:140 clay
- tools/asset_forge/builds/night_materials.py:147 coal
- tools/asset_forge/builds/night_materials.py:156 fiber
- tools/asset_forge/builds/night_materials.py:165 moss
- tools/asset_forge/builds/night_materials.py:173 dirt
- tools/asset_forge/builds/night_materials.py:181 amberrock
- tools/asset_forge/builds/night_materials.py:186 rusty_scrap
- tools/asset_forge/builds/night_materials.py:198 copper_scrap
- tools/asset_forge/builds/night_materials.py:215 bronze_scrap
- tools/asset_forge/builds/night_materials.py:231 critter_hide
- tools/asset_forge/builds/night_materials.py:240 chitin_plate
- tools/asset_forge/builds/night_materials.py:249 shell_piece
- tools/asset_forge/builds/night_materials.py:260 wing
- tools/asset_forge/builds/night_materials.py:271 bat_fang
- tools/asset_forge/builds/night_materials.py:280 needle
- tools/asset_forge/builds/night_materials.py:285 glow_gland
- tools/asset_forge/builds/night_materials.py:294 spitter_gill
- tools/asset_forge/builds/night_materials.py:302 ironshell_plate
- tools/asset_forge/builds/night_materials.py:311 sivix_silk
- tools/asset_forge/builds/night_materials.py:317 spore_powder
- tools/asset_forge/builds/night_materials.py:326 venom_sac
- tools/asset_forge/builds/night_materials.py:337 crystal_on_rock
- tools/asset_forge/builds/night_materials.py:348 slime
- tools/asset_forge/builds/night_materials.py:355 root_tuber
- tools/asset_forge/builds/night_materials.py:366 shroom

## tools/asset_forge/builds/night_stations.py (548 lines) — Stations rebuilt from the night pictures (assets/concepts/night-2026-11-15/), one object per picture,
- tools/asset_forge/builds/night_stations.py:23 J
- tools/asset_forge/builds/night_stations.py:27 T
- tools/asset_forge/builds/night_stations.py:31 B
- tools/asset_forge/builds/night_stations.py:35 _fix
- tools/asset_forge/builds/night_stations.py:44 mesh
- tools/asset_forge/builds/night_stations.py:48 log
- tools/asset_forge/builds/night_stations.py:84 stone
- tools/asset_forge/builds/night_stations.py:89 stone_tone
- tools/asset_forge/builds/night_stations.py:94 rivet
- tools/asset_forge/builds/night_stations.py:98 cband
- tools/asset_forge/builds/night_stations.py:111 plank
- tools/asset_forge/builds/night_stations.py:115 ring_of
- tools/asset_forge/builds/night_stations.py:121 ember_bed
- tools/asset_forge/builds/night_stations.py:129 disc
- tools/asset_forge/builds/night_stations.py:138 water_disc
- tools/asset_forge/builds/night_stations.py:145 stream
- tools/asset_forge/builds/night_stations.py:151 twin_smelter
- tools/asset_forge/builds/night_stations.py:202 furnace_dome
- tools/asset_forge/builds/night_stations.py:240 crucible
- tools/asset_forge/builds/night_stations.py:247 gem_bench
- tools/asset_forge/builds/night_stations.py:322 gem_mat
- tools/asset_forge/builds/night_stations.py:333 mesh_cloth
- tools/asset_forge/builds/night_stations.py:359 drip_bucket
- tools/asset_forge/builds/night_stations.py:386 copper_drip_basin
- tools/asset_forge/builds/night_stations.py:430 crystal_sconce
- tools/asset_forge/builds/night_stations.py:458 glow_marker
- tools/asset_forge/builds/night_stations.py:482 carve
- tools/asset_forge/builds/night_stations.py:493 rune_slab

## tools/asset_forge/builds/plate_limbs.py (418 lines) — The plate sets' layered shoulders, legs and boots (split out of iron_king_parts.py, Dec 11, F736).
- tools/asset_forge/builds/plate_limbs.py:10 lm
- tools/asset_forge/builds/plate_limbs.py:14 _bvh
- tools/asset_forge/builds/plate_limbs.py:26 copy_bones
- tools/asset_forge/builds/plate_limbs.py:69 _blur
- tools/asset_forge/builds/plate_limbs.py:78 envelope
- tools/asset_forge/builds/plate_limbs.py:99 plate

## tools/asset_forge/builds/rope_ladder.py (26 lines) — Rope Ladder (folder: stations): two twisted ropes tied round a top bar, wooden rungs lashed to the ropes.

## tools/asset_forge/builds/ruin_wall_versions.py (213 lines) — More broken-wall versions (owner, Dec 8, F1229: "we only have a broken wall where the top left of the brick is
- tools/asset_forge/builds/ruin_wall_versions.py:73 top_at
- tools/asset_forge/builds/ruin_wall_versions.py:85 parts
- tools/asset_forge/builds/ruin_wall_versions.py:89 break_wall
- tools/asset_forge/builds/ruin_wall_versions.py:131 sheet_line
- tools/asset_forge/builds/ruin_wall_versions.py:159 brick
- tools/asset_forge/builds/ruin_wall_versions.py:172 stone_sheet
- tools/asset_forge/builds/ruin_wall_versions.py:180 stone

## tools/asset_forge/builds/rune_slab.py (56 lines) — Rune Slab (folder: stations): a tall standing stone on a stepped plinth with a carved border, a glowing rune c
- tools/asset_forge/builds/rune_slab.py:24 groove

## tools/asset_forge/builds/shack_head_wheel.py (172 lines) — Delver's Shack Head Wheel (owner, Nov 25, F899: the big wheel on top of ruin 12's mine headframe, a Shack piec
- tools/asset_forge/builds/shack_head_wheel.py:31 P
- tools/asset_forge/builds/shack_head_wheel.py:35 bevel
- tools/asset_forge/builds/shack_head_wheel.py:43 segment
- tools/asset_forge/builds/shack_head_wheel.py:57 prism_z
- tools/asset_forge/builds/shack_head_wheel.py:86 iron
- tools/asset_forge/builds/shack_head_wheel.py:90 head_wheel

## tools/asset_forge/builds/shack_v2.py (1722 lines) — Delver's Shack, version 2 (owner, Nov 15): the first 4 pieces rebuilt to match the turnaround sheet
- tools/asset_forge/builds/shack_v2.py:28 bolt
- tools/asset_forge/builds/shack_v2.py:37 xrope
- tools/asset_forge/builds/shack_v2.py:54 post
- tools/asset_forge/builds/shack_v2.py:59 planks
- tools/asset_forge/builds/shack_v2.py:86 wall_frame
- tools/asset_forge/builds/shack_v2.py:102 wall
- tools/asset_forge/builds/shack_v2.py:110 circle_cut
- tools/asset_forge/builds/shack_v2.py:117 doorway
- tools/asset_forge/builds/shack_v2.py:156 door
- tools/asset_forge/builds/shack_v2.py:185 foundation
- tools/asset_forge/builds/shack_v2.py:215 roof
- tools/asset_forge/builds/shack_v2.py:250 _flat
- tools/asset_forge/builds/shack_v2.py:256 facet_log
- tools/asset_forge/builds/shack_v2.py:291 boulder
- tools/asset_forge/builds/shack_v2.py:306 rough_board
- tools/asset_forge/builds/shack_v2.py:346 real_log
- tools/asset_forge/builds/shack_v2.py:406 peg
- tools/asset_forge/builds/shack_v2.py:419 foundation_v3
- tools/asset_forge/builds/shack_v2.py:472 rough_ring
- tools/asset_forge/builds/shack_v2.py:498 rough_vboard
- tools/asset_forge/builds/shack_v2.py:537 hewn
- tools/asset_forge/builds/shack_v2.py:541 pegs_on
- tools/asset_forge/builds/shack_v2.py:545 wall_v3
- tools/asset_forge/builds/shack_v2.py:567 doorway_v3
- tools/asset_forge/builds/shack_v2.py:618 door_v3
- tools/asset_forge/builds/shack_v2.py:659 window_wall_v3
- tools/asset_forge/builds/shack_v2.py:718 _inside
- tools/asset_forge/builds/shack_v2.py:722 shingle_slope
- tools/asset_forge/builds/shack_v2.py:773 roof_v3
- tools/asset_forge/builds/shack_v2.py:795 roof_corner_v3
- tools/asset_forge/builds/shack_v2.py:830 ridge_v3
- tools/asset_forge/builds/shack_v2.py:849 gable_v3
- tools/asset_forge/builds/shack_v2.py:893 board_x
- tools/asset_forge/builds/shack_v2.py:903 side_board
- tools/asset_forge/builds/shack_v2.py:912 stairs_v3
- tools/asset_forge/builds/shack_v2.py:942 ramp_v3
- tools/asset_forge/builds/shack_v2.py:988 ladder_v3
- tools/asset_forge/builds/shack_v2.py:1001 railing_v3
- tools/asset_forge/builds/shack_v2.py:1018 beam_v3
- tools/asset_forge/builds/shack_v2.py:1025 pillar_v3
- tools/asset_forge/builds/shack_v2.py:1033 brace_v3
- tools/asset_forge/builds/shack_v2.py:1044 mine_prop_v3
- tools/asset_forge/builds/shack_v2.py:1067 deck_boards
- tools/asset_forge/builds/shack_v2.py:1098 rim_beams
- tools/asset_forge/builds/shack_v2.py:1118 floor_v3
- tools/asset_forge/builds/shack_v2.py:1128 floor_triangle_v3
- tools/asset_forge/builds/shack_v2.py:1142 _hewn_style
- tools/asset_forge/builds/shack_v2.py:1151 foundation_triangle_v3
- tools/asset_forge/builds/shack_v2.py:1179 wall_any_v3
- tools/asset_forge/builds/shack_v2.py:1206 foundation_leg_v3
- tools/asset_forge/builds/shack_v2.py:1212 foundation_foot_v3
- tools/asset_forge/builds/shack_v2.py:1222 fit_uv
- tools/asset_forge/builds/shack_v2.py:1255 paint
- tools/asset_forge/builds/shack_v2.py:1277 _uvs
- tools/asset_forge/builds/shack_v2.py:1284 paint3
- tools/asset_forge/builds/shack_v2.py:1407 _hewn
- tools/asset_forge/builds/shack_v2.py:1414 _mix
- tools/asset_forge/builds/shack_v2.py:1437 _shrink
- tools/asset_forge/builds/shack_v2.py:1448 wedge_board
- tools/asset_forge/builds/shack_v2.py:1454 stairs_corner_v3
- tools/asset_forge/builds/shack_v2.py:1505 stairs_spiral_v3
- tools/asset_forge/builds/shack_v2.py:1551 stairs_spiral_stacked_v3
- tools/asset_forge/builds/shack_v2.py:1556 railing_stairs_v3
- tools/asset_forge/builds/shack_v2.py:1592 sloped_wall_down_v3
- tools/asset_forge/builds/shack_v2.py:1599 edge_board
- tools/asset_forge/builds/shack_v2.py:1608 edge_strip_v3
- tools/asset_forge/builds/shack_v2.py:1621 floor_hatch_v3
- tools/asset_forge/builds/shack_v2.py:1641 lattice_wall_v3
- tools/asset_forge/builds/shack_v2.py:1656 roof_cap_v3
- tools/asset_forge/builds/shack_v2.py:1682 make_grey

## tools/asset_forge/builds/skeleton_gear.py (366 lines) — The skeleton miners' picks and beards, hand-built again (F1343, Claude, Dec 11, 2026). Owner, Dec 11 (Pell's D
- tools/asset_forge/builds/skeleton_gear.py:28 _lowfreq
- tools/asset_forge/builds/skeleton_gear.py:39 _save
- tools/asset_forge/builds/skeleton_gear.py:49 _iron_png
- tools/asset_forge/builds/skeleton_gear.py:71 _strand_png
- tools/asset_forge/builds/skeleton_gear.py:92 _mat
- tools/asset_forge/builds/skeleton_gear.py:108 iron_mats
- tools/asset_forge/builds/skeleton_gear.py:117 _ring
- tools/asset_forge/builds/skeleton_gear.py:136 sweep
- tools/asset_forge/builds/skeleton_gear.py:150 solid
- tools/asset_forge/builds/skeleton_gear.py:189 lathe
- tools/asset_forge/builds/skeleton_gear.py:200 pick
- tools/asset_forge/builds/skeleton_gear.py:303 beard

## tools/asset_forge/builds/smelter.py (17 lines) — Smelter (folder: stations): a stone dome with a copper-banded chimney, flames and a glowing crucible in its mo

## tools/asset_forge/builds/spiral_layout.py (173 lines) — F716 (owner, Nov 22: "my dwarf had a very hard time climbing them, and they should come to a solid block"):
- tools/asset_forge/builds/spiral_layout.py:34 at
- tools/asset_forge/builds/spiral_layout.py:38 sq
- tools/asset_forge/builds/spiral_layout.py:44 tread_top
- tools/asset_forge/builds/spiral_layout.py:48 slope_y
- tools/asset_forge/builds/spiral_layout.py:53 rail_top
- tools/asset_forge/builds/spiral_layout.py:57 _notch
- tools/asset_forge/builds/spiral_layout.py:68 tread_polys
- tools/asset_forge/builds/spiral_layout.py:84 _ccw
- tools/asset_forge/builds/spiral_layout.py:90 _side_point
- tools/asset_forge/builds/spiral_layout.py:94 build

## tools/asset_forge/builds/stone_oven.py (84 lines) — Stone Oven (folder: stations; kitchen level 3, owner Nov 20): a squat stacked-stone base, a clay-plastered bar

## tools/asset_forge/builds/stone_saw.py (31 lines) — Stone Saw (folder: stations): two wooden A-frames holding a big round iron saw blade on an axle, with a crank.

## tools/asset_forge/builds/stonehold_v2.py (1553 lines) — Stonehold, version 2 (owner, Nov 17): set 1 rebuilt to match the turnaround sheet
- tools/asset_forge/builds/stonehold_v2.py:34 stone_m
- tools/asset_forge/builds/stonehold_v2.py:38 mortar_m
- tools/asset_forge/builds/stonehold_v2.py:42 timber_m
- tools/asset_forge/builds/stonehold_v2.py:46 copper_m
- tools/asset_forge/builds/stonehold_v2.py:50 _tag
- tools/asset_forge/builds/stonehold_v2.py:56 _new_since
- tools/asset_forge/builds/stonehold_v2.py:60 chisel
- tools/asset_forge/builds/stonehold_v2.py:95 block
- tools/asset_forge/builds/stonehold_v2.py:104 _inset
- tools/asset_forge/builds/stonehold_v2.py:127 _folds
- tools/asset_forge/builds/stonehold_v2.py:143 prism
- tools/asset_forge/builds/stonehold_v2.py:174 backing
- tools/asset_forge/builds/stonehold_v2.py:197 rivet
- tools/asset_forge/builds/stonehold_v2.py:201 copper_band
- tools/asset_forge/builds/stonehold_v2.py:218 _cut_by_circle
- tools/asset_forge/builds/stonehold_v2.py:289 courses
- tools/asset_forge/builds/stonehold_v2.py:352 wall
- tools/asset_forge/builds/stonehold_v2.py:356 ring_stones
- tools/asset_forge/builds/stonehold_v2.py:391 doorway
- tools/asset_forge/builds/stonehold_v2.py:405 half_wall
- tools/asset_forge/builds/stonehold_v2.py:409 wall_narrow
- tools/asset_forge/builds/stonehold_v2.py:413 iron_m
- tools/asset_forge/builds/stonehold_v2.py:417 window_wall
- tools/asset_forge/builds/stonehold_v2.py:450 window_wide
- tools/asset_forge/builds/stonehold_v2.py:454 pillar
- tools/asset_forge/builds/stonehold_v2.py:480 beam
- tools/asset_forge/builds/stonehold_v2.py:498 beam_half
- tools/asset_forge/builds/stonehold_v2.py:502 door
- tools/asset_forge/builds/stonehold_v2.py:533 flagstones
- tools/asset_forge/builds/stonehold_v2.py:561 foundation
- tools/asset_forge/builds/stonehold_v2.py:605 stairs
- tools/asset_forge/builds/stonehold_v2.py:621 stair_waist
- tools/asset_forge/builds/stonehold_v2.py:639 foundation_steps
- tools/asset_forge/builds/stonehold_v2.py:643 ramp
- tools/asset_forge/builds/stonehold_v2.py:672 baluster
- tools/asset_forge/builds/stonehold_v2.py:703 railing
- tools/asset_forge/builds/stonehold_v2.py:721 _post_stones
- tools/asset_forge/builds/stonehold_v2.py:732 stairs_corner
- tools/asset_forge/builds/stonehold_v2.py:777 stone_drums
- tools/asset_forge/builds/stonehold_v2.py:790 spiral_rail
- tools/asset_forge/builds/stonehold_v2.py:800 spiral_baluster
- tools/asset_forge/builds/stonehold_v2.py:825 stone_pier
- tools/asset_forge/builds/stonehold_v2.py:837 stairs_spiral
- tools/asset_forge/builds/stonehold_v2.py:858 stairs_spiral_stacked
- tools/asset_forge/builds/stonehold_v2.py:866 _stair_tread_tops
- tools/asset_forge/builds/stonehold_v2.py:872 stair_baluster
- tools/asset_forge/builds/stonehold_v2.py:903 railing_stairs
- tools/asset_forge/builds/stonehold_v2.py:941 floor
- tools/asset_forge/builds/stonehold_v2.py:946 floor_half
- tools/asset_forge/builds/stonehold_v2.py:950 small_floor
- tools/asset_forge/builds/stonehold_v2.py:954 ceiling_panel
- tools/asset_forge/builds/stonehold_v2.py:958 _tri_flagstones
- tools/asset_forge/builds/stonehold_v2.py:997 floor_triangle
- tools/asset_forge/builds/stonehold_v2.py:1013 foundation_half
- tools/asset_forge/builds/stonehold_v2.py:1017 foundation_triangle
- tools/asset_forge/builds/stonehold_v2.py:1045 sloped_wall
- tools/asset_forge/builds/stonehold_v2.py:1057 slab_xz
- tools/asset_forge/builds/stonehold_v2.py:1076 floor_rim
- tools/asset_forge/builds/stonehold_v2.py:1097 flat_roof
- tools/asset_forge/builds/stonehold_v2.py:1112 battlement
- tools/asset_forge/builds/stonehold_v2.py:1145 door_broken
- tools/asset_forge/builds/stonehold_v2.py:1207 ruin_wall_worn
- tools/asset_forge/builds/stonehold_v2.py:1217 ruin_wall_collapsed
- tools/asset_forge/builds/stonehold_v2.py:1232 ruin_rubble
- tools/asset_forge/builds/stonehold_v2.py:1255 gateway
- tools/asset_forge/builds/stonehold_v2.py:1268 gate_leaf
- tools/asset_forge/builds/stonehold_v2.py:1304 gate_broken
- tools/asset_forge/builds/stonehold_v2.py:1321 _straw_m
- tools/asset_forge/builds/stonehold_v2.py:1325 straw_dummy
- tools/asset_forge/builds/stonehold_v2.py:1345 archery_target
- tools/asset_forge/builds/stonehold_v2.py:1369 spear_rack
- tools/asset_forge/builds/stonehold_v2.py:1387 boulder
- tools/asset_forge/builds/stonehold_v2.py:1409 sloped_wall_down
- tools/asset_forge/builds/stonehold_v2.py:1416 edge_strip
- tools/asset_forge/builds/stonehold_v2.py:1428 _hatch_lid
- tools/asset_forge/builds/stonehold_v2.py:1445 floor_hatch
- tools/asset_forge/builds/stonehold_v2.py:1460 lattice_wall
- tools/asset_forge/builds/stonehold_v2.py:1495 paint
- tools/asset_forge/builds/stonehold_v2.py:1518 make_grey

## tools/asset_forge/builds/stonehold_v2_frame.py (106 lines) — Stonehold, version 2: the brace and the ladder (owner, Nov 20: Stonehold gets the same frame pieces as the Sha
- tools/asset_forge/builds/stonehold_v2_frame.py:23 tagged
- tools/asset_forge/builds/stonehold_v2_frame.py:31 iron_rivet
- tools/asset_forge/builds/stonehold_v2_frame.py:35 brace
- tools/asset_forge/builds/stonehold_v2_frame.py:61 ladder

## tools/asset_forge/builds/stonehold_v2_spire.py (320 lines) — The Lantern Spire (owner, Nov 20: ruin 4 of Zone 1, a tall thin round Stonehold beacon tower): its fire bowl, 
- tools/asset_forge/builds/stonehold_v2_spire.py:34 meshes
- tools/asset_forge/builds/stonehold_v2_spire.py:38 since
- tools/asset_forge/builds/stonehold_v2_spire.py:42 bake
- tools/asset_forge/builds/stonehold_v2_spire.py:53 at
- tools/asset_forge/builds/stonehold_v2_spire.py:58 piece
- tools/asset_forge/builds/stonehold_v2_spire.py:67 ring_dir
- tools/asset_forge/builds/stonehold_v2_spire.py:72 godot
- tools/asset_forge/builds/stonehold_v2_spire.py:76 centre
- tools/asset_forge/builds/stonehold_v2_spire.py:81 settle
- tools/asset_forge/builds/stonehold_v2_spire.py:91 _bowl
- tools/asset_forge/builds/stonehold_v2_spire.py:119 _plinth_and_pedestal
- tools/asset_forge/builds/stonehold_v2_spire.py:144 beacon_bowl
- tools/asset_forge/builds/stonehold_v2_spire.py:153 beacon_bowl_fallen
- tools/asset_forge/builds/stonehold_v2_spire.py:185 lie
- tools/asset_forge/builds/stonehold_v2_spire.py:190 hrel
- tools/asset_forge/builds/stonehold_v2_spire.py:195 broken_wall
- tools/asset_forge/builds/stonehold_v2_spire.py:213 keep_below
- tools/asset_forge/builds/stonehold_v2_spire.py:228 spire_top_fallen
- tools/asset_forge/builds/stonehold_v2_spire.py:279 spire_wall_chunk

## tools/asset_forge/builds/stonehold_v2_twin.py (263 lines) — The Twin Gate (owner, Nov 21: ruin 6 of Zone 1, the first showpiece, docs/design/GRAND-RUIN-RECIPE.md): the ne
- tools/asset_forge/builds/stonehold_v2_twin.py:38 meshes
- tools/asset_forge/builds/stonehold_v2_twin.py:42 side
- tools/asset_forge/builds/stonehold_v2_twin.py:48 clip_y
- tools/asset_forge/builds/stonehold_v2_twin.py:67 corbel
- tools/asset_forge/builds/stonehold_v2_twin.py:83 cornice
- tools/asset_forge/builds/stonehold_v2_twin.py:97 cornice_corner
- tools/asset_forge/builds/stonehold_v2_twin.py:108 buttress
- tools/asset_forge/builds/stonehold_v2_twin.py:144 arc
- tools/asset_forge/builds/stonehold_v2_twin.py:149 moved
- tools/asset_forge/builds/stonehold_v2_twin.py:153 open_stones
- tools/asset_forge/builds/stonehold_v2_twin.py:168 runs
- tools/asset_forge/builds/stonehold_v2_twin.py:182 bartizan
- tools/asset_forge/builds/stonehold_v2_twin.py:229 battlement_narrow

## tools/asset_forge/builds/tanning_rack.py (37 lines) — Tanning Rack (folder: stations): a log frame with a hide stretched by ropes tied to its legs and edges, on sto

## tools/asset_forge/builds/tool_rack.py (37 lines) — Tool Rack (folder: stations): a standing plank board on feet with pegs holding a hammer, a saw and tongs.

## tools/asset_forge/builds/training_dummy.py (42 lines) — Training Dummy (folder: stations): stacked stones on a post bound by rope bands that hug the stones, log arms 
- tools/asset_forge/builds/training_dummy.py:22 band

## tools/asset_forge/builds/treasure.py (154 lines) — Treasure and table things for the ruins (owner, Nov 19, 2026: batch 4 in docs/research/asset-picks-placement.m
- tools/asset_forge/builds/treasure.py:64 _chest_import
- tools/asset_forge/builds/treasure.py:93 _chest_save

## tools/asset_forge/builds/twin_smelter.py (25 lines) — Twin Smelter (folder: stations): left a charcoal kiln (log pile beside it, iron-banded chimney), right an ore 

## tools/asset_forge/builds/waypost.py (89 lines) — The old dwarf waypost at the forks of the old path (F970 part 2, owner Nov 29: "one arm per way"). A chunky he
- tools/asset_forge/builds/waypost.py:32 names
- tools/asset_forge/builds/waypost.py:36 bark
- tools/asset_forge/builds/waypost.py:40 plank
- tools/asset_forge/builds/waypost.py:44 waypost

## tools/asset_forge/builds/workbench.py (69 lines) — Workbench (folder: stations), hand-built from the owner's ChatGPT concept: one thick mossy stone slab

## tools/asset_forge/chain_warden_bake.gd (146 lines) — Bakes the Chain Warden's film (chain_warden_film.gd, same PLAN) for the owner's 3D look page (owner Dec 9: "no
- tools/asset_forge/chain_warden_bake.gd:19 _process
- tools/asset_forge/chain_warden_bake.gd:39 _export
- tools/asset_forge/chain_warden_bake.gd:72 _glb
- tools/asset_forge/chain_warden_bake.gd:100 _names
- tools/asset_forge/chain_warden_bake.gd:109 _record
- tools/asset_forge/chain_warden_bake.gd:122 _xf
- tools/asset_forge/chain_warden_bake.gd:128 _bones
- tools/asset_forge/chain_warden_bake.gd:136 _grab
- tools/asset_forge/chain_warden_bake.gd:143 _save

## tools/asset_forge/chain_warden_film.gd (178 lines) — Films the Chain Warden (F1305) for the owner's look page: standing with his chain hanging, both whip sweeps, a
- tools/asset_forge/chain_warden_film.gd:27 _init
- tools/asset_forge/chain_warden_film.gd:76 _shot_close
- tools/asset_forge/chain_warden_film.gd:80 _shot_wide
- tools/asset_forge/chain_warden_film.gd:84 _once
- tools/asset_forge/chain_warden_film.gd:91 _process
- tools/asset_forge/chain_warden_film.gd:140 _throw
- tools/asset_forge/chain_warden_film.gd:150 _fly_bolt
- tools/asset_forge/chain_warden_film.gd:166 _take_stills

## tools/asset_forge/creature_closeup.py (43 lines) — Close-up photos of one part of a creature (face, feet, glowing back) from any angle (by Claude 3).

## tools/asset_forge/creature_compare.py (77 lines) — Side-by-side check: the approved picture next to the hand-built model, seen from the same angle (by Claude 3).

## tools/asset_forge/creature_fit.py (152 lines) — Outline check for a creature against its turnaround sheet (by Claude 3).
- tools/asset_forge/creature_fit.py:54 model_extent
- tools/asset_forge/creature_fit.py:61 render_mask
- tools/asset_forge/creature_fit.py:88 save_png
- tools/asset_forge/creature_fit.py:143 stack

## tools/asset_forge/creature_forge.py (571 lines) — Turns a forged creature (one solid statue from forge.py) into a game creature (by Claude 3).
- tools/asset_forge/creature_forge.py:36 log
- tools/asset_forge/creature_forge.py:87 basis
- tools/asset_forge/creature_forge.py:100 screen
- tools/asset_forge/creature_forge.py:119 score
- tools/asset_forge/creature_forge.py:209 project
- tools/asset_forge/creature_forge.py:327 add_part

## tools/asset_forge/creature_kit.py (344 lines) — Creature add-on for the hand-built model kit (kit.py, by Claude 2). By Claude 3.
- tools/asset_forge/creature_kit.py:32 reset
- tools/asset_forge/creature_kit.py:41 part
- tools/asset_forge/creature_kit.py:53 color
- tools/asset_forge/creature_kit.py:62 skin
- tools/asset_forge/creature_kit.py:81 eye_mat
- tools/asset_forge/creature_kit.py:93 _frame
- tools/asset_forge/creature_kit.py:102 loft
- tools/asset_forge/creature_kit.py:140 _fix_normals
- tools/asset_forge/creature_kit.py:148 path_rings
- tools/asset_forge/creature_kit.py:154 bezier
- tools/asset_forge/creature_kit.py:168 limb
- tools/asset_forge/creature_kit.py:182 blob
- tools/asset_forge/creature_kit.py:201 membrane
- tools/asset_forge/creature_kit.py:224 wrap_sheet
- tools/asset_forge/creature_kit.py:257 save
- tools/asset_forge/creature_kit.py:316 _previews

## tools/asset_forge/creature_sculpt.py (710 lines) — Sculpt-and-bake add-on for hand-built creatures (by Claude 3), the way game studios make creatures, all by scr
- tools/asset_forge/creature_sculpt.py:20 _select_only
- tools/asset_forge/creature_sculpt.py:26 _apply_all
- tools/asset_forge/creature_sculpt.py:32 melt
- tools/asset_forge/creature_sculpt.py:57 _displace
- tools/asset_forge/creature_sculpt.py:69 _crack
- tools/asset_forge/creature_sculpt.py:75 carve_stone
- tools/asset_forge/creature_sculpt.py:94 carve_chitin
- tools/asset_forge/creature_sculpt.py:111 detail_copy
- tools/asset_forge/creature_sculpt.py:126 uv_only
- tools/asset_forge/creature_sculpt.py:136 game_copy
- tools/asset_forge/creature_sculpt.py:165 _node
- tools/asset_forge/creature_sculpt.py:175 lin
- tools/asset_forge/creature_sculpt.py:180 paint_material
- tools/asset_forge/creature_sculpt.py:409 glow_paint
- tools/asset_forge/creature_sculpt.py:518 paint_eye
- tools/asset_forge/creature_sculpt.py:568 islands
- tools/asset_forge/creature_sculpt.py:592 island_kd
- tools/asset_forge/creature_sculpt.py:607 tint_islands
- tools/asset_forge/creature_sculpt.py:623 gradient_attr
- tools/asset_forge/creature_sculpt.py:635 eye_attrs
- tools/asset_forge/creature_sculpt.py:651 carve_moss
- tools/asset_forge/creature_sculpt.py:666 bake

## tools/asset_forge/creature_sources.py (51 lines) — Cuts the approved creature pictures into one picture per variant, with the background removed.
- tools/asset_forge/creature_sources.py:24 pad
- tools/asset_forge/creature_sources.py:33 main

## tools/asset_forge/creature_textures.py (169 lines) — Makes the creatures' skin textures from the kit's hand-painted ones (Claude 2's, see CREDITS.md):
- tools/asset_forge/creature_textures.py:30 make
- tools/asset_forge/creature_textures.py:45 _cells
- tools/asset_forge/creature_textures.py:56 _noise
- tools/asset_forge/creature_textures.py:65 snail_skin
- tools/asset_forge/creature_textures.py:78 knobbly_rock
- tools/asset_forge/creature_textures.py:91 beetle_wax
- tools/asset_forge/creature_textures.py:108 pebble
- tools/asset_forge/creature_textures.py:118 mossy_rock
- tools/asset_forge/creature_textures.py:128 recolor
- tools/asset_forge/creature_textures.py:143 main

## tools/asset_forge/crossbow_ik_bake.gd (226 lines) — Bakes the crossbow aim, shoot and reload by placing the bow first and then solving both arms onto it
- tools/asset_forge/crossbow_ik_bake.gd:62 _init
- tools/asset_forge/crossbow_ik_bake.gd:103 _measure
- tools/asset_forge/crossbow_ik_bake.gd:137 _pose
- tools/asset_forge/crossbow_ik_bake.gd:154 _abs_of
- tools/asset_forge/crossbow_ik_bake.gd:158 _mix_of
- tools/asset_forge/crossbow_ik_bake.gd:162 _local_rotations
- tools/asset_forge/crossbow_ik_bake.gd:193 _arm
- tools/asset_forge/crossbow_ik_bake.gd:224 _frame

## tools/asset_forge/crossbow_kaykit_bake.gd (96 lines) — Bakes the KayKit skeletons' crossbow moves (aim, shoot, reload) onto the dwarf as plain upper-body clips
- tools/asset_forge/crossbow_kaykit_bake.gd:31 _init

## tools/asset_forge/crossbow_preview.gd (70 lines) — Pictures of the crossbow moves (chat 18): each clip at a few moments, from the side and the three-quarter view
- tools/asset_forge/crossbow_preview.gd:14 _init
- tools/asset_forge/crossbow_preview.gd:50 _process

## tools/asset_forge/derive_tex_brick_moss.py (88 lines) — Moss for the old brick walls (F1269, owner Dec 8: "brick dungeons need more variety ... windows and moss on so
- tools/asset_forge/derive_tex_brick_moss.py:23 lerp
- tools/asset_forge/derive_tex_brick_moss.py:27 dab
- tools/asset_forge/derive_tex_brick_moss.py:34 moss
- tools/asset_forge/derive_tex_brick_moss.py:54 blotches
- tools/asset_forge/derive_tex_brick_moss.py:64 mossy
- tools/asset_forge/derive_tex_brick_moss.py:75 main

## tools/asset_forge/derive_tex_calm.py (19 lines) — Calm kit colours (owner F73/F74, Nov 15): recolour our own hand-painted stone texture.
- tools/asset_forge/derive_tex_calm.py:7 load
- tools/asset_forge/derive_tex_calm.py:8 tint
- tools/asset_forge/derive_tex_calm.py:12 save

## tools/asset_forge/derive_tex_hearthbrick.py (58 lines) — Cut the Hearthbrick texture sheet (ChatGPT, owner's chat "Generate Building Kit Sheet", Nov 20) into kit textu
- tools/asset_forge/derive_tex_hearthbrick.py:19 spans
- tools/asset_forge/derive_tex_hearthbrick.py:35 seamless

## tools/asset_forge/derive_tex_hearthbrick_roof.py (57 lines) — Cut the Hearthbrick ROOF TILE sheet (ChatGPT, owner's chat "Generate Building Kit Sheet", Nov 20) into kit tex
- tools/asset_forge/derive_tex_hearthbrick_roof.py:18 spans
- tools/asset_forge/derive_tex_hearthbrick_roof.py:34 seamless

## tools/asset_forge/derive_tex_rust.py (50 lines) — Rusty iron (F1081, Dec 2: the gear teeth "sharp and rusty"): the kit's hand-painted iron tiles tinted rust bro
- tools/asset_forge/derive_tex_rust.py:15 blotches
- tools/asset_forge/derive_tex_rust.py:33 main

## tools/asset_forge/derive_tex_shack.py (114 lines) — Cut the Delver's Shack texture sheet (ChatGPT, same chat as the Shack kit pictures) into kit textures:
- tools/asset_forge/derive_tex_shack.py:15 spans
- tools/asset_forge/derive_tex_shack.py:36 seamless
- tools/asset_forge/derive_tex_shack.py:46 seamless_v

## tools/asset_forge/dwarf_anim_export.gd (296 lines) — Records the game dwarf (hand-built body, shaped skeleton) playing its animations and writes it all to one .glb
- tools/asset_forge/dwarf_anim_export.gd:41 _look_of
- tools/asset_forge/dwarf_anim_export.gd:46 _tool_look
- tools/asset_forge/dwarf_anim_export.gd:52 _init
- tools/asset_forge/dwarf_anim_export.gd:178 _skel_in_look
- tools/asset_forge/dwarf_anim_export.gd:187 _own
- tools/asset_forge/dwarf_anim_export.gd:196 _drive
- tools/asset_forge/dwarf_anim_export.gd:212 _record

## tools/asset_forge/dwarf_braid_shots.gd (75 lines) — (F1042) Photographs one dwarf face from 4 sides at the same moment (front, side, back, back at an angle), in
- tools/asset_forge/dwarf_braid_shots.gd:13 _init
- tools/asset_forge/dwarf_braid_shots.gd:17 _run

## tools/asset_forge/dwarf_clip_check.py (149 lines) — Does the dwarf's beard, hair or face go through his body while he moves? (owner, F183: "the beard clips throug
- tools/asset_forge/dwarf_clip_check.py:33 signed
- tools/asset_forge/dwarf_clip_check.py:91 hair_angle
- tools/asset_forge/dwarf_clip_check.py:97 lean

## tools/asset_forge/dwarf_gait_check.gd (73 lines) — Measures the dwarf's walk and run (Nov 19, dwarf-animations Claude): for each speed the game uses, one whole l
- tools/asset_forge/dwarf_gait_check.gd:12 _init

## tools/asset_forge/dwarf_moves_export.gd (155 lines) — Records the game dwarf moving around (standing, walking, running, a whole jump with take-off and landing) into
- tools/asset_forge/dwarf_moves_export.gd:20 _init
- tools/asset_forge/dwarf_moves_export.gd:86 _state
- tools/asset_forge/dwarf_moves_export.gd:92 _look_base
- tools/asset_forge/dwarf_moves_export.gd:96 _record
- tools/asset_forge/dwarf_moves_export.gd:143 _skel_in_look
- tools/asset_forge/dwarf_moves_export.gd:152 _own

## tools/asset_forge/dwarf_page_copy.py (205 lines) — A lighter copy of a recorded dwarf (.glb from dwarf_anim_export.gd) for the "Dwarf Body" 3D page (Claude, Nov 
- tools/asset_forge/dwarf_page_copy.py:21 read_glb
- tools/asset_forge/dwarf_page_copy.py:30 main

## tools/asset_forge/dwarf_pose_dump.gd (124 lines) — Writes the hand-built dwarf's head (face, hair, beard) and torso (shirt, shorts seat) exactly as the GAME bend
- tools/asset_forge/dwarf_pose_dump.gd:18 _init
- tools/asset_forge/dwarf_pose_dump.gd:81 _count
- tools/asset_forge/dwarf_pose_dump.gd:85 _write
- tools/asset_forge/dwarf_pose_dump.gd:91 _record

## tools/asset_forge/dwarf_skeleton_dump.gd (38 lines) — Writes the game dwarf's skeleton, shaped by DwarfProportions and standing in its rest pose, to a JSON file, so
- tools/asset_forge/dwarf_skeleton_dump.gd:10 _init

## tools/asset_forge/dwarf_stun_export.gd (149 lines) — F1133: records the game dwarf's stun (the fall, lying there, the get-up, and the old stun to compare) into one
- tools/asset_forge/dwarf_stun_export.gd:10 _init
- tools/asset_forge/dwarf_stun_export.gd:81 _record
- tools/asset_forge/dwarf_stun_export.gd:133 _look_base
- tools/asset_forge/dwarf_stun_export.gd:137 _skel_in_look
- tools/asset_forge/dwarf_stun_export.gd:146 _own

## tools/asset_forge/dwarf_turnaround_measure.py (114 lines) — Measure the approved dwarf turnaround picture (assets/concepts/dwarf/dwarf_turnaround.png: front, side, back o
- tools/asset_forge/dwarf_turnaround_measure.py:54 height_of
- tools/asset_forge/dwarf_turnaround_measure.py:59 row_of
- tools/asset_forge/dwarf_turnaround_measure.py:65 classify

## tools/asset_forge/forge.py (166 lines) — Asset forge: picture -> 3D model -> cleaned up -> in the game's assets folder.
- tools/asset_forge/forge.py:43 find_blender
- tools/asset_forge/forge.py:55 run_triposr
- tools/asset_forge/forge.py:67 cut_out
- tools/asset_forge/forge.py:85 run_trellis
- tools/asset_forge/forge.py:107 cleanup
- tools/asset_forge/forge.py:124 main

## tools/asset_forge/forge_creatures.py (74 lines) — The whole creature chain, for all 3 creatures x 4 variants (by Claude 3).
- tools/asset_forge/forge_creatures.py:26 blender
- tools/asset_forge/forge_creatures.py:33 main

## tools/asset_forge/glb_jpeg_clean.py (87 lines) — Clean the JPEG pictures inside a .glb so Godot can read them (Nov 20).
- tools/asset_forge/glb_jpeg_clean.py:18 strip_jpeg
- tools/asset_forge/glb_jpeg_clean.py:41 clean

## tools/asset_forge/glb_jpeg_fix.py (76 lines) — Makes Blender's JPEG textures inside .glb models readable by Godot.
- tools/asset_forge/glb_jpeg_fix.py:18 strip_jpeg
- tools/asset_forge/glb_jpeg_fix.py:37 fix

## tools/asset_forge/glb_scale.py (27 lines) — Give a finished .glb model its size in the game (by Claude 3, Nov 16, 2026).
- tools/asset_forge/glb_scale.py:12 set_scale

## tools/asset_forge/golem_chunk_test.py (587 lines) — F1305 test: stone chunks built the 'pro' way (research report: Quality 3D monster pipeline),
- tools/asset_forge/golem_chunk_test.py:38 link
- tools/asset_forge/golem_chunk_test.py:47 cut
- tools/asset_forge/golem_chunk_test.py:55 sstep
- tools/asset_forge/golem_chunk_test.py:60 support
- tools/asset_forge/golem_chunk_test.py:80 emit_mask
- tools/asset_forge/golem_chunk_test.py:94 c3
- tools/asset_forge/golem_chunk_test.py:107 make_chunk
- tools/asset_forge/golem_chunk_test.py:429 cross2
- tools/asset_forge/golem_chunk_test.py:433 section_radii
- tools/asset_forge/golem_chunk_test.py:474 band_build
- tools/asset_forge/golem_chunk_test.py:527 sun
- tools/asset_forge/golem_chunk_test.py:551 shoot

## tools/asset_forge/golem_stone_tex.py (31 lines) — The hand-built Forge Golem's paint (F1305, Dec 9, round 3): our own brownrock sheets, softened (the small
- tools/asset_forge/golem_stone_tex.py:19 paint

## tools/asset_forge/great_kaykit_bake.gd (176 lines) — Bakes the Lampwick Foreman's two-handed moves onto the dwarf (F389, owner Nov 20: "use the Foreman's moves").
- tools/asset_forge/great_kaykit_bake.gd:44 _init
- tools/asset_forge/great_kaykit_bake.gd:123 _globals
- tools/asset_forge/great_kaykit_bake.gd:134 _sample
- tools/asset_forge/great_kaykit_bake.gd:157 _mirror
- tools/asset_forge/great_kaykit_bake.gd:168 _delta
- tools/asset_forge/great_kaykit_bake.gd:174 _off_line

## tools/asset_forge/great_swing_export.gd (160 lines) — Records the game dwarf swinging the great axe (F389: DwarfGreatSwing + DwarfFist, exactly as the game plays it
- tools/asset_forge/great_swing_export.gd:14 _init
- tools/asset_forge/great_swing_export.gd:83 _record
- tools/asset_forge/great_swing_export.gd:138 _slim
- tools/asset_forge/great_swing_export.gd:157 _own

## tools/asset_forge/hand_page_split.py (81 lines) — Split a recorded dwarf (.glb from dwarf_anim_export.gd hands=1) into the body and its moves, for the close-up
- tools/asset_forge/hand_page_split.py:21 read_glb
- tools/asset_forge/hand_page_split.py:30 write_glb
- tools/asset_forge/hand_page_split.py:39 values
- tools/asset_forge/hand_page_split.py:48 main

## tools/asset_forge/holecheck.py (64 lines) — See-through check (owner, Nov 17: "I don't want any holes"): renders a building piece straight from the front

## tools/asset_forge/icons.py (137 lines) — Item icons: make ChatGPT prompts, and cut ChatGPT's icon sheets into one picture per item.
- tools/asset_forge/icons.py:44 make_prompts
- tools/asset_forge/icons.py:64 cut
- tools/asset_forge/icons.py:99 slots
- tools/asset_forge/icons.py:110 contact

## tools/asset_forge/islands.py (89 lines) — Floating-part check for any .glb (same rule as the game's PieceMesh.islands, owner notes F34-F62):
- tools/asset_forge/islands.py:15 _acc
- tools/asset_forge/islands.py:28 islands

## tools/asset_forge/kit.py (593 lines) — Hand-built model kit for Blender: chunky stylized parts (stone blocks, planks, beams, metal bands,
- tools/asset_forge/kit.py:39 reset
- tools/asset_forge/kit.py:44 mat
- tools/asset_forge/kit.py:63 tex_mat
- tools/asset_forge/kit.py:83 _uv_box
- tools/asset_forge/kit.py:99 _finish
- tools/asset_forge/kit.py:122 box
- tools/asset_forge/kit.py:131 stone
- tools/asset_forge/kit.py:138 plank
- tools/asset_forge/kit.py:142 tbox
- tools/asset_forge/kit.py:147 tcyl
- tools/asset_forge/kit.py:151 ring
- tools/asset_forge/kit.py:158 cone
- tools/asset_forge/kit.py:164 glow
- tools/asset_forge/kit.py:169 cylinder
- tools/asset_forge/kit.py:175 rivet
- tools/asset_forge/kit.py:182 band
- tools/asset_forge/kit.py:192 gem
- tools/asset_forge/kit.py:206 roughen
- tools/asset_forge/kit.py:219 soft
- tools/asset_forge/kit.py:229 _mesh_obj
- tools/asset_forge/kit.py:243 flame
- tools/asset_forge/kit.py:267 fire
- tools/asset_forge/kit.py:282 crystal
- tools/asset_forge/kit.py:303 crystal_cluster
- tools/asset_forge/kit.py:314 mushroom
- tools/asset_forge/kit.py:343 water
- tools/asset_forge/kit.py:350 drop
- tools/asset_forge/kit.py:361 rope_wrap
- tools/asset_forge/kit.py:373 _rope_wrap_z
- tools/asset_forge/kit.py:401 rope
- tools/asset_forge/kit.py:415 hide_tips
- tools/asset_forge/kit.py:428 taper
- tools/asset_forge/kit.py:441 fire_spot
- tools/asset_forge/kit.py:449 hide_outline
- tools/asset_forge/kit.py:463 hide
- tools/asset_forge/kit.py:481 save
- tools/asset_forge/kit.py:530 _cut_lid
- tools/asset_forge/kit.py:565 _preview
- tools/asset_forge/kit.py:591 args

## tools/asset_forge/one_kaykit_bake.gd (114 lines) — Bakes the KayKit Skeletons warrior's ONE-handed moves onto the dwarf (F389, owner Nov 20: "do the same for the
- tools/asset_forge/one_kaykit_bake.gd:21 _init

## tools/asset_forge/one_swing_export.gd (435 lines) — Records the game dwarf swinging the sword and the mace with the KayKit warrior's one-handed moves (F389 chat 1
- tools/asset_forge/one_swing_export.gd:42 _init
- tools/asset_forge/one_swing_export.gd:168 _record
- tools/asset_forge/one_swing_export.gd:269 _clear_check
- tools/asset_forge/one_swing_export.gd:313 _box_of
- tools/asset_forge/one_swing_export.gd:328 _thin_axis
- tools/asset_forge/one_swing_export.gd:332 _axis
- tools/asset_forge/one_swing_export.gd:337 _disc_dist
- tools/asset_forge/one_swing_export.gd:346 _slim
- tools/asset_forge/one_swing_export.gd:365 _own
- tools/asset_forge/one_swing_export.gd:372 _record_all

## tools/asset_forge/one_ual_bake.gd (199 lines) — Bakes Quaternius's Universal Animation Library 2 sword moves (CC0, already the dwarf's own pack) into the swin
- tools/asset_forge/one_ual_bake.gd:44 _init
- tools/asset_forge/one_ual_bake.gd:170 _lock_shield_arm
- tools/asset_forge/one_ual_bake.gd:180 _q
- tools/asset_forge/one_ual_bake.gd:184 _arg
- tools/asset_forge/one_ual_bake.gd:193 _less_lean

## tools/asset_forge/one_video_bake.gd (145 lines) — Bakes the owner's OWN filmed sword and mace combos onto the dwarf (F389 chat 13, owner Nov 20: "copy my videos
- tools/asset_forge/one_video_bake.gd:32 _edge_turn
- tools/asset_forge/one_video_bake.gd:47 _v
- tools/asset_forge/one_video_bake.gd:52 _turn
- tools/asset_forge/one_video_bake.gd:58 _square
- tools/asset_forge/one_video_bake.gd:62 _init

## tools/asset_forge/one_video_preview.gd (118 lines) — Key-pose pictures of the owner's filmed sword / mace combos on the dwarf (F389 chat 13: DwarfOneSwing's video 
- tools/asset_forge/one_video_preview.gd:22 _init
- tools/asset_forge/one_video_preview.gd:60 _share
- tools/asset_forge/one_video_preview.gd:68 _process
- tools/asset_forge/one_video_preview.gd:116 _show_shield

## tools/asset_forge/overview.py (69 lines) — Overview picture of many forged models, side by side (to check them all at a glance).

## tools/asset_forge/pack_page_gltf.py (134 lines) — Shrink a .glb for the 3D page and write it as glTF text with the buffer inside (the page host doesn't serve .g
- tools/asset_forge/pack_page_gltf.py:20 view_bytes
- tools/asset_forge/pack_page_gltf.py:61 add_view

## tools/asset_forge/sculpt_test_beetle.py (347 lines) — The Rock Beetle's sculpt-and-bake pass (by Claude 3): the grey hand-built beetle in, the finished game beetle 
- tools/asset_forge/sculpt_test_beetle.py:68 split_by_material
- tools/asset_forge/sculpt_test_beetle.py:100 shoot
- tools/asset_forge/sculpt_test_beetle.py:257 _leg_table
- tools/asset_forge/sculpt_test_beetle.py:270 _seg_dist
- tools/asset_forge/sculpt_test_beetle.py:276 split_knee

## tools/asset_forge/sides4.py (84 lines) — Four-side picture of building pieces, laid out like a turnaround sheet: one row per model, columns

## tools/asset_forge/stone_kit.py (857 lines) — Stone kit (F1305): carved stones built the 'pro' way, for stone creatures like the Forge Golem.
- tools/asset_forge/stone_kit.py:36 setup
- tools/asset_forge/stone_kit.py:50 link
- tools/asset_forge/stone_kit.py:59 cut
- tools/asset_forge/stone_kit.py:67 sstep
- tools/asset_forge/stone_kit.py:72 support
- tools/asset_forge/stone_kit.py:76 c3
- tools/asset_forge/stone_kit.py:104 _make_hmat
- tools/asset_forge/stone_kit.py:121 _emit_mask
- tools/asset_forge/stone_kit.py:138 shell_cut
- tools/asset_forge/stone_kit.py:155 stone
- tools/asset_forge/stone_kit.py:375 _rivet
- tools/asset_forge/stone_kit.py:380 cross2
- tools/asset_forge/stone_kit.py:384 section_radii
- tools/asset_forge/stone_kit.py:411 ring_band
- tools/asset_forge/stone_kit.py:450 strap
- tools/asset_forge/stone_kit.py:486 surface_strap
- tools/asset_forge/stone_kit.py:537 _torus
- tools/asset_forge/stone_kit.py:556 iron_ring
- tools/asset_forge/stone_kit.py:565 chain
- tools/asset_forge/stone_kit.py:602 blob
- tools/asset_forge/stone_kit.py:616 _ss
- tools/asset_forge/stone_kit.py:621 _paint
- tools/asset_forge/stone_kit.py:656 _seams
- tools/asset_forge/stone_kit.py:690 bake_group
- tools/asset_forge/stone_kit.py:818 mirror_copy
- tools/asset_forge/stone_kit.py:833 shimmer_check

## tools/asset_forge/swing_sheet.py (63 lines) — Picture sheet of the great axe swings for the owner (F389): one row per key pose, columns = from behind (the g
- tools/asset_forge/swing_sheet.py:17 font
- tools/asset_forge/swing_sheet.py:26 crop
- tools/asset_forge/swing_sheet.py:32 main

## tools/asset_forge/twohand_preview.gd (158 lines) — Preview pictures for F389 (great axe / great maul, the Lampwick Foreman's moves: DwarfGreatSwing, chat 11): th
- tools/asset_forge/twohand_preview.gd:29 _init
- tools/asset_forge/twohand_preview.gd:93 _shot
- tools/asset_forge/twohand_preview.gd:97 _process
- tools/asset_forge/twohand_preview.gd:154 _report

## tools/audio/sound_rounds/find.py (72 lines) — Round 6 sound candidates: search Freesound (CC0 only), keep short clips, write cands.json + download previews.
- tools/audio/sound_rounds/find.py:38 search

## tools/audio/sound_rounds/install.py (21 lines) — Run from the folder holding cand/. Edit PICKS, then run. Convert the owner's Round 6+7 picks to assets/sfx/<sl
- tools/audio/sound_rounds/install.py:6 run

## tools/audio/sound_rounds/round.py (32 lines) — Template (last used for round 10). Edit SLOTS + output names, run from a scratch folder holding cands*.json. R

## tools/blender_poses/add_arm_controls.py (104 lines) — Adds shoulder and elbow balls to the owner's pose file, keeping every pose he has made (owner, Nov 20: "can yo
- tools/blender_poses/add_arm_controls.py:18 shape

## tools/blender_poses/add_wrist_balls.py (106 lines) — Owner, Nov 20 (screenshot): one ball on the fist (on the handle), one on the wrist, one on the elbow, one on t
- tools/blender_poses/add_wrist_balls.py:25 paint
- tools/blender_poses/add_wrist_balls.py:40 ball

## tools/blender_poses/make_pose_file.py (387 lines) — Builds the owner's pose file for the great axe (F389, Nov 20: "I'll pose the dwarf by hand in Blender").
- tools/blender_poses/make_pose_file.py:36 gm
- tools/blender_poses/make_pose_file.py:44 gv
- tools/blender_poses/make_pose_file.py:48 gd
- tools/blender_poses/make_pose_file.py:52 rigid
- tools/blender_poses/make_pose_file.py:57 as_list
- tools/blender_poses/make_pose_file.py:127 bone_world
- tools/blender_poses/make_pose_file.py:137 empty
- tools/blender_poses/make_pose_file.py:150 material
- tools/blender_poses/make_pose_file.py:174 shape
- tools/blender_poses/make_pose_file.py:206 frame
- tools/blender_poses/make_pose_file.py:230 slide

## tools/blender_poses/place_arm_balls.py (71 lines) — Puts the arm balls right ON the joints (owner, Nov 20: "the bubbles actually in the wrist, elbow and shoulder,
- tools/blender_poses/place_arm_balls.py:26 keyed

## tools/blender_poses/pose_from_video.py (360 lines) — Copies the owner's filmed swing onto the dwarf by moving the pose file's controls (F389, chat 10, Nov 20, 2026
- tools/blender_poses/pose_from_video.py:61 upd
- tools/blender_poses/pose_from_video.py:65 head
- tools/blender_poses/pose_from_video.py:69 set_world_loc
- tools/blender_poses/pose_from_video.py:75 key
- tools/blender_poses/pose_from_video.py:112 shoulder_rest_spots
- tools/blender_poses/pose_from_video.py:128 body_tree
- tools/blender_poses/pose_from_video.py:155 clearance
- tools/blender_poses/pose_from_video.py:169 nelder_mead
- tools/blender_poses/pose_from_video.py:197 dir_from

## tools/blender_poses/read_poses.py (95 lines) — Reads the owner's great axe poses out of his Blender file and writes them for the game (F389, Nov 20).
- tools/blender_poses/read_poses.py:22 gm
- tools/blender_poses/read_poses.py:30 pose_at
- tools/blender_poses/read_poses.py:52 compare

## tools/blender_poses/render_poses.py (51 lines) — Pictures of the pose file's key poses from the front (like the owner's video) and from behind (the game camera
- tools/blender_poses/render_poses.py:39 look

## tools/blender_poses/shoulders_help_reach.py (18 lines) — The shoulders help the arms reach again (owner, Nov 20: "he's not actually holding the axe"): with the shoulde

## tools/blender_poses/view_setup.py (100 lines) — Opens the pose file in Blender WITH its window (run once after make_pose_file.py): sets the view the owner sta
- tools/blender_poses/view_setup.py:16 view3d
- tools/blender_poses/view_setup.py:23 setup
- tools/blender_poses/view_setup.py:51 shot
- tools/blender_poses/view_setup.py:77 tick

## tools/blueprint_viewer/assemble_blueprint.py (43 lines) — Put a blueprint together from the game's real models (Blender, for photos):

## tools/blueprint_viewer/make_page_files.py (17 lines) — Make the files the blueprint 3D page needs: bp.json (piece list) + m/<piece>.json (each kind of piece once).

## tools/bolt_check.gd (102 lines) — Real crossbow shot at a bat in the air (Claude, Nov 19: owner "I shoot at the bat and nothing happened").
- tools/bolt_check.gd:8 _init
- tools/bolt_check.gd:15 _run

## tools/build_pieces/make_new_pieces_page.py (34 lines) — Packs the 3D page for the proposed new building pieces (owner, Nov 21): the sketch GLBs from
- tools/build_pieces/make_new_pieces_page.py:17 pack

## tools/cave_map/export_zone.gd (37 lines) — Writes one zone's cave plan (rooms, tunnels, places) as JSON for the 3D map page (tools/cave_map/map.html).
- tools/cave_map/export_zone.gd:4 _init

## tools/cave_map/make_map.py (11 lines) — Puts a zone's cave plan (from export_zone.gd) into the 3D map page, so it opens straight from disk in a browse

## tools/cave_stats.gd (113 lines) — Cave numbers and timings, without opening the game (F211 step 1).
- tools/cave_stats.gd:8 _init
- tools/cave_stats.gd:78 _bench
- tools/cave_stats.gd:105 fingerprint

## tools/claude-budget/check.py (75 lines) — !/usr/bin/env python3
- tools/claude-budget/check.py:21 week_start
- tools/claude-budget/check.py:32 verdict
- tools/claude-budget/check.py:40 main

## tools/claude-budget/test_check.py (17 lines) — !/usr/bin/env python3

## tools/codemap/make_codemap.py (65 lines) — Builds docs/CODE-MAP.md: the code's table of contents (owner, Nov 21: "read only the part you need").
- tools/codemap/make_codemap.py:20 purpose
- tools/codemap/make_codemap.py:33 main

## tools/craft_wiki/build.py (45 lines) — Builds the Crafting Wiki page (one HTML file, pictures inside) from dump.gd's JSON.
- tools/craft_wiki/build.py:17 icon_data
- tools/craft_wiki/build.py:27 main

## tools/craft_wiki/dump.gd (52 lines) — Dumps every item, recipe and "where to get it" to JSON for the Crafting Wiki page.
- tools/craft_wiki/dump.gd:7 _init

## tools/crossbow_walk_check.gd (76 lines) — Walk around with the crossbow: aim, shoot, reload, then try every direction (owner, Nov 19: "with the crossbow
- tools/crossbow_walk_check.gd:9 _init
- tools/crossbow_walk_check.gd:16 _walk
- tools/crossbow_walk_check.gd:29 _all_dirs
- tools/crossbow_walk_check.gd:34 _run

## tools/dump_blueprint.gd (29 lines) — Writes a ready-made blueprint as JSON (for making 3D previews of it in Blender).
- tools/dump_blueprint.gd:8 _init

## tools/dungeons/brick_variety.py (51 lines) — F1269 (owner, Dec 8: "brick dungeons need more variety: the walls all look the same; add windows and moss on s
- tools/dungeons/brick_variety.py:24 _roll
- tools/dungeons/brick_variety.py:29 vary

## tools/dungeons/decor.py (160 lines) — Dungeon decor from the decor catalogue (docs/art/DECOR-CATALOG.md, owner Nov 22: "every single piece has its o
- tools/dungeons/decor.py:25 _origin
- tools/dungeons/decor.py:32 footprint
- tools/dungeons/decor.py:36 wall
- tools/dungeons/decor.py:48 corner
- tools/dungeons/decor.py:56 mid
- tools/dungeons/decor.py:62 rect_dist
- tools/dungeons/decor.py:71 rects_dist
- tools/dungeons/decor.py:76 check
- tools/dungeons/decor.py:134 height
- tools/dungeons/decor.py:141 blocks_wall_spot
- tools/dungeons/decor.py:149 props

## tools/dungeons/glb_bounds.py (42 lines) — Size of a .glb model (with its node moves/turns/scales): python tools/dungeons/glb_bounds.py <file.glb>...
- tools/dungeons/glb_bounds.py:5 quat_m
- tools/dungeons/glb_bounds.py:9 node_m
- tools/dungeons/glb_bounds.py:18 bounds

## tools/dungeons/grand_entrance.py (101 lines) — F1314 (owner, Dec 10: "each dun needs a bigger and more grand entrance... different from wood to stone to bric
- tools/dungeons/grand_entrance.py:72 build
- tools/dungeons/grand_entrance.py:98 fires

## tools/dungeons/hung_check.py (168 lines) — F1339 (owner, Dec 11, Pell's Dig: "it is not attached to the wall, so it's floating a little bit"): every wall
- tools/dungeons/hung_check.py:27 mbox
- tools/dungeons/hung_check.py:34 is_wall_model
- tools/dungeons/hung_check.py:39 to_local
- tools/dungeons/hung_check.py:47 to_world
- tools/dungeons/hung_check.py:54 solids
- tools/dungeons/hung_check.py:90 hung_gaps
- tools/dungeons/hung_check.py:119 problems
- tools/dungeons/hung_check.py:131 unseen
- tools/dungeons/hung_check.py:139 seat

## tools/dungeons/junk.py (373 lines) — Dungeon junk (owner, Nov 20): small floor models "just for looks", laid along the walls and in room corners.
- tools/dungeons/junk.py:44 is_flat
- tools/dungeons/junk.py:75 size
- tools/dungeons/junk.py:83 model_of
- tools/dungeons/junk.py:91 part_at
- tools/dungeons/junk.py:99 corners
- tools/dungeons/junk.py:111 seg_dist
- tools/dungeons/junk.py:120 poly_dist
- tools/dungeons/junk.py:124 in_rect
- tools/dungeons/junk.py:128 cell_of
- tools/dungeons/junk.py:132 walk_lines
- tools/dungeons/junk.py:172 place_junk

## tools/dungeons/make_barrows.py (644 lines) — The Quiet Barrows (dungeon map 6): every Stonehold stone piece, stair, ladder, trap, piece of decor, chest, gh
- tools/dungeons/make_barrows.py:55 level
- tools/dungeons/make_barrows.py:69 space_of
- tools/dungeons/make_barrows.py:76 height
- tools/dungeons/make_barrows.py:85 r3
- tools/dungeons/make_barrows.py:89 piece
- tools/dungeons/make_barrows.py:93 prop
- tools/dungeons/make_barrows.py:103 creature
- tools/dungeons/make_barrows.py:109 chest
- tools/dungeons/make_barrows.py:131 top_at
- tools/dungeons/make_barrows.py:197 wall_pos
- tools/dungeons/make_barrows.py:204 wall_piece
- tools/dungeons/make_barrows.py:456 _d
- tools/dungeons/make_barrows.py:519 _doorways
- tools/dungeons/make_barrows.py:524 _things
- tools/dungeons/make_barrows.py:529 _traps
- tools/dungeons/make_barrows.py:533 _doors

## tools/dungeons/make_brassgate.py (634 lines) — The Brassgate Vault (dungeon map 7): every Stonehold stone piece, stair, trap, chest, lost miner and ghost, la
- tools/dungeons/make_brassgate.py:52 level
- tools/dungeons/make_brassgate.py:56 space_of
- tools/dungeons/make_brassgate.py:63 height
- tools/dungeons/make_brassgate.py:72 r3
- tools/dungeons/make_brassgate.py:76 piece
- tools/dungeons/make_brassgate.py:80 prop
- tools/dungeons/make_brassgate.py:91 creature
- tools/dungeons/make_brassgate.py:97 chest
- tools/dungeons/make_brassgate.py:119 top_at
- tools/dungeons/make_brassgate.py:188 wall_pos
- tools/dungeons/make_brassgate.py:192 wall_piece
- tools/dungeons/make_brassgate.py:414 _d
- tools/dungeons/make_brassgate.py:430 _doorways
- tools/dungeons/make_brassgate.py:436 _things
- tools/dungeons/make_brassgate.py:441 _traps
- tools/dungeons/make_brassgate.py:445 _doors
- tools/dungeons/make_brassgate.py:523 _lock
- tools/dungeons/make_brassgate.py:527 _band
- tools/dungeons/make_brassgate.py:531 _w

## tools/dungeons/make_cinderhold.py (843 lines) — Cinderhold Foundry (dungeon map 12, zone 1's last): every brick piece, stair, trap, chest and guard, laid out 
- tools/dungeons/make_cinderhold.py:66 level
- tools/dungeons/make_cinderhold.py:73 cell_floor_level
- tools/dungeons/make_cinderhold.py:77 space_of
- tools/dungeons/make_cinderhold.py:84 height
- tools/dungeons/make_cinderhold.py:107 r3
- tools/dungeons/make_cinderhold.py:111 piece
- tools/dungeons/make_cinderhold.py:115 prop
- tools/dungeons/make_cinderhold.py:132 creature
- tools/dungeons/make_cinderhold.py:137 chest
- tools/dungeons/make_cinderhold.py:159 top_at
- tools/dungeons/make_cinderhold.py:257 wall_pos
- tools/dungeons/make_cinderhold.py:261 wall_piece
- tools/dungeons/make_cinderhold.py:421 fire_brazier
- tools/dungeons/make_cinderhold.py:655 king_niche
- tools/dungeons/make_cinderhold.py:693 _d
- tools/dungeons/make_cinderhold.py:716 _plvl
- tools/dungeons/make_cinderhold.py:730 _doorways
- tools/dungeons/make_cinderhold.py:736 _things
- tools/dungeons/make_cinderhold.py:741 _traps
- tools/dungeons/make_cinderhold.py:745 _doors

## tools/dungeons/make_emberdeep.py (853 lines) — Emberdeep Forge (dungeon map 10): every brick piece, stair, trap, chest and skeleton, laid out on the dungeon'
- tools/dungeons/make_emberdeep.py:69 level
- tools/dungeons/make_emberdeep.py:81 space_of
- tools/dungeons/make_emberdeep.py:88 height
- tools/dungeons/make_emberdeep.py:99 r3
- tools/dungeons/make_emberdeep.py:103 piece
- tools/dungeons/make_emberdeep.py:107 prop
- tools/dungeons/make_emberdeep.py:121 creature
- tools/dungeons/make_emberdeep.py:126 pack
- tools/dungeons/make_emberdeep.py:148 chest
- tools/dungeons/make_emberdeep.py:170 top_at
- tools/dungeons/make_emberdeep.py:247 wall_pos
- tools/dungeons/make_emberdeep.py:251 wall_piece
- tools/dungeons/make_emberdeep.py:400 cell_floor_level
- tools/dungeons/make_emberdeep.py:632 _d
- tools/dungeons/make_emberdeep.py:640 _hearth
- tools/dungeons/make_emberdeep.py:734 _plvl
- tools/dungeons/make_emberdeep.py:748 _doorways
- tools/dungeons/make_emberdeep.py:754 _things
- tools/dungeons/make_emberdeep.py:759 _traps
- tools/dungeons/make_emberdeep.py:763 _doors

## tools/dungeons/make_hald.py (636 lines) — The Tomb of Hald Ironbrow (dungeon map 5): every Stonehold stone piece, stair, trap, piece of decor, chest and
- tools/dungeons/make_hald.py:58 level
- tools/dungeons/make_hald.py:63 space_of
- tools/dungeons/make_hald.py:70 height
- tools/dungeons/make_hald.py:90 r3
- tools/dungeons/make_hald.py:94 piece
- tools/dungeons/make_hald.py:98 prop
- tools/dungeons/make_hald.py:108 creature
- tools/dungeons/make_hald.py:114 chest
- tools/dungeons/make_hald.py:136 top_at
- tools/dungeons/make_hald.py:208 wall_pos
- tools/dungeons/make_hald.py:212 wall_piece
- tools/dungeons/make_hald.py:464 _d
- tools/dungeons/make_hald.py:537 _doorways
- tools/dungeons/make_hald.py:542 _things
- tools/dungeons/make_hald.py:547 _traps
- tools/dungeons/make_hald.py:551 _doors

## tools/dungeons/make_hammerfall.py (870 lines) — The Hammerfall Works (dungeon map 11): every brick piece, stair, trap, chest, skeleton and ghost, laid out on 
- tools/dungeons/make_hammerfall.py:72 level
- tools/dungeons/make_hammerfall.py:83 cell_floor_level
- tools/dungeons/make_hammerfall.py:87 space_of
- tools/dungeons/make_hammerfall.py:94 height
- tools/dungeons/make_hammerfall.py:105 r3
- tools/dungeons/make_hammerfall.py:109 piece
- tools/dungeons/make_hammerfall.py:113 prop
- tools/dungeons/make_hammerfall.py:132 creature
- tools/dungeons/make_hammerfall.py:140 pack
- tools/dungeons/make_hammerfall.py:161 chest
- tools/dungeons/make_hammerfall.py:183 top_at
- tools/dungeons/make_hammerfall.py:277 wall_pos
- tools/dungeons/make_hammerfall.py:287 wall_piece
- tools/dungeons/make_hammerfall.py:680 _d
- tools/dungeons/make_hammerfall.py:746 _plvl
- tools/dungeons/make_hammerfall.py:760 _doorways
- tools/dungeons/make_hammerfall.py:766 _things
- tools/dungeons/make_hammerfall.py:771 _traps
- tools/dungeons/make_hammerfall.py:776 _doors

## tools/dungeons/make_lampwick.py (606 lines) — Lampwick Drift (dungeon map 2): every root wood piece, rail, trap, lamp, piece of furniture, chest and creatur
- tools/dungeons/make_lampwick.py:43 group
- tools/dungeons/make_lampwick.py:47 height
- tools/dungeons/make_lampwick.py:51 space_of
- tools/dungeons/make_lampwick.py:62 in_box
- tools/dungeons/make_lampwick.py:67 ground
- tools/dungeons/make_lampwick.py:79 r3
- tools/dungeons/make_lampwick.py:83 piece
- tools/dungeons/make_lampwick.py:87 prop
- tools/dungeons/make_lampwick.py:96 creature
- tools/dungeons/make_lampwick.py:101 chest
- tools/dungeons/make_lampwick.py:106 slope_point
- tools/dungeons/make_lampwick.py:181 wall_pos
- tools/dungeons/make_lampwick.py:410 _d

## tools/dungeons/make_mossgate.py (566 lines) — Mossgate Hold (dungeon map 1): every root wood piece, trap, door, piece of furniture, chest and creature, laid
- tools/dungeons/make_mossgate.py:33 group
- tools/dungeons/make_mossgate.py:37 height
- tools/dungeons/make_mossgate.py:47 space_of
- tools/dungeons/make_mossgate.py:60 in_box
- tools/dungeons/make_mossgate.py:68 piece
- tools/dungeons/make_mossgate.py:72 prop
- tools/dungeons/make_mossgate.py:77 creature
- tools/dungeons/make_mossgate.py:84 chest
- tools/dungeons/make_mossgate.py:149 wall_pos
- tools/dungeons/make_mossgate.py:382 _d

## tools/dungeons/make_mossprop.py (658 lines) — Mossprop Workings (dungeon map 4): one tall mossy cave you climb. Old miners bolted a timber prop tower up its
- tools/dungeons/make_mossprop.py:29 r3
- tools/dungeons/make_mossprop.py:33 piece
- tools/dungeons/make_mossprop.py:37 prop
- tools/dungeons/make_mossprop.py:47 creature
- tools/dungeons/make_mossprop.py:52 chest
- tools/dungeons/make_mossprop.py:57 old_or
- tools/dungeons/make_mossprop.py:82 wall_h
- tools/dungeons/make_mossprop.py:207 break_floor
- tools/dungeons/make_mossprop.py:221 frame
- tools/dungeons/make_mossprop.py:225 brace
- tools/dungeons/make_mossprop.py:231 rail
- tools/dungeons/make_mossprop.py:413 scatter
- tools/dungeons/make_mossprop.py:464 rough_bump
- tools/dungeons/make_mossprop.py:477 roof_at
- tools/dungeons/make_mossprop.py:482 wall_room
- tools/dungeons/make_mossprop.py:491 roof_over
- tools/dungeons/make_mossprop.py:496 roof_flat
- tools/dungeons/make_mossprop.py:504 _box_of_piece
- tools/dungeons/make_mossprop.py:511 _box_of_prop
- tools/dungeons/make_mossprop.py:529 _near_slide
- tools/dungeons/make_mossprop.py:539 clear
- tools/dungeons/make_mossprop.py:547 in_cave
- tools/dungeons/make_mossprop.py:551 grown
- tools/dungeons/make_mossprop.py:564 floor_under
- tools/dungeons/make_mossprop.py:573 way_down_clear

## tools/dungeons/make_orrin.py (719 lines) — The Vigil of Orrin Stonejaw (dungeon map 9): every brick piece, stair, trap, chest and skeleton, laid out on t
- tools/dungeons/make_orrin.py:67 level
- tools/dungeons/make_orrin.py:79 space_of
- tools/dungeons/make_orrin.py:86 height
- tools/dungeons/make_orrin.py:95 r3
- tools/dungeons/make_orrin.py:99 piece
- tools/dungeons/make_orrin.py:103 prop
- tools/dungeons/make_orrin.py:120 creature
- tools/dungeons/make_orrin.py:125 chest
- tools/dungeons/make_orrin.py:147 top_at
- tools/dungeons/make_orrin.py:230 wall_pos
- tools/dungeons/make_orrin.py:234 wall_piece
- tools/dungeons/make_orrin.py:365 column
- tools/dungeons/make_orrin.py:378 cell_floor_level
- tools/dungeons/make_orrin.py:516 _d
- tools/dungeons/make_orrin.py:521 _plvl_at
- tools/dungeons/make_orrin.py:541 _doorways
- tools/dungeons/make_orrin.py:547 _things
- tools/dungeons/make_orrin.py:552 _traps
- tools/dungeons/make_orrin.py:556 _doors
- tools/dungeons/make_orrin.py:641 _band
- tools/dungeons/make_orrin.py:645 _bell

## tools/dungeons/make_pell.py (565 lines) — Old Pell's Diggings (dungeon map 3): every root wood piece, ladder, trap, piece of furniture, chest and creatu
- tools/dungeons/make_pell.py:38 level
- tools/dungeons/make_pell.py:42 floor_y
- tools/dungeons/make_pell.py:46 height
- tools/dungeons/make_pell.py:50 in_box
- tools/dungeons/make_pell.py:58 r3
- tools/dungeons/make_pell.py:62 piece
- tools/dungeons/make_pell.py:66 prop
- tools/dungeons/make_pell.py:75 creature
- tools/dungeons/make_pell.py:80 chest
- tools/dungeons/make_pell.py:152 wall_pos
- tools/dungeons/make_pell.py:400 _d

## tools/dungeons/make_shieldbearers.py (614 lines) — The Hall of the Shieldbearers (dungeon map 8): every Stonehold stone piece, stair, trap, chest and skeleton so
- tools/dungeons/make_shieldbearers.py:55 level
- tools/dungeons/make_shieldbearers.py:62 space_of
- tools/dungeons/make_shieldbearers.py:69 height
- tools/dungeons/make_shieldbearers.py:78 r3
- tools/dungeons/make_shieldbearers.py:82 piece
- tools/dungeons/make_shieldbearers.py:86 prop
- tools/dungeons/make_shieldbearers.py:96 creature
- tools/dungeons/make_shieldbearers.py:101 chest
- tools/dungeons/make_shieldbearers.py:123 top_at
- tools/dungeons/make_shieldbearers.py:222 wall_pos
- tools/dungeons/make_shieldbearers.py:226 wall_piece
- tools/dungeons/make_shieldbearers.py:455 _d
- tools/dungeons/make_shieldbearers.py:515 _doorways
- tools/dungeons/make_shieldbearers.py:521 _things
- tools/dungeons/make_shieldbearers.py:526 _traps
- tools/dungeons/make_shieldbearers.py:530 _doors

## tools/dungeons/room_shapes.py (129 lines) — Which rooms of each dungeon have a shape (F1304, owner Dec 8: "all the rooms are square boxes"; owner's picks:
- tools/dungeons/room_shapes.py:99 shapes_of
- tools/dungeons/room_shapes.py:105 shape_plan

## tools/dungeons/shapes.py (702 lines) — Room shapes for the dungeons (F1304, owner Dec 8: "all the rooms are square boxes. Use triangle foundations he
- tools/dungeons/shapes.py:33 rot_of
- tools/dungeons/shapes.py:41 yaw_of_dir
- tools/dungeons/shapes.py:46 face_yaw
- tools/dungeons/shapes.py:51 turn
- tools/dungeons/shapes.py:57 Shape
- tools/dungeons/shapes.py:240 _point_in
- tools/dungeons/shapes.py:249 _seg_dist
- tools/dungeons/shapes.py:256 _corners_of
- tools/dungeons/shapes.py:265 _box_in
- tools/dungeons/shapes.py:270 refit
- tools/dungeons/shapes.py:320 fit
- tools/dungeons/shapes.py:380 _along
- tools/dungeons/shapes.py:384 _on_line
- tools/dungeons/shapes.py:392 from_plan
- tools/dungeons/shapes.py:422 _prop_on_line
- tools/dungeons/shapes.py:430 apply
- tools/dungeons/shapes.py:592 _clear_moved
- tools/dungeons/shapes.py:684 _quad_dist
- tools/dungeons/shapes.py:693 _quads_meet

## tools/fiber_count.gd (24 lines) — How much fiber a world has (Nov 20 economy check): spots by kind, and the fiber near the start.
- tools/fiber_count.gd:6 _init

## tools/fonts/make_cinzel_bold.py (19 lines) — F1136 (owner, Dec 4): makes assets/fonts/Cinzel-Bold.ttf, the title font, from the variable Cinzel.ttf.

## tools/hitbox_preview.gd (209 lines) — Pictures of every hitbox (owner, Nov 22: "give me an artifact of what you think it's going to look like").
- tools/hitbox_preview.gd:16 _init
- tools/hitbox_preview.gd:25 _run
- tools/hitbox_preview.gd:100 _nice
- tools/hitbox_preview.gd:104 _clear
- tools/hitbox_preview.gd:113 _dwarf_shot
- tools/hitbox_preview.gd:140 _monster_shot
- tools/hitbox_preview.gd:173 _snap

## tools/hooks/guard.py (108 lines) — F754: the owner's must-never-break rules, checked by the computer instead of remembered by Claude.
- tools/hooks/guard.py:19 _me
- tools/hooks/guard.py:32 bad_lines
- tools/hooks/guard.py:42 commit
- tools/hooks/guard.py:60 _games
- tools/hooks/guard.py:80 games
- tools/hooks/guard.py:96 selftest

## tools/journal/merge_inbox.py (70 lines) — Moves journal entries from journal-inbox/ into JOURNAL.md (owner, Nov 21).
- tools/journal/merge_inbox.py:18 git
- tools/journal/merge_inbox.py:23 main

## tools/make_edge_fx_page.py (17 lines) — Builds the 3D preview page of the screen-edge looks (F799/F802) from the game's own shader.

## tools/make_starter_blueprint.gd (34 lines) — Writes res://blueprints/small_rootwood_lodge.dwbp (the blueprint that ships with the game).
- tools/make_starter_blueprint.gd:6 _initialize

## tools/mocap/one_hand_scan.py (84 lines) — Step 1 for the owner's one-handed videos (F389 chat 13: sword IMG_4428, mace IMG_4429; front view, pale blue g
- tools/mocap/one_hand_scan.py:34 mend
- tools/mocap/one_hand_scan.py:43 smooth

## tools/mocap/one_hand_targets.py (254 lines) — Step 2 for the owner's one-handed videos (F389 chat 13): his tracked moves -> bone DIRECTIONS for the dwarf.
- tools/mocap/one_hand_targets.py:29 unit
- tools/mocap/one_hand_targets.py:34 smooth
- tools/mocap/one_hand_targets.py:41 load
- tools/mocap/one_hand_targets.py:48 seg
- tools/mocap/one_hand_targets.py:63 hinge
- tools/mocap/one_hand_targets.py:76 turned_line
- tools/mocap/one_hand_targets.py:92 frame_of
- tools/mocap/one_hand_targets.py:98 build

## tools/mocap/stick_finder.py (52 lines) — Finds a plain white stick held in the pale-gloved fist (F389 chat 13: the owner's sword/mace videos, no tape).
- tools/mocap/stick_finder.py:15 ridge_image
- tools/mocap/stick_finder.py:21 find

## tools/mocap/swing_from_video.py (195 lines) — Turn a phone video of the owner swinging a taped stick into key poses for the dwarf (F389, great axe).
- tools/mocap/swing_from_video.py:42 find_color
- tools/mocap/swing_from_video.py:58 make_pose
- tools/mocap/swing_from_video.py:65 body_numbers
- tools/mocap/swing_from_video.py:91 pick_keys
- tools/mocap/swing_from_video.py:116 draw
- tools/mocap/swing_from_video.py:129 run

## tools/mocap/test_swing_tool.py (66 lines) — Self-check for swing_from_video.py without a real person: a made-up video of a taped stick doing a slow
- tools/mocap/test_swing_tool.py:19 angles
- tools/mocap/test_swing_tool.py:28 make_video
- tools/mocap/test_swing_tool.py:44 main

## tools/mocap/track_all_frames.py (53 lines) — Run MediaPipe Pose on every extracted frame; save pixel + world joints, plus glove/handle colour blobs.
- tools/mocap/track_all_frames.py:16 blob
- tools/mocap/track_all_frames.py:27 line

## tools/mocap/video_targets.py (33 lines) — Video key frames -> direction numbers for the dwarf (Blender axes: x = his left, y = his back (front = -y), z 
- tools/mocap/video_targets.py:6 W
- tools/mocap/video_targets.py:9 P

## tools/model_check/check_models.py (453 lines) — Model checks from docs/art/MODEL-RULES.md, run on real model surfaces (not rough boxes).
- tools/model_check/check_models.py:39 piece_sizes
- tools/model_check/check_models.py:54 script_text
- tools/model_check/check_models.py:62 load
- tools/model_check/check_models.py:88 key
- tools/model_check/check_models.py:92 find
- tools/model_check/check_models.py:99 Part
- tools/model_check/check_models.py:124 split_parts
- tools/model_check/check_models.py:141 touching
- tools/model_check/check_models.py:160 whole
- tools/model_check/check_models.py:164 _flat
- tools/model_check/check_models.py:174 check_float
- tools/model_check/check_models.py:208 min_gap
- tools/model_check/check_models.py:221 hidden
- tools/model_check/check_models.py:233 check_shimmer
- tools/model_check/check_models.py:272 check_outline
- tools/model_check/check_models.py:302 check_roof
- tools/model_check/check_models.py:355 model_list
- tools/model_check/check_models.py:371 has_script
- tools/model_check/check_models.py:390 main

## tools/model_check/chest_shot.gd (47 lines) — Pictures of a chest's lid swinging open (ChestOpen, owner F345) at a few moments (Claude, Nov 18).
- tools/model_check/chest_shot.gd:10 _init
- tools/model_check/chest_shot.gd:42 _process

## tools/model_check/decor_icon_shot.gd (109 lines) — Build menu pictures for Home pieces that have no preview to cut one from (owner, Nov 22: "Home doesn't have an
- tools/model_check/decor_icon_shot.gd:18 _init
- tools/model_check/decor_icon_shot.gd:57 _aabb
- tools/model_check/decor_icon_shot.gd:73 _process

## tools/model_check/eye_dump.gd (15 lines) — Prints the eye materials of a creature as the game sets it up (Claude, Nov 18: "the snail's eyes are white").
- tools/model_check/eye_dump.gd:4 _init

## tools/model_check/flap_shot.gd (45 lines) — Pictures of a flying creature's wing beat, front view, at 4 moments of one beat (Claude, Nov 18: the bat's joi
- tools/model_check/flap_shot.gd:10 _init
- tools/model_check/flap_shot.gd:37 _process

## tools/model_check/glow_dump.gd (16 lines) — Prints how a creature's glowing materials breathe in the game, over 12 seconds (Claude, Nov 18).
- tools/model_check/glow_dump.gd:4 _init

## tools/model_check/hip_lantern_shot.gd (51 lines) — The dwarf with the Hip Lantern on its belt (F562), from the front and the side.
- tools/model_check/hip_lantern_shot.gd:10 _init
- tools/model_check/hip_lantern_shot.gd:36 _process

## tools/model_check/item_shot.gd (52 lines) — Photograph dropped-item models side by side on a cave-stone floor under a warm lantern light.
- tools/model_check/item_shot.gd:8 _init
- tools/model_check/item_shot.gd:47 _process

## tools/model_check/looks_shot.gd (45 lines) — A row of creatures: the 4 looks of the Rock Snail, Rock Beetle and Cave Bat, and an Ember-crested (crystal)
- tools/model_check/looks_shot.gd:9 _init
- tools/model_check/looks_shot.gd:41 _process

## tools/model_check/make_piece_icons.py (72 lines) — Small pictures of the building pieces for the build menu (owner, Nov 15, F132: "pictures, I don't want
- tools/model_check/make_piece_icons.py:17 make
- tools/model_check/make_piece_icons.py:42 home_decor
- tools/model_check/make_piece_icons.py:55 main

## tools/model_check/ragdoll_shot.gd (69 lines) — Pictures of a creature's death ragdoll falling onto a floor (Claude, Nov 18).
- tools/model_check/ragdoll_shot.gd:7 _init
- tools/model_check/ragdoll_shot.gd:56 _process

## tools/model_check/shatter_overlap.gd (38 lines) — Do rock chunks end up inside each other? Two bursts on one spot onto a floor, then counts pairs of chunks whos
- tools/model_check/shatter_overlap.gd:9 _init
- tools/model_check/shatter_overlap.gd:25 _physics_process

## tools/model_check/swing_shot.gd (48 lines) — Pictures of the dwarf's swing trail (WeaponTrail) at a few moments of one swing (Claude, Nov 18).
- tools/model_check/swing_shot.gd:10 _init
- tools/model_check/swing_shot.gd:41 _process

## tools/nan_hunt.gd (45 lines) — Hunts "broken numbers" (NaN / infinite places), Claude Nov 19: the owner's log had ~1,300 "Vector3 cannot be
- tools/nan_hunt.gd:11 _init
- tools/nan_hunt.gd:18 _run
- tools/nan_hunt.gd:41 _all

## tools/perf/compress_textures.py (46 lines) — F417 (Dec 3): the 3D models' pictures (the .jpg files baked out of every model) were kept uncompressed on the
- tools/perf/compress_textures.py:18 want
- tools/perf/compress_textures.py:24 fix
- tools/perf/compress_textures.py:34 main

## tools/perf_probe.gd (188 lines) — Finds what eats the physics time (Claude, Nov 19: the owner had 5 FPS with "physics 25 ms").
- tools/perf_probe.gd:10 _init
- tools/perf_probe.gd:18 _avg_physics
- tools/perf_probe.gd:28 _kind
- tools/perf_probe.gd:33 _run
- tools/perf_probe.gd:100 _monster_breakdown
- tools/perf_probe.gd:177 _cap
- tools/perf_probe.gd:184 _all

## tools/quiet_run.py (62 lines) — Runs a command (a Godot game run, the tests, a Blender script...) and prints only the useful part of its outpu
- tools/quiet_run.py:25 main

## tools/reach_measure.gd (268 lines) — F789 (fair hitboxes): how far every blow REALLY reaches in the game, next to how far it LOOKS like it reaches.
- tools/reach_measure.gd:24 _init
- tools/reach_measure.gd:33 _run
- tools/reach_measure.gd:68 _clear
- tools/reach_measure.gd:76 _dwarf
- tools/reach_measure.gd:90 _creature
- tools/reach_measure.gd:112 _front
- tools/reach_measure.gd:131 _points
- tools/reach_measure.gd:151 _dwarf_swing
- tools/reach_measure.gd:188 _creature_attack
- tools/reach_measure.gd:226 _write_table
- tools/reach_measure.gd:260 _dict

## tools/ruins/make_brewhall_ruin.py (203 lines) — The RUINED Brewhall (owner, Nov 20, F479: the third ruin): made from the real blueprint, then broken.
- tools/ruins/make_brewhall_ruin.py:27 near
- tools/ruins/make_brewhall_ruin.py:31 at
- tools/ruins/make_brewhall_ruin.py:86 add
- tools/ruins/make_brewhall_ruin.py:122 same_here
- tools/ruins/make_brewhall_ruin.py:127 rebuild

## tools/ruins/make_brickcrown_page.py (135 lines) — The 3D page of Brickcrown Keep (owner, Nov 25: ruin 11, F895), before its ruin is in the game: an old Stonehol
- tools/ruins/make_brickcrown_page.py:32 dist
- tools/ruins/make_brickcrown_page.py:36 part
- tools/ruins/make_brickcrown_page.py:108 price

## tools/ruins/make_brickcrown_ruin.py (385 lines) — The RUINED Brickcrown Keep (owner, Nov 25: ruin 11, F895; docs/design/ruin11/BRICKCROWN-PLAN.md).
- tools/ruins/make_brickcrown_ruin.py:37 dist
- tools/ruins/make_brickcrown_ruin.py:41 part
- tools/ruins/make_brickcrown_ruin.py:56 smooth
- tools/ruins/make_brickcrown_ruin.py:61 rock_top
- tools/ruins/make_brickcrown_ruin.py:81 dip_at
- tools/ruins/make_brickcrown_ruin.py:138 height_of
- tools/ruins/make_brickcrown_ruin.py:142 top_of
- tools/ruins/make_brickcrown_ruin.py:146 grounded
- tools/ruins/make_brickcrown_ruin.py:150 held
- tools/ruins/make_brickcrown_ruin.py:189 floor_top_near
- tools/ruins/make_brickcrown_ruin.py:211 corners_of
- tools/ruins/make_brickcrown_ruin.py:217 seg_dist
- tools/ruins/make_brickcrown_ruin.py:224 poly_pt_dist
- tools/ruins/make_brickcrown_ruin.py:230 poly_dist
- tools/ruins/make_brickcrown_ruin.py:236 walled_off
- tools/ruins/make_brickcrown_ruin.py:247 floor_under
- tools/ruins/make_brickcrown_ruin.py:252 problems_of
- tools/ruins/make_brickcrown_ruin.py:293 dims
- tools/ruins/make_brickcrown_ruin.py:300 chest_at
- tools/ruins/make_brickcrown_ruin.py:304 loot_at

## tools/ruins/make_cliff_galleries_page.py (126 lines) — The 3D page of the Cliff Galleries (owner, Nov 26: ruin 13, F913), before its ruin is in the game: buildings u
- tools/ruins/make_cliff_galleries_page.py:27 local
- tools/ruins/make_cliff_galleries_page.py:31 ground
- tools/ruins/make_cliff_galleries_page.py:99 price

## tools/ruins/make_cliff_galleries_ruin.py (376 lines) — The RUINED Cliff Galleries (owner, Nov 26: ruin 13, F913; docs/design/ruin13/CLIFF-GALLERIES-PLAN.md).
- tools/ruins/make_cliff_galleries_ruin.py:35 local
- tools/ruins/make_cliff_galleries_ruin.py:39 box
- tools/ruins/make_cliff_galleries_ruin.py:44 ground_local
- tools/ruins/make_cliff_galleries_ruin.py:67 rock_top
- tools/ruins/make_cliff_galleries_ruin.py:131 height_of
- tools/ruins/make_cliff_galleries_ruin.py:135 top_of
- tools/ruins/make_cliff_galleries_ruin.py:139 solid
- tools/ruins/make_cliff_galleries_ruin.py:143 grounded
- tools/ruins/make_cliff_galleries_ruin.py:147 held
- tools/ruins/make_cliff_galleries_ruin.py:196 corners_of
- tools/ruins/make_cliff_galleries_ruin.py:202 seg_dist
- tools/ruins/make_cliff_galleries_ruin.py:209 poly_pt_dist
- tools/ruins/make_cliff_galleries_ruin.py:215 poly_dist
- tools/ruins/make_cliff_galleries_ruin.py:221 walled_off
- tools/ruins/make_cliff_galleries_ruin.py:232 floor_under
- tools/ruins/make_cliff_galleries_ruin.py:239 problems_of
- tools/ruins/make_cliff_galleries_ruin.py:280 dims
- tools/ruins/make_cliff_galleries_ruin.py:287 chest_at
- tools/ruins/make_cliff_galleries_ruin.py:291 prop_at

## tools/ruins/make_cliff_watch_page.py (33 lines) — The 3D page of the Cliff Watch blueprint (owner, Nov 22: ruin 8, F479), before its ruin exists: the stone one 

## tools/ruins/make_kiln_ruin.py (316 lines) — The RUINED Old Kiln (owner, Nov 21, F479: ruin 5 of Zone 1): made from the real blueprint, then broken.
- tools/ruins/make_kiln_ruin.py:38 with_crown
- tools/ruins/make_kiln_ruin.py:48 rot_from
- tools/ruins/make_kiln_ruin.py:54 steps_of
- tools/ruins/make_kiln_ruin.py:58 turned
- tools/ruins/make_kiln_ruin.py:62 ring_j
- tools/ruins/make_kiln_ruin.py:67 in_kiln
- tools/ruins/make_kiln_ruin.py:71 near
- tools/ruins/make_kiln_ruin.py:153 add
- tools/ruins/make_kiln_ruin.py:157 kiln_spot
- tools/ruins/make_kiln_ruin.py:184 wall_back
- tools/ruins/make_kiln_ruin.py:234 same_here
- tools/ruins/make_kiln_ruin.py:239 rebuild
- tools/ruins/make_kiln_ruin.py:270 plan_of

## tools/ruins/make_manor_pieces_page.py (92 lines) — Hearth Manor's new Hearthbrick pieces on a 3D page (for the owner's OK before the manor is built):
- tools/ruins/make_manor_pieces_page.py:18 P
- tools/ruins/make_manor_pieces_page.py:25 alone
- tools/ruins/make_manor_pieces_page.py:31 house
- tools/ruins/make_manor_pieces_page.py:68 main

## tools/ruins/make_manor_ruin.py (403 lines) — The RUINED Hearth Manor (owner, Nov 22: ruin 7, F479; docs/design/GRAND-RUIN-RECIPE.md).
- tools/ruins/make_manor_ruin.py:38 rot_from
- tools/ruins/make_manor_ruin.py:43 plan_of
- tools/ruins/make_manor_ruin.py:47 near
- tools/ruins/make_manor_ruin.py:51 at
- tools/ruins/make_manor_ruin.py:74 gone
- tools/ruins/make_manor_ruin.py:89 top_of
- tools/ruins/make_manor_ruin.py:93 under_something
- tools/ruins/make_manor_ruin.py:110 supported
- tools/ruins/make_manor_ruin.py:136 add
- tools/ruins/make_manor_ruin.py:152 dims
- tools/ruins/make_manor_ruin.py:162 wall_spot
- tools/ruins/make_manor_ruin.py:169 on_wall
- tools/ruins/make_manor_ruin.py:175 free_at
- tools/ruins/make_manor_ruin.py:179 chest
- tools/ruins/make_manor_ruin.py:222 corners_of
- tools/ruins/make_manor_ruin.py:228 seg_dist
- tools/ruins/make_manor_ruin.py:235 poly_pt_dist
- tools/ruins/make_manor_ruin.py:241 poly_dist
- tools/ruins/make_manor_ruin.py:247 walled_off
- tools/ruins/make_manor_ruin.py:259 check_things
- tools/ruins/make_manor_ruin.py:331 same_here
- tools/ruins/make_manor_ruin.py:336 rebuild

## tools/ruins/make_minehead_page.py (111 lines) — The 3D page of the Mine-head Works (owner, Nov 25: ruin 12, F899), before its ruin is in the game: an old mine
- tools/ruins/make_minehead_page.py:27 local
- tools/ruins/make_minehead_page.py:84 price

## tools/ruins/make_minehead_ruin.py (416 lines) — The RUINED Mine-head Works (owner, Nov 25: ruin 12, F899; docs/design/ruin12/MINEHEAD-PLAN.md).
- tools/ruins/make_minehead_ruin.py:35 local
- tools/ruins/make_minehead_ruin.py:39 box
- tools/ruins/make_minehead_ruin.py:44 ground_local
- tools/ruins/make_minehead_ruin.py:62 in_shaft
- tools/ruins/make_minehead_ruin.py:66 in_mine_room
- tools/ruins/make_minehead_ruin.py:70 rock_top
- tools/ruins/make_minehead_ruin.py:135 height_of
- tools/ruins/make_minehead_ruin.py:139 top_of
- tools/ruins/make_minehead_ruin.py:143 solid
- tools/ruins/make_minehead_ruin.py:147 grounded
- tools/ruins/make_minehead_ruin.py:151 down_the_shaft
- tools/ruins/make_minehead_ruin.py:155 held
- tools/ruins/make_minehead_ruin.py:208 corners_of
- tools/ruins/make_minehead_ruin.py:214 seg_dist
- tools/ruins/make_minehead_ruin.py:221 poly_pt_dist
- tools/ruins/make_minehead_ruin.py:227 poly_dist
- tools/ruins/make_minehead_ruin.py:233 walled_off
- tools/ruins/make_minehead_ruin.py:244 floor_under
- tools/ruins/make_minehead_ruin.py:251 problems_of
- tools/ruins/make_minehead_ruin.py:296 dims
- tools/ruins/make_minehead_ruin.py:303 chest_at
- tools/ruins/make_minehead_ruin.py:307 prop_at

## tools/ruins/make_outpost_ruin.py (188 lines) — The RUINED Stone Outpost (the "Fallen Outpost", owner Nov 17): made from the real blueprint, then broken.
- tools/ruins/make_outpost_ruin.py:25 steps
- tools/ruins/make_outpost_ruin.py:29 near
- tools/ruins/make_outpost_ruin.py:95 part_of
- tools/ruins/make_outpost_ruin.py:105 near_xz
- tools/ruins/make_outpost_ruin.py:109 slide
- tools/ruins/make_outpost_ruin.py:122 add

## tools/ruins/make_pillar_spiral_page.py (128 lines) — The 3D page of the Pillar Spiral (owner, Nov 28: ruin 15, F942), before its ruin is in the game: a town wound 
- tools/ruins/make_pillar_spiral_page.py:27 local
- tools/ruins/make_pillar_spiral_page.py:31 ground
- tools/ruins/make_pillar_spiral_page.py:101 price

## tools/ruins/make_pillar_spiral_ruin.py (396 lines) — The RUINED Pillar Spiral (owner, Nov 28: ruin 15, F942; docs/design/ruin15/PILLAR-SPIRAL-PLAN.md).
- tools/ruins/make_pillar_spiral_ruin.py:36 local
- tools/ruins/make_pillar_spiral_ruin.py:40 box
- tools/ruins/make_pillar_spiral_ruin.py:45 column
- tools/ruins/make_pillar_spiral_ruin.py:52 ground_local
- tools/ruins/make_pillar_spiral_ruin.py:69 rock_top
- tools/ruins/make_pillar_spiral_ruin.py:127 height_of
- tools/ruins/make_pillar_spiral_ruin.py:131 top_of
- tools/ruins/make_pillar_spiral_ruin.py:135 solid
- tools/ruins/make_pillar_spiral_ruin.py:139 grounded
- tools/ruins/make_pillar_spiral_ruin.py:143 held
- tools/ruins/make_pillar_spiral_ruin.py:177 ps_p
- tools/ruins/make_pillar_spiral_ruin.py:215 corners_of
- tools/ruins/make_pillar_spiral_ruin.py:221 seg_dist
- tools/ruins/make_pillar_spiral_ruin.py:228 poly_pt_dist
- tools/ruins/make_pillar_spiral_ruin.py:234 poly_dist
- tools/ruins/make_pillar_spiral_ruin.py:240 walled_off
- tools/ruins/make_pillar_spiral_ruin.py:251 floor_under
- tools/ruins/make_pillar_spiral_ruin.py:258 problems_of
- tools/ruins/make_pillar_spiral_ruin.py:299 dims
- tools/ruins/make_pillar_spiral_ruin.py:306 chest_at
- tools/ruins/make_pillar_spiral_ruin.py:310 prop_at

## tools/ruins/make_prow_hall_page.py (140 lines) — The 3D page of the Prow Hall blueprint (owner, Nov 22: ruin 9, F656 + F657), before its ruin is in the game: t
- tools/ruins/make_prow_hall_page.py:22 pieces_of
- tools/ruins/make_prow_hall_page.py:41 dist
- tools/ruins/make_prow_hall_page.py:45 part
- tools/ruins/make_prow_hall_page.py:108 price

## tools/ruins/make_prow_hall_ruin.py (354 lines) — The RUINED Prow Hall (owner, Nov 22: ruin 9, F656 + F657 + F479; docs/design/GRAND-RUIN-RECIPE.md).
- tools/ruins/make_prow_hall_ruin.py:37 dist
- tools/ruins/make_prow_hall_ruin.py:41 part
- tools/ruins/make_prow_hall_ruin.py:56 along_bridge
- tools/ruins/make_prow_hall_ruin.py:101 rock_top
- tools/ruins/make_prow_hall_ruin.py:106 height_of
- tools/ruins/make_prow_hall_ruin.py:110 top_of
- tools/ruins/make_prow_hall_ruin.py:114 grounded
- tools/ruins/make_prow_hall_ruin.py:118 held
- tools/ruins/make_prow_hall_ruin.py:146 smooth
- tools/ruins/make_prow_hall_ruin.py:154 dip_at
- tools/ruins/make_prow_hall_ruin.py:160 by_the_rock
- tools/ruins/make_prow_hall_ruin.py:173 corners_of
- tools/ruins/make_prow_hall_ruin.py:179 seg_dist
- tools/ruins/make_prow_hall_ruin.py:186 poly_pt_dist
- tools/ruins/make_prow_hall_ruin.py:192 poly_dist
- tools/ruins/make_prow_hall_ruin.py:198 walled_off
- tools/ruins/make_prow_hall_ruin.py:209 floor_under
- tools/ruins/make_prow_hall_ruin.py:214 problems_of
- tools/ruins/make_prow_hall_ruin.py:256 dims
- tools/ruins/make_prow_hall_ruin.py:266 wall_spot
- tools/ruins/make_prow_hall_ruin.py:273 on_wall
- tools/ruins/make_prow_hall_ruin.py:278 free_at
- tools/ruins/make_prow_hall_ruin.py:282 chest_at

## tools/ruins/make_round_tower_page.py (33 lines) — The 3D page that compares two blueprints side by side (owner, Nov 22, F656: the big round ring test), with a

## tools/ruins/make_shrine_ideas_page.py (25 lines) — The 3D page of the rune shrine ideas (owner, Dec 4, F1122: "we need a better rune shrine"): today's round hole

## tools/ruins/make_sinkhole_ring_page.py (133 lines) — The 3D page of the Sinkhole Ring (owner, Nov 26: ruin 14, F915), before its ruin is in the game: a great round
- tools/ruins/make_sinkhole_ring_page.py:27 local
- tools/ruins/make_sinkhole_ring_page.py:31 ground
- tools/ruins/make_sinkhole_ring_page.py:106 price

## tools/ruins/make_smeltery_page.py (153 lines) — The 3D page of the Smeltery Terraces blueprint (owner, Nov 24: ruin 10, F845), before its ruin is in the game:
- tools/ruins/make_smeltery_page.py:20 pieces_of
- tools/ruins/make_smeltery_page.py:39 dist
- tools/ruins/make_smeltery_page.py:43 part
- tools/ruins/make_smeltery_page.py:122 price

## tools/ruins/make_smeltery_ruin.py (363 lines) — The RUINED Smeltery Terraces (owner, Nov 24-25: ruin 10, F845; docs/design/ruin10/SMELTERY-PLAN.md).
- tools/ruins/make_smeltery_ruin.py:35 dist
- tools/ruins/make_smeltery_ruin.py:39 part
- tools/ruins/make_smeltery_ruin.py:114 height_of
- tools/ruins/make_smeltery_ruin.py:118 top_of
- tools/ruins/make_smeltery_ruin.py:122 grounded
- tools/ruins/make_smeltery_ruin.py:126 held
- tools/ruins/make_smeltery_ruin.py:159 floor_top_near
- tools/ruins/make_smeltery_ruin.py:171 smooth
- tools/ruins/make_smeltery_ruin.py:181 dip_at
- tools/ruins/make_smeltery_ruin.py:195 corners_of
- tools/ruins/make_smeltery_ruin.py:201 seg_dist
- tools/ruins/make_smeltery_ruin.py:208 poly_pt_dist
- tools/ruins/make_smeltery_ruin.py:214 poly_dist
- tools/ruins/make_smeltery_ruin.py:220 walled_off
- tools/ruins/make_smeltery_ruin.py:231 floor_under
- tools/ruins/make_smeltery_ruin.py:236 problems_of
- tools/ruins/make_smeltery_ruin.py:277 dims
- tools/ruins/make_smeltery_ruin.py:284 chest_at
- tools/ruins/make_smeltery_ruin.py:288 loot_at

## tools/ruins/make_spire_ruin.py (245 lines) — The RUINED Lantern Spire (owner, Nov 20: ruin 4 of Zone 1): made from the real blueprint, then broken.
- tools/ruins/make_spire_ruin.py:33 step_of
- tools/ruins/make_spire_ruin.py:38 off
- tools/ruins/make_spire_ruin.py:44 steps_of
- tools/ruins/make_spire_ruin.py:48 rot_from
- tools/ruins/make_spire_ruin.py:54 turned
- tools/ruins/make_spire_ruin.py:116 add
- tools/ruins/make_spire_ruin.py:120 along
- tools/ruins/make_spire_ruin.py:142 ring_spot
- tools/ruins/make_spire_ruin.py:166 same_here
- tools/ruins/make_spire_ruin.py:171 rebuild
- tools/ruins/make_spire_ruin.py:202 plan_of

## tools/ruins/make_twin_gate_ruin.py (656 lines) — The RUINED Twin Gate (owner, Nov 21: ruin 6, the first GRAND ruin, docs/design/GRAND-RUIN-RECIPE.md).
- tools/ruins/make_twin_gate_ruin.py:48 rot_from
- tools/ruins/make_twin_gate_ruin.py:53 steps_of
- tools/ruins/make_twin_gate_ruin.py:57 turned
- tools/ruins/make_twin_gate_ruin.py:64 plan_of
- tools/ruins/make_twin_gate_ruin.py:73 extras
- tools/ruins/make_twin_gate_ruin.py:153 turret_corner_gaps
- tools/ruins/make_twin_gate_ruin.py:162 turret_gap
- tools/ruins/make_twin_gate_ruin.py:169 with_extras
- tools/ruins/make_twin_gate_ruin.py:177 near
- tools/ruins/make_twin_gate_ruin.py:181 at
- tools/ruins/make_twin_gate_ruin.py:188 in_r_tower
- tools/ruins/make_twin_gate_ruin.py:192 break_r_tower
- tools/ruins/make_twin_gate_ruin.py:295 is_piece
- tools/ruins/make_twin_gate_ruin.py:299 supported
- tools/ruins/make_twin_gate_ruin.py:348 add
- tools/ruins/make_twin_gate_ruin.py:377 dims
- tools/ruins/make_twin_gate_ruin.py:387 on_wall
- tools/ruins/make_twin_gate_ruin.py:396 free_at
- tools/ruins/make_twin_gate_ruin.py:463 corners_of
- tools/ruins/make_twin_gate_ruin.py:469 poly_pt_dist
- tools/ruins/make_twin_gate_ruin.py:475 seg_dist
- tools/ruins/make_twin_gate_ruin.py:482 poly_dist
- tools/ruins/make_twin_gate_ruin.py:488 top_of
- tools/ruins/make_twin_gate_ruin.py:492 check_things
- tools/ruins/make_twin_gate_ruin.py:558 shifted
- tools/ruins/make_twin_gate_ruin.py:578 same_here
- tools/ruins/make_twin_gate_ruin.py:583 rebuild

## tools/ruins/make_watchtower_ruin.py (146 lines) — The RUINED Stone Watchtower (owner, Nov 17): made from the real blueprint, then broken.
- tools/ruins/make_watchtower_ruin.py:25 steps
- tools/ruins/make_watchtower_ruin.py:29 dir_of
- tools/ruins/make_watchtower_ruin.py:33 at
- tools/ruins/make_watchtower_ruin.py:79 add

## tools/ruins/ruin_junk.py (906 lines) — Ruin junk (owner, Nov 20): small floor models "just for looks" in and around the ruins (the Watchtower, the Fa
- tools/ruins/ruin_junk.py:236 A
- tools/ruins/ruin_junk.py:393 _pieces
- tools/ruins/ruin_junk.py:407 steps_of
- tools/ruins/ruin_junk.py:411 turn
- tools/ruins/ruin_junk.py:417 outline
- tools/ruins/ruin_junk.py:428 footprint
- tools/ruins/ruin_junk.py:437 grow_by
- tools/ruins/ruin_junk.py:447 overlap
- tools/ruins/ruin_junk.py:460 inside
- tools/ruins/ruin_junk.py:478 height
- tools/ruins/ruin_junk.py:487 make

## tools/shot_armor.gd (82 lines) — Photographs the hand-built plate sets (F914). Usage:
- tools/shot_armor.gd:7 _init
- tools/shot_armor.gd:11 _dwarf
- tools/shot_armor.gd:27 _run

## tools/shot_faces.gd (56 lines) — (F737) Photographs each dwarf face's head for the menu's "Your Dwarf" picker: res://assets/ui/faces/<face>.png
- tools/shot_faces.gd:6 _init
- tools/shot_faces.gd:10 _run

## tools/shot_food.gd (35 lines) — Photographs the HUD with a dwarf who ate a Miner's Pie and drank a Moss Ale (F426 food slots). Usage:
- tools/shot_food.gd:6 _init
- tools/shot_food.gd:10 _run

## tools/shot_skills.gd (53 lines) — Photographs the skills window with a sample dwarf (level 18, some perks). Usage:
- tools/shot_skills.gd:6 _init
- tools/shot_skills.gd:10 _run

## tools/shove_check.gd (43 lines) — How far a beetle's charge throws the dwarf (owner, Nov 17/19, F234: "much too far, a couple of metres at most"
- tools/shove_check.gd:4 _init
- tools/shove_check.gd:8 _run

## tools/ui_kit/cut_ui_kit.py (73 lines) — Cuts the "dwarf workshop" UI kit sheet (ChatGPT, owner-approved, F187) into pieces.
- tools/ui_kit/cut_ui_kit.py:37 main
- tools/ui_kit/cut_ui_kit.py:57 split_slider

## tools/zone1_gear_check.gd (111 lines) — What can a player make in Zone 1 (Mossy Hollows, incl. the Copper Deeps), and what's out of reach?
- tools/zone1_gear_check.gd:18 _init
- tools/zone1_gear_check.gd:103 _shown

## video/scripts/ep01/build_base.py (47 lines) — Build base.mp4 (video only, 60 fps) + base.wav (48 kHz voice) from cut.json.
- video/scripts/ep01/build_base.py:10 graded
- video/scripts/ep01/build_base.py:12 enc

## video/scripts/ep01/cut_ep01.py (85 lines) — EP01 cut list: hook clips + kept transcript segments, word gaps closed.
- video/scripts/ep01/cut_ep01.py:32 norm
- video/scripts/ep01/cut_ep01.py:73 to_out

## video/scripts/ep01/events_ep01.py (298 lines) — EP01 long-form: resolve phrase-anchored graphics to output times -> props_ep01.json for the Remotion Ep01 comp
- video/scripts/ep01/events_ep01.py:6 norm
- video/scripts/ep01/events_ep01.py:31 at
- video/scripts/ep01/events_ep01.py:42 ev
- video/scripts/ep01/events_ep01.py:45 steps
- video/scripts/ep01/events_ep01.py:192 v4
- video/scripts/ep01/events_ep01.py:206 tease
- video/scripts/ep01/events_ep01.py:270 flush

## video/scripts/ep01/menu_detect.py (32 lines) — EP01 v3: find menu screens in base.mp4 and where the action is in each.

## video/scripts/ep01/reorder.py (6 lines)

## video/scripts/ep01/transcribe_ep01.py (18 lines) — EP01: transcribe a slice of the let's play with word timings (faster-whisper medium.en, VAD).
