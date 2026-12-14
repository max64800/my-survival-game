extends TestCase
## F1176 (owner, Dec 6: "when the tower was rebuilding, the FPS dropped with every single piece"): a rebuild site's
## steps only work out what changed: taking a piece down re-checks only what leaned on it (not every piece in the
## world), adding one keeps its neighbours' touch lists, and only the floor being built is checked for things in the way.


## The big built ruin (the Twin Gate, ~1100 pieces): pieces taken away one by one; each time, the quick check
## (remove_settled) gives every piece the same strength as the whole-world one (recompute), and the same falling ones.
func test_taking_pieces_down_only_checks_what_leaned_on_them() -> void:
	var tg = preload("res://tests/test_ruin_twin_gate.gd").new()
	tg.tree = tree
	await tg._build_twin()
	var s: Structure = tg.auth.builder.structure
	s.settle_step()
	s.recompute()
	var uids := s.pieces.keys()
	uids.sort()
	var quick_us := 0
	var whole_us := 0
	var tried := 0
	var bad := 0
	for k in range(0, uids.size(), maxi(1, uids.size() / 15)):  # (~15 pieces from all over it: low, high, walls, floors)
		var uid: int = uids[k]
		if not s.pieces.has(uid):
			continue
		var was_falling := {}
		for f in s.recompute():
			was_falling[f] = true
		var t0 := Time.get_ticks_usec()
		var quick := s.remove_settled(uid)
		quick_us += Time.get_ticks_usec() - t0
		var mine := {}
		for u in s.pieces:
			mine[u] = s.pieces[u].stability
		t0 = Time.get_ticks_usec()
		var whole := s.recompute()
		whole_us += Time.get_ticks_usec() - t0
		tried += 1
		for u in s.pieces:
			if absf(mine[u] - s.pieces[u].stability) > 0.001:
				bad += 1
		for f in whole:
			if not quick.has(f) and not was_falling.has(f):
				bad += 1
		for f in quick:
			if not whole.has(f):
				bad += 1
	print("REBUILD_LAG %d pieces taken down: quick check %.2f ms each, whole-world check %.2f ms each" % [
		tried, quick_us / 1000.0 / tried, whole_us / 1000.0 / tried])
	check(tried >= 12, "took down enough pieces (%d)" % tried)
	check_eq(bad, 0, "the quick check gives every piece the same strength as checking the whole world")
	check(quick_us < whole_us / 3, "and is much quicker (%.2f vs %.2f ms)" % [quick_us / 1000.0 / tried, whole_us / 1000.0 / tried])
	# The touch lists kept up to date piece by piece are the same as working them out fresh.
	var kept := {}
	for u in s._nb:
		kept[u] = s._nb[u].duplicate()
	s._nb.clear()
	var wrong := 0
	for u in kept:
		var fresh: Array = s.neighbors(u)
		var a: Array = kept[u].duplicate()
		var b := fresh.duplicate()
		a.sort()
		b.sort()
		if a != b:
			wrong += 1
	check(kept.size() > 100, "lots of touch lists were kept (%d)" % kept.size())
	check_eq(wrong, 0, "every kept touch list is right")
	tg.world.get_parent().queue_free()


## A build step at the real game's pace only looks at the floor being built for things in the way.
func test_build_step_only_checks_the_floor_being_built() -> void:
	var tg = preload("res://tests/test_ruin_twin_gate.gd").new()
	tg.tree = tree
	await tg._build_twin()
	var b: Builder = tg.auth.builder
	var plan := []
	for y in 6:  # (6 floors of 4 walls, nothing built)
		for i in 4:
			plan.append({piece = "wall", family = "cut_stone", pos = Vector3(i * 2.0, 200.0 + y * 2.0, 0), rot = 0, built = false})
	var site := {plan = plan}
	check_eq(b._in_the_way(site).size(), 0, "nothing in the way")
	for i in 4:  # something already stands where the 2nd floor's walls go
		b.structure.add(900000 + i, "wall", "plank_root", plan[4 + i].pos, 0, false)
	check_eq(b._in_the_way(site).size(), 0, "the 2nd floor isn't even looked at while the 1st is being built")
	for i in 4:  # and where the 1st floor's go
		b.structure.add(900010 + i, "wall", "plank_root", plan[i].pos, 0, false)
	var way := b._in_the_way(site)
	check_eq(way.size(), 8, "1st floor all in the way: then the 2nd is looked at too, and the 3rd isn't")
	check_eq(Builder.site_steps(plan, way).current, 2, "so the 3rd floor goes up")
	tg.world.get_parent().queue_free()


func test_cached_rebuild_progress() -> void:
	var b := Builder.new()
	var a := GameAuthority.new()
	var storage := Storage.new()
	var inv := Inventory.new()
	a.storage = storage
	b.auth = a
	storage.boxes[1] = {inv = inv}
	var plan := [
		{pos = Vector3.UP * 4, built = false, cost = {"plank_root": 7}},
		{pos = Vector3.ZERO, built = false, cost = {"plank_root": 3}},
		{pos = Vector3.UP * 2, built = true, cost = {"plank_root": 9}},
	]
	var site := {plan = plan}
	b.sites[1] = site
	check_eq(b.still_needed(1), {"plank_root": 10}, "loaded pieces are already paid")
	check_eq(Builder._current_step(site).number, 1, "lowest floor first")
	check_eq(Builder._current_step(site, {1: true}).number, 3, "blocked floor skipped")
	check_eq(Builder._current_step(site).number, 1, "unblocked floor becomes eligible again")
	inv.add("plank_root", 4)
	check_eq(b.still_needed(1), {"plank_root": 6}, "deposit reflected without rebuilding the plan")
	inv.remove("plank_root", 3)
	b._ev_site_piece(1, 1)
	check_eq(b.still_needed(1), {"plank_root": 6}, "paid piece and remaining inventory agree")
	check_eq(Builder._current_step(site).number, 3, "advance past completed floors")
	b._ev_site_piece(1, 0)
	check(b.still_needed(1).is_empty(), "nothing due at completion")
	check_eq(Builder._current_step(site).number, 0, "no floor left")
	b.free()
	storage.free()
	a.free()
