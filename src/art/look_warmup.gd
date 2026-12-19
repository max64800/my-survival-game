class_name LookWarmup
extends Node3D
## F748 (Nov 29): the loading screen's last job. The graphics card makes a "look" (a pipeline: a program that paints
## one kind of surface) the first time it draws a material in a new situation: lit by a nearby light or not, under the
## great hall's glow-worm light (the "moon") or not, as one model or as a crowd (multimesh), in a shadow. Each one made
## during play froze the finished game 110-290 ms. So, still behind the loading screen, this puts one small copy of
## every different look in the world (and every creature/item model already read) right in front of the camera, and
## draws it in each of those situations until the graphics card stops making new looks.
##
## Use: add it, call start(camera, ambience); `done` turns true when finished (at most MAX_MS); then free it.

const MAX_MS := 20000          ## the owner allows ~20 s more loading (Nov 29)
const QUIET_FRAMES := 12       ## a situation is warm when this many frames in a row made no new look
const MIN_FRAMES := 4          ## (at least this many frames in each situation: lights take a frame to sort)
const CELL := 0.12             ## each copy fits in a 12 cm box
const DEPTH := 1.6             ## metres in front of the camera

var done := false
var shown := 0                 ## how many copies were shown (one per different look)
var made := Vector4i.ZERO      ## looks made during the warm-up: mesh, surface, draw, special

var _cam: Camera3D
var _keys := {}
var _hidden_lights: Array[Light3D] = []
var _amb: Ambience
var _moon: DirectionalLight3D
var _moon_was := [false, 0.0]
var _lamp: OmniLight3D
var _decal: Decal
var _t0 := 0


static func pipes() -> Vector4i:
	return Vector4i(int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW)),
		int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)))


func start(cam: Camera3D, amb: Ambience) -> void:
	name = "LookWarmup"
	_cam = cam
	_amb = amb
	_moon = amb._moon if amb else null
	_t0 = Time.get_ticks_msec()
	if cam == null or DisplayServer.get_name() == "headless":
		done = true
		return
	_run.call_deferred()


# Hammerfall's first chill compiles a transparent ice surface, tint and particles.
# Draw the real effect under the cover without touching a player or their stats.
func _warm_frost() -> void:
	var dummy := Node3D.new()
	add_child(dummy)
	dummy.global_transform = _cam.global_transform.translated_local(Vector3(0, 0, -1.1))
	var sample := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.28, 0.4, 0.25)
	sample.mesh = box
	dummy.add_child(sample)
	AilmentLooks.apply(dummy, {chill = 1})


func _run() -> void:
	_warm_frost()
	await _warm_bodies()
	var tc := Time.get_ticks_msec()  # F1139: every creature look's corners, so its hit bubbles fit without a stop
	print("CORNER WARM-UP: %d meshes, %d ms" % [HitShapes.warm_corners(Look._forged.values()), Time.get_ticks_msec() - tc])
	var p0 := pipes()
	var spots: Array = []
	_collect_tree(get_tree().root, spots)
	_collect_models(spots)
	_lay_out(spots)
	_lamp = OmniLight3D.new()  # lights every copy (and gives the "in a light's shadow" looks)
	_lamp.omni_range = 4.0
	_lamp.light_energy = 0.6
	_lamp.shadow_enabled = true
	add_child(_lamp)
	_lamp.global_position = _cam.global_position + _cam.global_basis * Vector3(0.6, 0.4, -0.4)
	if _moon:
		_moon_was = [_moon.visible, _moon.light_energy]
		_amb.set_process(false)  # (it sets the moon every frame)
	# Each situation the game can show a look in: [moon on, nearby lights on, a decal on it].
	for s in [[false, true, false], [true, true, false], [true, false, false], [false, false, false], [false, true, true]]:
		if Time.get_ticks_msec() - _t0 > MAX_MS:
			break
		_set_situation(s[0], s[1], s[2])
		await _settle()
	_set_situation(false, true, false)
	if _moon:
		_moon.visible = _moon_was[0]
		_moon.light_energy = _moon_was[1]
		_amb.set_process(true)
	made = pipes() - p0
	print("LOOK WARM-UP: %d looks shown, %d ms, made %d mesh %d surface %d draw %d special" % [
		shown, Time.get_ticks_msec() - _t0, made.x, made.y, made.z, made.w])
	for m: Node3D in _kept:  # (F1320: kept ready for their one creature, out of the world until then)
		if is_instance_valid(m):
			remove_child(m)
			ready_bodies[String(m.get_meta("warm_kind"))] = m
	_kept.clear()
	for c in get_children():  # (main.gd frees this node itself)
		c.queue_free()
	done = true


## F1102 (owner, Dec 2: "the game freezes for a couple of seconds every time you go into another room"): a King's
## Guard or a shade wears a whole dwarf body, and the first one of each kind works out how it fits (~0.4 s; DwarfRig
## and DwarfFist remember it after that). One of each kind in this world's dungeons is made here, out of sight
## behind the loading screen, and swings once, so none of that happens when you walk into their room.
## F1320 part 2 (Dec 12): the Chain Warden and the Iron King came later and were missing here.
const BODY_SHAPES := ["kings_guard", "ghost", "chain_warden", "iron_king"]
## F1320 part 2 (Dec 12, the Iron King's Throne Hall froze ~0.5 s as you walked in): even with his files read, making
## the King takes 0.15-0.4 s (a whole dwarf, then his plate armour), all in one step. Creatures that live only once in
## the world (the King, his captains, the tomb and barrow lords) keep the body warmed here: it stays out of the world
## and the creature wears it when it first appears (MonsterModel.build -> take_body).
## Keep at most one Chain Warden as well, since his first spawn often shares a room transition with other guards.
static var ready_bodies := {}  ## kind -> its warmed model (out of the tree), handed out once
var _kept: Array[Node3D] = []


## The warmed body for this creature kind (once), or null: then it is made as usual.
static func take_body(kind: String) -> Node3D:
	var m: Variant = ready_bodies.get(kind)
	ready_bodies.erase(kind)
	if m == null or not is_instance_valid(m):
		return null
	var body := m as Node3D
	body.transform = Transform3D(Basis.from_scale(body.scale), Vector3.ZERO)  # (where it stood in the warm-up)
	return body


static func _forget_bodies() -> void:
	for m in ready_bodies.values():
		if is_instance_valid(m):
			(m as Node).free()
	ready_bodies.clear()


func _warm_bodies() -> void:
	var t := Time.get_ticks_msec()
	_forget_bodies()  # (a world loaded before: its bodies)
	var kinds := {}  # kind -> how many the world's dungeons have
	var others := {}  # (F1320: every other dungeon creature: the first Soot Moth or Forge Golem read its files mid-play, ~90 ms)
	var maker: CaveMaker = GameAuthority.instance.world.maker if GameAuthority.instance and GameAuthority.instance.world else null
	for d: Dictionary in (maker.dungeons if maker else []):
		for c in DungeonBuild.load_plan(String(d.id)).get("creatures", []):
			var k := String(c.kind)
			if Monsters.LIST.has(k) and String(Monsters.LIST[k].get("shape", "")) in BODY_SHAPES:
				kinds[k] = int(kinds.get(k, 0)) + 1
			elif Monsters.LIST.has(k):
				others[k] = true
	var at := _cam.global_position + _cam.global_basis * Vector3(0.0, -1.0, -3.0)
	for k: String in others:
		var data: Dictionary = Monsters.LIST[k]
		var m := MonsterModel.build(data.shape, data.color, float(data.size), false, k)
		add_child(m)
		m.global_position = at
		_hold_files(m)
		m.queue_free()
	if not others.is_empty():
		await get_tree().process_frame
	for k: String in kinds:
		var data: Dictionary = Monsters.LIST[k]
		var m := MonsterModel.build(data.shape, data.color, float(data.size), false, k)
		add_child(m)
		m.global_position = at
		for c in m.get_children():
			if c is Node3D and (c as Node3D).top_level:  # (the Iron King stands free of his holder)
				(c as Node3D).global_position = at
		for i in 3:  # (dressed, armed, then his first swing pose fits the balls)
			await get_tree().process_frame
		_hold_files(m)
		if kinds[k] == 1 or k == "chain_warden":
			m.set_meta("warm_kind", k)
			_kept.append(m)  # (stays in view through the looks' situations below: his paints get made too)
		else:
			m.queue_free()
	if not kinds.is_empty():
		print("BODY WARM-UP: %d kinds (+%d others), %d kept ready, %d ms" % [kinds.size(), others.size(), _kept.size(), Time.get_ticks_msec() - t])


## Every file a warmed body was made from, kept for the whole game. (The room tour, Dec 2: with nothing holding them,
## the engine forgot a guard's armour files once no guard was around, and the next guard read them all from the drive
## again: 1.1-1.3 s each.)
static var held := {}
func _hold_files(root: Node) -> void:
	for n: Node in [root] + root.find_children("*", "", true, false):
		if n.scene_file_path != "" and not held.has(n.scene_file_path):
			held[n.scene_file_path] = load(n.scene_file_path)
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var mats: Array = [mi.material_override, mi.material_overlay, mi.skin]
		for sf in mi.mesh.get_surface_count():
			mats.append(mi.get_surface_override_material(sf))
			mats.append(mi.mesh.surface_get_material(sf))
		mats.append(mi.mesh)
		for r: Resource in mats:
			if r == null:
				continue
			held[r] = r
			# (a part taken out of a model file: keep the file itself, or the next guard reads it again)
			var file := r.resource_path.get_slice("::", 0)
			if file.begins_with("res://") and not held.has(file) and ResourceLoader.exists(file):
				held[file] = load(file)
			var tex = r.get("albedo_texture") if r is BaseMaterial3D else null
			if tex:
				held[tex] = tex


## Waits until the graphics card has made every look it needs for what's on screen now.
func _settle() -> void:
	var quiet := 0
	var frames := 0
	var last := pipes()
	while (quiet < QUIET_FRAMES or frames < MIN_FRAMES) and Time.get_ticks_msec() - _t0 < MAX_MS:
		await get_tree().process_frame
		frames += 1
		var now := pipes()
		quiet = quiet + 1 if now == last else 0
		last = now


func _set_situation(moon_on: bool, lights_on: bool, decal_on: bool) -> void:
	if _moon:
		_moon.visible = moon_on
		_moon.light_energy = Ambience.MOON_ENERGY
	if lights_on:
		for l in _hidden_lights:
			if is_instance_valid(l):
				l.visible = true
		_hidden_lights.clear()
	elif _hidden_lights.is_empty():
		for l: Node in get_tree().root.find_children("*", "OmniLight3D", true, false):
			if (l as Light3D).visible:
				(l as Light3D).visible = false
				_hidden_lights.append(l)
		_hidden_lights.append(_lamp)
		_lamp.visible = false
	if decal_on and _decal == null:
		_decal = Decal.new()
		_decal.size = Vector3(4.0, 6.0, 4.0)
		_decal.texture_albedo = load("res://icon.svg") if ResourceLoader.exists("res://icon.svg") else null
		add_child(_decal)
		_decal.global_position = _cam.global_position + _cam.global_basis * Vector3(0, 0, -DEPTH)
	elif not decal_on and _decal:
		_decal.queue_free()
		_decal = null


## One copy for each different look among everything already in the world (the dungeons, ruins, plants, rocks,
## crystals near and far, your dwarf and gear).
func _collect_tree(root: Node, spots: Array) -> void:
	for n: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if n == self or is_ancestor_of(n):
			continue
		if n is MeshInstance3D:
			_add_mesh_instance(n as MeshInstance3D, spots)
		elif n is MultiMeshInstance3D:
			var mmi := n as MultiMeshInstance3D
			if mmi.multimesh and mmi.multimesh.mesh:
				var mm := mmi.multimesh
				var flags := "mm%d%d%d" % [mm.transform_format, int(mm.use_colors), int(mm.use_custom_data)]
				_add_mesh(mm.mesh, mmi, flags, spots)


## Every model file read so far (the creatures are all read during loading, F266) but not in the world yet.
func _collect_models(spots: Array) -> void:
	for path: String in Look._forged.keys():
		var scene: PackedScene = Look._forged[path]
		if scene == null:
			continue
		var inst := scene.instantiate()
		if inst is Node3D:
			for mi: Node in inst.find_children("*", "MeshInstance3D", true, false):
				_add_mesh_instance(mi as MeshInstance3D, spots)
		inst.free()


func _add_mesh_instance(mi: MeshInstance3D, spots: Array) -> void:
	if mi.mesh == null:
		return
	_add_mesh(mi.mesh, mi, "skin" if mi.skin or mi.skeleton != NodePath() else "", spots)


## Remembers one spot per different look: the material's recipe + the model's kind of data + how it is drawn. A spot
## keeps its own copy of what to draw (the model it came from may be a throwaway copy).
func _add_mesh(mesh: Mesh, gi: GeometryInstance3D, flags: String, spots: Array) -> void:
	var how := "%s|%d|%d|%s" % [flags, int(gi.transparency > 0.0), gi.cast_shadow, _mat_key(gi.material_overlay)]
	var mi := gi as MeshInstance3D
	var fresh := false
	var overrides: Array = []
	for si in mesh.get_surface_count():
		var o: Material = mi.get_surface_override_material(si) if mi and si < mi.get_surface_override_material_count() else null
		overrides.append(o)
		var m: Material = gi.material_override
		if m == null:
			m = o if o else mesh.surface_get_material(si)
		var fmt := (mesh as ArrayMesh).surface_get_format(si) if mesh is ArrayMesh else 0
		var key := "%s|%d|%s" % [_mat_key(m), fmt & 0xFFFF, how]  # (low bits: which kinds of data each point has)
		if not _keys.has(key):
			_keys[key] = true
			fresh = true
	if not fresh:
		return
	var spot := {mesh = mesh, flags = flags, override = gi.material_override, overlay = gi.material_overlay,
		overrides = overrides, transparency = gi.transparency, shadow = gi.cast_shadow}
	if gi is MultiMeshInstance3D:
		var mm := (gi as MultiMeshInstance3D).multimesh
		spot.mm = [mm.transform_format, mm.use_colors, mm.use_custom_data]
	spots.append(spot)


static var _mat_keys := {}


## What makes two materials need different graphics-card programs: their shader, and (for the built-in material)
## its switches and which picture slots are filled. Colours and numbers don't matter.
static func _mat_key(m: Material) -> String:
	if m == null:
		return "-"
	var id := m.get_instance_id()
	if _mat_keys.has(id):
		return _mat_keys[id]
	var k := ""
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		k = "S%d" % (sh.get_instance_id() if sh else 0)
	else:
		var parts := PackedStringArray([m.get_class()])
		for p in m.get_property_list():
			if not (p.usage & PROPERTY_USAGE_STORAGE):
				continue
			match int(p.type):
				TYPE_BOOL, TYPE_INT:
					if String(p.name) != "render_priority":
						parts.append(str(m.get(p.name)))
				TYPE_OBJECT:
					if String(p.name) != "next_pass":
						parts.append("T" if m.get(p.name) != null else "_")
		k = ",".join(parts)
	if m.next_pass:
		k += ">" + _mat_key(m.next_pass)
	_mat_keys[id] = k
	return k


## Copies of each spot, side by side in a grid that fills the camera's view, DEPTH in front of it.
func _lay_out(spots: Array) -> void:
	var size := get_viewport().get_visible_rect().size
	var per_row := maxi(1, int(ceil(sqrt(float(spots.size())))))
	for i in spots.size():
		var s: Dictionary = spots[i]
		var screen := Vector2((i % per_row + 0.5) / per_row * size.x, (i / per_row + 0.5) / per_row * size.y)
		var pos := _cam.project_position(screen, DEPTH)
		var mesh: Mesh = s.mesh
		var big := maxf(mesh.get_aabb().get_longest_axis_size(), 0.01)
		var copy: GeometryInstance3D
		if s.has("mm"):
			var mm := MultiMesh.new()
			mm.transform_format = s.mm[0]
			mm.use_colors = s.mm[1]
			mm.use_custom_data = s.mm[2]
			mm.mesh = mesh
			mm.instance_count = 1
			if mm.transform_format == MultiMesh.TRANSFORM_3D:
				mm.set_instance_transform(0, Transform3D.IDENTITY)
			if mm.use_colors:
				mm.set_instance_color(0, Color.WHITE)
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			copy = mmi
		else:
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			for si in (s.overrides as Array).size():
				if s.overrides[si]:
					mi.set_surface_override_material(si, s.overrides[si])
			copy = mi
		copy.material_override = s.override
		copy.material_overlay = s.overlay
		copy.transparency = s.transparency
		copy.cast_shadow = s.shadow
		copy.extra_cull_margin = 2.0
		add_child(copy)
		copy.global_transform = Transform3D(_cam.global_basis.scaled(Vector3.ONE * (CELL / big)), pos - _cam.global_basis * mesh.get_aabb().get_center() * (CELL / big))
	shown = spots.size()
