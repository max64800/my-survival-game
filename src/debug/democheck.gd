extends Node
## F311 check: in the demo, a sealed dungeon's way in is shut (no gap to slip through) and says "in the full game";
## then the demo's end screen. Starts like "Test the dungeon", then takes pictures.
## Run:  godot --audio-driver Dummy --path . -- democheck demo=1 dungeon4 claude=demo_seal demoshots=/some/folder

var _main: Node
var _shots := "user://democheck"


func _ready() -> void:
	_main = get_parent()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("demoshots="):
			_shots = arg.trim_prefix("demoshots=")
	DirAccess.make_dir_recursive_absolute(_shots)
	_main.add_child.call_deferred(load("res://src/debug/dungeon_test_start.gd").new())
	_run.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	_main.take_screenshot(_shots.path_join(name + ".png"))


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 240.0:
		await _wait(0.25)
		waited += 0.25
	await _wait(4.0)
	Controls.set_captured(true)
	_main.hud.set_paused(false)
	var auth := GameAuthority.instance
	var db := DungeonBuild.instance
	var d: Dictionary = db.maker.dungeons[0]
	var lid := DungeonBuild.list_id(d)
	var mouth: Vector2 = d.map.mouth
	print("DEMOCHECK demo on: %s, dungeon %s sealed: %s" % [Demo.on(), lid, Demo.dungeon_sealed(lid)])
	# Rays from the cave into the way in: every one must stop at the seal (or the stone frame round it).
	var space := (_main.dwarf as Node3D).get_world_3d().direct_space_state
	var through := 0
	var face := float(mouth.y) + DungeonMap.FACE
	for x in [-1.6, -1.2, -0.8, -0.4, 0.0, 0.4, 0.8, 1.2, 1.6]:
		for y in [0.3, 0.9, 1.5, 2.1, 2.5]:
			var a := DungeonMap.to_world(d, Vector3(mouth.x + x, y, face + 1.5))
			var b := DungeonMap.to_world(d, Vector3(mouth.x + x, y, face - 2.0))
			var q := PhysicsRayQueryParameters3D.create(a, b, World.TERRAIN_LAYER)
			q.exclude = [(_main.dwarf as CollisionObject3D).get_rid()]
			if q.collide_with_bodies and space.intersect_ray(q).is_empty():
				through += 1
				print("DEMOCHECK gap at x %.1f y %.1f" % [x, y])
	print("DEMOCHECK rays through the way in: %d of 45" % through)
	print("DEMOCHECK unseal says: %s" % auth.keys.request_unseal(auth.local_peer_id(), lid))
	# Stand on the way in, 2 m outside the seal, looking at it.
	var dwarf: Dwarf = _main.dwarf
	var at := DungeonMap.to_world(d, Vector3(mouth.x, 0.4, face + 1.5))
	var inward := (DungeonMap.to_world(d, Vector3(mouth.x, 0, face - 1.0)) - DungeonMap.to_world(d, Vector3(mouth.x, 0, face + 1.0))).normalized()
	dwarf.set_physics_process(false)
	dwarf.global_position = at
	dwarf._yaw = atan2(-inward.x, -inward.z)
	dwarf._pitch = -0.1
	dwarf.model.rotation.y = dwarf._yaw + PI
	dwarf.set_physics_process(true)
	await _wait(2.0)
	await _shot("01_sealed_door")
	# Walk into it for 3 s: he must stay outside.
	var start := dwarf.global_position
	Input.action_press("move_forward")
	print("DEMOCHECK fly %s mask %d start local %s" % [dwarf.dev_fly, dwarf.collision_mask, DungeonMap.to_local(d, start)])
	for k in 6:
		await _wait(0.5)
		print("DEMOCHECK  t%.1f local %s" % [0.5 * (k + 1), DungeonMap.to_local(d, dwarf.global_position)])
	Input.action_release("move_forward")
	var gone_in := DungeonMap.to_local(d, dwarf.global_position).z < face - 1.0
	print("DEMOCHECK walked %.1f m; inside: %s" % [start.distance_to(dwarf.global_position), gone_in])
	await _shot("02_walked_into_it")
	# Turn round to see the signpost.
	dwarf._yaw += PI * 0.8
	await _wait(1.0)
	await _shot("03_signpost")
	auth.demo_end._ev_end.rpc("time")
	await _wait(1.0)
	await _shot("04_end_screen_time")
	print("DEMOCHECK world_state.demo_end = %s" % auth.world_state.get("demo_end", ""))
	get_tree().quit()
