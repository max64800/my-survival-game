extends SceneTree
## Static dungeon geometry only, no save, actors or terrain.
## --disable-vsync --audio-driver Dummy --path . --script res://tools/dungeon_fps.gd -- claude=cellfps
## Optional arguments after -- e.g. map=cinderhold rooms=tool_crib,entry


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(1)
		return
	Engine.max_fps = 0
	var id := "hammerfall"
	var rooms := PackedStringArray()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("map="):
			id = arg.trim_prefix("map=")
		if arg.begins_with("rooms="):
			rooms = arg.trim_prefix("rooms=").split(",", false)
	if rooms.is_empty():
		rooms = PackedStringArray(["tool_door", "toolroom"] if id == "hammerfall" else ["entry"])
	var maps := DungeonMap.MAPS.filter(func(m): return m.id == id)
	if maps.is_empty():
		push_error("Unknown dungeon " + id)
		quit(1)
		return
	var d := DungeonMap.place(maps[0], Vector3(3, -25, 7), 0, 0.0)
	for area in rooms:
		if not DungeonMap.space_floor(d, area).is_finite():
			push_error("Unknown room " + area)
			quit(1)
			return
	var plan := DungeonBuild.load_plan(d.id)
	var scenes := []
	for compact in [false, true]:
		var db := DungeonBuild.new()
		db._build(d, plan, compact)
		var scene := db.get_child(0) as Node3D
		db.remove_child(scene)
		db.free()
		scene.visible = false
		root.add_child(scene)
		scenes.append(scene)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.current = true
	var lamp := OmniLight3D.new()
	lamp.omni_range = 12
	lamp.shadow_enabled = true
	lamp.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
	cam.add_child(lamp)
	print("CELL FPS ", root.size, " ", RenderingServer.get_video_adapter_name())
	for area in rooms:
		cam.position = DungeonMap.space_floor(d, area) + Vector3.UP * 1.6
		var direction := Vector3.FORWARD
		if id == "hammerfall":
			direction = Vector3.RIGHT if area == "tool_door" else Vector3.LEFT
		cam.look_at(cam.position + direction)
		var times := [[], []]
		var draws := [0, 0]
		var tris := [0, 0]
		for mode in [0, 1, 0, 1, 1, 0, 1, 0, 0, 1]:
			scenes[1 - mode].visible = false
			scenes[mode].visible = true
			for i in 8:
				await process_frame
			var prev := Time.get_ticks_usec()
			for i in 30:
				await process_frame
				var now := Time.get_ticks_usec()
				times[mode].append(now - prev)
				prev = now
			draws[mode] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			tris[mode] = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		for mode in 2:
			var samples: Array = times[mode].slice(30)
			samples.sort()
			var misses := samples.filter(func(us): return us * 60 > 1000000).size()
			print("CELL %s compact=%d draws=%d primitives=%d median=%.2fms p99=%.2fms worst=%.2fms over-budget=%d/%d" % [
				area, mode, draws[mode], tris[mode], samples[60] / 1000.0, samples[118] / 1000.0,
				samples.back() / 1000.0, misses, samples.size()])
	for scene in scenes:
		scene.queue_free()
	for i in 8:
		await process_frame
	quit()
