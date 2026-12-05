extends TestCase
## F791 (owner, Nov 23): a jump a little short of a ledge pulls the dwarf up onto it. A wall far too tall stays a wall.


func _try_ledge(height: float) -> float:
	Controls.setup()
	Controls.robot = true
	Controls.set_captured(true)
	var root := Node3D.new()
	tree.root.add_child(root)
	for b in [[Vector3(60, 1, 60), Vector3(0, -0.5, 0)], [Vector3(6, height, 4), Vector3(0, height / 2.0, -3.0)]]:
		var body := StaticBody3D.new()
		body.collision_layer = World.TERRAIN_LAYER
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = b[0]
		body.add_child(shape)
		body.position = b[1]
		root.add_child(body)
	var auth := GameAuthority.new()
	auth.drops_root = root
	root.add_child(auth)
	var dwarf := Dwarf.new()
	root.add_child(dwarf)
	dwarf.global_position = Vector3(0, 0.05, 0)
	auth.add_player(1, dwarf)
	for i in 20:
		await tree.physics_frame
	dwarf.bot_move = Vector2(0, -1)  # walk into the ledge (it's at -Z)...
	for i in 30:
		await tree.physics_frame
	dwarf.bot_jump = true  # ...and jump
	for i in 90:
		await tree.physics_frame
	var y := dwarf.global_position.y
	root.queue_free()
	return y


func test_a_jump_a_little_short_gets_pulled_up() -> void:
	var y := await _try_ledge(1.8)
	check(y > 1.7, "on top of a 1.8 m ledge (feet at %.2f m)" % y)


func test_a_tall_wall_is_not_climbed() -> void:
	var y := await _try_ledge(2.8)
	check(y < 0.5, "a 2.8 m wall stays a wall (feet at %.2f m)" % y)
