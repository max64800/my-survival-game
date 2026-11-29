class_name RockOccluders
extends Node3D
## F795 (owner, Nov 29): invisible blocker boxes inside solid rock, so the graphics card skips drawing caves,
## plants and creatures hidden behind rock (Godot's own occlusion culling: OccluderInstance3D + ArrayOccluder3D).
## The world is cut into 4 m cells. A cell is "deep" when it and the cells next to it can't hold open air, so the
## boxes stay at least 4 m inside the rock.
## The camera bubble: the camera may slip up to 8 m into rock behind the dwarf (F766, the rock fades there), so no
## box is ever within BUBBLE (14 m) of the camera: the owner's "safe: 12 m" choice, kept where it matters.
## (Keeping every box 12 m from every cave instead hid only 3% of things: most walls between caves are thinner.)
## Digging only ever makes boxes smaller: every "rock changed" message marks those cells as air, the cells next to
## them stop being deep, and that 32 m region's boxes are hidden at once and rebuilt. Filling rock back in never
## adds boxes (safe: less hiding, never wrong hiding).

const CELL := 4.0
const REGION := 8  ## cells per region along x and z (32 m): one OccluderInstance3D each
## A cell might hold air if the smooth cave shape at its middle is above this: half a cell's diagonal is 3.46 m.
## (Solid rock reads -6.)
const AIR_NEAR := -3.5
const BUBBLE := 14.0  ## no box closer than this to the camera (8 m camera + 4 m safety + 2 m it may move first)
const BUBBLE_MOVE := 2.0  ## the bubble follows the camera when it has moved this far
const SAFE := 10.0  ## a waiting region with a box this close to the camera is hidden (camera 8 m in rock + 2 m)
const BUILD_MS := 2  ## first build: at most this many ms of region-making per frame (no freeze while loading)

var _lo := Vector3.ZERO  ## world position of cell (0,0,0)'s corner
var _n := Vector3i.ZERO  ## cells along x, y, z
var _air := PackedByteArray()   ## 1 = open air may be in this cell
var _deep := PackedByteArray()  ## 1 = solid rock with no air in it or the 26 cells round it
var _regions := {}  ## Vector2i region -> OccluderInstance3D
var _dirty := {}  ## Vector2i regions waiting to be (re)built
var _early_digs: Array = []  ## digs that came while the cells were still being worked out
var _thread: Thread
var _built := false
var _bubble := Vector3.INF  ## where the camera was when the boxes near it were last taken out
var _checked := Vector3.INF  ## where the camera was at the last safety check
var plan_ms := 0  ## how long the helper thread took (perfcheck prints it)
var worst_bubble_ms := 0.0  ## the slowest frame of box work so far (perfcheck prints it)
var camera_override: Node3D  ## (tests) use this instead of the viewport's camera


## Works the cells out on a helper thread (reads only the cave plan), then makes the boxes on the game's thread.
## `area` (tests): only this part of the world.
func build(maker: CaveMaker, world: World, blocking := false, area := AABB()) -> void:
	world.changed.connect(_on_rock_changed)  # from the start: digs (ruins, saved digs) during the build count too
	var b: AABB = world.terrain.bounds if area.size == Vector3.ZERO else area
	_lo = b.position
	_n = Vector3i((b.size / CELL).ceil())
	if blocking:
		_finish(_plan(maker))
		while not _dirty.is_empty():
			var r: Vector2i = _dirty.keys()[0]
			_dirty.erase(r)
			_rebuild(r)
		return
	_thread = Thread.new()
	_thread.start(func() -> void:
		var plan := _plan(maker)
		_finish.call_deferred(plan))


## True once every region has its boxes.
func is_built() -> bool:
	return _built and _dirty.is_empty()


func box_count() -> int:
	var n := 0
	for occ: OccluderInstance3D in _regions.values():
		if occ.occluder:
			n += (occ.occluder as ArrayOccluder3D).indices.size() / 36
	return n


func _exit_tree() -> void:
	if _thread and _thread.is_started():
		_thread.wait_to_finish()


## (helper thread) Which cells may hold air, and which are deep rock. Touches no nodes.
func _plan(maker: CaveMaker) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var air := PackedByteArray()
	air.resize(_n.x * _n.y * _n.z)
	var half := Vector3.ONE * CELL * 0.5
	for z in _n.z:
		for y in _n.y:
			for x in _n.x:
				# (_smooth_at, not sdf_at: sdf_at keeps a main-thread-only memory of block corners)
				if maker._smooth_at(_lo + Vector3(x, y, z) * CELL + half) > AIR_NEAR:
					air[_i(x, y, z)] = 1
	var deep := _deep_from(air)
	return {air = air, deep = deep, ms = Time.get_ticks_msec() - t0}


## Deep = no air cell in the 3x3x3 cube round it: three sliding passes (along x, y, z), then flipped.
func _deep_from(air: PackedByteArray) -> PackedByteArray:
	var near := _spread(_spread(_spread(air, 0), 1), 2)
	var deep := PackedByteArray()
	deep.resize(near.size())
	for i in near.size():
		deep[i] = 1 - near[i]
	return deep


## 1 where this cell or the one either side of it along `axis` is 1.
func _spread(src: PackedByteArray, axis: int) -> PackedByteArray:
	var out := src.duplicate()
	var step: int = [1, _n.x, _n.x * _n.y][axis]
	var count: int = _n[axis]
	var a1 := (axis + 1) % 3
	var a2 := (axis + 2) % 3
	var c := Vector3i.ZERO
	for u in _n[a1]:
		for v in _n[a2]:
			c[a1] = u
			c[a2] = v
			c[axis] = 0
			var i0 := _i(c.x, c.y, c.z)
			for k in count:
				var i := i0 + k * step
				if src[i] == 1:
					if k > 0:
						out[i - step] = 1
					if k < count - 1:
						out[i + step] = 1
	return out


func _i(x: int, y: int, z: int) -> int:
	return x + _n.x * (y + _n.y * z)


## (game thread) Keeps the cells; the regions are made a few per frame in _process.
func _finish(plan: Dictionary) -> void:
	_air = plan.air
	_deep = plan.deep
	plan_ms = int(plan.ms)
	if _thread and _thread.is_started():
		_thread.wait_to_finish()
	_bubble = _camera_pos()
	for z in ceili(float(_n.z) / REGION):
		for x in ceili(float(_n.x) / REGION):
			_dirty[Vector2i(x, z)] = true
	_built = true
	for d: Array in _early_digs:
		_on_rock_changed(d[0], d[1])
	_early_digs.clear()


func _camera_pos() -> Vector3:
	if camera_override:
		return camera_override.global_position
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	return cam.global_position if cam else Vector3.INF


## Rock was dug (or filled): cells the change touches may hold air now, so they and the cells round them stop being
## deep. Their regions are hidden straight away and rebuilt.
@warning_ignore("integer_division")
func _on_rock_changed(center: Vector3, radius: float) -> void:
	if not _built:
		_early_digs.append([center, radius])
		return
	var top := _n - Vector3i.ONE
	var a := Vector3i(((center - Vector3.ONE * radius - _lo) / CELL).floor()).clamp(Vector3i.ZERO, top)
	var b := Vector3i(((center + Vector3.ONE * radius - _lo) / CELL).floor()).clamp(Vector3i.ZERO, top)
	for z in range(a.z, b.z + 1):
		for y in range(a.y, b.y + 1):
			for x in range(a.x, b.x + 1):
				_air[_i(x, y, z)] = 1
	var lo := (a - Vector3i.ONE).clamp(Vector3i.ZERO, top)
	var hi := (b + Vector3i.ONE).clamp(Vector3i.ZERO, top)
	var changed := false
	for z in range(lo.z, hi.z + 1):
		for y in range(lo.y, hi.y + 1):
			for x in range(lo.x, hi.x + 1):
				var i := _i(x, y, z)
				if _deep[i] == 1:
					_deep[i] = 0
					changed = true
	if not changed:
		return
	for rz in range(lo.z / REGION, hi.z / REGION + 1):
		for rx in range(lo.x / REGION, hi.x / REGION + 1):
			var r := Vector2i(rx, rz)
			var occ: OccluderInstance3D = _regions.get(r)
			if occ:
				occ.visible = false  # straight away, so nothing near the new hole can be hidden even for a frame
			_dirty[r] = true


func _process(_delta: float) -> void:
	if not _built:
		return
	var t := Time.get_ticks_usec()
	var cam := _camera_pos()
	if cam != Vector3.INF and (_bubble == Vector3.INF or cam.distance_to(_bubble) > BUBBLE_MOVE):
		var old := _bubble
		_bubble = cam
		# The regions the old and new bubble touch are redone first, a little each frame (one at once took 13 ms,
		# a stutter). Until then a box may be BUBBLE - BUBBLE_MOVE (12 m) from the camera, still safe.
		var redo := _bubble_regions(cam)
		if old != Vector3.INF:
			for r in _bubble_regions(old):
				if not r in redo:
					redo.append(r)
		for r: Vector2i in redo:
			_dirty.erase(r)
		var rest := _dirty
		_dirty = {}
		for r: Vector2i in redo:
			_dirty[r] = true
		_dirty.merge(rest)
	if cam != Vector3.INF and (_checked == Vector3.INF or cam.distance_to(_checked) > 0.5):
		_checked = cam
		_hide_too_close(cam)
	var t0 := Time.get_ticks_msec()
	while not _dirty.is_empty() and Time.get_ticks_msec() - t0 < BUILD_MS:
		var r: Vector2i = _dirty.keys()[0]
		_dirty.erase(r)
		_rebuild(r)
	worst_bubble_ms = maxf(worst_bubble_ms, (Time.get_ticks_usec() - t) / 1000.0)


## Safety net while regions wait their turn: a region with a box closer than SAFE to the camera is hidden at once.
func _hide_too_close(cam: Vector3) -> void:
	for r: Vector2i in _bubble_regions(cam):
		var occ: OccluderInstance3D = _regions.get(r)
		if occ == null or not occ.visible or occ.occluder == null:
			continue
		var v := (occ.occluder as ArrayOccluder3D).vertices
		for k in range(0, v.size(), 8):
			if cam.clamp(v[k], v[k + 7]).distance_squared_to(cam) < SAFE * SAFE:
				occ.visible = false
				_dirty[r] = true
				break


## The regions within BUBBLE of `p` that have deep cells in reach (or boxes now).
@warning_ignore("integer_division")
func _bubble_regions(p: Vector3) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var a := Vector3i(((p - Vector3.ONE * BUBBLE - _lo) / CELL).floor())
	var b := Vector3i(((p + Vector3.ONE * BUBBLE - _lo) / CELL).floor())
	if b.x < 0 or b.z < 0 or a.x >= _n.x or a.z >= _n.z:
		return out
	a = a.clamp(Vector3i.ZERO, _n - Vector3i.ONE)
	b = b.clamp(Vector3i.ZERO, _n - Vector3i.ONE)
	for rz in range(a.z / REGION, b.z / REGION + 1):
		for rx in range(a.x / REGION, b.x / REGION + 1):
			out.append(Vector2i(rx, rz))
	return out


## Merges a region's deep cells (outside the camera bubble) into as few boxes as it can (grow along x, then z, then
## y) and hands them to Godot.
func _rebuild(r: Vector2i) -> void:
	var x0 := r.x * REGION
	var z0 := r.y * REGION
	var w := mini(REGION, _n.x - x0)
	var d := mini(REGION, _n.z - z0)
	# This region's cells that may get a box: deep, and not in the bubble round the camera.
	var ok := PackedByteArray()
	ok.resize(w * _n.y * d)
	var any := false
	for z in d:
		for y in _n.y:
			for x in w:
				if _deep[_i(x0 + x, y, z0 + z)] == 1 and not _in_bubble(x0 + x, y, z0 + z):
					ok[x + w * (y + _n.y * z)] = 1
					any = true
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	if any:
		for y in _n.y:
			for z in d:
				for x in w:
					if ok[x + w * (y + _n.y * z)] == 0:
						continue
					var ex := x + 1
					while ex < w and ok[ex + w * (y + _n.y * z)] == 1:
						ex += 1
					var ez := z + 1
					while ez < d and _all_ok(ok, w, x, ex, y, y + 1, ez, ez + 1):
						ez += 1
					var ey := y + 1
					while ey < _n.y and _all_ok(ok, w, x, ex, ey, ey + 1, z, ez):
						ey += 1
					for zz in range(z, ez):
						for yy in range(y, ey):
							for xx in range(x, ex):
								ok[xx + w * (yy + _n.y * zz)] = 0
					_add_box(verts, idx, _lo + Vector3(x0 + x, y, z0 + z) * CELL, _lo + Vector3(x0 + ex, ey, z0 + ez) * CELL)
	var occ: OccluderInstance3D = _regions.get(r)
	if verts.is_empty():
		if occ:
			occ.queue_free()
			_regions.erase(r)
		return
	if occ == null:
		occ = OccluderInstance3D.new()
		occ.name = "Rock%d_%d" % [r.x, r.y]
		add_child(occ)
		_regions[r] = occ
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(verts, idx)
	occ.occluder = shape
	occ.visible = true


func _all_ok(ok: PackedByteArray, w: int, x0: int, x1: int, y0: int, y1: int, z0: int, z1: int) -> bool:
	for z in range(z0, z1):
		for y in range(y0, y1):
			for x in range(x0, x1):
				if ok[x + w * (y + _n.y * z)] == 0:
					return false
	return true


## True when cell (x, y, z) comes within BUBBLE of the camera (where the bubble was last put).
func _in_bubble(x: int, y: int, z: int) -> bool:
	if _bubble == Vector3.INF:
		return false
	var mn := _lo + Vector3(x, y, z) * CELL
	var nearest := _bubble.clamp(mn, mn + Vector3.ONE * CELL)
	return nearest.distance_squared_to(_bubble) < BUBBLE * BUBBLE


## The 8 corners and 12 triangles of one box.
static func _add_box(verts: PackedVector3Array, idx: PackedInt32Array, a: Vector3, b: Vector3) -> void:
	var o := verts.size()
	for i in 8:
		verts.append(Vector3(b.x if i & 1 else a.x, b.y if i & 2 else a.y, b.z if i & 4 else a.z))
	for t in [0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 4, 1, 5, 4, 2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5]:
		idx.append(o + t)


## Every box Godot has right now, as [min corner, max corner] pairs (tests).
func boxes() -> Array:
	var out := []
	for occ: OccluderInstance3D in _regions.values():
		if not occ.visible or occ.occluder == null:
			continue
		var v := (occ.occluder as ArrayOccluder3D).vertices
		for k in range(0, v.size(), 8):
			out.append([v[k], v[k + 7]])
	return out
