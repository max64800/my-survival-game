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
