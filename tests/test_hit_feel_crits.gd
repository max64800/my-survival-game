extends TestCase
## F594 steps 4 + 5 (docs/design/HIT-FEEL-PLAN.md). Step 4: crits are earned, never luck: a hit from behind, on a
## stunned enemy or on a knocked-down one is a crit (×1.75); the biggest bonus counts. Step 5: no cheap stun lock:
## stuns close together give a longer safe time (4, 6, 8 s), and a boss's meter fills only from heavy hits, finishers
## and parries. Real cave, like test_hit_feel_knockdown.

var world: World
var auth: GameAuthority
var player: Node3D
var ps: GameAuthority.PlayerState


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
	player = Node3D.new()
	root.add_child(player)
	player.global_position = world.maker.cavern_spawn
	var viewer := VoxelViewer.new()
	viewer.view_distance = 32
	viewer.requires_visuals = false
	player.add_child(viewer)
	ps = auth.add_player(1, player)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 8, Vector3.ONE * 16)):
			break
		await tree.physics_frame
	await tree.physics_frame
	ps.inventory.add_worn("sword_copper")
	auth.request_select_slot(1, first_item_slot(ps))


func _teardown() -> void:
	auth.get_parent().queue_free()


## A monster of `kind` that has seen us, standing 1.5 m off along +x (in sword reach).
func _spawn(kind: String) -> Monster:
	var p := world.maker.find_floor(player.global_position.x + 1.5, player.global_position.z, player.global_position.y + 2.0)
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "")
	var m := auth.monsters.get_monster(uid)
	m.dummy = true
	m.state = Monster.State.CHASE  # (it saw us: no sneak bonus)
	player.global_position = m.global_position - Vector3(1.5, 0, 0)
	return m


## Damage of one light sword hit (first in the combo), with the monster facing us or turned away.
func _hit(m: Monster, turned_away: bool) -> int:
	m.model.rotation.y = -PI / 2 if turned_away else PI / 2  # (facing +x = away from us; -x = at us)
	m.hp = m.max_hp()
	m.stun.value = 0.0
	auth.monsters.request_attack(1, PackedInt32Array([m.uid]), false, 0, false)
	return roundi(m.max_hp() - m.hp)


func test_crits_come_from_behind_stunned_or_down_never_luck() -> void:
	await _setup()
	var m := _spawn("lost_miner")
	m.model.rotation.y = PI / 2
	check(not m.is_behind(player.global_position), "facing us: we are in front")
	m.model.rotation.y = -PI / 2
	check(m.is_behind(player.global_position), "turned away: we are behind it")
	var front := _hit(m, false)
	check(front > 0, "a front hit hurts (%d)" % front)
	var same := true
	for i in 20:
		same = same and _hit(m, false) == front
	check(same, "20 front hits all the same: no lucky crits")
	var back := _hit(m, true)
	check(absi(back - roundi(front * Combat.CRIT_MULT)) <= 1, "from behind: a crit (%d vs %d)" % [back, front])
	m.hp = m.max_hp()
	m._kd_looks = 2.0  # lying knocked down (and not stunned)
	var down := _hit(m, false)
	check(absi(down - roundi(front * Combat.CRIT_MULT)) <= 1, "knocked down: a crit (%d)" % down)
	m._kd_looks = -1.0
	_teardown()


func test_stuns_close_together_give_a_longer_safe_time() -> void:
	var meter := StunMeter.new(100.0, 3.0)
	var safe: Array[float] = []
	for i in 4:
		check(meter.add(100.0), "stun %d" % (i + 1))
		meter.tick(3.1)
		safe.append(meter.immune_left)
		meter.tick(meter.immune_left + 0.1)
	check_eq(safe, [4.0, 6.0, 8.0, 8.0] as Array[float], "safe time 4, 6, 8 s, then stays 8")
	meter.tick(StunMeter.CHAIN_WINDOW + 1.0)
	meter.add(100.0)
	meter.tick(3.1)
	check_eq(meter.immune_left, Combat.STUN_IMMUNE_AFTER, "after a long break it's back to %.0f s" % Combat.STUN_IMMUNE_AFTER)


func test_a_boss_is_stunned_only_by_heavy_hits_finishers_and_parries() -> void:
	await _setup()
	var b := _spawn("foreman")
	check(b != null and b.data.get("boss", false), "a boss")
	if b == null:
		_teardown()
		return
	b.stun.value = 0.0
	b.stun.immune_left = 0.0
	auth.monsters.request_attack(1, PackedInt32Array([b.uid]), false, 0, false)
	check_eq(b.stun.value, 0.0, "a light hit doesn't fill a boss's stun meter")
	var n := (Combat.WEAPONS.sword.combo as Array).size()
	auth.monsters.request_attack(1, PackedInt32Array([b.uid]), false, n - 1, false)  # (a one-handed sword has no heavy)
	check(b.stun.value > 0.0 or b.stun.is_stunned(), "the combo finisher does (%.1f)" % b.stun.value)
	_teardown()
