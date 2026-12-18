extends SceneTree
const Wear=preload("res://src/art/hand_wear.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var total:=0
	var covered:=0
	var failed:=0
	for folder in ["abilities","items","decor","build","cave","stations","treasure","dungeon","critters","creatures","monsters"]:
		var dir:="res://assets/models/"+str(folder)
		var skipped:=PackedStringArray()
		var count:=0
		for file in ResourceLoader.list_directory(dir):
			if not file.ends_with(".glb"): continue
			count+=1
			total+=1
			var scene:=load(dir+"/"+file) as PackedScene
			if scene==null:
				failed+=1
				continue
			var model:=scene.instantiate() as Node3D
			var found:=false
			for mi:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
				if not mi.mesh: continue
				for i in mi.mesh.get_surface_count():
					var m:=mi.get_active_material(i)
					if m and Wear.paint(m)!=m: found=true
			if found: covered+=1
			else: skipped.append(file.get_basename())
			model.free()
			if total%32==0:
				Wear.paints.clear()
				await process_frame
		print(folder," ",count," special ",skipped)
	print("AUDIT ",total," eligible ",covered," missing ",failed)
	quit(1 if failed else 0)
