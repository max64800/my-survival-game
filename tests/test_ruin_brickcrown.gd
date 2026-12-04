extends TestCase
## Brickcrown Keep (owner, Nov 25, F895): the eleventh ruin, a stone fort built higher in brick, its courtyard dug
## into the cave's rock. Its plan, where it goes (and the placement rule: nothing the world grows stands inside it or
## on its stairs), the cave's shape round it (the dip in front of the gate, the lump under the right tower, the
## courtyard natural and lumpy, never a box), and rebuilding it in stone.

var world: World
var auth: GameAuthority


func _setup(sd := 42) -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	world = World.new()
	root.add_child(world)
	world.setup(sd)


func _plan_pieces() -> Array:
	var ps := []
	for q in RuinTower.load_plan(RuinBrickcrown.PLAN_PATH).pieces:
		ps.append({id = q.id, mat = q.mat, pos = Vector3(q.pos[0], q.pos[1], q.pos[2]), rot = int(q.rot)})
	return ps


func test_plan_is_whole() -> void:
	var plan := RuinTower.load_plan(RuinBrickcrown.PLAN_PATH)
	check(not plan.is_empty(), "the keep's plan file loads")
	for p in plan.get("pieces", []):
		check(Pieces.allowed(p.id, p.mat), "%s can be made of %s" % [p.id, p.mat])
		var v := Vector3(p.pos[0], p.pos[1], p.pos[2])
		check(Vector2(v.x, v.z).length() <= RuinBrickcrown.REACH and v.y >= -0.1 and v.y < RuinBrickcrown.HEIGHT,
			"the ruin's %s at %s is within its reach" % [p.id, v])
		check(RuinBrickcrown.clear_at(v.x, v.z) < 1.5, "the ruin's %s at %s is on the ground it keeps clear" % [p.id, v])
	check(plan.get("chests", []).size() >= 3, "chests to find in it")
	check(plan.pieces.filter(func(p): return p.id == "door").is_empty(), "no doors left (they rotted away)")
	var lootable: Array = plan.get("props", []).filter(func(p): return p.get("role", "") == "lootable")
	check(lootable.size() >= 3, "loot to find (a strongbox, arrows, ingots: %d)" % lootable.size())
	for p in lootable:
		check(LootProps.LOOT.has(String(p.model).get_file().get_basename()), "the %s is something you can loot" % p.model)
	var copper: Array = plan.chests.filter(func(c): return c.kind == "chest_copper")
	check(copper.size() == 1 and float(copper[0].pos[1]) > 11.0, "its best chest is up on the right tower's top")


## Nothing in the ruin falls when it is built (its floors hang on their walls).
func test_ruin_stands_up() -> void:
	var plan := RuinTower.load_plan(RuinBrickcrown.PLAN_PATH)
	var s := Structure.new()
	var uid := 1
	for p in plan.pieces:
		if String(p.id) in RuinTower.RUBBLE:
			continue
		s.add(uid, p.id, p.mat, Vector3(p.pos[0], p.pos[1], p.pos[2]), int(p.rot), float(p.pos[1]) < 0.3 or p.get("anchor", false))
		uid += 1
	var fell: Array = s.recompute()
	check_eq(fell.size(), 0, "no piece of the ruin falls")
	for f in fell.slice(0, 8):
		print("BRICK_FALLS %s" % [s.pieces[f] if s.pieces.has(f) else f])


## The blueprint and the ruin line up piece for piece: nothing whole is torn down. Both blueprints are learned only
## by rebuilding the ruin.
func test_blueprint_matches_its_ruin() -> void:
	var bp := BlueprintLibrary.make("brickcrown_keep")
	var off := 0
	for q in _plan_pieces():
		if String(q.id).begins_with("ruin_") or String(q.id) in RuinTower.RUBBLE or String(q.id) in Builder.RUIN_DEBRIS:
			continue
		var found := false
		for p in bp.pieces:
			if p.id == q.id and int(p.rot) == int(q.rot) and (p.pos as Vector3).distance_to(q.pos) < 0.05:
				found = true
				break
		if not found:
			off += 1
			if off <= 3:
				check(false, "the ruin's %s at %s is in the blueprint" % [q.id, q.pos])
	check_eq(off, 0, "every whole piece of the ruin is in the blueprint")
	check(BlueprintLibrary.IDS.has("brickcrown_keep") and BlueprintLibrary.IDS.has("wooden_brickcrown"), "both in the library")
	check(BlueprintLibrary.REBUILD_ONLY.has("brickcrown_keep") and BlueprintLibrary.REBUILD_ONLY.has("wooden_brickcrown"),
		"both learned only by rebuilding the ruin")
	check_eq(BlueprintLibrary.make("wooden_brickcrown").pieces.size(), bp.pieces.size(), "a Wooden keep, piece for piece")
	for bx in bp.pieces:
		check(RuinBrickcrown.clear_at(bx.pos.x, bx.pos.z) < 1.5, "the whole keep's %s at %s is on the ground the ruin keeps clear" % [bx.id, bx.pos])


## The ruin rules in the ruin itself: no railing end out past its floor, a stair hole over every stair, no chest at a
## stair's top, and every ladder goes from a floor that stands to a floor that stands.
func test_ruin_rules() -> void:
	var lib := preload("res://tests/test_blueprint_library.gd")
	var ps := _plan_pieces()
	for msg in lib.railing_ends_poking_out(ps) + lib.stairs_under_a_ceiling(ps):
		check(false, "the ruin: %s" % msg)
	for c in RuinTower.load_plan(RuinBrickcrown.PLAN_PATH).chests:
		var cv := Vector3(c.pos[0], c.pos[1], c.pos[2])
		for p in ps:
			if p.id == "stairs":
				var up := Vector3(0, 0, -1).rotated(Vector3.UP, Pieces.yaw_of(p.rot))
				var top: Vector3 = p.pos + up * 2.0 + Vector3.UP * 2.0
				check(not (Vector2(cv.x - top.x, cv.z - top.z).length() < 1.5 and absf(cv.y - top.y) < 0.6),
					"the %s at %s is clear of the top of the stairs at %s" % [c.kind, cv, p.pos])
	var ladders := 0
	for p in ps:
		if p.id != "ladder":
			continue
		ladders += 1
		for y in [p.pos.y, p.pos.y + 2.25]:
			var floor_there := false
			for q in ps:
				if q.id in ["floor", "floor_triangle", "foundation", "foundation_triangle"] \
						and absf(Pieces.box(q.id, q.pos, q.rot).end.y - y) < 0.1 and Vector2(q.pos.x - p.pos.x, q.pos.z - p.pos.z).length() < 1.7:
					floor_there = true
			check(floor_there, "the ladder at %s has a floor at %.2f" % [p.pos, y])
	check(ladders >= 1, "a ladder still to climb (%d)" % ladders)


## The cave's shape: a dip in front of the gate (2.25 m deep under the bridge, none under the terrace or the right
## tower), the lump under the right tower, the courtyard dug natural and lumpy (owner, Nov 25: never square), and
## rubble only on the ground.
func test_cave_shape() -> void:
	check(RuinBrickcrown.dip_at(7.0, 6.0) < -2.2, "the dip under the bridge is 2.25 m deep")
	check_eq(RuinBrickcrown.dip_at(-4.0, 6.0), 0.0, "no dip under the terrace")
	check_eq(RuinBrickcrown.dip_at(16.7, 2.0), 0.0, "no dip under the right tower")
	check(RuinBrickcrown.lump_at(16.732, 2.0) > 2.2, "the right tower stands on its rock lump")
	check_eq(RuinBrickcrown.lump_at(7.0, 6.0), 0.0, "no lump in the dip")
	# The courtyard: a wobbly outline (its width changes along it) and an uneven roof, not a box.
	var widths := []
	for z in [-14.0, -12.0, -10.0, -8.0, -6.0, -4.0]:
		var w := 0
		for x in range(-6, 22):
			if RuinBrickcrown.yard_ceiling(x, z) > 0.0:
				w += 1
		widths.append(w)
	check(widths.max() - widths.min() >= 4, "the courtyard's outline wobbles (widths %s)" % [widths])
	var tops := []
	for x in [4.0, 7.0, 10.0, 13.0]:
		tops.append(RuinBrickcrown.yard_ceiling(x, -8.0))
	check(tops.min() > 0.0 and tops.max() - tops.min() > 0.6, "its roof is uneven, not flat (%s)" % [tops])
	var pts := RuinBrickcrown.carve_points(Vector3.ZERO, 0)
	var dip := 0
	var yard := 0
	for c in pts:
		if c.y < RuinBrickcrown.G - 0.5:
			dip += 1
		if c.z < -4.0 and c.x > 2.5:
			yard += 1
	check(dip >= 20, "it digs the dip under the bridge (%d digs below the floor)" % dip)
	check(yard >= 300, "it digs the courtyard into the rock (%d digs)" % yard)
	check(RuinBrickcrown.lump_points(Vector3.ZERO, 0).size() >= 20, "it grows the lump under the right tower")
	var rubble: Array = _plan_pieces().filter(func(p): return p.id == "ruin_rubble")
	check(rubble.size() >= 6, "rubble lies where things fell (%d)" % rubble.size())
	for r in rubble:
		check(r.pos.y >= RuinBrickcrown.ground_at(r.pos.x, r.pos.z) - 0.05, "the rubble at %s lies on the ground, not in it" % r.pos)


## F993 (owner, Dec 1: "the right circular tower had no rock underneath it, and whenever it's rebuilding it, it
## removes the rock underneath it"). Rebuilding (in stone or wood) never digs into the lump the ruin grows under the
## right tower: none of its 0.8 m digging balls reaches below the lump's top. And the lump grows down to the cave's
## own rock where the floor under it is low, instead of floating over a gap.
func test_right_tower_keeps_its_rock() -> void:
	var sh := BlueprintLibrary.BRICK_SHIFT
	for key in ["brickcrown_keep", "wooden_brickcrown"]:
		var bad := 0
		var first := ""
		for c in BlueprintLibrary.make(key).carve_cells(Vector3.ZERO, 0):
			for o in [Vector3(0, -0.8, 0), Vector3(0.8, 0, 0), Vector3(-0.8, 0, 0), Vector3(0, 0, 0.8), Vector3(0, 0, -0.8),
					Vector3(0.55, -0.55, 0), Vector3(-0.55, -0.55, 0), Vector3(0, -0.55, 0.55), Vector3(0, -0.55, -0.55)]:
				var q: Vector3 = c + o
				if q.x - sh.x < 19.4 or RuinBrickcrown.lump_at(q.x, q.z) < 0.05:
					continue  # (only the lump: the curtain wall's end left of the tower needs its room, its digs reach 0.3 m in)
				if q.y < RuinBrickcrown.ground_at(q.x, q.z) - 0.02:
					bad += 1
					if first == "":
						first = "%s digs to %s" % [c, q]
		check_eq(bad, 0, "rebuilding the %s never digs into the right tower's rock lump (%s)" % [key, first])
	var top := RuinBrickcrown.lump_points(Vector3.ZERO, 0)
	var all_air := RuinBrickcrown.lump_points(Vector3.ZERO, 0, func(_p: Vector3) -> float: return 1.0)
	var floor_2m := RuinBrickcrown.lump_points(Vector3.ZERO, 0, func(p: Vector3) -> float: return p.y - (RuinBrickcrown.G - 5.0))
	var low := INF
	for p: Vector3 in all_air:
		low = minf(low, p.y)
	check(all_air.size() > top.size() and low < RuinBrickcrown.G - 10.0, "over a deep drop the lump grows down (to %.1f m)" % low)
	check(floor_2m.size() > top.size() and floor_2m.size() < all_air.size(), "it stops where it meets the cave's rock")
	for p: Vector3 in floor_2m:
		check(p.y > RuinBrickcrown.G - 5.0 - 1.6, "no ball goes deeper than the rock it meets (%s)" % p)


## Where it goes, on a few worlds: a tall cavern of its own, a fair walk out, found quickly, and the placement rule
## (owner, Nov 17): no stone column inside it and its whole ground (the keep, its stairs, the yard) kept clear, so no
## rock, crystal or plant grows in it.
func test_spot_keeps_clear_of_what_the_world_grows() -> void:
	for sd in [42, 7, 1234]:
		var c := CaveMaker.new(sd)
		var t0 := Time.get_ticks_msec()
		RuinBrickcrown.pick(c)  # (only timed: its own spot is reserved now)
		var ms := Time.get_ticks_msec() - t0
		var spot: Dictionary = c.brickcrown_spot
		check(not spot.is_empty(), "seed %d: a cavern for the keep is found" % sd)
		if spot.is_empty():
			continue
		check(ms < 5000, "seed %d: finding the spot takes under 5 s (%d ms)" % [sd, ms])
		var taken := [int(c.manor_spot.get("room", -1)), int(c.prow_hall_spot.get("room", -1)), int(c.twin_gate_spot.get("room", -1)),
			int(c.smeltery_spot.get("room", -1))]
		check(not spot.room in taken, "seed %d: not a grand ruin's cavern (it may share a small ruin's)" % sd)
		var d := Vector2(spot.pos.x - c.cavern_spawn.x, spot.pos.z - c.cavern_spawn.z).length()
		check(d > 80.0, "seed %d: a fair walk from the start (%.0f m)" % [sd, d])
		var basis := Basis(Vector3.UP, int(spot.turn) * PI / 2.0)
		var bad := 0
		for g: Vector2 in RuinBrickcrown.ground():
			var at: Vector3 = spot.pos + basis * Vector3(g.x, 0.3, g.y)
			if c._in_column(at, 1.0) or not c.is_reserved(at):
				bad += 1
		check_eq(bad, 0, "seed %d: no column in the keep, all of its ground kept clear" % sd)
		var stairs := 0  # (its stairs and ladders, up the tower too: kept clear all the way up)
		for p in _plan_pieces():
			if p.id in ["stairs", "foundation_steps", "ladder"]:
				var at: Vector3 = spot.pos + basis * (p.pos + Vector3(0, 0.3 - RuinBrickcrown.G, 0))
				if c._in_column(at, 1.0) or not c.is_reserved(at):
					stairs += 1
		check_eq(stairs, 0, "seed %d: its stairs and ladders kept clear" % sd)
		var back := RuinBrickcrown.back_rock(c, spot.pos, basis)
		var front := RuinBrickcrown.front_state(c, spot.pos, basis)
		print("BRICK_NATURAL seed %d: back rock %d of %d, way in %s, turn %d, room %d (radii %s)" % [sd, back, RuinBrickcrown.BACK_ALL,
			["open", "dug out", "a drop"][front], spot.turn, spot.room, c.rooms[spot.room].radii])
		check(front < 2, "seed %d: no drop in the 10 m in front of the yard" % sd)
		check(back >= 28, "seed %d: its back and courtyard stand in the cave rock (F657: %d of %d back samples are rock)" % [sd, back, RuinBrickcrown.BACK_ALL])
		if sd == 42:  # (a new world takes a few seconds: once is enough)
			check_eq(CaveMaker.new(sd).brickcrown_spot, spot, "seed %d: always the same spot" % sd)


## A test world with the keep built (like the first time someone walks up to it). Returns its Rebuilding Chest.
func _build_keep() -> int:
	_setup()
	auth = GameAuthority.new()
	auth.world = world
	auth.drops_root = Node3D.new()
	auth.stations_root = Node3D.new()
	var root := world.get_parent()
	root.add_child(auth.drops_root)
	root.add_child(auth.stations_root)
	root.add_child(auth)
	var me := Node3D.new()
	root.add_child(me)
	me.global_position = world.maker.cavern_spawn
	auth.add_player(1, me)
	auth.world_state["brickcrown"] = "pending"
	RuinTower.last_rebuild_box = -1
	var job := RuinBrickcrown.new(auth)
	auth.add_child(job)
	await tree.process_frame
	# Load its rock (the test world has no camera): its digging needs it.
	var eye := Node3D.new()
	root.add_child(eye)
	eye.global_position = job.origin + Vector3(0, 8, 0)
	var viewer := VoxelViewer.new()
	viewer.view_distance = 72
	viewer.requires_visuals = false
	eye.add_child(viewer)
	for i in 4000:  # (slower in the full suite; the rock checks below tell if it never loaded)
		if world.is_ready_at(job.origin + Vector3(0, 8, 0), 36.0):
			break
		await tree.process_frame
	if not world.is_ready_at(job.origin + Vector3(0, 8, 0), 36.0):
		print("BRICK_TEST rock not fully loaded yet, going on")
	if job._state == "wait":  # (no meshes in the test world: grow its lump and dig now)
		job._fill = RuinBrickcrown.lump_points(job.origin, job.turn, world.sdf_at)
		job._state = "fill"
	for i in 8000:
		if not is_instance_valid(job) or job._state == "done":
			break
		await tree.process_frame
	return RuinTower.last_rebuild_box


func test_rebuild_the_keep_in_stone() -> void:
	var box: int = await _build_keep()
	check(auth.storage.boxes.has(box) and auth.storage.boxes[box].kind == "rebuild", "the keep has a Rebuilding Chest")
	if not auth.storage.boxes.has(box):
		world.get_parent().queue_free()
		return
	var o := RuinBrickcrown.built_origin
	var basis := Basis(Vector3.UP, RuinBrickcrown.built_turn * PI / 2.0)
	check(world.sdf_at(o + basis * Vector3(0.0, 4.0, 14.0)) > 0.0, "an open yard in front of the grand stair")
	check(world.sdf_at(o + basis * Vector3(7.0, 0.8, 6.0)) > 0.0, "the dip under the bridge is dug")
	check(world.sdf_at(o + basis * Vector3(8.0, 5.0, -8.0)) > 0.0, "the courtyard is dug into the rock")
	check(world.sdf_at(o + basis * Vector3(16.7, 3.6, 2.0)) < 0.0, "the lump under the right tower is rock")
	var cp: Vector3 = auth.storage.get_box(box).node.global_position
	check(absf(cp.y - o.y - RuinBrickcrown.G) < 1.0 and world.sdf_at(cp + Vector3.DOWN * 0.4) < 0.3,
		"the Rebuilding Chest stands on the ground in front (%.2f m up)" % (cp.y - o.y - RuinBrickcrown.G))
	var r: Dictionary = auth.world_state.ruins[str(box)]
	check_eq([r.wood, r.stone, r.get("mat", "")], ["wooden_brickcrown", "brickcrown_keep", "cut_stone"], "its chest rebuilds the keep")
	var b: Builder = auth.builder
	var weak := 0
	for uid in b.structure.pieces:
		if b.structure.pieces[uid].stability < Pieces.MIN_STABILITY:
			weak += 1
	check_eq(weak, 0, "every piece of the placed ruin holds (has its strength)")
	auth.storage.put(box, "cut_stone", 5)
	var ps: GameAuthority.PlayerState = auth.players[1]
	ps.inventory.add("build_hammer", 1)
	ps.selected_slot = ps.inventory.best_of_kind("hammer")
	ps.node.global_position = auth.storage.get_box(box).node.global_position + Vector3(0.0, 40.0, 0.0)   # (a ruin
	for k in 60000:                     # rebuilds alone; by the chest the dwarf stood on a spot it digs: "someone is in the way")
		if not b.sites.has(box):
			break
		if k % 25 == 0:
			var left := []
			for i in b.sites[box].plan.size():
				if not b.sites[box].plan[i].built:
					left.append(i)
			var short := Builder.missing_for(b.sites[box].plan, left, auth.storage.get_box(box).inv)
			for item in short:
				auth.storage.put(box, item, mini(int(short[item]), 400))
		b._site_ticks += 1
		b._tick_sites()
	if b.sites.has(box):  # (what holds it up, to fix)
		var inv := basis.inverse()
		var n := 0
		var plan: Array = b.sites[box].plan
		if not b.sites[box].carve.is_empty():
			print("BRICK_STUCK carve %s, dwarf at %s" % [inv * (b.sites[box].carve[0] - o), inv * (ps.node.global_position - o)])
		for i in plan.size():
			var p: Dictionary = plan[i]
			if not p.built and Pieces.box(p.piece, p.pos, p.rot).grow(0.1).has_point(ps.node.global_position + Vector3.UP):
				print("BRICK_STUCK in the dwarf's way: %s at %s (dwarf at %s)" % [p.piece, inv * (p.pos - o), inv * (ps.node.global_position - o)])
			if not p.built and n < 20:
				n += 1
				var hits := []
				for uid in b.structure.overlapping(p.piece, p.pos, p.rot):
					hits.append("%s@%s" % [b.structure.pieces[uid].piece, inv * (b.structure.pieces[uid].pos - o)])
				print("BRICK_STUCK %s %s at %s overlaps=%s rock='%s'" % [p.piece, p.family, inv * (p.pos - o), hits,
					Pieces.rock_problem(p.piece, p.pos, p.rot, auth.world.sdf_at)])
	check(not b.sites.has(box), "the rebuilding finished (%s)" % b.site_status(box))
	var dug := 0  # F993: rebuilt, the rock under every footing stone of the right tower is still there (20 and 60 cm
	var feet := 0  # under its middle; the curtain walls that meet the tower dig a little room at their own ends)
	for q in BlueprintLibrary.make("brickcrown_keep").pieces:
		var lp: Vector3 = q.pos
		if q.id.begins_with("foundation") and absf(lp.y - RuinBrickcrown.G - BlueprintLibrary.BRICK_LUMP) < 0.1 				and Vector2(lp.x - 16.732, lp.z - 2.0).length() < 3.6:
			feet += 1
			var mid: Vector3 = Pieces.box(q.id, lp, q.rot).get_center()
			for down in [0.2, 0.6]:
				if world.sdf_at(o + basis * Vector3(mid.x, lp.y - down, mid.z)) >= 0.0:
					dug += 1
	check(feet >= 10, "the right tower has its footing stones (%d)" % feet)
	check_eq(dug, 0, "after rebuilding, rock is still under every footing stone of the right tower")
	var known: Array = auth.world_state.get("blueprints", [])
	check(known.has("wooden_brickcrown") and known.has("brickcrown_keep"), "rebuilt in stone: you learn both blueprints")
	# The placement rule: every piece of the rebuilt keep stands on ground the world keeps clear.
	var outside := 0
	var ladders := 0
	for uid in b.structure.pieces:
		var q: Dictionary = b.structure.pieces[uid]
		if q.piece == "ladder":
			ladders += 1
		if (q.pos as Vector3).distance_to(o) < RuinBrickcrown.REACH + 2.0 and not world.maker.is_reserved(q.pos + Vector3.UP * 0.1):
			outside += 1
			if outside <= 3:
				check(false, "the rebuilt %s at %s is on kept-clear ground" % [q.piece, q.pos - o])
	check_eq(outside, 0, "every piece of the rebuilt keep stands on ground the world keeps clear")
	check_eq(ladders, 3, "the rebuilt keep has all 3 ladders back")
	world.get_parent().queue_free()
