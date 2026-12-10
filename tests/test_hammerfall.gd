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
		if String(p.id) in ["wall", "wall_mossy", "wall_barred", "ruin_wall_worn", "ruin_wall_collapsed"]:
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
	# F1089 (owner, Dec 2: "no pressure plate, so it can't go off"): a plate in the dart's line, and the wire and the
	# plate both reach their dart wall (MineTraps._dart_of: a wire within 4.5 m + half its length, a plate 6 m).
	var wall: Array = props.filter(func(p): return String(p.model) == "dungeon/trap_tripwire_wall.glb")
	var plate: Array = props.filter(func(p): return String(p.model) == "dungeon/trap_dart_plate.glb" and p.get("fires", false))
	var wire: Array = props.filter(func(p): return String(p.model) == "dungeon/tripwire_iron.glb")
	check_eq(plate.size(), 1, "a cracked plate in the Slag Cellar")
	if wall.size() == 1 and plate.size() == 1 and wire.size() == 1:
		var w := Vector3(wall[0].pos[0], wall[0].pos[1], wall[0].pos[2])
		check(w.distance_to(Vector3(plate[0].pos[0], plate[0].pos[1], plate[0].pos[2])) < 6.0, "the plate reaches its dart wall")
		check(w.distance_to(Vector3(wire[0].pos[0], wire[0].pos[1], wire[0].pos[2])) < 4.5 + float(wire[0].get("stretch", 0.0)) * 0.5, "the wire reaches its dart wall")
	# F1088 (owner, Dec 2: empty space and floating floors round the chest): the Slag Nook has a floor and walls.
	var nook := 0
	for pc: Dictionary in DungeonBuild.load_plan(ID).pieces:
		var at: Array = pc.pos
		if float(at[0]) > 72.0 and float(at[0]) < 76.0 and float(at[2]) > 16.0 and float(at[2]) < 20.0:
			nook += 1
	check(nook >= 4, "the Slag Nook is built, not bare rock (%d pieces)" % nook)
	check_eq(count.call("dungeon/trap_chest_spikes.glb"), 1, "the spike-hole chest in the Slag Nook")
	check_eq(count.call("dungeon/portcullis.glb"), 2, "the Smelter's Hall ambush and the treasury portcullis")
	check_eq(count.call("dungeon/trap_crusher.glb"), 0, "no crushers: the great press took their place")
	check_eq(count.call("dungeon/trap_press.glb"), 1, "one great press")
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
	db._host_lift(lift, r.auth, 0.1)
	var st := db.lift_state(lift)
	# (F1096: someone by the shaft starts it, and it goes round by itself from then on)
	check(bool(st.get("loop", false)), "someone by it: it starts going round by itself")
	st["at"] = Time.get_unix_time_from_system() - DungeonBuild.LIFT_WAIT - DungeonBuild.LIFT_TIME - 0.3  # (as if it rose a while ago)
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


## Only the Chain Chasm and the molten channel kill; the bridge has a floor (the plank: test_the_drop_plank_...).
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
	for y in [DungeonMap.UNDER - 0.1, DungeonMap.UNDER, DungeonMap.UNDER + 0.1]:  # (Dec 4: Cinderhold's moulds had a skin of rock here)
		check(DungeonMap.sdf(d, DungeonMap.to_world(d, Vector3(94.0, y, 26.0))) > 0.25,
			"no skin of rock where the channel meets the hall (y %.1f)" % y)
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, DungeonMap.to_world(d, Vector3(27.0, 0.05, 24.0))), "the bridge has a floor")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(27.0, -0.5, 21.0))), "no floor beside the bridge (the chasm)")
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(92.0, DungeonMap.UNDER - 0.5, 26.0))), "the channel is open beside it")
	r.root.free()


# ---------------------------------------------------------------- step 2: the shared traps (F984)

func _all(db: DungeonBuild, model: String) -> Array:
	return db.things.keys().filter(func(id): return String(db.things[id].model) == "dungeon/" + model + ".glb")


## The new traps are all in the plan, each in its own room.
func test_the_new_traps_are_placed() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	for want in [["trap_swing_anvil", 4, "gatehouse_tunnel"], ["trap_pendulum_blade", 5, "bridge_of_chains"],
			["trap_spiked_flail", 3, "belt_walk"], ["trap_tipping_brazier", 3, "furnace_undercroft"],
			["trap_plank_drop", 1, "molten_hall"], ["trap_push_wall_brick", 5, "gear_walk"]]:
		var ids := _all(db, want[0])
		check_eq(ids.size(), want[1], "%d %s" % [want[1], want[0]])
		for id in ids:
			var o: Vector3 = (db.things[id].xform as Transform3D).origin
			var inward := Vector3(1, 0, 0) * 0.6 if want[0] == "trap_push_wall_brick" else Vector3.ZERO
			check_eq(DungeonMap.space_at(d, o + inward + Vector3.UP * 0.5), want[2], "a %s in the %s" % [want[0], want[2]])
	check_eq(DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.model) == "dungeon/trough_gear_teeth.glb").size(), 5, "broken gear teeth all along the trough")
	for id in _all(db, "trap_push_wall_brick"):
		check_eq(String(db.things[id].kind), "push", "the Gear Walk's push walls shove")
	r.root.free()


## A swinging thing (anvil or blade) hits whoever stands where it swings; a bolt in its chain drops it for good.
func _swing_hits_and_drops(model: String) -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var ids := _all(db, model)
	check(ids.size() >= 2, "a row of %s" % model)
	if ids.size() < 2:
		r.root.free()
		return
	check(float(db.things[ids[0]].phase) != float(db.things[ids[1]].phase), "they swing out of step")
	var id: int = ids[0]
	var th: Dictionary = db.things[id]
	var mid := db.mine.ball_at(th, 0.0)
	check(db.mine.swing_touches(th, 0.0, mid), "hanging straight down it fills its own middle")
	check(not db.mine.swing_touches(th, float(th.sw.max), mid), "swung out, the middle is clear (time your run)")
	var now := Time.get_unix_time_from_system()
	var ball := db.mine.ball_at(th, MineTraps.swing_angle_of(th, now))
	(r.player as Node3D).global_position = ball + Vector3.DOWN * 0.9
	var hp0: float = ps.vitals.health
	db.mine.step(0.0)
	check(ps.vitals.health < hp0, "standing where it swings: it hits you (%.0f)" % (hp0 - ps.vitals.health))
	var shooter1: Node3D = GameAuthority.instance.get_player(1).node  # F755: a bolt needs its shooter within range
	var was1 := shooter1.global_position
	shooter1.global_position = db.things[id].centre + Vector3.UP * 30.0
	db.request_hit(1, id, true)
	shooter1.global_position = was1
	check(db.is_broken(id), "a bolt in its chain drops it")
	ps.vitals.health = hp0
	db.mine._swing_hit.clear()
	db.mine.step(0.5)
	check_eq(ps.vitals.health, hp0, "fallen, it hurts nobody")
	r.root.free()


func test_the_swinging_anvils() -> void:
	_swing_hits_and_drops("trap_swing_anvil")
	var r := _rig()
	var db: DungeonBuild = r.db
	for id in _all(db, "trap_swing_anvil"):
		var th: Dictionary = db.things[id]
		var q := DungeonMap.to_local(r.d, db.mine.ball_at(th, 0.0))
		check(q.y > 0.7 and q.y < 1.7, "an anvil swings chest high in the tunnel (%.2f)" % q.y)
		# F1077 2nd round (owner, Dec 2): across the tunnel (not along it), never into a wall or the next room
		var a := DungeonMap.to_local(r.d, db.mine.ball_at(th, float(th.sw.max)))
		var b := DungeonMap.to_local(r.d, db.mine.ball_at(th, -float(th.sw.max)))
		check(absf(a.z - b.z) < 0.05 and absf(a.x - b.x) > 1.5, "it swings across the tunnel (x %.1f to %.1f)" % [b.x, a.x])
		check(minf(a.x, b.x) - 0.75 > 58.0 and maxf(a.x, b.x) + 0.75 < 62.0, "the anvil stays inside the tunnel's walls")
		check(q.z - 2.0 > 56.0 and q.z + 2.0 < 70.0, "its girder stays inside the tunnel (z %.1f)" % q.z)
		var hug_w := DungeonMap.to_world(r.d, Vector3(58.6, 1.15, q.z))
		var hug_e := DungeonMap.to_world(r.d, Vector3(61.4, 1.15, q.z))
		var max_deg := float(th.sw.max)
		check((db.mine.swing_touches(th, max_deg, hug_w, 0.35) or db.mine.swing_touches(th, -max_deg, hug_w, 0.35))
			and (db.mine.swing_touches(th, max_deg, hug_e, 0.35) or db.mine.swing_touches(th, -max_deg, hug_e, 0.35)),
			"hugging either wall doesn't get you past: you must time it")
	r.root.free()


func test_the_pendulum_blades_sweep_the_bridge() -> void:
	_swing_hits_and_drops("trap_pendulum_blade")
	var r := _rig()
	var db: DungeonBuild = r.db
	for id in _all(db, "trap_pendulum_blade"):
		var th: Dictionary = db.things[id]
		var x := DungeonMap.to_local(r.d, (th.xform as Transform3D).origin).x
		var on_bridge := DungeonMap.to_world(r.d, Vector3(x + 0.5, 0.25 + 0.9, 24.0))
		check(db.mine.swing_touches(th, 0.0, on_bridge), "it sweeps a dwarf on the bridge (x %.0f)" % x)
		var out := DungeonMap.to_local(r.d, db.mine.ball_at(th, float(th.sw.max)))
		check(out.z < 22.5 or out.z > 25.5, "swung out it hangs over the chasm (z %.1f)" % out.z)
	r.root.free()


## The spiked flail sweeps a ring round its post on the Belt Walk; a bolt in its chain stops it.
func test_the_spiked_flail() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var id: int = _all(db, "trap_spiked_flail")[0]
	var th: Dictionary = db.things[id]
	for deg in [0.0, 90.0, 180.0, 270.0]:
		check_eq(DungeonMap.space_at(r.d, db.mine.flail_ball_at(th, deg)), "belt_walk", "its ball stays in the Belt Walk (%d)" % deg)
	var ball := db.mine.flail_ball_at(th, MineTraps.flail_angle(th, Time.get_unix_time_from_system()))
	(r.player as Node3D).global_position = ball + Vector3.DOWN * 0.9
	var hp0: float = ps.vitals.health
	db.mine.step(0.0)
	check(ps.vitals.health < hp0, "in its ring: the ball hits you (%.0f)" % (hp0 - ps.vitals.health))
	check_eq(ps.vitals.ailments.stacks_of("poison"), 1, "its spikes poison you: one stack (F1261)")
	var shooter2: Node3D = GameAuthority.instance.get_player(1).node  # F755: a bolt needs its shooter within range
	var was2 := shooter2.global_position
	shooter2.global_position = db.things[id].centre + Vector3.UP * 30.0
	db.request_hit(1, id, true)
	shooter2.global_position = was2
	check(db.is_broken(id), "a bolt in its chain stops it")
	ps.vitals.health = hp0
	db.mine._flail_hit.clear()
	db.mine.step(0.5)
	check_eq(ps.vitals.health, hp0, "stopped, it hurts nobody")
	r.root.free()


## F1082: three flails; their balls stay in the room and never meet each other or the other posts; the spiked post
## pricks you; the spike pits round the edge bite (never kill), the walk's middle does not.
func test_the_belt_walk_flails_and_pits() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var ps: GameAuthority.PlayerState = r.ps
	var ids := _all(db, "trap_spiked_flail")
	var worst := 99.0
	for step in 72:
		var now := 2.4 * step / 72.0
		var balls := []
		for id in ids:
			balls.append(db.mine.flail_ball_at(db.things[id], MineTraps.flail_angle(db.things[id], now)))
		for i in ids.size():
			if step % 18 == 0:
				check_eq(DungeonMap.space_at(d, balls[i]), "belt_walk", "ball %d stays in the Belt Walk" % i)
			for j in ids.size():
				if i == j:
					continue
				var post: Vector3 = (db.things[ids[j]].xform as Transform3D).origin
				worst = minf(worst, Vector2(balls[i].x - post.x, balls[i].z - post.z).length() - 0.8)
				if i < j:
					worst = minf(worst, (balls[i] as Vector3).distance_to(balls[j]) - 0.9)
	check(worst > 0.3, "balls never touch each other or a post (%.2f m to spare)" % worst)
	var th: Dictionary = db.things[ids[0]]
	(r.player as Node3D).global_position = (th.xform as Transform3D).origin + Vector3(0.5, 0.0, 0.0)
	var hp0: float = ps.vitals.health
	db.mine._flail_hit.clear()
	db.mine._spiked_post(ids[0], th, r.auth)
	check_eq(ps.vitals.health, hp0 - MineTraps.FLAIL_POST_DAMAGE, "hugging the post: its spikes prick you")
	var pit := DungeonMap.to_world(d, Vector3(19.0, DungeonMap.GEARS - 1.0 + 0.25, 20.0))
	check_eq(DungeonBuild.biting_space(d, pit), "belt_pit_w", "the west spike pit bites")
	check_eq(DungeonBuild.deadly_space(d, pit), "", "it never kills")
	check_eq(DungeonBuild.biting_space(d, DungeonMap.to_world(d, Vector3(25.0, DungeonMap.GEARS + 0.25, 25.0))), "",
		"the south doorway's tile is floor, not pit")
	check_eq(DungeonBuild.biting_space(d, DungeonMap.to_world(d, Vector3(29.0, DungeonMap.GEARS + 0.25, 18.0))), "",
		"the east doorway's tiles are floor, not pit")
	r.root.free()


## Walk under a brazier: it creaks, then tips its coals in front of it; the coals stay hot and cover a wide patch.
func test_the_tipping_brazier() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var id: int = _all(db, "trap_tipping_brazier")[0]
	var th: Dictionary = db.things[id]
	var under: Vector3 = (th.xform as Transform3D).origin
	var far := under + Vector3(5, 0, 5)
	db.mine.host_check(r.auth, 1, far, 0.1)
	check(float(th.tip_at) < 0.0, "far off: it stays still")
	db.mine.host_check(r.auth, 1, under, 0.1)
	check(float(th.tip_at) >= 0.0 and not db.is_broken(id), "under it: it creaks first (the warning)")
	db.mine.step(MineTraps.BRAZIER_WAIT + 0.05)
	db.mine.host_check(r.auth, 1, far, 0.1)
	check(db.is_broken(id), "then it tips (saved: it stays tipped)")
	var spill := db.mine.brazier_spill(th)
	var hp0: float = ps.vitals.health
	db.mine.step(0.6)
	db.mine.host_check(r.auth, 1, spill, 0.1)
	check(ps.vitals.health < hp0, "standing in the coals burns (%.0f)" % (hp0 - ps.vitals.health))
	ps.vitals.health = hp0
	db.mine.step(MineTraps.BRAZIER_BURN + 1.0)
	db.mine.host_check(r.auth, 1, spill, 0.1)
	check(ps.vitals.health < hp0, "F1098: the coals stay hot as long as you are in the dungeon")
	ps.vitals.health = hp0
	var wide := spill + Vector3(MineTraps.BRAZIER_SPILL_R * 2.2, 0, 0)
	db.mine.step(1.1)
	db.mine.host_check(r.auth, 1, wide, 0.1)
	check(ps.vitals.health < hp0, "F1098: they cover a much bigger patch (%.1f m out)" % (MineTraps.BRAZIER_SPILL_R * 2.2))
	var other: int = _all(db, "trap_tipping_brazier")[1]
	var shooter3: Node3D = GameAuthority.instance.get_player(1).node  # F755: a bolt needs its shooter within range
	var was3 := shooter3.global_position
	shooter3.global_position = db.things[other].centre + Vector3.UP * 30.0
	db.request_hit(1, other, true)
	shooter3.global_position = was3
	check(db.is_broken(other), "a bolt tips one early")
	r.root.free()


## The plank stands on the far bank of the molten channel; a bolt in its chain drops it across as the bridge.
func test_the_drop_plank_becomes_the_bridge() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id: int = _all(db, "trap_plank_drop")[0]
	var over := DungeonMap.to_world(d, Vector3(95.0, DungeonMap.UNDER + 0.05, 26.0))
	await tree.physics_frame
	await tree.physics_frame
	check(not _blocked(db, over), "standing up: no way across yet")
	var shooter4: Node3D = GameAuthority.instance.get_player(1).node  # F755: a bolt needs its shooter within range
	var was4 := shooter4.global_position
	shooter4.global_position = db.things[id].centre + Vector3.UP * 30.0
	db.request_hit(1, id, true)
	shooter4.global_position = was4
	check(db.is_broken(id), "a bolt in its chain lets it go")
	await tree.create_timer(MineTraps.PLANK_FALL + 0.2).timeout  # (the fall takes 0.8 s)
	await tree.physics_frame
	await tree.physics_frame
	check(_blocked(db, over), "fallen, it is the bridge over the channel")
	r.root.free()


## The Gear Walk's trough: the broken gear teeth bite (12, every 2 s), never kill; the walk beside it is safe.
func test_the_gear_trough_bites() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var ps: GameAuthority.PlayerState = r.ps
	var inside := DungeonMap.to_world(d, Vector3(27.0, DungeonMap.GEARS - 1.0 + 0.25, 33.0))
	check_eq(DungeonBuild.biting_space(d, inside), "gear_trough", "the trough floor bites")
	check_eq(DungeonBuild.biting_space(d, DungeonMap.to_world(d, Vector3(24.0, DungeonMap.GEARS + 0.25, 33.0))), "", "the walk beside it does not")
	check_eq(DungeonBuild.deadly_space(d, inside), "", "it never kills")
	var hp0: float = ps.vitals.health
	db._check_bites(r.auth, 1, inside)
	check_eq(ps.vitals.health, hp0 - 12.0, "a bite: 12")
	db._check_bites(r.auth, 1, inside)
	check_eq(ps.vitals.health, hp0 - 12.0, "not again straight away")
	r.root.free()



## The great press (F984 step 3, owner Nov 30: "only way across", "bait it"): a wrecked brick wall cuts the Press
## Hall in two, and the press stands in the only gap.
func test_the_great_press_is_the_only_way_across() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var xs := {}
	for p in plan.pieces:
		var x := float(p.pos[0])
		if absf(float(p.pos[2]) - 26.0) < 0.01 and x > 52.0 and x < 68.0 and float(p.pos[1]) < 3.0:
			xs[int(round(x))] = true
	for x in [53, 55, 57, 63, 65, 67]:
		check(xs.has(x), "the wall across the hall at x %d" % x)
	for x in [59, 61]:
		check(not xs.has(x), "the gap at x %d (the press)" % x)
	var r := _rig()
	var db: DungeonBuild = r.db
	var ids := _all(db, "trap_press")
	check_eq(ids.size(), 1, "one great press")
	if ids.size() == 1:
		var th: Dictionary = db.things[ids[0]]
		check_eq(String(th.kind), "press", "it is a MineTraps press")
		var o: Vector3 = (th.xform as Transform3D).origin
		check_eq(DungeonMap.space_at(r.d, o + Vector3.UP * 0.5), "press_hall", "it stands in the Press Hall")
		check(th.get("platen") != null and th.get("screw") != null, "its platen and screw move")
	r.root.free()


## Step on a plate: it creaks, slams (the plate is safe), climbs slowly and rests. Under it as it lands: squashed.
func test_the_great_press_bait_slam_and_climb() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var ids := _all(db, "trap_press")
	if ids.size() != 1:
		check(false, "a press to test")
		r.root.free()
		return
	var id: int = ids[0]
	var th: Dictionary = db.things[id]
	var xf: Transform3D = th.xform
	var plate := xf * Vector3(0, 0.05, MineTraps.PRESS_PLATE_Z)
	var under := xf * Vector3(0.4, 0.05, -0.3)
	var pl := th.platen as Node3D
	var up_y := pl.position.y
	var hp0: float = ps.vitals.health
	db.mine.host_check(r.auth, 1, xf * Vector3(0, 0.05, 4.0), 0.1)
	check(db.mine.press_ready(th), "off its plates it waits")
	(r.player as Node3D).global_position = plate
	db.mine.host_check(r.auth, 1, plate, 0.1)
	check(not db.mine.press_ready(th), "stepping on the plate baits it")
	db.mine.step(MineTraps.PRESS_WAIT * 0.5)
	check(absf(pl.position.y - up_y) < 0.05, "it creaks first: still up")
	db.mine.step(MineTraps.PRESS_WAIT * 0.5 + MineTraps.PRESS_SLAM * 0.9)
	check(pl.position.y < up_y - MineTraps.PRESS_DROP * 0.7, "then it slams down")
	check_eq(ps.vitals.health, hp0, "the plate is clear of it")
	db.mine.step(MineTraps.PRESS_HOLD + MineTraps.PRESS_RISE * 0.5)
	var half := pl.position.y
	check(half > up_y - MineTraps.PRESS_DROP * 0.7 and half < up_y - 0.3, "it climbs back slowly")
	(r.player as Node3D).global_position = under
	db.mine.host_check(r.auth, 1, under, 0.1)
	db.mine.step(0.1)
	check_eq(ps.vitals.health, hp0, "running under while it climbs is safe")
	db.mine.step(MineTraps.PRESS_RISE * 0.5 + MineTraps.PRESS_REST + 0.1)
	check(absf(pl.position.y - up_y) < 0.01, "back up")
	db.mine.host_check(r.auth, 1, under, 0.1)
	check(not db.mine.press_ready(th), "standing under it baits it too")
	db.mine.step(MineTraps.PRESS_WAIT + MineTraps.PRESS_SLAM * 0.9)
	check(ps.vitals.health < hp0, "under it as it lands: squashed")
	r.root.free()


## A skeleton that follows you under it baits it and is squashed.
func test_the_great_press_squashes_creatures() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ids := _all(db, "trap_press")
	if ids.size() != 1:
		check(false, "a press to test")
		r.root.free()
		return
	var th: Dictionary = db.things[ids[0]]
	var under := (th.xform as Transform3D) * Vector3(-0.5, 0.05, 0.6)
	check(not db.mine.press_creature(under), "a creature steps under it: not yet")
	check(not db.mine.press_ready(th), "it baits it")
	db.mine.step(MineTraps.PRESS_WAIT + MineTraps.PRESS_SLAM * 0.9)
	check(db.mine.press_creature(under), "as it lands: squashed")
	check(not db.mine.press_creature((th.xform as Transform3D) * Vector3(0, 0.05, 3.5)), "beside it: safe")
	r.root.free()


## Step 6 (owner Dec 1: "grand but wrecked"): the broken giant anvil in the Great Anvil Hall's middle (Slag Throwers up on
## it), the giant gears, the works' machines from the catalogue, broken-off wall tops in the big halls, and nothing in
## the Masterwork Hall (the Master's leap and shock ring need all of it).
func test_the_wrecked_look() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var props: Array = plan.props
	var of := func(name: String) -> Array: return props.filter(func(p): return String(p.model) == "decor/%s.glb" % name)
	var anvil: Array = of.call("hw_giant_anvil")
	check_eq(anvil.size(), 1, "one giant anvil")
	if anvil.size() == 1:
		check(Vector2(anvil[0].pos[0], anvil[0].pos[2]).distance_to(Vector2(60, 45)) < 1.5, "in the hall's middle: %s" % [anvil[0].pos])
	# F1080 (owner, Dec 2 2nd round: "they throw ember through the big anvil"): the Slag Throwers stand on the floor,
	# well off the anvil.
	var throwers: Array = plan.creatures.filter(func(c): return String(c.kind) == "slag_thrower" 			and Vector2(c.pos[0], c.pos[2]).distance_to(Vector2(60, 45)) < 15.0)
	check_eq(throwers.size(), 2, "two Slag Throwers in the anvil hall")
	for c in throwers:
		check(float(c.pos[1]) < 0.5 and Vector2(c.pos[0], c.pos[2]).distance_to(Vector2(59.5, 45.5)) > 7.0, "on the floor, off the anvil: %s" % [c.pos])
	for g in ["hw_giant_gear_sunk", "hw_giant_gear_leaning", "hw_giant_gear_fallen", "hw_trip_hammer", "hw_jammed_hammer"]:
		check_eq(of.call(g).size(), 1, "the %s" % g)
	var kinds := {}
	for p in props:
		if String(p.model).begins_with("decor/hw_"):
			kinds[p.model] = true
			var at := Vector2(p.pos[0], p.pos[2])
			check(not Rect2(6, 56, 24, 22).has_point(at), "nothing in the Masterwork Hall: %s at %s" % [p.model, at])
	check(kinds.size() >= 28, "most of the works' set is used (%d kinds)" % kinds.size())
	var broken: Array = plan.pieces.filter(func(p): return String(p.id) == "ruin_wall_collapsed")
	check(broken.size() >= 20, "broken-off wall tops in the big halls (%d)" % broken.size())
	for p in broken:
		var y := float(p.pos[1])
		var tops := DungeonMap.HAMMERFALL.spaces.filter(func(sp): return float(sp[1]) <= p.pos[0] + 0.1 and p.pos[0] - 0.1 <= float(sp[3]) 				and float(sp[2]) <= p.pos[2] + 0.1 and p.pos[2] - 0.1 <= float(sp[4]) and absf(float(sp[5]) + float(sp[6]) - y - 2.0) < 1.01)
		check(not tops.is_empty(), "only on a room's top row: %s" % [p.pos])
		check(not Rect2(48, 84, 4, 4).has_point(Vector2(p.pos[0], p.pos[2])) and not Rect2(22, 20, 10, 8).has_point(
				Vector2(p.pos[0], p.pos[2])), "none in the hoist shaft or the chasm: %s" % [p.pos])


## F1259: you can NOT climb the giant anvil any more (the dwarf jumps ~1.5 m; every top is over 2.3 m but the rubble
## block's). Its sides are solid.
func test_climb_the_giant_anvil() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	await tree.physics_frame
	await tree.physics_frame
	var at: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan(ID)).get("decor/hw_giant_anvil.glb", [])
	check_eq(at.size(), 1, "the anvil is built")
	if at.size() != 1:
		r.root.free()
		return
	var t: Transform3D = at[0]
	var space := db.get_world_3d().direct_space_state
	var floor_y := (t * Vector3.ZERO).y
	# F1259 (owner, Dec 8): no way up any more: the only step (the rubble block, 0.44 m) is followed by a 2.6 m wall
	for step in [[Vector3(-0.45, 0, 3.05), 0.44], [Vector3(-1.9, 0, 2.27), 2.6], [Vector3(-2.6, 0, 0.6), 2.5], [Vector3(2.1, 0, 0), 2.34]]:
		var on: Vector3 = t * (step[0] as Vector3)
		var ray := PhysicsRayQueryParameters3D.create(on + Vector3.UP * 4.0, on + Vector3.DOWN * 0.5, World.TERRAIN_LAYER)
		var hit := space.intersect_ray(ray)
		var top: float = (hit.position as Vector3).y - floor_y if not hit.is_empty() else -INF
		check(absf(top - float(step[1])) < 0.15, "a top %.2f m up at %s (%.2f)" % [step[1], step[0], top])
	check(2.6 - 0.44 > 1.6, "from the rubble block the next top is out of a jump's reach")
	check(_blocked(db, t * Vector3(-2.6, 1.2, 0)), "the heel half is solid")
	check(not _blocked(db, t * Vector3(-2.6, 2.9, 0)), "room to stand on it")
	r.root.free()


## F1086 (owner, Dec 2: "standing there nobody aggroed, not even the King's Guard close by in the corner; ghosts should
## fly over the pit"): coming in by the Molten Hall's door wakes the King's Guard on the near bank; walking up to the
## channel wakes the Wrathful Shades on the far bank, and one floats over the channel to you (and doesn't die in it).
func test_the_molten_hall_wakes_and_its_shades_cross_the_channel() -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	await tree.physics_frame
	var list := []
	for c in DungeonBuild.load_plan(ID).creatures:
		var fl := float(c.get("floor", 0.0))
		if DungeonMap.space_at(d, DungeonMap.to_world(d, Vector3(c.pos[0], fl + 1.0, c.pos[2]))) == "molten_hall":
			list.append([String(c.kind), Vector3(c.pos[0], c.pos[1], c.pos[2]), fl, c.get("wake", []), float(c.get("yaw", 0.0)), c.get("tough", {})])
	r.player.global_position = DungeonMap.to_world(d, Vector3(94.0, DungeonMap.UNDER + 30.0, 50.0))  # (far away while they lie down)
	var uids: Array = mgr._spawn_dungeon_group({}, {d = d, room = "molten_hall", key = 0, list = list})
	var guard: Monster = null
	var shades := []
	for u in uids:
		var m: Monster = mgr.get_monster(u)
		if m.kind == "chain_warden":  # (F1305: was a King's Guard)
			guard = m
		elif m.kind.begins_with("ghost_"):
			shades.append(m)
	check(guard != null and shades.size() >= 2, "a Chain Warden and the Wrathful Shades (%d)" % shades.size())
	if guard == null or shades.is_empty():
		r.root.free()
		return
	for i in 20:
		await tree.physics_frame
	r.player.global_position = DungeonMap.to_world(d, Vector3(94.0, DungeonMap.UNDER + 0.05, 33.4))  # in the door
	for i in 90:
		await tree.physics_frame
	check(guard.state != Monster.State.SLEEP, "the King's Guard gets up as you come in by the door")
	r.player.global_position = DungeonMap.to_world(d, Vector3(94.0, DungeonMap.UNDER + 0.05, 29.5))  # the near bank
	var best := INF
	for i in 600:
		await tree.physics_frame
		for s: Monster in shades:
			if is_instance_valid(s) and s.is_alive():
				var gap: Vector3 = r.player.global_position - s.global_position
				best = minf(best, Vector2(gap.x, gap.z).length())
		if best < 2.5:
			break
	for s: Monster in shades:
		check(not is_instance_valid(s) or s.state != Monster.State.SLEEP, "a Wrathful Shade wakes as you reach the channel")
	check(shades.any(func(s): return is_instance_valid(s) and s.is_alive()), "the shades don't die in the channel")
	check(best < 2.5, "a Wrathful Shade floats over the channel to you (closest %.1f m)" % best)
	for mi: MeshInstance3D in r.root.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = null  # (let go of the ghost shader first, as Ghost.vanish does: freeing it upsets the renderer)
	r.root.free()
