class_name MushroomGrass
extends Node3D
## Mushroom grass in the first cave (owner, Nov 18: "a small mushroom grass just in the first cave on most of the
## surfaces"; picture docs/design/pictures/cave-grass-6-ideas.png). Tufts of tiny thin mushrooms (hand-built:
## tools/asset_forge/builds/cave_mushgrass.py, 6 tufts: round, strip, loose, bells, needles, carpet) over most of the first cave's floor and gentle slopes, never on
## kept-clear ground (the tower), bridges, stone columns, paths or under a Root Tree (the placement rule).
## Only looks, the same on every computer (planned from the cave's seed on a helper thread). Drawn in 12 m patches that
## only show within VIEW metres, so thousands cost little. Dug rock takes the tufts on it away.

const MODELS := ["res://assets/models/cave/mushgrass_a.glb", "res://assets/models/cave/mushgrass_b.glb", "res://assets/models/cave/mushgrass_c.glb",
	"res://assets/models/cave/mushgrass_d.glb", "res://assets/models/cave/mushgrass_e.glb", "res://assets/models/cave/mushgrass_f.glb"]
## (owner, Nov 19: "we need more of them, more like a grass") twice as many as round 1
const STEP := 0.65  ## one spot every this many metres
const PER_SPOT := 4  ## tufts round each spot
const NEAR := 9.0  ## closer than this: the full tuft; further: its simpler twin (_far.glb, a quarter of the detail)
const COVER := 0.78  ## of the spots get tufts ("most of the surfaces"; the rest stay bare)
const PATCH := 12.0  ## metres per drawn patch
const VIEW := 26.0  ## patches further than this aren't drawn

var ember: Node
var _meshes: Array[Mesh] = []
var _far_meshes: Array[Mesh] = []
var _mats: Array[Material] = []
var _patches := {}  ## Vector2i -> {xforms: [Array per model], nodes: [MultiMeshInstance3D per model]}
var _thread: Thread
var _built := false
var _taken: Array = []  ## [center, radius] of chests and treasure put down before the grass was ready


func build(maker: CaveMaker, world: World, avoid: Callable = Callable()) -> void:
	var opening := not World.opening_cavern(maker).is_empty()
	ember = world.get_node_or_null("Ember42")
	for path in MODELS:
		var far := load(path.replace(".glb", "_far.glb")) as PackedScene
		if far:
			var fi := far.instantiate()
			var ff := fi.find_children("*", "MeshInstance3D", true, false)
			if not ff.is_empty():
				_far_meshes.append((ff[0] as MeshInstance3D).mesh)
			fi.free()
		var scene := load(path) as PackedScene
		var mi: MeshInstance3D = null
		if scene:
			var inst := scene.instantiate()
			var found := inst.find_children("*", "MeshInstance3D", true, false)
			if not found.is_empty():
				mi = found[0]
				_meshes.append(mi.mesh)
				var mat := mi.get_active_material(0)
				if opening and mat is BaseMaterial3D and mat.albedo_texture:
					var caps := ShaderMaterial.new()
					caps.shader = preload("res://src/art/opening_caps.gdshader")
					caps.set_shader_parameter("paint", mat.albedo_texture)
					mat = caps
				elif mat is BaseMaterial3D:
					mat = mat.duplicate()
					(mat as BaseMaterial3D).roughness = .91
					(mat as BaseMaterial3D).albedo_color *= Color(.97,.94,.89)
					(mat as BaseMaterial3D).vertex_color_use_as_albedo = true  # each tuft its own soft colour
				_mats.append(mat)
			inst.free()
	if _meshes.size() != MODELS.size():
		return
	if opening:
		_add_fronds()
	world.changed.connect(_on_rock_changed)
	world.ground_taken.connect(clear_ground)  # a chest or a ruin's treasure put down (owner, Nov 19)
	var trees := []  # (looked up here: the helper thread can't call the tree node)
	if avoid.is_valid():
		trees = avoid.call()
	_thread = Thread.new()
	_thread.start(func() -> void:
		var spots: Array[Dictionary] = []
		spots.assign(PlanCache.get_or_make("mushgrass", maker, "res://src/art/mushroom_grass.gd", func() -> Array: return plan(maker, trees)))
		_finish.call_deferred(spots))


func is_built() -> bool:
	return _built


func _exit_tree() -> void:
	if _thread and _thread.is_started():
		_thread.wait_to_finish()


## (any thread) Every tuft: [{pos, spin, scale, model, up}]. `trees`: [{p, r}] trunks to keep away from.
static func plan(maker: CaveMaker, trees: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if maker.rooms.is_empty():
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = maker.seed + 9900
	var room: Dictionary = maker.rooms[0]
	var c: Vector3 = room.center
	var r: Vector3 = room.radii
	var paths: Array[Dictionary] = []
	for sg: Dictionary in maker.segments:
		if sg.get("ramp", false) or sg.get("ledge", false):
			paths.append(sg)
	# Crystals (owner, Nov 19: mushroom grass grew on a crystal): none within a crystal's own size of it.
	var crystals: Array[Vector4] = []
	for g in GlowPlacer.place(maker):
		if String(g.kind).begins_with("crystal") and Vector2(g.pos.x - c.x, g.pos.z - c.z).length() < maxf(r.x, r.z) * 1.4:
			crystals.append(Vector4(g.pos.x, g.pos.y, g.pos.z, 0.6 + 0.9 * maxf(float(g.get("scale", 1.0)), float(g.get("length", 0.0)) * 0.5)))
	var nx := int(r.x * 2.4 / STEP)  # (a little past the egg shape: the walls flare out)
	var nz := int(r.z * 2.4 / STEP)
	for ix in nx:
		for iz in nz:
			var x := c.x - r.x * 1.2 + (ix + rng.randf()) * STEP
			var z := c.z - r.z * 1.2 + (iz + rng.randf()) * STEP
			var cover := rng.randf()
			if Vector2((x - c.x) / r.x, (z - c.z) / r.z).length_squared() > 1.44 or cover > COVER:
				continue
			var start := Vector3.INF
			for up in [0.2, -0.1, -0.3, -0.45]:  # (near the walls the middle height is already in the rock)
				var s := Vector3(x, c.y + r.y * up, z)
				if maker.sdf_at(s) > 0.3:
					start = s
					break
			if start == Vector3.INF:
				continue
			var hit := GlowPlacer._march(maker, start, Vector3.DOWN, r.y * 2.0 + 6.0)
			if hit == Vector3.INF:
				continue
			var n := GlowPlacer.normal_at(maker, hit)
			if n.y < 0.6:
				continue  # floors and gentle slopes, not walls
			if maker.is_reserved(hit, 1.8) or maker.in_mineshaft(hit, 0.5) or maker.on_bridge(hit, 1.0) or maker.on_trail(hit, 0.5) or maker._in_column(hit, 1.0):
				continue
			var clear := true
			for t in trees:
				if Vector2(hit.x - t.p.x, hit.z - t.p.z).length() < float(t.r) + 0.5:
					clear = false
					break
			for sg in paths:
				if not clear:
					break
				if Geometry3D.get_closest_point_to_segment(hit, sg.a, sg.b).distance_to(hit) < float(sg.r) + 0.3:
					clear = false
			if not clear:
				continue
			for k in PER_SPOT:
				var dx := rng.randf_range(-0.5, 0.5) * STEP
				var dz := rng.randf_range(-0.5, 0.5) * STEP
				var y := hit.y - (n.x * dx + n.z * dz) / n.y  # on the slope's plane
				var on_crystal := false
				for cr in crystals:
					if Vector3(hit.x + dx - cr.x, y - cr.y, hit.z + dz - cr.z).length() < cr.w:
						on_crystal = true
						break
				if on_crystal:
					continue
				out.append({pos = Vector3(hit.x + dx, y - 0.015, hit.z + dz), spin = rng.randf() * TAU,
					scale = rng.randf_range(1.1, 2.2), model = rng.randi() % MODELS.size(), up = Vector3.UP.lerp(n, 0.5).normalized()})
	# The cluster center passed the clearance check. Its scattered tufts
	# can still spill over a protected edge. Filter after drawing them so
	# the random sequence for the other patches stays stable.
	return out.filter(func(t: Dictionary) -> bool:
		var p: Vector3 = t.pos
		return not (maker.is_reserved(p, 0.8) or maker.on_bridge(p, 0.4) or maker._in_column(p, 0.4)
			or maker.on_trail(p, 0.3) or maker.in_mineshaft(p, 0.4)))


# A single low-cost surface per plant. The three shapes share the same
# palette and follow the same clear-ground and ground snapping rules.
const UNDERGROWTH := ["gplant_fern", "gplant_leafy_1", "gplant_clover_1"]
const LEAF_DYES := [Color("d1ad69"), Color("99b176"), Color("c9a35d")]
const LEAF_SCALE := [0.33, 0.32, 0.22]


func _add_fronds() -> void:
	for i in UNDERGROWTH.size():
		var scene := (load("res://assets/models/cave/%s.glb" % UNDERGROWTH[i]) as PackedScene).instantiate()
		var parts := scene.find_children("*", "MeshInstance3D", true, false)
		var leaf := parts[0] as MeshInstance3D
		var mat := leaf.get_active_material(0).duplicate() as BaseMaterial3D
		mat.albedo_color = LEAF_DYES[i]
		mat.emission_enabled = true
		mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		mat.emission_texture = mat.albedo_texture
		mat.emission = Color("88985d")
		mat.emission_energy_multiplier = 0.13
		_meshes.append(leaf.mesh)
		_mats.append(mat)
		scene.free()


static func understory(p: Vector3, model: int) -> int:
	var drift := sin(p.x * 0.81 + p.z * 0.34) * cos(p.z * 0.96 - p.x * 0.41)
	if model == 0 and drift > 0.48:
		return 0
	if model == 1 and drift > 0.32:
		return 1
	if model == 2 and drift > 0.21:
		return 2
	return -1


func _finish(spots: Array[Dictionary]) -> void:
	if _thread:
		_thread.wait_to_finish()
		_thread = null
	for s in spots:
		var key := Vector2i(floori(s.pos.x / PATCH), floori(s.pos.z / PATCH))
		if not _patches.has(key):
			var lists := []
			for m in _meshes.size():
				lists.append([])
			_patches[key] = {xforms = lists, nodes = []}
		var up: Vector3 = s.up
		var tilt := Basis(Vector3.UP.cross(up).normalized(), Vector3.UP.angle_to(up)) if up.angle_to(Vector3.UP) > 0.01 else Basis()
		var xf := Transform3D(tilt * Basis(Vector3.UP, s.spin).scaled(Vector3.ONE * s.scale), s.pos)
		# Substitute a few non-harvestable grove fronds in clusters. Reuse the
		# cleared, ground-snapped tuft positions and their dig/removal path.
		var model: int = s.model
		if _meshes.size() > MODELS.size():
			var plant := understory(s.pos, model)
			if plant >= 0:
				model = MODELS.size() + plant
				xf.basis = xf.basis.scaled(Vector3.ONE * LEAF_SCALE[plant])
		_patches[key].xforms[model].append(xf)
	for key in _patches:  # (mixed up, so "draw fewer" on weaker computers thins the whole patch evenly)
		for m in _meshes.size():
			(_patches[key].xforms[m] as Array).sort_custom(func(a: Transform3D, b: Transform3D) -> bool: return hash(a.origin) < hash(b.origin))
		_draw(key)
	_built = true
	for t in _taken:
		_on_rock_changed(t[0], t[1])
	_taken.clear()


func _draw(key: Vector2i) -> void:
	var pt: Dictionary = _patches[key]
	for old in pt.nodes:
		(old as Node).queue_free()
	pt.nodes = []
	var share := GraphicsSettings.grass()  # [how many to draw (0-1), how far (m)]: fewer and nearer on weak computers
	for m in _meshes.size():
		var list: Array = pt.xforms[m]
		if list.is_empty():
			continue
		var pair := []
		for far in [false, true]:
			if far and m >= _far_meshes.size():
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = _far_meshes[m] if far else _meshes[m]
			mm.instance_count = list.size()
			for i in list.size():
				mm.set_instance_transform(i, list[i])
				mm.set_instance_color(i, colour_at((list[i] as Transform3D).origin))
			mm.visible_instance_count = int(list.size() * float(share[0]))
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.material_override = _mats[m]
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if m >= MODELS.size():  # already a low-detail mesh
				mmi.visibility_range_end = float(share[1])
				mmi.visibility_range_end_margin = 3.0
			elif far:
				mmi.visibility_range_begin = NEAR
				mmi.visibility_range_begin_margin = 1.0
				mmi.visibility_range_end = float(share[1])
				mmi.visibility_range_end_margin = 4.0
			else:
				mmi.visibility_range_end = NEAR
				mmi.visibility_range_end_margin = 1.0
			mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED  # (a fade draws them see-through: slow)
			add_child(mmi)
			pt.nodes.append(mmi)
			pair.append(mm)
		# onto the real rock once it's built (owner, Nov 18: "a lot of them are floating"); the patch keeps the new
		# places, and the far twin takes them too
		GroundSnap.add_batch(pt.nodes[pt.nodes.size() - pair.size()], {xforms = list}, -0.015, func() -> void:
			for mm2: MultiMesh in pair:
				for i in mini(list.size(), mm2.instance_count):
					mm2.set_instance_transform(i, list[i]))
	if is_instance_valid(ember): ember.undergrowth(pt, share)


## Colours in drifts (owner, Nov 19, round 2: "they're exactly the same... still white; I want them different
## colours"): neighbours share a colour, a little lighter or darker each. About a third stay ivory; the rest are
## golden amber, rust orange, dusty violet, pale teal, rose and olive.
const COLOURS := [Color(1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0), Color(1.0, 0.95, 0.85), Color(1.0, 0.7, 0.32),
	Color(0.95, 0.48, 0.28), Color(0.68, 0.52, 0.92), Color(0.5, 0.82, 0.92), Color(1.0, 0.6, 0.72), Color(0.78, 0.88, 0.42)]


static func colour_at(p: Vector3) -> Color:
	var cell := Vector2i(floori(p.x / 5.0), floori(p.z / 5.0))
	var h := absi(hash(cell)) % 1000
	var c: Color = COLOURS[h % COLOURS.size()]
	var v := 0.85 + 0.25 * float(absi(hash(Vector2i(roundi(p.x * 10.0), roundi(p.z * 10.0)))) % 100) / 100.0
	return Color(c.r * v, c.g * v, c.b * v)


## Rock dug or fallen in: the tufts there go with it.
func _on_rock_changed(center: Vector3, radius: float) -> void:
	if not _built:
		return
	var r := radius + 0.4
	for kx in range(floori((center.x - r) / PATCH), floori((center.x + r) / PATCH) + 1):
		for kz in range(floori((center.z - r) / PATCH), floori((center.z + r) / PATCH) + 1):
			var key := Vector2i(kx, kz)
			if not _patches.has(key):
				continue
			var changed := false
			for m in _meshes.size():
				var keep := []
				for xf: Transform3D in _patches[key].xforms[m]:
					if xf.origin.distance_to(center) > r:
						keep.append(xf)
				if keep.size() != _patches[key].xforms[m].size():
					_patches[key].xforms[m] = keep
					changed = true
			if changed:
				_draw(key)


## Something stands here now (World.ground_taken): no tufts poking through it.
func clear_ground(center: Vector3, radius: float) -> void:
	if not _built:
		_taken.append([center, radius])
		return
	_on_rock_changed(center, radius)


## How many tufts there are (for tests and the log).
func count() -> int:
	var n := 0
	for key in _patches:
		for m in _meshes.size():
			n += _patches[key].xforms[m].size()
	return n
