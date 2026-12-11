extends Node
## Lantern glow check (F1332, owner Dec 11: from behind "the dwarf is dark, only the shield rim is lit"): starts like
## "Test the dungeon" (copper sword + shield, Hip Lantern), then pictures from the normal camera behind him, with the
## lantern's soft glow on the dwarf off and on, from straight behind and from either side.
## Run:  godot --audio-driver Dummy --path . -- glowcheck claude=lantern_glow seed=42 shots=/some/folder

var _main: Node
var _shots := "user://glowcheck"


func _ready() -> void:
	_main = get_parent()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shots="):
			_shots = arg.trim_prefix("shots=")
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
	while not _main.is_ready_to_play() and waited < 180.0:
		await _wait(0.25)
		waited += 0.25
	await _wait(4.0)  # (the dungeon test start puts him at the door)
	Controls.set_captured(true)
	_main.hud.set_paused(false)
	_main.hud.visible = false
	var dwarf: Dwarf = _main.dwarf
	var lantern: Lantern = dwarf.lantern
	var auth: GameAuthority = _main.authority
	var ps := auth.get_player(auth.local_peer_id())
	ps.weapon_drawn = true  # F: draw the worn sword (the owner looked at his sword)
	await _wait(1.0)
	print("GLOWCHECK lantern spot %s, held %s" % [lantern._spot, lantern.get_parent().name])
	var yaw0: float = dwarf._yaw
	for turn in [["behind", 0.0], ["left", 0.9], ["right", -0.9]]:
		dwarf._yaw = yaw0 + float(turn[1])
		dwarf._pitch = -0.25
		for on in [false, true]:
			lantern._glow.visible = on
			await _wait(1.0)
			await _shot("%s_%s" % [turn[0], "glow" if on else "old"])
	print("GLOWCHECK done: glow energy %.2f range %.1f" % [lantern._glow.light_energy, lantern._glow.omni_range])
	get_tree().quit()
