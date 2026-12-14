extends TestCase


func test_bat_wings_drape_on_both_sides_of_a_slope() -> void:
	var scene := Node3D.new()
	tree.root.add_child(scene)
	var ground := StaticBody3D.new()
	ground.collision_layer = World.TERRAIN_LAYER
	scene.add_child(ground)
	ground.rotate_z(deg_to_rad(26.0))
	var surface := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8.0, 0.2, 8.0)
	surface.shape = box
	surface.position.y = -0.1
	ground.add_child(surface)

	var body := RigidBody3D.new()
	body.freeze = true
	body.position.y = 0.16
	scene.add_child(body)
	for side: float in [-1.0, 1.0]:
		var geometry := PlaneMesh.new()
		geometry.size = Vector2(0.9, 0.3)
		geometry.center_offset.x = side * geometry.size.x / 2.0
		var wing := MeshInstance3D.new()
		wing.name = "wing_left" if side < 0.0 else "wing_right"
		wing.position.x = side * 0.08
		wing.mesh = geometry
		body.add_child(wing)
	await tree.physics_frame
	await tree.physics_frame
	Ragdoll._drape(body)
	await tree.create_timer(0.6).timeout

	var ramp := Plane(ground.global_basis.y, ground.global_position)
	check_eq(body.get_meta("draped", 0), 2, "both wings drape")
	for wing: MeshInstance3D in body.find_children("wing*", "MeshInstance3D", false, false):
		var points := Ragdoll._sample_points(wing, 32)
		var tip := wing.global_transform * (wing.get_aabb().get_center() * 2.0)
		check_near(ramp.distance_to(tip), 0.0, 0.08, "%s reaches the sloped surface" % wing.name)
		for point in points:
			check(ramp.distance_to(wing.global_transform * point) >= -0.012, "%s stays above the ramp" % wing.name)
	scene.queue_free()
