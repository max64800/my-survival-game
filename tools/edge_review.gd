extends "res://tools/hold_gallery.gd"
# EDGE_OLD contains the previous revision's equipment .res files.
func capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	var selected:=OS.get_environment("GEAR_KIND")
	for kind:String in ([selected] if not selected.is_empty() else ["pickaxe","axe","axe_2h"]):
		var big:=kind in ["axe_2h","mace_2h"]
		for tier:String in ["stone","copper","bronze","silver"]:
			var id:=kind+"_"+tier
			var updated:=Look.forged("items",id)
			var old:Node3D
			if tier=="stone":
				old=load("res://assets/models/items/"+id+".glb").instantiate()
				preload("res://src/art/hand_wear.gd").dress(old)
			else:
				var mi:=MeshInstance3D.new()
				mi.mesh=load(OS.get_environment("EDGE_OLD").path_join(id+".res"))
				mi.material_override=updated.get_child(0).mesh.surface_get_material(0)
				old=mi
			for model:Node3D in [old,updated]:
				stage.add_child(model)
				if tier!="stone":
					var mesh:MeshInstance3D=model if model==old else model.get_child(0)
					print(id," old " if model==old else " new ",mesh.get_aabb().size)
				var previous:=model==old
				var prefix:="old_" if previous else "new_"
				var center:=Vector3(0,.72 if big else .369,0)
				await expose(center,Vector3(.18,.12,1.),1.72 if big else .881,prefix+id)
				var h:=1.21 if big else (.66 if kind=="pickaxe" else .586)
				if not previous:h=1.056 if big else (.584 if kind=="pickaxe" else .507)
				if kind=="mace_2h": h=1.216 if previous else 1.18
				var target:=Vector3(0,h-.024,0)
				await expose(target,Vector3(.68,.25,1.) if kind=="mace_2h" else Vector3(1.0,.21,.46),.72 if big else .51,"side_"+prefix+id)
				model.free()
	print("EDGE_OK")
	quit()

func expose(target:Vector3,angle:Vector3,span:float,id:String) -> void:
	camera.size=span
	camera.position=target+angle.normalized()*5.
	camera.look_at(target)
	await process_frame
	await RenderingServer.frame_post_draw
	var err:=root.get_texture().get_image().save_png(out.path_join(id+".png"))
	assert(err==OK)
