extends SceneTree
var destination:="res://assets/models/equipment/" if OS.get_environment("BAKE_EQUIPMENT")=="1" else "res://assets/models/workshop/"

func _initialize() -> void:
	var path:=OS.get_environment("FORGE_DIR")
	var gear:=OS.get_environment("BAKE_EQUIPMENT")=="1"
	assert(not path.is_empty())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(destination))
	for file in DirAccess.get_files_at(path):
		if not file.ends_with(".bin"): continue
		var a:=FileAccess.get_file_as_bytes(path.path_join(file)).to_float32_array()
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(0,a.size(),12):
			st.set_normal(Vector3(a[i+3],a[i+4],a[i+5]))
			st.set_color(Color(a[i+6],a[i+7],a[i+8],1.))
			st.set_uv(Vector2(a[i+10],a[i+11] if gear else 0.))
			st.add_vertex(Vector3(a[i],a[i+1],a[i+2]))
		st.index()
		var mesh:=st.commit()
		var im:=ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES,mesh.surface_get_arrays(0))
		im.generate_lods(55.,25.,[])
		var err:=ResourceSaver.save(im.get_mesh(),destination+file.get_basename()+".res",ResourceSaver.FLAG_COMPRESS)
		if err!=OK:
			quit(1)
			return
	print("BAKED")
	quit()
