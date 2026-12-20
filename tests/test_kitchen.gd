extends TestCase


func test_kitchen_shows_and_serves_the_cooking_queue() -> void:
	var room := Node3D.new()
	tree.root.add_child(room)
	var auth := GameAuthority.new()
	auth.stations_root = Node3D.new()
	auth.drops_root = Node3D.new()
	room.add_child(auth.stations_root)
	room.add_child(auth.drops_root)
	room.add_child(auth)
	var player := Node3D.new()
	room.add_child(player)
	var ps := auth.add_player(1, player)
	auth._ev_place_station(1, "campfire", Vector3(1.5, 0, 0), 0.0)
	auth._ev_place_station(2, "cooking_pot", Vector3(1.5, Station.POT_HEIGHT, 0), 0.0)
	auth._ev_place_station(3, "stone_oven", Vector3(3, 0, 0), 0.0)
	auth._ev_place_station(4, "campfire", Vector3(9, 0, 0), 0.0)
	var fire: Station = auth.stations[1]
	check_eq(Station.fire_near_oven(auth.stations[3], auth.stations.values()), fire, "oven resolves to its nearest fire")
	check_eq(fire.level(), 3, "oven and pot unlock the full kitchen")
	ps.inventory.add("glowcap", 2)
	ps.inventory.add("bat_meat", 1)
	ps.inventory.add("moss", 1)
	var panel := CraftPanel.new()
	room.add_child(panel)
	panel.open_for(fire)
	var active := panel.find_child("CookingNow", true, false) as Label
	var waiting := panel.find_child("QueuedDishes", true, false) as ItemList
	var finished := panel.find_child("FinishedDishes", true, false) as Label
	check_eq(active.text, "Nothing cooking", "empty kitchen is explicit")
	var skewer := panel.find_child("KitchenRecipe_dish_glowcap_skewer", true, false) as Button
	var tea := panel.find_child("KitchenRecipe_moss_tea", true, false) as Button
	check_eq((tea.get_node("Availability") as Label).text, "Missing ingredients", "idle recipes show why they cannot cook")
	skewer.pressed.emit()
	panel._craft_button.pressed.emit()
	var activity := tree.get_first_node_in_group("craft_activity")
	check(activity != null and fire.jobs.is_empty(), "cooking opens the minigame before spending materials")
	if activity == null:
		room.queue_free()
		return
	for i in 2:
		activity._age = 0.77 * activity.SEAR_SECONDS
		activity._rest = 0.0
		activity.tap()
	await tree.create_timer(0.75).timeout
	check(auth.request_craft(1, "dish_seared_critter", fire.station_id), "host queues a different second dish")
	check_eq(ps.inventory.count_of("glowcap"), 0, "cooking consumes the ingredients")
	check_eq(fire.jobs.size(), 2, "both orders are queued")
	if fire.jobs.size() != 2:
		room.queue_free()
		return
	check_near(float(fire.jobs[1].left), 10.0, 0.01, "waiting job has its full time")
	panel.refresh()
	check(active.text.begins_with("Cooking Glowcap Skewer"), "first order has a countdown")
	check_eq(waiting.get_item_count(), 1, "second order is marked queued")
	check(waiting.get_item_text(0).contains("Seared Bat") if waiting.get_item_count() > 0 else false, "waiting order names its dish")
	check(auth.finished_cooking_at(fire).is_empty(), "nothing is ready before cooking finishes")
	fire.jobs[0].left = 0.01
	await tree.create_timer(0.3).timeout
	check(active.text.begins_with("Cooking Seared Bat"), "next order starts without reopening the panel")
	check(finished.text.contains("Ready to pick up") and finished.text.contains("Glowcap Skewer"), "finished food shows next to the active order")
	check_eq(auth.finished_cooking_at(auth.stations[4]), {}, "food only appears at the fire that cooked it")
	check_eq(auth.finished_cooking_at(fire).get("dish_glowcap_skewer", 0), 1, "one serving waits at the fire")
	check_eq(auth.drop_count(), 1, "one finished pickup was created")
	if auth.drop_count() == 1:
		check(auth.request_pickup(1, auth._drops.keys()[0]), "finished meal can be picked up")
		check(auth.finished_cooking_at(fire).is_empty(), "picked-up food no longer shows as ready")
		var stamina := ps.vitals.max_stamina()
		for i in Inventory.SIZE:
			if ps.inventory.get_slot(i).get("id") == "dish_glowcap_skewer":
				check_eq(auth.request_eat(1, i), "ate", "meal can be eaten from the bag")
				break
		check_near(ps.vitals.max_stamina() / stamina, 1.1, 0.01, "cooked meal grants the expected stamina buff")
	ps.inventory.add("glowcap", 2)
	while fire.can_queue():
		fire.queue_job("dish_seared_critter", 1, 10.0)
	panel.refresh()
	check(panel._craft_button.disabled and panel._craft_button.text == "Queue full", "a full queue is clear in the kitchen")
	check(not auth.request_craft(1, "dish_glowcap_skewer", 1), "the host also refuses a full queue")
	check_eq(ps.inventory.count_of("glowcap"), 2, "refusing a full queue leaves ingredients in the bag")
	room.queue_free()
