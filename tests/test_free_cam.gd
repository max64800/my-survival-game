extends TestCase
## F1137: the dev free camera (F4) hides the HUD and flies only the camera; F4 again gives the dwarf's camera back.


func test_free_cam_moves_only_the_camera_and_gives_it_back() -> void:
	Controls.setup()
	check(InputMap.has_action("dev_free_cam"), "the free camera has a key")
	var root := Node3D.new()
	tree.root.add_child(root)
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = World.TERRAIN_LAYER
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30, 1, 30)
	shape.shape = box
	floor_body.add_child(shape)
	floor_body.position = Vector3(0, -0.5, 0)
	root.add_child(floor_body)
	var dwarf := Dwarf.new()
	root.add_child(dwarf)
	dwarf.global_position = Vector3(0, 0.05, 0)
	var hud := CanvasLayer.new()  # (like the game's Hud)
	root.add_child(hud)
	await frames(3)
	var dwarf_at := dwarf.global_position
	var fc := FreeCam.new(dwarf, hud)
	root.add_child(fc)
	check(fc.cam.current, "the free camera is the one we look through")
	check(not dwarf.camera.current, "the dwarf's camera is off")
	check(not hud.visible, "the HUD hides")
	check(not dwarf.input_enabled, "the dwarf ignores the keys")
	check_near(fc.cam.global_position.distance_to(dwarf.camera.global_position), 0.0, 0.01, "it starts where the dwarf's camera was")
	var start := fc.cam.global_position
	for i in 30:
		fc.step(0.1, Vector2(0, -1), 1.0, true)  # forward + up, fast
	check(fc.cam.global_position.distance_to(start) > 20.0, "the camera flies away")
	await frames(2)
	check(dwarf.global_position.distance_to(dwarf_at) < 0.2, "the dwarf stays where he was")
	fc.leave()
	check(dwarf.camera.current, "back: the dwarf's camera again")
	check(hud.visible, "back: the HUD shows again")
	check(dwarf.input_enabled, "back: the dwarf listens to the keys again")
	root.queue_free()
	await frames(1)
