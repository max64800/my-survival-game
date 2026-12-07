extends Node
## Robot (Nov 29, F970): pictures of a few landmark beacons (a ruin's, a dungeon's, a shrine's, the Great Hall's) from
## about 14 m back down the old path, then walks up to one and says whether it counted as found (and burns small).
## Run: godot --audio-driver Dummy --path . -- seed=42 beaconcheck claude=landmarks shots=<folder>

var _main: Node
var _shots := ""


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shots="):
			_shots = a.trim_prefix("shots=")
	if _shots != "":
		DirAccess.make_dir_recursive_absolute(_shots)
	_run.call_deferred()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	if _shots != "":
		print("BEACONCHECK shot ", _main.take_screenshot(_shots.path_join("beacon_%s.png" % name)))


func _go(dwarf: Dwarf, p: Vector3, look: Vector3) -> void:
	var t := 0.0
	while t < 20.0:
		dwarf.global_position = p + Vector3.UP * 0.1
		dwarf.velocity = Vector3.ZERO
		dwarf._yaw = atan2(-look.x, -look.z)
		dwarf._pitch = 0.05
		await _wait(0.5)
		t += 0.5
		if t > 3.0 and dwarf.is_on_floor():
			break
	await _wait(1.5)


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 400.0:
		await _wait(0.5)
		waited += 0.5
	await _wait(8.0)
	var maker: CaveMaker = _main.world.maker
	var dwarf: Dwarf = _main.dwarf
	Controls.set_captured(true)
	if "crumbs" in OS.get_cmdline_user_args():
		await _crumbs(maker, dwarf)
		get_tree().quit()
		return
	if "shrines" in OS.get_cmdline_user_args():
		await _shrines(maker, dwarf)
		get_tree().quit()
		return
	var lm := Landmarks.instance
	print("BEACONCHECK %d beacons" % (lm.spots.size() if lm else -1))
	if lm == null or lm.spots.is_empty():
		get_tree().quit()
		return
	var picked := {}
	for s in lm.spots:
		var key := String(s.kind) + ("_wall" if s.get("wall", false) else "")
		if picked.has(key):
			continue
		# a path spot about 14 m away (flat), on the same level, to look from
		var b: Vector3 = s.pos
		var from := Vector3.INF
		var best := INF
		for t in maker.trail:
			var d := Vector2(t.x - b.x, t.z - b.z).length()
			var score := absf(d - 14.0) + absf(t.y - b.y) * 2.0
			if score < best and maker.sdf_at((t + b) * 0.5 + Vector3.UP * 1.5) > 0.5:
				best = score
				from = t
		if from == Vector3.INF:
			continue
		picked[key] = true
		await _go(dwarf, from, b - from)
		await _shot(key)
		print("BEACONCHECK %s %d at %s, looked from %s" % [key, s.id, b.snappedf(0.1), from.snappedf(0.1)])
	# F970 part 2: three wayposts, seen from the far side of their split
	var sp := Signposts.instance
	print("BEACONCHECK %d wayposts" % (sp.posts.size() if sp else -1))
	if sp:
		for k in mini(sp.posts.size(), 3):
			var w: Dictionary = sp.posts[k]
			var at: Vector3 = w.pos
			var fork: Vector3 = w.fork
			var away := Vector3(fork.x - at.x, 0.0, fork.z - at.z).normalized()
			var from := fork + away * 2.5
			await _go(dwarf, from, at - from)
			await _shot("waypost_%d" % k)
			var showing: Array = []
			for i in (w.arms as Array).size():
				showing.append(sp.showing(k, i))
			print("BEACONCHECK waypost %d at %s: boards show %s" % [k, at.snappedf(0.1), showing])
	# walk up to the first one: it should count as found
	var s0: Dictionary = lm.spots[0]
	var hit := [false]
	lm.discovered.connect(func(_ids: Array[int]) -> void: hit[0] = true)
	dwarf.global_position = (s0.pos as Vector3) + Vector3(3.0, 0.1, 0.0)
	dwarf._yaw = atan2(1.0, 0.0)
	var t := 0.0
	while not hit[0] and t < 10.0:
		await _wait(0.1)
		t += 0.1
	await _wait(1.2)
	await _shot("title")  # F970 part 3: the place's name, big, while it is up
	await _go(dwarf, (s0.pos as Vector3) + Vector3(3.0, 0.0, 0.0), Vector3(-1, 0, 0))
	print("BEACONCHECK walked up to %d: found=%s, world found=%s" % [s0.id, lm.is_found(int(s0.id)), _main.authority.world_state.get("found", [])])
	await _shot("found")
	# F970 part 4: walk a bit of the old path near it, then open the map and point at the place
	var near: Array[Vector3] = []
	for tp in maker.trail:
		if tp.distance_to(s0.pos) < 70.0 and absf(tp.y - (s0.pos as Vector3).y) < 8.0:
			near.append(tp)
	for k in range(0, near.size(), maxi(1, near.size() / 12)):
		dwarf.global_position = near[k] + Vector3.UP * 0.3
		dwarf.velocity = Vector3.ZERO
		await _wait(0.7)
	dwarf.global_position = (s0.pos as Vector3) + Vector3(3.0, 0.3, 0.0)
	await _wait(1.0)
	var hud = _main.hud
	Controls.set_captured(false)
	hud.set_map_open(true)
	await _wait(0.5)
	var mp: MapPanel = hud.map_panel
	var v: MapView = mp.view
	get_viewport().warp_mouse(v.get_global_transform_with_canvas() * v.to_view(Vector2(mp.data.to_pixel(s0.pos, mp._biome)) + Vector2.ONE * 0.5))
	await _wait(0.3)
	v.refresh()
	print("BEACONCHECK map shows %d places" % mp._places_seen().size())
	await _shot("map")
	# F1127: close up, and next to a ladder shaft (its top and foot drawn in as if walked past)
	var cave: CaveMaker = GameAuthority.instance.world.maker
	if not cave.shafts.is_empty():
		var sh: Dictionary = cave.shafts[0]
		for p in [sh.top, sh.bottom]:
			hud.map_data.reveal(p, GameAuthority.instance.world.sdf_at)
		mp._biome = CaveMaker.biome_at(sh.top)  # (the shaft may be in the other biome: show its page)
		v.show_map(hud.map_data, mp._biome, dwarf.global_position, 0.0)
		mp.show_floor(MapData.floor_of((sh.top as Vector3).y))
		v.center = Vector2(mp.data.to_pixel(sh.top, mp._biome))
		print("BEACONCHECK ladder shaft top %s foot %s" % [sh.top, sh.bottom])
	v.zoom = 7.0
	v.refresh()
	await _wait(0.3)
	await _shot("map_close")
	print("BEACONCHECK done")
	get_tree().quit()


## F752 (add `crumbs`): pictures of three runes and two crystals, each from the old path about 3.5 m back.
func _crumbs(maker: CaveMaker, dwarf: Dwarf) -> void:
	var bc := get_parent().get_node_or_null("Breadcrumbs") as Breadcrumbs
	print("BEACONCHECK %d breadcrumbs" % (bc.crumbs.size() if bc else -1))
	if bc == null:
		return
	dwarf.model.visible = false  # (out of the photo)
	var want := {rune = 3, crystal = 2}
	for c in bc.crumbs:
		if int(want.get(c.kind, 0)) <= 0 or int(c.id) % 5 != 1:
			continue
		var b: Vector3 = c.pos
		var from := Vector3.INF
		var best := INF
		for t in maker.trail:
			var d := Vector2(t.x - b.x, t.z - b.z).length()
			var score := absf(d - 3.5) + absf(t.y - b.y) * 2.0
			if score < best and maker.sdf_at((t + b) * 0.5 + Vector3.UP * 1.2) > 0.4:
				best = score
				from = t
		if from == Vector3.INF:
			continue
		want[c.kind] = int(want[c.kind]) - 1
		await _go(dwarf, from, b - from)
		await _shot("crumb_%s_%d" % [c.kind, c.id])
		print("BEACONCHECK crumb %s %d at %s, looked from %s" % [c.kind, c.id, b.snappedf(0.1), from.snappedf(0.1)])
		# F987: which way its arrow should point in the photo (toward the nearest place not found yet)
		var aim := Breadcrumbs.aim_of(c, func(id: int) -> bool: return Landmarks.instance != null and Landmarks.instance.is_found(id))
		var look := Vector3(b.x - from.x, 0.0, b.z - from.z).normalized()
		var right := look.cross(Vector3.UP)
		print("BEACONCHECK crumb %d should point %s (to place %d, bright %s)" % [c.id, "RIGHT" if (aim.dir as Vector3).dot(right) > 0.0 else "LEFT", aim.id, aim.bright])


## F1153 (owner, Dec 5: "smoke coming out of the ground under the altar"): a picture of each rune shrine from its
## tunnel, and a list of every effect (particles, fog, see-through mesh) within 3 m of its altar.
## Run: godot --audio-driver Dummy --path . -- seed=42 beaconcheck shrines claude=shrine_smoke shots=<folder>
func _shrines(maker: CaveMaker, dwarf: Dwarf) -> void:
	var n := 0
	for p: Dictionary in maker.pois_of("shrine"):
		if n >= 3:
			break
		var out: Vector3 = Vector3(p.normal.x, 0, p.normal.z).normalized()
		await _go(dwarf, maker.find_floor(p.pos.x + out.x * 3.5, p.pos.z + out.z * 3.5, p.pos.y + 2.0), -out)
		dwarf._pitch = -0.35
		await _wait(2.0)
		await _shot("shrine_%d" % n)
		for node: Node in get_tree().root.find_children("*", "", true, false):
			if not (node is GPUParticles3D or node is CPUParticles3D or node is FogVolume or node is MeshInstance3D):
				continue
			var at: Vector3 = (node as Node3D).global_position
			if at.distance_to(p.pos) > 3.0 or not (node as Node3D).is_visible_in_tree():
				continue
			if node is MeshInstance3D and (node as MeshInstance3D).material_override == null:
				continue
			print("SHRINE %d near altar: %s %s at %s (%.2f m below the rune) parent %s" % [n, node.get_class(), node.name, at, p.pos.y - at.y, node.get_parent().name])
		n += 1
