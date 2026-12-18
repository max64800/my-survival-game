class_name KingdomDoor
extends Node3D
## F1129 (owner, Dec 2): the Kingdom Door in the start hall's back wall (layout 23, CaveMaker "the start hall").
## The gate wall with its steps, the round door wheel (its own model, so it can open), the two king statues and the
## broken pillars, animated fire in the stair bowls and a soft glow on the crystal bowls. Built on every computer.
##
## Touch it (E): request -> the host starts the zone 1 quest (GameAuthority.request_touch_kingdom_door) -> everyone
## sees the title card. Opening (F1131, when the King's Key exists): the host sets world_state.kingdom_door = "open",
## every computer plays open(); a world loaded with it open shows it open at once. Sizes: docs/design/zone1-quest.md.

const GATE_MODEL := "res://assets/models/decor/kd_kingdom_door.glb"
const WHEEL_MODEL := "res://assets/models/decor/kd_door_wheel.glb"
const STATUE_MODEL := "res://assets/models/decor/kd_king_statue.glb"
const PILLAR_MODEL := "res://assets/models/decor/kd_pillar_broken.glb"
const STAIRS_MODEL := "res://assets/models/decor/kd_stairs_sealed.glb"  ## (F1131: the Great Hall's sealed way down to zone 2)
const KEY_MODEL := "res://assets/models/decor/kd_kings_key.glb"  ## (F1131, builds/kingdom_door.py kd_kings_key)

const SINK := 0.2  ## everything stands this far into the floor (the 1 m blocks make it +-0.17 m uneven)
const PUSH := 0.56  ## the wheel pushes back into the wall this far...
const ROLL := 7.4  ## ...then rolls this far to the right (+x) into the wall's slot
const WHEEL_R := 3.65  ## turning as it rolls: rotation = -distance / WHEEL_R
const WHEEL_ZC := 4.7  ## the wheel's middle above the gate's floor
## The opening, as the owner saw it on the page (seconds, smoothstep each): the key slides in, turns 90°, the wheel
## pushes back, then rolls away; the key is gone once the wheel moves.
const KEY_IN := Vector2(0.0, 1.2)
const KEY_TURN := Vector2(1.2, 1.8)
const WHEEL_PUSH := Vector2(2.0, 3.5)
const WHEEL_ROLL := Vector2(3.8, 8.8)
const KEY_GONE := 3.9
const OPEN_TIME := 8.8
const KEY_AT := Vector3(0.0, WHEEL_ZC - 2.57, 0.0)  ## the keyhole (the key slides from z 1.2 to 0.25)

const CRYSTAL_SPOTS := [Vector3(-3.95, 2.6, 2.05), Vector3(3.95, 2.6, 2.05)]
const FIRE_COLOR := Color(1.0, 0.62, 0.3)
const CRYSTAL_COLOR := Color(0.45, 0.8, 1.0)

static var instance: KingdomDoor

var _wheel: Node3D
var _wheel_body: StaticBody3D
var _key: Node3D
var _fire_lights: Array[OmniLight3D] = []
var _crystal_lights: Array[OmniLight3D] = []
var _t := 0.0
var _open_t := -1.0  ## -1 = shut; 0..OPEN_TIME = opening; past it = open
var great_hall := false  ## (F1131) this world has the Great Hall behind the door: dress it
var _seen_state := false  ## the first look at world_state: an already open door snaps open (a loaded world)
var _gate_bounds := AABB()


## The door for this world's start hall, or null if this cave has none (older layouts, test worlds).
static func make(maker: CaveMaker) -> KingdomDoor:
	if maker.start.is_empty() or not maker.start.has("gate"):
		return null
	var d := KingdomDoor.new()
	d.name = "KingdomDoor"
	d.transform = maker.gate_xform()
	d.great_hall = maker.start.get("great_hall", false)
	return d


## Is this collider part of the door (the gate wall, its wheel)? E on it touches the door.
static func is_door(collider: Object) -> bool:
	return collider is Node and (collider as Node).has_meta("kingdom_door")


func _enter_tree() -> void:
	instance = self


func _exit_tree() -> void:
	if instance == self:
		instance = null


func _ready() -> void:
	var gate := _model(GATE_MODEL, Vector3(0.0, -SINK, 0.0), 0.0)
	var body := _body(self, true)
	if gate:
		_add_trimesh(body, gate)
		for mesh: MeshInstance3D in gate.find_children("*", "MeshInstance3D", true, false):
			if mesh.mesh:
				_gate_bounds = _gate_bounds.merge(DungeonBuild._rel_xform(self, mesh) * mesh.get_aabb())
		for n: Node in gate.find_children("fire_spot_*", "", true, false):
			if n is Node3D:
				_add_fire(DungeonBuild._rel_xform(self, n as Node3D).origin)
	for c in CRYSTAL_SPOTS:
		_add_crystal_glow(c + Vector3(0.0, -SINK, 0.0))
	# The wheel: its own model and body (it moves when the door opens).
	_wheel = Node3D.new()
	_wheel.name = "Wheel"
	_wheel.position = Vector3(0.0, WHEEL_ZC - SINK, 0.0)
	add_child(_wheel)
	var wm := _model(WHEEL_MODEL, Vector3(0.0, -WHEEL_ZC, 0.0), 0.0, _wheel)
	_wheel_body = _body(_wheel, true)
	if wm:
		_add_trimesh(_wheel_body, wm)
	# The king statues (both looking straight out) and the broken pillars.
	var props := _body(self, false)
	for s in CaveMaker.HALL_STATUES:
		var m := _model(STATUE_MODEL, Vector3(s.x, -SINK + 0.05, s.y), s.z)
		if m:
			_add_box(props, m, Vector3(2.4, 5.4, 2.2), Vector3(s.x, -SINK, s.y), s.z)
	for s in CaveMaker.HALL_PILLARS:
		var m := _model(PILLAR_MODEL, Vector3(s.x, -SINK + 0.05, s.y), s.z)
		if m:
			_add_box(props, m, Vector3(3.0, 3.3, 1.9), Vector3(s.x, -SINK, s.y), s.z)
	if great_hall:
		_dress_great_hall(props)


## The gate and stairs are one interaction target. Use their bounds so a dwarf at either side can reach it.
func within_touch_range(chest: Vector3, reach: float) -> bool:
	var at := to_local(chest)
	return at.distance_to(at.clamp(_gate_bounds.position, _gate_bounds.end)) <= reach



## F1131: the Great Hall behind the door: four king statues facing the middle, the sealed stairs in the far wall
## (with its two crystal bowls) and fires at the statues' feet. CaveMaker carves the room and keeps it clear.
func _dress_great_hall(props: StaticBody3D) -> void:
	var fy := CaveMaker.GH_Y - SINK
	for s in CaveMaker.GH_STATUES:
		var m := _model(STATUE_MODEL, Vector3(s.x, fy + 0.05, s.y), s.z)
		if m:
			_add_box(props, m, Vector3(2.4, 5.4, 2.2), Vector3(s.x, fy, s.y), s.z)
		_add_fire(Vector3(s.x - signf(s.x) * 2.2, fy, s.y))
	var stairs := _model(STAIRS_MODEL, Vector3(0.0, fy, CaveMaker.GH_END), 0.0)
	if stairs:
		_add_trimesh(_body(self, false), stairs)
	for sx in [-1.0, 1.0]:
		_add_crystal_glow(Vector3(sx * 3.75, fy + 0.15, CaveMaker.GH_END + 0.95))


func _model(path: String, at: Vector3, turn: float, parent: Node3D = self) -> Node3D:
	if not ResourceLoader.exists(path):
		push_warning("KingdomDoor: missing model %s" % path)
		return null
	var m := (load(path) as PackedScene).instantiate() as Node3D
	preload("res://src/art/hand_wear.gd").dress(m)
	m.position = at
	m.rotation.y = turn
	parent.add_child(m)
	return m


## A body on the terrain layer (the pickaxe doesn't dig through it, RuinKit.GROUP). `door` = E on it touches the door.
func _body(parent: Node3D, door: bool) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = World.TERRAIN_LAYER
	body.collision_mask = 0
	body.add_to_group(RuinKit.GROUP)
	if door:
		body.set_meta("kingdom_door", true)
	parent.add_child(body)
	return body


## Exact shapes for the gate and its steps (you climb the steps; the wheel is solid until it rolls away).
func _add_trimesh(body: StaticBody3D, model: Node3D) -> void:
	for mi: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		var cs := CollisionShape3D.new()
		cs.shape = mesh.create_trimesh_shape()
		cs.transform = DungeonBuild._rel_xform(body.get_parent() as Node3D, mi as Node3D)
		cs.set_meta("surface", "stone")
		body.add_child(cs)


## A plain box round a statue or pillar (cheap; you bump into them, nothing more).
func _add_box(body: StaticBody3D, _model: Node3D, size: Vector3, at: Vector3, turn: float) -> void:
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	cs.position = at + Vector3.UP * size.y * 0.5
	cs.rotation.y = turn
	cs.set_meta("surface", "stone")
	body.add_child(cs)


## Real flickering flames in a fire bowl (the campfire's Fire) and a warm light that flickers with them.
func _add_fire(at: Vector3) -> void:
	var fire := Fire.new(0.9)
	fire.position = at
	add_child(fire)
	var l := OmniLight3D.new()
	GraphicsSettings.cheap_light(l, 60.0)
	l.light_color = FIRE_COLOR
	l.light_energy = 2.6
	l.omni_range = 16.0
	l.position = at + Vector3.UP * 0.9
	Darkness.mark(l)
	add_child(l)
	_fire_lights.append(l)


## The crystal bowls on the landing: a slow, soft blue glow.
func _add_crystal_glow(at: Vector3) -> void:
	var l := OmniLight3D.new()
	GraphicsSettings.cheap_light(l, 50.0)
	l.light_color = CRYSTAL_COLOR
	l.light_energy = 1.2
	l.omni_range = 7.0
	l.position = at + Vector3.UP * 0.7
	Darkness.mark(l)
	add_child(l)
	_crystal_lights.append(l)


func _process(delta: float) -> void:
	_t += delta
	for i in _fire_lights.size():
		var k := _t * 9.0 + float(i) * 2.3
		_fire_lights[i].light_energy = 2.6 + 0.35 * sin(k) + 0.2 * sin(k * 2.7 + 1.1) + 0.15 * sin(k * 5.3)
	for i in _crystal_lights.size():
		_crystal_lights[i].light_energy = 1.2 + 0.35 * sin(_t * 1.3 + float(i) * PI)
	_watch_state()
	if _open_t >= 0.0 and _open_t < OPEN_TIME:
		_open_t = minf(_open_t + delta, OPEN_TIME)
		_pose(_open_t)


## Every computer: has the host opened the door? (world_state is sent to everyone.) The first look snaps it.
func _watch_state() -> void:
	var auth := GameAuthority.instance
	if auth == null or _open_t >= 0.0:
		return
	var open := String(auth.world_state.get("kingdom_door", "")) == "open"
	if open:
		if _seen_state:
			open_door()
		else:
			_open_t = OPEN_TIME
			_pose(OPEN_TIME)
	_seen_state = true


## Plays the opening (key in, turn, push back, roll away right). Looks only: the host decides (world_state).
func open_door() -> void:
	if _open_t >= 0.0:
		return
	_open_t = 0.0
	if _key == null:
		_key = _make_key()


## Has the wheel rolled all the way away (the way in is clear)?
func is_open() -> bool:
	return _open_t >= OPEN_TIME


## The door at `t` seconds into the opening.
func _pose(t: float) -> void:
	var push := PUSH * _ease(t, WHEEL_PUSH)
	var roll := ROLL * _ease(t, WHEEL_ROLL)
	_wheel.position = Vector3(roll, WHEEL_ZC - SINK, -push)
	_wheel.rotation.z = -roll / WHEEL_R
	if _key:
		_key.visible = t < KEY_GONE
		_key.position = KEY_AT + Vector3(0.0, -SINK, lerpf(1.2, 0.25, _ease(t, KEY_IN)) - push)  # (in the wheel: it goes back with it)
		_key.rotation.z = -PI * 0.5 * _ease(t, KEY_TURN)
	if t >= OPEN_TIME and _wheel_body:
		_wheel_body.process_mode = Node.PROCESS_MODE_DISABLED  # (rolled into the wall: the way is open)


static func _ease(t: float, span: Vector2) -> float:
	return smoothstep(span.x, span.y, t)


## The King's Key in the keyhole (F1131).
func _make_key() -> Node3D:
	if not ResourceLoader.exists(KEY_MODEL):
		return null
	var k := (load(KEY_MODEL) as PackedScene).instantiate() as Node3D
	preload("res://src/art/hand_wear.gd").dress(k)
	k.name = "Key"
	k.visible = false
	add_child(k)
	return k


## What E shows when you look at the door.
func use_info() -> Dictionary:
	var auth := GameAuthority.instance
	if auth and String(auth.world_state.get("kingdom_door", "")) == "open":
		return {}
	var verb := "E to open with the King's Key" if auth and (auth.world_state.get("kings_key", false) or auth.world_state.get("king_key_dropped", false)) else "E to touch"
	return {kind = "kingdom_door", name = "The Kingdom Door · " + verb, kingdom_door = true}
