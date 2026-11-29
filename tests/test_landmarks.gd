extends TestCase
## Landmark beacons (owner, Nov 29, F970 part 1): a coloured Fire Bowl beside the old path at every ruin, dungeon
## door, rune shrine and the Great Hall. Nothing the world grows stands in one (placement rule), none blocks the
## path, and walking up to one counts the place as found.
## Layout 20 worlds take about a minute to plan, so each seed is made once and shared.

const SEEDS := [42, 7]
static var _made := {}


func _maker(sd: int) -> CaveMaker:
	if CaveMaker.layout < 20:
		return null
	if not _made.has(sd):
		_made[sd] = CaveMaker.new(sd)
	return _made[sd]


## Every dungeon door and nearly every ruin, shrine and Great Hall gets its beacon, in its own colour.
func test_every_place_has_a_beacon() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var kinds := {}
		for s in m.landmarks:
			kinds[s.kind] = int(kinds.get(s.kind, 0)) + 1
			check(Landmarks.COLORS.has(s.kind), "seed %d: beacon kind %s has a colour" % [sd, s.kind])
		var shrines := 0
		for p in m.pois:
			var room: int = int(p.get("room", -1))
			if p.type == "shrine" and not (room >= 0 and room < m.rooms.size() and m.rooms[room].get("sealed", false)):
				shrines += 1
				var has := false
				for s in m.landmarks:
					has = has or (s.place as Vector3).distance_to(p.pos) < 0.1
				if not has:
					var best := INF
					for t in m.trail:
						best = minf(best, Vector2(t.x - p.pos.x, t.z - p.pos.z).length())
					print("        seed %d: shrine %d (%s, %s) no beacon; path %.1f m away" % [sd, p.id, p.biome, p.pos, best])
		print("        seed %d: %d beacons %s (%d dungeons, %d shrines)" % [sd, m.landmarks.size(), kinds, m.dungeons.size(), shrines])
		check(int(kinds.get("dungeon", 0)) >= m.dungeons.size() - 1, "seed %d: (nearly) every dungeon door has a beacon" % sd)
		check(int(kinds.get("ruin", 0)) >= 9, "seed %d: the ruins have beacons (got %d)" % [sd, int(kinds.get("ruin", 0))])
		check_eq(int(kinds.get("shrine", 0)), shrines, "seed %d: every open shrine has its blue fire" % sd)
		check(int(kinds.get("great_hall", 0)) >= 1, "seed %d: the Great Hall has a beacon" % sd)


## Beside the path, never on it, on level floor, apart from each other, near their place.
func test_beacons_stand_beside_the_path() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		for s in m.landmarks:
			var at: Vector3 = s.pos
			if s.get("wall", false):
				check(s.kind == "shrine" and at.distance_to(s.place) < 1.0, "seed %d: only a shrine's fire burns in its own nook" % sd)
				continue
			check(not m.on_trail(at, 0.3), "seed %d: beacon %d at %s keeps off the path" % [sd, s.id, at])
			check(m.sdf_at(at + Vector3.UP * 1.0) > 0.3 and m.sdf_at(at - Vector3.UP * 0.6) <= 0.0, "seed %d: beacon %d stands in the open on floor" % [sd, s.id])
			check(not m.in_dungeon_stone(at) and not m._in_column(at, 0.8), "seed %d: beacon %d not in a column or a dungeon" % [sd, s.id])
			var pl: Vector3 = s.place
			check(Vector2(at.x - pl.x, at.z - pl.z).length() < 60.0, "seed %d: beacon %d is near its place" % [sd, s.id])
			for o in m.landmarks:
				if o.id != s.id and not o.get("wall", false):
					check((o.pos as Vector3).distance_to(at) >= 4.0, "seed %d: beacons %d and %d apart" % [sd, s.id, o.id])


## Placement rule: no crystal, mushroom, root or plant grows inside a beacon.
func test_nothing_grows_in_a_beacon() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var bad := 0
		for g in GlowPlacer.place(m):
			if g.get("hidden", false):
				continue  # (kept in the list so ids stay the same, but never grown)
			var p: Vector3 = g.pos
			for s in m.landmarks:
				if s.get("wall", false):
					continue
				var b: Vector3 = s.pos
				if Vector2(p.x - b.x, p.z - b.z).length() < Landmarks.BOWL_R and p.y > b.y - 1.0 and p.y < b.y + 3.0:
					bad += 1
					if bad < 4:
						check(false, "seed %d: %s at %s grows in beacon %d" % [sd, g.kind, p, s.id])
		check_eq(bad, 0, "seed %d: nothing grows in a beacon" % sd)


## Walking up to a beacon finds it; standing far away or finding it twice doesn't.
func test_walking_up_finds_the_place() -> void:
	var list: Array[Dictionary] = [{id = 0, kind = "ruin", pos = Vector3(10, 0, 10)}, {id = 1, kind = "shrine", pos = Vector3(100, 0, 0)}]
	check_eq(Landmarks.newly_found(list, [], [Vector3(14, 1, 12)] as Array[Vector3]), [0] as Array[int], "near the first one")
	check_eq(Landmarks.newly_found(list, [0], [Vector3(14, 1, 12)] as Array[Vector3]), [] as Array[int], "already found")
	check_eq(Landmarks.newly_found(list, [], [Vector3(50, 0, 50)] as Array[Vector3]), [] as Array[int], "too far from both")
	check_eq(Landmarks.newly_found(list, [], [Vector3(10, 20, 10)] as Array[Vector3]), [] as Array[int], "a floor above doesn't count")


## F970 part 2: a fork's ways and what lies down each (a tiny made-up T of path spots: west - fork - east, a way south).
func test_fork_knows_what_lies_down_each_way() -> void:
	var pts := PackedVector3Array()
	for k in range(-14, 15):
		pts.append(Vector3(k * 1.5, 0, 0))
	for k in range(1, 15):
		pts.append(Vector3(0, 0, k * 1.5))
	var adj := Signposts.graph(pts, func(_a: Vector3, _b: Vector3) -> bool: return true)
	var found := Signposts.forks(pts, adj)
	check(not found.is_empty(), "the T has a fork")
	if found.is_empty():
		return
	check_eq(pts[found[0].at], Vector3.ZERO, "the clearest fork is where the path splits")
	check_eq((found[0].ways as Array).size(), 3, "three ways")
	var node_of := {0: pts.size() - 15, 1: pts.size() - 1, 2: 0, 3: 20}  # east end, south end, west end, a bit east
	var seen := 0
	for a: Dictionary in Signposts.arms_of(pts, adj, found[0], node_of):
		var d: Vector3 = a.dir
		if d.x > 0.9:
			check_eq(a.ids, [3, 0] as Array[int], "east way: the near place, then the far one")
			seen += 1
		elif d.z > 0.9:
			check_eq(a.ids, [1] as Array[int], "south way")
			check(absf(float(a.near) - 21.0) < 0.01, "and it is 21 m along the path")
			seen += 1
		elif d.x < -0.9:
			check_eq(a.ids, [2] as Array[int], "west way")
			seen += 1
	check_eq(seen, 3, "three ways, each pointing down its own path")


## Wayposts at the forks: beside the path, apart, every board pointing at a real beacon, the board pointing down the path.
func test_wayposts_stand_at_the_forks() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		print("        seed %d: %d wayposts" % [sd, m.signposts.size()])
		check(m.signposts.size() >= 6, "seed %d: there are wayposts (got %d)" % [sd, m.signposts.size()])
		for s in m.signposts:
			var at: Vector3 = s.pos
			check(not m.on_trail(at, 0.2), "seed %d: waypost %d at %s keeps off the path" % [sd, s.id, at])
			check((s.fork as Vector3).distance_to(at) < 8.0, "seed %d: waypost %d stands at its split" % [sd, s.id])
			check(m.sdf_at(at + Vector3.UP * 1.0) > 0.3 and m.sdf_at(at - Vector3.UP * 0.6) <= 0.0, "seed %d: waypost %d stands in the open on floor" % [sd, s.id])
			check(not m.in_dungeon_stone(at) and not m._in_column(at, 0.5), "seed %d: waypost %d not in a column or a dungeon" % [sd, s.id])
			check((s.arms as Array).size() >= 2 and (s.arms as Array).size() <= Signposts.MAX_ARMS, "seed %d: waypost %d has 2-4 boards" % [sd, s.id])
			for a: Dictionary in s.arms:
				for id: int in a.ids:
					check(id >= 0 and id < m.landmarks.size(), "seed %d: waypost %d points at a real beacon" % [sd, s.id])
				# the path really goes that way: a path spot about 6 m out from the split along the board (or the built
				# floor of a ruin, where no dirt is drawn; up or down a steep ramp counts)
				var tip: Vector3 = (s.fork as Vector3) + (a.dir as Vector3) * 6.0
				var ok := m.is_reserved(tip, 3.0)
				for t in m.trail:
					ok = ok or (Vector2(t.x - tip.x, t.z - tip.z).length() < 4.0 and absf(t.y - at.y) < 9.0)
				check(ok, "seed %d: waypost %d board %s points down the path" % [sd, s.id, (a.dir as Vector3).snappedf(0.1)])
			for o in m.signposts:
				if o.id != s.id:
					check((o.pos as Vector3).distance_to(at) >= Signposts.APART - 0.01, "seed %d: wayposts %d and %d apart" % [sd, s.id, o.id])


## Placement rule: nothing grows in a waypost.
func test_nothing_grows_in_a_waypost() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var bad := 0
		for g in GlowPlacer.place(m):
			if g.get("hidden", false):
				continue
			var p: Vector3 = g.pos
			for s in m.signposts:
				var b: Vector3 = s.pos
				if Vector2(p.x - b.x, p.z - b.z).length() < 0.6 and p.y > b.y - 1.0 and p.y < b.y + 2.5:
					bad += 1
					if bad < 4:
						check(false, "seed %d: %s at %s grows in waypost %d" % [sd, g.kind, p, s.id])
		check_eq(bad, 0, "seed %d: nothing grows in a waypost" % sd)


## A board shows the nearest place not found yet down its way, the next one once that's found, and goes blank after.
func test_board_points_on_to_the_next_place() -> void:
	var lm := Landmarks.new()
	var sp := Signposts.new()
	sp.posts.assign([{id = 0, pos = Vector3.ZERO, arms = [{dir = Vector3.RIGHT, ids = [3, 5]}]}])
	check_eq(sp.showing(0, 0), 3, "the nearest place first")
	lm._found = {3: true}
	check_eq(sp.showing(0, 0), 5, "then the next one")
	lm._found = {3: true, 5: true}
	check_eq(sp.showing(0, 0), -1, "blank once all are found")
	sp.free()
	lm.free()


## F970 part 3: the compass strip puts things on the right side (north ahead, east to the right, west to the left).
func test_compass_puts_things_on_the_right_side() -> void:
	var me := Vector3.ZERO
	var mid := Compass.WIDE * 0.5
	check(absf(Compass.strip_x(Compass.bearing(me, Vector3(0, 0, -10)), 0.0) - mid) < 0.5, "facing north: north is in the middle")
	check(Compass.strip_x(Compass.bearing(me, Vector3(10, 0, 0)), 0.0) > mid + 100.0, "east is to the right")
	check(Compass.strip_x(Compass.bearing(me, Vector3(-10, 0, 0)), 0.0) < mid - 100.0, "west is to the left")
	check(is_nan(Compass.strip_x(Compass.bearing(me, Vector3(0, 0, 10)), 0.0)), "south (behind you) is off the strip")
	# turned to face east (a dwarf facing +x has yaw -PI/2): east is in the middle now
	check(absf(Compass.strip_x(Compass.bearing(me, Vector3(10, 0, 0)), -PI * 0.5) - mid) < 0.5, "facing east: east in the middle")
