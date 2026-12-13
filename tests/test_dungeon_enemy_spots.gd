extends TestCase
## F1383 (owner, Dec 13): "the enemies stand by the doorway, so I shoot them from the next room". In every dungeon,
## an enemy on the floor of a real room (8 m or more both ways) stands well inside it, across the room or in a
## corner, never by an opening. Tunnel rats are a swarm that rushes the door anyway, so they don't count.
## Fixing: `python3 tools/dungeons/enemy_spots.py --fix` moves the ones that are too close (aims for 3.6 m).

const MIN_GAP := 2.4      # metres from every opening (3-door 8 m rooms can't do much more once furniture is in)
const MIN_ROOM := 8.0


## The openings of room `s`: each is [end a, end b] on its edge, shared with a space whose floor is near its own.
func _openings(s: Array, spaces: Array) -> Array:
	var out := []
	var x0: float = s[1]
	var z0: float = s[2]
	var x1: float = s[3]
	var z1: float = s[4]
	for t in spaces:
		if t == s or absf(float(t[5]) - float(s[5])) > 2.1:
			continue
		var a0: float = t[1]
		var b0: float = t[2]
		var a1: float = t[3]
		var b1: float = t[4]
		if a1 == x0 or a0 == x1:
			var ex := x0 if a1 == x0 else x1
			var lo := maxf(z0, b0)
			var hi := minf(z1, b1)
			if hi > lo:
				out.append([Vector2(ex, lo), Vector2(ex, hi)])
		if b1 == z0 or b0 == z1:
			var ez := z0 if b1 == z0 else z1
			var lo2 := maxf(x0, a0)
			var hi2 := minf(x1, a1)
			if hi2 > lo2:
				out.append([Vector2(lo2, ez), Vector2(hi2, ez)])
	return out


func _room_of(p: Vector3, fl: float, spaces: Array) -> Array:
	for s in spaces:
		if float(s[1]) <= p.x and p.x < float(s[3]) and float(s[2]) <= p.z and p.z < float(s[4]) \
				and absf(float(s[5]) - fl) < 2.6:
			return s
	return []


func test_enemies_stand_away_from_doorways() -> void:
	var checked := 0
	for map in DungeonMap.MAPS:
		var plan := DungeonBuild.load_plan(map.id)
		var spaces: Array = map.spaces
		for c in plan.get("creatures", []):
			if c.kind == "tunnel_rat":
				continue
			var p := Vector3(c.pos[0], c.pos[1], c.pos[2])
			var fl := float(c.get("floor", 0.0))
			if p.y > fl + 1.0:
				continue   # up on a ledge or a beam
			var s := _room_of(p, fl, spaces)
			if s.is_empty() or minf(float(s[3]) - float(s[1]), float(s[4]) - float(s[2])) < MIN_ROOM:
				continue
			var near := INF
			for o in _openings(s, spaces):
				near = minf(near, Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), o[0], o[1]).distance_to(Vector2(p.x, p.z)))
			checked += 1
			check(near >= MIN_GAP, "%s: the %s at (%.1f, %.1f) in %s is only %.1f m from a doorway (needs %.1f)"
				% [map.id, c.kind, p.x, p.z, s[0], near, MIN_GAP])
	check(checked > 50, "the check saw the enemies (%d)" % checked)
