extends TestCase
const Detail = preload("res://src/art/ember_detail.gd")


func test_eyes_and_armour_follow_body() -> void:
	for kind: String in ["rock_beetle","great_rock_beetle"]:
		var data: Dictionary = Monsters.LIST[kind]
		for index in 4:
			var beast := MonsterModel.build(data.shape,data.color,data.size,false,kind,index)
			tree.root.add_child(beast)
			var label: String = kind+" "+MonsterModel.LOOKS[index]
			var body := beast.find_child("body",true,false) as MeshInstance3D
			check(body!=null,label+" forged")
			var eyes := beast.get_meta("eye_mat") as StandardMaterial3D
			var lens := body.get_node("AmberEyes") as MeshInstance3D
			var plates := body.get_node("Shale") as MeshInstance3D
			check(lens.get_active_material(0)==eyes and eyes.emission_texture!=null,label+" lens")
			check(plates.mesh.get_faces().size()<=2400,label+" trim budget")
			check(beast.get_meta("legs").size()==6,label+" walk")
			var swaps := Detail.fit(beast,"rock_beetle")
			for near in [true,false]:
				Detail.dress(swaps,near)
				MonsterModel.set_angry(beast,true)
				MonsterModel.set_glow(beast,1.)
				check(eyes.emission.r>eyes.emission.g*5 and eyes.emission_energy_multiplier>1.,label+" charge")
				MonsterModel.set_angry(beast,false)
				MonsterModel.set_glow(beast,0.)
				check(eyes.emission.g>.5 and is_equal_approx(eyes.emission_energy_multiplier,.6),label+" reset")
				check(not beast.get_meta("glow_mats",[]).is_empty(),label+" back gland")
			beast.free()


func test_charge_flash_is_local() -> void:
	var a:=MonsterModel.build("rock_beetle",Color.WHITE,.9,false,"rock_beetle",0)
	var b:=MonsterModel.build("rock_beetle",Color.WHITE,.9,false,"rock_beetle",4)
	var other:=b.get_meta("eye_mat") as StandardMaterial3D
	var before:=other.emission
	MonsterModel.set_angry(a,true)
	check(other!=a.get_meta("eye_mat") and other.emission==before,"independent charge signals")
	check(a.find_child("Shale",true,false).mesh==b.find_child("Shale",true,false).mesh,"shared plates")
	a.free()
	b.free()

func test_mandible_motion_and_charge_bounds() -> void:
	for index in 4:
		var beast:=MonsterModel.build("rock_beetle",Color.WHITE,.9,false,"rock_beetle",index)
		tree.root.add_child(beast)
		var parts:=beast.find_children("*","MeshInstance3D",true,false)
		var old:=parts.filter(func(m): return m.name not in ["Spines","Hook"])
		var box:=AABB(Vector3.ZERO,Vector3.ZERO)
		for p in HitShapes._mesh_points(old,beast):
			box=box.expand(p)
		var now:=box
		for p in HitShapes._mesh_points(parts,beast):
			now=now.expand(p)
		check(now.is_equal_approx(box),"charge bounds %d %s %s"%[index,box,now])
		var gait=beast.get_meta("beetle_motion")
		gait.advance(1.,0.,.9)
		gait.pose(0.,0.,0.,false)
		var jaw:Node3D=gait.jaws[0][0]
		var rest:=jaw.transform
		gait.pose(.84,0.,0.,false)
		check(absf(jaw.rotation.y)>.45,"jaw opens")
		gait.pose(0.,1.,0.,false)
		check(absf(jaw.rotation.y)<.3,"snap on contact")
		gait.pose(0.,0.,0.,false)
		check(rest.is_equal_approx(jaw.transform),"jaw resets")
		for row in gait.limbs:
			var tip:Vector3=row[0].transform*row[1].transform*row[4]
			check(tip.distance_to(row[5])<.01,"planted toe")
		for time:float in [.42,.58,.79,.94,1.23]:
			gait.advance(time,0.,.9)
			gait.pose(0.,0.,0.,false)
			var left:Vector3=jaw.transform*Vector3(.045,-.079,.243)
			var right:Vector3=gait.jaws[1][0].transform*Vector3(-.045,-.079,.243)
			var gap:=left.distance_to(right)
			check(gap<.004 if time in [.58,.94] else gap>.14,"clack gap %s at %s"%[gap,time])
		beast.free()
