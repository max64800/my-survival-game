## Convert the V3 sculpt and wardrobe into Godot-native resources. No browser at run time.
extends SceneTree

const SRC := "res://tools/dwarf_v3/build/"
const OUT := "res://assets/characters/dwarf/v3/"
var data: FileAccess

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	data = FileAccess.open(SRC+"meshes.bin",FileAccess.READ)
	var recipes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SRC+"meshes.json"))
	for key: String in recipes:
		var recipe: Dictionary = recipes[key]
		var mesh := ArrayMesh.new()
		mesh.set_meta("joints",PackedStringArray(recipe.bones))
		for group: String in recipe.surfaces:
			add_group(mesh,recipe.surfaces[group])
			mesh.surface_set_name(mesh.get_surface_count()-1,group)
		save(mesh,key)
	for i in 4:
		for key in ["tunic","strap","cape"]:
			var img := Image.new()
			assert(img.load_webp_from_buffer(FileAccess.get_file_as_bytes(SRC+key+str(i)+".webp"))==OK)
			img.generate_mipmaps()
			save(ImageTexture.create_from_image(img),key+str(i))
	for file in DirAccess.get_files_at(SRC):
		if file.ends_with(".cape"):
			var image := Image.create_from_data(29*26,64,false,Image.FORMAT_RGBAF,FileAccess.get_file_as_bytes(SRC+file))
			image.convert(Image.FORMAT_RGBAH)
			save(ImageTexture.create_from_image(image),file.get_basename()+"_cape")
	print("Converted ",recipes.size()," V3 meshes")
	quit()

func save(resource:Resource,key:String) -> void:
	var err := ResourceSaver.save(resource,OUT+key+".res",ResourceSaver.FLAG_COMPRESS)
	assert(err==OK,key)

func add_group(mesh:ArrayMesh, chunks:Array) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var vertex := PackedVector3Array()
	var normals := PackedVector3Array()
	var uv := PackedVector2Array()
	var colors := PackedColorArray()
	var bones := PackedInt32Array()
	var weights := PackedFloat32Array()
	var indices := PackedInt32Array()
	var custom := PackedFloat32Array()
	for chunk in chunks:
		var raw := []
		for span in chunk:
			data.seek(int(span[0]))
			raw.append(data.get_buffer(int(span[1])))
		var base := vertex.size()
		vertex.append_array(raw[0].to_vector3_array())
		normals.append_array(raw[1].to_vector3_array())
		uv.append_array(raw[2].to_vector2_array())
		colors.append_array(raw[3].to_color_array())
		bones.append_array(raw[4].to_int32_array())
		weights.append_array(raw[5].to_float32_array())
		var tris: PackedInt32Array = raw[6].to_int32_array()
		for k in tris.size():
			tris[k]+=base
		indices.append_array(tris)
		custom.append_array(raw[7].to_float32_array())
	arrays[Mesh.ARRAY_VERTEX]=vertex
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_BONES]=bones
	arrays[Mesh.ARRAY_WEIGHTS]=weights
	arrays[Mesh.ARRAY_INDEX]=indices
	arrays[Mesh.ARRAY_CUSTOM0]=custom
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
