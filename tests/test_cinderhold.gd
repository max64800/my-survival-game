extends TestCase
## Cinderhold Foundry, the twelfth dungeon and zone 1's grand finale (owner, Nov 30, F988): the Iron King's foundry on
## three levels (the docks at 0, the crucible level at +10 m across the chasm, the crown level at +20 m); its front
## door is SEALED (an empty socket; the dev switch opens it in the test world); the Crucible Captain holds the Foundry
## Key, the Watch Captain the Crown Key, and the throne door needs both; the treasury portcullis lifts when the King
## falls; the Ash Slide out. Its map (DungeonMap.CINDERHOLD), its plan (tools/dungeons/make_cinderhold.py), its
## decisions (docs/design/zone1-dungeons/2026-11-30-cinderhold-decisions.md). Step 1: rooms, doors, lift, slide.

const ID := "cinderhold"
const LIST := "cinderhold_foundry"
var _test_maker: CaveMaker


## The Dungeon 12 test world: one small cave with the foundry behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_12)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _foundry(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == ID:
			return d
	return {}


func test_the_dungeon_12_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _foundry(m)
	check(not d.is_empty(), "it is Cinderhold Foundry")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 60, "at least 60 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	check(floors.has(0.0) and floors.has(DungeonMap.CRUCIBLE) and floors.has(DungeonMap.CROWN),
		"three levels: 0, the crucible level at %.0f m and the crown level at %.0f m" % [DungeonMap.CRUCIBLE, DungeonMap.CROWN])


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan(ID)
	check(not plan.is_empty(), "the foundry plan loads")
	if plan.is_empty():
		return
	var d := _foundry(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_cinderhold", "the recipe stand holds the foundry's scroll")
	check_eq(String(Items.info("scroll_cinderhold").get("teaches_recipe", "")), DungeonList.recipe_of(LIST),
		"the scroll teaches the foundry's recipe (the two-handed Bronze Axe)")
	check_eq(DungeonList.recipe_of(LIST), "axe_2h_bronze", "the two-handed Bronze Axe")
	check_eq(DungeonBuild.list_id(d), LIST, "its list id")
	var at := DungeonMap.to_world(d, Vector3(plan.recipe_stand.pos[0], CROWN_UP, plan.recipe_stand.pos[2]))
	check_eq(DungeonMap.space_at(d, at), "foundry_treasury", "the recipe stand is in the treasury")


const CROWN_UP := 21.0  # (1 m over the crown level's floor)


## Brick, worn about 1 in 5 (the decor and the King's look are later steps).
func test_worn_brick() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var walls := 0
	var worn := 0
	var brick := 0
	for p in plan.pieces:
		brick += 1 if String(p.mat) in ["clay_brick", "plank_root"] else 0
		if String(p.id) in ["wall", "wall_mossy", "wall_barred", "ruin_wall_worn", "ruin_wall_collapsed"]:
			walls += 1
			worn += 1 if String(p.id) == "ruin_wall_worn" else 0
	check(brick > plan.pieces.size() * 0.95, "brick: %d of %d" % [brick, plan.pieces.size()])
	check(worn > walls * 0.1 and worn < walls * 0.3, "worn about 1 in 5: %d of %d walls" % [worn, walls])


## King's Guards and skeletons; two captains with the keys; one boss, the Iron King.
func test_the_guards_and_the_bosses() -> void:
	var bosses := []
	var kinds := {}
	for c in DungeonBuild.load_plan(ID).creatures:
		var info := Monsters.info(String(c.kind))
		check(not info.is_empty(), "%s is a monster the game knows" % c.kind)
		kinds[String(c.kind)] = int(kinds.get(String(c.kind), 0)) + 1
		if info.get("boss", false):
			bosses.append(c.kind)
	check_eq(bosses, ["iron_king"], "one boss: the Iron King")
	check_eq(int(kinds.get("kings_captain_1", 0)), 1, "one Crucible Captain")
	check_eq(int(kinds.get("kings_captain_2", 0)), 1, "one Watch Captain")
	check_eq(String(Monsters.info("kings_captain_1").get("key", "")), "key_foundry", "the Crucible Captain drops the Foundry Key")
	check_eq(String(Monsters.info("kings_captain_2").get("key", "")), "key_crown", "the Watch Captain drops the Crown Key")
	var guards := 0
	for k in kinds:
		guards += int(kinds[k]) if String(k).begins_with("kings_guard_") else 0
	check_eq(guards, 0, "no King's Guards left (F1305: the new enemies took their places)")
	for k in ["tunnel_rat", "lost_miner", "rune_caller", "slag_thrower", "soot_moth", "chain_warden", "forge_golem"]:
		check(int(kinds.get(k, 0)) >= 1, "%s are there (%d)" % [k, int(kinds.get(k, 0))])


func test_creatures_stand_in_their_rooms() -> void:
	var d := _foundry(_test_world())
	for c in DungeonBuild.load_plan(ID).creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])
	var where := {"kings_captain_1": "crucible_hall", "kings_captain_2": "captains_watch", "iron_king": "throne_hall"}
	for c in DungeonBuild.load_plan(ID).creatures:
		if where.has(String(c.kind)):
			var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
			check_eq(DungeonMap.space_at(d, at), where[String(c.kind)], "the %s in its own hall" % c.kind)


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


## The sealed front door: shut in a real world until its item sits in the socket; the dev switch opens it in the
## Dungeon 12 test world.
func test_the_sealed_front_door() -> void:
	check_eq(String(DungeonKeys.SEALS.get(LIST, "")), "kings_seal", "the seal waits for the King's Seal")
	var seals: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.get("opens", "")) == "seal")
	check_eq(seals.size(), 1, "one sealed door")
	if seals.size() != 1:
		return
	check(absf(float(seals[0].pos[0]) - 60.0) < 0.1 and absf(float(seals[0].pos[2]) - 104.0) < 0.1,
		"between the way in and the Cinder Gate (%s)" % [seals[0].pos])
	var r := _rig()
	var d: Dictionary = r.d
	var db: DungeonBuild = r.db
	var keys: DungeonKeys = r.auth.keys
	var seal := -1
	for id in db.things:
		if db.things[id].kind == "seal":
			seal = id
	check(seal != -1, "the seal is a thing you press E on")
	var at := DungeonMap.to_world(d, Vector3(seals[0].pos[0], 0.0, seals[0].pos[2]))
	keys.add_seal(LIST, at)
	r.player.global_position = at + Vector3(0, 0, 12.0)
	check_eq(keys.request_unseal(1, LIST, false), "Too far away.", "too far")
	r.player.global_position = at + Vector3(0, 0, 1.0)
	var shut := "A great sealed door. Its empty socket waits for something you don't have yet."
	check_eq(keys.request_unseal(1, LIST, false), shut, "no item: shut")
	check_eq(keys.request_unseal(1, LIST, true), shut, "not the test world: the switch does nothing")
	check(not keys.seal_open(LIST), "still sealed")
	if seal != -1:
		check(not db.is_seal_open(d), "the door is shut")
	# the Dungeon 12 test world: the dev switch
	var world := World.new()
	world.maker = _test_world()
	r.auth.world = world
	check_eq(keys.request_unseal(1, LIST, false), shut, "the switch off: still shut")
	check_eq(keys.request_unseal(1, LIST, true), "The seal grinds open (test world switch).", "the test world switch")
	check(keys.seal_open(LIST), "open")
	check_eq(keys.request_unseal(1, LIST), "It's open.", "and it stays open")
	r.auth.world = null
	world.free()
	r.root.free()
	# a real world: the item opens it, and is used up
	r = _rig()
	keys = r.auth.keys
	keys.add_seal(LIST, at)
	r.player.global_position = at + Vector3(0, 0, 1.0)
	r.ps.inventory.add("kings_seal", 1)
	check_eq(keys.request_unseal(1, LIST), "The seal grinds open.", "the item in the socket")
	check(keys.seal_open(LIST), "open for good")
	check_eq(r.ps.inventory.count_of("kings_seal"), 0, "the item stays in the socket")
	r.root.free()


## The throne door: each key opens only its own lock; it opens with both.
func test_one_key_opens_only_one_lock() -> void:
	check_eq(DungeonKeys.keys_of(LIST).map(func(k): return String(k)), ["key_foundry", "key_crown"], "two keys: Foundry and Crown")
	var doors: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.get("label", "")).contains("Two-lock door"))
	check_eq(doors.size(), 1, "one two-lock door")
	if doors.size() != 1:
		return
	check(absf(float(doors[0].pos[0]) - 84.0) < 0.1 and absf(float(doors[0].pos[2]) - 70.0) < 0.1,
		"at the throne hall's edge (%s)" % [doors[0].pos])
	var r := _rig()
	var d: Dictionary = r.d
	var keys: DungeonKeys = r.auth.keys
	var at := DungeonMap.to_world(d, Vector3(doors[0].pos[0], DungeonMap.CROWN, doors[0].pos[2]))
	keys.add_door(LIST, at)
	r.player.global_position = at + Vector3(0, 0, -1.0)
	r.ps.inventory.add("key_foundry", 1)
	check_eq(keys.request_unlock(1, LIST), "One lock clicks open. The other needs the Crown Key.", "the Foundry Key: one lock")
	check(not keys.is_open(LIST), "one key isn't enough")
	check_eq(keys.request_unlock(1, LIST), "Locked. It needs the Crown Key.", "the Foundry Key again opens nothing more")
	r.ps.inventory.add("key_crown", 1)
	check_eq(keys.request_unlock(1, LIST), "The door swings open.", "the Crown Key opens the other lock")
	check(keys.is_open(LIST), "both locks: open")
	r.root.free()


## The treasury's portcullis starts down and lifts for good when the Iron King falls; the Crucible Hall's ambush
## portcullis starts up.
func test_the_treasury_portcullis_lifts_when_the_king_falls() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var gate := -1
	var ambush := -1
	for id in db.things:
		var th: Dictionary = db.things[id]
		if th.kind == "portcullis":
			if bool(th.prop.get("starts_shut", false)):
				gate = id
			else:
				ambush = id
	check(gate != -1, "the treasury portcullis is there")
	check(ambush != -1, "the Crucible Hall ambush portcullis is there")
	if gate == -1:
		r.root.free()
		return
	check_eq(String(db.things[gate].prop.room), "throne_hall", "it belongs to the throne hall")
	if ambush != -1:
		check_eq(String(db.things[ambush].prop.room), "crucible_hall", "the ambush belongs to the Crucible Hall")
		check(not db.is_portcullis_shut(ambush), "the ambush portcullis starts up")
	check(db.is_portcullis_shut(gate), "it starts down")
	r.player.global_position = DungeonMap.to_world(d, Vector3(60.0, 0.3, 84.0))  # (nobody in the hall)
	db._check_portcullises(r.auth)
	check(db.is_portcullis_shut(gate), "nobody in the hall: it stays down")
	await tree.physics_frame
	await tree.physics_frame
	var th: Dictionary = db.things[gate]
	check(_blocked(db, (th.xform as Transform3D).origin + Vector3.UP * 1.0), "down: it blocks the way")
	db._on_dungeon_room(ID, "crucible_hall", true)
	check(db.is_portcullis_shut(gate), "another room won: still down")
	db._on_dungeon_room(ID, "throne_hall", true)
	check(not db.is_portcullis_shut(gate), "the King falls: it lifts")
	check(bool(r.auth.world_state.get("dungeon_lifted", {}).get(str(gate), false)), "remembered in the world (saved)")
	db._on_dungeon_room(ID, "throne_hall", false)
	db._check_portcullises(r.auth)
	check(not db.is_portcullis_shut(gate), "and it stays up")
	r.root.free()


## The old traps the decisions reuse are all there.
func test_the_reused_traps() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var count := func(model: String) -> int: return props.filter(func(p): return String(p.model) == model).size()
	check_eq(count.call("dungeon/trap_tipping_brazier.glb"), 4, "tipping braziers: Smelter Row and the Tapping Hall")
	check_eq(count.call("dungeon/trap_bear_jaws.glb"), 2, "bear jaws in the slag heap")
	check_eq(count.call("dungeon/floor_loose_flagstone.glb"), 1, "the weighmaster's loose stone")
	check_eq(count.call("dungeon/wall_cracked.glb"), 2, "the cracked walls (pattern vault, gantry alcove)")
	check_eq(count.call("cave/boulder_round.glb"), 1, "the hidden boulder before the slag nook")
	check_eq(count.call("dungeon/trap_chest_spikes_brick.glb"), 2, "the spike-hole chests (slag nook, coal bunker)")
	check_eq(props.filter(func(p): return String(p.model) == "dungeon/trap_chest_spikes_brick.glb" and p.get("on_open", false)).size(), 2,
		"F1291: they fire when the chest is opened")
	check_eq(count.call("dungeon/portcullis.glb"), 2, "the Crucible Hall ambush and the treasury portcullis")
	check_eq(count.call("dungeon/trap_spiked_flail.glb"), 3, "F1290: three spiked flails in the Bellows Hall")
	check_eq(count.call("decor/healing_fountain.glb"), 2, "two healing shrines")
	check_eq(DungeonBuild.load_plan(ID).chests.size(), 9, "nine chests")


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


## The Ash Stair (10 m up, 5 steps, 2 wide) and the Ash Slide (14 m down, 7 steps, 2 wide) are slopes you walk.
func test_walk_every_stair() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	await tree.physics_frame
	await tree.physics_frame
	var stairs: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan(ID)).get("build/stairs__clay_brick.glb", [])
	check_eq(stairs.size(), 24, "the Ash Stair (5 x 2, F1283: no folding half now) and the Ash Slide (7 x 2)")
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


## The slide's foot runs onto the exit ledge over the Cinder Gate (you jump down onto the soft heap).
func test_the_slide_comes_out_over_the_gate() -> void:
	var d := _foundry(_test_world())
	check_eq(DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(70.0, 7.0, 96.0))), "exit_ledge", "the exit ledge")
	check_eq(DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(66.0, 1.0, 96.0))), "cinder_gate", "the gate under it")
	var rags: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.model).begins_with("dungeon/junk_rags"))
	var soft := 0
	for p in rags:
		soft += 1 if Vector2(float(p.pos[0]), float(p.pos[2])).distance_to(Vector2(66, 96)) < 2.5 else 0
	check(soft >= 3, "the soft heap under the ledge (%d rags)" % soft)


## A Guard that saw you follows you up the Ash Stair.
func test_a_guard_follows_you_up_the_ash_stair() -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	for id in _all(r.db, "trap_slag_barrel"):   # (no slag drums now: they'd bowl it back down, F1283)
		r.db.things[id].prop.period = 1.0e12
	await tree.physics_frame
	await tree.physics_frame
	r.player.global_position = DungeonMap.to_world(d, Vector3(96.0, DungeonMap.CRUCIBLE + 0.3, 55.0))
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "lost_miner", DungeonMap.to_world(d, Vector3(96.0, 0.55, 69.0)), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	m.dungeon = d
	m.dungeon_room = "smelter_row"
	await tree.physics_frame
	m.alert(1)
	var best := INF
	for i in 900:
		await tree.physics_frame
		var gap: Vector3 = r.player.global_position - m.global_position
		best = minf(best, Vector2(gap.x, gap.z).length())
		if best < 3.2:
			break
	check(best < 3.2, "a skeleton reaches you up the Ash Stair (closest %.1f m)" % best)
	r.root.free()


## The lift: it waits at the shaft bottom; a second on it sends it 10 m up to the crown level.
func test_the_lift() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(db.lifts.size(), 1, "one lift")
	if db.lifts.is_empty():
		r.root.free()
		return
	var lift: Dictionary = db.lifts[0]
	db._move_lift(lift, Time.get_unix_time_from_system(), r.auth)
	var bottom := DungeonMap.to_world(d, Vector3(100.0, DungeonMap.CRUCIBLE, 34.0))
	check((lift.body as Node3D).global_position.distance_to(bottom) < 0.05, "it waits at the bottom")
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, bottom + Vector3.UP * 0.1), "it is solid (you stand on it)")
	r.player.global_position = bottom + Vector3(1.0, 0.3, -0.5)
	for i in 11:
		db._host_lift(lift, r.auth, 0.1)
	var st := db.lift_state(lift)
	check(bool(st.get("up", false)), "a second on it: it goes up")
	st["at"] = Time.get_unix_time_from_system() - DungeonBuild.LIFT_TIME - 0.5
	await tree.physics_frame
	await tree.physics_frame
	var top := DungeonMap.to_world(d, Vector3(100.0, DungeonMap.CROWN, 34.0))
	check((lift.body as Node3D).global_position.distance_to(top) < 0.05, "it stops at the crown level (10 m up)")
	check_eq(DungeonMap.space_at(d, top + Vector3.UP * 1.0), "lift_top", "the shaft's top")
	check_eq(DungeonMap.space_at(d, top + Vector3(-3.0, 1.0, 0)), "upper_gantry", "it opens onto the upper gantry")
	r.root.free()


## Only the chasm and the casting moulds kill; the bridges and the iron walkway have floors.
func test_only_the_chasm_and_the_moulds_kill() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(d.map.deadly, ["chasm", "casting_moulds"], "the chasm and the moulds are the deadly places")
	for safe in ["cinder_gate", "ore_dock", "smelter_row", "chasm_ledge", "first_bridge", "far_landing", "casting_floor",
			"crucible_hall", "upper_gantry", "chain_bridge", "tapping_hall", "throne_hall", "foundry_treasury", "slide_run"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "chasm") + Vector3.UP * 0.3), "chasm", "the chasm bottom kills")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.to_world(d, Vector3(60.0, DungeonMap.CRUCIBLE - 1.5, 27.0))),
		"casting_moulds", "a mould kills")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.to_world(d, Vector3(60.0, DungeonMap.CRUCIBLE + 0.3, 31.0))), "",
		"the walkway across is safe")
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, DungeonMap.to_world(d, Vector3(80.0, DungeonMap.CRUCIBLE + 0.05, 46.0))), "the first bridge has a floor")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(86.0, DungeonMap.CROWN + 0.05, 46.0))), "the chain bridge has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(76.0, DungeonMap.CRUCIBLE - 0.5, 46.0))), "no floor beside it (the chasm)")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(60.0, DungeonMap.CRUCIBLE + 0.05, 31.0))), "the walkway has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(60.0, DungeonMap.CRUCIBLE - 0.5, 27.0))), "the mould is open")
	r.root.free()


# ------------------------------------------------------------------ step 2: the three star traps (F988)

func _all(db: DungeonBuild, model: String) -> Array:
	return db.things.keys().filter(func(id): return String(db.things[id].model) == "dungeon/" + model + ".glb")


## The star traps are in the plan, each where the decisions file puts it.
func test_the_star_traps_are_placed() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var crucibles := _all(db, "trap_swing_crucible")
	check_eq(crucibles.size(), 3, "three swinging crucibles")
	var phases := {}
	for id in crucibles:
		check_eq(String(db.things[id].kind), "swing", "a crucible swings")
		var o := DungeonMap.to_local(d, (db.things[id].xform as Transform3D).origin)
		check(o.x > 78.0 and o.x < 82.0 and o.z > 40.0 and o.z < 52.0 and absf(o.y - DungeonMap.CRUCIBLE - 0.25) < 0.05,
			"a crucible on the First Bridge (x 78-82, z 40-52)")
		phases[float(db.things[id].phase)] = true
	check_eq(phases.size(), 3, "they swing out of step")
	check("dungeon/cinder_girder.glb" in DungeonBuild.NO_BODY, "the girder they hang from is up out of reach")
	var props: Array = DungeonBuild.load_plan(ID).props
	var of := func(model: String) -> Array: return props.filter(func(p): return String(p.model) == "dungeon/" + model + ".glb")
	var sound: Array = of.call("mould_lid")
	var cracked: Array = of.call("mould_lid_cracked")
	check_eq(sound.size() + cracked.size(), 40, "a lid on every mould (8 x 5: not the walkway row)")
	check(cracked.size() >= 12 and sound.size() >= 12, "about half are cracked (%d of 40)" % cracked.size())
	for p: Dictionary in cracked:
		check_eq(DungeonBuild.thing_kind(p), "floor", "a cracked lid gives way")
	for p: Dictionary in sound:
		check_eq(DungeonBuild.thing_kind(p), "", "a sound lid holds")
	# (Step 5: the chasm's molten channel lies 8 m lower; only the moulds' pools count here.)
	var pools: Array = of.call("molten_pool").filter(func(q): return float(q.pos[1]) > DungeonMap.CRUCIBLE - 3.0)
	check_eq(pools.size(), cracked.size(), "molten metal under every cracked lid")
	check_eq(of.call("molten_pool").size() - pools.size(), 60, "a molten channel along the chasm floor")
	for p: Dictionary in cracked:
		check(pools.any(func(q): return float(q.pos[0]) == float(p.pos[0]) and float(q.pos[2]) == float(p.pos[2])), "glowing from below")
	var decks := _all(db, "trap_chain_drop")
	check_eq(decks.size(), 1, "one dropping section")
	if decks.size() == 1:
		check_eq(String(db.things[decks[0]].kind), "drop_deck", "it drops")
		var o := DungeonMap.to_local(d, (db.things[decks[0]].xform as Transform3D) * Vector3(0, 0.0, 2.0))
		check(o.x > 84.0 and o.x < 88.0 and o.z > 42.0 and o.z < 50.0 and absf(o.y - DungeonMap.CROWN) < 0.05,
			"in the middle of the Chain Bridge (x 84-88, z 40-52)")
	r.root.free()


## Star trap 1: the crucibles sweep across the First Bridge and out over the chasm; a bolt in the chain drops one.
func test_the_crucibles_sweep_the_first_bridge() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var ps: GameAuthority.PlayerState = r.ps
	var id: int = _all(db, "trap_swing_crucible")[0]
	var th: Dictionary = db.things[id]
	var mid := DungeonMap.to_local(d, db.mine.ball_at(th, 0.0))
	check(mid.x > 78.0 and mid.x < 82.0, "hanging straight down, it is over the bridge")
	for a in [-1.0, 1.0]:
		var out := DungeonMap.to_local(d, db.mine.ball_at(th, a * float(th.sw.max)))
		check(out.x < 78.0 or out.x > 82.0, "swung out, it is over the chasm (x %.1f)" % out.x)
	check(not db.mine.swing_touches(th, float(th.sw.max), db.mine.ball_at(th, 0.0)), "swung out, the bridge is clear")
	var ball := db.mine.ball_at(th, MineTraps.swing_angle_of(th, Time.get_unix_time_from_system()))
	(r.player as Node3D).global_position = ball + Vector3.DOWN * 0.9
	var hp0: float = ps.vitals.health
	db.mine.step(0.0)
	check(ps.vitals.health < hp0, "where it swings: it hits you")
	db.request_hit(1, id, true)
	check(db.is_broken(id), "a bolt in its chain drops it")
	r.root.free()


## Star trap 2: a cracked lid gives way under you (the mould under it kills); a sound lid holds.
func test_the_mould_lids() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	await tree.physics_frame
	await tree.physics_frame
	var cracked := _all(db, "mould_lid_cracked")
	var sound: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.model) == "dungeon/mould_lid.glb")
	check(cracked.size() > 0 and sound.size() > 0, "both kinds of lid")
	var s0: Array = sound[0].pos
	check(_blocked(db, DungeonMap.to_world(d, Vector3(s0[0], float(s0[1]) + 0.05, s0[2]))), "a sound lid is solid")
	var id: int = cracked[0]
	var c0: Array = db.things[id].prop.pos
	check(_blocked(db, DungeonMap.to_world(d, Vector3(c0[0], float(c0[1]) + 0.05, c0[2]))), "a cracked lid looks solid")
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(c0[0], float(c0[1]) + 0.25, c0[2]))
	for i in 4:
		db._physics_process(0.11)
	check(db.is_broken(id), "stand on it: it gives way")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.to_world(d, Vector3(c0[0], DungeonMap.CRUCIBLE - 1.5, c0[2]))),
		"casting_moulds", "and you fall into the molten mould")
	for y in [DungeonMap.CRUCIBLE - 0.1, DungeonMap.CRUCIBLE, DungeonMap.CRUCIBLE + 0.1]:  # (Dec 4: the rock had a skin here)
		check(DungeonMap.sdf(d, DungeonMap.to_world(d, Vector3(c0[0], y, c0[2]))) > 0.25,
			"no skin of rock where the mould meets the room above (y %.1f)" % y)
	db.request_hit(1, _all(db, "mould_lid_cracked")[1], true)
	check(not db.is_broken(_all(db, "mould_lid_cracked")[1]), "a bolt doesn't break a lid (only standing on it)")
	r.root.free()


## Star trap 3: the Chain Bridge's section drops when you step on its cracked plate, hangs, is winched back up, and
## rests a while before it can drop again (bait it, step back, wait, run). A bolt baits it from afar.
func test_the_chain_bridge_drops() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id: int = _all(db, "trap_chain_drop")[0]
	var th: Dictionary = db.things[id]
	var x: Transform3D = th.xform
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, x * Vector3(0, 0.1, 2.0)), "up, you walk on it")
	check(db.mine.deck_ready(th), "it waits")
	db.mine.host_check(r.auth, 1, x * Vector3(0, 0.25, 0.6), 0.1)
	check(db.mine.deck_ready(th), "the hinge end doesn't set it off")
	db.mine.host_check(r.auth, 1, x * Vector3(0.5, 0.25, 3.5), 0.1)
	check(not db.mine.deck_ready(th), "its cracked plate sets it off")
	db.mine._clock += MineTraps.DECK_WAIT + MineTraps.DECK_FALL + 0.2
	db.mine._move_deck(th)
	await tree.physics_frame
	await tree.physics_frame
	check(not _blocked(db, x * Vector3(0, 0.1, 2.0)), "down: nothing to stand on")
	var chain: Node3D = th.chains[0]
	check(not chain.transform.is_equal_approx(th.chain_rest[0]), "its chains follow it down")
	var tip := (chain.global_transform * (th.chain_rest[0] as Transform3D).affine_inverse()) * (MineTraps.DECK_EYES[0] as Vector3)
	var eye: Vector3 = x * ((th.deck as Node3D).transform * (th.deck_rest as Transform3D).affine_inverse() * (MineTraps.DECK_EYES[0] as Vector3))
	check(tip.distance_to(eye) < 0.05, "a chain still ends at the deck's corner (%.2f m off)" % tip.distance_to(eye))
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.to_world(d, Vector3(86.0, 2.5, 46.0))), "chasm", "the fall kills")
	db.mine._clock += MineTraps.DECK_HOLD + MineTraps.DECK_RISE
	db.mine._move_deck(th)
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, x * Vector3(0, 0.1, 2.0)), "winched back up: walk on it")
	check(not db.mine.deck_ready(th), "resting: run across now")
	db.mine.host_check(r.auth, 1, x * Vector3(0.5, 0.25, 3.5), 0.1)
	check_eq(int(th.drops), 1, "it doesn't drop while it rests")
	db.mine._clock += MineTraps.DECK_REST + 0.1
	check(db.mine.deck_ready(th), "rested, it waits again")
	(r.player as Node3D).global_position = x * Vector3(0, 0.25, -12.0)  # F755: the shooter stands back on the bridge
	db.request_hit(1, id, true)
	check_eq(int(th.drops), 2, "a bolt drops it (bait it from afar)")
	check(not db.is_broken(id), "and it comes back up (never gone for good)")
	r.root.free()


# ------------------------------------------------------------------ step 2: the two small traps (F988, owner Dec 4)

## The Gantry Pit: the Upper Gantry's middle sunk 3 m; no rock skin where it meets the gantry, solid rock under it
## over the Lift Gate; a brick floor down there, a ladder up its west wall to the walkway.
func test_the_gantry_pit() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var cw := DungeonMap.CROWN
	check_eq(DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(92.0, cw - 2.0, 35.0))), "gantry_pit", "the pit is 3 m down")
	check_eq(DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(97.0, cw + 1.0, 35.0))), "upper_gantry", "the walkway round it")
	for y in [cw - 0.1, cw, cw + 0.1]:
		check(DungeonMap.sdf(d, DungeonMap.to_world(d, Vector3(92.0, y, 35.0))) > 0.25, "no skin of rock over the pit (y %.1f)" % y)
	check(DungeonMap.sdf(d, DungeonMap.to_world(d, Vector3(92.0, cw - 4.0, 35.0))) < 0.0, "rock between it and the Lift Gate")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.to_world(d, Vector3(92.0, cw - 2.5, 35.0))), "", "the fall doesn't kill")
	var plan := DungeonBuild.load_plan(ID)
	var ladders: Array = plan.pieces.filter(func(p): return String(p.id) == "ladder" and float(p.pos[1]) > cw - 4.0)
	check_eq(ladders.size(), 1, "one ladder out")
	if ladders.size() == 1:
		var top := float(ladders[0].pos[1]) + 2.0 * float(ladders[0].get("scale", 1.0))
		check(absf(top - (cw + 0.25)) < 0.05, "it reaches the walkway's floor (%.2f)" % top)
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, DungeonMap.to_world(d, Vector3(92.0, cw - 3.0 + 0.05, 35.0))), "the pit has a floor")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(97.0, cw + 0.05, 35.0))), "the walkway has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(92.0, cw + 0.05, 35.0))), "over the pit: open")
	r.root.free()


## Push walls in the walkway's rock walls shove you into the pit (they hurt; the fall doesn't kill).
func test_the_push_walls_shove_you_into_the_pit() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var pushes: Array = _all(db, "trap_push_wall_brick")
	check_eq(pushes.size(), 4, "four push walls round the pit")
	for id in pushes:
		var th: Dictionary = db.things[id]
		check_eq(String(th.kind), "push", "a push wall")
		var out := DungeonMap.to_local(d, (th.xform as Transform3D) * Vector3(0, 0, 2.6))
		check(out.x > 88.0 and out.x < 96.0 and out.z > 32.0 and out.z < 38.0 and absf(out.y - DungeonMap.CROWN) < 0.3,
			"it faces the pit (shoves you to %.1f, %.1f)" % [out.x, out.z])
	var th0: Dictionary = db.things[pushes[0]]
	var t0 := float(th0.push_t)
	db.mine._clock += 100.0
	db.mine.host_check(r.auth, 1, (th0.xform as Transform3D) * Vector3(0, 0.1, 1.0), 0.1)
	check(float(th0.push_t) != t0, "step in front of it: it fires")
	r.root.free()


## The Ash Stair's slag drums (F1283, owner Dec 8): every 10 s a drum drops onto the top, rolls down the whole stair
## and smashes at its foot. It hits whoever is on the stair, all the way across; not who hides in a niche or jumps it.
func test_the_slag_drums_roll_down_the_ash_stair() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var ps: GameAuthority.PlayerState = r.ps
	check(_all(db, "trap_ash_fold").is_empty(), "the folding steps are gone")
	var drums: Array = _all(db, "trap_slag_barrel")
	check_eq(drums.size(), 1, "one slag drum")
	if drums.size() != 1:
		r.root.free()
		return
	var id: int = drums[0]
	var th: Dictionary = db.things[id]
	check_eq(String(th.kind), "slag_roll", "it rolls")
	var period := float(th.prop.period)
	var w := func(x: float, y: float, z: float) -> Vector3: return DungeonMap.to_world(d, Vector3(x, y, z))
	var on_stair := false
	var across := false
	var in_niche := false
	var jumped := false
	var foot := false
	var t := 0.0
	while t < period:
		var m := MineTraps.slag_motion(th, t)
		if m.x >= float(th.drop):
			var c: Transform3D = db.mine._slag_xform(th, m.x)
			var z := DungeonMap.to_local(d, c.origin).z
			var y := 10.25 - (z - 58.0) + 0.6
			if absf(z - 63.0) < 0.3:
				on_stair = on_stair or MineTraps.slag_touches(c, w.call(96.0, y, 63.0))
				across = across or MineTraps.slag_touches(c, w.call(94.4, y, 63.0))
				in_niche = in_niche or MineTraps.slag_touches(c, w.call(93.0, 4.75 + 0.6, 63.0))
				in_niche = in_niche or MineTraps.slag_touches(c, w.call(99.0, 4.75 + 0.6, 63.0))
				jumped = jumped or MineTraps.slag_touches(c, w.call(96.0, y + 1.4, 63.0))
			foot = foot or DungeonMap.to_local(d, c.origin).z > 68.5
		t += 0.01
	check(on_stair, "it hits you on the stair")
	check(across, "all the way across (by the wall too)")
	check(not in_niche, "not in the niches")
	check(not jumped, "not if you jump it")
	check(foot, "it rolls on to the stair's foot")
	var last: Transform3D = db.mine._slag_xform(th, float(th.length))
	check(DungeonMap.to_local(d, last.origin).z < 70.0, "it smashes in the Ash Door (Smelter Row is safe)")
	check(MineTraps.slag_motion(th, period - 0.01).x < 0.0, "smashed before the next one comes")
	# The host: a drum rolling into you hurts you and throws you down the stair.
	await tree.physics_frame
	var tm := 0.0
	while MineTraps.slag_motion(th, tm).x < 12.0:
		tm += 0.01
	var c2: Transform3D = db.mine._slag_xform(th, MineTraps.slag_motion(th, tm).x)
	(r.player as Node3D).global_position = c2.origin - Vector3.UP * 0.6
	var hp0: float = ps.vitals.health
	db.mine._move_slag_roll(id, th, period * 1000.0 + tm, r.auth)
	check(ps.vitals.health < hp0, "it hurts you")
	check((th.inst as Node3D).visible, "you see it rolling")
	db.mine._move_slag_roll(id, th, period * 1000.0 + period - 0.01, r.auth)
	check(not (th.inst as Node3D).visible, "smashed: gone until the next one")
	r.root.free()
