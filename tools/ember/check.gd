extends SceneTree
func _initialize():
	for key in ["art/ember_relief","world/terrain","art/see_through","art/see_through_merged","player/dwarf_cape","player/dwarf_outfit"]:
		var sh: Shader = load("res://src/"+key+".gdshader")
		print("SHADER ",key," ",sh.get_shader_uniform_list().size())
	print("MAIN ",load("res://src/main.tscn"))
	quit()
