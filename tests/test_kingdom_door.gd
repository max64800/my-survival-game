extends TestCase
## F1129 (owner, Dec 2): you wake in a big start hall with the Kingdom Door in its back wall. Touching it starts the
## zone 1 quest (request -> host -> everyone); the door opens for good once the host sets it open (F1131, the key).

var auth: GameAuthority
var player: Node3D
var door: KingdomDoor


func _setup() -> void:
	auth = GameAuthority.new()
	tree.root.add_child(auth)
	player = Node3D.new()
	tree.root.add_child(player)
	auth.add_player(1, player)
	auth.drops_root = Node3D.new()  # (F1319: the King's Key falls as a drop)
	auth.add_child(auth.drops_root)
	door = KingdomDoor.new()
	tree.root.add_child(door)


func _teardown() -> void:
	door.free()
	auth.queue_free()
	player.queue_free()


func test_touch_starts_the_quest_once() -> void:
	_setup()
	check(not Quest.started(auth.world_state), "no quest before you touch it")
	check(auth.request_touch_kingdom_door(1), "the first touch starts it")
	check_eq(Quest.step_id(auth.world_state), "find_king", "first step: find the lost king")
	check(not auth.request_touch_kingdom_door(1), "touching again only says it's sealed")
	check(not auth.kingdom_door_open(), "still shut")
	check(door.use_info().has("kingdom_door"), "shut: E on it touches it")
	auth.open_kingdom_door()
	check(door.use_info().is_empty(), "open: nothing to touch")
	check(auth.kingdom_door_open(), "the host opened it (saved in world_state)")
	check_eq(String(auth.world_state.get("kingdom_door", "")), "open", "saved for everyone")
	_teardown()


func test_hall_and_door_in_the_world() -> void:
	var was := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.LAYOUT_LATEST)
	for sd in [42, 7]:
		var m := CaveMaker.new(sd)
		check(m.start.has("gate"), "seed %d: the start is a hall with the door" % sd)
		if not m.start.has("gate"):
			continue
		var spawn: Vector3 = m.start.spawn
		check(m.sdf_at(spawn) > 0.5 and m.sdf_at(spawn + Vector3.UP) > 0.5, "seed %d: you wake in open air" % sd)
		check(not m.is_reserved(spawn), "seed %d: nothing reserved where you wake" % sd)
		check(m.is_reserved(m.hall_to_world(Vector3(0, 3, 1.5))), "seed %d: the door's steps are kept clear" % sd)
		for s in CaveMaker.HALL_STATUES + CaveMaker.HALL_PILLARS:
			var p := m.hall_to_world(Vector3(s.x, 1.0, s.y))
			check(m.is_reserved(p), "seed %d: statue/pillar at %s kept clear" % [sd, s])
			check(m.sdf_at(p) > 0.3, "seed %d: statue/pillar at %s stands in the hall's air" % [sd, s])
		# The door's wall: air in front of it, rock behind it; rock beside it hides the rolled-away wheel.
		check(m.sdf_at(m.hall_to_world(Vector3(0, 4.7, 3))) > 0.5, "seed %d: open air in front of the door" % sd)
		check(m.sdf_at(m.hall_to_world(Vector3(9.5, 4.7, -0.5))) < 0.0, "seed %d: rock right of the door hides the wheel" % sd)
		for l in m.start.loose:
			check(m._hall_floor_free(l, 0.0), "seed %d: loose rock %s off the door, statues and pillars" % [sd, l])
	CaveMaker.use_layout(was)


func test_door_pose() -> void:
	var d := KingdomDoor.new()
	tree.root.add_child(d)
	d._pose(0.0)
	check(d._wheel.position.distance_to(Vector3(0, KingdomDoor.WHEEL_ZC - KingdomDoor.SINK, 0)) < 0.001, "shut: the wheel in its frame")
	d._pose(KingdomDoor.OPEN_TIME)
	check(absf(d._wheel.position.x - KingdomDoor.ROLL) < 0.001, "open: rolled 7.4 m right")
	check(absf(d._wheel.position.z + KingdomDoor.PUSH) < 0.001, "open: pushed 0.56 back")
	check(absf(d._wheel.rotation.z + KingdomDoor.ROLL / KingdomDoor.WHEEL_R) < 0.001, "it turned as it rolled")
	d.queue_free()


## F1131: beating the Iron King drops the King's Key; the key opens the door and ends zone 1's quest (owner, Dec 11: no ghost).
func test_the_key_opens_the_door() -> void:
	_setup()
	auth.request_touch_kingdom_door(1)
	check(not auth.kingdom_door_open(), "no key: the door stays shut")
	auth.king_freed(Vector3(3, 1, 3))
	check(bool(auth.world_state.get("king_key_dropped", false)), "the king dropped the key")
	var keys := auth._drops.values().filter(func(d): return d.item_id == Quest.KEY_ITEM)
	check_eq(keys.size(), 1, "one King's Key lies on the floor (F1319)")
	check_eq(Quest.step_id(auth.world_state), "walk_home", "quest: open the door")
	auth.king_freed(Vector3(3, 1, 3))
	check_eq(auth._drops.values().filter(func(d): return d.item_id == Quest.KEY_ITEM).size(), 1, "only one key, ever")
	auth.request_touch_kingdom_door(1)
	check(not auth.kingdom_door_open(), "the key on the floor doesn't open it: someone must carry it")
	var ps = auth.get_player(1)
	ps.inventory.add(Quest.KEY_ITEM, 1)
	check(not auth.request_touch_kingdom_door(1), "the touch opens it (no quest card)")
	check(auth.kingdom_door_open(), "the key opened the door")
	check_eq(ps.inventory.count_of(Quest.KEY_ITEM), 0, "the key stays in the door")
	check_eq(Quest.step_id(auth.world_state), "done", "zone 1's quest is done")
	_teardown()


func test_host_requires_the_player_to_be_at_the_kingdom_door() -> void:
	_setup()
	door.position = Vector3(40, 2, 20)
	door.rotation.y = PI / 2.0
	var friend := Node3D.new()
	tree.root.add_child(friend)
	auth.add_player(2, friend)
	var bag := auth.get_player(2).inventory
	check(not auth.request_touch_kingdom_door(2), "a distant player cannot start the quest")
	check(not Quest.started(auth.world_state), "the quest still waits for the first visit")
	player.global_position = door.to_global(Vector3(0, 1.3, 3))
	auth.request_touch_kingdom_door(1)
	bag.add(Quest.KEY_ITEM, 1)
	auth.request_touch_kingdom_door(2)
	check(not auth.kingdom_door_open(), "the door stays shut while the key carrier is away")
	check_eq(bag.count_of(Quest.KEY_ITEM), 1, "the distant player keeps the key")
	friend.global_position = door.to_global(Vector3(6.5, 1.3, 2))
	auth.request_touch_kingdom_door(2)
	check(auth.kingdom_door_open(), "a friend at the gate can open the shared door")
	check_eq(bag.count_of(Quest.KEY_ITEM), 0, "the key is consumed once")
	friend.queue_free()
	_teardown()


func test_the_great_hall_behind_the_door() -> void:
	var was := CaveMaker.layout
	CaveMaker.use_layout(CaveMaker.LAYOUT_LATEST)
	for sd in [42, 7]:
		var m := CaveMaker.new(sd)
		if not m.start.has("gate"):
			continue
		check(m.start.get("great_hall", false), "seed %d: the new layout always has the Great Hall" % sd)
		var y := CaveMaker.GH_Y
		check(m.sdf_at(m.hall_to_world(Vector3(0, y + 3, -1.5))) > 0.3, "seed %d: air through the doorway" % sd)
		check(m.sdf_at(m.hall_to_world(Vector3(0, y + 3, -14))) > 0.5, "seed %d: the hall is open" % sd)
		check(m.sdf_at(m.hall_to_world(Vector3(0, y - 0.6, -14))) < 0.0, "seed %d: ...with a floor" % sd)
		check(m.sdf_at(m.hall_to_world(Vector3(0, y - 2.0, CaveMaker.GH_END - 3.0))) > 0.0, "seed %d: the stairs' pit" % sd)
		check(m.sdf_at(m.hall_to_world(Vector3(0, y + 3, CaveMaker.GH_END - 9.0))) < 0.0, "seed %d: rock past the stairs" % sd)
		for s in CaveMaker.GH_STATUES:
			var p := m.hall_to_world(Vector3(s.x, y + 1.0, s.y))
			check(m.sdf_at(p) > 0.3 and m.sdf_at(p + Vector3.UP * 4.5) > 0.0, "seed %d: statue at %s stands in air" % [sd, s])
		# Placement rule: nothing grown in the hall (its corners, middle, statues and the stairs).
		for q in [Vector3(0, y, -14), Vector3(12, y, -8), Vector3(-12, y, -31), Vector3(0, y, CaveMaker.GH_END), Vector3(0, y - 3.5, CaveMaker.GH_END - 4.5)]:
			check(m.is_reserved(m.hall_to_world(q)), "seed %d: %s kept clear" % [sd, q])
		check(not m.is_reserved(m.start.spawn), "seed %d: still nothing reserved where you wake" % sd)
	CaveMaker.use_layout(was)


## Follow one shared quest through both doors, without the dungeon test switch.
func test_foundry_to_kingdom_progression() -> void:
	_setup()
	auth.request_touch_kingdom_door(1)
	var ps := auth.get_player(1)
	var home := Quest.KING_HOME
	auth.keys.add_seal(home, Vector3.ZERO)
	auth.keys.add_door(home, Vector3.ZERO)
	for dungeon in ["the_quiet_barrows", "brassgate_vault", "emberdeep_forge"]:
		var loot := auth.quest_boss_beaten(dungeon)
		check_eq(loot.size(), 1, "the boss supplies a page")
		if not loot.is_empty():
			auth.quest_read_page(1, Quest.page_of_item(loot[0][0]), Vector3.ZERO)
	check_eq(Quest.step_id(auth.world_state), "open_foundry", "three pieces lead to the Foundry")
	player.position = Vector3(100, 0, 0)
	auth.keys.request_unseal(1, home, false)
	check(not auth.keys.seal_open(home), "no remote unsealing")
	check_eq(ps.inventory.count_of(Quest.SEAL_ITEM), 1, "rejection keeps the seal")
	player.position = Vector3.ZERO
	auth.keys.request_unseal(1, home, false)
	check(auth.keys.seal_open(home), "seal opens the entrance")
	check_eq(ps.inventory.count_of(Quest.SEAL_ITEM), 0, "the socket takes the seal")
	check_eq(Quest.step_id(auth.world_state), "free_king", "the king is next")
	ps.inventory.add("key_foundry", 1)
	auth.keys.request_unlock(1, home)
	check(not auth.keys.is_open(home), "one captain key cannot open both locks")
	ps.inventory.add("key_crown", 1)
	auth.keys.request_unlock(1, home)
	check(auth.keys.is_open(home), "both captain keys open the throne room")
	auth.king_freed(Vector3.ZERO)
	for id in auth._drops.keys():
		if auth._drops[id].item_id == Quest.KEY_ITEM:
			auth.request_pickup(1, id)
	auth.request_touch_kingdom_door(1)
	check(auth.kingdom_door_open(), "the dropped key opens the Kingdom Door")
	check_eq(Quest.step_id(auth.world_state), "done", "zone one complete")
	_teardown()
