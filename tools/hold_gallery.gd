extends SceneTree
const KINDS=["cave_bat","rock_snail","rock_beetle"]
const GROUPS=["decor","furnish","living","kitchen","around","trophies","lights","mining"]
var stage:=Node3D.new()
var camera:=Camera3D.new()
var out:=OS.get_environment("HOLD_OUT")
var count:=0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.add_child(stage)
	stage.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("18212d")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c6dcff")
	env.ambient_light_energy=.62
	env.ssao_enabled=true
	env.ssao_radius=.29
	camera.environment=env
	for i in 2:
		var light:=DirectionalLight3D.new()
		light.light_color=Color("ffdaad" if i==0 else "88bcff")
		light.light_energy=2. if i==0 else 2.3
		light.rotation_degrees=Vector3(-48,-38,0) if i==0 else Vector3(-23,148,0)
		light.shadow_enabled=i==0
		light.directional_shadow_max_distance=20.
		stage.add_child(light)
	capture_all()

func capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	for k:String in KINDS:
		for i in 4:
			var actor:=enemy(k,i)
			await shot(actor,k+"_"+MonsterModel.LOOKS[i],Vector3(.27,.28,1) if k=="cave_bat" else Vector3(.85,.53,1))
	if OS.get_environment("HOLD_ONLY")!="creatures":
		for file in ResourceLoader.list_directory("res://assets/models/stations"):
			if file.ends_with(".glb"):
				await shot(Look.forged("stations",file.get_basename()),file.get_basename())
		for id:String in Pieces.LIST:
			var info:Dictionary=Pieces.LIST[id]
			if info.group not in GROUPS: continue
			var scene:=furnishing(id)
			if not scene: continue
			await shot(scene,"piece_"+id)
	print("HOLD_OK ",count)
	quit()

func shot(model:Node3D,id:String,angle:=Vector3(.58,.52,1)) -> void:
	var filter:=OS.get_environment("HOLD_FILTER")
	if not filter.is_empty() and not id in filter.split(","):
		model.free()
		return
	stage.add_child(model)
	var sculpt=preload("res://src/art/workshop_sculpt.gd")
	sculpt.mount_heat(model,id)
	if id in sculpt.HEAT: await create_timer(.55).timeout
	var bounds:=AABB()
	var first:=true
	for mi:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if not mi.is_visible_in_tree(): continue
		var box:=mi.global_transform*mi.get_aabb()
		bounds=box if first else bounds.merge(box)
		first=false
	var center:=bounds.get_center()
	camera.position=center+angle.normalized()*8.
	camera.look_at(center)
	var extent:=camera.global_transform.affine_inverse()*bounds
	camera.size=maxf(extent.size.y,extent.size.x*.75)*1.08
	if id.begins_with("cave_bat"): camera.size=1.54
	if id.begins_with("rock_"): camera.size=1.92
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(id+".png"))
	if OS.get_environment("HOLD_INSPECT")=="1":
		var checks:=out.path_join("checks")
		DirAccess.make_dir_recursive_absolute(checks)
		if id in sculpt.HEAT or id in ["cooking_pot","glow_marker","copper_drip_basin"]:
			await create_timer(.67).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(checks.path_join(id+"_later.png"))
		if id=="crate_ore_fill":
			var crate:=Look.forged("stations","crate_ore")
			model.add_child(crate)
			camera.size=1.24
			camera.position=Vector3(3,5,6)
			camera.look_at(Vector3.UP*.27)
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(checks.path_join(id+"_full.png"))
		camera.position=center+Vector3(-.89,.407,-.68).normalized()*8.
		camera.look_at(center)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(checks.path_join(id+"_rear.png"))
	count+=1
	model.free()

func enemy(k:String,i:int) -> Node3D:
	var data:Dictionary=Monsters.LIST[k]
	var actor:=MonsterModel.build(data.shape,data.color,1.,false,k,42,"",i)
	actor.rotation.y=PI
	var detail=preload("res://src/art/ember_detail.gd")
	var paints:=detail.fit(actor,k)
	actor.set_meta("detail_paints",paints)
	detail.dress(paints,true)
	if k=="cave_bat": actor.get_meta("bat_motion").advance(.983,0.,1.,false)
	return actor

func furnishing(id:String) -> Node3D:
	var info:Dictionary=Pieces.LIST[id]
	var path:String=info.get("model","build/"+id+"__plank_root")
	var family:="plank_root"
	if not ResourceLoader.exists("res://assets/models/"+path+".glb"):
		for f in ["cut_stone","copper_ingot","clay_brick","plank_mushroom"]:
			path="build/"+id+"__"+f
			family=f
			if ResourceLoader.exists("res://assets/models/"+path+".glb"): break
	var scene:=Look.forged(path.get_slice("/",0),path.get_slice("/",1))
	if not scene:
		print("NO_MODEL ",id)
		return null
	for mi:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		mi.mesh=PieceNode._finish(mi.mesh,id,family)
	return scene
