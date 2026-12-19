extends TestCase
## The carved rune shrines (owner, Dec 4, F1122: "we need a better rune shrine"; layout 26). The owner picked
## "mix all 3" on the 3D page: every open shrine is a grotto, a spring or a ledge cut into a tunnel's wall.
## Worlds take a while to plan, so each seed is made once and shared.

const SEEDS := [42, 7]
static var _made := {}


func _maker(sd: int) -> CaveMaker:
	if CaveMaker.layout < CaveMaker.SHRINE_CARVED:
		return null
	if not _made.has(sd):
		_made[sd] = CaveMaker.new(sd)
	return _made[sd]


func _carved(m: CaveMaker) -> Array:
	return m.pois.filter(func(p: Dictionary) -> bool: return p.type == "shrine" and p.has("style"))


## Every world gets plenty of shrines, and all three kinds.
func test_shrines_mix_all_three() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var kinds := {}
		for p in _carved(m):
			kinds[p.style] = int(kinds.get(p.style, 0)) + 1
		var open := m.pois.filter(func(p: Dictionary) -> bool: return p.type == "shrine" and not m.rooms[p.room].get("sealed", false))
		check(_carved(m).size() >= 12, "seed %d: expected at least 12 carved shrines, found %d (%s)" % [sd, _carved(m).size(), kinds])
		check_eq(_carved(m).size(), open.size(), "seed %d: every open shrine is a carved one" % sd)
		for k in ["grotto", "spring", "ledge"]:
			check(int(kinds.get(k, 0)) >= 3, "seed %d: at least 3 of the %s kind (%s)" % [sd, k, kinds])


## You can walk from the tunnel to the rune without a jump: the floor never rises more than a step (0.55 m) between
## two spots 0.5 m apart, along each kind's way in (the grotto's two steps, the spring's bowl to the island, the
## ledge's stair up to its shelf). The rune stands on its floor, with room to stand in front of it.
func test_walk_in_to_the_rune() -> void:
	var ways := {
		"grotto": [Vector3(0.0, 0.0, 0.5), Vector3(0.0, 0.78, -6.6)],
		"spring": [Vector3(0.3, 0.0, 0.5), Vector3(0.4, -0.15, -5.6)],
		"ledge": [Vector3(-6.5, 0.0, -0.5), Vector3(-5.2, 0.0, -3.1), Vector3(0.6, 2.4, -3.1), Vector3(2.5, 2.45, -4.2)],
	}
	for sd in SEEDS:
		var m := _maker(sd)
		if m == null:
			return
		var bad: Array[String] = []
		for p in _carved(m):
			var o: Vector3 = p.o
			var f: Vector3 = -(p.normal as Vector3)
			var way: Array = ways[p.style]
			var last := INF
			var worst := 0.0
			var step_at := Vector3.ZERO
			for wi in way.size() - 1:
				var a: Vector3 = way[wi]
				var b: Vector3 = way[wi + 1]
				var n := ceili(a.distance_to(b) / 0.5)
				for i in n + 1:
					var w := CaveMaker.shrine_world(o, f, a.lerp(b, float(i) / n))
					var fy := _floor(m, w)
					if last != INF and fy - last > worst:
						worst = fy - last
						step_at = Vector3(w.x, fy, w.z)
					last = fy
			var at: Vector3 = p.pos
			var fy := _floor(m, at)  # (PoiField stands the shrine on it; the path's calm floor may be a bit lower)
			var front := Vector3(at.x, fy, at.z) + (p.normal as Vector3) * 0.9 + Vector3.UP * 1.0
			if worst > 0.55 or fy > at.y + 0.3 or fy < at.y - 1.5 or m.sdf_at(front) <= 0.2:
				bad.append("%s at %s: step %.4f at %s, floor %.2f off, front air %.2f" % [p.style, at.round(), worst, step_at, fy - at.y, m.sdf_at(front)])
		check(bad.is_empty(), "seed %d: every carved shrine walks in, rune on its floor %s" % [sd, bad])


## The placement rule: nothing the cave grows stands in a carved shrine (it's kept clear like a ruin), but the tunnel
## in front of it stays free for the path.
func test_nothing_grows_in_carved_shrines() -> void:
	var m := _maker(SEEDS[0])
	if m == null:
		return
	var kept := 0
	var tunnel_free := 0
	for p in _carved(m):
		if m.is_reserved(p.pos):
			kept += 1
		var front := CaveMaker.shrine_world(p.o, -(p.normal as Vector3), Vector3(0.0, 0.0, 0.5))
		if m.shrine_keep.all(func(k: Dictionary) -> bool: return not m._in_shrine(k, front, 0.0)):
			tunnel_free += 1
	check_eq(kept, _carved(m).size(), "every carved shrine's ground is kept clear")
	check_eq(tunnel_free, _carved(m).size(), "the tunnel in front of each stays free")
	var inside := 0
	for s in GlowPlacer.place(m):
		if s.get("hidden", false):
			continue
		for p in _carved(m):
			var q := CaveMaker.shrine_local(p.o, -(p.normal as Vector3), s.pos)
			if q.z < -2.5 and q.z > -8.0 and absf(q.x) < 3.5 and q.y > -1.0 and q.y < 5.0:
				inside += 1
	check_eq(inside, 0, "no glowing mushroom or crystal inside a carved shrine")


## The floor under w (to ~1 cm: find_floor only goes in 25 cm steps).
func _floor(m: CaveMaker, w: Vector3) -> float:
	var lo := m.find_floor(w.x, w.z, w.y + 1.0).y
	var hi := lo + 0.25
	for i in 6:
		var mid := (lo + hi) * 0.5
		if m.sdf_at(Vector3(w.x, mid, w.z)) > 0.0:
			hi = mid
		else:
			lo = mid
	return lo
