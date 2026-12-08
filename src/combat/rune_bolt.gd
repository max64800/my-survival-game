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
##
## look = "slag" (Emberdeep's Slag Thrower, F982 step 2b): a tumbling lump of glowing slag with a dark crust instead of
## the rune, thrown in a low arc (`gravity`) so it lands where you stood; a miss splashes and hisses on the floor.
##
## look = "gear" (the Hammerfall Works' Gearmaster, F984 step 4): a flat bronze gear spinning like a saw blade, its hub
## glowing (assets/models/dungeon/gear_bolt.glb). look = "roller": a big upright gear that rolls along the floor
## (gear_roller.glb, ROLL_HIGH up at its middle, following the floor): it hits a dwarf whose feet it rolls over, so
## jumping clears it.
##
## look = "hook" (the Chain Warden's Hook Throw, F1305): nothing of its own to see; the Warden's chain (WardenChain.fly)
## follows it, so his own hook flies at you with the chain paying out behind it. It hits like any bolt; a dwarf it
## hooks is dragged in (MonsterManager.ask_hook).

const COLOR := Color(0.7, 0.85, 1.0)  ## (the thrower's colour is used when it has one)
const RANGE := 20.0  ## it flies this far, then fades
const TOUCH := 0.5  ## it hits a dwarf this close to his body's middle line (feet + 0.3 to + 1.5 m)
const SIZE := 0.42  ## the rune's width (m)
const SPARK_EVERY := 0.04
const SLAG_GRAVITY := 7.0  ## m/s² pulling a slag lump down (an arc, not a straight line)
const SLAG_SIZE := 0.15  ## the lump's radius (m)
const ROLL_HIGH := 0.46  ## a rolling gear's middle over the floor (= its radius with the teeth)
const ROLL_TOUCH := 0.55  ## it rolls over feet this close (sideways) to its path
const ROLL_CLEAR := 0.55  ## feet this high over the floor are over it (a jump)
const ROLL_GROUNDED := 1.2  ## a dwarf standing on the ground this high over the gear's floor is still rolled over
const GEAR_MODELS := {"gear": "res://assets/models/dungeon/gear_bolt.glb", "roller": "res://assets/models/dungeon/gear_roller.glb"}

var mgr: Node  ## the MonsterManager that judges a hit on this computer's dwarf
var hit: Dictionary = {}
var vel := Vector3.ZERO
var color := COLOR
var look := "rune"  ## "rune", "slag", "gear", "roller" or "hook" (set before setup / _build)
var gravity := 0.0  ## m/s² down (a slag lump's arc)
var chase: Node3D  ## the dwarf it bends toward (homing > 0)
var homing := 0.0  ## degrees a second it can turn toward `chase` (owner, Dec 1, F1018: walking gets hit, running gets away)
var _left := 1.0
var _spark_t := 0.0
var _rune: Node3D
var _done := false


func setup(manager: Node, blow: Dictionary, from: Vector3, velocity: Vector3, tint: Color = COLOR) -> void:
	mgr = manager
	hit = blow
	vel = velocity
	color = tint.lerp(Color.WHITE, 0.25)
	_left = RANGE / maxf(0.1, velocity.length())
	position = from
	_build()
	if look == "roller" and Vector2(vel.x, vel.z).length() > 0.01:
		basis = Basis(Vector3.UP, atan2(vel.x, vel.z))  # (its axle across the way it rolls)


func _build() -> void:
	if look == "slag":
		_rune = _slag_lump()
	elif GEAR_MODELS.has(look):
		_rune = _gear()
	elif look == "hook":
		_rune = Node3D.new()  # (the Warden's own hook on his chain flies with it)
		add_child(_rune)
		return
	else:
		_rune = _quad(SIZE, Breadcrumbs._glyph_tex(randi() % Breadcrumbs.GLYPHS.size(), false), 3.0)
	add_child(_rune)
	if look != "roller":
		var glow := _quad(SIZE * (1.9 if not GEAR_MODELS.has(look) else 1.2), _soft_dot(), 1.2 if look == "rune" else 0.9)
		add_child(glow)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.6
	light.omni_range = 3.5
	light.shadow_enabled = false
	add_child(light)


## A gear (F984): the built model; the flying one lies flat (its axle, the model's x, turned upright).
func _gear() -> Node3D:
	var holder := Node3D.new()
	var ps := load(GEAR_MODELS[look]) as PackedScene
	if ps != null:
		var g := ps.instantiate() as Node3D
		holder.add_child(g)
		if look == "gear":
			g.rotation.z = PI / 2
	return holder


## A lump of hot slag: a squashed, lopsided ball, its glowing orange heart showing through a dark crust.
func _slag_lump() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = SLAG_SIZE
	sm.height = SLAG_SIZE * 1.7
	sm.radial_segments = 7  # (chunky, no perfect ball)
	sm.rings = 4
	mi.mesh = sm
	mi.scale = Vector3(1.15, 0.85, 1.0)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.22, 0.1, 0.05)
	m.roughness = 0.9
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 2.2
	m.rim_enabled = true  # (the crust's dark edge round the glow)
	m.rim = 0.6
	m.rim_tint = 0.0
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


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
	if homing > 0.0 and is_instance_valid(chase):
		var want := chase.global_position + Vector3.UP * 1.0 - from
		if want.length() > 1.5 and want.normalized().dot(vel.normalized()) > 0.0:  # (never turns back: once past you, it's gone)
			var ang := minf(vel.angle_to(want), deg_to_rad(homing) * delta)
			var axis := vel.cross(want)
			if axis.length() > 0.0001 and ang > 0.0:
				vel = vel.rotated(axis.normalized(), ang)
	vel.y -= gravity * delta
	var to := from + vel * delta
	# 1. This computer's dwarf in the way?
	if look == "roller" and is_inside_tree():  # it follows the floor (small steps, ramps), always ROLL_HIGH over it
		var fq := PhysicsRayQueryParameters3D.create(to + Vector3.UP * 0.7, to + Vector3.DOWN * 1.0,  # (F1262: rolls up bumps to 0.7 m; 0.4 burst it on a lumpy floor)
			 World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
		var fl := get_world_3d().direct_space_state.intersect_ray(fq)
		if not fl.is_empty():
			to.y = fl.position.y + ROLL_HIGH
	var me := _my_dwarf()
	if me != null and (_roll_touches(me, from, to) if look == "roller" else _touches(me, from, to)):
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
	if _rune and look == "slag":
		_rune.rotate(Vector3(0.6, 1.0, 0.3).normalized(), delta * 9.0)  # (it tumbles as it flies)
	elif _rune and look == "gear":
		_rune.rotate_y(delta * 20.0)  # (it spins like a saw)
	elif _rune and look == "roller":
		_rune.rotate_x(vel.length() / ROLL_HIGH * delta)  # (it rolls: its top goes forward)
	elif _rune:
		var pulse := 1.0 + sin(_left * 30.0) * 0.12
		_rune.scale = Vector3(pulse, pulse, pulse)
	_spark_t -= delta
	if _spark_t <= 0.0 and is_inside_tree() and look != "hook":
		_spark_t = SPARK_EVERY
		_spark(from)
	if _left <= 0.0:
		_done = true
		if look == "hook":
			queue_free()  # (out of chain: it just falls back, no clang in thin air)
		else:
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


## Does a rolling gear going from `a` to `b` roll over the dwarf's feet (near its path, feet not up in a jump)?
static func _roll_touches(dwarf: Node3D, a: Vector3, b: Vector3) -> bool:
	var feet := dwarf.global_position
	var floor_y := a.y - ROLL_HIGH
	# A dwarf standing on the ground is under it, even where the floor dips under the gear (F1262: a bumpy floor made a
	# standing dwarf look "jumping" to it); in the air, the feet must clear its top.
	var grounded: bool = dwarf is CharacterBody3D and (dwarf as CharacterBody3D).is_on_floor() and feet.y < floor_y + ROLL_GROUNDED
	if (feet.y > floor_y + ROLL_CLEAR and not grounded) or feet.y < floor_y - 0.8:
		return false
	var f := Vector3(feet.x, 0.0, feet.z)
	var p := Geometry3D.get_closest_point_to_segment(f, Vector3(a.x, 0.0, a.z), Vector3(b.x, 0.0, b.z))
	return p.distance_to(f) <= ROLL_TOUCH


## It shatters: a puff of pale sparks, the crystal ring, then it's gone.
func _burst(at: Vector3) -> void:
	if is_inside_tree() and (GEAR_MODELS.has(look) or look == "hook"):  # (a clang and a spray of sparks)
		Fx.burst(get_parent(), at, color, 12, 3.0)
		Sfx.play("shell_clank", at, -2.0, 1.2 if look == "gear" else 0.8)
	elif is_inside_tree() and look == "slag":  # (a splash of glowing drops, a thud and a hiss)
		Fx.burst(get_parent(), at, color, 18, 3.5)
		Fx.burst(get_parent(), at, Color(0.2, 0.18, 0.16), 6, 1.2)
		Sfx.play("thud", at, -2.0, 0.9)
		Sfx.play("beetle_hiss", at, -4.0, 1.4)
		SlagEmbers.drop(get_parent(), mgr, at - vel.normalized() * 0.3)  # (embers on the floor, F1061; a step back off a wall)
	elif is_inside_tree():
		Fx.burst(get_parent(), at, color, 14, 3.0)
		Sfx.play("crystal", at, -2.0, 0.8)
	queue_free()
