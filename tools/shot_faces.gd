extends SceneTree
## (F737) Photographs each dwarf face's head for the menu's "Your Dwarf" picker: res://assets/ui/faces/<face>.png.
## godot --audio-driver Dummy --path . -s tools/shot_faces.gd -- claude=face_portraits


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(512, 512)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.13, 0.1, 0.08)  # the menu's dark brown
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.5, 0.46)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, 25, 0)
	sun.light_energy = 1.2
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 24
	root.add_child(cam)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/ui/faces"))
	for f in DwarfRig.FACES:
		var holder := Node3D.new()
		holder.rotation.y = PI + 0.3  # (he faces -Z: turned to the camera, a little to one side)
		root.add_child(holder)
		var rig := DwarfRig.new()
		rig.use_body = true
		rig.face = f
		holder.add_child(rig)
		rig.build(Color(0.6, 0.45, 0.3))
		for i in 30:
			await process_frame
		# The face's middle (the Head bone sits higher: the hand-built dwarf is squashed shorter than the skeleton).
		var aim := Vector3(-0.02, 1.04, -0.05)
		cam.look_at_from_position(aim + Vector3(0.15, 0.04, 1.5), aim)
		for n in root.get_children():  # the orange "Claude test" frame stays out of the picture
			if n is CanvasLayer:
				n.visible = false
		for i in 10:
			await process_frame
		var img := root.get_texture().get_image()
		for n in root.get_children():
			if n is CanvasLayer:
				n.visible = true
		img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
		var out := "res://assets/ui/faces/%s.png" % f
		img.save_png(ProjectSettings.globalize_path(out))
		print("saved ", out)
		holder.queue_free()
		await process_frame
	quit()
