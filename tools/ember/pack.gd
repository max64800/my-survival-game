extends SceneTree
func _initialize():
	var bytes := FileAccess.get_file_as_bytes("res://tools/ember/beds.dat")
	if bytes.size()!=4194304: quit(1); return
	var img := Image.create_from_data(1024,1024,false,Image.FORMAT_RGBA8,bytes)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	quit(ResourceSaver.save(tex,"res://assets/models/ember/beds.res",ResourceSaver.FLAG_COMPRESS))
