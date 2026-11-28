extends TestCase
## The Hammerfall Works, the eleventh dungeon (owner, Nov 28, F984): a giant old works of Hearthbrick, grand but wrecked,
## on three levels (the works at 0, the gear galleries at +10 m, the undercroft at -10 m); skeletons up top, smith
## ghosts below; the Gearmaster holds the Gear Key, the Smeltwarden the Hammer Key, and the two-lock gate needs both;
## the Master of the Works guards the treasury (its portcullis lifts when he falls); the chain hoist out. Its map
## (DungeonMap.HAMMERFALL), its plan (tools/dungeons/make_hammerfall.py), its decisions
## (docs/design/zone1-dungeons/2026-11-28-hammerfall-decisions.md).

const ID := "hammerfall"
const LIST := "the_hammerfall_works"
var _test_maker: CaveMaker


## The Dungeon 11 test world: one small cave with the works behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_11)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _works(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == ID:
			return d
	return {}


func test_the_dungeon_11_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _works(m)
	check(not d.is_empty(), "it is the Hammerfall Works")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 70, "at least 70 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	check(floors.has(0.0) and floors.has(DungeonMap.GEARS) and floors.has(DungeonMap.UNDER),
		"three levels: 0, the gear galleries at %.0f m and the undercroft at %.0f m" % [DungeonMap.GEARS, DungeonMap.UNDER])


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan(ID)
	check(not plan.is_empty(), "the works plan loads")
	if plan.is_empty():
		return
	var d := _works(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_hammerfall", "the recipe stand holds the works' scroll")
	check_eq(String(Items.info("scroll_hammerfall").get("teaches_recipe", "")), DungeonList.recipe_of(LIST),
		"the scroll teaches the works' recipe (the two-handed Bronze Mace)")
	check_eq(DungeonBuild.list_id(d), LIST, "its list id")


## Owner: "grand but wrecked": brick, worn about 1 in 4 (the collapsed tops are step 6).
func test_grand_but_wrecked_brick() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var walls := 0
	var worn := 0
	var brick := 0
	for p in plan.pieces:
		brick += 1 if String(p.mat) in ["clay_brick", "plank_root"] else 0
		if String(p.id) in ["wall", "ruin_wall_worn", "ruin_wall_collapsed"]:
			walls += 1
			worn += 1 if String(p.id) == "ruin_wall_worn" else 0
	check(brick > plan.pieces.size() * 0.95, "brick: %d of %d" % [brick, plan.pieces.size()])
	check(worn > walls * 0.15 and worn < walls * 0.35, "worn about 1 in 4: %d of %d walls" % [worn, walls])


## Skeletons in the works and the gear galleries, smith ghosts in the undercroft; two mini bosses with the keys, one boss.
func test_skeletons_ghosts_and_the_bosses() -> void:
	var bosses := []
	var kinds := {}
	for c in DungeonBuild.load_plan(ID).creatures:
		var info := Monsters.info(String(c.kind))
		check(not info.is_empty(), "%s is a monster the game knows" % c.kind)
		kinds[String(c.kind)] = int(kinds.get(String(c.kind), 0)) + 1
		if info.get("boss", false):
			bosses.append(c.kind)
		if String(c.kind).begins_with("ghost_"):
			check(float(c.floor) == DungeonMap.UNDER, "a %s haunts the undercroft" % c.kind)
	check_eq(bosses, ["master_of_works"], "one boss: the Master of the Works")
	check_eq(int(kinds.get("gearmaster", 0)), 1, "one Gearmaster")
	check_eq(int(kinds.get("smeltwarden", 0)), 1, "one Smeltwarden")
	check_eq(String(Monsters.info("gearmaster").get("key", "")), "key_gear", "the Gearmaster drops the Gear Key")
	check_eq(String(Monsters.info("smeltwarden").get("key", "")), "key_hammer", "the Smeltwarden drops the Hammer Key")
	for k in ["tunnel_rat", "lost_miner", "rune_caller", "slag_thrower", "forge_guard", "ghost_a", "ghost_b", "ghost_c"]:
		check(int(kinds.get(k, 0)) >= 1, "%s are there (%d)" % [k, int(kinds.get(k, 0))])


func test_creatures_stand_in_their_rooms() -> void:
	var d := _works(_test_world())
	for c in DungeonBuild.load_plan(ID).creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])
	var where := {"gearmaster": "gearmasters_loft", "smeltwarden": "smelters_hall", "master_of_works": "masterwork_hall"}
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


## The two-lock gate north of the Great Anvil Hall: each key opens only its own lock; it opens with both.
func test_one_key_opens_only_one_lock() -> void:
	check_eq(DungeonKeys.keys_of(LIST).map(func(k): return String(k)), ["key_gear", "key_hammer"], "two keys: Gear and Hammer")
	var doors: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.get("label", "")).contains("Two-lock gate"))
	check_eq(doors.size(), 1, "one two-lock gate")
	if doors.size() != 1:
		return
	check(absf(float(doors[0].pos[0]) - 60.0) < 0.1 and absf(float(doors[0].pos[2]) - 34.0) < 0.1,
		"between the Great Anvil Hall and the gate passage (%s)" % [doors[0].pos])
	var r := _rig()
	var d: Dictionary = r.d
	var keys: DungeonKeys = r.auth.keys
	var at := DungeonMap.to_world(d, Vector3(doors[0].pos[0], 0.0, doors[0].pos[2]))
	keys.add_door(LIST, at)
	r.player.global_position = at + Vector3(0, 0, 1.0)
	r.ps.inventory.add("key_gear", 1)
	check_eq(keys.request_unlock(1, LIST), "One lock clicks open. The other needs the Hammer Key.", "the Gear Key: one lock")
	check(not keys.is_open(LIST), "one key isn't enough")
	check_eq(keys.request_unlock(1, LIST), "Locked. It needs the Hammer Key.", "the Gear Key again opens nothing more")
	check(not keys.is_open(LIST), "still shut")
	r.ps.inventory.add("key_hammer", 1)
	check_eq(keys.request_unlock(1, LIST), "The door swings open.", "the Hammer Key opens the other lock")
	check(keys.is_open(LIST), "both locks: open")
	r.root.free()


## The treasury's portcullis starts down (no grabbing the loot by running past the Master), stays down while you walk
## in and out, and lifts for good when the Master of the Works falls.
func test_the_treasury_portcullis_lifts_when_the_master_falls() -> void:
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
	check(ambush != -1, "the Smelter's Hall ambush portcullis is there")
	if gate == -1:
		r.root.free()
		return
	check_eq(String(db.things[gate].prop.room), "masterwork_hall", "it belongs to the Masterwork Hall")
	check(db.is_portcullis_shut(gate), "it starts down")
	r.player.global_position = DungeonMap.to_world(d, Vector3(40.0, DungeonMap.UNDER + 0.3, 90.0))  # (nobody in the hall)
	db._check_portcullises(r.auth)
	check(db.is_portcullis_shut(gate), "nobody in the hall: it stays down")
	await tree.physics_frame
	await tree.physics_frame
	var th: Dictionary = db.things[gate]
	var in_arch := (th.xform as Transform3D).origin + Vector3.UP * 1.0
	check(_blocked(db, in_arch), "down: it blocks the way")
	db._on_dungeon_room(ID, "proving_ground", true)
	check(db.is_portcullis_shut(gate), "another room won: still down")
	if ambush != -1:
		check(not db.is_portcullis_shut(ambush), "the ambush portcullis starts up")
	db._on_dungeon_room(ID, "masterwork_hall", true)
	check(not db.is_portcullis_shut(gate), "the Master falls: it lifts")
	check(bool(r.auth.world_state.get("dungeon_lifted", {}).get(str(gate), false)), "remembered in the world (saved)")
	db._on_dungeon_room(ID, "masterwork_hall", false)
	db._check_portcullises(r.auth)
	check(not db.is_portcullis_shut(gate), "and it stays up")
	r.root.free()


## The old traps the decisions reuse are all there.
func test_the_reused_traps() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var count := func(model: String) -> int: return props.filter(func(p): return String(p.model) == model).size()
	check_eq(count.call("dungeon/trap_bear_jaws.glb"), 2, "bear jaws in the Yard")
	check_eq(count.call("dungeon/floor_loose_flagstone.glb"), 1, "the Clerk's Office loose stone")
	check_eq(count.call("dungeon/wall_cracked.glb"), 1, "the cracked wall to the Oil Vault")
	check_eq(count.call("dungeon/trap_tripwire_wall.glb"), 1, "one dart wall (Slag Cellar)")
	check_eq(count.call("dungeon/tripwire_iron.glb"), 1, "one tripwire across the Slag Cellar")
	check_eq(count.call("cave/boulder_round.glb"), 1, "the hidden boulder before the Slag Nook")
	check_eq(count.call("dungeon/trap_chest_spikes.glb"), 1, "the spike-hole chest in the Slag Nook")
	check_eq(count.call("dungeon/portcullis.glb"), 2, "the Smelter's Hall ambush and the treasury portcullis")
	check_eq(count.call("dungeon/trap_crusher.glb"), 3, "the crushers standing in for the great press")
	check(DungeonMap.HAMMERFALL.get("crushers_always", false), "the press keeps its rhythm")
	var drips: Array = props.filter(func(p): return String(p.model).begins_with("dungeon/trap_drip_"))
	check_eq(drips.size(), 3, "three loose stones over the Ore Stair")
	var d := _works(_test_world())
	for p in drips:
		var at := DungeonMap.to_world(d, Vector3(p.pos[0], float(p.floor) + 0.5, p.pos[2]))
		check(DungeonMap.space_at(d, at).begins_with("ore_"), "a loose stone over the Ore Stair (%s)" % DungeonMap.space_at(d, at))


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


## The three flights (the Gear Stair up, the Undercroft Stair and the Ore Stair down: 5 steps each, 2 wide) are slopes
## you walk, with room over them.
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


## A monster that saw you follows you up or down each flight (the Barrows' lesson: "they can't climb the stairs").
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


func test_a_skeleton_follows_you_up_the_gear_stair() -> void:
	await _follows("lost_miner", Vector3(50.0, 0.0, 46.0), "great_anvil_hall", Vector3(34.0, DungeonMap.GEARS + 0.3, 46.0))


func test_a_skeleton_follows_you_down_the_undercroft_stair() -> void:
	await _follows("lost_miner", Vector3(70.0, 0.0, 46.0), "great_anvil_hall", Vector3(86.0, DungeonMap.UNDER + 0.3, 46.0))


func test_a_skeleton_follows_you_down_the_ore_stair() -> void:
	await _follows("lost_miner", Vector3(18.0, 0.0, 24.0), "bridge_end", Vector3(18.0, DungeonMap.UNDER + 0.3, 40.0))


## The chain hoist: it waits at the shaft bottom; a dwarf standing on it for a second sends it up 10 m to the room
## behind the barred gate (its lever there).
func test_the_chain_hoist() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(db.lifts.size(), 1, "one hoist")
	if db.lifts.is_empty():
		r.root.free()
		return
	var lift: Dictionary = db.lifts[0]
	var now := Time.get_unix_time_from_system()
	db._move_lift(lift, now, r.auth)
	var bottom := DungeonMap.to_world(d, Vector3(50.0, DungeonMap.UNDER, 86.0))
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
	var top := DungeonMap.to_world(d, Vector3(50.0, 0.0, 86.0))
	check((lift.body as Node3D).global_position.distance_to(top) < 0.05, "it stops level with the hoist room (10 m up)")
	check_eq(DungeonMap.space_at(d, top + Vector3.UP * 1.0), "hoist_top", "the hoist room behind the gate")
	var props: Array = DungeonBuild.load_plan(ID).props
	var gates: Array = props.filter(func(p): return String(p.model) == "dungeon/gate_iron.glb")
	var levers: Array = props.filter(func(p): return String(p.model) == "dungeon/lever_iron.glb")
	check_eq(gates.size(), 1, "one barred gate")
	check_eq(levers.size(), 1, "one lever")
	if gates.size() == 1:
		var g := DungeonMap.to_world(d, Vector3(gates[0].pos[0], 1.0, gates[0].pos[2]))
		check(absf(float(gates[0].pos[0]) - 52.0) < 0.1, "the gate in the Works Gate's west wall (%s)" % [gates[0].pos])
		check(DungeonMap.space_at(d, g + Vector3(1.0, 0, 0)) == "works_gate", "the Works Gate is on its far side")
	if levers.size() == 1:
		var at := DungeonMap.to_world(d, Vector3(levers[0].pos[0], 1.0, levers[0].pos[2]))
		check_eq(DungeonMap.space_at(d, at), "hoist_top", "the lever is in the hoist room")
	r.root.free()


## Only the Chain Chasm and the molten channel kill; the bridge and the plank crossing have floors.
func test_only_the_chasm_and_the_channel_kill() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(d.map.deadly, ["chain_chasm", "molten_channel"], "the chasm and the channel are the deadly places")
	for safe in ["works_gate", "yard", "great_anvil_hall", "gearworks", "gear_trough", "press_hall", "bridge_of_chains",
			"molten_hall", "slag_cellar", "smelters_hall", "masterwork_hall", "masterwork_treasury", "hoist_shaft"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "chain_chasm") + Vector3.UP * 0.3), "chain_chasm", "the chasm bottom kills")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "molten_channel") + Vector3.UP * 0.3), "molten_channel", "the channel kills")
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, DungeonMap.to_world(d, Vector3(27.0, 0.05, 24.0))), "the bridge has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(27.0, -0.5, 21.0))), "no floor beside the bridge (the chasm)")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(95.0, DungeonMap.UNDER + 0.05, 26.0))), "the plank bridge over the channel")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(92.0, DungeonMap.UNDER - 0.5, 26.0))), "the channel is open beside it")
	r.root.free()
