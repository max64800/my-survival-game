extends TestCase
## F1129 (owner, Dec 2): you wake in a big start hall with the Kingdom Door in its back wall. Touching it starts the
## zone 1 quest (request -> host -> everyone); the door opens for good once the host sets it open (F1131, the key).

var auth: GameAuthority
var player: Node3D


func _setup() -> void:
	auth = GameAuthority.new()
	tree.root.add_child(auth)
	player = Node3D.new()
	tree.root.add_child(player)
	auth.add_player(1, player)


func _teardown() -> void:
	auth.queue_free()
	player.queue_free()


func test_touch_starts_the_quest_once() -> void:
	_setup()
	check(not Quest.started(auth.world_state), "no quest before you touch it")
	check(auth.request_touch_kingdom_door(1), "the first touch starts it")
	check_eq(Quest.step_id(auth.world_state), "find_king", "first step: find the lost king")
	check(not auth.request_touch_kingdom_door(1), "touching again only says it's sealed")
	check(not auth.kingdom_door_open(), "still shut")
	var d := KingdomDoor.new()
	check(d.use_info().has("kingdom_door"), "shut: E on it touches it")
	auth.open_kingdom_door()
	check(d.use_info().is_empty(), "open: nothing to touch")
	d.free()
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


## F1131: beating the Iron King gives the key and his calm ghost; the key opens the door and ends zone 1's quest.
func test_the_key_opens_the_door_and_the_king_goes_home() -> void:
	_setup()
	auth.request_touch_kingdom_door(1)
	auth.king_rises(Vector3(10, 2, 30), 1)
	check(bool(auth.world_state.get("kings_key", false)), "the ghost gave the key")
	check_eq(String(auth.world_state.king_ghost.state), "following", "he follows you")
	check_eq(int(auth.world_state.king_ghost.leader), 1, "...the dwarf who freed him")
	check_eq(Quest.step_id(auth.world_state), "walk_home", "quest: walk him home")
	check(not auth.request_touch_kingdom_door(1), "the touch opens it (no quest card)")
	check(auth.kingdom_door_open(), "the key opened the door")
	check_eq(String(auth.world_state.king_ghost.state), "home", "he goes home")
	check_eq(Quest.step_id(auth.world_state), "done", "zone 1's quest is done")
	_teardown()


func test_the_ghost_follows_fades_and_walks_home() -> void:
	_setup()
	var d := KingdomDoor.new()
	tree.root.add_child(d)
	var g: KingGhost = d.get_node("KingGhost")
	player.global_position = Vector3(0, 0, 40)
	auth.world_state.king_ghost = {state = "following", at = [0.0, 0.0, 30.0], leader = 1}
	for i in 40:
		g._process(0.1)
	check(g.shown() > 0.99, "he formed where he fell")
	check(g.global_position.distance_to(player.global_position) < KingGhost.BEHIND + 0.6, "he walked up behind you")
	player.global_position = Vector3(0, 0, 200)  # (a Homing Stone)
	for i in 60:
		g._process(0.1)
	check(g.global_position.distance_to(player.global_position) < KingGhost.BEHIND + 0.6, "he faded out and back in beside you")
	auth.world_state.king_ghost.state = "home"
	d._open_t = KingdomDoor.OPEN_TIME
	for i in 600:
		g._process(0.1)
	var rest := d.to_global(KingGhost.REST) + Vector3.UP * KingGhost.LIFT
	check(g.global_position.distance_to(rest) < 0.4, "he walked through the door to his rest in the Great Hall")
	d.queue_free()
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
