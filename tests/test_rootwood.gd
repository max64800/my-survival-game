extends TestCase

func test_wood_render_and_solid() -> void:
	var count := 0
	for file in ResourceLoader.list_directory("res://assets/models/build"):
		if not file.ends_with("__plank_root.glb"):
			continue
		var id := file.get_slice("__",0)
		if not Pieces.LIST.has(id) or id in PieceNode.Rootwood.OTHER:
			continue
		var raw := PieceNode.forged_mesh(id,"plank_root")
		check(raw != null,id+" loads")
		if not raw: continue
		var solid := PieceMesh.solid(id)
		var old := CameraFade.piece_look(raw)
		var box := old.get_aabb()
		var faces := old.get_faces().size()
		var n := old.get_surface_count()
		var result := PieceNode.Rootwood.look(raw,id,"plank_root")
		var has_trim := id in PieceNode.Rootwood.FRAMES or id=="door" or id in [
			"roof_26","roof_45","roof_26_outer","roof_45_outer","roof_26_ridge","roof_45_ridge"]
		if has_trim:
			check(result.get_faces().size()>faces and result.get_faces().size()<=faces+1800,id+" trim budget")
			var trim: PackedVector3Array = result.surface_get_arrays(n)[Mesh.ARRAY_VERTEX]
			var envelope := Pieces.box(id,Vector3.ZERO,0).grow(.001)
			for v in trim:
				if not envelope.has_point(v):
					check(false,id+" trim exceeds snap envelope "+str(v))
					break
			if id.begins_with("roof_"):
				var foot := AABB(trim[0],Vector3.ZERO)
				for v in trim: foot=foot.expand(v)
				check(absf(foot.position.y)<.001 and foot.end.z>=.999,id+" seats on wall")
			elif id!="door":
				check(absf(result.get_aabb().end.y-Pieces.LIST[id].size.y)<.003,id+" cap")
		else:
			check(result.get_aabb()==box and result.get_faces().size()==faces,id+" geometry")
		check(result.get_surface_count()==n+int(has_trim),id+" surface budget")
		check(PieceMesh.solid(id)==solid,id+" collision cache")
		check(PieceNode.Rootwood.look(raw,id,"plank_root")==result,id+" render cache")
		var found := false
		for i in n:
			var mat := result.surface_get_material(i) as ShaderMaterial
			if mat and "ROOTWOOD" in mat.shader.code:
				for style in mat.get_shader_parameter("styles"):
					if style.x >= 0: found = true
			elif mat and mat.shader==PieceNode.Rootwood.FINISH:
				found=true
		check(found,id+" finished wood")
		count+=1
	print("Rootwood models checked ",count)
	check(count>=40,"full construction kit")
	for family in ["cut_stone","clay_brick"]:
		var raw := PieceNode.forged_mesh("wall",family)
		check(PieceNode.Rootwood.look(raw,"wall",family)==CameraFade.piece_look(raw),family+" unchanged")
