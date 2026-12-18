extends SceneTree

func _initialize():
	var file := FileAccess.open("res://tools/ember/sculpt.dat",FileAccess.WRITE)
	for kind in ["rock_snail","rock_beetle","cave_bat"]:
		for look in ["mossy","ember","frost","spore"]:
			var p: Node = load("res://assets/models/creatures/"+kind+"_"+look+".glb").instantiate()
			for mi: MeshInstance3D in p.find_children("*","MeshInstance3D",true,false):
				if mi.name != "body" and not String(mi.name).begins_with("wing_") and not String(mi.name).begins_with("web_"): continue
				for i in mi.mesh.get_surface_count():
					var m := mi.mesh.surface_get_material(i)
					var id := m.resource_name
					if not (id.begins_with("stone") or id.begins_with("fur") or id.begins_with("membrane")): continue
					var a := mi.mesh.surface_get_arrays(i)
					var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
					var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
					file.store_line("%s %s %s %d %d %d" % [kind,look,mi.name,i,v.size(),ix.size()])
					file.store_buffer(v.to_byte_array())
					file.store_buffer(ix.to_byte_array())
					if look == "mossy": print(kind," ",mi.name," ",id," ",v.size()," ",ix.size())
			p.free()
	file.close()
	quit()
