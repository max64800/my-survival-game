class_name AilmentLooks
extends Node3D
## F461 (owner OK'd Dec 4): you can SEE poison, fire and frost on a creature or another dwarf.
##  - Burning: small flames licking up its body, with sparks and a thin dark smoke (the campfire's Fire, smaller).
##  - Chilled: a few ice shards grow on it and frost flakes drift off it; more with every stack, plus a cold
##    blue-white tint. Frozen: thick ice crust all over and a stronger tint.
##  - Poisoned: sickly green bubbles rise off it and green drops fall; more with every stack (1-3).
## Same feel as the screen edges (F799): embers and dark ash for fire, cracked ice for frost, green for poison.
## Only looks. The host decides who has what and tells everyone (MonsterManager._ev_ailments / _ev_dwarf_ailments),
## so every computer in co-op sees it.

const NODE_NAME := "AilmentLooks"
const TINT_EVERY := 0.25  ## how often the frost tint is put back after a hit flash took it off

var looks := {}  ## what it shows now: {"burn": 1, "chill": 1..4, "frozen": 1, "poison": 1..3}
var _box := AABB(Vector3(-0.3, 0.0, -0.3), Vector3(0.6, 1.2, 0.6))  ## its body, seen from its own feet
var _parts := {}  ## "burn" / "frost" / "poison" -> [key, Node3D]
var _tint: StandardMaterial3D
var _tint_left := 0.0
var _host_body: Node3D


## What a set of ailments looks like, small enough to send to everyone.
static func looks_of(a: Ailments) -> Dictionary:
	var out := {}
	if a == null:
		return out
	for k in ["burn", "chill", "poison"]:
		if a.has(k):
			out[k] = maxi(1, a.stacks_of(k))
	if a.has("frozen"):
		out["frozen"] = 1
	return out


## Show `l` on `body` (a creature or a dwarf). An empty `l` takes everything off again.
static func apply(body: Node3D, l: Dictionary) -> AilmentLooks:
	if body == null or not is_instance_valid(body):
		return null
	var node := body.get_node_or_null(NODE_NAME) as AilmentLooks
	if node == null:
		if l.is_empty():
			return null
		node = AilmentLooks.new()
		node.name = NODE_NAME
		body.add_child(node)
	node.show_looks(l)
	return node


## Clean up what came over the network: only the known kinds, sensible stack counts.
static func clean(l: Dictionary) -> Dictionary:
	var out := {}
	var most := {"burn": 1, "chill": 5, "frozen": 1, "poison": 3}
	for k in l:
		if most.has(k):
			out[k] = clampi(int(l[k]), 1, most[k])
	return out


func _ready() -> void:
	_host_body = get_parent() as Node3D
	_box = _measure(_host_body)


func show_looks(l: Dictionary) -> void:
	looks = clean(l)
	_set_part("burn", str(looks.get("burn", 0)), _make_burn)
	var frost := 6 if looks.has("frozen") else int(looks.get("chill", 0))
	_set_part("frost", str(frost), _make_frost.bind(frost))
	_set_part("poison", str(looks.get("poison", 0)), _make_poison.bind(int(looks.get("poison", 0))))
	_tint_left = 0.0
	_update_tint()
	if looks.is_empty():
		queue_free()


func _set_part(slot: String, key: String, make: Callable) -> void:
	var had: Array = _parts.get(slot, ["0", null])
	if had[0] == key:
		return
	if had[1] != null and is_instance_valid(had[1]):
		had[1].queue_free()
	_parts.erase(slot)
	if key != "0":
		_parts[slot] = [key, make.call()]


func _process(delta: float) -> void:
	if _host_body == null or not is_instance_valid(_host_body):
		return
	if _host_body.has_method("is_alive") and not _host_body.is_alive():
		_take_tint_off()
		queue_free()  # a dead creature stops burning (it turns to stone)
		return
	# The ice crust turns with the creature (its model turns, its body does not).
	var model := _model()
	var crust: Node3D = _parts.get("frost", ["0", null])[1]
	if crust and is_instance_valid(crust) and model:
		crust.rotation.y = model.rotation.y
	_tint_left -= delta
	if _tint_left <= 0.0:
		_tint_left = TINT_EVERY
		_update_tint()


# ------------------------------------------------------------------ the three looks

func _make_burn() -> Node3D:
	var size := clampf(maxf(_box.size.x, _box.size.z) * 0.9, 0.35, 1.6)
	var f := Fire.new(size, true)
	f.position = _box.get_center() - Vector3.UP * _box.size.y * 0.15
	add_child(f)
	return f


## Ice shards stuck all over it (chilled: a few, frozen: a thick crust) and frost flakes drifting down off it.
func _make_frost(stacks: int) -> Node3D:
	var crust := Node3D.new()
	crust.name = "Frost"
	add_child(crust)
	var frozen := stacks >= 6
	var rng := RandomNumberGenerator.new()
	rng.seed = 461
	var mat := _ice_mat(frozen)
	var shards := 26 if frozen else 3 * stacks
	var c := _box.get_center()
	var r := _box.size * 0.5
	for i in shards:
		# Mostly on the top and the sides (frost settles where it can), never under its belly.
		var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 1.0), rng.randf_range(-1, 1)).normalized()
		var at := c + d * r * 0.85
		var s := MeshInstance3D.new()
		s.mesh = _shard_mesh(rng.randi())
		s.material_override = mat
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var big := rng.randf_range(0.6, 1.2) * clampf(_k() * 0.16, 0.1, 0.4) * (1.25 if frozen else 1.0)
		s.position = at
		# The shard points outward from the body, a bit tilted.
		var out := (d + Vector3(rng.randf_range(-0.4, 0.4), 0.3, rng.randf_range(-0.4, 0.4))).normalized()
		s.basis = Basis(_turn_to(out)).scaled(Vector3.ONE * big)
		crust.add_child(s)
	var flakes := _particles(crust, 4 + 3 * stacks, 1.8)
	var pm := flakes.process_material as ParticleProcessMaterial
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = r * 0.9
	flakes.position = c
	pm.direction = Vector3.DOWN
	pm.spread = 30.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.2
	pm.gravity = Vector3(0, -0.35, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	pm.color_ramp = Fire._ramp([Color(0.9, 0.96, 1.0, 0.0), Color(0.88, 0.95, 1.0, 0.85), Color(0.8, 0.9, 1.0, 0.0)])
	flakes.draw_pass_1 = _blob(0.035 * _k(), Fire._soft_tex())
	return crust


## Green bubbles rising off it (they swell, then pop) and green drops falling.
func _make_poison(stacks: int) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Poison"
	add_child(holder)
	var c := _box.get_center()
	var r := _box.size * 0.5
	var bubbles := _particles(holder, 6 + 6 * stacks, 1.4)
	bubbles.position = c + Vector3.UP * r.y * 0.4
	var pm := bubbles.process_material as ParticleProcessMaterial
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(r.x, r.y * 0.6, r.z) * 0.9
	pm.direction = Vector3.UP
	pm.spread = 20.0
	pm.initial_velocity_min = 0.15
	pm.initial_velocity_max = 0.4
	pm.gravity = Vector3(0, 0.15, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.3 + 0.2 * stacks
	pm.scale_curve = Fire._curve([Vector2(0, 0.3), Vector2(0.85, 1.0), Vector2(1, 1.3)])
	pm.color_ramp = Fire._ramp([Color(0.55, 0.85, 0.25, 0.0), Color(0.5, 0.8, 0.2, 0.9), Color(0.45, 0.75, 0.18, 0.8), Color(0.6, 0.9, 0.3, 0.0)])
	bubbles.draw_pass_1 = _blob(0.09 * _k(), _bubble_tex())
	var drops := _particles(holder, 2 + 2 * stacks, 0.9)
	drops.position = c
	var dm := drops.process_material as ParticleProcessMaterial
	dm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	dm.emission_box_extents = Vector3(r.x, r.y * 0.3, r.z) * 0.8
	dm.direction = Vector3.DOWN
	dm.spread = 5.0
	dm.initial_velocity_min = 0.0
	dm.initial_velocity_max = 0.1
	dm.gravity = Vector3(0, -4.0, 0)
	dm.color_ramp = Fire._ramp([Color(0.3, 0.55, 0.1, 0.9), Color(0.25, 0.5, 0.08, 0.0)])
	drops.draw_pass_1 = _blob(0.045 * _k(), Fire._soft_tex())
	return holder


# ------------------------------------------------------------------ the frost tint

func _model() -> Node3D:
	if _host_body == null:
		return null
	var m = _host_body.get("model")
	return m if m is Node3D and is_instance_valid(m) else null


func _meshes() -> Array:
	var root: Node3D = _model() if _model() else _host_body
	if root == null:
		return []
	var out := []
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if not is_ancestor_of(mi):
			out.append(mi)
	return out


## A cold blue-white sheen over the whole body (stronger when frozen), or a sickly green one for poison. A hit flash
## borrows the same slot for a moment, so it's put back a few times a second.
func _update_tint() -> void:
	var want := 0.0
	var col := Color(0.78, 0.9, 1.0)
	if looks.has("frozen"):
		want = 0.4
	elif looks.has("chill"):
		want = 0.08 + 0.05 * int(looks.chill)
	elif looks.has("poison"):
		want = 0.1 + 0.05 * int(looks.poison)
		col = Color(0.4, 0.62, 0.15)
	if want <= 0.0:
		_take_tint_off()
		return
	if _tint == null:
		_tint = StandardMaterial3D.new()
		_tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_tint.roughness = 0.2
		_tint.metallic_specular = 0.9
		_tint.rim_enabled = true
		_tint.rim = 0.8
		_tint.rim_tint = 0.2
	_tint.albedo_color = Color(col, want)
	for mi: MeshInstance3D in _meshes():
		if mi.material_overlay == null:
			mi.material_overlay = _tint


func _take_tint_off() -> void:
	if _tint == null:
		return
	for mi: MeshInstance3D in _meshes():
		if mi.material_overlay == _tint:
			mi.material_overlay = null


func _exit_tree() -> void:
	_take_tint_off()


# ------------------------------------------------------------------ helpers

## Its body's size, from its own feet: the meshes it is made of, without its yaw (the crust turns with it).
func _measure(body: Node3D) -> AABB:
	if body == null:
		return _box
	var model := _model()
	var frame := body.global_transform
	if model:
		frame = frame * Transform3D(Basis(Vector3.UP, model.rotation.y), Vector3.ZERO)
	var inv := frame.affine_inverse()
	var box := AABB()
	var first := true
	for mi: MeshInstance3D in _meshes():
		if mi.mesh == null or not mi.visible:
			continue
		var b: AABB = inv * mi.global_transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if first or box.size.length() < 0.05 or box.size.length() > 20.0:
		return _box
	return box


## How big it is compared with a dwarf-sized creature (flakes and bubbles grow with it).
func _k() -> float:
	return clampf(maxf(_box.size.x, _box.size.z) / 0.8, 0.6, 3.0)


func _particles(parent: Node3D, amount: int, life: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(_box.position - Vector3.ONE * 1.5, _box.size + Vector3.ONE * 3.0)
	p.process_material = ParticleProcessMaterial.new()
	parent.add_child(p)
	return p


## A small camera-facing dot that covers (no glow: medieval, not sci-fi).
func _blob(s: float, tex: Texture2D) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(s, s)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.disable_receive_shadows = true
	q.material = m
	return q


static var _bubble: Texture2D

## A bubble: see-through middle, a bright rim, a little shine at the top.
static func _bubble_tex() -> Texture2D:
	if _bubble == null:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var d := Vector2(x - 15.5, y - 15.5).length() / 15.5
				var a := 0.0
				if d <= 1.0:
					a = 0.25 + 0.75 * smoothstep(0.65, 0.9, d) * (1.0 - smoothstep(0.92, 1.0, d))
				if Vector2(x - 11, y - 10).length() < 3.0:
					a = 1.0
				img.set_pixel(x, y, Color(1, 1, 1, a))
		_bubble = ImageTexture.create_from_image(img)
	return _bubble


## A chunky ice shard: a five-sided spike, every corner nudged a little (no perfect shapes), 1 tall.
static func _shard_mesh(seed_: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring: Array[Vector3] = []
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf_range(-0.25, 0.25)
		var w := rng.randf_range(0.14, 0.24)
		ring.append(Vector3(cos(a) * w, rng.randf_range(-0.05, 0.08), sin(a) * w))
	var tip := Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(0.8, 1.0), rng.randf_range(-0.08, 0.08))
	var root := Vector3(0, -0.25, 0)  # sunk into the body, so it touches
	for i in 5:
		var a := ring[i]
		var b := ring[(i + 1) % 5]
		st.add_vertex(a)
		st.add_vertex(tip)
		st.add_vertex(b)
		st.add_vertex(b)
		st.add_vertex(root)
		st.add_vertex(a)
	st.generate_normals()
	return st.commit()


static func _ice_mat(frozen: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.78, 0.9, 0.98, 0.85 if frozen else 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.15
	m.metallic_specular = 1.0
	m.rim_enabled = true
	m.rim = 1.0
	m.rim_tint = 0.1
	return m


## A turn that points a shard's tip (its +Y) along `dir`.
static func _turn_to(dir: Vector3) -> Quaternion:
	return Quaternion(Vector3.UP, dir.normalized())
