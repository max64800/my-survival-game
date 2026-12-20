extends TestCase

const Activity := preload("res://src/ui/craft_activity.gd")


func test_nine_activities_accept_their_own_input_and_submit_once() -> void:
	var anchor := Node.new()
	tree.root.add_child(anchor)
	var results: Array[String] = []
	var modes := {
		"roast": ["dish_glowcap_skewer", "", 2],
		"stew": ["dish_hearth_stew", "", 1],
		"oven": ["dish_miners_pie", "", 1],
		"brew": ["drink_moss_ale", "", 1],
		"socket": ["mail_bronze", "ember", 3],
		"remove": ["helm_bronze", "ember", 3],
		"combine": ["gem_keen", "keen", 1],
		"armor": ["mail_bronze", "", 5],
		"harvest": ["root_tuber", "", 1],
	}
	for kind: String in modes:
		var spec: Array = modes[kind]
		var before := results.size()
		Activity.begin(anchor, kind, spec[0], spec[1], func(): results.append(kind))
		var activity := tree.get_first_node_in_group(Activity.GROUP)
		check(activity != null, kind + " opens")
		if activity == null:
			break
		await tree.process_frame
		check_eq(activity._meter != null, kind in ["oven", "roast", "brew", "armor"], kind + " shows its timing guide only when relevant")
		var art: Texture2D = activity._stage.illustration.get_shader_parameter("artwork")
		var scene := "hearth" if kind in ["stew", "brew", "oven", "roast"] else "anvil"
		if kind == "harvest":
			scene = "grotto"
		check(art != null and art.resource_path.ends_with("/%s.png" % scene), kind + " loads the correct illustration")
		if kind == "combine":
			check_eq(activity._stage.find_children("FacetDie*", "Node3D", true, false).size(), 3, "all three gems sit on forged dies")
		_exercise(activity, kind)
		check_eq(activity.hits, spec[2], kind + " reaches its intended progress")
		check_eq(results.size(), before, kind + " waits through completion")
		activity.tap()
		activity._process(0.65)
		check_eq(results.size(), before + 1, kind + " submits exactly once")
		await tree.process_frame
	Activity.begin(anchor, "roast", "dish_glowcap_skewer", "", func(): results.append("cancelled"))
	var cancel := tree.get_first_node_in_group(Activity.GROUP)
	cancel._close()
	await tree.process_frame
	check(not results.has("cancelled"), "cancelling submits nothing")
	anchor.queue_free()


func _exercise(game: CanvasLayer, kind: String) -> void:
	var stage = game._stage
	var point: Callable = stage.point
	match kind:
		"roast", "oven", "armor":
			game._age = 0.10
			game.tap()
			check_eq(game.hits, 0, kind + " can retry an early attempt")
			for i in int(Activity.SPECS[kind][3]):
				game._rest = 0.0
				game._age = {"roast": 1.55, "oven": 2.49, "armor": (1.05 + float(i % 3) * 0.18) * 0.85}[kind]
				var target: Vector3 = stage.subject.position
				if kind == "armor":
					target = stage.rivets[i].position
				elif kind == "roast":
					target = stage.marks[0].position
				var at: Vector2 = point.call(target)
				_button(game, at, true)
				_button(game, at, false)
		"stew":
			var center: Vector2 = point.call(stage.POT + Vector3.UP * 0.48)
			var start: Vector2 = point.call(stage.tool.position)
			var radius := (start - center).length()
			var angle := (start - center).angle()
			_button(game, start, true)
			for i in range(1, 18):
				_motion(game, center + Vector2.from_angle(angle + i * 0.31) * radius)
			_button(game, start, false)
		"brew":
			var at: Vector2 = point.call(stage.CUP + Vector3.UP * 0.55)
			_button(game, at, true)
			check(game._held, "cup accepts press and hold")
			for i in 10:
				game._process(0.075)
			_button(game, at, false)
			check_eq(game.hits, 0, "releasing below the foam mark is safe")
			_button(game, at, true)
			for i in 15:
				game._process(0.075)
			_button(game, at, false)
		"socket":
			var gem_at: Vector2 = point.call(stage.tool.position)
			var socket: Vector2 = stage.socket_point()
			_button(game, gem_at, true)
			_motion(game, socket)
			_button(game, socket, false)
			check(game._arranged, "the gem was dropped into the socket")
			for i in 3:
				game._rest = 0.0
				_button(game, socket, true)
				_button(game, socket, false)
		"remove":
			for i in 3:
				game._rest = 0.0
				game._rock(1 - i % 2)
				check_eq(game.hits, i, "same side cannot advance the loosen sequence")
				var at: Vector2 = point.call(stage.marks[i % 2].position)
				_button(game, at, true)
				_button(game, at, false)
		"combine":
			game.tap()
			check_eq(game.hits, 0, "unaligned facets cannot be joined")
			for i in 3:
				_button(game, point.call(stage.GEMS_AT[0]), true)
			for i in 2:
				_button(game, point.call(stage.GEMS_AT[1]), true)
			_button(game, point.call(stage.subject.position), true)
		"harvest":
			var center: Vector2 = point.call(stage.CROP)
			var radius: float = game._play.size.y * 0.10
			_button(game, center + Vector2(radius, 0), true)
			for i in range(1, 6):
				_motion(game, center + Vector2.from_angle(i * 0.25) * radius)
			check(game._arranged, "turning the crop loosens the roots")
			check_eq(game.hits, 0, "loosened crop still needs to be lifted")
			_motion(game, center - Vector2.DOWN * game._play.size.y * 0.28)
			_button(game, center, false)


func _button(game: CanvasLayer, at: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = pressed
	game._play.gui_input.emit(event)


func _motion(game: CanvasLayer, at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	game._play.gui_input.emit(event)


func test_reverse_sockets_land_on_the_worn_plate_and_blade() -> void:
	var anchor := Node.new()
	tree.root.add_child(anchor)
	for item in ["mail_bronze", "helm_bronze", "sword_bronze", "pickaxe_copper"]:
		Activity.begin(anchor, "socket", item, "ember", func(): pass)
		var game := tree.get_first_node_in_group(Activity.GROUP)
		var stage = game._stage
		var socket: Vector3 = stage.socket_at
		var origin := Vector3(socket.x, 0, socket.z)
		var probes: Array[Vector2] = [Vector2.ZERO]
		var exact: Vector3 = stage.Wardrobe.contact(stage.subject, origin, probes)
		check(exact.y > 0.0, item + " mount intersects the real workpiece")
		check_near(socket.y, exact.y, 0.006, item + " mount is flush")
		game._close()
		await tree.process_frame
	anchor.queue_free()


func test_stale_harvest_request_cannot_plant() -> void:
	var room := Node3D.new()
	tree.root.add_child(room)
	var auth := GameAuthority.new()
	auth.stations_root = Node3D.new()
	room.add_child(auth.stations_root)
	room.add_child(auth)
	var player := Node3D.new()
	room.add_child(player)
	var ps := auth.add_player(1, player)
	ps.inventory.add("glowcap", 1)
	auth._ev_place_station(8, "farm_plot", Vector3(1.5, 0, 0), 0.0)
	var plot: Station = auth.stations[8]
	plot.set_crop("glowcap", 0.0)
	check_eq(auth.request_harvest_plot(1, 8, "glowcap"), "picked", "a ripe crop can be lifted")
	check_eq(auth.request_harvest_plot(1, 8, "glowcap"), "", "a stale minigame completion cannot plant")
	check_eq(plot.crop, "", "plot stays empty")
	room.queue_free()
