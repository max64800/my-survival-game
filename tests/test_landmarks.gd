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


## Breadcrumbs (F752, owner Nov 30): a glowing rune or crystal about every 40 m along the whole old path, a mix.
func test_breadcrumbs_line_the_old_path() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var runes := 0
		for c in m.breadcrumbs:
			runes += 1 if c.kind == "rune" else 0
		var lights: Array[Vector3] = []
		for c in m.breadcrumbs:
			lights.append(c.pos)
		for s in m.landmarks:
			lights.append(s.pos)
		var far := 0
		var tried := 0
		for i in range(0, m.trail.size(), 10):
			tried += 1
			var best := INF
			for q in lights:
				best = minf(best, q.distance_to(m.trail[i]))
			far += 1 if best > 40.0 else 0
		print("        seed %d: %d breadcrumbs (%d runes), %d of %d path spots over 40 m from a light" % [sd, m.breadcrumbs.size(), runes, far, tried])
		check(m.breadcrumbs.size() >= 20, "seed %d: the path has breadcrumbs (got %d)" % [sd, m.breadcrumbs.size()])
		check(runes > m.breadcrumbs.size() / 2 and runes < m.breadcrumbs.size(), "seed %d: a mix, mostly runes (%d of %d)" % [sd, runes, m.breadcrumbs.size()])
		check(far < tried / 10, "seed %d: nearly every bit of path has a light within 40 m (%d of %d not)" % [sd, far, tried])
		for a in m.breadcrumbs:
			for b in m.breadcrumbs:
				if a.id < b.id:
					check((a.pos as Vector3).distance_to(b.pos) > Breadcrumbs.APART - 1.0, "seed %d: breadcrumbs %d and %d apart" % [sd, a.id, b.id])


## Placement rule: never on the path, in anything built, in a dungeon's stone, or crowding a beacon or waypost.
func test_breadcrumbs_keep_clear() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var built: Array = []  # (the kept-clear ground, without the breadcrumbs' own)
		for z in m.reserved:
			var own := false
			for c in m.breadcrumbs:
				own = own or Vector2(z.pos.x - c.pos.x, z.pos.z - c.pos.z).length() < 0.01
			if not own:
				built.append(z)
		for c in m.breadcrumbs:
			var p: Vector3 = c.pos
			if c.kind == "crystal":
				check(not m.on_trail(p, 0.3), "seed %d: crystal %d at %s keeps off the path" % [sd, c.id, p])
			check(not m.in_dungeon_stone(p) and not m.in_mineshaft(p, 0.5), "seed %d: breadcrumb %d not in a dungeon or mineshaft" % [sd, c.id])
			for z in built:
				var zc: Vector3 = z.pos
				var inside: bool = p.y > zc.y - 1.5 and p.y < zc.y + float(z.h) + 6.0 and Vector2(p.x - zc.x, p.z - zc.z).length() < float(z.r)
				check(not inside, "seed %d: breadcrumb %d at %s not in anything built (%s)" % [sd, c.id, p, zc])
			for s in m.landmarks:
				check(p.distance_to(s.pos) > Breadcrumbs.NEAR_BEACON - 3.0, "seed %d: breadcrumb %d clear of beacon %d" % [sd, c.id, s.id])
			for s in m.signposts:
				check(p.distance_to(s.pos) > Breadcrumbs.NEAR_POST - 2.0, "seed %d: breadcrumb %d clear of waypost %d" % [sd, c.id, s.id])


func test_nothing_grows_in_a_breadcrumb() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var bad := 0
		for g in GlowPlacer.place(m):
			if g.get("hidden", false):
				continue
			var p: Vector3 = g.pos
			for c in m.breadcrumbs:
				var b: Vector3 = c.pos
				if Vector2(p.x - b.x, p.z - b.z).length() < Breadcrumbs.CRYSTAL_R and absf(p.y - b.y) < 1.0:
					bad += 1
					if bad < 4:
						check(false, "seed %d: %s at %s grows in breadcrumb %d (%s)" % [sd, g.kind, p, c.id, c.kind])
		check_eq(bad, 0, "seed %d: nothing grows in a breadcrumb" % sd)


## F987 (owner, Nov 30): each breadcrumb's arrow points along the old path toward the nearest place not found yet,
## and a breadcrumb glows dim once every place it leads to is found.
func test_breadcrumbs_point_the_way() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var aimed := 0
		var along := 0
		var road: PackedVector3Array = Signposts.road_web(m.trail_roads,
			func(a: Vector3, b: Vector3) -> bool: return m.sdf_at((a + b) * 0.5) > 0.3).pts
		check(not road.is_empty(), "seed %d: the trail has a road graph" % sd)
		if road.is_empty():
			continue
		var beacon_nodes := {}
		for s in m.landmarks:
			beacon_nodes[int(s.id)] = road[Signposts._nearest(road, s.pos)]
		for c in m.breadcrumbs:
			var ways: Array = c.get("ways", [])
			if ways.is_empty():
				continue
			aimed += 1
			var from := road[Signposts._nearest(road, c.path)]
			for w: Array in ways:
				var id := int(w[1])
				check(beacon_nodes.has(id), "seed %d: breadcrumb %d leads to a real place" % [sd, c.id])
				if beacon_nodes.has(id):
					# Reported distance covers the road between the snapped endpoints.
					var straight := from.distance_to(beacon_nodes[id])
					check(float(w[0]) >= straight - 0.001, "seed %d: breadcrumb %d's way to %d is no shorter than a straight line" % [sd, c.id, id])
			for k in range(1, ways.size()):
				check(float(ways[k][0]) >= float(ways[k - 1][0]), "seed %d: breadcrumb %d's places nearest first" % [sd, c.id])
			# the arrow runs along the path there (not across it, not into the rock)
			var best := 0
			for i in m.trail.size():
				if m.trail[i].distance_to(c.path) < m.trail[best].distance_to(c.path):
					best = i
			var run: Vector3 = m.trail_along[best] if best < m.trail_along.size() else Vector3.ZERO
			run.y = 0.0
			if run.length() > 0.1 and absf(run.normalized().dot(ways[0][2])) > 0.5:
				along += 1
			# the arrow's +x lies along that way, on the wall or the floor
			var n: Vector3 = c.normal if c.kind == "rune" else Vector3.UP
			var b := Breadcrumbs._frame(n, ways[0][2])
			check(absf(b.y.dot(n) - 1.0) < 0.01, "seed %d: breadcrumb %d's rune lies flat on its rock" % [sd, c.id])
			if c.kind == "crystal":
				check(b.x.dot(ways[0][2]) > 0.99, "seed %d: crystal %d's ring arrow points its way" % [sd, c.id])
			else:
				var flat := Vector3(b.x.x, 0.0, b.x.z)
				check(flat.dot(ways[0][2]) >= 0.0, "seed %d: rune %d's arrow points its way, not back" % [sd, c.id])
		print("        seed %d: %d of %d breadcrumbs point somewhere, %d of those along the path" % [sd, aimed, m.breadcrumbs.size(), along])
		check(aimed >= m.breadcrumbs.size() * 9 / 10, "seed %d: nearly every breadcrumb points to a place (%d of %d)" % [sd, aimed, m.breadcrumbs.size()])
		check(along >= aimed * 3 / 4, "seed %d: the arrows run along the path (%d of %d)" % [sd, along, aimed])


## F987: the nearest place not found yet wins; once all are found the breadcrumb goes dim, and the world updates.
func test_breadcrumbs_dim_once_found() -> void:
	var c := {ways = [[10.0, 3, Vector3.RIGHT], [30.0, 5, Vector3.LEFT]]}
	var none := func(_id: int) -> bool: return false
	var three := func(id: int) -> bool: return id == 3
	var both := func(_id: int) -> bool: return true
	check_eq(Breadcrumbs.aim_of(c, none).id, 3, "nothing found: points at the nearest place")
	check(Breadcrumbs.aim_of(c, none).bright, "nothing found: bright")
	check_eq(Breadcrumbs.aim_of(c, three).id, 5, "nearest found: points on to the next one")
	check(Breadcrumbs.aim_of(c, three).dir == Vector3.LEFT, "nearest found: turns toward the next one")
	check(not Breadcrumbs.aim_of(c, both).bright, "everything found: dim")
	var m := _maker(SEEDS[0])
	if m == null or m.breadcrumbs.is_empty():
		return
	var lm := Landmarks.new()
	var bc := Breadcrumbs.new()
	bc.build(m)
	lm.set_found([])
	var bright := 0
	for p: Dictionary in bc._parts:
		bright += 1 if (p.glow as Decal).emission_energy > 1.0 else 0
	var all: Array = []
	for s in m.landmarks:
		all.append(int(s.id))
	lm.set_found(all)
	var dim := 0
	for p: Dictionary in bc._parts:
		dim += 1 if (p.glow as Decal).emission_energy < 1.0 else 0
	check_eq(bc._parts.size(), m.breadcrumbs.size(), "every breadcrumb built")
	check_eq(bright, bc._parts.size(), "nothing found: every breadcrumb bright")
	var leads := m.breadcrumbs.filter(func(c: Dictionary) -> bool: return not (c.ways as Array).is_empty()).size()
	check_eq(dim, leads, "everything found: every breadcrumb that leads somewhere goes dim")
	bc.free()
	lm.free()


## F1116 (owner, Dec 2): stepping inside a dungeon finds it, even far from the beacon at its door (in by a shaft).
func test_stepping_inside_a_dungeon_finds_it() -> void:
	var m := _maker(SEEDS[0])
	if m == null:
		return
	var tried := 0
	for s in m.landmarks:
		if s.kind != "dungeon":
			continue
		check(s.has("dungeon"), "dungeon beacon %s knows its dungeon" % s.name)
		var d: Dictionary = m.dungeons[int(s.get("dungeon", 0))]
		var b: Array = d.boxes[d.boxes.size() - 1]  # (the last room: the deepest, far from the door)
		var inside := DungeonMap.to_world(d, ((b[0] as Vector3) + (b[1] as Vector3)) * 0.5)
		check(DungeonMap.sdf(d, inside) > 0.0, "%s: the test spot is in a room" % s.name)
		var got := Landmarks.newly_found(m.landmarks, [], [inside] as Array[Vector3], m.dungeons)
		check(got.has(int(s.id)), "%s: found from inside its last room" % s.name)
		tried += 1
	check(tried >= 3, "several dungeons tried (%d)" % tried)


## F1117 (owner, Dec 2): no breadcrumbs in the game any more (the cave still plans them, so nothing else moves).
func test_no_breadcrumbs_are_built() -> void:
	var src := FileAccess.get_file_as_string("res://src/main.gd")
	check(not src.contains("Breadcrumbs.new()"), "the game doesn't build the breadcrumbs")


## F1138 (owner, Dec 4): a dungeon's fire stands right at its door, and walking up to the fire doesn't find the
## dungeon yet: only stepping inside does.
func test_dungeon_fire_stands_at_its_door() -> void:
	var m := _maker(SEEDS[0])
	if m == null:
		return
	var tried := 0
	for s in m.landmarks:
		if s.kind != "dungeon" or s.get("wall", false):
			continue
		var d: Dictionary = m.dungeons[int(s.dungeon)]
		var door := DungeonMap.to_world(d, Vector3(d.map.mouth.x, 0.0, d.map.mouth.y + float(d.entry_out) + 1.0))
		var far := Vector2(s.pos.x - door.x, s.pos.z - door.z).length()
		check(far < 8.5, "%s: its fire is %.1f m from the door" % [s.name, far])
		var got := Landmarks.newly_found(m.landmarks, [], [s.pos + Vector3(1, 0, 0)] as Array[Vector3], m.dungeons)
		check(not got.has(int(s.id)), "%s: standing at the fire doesn't find it yet" % s.name)
		tried += 1
	check(tried >= 3, "several dungeons tried (%d)" % tried)


## F1140 (owner, Dec 4: a castle ruin broke a rock bridge, a bat hung in mid-air): no rock bridge runs through a ruin.
func test_no_bridge_runs_through_a_ruin() -> void:
	for sd: int in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		check(m.ruins_from > 0 and m.ruins_from < m.ruins_to, "seed %d: the ruins' zones are known" % sd)
		var bad := 0
		for br: Dictionary in m._bridges:
			if m._bridge_in_ruin(br, m.ruins_from, m.ruins_to):
				bad += 1
		check_eq(bad, 0, "seed %d: no bridge through a ruin (%d dropped)" % [sd, m.bridges_dropped])
		check(m._bridges.size() >= 3, "seed %d: bridges are still there (%d)" % [sd, m._bridges.size()])


## F1142 (owner, Dec 4: a spider waited outside the start cave): no creature starts in the safe ground around the
## start tunnel and hall.
func test_no_creature_spawns_by_the_start() -> void:
	var m := _maker(SEEDS[0])
	if m == null:
		return
	var tun: Array = m.start.tunnel
	check(m.in_start_safe(tun[-1].b), "the tunnel's end is safe ground")
	check(m.in_start_safe(m.start.spawn), "the spawn spot is safe ground")
	var mm_src := FileAccess.get_file_as_string("res://src/combat/monster_manager.gd")
	check(mm_src.count("in_start_safe(") >= 2, "packs and roosting bats both keep out of it")


## F1156 (owner, Dec 5: the small first-fight spider asked for on Dec 4) + F1157 (no big beetle by the start).
func test_first_fight_spider_and_calm_start() -> void:
	var m := _maker(SEEDS[0])
	if m == null:
		return
	var sp := MonsterManager.start_spider_spot(m)
	check(sp != Vector3.INF and m.sdf_at(sp + Vector3.UP) > 0.0, "the spider stands in open air: %s" % str(sp))
	check(sp.distance_to(m.start.tunnel[-1].b) < 6.0, "it waits at the tunnel's way out")
	check_eq(float(MonsterManager.START_SPIDER_TOUGH.hp), 0.5, "half health")
	var calm := 0
	for room: Dictionary in m.rooms:
		if MonsterManager.near_start(m, room):
			calm += 1
	check(calm >= 1, "at least the first cave next to the start is calm (%d)" % calm)
	var mid: Dictionary = m.start.tunnel[0]
	check(m.in_start_safe((mid.a + mid.b) * 0.5), "the middle of the start tunnel is safe ground")
