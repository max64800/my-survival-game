extends TestCase
## Layout 22 (owner, Dec 2, F1124): more natural stone columns in the middle of rooms (they were very rare), and the
## placement rule (owner, Nov 17): never in a ruin, tower, dungeon, on a path, tunnel, ladder shaft or by the start.


func test_many_more_columns_and_none_in_built_places() -> void:
	var was := CaveMaker.layout
	for sd in [42]:  # (one world: making one takes ~2 minutes)
		CaveMaker.use_layout(21)
		var old := CaveMaker.new(sd)._cols.filter(func(o: Vector4): return o.x < 1.0e6).size()
		CaveMaker.use_layout(22)
		var c := CaveMaker.new(sd)
		var now := c._cols.filter(func(o: Vector4): return o.x < 1.0e6).size()
		check(now - old >= 15, "seed %d: many more columns (layout 21: %d, now %d; Dec 2 probe: +22)" % [sd, old, now])
		for i in range(old, c._cols.size()):
			var o: Vector4 = c._cols[i]
			var sp: Vector2 = c._col_span[i]
			var foot := o.z * 1.4
			var p := Vector3(o.x, sp.x + 1.0, o.y)
			check(not c.is_reserved(p, foot), "seed %d: column %d is not on a ruin, tower or dungeon's ground" % [sd, i])
			check(not c.on_trail(p, foot), "seed %d: column %d is off the old path" % [sd, i])
			for q in c.pois:
				check(Vector2(q.pos.x - o.x, q.pos.z - o.y).length() > foot + 5.0, "seed %d: column %d keeps off %s" % [sd, i, q.type])
			for sh in c.shafts:
				for e in [sh.top, sh.bottom]:
					check(Vector2(e.x - o.x, e.z - o.y).length() > foot + 4.0 or absf(e.y - sp.x) > 25.0,
						"seed %d: column %d keeps off a ladder shaft" % [sd, i])
			check(Vector2(c.spawn_point.x - o.x, c.spawn_point.z - o.y).length() > foot + 10.0, "seed %d: not by the start" % sd)
			# solid rock a little above its foot (it really stands there)
			var y := sp.x + 3.0
			var mid := Vector3(o.x + sin(y * 0.13 + o.w) * o.z * 0.2, y, o.y + cos(y * 0.1 + o.w * 1.7) * o.z * 0.2)
			check(c.sdf_at(mid) < 0.0, "seed %d: column %d is solid rock" % [sd, i])
		# F1125: the same world's stone ruins are found for their guards, each in its own cave
		var guards := MonsterManager.ruin_guard_spots(c)
		check(guards.size() >= 3, "seed %d: its stone ruins get guards (%d)" % [sd, guards.size()])
		var rooms := guards.map(func(g): return g.room)
		for g in guards:
			check(rooms.count(g.room) == 1 and float(g.r) >= 5.0, "seed %d: one ruin per cave, with ground to spread out on" % sd)
	CaveMaker.use_layout(was)
