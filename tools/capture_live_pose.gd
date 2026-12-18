extends SceneTree
## Exercise the regular player model and equipment handlers without opening a save.
func _initialize() -> void:
	call_deferred("review")

func review() -> void:
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.fov=37.
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("1b2632")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.72
	cam.environment=env
	for yaw in [-46.,138.]:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=Vector3(-38.,yaw,0.)
		light.light_energy=1.4
		root.add_child(light)
	var dwarf:=DwarfModel.new()
	dwarf.face="happy"
	root.add_child(dwarf)
	dwarf.set_process(false)
	dwarf.set_wear(["armor_chest_bronze","armor_head_bronze","armor_feet_bronze","armor_legs_bronze"])
	var sheet:=Image.create(1500,900,false,Image.FORMAT_RGB8)
	var i:=0
	for k in [["spear",0,0.,88.],["sword",0,.35,177.],["mace",1,.4,60.],["mace_2h",1,.5,30.],["axe_2h",2,.5,-38.],["masons_shovel",0,.55,55.]]:
		dwarf.set_held(k[0]+"_bronze" if i<5 else k[0])
		dwarf.set_shield("shield_bronze" if i<3 else "")
		dwarf.swinging=false
		if i==5:dwarf.swing(1.)
		else:dwarf.attack(1.,false,k[1])
		var pose:=dwarf.combat_pose
		if pose.action=="":
			push_error("No combat pose "+k[0])
			quit(1)
			return
		pose.advance(pose.beat if i in [3,4] else k[2])
		var target:=Vector3(0,.84,-.3)
		cam.position=target+Vector3(0,.55,-2.85).rotated(Vector3.UP,-deg_to_rad(k[3]))
		cam.look_at(target)
		for f in 4:await process_frame
		await RenderingServer.frame_post_draw
		var shot:=root.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(750,450,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot,Rect2i(125,0,500,450),Vector2i(i%3*500,floori(i/3.)*450))
		i+=1
	var result:=sheet.save_png(ProjectSettings.globalize_path("res://../LiveCombat.png"))
	dwarf.free()
	quit(result)
