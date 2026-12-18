extends "res://tools/hold_gallery.gd"
const DIRECT=["items/helm_bronze","monsters/chain_warden_v1","monsters/forge_golem_v0","monsters/soot_moth_v1","critters/cave_cricket","abilities/clan_banner"]
const SAMPLES=[
	"stations/workbench",
	"stations/armoury_bench",
	"stations/chest_copper",
	"stations/bed",
	"stations/grindstone",
	"stations/training_dummy",
	"stations/campfire",
	"build/wall__plank_root",
	"build/wall__clay_brick",
	"build/wall__cut_stone",
	"build/wall__copper_ingot",
	"decor/bookshelf_collapsed",
	"decor/barrel_smashed",
	"dungeon/bridge_plank_broken",
	"dungeon/brass_lock_face",
	"items/axe_bronze",
	"items/axe_2h_silver",
	"treasure/tr_book_clasped",
	"treasure/tr_chalice",
	"cave/boulder_cluster",
	"creatures/forge_guard",
	"enemy/rock_beetle",
	"enemy/rock_snail",
	"enemy/cave_bat",
]+DIRECT

func run() -> void:
	if OS.get_environment("WEAR_REVIEW").is_empty():
		super.run()
		return
	root.title="Dwarves Never Fall | Materials"
	var viewer:=preload("res://tools/workshop_viewer/viewer.gd").new()
	viewer.catalogue=[]
	viewer.comparison_folder=OS.get_environment("WEAR_REVIEW")
	var paths:Dictionary={}
	for path:String in SAMPLES:
		paths[path.get_file()]=path
		viewer.catalogue.append(path.get_file())
	viewer.make_sample=func(id:String):return specimen(paths[id])
	root.add_child(viewer)

func specimen(path:String) -> Node3D:
	var folder:=path.get_slice("/",0)
	var id:=path.get_slice("/",1)
	if folder=="enemy": return enemy(id,0)
	var scene:=Look.forged(folder,id)
	assert(scene!=null,path)
	for mi:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
		if folder=="build":
			mi.mesh=PieceNode._finish(mi.mesh,id.get_slice("__",0),id.get_slice("__",1))
		if folder in ["decor","dungeon"]:
			mi.mesh=DungeonBuild.shell_look(path+".glb",mi)
	return scene

func capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	for path:String in SAMPLES:
		var model:=specimen(path)
		await shot(model,path.get_file())
		if path in DIRECT:
			var raw:Node3D=load("res://assets/models/"+path+".glb").instantiate()
			var dest:=out
			out=out.path_join("raw")
			DirAccess.make_dir_recursive_absolute(out)
			await shot(raw,path.get_file())
			out=dest
	print("MATERIALS_OK ",count)
	quit()
