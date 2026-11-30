class_name IronKingFade
extends Node
## The Iron King's ghost dissolve (F981, owner Nov 30: "he should dissipate into little tiny dots and then appear with
## little tiny dots, similar to ghosts"; and at the phase changes "he just disappears and appears, not like a ghost").
## Used by the Fade and Rush and both phase changes. Three parts, one after the other (shares of `secs`):
##   OUT   his armour turns see-through with a green glow, and hundreds of tiny dots leave his body (from where his
##         arms, legs, body, head and weapon are at that moment) and swirl up and away
##   FLY   he is gone; the dots fly to the new spot
##   IN    the dots gather into his shape there and he grows solid out of them, then they melt into him
## One MultiMesh = one draw call; every dot follows its own curve (the dungeon ghosts' way, Ghost._dots, but tinier and
## many more, in his size). The plan (every dot's curve and timing) is plain numbers: the 3D page replays it.

const DOTS := 460
const DOT := 0.065  ## m, a dot's size (2.8 cm could not be seen from a few steps away: Nov 30 robot pictures)
const OUT := 0.36
const FLY := 0.30
const IN := 0.34
const COLOR := Color(0.55, 1.0, 0.72)

var king: IronKing
var secs := 1.0
var plan := {}  ## {secs, out, fly, dots: [[p0, p1, p2, p3 (x, y, z each), leave, arrive, size], ...]}
var fade := 0.0  ## 0 = solid .. 1 = gone (the page records it)
var _mm: MultiMesh
var _glow: StandardMaterial3D
var _gone := false
var _on_gone: Callable


## Starts the dissolve: `on_gone` runs once he is fully gone (move him, swap his weapon there).
static func play(k: IronKing, to: Vector3, to_yaw: float, seconds: float, on_gone: Callable) -> IronKingFade:
	var f := IronKingFade.new()
	f.name = "IronKingFade"
	f.king = k
	f.secs = seconds
	f._on_gone = on_gone
	f.plan = _plan(k, to, to_yaw, seconds)
	k.get_parent().add_child(f)
	f._start()
	return f


static func _plan(k: IronKing, to: Vector3, to_yaw: float, seconds: float) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i((k.global_position * 10.0).round()))
	var from := k.global_position
	var turn := to_yaw - k.rotation.y
	var spots := _body_spots(k, rng)
	var dots := []
	var out := OUT * seconds
	var fly_end := (OUT + FLY) * seconds
	for i in spots.size():
		var start: Vector3 = spots[i]
		var rel := (start - from).rotated(Vector3.UP, turn)
		var end := to + rel
		var side := Vector3(rel.x, 0.0, rel.z)
		side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
		var p1 := start + side * rng.randf_range(0.3, 0.9) + Vector3.UP * rng.randf_range(0.2, 0.9)
		var p2 := end + side * rng.randf_range(0.3, 1.0) + Vector3.UP * rng.randf_range(0.3, 1.2)
		var h := clampf((start.y - from.y) / 2.6, 0.0, 1.0)
		var leave := out * clampf(0.1 + 0.75 * (1.0 - h) * rng.randf_range(0.6, 1.0) + rng.randf_range(0.0, 0.15), 0.0, 1.0)
		var arrive := fly_end + IN * seconds * rng.randf_range(0.0, 0.55)
		var big := DOT * rng.randf_range(0.6, 1.5)
		dots.append([_r(start.x), _r(start.y), _r(start.z), _r(p1.x), _r(p1.y), _r(p1.z), _r(p2.x), _r(p2.y), _r(p2.z),
			_r(end.x), _r(end.y), _r(end.z), snappedf(leave, 0.001), snappedf(arrive, 0.001), snappedf(big, 0.0001)])
	return {secs = seconds, out = OUT, fly = FLY, dots = dots}


static func _r(v: float) -> float:
	return snappedf(v, 0.001)


## Spots spread through his body as it stands now: his hurt bubbles (arms, legs, body, head: each a capsule round
## two bone points, more dots in the bigger ones) and his weapons' meshes.
static func _body_spots(k: IronKing, rng: RandomNumberGenerator) -> Array:
	var caps := []
	var total := 0.0
	if k.dm.hit_shapes:
		k.dm.hit_shapes.sync()  # (where his bones are this very frame: unsynced, every dot started at the world's middle)
		for p: HitShapes.Part in k.dm.hit_shapes.parts:
			if not p.read or not p.hurt:
				continue
			var a := p.pa + (p.pb - p.pa) * p.ta
			var b := p.pa + (p.pb - p.pa) * p.tb
			var w := (a.distance_to(b) + p.r) * p.r
			caps.append([a, b, p.r, w])
			total += w
	var tools := []
	var holders: Array = [k.dm.dwarf_rig.grip, k.dm.dwarf_rig.shield_grip] if k.dm.dwarf_rig else []
	for g: Node3D in holders:
		for mi: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
			if mi.is_visible_in_tree() and mi.mesh:
				tools.append(mi)
	var out := []
	for i in DOTS:
		if not tools.is_empty() and i % 6 == 0:  # (a sixth on his weapons)
			var mi: MeshInstance3D = tools[i / 6 % tools.size()]
			var bb := mi.get_aabb()
			out.append(mi.global_transform * (bb.position + bb.size * Vector3(rng.randf(), rng.randf(), rng.randf())))
			continue
		if caps.is_empty():
			out.append(k.global_position + Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(0.1, 2.5), rng.randf_range(-0.3, 0.3)))
			continue
		var pick := rng.randf() * total
		var c: Array = caps[-1]
		for cc: Array in caps:
			pick -= float(cc[3])
			if pick <= 0.0:
				c = cc
				break
		var on: Vector3 = (c[0] as Vector3).lerp(c[1], rng.randf())
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
		dir = dir.normalized() if dir.length() > 0.01 else Vector3.UP
		out.append(on + dir * float(c[2]) * sqrt(rng.randf()) * 0.95)
	return out


func _start() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = _dot_mesh()
	_mm.instance_count = (plan.dots as Array).size()
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# (it moves its dots itself: never cull it. The box is round HIM: round the world's middle, the dots 400 m up in
	# the moves test were never drawn)
	node.custom_aabb = AABB(king.global_position - Vector3(50, 50, 50), Vector3(100, 100, 100))
	add_child(node)
	node.top_level = true
	node.global_transform = Transform3D.IDENTITY
	_glow = StandardMaterial3D.new()
	_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_glow.albedo_color = Color(COLOR, 0.0)
	_step(0.0)
	var tw := create_tween()
	tw.tween_method(_step, 0.0, secs, secs)
	tw.tween_callback(_done)


## Where every dot is at `t` (s) and how see-through he is: the same numbers the 3D page uses (moves page: dotsAt).
func _step(t: float) -> void:
	var out := OUT * secs
	var back := (OUT + FLY) * secs
	if t < out:
		fade = smoothstep(0.0, out, t)
	elif t < back:
		fade = 1.0
	else:
		fade = 1.0 - smoothstep(back, secs, t)
	if t >= out and not _gone:
		_gone = true
		if _on_gone.is_valid():
			_on_gone.call()
	_see_through(fade)
	var dots: Array = plan.dots
	for i in dots.size():
		var d: Array = dots[i]
		var p := dot_at(d, t, i, secs)
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(d[14]) * (0.5 + 0.5 * p[1])), p[0]))
		_mm.set_instance_color(i, Color(COLOR.r, COLOR.g, COLOR.b, p[1]))


## One dot at time t: [where, how bright 0..1].
static func dot_at(d: Array, t: float, i: int, total: float) -> Array:
	var leave := float(d[12])
	var arrive := float(d[13])
	var u := clampf((t - leave) / maxf(arrive - leave, 0.01), 0.0, 1.0)
	var e := u * u * (3.0 - 2.0 * u)
	var k := 1.0 - e
	var p0 := Vector3(d[0], d[1], d[2])
	var p1 := Vector3(d[3], d[4], d[5])
	var p2 := Vector3(d[6], d[7], d[8])
	var p3 := Vector3(d[9], d[10], d[11])
	var pos := p0 * k * k * k + p1 * 3.0 * k * k * e + p2 * 3.0 * k * e * e + p3 * e * e * e
	var w := sin(u * PI) * 0.18  # (a little swirl on the way)
	pos += Vector3(sin(t * 9.0 + i), cos(t * 7.0 + i * 1.7), cos(t * 8.0 + i * 2.3)) * w
	var a := clampf((t - (leave - 0.12)) / 0.12, 0.0, 1.0)  # (they light up on his body just before they leave)
	if t > arrive:
		a *= 1.0 - clampf((t - arrive) / maxf(total - arrive, 0.01), 0.0, 1.0)  # (gathered: they melt into him)
	return [pos, a]


## His whole body and weapons see-through by `f`, glowing green in between. See-through layers pile up: the helmet,
## hair, ghost face and mist beard, or the apron, plates and chainmail, all blended over each other, so his head and
## skirt stayed dark and solid while the rest was gone (owner, page v4, Nov 30). So first a pass that only marks how
## near he is (depth, no colour) for every part, then the parts themselves: only the front layer shows (the 3D page's
## fix, `depth-only copy drawn first`).
func _see_through(f: float) -> void:
	if king == null or not is_instance_valid(king):
		return
	king.dm.visible = f < 0.995
	_glow.albedo_color = Color(COLOR, sin(f * PI) * 0.55)
	var front := _front()
	for n: Node in king.dm.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		g.transparency = f
		if g is MeshInstance3D:
			var mi := g as MeshInstance3D
			if f > 0.0 and mi.material_overlay == null:
				mi.material_overlay = front
			elif f <= 0.0 and mi.material_overlay == front:
				mi.material_overlay = null


## The depth-only pass (drawn before his see-through parts: lower render priority), with the green glow after it.
const FRONT_SHADER := """
shader_type spatial;
render_mode unshaded, depth_draw_always, cull_back, shadows_disabled;
void fragment() { ALBEDO = vec3(0.0); ALPHA = 0.0; }
"""
var _front_mat: ShaderMaterial


func _front() -> ShaderMaterial:
	if _front_mat == null:
		var sh := Shader.new()
		sh.code = FRONT_SHADER
		_front_mat = ShaderMaterial.new()
		_front_mat.shader = sh
		_front_mat.render_priority = Material.RENDER_PRIORITY_MIN
		_front_mat.next_pass = _glow
	return _front_mat


func _done() -> void:
	_see_through(0.0)
	fade = 0.0
	queue_free()


static var _dot: QuadMesh


## A tiny round glowing dot that always faces you.
static func _dot_mesh() -> QuadMesh:
	if _dot != null:
		return _dot
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 32
	tex.height = 32
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.4, Color(1, 1, 1, 0.9))
	tex.gradient = g
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # (mixed, not added: added light vanished on the pale floor)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = tex
	_dot = QuadMesh.new()
	_dot.size = Vector2.ONE
	_dot.material = mat
	return _dot
