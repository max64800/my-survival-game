extends TestCase

func test_brick_render_and_solid() -> void:
	var count := 0
	for file in ResourceLoader.list_directory("res://assets/models/build"):
		if not file.ends_with("__clay_brick.glb"):
			continue
		var id := file.get_slice("__",0)
		if not Pieces.LIST.has(id):
			continue
		var raw := PieceNode.forged_mesh(id,"clay_brick")
		check(raw != null,id+" loads")
		if not raw: continue
		var solid := PieceMesh.solid(id)
		var old := CameraFade.piece_look(raw)
		var box := old.get_aabb()
		var faces := old.get_faces().size()
		var n := old.get_surface_count()
		var result := PieceNode._finish(raw,id,"clay_brick")
		var extra := id in PieceNode.Hearthbrick.TRIM
		check(result.get_surface_count()==n,id+" surface budget")
		check(old.get_surface_count()==n and old.get_faces().size()==faces,id+" source untouched")
		if id=="wall_mossy":
			check(result!=old and result.get_faces().size()==faces,"weathered wall with original moss geometry")
		elif extra:
			var dressed := PieceNode.Hearthbrick._dressed(raw,id)
			var trim: PackedVector3Array = dressed.surface_get_arrays(raw.get_surface_count())[Mesh.ARRAY_VERTEX]
			var envelope := Pieces.box(id,Vector3.ZERO,0).grow(.001)
			for v in trim:
				if not envelope.has_point(v):
					check(false,id+" trim exceeds snap envelope "+str(v))
					break
			check(result.get_faces().size()<=faces+2000,id+" trim budget")
		else:
			check(result.get_aabb()==box and result.get_faces().size()==faces,id+" geometry")
		check(PieceMesh.solid(id)==solid,id+" collision cache")
		check(PieceNode._finish(raw,id,"clay_brick")==result,id+" render cache")
		var found := false
		for i in result.get_surface_count():
			var mat := result.surface_get_material(i) as ShaderMaterial
			if mat and id in PieceNode.RuinFinish.DAMAGED and "#define RUIN_FINISH" in mat.shader.code:
				for style in mat.get_shader_parameter("patina"):
					if style.x>=0: found=true
			if mat and "#define HEARTHBRICK" in mat.shader.code:
				for k in mat.get_shader_parameter("kiln"):
					if k.x>=0: found = true
		if found: count+=1
		else: print("No clay layers in ",id)
	print("Hearthbrick models finished ",count)
	check(count>=67,"construction kit")
	var stone := PieceNode.forged_mesh("wall","cut_stone")
	check(PieceNode._finish(stone,"wall","cut_stone")==PieceNode.Stonehold.look(stone,"wall"),"stone uses its own finish")
