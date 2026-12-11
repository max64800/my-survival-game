extends TestCase
## The Hall of the Shieldbearers, the eighth dungeon (owner, Nov 28, F977): Stonehold stone, a lived-in barracks, skeleton
## soldiers, Sergeant Halfhelm (a shield-bash skeleton) the boss with the Armoury Key. Its map (DungeonMap.SHIELDBEARERS),
## its plan (tools/dungeons/make_shieldbearers.py), its decisions
## (docs/design/zone1-dungeons/2026-11-28-shieldbearers-decisions.md).

const ID := "shieldbearers"
var _test_maker: CaveMaker


## The Dungeon 8 test world: one small cave with the Hall behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_8)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _hall(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == ID:
			return d
	return {}


func test_the_dungeon_8_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _hall(m)
	check(not d.is_empty(), "it is the Hall of the Shieldbearers")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 21, "at least 21 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	check(floors.has(0.0) and floors.has(DungeonMap.CELLAR), "the barracks at 0 and the drill cellars at %.0f m" % DungeonMap.CELLAR)


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan(ID)
	check(not plan.is_empty(), "the Hall's plan loads")
	if plan.is_empty():
		return
	var d := _hall(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_shieldbearers", "the recipe stand holds the Hall's scroll")
	check_eq(String(Items.info("scroll_shieldbearers").get("teaches_recipe", "")), DungeonList.recipe_of("hall_of_the_shieldbearers"),
		"the scroll teaches the Hall's recipe (the Bronze Shield)")
	var stone := 0
	var worn := 0
	for p in plan.pieces:
		stone += 1 if String(p.mat) == "cut_stone" else 0
		worn += 1 if "ruin" in String(p.id) else 0
	check(stone > plan.pieces.size() * 0.9, "Stonehold stone: %d of %d" % [stone, plan.pieces.size()])
	check(worn < plan.pieces.size() * 0.1, "a lived-in barracks, mostly whole (owner): %d worn of %d" % [worn, plan.pieces.size()])


## Owner: skeleton soldiers (no ghosts); one boss, Sergeant Halfhelm, with a shield.
func test_skeleton_soldiers_and_one_boss() -> void:
	var bosses := []
	for c in DungeonBuild.load_plan(ID).creatures:
		var info := Monsters.info(String(c.kind))
		check(not info.is_empty(), "%s is a monster the game knows" % c.kind)
		check(not info.get("ghost", false), "a %s is a skeleton, no ghost" % c.kind)
		if info.get("boss", false):
			bosses.append(c.kind)
	check_eq(bosses, ["halfhelm"], "one boss: Sergeant Halfhelm")
	check(Monsters.info("halfhelm").get("front_shield", false), "he holds a big shield (owner)")



## F977 step 2 / F1183: his own fight, not the Vault Captain's: he turns slowly (hit his back), his Shield Bash only
## hits in front of him, and a charge into a wall leaves him dazed.
func test_halfhelms_own_shield_fight() -> void:
	var info := Monsters.info("halfhelm")
	check(info.get("turns_in_place", false) and float(info.get("turn_speed", 9.0)) < 2.0, "he turns slowly")
	var names: Array = info.attacks.map(func(a): return String(a.name))
	check(names.has("Shield Bash") and not names.has("Shield Sweep"), "his own Shield Bash, no Vault Captain sweep (%s)" % [names])
	for a: Dictionary in info.attacks:
		if a.name == "Shield Bash":
			check(float(a.get("arc", 0.0)) > 0.0 and float(a.arc) <= 120.0, "the bash only hits in front of him")
		if a.name == "Shield Charge":
			check(a.get("wall_crash", false), "a charge into a wall leaves him dazed")
	var m := Monster.new()
	m.data = info
	check(MonsterManager.spin_reach_down(m) >= 0.9, "still tall enough to reach a dwarf")
	m.free()

func test_creatures_stand_in_their_rooms() -> void:
	var d := _hall(_test_world())
	for c in DungeonBuild.load_plan(ID).creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])


## F1220 (owner, Dec 8: "we need a lot more of them"): packs of Bone Rots.
func test_lots_of_bone_rots() -> void:
	var n: int = (DungeonBuild.load_plan(ID).creatures as Array).filter(func(c): return String(c.kind) == "tunnel_rat").size()
	check(n >= 30, "lots of Bone Rots (%d)" % n)


## F1221: Barracks Row is one cell (2 m) wide; F1224: the mini bosses wait in their own rooms (too big for the doors).
func test_narrow_row_and_bosses_keep_their_rooms() -> void:
	var row: Array = DungeonMap.SHIELDBEARERS.spaces.filter(func(s): return s[0] == "barracks_row")[0]
	check_eq(float(row[4]) - float(row[2]), 2.0, "Barracks Row is 2 m wide")
	for kind in ["halfhelm", "shield_guard"]:
		check(Monsters.info(kind).get("keeps_room", false), "%s keeps to his room" % kind)


## F1225/F1226 (owner, Dec 8: a round door high up in the wall): the Back Stair's foot opens into the Infirmary at its
## floor, so you can walk round the loop both ways.
func test_the_infirmary_door_is_at_floor_level() -> void:
	var doors: Array = DungeonBuild.load_plan(ID).pieces.filter(func(p): return String(p.id) == "doorway" 		and absf(float(p.pos[0]) - 22.0) < 0.1 and float(p.pos[2]) < 8.0)
	check_eq(doors.size(), 1, "one round door from the Back Stair into the Infirmary")
	if doors.size() == 1:
		check_eq(float(doors[0].pos[1]), DungeonMap.CELLAR, "it stands on the Infirmary's floor")


func test_the_captains_armoury_needs_the_armoury_key() -> void:
	check_eq(DungeonKeys.keys_of("hall_of_the_shieldbearers").map(func(k): return String(k)), ["key_armoury"], "one key: the Armoury Key")
	check_eq(String(Monsters.info("halfhelm").get("key", "")), "key_armoury", "Sergeant Halfhelm drops it")
	var doors: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.label).contains("Armoury Key"))
	check_eq(doors.size(), 1, "one locked door")
	if doors.size() == 1:
		check(absf(float(doors[0].pos[0]) - 14.0) < 0.1 and absf(float(doors[0].pos[2]) - 60.0) < 0.1,
			"between the Captain's Hall and the Captain's Armoury (%s)" % [doors[0].pos])


## The way out: the barred gate from the bolt-hole into the Muster Gate, with its lever on the bolt-hole's side.
func test_the_way_out_gate_and_lever() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var gates: Array = props.filter(func(p): return String(p.model) == "dungeon/gate_iron.glb")
	var levers: Array = props.filter(func(p): return String(p.model) == "dungeon/lever_iron.glb")
	check_eq(gates.size(), 1, "one way-out gate")
	check_eq(levers.size(), 1, "one lever")
	if gates.size() == 1 and levers.size() == 1:
		check(float(levers[0].pos[0]) < float(gates[0].pos[0]), "the lever is on the bolt-hole's side (west of the gate)")


## The old traps the decisions reuse are all there.
func test_the_reused_traps() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var count := func(model: String) -> int: return props.filter(func(p): return String(p.model) == model).size()
	check_eq(count.call("dungeon/trap_spear_wall_stone.glb"), 9, "nine stone spear walls down narrow Barracks Row (F1221)")
	check_eq(count.call("dungeon/trap_spear_wall.glb"), 0, "no wooden spear walls (F1221: stone ones)")
	check_eq(count.call("dungeon/trap_floor_spikes_stone.glb"), 2, "two popping spike floors in Barracks Row (F1221)")
	check_eq(count.call("dungeon/trap_bear_jaws.glb"), 3, "three bear jaws (Training Yard)")
	check_eq(count.call("dungeon/tripwire_iron.glb"), 1, "one tripwire (Drill Cellar)")
	check_eq(count.call("dungeon/trap_crossbow_wall_stone.glb"), 1, "its crossbow in a guard slot")
	check_eq(count.call("dungeon/portcullis.glb"), 1, "one portcullis (Sergeant's Quarters)")
	check_eq(count.call("dungeon/trap_chest_spikes_stone.glb"), 1, "the spike-hole chest behind the boulder")
	check_eq(count.call("dungeon/wall_cracked_stone.glb"), 1, "the cracked wall to the Deserter's Stash")
	check_eq(count.call("dungeon/floor_loose_flagstone.glb"), 1, "only the Kitchens' loose stone")
	check_eq(count.call("dungeon/floor_broken_flagstone.glb"), 6, "6 fake floors, half their stones gone (F1223)")


## F1221: the stone spear walls stab like the wooden ones; the spike floors rattle, slam up, sink, again and again.
func test_barracks_row_stone_spears_and_popping_spikes() -> void:
	check_eq(MineTraps.kind_of({model = "dungeon/trap_spear_wall_stone.glb"}), "spears", "the stone spear wall stabs")
	check_eq(MineTraps.kind_of({model = "dungeon/trap_floor_spikes_stone.glb"}), "spike_pop", "the spike floor pops")
	check(MineTraps.spike_pop_out(0.3) > 0.1 and MineTraps.spike_pop_out(0.3) < 0.3, "first the tips rattle up a little")
	check_eq(MineTraps.spike_pop_out(0.8), 1.0, "then they slam all the way up")
	check_eq(MineTraps.spike_pop_out(2.5), 0.0, "then they sink and the floor is safe")
	check_eq(MineTraps.spike_pop_out(3.8), 1.0, "and again, every round")
	var th := {xform = Transform3D(Basis(), Vector3(29, 0, 31))}
	check(MineTraps.on_pop_floor(th, Vector3(29.5, 0.25, 30.4)), "standing on the plate: stabbed")
	check(not MineTraps.on_pop_floor(th, Vector3(31.2, 0.25, 31)), "on the next cell: not")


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
	var stairs: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan(ID)).get("build/stairs__cut_stone.glb", [])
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


func test_a_skeleton_follows_you_up_the_cellar_stair() -> void:
	await _follows("lost_miner", Vector3(44.0, DungeonMap.CELLAR, 16.0), "cellar_foot", Vector3(30.0, 0.3, 16.0))


func test_a_skeleton_follows_you_up_the_back_stair() -> void:
	await _follows("lost_miner", Vector3(20.0, DungeonMap.CELLAR, 6.0), "back_foot", Vector3(20.0, 0.3, 19.0))


## F979 (Claude noticed, owner OK'd, Nov 28): you stand off to one side of the stair's top (in a corner of the
## Training Yard, not in line with the stair). A skeleton used to walk straight at you into the wall beside the
## opening; now it goes up the stair and through the opening first, then turns to you.
func test_a_skeleton_finds_the_stair_when_you_stand_to_one_side() -> void:
	await _follows("lost_miner", Vector3(44.0, DungeonMap.CELLAR, 16.0), "cellar_foot", Vector3(32.0, 0.3, 24.5))


func _all(db: DungeonBuild, kind: String) -> Array:
	return db.things.keys().filter(func(id): return db.things[id].kind == kind)


## The Drill Cellar's thin wire fires the crossbow in the guard slot of its west wall.
func test_the_tripwire_fires_the_crossbow() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var wires := _all(db, "tripwire")
	check_eq(wires.size(), 1, "one tripwire (the Drill Cellar)")
	if wires.is_empty():
		r.root.free()
		return
	var wire: int = wires[0]
	var bow: int = db.mine._dart_of(wire)
	check(bow >= 0 and MineTraps.is_crossbow(db.things[bow]), "the wire fires the crossbow in the guard slot")
	if bow < 0:
		r.root.free()
		return
	var player: Node3D = r.player
	player.global_position = DungeonMap.to_world(d, Vector3(48.0, DungeonMap.CELLAR + 0.24, 12.88))
	db.mine.host_check(r.auth, 1, player.global_position, 0.1)
	check(db.is_broken(wire), "walked into: the wire snaps")
	check(db.is_broken(bow), "and the crossbow shoots")
	r.root.free()


## Only the chasm under the Shield Bridge and the Practice Pit's spikes kill; the safe edges have stone floors.
func test_only_the_chasm_and_the_pit_kill() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(d.map.deadly, ["practice_spikes", "chasm"], "the pit and the chasm are the deadly places")
	for safe in ["parade_ground", "training_yard", "drill_cellar", "sergeants_quarters", "captains_hall", "banner_hall"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "chasm") + Vector3.UP * 0.3), "chasm", "the chasm's bottom kills")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "practice_spikes") + Vector3.UP * 0.3), "practice_spikes",
		"the pit's bottom kills")
	# F1222 (owner, Dec 8: "I fell in and was left with 1 HP"): anywhere down in the pit kills, not only its very bottom.
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "practice_spikes") + Vector3.UP * 1.7), "practice_spikes",
		"1.7 m up in the pit (on the spike tips) kills too")
	await tree.physics_frame
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(5.0, -0.1, 30.0))), "no floor in the bridge's open strip")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(7.0, -0.1, 30.0))), "a stone slab down the bridge's middle")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(43.0, DungeonMap.CELLAR - 0.1, 1.0))), "a stone floor round the pit's edge")
	r.root.free()


## F977 step 3: the spinning spiked ball stands on the Shield Bridge with its scrape circle; the Muster Door has
## murder holes with old arrows on the floor below.
func test_the_new_traps_and_their_clues() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var at := func(model: String) -> Array: return props.filter(func(p): return String(p.model) == model)
	var flails: Array = at.call("dungeon/trap_spiked_flail.glb")
	check_eq(flails.size(), 1, "one spiked ball")
	if flails.size() == 1:
		var at_p: Array = flails[0].pos
		check(4.0 < float(at_p[0]) and float(at_p[0]) < 12.0 and 26.0 < float(at_p[2]) and float(at_p[2]) < 36.0,
				"on the Shield Bridge")
	check_eq(at.call("dungeon/flail_scrape_ring.glb").size(), 1, "its scrape circle (the clue)")
	check_eq(at.call("dungeon/trap_murder_holes.glb").size(), 2, "two murder-hole slabs over the Muster Door")
	check_eq(at.call("dungeon/murder_hole_arrows.glb").size(), 2, "old arrows under them (the clue)")


## Walk under the murder holes and nothing happens; stand still and the arrows rain down on you.
func test_the_murder_holes_hit_who_stands_still() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var holes := _all(db, "murder")
	check_eq(holes.size(), 2, "two murder-hole slabs")
	if holes.is_empty():
		r.root.free()
		return
	var id: int = holes[0]
	var th: Dictionary = db.things[id]
	var xf: Transform3D = th.xform
	var under := xf * Vector3(0.0, -3.25, 0.0)
	for i in 10:  # (walking through at 2 m/s)
		db.mine.host_check(r.auth, 1, under + Vector3(-1.0 + 0.2 * i, 0.0, 0.0), 0.1)
	check_eq(float(th.fire_t), -100.0, "walking through: the holes stay quiet")
	for i in 8:
		db.mine.host_check(r.auth, 1, under, 0.1)
	check(float(th.fire_t) > -100.0, "standing still: the holes rattle")
	var ps = r.ps
	var hp0: float = ps.vitals.health
	(r.player as Node3D).global_position = under
	db.mine.step(0.8)
	check(ps.vitals.health < hp0, "and the arrows hit you (%.0f)" % (hp0 - ps.vitals.health))
	r.root.free()


## F977 step 4: the barracks are lived in: the Shieldbearers' bunks, racks, shields, banners and training gear.
func test_the_barracks_look_lived_in() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var hs := props.filter(func(p): return String(p.model).begins_with("decor/hs_"))
	check(hs.size() >= 20, "the Shieldbearers' own decor (%d pieces)" % hs.size())
	for m in ["decor/hs_guard_bunk.glb", "decor/hs_shield_wall.glb", "decor/hs_order_banner.glb",
			"decor/hs_shield_pell.glb", "decor/furn_dummy.glb", "decor/hs_spear_rack.glb"]:
		check(props.any(func(p): return String(p.model) == m), "has %s" % m.get_file())
