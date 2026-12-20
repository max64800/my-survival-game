extends TestCase
## F796: the dev menu's teleport list holds the start, your bed and every place the world grew.


func test_teleport_list_has_every_place() -> void:
	var maker := CaveMaker.new()
	maker.spawn_point = Vector3(1, 2, 3)
	maker.manor_spot = {room = 0, pos = Vector3(40, 0, 5), turn = 0.0}
	var at := DevMenu.places(maker, Vector3(7, 0, 7))
	check_eq(at.get("Start"), Vector3(1, 2, 3), "the start")
	check_eq(at.get("Your bed"), Vector3(7, 0, 7), "your bed")
	check_eq(at.get("Manor"), Vector3(40, 0, 5), "a place the world grew")
	maker.outpost_spot = {}
	check(not DevMenu.places(maker).has("Outpost"), "a place this world didn't grow is left out")
	check(not DevMenu.places(maker).has("Your bed"), "no bed yet: no bed button")


func test_every_craft_preview_opens_without_a_station() -> void:
	if not DevMenu.enabled():
		return
	var dev := DevMenu.new()
	tree.root.add_child(dev)
	var modes := ["roast", "stew", "oven", "brew", "socket", "remove", "combine", "armor", "harvest"]
	for kind: String in modes:
		var button := dev.find_child("CraftPreview_" + kind, true, false) as Button
		check(button != null, kind + " has a dev menu entry")
		if button == null:
			continue
		var card := button.get_child(0) as TextureRect
		check(card != null and card.texture != null and card.mouse_filter == Control.MOUSE_FILTER_IGNORE, kind + " preview card leaves the button clickable")
		button.pressed.emit()
		var sample := tree.get_first_node_in_group("craft_activity")
		check(sample != null, kind + " opens from the dev menu without materials")
		if sample:
			check_eq(sample.kind, kind, "matches the selected activity")
			sample._close()
		await tree.process_frame
	dev.queue_free()
