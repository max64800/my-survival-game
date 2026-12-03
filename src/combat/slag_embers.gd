class_name SlagEmbers
extends Node3D
## Burning embers where a Slag Thrower's lump lands (F1061, owner Dec 2): a small glowing patch on the floor that
## smoulders a while. Like the bolt itself, every computer makes its own patch and only checks its own dwarf:
## stand in it and it burns you a little each second.

## F1080 (owner, Dec 2 2nd round: "embers that they leave have to stay for a while and have a bigger radius, a lot
## bigger"): 2 minutes (was 12 s) over 2 m round (was 0.9 m). At most MOST patches glow at once (the oldest goes out).
const LIFE := 120.0     ## s the embers glow
const RADIUS := 2.0     ## m: stand this close to the middle and you burn
const MOST := 14
const BITS := 64        ## coals in a patch
const EVERY := 1.0      ## s between burns
const DAMAGE := 4.0
const BURN := 15.0      ## fire buildup each burn
const HOT := Color(1.0, 0.42, 0.1)

var mgr: Node
var _left := LIFE
var _tick := 0.0
var _light: OmniLight3D
var _bits: Array[MeshInstance3D] = []
var burns := 0  ## (the tests count them)
static var _all: Array = []  ## every patch still glowing, oldest first (MOST)


## Drop a patch on the floor under `at` (a ray finds the floor; none within 3 m = no patch).
static func drop(parent: Node, manager: Node, at: Vector3) -> SlagEmbers:
	if parent == null or not parent.is_inside_tree():
		return null
	var space := parent.get_viewport().world_3d.direct_space_state
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.3, at + Vector3.DOWN * 3.0, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	var fl := space.intersect_ray(q)
	if fl.is_empty() or fl.normal.y < 0.6:  # (only on a floor, not up a wall)
		return null
	var e := SlagEmbers.new()
	e.mgr = manager
	parent.add_child(e)
	e.global_position = fl.position + Vector3.UP * 0.03
	_all = _all.filter(func(o) -> bool: return is_instance_valid(o) and not o.is_queued_for_deletion())
	_all.append(e)
	while _all.size() > MOST:
		var old: SlagEmbers = _all.pop_front()
		old._left = minf(old._left, 3.0)  # (it dims out over 3 s)
	return e


func _ready() -> void:
	# F1099 (owner, Dec 2: "a puddle of junk"): coals of three heats and black cinders, white-hot in the middle and
	# blacker toward the edge, some in little clumps; faceted lumps lying flat, sunk a little into the floor.
	var heats: Array[StandardMaterial3D] = []
	for c in [Color(1.0, 0.85, 0.45), HOT, Color(0.62, 0.16, 0.05)]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c.darkened(0.3)
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 2.6 if heats.is_empty() else 1.6
		m.roughness = 0.7
		heats.append(m)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.09, 0.08, 0.075)
	dark.roughness = 0.95
	var clumps: Array[Vector2] = [Vector2.ZERO]
	for k in 4:
		clumps.append(Vector2.from_angle(randf() * TAU) * randf_range(0.6, 1.4))
	for i in BITS:
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		var at: Vector2
		if i % 2 == 0:   # (half in the clumps, half scattered)
			at = clumps[i % clumps.size()] + Vector2.from_angle(randf() * TAU) * randf() * 0.35
		else:
			at = Vector2.from_angle(randf() * TAU) * sqrt(randf()) * RADIUS * 0.9
		var heat := at.length() / RADIUS + randf_range(-0.15, 0.15)
		var r := randf_range(0.04, 0.11) * (1.3 - 0.6 * clampf(heat, 0.0, 1.0))
		s.radius = r
		s.height = r * randf_range(0.8, 1.2)
		s.radial_segments = 5
		s.rings = 2
		m.mesh = s
		m.scale = Vector3(1.0, 0.7, 1.0)
		var hot := heat < 0.75
		m.material_override = (heats[0] if heat < 0.2 else heats[1] if heat < 0.5 else heats[2]) if hot else dark
		m.position = Vector3(at.x, r * 0.25, at.y)
		m.rotation = Vector3(randf() * 0.4, randf() * TAU, randf() * 0.4)
		add_child(m)
		if hot:
			_bits.append(m)
	_light = OmniLight3D.new()
	_light.light_color = HOT
	_light.light_energy = 1.4
	_light.omni_range = RADIUS + 1.5
	_light.position = Vector3.UP * 0.3
	GraphicsSettings.cheap_light(_light, 30.0)  # (F417, Dec 3: off smoothly when far away)
	add_child(_light)


func _physics_process(delta: float) -> void:
	step(delta)


## One step (tests call it straight). Returns false once the embers are out.
func step(delta: float) -> bool:
	_left -= delta
	if _left <= 0.0:
		queue_free()
		return false
	var fade := clampf(_left / 3.0, 0.0, 1.0)  # (the last 3 s they dim and go out)
	if _light:
		_light.light_energy = (1.2 + sin(_left * 13.0) * 0.25) * fade
	for b in _bits:
		b.scale = Vector3(1.0, 0.7, 1.0) * (0.6 + 0.4 * fade)
	_tick -= delta
	if _tick > 0.0:
		return true
	var auth = mgr.get("auth") if mgr != null and is_instance_valid(mgr) else null
	if auth == null:
		return true
	var me = auth.get_player(auth.local_peer_id())
	if me == null or not is_instance_valid(me.node):
		return true
	var feet: Vector3 = me.node.global_position
	var flat := Vector2(feet.x - global_position.x, feet.z - global_position.z).length()
	if flat <= RADIUS and absf(feet.y - global_position.y) < 0.8:
		_tick = EVERY
		burns += 1
		auth.hurt(auth.local_peer_id(), DAMAGE, {burn = BURN})
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.2, HOT, 5, 1.5)
	return true
