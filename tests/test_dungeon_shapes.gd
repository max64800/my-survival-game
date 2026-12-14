extends TestCase
## F1304 (owner, Dec 8: "all the rooms are square boxes. Use triangle foundations here and there to make round
## (12-sided) rooms and other shapes"): the shaped rooms (tools/dungeons/shapes.py; the plan's "shapes" list holds each
## one's wall line). Their walls close all the way round, everything in them stands inside the new walls (nothing left
## in a hidden corner or in a wall), and a round room's floor of triangles and squares has no gap and no overlap.

const WALLS := ["wall", "wall_narrow", "ruin_wall_worn", "ruin_wall_collapsed", "doorway", "wall_mossy", "wall_barred"]   # (the brick dungeons' old walls: F1269)
const HALF_LEN := {"wall": 1.0, "wall_narrow": 0.5, "ruin_wall_worn": 1.0, "ruin_wall_collapsed": 1.0, "doorway": 1.6, "wall_mossy": 1.0, "wall_barred": 1.0}
const WALL_PROPS := ["dungeon/wall_old.glb"]   # (the wood dungeons build most walls and floors as props: 2 m long, yaw 0 = along x)
const FLOOR_PROPS := ["dungeon/floor_old.glb"]
const DOOR_PROPS := ["dungeon/dungeon_entrance.glb", "dungeon/door_loot.glb", "dungeon/gate_round.glb", "dungeon/portcullis.glb",
	"dungeon/brass_door_ring.glb", "dungeon/entrance_stone.glb", "dungeon/gate_iron.glb"]   # (doors stay in their doorways on the old line: tools/dungeons/shapes.py DOOR_PROPS)
## A trap or secret built into a wall line (a push wall, a spear wall, a dart hole, the cracked wall): part of the wall.
static func _in_wall(p: Dictionary) -> bool:
	return String(p.get("role", "")) in ["trap", "secret"] and String(p.model).begins_with("dungeon/") and String(p.model).contains("wall")


const MIN_SHAPES := {"hald": 4, "cinderhold": 4, "mossgate": 4, "lampwick": 2, "pell": 2, "mossprop": 2, "barrows": 4, "brassgate": 4, "shieldbearers": 4, "orrin": 4, "emberdeep": 4, "hammerfall": 4}   # (the owner's pick: 2-4 shaped rooms in every dungeon)


func _plans() -> Array:
	var out := []
	for map in DungeonMap.MAPS:
		var plan := DungeonBuild.load_plan(String(map.id))
		if not plan.is_empty():
			out.append([map, plan])
	return out


static func _xz(a: Array) -> Vector2:
	return Vector2(float(a[0]), float(a[1] if a.size() == 2 else a[2]))


static func _poly(s: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in s.poly:
		out.append(Vector2(float(p[0]), float(p[1])))
	return out


## How far `at` is inside the shape's wall line (negative: outside).
static func _dist_in(poly: PackedVector2Array, at: Vector2) -> float:
	var d := INF
	for i in poly.size():
		var c := Geometry2D.get_closest_point_to_segment(at, poly[i], poly[(i + 1) % poly.size()])
		d = minf(d, at.distance_to(c))
	return d if Geometry2D.is_point_in_polygon(at, poly) else -d


static func _yaw(rot: int) -> float:
	return deg_to_rad(rot * 90.0 if rot < 4 else (rot - 4) * 30.0)


## Is `at` (in the shape's box, at the shape's height) a thing of that room?
static func _in_room(s: Dictionary, pos: Array) -> bool:
	var b: Array = s.box
	var x := float(pos[0])
	var z := float(pos[2])
	var y := float(pos[1])
	return x >= float(b[0]) - 0.05 and x <= float(b[2]) + 0.05 and z >= float(b[1]) - 0.05 and z <= float(b[3]) + 0.05 \
		and y >= float(s.floor) - 0.6 and y <= float(s.top)


func test_every_dungeon_has_its_shaped_rooms() -> void:
	for mp in _plans():
		var id := String(mp[0].id)
		if MIN_SHAPES.has(id):
			check(mp[1].get("shapes", []).size() >= MIN_SHAPES[id], "%s has %d shaped rooms" % [id, MIN_SHAPES[id]])


func test_shaped_rooms_walls_close_all_the_way_round() -> void:
	for mp in _plans():
		var plan: Dictionary = mp[1]
		for s in plan.get("shapes", []):
			var poly := _poly(s)
			var segs := []   # (the floor row of walls and doorways in this room: their middle lines)
			for p in plan.pieces:
				if String(p.id) in WALLS and absf(float(p.pos[1]) - float(s.floor)) < 0.2:
					var c := _xz(p.pos)
					var dir := Vector2(cos(_yaw(int(p.rot))), -sin(_yaw(int(p.rot))))
					var h: float = HALF_LEN[String(p.id)]
					segs.append([c - dir * h, c + dir * h])
			for p in plan.props:   # (a door prop stands in its doorway: the portcullis, a round door)
				if (String(p.model) in WALL_PROPS or _in_wall(p)) and absf(float(p.pos[1]) - float(s.floor)) < 0.2:
					var c := _xz(p.pos)
					var dir := Vector2(cos(deg_to_rad(float(p.yaw))), -sin(deg_to_rad(float(p.yaw))))
					var h := 2.0 if String(p.model).contains("_long") else 1.0
					segs.append([c - dir * h, c + dir * h])
				if p.get("role", "") == "door" and absf(float(p.pos[1]) - float(s.floor)) < 0.2:
					var c := _xz(p.pos)
					var dir := Vector2(cos(deg_to_rad(float(p.yaw))), -sin(deg_to_rad(float(p.yaw))))
					segs.append([c - dir * 1.6, c + dir * 1.6])
			for i in poly.size():
				var a := poly[i]
				var b := poly[(i + 1) % poly.size()]
				var n := int(ceil(a.distance_to(b) / 0.25))
				for k in n + 1:
					var at := a.lerp(b, float(k) / n)
					var best := INF
					for sg in segs:
						best = minf(best, at.distance_to(Geometry2D.get_closest_point_to_segment(at, sg[0], sg[1])))
					check(best < 0.36, "%s %s: a wall stands at %s on its wall line (nearest %.2f m)" % [mp[0].id, s.room, at, best])


func test_things_in_shaped_rooms_stand_inside_the_walls() -> void:
	for mp in _plans():
		var plan: Dictionary = mp[1]
		for s in plan.get("shapes", []):
			var poly := _poly(s)
			var things := []
			for p in plan.props:
				if p.get("role", "") != "door" and not String(p.model) in WALL_PROPS + FLOOR_PROPS + DOOR_PROPS and not _in_wall(p) and _in_room(s, p.pos):
					var at := _xz(p.pos)
					if p.has("hung") and p.has("foot") and p.has("mid"):
						# F1339 seats wall-hung pieces against the wall. Their front must face into the room.
						var yaw := deg_to_rad(float(p.yaw))
						at = _xz(p.mid) + Vector2(sin(yaw), cos(yaw)) * float(p.foot[1]) * 0.5
					things.append([String(p.model), at, 0.05])
			for c in plan.creatures:
				if _in_room(s, c.pos):
					things.append([String(c.kind), _xz(c.pos), 0.4])
			for c in plan.chests:
				if _in_room(s, c.pos):
					things.append([String(c.label), _xz(c.pos), 0.4])
			for l in plan.lights:
				if _in_room(s, l):
					things.append(["light", _xz(l), 0.15])
			for t in things:
				var d := _dist_in(poly, t[1])
				check(d >= t[2], "%s %s: %s at %s stands inside the walls (%.2f m in)" % [mp[0].id, s.room, t[0], t[1], d])


func test_round_floors_have_no_gap_and_no_overlap() -> void:
	var tri := [Vector2(-1, 0.57735), Vector2(1, 0.57735), Vector2(0, -1.1547)]
	var sq := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for mp in _plans():
		var plan: Dictionary = mp[1]
		for s in plan.get("shapes", []):
			if not s.get("conan", false):
				continue
			var poly := _poly(s)
			var tiles := []
			for p in plan.pieces:
				if String(p.id) in ["floor", "floor_triangle"] and absf(float(p.pos[1]) - float(s.floor)) < 0.005:
					var c := _xz(p.pos)
					if _dist_in(poly, c) < 0.0:
						continue
					var out := PackedVector2Array()
					var a := _yaw(int(p.rot))
					for v in (tri if String(p.id) == "floor_triangle" else sq):
						out.append(c + Vector2(v.x * cos(a) + v.y * sin(a), -v.x * sin(a) + v.y * cos(a)))
					tiles.append(out)
			check(tiles.size() == 18, "%s %s: its round floor is 18 pieces (12 triangles, 6 squares): %d" % [mp[0].id, s.room, tiles.size()])
			var b: Array = s.box
			var bad := 0
			for i in 40:
				for j in 40:
					var at := Vector2(lerpf(float(b[0]), float(b[2]), (i + 0.5) / 40.0), lerpf(float(b[1]), float(b[3]), (j + 0.5) / 40.0))
					if _dist_in(poly, at) < 0.03:
						continue
					var n := 0
					for t in tiles:
						if Geometry2D.is_point_in_polygon(at, t):
							n += 1
					if n != 1:
						bad += 1
			check(bad == 0, "%s %s: every spot of the round floor is under exactly one piece (%d spots not)" % [mp[0].id, s.room, bad])


func test_no_two_pieces_in_one_place() -> void:
	for mp in _plans():
		if mp[1].get("shapes", []).is_empty():
			continue
		var seen := {}
		for p in mp[1].pieces:
			var key := "%s|%.2f|%.2f|%.2f|%d" % [String(p.id).get_slice("_", 0), float(p.pos[0]), float(p.pos[1]), float(p.pos[2]), int(p.rot)]
			check(not seen.has(key), "%s: two pieces at %s (shimmer)" % [mp[0].id, key])
			seen[key] = true
