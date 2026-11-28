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
		if String(p.id) in ["wall", "ruin_wall_worn", "ruin_wall_collapsed"]:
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
	check_eq(count.call("dungeon/floor_loose_flagstone.glb"), 1, "the Dorm loose stone")
	check_eq(count.call("dungeon/wall_cracked.glb"), 1, "the cracked wall to the Hidden Smithy")
	check_eq(count.call("cave/boulder_round.glb"), 1, "the hidden boulder before the coal nook")
	check_eq(count.call("dungeon/trap_chest_spikes.glb"), 1, "the spike-hole chest in the Master Study")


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


## The Ember Lift: it waits at the shaft bottom; a dwarf standing on it for a second sends it up 20 m to the room
## behind the barred gate (its lever there); empty at the top for a while, it sinks back down for the others.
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
	r.player.global_position = bottom + Vector3(1.0, 0.3, -0.5)
	for i in 5:
		db._host_lift(lift, r.auth, 0.1)
	check(not bool(db.lift_state(lift).get("up", false)), "half a second on it: still waiting")
	for i in 6:
		db._host_lift(lift, r.auth, 0.1)
	var st := db.lift_state(lift)
	check(bool(st.get("up", false)), "a second on it: it goes up")
	st["at"] = Time.get_unix_time_from_system() - DungeonBuild.LIFT_TIME - 0.5  # (as if it rose a while ago)
	await tree.physics_frame
	await tree.physics_frame
	var top := DungeonMap.to_world(d, Vector3(44.0, 0.0, 76.0))
	check((lift.body as Node3D).global_position.distance_to(top) < 0.05, "it stops level with the lift room (20 m up)")
	check_eq(DungeonMap.space_at(d, top + Vector3.UP * 1.0), "lift_top", "the lift room behind the gate")
	var props: Array = DungeonBuild.load_plan(ID).props
	var gates: Array = props.filter(func(p): return String(p.model) == "dungeon/gate_iron.glb")
	var levers: Array = props.filter(func(p): return String(p.model) == "dungeon/lever_iron.glb")
	check_eq(gates.size(), 1, "one barred gate")
	check_eq(levers.size(), 1, "one lever")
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
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, DungeonMap.to_world(d, Vector3(37.0, 0.05, 28.0))), "the bridge has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(37.0, -0.5, 23.0))), "no floor beside the bridge (the pit)")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(21.0, DungeonMap.COOL + 0.05, 49.0))), "the plank bridge over the channel")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(21.0, DungeonMap.COOL - 0.5, 45.0))), "the channel is open beside it")
	r.root.free()

