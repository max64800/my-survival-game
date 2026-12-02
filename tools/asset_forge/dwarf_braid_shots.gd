extends SceneTree
## (F1042) Photographs one dwarf face from 4 sides at the same moment (front, side, back, back at an angle), in
## standing, running, a sword swing, mining and rolling: one sheet to see if the hair or braids go through the body.
## wear=<ids> puts armour on him. Not headless (it renders). By Claude, Dec 2, 2026.
##   godot --audio-driver Dummy --path . -s tools/asset_forge/dwarf_braid_shots.gd -- <out.png> face=oldsly claude=braids

const TILE := 256
## [label, what, seconds into the move when the picture is taken]
const POSES := [["stand", "idle", 1.0], ["run", "jog", 0.7], ["sword", "attack", 0.35], ["mine", "dig", 0.45], ["roll", "roll", 0.4]]
const VIEWS := [0.0, 90.0, 180.0, 145.0]  # degrees around him (0 = in front of him)


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.2, 0.22, 0.25)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.58, 0.55)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	root.add_child(sun)
	var holder := Node3D.new()
	root.add_child(holder)
	var rig := DwarfRig.new()
	rig.use_body = true
	holder.add_child(rig)
	rig.build(Color(0.6, 0.45, 0.3))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("wear="):  # (e.g. wear=armor_head_copper,armor_chest_copper: the helmet swaps in the hat hair)
			rig.set_wear(Array(a.substr(5).split(",")))
	var vps: Array[SubViewport] = []
	for a: float in VIEWS:
		var vp := SubViewport.new()
		vp.size = Vector2i(TILE, TILE)
		vp.world_3d = root.world_3d
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var cam := Camera3D.new()
		cam.fov = 30
		vp.add_child(cam)
		var aim := Vector3(0, 0.85, 0.05)
		var r := deg_to_rad(a)
		cam.look_at_from_position(aim + Vector3(sin(r) * 1.7, 0.2, -cos(r) * 1.7), aim)  # (he faces -Z)
		vps.append(vp)
	var sheet := Image.create(TILE * VIEWS.size(), TILE * POSES.size(), false, Image.FORMAT_RGBA8)
	for row in POSES.size():
		var p: Array = POSES[row]
		rig.set_motion(4.0 if p[1] == "jog" else (3.0 if p[1] == "roll" else 0.0), true, p[1] == "roll")
		for k in 30:
			await process_frame
		if p[1] == "attack":
			rig.attack(1.0, false)
		elif p[1] == "dig":
			rig.play_upper("dig", 1.2)
		var start := Time.get_ticks_msec()
		while Time.get_ticks_msec() - start < int(float(p[2]) * 1000.0):
			await process_frame
		await RenderingServer.frame_post_draw
		for col in vps.size():
			var img := vps[col].get_texture().get_image()
			img.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(img, Rect2i(0, 0, TILE, TILE), Vector2i(col * TILE, row * TILE))
		rig.set_motion(0.0, true, false)
		for k in 40:
			await process_frame
	sheet.save_png(out)
	print("SHOTS_DONE ", out)
	quit()
