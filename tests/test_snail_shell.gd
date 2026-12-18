extends TestCase
const Detail=preload("res://src/art/ember_detail.gd")

func test_shell_and_ground_contact() -> void:
	for i in 4:
		var model:=MonsterModel.build("rock_snail",Color.WHITE,1.,false,"rock_snail",42,"",i)
		tree.root.add_child(model)
		var body:=model.find_child("body",true,false) as MeshInstance3D
		var foot:MeshInstance3D=model.get_meta("foot")
		var rest:=foot.global_position
		var fringe:MeshInstance3D=model.get_meta("snail_fringe")
		var swaps:=Detail.fit(model,"rock_snail")
		check(fringe.get_parent().name=="soft_body","moss retracts with face")
		check(not body.has_node("Shields") and swaps[0][5]==null,"no floating shell details")
		check(model.get_meta("stalks").size()==2,"eye hinges")
		for near in [true,false]:
			Detail.dress(swaps,near)
			check(body.get_active_material(0) is ShaderMaterial,"paint survives detail swap")
			model.set_meta("snail_bite",.3)
			model.set_meta("spit_t0",2.)
			model.set_meta("spit_len",.8)
			for frame in 100:
				MonsterModel.animate(model,.6,1.,frame*.04)
				check_near(foot.global_position.y,rest.y,.001,"foot stays grounded")
				check(fringe.global_transform.is_finite(),"fringe follows motion")
			MonsterModel.set_shell(model,true)
			check(model.get_meta("peek")[0].visible,"peek on")
			MonsterModel.set_shell(model,false)
			check(not model.get_meta("peek")[0].visible,"peek off")
		model.free()

func test_spit_arc_and_scrub() -> void:
	var effect:=preload("res://src/art/snail_spit.gd").new()
	tree.root.add_child(effect)
	effect.travel=Vector3(0.,.495,-1.91)
	effect.sample(-.02)
	check(not effect.visible,"no early launch")
	effect.sample(.11)
	var halfway:=effect.arc(.5)
	check(halfway.is_equal_approx(effect.travel*.5+Vector3.UP*.25),"arc midpoint")
	effect.sample(.22)
	check(effect.multimesh.visible_instance_count==16,"splash")
	check(effect.arc(1.).is_equal_approx(effect.travel),"target")
	effect.sample(.69)
	check(not effect.visible,"effect expires")
	effect.sample(.11)
	check(effect.visible and effect.multimesh.visible_instance_count==8,"seek backwards")
	effect.free()
