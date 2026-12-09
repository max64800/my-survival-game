class_name GolemSlamFx
extends RefCounted
## F1311 (owner Dec 9: "add the floor effects"): the Forge Golem's Two-Fist Slam as on his 3D page
## (journey/3d/forge_golem, `fx`): glowing cracks racing out over the floor, 16 floor slabs shoved up and tipped
## outward, hot flying rocks, rolling dust, sparks and a flash; then quake zones that crack and glow as a warning and
## burst with rock spikes. Only looks: every computer plays them on the slam (MonsterManager.golem_quake), and each
## computer judges only its own dwarf in a bursting zone (the `burst` callback), like the shock rings.
## Cracks are Decals, so they lie on any cave floor and never on the golem or the players (cull_mask).

const ZONES := 6            ## quake zones round him per slam (owner, round 6: "multiple zones ... not just one")
const ZONE_R := 1.3         ## m: a zone's crack, and how close to its middle a burst catches you
const ZONE_NEAR := 2.6      ## m from the fists the zones start ...
const ZONE_FAR := 5.2       ## ... and end
const ZONE_WARN := 0.7      ## s the first zone glows before it bursts (each next one 0.18 s later)
const ZONE_STEP := 0.18
const CRATER_R := 2.8       ## m: the big crack under his fists
const CRATER_LIFE := 5.5    ## s it glows, cools and fades
const SLABS := 16
const SLAB_SPEED := 4.6     ## m/s: the slabs heave up in a wave going out (page: delay = (r - 0.6) / 4.6)
const DEPTH := 2.0          ## m up and down a crack reaches (lies on slopes and steps)
const DECAL_MASK := 0xFFFFF & ~DwarfModel.VISUAL_LAYER  ## (on the floor only: not on him, not on you)
const SLAB_COL := Color(0.23, 0.17, 0.14)   ## (page 0x3b2c23)
const ROCK_COL := Color(0.43, 0.29, 0.21)   ## (page 0x6e4a36)
const DUST_COL := Color(0.54, 0.47, 0.4)
const FIRE := Color(1.0, 0.55, 0.15)

static var _dark: Array[Texture2D] = []
static var _glow: Array[Texture2D] = []
static var _slab_mesh: Array[ArrayMesh] = []
static var _spike_mesh: Array[ArrayMesh] = []
static var _slab_mat: StandardMaterial3D
static var _hot_mat: StandardMaterial3D


## The slam lands at `at` (where both fists hit the floor). `model` = his body (kept off the crack decals).
static func impact(parent: Node, at: Vector3, model: Node3D = null) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	_load()
	if model != null:
		keep_off_decals(model)
	crater(parent, at, CRATER_R, CRATER_LIFE)
	flash(parent, at, 9.0, 0.6)
	rocks(parent, at, 34, 1.1, 0.35)
	Fx.burst(parent, at + Vector3.UP * 0.15, FIRE, 40, 6.0, Vector3.UP, 75.0, false, 0.9)  # (sparks)
	Fx.dust(parent, at + Vector3.UP * 0.2, DUST_COL, 14, 1.4, Vector3(2.4, 0.3, 2.4))
	for i in SLABS:
		var r := randf_range(0.9, 2.2)
		slab(parent, at, i / float(SLABS) * TAU + randf() * 0.3, r, (r - 0.6) / SLAB_SPEED, 1.15)


## Where the quake zones go round `at` for this slam: the same on every computer (seeded by the golem and his spot),
## so a zone you see glowing is where it bursts for everyone. `yaw` = his facing. Returns [[spot, warn s], ...].
static func zone_spots(at: Vector3, yaw: float, seed_id: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_id, roundi(at.x), roundi(at.z)])
	var out := []
	for i in ZONES:
		var a := yaw + TAU * i / ZONES + 0.4 * rng.randf()
		var r := rng.randf_range(ZONE_NEAR, ZONE_FAR)
		out.append([at + Vector3(cos(a) * r, 0.0, sin(a) * r), ZONE_WARN + i * ZONE_STEP])
	return out


## A quake zone: the floor cracks and glows for `warn` s (get off!), little stones hop, then it bursts up with rock
## spikes. `burst` is called at the burst (the caller checks its own dwarf there).
static func quake_zone(parent: Node, spot: Vector3, warn: float, burst: Callable) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	_load()
	var d := _crack_decal(parent, spot, ZONE_R)
	var life := warn + 1.6
	d.scale = Vector3(0.35, 1.0, 0.35)
	var hops := [0.0]
	var boomed := [false]
	var tw := d.create_tween()
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(d):
			return
		if t < warn:  # the warning: the crack spreads and its glow pulses faster
			var w := t / warn
			var s := 0.35 + 0.65 * w
			d.scale = Vector3(s, 1.0, s)
			d.emission_energy = 0.6 + 2.2 * w * (0.55 + 0.45 * sin(t * 28.0))
			if t > hops[0]:
				hops[0] = t + 0.12
				Fx.burst(parent, spot + Vector3.UP * 0.05, ROCK_COL, 2, 1.6, Vector3.UP, 30.0, false, 0.6)
		elif not boomed[0]:
			boomed[0] = true
			d.scale = Vector3.ONE
			_zone_boom(parent, spot)
			if burst.is_valid():
				burst.call()
		else:  # cooling down after the burst
			var k := (t - warn) / (life - warn)
			d.emission_energy = 3.0 * pow(1.0 - k, 2.0)
			d.modulate.a = 1.0 if k < 0.6 else 1.0 - (k - 0.6) / 0.4, 0.0, life, life)
	tw.tween_callback(d.queue_free)


static func _zone_boom(parent: Node, spot: Vector3) -> void:
	flash(parent, spot, 3.0, 0.35)
	Fx.burst(parent, spot + Vector3.UP * 0.15, FIRE, 14, 4.0, Vector3.UP, 70.0, false, 0.7)
	rocks(parent, spot, 10, 0.8, 0.4)
	Fx.dust(parent, spot + Vector3.UP * 0.2, DUST_COL, 6, 1.0, Vector3(0.9, 0.2, 0.9))
	Sfx.play("dig_break", spot, 0.0, 0.8, 30.0)
	for i in randi_range(4, 6):
		var a := randf() * TAU
		var r := randf() * 0.7
		spike(parent, spot + Vector3(cos(a) * r, 0.0, sin(a) * r), randf_range(0.6, 1.4))


## Cracks race out across the floor, glow, cool, then fade.
static func crater(parent: Node, at: Vector3, radius: float, life: float) -> void:
	var d := _crack_decal(parent, at, radius)
	var tw := d.create_tween()
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(d):
			return
		var k := t / life
		var s := 0.2 + 0.8 * (1.0 - pow(1.0 - minf(1.0, t / 0.35), 3.0))
		d.scale = Vector3(s, 1.0, s)
		d.modulate.a = 1.0 if k < 0.7 else 1.0 - (k - 0.7) / 0.3
		d.emission_energy = 3.0 * pow(maxf(0.0, 1.0 - k * 1.25), 1.3) * (0.85 + 0.15 * sin(t * 17.0)), 0.0, life, life)
	tw.tween_callback(d.queue_free)


static func _crack_decal(parent: Node, at: Vector3, radius: float) -> Decal:
	var v := randi() % _dark.size()
	var d := Decal.new()
	d.texture_albedo = _dark[v]
	d.texture_emission = _glow[v]
	d.emission_energy = 3.0
	d.albedo_mix = 1.0
	d.size = Vector3(radius * 2.0, DEPTH, radius * 2.0)
	d.upper_fade = 0.3
	d.lower_fade = 0.3
	d.cull_mask = DECAL_MASK
	parent.add_child(d)
	d.global_position = at
	d.rotation.y = randf() * TAU
	return d


## A quick orange light where it hits, dying away.
static func flash(parent: Node, at: Vector3, energy: float, life: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.48, 0.16)
	l.omni_range = 10.0
	l.omni_attenuation = 1.5
	l.light_energy = energy
	l.shadow_enabled = false
	parent.add_child(l)
	l.global_position = at + Vector3.UP * 0.6
	var tw := l.create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(l):
			l.light_energy = energy * pow(1.0 - k, 2.0), 0.0, 1.0, life)
	tw.tween_callback(l.queue_free)


## Rocks flung up and out; `hot` of them still glowing from the forge under the floor.
static func rocks(parent: Node, at: Vector3, n: int, power: float, hot: float) -> void:
	var n_hot := roundi(n * hot)
	Fx.burst(parent, at + Vector3.UP * 0.15, ROCK_COL, n - n_hot, 5.5 * power, Vector3.UP, 60.0, false, 2.4)
	if n_hot <= 0:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = n_hot
	p.lifetime = 1.4
	p.explosiveness = 0.95
	p.randomness = 0.4
	p.direction = Vector3.UP
	p.spread = 60.0
	p.initial_velocity_min = 2.5 * power
	p.initial_velocity_max = 6.0 * power
	p.gravity = Vector3(0, -9.8, 0)
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	p.particle_flag_rotate_y = true
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.6
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(0.8, 1.0))
	shrink.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = shrink
	p.mesh = Fx._chunk()
	p.material_override = _hot_mat
	parent.add_child(p)
	p.global_position = at + Vector3.UP * 0.15
	p.emitting = true
	p.finished.connect(p.queue_free)


## A broken piece of floor shoved up and tipped outward, then sinking back (page `slab`).
static func slab(parent: Node, at: Vector3, a: float, r: float, delay: float, big := 1.0) -> void:
	var out := Vector3(cos(a), 0.0, sin(a))
	var base := at + out * r
	var mi := MeshInstance3D.new()
	mi.mesh = _slab_mesh[randi() % _slab_mesh.size()]
	mi.material_override = _slab_mat
	mi.visible = false
	parent.add_child(mi)
	var sz := Vector3(randf_range(0.3, 0.6), randf_range(0.24, 0.36), randf_range(0.25, 0.5)) * Vector3(big, 1.0, big)
	var tilt := randf_range(0.3, 0.75)
	var twist := randf_range(-0.2, 0.2)
	var yaw := Basis(Vector3.UP, -a)  # (its X points out from him, like the page)
	var hold := randf_range(1.6, 2.2)
	var tw := mi.create_tween()
	tw.tween_interval(delay)
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(mi):
			return
		mi.visible = true
		var up := 1.0 - pow(1.0 - minf(1.0, t / 0.12), 3.0)
		var down := maxf(0.0, (t - 1.7) / 0.9)
		var b := yaw * Basis(Vector3.RIGHT, twist) * Basis(Vector3.BACK, tilt * up)  # (tips its outer edge up)
		mi.global_transform = Transform3D(b.scaled(sz), base + Vector3.UP * (-0.4 + 0.44 * up - 0.5 * down * down)), 0.0, hold + 0.9, hold + 0.9)
	tw.tween_callback(mi.queue_free)


## A rock spike bursting up out of a quake zone, then sinking back (page `quake`).
static func spike(parent: Node, at: Vector3, h: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _spike_mesh[randi() % _spike_mesh.size()]
	mi.material_override = _slab_mat
	parent.add_child(mi)
	var w := randf_range(0.14, 0.26)
	var b := Basis.from_euler(Vector3(randf_range(-0.3, 0.3), randf() * TAU, randf_range(-0.3, 0.3))).scaled(Vector3(w, h, w))
	var up_dir := b.y.normalized()
	mi.global_transform = Transform3D(b, at - up_dir * h)
	var tw := mi.create_tween()
	tw.tween_method(func(t: float) -> void:
		if not is_instance_valid(mi):
			return
		var up := 1.0 - pow(1.0 - minf(1.0, t / 0.1), 3.0)
		var dn := maxf(0.0, (t - 0.9) / 0.7)
		mi.global_position = at + up_dir * (-h * 0.5 - 0.05 + h * 0.85 * up - h * dn * dn - h * 0.5), 0.0, 1.6, 1.6)
	tw.tween_callback(mi.queue_free)


## His body never gets the crack decals painted on it (they lie on the floor round his feet).
static func keep_off_decals(model: Node3D) -> void:
	if model.has_meta("off_decals"):
		return
	model.set_meta("off_decals", true)
	for mi: VisualInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		mi.layers = DwarfModel.VISUAL_LAYER


static func _load() -> void:
	if not _dark.is_empty():
		return
	for i in 3:
		_dark.append(load("res://assets/textures/fx/golem_crack_%d_dark.png" % i))
		_glow.append(load("res://assets/textures/fx/golem_crack_%d_glow.png" % i))
	_slab_mat = StandardMaterial3D.new()
	_slab_mat.albedo_color = SLAB_COL
	_slab_mat.roughness = 1.0
	_hot_mat = StandardMaterial3D.new()
	_hot_mat.albedo_color = Color(0.29, 0.16, 0.11)
	_hot_mat.emission_enabled = true
	_hot_mat.emission = Color(1.0, 0.35, 0.06)
	_hot_mat.emission_energy_multiplier = 1.6
	var rng := RandomNumberGenerator.new()
	rng.seed = 1311
	for i in 4:
		_slab_mesh.append(_make_lump(rng, 7, 0.0))
		_spike_mesh.append(_make_lump(rng, 6, 1.0))


## A jagged lump, flat shaded. `point` 0 = a flat slab (about 2 x 1 x 2 before scaling, middle at 0); 1 = a spike
## (base 1 wide at y 0, a ragged point at y 1).
static func _make_lump(rng: RandomNumberGenerator, n: int, point: float) -> ArrayMesh:
	var lo: Array[Vector3] = []
	var hi: Array[Vector3] = []
	var a0 := rng.randf() * TAU
	for k in n:
		var a := a0 + TAU * k / n + rng.randf_range(-0.25, 0.25)
		var r := rng.randf_range(0.75, 1.15)
		var d := Vector3(cos(a), 0.0, sin(a))
		if point > 0.5:
			lo.append(d * r * 0.5)
			hi.append(d * r * 0.18 + Vector3.UP * rng.randf_range(0.55, 0.7))
		else:
			lo.append(d * r + Vector3.DOWN * rng.randf_range(0.4, 0.55))
			hi.append(d * r * rng.randf_range(0.85, 0.95) + Vector3.UP * rng.randf_range(0.4, 0.55))
	var top := Vector3(rng.randf_range(-0.08, 0.08), 1.0, rng.randf_range(-0.08, 0.08)) if point > 0.5 else Vector3(0, rng.randf_range(0.5, 0.6), 0)
	var bottom := Vector3.ZERO if point > 0.5 else Vector3(0, -0.5, 0)
	var mid := (top + bottom) * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)  # (flat shaded: every face its own)
	for k in n:
		var j := (k + 1) % n
		for tri in [[lo[k], hi[k], hi[j]], [lo[k], hi[j], lo[j]], [hi[k], top, hi[j]], [lo[j], bottom, lo[k]]]:
			var a: Vector3 = tri[0]
			var b: Vector3 = tri[1]
			var c: Vector3 = tri[2]
			if (c - a).cross(b - a).dot((a + b + c) / 3.0 - mid) < 0.0:  # (Godot's front face: facing out)
				var sw := b
				b = c
				c = sw
			for v: Vector3 in [a, b, c]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()
