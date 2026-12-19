extends TestCase
## Cave layout 20 (owner, Nov 28: F969, F971-F974, docs/design/2026-11-28-zone1-shrink-plan.md): a smaller zone 1
## (500 m wide), one place per cave, every ruin in its own cave, the 7 built dungeons all placed (Mossgate Hold in the
## first cavern's wall), every rune shrine open, and every place reachable through the tunnels from the start.
## Layout 28 (owner, Dec 7, F1177): zone 1 is 640 m wide and every world has all 12 dungeons (and still every ruin).
## Each world takes about a minute to plan, so each seed is made once and shared by all the checks below.

const SEEDS := [42, 7, 1]
const RUIN_SPOTS := ["outpost_spot", "brewhall_spot", "spire_spot", "manor_spot", "prow_hall_spot", "twin_gate_spot",
	"smeltery_spot", "brickcrown_spot", "minehead_spot", "cliff_galleries_spot", "pillar_spiral_spot"]
const MAIN_POIS := ["camp", "nest", "great_hall"]  ## a cave's one place (colonnades are old columns, dressing beside it)

static var _made := {}


func _maker(sd: int) -> CaveMaker:
	if CaveMaker.layout < 20:
		return null
	if not _made.has(sd):
		_made[sd] = CaveMaker.new(sd)
	return _made[sd]


func _mossy(m: CaveMaker, i: int) -> bool:
	return CaveMaker.biome_at(m.rooms[i].center) == "mossy"


func test_zone1_size() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var half := 320.0 if m.made_layout >= CaveMaker.ALL_DUNGEONS else 250.0  # (F1177: 640 m from layout 28, else 500)
		check_eq(float(CaveMaker.BIOMES[0].half), half, "zone 1's half-size")
		for i in m.rooms.size():
			if _mossy(m, i):
				var c: Vector3 = m.rooms[i].center
				check(absf(c.x) <= half and absf(c.z) <= half, "seed %d: room %d inside zone 1 (%s)" % [sd, i, c.round()])


func test_one_place_per_cave() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var main := {}
		var any := {}
		for p in m.pois:
			any[int(p.room)] = true
			if p.type in MAIN_POIS:
				main[int(p.room)] = int(main.get(int(p.room), 0)) + 1
		for d in m.dungeons:
			main[int(d.get("room", -1))] = int(main.get(int(d.get("room", -1)), 0)) + 1
		for i in m.ruin_taken:
			main[i] = int(main.get(i, 0)) + 1
		for i in m.rooms.size():
			if not _mossy(m, i) or m.rooms[i].has("lobe_of"):
				continue
			check(int(main.get(i, 0)) <= 1, "seed %d: room %d has %d places" % [sd, i, int(main.get(i, 0))])
			if m.place_of(i) in ["start", "ruin", "dungeon", "camp", "great_hall"]:
				check(main.has(i) or any.has(i), "seed %d: room %d (%s) is empty" % [sd, i, m.place_of(i)])


func test_ruins_each_in_their_own_mossy_cave() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var seen := {}
		for n in RUIN_SPOTS:
			if m.get(n) == null:
				continue  # (that ruin isn't in the game yet)
			var s: Dictionary = m.get(n)
			check(not s.is_empty(), "seed %d: %s found a cave" % [sd, n])
			if s.is_empty():
				continue
			var ri := int(s.room)
			check(not seen.has(ri), "seed %d: %s shares room %d with %s" % [sd, n, ri, seen.get(ri, "")])
			seen[ri] = n
			check_eq(CaveMaker.biome_at(s.pos), "mossy", "seed %d: %s is in Mossy" % [sd, n])
		check_eq(m.ruin_taken.size(), seen.size(), "seed %d: ruin_taken matches the ruins" % sd)


func test_all_built_dungeons_placed() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var live := 0
		for k in DungeonMap.MAPS.size():
			if m._dungeon_in_world(k):
				live += 1
		check(live >= 7, "seed %d: at least 7 built dungeons" % sd)
		check_eq(m.dungeons.size(), live, "seed %d: every built dungeon placed" % sd)
		var rooms := {}
		for d in m.dungeons:
			check(not rooms.has(int(d.get("room", -1))), "seed %d: two dungeons in room %d" % [sd, int(d.get("room", -1))])
			rooms[int(d.get("room", -1))] = true
			check_eq(CaveMaker.biome_at((d.wlo + d.whi) * 0.5), "mossy", "seed %d: %s in Mossy" % [sd, d.map.id])
			if d.map == DungeonMap.MAPS[0]:
				check_eq(int(d.get("room", -1)), 0, "seed %d: Mossgate Hold is in the first cavern's wall" % sd)


## F1177 (owner, Dec 7: "every new world must have all 12 dungeons"): only 6 of 12 showed up. Every seed gets all 12,
## each with its own cave, and still every ruin.
func test_all_12_dungeons_and_every_ruin() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null or m.made_layout < CaveMaker.ALL_DUNGEONS:
			return
		var names := []
		for d in m.dungeons:
			names.append(String(d.map.name))
		for map in DungeonMap.MAPS:
			check(String(map.name) in names, "seed %d: %s is in the world" % [sd, map.name])
		check_eq(m.dungeons.size(), 12, "seed %d: 12 dungeons" % sd)
		var ruins := 0
		for n in RUIN_SPOTS:
			if m.get(n) != null and not (m.get(n) as Dictionary).is_empty():
				ruins += 1
		check_eq(ruins, RUIN_SPOTS.size(), "seed %d: every ruin has its cave" % sd)


func test_no_sealed_shrines_in_mossy() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var n := 0
		for i in m.rooms.size():
			if m.rooms[i].get("kind", "") == "shrine" and _mossy(m, i):
				n += 1
				check(not m.rooms[i].get("sealed", false), "seed %d: shrine room %d is open" % [sd, i])
		check(n > 0, "seed %d: Mossy has rune shrines" % sd)


## Flood fill (a walk that spreads to everything touching): from the first cavern through the tunnels, every Mossy
## cave with a place, every dungeon's cave and every rune shrine must be reached.
func test_every_place_reachable_from_the_start() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var got := _reach(m, 0)
		var want := {}
		for p in m.pois:
			want[int(p.room)] = "place " + String(p.type)
		for d in m.dungeons:
			want[int(d.get("room", -1))] = "dungeon " + String(d.map.id)
		for i in m.ruin_taken:
			want[i] = "ruin"
		for i in m.rooms.size():
			if m.rooms[i].get("kind", "") == "shrine":
				want[i] = "shrine"
		var walker: CaveWalk
		var lost: Array[int] = []
		for i in want:
			if not _mossy(m, i) or m.rooms[i].get("kind", "") == "geode":
				continue  # geodes are sealed crystal pockets you dig into
			var reached := got.has(i)
			if not reached and m.made_layout >= CaveMaker.WALKABLE_SHRINES and m.rooms[i].has("shrine_o"):
				# The coarse room ellipsoid can miss a shrine's carved doorway.
				# Ground samples still have to connect it to the first cavern in both directions.
				if walker == null:
					walker = CaveWalk.new(m)
					lost = walker.lost_rooms(walker.home())
				reached = i not in lost
			check(reached, "seed %d: room %d (%s) can be walked to from the start" % [sd, i, want[i]])


const CELL := 8.0


## Which rooms can be reached from room `from`: rooms and tunnel pieces are the nodes; a tunnel piece touches another
## when their tubes overlap, and a room when the piece comes into it. Lobes belong to their cavern.
func _reach(m: CaveMaker, from: int) -> Dictionary:
	var segs: Array = m.segments
	var grid := {}
	var pts: Array = []  # per piece: points along it, every 3 m
	for j in segs.size():
		var a: Vector3 = segs[j].a
		var b: Vector3 = segs[j].b
		var n := maxi(1, ceili(a.distance_to(b) / 3.0))
		var list: Array[Vector3] = []
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			list.append(p)
			var key := Vector3i((p / CELL).floor())
			if not grid.has(key):
				grid[key] = {}
			grid[key][j] = true
		pts.append(list)
	var room_of_seg := {}  # piece -> rooms it comes into
	var segs_of_room := {}
	for i in m.rooms.size():
		var c: Vector3 = m.rooms[i].center
		var r: Vector3 = m.rooms[i].radii
		var reach := maxf(r.x, r.z) + 8.0
		for j in segs.size():
			var sr := float(segs[j].r) + 2.0
			for p in pts[j]:
				if absf(p.x - c.x) > reach or absf(p.z - c.z) > reach:
					continue
				if Vector2((p.x - c.x) / (r.x + sr), (p.z - c.z) / (r.z + sr)).length() < 1.0 \
						and p.y > c.y - r.y * 1.2 - sr and p.y < c.y + r.y * 1.7 + sr:
					if not room_of_seg.has(j):
						room_of_seg[j] = []
					room_of_seg[j].append(i)
					if not segs_of_room.has(i):
						segs_of_room[i] = []
					segs_of_room[i].append(j)
					break
	var lobes := {}
	for i in m.rooms.size():
		if m.rooms[i].has("lobe_of"):
			var o := int(m.rooms[i].lobe_of)
			if not lobes.has(o):
				lobes[o] = []
			lobes[o].append(i)
			if not lobes.has(i):
				lobes[i] = []
			lobes[i].append(o)
	var seen_room := {from: true}
	var seen_seg := {}
	var todo: Array = [[0, from]]  # [0 = room / 1 = piece, index]
	while not todo.is_empty():
		var t: Array = todo.pop_back()
		var idx := int(t[1])
		if t[0] == 0:
			for o in lobes.get(idx, []):
				if not seen_room.has(o):
					seen_room[o] = true
					todo.append([0, o])
			for j in segs_of_room.get(idx, []):
				if not seen_seg.has(j):
					seen_seg[j] = true
					todo.append([1, j])
			continue
		for i in room_of_seg.get(idx, []):
			if not seen_room.has(i):
				seen_room[i] = true
				todo.append([0, i])
		var rj := float(segs[idx].r)
		for p in pts[idx]:
			var g := Vector3i((p / CELL).floor())
			for dx in [-1, 0, 1]:
				for dy in [-1, 0, 1]:
					for dz in [-1, 0, 1]:
						for k in grid.get(g + Vector3i(dx, dy, dz), {}):
							if seen_seg.has(k):
								continue
							var a: Vector3 = segs[k].a
							var ab: Vector3 = segs[k].b - a
							var tt := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
							if p.distance_to(a + ab * tt) < rj + float(segs[k].r) + 0.5:
								seen_seg[k] = true
								todo.append([1, k])
	return seen_room


## Owner's first dungeon play (Nov 19), note 1: no gaps beside a round door. The corridor ends at the door inside solid
## rock, and from there to the cave the hole is smaller than the door's stone frame (3.07 x 2.64 m), so the frame
## covers its edges. (Was in test_dungeon on an old layout-14 cave; now every placed dungeon of today's caves.)
func test_door_frames_cover_their_holes() -> void:
	check(DungeonMap.DOOR_HOLE.x < 3.0 and DungeonMap.DOOR_HOLE.y < 2.6, "the hole is smaller than the frame")
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		for d in m.dungeons:
			var face := DungeonMap.mouth_z(d.map)
			var mx: float = d.map.mouth.x
			# Behind the frame only: in front of it the cave room's own wall may reach right up to the frame (layout 20).
			for q in [Vector3(mx - 2.6, 1.0, face - 0.5), Vector3(mx + 2.6, 2.0, face - 1.0)]:
				check(m.sdf_at(DungeonMap.to_world(d, q)) < 0.0, "seed %d %s: rock beside the door at %s" % [sd, d.map.get("id", "?"), q])
			check(m.sdf_at(DungeonMap.to_world(d, Vector3(mx, 1.2, face + 0.5))) > 0.3, "seed %d %s: the door's hole is open" % [sd, d.map.get("id", "?")])
			check(m.sdf_at(DungeonMap.to_world(d, Vector3(mx, 1.2, face - 1.0))) > 0.3, "seed %d %s: the corridor reaches the door" % [sd, d.map.get("id", "?")])


func test_dungeon_sample_filter_agrees_with_full_search() -> void:
	var m := _maker(42)
	if m == null:
		return
	var samples := 0
	for d in m.dungeons:
		var pad := Vector3.ONE * 1.1
		var near := m.nearby_reservations(d.wlo - pad, d.whi + pad, 4.0)
		for x in 6:
			for z in 6:
				for y in 3:
					var point := Vector3(d.wlo) - pad + (Vector3(d.whi) - Vector3(d.wlo) + 2.0 * pad) * Vector3(x / 5.0, y / 2.0, z / 5.0)
					check_eq(m.reserved_in(point, 4.0, near[0], near[1], near[2]), m.is_reserved(point, 4.0), "same keep-out decision at %s" % point)
					samples += 1
	check(samples > 0, "sampled the dungeon boxes")
