extends TestCase


func test_dungeon_cells() -> void:
	var before := 0
	var after := 0
	for map: Dictionary in DungeonMap.MAPS:
		var d := DungeonMap.place(map, Vector3(3, -25, 7), 0, 0.0)
		var plan := DungeonBuild.load_plan(map.id)
		var all := DungeonBuild.placements(d, plan, true)
		check(not all.is_empty(), map.id)
		var old := 0
		var now := 0
		for transforms: Array in all.values():
			var grid := {}
			var left := {}
			for t: Transform3D in transforms:
				var key := Vector3i((t.origin / DungeonBuild.CELL).floor())
				if not grid.has(key):
					grid[key] = t.origin.distance_to(d.mouth) <= DungeonBuild.MOUTH_ALWAYS
				left[t] = left.get(t, 0) + 1
			var cells := DungeonBuild.batch_cells(transforms, d.mouth)
			old += grid.size()
			now += cells.size()
			var valid := true
			for cell: Array in cells:
				var first: Vector3 = cell[0].origin
				var near := first.distance_to(d.mouth) <= DungeonBuild.MOUTH_ALWAYS
				for t: Transform3D in cell:
					left[t] = left.get(t, 0) - 1
					valid = valid and grid[Vector3i((t.origin / DungeonBuild.CELL).floor())] == near
			check(valid and left.values().all(func(n): return n == 0), "unchanged pieces and entrance visibility in " + map.id)
		print("BATCH ", map.id, " ", old, " -> ", now)
		check(now <= old, map.id)
		before += old
		after += now
	print("BATCH total ", before, " -> ", after)
	check(after < before, "fewer dungeon batches")


func test_separate_ruins() -> void:
	var r := RuinJunk.new(null)
	var keg := "res://assets/models/decor/keg.glb"
	r._draw({"1": {junk = [[keg, Vector3.ZERO, 0.0]]}, "2": {junk = [[keg, Vector3(150, 0, 0), 0.0]]}})
	var groups := r._root.find_children("*", "MultiMeshInstance3D", false, false)
	check(groups.size() >= 2, "distant ruins can be culled independently")
	for group in groups:
		check_eq(group.multimesh.instance_count, 1, "no distant copies")
	r.free()


func test_separate_mineshafts() -> void:
	var field := MineshaftField.new()
	var transforms := [Transform3D.IDENTITY, Transform3D(Basis.IDENTITY, Vector3(180, 0, 0))]
	field._draw(MineshaftField.RING, transforms, null)
	check_eq(field.placed, 2, "both shafts keep their timber")
	var groups := field.find_children("*", "MultiMeshInstance3D", false, false)
	check(groups.size() >= 2, "distant rings have independent visibility ranges")
	for group in groups:
		check_eq(group.multimesh.instance_count, 1, "nearby timber cannot vanish with a far shaft")
		check_eq(group.visibility_range_end, MineshaftField.SEE, "same draw range")
	field.free()


func test_foot_trap_index() -> void:
	var db := DungeonBuild.new()
	var probes := []
	for map: Dictionary in DungeonMap.MAPS:
		var d := DungeonMap.place(map, Vector3(-32, -25, 16) * (probes.size() + 1), 1, 0.0)
		for p in DungeonBuild.load_plan(map.id).props:
			var kind := DungeonBuild.thing_kind(p)
			if kind == "":
				continue
			var xf := DungeonBuild._xform(d, p.pos, 0, 1, 0)
			var id := db.things.size()
			var centre := xf.origin + Vector3(0.4, 0, -0.4)
			db.things[id] = {kind = kind, centre = centre, xform = xf}
			if kind in ["floor", "drip"]:
				probes.append([id, xf.origin if kind == "floor" else centre])
	db._index_foot_traps()
	var largest := 0
	for probe in probes:
		for dx in [-0.89, 0.0, 0.89]:
			for dz in [-0.89, 0.0, 0.89]:
				var at: Vector3 = probe[1] + Vector3(dx, 0, dz)
				var cell := Vector2i(floori(at.x / DungeonBuild.TRAP_CELL), floori(at.z / DungeonBuild.TRAP_CELL))
				var ids: Array = db._foot_traps.get(cell, [])
				check(ids.count(probe[0]) == 1, "trap retained once at cell edge")
				largest = maxi(largest, ids.size())
	print("TRAP objects ", db.things.size(), " traps ", probes.size(), " largest candidate list ", largest)
	check(largest > 0 and largest < db.things.size(), "nearby candidates only")
	db.free()


func test_traps_ignore_removed_monsters() -> void:
	var db := DungeonBuild.new()
	var auth := GameAuthority.new()
	var mgr := MonsterManager.new()
	auth.monsters = mgr
	var detached: Monster = MonsterManager.MONSTER_SCRIPT.new()
	var removed: Monster = MonsterManager.MONSTER_SCRIPT.new()
	mgr.monsters = {1: detached, 2: removed}
	removed.free()
	# No maker needed. Looking up a dungeon for either stale entry is an error.
	db._traps_hit_creatures(auth)
	check_eq(mgr.monsters.size(), 2, "only the monster manager changes the roster")
	detached.free()
	mgr.free()
	auth.free()
	db.free()
