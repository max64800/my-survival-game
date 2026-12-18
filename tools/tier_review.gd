extends "res://tools/hold_gallery.gd"
const TYPES=preload("res://src/art/tier_gear.gd").TYPES
const TIERS=["stone","copper","bronze","silver"]
func run() -> void:
	if OS.get_environment("GEAR_REVIEW").is_empty():
		super.run()
		return
	stage.free()
	camera.free()
	var viewer:=preload("res://tools/workshop_viewer/viewer.gd").new()
	viewer.catalogue=[]
	viewer.comparison_folder=OS.get_environment("GEAR_REVIEW")
	var gear=preload("res://src/art/tier_gear.gd")
	var kinds:=OS.get_environment("REVIEW_TYPES").split(",",false)
	for kind:String in (TYPES if kinds.is_empty() else Array(kinds)):
		for tier:String in gear.tiers(kind):
			viewer.catalogue.append(kind+"_"+tier)
	viewer.make_sample=func(id:String):return Look.forged("items",id)
	root.add_child(viewer)

func capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	if OS.get_environment("HILT_REVIEW")=="1":
		stage.add_child(Look.forged("items","sword_stone"))
		var pivot:=Vector3(0,.205,0)
		camera.size=.237
		for side in [1,-1]:
			camera.position=pivot+Vector3(.24,.18,side)*3.
			camera.look_at(pivot)
			await process_frame
			await RenderingServer.frame_post_draw
			var err:=root.get_texture().get_image().save_png(out.path_join("joint_%d.png"%side))
			assert(err==OK)
		quit()
		return
	for kind:String in TYPES:
		for tier:String in TIERS:
			var id:=kind+"_"+tier
			var tool:=Look.forged("items",id)
			if kind=="crossbow":tool.rotation.x=-1.17
			elif kind!="shield":tool.rotation.z=-.585
			await shot(tool,id,Vector3(.29,.18,1.))
	print("TIERS_OK ",count)
	quit()
