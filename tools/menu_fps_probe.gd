extends SceneTree
## F1364: does opening a menu cost frames, and what? Starts a world (saving OFF), stands still, then measures the
## same few seconds with no menu, then with each menu open: FPS, CPU time of the frame, the card's (GPU) time and
## how many things the card draws. Prints PROBE lines.
##   godot --audio-driver Dummy --path . --script res://tools/menu_fps_probe.gd -- claude=menu_fps seed=26776
var main: Node
var hud: Node


func _init() -> void:
	main = (load("res://src/main.tscn") as PackedScene).instantiate()
	main.set("_saving", false)
	root.add_child.call_deferred(main)
	_run.call_deferred()


func _measure(label: String, seconds := 4.0) -> Dictionary:
	for i in 30:
		await process_frame  # let the change settle
	var vp := root.get_viewport_rid()
	var cpu := []
	var gpu := []
	var proc := []
	var frames := 0
	var t0 := Time.get_ticks_usec()
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await process_frame
		frames += 1
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu())
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	var secs := (Time.get_ticks_usec() - t0) / 1e6
	var med := func(a: Array) -> float:
		a.sort()
		return a[a.size() / 2] if a.size() > 0 else 0.0
	var r := {fps = frames / secs, cpu_render = med.call(cpu), gpu = med.call(gpu), process = med.call(proc),
		draws = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		objects = Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		prims = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}
	print("PROBE %-12s fps %6.1f  process %5.2f ms  render-cpu %5.2f ms  gpu %5.2f ms  draws %5d  objects %5d  prims %8d" % [
		label, r.fps, r.process, r.cpu_render, r.gpu, r.draws, r.objects, r.prims])
	return r


## Which nodes run every frame right now (kind → count), to see what a menu switches on.
func _processing() -> Dictionary:
	var out := {}
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n.is_processing() and n.can_process():
			var s: Script = n.get_script()
			var k: String = s.resource_path.get_file() if s else n.get_class()
			out[k] = out.get(k, 0) + 1
		stack.append_array(n.get_children(true))
	return out


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var t_start := Time.get_ticks_msec()
	while not main.call("is_ready_to_play") and Time.get_ticks_msec() - t_start < 600000:
		await process_frame  # (by the clock: the loading screen runs at 2000 FPS)
	print("PROBE ready after %d s" % ((Time.get_ticks_msec() - t_start) / 1000))
	hud = main.get("hud")
	var settle := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < settle:
		await process_frame  # settle (15 s)
	var base := _processing()
	await _measure("closed")
	if "runes" in OS.get_cmdline_user_args():
		for round_ in 3:
			await _measure("closed", 3.0)
			hud.call("set_bag_open", true)
			await _measure("bag+runes", 3.0)
			_runes_on(false)
			await _measure("bag-runes", 3.0)
			_runes_on(true)
			hud.call("set_skills_open", true)
			await _measure("bag+J+runes", 3.0)
			_runes_on(false)
			await _measure("bag+J-runes", 3.0)
			_runes_on(true)
			hud.call("set_skills_open", false)
			hud.call("set_bag_open", false)
		print("PROBE_END")
		quit()
		return
	if "scripts" in OS.get_cmdline_user_args():
		await _script_times("closed")
		hud.call("set_bag_open", true)
		await _script_times("bag")
		hud.call("set_bag_open", false)
		hud.call("set_skills_open", true)
		await _script_times("skills")
		hud.call("set_skills_open", false)
		await _script_times("closed")
		print("PROBE_END")
		quit()
		return
	if "bisect" in OS.get_cmdline_user_args():
		await _bisect()
		return
	var menus := [
		["bag", func(on): hud.call("set_bag_open", on)],
		["pause", func(on): hud.call("set_paused", on)],
		["build", func(on): hud.call("set_build_menu_open", on)],
		["map", func(on): hud.call("set_map_open", on)],
		["skills", func(on): hud.call("set_skills_open", on)],
	]
	for m in menus:
		m[1].call(true)
		await _measure(m[0])
		if m[0] == "bag":
			await _shot("user://probe_bag_new.png")
			IronStyle.batched = false  # the old way, for the look comparison and the cost
			await _redraw_all()
			await _measure("bag (old)")
			await _shot("user://probe_bag_old.png")
			IronStyle.batched = true
			await _redraw_all()
		var now := _processing()
		var diff := {}
		for k in now:
			if now[k] != base.get(k, 0):
				diff[k] = now[k] - base.get(k, 0)
		print("PROBE   %s switches on: %s" % [m[0], diff])
		m[1].call(false)
		await _measure("closed")
	print("PROBE_END")
	quit()


func _draws_now() -> int:
	for i in 6:
		await process_frame
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))


## With the bag open: hide one piece of the screen at a time; the piece whose hiding takes the extra drawing
## away is the culprit; then look inside it the same way.
func _bisect() -> void:
	root.get_viewport().get_texture().get_image().save_png("user://probe_closed.png")
	hud.call("set_bag_open", true)
	for i in 30:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("user://probe_bag.png")
	print("PROBE shots in ", ProjectSettings.globalize_path("user://"))
	var full := await _draws_now()
	hud.visible = false
	print("PROBE bag open %d draws; whole HUD hidden %d draws" % [full, await _draws_now()])
	hud.visible = true
	var level: Array = hud.get_children()
	for depth in 8:
		var best: Node = null
		var best_d := full
		for c in level:
			if not (c is CanvasItem) or not c.visible:
				continue
			c.visible = false
			var d := await _draws_now()
			c.visible = true
			print("PROBE   %s%s (%s): hidden -> %d draws" % ["  ".repeat(depth), c.name, c.get_class(), d])
			if d < best_d:
				best_d = d
				best = c
		if best == null or best_d > full - 1000:
			break
		print("PROBE  -> %s takes it away (%d -> %d)" % [best.get_path(), full, best_d])
		level = best.get_children(true)
	print("PROBE_END")
	quit()


func _shot(path: String) -> void:
	for i in 10:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png(path)
	print("PROBE shot ", ProjectSettings.globalize_path(path))


func _redraw_all() -> void:
	IronStyle._cache.clear()
	var stack: Array = [hud]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CanvasItem:
			(n as CanvasItem).queue_redraw()
		stack.append_array(n.get_children(true))


## Runs every per-frame script by hand for a few seconds and times each kind (top 8), plus the redraws.
func _script_times(label: String) -> void:
	for i in 30:
		await process_frame
	var nodes := []
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children(true))
		if n.is_processing() and n.can_process() and n.has_method("_process") and n != main.get_parent():
			n.set_process(false)
			nodes.append(n)
	var spent := {}
	var frames := 0
	var end := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < end:
		await process_frame
		frames += 1
		var dt := root.get_process_delta_time()
		for n in nodes:
			if not is_instance_valid(n):
				continue
			var t := Time.get_ticks_usec()
			n._process(dt)
			var s: Script = n.get_script()
			var k: String = s.resource_path.get_file() if s else n.get_class()
			spent[k] = spent.get(k, 0) + Time.get_ticks_usec() - t
	for n in nodes:
		if is_instance_valid(n):
			n.set_process(true)
	var keys := spent.keys()
	keys.sort_custom(func(a, b): return spent[a] > spent[b])
	var total := 0
	for k in spent:
		total += spent[k]
	print("PROBE %s: scripts %.2f ms a frame, whole process %.2f ms" % [label, total / 1000.0 / frames, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	for k in keys.slice(0, 8):
		print("PROBE    %-28s %.2f ms" % [k, spent[k] / 1000.0 / frames])


func _runes_on(on: bool) -> void:
	var stack: Array = [hud]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children(true))
		if n is RuneBurner:
			n.set_process(on)
			n.visible = on
