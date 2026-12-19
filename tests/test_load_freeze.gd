extends TestCase
## F1145 (owner OK'd Dec 4): placing crystals and roots froze loading for ~10 s (a robot start: 207 s in one frame on
## a busy PC). Now every way into a world (play alone, host, continue, robot starts) works out the cave, crystals and
## roots on a helper thread first, while the loading screen keeps drawing.

const SEED := 1145
const LONGEST_FRAME := 0.25  ## seconds: a frame longer than this while the helper plans = a freeze


func test_planning_on_the_helper_keeps_every_frame_short() -> void:
	var layout := CaveMaker.layout
	var key := "%d:%d" % [SEED, layout]
	var main_script: GDScript = load("res://src/main.gd")
	var th := Thread.new()
	var t0 := Time.get_ticks_usec()
	th.start(Callable(main_script, "_prefetch").bind(SEED, layout))
	var last := Time.get_ticks_usec()
	var longest := 0.0
	while th.is_alive():
		await frames(1)
		var now := Time.get_ticks_usec()
		longest = maxf(longest, (now - last) / 1e6)
		last = now
	th.wait_to_finish()
	print("        (helper planned for %.1f s; longest frame meanwhile %.0f ms)" % [(Time.get_ticks_usec() - t0) / 1e6, longest * 1000.0])
	check(longest < LONGEST_FRAME, "no frame over %.2f s while the helper plans (longest %.2f s)" % [LONGEST_FRAME, longest])
	check(World._planned.has(key), "the cave was made on the helper")
	# What start_game still does itself ("placing crystals and roots"): only copies the helper's answer.
	var t := Time.get_ticks_usec()
	var spots := GlowPlacer.place(World._planned[key])
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	check(ms < 300.0, "placing crystals and roots after the helper takes under 0.3 s (took %.0f ms)" % ms)
	# F1146: the Root Trees too ("growing root pillars" froze ~30 s on the Mac, Dec 5).
	t = Time.get_ticks_usec()
	RootPillars.plan(World._planned[key])
	ms = (Time.get_ticks_usec() - t) / 1000.0
	check(ms < 300.0, "planning the Root Trees after the helper takes under 0.3 s (took %.0f ms)" % ms)
	# F1146: puddles and mist too (~7 s on the Mac).
	t = Time.get_ticks_usec()
	CaveWater.plan(World._planned[key], spots)
	ms = (Time.get_ticks_usec() - t) / 1000.0
	check(ms < 300.0, "planning the puddles and mist after the helper takes under 0.3 s (took %.0f ms)" % ms)
	t = Time.get_ticks_usec()
	MineshaftField.plan(World._planned[key])
	ms = (Time.get_ticks_usec() - t) / 1000.0
	check(ms < 300.0, "planning the old mineshafts after the helper takes under 0.3 s (took %.0f ms)" % ms)
	# F1146: the mineshafts' (and dungeons') models were read from the drive on the helper too, and are still held.
	var held: Array = main_script.held_models
	check(held.any(func(r: Resource) -> bool: return r.resource_path.ends_with(MineshaftField.COLLAR)), "the helper read the models ahead (%d held)" % held.size())
	held.clear()
	main_script.held_names.clear()
	# F1146 (owner, Dec 5: "the longest loading ever"): the helper only reads them. Making their see-through copies
	# there waited a frame for the graphics card each time (345 s at 60 fps); the main thread makes them instead.
	var src := FileAccess.get_file_as_string("res://src/main.gd")
	var helper := src.substr(src.find("static func _prefetch("), 3000)
	helper = helper.substr(0, helper.find("
static var held_models"))
	check(not helper.contains("warm_look"), "the loading helper never asks the graphics card for model copies")
	# Exactly the same crystals and roots as planning it all in one go.
	var fresh := GlowPlacer._place(CaveMaker.new(SEED))
	check_eq(spots.size(), fresh.size(), "same number of spots")
	var same := spots.size() == fresh.size()
	for i in mini(spots.size(), fresh.size()):
		if spots[i].kind != fresh[i].kind or not (spots[i].pos as Vector3).is_equal_approx(fresh[i].pos) or bool(spots[i].get("hidden", false)) != bool(fresh[i].get("hidden", false)):
			same = false
			break
	check(same, "every spot the same (kind, place, hidden by the placement rule)")
	World._planned.erase(key)
	GlowPlacer._placed.erase(key)
	CaveLife.prefetched.erase(key)


## Every start sends its world to the helper first (a start without it freezes again). (The dev dungeon and ruin test
## worlds place no crystals or roots, so they don't need it.)
func test_every_start_plans_on_the_helper() -> void:
	var src := FileAccess.get_file_as_string("res://src/main.gd")
	var modes := src.substr(src.find("\tmatch mode:"), 1200)
	check(not modes.contains("\n\t\t\tstart_game(seed)\n"), "the command-line starts go through the loading screen's helper")
	check(modes.count("_with_loading(") >= 4, "solo, continue (both ways) and host use it")
	check(src.contains("session.host_direct(), int(data.seed), int(data.get(\"layout\", 1)), WorldRules.from_snapshot(data.snap)))"), "hosting a saved world plans on the helper")
	check(src.contains("session.host_direct(), s if s > 0 else seed, _new_layout, rules))"), "hosting a new world plans on the helper")
	check(src.contains("_with_loading(func(): _new_world(s, wname, rules), s if s > 0 else seed, _new_layout, rules)"), "playing alone plans on the helper")
