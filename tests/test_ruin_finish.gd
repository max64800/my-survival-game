extends TestCase

func test_ruin_variants_and_junk() -> void:
	var count := 0
	var colored := 0
	for folder: String in ["build","dungeon","decor"]:
		var dir := "res://assets/models/"+folder+"/"
		for file in ResourceLoader.list_directory(dir):
			if not file.ends_with(".glb"): continue
			var id := file.get_basename().get_slice("__",0)
			if folder=="build" and id not in PieceNode.RuinFinish.DAMAGED: continue
			if folder=="dungeon" and not (id.begins_with("junk_") or id in ["wall_broken","wall_old","mine_frame_fallen","floor_crumbling_brick","floor_crumbling_flagstone"]): continue
			if folder=="decor" and id not in ["barrel_smashed","bookshelf_collapsed","mossy_bench"]: continue
			var inst := (load(dir+file) as PackedScene).instantiate()
			var changed := false
			for mi: MeshInstance3D in inst.find_children("*","MeshInstance3D",true,false):
				if not mi.mesh: continue
				var raw := mi.mesh
				var box := raw.get_aabb()
				var key := folder+"/"+file
				var before := CameraFade.see_mesh(raw,DungeonBuild.lies_low(key),mi)
				var mesh := DungeonBuild.shell_look(key,mi)
				check(DungeonBuild.shell_look(key,mi)==mesh,key+" cache")
				check(mi.mesh==raw and raw.get_aabb()==box,key+" original")
				check(mesh.get_surface_count()<=before.get_surface_count(),key+" draw budget")
				if id not in ["mine_frame_fallen","junk_rubble_brick"]:
					check(mesh.get_aabb()==before.get_aabb(),key+" bounds")
				else:
					check(mesh.get_faces().size()>before.get_faces().size(),key+" braces")
				for i in mesh.get_surface_count():
					var m := mesh.surface_get_material(i) as ShaderMaterial
					var finish := {"clay_brick":"HEARTHBRICK","cut_stone":"STONEHOLD"}.get(DungeonBuild._floor_family(key),"RUIN_FINISH") as String
					if m and ("#define "+finish) in m.shader.code:
						changed=true
						check(m.get_shader_parameter("keep_low")==DungeonBuild.lies_low(key),key+" floor fade")
						check(m!=before.surface_get_material(i),key+" own material")
			count+=1
			if changed: colored+=1
			else: print("No wear: ",file)
			inst.free()
	print("Dungeon variants and junk ",colored," of ",count)
	check(count>=85 and count==colored,"full wear coverage")


func test_room_fades_separate_from_player_builds() -> void:
	for family: String in ["cut_stone","plank_root","clay_brick"]:
		var key := "build/wall__"+family+".glb"
		var inst := (load("res://assets/models/"+key) as PackedScene).instantiate()
		var mi := inst.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
		var shell := DungeonBuild.shell_look(key,mi)
		var placed := PieceNode._finish(mi.mesh,"wall",family)
		check(shell!=placed and shell.get_faces().size()==placed.get_faces().size(),family+" same trim")
		var m := shell.surface_get_material(0) as ShaderMaterial
		m.set_shader_parameter("see_amount",.6)
		check(placed.surface_get_material(0)!=m and is_zero_approx(placed.surface_get_material(0).get_shader_parameter("see_amount")),family+" isolated")
		m.set_shader_parameter("see_amount",0.)
		inst.free()
	check(not DungeonBuild._weathered("dungeon/trap_tripwire_wall.glb"),"trap signal")
	check(not DungeonBuild._weathered("dungeon/molten_pool.glb"),"lava")


func test_rubble_visual_and_solid() -> void:
	for id: String in ["door_broken","barrel_smashed","ruin_rubble"]:
		var family := "plank_root" if id=="barrel_smashed" else "cut_stone"
		var body := Rubble.new()
		Engine.get_main_loop().root.add_child(body)
		body.setup(91,id,family,Transform3D.IDENTITY,Transform3D.IDENTITY,false)
		var mi := body.get_child(1) as MeshInstance3D
		var collision := body.get_child(0) as CollisionShape3D
		check(mi.mesh!=null and mi.material_override==null,id+" detailed model")
		check(mi.mesh==Rubble.fallen_look(id,family),id+" cached")
		check(collision.shape.size==Pieces.LIST[id].size,id+" unchanged collision")
		check(Pieces.box(id,Vector3.ZERO,0).grow(.002).encloses(mi.mesh.get_aabb()),id+" fits")
		check(body.hits==0 and body.rubble_id==91 and Rubble.HITS==3,id+" mining")
		body.free()


func test_restored_moss_and_removed_bed() -> void:
	for suffix: String in ["","_v1","_v2"]:
		var model := "build/wall_mossy__clay_brick"+suffix+".glb"
		var inst := (load("res://assets/models/"+model) as PackedScene).instantiate()
		for mi: MeshInstance3D in inst.find_children("*","MeshInstance3D",true,false):
			var raw := CameraFade.see_mesh(mi.mesh,DungeonBuild.lies_low(model),mi)
			var styled := DungeonBuild.shell_look(model,mi)
			check(styled!=raw and styled.get_faces()==raw.get_faces(),model+" original growth")
		inst.free()
	check(not ResourceLoader.exists("res://assets/models/dungeon/barrow_moss_bed.glb"),"retired moss bed")


func test_masonry_chunks() -> void:
	for id: String in ["crumbling_brick","broken_flagstone","crumbling_flagstone","orrin_echo_1","orrin_echo_2","orrin_echo_3"]:
		var key := "dungeon/floor_"+id+".glb"
		var inst := (load("res://assets/models/"+key) as PackedScene).instantiate()
		var clay := "brick" in id or "echo" in id
		var expected := "hbbrick" if clay else "greystone"
		var found := false
		for i in 9:
			var m := inst.find_child("chunk_"+str(i),true,false) as MeshInstance3D
			check(m!=null and m.mesh.get_faces().size()>0,id+" chunk "+str(i))
			if not m: continue
			for j in m.mesh.get_surface_count():
				if m.mesh.surface_get_material(j).resource_name.begins_with(expected): found=true
		check(found,id+" kit material")
		DungeonBuild._join_paints(inst,key)
		for mi: MeshInstance3D in inst.find_children("*","MeshInstance3D",true,false):
			check(mi.mesh.get_surface_count()<=1,id+" joined")
		inst.free()
