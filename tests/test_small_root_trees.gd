extends TestCase
## F1143 (owner, Dec 4): small Root Trees (about half size) in some other caves (not in dungeon halls: there they read as
## a wooden pillar, "caves only"). They follow the placement rule (never on built ground, dungeons, places, paths, bridges
## or stone columns), stand on the floor, and their trunk is never inside a wall.

const SEEDS := [42, 2024, 7]
static var _worlds := {}


func _maker(sd: int) -> CaveMaker:
	if not _worlds.has(sd):
		var w := World.new()
		tree.root.add_child(w)
		w.setup(sd)
		_worlds[sd] = w
	return (_worlds[sd] as World).maker


static func _small(m: CaveMaker) -> Array:
	return RootPillars.plan(m).filter(func(t: Dictionary) -> bool: return t.get("small", false))


func test_small_root_trees_grow_in_some_caves() -> void:
	var caves := 0
	for sd in SEEDS:
		var m := _maker(sd)
		for t in _small(m):
			var h: float = (t.top as Vector3).y - (t.bottom as Vector3).y - 0.6
			check(h >= RootPillars.SMALL_H.x - 0.01 and h <= RootPillars.SMALL_H.y + 0.31, "seed %d: a small tree is %.1f m tall" % [sd, h])
			check(t.width >= RootPillars.SMALL_WIDTH.x - 0.01 and t.width <= RootPillars.SMALL_WIDTH.y + 0.01, "seed %d: about half the big ones' width (%.1f m)" % [sd, t.width])
			check(not t.has("dungeon"), "seed %d: none in dungeon halls (owner: caves only)" % sd)
			caves += 1
	check(caves >= 2, "small trees in some caves (%d on 3 worlds)" % caves)
	check(caves <= 12 * SEEDS.size(), "but rare (%d on 3 worlds)" % caves)


## The placement rule (like test_columns_keep_out_of_the_tower): nothing built, no place, path, bridge, column or
## other tree where a small tree stands.
func test_small_root_trees_keep_out_of_built_things() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		var all := RootPillars.plan(m)
		for t in _small(m):
			var at := Vector3(t.top.x, (t.bottom as Vector3).y + 1.0, t.top.z)
			var foot: float = t.width * 0.45
			for o in all:
				if o != t:
					check(Vector2(o.top.x - at.x, o.top.z - at.z).length() > foot + float(o.width) * 0.45 + 1.0, "seed %d: no two trees in each other" % sd)
			check(not m.on_bridge(t.top, 2.0) and not m.on_bridge(t.bottom, 2.0), "seed %d: not under or on a bridge" % sd)
			check(not m.is_reserved(at, foot + 1.0), "seed %d: not on ground kept clear for built things at %s" % [sd, str(at)])
			check(not m._in_column(at, foot + 1.0), "seed %d: not in a stone column" % sd)
			check(not m.on_trail(at, foot + 1.0), "seed %d: not on the old path" % sd)
			check(not m.in_mineshaft(at, foot), "seed %d: not in a mineshaft" % sd)
			for q in m.pois:
				check(Vector2(q.pos.x - at.x, q.pos.z - at.z).length() > foot + 3.0, "seed %d: not on a place (%s)" % [sd, str(q.get("kind", ""))])


## Standing on the floor (like test_root_trees_stand_on_the_floor) and the trunk not in a wall.
func test_small_root_trees_stand_on_the_floor() -> void:
	for sd in SEEDS:
		var m := _maker(sd)
		var worst := 0.0
		for t in _small(m):
			var b: Vector3 = t.bottom + Vector3.UP * 0.3
			for i in RootPillars.FOOT_RING:
				var a := TAU * i / RootPillars.FOOT_RING
				var p := Vector3(b.x + cos(a) * t.width * RootPillars.FOOT_RADIUS, b.y + 3.0, b.z + sin(a) * t.width * RootPillars.FOOT_RADIUS)
				if m.sdf_at(p) <= 0.05:
					continue
				var floor := GlowPlacer._march(m, p, Vector3.DOWN, 3.0 + RootPillars.FOOT_MAX_DROP)
				if floor != Vector3.INF:
					worst = maxf(worst, b.y - floor.y)
			check(RootPillars._trunk_free(m, b, (t.top as Vector3) - Vector3.UP * 0.3, t.width), "seed %d: its trunk is in open air, not in a wall" % sd)
			check(m.sdf_at(b + Vector3.DOWN * 0.4) <= 0.0, "seed %d: there is floor under it" % sd)
		check(worst < 0.35, "seed %d: no small tree's foot hangs over the floor (worst %.2f m)" % [sd, worst])


## Half the wood: a small tree cracks after SMALL_CHOPS, the big ones after CHOPS; the big trees keep their ids.
func test_small_root_trees_give_half_the_wood() -> void:
	var m := _maker(42)
	var rp := RootPillars.new()
	tree.root.add_child(rp)
	rp.build(m)
	var plan := RootPillars.plan(m)
	var small := -1
	var seen_small := false
	for i in plan.size():
		if plan[i].get("small", false):
			seen_small = true
			if small < 0:
				small = i
		else:
			check(not seen_small, "the big trees come first (their ids, and saved chops, stay the same)")
	check_eq(rp.chops_of(0), RootPillars.CHOPS, "a big tree gives 30")
	if small >= 0:
		check_eq(rp.chops_of(small), RootPillars.SMALL_CHOPS, "a small tree gives 15")
		rp.set_used(small, RootPillars.SMALL_CHOPS - 1, false)
		check_eq(rp.pillar(small).stage, "tree", "still standing one chop before")
		rp.set_used(small, RootPillars.SMALL_CHOPS, false)
		check_eq(rp.pillar(small).stage, "broken", "it cracks at 15")
	rp.free()
	for sd in _worlds:
		(_worlds[sd] as World).queue_free()
	_worlds.clear()
