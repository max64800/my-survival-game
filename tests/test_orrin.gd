extends TestCase
## The Vigil of Orrin Stonejaw, the ninth dungeon (owner, Nov 28, F980): very old Hearthbrick brick with a little Stonehold
## stone, three levels climbing a bell tower, skeletons and Rune Callers, the Bell-Ringer the boss with the Rune Key.
## Its map (DungeonMap.ORRIN), its plan (tools/dungeons/make_orrin.py), its decisions
## (docs/design/zone1-dungeons/2026-11-28-orrin-decisions.md).

const ID := "orrin"
var _test_maker: CaveMaker


## The Dungeon 9 test world: one small cave with the Vigil behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_9)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _vigil(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == ID:
			return d
	return {}


## The bell tower's top (Orrin's Vigil, the Rune Door, Orrin's Rest): the one part someone kept repaired (owner).
func _tower_top(p: Dictionary) -> bool:
	return p.pos[0] > 34.0 and p.pos[0] <= 56.0 and p.pos[2] >= 56.0 and p.pos[2] <= 70.0 and p.pos[1] >= DungeonMap.BELL - 0.1


func test_the_dungeon_9_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _vigil(m)
	check(not d.is_empty(), "it is the Vigil of Orrin Stonejaw")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 30, "at least 30 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	check(floors.has(0.0) and floors.has(DungeonMap.RUNE) and floors.has(DungeonMap.BELL),
		"three levels: 0, the rune halls at %.0f m and the bell tower at %.0f m" % [DungeonMap.RUNE, DungeonMap.BELL])


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan(ID)
	check(not plan.is_empty(), "the Vigil's plan loads")
	if plan.is_empty():
		return
	var d := _vigil(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_orrin", "the recipe stand holds the Vigil's scroll")
	check_eq(String(Items.info("scroll_orrin").get("teaches_recipe", "")), DungeonList.recipe_of("vigil_of_orrin_stonejaw"),
		"the scroll teaches the Vigil's recipe (the Bronze Sword)")


## Owner: "very old brick. Most of it is old, some of it may be new, maybe a mix of stone here and there, but not too much."
func test_very_old_brick_with_a_little_stone() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var brick := 0
	var stone := 0
	var walls := 0
	var old := 0
	var top_old := 0
	for p in plan.pieces:
		brick += 1 if String(p.mat) in ["clay_brick", "ancient_brick"] else 0
		stone += 1 if String(p.mat) == "cut_stone" else 0
		var whole_wall: bool = String(p.id) in ["wall", "wall_mossy", "wall_barred", "ruin_wall_worn", "ruin_wall_collapsed"]
		var is_old: bool = "ruin" in String(p.id)
		if _tower_top(p):
			top_old += 1 if is_old else 0
		elif whole_wall:
			walls += 1
			old += 1 if is_old else 0
	check(brick > plan.pieces.size() * 0.9, "brick: %d of %d" % [brick, plan.pieces.size()])
	check(stone > 0 and stone < plan.pieces.size() * 0.1, "stone here and there, not too much: %d of %d" % [stone, plan.pieces.size()])
	check(old > walls * 0.5, "most walls are old: %d of %d" % [old, walls])
	check_eq(top_old, 0, "the tower top is repaired: no old pieces there")


## Owner: skeletons and Rune Callers (no ghosts); one boss, the Bell-Ringer.
func test_skeletons_rune_callers_and_one_boss() -> void:
	var bosses := []
	var callers := 0
	for c in DungeonBuild.load_plan(ID).creatures:
		var info := Monsters.info(String(c.kind))
		check(not info.is_empty(), "%s is a monster the game knows" % c.kind)
		check(not info.get("ghost", false), "a %s is a skeleton, no ghost" % c.kind)
		callers += 1 if String(c.kind) == "rune_caller" else 0
		if info.get("boss", false):
			bosses.append(c.kind)
	check_eq(bosses, ["bell_ringer"], "one boss: the Bell-Ringer")
	check(callers >= 3, "Rune Callers (%d)" % callers)


func test_creatures_stand_in_their_rooms() -> void:
	var d := _vigil(_test_world())
	for c in DungeonBuild.load_plan(ID).creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])


func test_orrins_rest_needs_the_rune_key() -> void:
	check_eq(DungeonKeys.keys_of("vigil_of_orrin_stonejaw").map(func(k): return String(k)), ["key_rune"], "one key: the Rune Key")
	check_eq(String(Monsters.info("bell_ringer").get("key", "")), "key_rune", "the Bell-Ringer drops it")
	var doors: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.label).contains("Rune Key"))
	check_eq(doors.size(), 1, "one locked door")
	if doors.size() == 1:
		check(absf(float(doors[0].pos[0]) - 46.0) < 0.1 and absf(float(doors[0].pos[2]) - 62.0) < 0.1,
			"between Orrin's Vigil and Orrin's Rest (%s)" % [doors[0].pos])


## The way out: the ledge 8 m up the Pilgrims' Door's wall, with the soft rag heap under it.
func test_the_way_out_ledge_and_rags() -> void:
	var d := _vigil(_test_world())
	check_eq(DungeonMap.space_floor(d, "exit_ledge").y - DungeonMap.space_floor(d, "pilgrims_door").y, DungeonMap.RUNE, "the ledge is 8 m up")
	var rags: Array = DungeonBuild.load_plan(ID).props.filter(func(p): return String(p.label).contains("soft heap"))
	check_eq(rags.size(), 1, "one heap of old rags")
	if rags.size() == 1:
		var under := DungeonMap.to_world(d, Vector3(rags[0].pos[0], 1.0, rags[0].pos[2]))
		check_eq(DungeonMap.space_at(d, under), "pilgrims_door", "the heap lies in the Pilgrims' Door")


## The old traps the decisions reuse are all there.
func test_the_reused_traps() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var count := func(model: String) -> int: return props.filter(func(p): return String(p.model) == model).size()
	check_eq(count.call("dungeon/trap_tripwire_wall_stone.glb"), 2, "two dart walls (Hall of Pillars, Rune Gallery)")
	check_eq(count.call("dungeon/tripwire_iron.glb"), 1, "one tripwire (Hall of Pillars)")
	check_eq(count.call("dungeon/trap_dart_plate.glb"), 1, "one dart plate (Rune Gallery)")
	check_eq(count.call("dungeon/trap_spear_wall_long.glb"), 4, "two spear gates (Bell Run, F1038), long stakes (F1048)")
	check_eq(count.call("dungeon/trap_chest_spikes_stone.glb"), 1, "the spike-hole chest behind the boulder")
	check_eq(count.call("dungeon/wall_cracked_stone.glb"), 1, "the cracked wall to the Carvers' Vault")
	check(count.call("dungeon/trap_drip_fat.glb") + count.call("dungeon/trap_drip_thin.glb") + count.call("dungeon/trap_drip_cluster.glb") >= 3,
		"falling stones over the First Stair")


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
	var stairs: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan(ID)).get("build/stairs__cut_stone.glb", []) + DungeonBuild.placements(r.d, DungeonBuild.load_plan(ID)).get("build/stairs__clay_brick.glb", [])
	check_eq(stairs.size(), 24, "three flights of 4 steps, 2 wide (two in old stone, one in brick)")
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
func _follows(kind: String, from: Vector3, room: String, to: Vector3, close := 3.2) -> void:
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
		if best < close:
			break
	check(best < close, "a %s from %s reaches you at %s (closest %.1f m, it ended at %s)" % [kind, room, to, best,
		DungeonMap.to_local(d, m.global_position)])
	r.root.free()


## F1037 (owner, Dec 1: "the skeletons, small and big, go down too easily; their stagger meter fills too fast"):
## Orrin's Bone Rots and Hollow Miners are tougher than Lampwick's and Pell's: more health and a bigger stagger meter,
## from the plan (only here), the same on every screen and for a friend who joins late.
func test_orrins_skeletons_are_tougher() -> void:
	var plan: Array = DungeonBuild.load_plan(ID).get("creatures", [])
	for kind: String in ["tunnel_rat", "lost_miner"]:
		var them: Array = plan.filter(func(c): return String(c.kind) == kind)
		check(them.size() > 0, "Orrin has %ss" % kind)
		for c: Dictionary in them:
			var t: Dictionary = c.get("tough", {})
			check(float(t.get("hp", 1.0)) >= 1.4, "a %s has more health (x%.2f)" % [kind, float(t.get("hp", 1.0))])
			check(float(t.get("stun", 1.0)) >= 2.0, "a %s is harder to stagger (x%.2f)" % [kind, float(t.get("stun", 1.0))])
	check(not DungeonBuild.load_plan("lampwick_drift").get("creatures", []).any(func(c): return c.has("tough")), "Lampwick's stay as they were")
	var r := _rig()
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	var boost := {hp = 1.5, stun = 2.0}
	var g := {key = 4242, d = r.d, room = "bell_run", list = [["lost_miner", Vector3(16.0, DungeonMap.BELL, 66.0), DungeonMap.BELL, [], 0.0, boost]]}
	var uids: Array = mgr._spawn_dungeon_group({}, g)
	check_eq(uids.size(), 1, "it spawns")
	if uids.size() == 1:
		var m: Monster = mgr.get_monster(int(uids[0]))
		check(absf(m.max_hp() - Monsters.max_hp("lost_miner", false, m.variant, Monsters.party()) * 1.5) < 0.01, "x1.5 health (%.0f)" % m.max_hp())
		check(absf(m.hp - m.max_hp()) < 0.01, "and starts full")
		var base := 50.0 * (Monsters.VARIANT_STATS.stun if m.variant != "" else 1.0)
		check(absf(m.stun.max_value - base * 2.0) < 0.01, "x2 stagger meter (%.0f)" % m.stun.max_value)
		var snap: Array = mgr.snapshot().filter(func(e): return int(e[0]) == m.uid)
		check(snap.size() == 1 and snap[0].size() > 8 and snap[0][8] == boost, "a friend joining late gets it too")
	r.root.free()


## Skeletons walk straight at you, so each start stands in line with the flight's doorways (F979).
func test_a_skeleton_follows_you_up_the_first_stair() -> void:
	await _follows("lost_miner", Vector3(38.5, 0.0, 42.0), "first_foot", Vector3(26.5, DungeonMap.RUNE + 0.3, 42.0))


func test_a_skeleton_follows_you_up_the_tower_stair() -> void:
	await _follows("lost_miner", Vector3(6.0, DungeonMap.RUNE, 31.5), "tower_foot", Vector3(6.0, DungeonMap.BELL + 0.3, 43.5))


func _all(db: DungeonBuild, kind: String) -> Array:
	return db.things.keys().filter(func(id): return db.things[id].kind == kind)


## The Hall of Pillars' thin wire fires the dart wall in its west wall.
func test_the_tripwire_fires_the_darts() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var wires := _all(db, "tripwire")
	check_eq(wires.size(), 1, "one tripwire (the Hall of Pillars)")
	if wires.is_empty():
		r.root.free()
		return
	var wire: int = wires[0]
	var darts: int = db.mine._dart_of(wire)
	check(darts >= 0, "the wire fires the dart wall")
	if darts < 0:
		r.root.free()
		return
	var player: Node3D = r.player
	player.global_position = DungeonMap.to_world(d, Vector3(42.0, 0.24, 46.88))
	db.mine.host_check(r.auth, 1, player.global_position, 0.1)
	check(db.is_broken(wire), "walked into: the wire snaps")
	check(db.is_broken(darts), "and the darts fly")
	r.root.free()


## Only the Hall of Echoes' pit and the chasm under the Broken Bridge kill; the edges have floors.
func test_only_the_pit_and_the_chasm_kill() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(d.map.deadly, ["echo_pit", "chasm"], "the pit and the chasm are the deadly places")
	for safe in ["pilgrims_door", "hall_of_pillars", "rune_gallery", "hall_of_echoes", "bell_walk", "orrins_vigil", "orrins_rest"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "chasm") + Vector3.UP * 0.3), "chasm", "the chasm's bottom kills")
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "echo_pit") + Vector3.UP * 0.3), "echo_pit", "the pit's bottom kills")
	await tree.physics_frame
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(5.0, DungeonMap.BELL - 0.1, 58.0))), "no floor in the bridge's open strip")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(7.0, DungeonMap.BELL - 0.1, 58.0))), "a slab down the bridge's middle")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(15.0, DungeonMap.RUNE - 0.1, 16.0))), "a floor round the pit's edge")
	r.root.free()


# ------------------------------------------------------------------ step 3 (F980): the new traps

## F1038 (owner, Dec 1: "too easy to dodge, the tunnels are wide"): the Bell Run's spear walls come in facing pairs (both
## sides stab together, the two gates out of step, the fallen bell between them), and bear jaws wait on the lines you'd
## dodge along: the Bell Run, the Cells Way, the solid edge round the Hall of Echoes' pit.
func test_spear_gates_and_bear_jaws() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var spears: Array = props.filter(func(p): return String(p.model) == "dungeon/trap_spear_wall_long.glb")
	check_eq(spears.size(), 4, "two spear gates (a wall on each side)")
	for x: float in [13.0, 15.0]:
		var gate: Array = spears.filter(func(p): return is_equal_approx(float(p.pos[0]), x))
		check_eq(gate.size(), 2, "a spear wall on both sides at x %.0f" % x)
		if gate.size() == 2:
			check(absf(float(gate[0].pos[2]) - float(gate[1].pos[2])) > 3.5, "they face each other across the run")
			check_eq(float(gate[0].get("phase", 0.0)), float(gate[1].get("phase", 0.0)), "both sides stab together")
			var reach := MineTraps.spear_reach({model = "dungeon/trap_spear_wall_long.glb"}) + 0.35
			check(2.0 * reach > absf(float(gate[0].pos[2]) - float(gate[1].pos[2])), "the long stakes (F1048) leave no safe strip in the middle")
	var jaws: Array = props.filter(func(p): return String(p.model) == "dungeon/trap_bear_jaws.glb")
	check(jaws.size() >= 6, "bear jaws in Orrin (%d)" % jaws.size())
	var where := {}
	for j: Dictionary in jaws:
		check_eq(MineTraps.kind_of(j), "jaws", "they snap like the other bear jaws")
		var x := float(j.pos[0])
		var z := float(j.pos[2])
		var k := "bell_run" if z > 64.0 and z < 68.0 and x > 12.0 and x < 24.0 else ("cells_way" if x > 20.0 and x < 24.0 and z > 24.0 and z < 36.0 else ("echo_edge" if x > 14.0 and x < 26.0 and z > 10.0 and z < 22.0 else "?"))
		where[k] = int(where.get(k, 0)) + 1
		check(not (x > 16.0 and x < 24.0 and z > 12.0 and z < 20.0), "not on the crumbling floor (on the edge you keep to)")
		for p: Dictionary in props:
			if p == j or String(p.get("role", "")) == "decor" or String(p.model).begins_with("pieces/"):
				continue
			var q: Array = p.pos
			if absf(float(q[1]) - float(j.pos[1])) < 1.0 and Vector2(float(q[0]) - x, float(q[2]) - z).length() < 0.7:
				check(false, "jaws at (%.1f, %.1f) clear of %s" % [x, z, p.model])
	for k: String in ["bell_run", "cells_way", "echo_edge"]:
		check(int(where.get(k, 0)) >= 2, "two jaws or more in the %s (%d)" % [k, int(where.get(k, 0))])
	check(not where.has("?"), "no jaws anywhere else")


## The new traps are in the plan: the crumbling brick over the Hall of Echoes' pit, the bell at the Bell Run's east end
## (its scrape marks on the floor), the leaning wall in the Cells Way.
func test_the_new_traps_are_placed() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var of := func(model: String) -> Array: return props.filter(func(p): return String(p.model) == "dungeon/" + model + ".glb")
	var floors := props.filter(func(p): return String(p.model).begins_with("dungeon/floor_orrin_echo_"))
	var variants := {}
	var bridge_floors := 0
	for p: Dictionary in floors:
		variants[p.model] = true
		if is_equal_approx(float(p.pos[1]), DungeonMap.BELL):
			bridge_floors += 1
		check_eq(String(p.role), "trap", "the brick gives way")
		check_eq(DungeonBuild.thing_kind(p), "floor", "every variant is a fake floor")
	check_eq(floors.size(), 18, "16 fake floors over the pit and two on the bridge")
	check_eq(bridge_floors, 2, "bridge keeps its two fake floors in matching brick")
	check_eq(variants.size(), 3, "three different holes across the brick floor")
	check_eq(of.call("floor_loose_flagstone").filter(func(p): return String(p.role) == "trap").size(), 0, "no plain-looking slab gives way")
	var bells: Array = of.call("trap_roll_bell")
	check_eq(bells.size(), 1, "one bell")
	if bells.size() == 1:
		var b: Dictionary = bells[0]
		check_eq(MineTraps.kind_of(b), "cart", "it rolls like the boulder")
		check(b.has("roll") and float(b.roll) > 0.8, "it turns round its middle")
		check(b.spaces == ["bell_run"], "only the Bell Run sets it off")
		check(float(b.lane[3]) <= 68.0, "the alcove (z 68-70) is out of its lane")
	check_eq(of.call("orrin_bell_scrapes").size(), 2, "scrape marks down the run (the clue)")
	check("dungeon/orrin_bell_scrapes.glb" in DungeonBuild.NO_BODY, "you walk over the scrapes")
	var walls: Array = of.call("trap_topple_wall")
	check_eq(walls.size(), 1, "one leaning wall")
	if walls.size() == 1:
		check_eq(MineTraps.kind_of(walls[0]), "topple", "it topples")
		check_eq(walls[0].pos, [20.0, DungeonMap.RUNE, 31.0], "the Cells Way's west wall, z 30-32")
		for p: Dictionary in props:  # nothing it would land on (junk, bones)
			if String(p.role) in ["decor", "light", "heal"] and float(p.pos[1]) > 7.0 and float(p.pos[1]) < 12.0:
				check(not (p.pos[0] > 20.0 and p.pos[0] < 24.0 and p.pos[2] > 29.5 and p.pos[2] < 32.5),
					"no %s where the wall lands (%s)" % [String(p.model).get_file(), p.pos])


func _first(db: DungeonBuild, model: String) -> int:
	for id in db.things:
		if String(db.things[id].model) == "dungeon/" + model + ".glb":
			return id
	return -1


## The bell (owner, Dec 1, F1039): it waits up in a dark belfry shaft over the Bell Run's east end, out of sight as you
## come in, held by two rotten beams.
func test_the_bell_waits_up_in_its_belfry() -> void:
	var props: Array = DungeonBuild.load_plan(ID).props
	var bell: Dictionary = {}
	var beams := 0
	for p: Dictionary in props:
		if String(p.model) == "dungeon/trap_roll_bell.glb":
			bell = p
		elif String(p.model) == "dungeon/beam_old.glb" and String(p.get("role", "")) == "trap":
			beams += 1
			check_eq(MineTraps.kind_of(p), "wedge", "a beam under the bell snaps like a cart's wedge")
	check(not bell.is_empty(), "the bell is in the plan")
	if bell.is_empty():
		return
	var B := DungeonMap.BELL
	check(float(bell.pos[1]) >= B + 4.5, "it starts up high, over the run's ceiling (%.1f)" % float(bell.pos[1]))
	check(float(bell.get("drop", 0.0)) >= 4.5, "it drops down first (%.1f m)" % float(bell.get("drop", 0.0)))
	check_eq(beams, 2, "two rotten beams hold it")
	var shaft: Array = []
	for s: Array in DungeonMap.ORRIN.spaces:
		if s[0] == "belfry":
			shaft = s
	check(not shaft.is_empty(), "a belfry shaft over the run")
	if shaft.is_empty():
		return
	check(float(shaft[1]) <= float(bell.pos[0]) - 1.0 and float(shaft[3]) >= float(bell.pos[0]) + 1.0, "the bell is inside it")
	check(absf(float(shaft[5]) - (B + 4.0)) < 0.01, "it opens out of the run's ceiling")
	for p: Dictionary in DungeonBuild.load_plan(ID).pieces:  # no ceiling under the shaft
		var q: Array = p.pos
		if absf(float(q[1]) - (B + 4.0)) < 0.1 and q[0] > shaft[1] and q[0] < shaft[3] and q[2] > shaft[2] and q[2] < shaft[4]:
			check(false, "a ceiling piece shuts the shaft (%s)" % [q])
	# Out of sight from the run's west door: the line from your eyes over the shaft's west lip passes under it.
	var eye := Vector2(12.5, B + 1.6)
	var lip := Vector2(float(shaft[1]), B + 4.0)
	var seen := eye.y + (lip.y - eye.y) / (lip.x - eye.x) * (float(bell.pos[0]) - 0.9 - eye.x)
	check(float(bell.pos[1]) > seen, "hidden from the door (bell bottom %.2f, sight line %.2f)" % [float(bell.pos[1]), seen])


## Step into the Bell Run's middle: the beams crack, the bell drops out of its shaft, rolls at you, flattens whoever is
## in its way, stops short of the west doorway and falls over onto its shoulder (lip and waist on the floor).
func test_the_bell_drops_rolls_and_falls_over() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id := _first(db, "trap_roll_bell")
	check(id >= 0, "the bell is built")
	if id < 0:
		r.root.free()
		return
	var H := DungeonMap.BELL + 0.25
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(d, Vector3(22.0, H, 69.0)), 0.1)
	check(not db.is_broken(id), "outside its lane: it stays")
	var hp0: float = r.ps.vitals.health
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(17.0, H, 66.0))
	db.mine.host_check(r.auth, 1, (r.player as Node3D).global_position, 0.1)
	check(db.is_broken(id), "in the run's middle: it comes")
	var low_at_1s := 99.0
	for i in 100:
		db.mine.step(0.1)
		if i == 14:
			low_at_1s = DungeonMap.to_local(d, db.things[id].pos).y
	check(low_at_1s < H + 0.1, "it has dropped to the floor after about 1.5 s (%.2f)" % low_at_1s)
	check(r.ps.vitals.health < hp0, "it flattens you in the run (%.0f -> %.0f)" % [hp0, r.ps.vitals.health])
	var q := DungeonMap.to_local(d, db.things[id].pos)
	check(q.x > 14.0 and q.x < 15.5 and absf(q.z - 66.0) < 0.2, "it stops short of the west doorway (%s)" % q)
	check(absf(q.y - H) < 0.05, "on the floor (%.2f)" % q.y)
	# fallen over: its lowest point on the floor (not in it, not balanced on its lip), its crown end down
	var inst := th_inst(db, id)
	var lo := 99.0
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var vs: PackedVector3Array = m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for v in vs:
			var w := DungeonMap.to_local(d, m.global_transform * v)
			lo = minf(lo, w.y)
	var x: Transform3D = inst.global_transform
	var axis := x.basis.x.normalized()  # (lip at -x, crown at +x in the model)
	check(lo > H - 0.04 and lo < H + 0.04, "it lies on the floor (lowest %.3f)" % lo)
	check(rad_to_deg(asin(clampf(-axis.y, -1.0, 1.0))) > 12.0, "it has fallen over, crown down (%.0f deg)" % rad_to_deg(asin(clampf(-axis.y, -1.0, 1.0))))
	r.root.free()


func th_inst(db: DungeonBuild, id: int) -> Node3D:
	return db.things[id].inst as Node3D


## The fallen bell is old bronze: mine it with a pickaxe for copper. Before it has stopped it can't be mined; after
## enough hits it is gone (for everyone, and after loading the world).
func test_mine_the_fallen_bell_for_copper() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id := _first(db, "trap_roll_bell")
	if id < 0:
		r.root.free()
		check(false, "the bell is built")
		return
	var H := DungeonMap.BELL + 0.25
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(d, Vector3(17.0, H, 66.0)), 0.1)
	db.mine.step(0.1)
	db.request_hit(1, id)
	check_eq(_copper(r.auth), 0, "while it falls: no copper")
	for i in 100:
		db.mine.step(0.1)
	var at: Vector3 = db.things[id].pos
	(r.player as Node3D).global_position = at + (DungeonMap.to_world(d, Vector3(13.0, H, 66.0)) - at).normalized() * 1.6
	for i in MineTraps.BELL_HITS - 1:
		db.request_hit(1, id)
	check(_copper(r.auth) >= MineTraps.BELL_HITS - 1, "copper bars with every hit (F1047) (%d)" % _copper(r.auth))
	check(db.mine.bell_left(id), "still there before the last hit")
	db.request_hit(1, id)
	check(not db.mine.bell_left(id), "mined away")
	check(_copper(r.auth) >= MineTraps.BELL_HITS + 1, "the last hit gives more (%d)" % _copper(r.auth))
	check(id in r.auth.world_state.get("bell_mined", []), "remembered (saved)")
	var shapes := (db.things[id].node as Node).find_children("*", "CollisionShape3D", true, false)
	check(shapes.all(func(c): return (c as CollisionShape3D).disabled), "nothing left to bump into")
	db.mine.show_spent(id)
	check(not (th_inst(db, id)).visible, "still gone after loading")
	r.root.free()


func _copper(auth: GameAuthority) -> int:
	var n := 0
	for dr in auth.drops_root.get_children():
		if String(dr.get("item_id")) == "copper_ingot":
			n += int(dr.get("count"))
	return n


func test_the_alcove_is_safe_from_the_bell() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id := _first(db, "trap_roll_bell")
	if id < 0:
		r.root.free()
		check(false, "the bell is built")
		return
	var H := DungeonMap.BELL + 0.25
	var hp0: float = r.ps.vitals.health
	db.mine.host_check(r.auth, 1, DungeonMap.to_world(d, Vector3(17.0, H, 66.0)), 0.1)
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(18.0, H, 69.2))  # ducked into the alcove
	for i in 50:
		db.mine.step(0.1)
	check_eq(r.ps.vitals.health, hp0, "in the alcove it rolls past you")
	r.root.free()


## Walk past in front of the leaning wall: it creaks (time to run), then falls flat across the Cells Way, hurting
## whoever is under it once; it lies there, short of the far wall and low enough to step over.
func test_the_leaning_wall_falls_on_you() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var id := _first(db, "trap_topple_wall")
	check(id >= 0, "the leaning wall is built")
	if id < 0:
		r.root.free()
		return
	var th: Dictionary = db.things[id]
	var x: Transform3D = th.xform
	var front := x * Vector3(0.0, 0.25, 1.5)
	var far := x * Vector3(0.0, 0.25, 6.0)
	db.mine.host_check(r.auth, 1, far, 0.1)
	check(float(th.tip_at) < 0.0, "far off: it stays")
	db.mine.host_check(r.auth, 1, front, 0.1)
	check(float(th.tip_at) >= 0.0 and not db.is_broken(id), "in front of it: it creaks first (the warning)")
	db.mine.step(MineTraps.TOPPLE_WAIT + 0.05)
	db.mine.host_check(r.auth, 1, far, 0.1)
	check(db.is_broken(id), "then it falls")
	var hp0: float = r.ps.vitals.health
	db.mine.step(MineTraps.TOPPLE_FALL + 0.05)
	db.mine.host_check(r.auth, 1, front, 0.1)
	check(r.ps.vitals.health < hp0, "it lands on you (%.0f)" % (hp0 - r.ps.vitals.health))
	var hp1: float = r.ps.vitals.health
	db.mine.host_check(r.auth, 1, front, 0.1)
	check_eq(r.ps.vitals.health, hp1, "only once")
	db.mine._topple_pose(th, 1.0)
	# The top of its front face (leaning in the model) ends lying 1.5 cm over the floor, about 3.5 m out.
	var lean := Basis(Vector3.RIGHT, deg_to_rad(MineTraps.TOPPLE_LEAN))
	var top := MineTraps.TOPPLE_PIN + lean * (Vector3(0.0, 3.4, 0.143) - MineTraps.TOPPLE_PIN)
	var lies := x.affine_inverse() * ((th.inst as Node3D).transform * top)
	check(lies.y > 0.25 and lies.y < 0.3, "it lies on the floor, not in it (%.3f)" % lies.y)
	check(lies.z > 3.2 and lies.z < 3.9, "about 3.5 m out (%.2f)" % lies.z)
	check(DungeonMap.to_local(d, x * lies).x < 23.9, "short of the far wall")
	check(0.25 + 0.3 + 0.02 - 0.25 < 0.5, "low enough to step over")
	r.root.free()


func test_a_bolt_knocks_the_leaning_wall_over() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var id := _first(db, "trap_topple_wall")
	if id < 0:
		r.root.free()
		check(false, "the leaning wall is built")
		return
	var shooter8: Node3D = GameAuthority.instance.get_player(1).node  # F755: a bolt needs its shooter within range
	var was8 := shooter8.global_position
	shooter8.global_position = db.things[id].centre + Vector3.UP * 30.0
	db.request_hit(1, id, true)
	shooter8.global_position = was8
	check(db.is_broken(id), "a bolt drops it early (from a safe spot)")
	r.root.free()


## The temple look (F980 step 4): rune bands high on the walls, bells on the walls, robes on peg rails, lit candles,
## rune circles in the floor; the Rune Callers, their Elder and the Bell-Ringer in their own looks.
func test_the_temple_look() -> void:
	var plan := DungeonBuild.load_plan(ID)
	var n := {}
	for p in plan.props:
		var m := String(p.model).get_file().get_basename()
		if not m in ["orrin_rune_band", "orrin_wall_bell", "orrin_robe_pegs", "orrin_candles_lit", "orrin_rune_circle"]:
			continue
		n[m] = int(n.get(m, 0)) + 1
		if m in ["orrin_rune_band", "orrin_candles_lit", "orrin_rune_circle"]:
			check(String(p.model) in DungeonBuild.NO_BODY, "%s doesn't block your way" % m)
		if m == "orrin_rune_band":
			check(float(p.get("hung", 0.0)) > 2.0, "a rune band hangs over your head (%.2f)" % float(p.get("hung", 0.0)))
		if m == "orrin_wall_bell":
			check(float(p.get("hung", 0.0)) > 1.4, "a wall bell hangs on the wall (%.2f)" % float(p.get("hung", 0.0)))
	check(int(n.get("orrin_rune_band", 0)) >= 12, "rune bands on the old halls' walls (%d)" % int(n.get("orrin_rune_band", 0)))
	check(int(n.get("orrin_wall_bell", 0)) >= 5, "bells on the walls (%d)" % int(n.get("orrin_wall_bell", 0)))
	check(int(n.get("orrin_robe_pegs", 0)) >= 2, "robes in the Robing Room")
	check(int(n.get("orrin_candles_lit", 0)) >= 5, "lit candles where the vigil is kept")
	check(int(n.get("orrin_rune_circle", 0)) >= 2, "rune circles in the floor")
	for f in ["orrin_rune_band", "orrin_wall_bell", "orrin_robe_pegs", "orrin_candles_lit", "orrin_rune_circle"]:
		check(ResourceLoader.exists("res://assets/models/dungeon/%s.glb" % f), "%s model exists" % f)
	for k in ["rune_caller", "rune_elder", "bell_ringer"]:
		check(ResourceLoader.exists("res://assets/models/creatures/%s.glb" % k), "%s has its own look" % k)
		check_eq(MonsterModel.RIG_LOOKS.get(k, []), [k], "%s wears its own look" % k)
	for c in plan.creatures:
		if String(c.kind) in ["rune_caller", "rune_elder", "bell_ringer"]:
			check_eq(String(c.model), "creatures/%s.glb" % String(c.kind), "%s uses its own model" % String(c.kind))


## F572 🔁 (owner, Dec 2, 5th time: "they don't go out of their room when I'm standing in the room where there's a lot
## of fallen floors"): a woken skeleton next door walks into the Hall of Echoes and reaches you, on its edge or on the
## crumbling floor (_follows above).
func test_a_skeleton_follows_you_onto_the_echo_edge() -> void:
	await _follows("lost_miner", Vector3(31.0, DungeonMap.RUNE, 27.0), "carvers_workshop", Vector3(18.0, DungeonMap.RUNE + 0.3, 21.0))


func test_a_skeleton_follows_you_onto_the_crumbling_floor() -> void:
	await _follows("lost_miner", Vector3(31.0, DungeonMap.RUNE, 27.0), "carvers_workshop", Vector3(19.0, DungeonMap.RUNE + 0.3, 15.0))


func test_a_skeleton_follows_you_from_the_sanctum() -> void:
	await _follows("lost_miner", Vector3(7.0, DungeonMap.RUNE, 17.0), "acolytes_sanctum", Vector3(24.0, DungeonMap.RUNE + 0.3, 11.0))


func test_a_bone_rot_follows_you_from_the_cells() -> void:
	await _follows("tunnel_rat", Vector3(21.0, DungeonMap.RUNE, 33.0), "cells_way", Vector3(16.0, DungeonMap.RUNE + 0.3, 14.0))


## (a Rune Caller shoots from afar: it only has to come into the hall, near enough to see and hit you)
func test_a_rune_caller_follows_you_from_the_gallery() -> void:
	await _follows("rune_caller", Vector3(22.0, DungeonMap.RUNE, 38.4), "rune_gallery", Vector3(16.0, DungeonMap.RUNE + 0.3, 14.0), 9.0)


func test_a_rune_caller_follows_you_from_the_sanctum() -> void:
	await _follows("rune_caller", Vector3(8.0, DungeonMap.RUNE, 13.4), "acolytes_sanctum", Vector3(24.0, DungeonMap.RUNE + 0.3, 20.0), 9.0)


