extends SceneTree
## Isolated rendered tower benchmark. Run with --disable-vsync --resolution 1280x720
## --audio-driver Dummy --path . --script res://tools/tower_fps.gd -- claude=towerfps
## No save files. Compare repeated chest calculations with the live cache.


func _initialize() -> void:
	call_deferred("_run")


# Original still_needed scan. The eager default here is intentional. Both
# modes then use the same live inventory subtraction and panel refresh.
func _recount(plan: Array) -> Dictionary:
	var todo := []
	for i in plan.size():
		if not plan[i].built:
			todo.append(i)
	var need := {}
	for i in todo:
		var p: Dictionary = plan[i]
		var cost: Dictionary = p.get("cost", Pieces.cost(p.piece, p.family))
		for item in cost:
			need[item] = need.get(item, 0) + cost[item]
	return need


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Tower FPS requires a rendering device")
		quit(1)
		return
	Engine.max_fps = 0
	CaveMaker.use_layout(1101) # RuinTests watchtower, no full world planning
	var fixture := preload("res://tests/test_tower_rebuild_play.gd").new()
	fixture.tree = self
	var box: int = await fixture._tower()
	if box < 0:
		push_error("No tower chest")
		quit(1)
		return
	var auth := fixture.auth
	var b := auth.builder
	b.set_process(false) # hold the same construction stage for every sample
	var ruin: Dictionary = auth.world_state.ruins[str(box)]
	var center: Vector3 = ruin.origin + Vector3.UP * 4.0
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.position = center + Vector3(8, 3, 15)
	cam.look_at(center)
	cam.current = true
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	auth.storage.put(box, "plank_root", 5)
	var panel := BoxPanel.new()
	root.add_child(panel)
	panel.open(box)
	var site: Dictionary = b.sites[box]
	var expect := b.still_needed(box)
	print("TOWER ", root.size, " GPU ", RenderingServer.get_video_adapter_name(), " remaining ", expect)
	# Let terrain and shadows settle even when the first frames render very fast.
	var settle_until := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < settle_until:
		await process_frame
	var totals := [[], []]
	var cpu := [[], []]
	panel.set_process(false)
	for block in 32:
		var mode: int = [0, 1, 1, 0, 1, 0, 0, 1][block % 8]
		var last := Time.get_ticks_usec()
		for frame in 75:
			var start := Time.get_ticks_usec()
			if mode == 0:
				site.remaining_cost = _recount(site.plan)
			elif frame == 0:
				site.erase("remaining_cost")
			panel.refresh()
			if frame >= 5:
				cpu[mode].append(Time.get_ticks_usec() - start)
			await process_frame
			var now := Time.get_ticks_usec()
			if frame >= 5:
				totals[mode].append(now - last)
			last = now
		if not panel.visible or b.still_needed(box) != expect:
			push_error("Chest closed or price changed during measurement")
			quit(1)
			return
	for mode in 2:
		var samples: Array = totals[mode]
		samples.sort()
		cpu[mode].sort()
		print("TOWER ", "cached" if mode else "recount", " median panel us ", cpu[mode][cpu[mode].size() / 2])
		var elapsed := 0.0
		for dt in samples:
			elapsed += dt
		print("TOWER %s %.1f FPS median %.2f ms p95 %.2f ms draws %d" % [
			"cached" if mode else "recount", 1e6 * samples.size() / elapsed,
			samples[samples.size() / 2] * 0.001, samples[int(samples.size() * 0.95)] * 0.001,
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	panel.queue_free()
	await process_frame
	auth.get_parent().queue_free()
	for frame in 10:
		await process_frame
	quit()
