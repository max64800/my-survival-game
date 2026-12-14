extends SceneTree
## CPU only. No world, graphics, saves or network. Run with --headless --script res://tools/trap_bench.gd


func _initialize() -> void:
	var db := DungeonBuild.new()
	var mine := MineTraps.new()
	mine.db = db
	var points: Array[Vector3] = []
	var kinds := {}
	for map: Dictionary in DungeonMap.MAPS:
		var d := DungeonMap.place(map, Vector3(300 * points.size(), 0, 0), 0, 0.0)
		points.append(d.mouth)
		for prop in DungeonBuild.load_plan(map.id).props:
			var kind := DungeonBuild.thing_kind(prop)
			if kind == "":
				continue
			var xf := DungeonBuild._xform(d, prop.pos, float(prop.yaw), float(prop.get("scale", 1)), 0)
			db.things[db.things.size()] = {kind = kind, xform = xf, centre = xf.origin, press_t = 0.0}
			kinds[kind] = kinds.get(kind, 0) + 1
	print("TRAP objects ", db.things.size(), " presses ", kinds.get("press", 0), " chest spikes ", kinds.get("chest_spikes", 0))
	var times := []
	for i in 211:
		var start := Time.get_ticks_usec()
		for point in points:
			mine.press_creature(point)
		mine.spikes_near(points[i % points.size()])
		if i >= 11:
			times.append(Time.get_ticks_usec() - start)
	times.sort()
	print("TRAP 12 creature checks + one chest query, median ", times[100], " us p95 ", times[190], " us")
	mine.free()
	db.free()
	quit()
