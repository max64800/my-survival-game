extends Node
## Guide check (F103): photographs the "Next:" goal line under the compass, and the hover note on a missing
## ingredient (the stone sword's rope) at a Workbench.
## Run:  godot --audio-driver Dummy --path . -- guidecheck claude=guide seed=42 shots=/some/folder

var _main: Node
var _shots := "user://guidecheck"


func _ready() -> void:
	_main = get_parent()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shots="):
			_shots = arg.trim_prefix("shots=")
	DirAccess.make_dir_recursive_absolute(_shots)
	_run.call_deferred()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	print("guidecheck: ", _main.take_screenshot(_shots.path_join(name + ".png")))


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 90.0:
		await _wait(0.25)
		waited += 0.25
	var auth: GameAuthority = _main.authority
	var ps := auth.get_player(auth.local_peer_id())
	var dwarf: Dwarf = _main.dwarf
	_main.hud.set_paused(false)
	await _wait(1.0)
	await _shot("01_goal_start")
	ps.inventory.add("stone", 5)
	ps.inventory.add("rootwood", 4)
	for id in ["pickaxe_stone", "workbench", "rope"]:
		ps.seen[id] = true
	await _wait(0.6)
	await _shot("02_goal_sword")
	var bench := _put(auth, ps, dwarf, "workbench") as Station
	if bench == null:  # (no floor in front: set one down right beside the dwarf)
		auth._ev_place_station(auth._next_station_id, "workbench", dwarf.global_position + Vector3(1.5, 0, 0), 0.0)
		bench = auth.stations.values()[-1]
	if bench:
		_main.hud.open_station(bench)
		Controls.set_captured(false)
		_main.hud.craft._tab = "Weapons"
		_main.hud.craft._picked = "sword_stone"
		_main.hud.craft.refresh()
		await _wait(0.5)
		# point the mouse at the red "Rope" line to bring up its note
		for c in _main.hud.craft._detail_needs.get_children():
			if c is Label and (c as Label).text == "Rope":
				var p: Vector2 = (c as Control).get_global_rect().get_center()
				get_viewport().warp_mouse(p)
				await _wait(0.1)
				get_viewport().warp_mouse(p + Vector2(2, 0))
				break
		await _wait(1.6)
		await _shot("03_rope_hover")
	else:
		print("guidecheck: no workbench to open")
	print("guidecheck: done")
	get_tree().quit()


## Places a station in front of the dwarf (as menucheck does). Returns the Station, or null.
func _put(auth: GameAuthority, ps: GameAuthority.PlayerState, dwarf: Dwarf, item: String) -> Variant:
	ps.inventory.add(item, 1)
	for i in Inventory.SIZE:
		if ps.inventory.get_slot(i).get("id", "") == item:
			if i != 0:
				auth.request_swap(auth.local_peer_id(), i, 0)
			auth.request_select_slot(auth.local_peer_id(), 0)
			break
	var basis := Basis(Vector3.UP, dwarf._yaw)
	var spot := dwarf.global_position - basis.z * 2.8
	var floor_p: Vector3 = _main.world.maker.find_floor(spot.x, spot.z, dwarf.global_position.y + 1.5)
	auth.request_use(auth.local_peer_id(), floor_p, Vector3.UP, dwarf._yaw)
	for st: Station in auth.stations.values():
		if st.kind == item:
			return st
	return null
