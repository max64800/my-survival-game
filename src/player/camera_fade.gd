class_name CameraFade
extends RefCounted
## F807 (owner, Nov 23, "best case"): a built piece between the camera and the dwarf turns see-through, so you
## always see him (the rock already does this with its speckle, F766). Each frame a fat invisible tube from the
## camera to his chest asks "which pieces are in here?". Those get the see-through paint (see_through.gdshaderinc):
## a CIRCLE round him on screen, almost fully clear in the middle and less and less clear toward the corners.
## Their "see_amount" fades in to DwarfFeel.CAM_BUILD_FADE; the rest fade back and get their own paint again.
## Only on your own screen: nothing is sent to the other players.

## The tube stops this far (m) short of his chest. (It was "85% of the way" until Nov 23: with the camera far back
## that left a metre out, so an upper floor right over his head stayed solid. The floor he stands on is kept
## solid by the floors-below-his-chest rule instead, and the paint never cuts anything behind him.)
const TUBE_STOP := 0.35
const MAX_HITS := 128
## The search over the whole screen may hand back this many. (It was 128 until Nov 23: in the Twin Gate the floors
## under him filled the list first, so some slabs over his head stayed solid, a different few each frame.)
const SCREEN_HITS := 4096
## Once something was in the way, keep the whole-screen circle on this long (s), so it doesn't blink off when the
## line from the camera slips through a gap between two slabs.
const HOLD := 0.4

static var _see_shader: Shader        ## the stand-in paint for two-sided models ...
static var _see_shader_one: Shader    ## ... and for one-sided ones
static var _swaps := {}               ## a model's own paint -> its see-through stand-in (shared by every piece)

## F766 (owner, Nov 23: "the camera also has this transparency like we have with our buildings in the dungeons"):
## a dungeon's walls are drawn in batches (one paint for every copy, DungeonBuild), so they wear the see-through
## paint all the time, at see_amount 0. When a dungeon wall is between the camera and him, all of them fade in together;
## the circle only clears what is in front of him round him on screen, so the rest looks the same.
static var _world_paints := []        ## WeakRefs to those paints
## F1146: [mesh, keep_low] -> its copy, made once (copying a mesh waits on the graphics card: ~2 s a dungeon on the Mac).
## Safe to share: a copy is never changed after it's made (its paints change, and those are shared anyway).
static var _seen_meshes := {}
static var _world_copies := {}        ## [a model's own paint, keep_low] -> its always-on see-through copy

var _faded := {}  ## PieceNode instance id -> [piece, how see-through it is now (0..1), _swap_in()'s answer]
var _world_hold := 0.0     ## seconds left of the dungeon walls' circle
var _world_amount := 0.0   ## how see-through the dungeon walls are now (0..1)
var _world_set := -1.0     ## the amount last handed to their paints
var _shape := CapsuleShape3D.new()
var _screen := ConvexPolygonShape3D.new()
var _hold := 0.0   ## seconds left of the whole-screen circle


## `from` = the camera, `to` = his chest. `exclude` = his own body. `cam` = the camera itself (tests leave it out):
## as soon as anything is in the way, EVERY piece on screen that is nearer than him gets the circle paint, so the
## circle runs smoothly across neighbouring pieces (owner, Nov 23: with only the pieces right on the line, the slabs
## next to it stayed solid and still hid him).
func update(world: World3D, from: Vector3, to: Vector3, delta: float, exclude: Array[RID] = [], on := true,
		cam: Camera3D = null) -> void:
	var want := {}
	var amount := DwarfFeel.CAM_BUILD_FADE
	if on and amount > 0.0 and world and from.distance_to(to) > 0.3:
		RenderingServer.global_shader_parameter_set("see_target", to)
		RenderingServer.global_shader_parameter_set("see_cam", from)
		RenderingServer.global_shader_parameter_set("see_shape", Vector3(DwarfFeel.CAM_CIRCLE_MIDDLE,
			DwarfFeel.CAM_CIRCLE_CORNERS, DwarfFeel.CAM_CIRCLE_SIZE))
		RenderingServer.global_shader_parameter_set("see_near", Vector2(DwarfFeel.CAM_NEAR_CLEAR, DwarfFeel.CAM_NEAR_SOLID))
		var blocking := _pieces_between(world, from, to.move_toward(from, TUBE_STOP), to.y, exclude)
		_hold = HOLD if not blocking.is_empty() else maxf(_hold - delta, 0.0)
		var walls := _world_between(world, from, to.move_toward(from, TUBE_STOP), to.y, exclude)
		_world_hold = HOLD if walls else maxf(_world_hold - delta, 0.0)
		if _hold > 0.0 and cam and cam.is_inside_tree():
			blocking.append_array(_pieces_on_screen(world, cam, to, exclude))   # (doubles drop out below)
		for p in blocking:
			want[p.get_instance_id()] = p
	else:
		_world_hold = 0.0
	for id in want:
		if not _faded.has(id):
			_faded[id] = [want[id], 0.0, _swap_in(want[id])]
	var step := delta * DwarfFeel.CAM_BUILD_FADE_SPEED
	_world_amount = move_toward(_world_amount, amount if _world_hold > 0.0 else 0.0, step)
	if _world_amount != _world_set:
		_world_set = _world_amount
		for w in _world_paints:
			var m := (w as WeakRef).get_ref() as ShaderMaterial
			if m:
				m.set_shader_parameter("see_amount", _world_amount)
	for id in _faded.keys():
		var entry: Array = _faded[id]
		if not is_instance_valid(entry[0]):   # (removed while faded: just forget it)
			_faded.erase(id)
			continue
		entry[1] = move_toward(entry[1], amount if want.has(id) else 0.0, step)
		_set_see_through(entry[2], entry[1])
		if entry[1] <= 0.0 and not want.has(id):
			_swap_out(entry[2])
			_faded.erase(id)


## How see-through this piece is right now (0 = solid). For tests.
func faded(p: Node) -> float:
	var entry: Array = _faded.get(p.get_instance_id(), [])
	return entry[1] if entry.size() > 1 else 0.0


## How see-through the dungeon walls are right now (0 = solid). For tests.
func world_faded() -> float:
	return _world_amount


## F766: a copy of `mesh` whose paints are always-on see-through paints (at 0 until a dungeon wall is in the way).
## `keep_low` = a floor: the part lower than his chest never fades.
static func see_mesh(mesh: Mesh, keep_low := false, instance: MeshInstance3D = null) -> Mesh:
	if mesh == null:
		return mesh
	var mkey := [mesh, keep_low]
	# Fold instance overrides into the fade copy. Duplicating the mesh once to
	# apply overrides and again to fade it caused an extra renderer readback.
	if instance:
		for s in mesh.get_surface_count():
			mkey.append(instance.get_active_material(s))
	if _seen_meshes.has(mkey):
		return _seen_meshes[mkey]
	var out := mesh.duplicate() as Mesh
	for s in out.get_surface_count():
		var own: Material = mkey[s + 2] if instance else out.surface_get_material(s)
		var key := [own, keep_low]
		if not _world_copies.has(key):
			var base := _see_version(own)
			var copy: ShaderMaterial = null
			if base:
				copy = base.duplicate() as ShaderMaterial
				copy.set_shader_parameter("keep_low", keep_low)
				copy.set_shader_parameter("see_amount", 0.0)
				_world_paints.append(weakref(copy))
			_world_copies[key] = copy
		if _world_copies[key]:
			out.surface_set_material(s, _world_copies[key])
		elif instance and own != out.surface_get_material(s):
			out.surface_set_material(s, own)
	var made := []
	var joined := MergedLook.merge(out, made)  # F1320: its plain paints joined into one part (far fewer draw calls)
	if joined:
		for p in made:
			_world_paints.append(weakref(p))
		out = joined
	_seen_meshes[mkey] = out
	return out


## Dungeon batches share their own fade values. Keep the joined paint and its
## detail shader, but never change a player-built piece when the room fades.
static var _finished_rooms := {}
static func room_copy(mesh: Mesh, low: bool) -> Mesh:
	var key := [mesh,low]
	if _finished_rooms.has(key): return _finished_rooms[key]
	var out := mesh.duplicate() as Mesh
	for i in out.get_surface_count():
		var m := _own_copy(out.surface_get_material(i))
		if not m: continue
		if "keep_low" in m.shader.code: m.set_shader_parameter("keep_low",low)
		m.set_shader_parameter("see_amount",0.)
		_world_paints.append(weakref(m))
		out.surface_set_material(i,m)
	_finished_rooms[key]=out
	return out


## F1320 (Dec 12): a built piece's look with its plain paints joined into one part (MergedLook): a brick wall drew
## 14-24 times, once per picture sheet, so a ruin of 300 pieces made thousands of draw calls. Its paints are the shared
## see-through stand-ins at 0 (they look the same as the model's own); a piece in the way gets its own copy of the
## joined paint (_own_copy), so it still fades on its own. Not one of the dungeon-wide paints. Made once per mesh.
static func piece_look(mesh: Mesh) -> Mesh:
	if mesh == null or not MergedLook.on:
		return mesh
	if _piece_looks.has(mesh):
		return _piece_looks[mesh]
	var out := mesh.duplicate() as Mesh
	for s in out.get_surface_count():
		var see := _see_version(out.surface_get_material(s))
		if see:
			out.surface_set_material(s, see)
	var joined := MergedLook.merge(out, [])
	_piece_looks[mesh] = joined if joined else mesh
	return _piece_looks[mesh]
static var _piece_looks := {}


## The see-through paint's shader: two-sided or one-sided (MergedLook tells its copies apart by these).
static func see_shader(two: bool) -> Shader:
	if not _see_shader:
		_see_shader = load("res://src/art/see_through.gdshader")
		_see_shader_one = Shader.new()
		_see_shader_one.code = _see_shader.code.replace("render_mode cull_disabled;", "render_mode cull_back;")
	return _see_shader if two else _see_shader_one


## Is a dungeon wall (or ceiling) in the tube from the camera to his chest? Floors below his chest don't count.
func _world_between(world: World3D, a: Vector3, b: Vector3, chest_y: float, exclude: Array[RID]) -> bool:
	var length := a.distance_to(b)
	if length < 0.05:
		return false
	var r := DwarfFeel.CAM_CIRCLE_TUBE
	_shape.radius = r
	_shape.height = length + r * 2.0
	var up := (b - a) / length
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _shape
	q.collision_mask = World.TERRAIN_LAYER
	q.exclude = exclude
	q.transform = Transform3D(Basis(side, up, side.cross(up)), (a + b) * 0.5)
	for hit in world.direct_space_state.intersect_shape(q, MAX_HITS):
		var body := hit.get("collider") as Node3D
		if body == null or not body.is_in_group(RuinKit.GROUP):
			continue
		var box := body.global_transform * PhysicsServer3D.body_get_shape_transform(hit.rid, int(hit.shape))
		if box.origin.y > chest_y - 0.3:
			return true
	return false


func _pieces_between(world: World3D, a: Vector3, b: Vector3, chest_y: float, exclude: Array[RID]) -> Array:
	var length := a.distance_to(b)
	if length < 0.05:
		return []
	var r := DwarfFeel.CAM_CIRCLE_TUBE
	_shape.radius = r
	_shape.height = length + r * 2.0
	var up := (b - a) / length   # (a capsule stands along its own y)
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	return _pieces_in(world, _shape, Transform3D(Basis(side, up, side.cross(up)), (a + b) * 0.5), chest_y, exclude,
		MAX_HITS, a)


## Every piece the camera sees nearer than him: a pyramid from the camera to the screen's corners at his distance.
func _pieces_on_screen(world: World3D, cam: Camera3D, chest: Vector3, exclude: Array[RID]) -> Array:
	var depth := -(cam.global_transform.affine_inverse() * chest).z
	if depth < 0.3:
		return []
	var size := cam.get_viewport().get_visible_rect().size
	var pts := PackedVector3Array([Vector3.ZERO])
	for c in [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]:
		pts.append(cam.project_position(c, depth) - cam.global_position)
	_screen.points = pts
	return _pieces_in(world, _screen, Transform3D(Basis(), cam.global_position), chest.y, exclude, SCREEN_HITS,
		cam.global_position)


func _pieces_in(world: World3D, shape: Shape3D, at: Transform3D, chest_y: float, exclude: Array[RID],
		most := MAX_HITS, cam := Vector3.INF) -> Array:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.collision_mask = PieceNode.PIECE_LAYER
	q.exclude = exclude
	q.transform = at
	var found := []
	var seen := {}
	for hit in world.direct_space_state.intersect_shape(q, most):
		var n := hit.get("collider") as Node
		if n and not (n is PieceNode) and n.get_parent() is PieceNode:
			n = n.get_parent()   # (a spiral stair's rail is its own small body, F781)
		# Floors and stairs below his chest stay solid (the floor he walks on, and the one in front of him).
		# (F816: unless the camera slipped in under it: the flight behind him on the way down.)
		var under := -INF
		if n is PieceNode and Pieces.box((n as PieceNode).piece, (n as Node3D).global_position, 0).grow(0.3).has_point(cam):
			under = cam.y
		if n is PieceNode and not (n as PieceNode).ghost and not seen.has(n) and CameraRoom.see_through(n, chest_y, under):
			seen[n] = true
			found.append(n)
	return found


## Give the piece's models their own copy of the see-through paint. Returns [what to put back, the copies].
static func _swap_in(p: Node) -> Array:
	var undo := []
	var mats := []
	for g in p.find_children("*", "MeshInstance3D", true, false):
		var mi := g as MeshInstance3D
		if mi.material_override:
			var see := _own_copy(mi.material_override)   # (code-made looks: the prop paint has the circle built in)
			if see:
				undo.append([mi, -1, mi.material_override])
				mats.append(see)
				mi.material_override = see
			continue
		if not mi.mesh:
			continue
		for s in mi.mesh.get_surface_count():
			var old := mi.get_surface_override_material(s)
			var see := _own_copy(old if old else mi.mesh.surface_get_material(s))
			if see:
				undo.append([mi, s, old])
				mats.append(see)
				mi.set_surface_override_material(s, see)
	return [undo, mats]


## A copy of the see-through version of this paint, for one piece. null = can't (left as is).
static func _own_copy(m: Material) -> ShaderMaterial:
	if m is ShaderMaterial and (m as ShaderMaterial).shader and "see_cut" in (m as ShaderMaterial).shader.code:
		return m.duplicate() as ShaderMaterial
	var see := _see_version(m)
	return see.duplicate() as ShaderMaterial if see else null


static func _swap_out(swap: Array) -> void:
	for u in swap[0]:
		if not is_instance_valid(u[0]):
			continue
		if u[1] < 0:
			(u[0] as MeshInstance3D).material_override = u[2]
		else:
			(u[0] as MeshInstance3D).set_surface_override_material(u[1], u[2])


## The see-through stand-in for a model's plain paint (same colour, picture and shine). null = can't (left as is).
static func _see_version(m: Material) -> Material:
	if not (m is StandardMaterial3D):
		return null
	if _swaps.has(m):
		return _swaps[m]
	var s := m as StandardMaterial3D
	if s.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or s.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL:
		return null
	if not _see_shader:
		_see_shader = load("res://src/art/see_through.gdshader")
		_see_shader_one = Shader.new()
		_see_shader_one.code = _see_shader.code.replace("render_mode cull_disabled;", "render_mode cull_back;")
	var see := ShaderMaterial.new()
	see.shader = _see_shader if s.cull_mode == BaseMaterial3D.CULL_DISABLED else _see_shader_one
	see.set_shader_parameter("albedo", s.albedo_color)
	see.set_shader_parameter("wear_kind", 0 if s.emission_enabled else preload("res://src/art/hand_wear.gd").medium(s.resource_name))
	see.set_shader_parameter("has_tex", s.albedo_texture != null)
	see.set_shader_parameter("albedo_tex", s.albedo_texture)
	see.set_shader_parameter("use_color", s.vertex_color_use_as_albedo)
	see.set_shader_parameter("uv_scale", s.uv1_scale)
	see.set_shader_parameter("uv_offset", s.uv1_offset)
	see.set_shader_parameter("roughness", s.roughness)
	see.set_shader_parameter("metallic", s.metallic)
	see.set_shader_parameter("specular", s.metallic_specular)
	see.set_shader_parameter("emission", s.emission if s.emission_enabled else Color.BLACK)
	see.set_shader_parameter("emission_energy", s.emission_energy_multiplier if s.emission_enabled else 0.0)
	_swaps[m] = see
	return see


static func _set_see_through(swap: Array, t: float) -> void:
	for m in swap[1]:
		(m as ShaderMaterial).set_shader_parameter("see_amount", t)
