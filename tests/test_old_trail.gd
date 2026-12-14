extends TestCase
## The old worn dirt path (owner, Nov 25, F870 step 5): faint packed dirt from the start to every ruin and place.
## It never cuts through anything built, and nothing the world grows stands on it (the placement rule, like
## test_columns_keep_out_of_the_tower).


class TrailCave extends CaveMaker:
	var structure_reservations: int
	var repeated_path: Dictionary
	var points_off_original_floor: int
	var _compare: bool

	func _init(sd: int, compare: bool) -> void:
		_compare = compare
		super(sd)

	func _plan_trail() -> void:
		structure_reservations = reserved.size()
		# Replan with the same terrain and reservations as the normal planner. Later walk repairs and route
		# markers change those inputs.
		if _compare:
			repeated_path = OldTrail.plan(self)
		super._plan_trail()
		for q in trail:
			if sdf_at(q + Vector3.UP * 0.5) <= 0.0 or sdf_at(q - Vector3.UP * 0.6) > 0.0:
				points_off_original_floor += 1


func _maker(sd: int, compare := false) -> TrailCave:
	CaveMaker.use_layout(CaveMaker.LAYOUT_LATEST)
	return TrailCave.new(sd, compare)


func test_trail_links_the_places() -> void:
	var was := CaveMaker.layout
	for sd in [42, 7]:
		var t0 := Time.get_ticks_msec()
		var m := _maker(sd, true)
		var t1 := Time.get_ticks_msec()
		var again := m.repeated_path
		print("TRAIL seed %d: %d spots, %d places, cave and path repeat %d ms" % [sd, m.trail.size(), again.ends.size(), t1 - t0])
		check(m.trail.size() > 300, "seed %d: a long path (%d spots)" % [sd, m.trail.size()])
		check_eq(again.points, m.trail, "seed %d: the same path every time (no dice)" % sd)
		# Every ruin and place it leads to has path within 30 m of its edge.
		m.reserved.resize(m.structure_reservations)
		check(_path_near(m, m.cavern_spawn, 30.0, 12.0), "seed %d: the path reaches the starting cave" % sd)
		var far := 0
		for p: Dictionary in m.pois:
			if not OldTrail.TO_TYPES.has(p.type) or m.rooms[int(p.room)].get("sealed", false):
				continue
			if m.is_reserved(p.pos):
				continue  # (inside a ruin: the path stops at the ruin's edge, checked below)
			if not _path_near(m, p.pos, 30.0, 12.0):
				far += 1
				print("  no path near %s at %s" % [p.type, str(p.pos)])
		# The earlier reservations mark the Great Hall's statues, columns and lower floors. The road starts in
		# the cave outside that hall. Ruins, dungeon entrances and shafts still need a route nearby.
		for i in range(m.ruins_from, m.reserved.size()):
			var z := m.reserved[i]
			if not _path_near(m, z.pos, float(z.r) + 12.0, 30.0):  # (ruins sit down in the cave's dips)
				far += 1
				print("  no path near built ground at %s (r %.1f)" % [str(z.pos), float(z.r)])
		check(far <= 2, "seed %d: the path reaches (nearly) every place (%d missed)" % [sd, far])
	CaveMaker.use_layout(was)


## The path never cuts through anything built (ruins, towers, dungeon doorways), never runs through a stone column
## and lies on the floor.
func test_trail_keeps_off_built_things() -> void:
	var was := CaveMaker.layout
	for sd in [42, 7, 1234]:
		var m := _maker(sd)
		# Beacons, wayposts and breadcrumbs are placed beside the finished road. Their keep-clear circles
		# protect them from later clutter and can extend onto the road.
		var all_reservations := m.reserved
		m.reserved = all_reservations.slice(0, m.structure_reservations)
		var bad := 0
		for q in m.trail:
			if m.is_reserved(q, 1.0) or m._in_column(q, 1.0) or m.in_dungeon_stone(q):
				bad += 1
		m.reserved = all_reservations
		var floating := 0
		var dirt := 0
		for i in m.trail.size():
			var q := m.trail[i]
			# Floor wear and walk repairs shift the surface after the planner records q. The path paints the
			# terrain within 2.5 m vertically, so sample that final surface as well as the original points.
			var upper := q + Vector3.UP * 2.5
			var lower := q.y - 2.5
			var floor_at := m.find_floor(q.x, q.z, upper.y, lower)
			if m.sdf_at(upper) <= 0.0 or floor_at.y < lower or m.sdf_at(floor_at) > 0.0:
				floating += 1
				continue
			if i % 7 != 0:
				continue
			for dy in [0, -1, 1]:
				var tile := Vector3i(floori(q.x), floori(floor_at.y) + dy, floori(q.z))
				if m.sdf_at(Vector3(tile)) <= 0.0 and m.material_at(tile) == Mat.PATH:
					dirt += 1
					break
		check_eq(bad, 0, "seed %d: no path on built ground or in a column" % sd)
		check(m.points_off_original_floor < m.trail.size() / 50, "seed %d: planned points lie on the original floor (%d of %d off)" % [sd, m.points_off_original_floor, m.trail.size()])
		check(floating < m.trail.size() / 50, "seed %d: the road has a final floor (%d of %d off)" % [sd, floating, m.trail.size()])
		check(dirt > (m.trail.size() / 7) * 0.6, "seed %d: most of the path is packed dirt (%d of %d)" % [sd, dirt, m.trail.size() / 7])
	CaveMaker.use_layout(was)


## The placement rule (owner, Nov 17), like test_columns_keep_out_of_the_tower: crystals, roots, plants, moss,
## mushrooms, pebbles, boulders, root trees and glow groves never stand on the old path.
func test_nothing_grows_on_the_trail() -> void:
	var was := CaveMaker.layout
	for sd in [42, 7]:
		var m := _maker(sd)
		var spots := GlowPlacer.place(m)
		var bad := 0
		for s in spots:
			if m.on_trail(s.pos) and not s.get("hidden", false):
				bad += 1
		check_eq(bad, 0, "seed %d: no crystals or roots on the path" % sd)
		bad = 0
		for it in CaveLife.plan(m, spots):
			if m.on_trail((it.xform as Transform3D).origin):
				bad += 1
		check_eq(bad, 0, "seed %d: no moss, grass or mushrooms on the path" % sd)
		var cl := Clutter.new()
		var picks: Dictionary = cl._plan(m).picks
		bad = 0
		for k in picks:
			for xf: Transform3D in picks[k]:
				if m.on_trail(xf.origin):
					bad += 1
		check_eq(bad, 0, "seed %d: no pebbles or rocks on the path" % sd)
		cl.free()
		bad = 0
		for b in Boulders.plan(m):
			if m.on_trail(b.pos, 1.0):
				bad += 1
		check_eq(bad, 0, "seed %d: no boulders on the path" % sd)
		bad = 0
		for t in RootPillars.plan(m):
			if m.on_trail(t.bottom, 2.0):
				bad += 1
		check_eq(bad, 0, "seed %d: no root trees on the path" % sd)
		bad = 0
		for g in GlowGroves.plan(m):
			for tr: Dictionary in g.trees:
				if m.on_trail(tr.pos, 1.0):
					bad += 1
		check_eq(bad, 0, "seed %d: no glow groves on the path" % sd)
	CaveMaker.use_layout(was)


## Old stones, broken track and fallen torches lie along the path, never on built ground or in a column.
func test_trail_decor_along_the_path() -> void:
	var was := CaveMaker.layout
	var m := _maker(42)
	var items := TrailDecor.plan(m)
	var n := [0, 0, 0]
	var bad := 0
	for it in items:
		n[it.model] += 1
		var o: Vector3 = (it.xform as Transform3D).origin
		if m.is_reserved(o, 0.5) or m._in_column(o, 0.5) or not m.on_trail(o, 1.5):
			bad += 1
	print("TRAIL decor: %d stones, %d track, %d torches" % n)
	check(n[TrailDecor.STONES] == 0 and n[TrailDecor.RAIL] > 20 and n[TrailDecor.TORCH] > 10, "no old-stone patches (F900), some track and torches (%s)" % str(n))
	check_eq(bad, 0, "all along the path, none on built ground")
	check_eq(TrailDecor.plan(m).size(), items.size(), "the same every time")
	CaveMaker.use_layout(was)


func _path_near(m: CaveMaker, p: Vector3, d: float, h: float) -> bool:
	for q in m.trail:
		if Vector2(q.x - p.x, q.z - p.z).length() < d and absf(q.y - p.y) < h:
			return true
	return false


## F1118 (owner, Dec 5): the path goes on up to the ladder shafts: path near the top and the foot of every ladder.
func test_trail_reaches_every_ladder() -> void:
	var was := CaveMaker.layout
	var shafts := 0
	for sd in [42, 7]:
		var m := _maker(sd)
		shafts += m.shafts.size()
		var miss := 0
		for sh: Dictionary in m.shafts:
			for end: Vector3 in [sh.top, sh.bottom]:
				if not _path_near(m, end, 8.0, 3.0):
					miss += 1
					print("  no path near the ladder end at %s" % str(end))
		check(miss == 0, "seed %d: path at both ends of all %d ladders (%d missed)" % [sd, m.shafts.size(), miss])
	check(shafts > 0, "the test worlds have ladder shafts (%d; layout 28 gives seed 7 none)" % shafts)
	CaveMaker.use_layout(was)


## F940 (owner, Nov 27: "it bends about"): the road is pulled tight, so it runs in long straight stretches.
func test_road_runs_in_long_straight_stretches() -> void:
	var was := CaveMaker.layout
	for sd in [42, 7]:
		var plan := OldTrail.plan(_maker(sd))
		var runs := 1
		for i in range(1, plan.along.size()):
			if plan.along[i] != plan.along[i - 1]:
				runs += 1
		var metres: float = plan.points.size() * OldTrail.STEP / runs
		print("TRAIL seed %d: %d straight stretches, %.1f m each on average" % [sd, runs, metres])
		check(metres >= 12.0, "seed %d: straight stretches %.1f m long on average (12+)" % [sd, metres])
	CaveMaker.use_layout(was)
