extends TestCase
## F1172 (owner, Dec 6: "holding the building hammer makes the game really laggy"): the hammer's ghost checks only run
## again when something changed, and its warning colours only look at the pieces around you, never the whole world.

var world: World
var auth: GameAuthority
var ps: GameAuthority.PlayerState


func _setup() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	world = World.new()
	root.add_child(world)
	world.setup(42)
	auth = GameAuthority.new()
	auth.world = world
	auth.drops_root = Node3D.new()
	auth.stations_root = Node3D.new()
	root.add_child(auth.drops_root)
	root.add_child(auth.stations_root)
	root.add_child(auth)
	var me := Node3D.new()
	root.add_child(me)
	me.global_position = world.maker.cavern_spawn
	ps = auth.add_player(1, me)
	await tree.process_frame


func _teardown() -> void:
	auth.get_parent().queue_free()


func test_ghost_check_does_not_rerun_when_nothing_moved() -> void:
	await _setup()
	var bm := BuildMode.new()
	auth.get_parent().add_child(bm)
	bm.piece = "floor"
	bm.family = "plank_root"
	var at: Vector3 = world.maker.cavern_spawn + Vector3(2, 0, 0)
	bm.target = {pos = at, rot = 0}
	check(bm.recheck(0.016, ps), "the first look at a spot checks it")
	var runs := 0
	for i in 10:  # 10 frames, same spot, same piece
		if bm.recheck(0.016, ps):
			runs += 1
	check_eq(runs, 0, "aiming at the same spot doesn't check again every frame")
	bm.target = {pos = at + Vector3(1, 0, 0), rot = 0}
	check(bm.recheck(0.016, ps), "aiming somewhere else checks at once")
	bm.target = {pos = at + Vector3(1, 0, 0), rot = 1}
	check(bm.recheck(0.016, ps), "turning the piece checks at once")
	bm.piece = "wall"
	check(bm.recheck(0.016, ps), "picking another piece checks at once")
	auth.builder._ev_add_piece(auth.builder._next_uid, "floor", "plank_root", at + Vector3(6, 0, 0), 0, true)
	auth.builder._next_uid += 1
	check(bm.recheck(0.016, ps), "something built nearby checks at once")
	runs = 0
	for i in 60:  # one second of standing still
		if bm.recheck(1.0 / 60.0, ps):
			runs += 1
	check(runs >= 3 and runs <= 5, "standing still it still looks again a few times a second (a fuller bag) (%d)" % runs)


func test_warning_colours_only_near_you() -> void:
	await _setup()
	var b := auth.builder
	var at: Vector3 = world.maker.cavern_spawn + Vector3(0, 30, 0)  # (up in the air: nothing holds them, all shaky)
	var near_uid := b._next_uid
	b._ev_add_piece(near_uid, "wall", "plank_root", at, 0, false)
	var far_uid := near_uid + 1
	b._ev_add_piece(far_uid, "wall", "plank_root", at + Vector3(120, 0, 0), 0, false)
	b._next_uid += 2
	b.structure.recompute()
	var bm := BuildMode.new()
	auth.get_parent().add_child(bm)
	bm._update_tints(0.016, true, at)
	check(bm._tinted.has(near_uid), "a shaky piece near you glows")
	check(not bm._tinted.has(far_uid), "one far away isn't even looked at")
	bm._update_tints(0.6, true, at + Vector3(120, 0, 0))
	check(not bm._tinted.has(near_uid) and bm._tinted.has(far_uid), "walking over there: that one glows, the old one stops")
	bm._update_tints(0.016, false)
	check(bm._tinted.is_empty(), "hammer away: nothing glows")


## The big built ruin (the Twin Gate, ~1100 pieces): the warning colours and the ghost check cost almost nothing.
func test_hammer_at_the_twin_gate_is_cheap() -> void:
	var tg = preload("res://tests/test_ruin_twin_gate.gd").new()
	tg.tree = tree
	await tg._build_twin()
	var a: GameAuthority = tg.auth
	var b: Builder = a.builder
	var bm := BuildMode.new()
	tg.world.get_parent().add_child(bm)
	var at: Vector3 = RuinTwinGate.built_origin + Vector3(0, 2, 0)
	var t0 := Time.get_ticks_usec()
	bm._update_tints(0.016, true, at)  # (the first time: finds the pieces near you and paints the shaky ones)
	var first_ms := (Time.get_ticks_usec() - t0) / 1000.0
	t0 = Time.get_ticks_usec()
	for i in 10:
		bm._update_tints(0.5, true, at)  # (every half second after)
	var tint_ms := (Time.get_ticks_usec() - t0) / 10000.0
	print("HAMMER_LAG %d pieces: warning colours %.2f ms the first time, then %.2f ms every half second" % [
		b.structure.pieces.size(), first_ms, tint_ms])
	check(tint_ms < 2.0, "the warning colours at the Twin Gate take under 2 ms every half second (%.2f)" % tint_ms)
	# (the first time also makes the glow paints once: it varies a lot, so it is only printed)
	bm.piece = "floor"
	bm.target = {pos = at, rot = 0}
	bm.recheck(0.016, a.get_player(1))
	t0 = Time.get_ticks_usec()
	for i in 60:
		bm.recheck(1.0 / 60.0, a.get_player(1))
	var frame_ms := (Time.get_ticks_usec() - t0) / 60000.0
	print("HAMMER_LAG ghost check per frame, standing still: %.3f ms" % frame_ms)
	check(frame_ms < 0.2, "the ghost check costs nothing while you stand still (%.3f ms a frame)" % frame_ms)
	tg.world.get_parent().queue_free()
