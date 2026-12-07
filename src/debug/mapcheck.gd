extends Node
## Robot (F1167-F1170, Dec 5): pictures of the map with the group's own markers, the "name your marker" card, the
## compass showing a marker, and the map while dev-flying (the whole biome drawn in, every place shown).
## Run: godot --audio-driver Dummy --path . -- seed=42 mapcheck claude=map_marks shots=<folder>

var _main: Node
var _shots := ""


func _ready() -> void:
	_main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shots="):
			_shots = a.trim_prefix("shots=")
	if _shots != "":
		DirAccess.make_dir_recursive_absolute(_shots)
	_run.call_deferred()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	if _shots != "":
		print("MAPCHECK shot ", _main.take_screenshot(_shots.path_join("map_%s.png" % name)))


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 400.0:
		await _wait(0.5)
		waited += 0.5
	await _wait(6.0)
	var dwarf: Dwarf = _main.dwarf
	var auth := GameAuthority.instance
	var hud = _main.hud
	var at := dwarf.global_position
	dwarf._yaw = 0.0  # (looking north: the map's arrow must point up)
	auth.request_pin(-1, at + Vector3(0, 0, -25), "Iron here", false)
	auth.request_pin(-1, at + Vector3(30, 0, 10), "Camp", false)
	await _wait(1.0)
	await _shot("compass")  # (the "Iron here" pin straight ahead)
	Controls.set_captured(false)
	hud.set_map_open(true)
	await _wait(0.8)
	var mp: MapPanel = hud.map_panel
	var v: MapView = mp.view
	v.zoom = 6.0
	v.refresh()
	await _wait(0.3)
	print("MAPCHECK pins %d, places drawn %d, dungeon slots %d, ruin slots %d" % [v.pins_shown().size(), mp._places_seen().size(),
			mp.slots_of("dungeon").size(), mp.slots_of("ruin").size()])
	await _shot("open")
	v.open_edit(-1, at + Vector3(-15, 0, 0), "", v.size * 0.5 + Vector2(-80, 0))
	await _wait(0.3)
	await _shot("name_card")
	v.close_edit()
	hud.set_map_open(false)
	dwarf.set_dev_fly(true)
	var t := 0.0
	while not hud.map_data.full_done(CaveMaker.biome_at(dwarf.global_position)) and t < 120.0:
		await _wait(1.0)
		t += 1.0
	print("MAPCHECK whole map drawn in %.0f s" % t)
	dwarf._yaw = PI * 0.5  # (looking west: the arrow points left)
	hud.set_map_open(true)
	await _wait(0.8)
	print("MAPCHECK flying: places drawn %d" % mp._places_seen().size())
	await _shot("fly")
	dwarf.set_dev_fly(false)
	get_tree().quit()
