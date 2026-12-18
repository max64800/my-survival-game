extends SceneTree
func _initialize() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Use the GPU renderer to pack Texture2DArray resources")
		quit(1)
		return
	var file:=FileAccess.open(OS.get_environment("LODE_BIN"),FileAccess.READ)
	var layers:Array[Image]=[]
	for layer in 4:
		var image:=Image.create_from_data(768,768,false,Image.FORMAT_RGBA8,file.get_buffer(768*768*4))
		image.generate_mipmaps()
		layers.append(image)
	var tex:=Texture2DArray.new()
	var err:=tex.create_from_images(layers)
	if err==OK: err=ResourceSaver.save(tex,"res://assets/textures/terrain/ore_relief.res",ResourceSaver.FLAG_COMPRESS)
	print("LODES ",err)
	quit(err)
