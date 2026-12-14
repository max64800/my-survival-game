extends Node
## Speed check: turns off the frame cap (vsync), stands in the first big cavern and measures
## how fast the game really runs, then switches things off one at a time to see what each costs.
##   godot --audio-driver Dummy --path . -- seed=42 perfcheck autopilot
## Prints a table: frames per second, milliseconds per frame, and where the time goes.

var _main: Node


func _ready() -> void:
	_main = get_parent()
	var args := OS.get_cmdline_user_args()
	var spots := Array(args).any(func(a): return str(a).begins_with("spots="))
	if args.has("hitch") or args.has("rooms") or spots or Array(args).any(func(a): return str(a).begins_with("approach")):
		if not args.has("nomonsters") and (args.has("monsters") or args.has("rooms")):
			_main._monsters = true
		_hitch_start()
	_run.call_deferred()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


## Over `seconds`: average fps + frame ms, and (F337, Nov 26) the median frame, the "1% low" (the fps of the slowest
## 1 in 100 frames: what a stutter feels like) and the worst frame; graphics card ms; script/physics ms; draw calls.
func _measure(seconds: float) -> Dictionary:
	await _wait(0.5)  # let a change settle
	var frames := 0
	var t0 := Time.get_ticks_usec()
	var proc := 0.0
	var phys := 0.0
	var draws := 0.0
	var gpu := 0.0
	var vp := get_viewport().get_viewport_rid()
	var times := PackedFloat32Array()
	var last := t0
	while Time.get_ticks_usec() - t0 < seconds * 1000000.0:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		frames += 1
		proc += Performance.get_monitor(Performance.TIME_PROCESS)
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	var total := (Time.get_ticks_usec() - t0) / 1000000.0
	var r := frame_stats(times)
	r.merge({fps = frames / total, ms = total * 1000.0 / frames, proc = proc * 1000.0 / frames,
		phys = phys * 1000.0 / frames, draws = draws / frames, gpu = gpu / frames})
	return r


## Median frame ms, 1% low (fps of the 99th-percentile frame) and worst frame ms, from a list of frame times in ms.
static func frame_stats(times: PackedFloat32Array) -> Dictionary:
	if times.is_empty():
		return {median = 0.0, low1 = 0.0, worst = 0.0}
	var s := times.duplicate()
	s.sort()
	var n := s.size()
	var p99: float = s[mini(n - 1, int(n * 0.99))]
	return {median = s[n / 2], low1 = 1000.0 / maxf(p99, 0.001), worst = s[n - 1]}


func _line(name: String, r: Dictionary, base: Dictionary = {}) -> void:
	var gain := "" if base.is_empty() else "   (%+.1f ms per frame)" % (base.ms - r.ms)
	print("  %-34s %5.0f fps  %6.2f ms  median %5.1f  1%% low %4.0f fps  worst %5.0f ms  gpu %5.2f  script %5.2f  physics %5.2f  draws %5.0f%s" % [
		name, r.fps, r.ms, r.median, r.low1, r.worst, r.gpu, r.proc, r.phys, r.draws, gain])


func _menu_bench() -> void:
	await get_tree().process_frame
	var menu: Node = _main._menu
	var buttons := {}
	for button: Button in menu.find_children("*", "Button", true, false):
		buttons[button.text] = button
	for label in ["New World", "Create and Play"]:
		if not buttons.has(label) or not buttons[label].is_visible_in_tree() or buttons[label].disabled:
			push_error("Menu benchmark could not press " + label)
			return
		if label == "New World":
			if not menu._new_box.visible:
				buttons[label].pressed.emit()
				await get_tree().process_frame
			menu._seed_edit.text = str(_main.seed)
			continue
		var started := Time.get_ticks_msec()
		buttons[label].pressed.emit()
		while not _main.is_ready_to_play() and Time.get_ticks_msec() - started < 900000:
			await get_tree().process_frame
		if not _main.is_ready_to_play():
			push_error("Menu benchmark timed out")
			return
		var player: Dwarf = _main.dwarf
		var origin := player.global_position
		var enabled := Time.get_ticks_msec()
		# Use the same simulated focus and steering as startcheck. The robot
		# window never captures the owner's keyboard or mouse.
		Controls.set_captured(true)
		_main.hud.set_paused(false)
		player.bot_move = Vector2.UP
		for frame in 120:
			await get_tree().physics_frame
			var offset := player.global_position - origin
			if Vector2(offset.x, offset.z).length() > 0.01:
				print("MENU BENCH seed ", _main.seed, " ", GraphicsSettings.preset, " ", get_window().size,
					" controls ms ", enabled - started, " first movement ms ", Time.get_ticks_msec() - started)
				player.bot_move = Vector2.ZERO
				return
		player.bot_move = Vector2.ZERO
		push_error("Player did not move after loading")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("menubench") and ClaudeTest.active():
		await _menu_bench()
		get_tree().quit()
		return
	var nofog := args.has("nofog")
	while not _main.is_ready_to_play():
		if nofog:  # from the very start, so the fog's drawing never warms up
			var amb := _main.get_node_or_null("Ambience") as Ambience
			if amb and amb.env:
				amb.env.volumetric_fog_enabled = false
		await _wait(0.25)
	if args.has("warm"):
		await _warmup(nofog)
		get_tree().quit()
		return
	if args.has("shaders"):  # F748
		await _shader_tour()
		get_tree().quit()
		return
	if args.has("spawncost"):
		await _spawn_cost()
		get_tree().quit()
		return
	for a in args:  # F417 (Dec 2): fly to the spots from a play log and time the drawing there
		if a.begins_with("spots="):
			if args.has("why"):  # (which part of the world each slow frame's game code went to)
				_split_min = 100.0
				_split_process()
			await _spot_tour(a.substr(6))
			get_tree().quit()
			return
	if Array(args).any(func(a): return str(a).begins_with("approach")):  # F1139
		await _approach_tour()
		get_tree().quit()
		return
	if args.has("zone"):  # F1320
		# Optional comparison for the same route, without writing settings.cfg.
		for arg in args:
			if arg.begins_with("perfpreset="):
				var preset := arg.trim_prefix("perfpreset=")
				if preset in GraphicsSettings.PRESETS:
					GraphicsSettings.preset = preset
					GraphicsSettings.v = GraphicsSettings.VALUES[preset].duplicate()
					GraphicsSettings.apply()
		print("ZONE DISPLAY ", get_window().size, " preset ", GraphicsSettings.preset, " scale ", get_viewport().scaling_3d_scale)
		await _zone_tour()
		get_tree().quit()
		return
	if args.has("rooms"):  # F1102
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		if args.has("why"):
			_split_min = 20.0
			_split_process()
		print("ROOM DISPLAY ", get_window().size, " preset ", GraphicsSettings.preset, " scale ", get_viewport().scaling_3d_scale)
		await _room_tour()
		get_tree().quit()
		return
	if args.has("hitch"):
		await _hitch_walk()
		get_tree().quit()
		return
	print("ready to play %.1f s after the program started (cave layout %d)" % [Time.get_ticks_msec() / 1000.0, CaveMaker.layout])
	print("loading steps (0.3 s or more): ", ", ".join(FreezeWatch.steps.map(func(s): return "%s %.1f s" % s)))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var dwarf: Dwarf = _main.dwarf
	# `at=ruin` (or any place type) stands there instead of the great hall. `at=dungeon`: in the first dungeon's first
	# room past its way in.
	var place := "great_hall"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			place = a.substr(3)
	if place.begins_with("dungeon"):  # (`at=dungeon:cinderhold`: that dungeon's first room; Dec 3, F417 light check)
		dwarf.global_position = dungeon_room_spot(_pick_dungeon(place))
	else:
		dwarf.global_position = hall_spot(place)
	if args.has("base"):  # F777: a big finished base all round you (the biggest blueprints, side by side)
		# (Not dwarf.global_position: read back in the same frame it still gave the wake-up spot, so until Nov 29 the
		# base went up ~950 m away, out of sight, and every big-base number measured nothing.)
		var stand := dungeon_room_spot(_pick_dungeon(place)) if place.begins_with("dungeon") else hall_spot(place)
		place += " + big base (%d pieces) round %s" % [stamp_big_base(stand), stand.round()]
		dwarf.set_physics_process(false)  # stand still: far from the start the floor may not be solid yet, and a fall
		# out of the cave sends the dwarf back to the start (that is what happened before Nov 29)
	for a in OS.get_cmdline_user_args():  # `pos=x,y,z`: stand on an exact spot (from a LOW FPS line in a play log)
		if a.begins_with("pos="):
			var p := a.substr(4).split(",")
			dwarf.global_position = Vector3(float(p[0]), float(p[1]) + 1.0, float(p[2]))
			place = a
	dwarf._yaw = 0.0
	dwarf._pitch = -0.1
	await _wait(8.0 if place != "great_hall" else 4.0)  # let the cave around us finish building
	if args.has("nofade"):  # F417 (Dec 3): every light's far fade off (to measure what the fade saves)
		for l in _main.find_children("*", "Light3D", true, false):
			(l as Light3D).distance_fade_enabled = false
		place += " (no light fade)"
	print("\n===== SPEED CHECK at %s (no frame cap) =====" % place)
	var base := await _measure(4.0)
	_line("everything on", base)
	if args.has("v3gear"):
		# Use the isolated robot's inventory so the normal look sync keeps the set on.
		var inventory: Inventory = _main.authority.get_player(_main.authority.local_peer_id()).inventory
		print("V3 DISPLAY ", get_window().size, " preset ", GraphicsSettings.preset, " scale ", get_viewport().scaling_3d_scale)
		for tier in ["leather", "copper", "bronze", "cloth"]:
			for slot in ["head", "chest", "legs", "feet"]:
				inventory.slots[Inventory.equip_index(slot)] = {}
			if tier != "cloth":
				var parts := ["cap", "tunic", "trousers", "boots"] if tier == "leather" else ["helm", "mail", "greaves", "boots"]
				for part in parts:
					inventory.add(part + "_" + tier, 1)
			var t := Time.get_ticks_usec()
			dwarf.model.set_wear(dwarf._worn_items())
			var swap_ms := (Time.get_ticks_usec() - t) * 0.001
			var result := await _measure(4.0)
			var outfit = dwarf.model.dwarf_rig.outfit
			if outfit == null or not outfit.cape.is_visible_in_tree() or outfit.chest != ("" if tier == "cloth" else tier):
				push_error("V3 gear did not stay equipped: %s" % tier)
				continue
			_line("V3 %s (swap %.1f ms)" % [tier, swap_ms], result, base)
		get_tree().quit()
		return
	if args.has("presets"):  # F308 (Dec 7): every graphics preset at 1080p, for the Steam system requirements
		await _preset_sweep()
		get_tree().quit()
		return
	for a in OS.get_cmdline_user_args():  # `fight=<monster>`: it appears next to you; measure every 2 s while it fights
		if a.begins_with("fight="):
			await _fight(dwarf, a.substr(6))
			get_tree().quit()
			return
	if args.has("lantern"):  # F337: the lantern's shadow: 6-side cube vs 2-side paraboloid vs none, each twice
		await _lantern_modes(dwarf)
		print("======================================")
		get_tree().quit()
		return
	if args.has("base") and args.has("basewhy"):  # F777: what in a big base costs the time
		await _base_why()
		print("======================================")
		get_tree().quit()
		return
	if args.has("split"):  # F337: where the main processor's time goes, part by part (averaged)
		await _split_avg(5.0)
		print("  objects drawn: %d, draw calls %.0f, nodes %d" % [Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
		print("======================================")
		get_tree().quit()
		return
	if args.has("drawwhy"):  # F1320 (Dec 12): which groups make the draw calls (hide each, see how many go)
		await _draw_why(dwarf)
		print("======================================")
		get_tree().quit()
		return
	if args.has("tris"):  # F417 (Dec 3): which models make the most triangles in front of the camera
		_tri_census()
		print("======================================")
		get_tree().quit()
		return
	if args.has("occl"):  # F795: the rock blocker boxes (occlusion culling) on and off, twice
		var occ := _main.get_node("World/RockOccluders") as RockOccluders
		while not occ.is_built():
			await get_tree().process_frame
		print("  blocker boxes: %d (worked out in %.1f s)" % [occ.box_count(), occ.plan_ms / 1000.0])
		for round in 2:
			for on in [true, false]:
				get_viewport().use_occlusion_culling = on
				var r := await _measure(3.0)
				print("  culling %-3s  %6.2f ms  median %5.1f  gpu %5.2f  draws %5.0f  objects %5.0f" % ["on" if on else "off", r.ms, r.median, r.gpu, r.draws, Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
		get_viewport().use_occlusion_culling = true
		await _hitches(dwarf)  # walking and digging: the bubble round the camera and the holes redo boxes
		print("  slowest frame of box work: %.1f ms, boxes now %d" % [occ.worst_bubble_ms, occ.box_count()])
		print("======================================")
		get_tree().quit()
		return
	if args.has("farcut"):  # F795: the most occlusion culling could save: draw nothing past N m (rock hides most of it)
		var cam := get_viewport().get_camera_3d()
		var far0 := cam.far
		for round in 2:
			for far in [far0, 60.0, 40.0, 25.0]:
				cam.far = far
				var r := await _measure(3.0)
				print("  view %3.0f m  %6.2f ms  median %5.1f  gpu %5.2f  draws %5.0f  objects %5.0f" % [far, r.ms, r.median, r.gpu, r.draws, Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
		cam.far = far0
		print("======================================")
		get_tree().quit()
		return
	if args.has("quick"):  # only "everything on" + walking and digging (for before/after checks of one fix)
		await _hitches(dwarf)
		print("======================================")
		get_tree().quit()
		return
	for n in ["GlowGroves", "Boulders", "MushroomGrass", "CaveWater", "CaveCritters", "GlowSwarms", "RootPillars",
			"RootCurtains", "Pois", "Authority/Monsters"]:
		var node := _main.get_node_or_null(n) as Node3D
		if node:
			node.visible = false
			_line("- %s" % n, await _measure(3.0), base)
			node.visible = true
	var env: Environment = (_main.get_node("Ambience") as Ambience).env
	env.volumetric_fog_enabled = false
	_line("- volumetric fog", await _measure(3.0), base)
	env.volumetric_fog_enabled = true
	env.ssil_enabled = false
	_line("- bounced light (SSIL)", await _measure(3.0), base)
	env.ssil_enabled = true
	env.ssao_enabled = false
	_line("- corner shadows (SSAO)", await _measure(3.0), base)
	env.ssao_enabled = true
	env.glow_enabled = false
	_line("- glow", await _measure(3.0), base)
	env.glow_enabled = true
	var lights := get_tree().root.find_children("*", "OmniLight3D", true, false)
	for l: OmniLight3D in lights:
		l.set_meta("had_shadow", l.shadow_enabled)
		l.shadow_enabled = false
	_line("- all light shadows (%d lights)" % lights.size(), await _measure(3.0), base)
	for l: OmniLight3D in lights:
		l.shadow_enabled = l.get_meta("had_shadow")
	var clutter := _main.get_node_or_null("Clutter") as Node3D
	if clutter:
		clutter.visible = false
		_line("- cave clutter + stalactites", await _measure(3.0), base)
		clutter.visible = true
	var life := _main.get_node_or_null("CaveLife") as Node3D
	if life:
		life.visible = false
		_line("- cave life (moss, grass, small roots, lichen, ferns)", await _measure(3.0), base)
		life.visible = true
	var parts := get_tree().root.find_children("*", "GPUParticles3D", true, false)
	for p: GPUParticles3D in parts:
		p.visible = false
	_line("- particles (%d)" % parts.size(), await _measure(3.0), base)
	for p: GPUParticles3D in parts:
		p.visible = true
	var glow := _main.get_node_or_null("Glow") as Node3D
	if glow:
		glow.visible = false
		_line("- mushrooms/crystals/roots", await _measure(3.0), base)
		glow.visible = true
	dwarf.visible = false
	_line("- the dwarf", await _measure(3.0), base)
	dwarf.visible = true
	get_viewport().scaling_3d_scale = 0.5
	_line("- half resolution (GPU test)", await _measure(3.0), base)
	get_viewport().scaling_3d_scale = 1.0
	await _hitches(dwarf)
	print("  objects drawn: %d, lights: %d, window %s" % [Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), lights.size(), get_viewport().get_visible_rect().size])
	print("======================================")
	get_tree().quit()


## The middle of a dungeon's first room past its way in, 1 m above its floor (map spaces: [name, x0, z0, x1, z1, y, h]).
static func dungeon_room_spot(d: Dictionary) -> Vector3:
	for s in d.map.spaces:
		if String(s[0]) != "entry":
			var local := Vector3((float(s[1]) + float(s[3])) * 0.5, float(s[5]) + 1.0, (float(s[2]) + float(s[4])) * 0.5)
			return DungeonMap.to_world(d, local)
	return d.mouth


const BIG_BASE := [["stonehold_prow_hall", Vector2(0, -34)], ["hearthbrick_manor", Vector2(-40, 0)],
	["hearthbrick_brewhall", Vector2(40, 0)], ["hearthbrick_smeltery", Vector2(0, 34)]]


## `dungeon` = the first dungeon; `dungeon:<id part>` = the first whose id has that in it (e.g. dungeon:cinderhold).
func _pick_dungeon(place: String) -> Dictionary:
	var all: Array = _main.world.maker.dungeons
	var want := place.get_slice(":", 1) if ":" in place else ""
	for d: Dictionary in all:
		if want == "" or want in String(d.id):
			return d
	push_warning("perfcheck: no dungeon called %s, using the first" % want)
	return all[0]


## Where the speed check stands for `at=<place type>`: 12 m in front of the first (mossy, if any) place of that type.
func hall_spot(place: String) -> Vector3:
	var spots: Array = _main.world.maker.pois_of(place, "mossy")
	if spots.is_empty():
		spots = _main.world.maker.pois_of(place)
	return (spots[0].pos as Vector3) + Vector3(0, 1.0, 12.0)


## F777: the four biggest blueprints stood up finished round `at` (like a big late-game base), all in one batch the
## way a ruin is placed. Returns how many pieces went up.
func stamp_big_base(at: Vector3) -> int:
	var b: Builder = GameAuthority.instance.builder
	var n := 0
	b.batch = true
	for e in BIG_BASE:
		var bp := BlueprintLibrary.make(e[0])
		var o: Vector3 = _main.world.maker.find_floor(at.x + e[1].x, at.z + e[1].y, at.y + 3.0)
		if not o.is_finite():
			o = Vector3(at.x + e[1].x, at.y - 1.0, at.z + e[1].y)
		for p in bp.world_pieces(o.round(), 0):
			b._ev_add_piece(b._next_uid, p.piece, p.family, p.pos, p.rot, true)
			n += 1
	b.end_batch()
	return n


## F777: a big base's parts (pieces, meshes, lights, shadows, solid bodies), then the frame with the whole base
## hidden and with only its lights off, each in turn twice (another program's load shows up as a mismatch).
func _base_why() -> void:
	var root: Node3D = GameAuthority.instance.builder.pieces_root
	var meshes := root.find_children("*", "MeshInstance3D", true, false)
	var mms := root.find_children("*", "MultiMeshInstance3D", true, false)
	var lights := root.find_children("*", "Light3D", true, false)
	var shadowed := 0
	for l: Light3D in lights:
		shadowed += int(l.shadow_enabled)
	var seen := {}
	for mi: MeshInstance3D in meshes:
		if mi.mesh:
			seen[mi.mesh] = true
	for l: Light3D in lights:
		l.set_meta("had_shadow", l.shadow_enabled)
	var showing := 0
	var cam := get_viewport().get_camera_3d()
	var in_view := 0
	var ranged := 0
	for mi: MeshInstance3D in meshes:
		if mi.is_visible_in_tree():
			showing += 1
			in_view += int(cam.is_position_in_frustum(mi.global_position))
		ranged += int(mi.visibility_range_end > 0.0)
	var bodies := get_tree().root.find_children("*", "CollisionObject3D", true, false)
	var by := {}
	for b in bodies:
		var top := String(b.get_path()).trim_prefix(String(_main.get_path())).get_slice("/", 1)
		by[top] = by.get(top, 0) + 1
	var tops := by.keys()
	tops.sort_custom(func(a, c): return by[a] > by[c])
	var s := ""
	for k in tops.slice(0, 8):
		s += "%s %d, " % [k, by[k]]
	print("  solid things in the world: %d (limit %d): %s" % [bodies.size(), ProjectSettings.get_setting("physics/jolt_physics_3d/limits/max_bodies", -1), s])
	print("  base parts showing %d of %d, %d in the camera's view, %d with a draw distance" % [showing, meshes.size(), in_view, ranged])
	print("  base: %d pieces, %d mesh parts (%d different meshes), %d multimeshes, %d lights (%d with shadows), %d solid bodies, %d particles" % [
		root.get_child_count(), meshes.size(), seen.size(), mms.size(), lights.size(), shadowed,
		root.find_children("*", "StaticBody3D", true, false).size(),
		root.find_children("*", "GPUParticles3D", true, false).size() + root.find_children("*", "CPUParticles3D", true, false).size()])
	var dwarf: Dwarf = _main.dwarf
	var yaw0 := dwarf._yaw
	var lo := Vector3.INF
	var hi := -Vector3.INF
	for mi: MeshInstance3D in meshes:
		lo = lo.min(mi.global_position)
		hi = hi.max(mi.global_position)
	print("  camera at %s (far %.0f m), dwarf at %s; base parts from %s to %s" % [cam.global_position.round(), cam.far, _main.dwarf.global_position.round(), lo.round(), hi.round()])
	for e in BIG_BASE:  # look at each building in turn (the rock in between doesn't hide it from the graphics card)
		var off: Vector2 = e[1]
		dwarf._yaw = atan2(-off.x, -off.y)
		await _wait(0.5)
		var vis := 0
		for mi: MeshInstance3D in meshes:
			vis += int(cam.is_position_in_frustum(mi.global_position))
		for round in 2:
			for hide in [false, true]:
				root.visible = not hide
				var r := await _measure(2.0)
				print("    facing %-20s base %-6s %6.2f ms  median %5.1f  gpu %5.2f  game code %5.2f  draws %5.0f  (%d parts in view)" % [e[0], "hidden" if hide else "shown", r.ms, r.median, r.gpu, r.proc, r.draws, vis])
	dwarf._yaw = yaw0
	root.visible = true
	for l: Light3D in lights:
		l.visible = true
		l.shadow_enabled = l.get_meta("had_shadow")


## F748 (Nov 29): how many new looks (graphics-card programs, "pipelines") still get made AFTER the loading screen,
## and how many frames stalled for them. `perfcheck shaders`: stand where you wake up, then at a few kinds of place
## (and in the first dungeon), turning a full circle at each. Goal: 0 draw/special looks after loading.
const SHADER_TOUR := ["start", "great_hall", "ruin", "geode", "shrine", "camp", "hollow", "dungeon"]


func _pipes() -> Vector4i:
	return Vector4i(int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)))


func _shader_tour() -> void:
	var dwarf: Dwarf = _main.dwarf
	var at_ready := _pipes()
	print("\n===== SHADER TOUR =====")
	print("  made while loading: %d mesh, %d surface, %d draw, %d special (ready %.1f s after start)" % [
		at_ready.x, at_ready.y, at_ready.z, at_ready.w, Time.get_ticks_msec() / 1000.0])
	dwarf.set_physics_process(false)  # stand still where we're put (a fall would send the dwarf home)
	var total := Vector4i.ZERO
	var stalls := 0
	for place in SHADER_TOUR:
		if place == "dungeon":
			if _main.world.maker.dungeons.is_empty():
				continue
			dwarf.global_position = dungeon_room_spot(_main.world.maker.dungeons[0])
		elif place != "start":
			var spots: Array = _main.world.maker.pois_of(place)
			if spots.is_empty():
				continue
			dwarf.global_position = hall_spot(place)
		var p0 := _pipes()
		var n_stall := 0
		var worst := 0.0
		var last := Time.get_ticks_usec()
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 10000:  # 10 s: the rock loads, then one full turn
			await get_tree().process_frame
			dwarf._yaw += TAU / 400.0
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			last = now
			worst = maxf(worst, ms)
			if ms > 50.0:
				n_stall += 1
		var d := _pipes() - p0
		total += d
		stalls += n_stall
		print("  %-11s new looks: %3d mesh %3d surface %3d draw %3d special · frames over 50 ms: %2d (worst %4.0f ms)" % [
			place, d.x, d.y, d.z, d.w, n_stall, worst])
	print("  ALL AFTER LOADING: %d mesh, %d surface, %d draw, %d special · frames over 50 ms: %d" % [
		total.x, total.y, total.z, total.w, stalls])
	print("======================================")


## F417 (Nov 20): the owner's play log showed 10-19 FPS for the first ~1.5 min after loading, the graphics card taking
## 55-72 ms a frame, then a steady 60 in the same place. `perfcheck warm [nofog]`: stand where you wake up, look slowly
## all the way round (like the owner did), and print the graphics card's time every 2 s for 2 minutes (frame cap on, like
## a real game). `nofog` keeps the volumetric fog off from the start.
func _warmup(nofog: bool) -> void:
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var dwarf: Dwarf = _main.dwarf
	var env: Environment = (_main.get_node("Ambience") as Ambience).env
	if nofog:
		env.volumetric_fog_enabled = false
	print("\n===== WARM-UP CHECK (fog %s) at %s =====" % ["off" if nofog else "on", dwarf.global_position.round()])
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 120000:
		var frames := 0
		var gpu := 0.0
		var worst := 0.0
		var s0 := Time.get_ticks_usec()
		while Time.get_ticks_usec() - s0 < 2000000:
			await get_tree().process_frame
			dwarf._yaw += 0.0035  # one slow turn about every 30 s
			var g := RenderingServer.viewport_get_measured_render_time_gpu(vp)
			gpu += g
			worst = maxf(worst, g)
			frames += 1
		var secs := (Time.get_ticks_usec() - s0) / 1000000.0
		print("  %5.0f s  %3.0f fps  graphics card %5.1f ms (worst %5.1f)  draws %4.0f" % [(Time.get_ticks_msec() - t0) / 1000.0,
			frames / secs, gpu / frames, worst, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	print("======================================")


## F417/F266 (Nov 20): play logs show single physics steps of 0.3-1.4 s (Godot's physics number is the worst step of
## the last second). `perfcheck hitch`: walk the dwarf around for 90 s and split every step into game code
## (_physics_process scripts, timed between a first and a last script) and the engine (everything else in the step).
var _ph_start := 0
var _ph_end := 0
var _ph_scripts := 0.0
var _ph_last_proc := 0
var _ph_t0 := 0
var _new_bodies := 0
var _new_shapes := 0
var _new_faces := 0
var _new_nodes := 0


class _Stamp extends Node:
	var cb: Callable
	var pcb: Callable
	func _physics_process(_d: float) -> void:
		if cb.is_valid():
			cb.call()
	func _process(_d: float) -> void:
		if pcb.is_valid():
			pcb.call()


var _pr_start := 0
var _pr_ms := 0.0
var _pr_end := 0     ## F417: when the last frame's game code ended
var _draw_t := [0, 0]  ## F417: when the last frame's drawing started and ended (main thread)
## F417 (Dec 2): which tween is slow. The robot steps every tween itself (paused, custom_step) and times each one;
## each tween is tagged with the part of the game it first showed up after.
var _tw_born := {}  ## tween id -> [where, msec born]
var _tw_mine := {}  ## tween id -> Tween (paused by the robot, stepped by hand)
var _tw_ms := 0.0
var _tw_named := 0  ## slow tweens looked into (each costs a big node scan)
var _tw_recent: Array[String] = []  ## the last few nodes added (to name a new tween's owner)


func _tw_scan(where: String) -> void:
	for tw: Tween in get_tree().get_processed_tweens():
		var id := tw.get_instance_id()
		if not _tw_born.has(id):
			_tw_born[id] = [where + " · nodes added just before: " + ", ".join(_tw_recent), Time.get_ticks_msec()]


func _tw_step_all() -> void:
	var dt := get_process_delta_time()
	var t_all := Time.get_ticks_usec()
	for tw: Tween in get_tree().get_processed_tweens():
		var id := tw.get_instance_id()
		if not _tw_mine.has(id):
			if not tw.is_valid() or not tw.is_running():
				continue  # (paused by the game itself: leave it)
			tw.pause()
			_tw_mine[id] = tw
	for id in _tw_mine.keys():
		var tw: Tween = _tw_mine[id]
		if not is_instance_valid(tw) or not tw.is_valid():
			_tw_mine.erase(id)
			_tw_born.erase(id)
			continue
		var t0 := Time.get_ticks_usec()
		var age := tw.get_total_elapsed_time()
		var n0 := _new_nodes
		var o0 := [Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
			Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.MEMORY_STATIC)]
		var more := tw.custom_step(dt)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		if ms > 15.0:
			var b: Array = _tw_born.get(id, ["?", 0])
			print("        SLOW TWEEN %.0f ms · made %s, %.1f s ago · it had run %.2f s · %s · while stepping it added %d nodes, last: %s" % [
				ms, b[0], (Time.get_ticks_msec() - int(b[1])) / 1000.0, age, "goes on" if more else "finished",
				_new_nodes - n0, ", ".join(_tw_recent) if _new_nodes > n0 else "-"])
			print("          and made %+d objects, %+d resources, %+d loose nodes, %+.1f MB" % [
				Performance.get_monitor(Performance.OBJECT_COUNT) - o0[0], Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT) - o0[1],
				Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) - o0[2], (Performance.get_monitor(Performance.MEMORY_STATIC) - o0[3]) / 1048576.0])
			var p0 := Time.get_ticks_usec()
			AudioServer.lock()
			AudioServer.unlock()
			var p1 := Time.get_ticks_usec()
			var w3 := (_main as Node3D).get_world_3d() if _main is Node3D else get_viewport().find_world_3d()
			var q := PhysicsRayQueryParameters3D.create(Vector3(0, 500, 0), Vector3(0, 499, 0))
			w3.direct_space_state.intersect_ray(q)
			var p2 := Time.get_ticks_usec()
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			var p3 := Time.get_ticks_usec()
			print("          right after: sound lock %.1f ms · physics ray %.1f ms · drawing call %.1f ms" % [
				(p1 - p0) / 1000.0, (p2 - p1) / 1000.0, (p3 - p2) / 1000.0])
			if more and _tw_named < 6:  # which nodes does it move? step it a hair more and look what changed
				_tw_named += 1
				var all := _main.find_children("*", "Node3D", true, false)
				var before := {}
				for n: Node3D in all:
					before[n] = n.transform
				var t1 := Time.get_ticks_usec()
				more = tw.custom_step(0.002)
				var ms2 := (Time.get_ticks_usec() - t1) / 1000.0
				var moved: Array[String] = []
				for n: Node3D in all:
					if is_instance_valid(n) and n.transform != before[n]:
						moved.append("%s(%s, %d children)" % [String(n.get_path()).trim_prefix(String(_main.get_path()) + "/").right(80),
							n.get_class(), n.get_child_count()])
				print("          a second tiny step took %.0f ms and moved %d nodes: %s" % [ms2, moved.size(), ", ".join(moved.slice(0, 3))])
		if not more:
			_tw_mine.erase(id)
			_tw_born.erase(id)
	_tw_ms = (Time.get_ticks_usec() - t_all) / 1000.0


var _defer_t := [0, 0, 0, 0]  ## (then timers done, tweens done) F417: when the end-of-frame calls queued by game code (and the ones they queued) were done


var _gone := 0  ## F417: nodes freed this frame
var _read_done: Array[String] = []  ## F417: model files a helper thread finished reading since last frame
var _read_seen := {}
var _gone_where := {}
var _new_where := {}  ## F417: new nodes this frame, by the first two names of their path under main


func _hitch_start() -> void:
	var first := _Stamp.new()
	first.process_physics_priority = -1000000
	first.cb = func() -> void:
		_tw_scan("physics start (or end-of-frame/timers)")
		_ph_start = Time.get_ticks_usec()
	var last := _Stamp.new()
	last.process_physics_priority = 1000000
	last.cb = func() -> void:
		_ph_end = Time.get_ticks_usec()
		_ph_scripts = (_ph_end - _ph_start) / 1000.0
		_tw_scan("physics scripts")
	var pfirst := _Stamp.new()
	pfirst.process_priority = -1000000
	pfirst.pcb = func() -> void:
		_tw_scan("physics engine / signals")
		_pr_start = Time.get_ticks_usec()
	var plast := _Stamp.new()
	plast.process_priority = 1000000
	plast.pcb = func() -> void:
		_pr_end = Time.get_ticks_usec()
		_pr_ms = (_pr_end - _pr_start) / 1000.0
		# F417: end-of-frame ("deferred") calls run right after this; mark when they are done (2 rounds deep)
		(func() -> void:
			_defer_t[0] = Time.get_ticks_usec()
			(func() -> void: _defer_t[1] = Time.get_ticks_usec()).call_deferred()).call_deferred()
		# then Godot runs the "wait x seconds" timers, then the tweens: mark when ours (made last) runs
		get_tree().create_timer(0.0).timeout.connect(func() -> void: _defer_t[2] = Time.get_ticks_usec())
		_tw_scan("end of game code")
		_tw_step_all()
		_defer_t[3] = Time.get_ticks_usec()
	# F417 (Dec 2): pauses with no slow script: the engine's own work after the game code (jobs handed back from
	# helper threads, freeing) and the drawing.
	RenderingServer.frame_pre_draw.connect(func() -> void: _draw_t[0] = Time.get_ticks_usec())
	RenderingServer.frame_post_draw.connect(func() -> void: _draw_t[1] = Time.get_ticks_usec())
	add_child(first)
	add_child(last)
	add_child(pfirst)
	add_child(plast)
	get_tree().node_removed.connect(func(n: Node) -> void:
		_gone += 1
		if not n.is_inside_tree() or not _main.is_inside_tree():
			return
		var gw := String(n.get_path()).trim_prefix(String(_main.get_path()) + "/").get_slice("/", 0)
		_gone_where[gw] = _gone_where.get(gw, 0) + 1)
	get_tree().node_added.connect(func(n: Node) -> void:
		_tw_recent.append("%s(%s)" % [String(n.get_path()).trim_prefix(String(_main.get_path()) + "/").right(70), n.get_class()])
		if _tw_recent.size() > 3:
			_tw_recent.remove_at(0)
		_new_nodes += 1
		var where := String(n.get_path()).trim_prefix(String(_main.get_path()) + "/").get_slice("/", 0)
		where += "/" + String(n.get_path()).trim_prefix(String(_main.get_path()) + "/").get_slice("/", 1)
		_new_where[where] = _new_where.get(where, 0) + 1
		if n is CollisionObject3D:
			_new_bodies += 1
		elif n is CollisionShape3D:
			_new_shapes += 1
			var sh := (n as CollisionShape3D).shape
			if sh is ConcavePolygonShape3D:
				_new_faces += (sh as ConcavePolygonShape3D).get_faces().size() / 3)
	_ph_t0 = Time.get_ticks_msec()
	_ph_last_proc = Time.get_ticks_usec()
	_hitch_loop()


func _hitch_loop() -> void:
	var previous_pipes := LookWarmup.pipes()
	while true:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var frame := (now - _ph_last_proc) / 1000.0
		var new_pipes := LookWarmup.pipes()
		_ph_last_proc = now
		var engine_after := (now - _ph_end) / 1000.0 if _ph_end > 0 else 0.0  # physics engine step after the scripts
		for path: String in Look._loading.keys():  # (F417: which background model reads finished)
			if not _read_seen.has(path) and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
				_read_seen[path] = true
				_read_done.append(path.get_file().get_basename())
		if frame > 100.0:
			print("  HITCH pipelines mesh/surface/draw/special ", new_pipes - previous_pipes,
				" recent nodes ", _tw_recent if _new_nodes > 0 else [])
			print("  HITCH %6.1f s  frame %6.0f ms · process scripts (last frame) %6.1f ms · physics scripts %6.1f ms · engine after scripts %6.1f ms · new: %d nodes, %d bodies, %d shapes, %d mesh faces · doing %s" % [
				(Time.get_ticks_msec() - _ph_t0) / 1000.0, frame, _pr_ms, _ph_scripts, engine_after,
				_new_nodes, _new_bodies, _new_shapes, _new_faces, FreezeWatch.doing])
			if _pr_end > 0 and _draw_t[1] >= _draw_t[0] and _draw_t[0] >= _pr_end:
				var gk := _gone_where.keys()
				gk.sort_custom(func(a, b): return _gone_where[a] > _gone_where[b])
				print("        after game code %.0f ms (handed-back jobs, freeing) · drawing %.0f ms · freed %d nodes: %s · models read: %d %s · still reading %d" % [
					(_draw_t[0] - _pr_end) / 1000.0, (_draw_t[1] - _draw_t[0]) / 1000.0, _gone,
					", ".join(gk.slice(0, 4).map(func(k): return "%s %d" % [k, _gone_where[k]])),
					_read_done.size(), ", ".join(_read_done.slice(0, 6)), Look._loading.size()])
				if _defer_t[2] >= _defer_t[1] and _draw_t[0] >= _defer_t[2]:
					print("        timers (create_timer waits) %.0f ms · then until drawing %.0f ms · tweens (stepped by the robot in game code) %.0f ms" % [
						(_defer_t[2] - _defer_t[1]) / 1000.0, (_draw_t[0] - _defer_t[2]) / 1000.0, _tw_ms])
				if _defer_t[1] >= _defer_t[0] and _defer_t[0] >= _pr_end and _draw_t[0] >= _defer_t[1]:
					print("        end-of-frame calls %.0f ms (+ the ones they queued %.0f ms) · then until drawing %.0f ms · clutter dig check %.0f ms (%d balls)" % [
						(_defer_t[0] - _pr_end) / 1000.0, (_defer_t[1] - _defer_t[0]) / 1000.0, (_draw_t[0] - _defer_t[1]) / 1000.0,
						Clutter.last_hide_ms, Clutter.last_hide_balls])
				var vt: Dictionary = VoxelEngine.get_stats().tasks
				var ts: Dictionary = _main.world.terrain.get_statistics() if _main.world and _main.world.terrain else {}
				print("        rock engine: tasks %s · terrain %s" % [vt, ts])
		if _new_nodes > 20 or (frame > 500.0 and _new_nodes > 0):  # F417: which part of the world made the new things
				var w := _new_where.keys()
				w.sort_custom(func(a, b): return _new_where[a] > _new_where[b])
				print("        new things in: ", ", ".join(w.slice(0, 4).map(func(k): return "%s %d" % [k, _new_where[k]])))
		previous_pipes = new_pipes
		_new_where.clear()
		_gone_where.clear()
		Clutter.last_hide_ms = 0.0
		Clutter.last_hide_balls = 0
		_read_done.clear()
		_gone = 0
		_new_nodes = 0
		_new_bodies = 0
		_new_shapes = 0
		_new_faces = 0


## Which part of the world is slow in _process: a timer stamp before every child of main (and of their children
## that hold many nodes). Same priority (0) runs in tree order, so the gap between two stamps = that part's cost.
var _split_names: Array[String] = []
var _split_min := 40.0  ## print a frame's split when its game code takes this long (`why`: 12 ms)
var _split_t: PackedInt64Array = []


func _split_process() -> void:
	var targets: Array[Node] = []
	for c in _main.get_children():
		targets.append(c)
		for g in c.get_children():
			if g.get_child_count() > 0 or g.is_processing():
				targets.append(g)
				if g is Dwarf:
					for child in g.get_children():
						if child.is_processing() or child.get_child_count() > 0:
							targets.append(child)
	_split_t.resize(targets.size() + 1)
	var i := 0
	for n in targets:
		var st := _Stamp.new()
		var k := i
		st.pcb = func() -> void:
			_split_t[k] = Time.get_ticks_usec()
			_tw_scan("before " + _split_names[k])
		n.get_parent().add_child(st)
		n.get_parent().move_child(st, n.get_index())
		_split_names.append(String(n.get_path()).trim_prefix(String(_main.get_path())))
		i += 1
	var endst := _Stamp.new()
	endst.process_priority = 999999
	endst.pcb = func() -> void:
		_split_t[i] = Time.get_ticks_usec()
		var costs := []
		for j in _split_names.size():
			if _split_t[j] > 0 and _split_t[j + 1] >= _split_t[j]:
				costs.append([(_split_t[j + 1] - _split_t[j]) / 1000.0, _split_names[j]])
		costs.sort_custom(func(a, b): return a[0] > b[0])
		var tot := 0.0
		for c in costs:
			tot += c[0]
		if tot > _split_min:
			var top := ""
			for c in costs.slice(0, 4):
				top += "%s %.0f ms, " % [c[1], c[0]]
			print("    process split (%.0f ms): %s" % [tot, top])
	add_child(endst)


## F337 (Nov 28): the lantern's shadow three ways, in turn twice (so another program's load shows up as a mismatch),
## with a screenshot of each in user://perf_lantern_<mode>.png to compare the look.
func _lantern_modes(dwarf: Dwarf) -> void:
	var lights := dwarf.find_children("*", "OmniLight3D", true, false)
	var lamp: OmniLight3D = null
	for l: OmniLight3D in lights:
		if l.shadow_enabled:
			lamp = l
	if lamp == null:
		print("  no shadowed lantern light found")
		return
	for round_i in 2:
		for mode in ["cube", "paraboloid", "off"]:
			lamp.shadow_enabled = mode != "off"
			lamp.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID if mode == "paraboloid" else OmniLight3D.SHADOW_CUBE
			var r := await _measure(3.0)
			_line("lantern shadow: %s" % mode, r)
			if round_i == 0:
				get_viewport().get_texture().get_image().save_png("user://perf_lantern_%s.png" % mode)
	lamp.shadow_enabled = true
	lamp.omni_shadow_mode = OmniLight3D.SHADOW_CUBE


## F417 (Dec 3): `tris`: every model in front of the camera (within 80 m), its triangles added up by model, biggest first;
## also the lights by kind. (Full-detail triangles: the card may draw fewer far away. The rock is not counted.)
func _tri_census() -> void:
	var cam := get_viewport().get_camera_3d()
	var per_mesh := {}  # Mesh -> triangles
	var sums := {}  # name -> [triangles, copies, nearest m, far-fade m]
	var lights := {}
	var stack: Array[Node] = [_main]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if n is Light3D and (n as Light3D).is_visible_in_tree():
			var lt := n as Light3D
			var lk := "%s %s fade %s" % [lt.get_class(), "shadow" if lt.shadow_enabled else "no-shadow", "on" if lt.distance_fade_enabled else "off"]
			lights[lk] = int(lights.get(lk, 0)) + 1
		if not (n is GeometryInstance3D) or not (n as Node3D).is_visible_in_tree():
			continue
		var g := n as GeometryInstance3D
		var mesh: Mesh = null
		var copies := 1
		var where: Array[Vector3] = []
		if g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
			where.append(g.global_position)
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh:
			var mm := (g as MultiMeshInstance3D).multimesh
			mesh = mm.mesh
			copies = 0
			for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
				var p: Vector3 = g.global_transform * mm.get_instance_transform(i).origin
				if p.distance_to(cam.global_position) < 80.0 and cam.is_position_in_frustum(p):
					copies += 1
					where.append(p)
		if mesh == null:
			continue
		if g is MeshInstance3D:
			var c := g.global_transform * mesh.get_aabb().get_center()
			if c.distance_to(cam.global_position) > 80.0 or not cam.is_position_in_frustum(c):
				continue
		if copies == 0:
			continue
		if not per_mesh.has(mesh):
			per_mesh[mesh] = mesh.get_faces().size() / 3
		var key := mesh.resource_path.get_file() if mesh.resource_path != "" else String(g.get_meta("model", n.name))
		if "::" in mesh.resource_path:
			key = mesh.resource_path.get_slice("::", 0).get_file() + ":" + String(mesh.resource_name)
		var s: Array = sums.get(key, [0, 0, 9999.0, g.visibility_range_end])
		s[0] += int(per_mesh[mesh]) * copies
		s[1] += copies
		for p in where:
			s[2] = minf(s[2], p.distance_to(cam.global_position))
		sums[key] = s
	var keys := sums.keys()
	keys.sort_custom(func(a, b): return sums[a][0] > sums[b][0])
	var total := 0
	for k in keys:
		total += int(sums[k][0])
	print("  models in view: %d kinds, %dk triangles (full detail)" % [keys.size(), total / 1000])
	for k in keys.slice(0, 25):
		var s: Array = sums[k]
		print("    %6dk  x%-4d  nearest %4.0f m  fade-out %s  %s" % [int(s[0]) / 1000, s[1], s[2], ("%.0f m" % s[3]) if s[3] > 0.0 else "never", k])
	print("  lights: %s" % str(lights))


## F337 (Nov 28): `split`: the AVERAGE cost per frame of each part of the world, for game code (_process) and for
## physics scripts (_physics_process), over `seconds`. Same stamps as _split_process, but summed, not only spikes.
func _split_avg(seconds: float) -> void:
	var targets: Array[Node] = []
	for c in _main.get_children():
		targets.append(c)
		for g in c.get_children():
			if g.get_child_count() > 0 or g.is_processing() or g.is_physics_processing():
				targets.append(g)
	var names: Array[String] = []
	var n := targets.size()
	var tp := []  # plain Arrays: the little timer functions below share them (packed arrays would be copied)
	var tq := []
	var sum_p := []
	var sum_q := []
	for a in [tp, tq]:
		a.resize(n + 1)
		a.fill(0)
	for a in [sum_p, sum_q]:
		a.resize(n)
		a.fill(0.0)
	var stamps: Array[Node] = []
	for i in n:
		var t := targets[i]
		var st := _Stamp.new()
		st.pcb = func() -> void: tp[i] = Time.get_ticks_usec()
		st.cb = func() -> void: tq[i] = Time.get_ticks_usec()
		t.get_parent().add_child(st)
		t.get_parent().move_child(st, t.get_index())
		stamps.append(st)
		names.append(String(t.get_path()).trim_prefix(String(_main.get_path())))
	var counts := [0, 0]
	var endst := _Stamp.new()
	endst.process_priority = 999999
	endst.process_physics_priority = 999999
	endst.pcb = func() -> void:
		tp[n] = Time.get_ticks_usec()
		for j in n:
			if tp[j] > 0 and tp[j + 1] >= tp[j]:
				sum_p[j] += (tp[j + 1] - tp[j]) / 1000.0
		counts[0] += 1
	endst.cb = func() -> void:
		tq[n] = Time.get_ticks_usec()
		for j in n:
			if tq[j] > 0 and tq[j + 1] >= tq[j]:
				sum_q[j] += (tq[j + 1] - tq[j]) / 1000.0
		counts[1] += 1
	_main.add_child(endst)
	stamps.append(endst)
	await _wait(seconds)
	for s in stamps:
		s.queue_free()
	for pair in [["game code (_process), ms per frame", sum_p, counts[0]], ["physics scripts, ms per physics step", sum_q, counts[1]]]:
		var sums: Array = pair[1]
		var cnt: int = maxi(1, pair[2])
		var rows := []
		var tot := 0.0
		for j in n:
			rows.append([sums[j] / cnt, names[j]])
			tot += sums[j] / cnt
		rows.sort_custom(func(a, b): return a[0] > b[0])
		print("  %s: total %.2f" % [pair[0], tot])
		for r in rows.slice(0, 14):
			if r[0] >= 0.05:
				print("    %6.2f  %s" % r)


## F1102 (Dec 2: "the game freezes for a couple of seconds every time you go into another room"): in a dungeon test
## world, step into each room of the dungeon in turn (map order), stand 5 s turning slowly, and print every frame over
## 100 ms (the hitch loop) with the room it happened in. `perfcheck rooms layout=1024` (Hammerfall).
## F1320 (Dec 11): zone 1 in one run: the start cave, the first room of every dungeon, then the Iron King's fight.
## Each stop: how long until the rock round you is built and the slowest frame while it builds (what arriving feels
## like), then 4 s measured with no frame cap. `perfcheck zone withmonsters seed=42` (`only=<id part>`: those dungeons).
func _zone_tour() -> void:
	var dwarf: Dwarf = _main.dwarf
	var auth = _main.authority
	var ps = auth.get_player(auth.local_peer_id())
	ps.vitals.god = true  # the fights mustn't end the run
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5)
	var rows := []
	print("ZONE ready to play %.1f s after the program started" % (Time.get_ticks_msec() / 1000.0))
	print("ZONE loading steps (0.3 s or more): ", ", ".join(FreezeWatch.steps.map(func(s): return "%s %.1f s" % s)))
	await _wait(3.0)
	rows.append(["start cave", 0.0, 0.0, await _measure(4.0)])
	for d: Dictionary in _main.world.maker.dungeons:
		if only != "" and not only in String(d.id):
			continue
		var arr := await _zone_arrive(dwarf, dungeon_room_spot(d))
		rows.append([String(d.id), arr.x, arr.y, await _measure(4.0)])
		print("ZONE %s done" % d.id)
	var cinder: Dictionary = {}
	for d: Dictionary in _main.world.maker.dungeons:
		if "cinder" in String(d.id):
			cinder = d
	if not cinder.is_empty() and (only == "" or "cinder" in only or "king" in only):
		# (the Throne Hall spot from cindercheck: 13 m from his throne he sits; at 9 m he rises and comes for you)
		var arr := await _zone_arrive(dwarf, DungeonMap.to_world(cinder, Vector3(83.0, 20.3, 73.0)))
		rows.append(["Iron King seated", arr.x, arr.y, await _measure(3.0)])
		dwarf.global_position = DungeonMap.to_world(cinder, Vector3(83.0, 20.3, 79.0))
		await _wait(IronKingRig.STAND + IronKingRig.DOWN + 1.0)  # he rises and walks down the steps
		var king := false
		for m in auth.monsters.monsters.values():
			king = king or (is_instance_valid(m) and m.get("kind") == "iron_king")
		rows.append(["Iron King fight" + ("" if king else " (KING NOT FOUND)"), 0.0, 0.0, await _measure(8.0)])
	print("\n===== ZONE 1 SPEED (no frame cap) =====")
	print("  %-26s %7s %9s %6s %7s %8s %6s %6s" % ["place", "build s", "arrive ms", "fps", "1% low", "worst ms", "gpu ms", "draws"])
	for r in rows:
		var m: Dictionary = r[3]
		print("  %-26s %7.1f %9.0f %6.0f %7.0f %8.0f %6.1f %6.0f" % [r[0], r[1], r[2], m.fps, m.low1, m.worst, m.gpu, m.draws])
	print("======================================")


## Jump the dwarf to `to` facing on; wait until the rock 8 m round him is built (max 20 s) and 3 s more.
## Gives (seconds until built, slowest frame in ms while arriving).
func _zone_arrive(dwarf: Dwarf, to: Vector3) -> Vector2:
	dwarf.set_physics_process(false)  # pinned: the floor may not be solid yet
	dwarf.global_position = to
	dwarf.velocity = Vector3.ZERO
	var t0 := Time.get_ticks_msec()
	var last := Time.get_ticks_usec()
	var worst := 0.0
	var built := -1.0
	var pipes := LookWarmup.pipes()
	var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	while Time.get_ticks_msec() - t0 < 20000:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var ms := (now - last) / 1000.0
		worst = maxf(worst, ms)
		last = now
		var p2 := LookWarmup.pipes()
		var n2 := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		if ms > 150.0:  # (Dec 12: what a slow arriving frame was doing)
			print("ARRIVE SLOW %.0f ms at %.1f s: game code %.0f ms, physics %.0f ms, new looks %s, nodes %+d, draws %d" % [
				ms, (Time.get_ticks_msec() - t0) / 1000.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, p2 - pipes, n2 - nodes,
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		pipes = p2
		nodes = n2
		if built < 0.0 and _main.world.terrain.is_area_meshed(AABB(to - Vector3.ONE * 8, Vector3.ONE * 16)):
			built = (Time.get_ticks_msec() - t0) / 1000.0
		if built >= 0.0 and Time.get_ticks_msec() - t0 > built * 1000.0 + 3000.0:
			break
	dwarf.set_physics_process(true)
	return Vector2(built if built >= 0.0 else 20.0, worst)

## Add roomfilter=tool_door,toolroom to repeat selected spaces instead of the entire dungeon.
func _room_tour() -> void:
	var dwarf: Dwarf = _main.dwarf
	var dungeons: Array = _main.world.maker.dungeons
	if dungeons.is_empty():
		print("ROOM TOUR: no dungeon in this world")
		return
	var d: Dictionary = dungeons[0]
	await _wait(3.0)
	var selected := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("roomfilter="):
			selected = arg.trim_prefix("roomfilter=").split(",", false)
	var spaces: Array = d.map.spaces.filter(func(s: Array) -> bool: return selected.is_empty() or String(s[0]) in selected)
	print("\n===== ROOM TOUR %s (%d spaces) =====" % [d.id, spaces.size()])
	var rounds := 2 if OS.get_cmdline_user_args().has("twice") else 1
	var start_yaw := dwarf._yaw
	for r in rounds:
		for s in spaces:
			var pipes_before := LookWarmup.pipes()
			var frames := PackedFloat32Array()
			var over_budget := 0
			var worst_ms := 0.0
			var last_frame := Time.get_ticks_usec()
			var local := Vector3((float(s[1]) + float(s[3])) * 0.5, float(s[5]) + 1.0, (float(s[2]) + float(s[4])) * 0.5)
			dwarf.global_position = DungeonMap.to_world(d, local)
			dwarf.velocity = Vector3.ZERO
			dwarf._yaw = start_yaw
			FreezeWatch.doing = "room %s" % s[0]
			print("  %6.1f s  -> room %s" % [(Time.get_ticks_msec() - _ph_t0) / 1000.0, s[0]])
			var t0 := Time.get_ticks_msec()
			while Time.get_ticks_msec() - t0 < 5000:
				await get_tree().process_frame
				var now := Time.get_ticks_usec()
				var elapsed := now - last_frame
				frames.append(elapsed * 0.001)
				if elapsed * 60 > 1000000:
					over_budget += 1
				worst_ms = maxf(worst_ms, elapsed * 0.001)
				last_frame = now
				dwarf._yaw = start_yaw + (Time.get_ticks_msec() - t0) * 0.0006
			print("ROOM RESULT %s pass %d worst %.1f ms, new looks %s" % [s[0], r + 1, worst_ms, LookWarmup.pipes() - pipes_before])
			var stats := frame_stats(frames)
			print("ROOM FPS %s pass %d average %.1f low1 %.1f median %.2f ms over-budget %d/%d" % [
				s[0], r + 1, frames.size() * 1000.0 / (Time.get_ticks_msec() - t0),
				stats.low1, stats.median, over_budget, frames.size()])
	print("======================================")


## F1139 (owner, Dec 4: "the game freezes 5-15 s when you get close to a dungeon"): fly (dev fly, through rock)
## from 160 m away straight at each dungeon's way in at flying speed, then circle it, timing every frame (HITCH lines
## over 100 ms). `perfcheck approach` (all dungeons) or `approach=cinder` (the ones with that in their id).
var approach_worst := 0.0  ## the slowest frame (ms) seen while approaching (the automatic check reads it)
func _approach_tour() -> void:
	var dwarf: Dwarf = _main.dwarf
	var want := ""
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("approach="):
			want = str(a).substr(9)
	dwarf.set_dev_fly(true)
	await _wait(3.0)
	_split_process()
	print("
===== APPROACH TOUR =====")
	for d: Dictionary in _main.world.maker.dungeons:
		if want != "" and not want in String(d.id):
			continue
		var goal: Vector3 = d.mouth
		var dir := Vector3(1, 0, 0.4).normalized()
		var start := goal + dir * 160.0 + Vector3.UP * 4.0
		dwarf.global_position = start
		dwarf.velocity = Vector3.ZERO
		FreezeWatch.doing = "waiting far from %s" % d.id
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 8000:  # (the far spot's rock loads first)
			await get_tree().physics_frame
			dwarf.global_position = start
		print("  %6.1f s  -> flying at %s from %s" % [(Time.get_ticks_msec() - _ph_t0) / 1000.0, d.id, start.round()])
		FreezeWatch.doing = "flying at %s" % d.id
		var last := Time.get_ticks_usec()
		var pos := start
		while pos.distance_to(goal) > 2.0:
			await get_tree().physics_frame
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			last = now
			approach_worst = maxf(approach_worst, ms)
			pos = pos.move_toward(goal, Dwarf.FLY_FAST * 0.5 * minf(ms, 50.0) / 1000.0)  # (22 m/s, like a quick flier)
			dwarf.global_position = pos
			dwarf._yaw = atan2(-(goal - pos).x, -(goal - pos).z)
			dwarf.velocity = Vector3.ZERO
		FreezeWatch.doing = "circling %s" % d.id
		t0 = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 6000:
			await get_tree().physics_frame
			var now := Time.get_ticks_usec()
			approach_worst = maxf(approach_worst, (now - last) / 1000.0)
			last = now
			dwarf._yaw += 0.02
		print("  %6.1f s  at %s, worst frame so far %.0f ms" % [(Time.get_ticks_msec() - _ph_t0) / 1000.0, d.id, approach_worst])
	print("APPROACH worst frame %.0f ms" % approach_worst)
	print("======================================")


## Walk a slow circle for 90 s, then jump 60 m away twice (new cave to load), like exploring.
func _hitch_walk() -> void:
	var dwarf: Dwarf = _main.dwarf
	var home := dwarf.global_position
	print("
===== HITCH WALK from %s =====" % home.round())
	_split_process()
	var t0 := Time.get_ticks_msec()
	var jumps := [30.0, 60.0]
	while Time.get_ticks_msec() - t0 < 90000:
		await get_tree().physics_frame
		var s := (Time.get_ticks_msec() - t0) / 1000.0
		dwarf._yaw = s * 0.2
		if not jumps.is_empty() and s >= jumps[0]:
			jumps.pop_front()
			dwarf.global_position = home + Vector3(60 if jumps.size() == 1 else -60, 0, 0)
			print("  jump at %.0f s to %s" % [s, dwarf.global_position.round()])
		var sws := _main.get_node_or_null("GlowSwarms")
		if sws and int(s) % 10 == 0 and absf(s - roundf(s)) < 0.01:
			print("  %.0f s: swarms finished %d of %d" % [s, sws._todo, sws._swarms.size()])
	print("======================================")


## F417/F266: how long each creature takes to appear (its first time and its second), and the next frame after it
## (first-time drawing of its looks). `perfcheck spawncost`.
func _spawn_cost() -> void:
	var mgr: MonsterManager = _main.get_node("Authority/Monsters")
	var dwarf: Dwarf = _main.dwarf
	await _wait(3.0)
	print("
===== SPAWN COST =====")
	if OS.get_cmdline_user_args().has("preload"):
		var t := Time.get_ticks_usec()
		for f in DirAccess.get_files_at("res://assets/models/creatures"):
			if f.ends_with(".glb"):
				Look.forged("creatures", f.get_basename()).free()
		print("  preloaded every creature look in %.0f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	for kind: String in ["rock_snail", "rock_beetle", "cave_bat"]:
		var d: Dictionary = Monsters.LIST[kind]
		for round in 2:
			var t := Time.get_ticks_usec()
			var mdl := MonsterModel.build(d.shape, d.color, d.size, false, kind, 5, "", -1)
			var t_build := (Time.get_ticks_usec() - t) / 1000.0
			var count := MonsterModel.variant_count(kind)
			t = Time.get_ticks_usec()
			var f := Look.forged("monsters", "%s_v0" % kind) if count > 0 else null
			var t_inst := (Time.get_ticks_usec() - t) / 1000.0
			var meshes: Array = f.find_children("*", "MeshInstance3D", true, false) if f else []
			var tris := 0
			for mi: MeshInstance3D in meshes:
				for i in mi.mesh.get_surface_count():
					tris += mi.mesh.surface_get_array_index_len(i) / 3
			print("  %-12s build %6.1f ms · instantiate only %6.1f ms · %d variants · %d parts · %d triangles" % [kind, t_build, t_inst, count, meshes.size(), tris])
			t = Time.get_ticks_usec()
			add_child(mdl)
			print("      add to tree %6.1f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
			mdl.queue_free()
			if f:
				f.free()
	for kind: String in Monsters.LIST.keys():
		for round in 2:
			var uid := mgr._next_uid
			mgr._next_uid += 1
			var t := Time.get_ticks_usec()
			mgr._ev_spawn(uid, kind, dwarf.global_position + Vector3(0, 0.5, -5.0), false, 99999, "")
			var make := (Time.get_ticks_usec() - t) / 1000.0
			await get_tree().process_frame
			t = Time.get_ticks_usec()
			await get_tree().process_frame
			await get_tree().process_frame
			var draw := (Time.get_ticks_usec() - t) / 1000.0
			print("  %-18s %s  made in %7.1f ms · next 2 frames %7.1f ms" % [kind, "1st" if round == 0 else "2nd", make, draw])
			await _wait(0.5)
			var m: Node = mgr.monsters.get(uid)
			if m:
				mgr.monsters.erase(uid)
				m.queue_free()
			await _wait(0.3)
	print("======================================")


## A monster appears 6 m in front of the dwarf; 30 s of measuring while it fights.
func _fight(dwarf: Dwarf, kind: String) -> void:
	var mgr: MonsterManager = _main.get_node("Authority/Monsters")
	var count := 1
	if "*" in kind:
		count = int(kind.get_slice("*", 1))
		kind = kind.get_slice("*", 0)
	for k in count:
		var uid := mgr._next_uid
		mgr._next_uid += 1
		mgr._ev_spawn(uid, kind, dwarf.global_position + Vector3(k * 1.2, 0.5, -6.0), false, 99999)
	print("  %s appears in front of the dwarf" % kind)
	await _wait(1.0)
	var q := PhysicsShapeQueryParameters3D.new()  # what solid things are near (and how heavy their shapes are)
	var sph := SphereShape3D.new()
	sph.radius = 10.0
	q.shape = sph
	q.transform = Transform3D(Basis(), dwarf.global_position)
	q.collision_mask = 0xFFFFFFFF
	for h in dwarf.get_world_3d().direct_space_state.intersect_shape(q, 64):
		var c: Object = h.collider
		var owner_id: int = (c as CollisionObject3D).shape_find_owner(h.shape) if c is CollisionObject3D else -1
		var sh: Shape3D = (c as CollisionObject3D).shape_owner_get_shape(owner_id, 0) if owner_id >= 0 else null
		var faces := (sh as ConcavePolygonShape3D).get_faces().size() / 3 if sh is ConcavePolygonShape3D else 0
		if sh == null:  # the cave rock: ask the physics server for the chunk's shape
			var srid := PhysicsServer3D.body_get_shape(h.rid, h.shape)
			var data = PhysicsServer3D.shape_get_data(srid)
			if data is Dictionary and data.has("faces"):
				faces = (data.faces as PackedVector3Array).size() / 3
		print("    near: %s  %s  (%s, %d triangles)" % [c.get_class(), (c as Node).get_path() if c is Node else "", sh.get_class() if sh else "?", faces])
	for i in 10:
		if i == 5:
			print("    -- root pillars' solid shapes off --")
			for b: StaticBody3D in _main.get_node("RootPillars").find_children("*", "StaticBody3D", true, false):
				b.collision_layer = 0
		var r := await _measure(2.0)
		var bodies := Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)
		var pairs := Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)
		var timed := "think_us" in mgr  # per-monster timing only when the monster code still records it
		if timed:
			mgr.think_us.clear()
		var steps0 := Engine.get_physics_frames()
		var r2 := await _measure(1.0)
		var steps := maxi(1, Engine.get_physics_frames() - steps0)
		var costs := []
		if timed:
			for k in mgr.think_us:
				costs.append("%s %.2f" % [k, mgr.think_us[k] / 1000.0 / steps])
		costs.append("physics %.2f ms per step" % (r2.phys))
		_line("fight %2d s (%d monsters, %d bodies, %d pairs)" % [(i + 1) * 2, mgr.monsters.size(), bodies, pairs], r, {})
		print("      ms per physics step: ", ", ".join(costs))
		if i == 5 and OS.get_cmdline_user_args().has("looks"):
			await _looks_cost(mgr, dwarf)


## F750: what the creatures' looks (Monster._process: walk, flap, glow, sway) cost per frame, timed directly,
## then the whole frame with every creature's looks off, and with their skeleton players off, each in turn twice
## (another program's load shows up as a mismatch between the two rounds).
func _looks_cost(mgr: MonsterManager, dwarf: Dwarf) -> void:
	var by_kind := {}
	for m: Monster in mgr.monsters.values():
		var t0 := Time.get_ticks_usec()
		for r in 50:
			m._process(1.0 / 60.0)
		var us := (Time.get_ticks_usec() - t0) / 50.0
		var e: Array = by_kind.get(m.kind, [0, 0.0])
		by_kind[m.kind] = [e[0] + 1, e[1] + us]
	var tot := 0.0
	for k in by_kind:
		tot += by_kind[k][1]
		print("      looks: %s x%d, %.0f us each per frame" % [k, by_kind[k][0], by_kind[k][1] / by_kind[k][0]])
	print("      looks: all %d creatures %.2f ms per frame (script part, timed directly)" % [mgr.monsters.size(), tot / 1000.0])
	var aps := []
	for m: Monster in mgr.monsters.values():
		aps.append_array(m.find_children("*", "AnimationMixer", true, false))
	for round in 2:
		for mode in ["all on", "looks off", "skeleton players off (%d)" % aps.size(), "both off"]:
			for m: Monster in mgr.monsters.values():
				m.set_process(not mode.begins_with("looks") and mode != "both off")
			for ap: AnimationMixer in aps:
				ap.active = not mode.begins_with("skeleton") and mode != "both off"
			var r := await _measure(2.0)
			print("        %-28s %.2f ms  median %.2f  game code %.2f  gpu %.2f" % [mode, r.ms, r.median, r.proc, r.gpu])
	for m: Monster in mgr.monsters.values():
		m.set_process(true)
	for ap: AnimationMixer in aps:
		ap.active = true
	for round in 2:  # F750: slowed when unseen (as in the game) vs every creature every frame, in turn twice
		for always in [false, true]:
			Monster.looks_always = always
			await _wait(0.3)
			var slow := 0
			for m: Monster in mgr.monsters.values():
				slow += int(m._looks_every > 1)
			var r := await _measure(3.0)
			print("        %-28s %.2f ms  median %.2f  game code %.2f  gpu %.2f  (%d slowed)" % ["every frame" if always else "slowed when unseen", r.ms, r.median, r.proc, r.gpu, slow])
	Monster.looks_always = false


## Walk and dig for a while with no frame cap, and list the slowest frames (hitches).
func _hitches(dwarf: Dwarf) -> void:
	print("  monitor refresh rate: %.0f Hz" % DisplayServer.screen_get_refresh_rate())
	var times: Array[float] = []
	var t_end := Time.get_ticks_msec() + 8000
	dwarf.bot_move = Vector2(0, -1)
	var dig_t := 0.0
	var dig_ms := []
	var why := OS.get_cmdline_user_args().has("why")  # F337: explain each slow frame
	if why:
		_split_min = 12.0
		_split_process()
	var dug_now := false
	var last := Time.get_ticks_usec()
	while Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
		if why and times[-1] > 33.0:
			print("    SLOW %.0f ms%s · physics (worst this second) %.1f ms · doing %s" % [times[-1], " (dug last frame)" if dug_now else "",
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, FreezeWatch.doing])
		dug_now = false
		dig_t += times[-1]
		if dig_t > 700.0:  # dig in front every 0.7 s (new holes = the cave rebuilding)
			dig_t = 0.0
			dwarf._yaw += 0.6
			var at := dwarf.global_position - dwarf.global_basis.z * 1.5 + Vector3.DOWN * 0.3
			var auth := GameAuthority.instance
			var d0 := Time.get_ticks_usec()
			var r := auth._judge_hit(auth.get_player(1), at, Vector3.UP)
			var d1 := Time.get_ticks_usec()
			auth._tell_feedback(1, r)
			var d2 := Time.get_ticks_usec()
			dig_ms.append([(d1 - d0) / 1000.0, r.get("state", "?"), (d2 - d1) / 1000.0])
			dug_now = true
	dwarf.bot_move = Vector2.ZERO
	print("  each dig: [decide ms, result, show ms]: ", dig_ms.map(func(d): return "%.1f %s %.1f" % [d[0], d[1], d[2]]))
	var root := get_tree().current_scene
	for k in 3:
		var t0 := Time.get_ticks_usec()
		Fx.burst(root, dwarf.global_position, Color(0.5, 0.48, 0.45), 16, 4.0)
		var t1 := Time.get_ticks_usec()
		ChunkSwarm.burst(root, dwarf.global_position, Color(0.5, 0.48, 0.45), dwarf)
		var t2 := Time.get_ticks_usec()
		Sfx.play("dig_rock", dwarf.global_position, 2.0, 0.85)
		var t3 := Time.get_ticks_usec()
		RockShatter.burst(root, dwarf.global_position + Vector3.UP, Vector3.UP, Color(0.5, 0.48, 0.45), Mat.STONE)
		var t4 := Time.get_ticks_usec()
		print("  chips+dust %.2f ms, bits swarm %.2f ms, sound %.2f ms, stones %.2f ms" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0,
			(t3 - t2) / 1000.0, (t4 - t3) / 1000.0])
		await get_tree().process_frame
	times.sort()
	var n := times.size()
	print("  walking + digging, %d frames: median %.1f ms, 99%% %.1f ms, worst %.1f ms, frames over 33 ms: %d" % [
		n, times[n / 2], times[int(n * 0.99)], times[n - 1], times.filter(func(t): return t > 33.0).size()])


## F417 (Dec 2: "13 FPS flying around the world"): stand at each spot from the play log (`spots=x,y,z;x,y,z`), wait
## for the rock to load, then look 4 ways for 2 s each and print graphics card ms, draw calls and triangles.
func _spot_tour(list: String) -> void:
	var dwarf: Dwarf = _main.dwarf
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # (no frame cap: the real speed)
	Engine.max_fps = 0
	print("
===== SPOT TOUR =====")
	for txt in list.split(";"):
		var n := txt.split_floats(",")
		if n.size() < 3:
			continue
		var at := Vector3(n[0], n[1], n[2])
		dwarf.global_position = at
		dwarf.velocity = Vector3.ZERO
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 10000:  # rock and ruins near the spot load
			await get_tree().physics_frame
			dwarf.global_position = at
			dwarf.velocity = Vector3.ZERO
		for k in 4:
			dwarf._yaw = k * PI * 0.5
			var r := await _measure(2.0)
			var tris := Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000.0
			# (Dec 3: + the graphics card's memory and the node count, to see if they grow as you fly round: F417)
			print("  %-18s look %d: %4.0f fps  gpu %5.1f ms  cpu-draw %4.1f  script %4.1f  draws %5.0f  %5.0fk triangles  card mem %4.0f MB (textures %4.0f, buffers %4.0f)  nodes %d" % [
				str(at.round()), k, r.fps, r.gpu, RenderingServer.viewport_get_measured_render_time_cpu(vp), r.proc, r.draws, tris,
				Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
				Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
			dwarf.global_position = at
			dwarf.velocity = Vector3.ZERO
	print("======================================")


## F308: Potato..Ultra one after the other at 1920x1080, same spot and view; prints fps, 1% low and video memory.
func _preset_sweep() -> void:
	get_window().size = Vector2i(1920, 1080)
	await _wait(1.0)
	print("
===== GRAPHICS PRESETS at %s, window %s, %s =====" % [RenderingServer.get_video_adapter_name(), get_window().size, OS.get_processor_name()])
	for p in GraphicsSettings.PRESETS:
		GraphicsSettings.preset = p
		GraphicsSettings.v = (GraphicsSettings.VALUES[p] as Dictionary).duplicate()
		GraphicsSettings.apply()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # (apply() puts the player's frame cap back)
		Engine.max_fps = 0
		await _wait(2.5)  # let lights, grass and the picture size settle
		_line(p, await _measure(5.0))
		print("    video memory used: %.0f MB" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0))
	print("======================================")


## Draw calls averaged over a few frames (the number wobbles a little as the camera's cave bits settle).
func _at_name() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			return a.substr(3).replace(":", "_")
	return "great_hall"


func _draws_now(frames := 6) -> float:
	for i in 3:
		await get_tree().process_frame
	var sum := 0.0
	for i in frames:
		await get_tree().process_frame
		sum += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return sum / frames


## F1320 (Dec 12): `drawwhy`: where a spot's draw calls come from. Hides one group at a time (the lantern's shadow,
## each part of the world, then each dungeon model) and prints how many draw calls each takes away.
func _draw_why(dwarf: Dwarf) -> void:
	var base := await _draws_now()
	get_viewport().get_texture().get_image().save_png("user://perf_drawwhy_%s_%s.png" % [_at_name(), "merged" if MergedLook.on else "nomerge"])
	print("  draw calls with everything: %.0f  (objects %d)" % [base, Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
	var lamp: OmniLight3D = null
	for l in dwarf.find_children("*", "OmniLight3D", true, false):
		if (l as OmniLight3D).shadow_enabled:
			lamp = l
	if lamp:
		lamp.shadow_enabled = false
		print("    %6.0f  the lantern's shadow" % (base - await _draws_now()))
		lamp.shadow_enabled = true
	var groups := []
	for c in _main.get_children():
		if c is Node3D and (c as Node3D).visible:
			groups.append(c)
	var world := _main.get_node_or_null("World")
	if world:
		for c in world.get_children():
			if c is Node3D and (c as Node3D).visible:
				groups.append(c)
	var db: Node = null
	for c in _main.get_children():
		if c is DungeonBuild:
			db = c
	var rows := []
	for g in groups:  # (untyped: a group freed while we wait, such as a passing effect, is skipped)
		if not is_instance_valid(g) or g == world or g == dwarf:
			continue
		var gn := g as Node3D
		var path := String(gn.get_path()).trim_prefix(String(_main.get_path()))
		gn.visible = false
		var cut: float = base - await _draws_now()
		if is_instance_valid(gn):
			gn.visible = true
		rows.append([cut, path])
	dwarf.visible = false
	rows.append([base - await _draws_now(), "/the dwarf"])
	dwarf.visible = true
	if db:
		for c in db.get_children():
			if c is Node3D and c.get_class() == "Node3D":  # (each dungeon's walls and floors)
				c.visible = false
				var cut: float = base - await _draws_now()
				c.visible = true
				if cut > 0.5:
					rows.append([cut, "/DungeonBuild/%s (walls, floors, decor batches)" % c.name])
		var things := 0
		for c in db.get_children():
			if c is StaticBody3D:
				c.visible = false
				things += 1
		rows.append([base - await _draws_now(), "/DungeonBuild things (%d breakable/trap bodies)" % things])
		for c in db.get_children():
			if c is StaticBody3D:
				c.visible = true
	rows.sort_custom(func(a, b): return a[0] > b[0])
	for r in rows:
		if r[0] >= 5.0:
			print("    %6.0f  %s" % r)
	if db == null:
		return
	# Inside the dungeon you stand in: each model's batches (16 m blocks), most draw calls first.
	var here: Node3D = null
	var best := INF
	for c in db.get_children():
		if c is Node3D and c.get_class() == "Node3D":
			for m in c.get_children():
				if m is MultiMeshInstance3D:
					var dd := (m as Node3D).global_position.distance_to(dwarf.global_position)
					var mm := (m as MultiMeshInstance3D).multimesh
					if mm and mm.instance_count > 0:
						dd = (m.global_transform * mm.get_instance_transform(0).origin).distance_to(dwarf.global_position)
					if dd < best:
						best = dd
						here = c
	if here == null:
		return
	var by := {}
	var surf_sum := 0
	for m in here.get_children():
		if m is MultiMeshInstance3D:
			var k := String(m.get_meta("model", "?"))
			if not by.has(k):
				by[k] = []
			by[k].append(m)
			surf_sum += (m as MultiMeshInstance3D).multimesh.mesh.get_surface_count()
	print("  %s: %d models, %d batches, %d surfaces in all (each surface of each batch = 1 draw call per pass)" % [here.name, by.size(), here.get_child_count(), surf_sum])
	var mrows := []
	for k in by:
		for m: Node3D in by[k]:
			m.visible = false
		var cut: float = base - await _draws_now(3)
		for m: Node3D in by[k]:
			m.visible = true
		var mesh: Mesh = (by[k][0] as MultiMeshInstance3D).multimesh.mesh
		var parts := 0
		for m: MultiMeshInstance3D in by[k]:
			if m.multimesh.mesh == mesh:
				parts += 1
		mrows.append([cut, by[k].size(), mesh.get_surface_count(), k])
	mrows.sort_custom(func(a, b): return a[0] > b[0])
	print("    draws  batches surfaces  model")
	for r in mrows.slice(0, 30):
		print("    %5.0f  %5d  %5d  %s" % r)
