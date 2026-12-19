extends TestCase

func test_opening_cut_pose() -> void:
	var model:=DwarfModel.new()
	model.face="happy"
	tree.root.add_child(model)
	model.set_held("sword_bronze")
	model.set_shield("shield_bronze")
	model.set_wear(["armor_chest_bronze","armor_head_bronze"])
	model.attack(.49,false,0)
	var pose:=model.combat_pose
	check(pose.opening_cut(),"uses live shield cut")
	var lamp:=Lantern.new()
	pose.belt_mount.add_child(lamp)
	var muted:=Sfx.muted
	Sfx.muted=false
	var swings:=_count_sound("swing_light")
	for i in range(49):
		model._process(.01 if i else 0.)
		check_eq(_count_sound("swing_light"),swings+(1 if i>=9 else 0),"one cue at release")
		var body:=pose.body
		var head:Transform3D=body.frames.head
		check(head.basis.is_conformal() and is_equal_approx(head.basis.determinant(),1.),"F280 rigid head")
		check((body.shield.transform*body.HANDLE).distance_to(body.frames.hand_l.origin)<.0001,"shield handle")
		check(pose.clothes.cape.is_visible_in_tree(),"cape stays visible")
		check(model.hip_point().distance_to(body.frames.pelvis.origin)>.25,"belt hook outside hips")
	Sfx.muted=muted
	pose.advance(.02)
	model.set_pose(true,false,true)
	check(model.dwarf_rig.visible and not pose.body.visible and lamp.get_parent()==model.hip,"guard restores belt")
	model.free()

func _count_sound(cue:String) -> int:
	var count:=0
	for node in tree.root.get_children():
		if node is AudioStreamPlayer3D and node.stream in Sfx._variants(cue):
			count+=1
	return count

func test_opening_cut_authority() -> void:
	var host:=GameAuthority.new()
	tree.root.add_child(host)
	var player:=Node3D.new()
	host.add_child(player)
	var ps:=host.add_player(1,player)
	ps.inventory.add_worn("sword_stone")
	host.request_select_slot(1,first_item_slot(ps))
	check(not host.sword_and_shield(ps),"bare offhand")
	ps.inventory.add_worn("shield_stone")
	ps.lantern_stowed=true
	check(host.sword_and_shield(ps),"host sees the shield")
	var mm:=host.monsters
	var muted:=Sfx.muted
	Sfx.muted=false
	var before:=_count_sound("sword_cut")
	var clang:=_count_sound("shell_clank")
	mm._ev_spawn(91,"cave_spider",Vector3(0,0,-10),false,0)
	var victim:=mm.get_monster(91)
	victim.state=Monster.State.CHASE
	var targets:=PackedInt32Array([91])
	check_eq(mm.request_attack(1,targets,false,0,false),0,"miss")
	check_eq(_count_sound("sword_cut"),before,"miss has no contact")
	victim.position=Vector3(0,0,-1)
	check(mm.request_attack(1,targets,false,0,false)>0,"hit")
	check_eq(_count_sound("sword_cut"),before+1,"one confirmed impact")
	mm._ev_spawn(92,"prop_warden",Vector3(0,0,1),false,0)
	var warden:=mm.get_monster(92)
	player.global_position=warden.global_position-warden.model.global_basis.z.normalized()
	check(mm._shield_blocks(warden,player.global_position,false),"front guard")
	mm.request_attack(1,PackedInt32Array([92]),false,0,false)
	check_eq(_count_sound("shell_clank"),clang+1,"one block")
	check_eq(_count_sound("sword_cut"),before+1,"no body cue on block")
	mm._ev_shield_block(1,Vector3.ZERO,Vector3.FORWARD)
	check_eq(_count_sound("shell_clank"),clang+1,"defender ignores echo")
	mm._ev_shield_block(2,Vector3.ZERO,Vector3.FORWARD)
	check_eq(_count_sound("shell_clank"),clang+2,"observer hears one clang")
	Sfx.muted=muted
	host.free()

func test_opening_cut_shoulder_clearance() -> void:
	var viewer=load("res://src/debug/sword_study.tscn").instantiate()
	tree.root.add_child(viewer)
	viewer.set_process(false)
	var actor:Skeleton3D=viewer.actor
	var shoulder:=actor.find_bone("shoulder_l")
	for dress in [2,3]:
		viewer._dress(dress)
		var points:=PackedVector3Array()
		for part in viewer.outfit.sets[dress]:
			if "chest" not in part.name:continue
			for surface in part.mesh.get_surface_count():
				var a:Array=part.mesh.surface_get_arrays(surface)
				if a[Mesh.ARRAY_WEIGHTS]==null:continue
				for j in a[Mesh.ARRAY_VERTEX].size():
					var slot:int=a[Mesh.ARRAY_BONES][4*j+3]
					if a[Mesh.ARRAY_WEIGHTS][4*j+3]>.999 and part.skin.get_bind_bone(slot)==shoulder:
						points.append(part.skin.get_bind_pose(slot)*a[Mesh.ARRAY_VERTEX][j])
		check(not points.is_empty(),"metal shoulder vertices")
		var gap:=INF
		for j in 121:
			actor.apply(viewer.Motion.sample(0,j/120.))
			var local:Transform3D=actor.shield.transform.affine_inverse()*actor.frames.shoulder_l
			for v in points:
				var p:=local*v
				var rim:=Vector2(p.x,p.y-.272).length()-.228
				gap=minf(gap,maxf(rim,absf(p.z)-.025))
		print("Opening shoulder clearance ",dress," ",gap)
		check(gap>.01,"F1368 shoulder plate crosses shield")
	viewer.free()
