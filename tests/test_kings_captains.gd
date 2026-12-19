extends TestCase
## Cinderhold's two King's Captains (F988 step 4, owner's picks Dec 4): the Crucible Captain (red cape, tall crest,
## shield + mace) has a Shield Charge that crashes into walls and leaves him dazed; the Watch Captain (blue-black cape,
## horned helm, great axe) has a Leap Slam: a growing shadow, then he lands axe-first and is stuck a moment.
## Real cave and referee, like test_hammerfall_bosses.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


class FakeDwarf extends Node3D:
	var defense := {holding = false, pressed_ago = -1.0, weapon = "sword", shield = false, tier = 0}

	func defense_state() -> Dictionary:
		return defense

	func is_invulnerable() -> bool:
		return false


func _setup(with_cave := true) -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
	if with_cave:
		world = World.new()
		root.add_child(world)
		world.setup(42)
	var drops := Node3D.new()
	root.add_child(drops)
	var stations := Node3D.new()
	root.add_child(stations)
	auth = GameAuthority.new()
	auth.world = world
	auth.drops_root = drops
	auth.stations_root = stations
	root.add_child(auth)
	player = FakeDwarf.new()
	root.add_child(player)
	if with_cave:
		player.global_position = world.maker.cavern_spawn
	ps = auth.add_player(1, player)
	if not with_cave:
		return
	var viewer := VoxelViewer.new()
	viewer.view_distance = 48
	viewer.requires_visuals = false
	player.add_child(viewer)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 10, Vector3.ONE * 20)):
			break
		await tree.physics_frame
	await tree.physics_frame


func _teardown() -> void:
	auth.get_parent().queue_free()


func _attack(kind: String, attack_name: String) -> Dictionary:
	for a: Dictionary in Monsters.LIST[kind].attacks:
		if a.name == attack_name:
			return a
	return {}


func _spawn(kind: String, at: Vector3) -> Monster:
	auth.monsters.set_physics_process(false)
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, kind, at + Vector3.UP * 0.3, false, 0, "")
	return auth.monsters.get_monster(uid)


func test_each_captain_wears_his_own_armour() -> void:
	for pair in [["kings_captain_1", 5], ["kings_captain_2", 6]]:
		var model := MonsterModel.build("kings_guard", Color.WHITE, 1.0, false, pair[0], 1)
		tree.root.add_child(model)
		var kg: KingsGuard = null
		for c in model.get_children():
			if c is KingsGuard:
				kg = c
		check(kg != null and kg.look == pair[1], "%s wears armour %d" % pair)
		check(kg != null and kg.guard == Monsters.LIST[pair[0]].guard, "%s keeps his guard's moves" % pair[0])
		check(ResourceLoader.exists(KingsGuard.PLATE % pair[1]), "armour %d's model is there" % pair[1])
		model.free()
	# (the plain guards keep their own)
	check_eq(KingsGuard.new(2).look, 2, "a plain guard wears his own armour")


func test_their_special_moves() -> void:
	var ch := _attack("kings_captain_1", "Shield Charge")
	check(ch.get("lunge", false) and ch.get("straight", false) and ch.get("wall_crash", false), "the Crucible Captain charges straight and crashes into walls")
	check(ch.get("knockdown", false) and String(ch.get("parry", "")) == "shield", "his charge knocks you flat and only a shield stops it")
	check(float(ch.get("min_reach", 0.0)) >= 3.0, "he charges only from a few steps off")
	var ls := _attack("kings_captain_2", "Leap Slam")
	check(ls.has("leap") and ls.get("knockdown", false), "the Watch Captain leaps and knocks you flat")
	check(int(ls.get("stones", 0)) == 0, "no falling stones (that is the Master of the Works' move)")
	check(float(ls.get("daze_after", 0.0)) > 0.0, "then he is stuck a moment")
	check(float(ls.get("leap_high", 9.0)) < Monster.LEAP_HIGH, "a lower leap than the Master's (smaller rooms)")


func test_charge_pose_shield_up_and_leaning() -> void:
	var model := MonsterModel.build("kings_guard", Color.WHITE, 1.0, false, "kings_captain_1", 1)
	tree.root.add_child(model)
	for i in 3:
		await tree.process_frame
	var rig := CreatureRig.find(model) as KingsGuardRig
	check(rig != null, "he has his rig")
	if rig:
		rig.hold_shield()
		rig.attack("charge", 1.2)
		check(rig._charging > 0.0 and not rig.dm.swinging, "a charge is no swing")
		check(not rig.shield_lowered(), "his shield stays up while he charges")
		for i in 20:
			rig.step(0.02, 8.0, 3.0, true, false)
		check(rig.dm.rotation.x < -0.05, "he leans in behind his shield (%.2f)" % rig.dm.rotation.x)
	model.free()


func test_a_charge_into_a_wall_leaves_him_dazed() -> void:
	await _setup(false)
	# Use a real physics wall four metres away, independent of where the cave has a flat approach.
	var start := Vector3(1400, 100, 1400)
	var dir := Vector3.RIGHT
	player.global_position = start + Vector3.BACK * 3.0
	var lane := StaticBody3D.new()
	lane.collision_layer = World.TERRAIN_LAYER
	lane.position = start
	for box in [[Vector3(0, -0.5, 0), Vector3(16, 1, 10)], [Vector3(4.2, 1.5, 0), Vector3(0.4, 3, 8)]]:
		var shape := BoxShape3D.new()
		shape.size = box[1]
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = box[0]
		lane.add_child(collision)
	auth.get_parent().add_child(lane)
	await tree.physics_frame
	await tree.physics_frame
	var m := _spawn("kings_captain_1", start)
	check(m != null, "the Crucible Captain appears")
	if m == null:
		_teardown()
		return
	m.rig.lying = false
	m._attack = _attack("kings_captain_1", "Shield Charge")
	m.state = Monster.State.ATTACK
	m._timer = 2.0
	m._charge_dir = dir
	var dt := 1.0 / Engine.physics_ticks_per_second
	for i in 120:
		m._move(dt, dir, 9.0)
		if m.hit_wall_head_on(dir):
			break
		await tree.physics_frame
	check(m.hit_wall_head_on(dir), "running at the wall, he hits it head on")
	m._crash_into_wall(auth.monsters)
	check(m._crashed and m._timer <= 0.0, "the crash ends his charge at once")
	m.target_peer = 1
	m.think(dt, auth.monsters)
	check_eq(m.state, Monster.State.STUNNED, "then he is dazed: hit him now")
	check(not auth.monsters._shield_blocks(m, m.global_position - dir * 2.0, false), "his shield doesn't help him while dazed")
	# Running along a wall is no crash.
	var side := Vector3(-dir.z, 0.0, dir.x)
	check(not (m.is_on_wall() and m.hit_wall_head_on(side)), "sliding along a wall is no crash")
	_teardown()


func test_the_leap_slam_lands_where_you_stood() -> void:
	await _setup()
	var m: Monster = null
	for k in 48:
		var a := TAU * k / 24.0
		var r := 6.0 + float(k / 24)
		var p := world.maker.find_floor(player.global_position.x + cos(a) * r, player.global_position.z + sin(a) * r, player.global_position.y + 2.0)
		if absf(p.y - player.global_position.y) > 0.3:
			continue
		var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, player.global_position + Vector3.UP * 0.5, World.TERRAIN_LAYER)
		if not player.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			continue
		m = _spawn("kings_captain_2", p)
		break
	check(m != null, "the Watch Captain stands 6 m away")
	if m == null:
		_teardown()
		return
	var atk := _attack("kings_captain_2", "Leap Slam")
	var spot := m.leap_spot(atk, player)
	check(Vector2(spot.x - player.global_position.x, spot.z - player.global_position.z).length() < 0.1, "he aims where you stand")
	m._attack = atk
	m._leap_to = spot
	m.state = Monster.State.ATTACK
	m._timer = float(atk.tell)
	var dt := 1.0 / Engine.physics_ticks_per_second
	while m._timer > 0.0:
		m._leap_step(dt)
		m._timer -= dt
		await tree.physics_frame
	var off := (m.global_position - spot) * Vector3(1, 0, 1)
	check(off.length() < 1.6, "he lands on the spot (%.1f m off)" % off.length())
	player.global_position = m.global_position + Vector3(0.8, 0.0, 0.0)
	var res: Dictionary = auth.monsters.hammer_land(m.uid, "Leap Slam", [], 24.0)
	check(res.get("landed", false) and res.get("hit", false), "landing on you hits")
	auth.monsters._judge_incoming()
	check(float(ps.vitals.health) < 100.0, "it hurt (%.0f)" % float(ps.vitals.health))
	check(m.state == Monster.State.STUNNED and m.stun.stunned_left > 1.5, "then he is stuck (%.1f s)" % m.stun.stunned_left)
	_teardown()


## F1287 (owner, Dec 8: "the charging Captain should push the other King's Guards out of his way so he can charge
## through them. He also needs a real boss bar."): a guard in his path is knocked aside, away from his line; one
## behind him or well off to the side isn't. Both Captains show the big iron boss bar.
func test_his_charge_shoves_guards_aside_and_he_has_a_boss_bar() -> void:
	await _setup()
	var at := player.global_position + Vector3(3, 0, 0)
	var m := _spawn("kings_captain_1", at)
	var ahead := _spawn("kings_guard_1", at + Vector3(0.3, 0, -1.4))  # (just right of his line, in front)
	var behind := _spawn("kings_guard_2", at + Vector3(0, 0, 2.5))
	var far := _spawn("kings_guard_3", at + Vector3(4.0, 0, -1.0))
	check(m != null and ahead != null and behind != null and far != null, "the Captain and three guards appear")
	if m == null or ahead == null or behind == null or far == null:
		_teardown()
		return
	ahead.rig.lying = false
	m.shove_aside(Vector3.FORWARD)
	check(ahead._knock.x > 3.0, "the guard in front is knocked aside, away from his line (%.1f m/s)" % ahead._knock.x)
	check(behind._knock == Vector3.ZERO, "the one behind him isn't")
	check(far._knock == Vector3.ZERO, "nor the one well off to the side")
	check(m.big_bar(), "the Crucible Captain shows the big boss bar")
	var w := _spawn("kings_captain_2", at + Vector3(-4, 0, 3))
	check(w != null and w.big_bar(), "the Watch Captain too")
	_teardown()


func test_heavy_smash_commits_and_leaves_time_to_counter() -> void:
	await _setup(false)
	var start := Vector3(1400, 100, 1400)
	player.global_position = start + Vector3.BACK * 1.5
	var m := _spawn("kings_captain_1", start)
	m.rig.lying = false
	m.target_peer = 1
	m.model.rotation.y = 0.0
	m._attack = _attack("kings_captain_1", "Captain's Smash")
	m.state = Monster.State.ATTACK
	m._timer = 0.25
	m.think(0.1, auth.monsters)
	check_near(m.model.rotation.y, 0.0, 0.001, "no turn to follow a last-second dodge")
	check(not MonsterManager.in_front(m, player.global_position, m._attack.arc), "behind the smash is safe")
	check(MonsterManager.in_front(m, start + Vector3.FORWARD, m._attack.arc), "standing in front is unsafe")
	m.think(0.16, auth.monsters)
	check_eq(m.state, Monster.State.RECOVER, "committed swing finishes")
	check_near(m._timer, float(m.data.recover) + 0.30, 0.001, "extra time for a counter")
	for kind in ["kings_guard_1", "kings_guard_2", "kings_captain_1"]:
		var attacks: Array = Monsters.LIST[kind].attacks
		check(not attacks[0].has("commit"), "light combo timing stays intact")
		check(attacks[1].has("commit") and attacks[1].has("arc"), "heavy swing uses its final facing")
	check(not _attack("kings_guard_3", "Guard's Spin").has("commit"), "the spin still turns")
	_teardown()
