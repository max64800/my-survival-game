extends TestCase

func test_bat_motion_variants() -> void:
	var data:Dictionary=Monsters.LIST["cave_bat"]
	for i in 4:
		var actor:=MonsterModel.build(data.shape,data.color,1.,false,"cave_bat",42,"",i)
		tree.root.add_child(actor)
		var motion=actor.get_meta("bat_motion")
		check(motion.wings.size()==2 and motion.webs.size()==4,"both wing fans are articulated")
		var swaps:=preload("res://src/art/ember_detail.gd").fit(actor,"cave_bat")
		check(swaps.size()==7,"body and all six wing sections swap")
		for near:bool in [true,false]:
			preload("res://src/art/ember_detail.gd").dress(swaps,near)
			var body:=actor.find_child("body",true,false) as MeshInstance3D
			check(body.get_active_material(0) is ShaderMaterial,"bat paint survives distance changes")
			check(body.get_active_material(1)==actor.get_meta("eye_mat"),"eye warning stays independent")
		motion.advance(0.,0.,1.,true)
		motion.advance(.01,0.,1.,false)
		check((actor.transform*motion.grip).length()<.001,"launch begins at the grip")
		for frame in 120:
			actor.rotation.y+=.02
			motion.advance(.01+frame/60.,3.,1.,false)
			motion.combat(minf(1.,frame/119.),0.,0.)
		check(actor.rotation.z<-.04,"leans into turns")
		var contact:=actor.transform
		motion.combat(0.,1.,0.)
		check(contact.is_equal_approx(actor.transform),"no snap at contact")
		motion.attack(0.,0.,0.)
		var neutral:=actor.transform
		motion.attack(0.,0.,1.)
		motion.attack(0.,0.,0.)
		check(neutral.is_equal_approx(actor.transform),"no flinch drift")
		actor.queue_free()
