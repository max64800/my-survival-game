extends TestCase
## The Barrow Keeper's rune bolts (F906 step 2, owner Nov 25: "a rune ghost who throws glowing rune bolts from a
## distance, so you must close in"). RuneBolt really flies: step aside and it misses, rock stops it, a shield stops
## it completely. Real cave and referee, like test_monsters.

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


func _setup() -> void:
	var root := Node3D.new()
	tree.root.add_child(root)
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
	player.global_position = world.maker.cavern_spawn
	var viewer := VoxelViewer.new()
	viewer.view_distance = 48
	viewer.requires_visuals = false
	player.add_child(viewer)
	ps = auth.add_player(1, player)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 10, Vector3.ONE * 20)):
			break
		await tree.physics_frame
	await tree.physics_frame


func _teardown() -> void:
	auth.get_parent().queue_free()


func _clear(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b, World.TERRAIN_LAYER | PieceNode.PIECE_LAYER)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## The Keeper `dist` m away on open floor, with a clear line to the player (tries a few ways round).
func _keeper(dist: float) -> Monster:
	for k in 16:
		var a := TAU * k / 16.0
		var p := world.maker.find_floor(player.global_position.x + cos(a) * dist, player.global_position.z + sin(a) * dist, player.global_position.y + 2.0)
		if absf(p.y - player.global_position.y) > 1.0 or not _clear(p + Vector3.UP * 1.5, player.global_position + Vector3.UP * 1.0):
			continue
		var uid: int = auth.monsters._next_uid
		auth.monsters._ev_spawn(uid, "barrow_keeper", p + Vector3.UP * 0.3, false, 0, "")
		return auth.monsters.get_monster(uid)
	return null


func _bolt_attack() -> Dictionary:
	for a: Dictionary in Monsters.LIST.barrow_keeper.attacks:
		if a.has("bolt"):
			return a
	return {}


func _hit(atk: Dictionary) -> Dictionary:
	return {uid = 0, damage = float(atk.damage), reach = 0.0, crushing = false, kd = false, name = atk.name, buildup = {},
		charge = false, shield_stops = atk.get("shield_stops", false), knock = 1.5, ranged = true}


## Lets the bolt fly until it's spent (at most `seconds`); the referee judges what it hit.
func _fly(b: RuneBolt, seconds := 3.0) -> float:
	var t := 0.0
	while is_instance_valid(b) and not b._done and t < seconds:
		await tree.physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	auth.monsters._judge_incoming()
	return t


func test_the_keeper_throws_only_from_afar() -> void:
	var atk := _bolt_attack()
	check(not atk.is_empty(), "the Barrow Keeper has a rune bolt")
	if atk.is_empty():
		return
	check(float(atk.min_reach) >= 4.0, "not up close: there he swings his mace (min %.1f m)" % atk.min_reach)
	check(float(atk.reach) >= 12.0, "he throws from far off (%.1f m)" % atk.reach)
	check(atk.get("shield_stops", false), "a shield stops it completely")
	check(float(atk.tell) >= 0.6, "a long enough wind-up to see the rune glow (%.2f s)" % atk.tell)
	var melee := 0
	for a: Dictionary in Monsters.LIST.barrow_keeper.attacks:
		if not a.has("bolt") and float(a.reach) < float(atk.min_reach):
			melee += 1
	check(melee >= 1, "close in and he has to use his mace")


func test_a_bolt_flies_and_hits() -> void:
	await _setup()
	var m := _keeper(7.0)
	check(m != null, "the Keeper stands 7 m away")
	if m == null:
		_teardown()
		return
	var atk := _bolt_attack()
	var hit := _hit(atk)
	hit.uid = m.uid
	var b := auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), hit)
	check(b != null, "he throws")
	if b == null:
		_teardown()
		return
	await tree.physics_frame
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "not hit at once: it has to fly there")
	var t := await _fly(b)
	check(t > 0.3, "it took a moment to arrive (%.2f s: time to step aside)" % t)
	check_eq(ps.vitals.health, 100.0 - float(atk.damage), "it hit (%d damage)" % atk.damage)
	_teardown()


func test_step_aside_and_it_misses() -> void:
	await _setup()
	var m := _keeper(7.0)
	if m == null:
		check(false, "no spot for the Keeper")
		_teardown()
		return
	var atk := _bolt_attack()
	var hit := _hit(atk)
	hit.uid = m.uid
	var b := auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), hit)
	var side := (player.global_position - m.global_position).cross(Vector3.UP).normalized()
	# (F1018: the bolt bends after you a little, so you have to RUN aside, 5.2 m/s, not hop 1.6 m once)
	var t := 0.0
	while is_instance_valid(b) and not b._done and t < 3.0:
		player.global_position += side * 5.2 / Engine.physics_ticks_per_second
		await tree.physics_frame
		t += 1.0 / Engine.physics_ticks_per_second
	auth.monsters._judge_incoming()
	check_eq(ps.vitals.health, 100.0, "running aside, it flew past")
	_teardown()


func test_a_shield_stops_it() -> void:
	await _setup()
	var m := _keeper(7.0)
	if m == null:
		check(false, "no spot for the Keeper")
		_teardown()
		return
	(player as FakeDwarf).defense = {holding = true, pressed_ago = 0.6, weapon = "sword", shield = true, tier = 1}
	var atk := _bolt_attack()
	var hit := _hit(atk)
	hit.uid = m.uid
	await _fly(auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), hit))
	check_eq(ps.vitals.health, 100.0, "the shield stopped it completely")
	_teardown()


func test_rock_stops_it() -> void:
	await _setup()
	var m := _keeper(7.0)
	if m == null:
		check(false, "no spot for the Keeper")
		_teardown()
		return
	var atk := _bolt_attack()
	var hit := _hit(atk)
	hit.uid = m.uid
	# Thrown at the floor between them: it shatters on the rock and never reaches the dwarf.
	var b := RuneBolt.new()
	var from := m.global_position + Vector3.UP * 2.0
	var mid := m.global_position.lerp(player.global_position, 0.4)
	b.setup(auth.monsters, hit, from, (mid - from).normalized() * float(atk.bolt))
	m.get_parent().add_child(b)
	b.global_position = from
	var t := await _fly(b)
	check(t < 1.0, "it shattered on the floor (%.2f s)" % t)
	check_eq(ps.vitals.health, 100.0, "the dwarf behind the rock is safe")
	_teardown()


func test_no_bolt_from_a_stunned_keeper() -> void:
	await _setup()
	var m := _keeper(7.0)
	if m == null:
		check(false, "no spot for the Keeper")
		_teardown()
		return
	var atk := _bolt_attack()
	m.stun.stunned_left = 5.0
	check(auth.monsters.throw_bolt(m.uid, 1, float(atk.bolt), _hit(atk)) == null, "stunned in his wind-up: no bolt")
	_teardown()


## The whole way: from 8 m he picks the bolt (never up close); the host's wind-up message throws it after the wind-up.
func test_the_keeper_picks_and_throws_a_bolt() -> void:
	await _setup()
	var m := _keeper(8.0)
	if m == null:
		check(false, "no spot for the Keeper")
		_teardown()
		return
	check(m._pick_attack(8.0).has("bolt"), "8 m away: a rune bolt")
	for i in 20:
		check(not m._pick_attack(2.0).has("bolt"), "2 m away: never a bolt")
	m.target_peer = 1
	var atk := _bolt_attack()
	auth.monsters.send_tell(m, atk)
	var thrown := false
	for i in 240:
		await tree.physics_frame
		auth.monsters._judge_incoming()
		for c in m.get_parent().get_children():
			thrown = thrown or c is RuneBolt
		if ps.vitals.health < 100.0:
			break
	check(thrown, "a bolt flew")
	check(ps.vitals.health < 100.0, "and hit after the wind-up (health %.0f)" % ps.vitals.health)
	_teardown()


## F1061 (owner Dec 2): a Slag Thrower's lump leaves burning embers where it lands; stand in them and you burn.
func test_slag_leaves_burning_embers() -> void:
	await _setup()
	var m := _keeper(7.0)
	if m == null:
		check(false, "no spot to throw from")
		_teardown()
		return
	var hit := _hit(_bolt_attack())
	hit.uid = m.uid
	var b := RuneBolt.new()
	b.look = "slag"
	var from := m.global_position + Vector3.UP * 2.0
	var mid := m.global_position.lerp(player.global_position, 0.4)
	b.setup(auth.monsters, hit, from, (mid - from).normalized() * 9.0)
	m.get_parent().add_child(b)
	b.global_position = from
	await _fly(b)
	var embers: SlagEmbers = null
	for c in m.get_parent().get_children():
		if c is SlagEmbers:
			embers = c
	check(embers != null, "the slag left embers on the floor")
	if embers == null:
		_teardown()
		return
	check_eq(ps.vitals.health, 100.0, "standing away from them: no burn")
	embers.step(0.1)
	check_eq(embers.burns, 0, "not near them: they don't burn you")
	player.global_position = embers.global_position
	embers.step(0.1)
	check_eq(embers.burns, 1, "standing in them: they burn you")
	check(ps.vitals.health < 100.0, "it hurts (%.0f health)" % ps.vitals.health)
	embers.step(0.5)
	check_eq(embers.burns, 1, "once a second, not every frame")
	embers.step(0.6)
	check_eq(embers.burns, 2, "a second later it burns again")
	check(not embers.step(SlagEmbers.LIFE), "after a while they go out")
	_teardown()
