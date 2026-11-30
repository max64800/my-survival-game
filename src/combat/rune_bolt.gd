class_name RuneBolt
extends Node3D
## A glowing rune bolt a monster throws (the Barrow Keeper, F906, owner Nov 25: "a rune ghost who throws glowing rune
## bolts from a distance, so you must close in"). Built from the snail's spit (Monster._spit_fx), but it really flies:
## a straight line at the spot where you stood when he threw, at `speed` m/s. So you can step aside or roll; rock or a
## built piece (a pillar, a wall) stops it; a shield stops it completely (the attack's shield_stops).
##
## Co-op: every computer throws its own copy (MonsterManager.throw_bolt). Only looks, except on each computer the
## bolt checks that computer's own dwarf: touching him, it hands the blow to MonsterManager.bolt_hit, which judges it
## like any other blow (block, parry, dodge roll, armour). So it can also hit a friend standing in its way.
##
## Its look is drawn in code (no model): a pulsing dwarf rune (the breadcrumbs' rune lines, Breadcrumbs._glyph_tex),
## a soft glow round it, a small light, and a short trail of fading sparks.

const COLOR := Color(0.7, 0.85, 1.0)  ## (the thrower's colour is used when it has one)
const RANGE := 20.0  ## it flies this far, then fades
const TOUCH := 0.5  ## it hits a dwarf this close to his body's middle line (feet + 0.3 to + 1.5 m)
const SIZE := 0.42  ## the rune's width (m)
const SPARK_EVERY := 0.04

var mgr: Node  ## the MonsterManager that judges a hit on this computer's dwarf
var hit: Dictionary = {}
var vel := Vector3.ZERO
var color := COLOR
var _left := 1.0
var _spark_t := 0.0
var _rune: MeshInstance3D
var _done := false


func setup(manager: Node, blow: Dictionary, from: Vector3, velocity: Vector3, tint: Color = COLOR) -> void:
	mgr = manager
	hit = blow
	vel = velocity
	color = tint.lerp(Color.WHITE, 0.25)
	_left = RANGE / maxf(0.1, velocity.length())
	position = from
	_build()


func _build() -> void:
	_rune = _quad(SIZE, Breadcrumbs._glyph_tex(randi() % Breadcrumbs.GLYPHS.size(), false), 3.0)
	add_child(_rune)
	var glow := _quad(SIZE * 1.9, _soft_dot(), 1.2)
	add_child(glow)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.6
	light.omni_range = 3.5
	light.shadow_enabled = false
	add_child(light)


func _quad(width: float, tex: Texture2D, energy: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(width, width)
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.no_depth_test = false
	m.albedo_texture = tex
	m.albedo_color = Color(color.r * energy, color.g * energy, color.b * energy, 1.0)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


static var _dot: Texture2D


static func _soft_dot() -> Texture2D:
	if _dot == null:
		var n := 32
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var d := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				var a := clampf(1.0 - d, 0.0, 1.0)
				a *= a
				img.set_pixel(x, y, Color(a, a, a, a))
		_dot = ImageTexture.create_from_image(img)
	return _dot


func _physics_process(delta: float) -> void:
	step(delta)


## One step of flight (tests call it straight). Returns false once the bolt is spent.
func step(delta: float) -> bool:
	if _done:
		return false
	_left -= delta
	var from := global_position
	var to := from + vel * delta
	# 1. This computer's dwarf in the way?
	var me := _my_dwarf()
	if me != null and _touches(me, from, to):
		_done = true
		if mgr != null and is_instance_valid(mgr):
			mgr.bolt_hit(hit)
		_burst(me.global_position + Vector3.UP * 1.0)
		return false
	# 2. Rock or a built piece in the way: it shatters there.
	if is_inside_tree():
		var q := PhysicsRayQueryParameters3D.create(from, to, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
		var wall := get_world_3d().direct_space_state.intersect_ray(q)
		if not wall.is_empty():
			_done = true
			_burst(wall.position)
			return false
	global_position = to
	if _rune:
		var pulse := 1.0 + sin(_left * 30.0) * 0.12
		_rune.scale = Vector3(pulse, pulse, pulse)
	_spark_t -= delta
	if _spark_t <= 0.0 and is_inside_tree():
		_spark_t = SPARK_EVERY
		_spark(from)
	if _left <= 0.0:
		_done = true
		_burst(to)
		return false
	return true


func _my_dwarf() -> Node3D:
	if mgr == null or not is_instance_valid(mgr) or mgr.get("auth") == null:
		return null
	var ps = mgr.auth.get_player(mgr.auth.local_peer_id())
	return ps.node if ps != null and is_instance_valid(ps.node) else null


## Does the flight from `a` to `b` pass within TOUCH of the dwarf's body (a line from his knees to his head)?
static func _touches(dwarf: Node3D, a: Vector3, b: Vector3) -> bool:
	var lo := dwarf.global_position + Vector3.UP * 0.3
	var hi := dwarf.global_position + Vector3.UP * 1.5
	var pts := Geometry3D.get_closest_points_between_segments(a, b, lo, hi)
	return pts[0].distance_to(pts[1]) <= TOUCH


func _spark(at: Vector3) -> void:
	var s := _quad(SIZE * 0.55, _soft_dot(), 1.0)
	get_parent().add_child(s)
	s.global_position = at
	var t := s.create_tween()
	t.tween_property(s, "scale", Vector3.ONE * 0.1, 0.3)
	t.tween_callback(s.queue_free)


## It shatters: a puff of pale sparks, the crystal ring, then it's gone.
func _burst(at: Vector3) -> void:
	if is_inside_tree():
		Fx.burst(get_parent(), at, color, 14, 3.0)
		Sfx.play("crystal", at, -2.0, 0.8)
	queue_free()
