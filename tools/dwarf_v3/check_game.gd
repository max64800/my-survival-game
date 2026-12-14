extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.15
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("283731")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = .38
	cam.environment = env
	for sign_x in [-1,1]:
		var sun := DirectionalLight3D.new()
		world.add_child(sun)
		sun.rotation_degrees = Vector3(-44,sign_x*145,0)
		sun.light_energy = .52
	var models := []
	for face in ["happy","topknot","oldsly","blond"]:
		var m := DwarfModel.new()
		m.face = face
		m.position.x = (1.5-models.size())*1.27
		world.add_child(m)
		models.append(m)
	for tier in ["","leather","copper","bronze",""]:
		var ids := []
		if tier:
			for slot in ["head","chest","legs","feet"]:
				ids.append("armor_"+slot+"_"+tier)
		for m in models:
			m.set_wear(ids)
		var outfit = models[0].dwarf_rig.outfit
		print("Checking ",tier," ",outfit.skel.get_child_count()," ",outfit.chest)
		for angle in [0,1,2,3]:
			var target := Vector3(0,.72,0)
			cam.position = target+Vector3(0,2.6 if angle==3 else 1,4 if angle==1 else -4)
			cam.look_at(target)
			for m in models:
				m.rotation.y = [0.,0.,1.45,-.42][angle]
				m.set_held("pickaxe_copper" if angle==2 else "")
				m.set_motion([0.,5.2,1.6,3.][angle],true,false)
			for i in (7 if angle==3 else 22):
				await process_frame
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("res://tools/dwarf_v3/build/game-"+tier+str(angle)+".jpg",.95)
	quit()
