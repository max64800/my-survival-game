extends TestCase
## The Brassgate Vault, the seventh dungeon (owner, Nov 28, F975): Stonehold stone, grand and mostly whole, lost miners
## in the toll halls and ghosts in the old mint below, the Vault Captain (a big armoured lost miner) the boss with the
## Vault Key. Its map (DungeonMap.BRASSGATE), its plan (tools/dungeons/make_brassgate.py), its decisions
## (docs/design/zone1-dungeons/2026-11-28-brassgate-decisions.md).

var _test_maker: CaveMaker


## The Dungeon 7 test world: one small cave with the Brassgate Vault behind its wall.
func _test_world() -> CaveMaker:
	if _test_maker == null:
		var was := CaveMaker.layout
		CaveMaker.use_layout(CaveMaker.DUNGEON_ONLY_7)
		_test_maker = CaveMaker.new(42)
		CaveMaker.use_layout(was)
	return _test_maker


func _vault(m: CaveMaker) -> Dictionary:
	for d in m.dungeons:
		if d.id == "brassgate":
			return d
	return {}


func test_the_dungeon_7_test_world() -> void:
	var m := _test_world()
	check_eq(m.dungeons.size(), 1, "one dungeon")
	var d := _vault(m)
	check(not d.is_empty(), "it is the Brassgate Vault")
	if d.is_empty():
		return
	check(d.map.spaces.size() >= 21, "at least 21 spaces (%d)" % d.map.spaces.size())
	for s in d.map.spaces:
		var mid := DungeonMap.space_floor(d, String(s[0])) + Vector3.UP * minf(1.5, float(s[6]) * 0.5)
		check(m.sdf_at(mid) > 0.5, "%s is open" % s[0])
	var floors := {}
	for s in d.map.spaces:
		floors[float(s[5])] = true
	check(floors.has(0.0) and floors.has(DungeonMap.MINT), "the toll halls at 0 and the old mint at %.0f m" % DungeonMap.MINT)


func test_the_plan() -> void:
	var plan := DungeonBuild.load_plan("brassgate")
	check(not plan.is_empty(), "the Vault's plan loads")
	if plan.is_empty():
		return
	var d := _vault(_test_world())
	var all := DungeonBuild.placements(d, plan)
	var n := 0
	for model in all:
		check(ResourceLoader.exists("res://assets/models/" + String(model)), "model %s exists" % model)
		n += (all[model] as Array).size()
	check_eq(n, plan.pieces.size() + plan.props.size() + plan.chests.size(), "every piece, prop and chest is placed")
	check_eq(String(plan.recipe_stand.page), "scroll_brassgate", "the recipe stand holds the Vault's scroll")
	check_eq(String(Items.info("scroll_brassgate").get("teaches_recipe", "")), DungeonList.recipe_of("brassgate_vault"),
		"the scroll teaches the Vault's recipe")
	var stone := 0
	var worn := 0
	for p in plan.pieces:
		stone += 1 if String(p.mat) == "cut_stone" else 0
		worn += 1 if "ruin" in String(p.id) else 0
	check(stone > plan.pieces.size() * 0.9, "Stonehold stone (owner): %d of %d" % [stone, plan.pieces.size()])
	check(worn < plan.pieces.size() * 0.1, "grand, mostly whole (owner): %d worn of %d" % [worn, plan.pieces.size()])


## Owner: lost miners up in the toll halls, ghosts down in the mint; one boss, the Vault Captain.
func test_lost_miners_above_and_ghosts_below() -> void:
	var bosses := []
	for c in DungeonBuild.load_plan("brassgate").creatures:
		var info := Monsters.info(String(c.kind))
		check(not info.is_empty(), "%s is a monster the game knows" % c.kind)
		if info.get("boss", false):
			bosses.append(c.kind)
		if float(c.floor) < -5.0 and c.kind != "vault_guard" and c.kind != "lost_miner":
			check(info.get("ghost", false), "a %s in the old mint is a ghost" % c.kind)
		if float(c.floor) > -1.0:
			check(not info.get("ghost", false), "a %s in the toll halls is no ghost (lost miners up there)" % c.kind)
	check_eq(bosses, ["vault_captain"], "one boss: the Vault Captain")
	check(Monsters.info("vault_captain").get("front_shield", false), "he holds a big shield (owner)")


func test_creatures_stand_in_their_rooms() -> void:
	var d := _vault(_test_world())
	for c in DungeonBuild.load_plan("brassgate").creatures:
		var at := DungeonMap.to_world(d, Vector3(c.pos[0], float(c.floor) + 1.0, c.pos[2]))
		var room := DungeonMap.space_at(d, at)
		check(room != "" and not room in d.map.deadly, "a %s stands in a room (%s)" % [c.kind, room])


func test_the_strongroom_needs_the_vault_key() -> void:
	check_eq(DungeonKeys.keys_of("brassgate_vault").map(func(k): return String(k)), ["key_vault"], "one key: the Vault Key")
	check_eq(String(Monsters.info("vault_captain").get("key", "")), "key_vault", "the Vault Captain drops it")
	var doors: Array = DungeonBuild.load_plan("brassgate").props.filter(func(p): return String(p.label).contains("Vault Key"))
	check_eq(doors.size(), 1, "one locked door")
	if doors.size() == 1:
		check(absf(float(doors[0].pos[0]) - 16.0) < 0.1 and absf(float(doors[0].pos[2]) - 50.0) < 0.1,
			"between the Vault Hall and the Strongroom (%s)" % [doors[0].pos])


## The way out: the barred gate from the Bolt-hole into the Brass Gate, with its lever on the Bolt-hole's side.
func test_the_way_out_gate_and_lever() -> void:
	var props: Array = DungeonBuild.load_plan("brassgate").props
	var gates: Array = props.filter(func(p): return String(p.model) == "dungeon/gate_iron.glb")
	var levers: Array = props.filter(func(p): return String(p.model) == "dungeon/lever_iron.glb")
	check_eq(gates.size(), 1, "one way-out gate")
	check_eq(levers.size(), 1, "one lever")
	if gates.size() == 1 and levers.size() == 1:
		check(float(levers[0].pos[0]) < float(gates[0].pos[0]), "the lever is on the Bolt-hole's side (west of the gate)")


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
	var stairs: Array = DungeonBuild.placements(r.d, DungeonBuild.load_plan("brassgate")).get("build/stairs__cut_stone.glb", [])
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


func test_a_ghost_follows_you_up_the_mint_stair() -> void:
	await _follows("ghost_a", Vector3(50.0, DungeonMap.MINT, 34.0), "mint_foot", Vector3(40.0, 0.3, 30.0))


func test_a_ghost_follows_you_up_the_back_stair() -> void:
	await _follows("ghost_c", Vector3(28.0, DungeonMap.MINT, 7.0), "back_foot", Vector3(28.0, 0.3, 22.0))


func test_the_captain_guards_through_recovery() -> void:
	var r := _rig()
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "vault_captain", Vector3(0, 0.5, 0), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	await tree.process_frame
	check(m.rig != null and m.rig.shield != null, "he holds his shield up in front")
	check(m.model.find_child("shield", true, false) != null, "his own shield is on his model")
	check(MonsterModel.RIG_LOOKS.vault_captain == ["vault_captain"], "his own brass look")
	if m.rig == null or m.rig.shield == null:
		r.root.free()
		return
	var front := m.global_position - m.model.global_basis.z * 2.0
	var side := m.global_position + m.model.global_basis.x * 2.0
	m.state = Monster.State.CHASE
	# F1387 (owner, Dec 13): "blocked" only while the shield is really up, on the side its face looks to.
	m.rig.shield.influence = 0.0
	check(not mgr._shield_blocks(m, front, false), "shield not up yet: a hit from the front gets through (F1387)")
	m.rig.shield.influence = 1.0
	m.rig.lying = false  # (he spawns lying on his throne: stand him in his rest pose so his chest faces ahead)
	m.rig.ap.stop()
	m.rig.shield.get_skeleton().reset_bone_poses()
	await tree.process_frame
	check(m.rig.shield.facing().normalized().dot((-m.model.global_basis.z * Vector3(1, 0, 1)).normalized()) > 0.8,
		"his shield's face looks where he looks, not out to his side (F1387)")
	check(mgr._shield_blocks(m, front, false), "it blocks from the front")
	var rear := m.global_position + m.model.global_basis.z * 2.0
	check(mgr._shield_blocks(m, side, false), "circle behind him to bypass the guard")
	check(mgr._shield_blocks(m, front, true), "heavy attacks cannot break his guard")
	check(not mgr._shield_blocks(m, rear, false), "his back is exposed")
	m.state = Monster.State.RECOVER
	m.rig.lower_shield(1.0)
	check(not m.rig.shield_lowered(), "he holds his shield up after a swing")
	check(mgr._shield_blocks(m, front, false), "he guards during recovery")
	m.rig.attack("2H_Melee_Attack_Spin", 0.97)
	check(not m.rig.shield_lowered(), "a new swing lifts the shield at once, the sweep too (F1387)")
	check(m.rig._guard_swing, "and it stays up through the sweep (F1387)")
	var sk := m.rig.shield.get_skeleton()
	for sample in [["Walking_D_Skeletons", 0.26], ["Running_A", 0.15], ["1H_Melee_Attack_Chop", 0.35], ["1H_Melee_Attack_Chop", 0.57], ["2H_Melee_Attack_Spin", 0.50], ["2H_Melee_Attack_Spin", 0.75], ["2H_Melee_Attack_Spin", 1.05]]:
		m.rig.ap.play(sample[0])
		m.rig.ap.seek(sample[1], true)
		m.rig.shield.brace = float(sample[0] == "Running_A")
		m.rig.shield._guard_pose(sk)
		var face := m.rig.shield.facing().normalized()
		check(mgr._shield_blocks(m, m.global_position + face, true), "guard follows the shield at %s" % [sample])
		check(not mgr._shield_blocks(m, m.global_position - face, false), "rear stays open at %s" % [sample])
		var lower := sk.find_bone("lowerarm.l")
		var plank := sk.get_bone_global_pose(lower) * sk.get_bone_global_rest(lower).affine_inverse()
		var normal := (sk.global_basis * plank.basis.y).normalized()
		check(normal.dot(face) > 0.98, "plank faces the protected direction at %s" % [sample])
		if sample[0] == "Running_A":
			# Centre of the round brass shield in skeleton bind space.
			var center := plank * Vector3(0.814, 1.277, -0.065)
			var grip := sk.get_bone_global_pose(sk.find_bone("handslot.r")).origin
			check(absf(center.x) < 0.2 and center.z > grip.z, "shield covers the torso and leads the charge")
		var hand := sk.get_bone_global_pose(sk.find_bone("hand.l")).origin
		var head := sk.get_bone_global_pose(sk.find_bone("head")).origin
		check(hand.y < head.y, "shield hand stays below the face at %s" % [sample])
		var slot := sk.find_bone("handslot.r")
		var axe := sk.get_bone_global_pose(slot) * sk.get_bone_global_rest(slot).affine_inverse()
		if sample[0] == "2H_Melee_Attack_Spin":
			var wrist := sk.find_bone("wrist.r")
			var rest := sk.get_bone_rest(wrist).basis.get_rotation_quaternion()
			check(sk.get_bone_pose_rotation(wrist).angle_to(rest) < 0.01, "sweep keeps the wrist straight")
			if sample[1] == 0.50:
				var fist := sk.get_bone_global_pose(slot).origin
				check(fist.x > 0.2 and fist.z > 0.3, "wind-up crosses in front of the shield")
				check(axe.basis.z.x > 0.4 and axe.basis.z.z < -0.4, "axe reaches back on the shield side")
			check(absf(axe.basis.z.y) < 0.1 and absf(axe.basis.y.y) < 0.1, "haft and cutting edge sweep horizontally")
		if sample[0] == "1H_Melee_Attack_Chop" and sample[1] == 0.57:
			var blade := axe * Vector3(-1.24, 1.425, 0.74)
			check(absf(blade.x) < 0.08, "chop lands in the middle")
			check(axe.basis.z.z > 0.8 and axe.basis.y.y < -0.8, "haft reaches forward and edge cuts down at contact")
	# Check the transitions too. Neither the shield nor the elbow can reverse through the body.
	m.rig.ap.play("2H_Melee_Attack_Spin")
	var shoulder_id := sk.find_bone("upperarm.r")
	var elbow_id := sk.find_bone("lowerarm.r")
	var wrist_id := sk.find_bone("wrist.r")
	var shield_id := sk.find_bone("lowerarm.l")
	var hips_id := sk.find_bone("hips")
	var min_clearance := INF
	var min_bend := INF
	for frame in range(174):
		m.rig.ap.seek(m.rig.ap.current_animation_length * frame / 173.0, true)
		m.rig.shield._guard_pose(sk)
		var elbow_pos := sk.get_bone_global_pose(elbow_id).origin
		var upper_arm := elbow_pos - sk.get_bone_global_pose(shoulder_id).origin
		var forearm := sk.get_bone_global_pose(wrist_id).origin - elbow_pos
		min_bend = minf(min_bend, upper_arm.normalized().cross(forearm.normalized()).y)
		var shield_pose := sk.get_bone_global_pose(shield_id) * sk.get_bone_global_rest(shield_id).affine_inverse()
		var offset := shield_pose * Vector3(0.814, 1.277, -0.065) - sk.get_bone_global_pose(hips_id).origin
		min_clearance = minf(min_clearance, offset.dot(shield_pose.basis.y.normalized()))
	check(min_bend > 0.1, "axe elbow bends inward through the sweep (minimum %f)" % min_bend)
	check(min_clearance > 0.30, "shield stays ahead of the belt (minimum %f)" % min_clearance)
	r.root.free()


## F1384 (owner, Dec 13: "I defeated him with no problems"): +30% health and +30% damage.
func test_the_captain_is_tougher() -> void:
	var cap: Dictionary = Monsters.info("vault_captain")
	check_eq(int(cap.hp), 546, "420 health +30%")
	var dmg := {}
	for a: Dictionary in cap.attacks:
		dmg[a.name] = int(a.damage)
	check_eq(dmg, {"Axe Chop": 31, "Shield Sweep": 23, "Shield Charge": 29}, "every move hits 30% harder")


func _all(db: DungeonBuild, kind: String) -> Array:
	return db.things.keys().filter(func(id): return db.things[id].kind == kind)


## Step 3 (owner, F975): the Guard Corridor's thin wire fires a crossbow from a guard slot in the west wall: a heavy
## bolt that poisons too (owner, Dec 1, F1021).
func test_the_tripwire_fires_the_crossbow() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var wires := _all(db, "tripwire")
	check_eq(wires.size(), 1, "one tripwire (the Guard Corridor)")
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
	player.global_position = DungeonMap.to_world(d, Vector3(40.0, 0.24, 34.88))  # walking down the corridor
	var hp0: float = r.ps.vitals.health
	db.mine.host_check(r.auth, 1, player.global_position, 0.1)
	check(db.is_broken(wire), "walked into: the wire snaps")
	check(db.is_broken(bow), "and the crossbow shoots")
	var lost: float = hp0 - r.ps.vitals.health
	check(absf(lost - MineTraps.CROSSBOW_DAMAGE) < 0.5, "a heavy bolt hits you (%.0f lost)" % lost)
	check(r.ps.vitals.ailments.has("poison"), "and the bolt poisons you (owner, Dec 1, F1021)")
	r.root.free()


## Step 3: the Treasury Corridor's two chests stand on spike holes. Walking past is safe; opening one unshot stabs you;
## shoot it first and the spikes go off harmlessly. F1217 (owner, Dec 8: "I get poisoned even though I'm not standing on
## spikes... cover this entire hallway in spikes"): the holes run wall to wall, each chest's half goes off together and
## stabs whoever stands on it (creatures too), and nobody off them.
func test_the_treasury_chests_stab_when_opened() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var ps: GameAuthority.PlayerState = r.ps
	var traps: Array = _all(db, "chest_spikes").filter(func(id): return MineTraps.fires_on_open(db.things[id]))
	check_eq(traps.size(), 6, "six spike floors along the treasury hallway")
	# One per chest: the floor the opened chest finds.
	var d: Dictionary = r.d
	var south: int = db.mine.open_spikes_near(DungeonMap.to_world(d, Vector3(8.6, 0.24, 27.0)))
	var north: int = db.mine.open_spikes_near(DungeonMap.to_world(d, Vector3(11.4, 0.24, 33.0)))
	check(south != -1 and north != -1, "each chest finds its spikes")
	if south == -1 or north == -1:
		r.root.free()
		return
	var group: Array = db.mine.spike_group(south)
	check_eq(group.size(), 3, "the south chest's half: three floors")
	check(not north in group, "the north chest's floors are their own")
	# Walking over them: nothing.
	var far_floor: int = group.filter(func(k): return k != south)[0]
	var on: Vector3 = (db.things[far_floor].xform as Transform3D) * Vector3(0, 0.25, 0.0)
	(r.player as Node3D).global_position = on
	var hp0: float = ps.vitals.health
	for i in 6:
		db.mine.host_check(r.auth, 1, on, 0.1)
	check(not db.is_broken(south), "walking over the spike holes: nothing happens")
	# Opened unshot while standing on another floor of its half: all three fire and stab you.
	db.ask_use(south)
	for k in group:
		check(db.is_broken(k), "opened unshot: the whole half fires")
	check(not db.is_broken(north), "the other half stays armed")
	await tree.create_timer(0.3).timeout
	check(ps.vitals.health < hp0 - 20.0, "and stabs you on its far floor (%.0f -> %.0f)" % [hp0, ps.vitals.health])
	check_eq(db.mine.open_spikes_near(DungeonMap.to_world(d, Vector3(8.6, 0.24, 27.0))), -1, "spent: the chest is safe now")
	# The north one, opened from off the spikes (the doorway): nobody is stabbed.
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(10.0, 0.3, 37.0))
	var hp1: float = ps.vitals.health
	db.mine._fire_spikes(north, r.auth, 1)
	await tree.create_timer(0.3).timeout
	check(db.is_broken(north), "the north half fires")
	check(ps.vitals.health >= hp1 - 3.0, "off the spikes, opening it stabs nobody (%.0f -> %.0f)" % [hp1, ps.vitals.health])
	r.root.free()


## F1217: a creature on a firing half is stabbed and poisoned too.
func test_treasury_spikes_stab_creatures() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	var south: int = db.mine.open_spikes_near(DungeonMap.to_world(d, Vector3(8.6, 0.24, 27.0)))
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "lost_miner", DungeonMap.to_world(d, Vector3(10.0, 0.3, 29.0)), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	m.set_physics_process(false)
	var hp0: float = m.hp
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(10.0, 0.3, 37.0))
	db.mine._fire_spikes(south, r.auth, 1)
	await tree.create_timer(0.3).timeout
	check(m.hp < hp0 or not m.is_alive(), "the miner on the spikes is stabbed (%.0f -> %.0f)" % [hp0, m.hp])
	r.root.free()


## F1215/F1216 (owner, Dec 8: "they should be able to fly over spikes because they're ghosts... they should fly through
## the crushers"): a ghost steps under a coin press and sees no drop over the coin chute; a miner does neither.
func test_ghosts_float_through_crushers_and_over_the_chute() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	await tree.physics_frame
	var made := {}
	for kind in ["ghost_c", "lost_miner"]:
		var uid: int = mgr._next_uid
		mgr._ev_spawn(uid, kind, DungeonMap.to_world(d, Vector3(58.0, DungeonMap.MINT + 0.3, 22.0)), false, 0, "")
		var m: Monster = mgr.get_monster(uid)
		m.dungeon = d
		m.dungeon_room = "workers_hall"
		made[kind] = m
	var press: int = _all(db, "crusher")[0]
	var under: Vector3 = (db.things[press].xform as Transform3D).origin
	under.y = DungeonMap.to_world(d, Vector3(0, DungeonMap.MINT, 0)).y + 0.1
	check(made.ghost_c.may_step(under), "a ghost may float under the coin press")
	check(not made.lost_miner.may_step(under), "a miner never steps under it")
	var body: Object = db.things[press].get("body")
	check(body != null and body in made.ghost_c.get_collision_exceptions(), "the ghost floats through the press's weight")
	# The coin chute: standing on its south strip, the spike pit is right ahead (north).
	for kind in made:
		var m: Monster = made[kind]
		m.global_position = DungeonMap.to_world(d, Vector3(47.0, DungeonMap.MINT + 0.05, 16.9))
	await tree.physics_frame
	check(not made.ghost_c._drop_ahead(Vector3(0, 0, -1)), "a ghost sees no drop over the chute's spikes")
	check(made.lost_miner._drop_ahead(Vector3(0, 0, -1)), "a miner does (it's a real drop)")
	r.root.free()


## F1214 (owner, Dec 8: "that big skeleton does not fit through the room. And he got aggressive when I entered the
## other room"): the Vault Guard wakes only for you in his own room and never follows you out.
func test_the_vault_guard_keeps_to_his_room() -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "vault_guard", DungeonMap.to_world(d, Vector3(36.0, DungeonMap.MINT + 0.3, 18.6)), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	m.dungeon = d
	m.dungeon_room = "captains_quarters"
	check(not m.chases_out(), "he never chases out of his room")
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(41.0, DungeonMap.MINT + 0.3, 16.5))
	check_eq(DungeonMap.space_at(d, (r.player as Node3D).global_position + Vector3.UP), "coin_chute", "(you stand in the coin chute)")
	check_eq(mgr.nearest_noticer(m), 0, "you in the coin chute, 5 m off: he sleeps on")
	(r.player as Node3D).global_position = DungeonMap.to_world(d, Vector3(38.5, DungeonMap.MINT + 0.3, 18.6))
	check_eq(mgr.nearest_noticer(m), 1, "you in his room: he wakes")
	r.root.free()


## F1218 (owner, Dec 8: "if I defeat the boss near the wall, sometimes he falls through the wall"): killed with his
## back to a wall, the Vault Captain steps out from it before he falls.
func test_a_boss_killed_by_a_wall_falls_in_the_room() -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	await tree.physics_frame
	var uid: int = mgr._next_uid
	mgr._ev_spawn(uid, "vault_captain", DungeonMap.to_world(d, Vector3(4.9, 0.3, 44.0)), false, 0, "")
	var m: Monster = mgr.get_monster(uid)
	await tree.physics_frame
	var reach := float(m.data.size) * 0.6 + 0.7
	var push: Vector3 = m.wall_clearance(reach)
	check(push.length() > 0.3, "by the west wall he is too close to it (push %s)" % push)
	var x0 := m.global_position.x
	m._step_off_walls()
	await tree.physics_frame
	check(m.global_position.x > x0 + 0.3, "he steps out into the hall (%.2f -> %.2f)" % [x0, m.global_position.x])
	check(m.wall_clearance(reach).length() < 0.1, "then no wall is within his fall")
	r.root.free()


## Step 3: the Coin Chute's south wall has three push walls; each slams out and shoves you north into the chute.
func test_the_push_walls_shove_you_into_the_chute() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	var walls := _all(db, "push")
	check_eq(walls.size(), 3, "three push walls")
	for id in walls:
		var th: Dictionary = db.things[id]
		var t: Transform3D = th.xform
		check(th.get("block") != null, "it has a block that moves")
		check_eq(DungeonMap.space_at(d, t.origin + t.basis.z * 0.5 + Vector3.UP), "coin_chute", "in the Coin Chute")
		var front: Vector3 = t * Vector3(0.0, 0.0, 0.8)
		db.mine.host_check(r.auth, 1, front, 0.1)
		check_eq(int(th.pushes), 1, "stepping in front of it fires it")
		db.mine.host_check(r.auth, 1, front, 0.1)
		check_eq(int(th.pushes), 1, "it doesn't fire again while it is out")
		check(MineTraps.in_push(th, front, 1.0), "out, it reaches where you stood")
		var land := t.origin + t.basis.z * 2.2
		check_eq(DungeonBuild.deadly_space(d, land + Vector3.DOWN * 3.7), "chute_pit", "its shove sends you down the chute")
	r.root.free()


## Step 3: only the chute's spike pit kills (the map's deadly list); its floor is open, the walkway beside it is not.
func test_only_the_chute_kills() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	check_eq(d.map.deadly, ["chute_pit"], "the spike pit is the only deadly place")
	for safe in ["coin_chute", "workers_hall", "captains_quarters", "old_mint", "guard_shrine", "treasury_corridor"]:
		check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, safe) + Vector3.UP * 0.3), "", "standing in %s is safe" % safe)
	check_eq(DungeonBuild.deadly_space(d, DungeonMap.space_floor(d, "chute_pit") + Vector3.UP * 0.3), "chute_pit", "the chute's bottom kills")
	await tree.physics_frame
	check(not _blocked(db, DungeonMap.to_world(d, Vector3(47.0, DungeonMap.MINT - 0.1, 15.0))), "no floor over the chute")
	check(_blocked(db, DungeonMap.to_world(d, Vector3(47.0, DungeonMap.MINT - 0.1, 17.0))), "a stone floor on the walkway beside it")
	r.root.free()


## Step 4 (F975): the brass. A brass ring round every open round doorway, dwarf-face lock plates over the guarded doors,
## brass bands high on the grand halls' walls, spilled coins, and the vault's furniture from the catalogue (bv_).
func test_brass_trim_lock_faces_coins_and_vault_furniture() -> void:
	var plan := DungeonBuild.load_plan("brassgate")
	var n := {}
	var bv := {}
	for p in plan.props:
		var m := String(p.model).get_file().get_basename()
		if m.begins_with("bv_") and float(p.pos[2]) < 75.0:  # (F1314's grand entrance outside the vault is placed by hand)
			bv[m] = true
			check(bool(p.get("cat", false)), "%s is from the decor catalogue" % m)
		if not m in ["brass_door_ring", "brass_lock_face", "brass_wall_band", "coin_spill", "coin_trail"]:
			continue
		n[m] = int(n.get(m, 0)) + 1
		check(String(p.model) in DungeonBuild.NO_BODY, "%s doesn't block your way" % m)
		if m == "brass_lock_face":
			check(float(p.pos[1]) > 2.3, "a lock face hangs over the door (%.2f)" % float(p.pos[1]))
	check(int(n.get("brass_door_ring", 0)) >= 20, "a brass ring round the open doorways (%d)" % int(n.get("brass_door_ring", 0)))
	check_eq(int(n.get("brass_lock_face", 0)), 4, "lock faces over the way in, the vault door (both sides) and the boss door")
	check(int(n.get("brass_wall_band", 0)) >= 12, "brass bands on the grand walls (%d)" % int(n.get("brass_wall_band", 0)))
	check(int(n.get("coin_spill", 0)) + int(n.get("coin_trail", 0)) >= 6, "spilled coins")
	check(bv.size() >= 20, "the vault's own furniture (%d kinds)" % bv.size())
	for f in ["brass_door_ring", "brass_lock_face", "brass_wall_band", "coin_spill", "coin_trail"]:
		check(ResourceLoader.exists("res://assets/models/dungeon/%s.glb" % f), "%s model exists" % f)
	# No ring on a doorway that has a door, gate or portcullis in it.
	var shut := []
	for p in plan.props:
		if String(p.get("role", "")) == "door":
			shut.append(Vector2(float(p.pos[0]), float(p.pos[2])))
	for p in plan.props:
		if String(p.model).ends_with("brass_door_ring.glb"):
			for s in shut:
				check(Vector2(float(p.pos[0]), float(p.pos[2])).distance_to(s) > 0.5, "no ring round a shut door at %s" % s)


## The brass ring leaves the round doorway open: you still walk through.
func test_the_brass_rings_leave_the_doorways_open() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var d: Dictionary = r.d
	await tree.physics_frame
	for at in [Vector3(40.0, 1.2, 40.0), Vector3(40.0, 1.2, 28.0), Vector3(46.0, 1.2, 22.0), Vector3(58.0, DungeonMap.MINT + 1.2, 28.0)]:
		check(not _blocked(db, DungeonMap.to_world(d, at)), "the doorway at %s is open" % at)
	r.root.free()


## F1022 (owner, Dec 1: "the room with the wooden pressure plate pretty much does nothing"): the Weighing Hall's plate
## had no dart wall within reach, so stepping on it did nothing. Now a dart hole beside it shoots across the plate.
func test_the_weighing_hall_plate_shoots_a_dart() -> void:
	var r := _rig()
	var db: DungeonBuild = r.db
	var plates := _all(db, "plate")
	check_eq(plates.size(), 1, "one working plate (the Weighing Hall)")
	for id in plates:
		var dart: int = db.mine._dart_of(id)
		check(dart >= 0, "a dart wall near the plate")
		if dart < 0:
			continue
		var line: Array = db.mine.dart_line(db.things[dart])
		var on: Vector3 = (db.things[id].xform as Transform3D).origin + Vector3.UP * 0.9
		var along := (on - (line[0] as Vector3)).dot(line[1])
		var off := (on - (line[0] as Vector3)) - (line[1] as Vector3) * along
		check(along > 0.0 and along < 4.6 and off.length() < MineTraps.DART_LINE + 0.5,
			"its dart flies across the plate (%.1f m along, %.1f m off)" % [along, off.length()])
		var hp0: float = r.ps.vitals.health
		r.player.global_position = (db.things[id].xform as Transform3D).origin
		db.mine._fire_dart(dart, r.auth, true)
		check(r.ps.vitals.health < hp0 and r.ps.vitals.ailments.has("poison"), "standing on the plate: the dart hits and poisons")
	r.root.free()


## F1023 (owner, Dec 1: "the crushers' chains go up and down through the floor of the secret room"): a coin press is
## 8 m tall, so nothing built may stand over it (its chains came up through the clerks' hoard).
func test_brassgate_crushers_under_no_room() -> void:
	var d := _vault(_test_world())
	var n := 0
	for p in DungeonBuild.load_plan("brassgate").props:
		if String(p.model) != "dungeon/trap_crusher.glb":
			continue
		n += 1
		var at := Vector3(p.pos[0], p.pos[1], p.pos[2])
		for s in d.map.spaces:
			var over: bool = at.x + 0.9 > s[1] and at.x - 0.9 < s[3] and at.z + 0.9 > s[2] and at.z - 0.9 < s[4]
			if over and float(s[5]) > at.y + 0.5 and float(s[5]) < at.y + 8.1:
				check(false, "the press at %s reaches up into %s" % [at, s[0]])
	check_eq(n, 7, "seven coin presses (F1382: more by the doorways and in the middle)")


## F1025 (owner, Dec 1: "I should still be able to run through"): a push wall waits long enough that a running dwarf
## (5.2 m/s) is past its 1.6 m face before it slams; a walker is not.
func test_you_can_run_past_a_push_wall() -> void:
	check(1.6 / 5.2 < MineTraps.PUSH_WAIT, "a runner gets past (%.2f s needed)" % (1.6 / 5.2))
	check(1.6 / 3.0 > MineTraps.PUSH_WAIT, "a walker does not (%.2f s needed)" % (1.6 / 3.0))


## F1026 (owner, Dec 1): ghosts have 20% less health, bosses too; the others keep theirs.
func test_ghosts_have_less_health() -> void:
	for id in Monsters.LIST:
		var full: float = Monsters.info(id).hp
		var want := full * (0.8 if Monsters.info(id).get("ghost", false) else 1.0)
		check(absf(Monsters.max_hp(id, false) - want) < 0.01, "%s: %.0f health (listed %.0f)" % [id, Monsters.max_hp(id, false), full])


## F572/F1020 🔁 (owner, Dec 1: "they aggroed, but they didn't leave that room"): a skeleton in the Weighing Hall (right
## above the captain's quarters) that saw you down in the healing basin room walked straight at you into the wall and
## gave up; now it finds the doorways and the stair down like a ghost does, and reaches you there.
func test_a_skeleton_follows_you_into_the_guard_shrine() -> void:
	await _follows("lost_miner", Vector3(38.2, 0.0, 23.4), "weighing_hall", Vector3(36.0, DungeonMap.MINT + 0.3, 6.0))


## F1379 (owner, Dec 13: "ghosts sometimes end up inside each other"): ghosts still float through each other (F1348),
## but two in the same spot drift apart on their own, and ones that are already apart feel no push.
func test_ghosts_drift_out_of_each_other() -> void:
	var r := _rig()
	var d: Dictionary = r.d
	var mgr: MonsterManager = r.auth.monsters
	await tree.physics_frame
	await tree.physics_frame
	var g := []
	for k in 2:   # (two of the same kind in one test world trip a material warning when it's freed: a shade of each)
		var uid: int = mgr._next_uid
		mgr._ev_spawn(uid, ["ghost_a", "ghost_b"][k], DungeonMap.to_world(d, Vector3(58.0 + 0.1 * k, DungeonMap.MINT + 0.3, 19.0)), false, 0, "")
		var m: Monster = mgr.get_monster(uid)
		m.dungeon = d
		m.dungeon_room = "workers_hall"
		m._mgr = mgr
		g.append(m)
	for shade: Monster in g:
		check((shade.collision_mask & Monster.MONSTER_LAYER) == 0, "ghosts can pass each other in a narrow doorway")
		check((shade.collision_mask & PieceNode.PIECE_LAYER) != 0, "ghosts still respect solid dungeon walls")
	var a: Vector3 = g[0]._ghost_space()
	var b: Vector3 = g[1]._ghost_space()
	check(a.length() > 0.3 and b.length() > 0.3, "both feel a push (%.2f, %.2f)" % [a.length(), b.length()])
	check(a.x < 0.0 and b.x > 0.0, "each away from the other")
	for _i in 120:   # 2 s of standing still (speed 0): only the push moves them
		for m in g:
			m._move(1.0 / 60.0, Vector3.ZERO, 0.0)
		await tree.physics_frame
	var gap: float = Vector2(g[0].global_position.x - g[1].global_position.x, g[0].global_position.z - g[1].global_position.z).length()
	check(gap > 0.8, "after 2 s they stand apart (%.2f m)" % gap)
	g[1].global_position = g[0].global_position + Vector3(1.5, 0, 0)
	check(g[0]._ghost_space() == Vector3.ZERO, "1.5 m apart: no push")
	r.root.free()
