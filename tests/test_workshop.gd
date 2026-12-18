extends TestCase
const Art=preload("res://src/art/workshop.gd")
const Trim=preload("res://src/art/workshop_trim.gdshader")

func test_station_meshes_preserve_sources_and_hinges() -> void:
	var original:=Vector2i.ZERO
	var finished:=Vector2i.ZERO
	for file in ResourceLoader.list_directory("res://assets/models/stations"):
		if not file.ends_with(".glb"): continue
		var source:Node3D=load("res://assets/models/stations/"+file).instantiate()
		var placed:=Look.forged("stations",file.get_basename())
		for mi:MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
			var dst:=placed.get_node(source.get_path_to(mi)) as MeshInstance3D
			check(dst.transform==mi.transform,file+" moving part retains pivot")
			check(dst.mesh!=mi.mesh and dst.mesh==Art.look(mi.mesh,file.get_basename()),file+" independent cached render mesh")
			original+=counts(mi.mesh)
			finished+=counts(dst.mesh)
			check_trim(mi.mesh,dst.mesh,file)
		source.free()
		placed.free()
	print("STATIONS surfaces/triangles ",original," -> ",finished)

func counts(mesh:Mesh) -> Vector2i:
	var tris:=0
	for i in mesh.get_surface_count():
		tris+=maxi(mesh.surface_get_array_index_len(i),mesh.surface_get_array_len(i))/3
	return Vector2i(mesh.get_surface_count(),tris)

func check_trim(source:Mesh,mesh:Mesh,id:String) -> void:
	var last:=mesh.get_surface_count()-1
	var m:=mesh.surface_get_material(last) as ShaderMaterial
	if not m or m.shader!=Trim: return
	var added:=PieceMesh.islands_of([mesh.surface_get_arrays(last)])
	var old:=PieceMesh.islands(source)
	for b:AABB in added:
		var attached:=false
		for box:AABB in old:
			if box.grow(.004).intersects(b):
				attached=true
				break
		check(attached,id+" unattached trim "+str(b))

func test_furniture_render_copies() -> void:
	var original:=Vector2i.ZERO
	var finished:=Vector2i.ZERO
	for id:String in Pieces.LIST:
		var info:Dictionary=Pieces.LIST[id]
		if info.group not in ["decor","furnish","living","kitchen","trophies","lights","mining"] and id!="ladder": continue
		var path:String=info.get("model","build/"+id+"__plank_root")
		var family:="plank_root"
		if not ResourceLoader.exists("res://assets/models/"+path+".glb"):
			for f in ["cut_stone","copper_ingot","clay_brick","plank_mushroom"]:
				path="build/"+id+"__"+f
				family=f
				if ResourceLoader.exists("res://assets/models/"+path+".glb"): break
		var scene:=Look.forged(path.get_slice("/",0),path.get_slice("/",1))
		check(scene!=null,id+" model present")
		if not scene: continue
		for part:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			var raw:=part.mesh
			var before:=raw.get_aabb()
			var art:=PieceNode._finish(raw,id,family)
			check(raw.get_aabb()==before,id+" source bounds unchanged")
			check(art==PieceNode._finish(raw,id,family),id+" cached")
			original+=counts(CameraFade.piece_look(raw))
			finished+=counts(art)
			check_trim(raw,art,id)
		scene.free()
	print("FURNITURE surfaces/triangles ",original," -> ",finished)

func test_workshop_replacements() -> void:
	var sculpt=preload("res://src/art/workshop_sculpt.gd")
	for id:String in sculpt.REBUILT+sculpt.PARTS.keys():
		var model:=Look.forged("stations",id)
		var part:=model.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		var mesh:=part.mesh
		var last:=mesh.get_surface_count()-1
		var finish:=mesh.surface_get_material(last) as ShaderMaterial
		check(finish!=null and finish.shader==preload("res://src/art/forged_goods.gdshader"),id+" new finish")
		var box:=mesh.get_aabb()
		check(box.position.is_finite() and box.size.is_finite() and box.size.y>.05,id+" finite model")
		if id=="crate_ore_fill":
			check(box.size.x<.81 and box.size.z<.6 and box.end.y>.48,"ore fits the rim and heaps above it")
		if id=="anvil":
			var points:PackedVector3Array=mesh.surface_get_arrays(last)[Mesh.ARRAY_VERTEX]
			var top:=-INF
			for point in points:
				if point.x>.2:
					top=maxf(top,point.y)
					if point.y>.50: check(point.y>=.707,"horn stays inside the base of the face")
			check(top<.855,"horn stays below the face")
		if id in sculpt.HEAT:
			var before:=model.get_child_count()
			sculpt.mount_heat(model,id)
			var mouths:=2 if id=="twin_smelter" else 1
			check(model.get_child_count()==before+mouths*2,id+" fire and light per mouth")
		if id=="bellows":
			var points:PackedVector3Array=mesh.surface_get_arrays(last)[Mesh.ARRAY_VERTEX]
			var tip:=AABB(Vector3(-.31,.201,0),Vector3.ZERO)
			for point in points:
				if point.x<-.28: tip=tip.expand(point)
			check(tip.size.y<.12 and box.size.y>.49,"bellows close to a narrow hinge")
		if id=="glow_marker":
			var uvs:PackedVector2Array=mesh.surface_get_arrays(last)[Mesh.ARRAY_TEX_UV]
			var flags:=0
			for uv in uvs:
				if uv.x>6.5 and uv.x<7.5: flags+=1
			check(flags>10,"weighted cloth on marker")
		model.free()
	var pot:=Look.forged("stations","cooking_pot")
	var steam:=pot.get_node_or_null("Steam") as MeshInstance3D
	check(steam!=null and steam.position.y>.69 and steam.cast_shadow==0,"steam over the pot")
	pot.free()
