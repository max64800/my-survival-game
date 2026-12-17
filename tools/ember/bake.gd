extends SceneTree
const DIR := "res://assets/models/ember/"
func _initialize():
	var f := FileAccess.open("res://tools/ember/relief.dat", FileAccess.READ)
	while f.get_position() < f.get_length():
		var h := f.get_line().split(" ")
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		var pos := PackedVector3Array()
		var nor := PackedVector3Array()
		var col := PackedColorArray()
		for j in int(h[1]):
			pos.append(Vector3(f.get_float(), f.get_float(), f.get_float()))
			nor.append(Vector3(f.get_float(), f.get_float(), f.get_float()))
			col.append(Color(f.get_float(),f.get_float(),f.get_float(),f.get_float()))
		a[Mesh.ARRAY_VERTEX] = pos
		a[Mesh.ARRAY_NORMAL] = nor
		a[Mesh.ARRAY_COLOR] = col
		a[Mesh.ARRAY_INDEX] = f.get_buffer(int(h[2])*12).to_int32_array()
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		save_mesh(h[0],m)
	f = FileAccess.open("res://tools/ember/sculpted.dat", FileAccess.READ)
	var instances := {}
	while f.get_position() < f.get_length():
		var h := f.get_line().split(" ")
		var key := h[0]+"_"+h[1]
		if not instances.has(key):
			instances[key] = load("res://assets/models/creatures/"+key+".glb").instantiate()
		var source: Mesh = instances[key].find_child(h[2],true,false).mesh
		var m := ArrayMesh.new()
		for i in source.get_surface_count():
			var a := source.surface_get_arrays(i)
			if i == int(h[3]):
				var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
				assert(v.size() == int(h[4]))
				for j in v.size():
					v[j] = Vector3(f.get_float(),f.get_float(),f.get_float())
					var ns := Vector3(f.get_float(),f.get_float(),f.get_float())
					if ns.dot(n[j]) > 0.45: n[j] = n[j].lerp(ns,0.47).normalized()
				a[Mesh.ARRAY_VERTEX] = v
				a[Mesh.ARRAY_NORMAL] = n
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		save_mesh(key+"_"+h[2],m)
	for instance in instances.values(): instance.free()
	quit()

func save_mesh(key: String,m: Mesh) -> void:
	if ResourceSaver.save(m,DIR+key+".res",ResourceSaver.FLAG_COMPRESS) != OK: push_error(key)
	print("Baked ",key," ",m.get_aabb())
