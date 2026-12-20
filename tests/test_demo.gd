extends TestCase
## F311: the Steam Next Fest demo (docs/design/DEMO-PLAN.md). The "Windows Demo" export preset turns on the "demo"
## feature; these checks switch Demo on by hand and put it back afterwards.


func _demo(on: bool) -> void:
	Demo._on = 1 if on else 0


func test_the_demo_has_its_own_steam_app() -> void:
	_demo(false)
	check(Demo.steam_app_id() == 5649350, "the full game starts Steam with its own App ID")
	_demo(true)
	check(Demo.steam_app_id() == 5830440, "the demo starts Steam with the demo's App ID")
	_demo(false)


func test_the_export_preset_turns_the_demo_on() -> void:
	var cfg := ConfigFile.new()
	check(cfg.load("res://export_presets.cfg") == OK, "export_presets.cfg reads")
	var found := false
	for s in cfg.get_sections():
		if cfg.get_value(s, "name", "") == "Windows Demo":
			found = true
			check(String(cfg.get_value(s, "custom_features", "")).split(",").has("demo"), "the Windows Demo preset has the demo feature")
		elif cfg.get_value(s, "name", "") == "Windows":
			check(not String(cfg.get_value(s, "custom_features", "")).contains("demo"), "the full game's preset is not the demo")
	check(found, "there is a Windows Demo export preset")


func test_only_the_first_three_dungeons_are_open() -> void:
	_demo(true)
	for i in DungeonList.LIST.size():
		var id: String = DungeonList.LIST[i].id
		check(Demo.dungeon_sealed(id) == (i >= 3), "%s is %s in the demo" % [id, "sealed" if i >= 3 else "open"])
	check(Demo.last_dungeon() == "old_pells_diggings", "the demo ends at Pell's Dig")
	_demo(false)
	for d in DungeonList.LIST:
		check(not Demo.dungeon_sealed(d.id), "%s is open in the full game" % d.id)


func test_sealed_dungeons_get_a_seal_in_their_way_in() -> void:
	_demo(true)
	for m in DungeonMap.MAPS:
		var map_id := String(m.id)
		var props: Array = DungeonBuild.load_plan(map_id).get("props", [])
		var seals := props.filter(func(p): return p.get("demo", false))
		var sealed := Demo.dungeon_sealed(String(DungeonBuild.LIST_ID[map_id]))
		check(seals.size() == (1 if sealed else 0), "%s has %d demo seal(s)" % [map_id, seals.size()])
		if seals.is_empty():
			continue
		check(props.back().get("demo", false), "%s: the seal comes last (every other prop keeps its index)" % map_id)
		check(DungeonBuild.thing_kind(seals[0]) == "seal", "%s: the demo seal is a seal" % map_id)
		var entry: Array = m.spaces.filter(func(s): return s[0] == "entry")[0]
		var z: float = seals[0].pos[2]
		var x: float = seals[0].pos[0]
		check(z > float(entry[2]) and z < float(m.mouth.y) + DungeonMap.FACE, "%s: the seal stands in the way in, behind the stone frame" % map_id)
		check(x > float(entry[1]) and x < float(entry[3]), "%s: the seal is in the middle of the way in" % map_id)
	_demo(false)
	for m in DungeonMap.MAPS:
		var props: Array = DungeonBuild.load_plan(String(m.id)).get("props", [])
		check(props.filter(func(p): return p.get("demo", false)).is_empty(), "%s: no demo seal in the full game" % m.id)


func test_demo_worlds_save_in_their_own_folder() -> void:
	check(Demo.SAVE_FOLDER != SaveGame.FOLDER, "demo worlds never mix with the full game's")
	check(is_equal_approx(Demo.time_left(0.0), 90.0 * 60.0), "a new demo world has 90 minutes")
	check(Demo.time_left(99999.0) == 0.0, "the clock stops at zero")


func test_the_demo_clock_waits_for_play_after_loading() -> void:
	var previous_demo_mode := Demo._on
	_demo(true)
	var auth := GameAuthority.new()
	tree.root.add_child(auth)
	var ending := auth.demo_end
	var last_second := Demo.MINUTES * 60.0 - 1.0
	auth.world_state.played = last_second

	auth._process(2.0)
	ending._process(2.0)
	check_eq(auth.world_state.played, last_second, "loading leaves the saved play time alone")
	check(not ending.ended(), "loading does not spend the world's last second")

	ending.start_play()
	auth._process(1.0)
	ending._process(1.0)
	check_eq(auth.world_state.get("demo_end", ""), "time", "the host ends the demo after the last second of play")

	auth.free()
	Demo._on = previous_demo_mode
