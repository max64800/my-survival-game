extends TestCase
## F816 (owner, Nov 23: "climbing the stairs, the camera moves/flickers a little now and then"): the real dwarf, with
## his real camera, walks up two built flights of straight stairs and back down. The camera may not pop in and out.

var _root: Node3D


func _piece(id: String, pos: Vector3, rot := 0) -> PieceNode:
	var n: PieceNode = preload("res://src/build/piece_node.gd").new()
	n.piece = id
	n.family = "cut_stone"
	_root.add_child(n)
	n.global_position = pos
	n.rotation.y = Pieces.yaw_of(rot)
	return n


## Drives the real Dwarf along `path` by steering its view; logs [camera arm length, camera height, how see-through
## `watch` is, camera inside `watch`'s box] each frame.
func _drive(dwarf: Dwarf, path: Array, log: Array, watch: PieceNode = null) -> bool:
	var left := path.duplicate()
	var goal: Vector3 = left.pop_front()
	dwarf.bot_move = Vector2(0, -1)
	for f in 900:
		var to: Vector3 = goal - dwarf.global_position
		to.y = 0.0
		if to.length() < 0.3:
			if left.is_empty():
				dwarf.bot_move = Vector2.ZERO
				return true
			goal = left.pop_front()
			continue
		dwarf._yaw = atan2(-to.x, -to.z)
		await tree.physics_frame
		await tree.process_frame
		var inside := watch != null and Pieces.box(watch.piece, watch.global_position, 0).has_point(dwarf.camera.global_position)
		log.append([dwarf._cam_len, dwarf.camera.global_position.y, dwarf._cam_fade.faded(watch) if watch else 0.0, inside])
	dwarf.bot_move = Vector2.ZERO
	return false


func _count(log: Array) -> Array:
	var pops := 0
	var shake := 0.0
	for i in range(1, log.size()):
		pops += int(absf(log[i][0] - log[i - 1][0]) > 0.15)
		if i >= 2:  # (a jerk = the height's change itself changing suddenly)
			shake = maxf(shake, absf((log[i][1] - log[i - 1][1]) - (log[i - 1][1] - log[i - 2][1])))
	return [pops, shake]


func test_camera_stays_calm_on_built_stairs() -> void:
	Controls.setup()
	_root = Node3D.new()
	tree.root.add_child(_root)
	for z in [4, 2]:
		_piece("floor", Vector3(0, 0.75, z))
	var a := {piece = "stairs", pos = Vector3(0, 1, 0), rot = 0}
	_piece("stairs", a.pos)
	var t := Pieces.snap("stairs", Vector3(0, 2, 0), Vector3(0, 0.7, 0.7), 0.0, 0, 0.0, AABB(), a)
	var top := _piece("stairs", t.pos, t.rot)
	for z in [-4, -6, -8]:
		_piece("floor", Vector3(0, 4.75, z))
	var dwarf := Dwarf.new()
	_root.add_child(dwarf)
	dwarf.global_position = Vector3(0, 1.1, 3.5)
	for i in 20:
		await tree.physics_frame
	var up := []
	check(await _drive(dwarf, [Vector3(0, 0, -6.5)], up), "he walks up (at %s)" % dwarf.global_position)
	check(dwarf.global_position.y > 4.9, "up on the top floor (y %.2f)" % dwarf.global_position.y)
	var down := []
	check(await _drive(dwarf, [Vector3(0, 0, -2.0), Vector3(0, 0, 3.5)], down, top), "he walks back down")
	check(dwarf.global_position.y < 1.5, "down on the bottom floor (y %.2f)" % dwarf.global_position.y)
	var cu := _count(up)
	var cd := _count(down)
	print("STAIRS_CAMERA up pops %d shake %.3f | down pops %d shake %.3f" % [cu[0], cu[1], cd[0], cd[1]])
	check(cu[0] <= 1 and cd[0] <= 1, "the camera doesn't pop in and out (up %d, down %d)" % [cu[0], cd[0]])
	check(cu[1] < 0.03 and cd[1] < 0.03, "the camera height glides (worst jerk up %.3f, down %.3f m)" % [cu[1], cd[1]])
	var under := 0
	var fade := 0.0
	for f in down:
		under += int(f[3])
		fade = maxf(fade, f[2])
	print("STAIRS_CAMERA down: %d frames under the top flight, its fade up to %.2f" % [under, fade])
	check(under == 0 or fade > 0.2, "under the flight behind him, it turns see-through (%d frames under, fade %.2f)" % [under, fade])
	_root.free()
