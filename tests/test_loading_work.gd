extends TestCase


func test_floor_batches_match_serial_probes() -> void:
	var previous := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY)
	for seed_value in [42, 7, 1, 2024]:
		var cave := CaveMaker.new(seed_value)
		var walk := CaveWalk.new(cave)
		var serial := CaveWalk.new(cave)
		var center: Vector3 = cave.rooms[0].center
		var cells: Array[Vector3i] = []
		for i in range(-8, 9):
			var x := center.x + i
			var y := cave.find_floor(x, center.z, center.y).y
			for cutoff: float in [y, y - 0.25, y + 0.25, center.y - 2.5]:
				var limited := cave.find_floor(x, center.z, center.y, cutoff).y
				check(limited == y or (limited < cutoff and y < cutoff), "same placement decision")
			cells.append(Vector3i(floori(x / CaveWalk.CELL), 0, floori(center.z / CaveWalk.CELL)))
		walk._scan_frontier(cells, [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN])
		check(walk._cols.size() >= 8, "sampled a full batch")
		for c: Vector2i in walk._cols:
			check_eq(walk.floors(c), serial.floors(c), "same floor bits at %s" % c)
	CaveMaker.use_layout(previous)


func test_dungeon_static_shape_sharing() -> void:
	var body := StaticBody3D.new()
	var shapes := {}
	var box := AABB(Vector3.ZERO, Vector3.ONE)
	for i in 100:
		var t := Transform3D(Basis.IDENTITY, Vector3(i, 0, 0))
		DungeonBuild._add_boxes(body, "wood_test", t, box, shapes)
	DungeonBuild._add_boxes(body, "stone_test", Transform3D.IDENTITY.scaled(Vector3(2, 1, 1)), box, shapes)
	check_eq(body.get_child_count(), 101, "all colliders remain")
	check_eq(shapes.size(), 2, "one resource per size")
	var first := body.get_child(0) as CollisionShape3D
	var last := body.get_child(99) as CollisionShape3D
	var wide := body.get_child(100) as CollisionShape3D
	check(first.shape == last.shape and wide.shape != first.shape, "only identical sizes share")
	check_eq(last.position, Vector3(99.5, 0.5, 0.5), "placement")
	check_eq(wide.get_meta("surface"), "stone", "surface stays per collider")
	check_eq(last.get_meta("surface"), "wood", "wood stays wood")
	body.free()


func test_fade_copy_respects_instance_materials() -> void:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, BoxMesh.new().get_mesh_arrays())
	var original := StandardMaterial3D.new()
	mesh.surface_set_material(0, original)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.RED
	mi.set_surface_override_material(0, surface)
	var red := CameraFade.see_mesh(mesh, true, mi)
	check(red == CameraFade.see_mesh(mesh, true, mi), "reuse the same fade copy")
	var whole := StandardMaterial3D.new()
	whole.albedo_color = Color.BLUE
	mi.material_override = whole
	var blue := CameraFade.see_mesh(mesh, true, mi)
	check(red != blue, "separate overrides")
	check_eq(mesh.surface_get_material(0), original, "original unchanged")
	var reference := CameraFade.see_mesh(DungeonBuild._own_mesh(mi), true)
	check_eq(blue.surface_get_material(0), reference.surface_get_material(0), "whole override wins")
	mi.free()


func test_return_search_skips_unreachable_upper_ledge() -> void:
	var walker := CaveWalk.new(null)
	# Four metres up is too high to climb but low enough to drop back.
	for x in range(-2, 6):
		for z in range(-1, 2):
			walker._cols[Vector2i(x, z)] = PackedFloat32Array()
	for x in range(-1, 5):
		walker._cols[Vector2i(x, 0)] = PackedFloat32Array([0.0 if x <= 0 else 4.0])
	var start := Vector3i.ZERO
	var forward := walker.walk(start, false)
	var full := walker.walk(start, true)
	var restricted := walker.walk(start, true, {}, false, forward)
	check_eq(full.size(), 6, "the entire ledge can drop down")
	check_eq(restricted.size(), 2, "the return search skips the one-way ledge")
	for key in forward:
		check_eq(restricted.has(key), full.has(key), "same round trips")


func test_rejected_overlapping_shaft_restores_original_floor_samples() -> void:
	var previous := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY)
	var cave := CaveMaker.new(42)
	var walker := CaveWalk.new(cave)
	var center: Vector3 = cave.rooms[0].center
	var cell := Vector2i(floori(center.x / CaveWalk.CELL), floori(center.z / CaveWalk.CELL))
	var original := walker.floors(cell)
	var before := cave.segments.size()
	var pieces := [[center + Vector3.LEFT, center], [center, center + Vector3.RIGHT]]
	# Force a rejection by asking for an exit below the whole world.
	var exit := center + Vector3.RIGHT
	exit.y = CaveMaker.Y_MIN - 10.0
	check(not walker._try(pieces, center, exit), "impossible shaft rejected")
	check_eq(cave.segments.size(), before, "both trial pieces removed")
	check_eq(walker._cols.get(cell), original, "the floor is back without sampling again")
	check_eq(CaveWalk.new(cave).floors(cell), original, "same as a fresh scan")
	CaveMaker.use_layout(previous)
