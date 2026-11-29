extends Node
## Robot (Nov 29, F983): pictures inside a few old mineshafts (looking down the tunnel at the timber), then stands at
## the foot of each ladder shaft, climbs it the way you do (hold forward, facing the ladder) and says whether the
## dwarf gets out at the top.
## Run: godot --audio-driver Dummy --path . -- seed=42 shaftcheck claude=mineshafts shots=<folder>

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
		print("SHAFTCHECK shot ", _main.take_screenshot(_shots.path_join("shaft_%s.png" % name)))


## Puts the dwarf at p facing along `look` and waits for the rock around to load.
func _go(dwarf: Dwarf, p: Vector3, look: Vector3) -> void:
	dwarf.global_position = p + Vector3.UP * 0.1
	dwarf.velocity = Vector3.ZERO
	dwarf._yaw = atan2(-look.x, -look.z)
	dwarf._pitch = -0.1
	var t := 0.0
	while t < 20.0:
		await _wait(0.5)
		t += 0.5
		dwarf.global_position = p + Vector3.UP * 0.1
		dwarf.velocity = Vector3.ZERO
		if t > 3.0 and dwarf.is_on_floor():
			break
	await _wait(1.5)
	print("SHAFTCHECK at %s (wanted %s), floor %s" % [dwarf.global_position.snappedf(0.1), p.snappedf(0.1), dwarf.is_on_floor()])


func _run() -> void:
	var waited := 0.0
	while not _main.is_ready_to_play() and waited < 400.0:
		await _wait(0.5)
		waited += 0.5
	await _wait(8.0)  # (the game still moves the dwarf to the start just after it's ready)
	var maker: CaveMaker = _main.world.maker
	var dwarf: Dwarf = _main.dwarf
	Controls.set_captured(true)
	var plan := MineshaftField.plan(maker)
	print("SHAFTCHECK %d runs, %d shafts" % [plan.runs.size(), plan.ladders.size()])
	# a few mineshafts: stand two frames before the middle one, look along the tunnel
	var shown := 0
	for out: Dictionary in plan.runs:
		var xs: Array = out.get(MineshaftField.FRAME, [])
		if xs.size() < 6 or shown >= 3:
			continue
		var a: Transform3D = xs[xs.size() / 2 - 1]
		var b: Transform3D = xs[xs.size() / 2 + 1]
		var look := b.origin - a.origin
		await _go(dwarf, a.origin - look.normalized() * 2.0, look)
		await _shot("run%d" % shown)
		shown += 1
	var ok := 0
	var n := 0
	for l in plan.ladders:
		var foot: Vector3 = l[0]
		var tall: float = l[1]
		var xf: Transform3D = (l[2] as Array)[0]
		var face := xf.basis.z  # the ladder stands against the shaft wall at -z: you face -z from inside
		var stand := foot + face * 0.45
		await _go(dwarf, stand, -face)
		await _shot("foot%d" % n)
		Input.action_press("move_forward")
		dwarf.bot_move = Vector2(0, -1)
		var t := 0.0
		var top := dwarf.global_position.y
		while t < 30.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			top = maxf(top, dwarf.global_position.y)
			if fmod(t, 1.0) < get_physics_process_delta_time():
				var dd := dwarf.global_position - foot
				print("SHAFTCHECK   t=%.0f up %.1f, side %.2f, ladder %s, floor %s, stamina %s" % [t, dd.y,
					Vector2(dd.x, dd.z).length(), MineshaftField.instance.ladder_at(dwarf.global_position),
					dwarf.is_on_floor(), dwarf._vitals().stamina if dwarf._vitals() else -1.0])
			var off := dwarf.global_position - foot
			if dwarf.is_on_floor() and off.y > tall - 4.0 and Vector2(off.x, off.z).length() > 1.6:
				break  # off the ladder, onto the top tunnel's floor (stop walking, or he walks on down the tunnel)
				break
		Input.action_release("move_forward")
		dwarf.bot_move = Vector2.ZERO
		await _wait(1.5)
		var y := dwarf.global_position.y
		var out_top := y > foot.y + tall - 3.5 and dwarf.is_on_floor()
		ok += 1 if out_top else 0
		print("SHAFTCHECK shaft at %s (%.1f m): %s (feet %.2f, highest %.2f)" % [foot.snappedf(0.01), tall,
			"CLIMBED OUT" if out_top else "STUCK", y, top])
		await _shot("top%d_%s" % [n, "out" if out_top else "stuck"])
		n += 1
	print("SHAFTCHECK done: %d of %d shafts climbed" % [ok, n])
	get_tree().quit()
