extends TestCase
## The Quiet Barrows, the sixth dungeon (owner, Nov 25, F906): Stonehold stone, three levels each older than the one
## above, ghosts and spiders, the Barrow Keeper (a rune ghost) the boss with the Barrow Key. Its map
## (DungeonMap.BARROWS), its plan (tools/dungeons/make_barrows.py), its decisions
## (docs/design/zone1-dungeons/2026-11-25-barrows-decisions.md).

var _test_maker: CaveMaker


## The Dungeon 6 test world: one small cave with the Quiet Barrows behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_6)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _barrows(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == "barrows":
			return d
	return {}


func test_the_dungeon_6_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _barrows(m)
	check(not d.is_empty(), "it is the Quiet Barrows")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 21, "at least 21 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	for f in [0.0, DungeonMap.OLDER, DungeonMap.OLDEST]:
		check(floors.has(f), "a level at %.0f m (owner: 3 levels)" % f)


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan("barrows")
	check(not plan.is_empty(), "the Barrows' plan loads")
	if plan.is_empty():
		return
	var d := _barrows(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_barrows", "the recipe stand holds the Barrows' scroll")
	check_eq(String(Items.info("scroll_barrows").get("teaches_recipe", "")), DungeonList.recipe_of("the_quiet_barrows"),
		"the scroll teaches the Barrows' recipe")
	var stone := 0
	for p in plan.pieces:
		stone += 1 if String(p.mat) == "cut_stone" else 0
	check(stone > plan.pieces.size() * 0.9, "Stonehold stone (owner): %d of %d" % [stone, plan.pieces.size()])
	var kinds := {}
	for c in plan.creatures:
		kinds[c.kind] = int(kinds.get(c.kind, 0)) + 1
		check(Monsters.info(String(c.kind)).get("ghost", false) or c.kind == "cave_spider",
			"%s is a ghost or a spider (owner: 'ghosts and spiders')" % c.kind)
	check(int(kinds.get("cave_spider", 0)) > 16, "lots of spiders (%d)" % int(kinds.get("cave_spider", 0)))
	check_eq(int(kinds.get("barrow_keeper", 0)), 1, "the Barrow Keeper is the boss")
	check(Monsters.info("barrow_keeper").get("boss", false), "(a boss)")


## Owner: "older each floor": the deeper the level, the more of its walls and ceilings fell in.
func test_each_level_is_older_than_the_one_above() -> void:
	var plan := DungeonBuild.load_plan("barrows")
	var ruined := [0, 0, 0]
	var total := [0, 0, 0]
	for p in plan.pieces:
		if not String(p.id) in ["wall", "ruin_wall_worn", "ruin_wall_collapsed"]:
			continue
		var y := float(p.pos[1])
		var lvl := 0 if y > -4.5 else 1 if y > -12.5 else 2
		total[lvl] += 1
		ruined[lvl] += 1 if "ruin" in String(p.id) else 0
	var share := [0.0, 0.0, 0.0]
	for i in 3:
		share[i] = float(ruined[i]) / maxf(1.0, float(total[i]))
	check(share[0] < share[1] and share[1] < share[2], "more broken walls each level down: %s" % [share])


func test_roots_on_level_2_and_no_blobs() -> void:
	# F906 step 4 (owner, Nov 25: "older each floor"): roots through the walls on level 2. Owner, Dec 1 (F1030 🔁): the earth
	# spills, the moss beds and the red brick rubble are blobs: none of them anywhere in the Barrows.
	var plan := DungeonBuild.load_plan("barrows")
	var n := {}
	for p in plan.props:
		var m := String(p.model).get_file().get_basename()
		check(not m in ["barrow_earth_spill", "barrow_moss_bed", "junk_rubble_brick"], "no %s (at %s)" % [m, p.pos])
		if m != "barrow_wall_roots":
			continue
		var y := float(p.pos[1])
		var key := "%s@%d" % [m, 1 if y > -4.5 else 2 if y > -12.5 else 3]
		n[key] = int(n.get(key, 0)) + 1
	check(int(n.get("barrow_wall_roots@2", 0)) >= 3 and n.size() == 1, "roots on level 2 only: %s" % [n])
	check(ResourceLoader.exists("res://assets/models/dungeon/barrow_wall_roots.glb"), "the roots model exists")


func test_creatures_stand_in_their_rooms() -> void:
	var d := _barrows(_test_world())
	for c in DungeonBuild.load_plan("barrows").creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])


## F1212 (owner, Dec 8: "a spider that was spawned above the dungeon and was yelling at me"): no creature starts on top of
## (or inside) a stone ceiling: it starts at least 0.5 m under any ceiling slab over its spot. Every dungeon (Dec 10: Hald had 4, Moss Gate 2).
func test_no_creature_starts_above_a_ceiling() -> void:
	for map_id in DungeonBuild.PLANS:
		var plan := DungeonBuild.load_plan(map_id)
		check(not plan.is_empty(), "%s's plan loads" % map_id)
		for c in plan.get("creatures", []):
			var y := float(c.pos[1])
			for p in plan.pieces:
				if not String(p.id).begins_with("floor") or absf(float(p.pos[0]) - float(c.pos[0])) > 1.0 or absf(float(p.pos[2]) - float(c.pos[2])) > 1.0:
					continue
				var py := float(p.pos[1])
				if py > float(c.get("floor", 0.0)) + 0.5:
					check(y < py - 0.5, "%s: a %s at %s starts under the ceiling at %.1f m" % [map_id, c.kind, c.pos, py])


## F1213 (owner, Dec 8: "one of the balls stopped moving, and it just hangs in the air in the middle"): a shot boulder
## lands on the floor and its loose chain flops over (it fell 0.2 m and its stiff chain stood straight up).
func test_a_shot_boulder_lands_and_its_chain_flops_over() -> void:
	var mt := MineTraps.new()
	for model in ["dungeon/trap_swing_boulder.glb", "dungeon/trap_swing_boulder_big.glb"]:
		var sw: Dictionary = MineTraps.SWINGS[model]
		var swing := Node3D.new()
		var th := {swing = swing, swing_rest = Transform3D.IDENTITY, sw = sw}
		var r := float(sw.ball.y) - 0.45  # its stone's radius (its bottom sits 0.45 m up at rest)
		mt._swing_pose(th, 0.0, float(sw.drop))
		check(absf((swing.transform * (sw.ball as Vector3)).y - r) < 0.02, "%s: dropped, it rests on the floor" % model)
		mt._flop_pose(th, 1.0)
		check(absf((swing.transform * (sw.ball as Vector3)).y - r) < 0.02, "%s: still on the floor after its chain flops" % model)
		var top := swing.transform * ((sw.pivot as Vector3) + Vector3.DOWN * 0.25)
		check(top.y < 0.3 and top.y > -0.3, "%s: the chain's loose end lies on the floor (%.2f m)" % [model, top.y])
		swing.free()
	mt.free()


func test_only_the_chasm_kills() -> void:
	var d := _barrows(_test_world())
	for safe in ["barrow_door", "first_ring", "second_ring", "shrine", "hall_of_bones", "kings_barrow", "kings_grave"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "chasm") + Vector3.UP * 0.3), "chasm", "the chasm kills")


func test_the_kings_grave_needs_the_keepers_key() -> void:
	check_eq(DungeonKeys.keys_of("the_quiet_barrows").map(func(k): return String(k)), ["key_barrow"], "one key: the Barrow Key")
	check_eq(String(Monsters.info("barrow_keeper").get("key", "")), "key_barrow", "the Barrow Keeper drops it")
	var doors: Array = DungeonBuild.load_plan("barrows").props.filter(func(p): return String(p.label).contains("Barrow Key"))
	check_eq(doors.size(), 1, "one locked door")
	if doors.size() == 1:
		check(absf(float(doors[0].pos[0]) - 30.0) < 0.1 and float(doors[0].pos[1]) < -15.0, "between the King's Barrow and his grave")


## The way out: a ladder up the Air Shaft from the King's Grave's level to the exit ledge (+6) over the Barrow Door.
func test_the_air_shaft_ladder_reaches_the_ledge() -> void:
	var plan := DungeonBuild.load_plan("barrows")
	var rungs: Array = plan.pieces.filter(func(p): return String(p.id) == "ladder")
	check(rungs.size() >= 11, "a ladder all the way (%d pieces)" % rungs.size())
	var lo := 99.0
	var hi := -99.0
	for p in rungs:
		lo = minf(lo, float(p.pos[1]))
		hi = maxf(hi, float(p.pos[1]))
	check(lo < DungeonMap.OLDEST + 0.5, "it starts on the shaft's floor (%.2f)" % lo)
	check(hi + 2.0 > 6.0 + 1.5, "it reaches past the ledge's floor, to step off (%.2f)" % (hi + 2.0))
	var floors: Array = plan.pieces.filter(func(p): return String(p.id) == "floor" and absf(float(p.pos[0]) - 31.0) < 0.1 and absf(float(p.pos[2]) - 59.0) < 0.1)
	for f in floors:
		## the ledge's own ceiling (+9) may cover the hole; nothing between the shaft's floor and the ledge
		check(float(f.pos[1]) < -11.0 or float(f.pos[1]) > 8.0, "nothing closes the hole (a slab at %.1f)" % float(f.pos[1]))


## The Placement rule: no spider or ghost waits on a stair or in a doorway, and the Keeper's fight is free of spiders.
func test_no_spiders_in_the_keepers_fight() -> void:
	for c in DungeonBuild.load_plan("barrows").creatures:
		if String(c.kind) != "cave_spider":
			continue
		var x := float(c.pos[0])
		var z := float(c.pos[2])
		check(not (x > 14.0 and x < 28.0 and z > 44.0 and z < 56.0 and float(c.floor) < -15.0), "no spider in the King's Barrow (%s)" % [c.pos])


func _rig() -> Dictionary:
	var m := _test_world()
	var root := Node3D.new()
	tree.root.add_child(root)
	var auth := GameAuthority.new()
	root.add_child(auth)
	auth.drops_root = Node3D.new()
	root.add_child(auth.drops_root)
	var player := Node3D.new()
	root.add_child(player)
	var ps := auth.add_player(1, player)
	var db := DungeonBuild.new()
	db.maker = m
	root.add_child(db)
	return {root = root, auth = auth, player = player, ps = ps, db = db, d = m.dungeons[0]}


func _blocked(db: DungeonBuild, at: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.35
	q.shape = ball
	q.transform = Transform3D(Basis(), at)
	q.collision_mask = World.TERRAIN_LAYER
	for hit in db.get_world_3d().direct_space_state.intersect_shape(q, 8):
		if (hit.collider as Node).is_ancestor_of(db) == false and db.is_ancestor_of(hit.collider as Node):
			return true
	return false


## Both flights are slopes you walk up, with room for a dwarf over them (the lesson of Hald's F847).
func test_walk_up_every_stair() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	await tree.physics_frame
	await tree.physics_frame
	var stairs: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan("barrows")).get("build/stairs__cut_stone.glb", [])
	check_eq(stairs.size(), 16, "two flights of 4 steps, 2 wide")
	var space := db.get_world_3d().direct_space_state
	for t: Transform3D in stairs:
		for f in [0.15, 0.5, 0.85]:
			var on := t * Vector3(0, 2.0 * f, 1.0 - 2.0 * f)
			var ray := PhysicsRayQueryParameters3D.create(on + Vector3.UP * 1.5, on + Vector3.DOWN * 1.0, World.TERRAIN_LAYER)
			var hit := space.intersect_ray(ray)
			var top: float = (hit.position as Vector3).y if not hit.is_empty() else -INF
			check(absf(top - on.y) < 0.3, "the stairs at %s: ground %.2f where its step is (%.2f)" % [t.origin, top, on.y])
			if f < 0.7:
				check(not _blocked(db, on + Vector3.UP * 1.0), "the stairs at %s: no invisible wall %d%% up" % [t.origin, f * 100])
	r.root.free()


## Owner, Nov 25 (1st play): "they can't climb the stairs". A ghost that saw you follows you up each flight.
func _ghost_follows(kind: String, from: Vector3, room: String, to: Vector3) -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	await tree.physics_frame
	r.player.global_position = DungeonMap.to_world(d, to)
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, kind, DungeonMap.to_world(d, from + Vector3.UP * 0.55), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	m.dungeon = d
	m.dungeon_room = room
	await tree.physics_frame
	m.alert(1)
	var best := INF
	var top_y := -INF
	for i in 900:
		await tree.physics_frame
		var gap: Vector3 = r.player.global_position - m.global_position
		best = minf(best, Vector2(gap.x, gap.z).length())
		top_y = maxf(top_y, m.global_position.y)
		if best < 3.2:
			break
	check(best < 3.2, "a %s from %s reaches you at %s (closest %.1f m, highest %.1f m)" % [kind, room, to, best, top_y - DungeonMap.to_world(d, Vector3.ZERO).y])
	r.root.free()


func test_a_ghost_follows_you_up_the_spiral_stair() -> void:
	await _ghost_follows("ghost_c", Vector3(58.0, DungeonMap.OLDER, 34.0), "second_ring", Vector3(40.0, 0.3, 36.0))


func test_a_ghost_follows_you_up_the_deep_stair() -> void:
	await _ghost_follows("ghost_a", Vector3(40.0, DungeonMap.OLDEST, 28.0), "hall_of_bones", Vector3(60.0, DungeonMap.OLDER + 0.3, 30.0))


func test_the_warden_follows_you_up_the_spiral_stair() -> void:
	await _ghost_follows("barrow_warden", Vector3(58.0, DungeonMap.OLDER, 34.0), "second_ring", Vector3(40.0, 0.3, 36.0))


## Owner, Nov 25 (1st play): the strips beside the Ash Bridge are a shallow trench of spikes you can see from the
## bridge (F908). (Dec 1, F1015: the last spear wall is gone, bear jaws took its place: see test_dec1_traps.)
func test_a_spike_trench_you_can_see() -> void:
	var plan := DungeonBuild.load_plan("barrows")
	check_eq(plan.props.filter(func(p): return String(p.model) == "dungeon/trap_spear_wall.glb").size(), 0, "no spear wall (F1015)")
	var d := _barrows(_test_world())
	var chasm: Array = d.map.spaces.filter(func(s): return s[0] == "chasm")[0]
	var depth := DungeonMap.OLDEST - float(chasm[5])
	check(depth >= 2.5 and depth <= 4.0, "a shallow trench (%.1f m)" % depth)
	var spikes: Array = plan.props.filter(func(p): return String(p.model) == "dungeon/trap_spikes.glb" and absf(float(p.pos[1]) - float(chasm[5])) < 0.1)
	check(spikes.size() >= 12, "spikes all along it (%d)" % spikes.size())
	# F912 (owner, Nov 26: "neither do we see it in the second stone dungeon"): the rock the game builds is open from
	# the bridge's floor right down to every spike (no thin sheet of rock over the trench).
	var m := _test_world()
	for p in spikes:
		var rock: String = load("res://tests/test_hald.gd").open_over_spikes(m, d, p.pos)
		check(rock == "", "the trench over the spikes at %s is open up to the bridge%s" % [p.pos, rock])


## F906 step 3: the rolling boulder waits in the dark hole over the Long Barrow's north end. The wrong stone sets it
## off, it drops out, rolls (turning) down the whole passage into the Barrow Door, and stays there.
func _boulder(db: DungeonBuild) -> int:
	for id in db.things:
		if db.things[id].kind == "cart" and String(db.things[id].model).ends_with("trap_roll_boulder.glb"):
			return id
	return -1


func _roll(db: DungeonBuild, secs: float) -> void:
	var t := 0.0
	while t < secs:
		db.mine.step(1.0 / 60.0)
		t += 1.0 / 60.0


func test_the_boulder_comes_when_you_step_on_the_wrong_stone() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var id := _boulder(db)
	check(id >= 0, "the rolling boulder is built as a rolling trap")
	if id < 0:
		r.root.free()
		return
	var th: Dictionary = db.things[id]
	var safe := DungeonMap.to_world(r.d, Vector3(40.0, 0.25, 45.0))  # under the hole, off the wrong stone
	db.mine.host_check(r.auth, 1, safe, 0.1)
	check(not db.is_broken(id), "walking under the hole doesn't set it off")
	var stone := DungeonMap.to_world(r.d, Vector3(40.0, 0.25, 51.2))
	(r.player as Node3D).global_position = DungeonMap.to_world(r.d, Vector3(40.0, 0.25, 53.0))  # ran on south, still in its line
	var hp0: float = ps.vitals.health
	db.mine.host_check(r.auth, 1, stone, 0.1)
	check(db.is_broken(id), "the wrong stone sets it off")
	var rest := (th.inst as Node3D).global_transform.basis
	_roll(db, 1.6)
	check((th.inst as Node3D).global_transform.basis.y.dot(rest.y) < 0.98, "it turns as it rolls")
	_roll(db, 4.0)
	check(ps.vitals.health < hp0 - 20.0, "it flattens a dwarf in the passage (%.0f)" % (hp0 - ps.vitals.health))
	var stop: Vector3 = th.path[th.path.size() - 1]
	check((th.pos as Vector3).distance_to(stop) < 0.05, "it ends in the Barrow Door")
	check_eq(DungeonMap.space_at(r.d, stop + Vector3.UP), "barrow_door", "its stop")
	r.root.free()


func test_the_alcoves_are_safe_from_the_boulder() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var id := _boulder(db)
	(r.player as Node3D).global_position = DungeonMap.to_world(r.d, Vector3(37.0, 0.25, 48.0))  # in the west alcove
	var hp0: float = ps.vitals.health
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(r.d, Vector3(39.0, 0.25, 51.2)), 0.1)
	_roll(db, 6.0)
	check_eq(ps.vitals.health, hp0, "the west alcove is safe")
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(r.d, Vector3(39.0, 0.25, 51.2)), 0.1)
	check(db.is_broken(id), "it stays spent")
	r.root.free()


## Its path keeps it clear of everything: the hole holds it, the passage (4 m) and its 6 m ceiling let it through, no
## junk lies in its line, and the soft heap stands under the exit ledge where you jump down.
func test_the_boulder_has_room_to_roll() -> void:
	var plan := DungeonBuild.load_plan("barrows")
	var b: Array = plan.props.filter(func(p): return String(p.model) == "dungeon/trap_roll_boulder.glb")
	check_eq(b.size(), 1, "one rolling boulder")
	var lb: Array = DungeonMap.BARROWS.spaces.filter(func(s): return s[0] == "long_barrow")[0]
	check(float(lb[6]) >= 6.0, "the Long Barrow is tall enough for the hole over its end")
	for q in b[0].path:
		check(float(q[0]) - 1.2 > float(lb[1]) - 0.05 and float(q[0]) + 1.2 < float(lb[3]) + 0.05, "the ball fits the passage at %s" % [q])
	var path: Array = b[0].path
	for p in plan.props:
		if String(p.role) != "junk":
			continue
		var x := float(p.pos[0])
		var z := float(p.pos[2])
		check(not (absf(x - 40.0) < 1.6 and z > 44.0 and z < float(path[path.size() - 1][2]) + 1.0 and absf(float(p.pos[1]) - 0.25) < 0.5),
			"no junk in the boulder's line (%s at %s)" % [p.model, p.pos])
	# (F998, owner Dec 1: "remove the brown blob with green spots": the soft heap is gone)
	check_eq(plan.props.filter(func(p): return String(p.model) == "dungeon/barrow_soft_heap.glb").size(), 0, "no soft heap")


## Owner, Dec 1 play test: bear jaws in the Spear Gate hallway (F1015), and the lower floor's wooden plate really
## shoots its dart wall (F1011).
func test_dec1_traps() -> void:
	var plan := DungeonBuild.load_plan("barrows")
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var jaws: Array = plan.props.filter(func(p): return String(p.model) == "dungeon/trap_bear_jaws.glb")
	var in_gate := 0
	for p in jaws:
		var q := DungeonMap.to_world(d, Vector3(float(p.pos[0]), float(p.pos[1]) + 0.5, float(p.pos[2])))
		in_gate += 1 if DungeonMap.space_at(d, q) == "spear_gate" else 0
	check(in_gate >= 3, "bear jaws in the Spear Gate hallway (%d)" % in_gate)
	var plate := -1
	for id in db.things:
		if db.things[id].kind == "plate" and DungeonMap.space_at(d, (db.things[id].xform as Transform3D).origin + Vector3.UP * 0.5) == "hall_of_bones":
			plate = id
	check(plate >= 0, "the Hall of Bones has a dart plate")
	if plate < 0:
		r.root.free()
		return
	var dart: int = db.mine._dart_of(plate)
	check(dart >= 0, "the plate has a dart wall to fire")
	var player: Node3D = r.player
	player.global_position = (db.things[plate].xform as Transform3D).origin + Vector3.UP * 0.05
	var hp0: float = r.ps.vitals.health
	db.mine.host_check(r.auth, 1, player.global_position, 0.1)
	check(r.ps.vitals.health < hp0, "stepping on it, the darts hit you (%.0f -> %.0f)" % [hp0, r.ps.vitals.health])
	r.root.free()


## Owner, Dec 1 (F1027): "the spiders left and right of the boulder don't come out". They wait in the Long Barrow's side
## alcoves (rooms of their own); walk by in the Long Barrow and each must notice you, come out and reach you.
func _notices_from_alcove(from: Vector3, room: String, to: Vector3) -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	await tree.physics_frame
	r.player.global_position = DungeonMap.to_world(d, to)
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "cave_spider", DungeonMap.to_world(d, from + Vector3.UP * 0.55), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	m.dungeon = d
	m.dungeon_room = room
	var best := INF
	for i in 600:
		await tree.physics_frame
		var gap: Vector3 = r.player.global_position - m.global_position
		best = minf(best, Vector2(gap.x, gap.z).length())
		if best < 2.0:
			break
	check(best < 2.0, "the spider in the %s comes out to you at %s (closest %.1f m, state %s)" % [room, to, best, Monster.State.keys()[m.state]])
	r.root.free()


func test_the_west_alcove_spider_comes_out() -> void:
	await _notices_from_alcove(Vector3(36.6, 0.0, 47.0), "alcove_w", Vector3(40.8, 0.3, 47.5))


func test_the_east_alcove_spider_comes_out() -> void:
	await _notices_from_alcove(Vector3(43.4, 0.0, 49.0), "alcove_e", Vector3(39.2, 0.3, 48.5))


## Owner, Dec 1 (F999, then F1028 🔁): "the boulder's sound stays a very long time after it finished rolling". The
## landing thuds are 3 s rumbles; slowed down they rang 6-8 s. A second after it lands, nothing loud of it still plays.
func test_the_boulder_is_quiet_soon_after_it_lands() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	await tree.physics_frame
	await tree.physics_frame
	var id := -1
	for k in db.things:
		if String(db.things[k].kind) == "cart" and float(db.things[k].get("roll", 0.0)) > 0.0:
			id = k
	check(id >= 0, "the Long Barrow's boulder is there")
	if id < 0:
		r.root.free()
		return
	db._break(id)
	var th: Dictionary = db.things[id]
	var t := 0.0
	while float(th.run_t) >= 0.0 and t < 10.0:
		await tree.physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	check(float(th.run_t) < 0.0, "it lands (after %.1f s)" % t)
	for i in Engine.physics_ticks_per_second * 1.2:
		await tree.physics_frame
	var loud := []
	for p in tree.root.get_children():
		if p is AudioStreamPlayer3D and (p as AudioStreamPlayer3D).playing and (p as AudioStreamPlayer3D).volume_db > -30.0:
			loud.append((p as AudioStreamPlayer3D).stream.resource_path.get_file())
	check(loud.is_empty(), "1.2 s after it lands, none of its sounds still play loud (%s)" % [loud])
	r.root.free()
