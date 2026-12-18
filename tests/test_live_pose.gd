extends TestCase

func test_player_actions() -> void:
	var model:=DwarfModel.new()
	model.face="happy"
	tree.root.add_child(model)
	var pose:=model.combat_pose
	check(pose!=null,"player has combat poses")
	if not pose:
		model.free()
		return
	model.set_shield("shield_bronze")
	for id in ["sword_copper","mace_bronze","spear_bronze","axe_2h_bronze","mace_2h_bronze","pickaxe_stone","axe_bronze","masons_shovel","crossbow_stone"]:
		model.set_held(id)
		model.swinging=false
		if id=="axe_2h_bronze":model.set_shield("")
		if id=="crossbow_stone":
			model.set_pose(false,true,false)
			check_eq(pose.action,"aim","aim")
			model.react("shoot")
			model.attack(.3,false)
			check_eq(pose.action,"shoot","recoil")
			model.react("reload",1.)
		elif id in ["pickaxe_stone","axe_bronze","masons_shovel"]:model.swing(1.)
		else:model.attack(1.,false,Combat.combo_hits(Combat.weapon_of(id),2)-1)
		check(pose.ready and pose.action!="","action "+id)
		if not pose.ready:continue
		pose.advance(pose.beat*pose.length)
		if pose.kit.kind!=0:check_near(pose.kit.cycle,pose.contact,.0001,"contact "+id)
		check(model._trail_socket()!=model._hand and not model.dwarf_rig.visible,"single model "+id)
		pose.advance(1.)
		check(model.dwarf_rig.visible and not pose.body.visible,"restore "+id)
	model.set_held("axe_2h_copper")
	model.attack(2.,true,0)
	check(pose.kit.heavy,"power swing")
	model.react("hit")
	check(model.dwarf_rig.visible and pose.action=="","hit interrupts")
	model.free()

func test_attack_angles() -> void:
	check_eq(DwarfFight.strike_arc("spear",false,2),70.,"a thrust cannot hit behind")
	check_eq(DwarfFight.strike_arc("mace_2h",false,0),70.,"first hammer blow is aimed")
	check_eq(DwarfFight.strike_arc("mace_2h",false,1),360.,"hammer turn hits behind")
	check_eq(DwarfFight.strike_arc("axe_2h",false,1),160.,"return cut stays in front")
	check_eq(DwarfFight.strike_arc("axe_2h",false,2),360.,"axe sweep hits behind")

func test_mixed_armor_and_interrupt() -> void:
	var player:=DwarfModel.new()
	player.face="happy"
	tree.root.add_child(player)
	player.set_held("spear_bronze")
	player.set_wear(["armor_chest_bronze","armor_feet_copper"])
	player.attack(.6,false,0)
	var pose:=player.combat_pose
	check(pose.body.visible,"mixed armor active")
	for key in ["happy_body_head","bronze_armor_chest_plate","copper_armor_feet_plate"]:
		var node:=pose.body.get_node_or_null(key)
		check(node!=null and node.visible,key+" equipped")
	player.set_motion(1.,true,true)
	check(player.dwarf_rig.visible and not pose.body.visible,"roll restores locomotion")
	player.set_held("pickaxe_copper")
	player.swinging=false
	player.swing(.8)
	check_eq(pose.kit.kind,6,"changed tool")
	player.set_held("")
	check(player.dwarf_rig.visible,"unequip restores player")
	player.free()

func test_frames_and_lantern() -> void:
	var player:=DwarfModel.new()
	player.face="happy"
	tree.root.add_child(player)
	var lamp:=Lantern.new()
	player.left_hand.add_child(lamp)
	lamp.set_process(false)
	player.set_held("pickaxe_stone")
	player.set_wear([])
	player.swing(1.)
	await frames(2)
	var pose:=player.combat_pose
	check(pose.elapsed>0. and pose.body.visible,"game process advances a swing")
	check(lamp.get_parent()==pose.hand_mount and lamp.is_visible_in_tree(),"lamp follows the visible hand")
	player.set_held("sword_copper")
	check(lamp.get_parent()==player.left_hand and lamp.is_visible_in_tree(),"restores lamp mount")
	player.attack(.4,false,0)
	await frames(2)
	player.set_pose(true,false,false)
	check(player.dwarf_rig.visible and not pose.body.visible,"guard takes over")
	player.free()
