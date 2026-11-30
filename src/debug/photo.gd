extends Node
## Steam photographer (Nov 30): rides along with a start robot and shoots store pictures, no HUD, a bit brighter.
## With `ruintest=<key>`: frames the whole ruin (wide, low, the dwarf facing us with the ruin behind him);
## `rebuilt` opens its Rebuilding Chest first, so it stands whole (a finished fortress). Otherwise frames the dwarf.
## `subject=ironking|guards|beetle|snail` puts that in front of him, facing him.
## Run:  godot --audio-driver Dummy --resolution 1920x1080 --path . -- ruintest=pillar_spiral photo claude=steamshots
##       photos=<folder> [tag=spiral] [subject=ironking] [rebuilt] [exposure=1.3] [settle=6]
## (photos=, not shots=: shots= makes the start robots take their own pictures and quit.)

var _main: Node
var _shots := "user://photo"
var _tag := "shot"
var _subject := ""
var _exposure := 1.75
var _settle := 6.0
var _cam: Camera3D
var _fill: OmniLight3D
var _indoor := false
var _fill_at := Vector3.INF  ## (dungeon shots: the fill light between camera and subject)  ## (in a dungeon: no hill check, the floor above would lift the camera through the ceiling)


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("photos="): _shots = a.trim_prefix("photos=")
		elif a.begins_with("tag="): _tag = a.trim_prefix("tag=")
		elif a.begins_with("subject="): _subject = a.trim_prefix("subject=")
		elif a.begins_with("exposure="): _exposure = a.trim_prefix("exposure=").to_float()
		elif a.begins_with("settle="): _settle = a.trim_prefix("settle=").to_float()
	var vp := get_viewport()  # sharp shots (owner, Nov 30: blurry when zoomed): drawn at 2x, smoothed edges
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = 2.0
	vp.msaa_3d = Viewport.MSAA_4X
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	DirAccess.make_dir_recursive_absolute(_shots)
	_run.call_deferred()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 400.0:
		await _wait(0.5)
		waited += 0.5
	var auth: GameAuthority = _main.authority
	var rec := {}
	if _main.ruin_test != "":
		for i in 240:  # (the ruin and its chest appear a little after "ready")
			for k in auth.world_state.get("ruins", {}):
				if not auth.storage.get_box(int(k)).is_empty():
					rec = auth.world_state.ruins[k]
					rec["box"] = int(k)
			if not rec.is_empty():
				break
			await _wait(0.5)
	await _wait(_settle)
	if not rec.is_empty() and OS.get_cmdline_user_args().has("rebuilt"):
		_main.hud.open_box(rec.box)
		for i in 600:  # (the Builder takes a moment to start)
			if not auth.builder.sites.is_empty():
				break
			await get_tree().process_frame
		for i in 120:  # (up to a minute)
			if auth.builder.sites.is_empty():
				break
			await _wait(0.5)
		_main.hud.box_panel.visible = false
		_main.hud._bag_panel.visible = false
		await _wait(3.0)
	_set_up()
	if rec.is_empty() and _main.dungeon_test and not _main.world.maker.dungeons.is_empty():
		await _in_dungeon(_main.world.maker.dungeons[0])
	elif rec.is_empty():
		await _around_dwarf()
	else:
		await _around_ruin(rec)
	print("PHOTO done: ", _shots)
	get_tree().quit()


func _set_up() -> void:
	var dwarf: Dwarf = _main.dwarf
	dwarf.velocity = Vector3.ZERO  # (physics stays on so he stands on the floor; nobody steers him)
	_main.hud.visible = false
	var badge := get_node_or_null("/root/ClaudeTestBadge") as CanvasLayer
	if badge:
		badge.visible = false  # (only while shooting: the window title still says CLAUDE TEST)
	var ps = _main.authority.get_player(_main.authority.local_peer_id())
	if ps:  # copper gear, like "Test the dungeon"
		var wear: Dictionary = preload("res://src/debug/dungeon_test_start.gd").WEAR
		for slot in wear:
			ps.inventory.slots[Inventory.equip_index(slot)] = {} if slot == "lantern" else {id = wear[slot], count = 1}  # (no lantern: it floated over his head and lit the copper too hot)
		for i in Inventory.HOTBAR_SIZE:  # (a sword in every hand slot: the Build Hammer showed its red preview)
			ps.inventory.slots[i] = {id = "sword_copper", count = 1} if i == 0 else {}
		ps.inventory.changed.emit()
	_cam = Camera3D.new()
	_cam.fov = 58.0
	var attrs := CameraAttributesPractical.new()
	attrs.exposure_multiplier = _exposure  # brighter than in play, so it reads at small size
	_cam.attributes = attrs
	_main.add_child(_cam)
	_cam.current = true
	_fill = OmniLight3D.new()  # a soft warm lamp that rides with the camera
	_fill.light_color = Color(1.0, 0.82, 0.6)
	_fill.omni_range = 14.0
	_fill.light_energy = 0.3
	_main.add_child(_fill)


func _place_dwarf(at: Vector3, look_dir: Vector3) -> void:
	var dwarf: Dwarf = _main.dwarf
	var fl: Vector3 = _main.world.maker.find_floor(at.x, at.z, at.y + 3.0)
	dwarf.global_position = (fl if fl != Vector3.INF else at) + Vector3.UP * 0.05
	dwarf._yaw = atan2(-look_dir.x, -look_dir.z)
	dwarf.model.rotation.y = dwarf._yaw
	await _wait(1.0)  # (let him land)


func _around_ruin(rec: Dictionary) -> void:
	var o: Vector3 = rec.origin
	var out: Vector3 = Basis(Vector3.UP, int(rec.turn) * PI / 2.0) * Vector3(0, 0, 1)  # the ruin's front
	var side := out.cross(Vector3.UP)
	var half: float = float(RuinTests.of_key(_main.ruin_test).get("half", 10.0))
	var stand: Vector3 = _main.dwarf.global_position  # (the start robot put him on the path by the chest: flat)
	var moon := OmniLight3D.new()  # a big soft cool light out front and above, like the star ceiling glowing
	moon.light_color = Color(0.75, 0.82, 1.0)
	moon.omni_range = half * 3.5
	moon.omni_attenuation = 0.6
	moon.light_energy = 2.6
	_main.add_child(moon)
	moon.global_position = o + out * (half * 1.2) + Vector3.UP * (half * 0.9)
	_grove_round(o, o + out * (half * 1.35 + 4.0) + side * half * 0.3, stand)  # (the wide shot's camera)
	await _wait(1.0)
	# 1. Wide: the whole ruin with the dwarf small in front.
	var box: Dictionary = _main.authority.storage.boxes.get(int(rec.box), {})
	if box.get("node") is Node3D:
		box.node.visible = false  # (the Rebuilding Chest is still a plain box)
	await _place_dwarf(stand, -out)
	await _subject_at(stand - out * 5.0, out)
	_hide_tags()
	await _shoot("wide", o + out * (half * 1.35 + 4.0) + side * half * 0.3 + Vector3.UP * (half * 0.35 + 1.5), o + Vector3.UP * half * 0.2)
	# 2. Low from the corner: it towers.
	await _shoot("low_corner", o + out * (half + 7.0) - side * (half * 0.7) + Vector3.UP * 0.6, o + Vector3.UP * half * 0.45)
	# 3. Over his shoulder, at the ruin (and at whatever stands in front of it).
	await _shoot("over_shoulder", _floor_of(stand) + out * 2.6 + side * 2.4 + Vector3.UP * 1.4, stand - out * 5.0 + Vector3.UP * 2.2)
	# 4. He turns to us, the ruin behind him.
	await _place_dwarf(stand, out)
	await _wait(0.5)
	var d: Vector3 = _main.dwarf.global_position
	await _shoot("hero", d + out * 3.2 + side * 2.4 + Vector3.UP * 0.7, d + Vector3.UP * 1.8 - out * 4.0 - side * 1.0)


## Dungeon shots [name, target (map metres), what stands there]: the robot finds a clear camera spot round each.
const DUNGEON_SHOTS := {
	"brassgate": [["skeleton_hall", Vector3(44.0, 0.25, 45.0), ""], ["guards", Vector3(50.0, 0.25, 46.0), "guards"],
		["captain", Vector3(10.0, 0.25, 45.0), ""], ["crossbow_trap", Vector3(38.5, 0.5, 35.0), ""],
		["dart_hall", Vector3(40.0, 0.25, 21.0), ""], ["push_walls", Vector3(47.0, -7.75, 18.0), ""],
		["crushers", Vector3(58.0, -7.75, 21.0), ""]],
	# [name, look at, "dwarf", where he stands]: the game's own camera behind him (the owner's pick from the scouting round)
	# [name, look at, "fixed", camera's floor spot]: the dungeon robots' own views (camera 1.6 m up)
	"mossgate": [["lever_gate", Vector3(71.0, 1.0, 38.2), "dwarf", Vector3(73.2, 0.3, 40.6)],
		["bridge", Vector3(40.0, 0.6, 6.0), "fixed", Vector3(31.0, 0.3, 6.0)],
		["crushers", Vector3(57.2, 2.4, 6.0), "fixed", Vector3(61.5, 0.3, 7.5)]],
	"hald": [["hd_bridge", Vector3(40.0, -8.0, 14.0), "fixed", Vector3(27.0, -7.7, 14.0)]]}


## Inside a dungeon: every room's creatures come, land, then stand still (no attacks); the dwarf stays out of shot.
func _in_dungeon(d: Dictionary) -> void:
	var mm: MonsterManager = GameAuthority.instance.monsters
	for g in mm._dungeon_groups():
		if g.d == d:
			mm._spawn_dungeon_group({}, g)
	_main.dwarf.global_position = DungeonMap.to_world(d, Vector3(30.0, 0.3, 70.0))
	await _wait(2.0)  # (let them land)
	for m in mm.monsters.values():
		if (m as Monster).data.get("rises", false):
			(m as Monster).show_rise()  # (skeletons get up off their bone piles)
		(m as Monster).state = Monster.State.IDLE
	await _wait(3.0)
	for m in mm.monsters.values():
		(m as Monster).state = Monster.State.IDLE
	mm.set_physics_process(false)
	_main.dwarf.visible = false
	_indoor = true
	_fill.light_energy = 1.7
	_fill.omni_range = 24.0
	for v in DUNGEON_SHOTS.get(d.id, []):
		var t := DungeonMap.to_world(d, v[1])
		var near: Array = mm.monsters.values().filter(func(m): return Vector2(m.global_position.x - t.x, m.global_position.z - t.z).length() < 7.0 and absf(m.global_position.y - t.y) < 3.0)
		if not near.is_empty() and v[2] == "":  # (aim at the creatures really standing there)
			near.sort_custom(func(a, b): return a.global_position.distance_to(t) < b.global_position.distance_to(t))
			t = near[0].global_position
		var cam := Vector3.INF
		if v[2] == "fixed":
			cam = DungeonMap.to_world(d, v[3]) + Vector3.UP * 1.6
			t -= Vector3.UP * 1.0  # (the look-at point is exact here)
		elif v[2] == "dwarf":
			var st := DungeonMap.to_world(d, v[3])
			_main.dwarf.visible = true
			await _place_dwarf(st, Vector3(t.x - st.x, 0.0, t.z - st.z).normalized())
			var gc: Camera3D = _main.dwarf.camera
			cam = gc.global_position
			t = cam - gc.global_basis.z * 8.0 + Vector3.DOWN * 1.0
		else:
			cam = await _clear_spot(t)
		if cam == Vector3.INF:
			print("PHOTO no clear spot for ", v[0])
			continue
		if v[2] == "guards":
			var f := Vector3(cam.x - t.x, 0.0, cam.z - t.z).normalized()
			_subject = "guards"
			await _subject_at(t, f)
		_hide_tags()
		_fill_at = cam.lerp(t, 0.5) + Vector3.UP * 1.2  # (light on them, not only on the lens)
		await _shoot(v[0], cam, t + Vector3.UP * 1.0)


## A camera spot 3-6 m from `t` with open air round it, a floor under it and nothing between it and `t`.
func _clear_spot(t: Vector3) -> Vector3:
	for i in 600:
		if _main.world.terrain.is_area_meshed(AABB(t - Vector3.ONE * 10, Vector3.ONE * 20)):
			break
		await get_tree().process_frame
	await _wait(0.5)
	var space: PhysicsDirectSpaceState3D = _main.get_world_3d().direct_space_state
	var eye := t + Vector3.UP * 1.2
	var best := Vector3.INF
	var best_score := -1.0
	for dist in [3.5, 4.5, 3.0, 2.5]:
		for k in 16:
			var a := TAU * k / 16.0
			var c: Vector3 = t + Vector3(cos(a), 0.0, sin(a)) * dist + Vector3.UP * 1.9
			var ok := _ray(space, eye, c).is_empty() and not _ray(space, c, c + Vector3.DOWN * 2.6).is_empty()
			for dir in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
				ok = ok and _ray(space, c, c + dir * 0.6).is_empty()
			for m in GameAuthority.instance.monsters.monsters.values():
				ok = ok and Vector2(m.global_position.x - c.x, m.global_position.z - c.z).length() > 2.2  # (none under the lens)
			var back := (c - eye).normalized()
			ok = ok and _ray(space, c, c + back * 1.0).is_empty()
			if ok:  # (score: how far the view goes on past the target, so no wall right behind it)
				var far := eye - back * 15.0
				var hit := _ray(space, eye, far)
				var score: float = -dist + (eye.distance_to(hit.position) if not hit.is_empty() else 15.0)
				if score > best_score:
					best_score = score
					best = c
	return best


func _ray(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, World.TERRAIN_LAYER)
	q.collide_with_areas = false
	return space.intersect_ray(q)


func _around_dwarf() -> void:
	var dwarf: Dwarf = _main.dwarf
	var p: Vector3 = dwarf.global_position
	var f := Vector3(-sin(dwarf._yaw), 0.0, -cos(dwarf._yaw))
	var r := f.cross(Vector3.UP)
	await _subject_at(p + f * 5.0, -f)
	_hide_tags()
	await _shoot("over_shoulder", p - f * 3.2 + r * 1.1 + Vector3.UP * 1.9, p + f * 8.0 + Vector3.UP * 2.0)
	await _shoot("low_side", p + r * 3.5 - f * 0.5 + Vector3.UP * 0.35, p + f * 5.0 + Vector3.UP * 2.8)
	await _place_dwarf(p, -f)
	await _wait(0.5)
	await _shoot("hero", p - f * 3.4 + r * 1.3 + Vector3.UP * 1.0, p + Vector3.UP * 1.7 + f * 3.0)


func _floor_of(p: Vector3) -> Vector3:
	var fl: Vector3 = _main.world.maker.find_floor(p.x, p.z, p.y + 3.0)
	return fl if fl != Vector3.INF else p


func _hide_tags() -> void:
	for t in _main.find_children("*", "Label3D", true, false):
		(t as Label3D).visible = false  # no name tags or signs


## The subject stands at `at`, looking along `face` (at the dwarf).
func _subject_at(at: Vector3, face: Vector3) -> void:
	var made: Array[Node3D] = []
	match _subject:
		"ironking":
			made.append(IronKing.new())
		"guards":
			for i in 4:
				made.append(KingsGuard.new(i + 1))
		"beetle", "snail":
			var mm: MonsterManager = GameAuthority.instance.monsters
			var uid: int = mm._next_uid
			mm._ev_spawn(uid, "rock_" + _subject, _floor_of(at) + Vector3.UP * 0.3, false, 99, "")
			mm._next_uid = uid + 1
			var m: Monster = mm.monsters[uid]
			m.state = Monster.State.IDLE
			await _wait(1.5)  # (let it land, then hold it still)
			m.state = Monster.State.IDLE
			mm.set_physics_process(false)
			m.model.rotation.y = atan2(face.x, face.z) + (PI if _subject == "snail" else 0.0)
			if _subject == "beetle":
				m.show_tell(3.0, "Charge")
			return
	var side := face.cross(Vector3.UP)
	for i in made.size():
		var n := made[i]
		_main.add_child(n)
		n.global_position = _floor_of(at + side * (i - (made.size() - 1) / 2.0) * 1.4)
		n.rotation.y = atan2(-face.x, -face.z)  # (models look down their -Z)


func _shoot(name: String, at: Vector3, look: Vector3) -> void:
	for i in 600:
		if _main.world.terrain.is_area_meshed(AABB(at - Vector3.ONE * 10, Vector3.ONE * 20)):
			break
		await get_tree().process_frame
	var fl: Vector3 = _main.world.maker.find_floor(at.x, at.z, at.y + 6.0)
	if not _indoor and fl != Vector3.INF and at.y < fl.y + 1.0:
		at.y = fl.y + 1.0  # (keep the camera out of hills)
	_cam.global_position = at
	_cam.look_at(look)
	_fill.global_position = _fill_at if _fill_at != Vector3.INF else at + Vector3.UP * 0.6
	await _wait(0.9)
	await RenderingServer.frame_post_draw
	print("PHOTO shot ", _main.take_screenshot(_shots.path_join("%s_%s.png" % [_tag, name])))


## Steam shots (owner, Nov 30: "no trees, no glowing trees?"): a glowing grove on both sides, between the ruin and the
## cameras, never in front of its door or on it (CaveMaker keeps the ruin's ground reserved). Uses the real grove trees.
func _grove_round(o: Vector3, cam: Vector3, stand: Vector3) -> void:
	var ahead := Vector3(o.x - cam.x, 0.0, o.z - cam.z).normalized()
	var cam_d := Vector2(o.x - cam.x, o.z - cam.z).length()
	var groves: GlowGroves = _main._groves
	var maker: CaveMaker = _main.world.maker
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var g := {trees = [], colour = GlowGroves.COLOURS.mossy[0]}  # teal, some blue (the lime looked neon)
	var spots: Array[Vector3] = []
	for i in 400:
		if spots.size() >= 26:
			break
		var turn := rng.randf_range(0.38, 0.8) * (1.0 if i % 2 == 0 else -1.0)  # the wide shot's sides, not its middle
		var at := cam + Basis(Vector3.UP, turn) * ahead * rng.randf_range(9.0, cam_d * 1.05)
		var fl := maker.find_floor(at.x, at.z, cam.y + 8.0)  # (the ground rises toward the camera)
		if fl == Vector3.INF or fl.distance_to(stand) < 6.0 or _built_over(fl, 2.0) or maker.on_trail(fl, 1.5):  # (the close-ups by the dwarf stay clear)
			continue
		if spots.any(func(q: Vector3) -> bool: return q.distance_to(fl) < 3.2):
			continue
		spots.append(fl)
		var glow := rng.randf() < 0.5
		var list: Array = GlowGroves.GLOW if glow else GlowGroves.DARK
		var t := {id = 900000 + i, pos = fl - Vector3.UP * 0.15, model = list[rng.randi_range(0, list.size() - 1)],
			scale = rng.randf_range(0.4, 0.85), spin = rng.randf_range(0.0, TAU), glow = glow, wood = 0}
		groves._add_tree(99, GlowGroves.COLOURS.mossy[1] if rng.randf() < 0.35 else g.colour, t)
		g.trees.append(t)
	groves._add_lights(g)
	print("PHOTO grove trees ", spots.size())


## Anything built (ruin walls, floors, stairs) over the ground within r of p? Looks straight down at 9 points.
func _built_over(p: Vector3, r: float) -> bool:
	var space: PhysicsDirectSpaceState3D = _main.get_world_3d().direct_space_state
	for k in 9:
		var q := p + (Vector3.ZERO if k == 0 else Basis(Vector3.UP, k * TAU / 8.0) * Vector3(r, 0, 0))
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(q + Vector3.UP * 40.0, q - Vector3.UP * 2.0))
		if not hit.is_empty() and float(hit.position.y) > p.y + 0.3:
			return true
	return false
