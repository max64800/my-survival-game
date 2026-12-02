extends TestCase
## F1113 (Dec 2, 🔁 of F261/F329): breaking rock crumbles like Conan Exiles: cracks grow with each hit, and the
## broken rock bursts into lots of heavy chunks that fall to the floor. Out in the caves the rock has a thin skin of
## moss or dirt, and the dwarf showed it as soft dirt (only small bits). Now the look comes from what the rock is
## mostly made of.


func _dwarf(root: Node3D) -> Dwarf:
	var d := Dwarf.new()
	d.peer_id = 7
	root.add_child(d)
	return d


func _clear_chunks() -> void:
	for c in RockShatter._alive.duplicate():
		if is_instance_valid(c):
			c._release()
	RockShatter._alive.clear()


## The chunks live under the test's own root, which is freed after: take them out of the pool, or the next test
## (test_wood_and_plants) would be handed a freed chunk.
func _done(root: Node3D) -> void:
	_clear_chunks()
	RockShatter._pool.assign(RockShatter._pool.filter(func(c): return is_instance_valid(c) and not root.is_ancestor_of(c)))
	root.queue_free()


func test_stone_under_a_moss_skin_cracks_and_bursts() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var d := _dwarf(root)
	_clear_chunks()
	DigCracks.clear()
	var at := Vector3(0, 2, 0)
	# the grain at the surface is moss, but the rock behind it is stone
	d._on_dig_feedback(7, {state = "hit", hits = 2, needed = 5, material = Mat.MOSS, look = Mat.STONE, point = at, normal = Vector3.UP})
	check(DigCracks._current != null and is_instance_valid(DigCracks._current), "a hit on stone under moss shows cracks")
	d._on_dig_feedback(7, {state = "dug", hits = 5, needed = 5, material = Mat.MOSS, look = Mat.STONE, point = at, normal = Vector3.UP})
	var n := RockShatter._alive.size()
	check(n >= 30, "the broken rock bursts into lots of chunks (%d, Nov 18: ~50 on High)" % n)
	var big := 0
	for c in RockShatter._alive:
		if c._size >= 0.6:
			big += 1
	check(big >= 4, "some heavy slabs among them (%d)" % big)
	DigCracks.clear()
	_done(root)


func test_dirt_breaks_into_clods_too() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	var d := _dwarf(root)
	_clear_chunks()
	d._on_dig_feedback(7, {state = "dug", hits = 2, needed = 2, material = Mat.DIRT, look = Mat.DIRT, point = Vector3.ZERO, normal = Vector3.UP})
	var n := RockShatter._alive.size()
	check(n >= 12, "dug dirt still drops clods to the floor (%d)" % n)
	_done(root)


func test_most_dug_picks_what_the_scoop_was_made_of() -> void:
	check(GameAuthority.most_dug({Mat.MOSS: 3, Mat.DIRT: 5, Mat.STONE: 21}, Mat.MOSS) == Mat.STONE, "a floor dig is mostly stone")
	check(GameAuthority.most_dug({}, Mat.CLAY) == Mat.CLAY, "nothing came out: the surface grain")
