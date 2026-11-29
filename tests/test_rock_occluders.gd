extends TestCase
## F795 (owner, Nov 29): the invisible blocker boxes in the rock (occlusion culling). They may only ever sit in solid
## rock, never within 14 m of the camera (it can slip 8 m into rock behind the dwarf), and digging takes them away.

static var _world: World


## Blocker boxes for 200 m round the start, with the camera at the start.
func _make() -> RockOccluders:
	if _world == null:
		_world = World.new()
		tree.root.add_child(_world)
		_world.setup(42)
	var m := _world.maker
	var cam := Node3D.new()
	_world.add_child(cam)
	cam.global_position = m.spawn_point
	var occ := RockOccluders.new()
	occ.camera_override = cam
	_world.add_child(occ)
	var bounds: AABB = _world.terrain.bounds
	var c := m.spawn_point
	var area := AABB(Vector3(c.x - 100.0, bounds.position.y, c.z - 100.0), Vector3(200.0, bounds.size.y, 200.0))
	occ.build(m, _world, true, area)
	occ._process(0.0)  # puts the bubble round the camera
	return occ


func _done(occ: RockOccluders) -> void:
	_world.changed.disconnect(occ._on_rock_changed)
	occ.camera_override.queue_free()
	occ.queue_free()


## Shortest distance from p to a box [min, max].
func _dist(p: Vector3, box: Array) -> float:
	return p.clamp(box[0], box[1]).distance_to(p)


func test_boxes_sit_only_in_solid_rock() -> void:
	var t0 := Time.get_ticks_msec()
	var occ := _make()
	print("  (boxes made in %.1f s)" % ((Time.get_ticks_msec() - t0) / 1000.0))
	var m := _world.maker
	var boxes := occ.boxes()
	check(boxes.size() > 50, "there are blocker boxes round the start (%d)" % boxes.size())
	var air := 0
	var tried := 0
	for box: Array in boxes:
		var a: Vector3 = box[0]
		var b: Vector3 = box[1]
		var step := Vector3.ONE * 3.0
		var x := a.x
		while x <= b.x + 0.01:
			var y := a.y
			while y <= b.y + 0.01:
				var z := a.z
				while z <= b.z + 0.01:
					tried += 1
					if m.sdf_at(Vector3(x, y, z)) > 0.0:
						air += 1
					z += step.z
				y += step.y
			x += step.x
	check(tried > 1000, "checked many spots in the boxes (%d)" % tried)
	check_eq(air, 0, "no open air inside any blocker box (%d spots)" % tried)
	_done(occ)


func test_no_box_near_the_camera() -> void:
	var occ := _make()
	var cam := occ.camera_override
	var near := 0
	for box: Array in occ.boxes():
		if _dist(cam.global_position, box) < 12.0:
			near += 1
	check_eq(near, 0, "no box within 12 m of the camera")
	# The camera slips 8 m into the rock: the boxes there go too.
	cam.global_position += Vector3(8.0, 3.0, 0.0)
	occ._process(0.0)
	near = 0
	for box: Array in occ.boxes():
		if _dist(cam.global_position, box) < 10.0:
			near += 1
	check_eq(near, 0, "right after the move (one frame), no box within 10 m")
	while not occ.is_built():
		occ._process(0.0)
	near = 0
	for box: Array in occ.boxes():
		if _dist(cam.global_position, box) < 12.0:
			near += 1
	check_eq(near, 0, "no box within 12 m after the camera moved 8.5 m and the boxes caught up")
	_done(occ)


func test_digging_takes_the_boxes_away() -> void:
	var occ := _make()
	var boxes := occ.boxes()
	check(not boxes.is_empty(), "there are boxes")
	# Dig in the middle of the biggest box far from the camera.
	var best: Array = boxes[0]
	for box: Array in boxes:
		if (box[1] - box[0]).length() > (best[1] - best[0]).length():
			best = box
	var hole: Vector3 = (best[0] + best[1]) * 0.5
	_world.changed.emit(hole, 2.0)
	var hidden := 0
	for box: Array in occ.boxes():
		if _dist(hole, box) < 3.0:
			hidden += 1
	check_eq(hidden, 0, "the boxes by the new hole are hidden at once")
	occ._process(0.0)
	while not occ.is_built():
		occ._process(0.0)
	var near := 0
	var others := 0
	for box: Array in occ.boxes():
		if _dist(hole, box) < 4.0:
			near += 1
		else:
			others += 1
	check_eq(near, 0, "after the rebuild, still no box within 4 m of the hole")
	check(others > 0, "boxes farther away come back (%d)" % others)
	_done(occ)
