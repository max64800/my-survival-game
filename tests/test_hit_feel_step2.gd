extends TestCase
## F594 step 2 (feel every hit, docs/design/HIT-FEEL-PLAN.md): every hit rocks the enemy back a small step, the combo
## finisher shoves it harder with a longer freeze, a nearly full stun meter shows as sway + sweat drops (F1228), and a stunned
## skeleton falls down for the whole stun, then gets up (F1205; it stood dazed before). Real cave, like test_bell_strike.

var world: World
var auth: GameAuthority
var player: Node3D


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
	auth.add_player(1, player)
	for i in 900:
		if world.terrain.is_area_meshed(AABB(player.global_position - Vector3.ONE * 8, Vector3.ONE * 16)):
			break
		await tree.physics_frame
	await tree.physics_frame


func _teardown() -> void:
	auth.get_parent().queue_free()


## A standing-still monster of `kind` on the floor 4 m from the player.
func _spawn(kind: String) -> Monster:
	var p := world.maker.find_floor(player.global_position.x + 4.0, player.global_position.z, player.global_position.y + 2.0)
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "")
	var m := auth.monsters.get_monster(uid)
	m.dummy = true
	return m


func _frames(n: int) -> void:
	for i in n:
		await tree.process_frame


func test_small_hits_step_back_a_little_and_the_finisher_shoves_hard() -> void:
	# The push slows by 14 m/s every second: it slides v² / 28 metres.
	var small := pow(MonsterManager.FLINCH_PUSH, 2) / 28.0
	var fin := pow(MonsterManager.FINISHER_PUSH, 2) / 28.0
	check(small > 0.25 and small < 0.4, "the smallest hit slides it back about 0.3 m (%.2f)" % small)
	check(fin > 1.2 and fin < 2.0, "the finisher shoves it about 1.5 m (%.2f)" % fin)


func test_the_finisher_freezes_both_fighters_longer() -> void:
	var fin := MonsterManager.hitter_feel(5, 5, false, false, true)
	check_eq(fin.stop, 0.15, "a finisher freezes the hitter for 0.15 s")
	check(fin.stop > MonsterManager.hitter_feel(5, 5, true, false).stop, "longer than a heavy hit's freeze")
	check(MonsterManager.hitter_feel(5, 7, false, false, true).is_empty(), "another player's screen: nothing")


func test_a_real_finisher_pushes_harder_than_a_normal_hit() -> void:
	await _setup()
	var m := _spawn("lost_miner")
	check(m != null, "a skeleton spawned")
	auth.monsters._hurt_monster(m, 1, 5, 0.0, 0, false, false)
	var normal: float = m._knock.length()
	m._knock = Vector3.ZERO
	auth.monsters._hurt_monster(m, 1, 5, 0.0, 0, false, true)
	check(m._knock.length() > normal * 1.8, "finisher push %.1f vs normal %.1f" % [m._knock.length(), normal])
	_teardown()


func test_a_nearly_full_meter_sways_and_sweats() -> void:
	await _setup()
	var m := _spawn("cave_spider") if Monsters.LIST.has("cave_spider") else _spawn("lost_miner")
	m.stun.value = m.stun.max_value * 0.5
	check(not m.wobbly(), "half full: no sway")
	m.stun.value = m.stun.max_value * 0.75
	check(m.wobbly(), "75% full: wobbly")
	await _frames(8)
	check(m._sweat != null and m._sweat.visible and m._sweat.name == "dizzy_swirl", "the dizzy swirl shows (F1228, F1277)")
	check(m._stars == null or not m._stars.visible, "no stars yet: stars mean a real stun (F1228)")
	m.stun.add(m.stun.max_value)
	check(m.stun.is_stunned() and not m.wobbly(), "stunned is not wobbly")
	await _frames(8)
	check(m._stars != null and m._stars.visible, "a stun shows the stars")
	check(not m._sweat.visible, "the swirl goes once it is stunned")
	_teardown()


## F1205 (owner, Dec 8 🔁 F625): a stunned skeleton falls down like it's dying (but isn't) and gets up when the stun
## ends; it no longer stands dazed (F594 step 2).
func test_a_stunned_skeleton_falls_down_for_the_whole_stun() -> void:
	await _setup()
	var m := _spawn("lost_miner")
	check(m.rig != null, "the skeleton moves by its bones")
	if m.rig == null:
		_teardown()
		return
	m.stun.add(m.stun.max_value)
	for i in 20:
		m.think(0.05, auth.monsters)
		await tree.process_frame
	check(m.rig.knocked_down, "stunned: it falls apart")
	check(not m.rig.dazed, "no standing daze")
	check(m.is_alive(), "it isn't dead")
	check(m._stars == null or not m._stars.visible, "no stars floating over the empty spot (it lies on the floor)")
	m.stun.stunned_left = 0.0
	for i in 4:
		m.think(0.05, auth.monsters)
		await tree.process_frame
	check(not m.rig.knocked_down, "the stun over: it gets up")
	_teardown()
