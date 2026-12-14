extends TestCase
## F594 step 3 (knockdowns, docs/design/HIT-FEEL-PLAN.md): the combo finisher (or a heavy hit) on an already stunned
## normal creature knocks it down for KNOCKDOWN_TIME: a skeleton falls into its bone pile, a bug flips onto its back;
## then it gets up (and isn't dazed again at once). Elites and bosses only stun (owner's pick). Real cave.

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
	# _run advances the host clock itself.
	auth.monsters.set_physics_process(false)


func _teardown() -> void:
	auth.get_parent().queue_free()


## A standing-still monster of `kind` on the floor 1.5 m from the player (in sword reach).
func _spawn(kind: String, side := 0.0) -> Monster:
	var p := world.maker.find_floor(player.global_position.x + 1.5, player.global_position.z + side, player.global_position.y + 2.0)
	var uid: int = auth.monsters._next_uid
	auth.monsters._ev_spawn(uid, kind, p + Vector3.UP * 0.3, false, 0, "")
	var m := auth.monsters.get_monster(uid)
	m.set_process(false)  # _run advances the look clock as well
	m.dummy = true
	m.state = Monster.State.CHASE  # (it saw us: no sneak bonus)
	return m


## Host ticks and looks for `seconds`.
func _run(m: Monster, seconds: float) -> void:
	for i in int(seconds / 0.05):
		m.think(0.05, auth.monsters)
		m._process(0.05)
		await tree.process_frame


func test_a_finisher_on_a_stunned_creature_knocks_it_down_and_it_gets_up() -> void:
	await _setup()
	ps.inventory.add_worn("sword_copper")
	auth.request_select_slot(1, first_item_slot(ps))
	var n := (Combat.WEAPONS.sword.combo as Array).size()
	check(Combat.is_finisher("sword", Items.tier("sword_copper"), n - 1), "the copper sword's last combo hit is a finisher")

	# A skeleton: an unstunned finisher at full health doesn't knock it down (F607: at full health they fight back).
	var sk := _spawn("lost_miner")
	auth.monsters.request_attack(1, PackedInt32Array([sk.uid]), false, n - 1, false)
	check(not sk.is_down(), "full health, not stunned: the finisher only shoves it")
	sk.hp = sk.max_hp()
	sk.stun.add(sk.stun.max_value)
	await _run(sk, 0.3)
	check(sk.stun.is_stunned(), "stunned")
	auth.monsters.request_attack(1, PackedInt32Array([sk.uid]), false, n - 1, false)
	check(sk.is_down(), "the finisher on a stunned skeleton knocks it down")
	if sk.rig:
		check(sk.rig.knocked_down and not sk.rig.dazed, "it falls into its bone pile (not the dazed hunch)")
	await _run(sk, MonsterManager.KNOCKDOWN_TIME - 0.3)
	check(sk.is_down(), "still down just before %.1f s" % MonsterManager.KNOCKDOWN_TIME)
	await _run(sk, 0.6)
	check(not sk.is_down() and not sk.stun.is_stunned(), "up again, the stun over with it")
	if sk.rig:
		check(not sk.rig.knocked_down, "it rose from the pile")
		check(not sk.rig.dazed, "and isn't dazed again at once")
	check(sk.collision_layer != 0, "solid again once up")

	# A bug: it flips onto its back.
	var bug := _spawn("rock_beetle", 2.0)
	bug.stun.add(bug.stun.max_value)
	check(auth.monsters.knock_down_monster(bug, MonsterManager.KNOCKDOWN_TIME), "a stunned beetle can be knocked down")
	await _run(bug, 0.5)
	check(absf(bug.model.rotation.z) > 2.5, "it lies on its back (%.2f)" % bug.model.rotation.z)
	await _run(bug, MonsterManager.KNOCKDOWN_TIME)
	check(absf(bug.model.rotation.z) < 0.3, "and rolls back over")

	# Elites and bosses only stun.
	var big := _spawn("great_rock_beetle", -2.0)
	check(not big.can_knock_down(), "the Great Rock Beetle (elite) is never knocked down")
	var lead := _spawn("rock_beetle", -4.0)
	lead.leader = true
	check(not lead.can_knock_down(), "a pack leader (elite) is never knocked down")
	_teardown()
