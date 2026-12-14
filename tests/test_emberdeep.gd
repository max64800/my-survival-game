extends TestCase
## Emberdeep Forge, the tenth dungeon (owner, Nov 28, F982): sooty but solid Hearthbrick, three levels going DOWN (the
## forge halls, the cooling halls at -10 m, the deep furnace at -20 m), skeletons, Slag Throwers and Forge Guards, the
## Forge Foreman the boss with the Forge Key; the Coal Chute down, the Ember Lift out. Its map (DungeonMap.EMBERDEEP),
## its plan (tools/dungeons/make_emberdeep.py), its decisions (docs/design/zone1-dungeons/2026-11-28-emberdeep-decisions.md).

const ID := "emberdeep"
var _test_maker: CaveMaker


## The Dungeon 10 test world: one small cave with the forge behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_10)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _forge(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == ID:
			return d
	return {}


func test_the_dungeon_10_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _forge(m)
	check(not d.is_empty(), "it is Emberdeep Forge")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 60, "at least 60 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	check(floors.has(0.0) and floors.has(DungeonMap.COOL) and floors.has(DungeonMap.FURNACE),
		"three levels: 0, the cooling halls at %.0f m and the deep furnace at %.0f m" % [DungeonMap.COOL, DungeonMap.FURNACE])


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan(ID)
	check(not plan.is_empty(), "the forge plan loads")
	if plan.is_empty():
		return
	var d := _forge(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_emberdeep", "the recipe stand holds the forge scroll")
	check_eq(String(Items.info("scroll_emberdeep").get("teaches_recipe", "")), DungeonList.recipe_of("emberdeep_forge"),
		"the scroll teaches the forge recipe (the Bronze Mace)")


## Owner: "sooty but solid": brick mostly whole, cracked here and there (about 1 in 5), no fallen tops.
func test_sooty_but_solid_brick() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var walls := 0
	var worn := 0
	var collapsed := 0
	var brick := 0
	for p in plan.pieces:
		brick += 1 if String(p.mat) in ["clay_brick", "plank_root"] else 0
		if String(p.id) in ["wall", "wall_mossy", "wall_barred", "ruin_wall_worn", "ruin_wall_collapsed"]:
			walls += 1
			worn += 1 if String(p.id) == "ruin_wall_worn" else 0
			collapsed += 1 if String(p.id) == "ruin_wall_collapsed" else 0
	check(brick > plan.pieces.size() * 0.95, "brick: %d of %d" % [brick, plan.pieces.size()])
	check(worn > walls * 0.1 and worn < walls * 0.3, "worn here and there: %d of %d walls" % [worn, walls])
	check_eq(collapsed, 0, "no fallen wall tops")


## Skeletons, Slag Throwers and Forge Guards (no ghosts); one boss, the Forge Foreman.
func test_skeletons_slag_throwers_guards_and_one_boss() -> void:
	var bosses := []
	var throwers := 0
	var guards := 0
	for c in DungeonBuild.load_plan(ID).creatures:
		var info := Monsters.info(String(c.kind))
		check(not info.is_empty(), "%s is a monster the game knows" % c.kind)
		check(not info.get("ghost", false), "a %s is a skeleton, no ghost" % c.kind)
		throwers += 1 if String(c.kind) == "slag_thrower" else 0
		guards += 1 if String(c.kind) == "forge_guard" else 0
		if info.get("boss", false):
			bosses.append(c.kind)
	check_eq(bosses, ["forge_foreman"], "one boss: the Forge Foreman")
	check(throwers >= 3, "Slag Throwers (%d)" % throwers)
	check(guards >= 1, "Forge Guards (%d)" % guards)


func test_creatures_stand_in_their_rooms() -> void:
	var d := _forge(_test_world())
	for c in DungeonBuild.load_plan(ID).creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])


## Dec 8 play test (owner): packs of small skeletons by the hidden door (F1238), in the push-wall walk and at the
## crucibles (F1239), more after the pistons (F1241), in both anvil-ramp alcoves (F1248); and no dead end (F1246): the
## Collapsed Tunnel goes on to the Deep Stair's landing.
func test_dec8_packs_and_the_loop() -> void:
	var d := _forge(_test_world())
	var per := {}
	for c in DungeonBuild.load_plan(ID).creatures:
		var room := DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2])))
		per[room] = int(per.get(room, 0)) + 1
	for want in [["dorm", 8], ["bellows_walk", 6], ["bridge_end", 7], ["great_door", 5], ["ramp_alcove", 2], ["deep_alcove", 3]]:
		check(int(per.get(want[0], 0)) >= int(want[1]), "%s: %d creatures (want %d+)" % [want[0], int(per.get(want[0], 0)), want[1]])
	var ways := 0
	for p in DungeonBuild.load_plan(ID).pieces:
		if String(p.id) == "doorway" and absf(float(p.pos[0]) - 60.0) < 0.1 and absf(float(p.pos[1]) + 10.0) < 0.1 \
				and (absf(float(p.pos[2]) - 32.0) < 0.1 or absf(float(p.pos[2]) - 40.0) < 0.1):
			ways += 1
	check_eq(ways, 2, "the Rubble Way: doorways at both ends (tunnel and landing)")



## F1070 (owner Dec 2): a big skeleton didn't fit its room. Every big one (Forge Guards, the Foreman) stands in the
## open: 2.2 m of its own room's floor all round it (never jammed in a corner or against the furnace).
func test_big_skeletons_have_room() -> void:
	var d := _forge(_test_world())
	for c in DungeonBuild.load_plan(ID).creatures:
		if not String(c.kind) in ["forge_guard", "forge_foreman"]:
			continue
		var at := Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2])
		var room := DungeonMap.space_at(d, DungeonMap.to_world(d, at))
		for off in [Vector3(2.2, 0, 0), Vector3(-2.2, 0, 0), Vector3(0, 0, 2.2), Vector3(0, 0, -2.2)]:
			check_eq(DungeonMap.space_at(d, DungeonMap.to_world(d, at + off)), room, "the %s at %s has room toward %s" % [c.kind, c.pos, off])

func test_the_treasury_needs_the_forge_key() -> void:
	check_eq(DungeonKeys.keys_of("emberdeep_forge").map(func(k): return String(k)), ["key_forge"], "one key: the Forge Key")
	check_eq(String(Monsters.info("forge_foreman").get("key", "")), "key_forge", "the Forge Foreman drops it")
	var doors: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.get("label", "")).contains("Forge Key"))
	check_eq(doors.size(), 1, "one locked door")
	if doors.size() == 1:
		check(absf(float(doors[0].pos[0]) - 60.0) < 0.1 and absf(float(doors[0].pos[2]) - 74.0) < 0.1,
			"between the Heart and the Forge Treasury (%s)" % [doors[0].pos])


## The Coal Chute: a shaft 10 m down from the Coal Store, onto a heap of coal at its bottom (no fall damage).
func test_the_coal_chute() -> void:
	var d := _forge(_test_world())
	check_eq(DungeonMap.space_floor(d, "coal_store").y - DungeonMap.space_floor(d, "coal_chute").y, 10.0, "the drop is 10 m")
	var heaps: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.get("label", "")).contains("soft landing"))
	check_eq(heaps.size(), 1, "one coal heap")
	if heaps.size() == 1:
		var under := DungeonMap.to_world(d, Vector3(heaps[0].pos[0], DungeonMap.COOL + 1.0, heaps[0].pos[2]))
		check_eq(DungeonMap.space_at(d, under), "coal_chute", "the heap lies at the chute bottom")


## The old traps the decisions reuse are all there.
func test_the_reused_traps() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var count := func(model: String) -> int: return props.filter(func(p): return String(p.model) == model).size()
	check_eq(count.call("dungeon/trap_bear_jaws.glb"), 2, "bear jaws in the Coal Store")
	check_eq(count.call("dungeon/trap_tripwire_wall.glb"), 1, "one dart wall (Collapsed Tunnel)")
	check_eq(count.call("dungeon/trap_dart_plate.glb"), 1, "one dart plate in front of it")
	check_eq(count.call("dungeon/floor_crumbling_brick.glb"), 1, "the Dorm loose stone (cracked brick like the floor round it, F1055)")
	check_eq(count.call("dungeon/wall_cracked.glb"), 1, "the cracked wall to the Hidden Smithy")
	check_eq(count.call("cave/boulder_round.glb"), 1, "the hidden boulder before the coal nook")
	check_eq(count.call("dungeon/trap_chest_spikes.glb"), 2, "the spike-hole chests: the Master Study and the tunnel (F1067)")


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


## The three flights (Back Stair, Deep Stair twice: 5 steps each, 2 wide) are slopes you walk, with room over them.
func test_walk_every_stair() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	await tree.physics_frame
	await tree.physics_frame
	var stairs: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan(ID)).get("build/stairs__clay_brick.glb", [])
	check_eq(stairs.size(), 30, "three flights of 5 steps, 2 wide")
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


## A monster that saw you follows you up each flight (the Barrows' lesson: "they can't climb the stairs").
func _follows(kind: String, from: Vector3, room: String, to: Vector3) -> void:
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
	for i in 900:
		await tree.physics_frame
		var gap: Vector3 = r.player.global_position - m.global_position
		best = minf(best, Vector2(gap.x, gap.z).length())
		if best < 3.2:
			break
	check(best < 3.2, "a %s from %s reaches you at %s (closest %.1f m)" % [kind, room, to, best])
	r.root.free()


func test_a_skeleton_follows_you_down_the_deep_stair() -> void:
	await _follows("lost_miner", Vector3(46.0, 0.0, 28.0), "bridge_end", Vector3(60.0, DungeonMap.COOL + 0.3, 28.0))


func test_a_skeleton_follows_you_up_the_back_stair() -> void:
	await _follows("lost_miner", Vector3(10.0, DungeonMap.COOL, 58.5), "back_foot", Vector3(10.0, 0.3, 42.0))


## The Ember Lift: it waits at the shaft bottom until a dwarf comes there (F1096), then goes round by itself: 20 m up
## to the room behind the barred gate (its lever there), a wait, back down, a wait, and on.
func test_the_ember_lift() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(db.lifts.size(), 1, "one lift")
	if db.lifts.is_empty():
		r.root.free()
		return
	var lift: Dictionary = db.lifts[0]
	var now := Time.get_unix_time_from_system()
	db._move_lift(lift, now, r.auth)
	var bottom := DungeonMap.to_world(d, Vector3(44.0, DungeonMap.FURNACE, 76.0))
	check((lift.body as Node3D).global_position.distance_to(bottom) < 0.05, "it waits at the bottom")
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, bottom + Vector3.UP * 0.1), "it is solid (you stand on it)")
	# F1096 (owner, Dec 2): once a dwarf comes to the shaft's bottom (past the boss) it goes round by itself.
	r.player.global_position = bottom + Vector3(20.0, 0.3, 0.0)
	db._host_lift(lift, r.auth, 0.1)
	check(not bool(db.lift_state(lift).get("loop", false)), "nobody near: it waits at the bottom")
	r.player.global_position = bottom + Vector3(3.0, 0.3, -0.5)
	db._host_lift(lift, r.auth, 0.1)
	var st := db.lift_state(lift)
	check(bool(st.get("loop", false)), "a dwarf at the bottom: it starts going round")
	var w := DungeonBuild.LIFT_WAIT
	var lt := DungeonBuild.LIFT_TIME
	var t0 := float(st.at)
	check_eq(DungeonBuild.lift_up(st, t0 + w * 0.5), 0.0, "first it waits at the bottom (to get on)")
	check(DungeonBuild.lift_up(st, t0 + w + lt * 0.5) > 0.3, "then it rises")
	check_eq(DungeonBuild.lift_up(st, t0 + w * 1.5 + lt), 1.0, "it waits at the top")
	check(DungeonBuild.lift_up(st, t0 + w * 2.0 + lt * 1.5) < 0.7, "then it sinks")
	check_eq(DungeonBuild.lift_up(st, t0 + w * 2.5 + lt * 2.0), 0.0, "and goes round again")
	r.player.global_position = bottom + Vector3(20.0, 0.3, 0.0)
	db._host_lift(lift, r.auth, 0.1)
	check(bool(db.lift_state(lift).get("loop", false)), "it keeps going round after you leave")
	st["at"] = Time.get_unix_time_from_system() - w * 1.5 - lt  # (as if it reached the top a moment ago)
	await tree.physics_frame
	await tree.physics_frame
	var top := DungeonMap.to_world(d, Vector3(44.0, 0.0, 76.0))
	check((lift.body as Node3D).global_position.distance_to(top) < 0.05, "it stops level with the lift room (20 m up)")
	check_eq(DungeonMap.space_at(d, top + Vector3.UP * 1.0), "lift_top", "the lift room behind the gate")
	var props: Array = DungeonBuild.load_plan(ID).props
	var gates: Array = props.filter(func(p): return String(p.model) == "dungeon/gate_iron.glb")
	var levers: Array = props.filter(func(p): return String(p.model) == "dungeon/lever_iron.glb" and not p.has("opens_door"))
	check_eq(gates.size(), 1, "one barred gate")
	check_eq(levers.size(), 1, "one gate lever (the Study's secret lever is the other)")
	if levers.size() == 1:
		var at := DungeonMap.to_world(d, Vector3(levers[0].pos[0], 1.0, levers[0].pos[2]))
		check_eq(DungeonMap.space_at(d, at), "lift_top", "the lever is in the lift room")
	r.root.free()


## Only the Crucible Pit and the Quench channel kill; the bridge and the plank crossing have floors.
func test_only_the_pit_and_the_channel_kill() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(d.map.deadly, ["crucible_pit", "quench_channel"], "the pit and the channel are the deadly places")
	for safe in ["ember_gate", "ash_hall", "coal_store", "crucible_bridge", "slag_trough", "quench_hall", "coal_cellar",
			"slag_pits", "heart_of_emberdeep", "forge_treasury", "lift_shaft"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "crucible_pit") + Vector3.UP * 0.3), "crucible_pit", "the pit bottom kills")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "quench_channel") + Vector3.UP * 0.3), "quench_channel", "the channel kills")
	for y in [DungeonMap.COOL - 0.1, DungeonMap.COOL, DungeonMap.COOL + 0.1]:  # (Dec 4: Cinderhold's moulds had a skin of rock here)
		check(DungeonMap.sdf(d, DungeonMap.to_world(d, Vector3(22.0, y, 50.0))) > 0.25,
			"no skin of rock where the channel meets the hall (y %.1f)" % y)
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, DungeonMap.to_world(d, Vector3(37.0, 0.05, 28.0))), "the bridge has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(37.0, -0.5, 23.0))), "no floor beside the bridge (the pit)")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(21.0, DungeonMap.COOL + 0.05, 49.0))), "no plank across until you shoot it down")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(21.0, DungeonMap.COOL - 0.5, 45.0))), "the channel is open beside it")
	r.root.free()


# ---------------------------------------------------------------- step 2: the forge traps (F982)

func _all(db: DungeonBuild, model: String) -> Array:
	return db.things.keys().filter(func(id): return String(db.things[id].model) == "dungeon/" + model + ".glb")


## The forge traps are all in the plan, each in its own room.
func test_the_forge_traps_are_placed() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	for want in [["trap_roll_anvil", 1, "ingot_ramp"], ["trap_swing_crucible", 4, "crucible_bridge"],
			["trap_swing_anvil", 3, "hammer_row"], ["trap_tipping_brazier_low", 3, "soot_corridor"],
			["trap_tipping_brazier", 2, "furnace_gallery"], ["trap_plank_drop", 1, "quench_hall"],
			["trap_push_wall_brick", 5, "bellows_walk"]]:
		var ids := _all(db, want[0])
		check_eq(ids.size(), want[1], "%d %s" % [want[1], want[0]])
		for id in ids:
			var o: Vector3 = (db.things[id].xform as Transform3D).origin
			var inward := Vector3(1, 0, 0) * 0.6 if want[0] == "trap_push_wall_brick" else Vector3.ZERO
			check_eq(DungeonMap.space_at(d, o + inward + Vector3.UP * 0.5), want[2], "a %s in the %s" % [want[0], want[2]])
	for id in _all(db, "trap_push_wall_brick"):
		check_eq(String(db.things[id].kind), "push", "the Bellows Walk's push walls shove")
		check(absf(MineTraps.push_wait(db.things[id]) - 0.45) < 0.01, "pistons click 0.45 s first: you can run past (F1240)")
	for z in [48.6, 51.0, 53.4, 56.0, 57.4]:  # (F1056: the walk is one square wide, its push walls fire wherever you walk)
		var walk := DungeonMap.to_world(d, Vector3(3.6, 0.25, z))
		var fires := _all(db, "trap_push_wall_brick").filter(func(id):
			var q := (db.things[id].xform as Transform3D).affine_inverse() * walk
			return absf(q.x) < float(db.things[id].prop.get("zone", 0.8)) and q.z > 0.0 and q.z < MineTraps.PUSH_ZONE.y)
		check(fires.size() >= 1, "walking by the slag at z %.1f sets one off" % z)
	for id in _all(db, "trap_tipping_brazier_low"):
		check_eq(String(db.things[id].kind), "brazier", "the Soot Corridor's low braziers tip")
	var props: Array = DungeonBuild.load_plan(ID).props
	var count := func(model: String) -> int: return props.filter(func(p): return String(p.model) == model).size()
	check_eq(count.call("dungeon/slag_bed.glb"), 5, "hot slag all along the trough")
	check_eq(count.call("dungeon/ember_anvil_ruts.glb"), 0, "no wheel ruts down the ramp (F1247)")
	for p in props.filter(func(p): return String(p.model) == "dungeon/trap_spikes.glb"):  # (F1069: stakes in the channel)
		check_eq(DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(p.pos[0], p.pos[1] + 0.5, p.pos[2]))), "quench_channel", "spikes only in the quench channel")
	check(count.call("dungeon/molten_pool.glb") >= 20, "glowing metal in the pit and the channel")
	for m in ["slag_bed", "molten_pool", "ember_anvil_ruts"]:
		check("dungeon/%s.glb" % m in DungeonBuild.NO_BODY, "%s has no body" % m)
	r.root.free()


## A swinging thing hits whoever stands where it swings; a bolt in its chain drops it for good.
func _swing_hits_and_drops(model: String) -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var ids := _all(db, model)
	check(ids.size() >= 1, "a %s" % model)
	if ids.is_empty():
		r.root.free()
		return
	if ids.size() >= 2:
		check(float(db.things[ids[0]].phase) != float(db.things[ids[1]].phase), "they swing out of step")
	var id: int = ids[0]
	var th: Dictionary = db.things[id]
	var mid := db.mine.ball_at(th, 0.0)
	check(db.mine.swing_touches(th, 0.0, mid), "hanging straight down it fills its own middle")
	check(not db.mine.swing_touches(th, float(th.sw.max), mid), "swung out, the middle is clear (time your run)")
	var ball := db.mine.ball_at(th, MineTraps.swing_angle_of(th, Time.get_unix_time_from_system()))
	(r.player as Node3D).global_position = ball + Vector3.DOWN * 0.9
	var hp0: float = ps.vitals.health
	db.mine.step(0.0)
	check(ps.vitals.health < hp0, "standing where it swings: it hits you (%.0f)" % (hp0 - ps.vitals.health))
	db.request_hit(1, id, true)
	check(db.is_broken(id), "a bolt in its chain drops it")
	ps.vitals.health = hp0
	db.mine._swing_hit.clear()
	db.mine.step(0.5)
	check_eq(ps.vitals.health, hp0, "fallen, it hurts nobody")
	r.root.free()


func test_the_hammer_row_anvils() -> void:
	_swing_hits_and_drops("trap_swing_anvil")
	var r := _rig()
	var db: DungeonBuild = r.db
	for id in _all(db, "trap_swing_anvil"):
		var th: Dictionary = db.things[id]
		var up := DungeonMap.to_local(r.d, db.mine.ball_at(th, 0.0)).y - DungeonMap.COOL
		check(up > 0.7 and up < 1.7, "an anvil swings chest high (%.2f)" % up)
		for side in [-1.0, 1.0]:
			var out := db.mine.ball_at(th, side * float(th.sw.max))
			check_eq(DungeonMap.space_at(r.d, out), "hammer_row", "swung out it stays in the row (%s)" % DungeonMap.to_local(r.d, out))
	r.root.free()


## The crucible swings across the bridge and out over the pit on both sides.
func test_the_crucible_sweeps_the_bridge() -> void:
	_swing_hits_and_drops("trap_swing_crucible")
	var r := _rig()
	var db: DungeonBuild = r.db
	var th: Dictionary = db.things[_all(db, "trap_swing_crucible")[0]]
	var on_bridge := DungeonMap.to_world(r.d, Vector3(DungeonMap.to_local(r.d, th.centre).x, 0.25 + 0.9, 28.0))  # (under this crucible)
	check(db.mine.swing_touches(th, 0.0, on_bridge), "it sweeps a dwarf on the bridge")
	for side in [-1.0, 1.0]:
		var out := DungeonMap.to_local(r.d, db.mine.ball_at(th, side * float(th.sw.max)))
		check(out.z < 26.2 or out.z > 29.8, "swung out it hangs over the pit (z %.1f)" % out.z)
	r.root.free()


## Step onto the Ingot Ramp: the anvil rolls west down it and flattens you; in the alcove it rolls past.
func test_the_anvil_rolls_down_the_ramp() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id: int = _all(db, "trap_roll_anvil")[0]
	check_eq(MineTraps.kind_of(db.things[id]), "cart", "it rolls like a cart")
	var F := 0.25
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(d, Vector3(22.0, F, 32.0)), 0.1)
	check(not db.is_broken(id), "in the alcove: it stays")
	var hp0: float = r.ps.vitals.health
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(21.0, F, 28.0))
	db.mine.host_check(r.auth, 1, (r.player as Node3D).global_position, 0.1)
	check(db.is_broken(id), "on the ramp: it comes")
	for i in 60:
		db.mine.step(0.1)
	check(r.ps.vitals.health < hp0, "it flattens you on the ramp (%.0f -> %.0f)" % [hp0, r.ps.vitals.health])
	var q := DungeonMap.to_local(d, db.things[id].pos)
	check(absf(q.x - 2.0) < 0.2 and absf(q.z - 28.0) < 0.2, "it rolls on to the Hall of Anvils' far wall (%s)" % q)
	r.root.free()


func test_the_alcove_is_safe_from_the_anvil() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var F := 0.25
	var hp0: float = r.ps.vitals.health
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(d, Vector3(21.0, F, 28.0)), 0.1)
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(22.0, F, 31.5))  # ducked into the alcove
	for i in 60:
		db.mine.step(0.1)
	check_eq(r.ps.vitals.health, hp0, "in the alcove it rolls past you")
	r.root.free()


## Walk under a low brazier: it creaks, then tips its coals into the corridor; standing in them burns.
func test_the_low_braziers_tip() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var id: int = _all(db, "trap_tipping_brazier_low")[0]
	var th: Dictionary = db.things[id]
	var under: Vector3 = (th.xform as Transform3D).origin
	var far := under + Vector3(5, 0, 5)
	db.mine.host_check(r.auth, 1, far, 0.1)
	check(float(th.tip_at) < 0.0, "far off: it stays still")
	db.mine.host_check(r.auth, 1, under, 0.1)
	check(float(th.tip_at) >= 0.0 and not db.is_broken(id), "under it: it creaks first (the warning)")
	db.mine.step(MineTraps.BRAZIER_WAIT + 0.05)
	db.mine.host_check(r.auth, 1, far, 0.1)
	check(db.is_broken(id), "then it tips")
	var spill := db.mine.brazier_spill(th)
	check_eq(DungeonMap.space_at(r.d, spill + Vector3.UP * 0.5), "soot_corridor", "the coals land in the corridor")
	var hp0: float = ps.vitals.health
	db.mine.step(0.6)
	db.mine.host_check(r.auth, 1, spill, 0.1)
	check(ps.vitals.health < hp0, "standing in the coals burns (%.0f)" % (hp0 - ps.vitals.health))
	ps.vitals.health = hp0
	db.mine.step(60.0)  # (F1054: they stay hot while you are in the dungeon, and lie wide)
	db.mine.host_check(r.auth, 1, spill + Vector3(MineTraps.BRAZIER_SPILL_R * 1.3, 0, 0), 0.1)
	check(ps.vitals.health < hp0, "a minute later, at the wide edge, they still burn")
	r.root.free()


## The plank stands on the west bank of the molten channel; a bolt in its chain drops it across as the bridge.
func test_the_drop_plank_becomes_the_bridge() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id: int = _all(db, "trap_plank_drop")[0]
	var over := DungeonMap.to_world(d, Vector3(21.5, DungeonMap.COOL + 0.05, 49.0))
	await tree.physics_frame
	await tree.physics_frame
	check(not _blocked(db, over), "standing up: no way across yet")
	(r.player as Node3D).global_position = (db.things[id].centre as Vector3) + Vector3(-1.5, -1.0, 0)
	db.request_hit(1, id, false)
	check(db.is_broken(id), "a hit knocks it over too (F1069)")
	await tree.create_timer(MineTraps.PLANK_FALL + 0.2).timeout  # (the fall takes 0.8 s)
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, over), "fallen, it is the bridge over the channel")
	r.root.free()


## The Bellows Walk's trough: the hot slag burns (12, every 2 s), never kills; the walk beside it is safe.
func test_the_slag_trough_burns() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var ps: GameAuthority.PlayerState = r.ps
	var inside := DungeonMap.to_world(d, Vector3(5.0, -1.0 + 0.25, 53.0))
	check_eq(DungeonBuild.biting_space(d, inside), "slag_trough", "the trough floor burns")
	check_eq(DungeonBuild.biting_space(d, DungeonMap.to_world(d, Vector3(3.0, 0.25, 53.0))), "", "the walk beside it does not")
	check_eq(DungeonBuild.deadly_space(d, inside), "", "it never kills")
	var hp0: float = ps.vitals.health
	db._check_bites(r.auth, 1, inside)
	check_eq(ps.vitals.health, hp0 - 25.0, "a burn: 25 (F1056: much more)")
	db._check_bites(r.auth, 1, inside)
	check_eq(ps.vitals.health, hp0 - 25.0, "not again straight away")
	r.root.free()


## Step 2b: the Master's Study's round door has no handle; a sooty lever hidden in the Slag Pits' corner opens it
## (and the exit gate's lever still only opens the gate).
## F1254 (owner, Dec 8: "just no door at all"): the Master's Study is open: no door, no secret lever.
func test_the_study_has_no_door() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(db.things.keys().filter(func(id): return db.is_secret_lever(id)).size(), 0, "no secret lever")
	var study_doors: Array = db.things.keys().filter(func(id):
		var sp := DungeonMap.space_at(d, (db.things[id].xform as Transform3D).origin + Vector3.UP)
		return String(db.things[id].prop.get("role", "")) == "door" and sp in ["study_door", "masters_study"])
	check_eq(study_doors.size(), 0, "no door into the Study")
	r.root.free()


## Step 2b: the Slag Thrower throws hot slag from afar (not only a close fighter): a lump that burns, a shield stops it.
func test_the_slag_thrower_lobs_slag() -> void:
	var st: Dictionary = Monsters.LIST["slag_thrower"]
	check_eq(String(st.get("bolt_look", "")), "slag", "it throws slag, not runes")
	var lob := {}
	for a: Dictionary in st.attacks:
		if a.has("bolt"):
			lob = a
	check(not lob.is_empty(), "it has a throw")
	if lob.is_empty():
		return
	check(float(lob.get("min_reach", 0.0)) >= 4.0, "it throws only from afar")
	check(float(lob.reach) >= 10.0, "from far away (%.0f m)" % float(lob.reach))
	check(bool(lob.get("shield_stops", false)), "a shield stops the lump")
	check(float((lob.get("buildup", {}) as Dictionary).get("burn", 0.0)) > 0.0, "a hit burns")
	check(st.attacks.size() >= 2, "it still swipes up close")


## F1250 (owner, Dec 8: "the slag they throw follows them when they walk"): the glowing lump in his tongs leaves them
## when he throws, and a new one is there for his next wind-up.
func test_the_lump_leaves_his_tongs() -> void:
	var m := Monster.new()
	m.setup(1, "slag_thrower", false, Vector3.ZERO)
	tree.root.add_child(m)
	var lumps: Array = (m.model.get_meta("glow_mats", []) as Array).filter(func(g: StandardMaterial3D) -> bool: return String(g.resource_name).begins_with("glow_slag"))
	check(not lumps.is_empty(), "his tongs hold a glowing lump")
	check(m.tong_lump(false), "it can leave the tongs")
	for g: StandardMaterial3D in lumps:
		check(g.albedo_color.a == 0.0 and g.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED, "thrown: no lump in the tongs")
	m.tong_lump(true)
	for g: StandardMaterial3D in lumps:
		check(g.albedo_color.a == 1.0 and g.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED, "a new lump for the next throw")
	m.free()


## The lump flies in an arc (up, then down) and lands where the dwarf stood.
func test_a_slag_lump_arcs_onto_the_spot() -> void:
	for at: Vector3 in [Vector3(10, 0, 0), Vector3(4, -2, 5), Vector3(-6, 1.5, -8)]:
		var from := Vector3(0, 1.4, 0)
		var v := MonsterManager.lob(from, at, 9.0)
		var level := at.y > from.y - 1.0  # (far below him it is simply thrown down onto you)
		if level:
			check(v.y > 0.0, "it is thrown upward first (%s)" % at)
		var p := from
		var top := from.y
		var best := INF
		var dt := 1.0 / 120.0
		for i in 600:
			v.y -= RuneBolt.SLAG_GRAVITY * dt
			p += v * dt
			top = maxf(top, p.y)
			best = minf(best, p.distance_to(at))
		if level:
			check(top > maxf(from.y, at.y) + 0.3, "it flies over in an arc (top %.2f)" % top)
		check(best < 0.2, "it lands where he stood (%s: %.2f m off)" % [at, best])


## Step 2b: the Forge Foreman's Molten Pour: he hauls the furnace chain, the Heart's floor floods and burns whoever
## stands on it; four raised brick blocks (1 m: jump up) keep you safe; outside the Heart it never reaches you.
func test_the_molten_pour() -> void:
	var fm: Dictionary = Monsters.LIST["forge_foreman"]
	var pour := {}
	for a: Dictionary in fm.attacks:
		if a.has("pour"):
			pour = a
	check(not pour.is_empty(), "the Foreman has the Molten Pour")
	if pour.is_empty():
		return
	check(float(pour.tell) >= 2.0, "a long wind-up you can see (%.1f s)" % float(pour.tell))
	check(float(pour.get("daze_after", 0.0)) == 0.0, "no lying down after it: he keeps chasing you (F1066)")
	var loot := (fm.drops as Array).map(func(dr): return dr[0])
	check("copper_ingot" in loot and "coal" in loot, "his stone body gives copper bars and coal (F1074)")
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	await tree.physics_frame
	await tree.physics_frame
	var chains: Array = db.things.keys().filter(func(id): return db.things[id].kind == "pour_chain")
	check_eq(chains.size(), 1, "one pour chain")
	var m := Monster.new()
	m.dungeon = d
	var info: Dictionary = r.auth.monsters.pour_info(m)
	m.free()
	check_eq(String(info.get("room", "")), "heart_of_emberdeep", "the chain hangs in the Heart")
	if chains.size() != 1 or String(info.get("room", "")) != "heart_of_emberdeep":
		r.root.free()
		return
	var heart: Array = []
	for sp in d.map.spaces:
		if String(sp[0]) == "heart_of_emberdeep":
			heart = sp
	var floor_y := float(heart[5]) + 0.25
	var on_floor := DungeonMap.to_world(d, Vector3(68.0, floor_y, 64.0))
	check(MonsterManager.pour_catches(d, "heart_of_emberdeep", on_floor), "the floor floods")
	check(not MonsterManager.pour_catches(d, "slag_pits", on_floor), "only the Heart's floor")
	check(not MonsterManager.pour_catches(d, "heart_of_emberdeep", DungeonMap.to_world(d, Vector3(50.0, floor_y, 64.0))), "not outside the Heart")
	var space := db.get_world_3d().direct_space_state
	for xz: Vector2 in [Vector2(64, 66.5), Vector2(72, 66.5), Vector2(64, 73.5), Vector2(72, 73.5)]:
		var above := DungeonMap.to_world(d, Vector3(xz.x, floor_y + 2.5, xz.y))
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(above, above + Vector3.DOWN * 4.0, World.TERRAIN_LAYER))
		var top: float = (hit.position as Vector3).y if not hit.is_empty() else -INF
		var want := DungeonMap.to_world(d, Vector3(xz.x, floor_y + 1.0, xz.y)).y
		check(absf(top - want) < 0.15, "a block at %s is 1 m high (top %.2f, want %.2f)" % [xz, top, want])
		check(not MonsterManager.pour_catches(d, "heart_of_emberdeep", Vector3(above.x, top, above.z)), "safe on the block at %s" % xz)
	(r.player as Node3D).global_position = on_floor
	var hp: float = r.ps.vitals.health
	var burnt: Array = r.auth.monsters.pour_burn_once(d, "heart_of_emberdeep", float(pour.damage), pour.get("buildup", {}))
	check_eq(burnt, [1], "it burns the dwarf on the floor")
	check(r.ps.vitals.health < hp, "he loses health")
	r.root.free()


## F1252 (owner, Dec 8: "the Foreman can't reach you on the raised blocks"): each block is a popping spike floor; it stays
## down from his pour's wind-up until the metal has gone, then waits for a fresh round (with its warning rattle).
func test_the_spike_blocks() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	await tree.physics_frame
	var ids: Array = db.things.keys().filter(func(id): return db.things[id].kind == "spike_pop" \
		and String(db.things[id].prop.get("pour_room", "")) == "heart_of_emberdeep")
	check_eq(ids.size(), 4, "a spike floor on each of the four blocks")
	var spots := ids.map(func(id): return Vector2(db.things[id].prop.pos[0], db.things[id].prop.pos[2]))
	for xz in [Vector2(64, 66.5), Vector2(72, 66.5), Vector2(64, 73.5), Vector2(72, 73.5)]:
		check(xz in spots, "spikes on the block at %s" % xz)
	if ids.is_empty():
		r.root.free()
		return
	var id: int = ids[0]
	var th: Dictionary = db.things[id]
	var mm: MonsterManager = r.auth.monsters
	var start := 3000.0 + float(th.prop.get("phase", 0.0))  # (the start of a round)
	db.mine._pop_spikes(id, th, start + 0.8, r.auth)
	check_eq(float(th.out), 1.0, "no lava: they slam up")
	mm._pour_hold["heart_of_emberdeep"] = Time.get_ticks_msec() / 1000.0 + 60.0
	db.mine._pop_spikes(id, th, start + 3.0 + 0.8, r.auth)
	check_eq(float(th.out), 0.0, "while the pour comes and flows they stay down")
	mm._pour_hold["heart_of_emberdeep"] = 0.0
	db.mine._pop_spikes(id, th, start + 3.0 + 0.85, r.auth)
	check_eq(float(th.out), 0.0, "the lava gone: not straight up mid-round")
	db.mine._pop_spikes(id, th, start + 6.0 + 0.3, r.auth)
	check(float(th.out) > 0.1 and float(th.out) < 0.3, "the next round starts with the rattle")
	r.root.free()


## Step 4, the forge look: cold hearths, each with its copper hood sitting on it (both backs to the wall), anvils down the Hall of Anvils, and the
## rest of the Emberdeep decor set spread through the rooms (decor.check already keeps them off the paths).
static func _hood_sits_on_hearth(hood: Dictionary, hearth: Dictionary) -> bool:
	if absf(float(hood.pos[1]) - float(hearth.pos[1]) - 0.88) >= 0.01 or not is_equal_approx(float(hood.yaw), float(hearth.yaw)):
		return false
	var at := Vector2(hood.pos[0], hood.pos[2]) - Vector2(hearth.pos[0], hearth.pos[2])
	if not hood.has("foot") or not hearth.has("foot"):
		return at.length() < 0.01  # the hand-placed great furnace has no catalogue footprint
	# F1339 seats the hood at the wall. Its back can overhang the hearth while the front is supported.
	var hood_size := Vector2(hood.foot[0], hood.foot[1])
	var hearth_size := Vector2(hearth.foot[0], hearth.foot[1])
	var hood_rect := Rect2(at.rotated(deg_to_rad(float(hearth.yaw))) - hood_size * 0.5, hood_size)
	var hearth_rect := Rect2(-hearth_size * 0.5, hearth_size)
	return hood_rect.intersection(hearth_rect).get_area() > hood_rect.get_area() * 0.5


func test_the_forge_look() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var of := func(name: String) -> Array: return props.filter(func(p): return String(p.model) == "decor/%s.glb" % name)
	var hearths: Array = of.call("ef_forge_hearth")
	var hoods: Array = of.call("ef_chimney_hood")
	check_eq(hearths.size(), 6, "six cold hearths (Hall of Anvils 2, Smithy, Furnace Gallery 2, the great furnace)")
	check_eq(hoods.size(), hearths.size(), "a hood for every hearth")
	for h in hearths:
		var on_top := hoods.filter(func(o: Dictionary) -> bool: return _hood_sits_on_hearth(o, h))
		check_eq(on_top.size(), 1, "the hood sits on the hearth at %s" % [h.pos])
	check_eq(of.call("ef_blade_on_anvil").size(), 4, "four anvils with dropped blades")
	var kinds := {}
	for p in props:
		if String(p.model).begins_with("decor/ef_"):
			kinds[p.model] = true
	check(kinds.size() >= 25, "most of the Emberdeep set is used (%d kinds)" % kinds.size())
