extends TestCase

func test_player_outfit_swaps() -> void:
	for face in ["happy", "topknot", "oldsly", "blond"]:
		var model := DwarfModel.new()
		model.face = face
		tree.root.add_child(model)
		var rig := model.dwarf_rig
		var outfit = rig.outfit
		var before := rig.skeleton.get_child_count()
		for tier in ["leather", "copper", "bronze"]:
			var ids := []
			for slot in ["head", "chest", "legs", "feet"]:
				ids.append("armor_%s_%s" % [slot, tier])
			model.set_wear(ids)
			await frames(2)
			check(not rig._body_head.visible and not rig._body_rings.visible, face+" fitted helmet")
			check(not outfit.harness.visible and outfit.cape.visible, tier+" replaces the belt")
			check(outfit.fabric.get_shader_parameter("poses").resource_path.ends_with(face+"_"+tier+"_cape.res"), "matching cloth")
			for piece in rig.skeleton.get_children():
				if piece is MeshInstance3D and piece.mesh.resource_path.contains("/v3/"):
					check(piece.skin != null and piece.get_node_or_null(piece.skeleton) == rig.skeleton, piece.name+" follows the player")
		model.set_wear(["armor_head_bronze","armor_chest_leather","armor_legs_copper"])
		check(outfit.body.body_foot_l.visible and outfit.chest == "leather" and outfit.legs == "copper","mixed pieces")
		model.set_wear([])
		await frames(2)
		check_eq(rig.skeleton.get_child_count(),before,"gear released")
		check(rig._body_head.visible and rig._body_rings.visible and outfit.harness.visible,"restored starting outfit")
		model.free()


func test_inventory_and_remote_player_outfits() -> void:
	Controls.setup()
	var room := Node3D.new()
	tree.root.add_child(room)
	var auth := GameAuthority.new()
	auth.drops_root = room
	room.add_child(auth)
	var player := Dwarf.new()
	player.face = "oldsly"
	room.add_child(player)
	var inventory := auth.add_player(1,player,false).inventory
	var friend := Dwarf.new()
	friend.is_local = false
	friend.peer_id = 2
	friend.face = "blond"
	room.add_child(friend)
	for tier in ["leather","copper","bronze"]:
		for slot in ["head","chest","legs","feet"]:
			inventory.slots[Inventory.equip_index(slot)] = {}
		var parts := ["cap","tunic","trousers","boots"] if tier=="leather" else ["helm","mail","greaves","boots"]
		for part in parts:
			inventory.add(part+"_"+tier,1)
		await frames(3)
		var worn := player._worn_items()
		check_eq(worn.size(),4,"all inventory slots supplied")
		friend._net_look("",false,false,"",worn)
		for dwarf: Dwarf in [player,friend]:
			var look = dwarf.model.dwarf_rig.outfit
			check_eq(look.chest,tier,"inventory or remote appearance applied")
			check_eq(look.face,dwarf.face,"wearer keeps their face")
			check_eq(look.legs,tier,"trousers follow inventory")
	room.free()
