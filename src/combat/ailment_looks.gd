class_name AilmentLooks
extends Node3D
## F461 (owner OK'd Dec 4): you can SEE poison, fire and frost on a creature or another dwarf.
##  - Burning: small flames licking up its body, with sparks and a thin dark smoke (the campfire's Fire, smaller).
##  - Chilled: icicles hang off it (F1279) and frost flakes drift off it; more with every stack, plus a cold
##    blue-white tint. Frozen: a thick fringe of bigger icicles and a stronger tint.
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
	for f: Node3D in _flames:  # (flames lick up, whichever way his arm points)
		if is_instance_valid(f):
			f.global_basis = Basis.IDENTITY
	_tint_left -= delta
	if _tint_left <= 0.0:
		_tint_left = TINT_EVERY
		_update_tint()


# ------------------------------------------------------------------ the three looks

## F1294 (owner, Dec 8: "the fire on the playable dwarf needs to look better"; you picked flames on body parts): on a
## dwarf's bones (you, King's Guards) little fires lick up from his back, shoulders and arms, stuck to those bones so
## they move with him; flames always lick upward, and sparks and smoke stay behind in the air as he runs (a trail).
## Bone, how far along it, how far out (x his height), the way out (turns round from his back, or "side"), smoke.
const FIRE_SPOTS := [
	["spine_03", 0.5, 0.17, 0.0, true], ["clavicle_l", 0.85, 0.1, "side", false], ["clavicle_r", 0.85, 0.1, "side", false],
	["spine_01", 0.5, 0.17, 0.08, true], ["upperarm_l", 0.5, 0.07, "side", false], ["upperarm_r", 0.5, 0.07, "side", false],
	["lowerarm_l", 0.5, 0.06, "side", false], ["lowerarm_r", 0.5, 0.06, "side", false], ["spine_03", 0.9, 0.14, 0.9, false],
]
var _flames: Array = []  ## (dwarves) the little fires on his bones: turned upright every frame


func _make_burn() -> Node3D:
	var sk := _skeleton()
	if sk:
		return _make_burn_on(sk)
	var size := clampf(maxf(_box.size.x, _box.size.z) * 0.9, 0.35, 1.6)
	var f := Fire.new(size, true)
	f.position = _box.get_center() - Vector3.UP * _box.size.y * 0.15
	add_child(f)
	return f


## F1279 (owner, Dec 8: "the icicles that appear round you need a new look"; you picked hanging icicles): chunky
## icicles hang DOWN off it like off a frozen roof edge, each from a lumpy frost blob (chilled: 3 a stack, frozen: a
## thick fringe of bigger ones). On a dwarf's bones (you, King's Guards) they sit on the shoulders, arms, helmet brim,
## back and thighs, stuck to those bones so they swing along with you; other creatures get a fringe round their
## shoulders (and belly when frozen). Frost flakes drift off it either way.
## Where on a dwarf: bone, how far along it to its first child (0-1), how far out from it (x its height), and either
## "side" (straight out from the body's middle) or an angle round it (turns, from its right).
const OUT_K := 1.5  ## (dwarves are bulky: the armour stands this far out from the bones)
const ICE_SPOTS := [
	["clavicle_l", 0.9, 0.1, "side"], ["clavicle_r", 0.9, 0.1, "side"], ["Head", 0.5, 0.12, 0.25],
	["lowerarm_l", 0.55, 0.05, "side"], ["lowerarm_r", 0.55, 0.05, "side"], ["Head", 0.5, 0.12, 0.6],
	["upperarm_l", 0.35, 0.06, "side"], ["upperarm_r", 0.35, 0.06, "side"], ["spine_03", 0.6, 0.17, 0.75],
	["Head", 0.5, 0.12, 0.85], ["Head", 0.5, 0.12, 0.05], ["spine_03", 0.6, 0.17, 0.2],
	["thigh_l", 0.3, 0.07, "side"], ["thigh_r", 0.3, 0.07, "side"], ["spine_03", 0.6, 0.17, 0.3],
	["clavicle_l", 0.4, 0.08, 0.45], ["clavicle_r", 0.4, 0.08, 0.55], ["lowerarm_l", 0.2, 0.05, "side"],
	["lowerarm_r", 0.2, 0.05, "side"], ["Head", 0.5, 0.12, 0.42], ["Head", 0.5, 0.12, 0.72],
	["upperarm_l", 0.75, 0.055, "side"], ["upperarm_r", 0.75, 0.055, "side"], ["thigh_l", 0.6, 0.065, "side"],
	["thigh_r", 0.6, 0.065, "side"], ["spine_03", 0.2, 0.17, 0.75],
]


func _make_frost(stacks: int) -> Node3D:
	var crust := Node3D.new()
	crust.name = "Frost"
	add_child(crust)
	var frozen := stacks >= 6
	var rng := RandomNumberGenerator.new()
	rng.seed = 461
	var mat := _ice_mat(frozen)
	var count := ICE_SPOTS.size() if frozen else 3 * stacks
	var c := _box.get_center()
	var r := _box.size * 0.5
	var h := maxf(_box.size.y, 0.3)
	var big := clampf(h / 1.3, 0.4, 3.0) * (1.3 if frozen else 1.0)
	var sk := _skeleton()
	if sk:
		# Laid out on the pose his armour was built round (DwarfRig._bind_poses), in the skeleton's own space: each hangs straight down when he stands,
		# and swings along with its bone when he moves (stuck to it). Not on this frame's pose: that one moves.
		var atts := {}
		var sc := sk.global_basis.get_scale()
		var unit := Vector3.ONE / sc  # (the skeleton is scaled: metres into its space)
		for i in mini(count, ICE_SPOTS.size()):
			var spot: Array = ICE_SPOTS[i]
			var bone := sk.find_bone(spot[0])
			if bone < 0:
				continue
			var kids := sk.get_bone_children(bone)
			var rest := _pose_built(sk, bone)
			var from := rest.origin
			var to := _pose_built(sk, kids[0]).origin if kids.size() > 0 else from
			if kids.is_empty() or spot[0] == "Head":  # (above the head bone: its hair bones, or nothing; up to the brim)
				to = from + Vector3.UP * 0.3 * h * unit.y
			var at := from.lerp(to, spot[1])
			var out := Vector3(at.x, 0.0, at.z) if spot[3] is String else Vector3.RIGHT.rotated(Vector3.UP, TAU * float(spot[3]))
			out = out.normalized() if out.length() > 0.001 else Vector3.RIGHT
			var root := at + out * float(spot[2]) * h * OUT_K * unit  # (OUT_K: a little inside the armour, so it touches)
			if not atts.has(spot[0]):
				var att := BoneAttachment3D.new()
				crust.add_child(att)
				att.use_external_skeleton = true
				att.external_skeleton = att.get_path_to(sk)
				att.bone_name = spot[0]
				atts[spot[0]] = att
			var ice := _icicle(rng, mat, big)
			(atts[spot[0]] as Node3D).add_child(ice)
			var hang := Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(unit) * ice.basis, root)
			ice.transform = rest.affine_inverse() * hang
	else:
		# Not a dwarf: a fringe hanging off its shoulders (and its belly too when frozen), turning with it.
		for i in count:
			var ring := 0 if not frozen or i % 3 != 2 else 1
			var a := TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / maxf(float(count) * (0.67 if frozen else 1.0), 1.0)
			var y := c.y + r.y * (0.55 if ring == 0 else -0.05)
			var at := Vector3(c.x + cos(a) * r.x * 0.82, y, c.z + sin(a) * r.z * 0.82)
			var ice := _icicle(rng, mat, big * (1.0 if ring == 0 else 0.8))
			ice.position = at
			ice.rotation.y = rng.randf() * TAU
			crust.add_child(ice)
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


## One hanging icicle, `big` x a dwarf's: its frost blob at the top, its tip pointing straight down (a bit tilted).
func _icicle(rng: RandomNumberGenerator, mat: Material, big: float) -> MeshInstance3D:
	var s := MeshInstance3D.new()
	s.mesh = _icicle_mesh(rng.randi())
	s.material_override = mat
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var long := rng.randf_range(0.13, 0.26) * big
	var wide := rng.randf_range(0.05, 0.075) * big
	s.basis = Basis(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.0, 0.15)) \
		* Basis.from_scale(Vector3(wide, long, wide))
	return s


func _make_burn_on(sk: Skeleton3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Burning"
	add_child(root)
	_flames.clear()
	var h := maxf(_box.size.y, 0.3)
	var unit := Vector3.ONE / sk.global_basis.get_scale()
	var back := Vector3.BACK
	var model := _model()
	if model:  # (his back, in the skeleton's space: the dwarf faces his model's -Z)
		var b := sk.global_basis.inverse() * model.global_basis.z
		b.y = 0.0
		if b.length() > 0.001:
			back = b.normalized()
	var atts := {}
	for spot: Array in FIRE_SPOTS:
		var bone := sk.find_bone(spot[0])
		if bone < 0:
			continue
		var kids := sk.get_bone_children(bone)
		var pose := _pose_built(sk, bone)
		var at := pose.origin.lerp(_pose_built(sk, kids[0]).origin if kids.size() > 0 else pose.origin, spot[1])
		var out := Vector3(at.x, 0.0, at.z) if spot[3] is String else back.rotated(Vector3.UP, TAU * float(spot[3]))
		out = out.normalized() if out.length() > 0.001 else back
		var spot_at := at + out * float(spot[2]) * h * OUT_K * unit
		if not atts.has(spot[0]):
			var att := BoneAttachment3D.new()
			root.add_child(att)
			att.use_external_skeleton = true
			att.external_skeleton = att.get_path_to(sk)
			att.bone_name = spot[0]
			atts[spot[0]] = att
		var f := Fire.new(clampf(h * 0.42, 0.34, 1.0), spot[4])
		(atts[spot[0]] as Node3D).add_child(f)
		f.position = pose.affine_inverse() * spot_at
		_flames.append(f)
	return root


## Where `bone` stood when his armour was bound to it (DwarfRig._bind_poses), in the skeleton's space: the
## icicles sit on the armour there and keep that place on the bone in any pose.
static func _pose_built(sk: Skeleton3D, bone: int) -> Transform3D:
	var n: Node = sk
	while n != null and not n is DwarfRig:
		n = n.get_parent()
	if n is DwarfRig and bone < (n as DwarfRig)._bind_poses.size():
		return (n as DwarfRig)._bind_poses[bone]
	return sk.get_bone_global_rest(bone)


## Where the dwarf's bones are, if it has them (you and the King's Guards); not on other creatures' rigs.
func _skeleton() -> Skeleton3D:
	var root: Node3D = _model() if _model() else _host_body
	if root == null:
		return null
	for sk: Skeleton3D in root.find_children("*", "Skeleton3D", true, false):
		if sk.find_bone("clavicle_l") >= 0 and sk.find_bone("Head") >= 0:
			return sk
	return null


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


## A chunky hanging icicle, 1 wide and 1 long: a lumpy frost blob on top (sunk into the body, so it touches), then
## six nudged sides narrowing to a drip at the bottom. Frosty white up top, clear blue at the tip (painted in its
## vertex colours, no perfect shapes).
static func _icicle_mesh(seed_: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SIDES := 6
	# (height, width, colour) from the top down
	var rings := [[0.12, 0.75, Color(0.97, 0.99, 1.0)], [0.0, 1.0, Color(0.93, 0.97, 1.0)], [-0.22, 0.62, Color(0.82, 0.92, 1.0)],
		[-0.5, 0.36, Color(0.72, 0.87, 1.0)], [-0.78, 0.16, Color(0.66, 0.84, 1.0)]]
	var pts := []
	var lean := Vector2(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.12, 0.12))
	for k in rings.size():
		var ring := []
		var down := -float(rings[k][0])
		for i in SIDES:
			var a := TAU * i / SIDES + rng.randf_range(-0.2, 0.2)
			var w := float(rings[k][1]) * 0.5 * rng.randf_range(0.8, 1.15)
			ring.append(Vector3(cos(a) * w + lean.x * down, float(rings[k][0]) + rng.randf_range(-0.03, 0.03), sin(a) * w + lean.y * down))
		pts.append(ring)
	var top := Vector3(0, 0.2, 0)
	var tip := Vector3(lean.x + rng.randf_range(-0.04, 0.04), -1.0, lean.y + rng.randf_range(-0.04, 0.04))
	var tip_col := Color(0.62, 0.82, 1.0)
	for i in SIDES:
		var j := (i + 1) % SIDES
		_tri(st, top, pts[0][j], pts[0][i], rings[0][2], rings[0][2], rings[0][2])
		for k in rings.size() - 1:
			var ca: Color = rings[k][2]
			var cb: Color = rings[k + 1][2]
			_tri(st, pts[k][i], pts[k][j], pts[k + 1][i], ca, ca, cb)
			_tri(st, pts[k][j], pts[k + 1][j], pts[k + 1][i], ca, cb, cb)
		var cl: Color = rings[-1][2]
		_tri(st, pts[-1][i], pts[-1][j], tip, cl, cl, tip_col)
	st.generate_normals()
	return st.commit()


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	st.set_color(ca)
	st.add_vertex(a)
	st.set_color(cb)
	st.add_vertex(b)
	st.set_color(cc)
	st.add_vertex(c)


static func _ice_mat(frozen: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.98, 1.0, 0.9 if frozen else 0.85)
	m.vertex_color_use_as_albedo = true  # (F1279: frosty top, clear tip)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.15
	m.metallic_specular = 1.0
	m.rim_enabled = true
	m.rim = 1.0
	m.rim_tint = 0.1
	return m
