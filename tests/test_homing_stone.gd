extends TestCase
## F1132 (owner, Dec 2): the Homing Stone. Any 3 Rough gems at the Gem Bench make one. Using it: glow and hold
## still for 5 s (moving or a hit cancels, the stone is kept), then you're at your bed or the world start.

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
	player.global_position = world.maker.cavern_spawn + Vector3(30, 0, 0)
	ps = auth.add_player(1, player)


func _teardown() -> void:
	auth.get_parent().queue_free()


func _hold_stone() -> void:
	ps.inventory.slots[ps.hand_slot()] = {id = "homing_stone", count = 1}
	ps.inventory.changed.emit()


func _time_up() -> void:
	auth._homing[1].until = 0.0
	auth._tick_homing()


func test_three_rough_gems_make_a_stone() -> void:
	await _setup()
	ps.inventory.add("gem_keen", 2)
	ps.inventory.add("gem_rime", 1)
	ps.inventory.add("gem_keen_2", 1)  # a Cut gem never counts
	check_eq(auth.request_homing_stone(1), "Stand at a Gem Bench", "needs a bench")
	auth._ev_place_station(7, "gem_bench", player.global_position + Vector3(1.5, 0, 0), 0.0)
	check_eq(auth.request_homing_stone(1), "", "any 3 Rough gems, mixed kinds")
	check_eq(ps.inventory.count_of("homing_stone"), 1, "a Homing Stone made")
	check_eq(ps.inventory.count_of("gem_keen") + ps.inventory.count_of("gem_rime"), 0, "the 3 Rough gems are gone")
	check_eq(ps.inventory.count_of("gem_keen_2"), 1, "the Cut gem stays")
	check_eq(auth.request_homing_stone(1), "Needs 3 Rough gems", "no more Rough gems")
	ps.inventory.add("gem_blight", 5)
	ps.inventory.add("gem_ember", 1)
	check_eq(GameAuthority.homing_gems(ps.inventory), ["blight", "blight", "blight"], "the gems you have most of go first")
	check(Items.icon("homing_stone") != null, "the Homing Stone has an icon")
	_teardown()


func test_hold_still_then_home() -> void:
	await _setup()
	_hold_stone()
	check_eq(auth.request_use(1, Vector3.INF, Vector3.UP, 0.0), "used", "right-click starts the glow")
	check(auth.homing_peers.has(1), "everyone sees the glow")
	check(player.get_node_or_null(HomingGlow.NAME) != null, "the dwarf glows")
	check_eq(auth.request_use(1, Vector3.INF, Vector3.UP, 0.0), "busy", "can't start twice")
	auth._tick_homing()
	check(auth._homing.has(1), "still waiting before 5 s are up")
	_time_up()
	check(player.global_position.distance_to(world.maker.spawn_point) < 0.01, "no bed: at the world start")
	check_eq(ps.inventory.count_of("homing_stone"), 0, "the stone is used up")
	check(not auth.homing_peers.has(1), "the glow is gone")
	_teardown()


func test_goes_to_your_bed() -> void:
	await _setup()
	ps.bed_pos = world.maker.spawn_point + Vector3(4, 0, 2)
	_hold_stone()
	auth.request_use(1, Vector3.INF, Vector3.UP, 0.0)
	_time_up()
	check(player.global_position.distance_to(ps.bed_pos) < 0.01, "home = your bed")
	_teardown()


func test_moving_or_a_hit_cancels_and_keeps_the_stone() -> void:
	await _setup()
	_hold_stone()
	var start := player.global_position
	auth.request_use(1, Vector3.INF, Vector3.UP, 0.0)
	player.global_position += Vector3(1.0, 0, 0)
	auth._tick_homing()
	check(not auth._homing.has(1), "walking away cancels it")
	check_eq(ps.inventory.count_of("homing_stone"), 1, "the stone is kept")
	player.global_position = start
	auth.request_use(1, Vector3.INF, Vector3.UP, 0.0)
	ps.vitals.take_damage(5.0)  # a monster's hit lands on our own body
	check(not auth._homing.has(1), "a hit cancels it")
	auth.request_use(1, Vector3.INF, Vector3.UP, 0.0)
	auth.hurt(1, 5.0)  # the host hurting us (falling rock) cancels it too
	check(not auth._homing.has(1), "the host's hurt cancels it")
	check(player.global_position.distance_to(start) < 0.01, "still where we were")
	check_eq(ps.inventory.count_of("homing_stone"), 1, "the stone is still kept")
	_teardown()
